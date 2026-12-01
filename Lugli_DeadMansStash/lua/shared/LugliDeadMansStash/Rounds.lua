--[[
    Rounds
    The work's minigames as a few clear rounds. The survivor works; at each round the player
    takes the tool itself (a crowbar's handle, a pin, the crank's knob) and does one plain thing
    with it, shown on the picture: a band to hold it in, a line to follow, a mark to stop at.
    Between rounds the survivor works on alone and the bar fills.

    PHASES: ready (the round waits for the player: hands off, nothing moves) -> play (the tool
    held) -> a clear, which starts the work phase, or a fail (FAIL_HOLD seconds, the reason named,
    then the same round dealt again) -> work (the survivor alone, the bar filling) -> the next
    round, until the last round's work fills the bar.

    TIME. The session's S seconds are R equal segments, the share of the job each round is worth.
    A round that took c seconds to play (its fails included) is followed by a beat of work,
    S/R - c seconds held between WORK_MIN and WORK_MAX, over which the bar runs to the round's
    segment end. So the player plays and the survivor never works on alone for long: a quick
    hand ends the session before S, a slow one after it. The authority's floor is the shortest
    session the perfect hand could play at the survivor's own ease (roundShortest), never S. The
    score is q = cleared / (cleared + fails). A cleared session always opens: a fail is a retry,
    and what it costs (a spent pick, a bypass's alarm) the authority charges from g.fails.

    ONE INPUT: a pointer in the picture's art pixels (CANVAS_W x CANVAS_H) and whether it is
    down. The mouse is the pointer (roundMouse); the arrows, Space, a stick and A move a virtual
    one (roundNudge), which a press puts on the tool waiting to be taken. A press on a tool's
    grip grabs it where it is, and the tool moves by the pointer's travel from there along its own
    constraint, 1:1: an arc about a pivot, a track, a free turn about a pivot, or anywhere (handle
    kinds below). A press off
    every grip grabs nothing and says so ("miss").

    A KIND (KINDS[kind]) deals a round (deal), lists its tools (g.handles), judges the round each
    step from them (step returns "clear", or "fail" with g.reason set), and plays itself
    (auto: where a perfect player's pointer goes now): the ghost hand shows that, and the tests
    and the in-game probe play with it, so what is shown is what wins.

    EASE comes from Gates.route (route.play.ease): the same skills, traits, tools and
    tier that make the route easier make its rounds fewer and its bands wider. PURE: no engine
    call, no clock but the dt the caller passes, a seeded generator kept in the state.
]]

require "LugliDeadMansStash/Core"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local PART = "Rounds"

    -- The picture every round is drawn on and played in, in art pixels.
    M.CANVAS_W, M.CANVAS_H = 800, 400
    -- A failed round stands this long, its reason shown, before it is dealt again.
    M.ROUND_FAIL_HOLD = 1.0
    -- The work phase after a round, in seconds: the survivor always works a moment, and never
    -- longer than a beat, so nobody sits watching the bar fill.
    M.ROUND_WORK_MIN, M.ROUND_WORK_MAX = 0.5, 1.0
    -- The pointer speed of the arrows and of a stick pushed all the way, art pixels a second.
    M.ROUND_NUDGE_SPEED = 320
    -- The longest a step, or a nudge, stands for: a frame past it is a hitch, which moves this much.
    M.ROUND_HITCH = 0.25
    -- How fast the ghost's and the solver's hand moves, art pixels a second.
    M.ROUND_HAND_SPEED = 520
    -- The ghost's hand is a teacher's, not the quickest: it travels at DEMO_SPEED and rests on a
    -- grip DEMO_DWELL seconds before it presses, so the eye can follow where it goes and what it takes.
    M.ROUND_DEMO_SPEED, M.ROUND_DEMO_DWELL = 300, 0.4
    -- The band every ease is held to (Gates.route clamps to it): the low end is the hardest.
    M.PLAY_EASE_MIN, M.PLAY_EASE_MAX = 0.5, 1.6

    local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end
    local function lerp(a, b, t) return a + (b - a) * t end

    -- ---- the generator: its state is a number on the game, so a copy plays the same ----------------

    local function rand(g)
        g.rs = (g.rs * 16807) % 2147483647
        return g.rs / 2147483647
    end
    local function between(g, range) return range[1] + (range[2] - range[1]) * rand(g) end

    local function emit(g, name) g.events[#g.events + 1] = name end

    -- ---- tools on the picture -------------------------------------------------------------------

    --- The arc handle `h`'s grip at share `t` of its sweep, without moving it.
    local function arcAt(h, t)
        local a = lerp(h.a0, h.a1, t)
        return h.pivot[1] + h.len * math.cos(a), h.pivot[2] + h.len * math.sin(a)
    end

    --- Where `h` is held: the point the pointer grabs and drags.
    local function gripOf(h)
        if h.kind == "arc" then
            return arcAt(h, h.t)
        elseif h.kind == "track" then
            return lerp(h.from[1], h.to[1], h.t), lerp(h.from[2], h.to[2], h.t)
        elseif h.kind == "spin" then
            return h.pivot[1] + h.len * math.cos(h.a), h.pivot[2] + h.len * math.sin(h.a)
        end
        return h.x, h.y
    end
    M.roundGripOf = gripOf

    --- The smallest signed angle from a to b.
    local function turnFrom(a, b)
        -- Not %: Kahlua's is truncated (-1 % 6.28 is -1), not Lua's floored (docs/15). A floor,
        -- not a loop: a huge or infinite angle would hang the frame.
        local d = M.finite(b - a)
        if d == nil then return 0 end
        d = d - 2 * math.pi * math.floor((d + math.pi) / (2 * math.pi))
        if d <= -math.pi then d = d + 2 * math.pi end
        return d
    end

    --- The share of the track `h` that (x, y) lies at, unclamped.
    local function trackShare(h, x, y)
        local vx, vy = h.to[1] - h.from[1], h.to[2] - h.from[2]
        local len2 = vx * vx + vy * vy
        return len2 > 0 and ((x - h.from[1]) * vx + (y - h.from[2]) * vy) / len2 or 0
    end

    --- Take `h` with the pointer at (x, y): it stays where it is and from now on moves by the
    --- pointer's travel, so a grip taken off its middle never jumps the tool to the pointer.
    local function hold(h, x, y)
        if h.kind == "arc" then
            h.off = turnFrom(math.atan2(y - h.pivot[2], x - h.pivot[1]), lerp(h.a0, h.a1, h.t))
        elseif h.kind == "track" then
            h.off = h.t - trackShare(h, x, y)
        elseif h.kind == "spin" then
            h.pa = math.atan2(y - h.pivot[2], x - h.pivot[1])
        else
            h.ox, h.oy = h.x - x, h.y - y
        end
    end

    --- Move a held tool by the pointer's travel since it was taken, along its constraint.
    local function follow(h, x, y)
        if h.kind == "arc" then
            local a = math.atan2(y - h.pivot[2], x - h.pivot[1]) + (h.off or 0)
            -- Measured from the middle of the arc, so a pointer past either end holds at that end.
            local mid = (h.a0 + h.a1) / 2
            a = mid + turnFrom(mid, a)
            h.t = clamp((a - h.a0) / (h.a1 - h.a0), 0, 1)
        elseif h.kind == "track" then
            h.t = clamp(trackShare(h, x, y) + (h.off or 0), 0, 1)
        elseif h.kind == "spin" then
            -- Measured from the pointer's last angle, not the knob's: a kind that holds the knob
            -- back (the dial) would otherwise see a pointer half a turn behind as a turn ahead.
            -- free is the pointer's own unwrapped turn since the grab.
            local a = math.atan2(y - h.pivot[2], x - h.pivot[1])
            local d = turnFrom(h.pa or h.a, a)
            h.pa = a
            h.free = (h.free or h.turned or 0) + d
            h.a = h.a + d
            h.turned = (h.turned or 0) + d
        else
            h.x, h.y = clamp(x + (h.ox or 0), 0, M.CANVAS_W), clamp(y + (h.oy or 0), 0, M.CANVAS_H)
        end
    end

    local function handleById(g, id)
        for _, h in ipairs(g.handles) do if h.id == id then return h end end
        return nil
    end

    --- The tool a press without aim takes: the one the round lights.
    local function activeHandle(g)
        for _, h in ipairs(g.handles) do if h.active then return h end end
        return g.handles[1]
    end
    M.roundActive = activeHandle

    --- The tool whose grip is under (x, y), the nearest when two are; with `anywhere`, the
    --- nearest takeable tool however far.
    local function handleAt(g, x, y, anywhere)
        local best, bestD
        for _, h in ipairs(g.handles) do
            if h.grab ~= false then
                local gx, gy = gripOf(h)
                local d = math.sqrt((x - gx) ^ 2 + (y - gy) ^ 2)
                if (anywhere or d <= (h.r or 36)) and (bestD == nil or d < bestD) then best, bestD = h, d end
            end
        end
        return best
    end
    M.roundHandleAt = handleAt

    -- ---- the kinds ----------------------------------------------------------------------------------

    local KINDS = {}
    M.ROUND_KINDS = KINDS

    -- SNAP: a footlocker's padlock, a crowbar through its shackle, its tip braced on the hasp, worked
    -- side to side until the shackle cracks, one crack a round. The bar follows the hand 1:1 on its
    -- arc about the shackle, out to a stop either side (`stop`, dealt each round), where the shackle
    -- will bend no further. Carried all the way to a stop and held there `set` seconds, the shackle
    -- bends with a groan; the next bend is at the other stop, so a stroke turned back short of it,
    -- or a second press on the same stop, counts nothing. `need` bends crack it. Brought into a stop
    -- faster than `yank` radians a second (over the last `window` seconds, so a lumpy mouse or a
    -- slow frame reads the hand's own speed), the bar slips off the shackle: the round fails. A
    -- hitch, the hand moved over more time than the step is told, reads no speed. Let go, the bar
    -- stays where it was put, its bends kept. Ease: fewer bends and a faster hand allowed. On the
    -- arrows and the stick the bar turns along its arc at the route's pace, under every yank.
    -- tools/dms-ui-art.py: Game/Crowbar turns about `pivot`, the shackle's crown, through the
    -- shackle at its art pixel `cross`, its tip up on the hasp's leaf and its grip `len` out.
    M.SNAP = { pivot = { 400, 90 }, cross = { 40, 20 }, len = 242, grip = 44, catch = math.rad(2.5), window = 0.08,
               over = 0.1 }
    --- The bar's angle now, radians off straight down, plus to the right.
    local function snapAngle(g)
        local r, h = g.r, g.handles[1]
        if r == nil or r.stop == nil or h == nil then return 0 end
        return r.stop * (2 * h.t - 1)
    end
    M.roundSnapAngle = snapAngle
    --- The grip's point on its arc at angle `th`, past the stops too.
    local function snapAt(th)
        local S = M.SNAP
        return S.pivot[1] + S.len * math.sin(th), S.pivot[2] + S.len * math.cos(th)
    end
    --- The stop the bar is at, 1 right, -1 left, or nil between them.
    local function snapSide(g, th)
        if math.abs(th) < g.r.stop - M.SNAP.catch then return nil end
        return th > 0 and 1 or -1
    end
    --- The stop the next bend is at: the other one than the last bend's, or either (nil) at first.
    local function snapNext(g)
        local last = g.r.last
        return last ~= nil and -last or nil
    end
    M.roundSnapNext = snapNext
    --- How fast the hand has turned the bar lately, radians a second: over the last `window`
    --- seconds of the trail, or over the last step where a step is longer.
    local function snapSpeed(r)
        local trail = r.trail
        local first, last = trail[1], trail[#trail]
        if first == nil or last.t <= first.t then return 0 end
        return math.abs(last.a - first.a) / (last.t - first.t)
    end
    KINDS.snap = {
        deal = function(g)
            local d, S = g.def, M.SNAP
            local k = clamp((M.PLAY_EASE_MAX - g.ease) / (M.PLAY_EASE_MAX - M.PLAY_EASE_MIN), 0, 1)
            local stop = between(g, d.stop)
            g.r = { stop = stop, set = between(g, d.set), yank = lerp(d.yank[1], d.yank[2], k),
                    need = math.floor(lerp(d.need[1], d.need[2], k) + rand(g)), bends = 0, press = 0,
                    clock = 0, trail = {}, speed = 0 }
            g.handles = { { id = "bar", kind = "arc", pivot = S.pivot, len = S.len, a0 = math.pi / 2 + stop,
                            a1 = math.pi / 2 - stop, t = 0.5, r = S.grip, active = true } }
        end,
        step = function(g, dt)
            local r, h, S = g.r, g.handles[1], M.SNAP
            local th = snapAngle(g)
            -- Let go, nothing moves and the clock stands, so the trail carries over to the next grab.
            if not h.held then
                r.press, r.speed = 0, 0
                return
            end
            r.clock = r.clock + dt
            -- The hand's own angle, past the stops too, where it carries the bar from its grip (the
            -- arc's hold, h.off): how fast it brings the bar in. A hitch starts the trail afresh, so
            -- the time it hid is never read as speed.
            local hand = math.atan2(g.px - S.pivot[1], g.py - S.pivot[2]) - (h.off or 0)
            if g.hitch then r.trail = {} end
            local trail = r.trail
            trail[#trail + 1] = { t = r.clock, a = hand }
            while #trail > 2 and r.clock - trail[2].t >= S.window do table.remove(trail, 1) end
            r.speed = snapSpeed(r)
            local side = snapSide(g, th)
            if side ~= nil and side ~= r.at then
                r.press = 0
                if r.speed > r.yank then
                    g.reason = "snap_yank"
                    emit(g, "kick")
                    return "fail"
                end
            end
            r.at = side
            if side == nil or side == r.last then return end
            r.press = r.press + dt
            if r.press < r.set then return end
            r.bends, r.last, r.press = r.bends + 1, side, 0
            emit(g, "motion")
            if r.bends >= r.need then return "clear" end
        end,
        -- The hand aims past the next stop, so a hand a reaction late still carries the bar all the
        -- way in and holds it there through the bend; at first, the nearer stop.
        auto = function(g)
            local way = snapNext(g) or (snapAngle(g) < 0 and -1 or 1)
            local x, y = snapAt(way * (g.r.stop + M.SNAP.over))
            return x, y, true
        end,
        -- On the arrows and the stick, held, the hand's move along x turns the bar along its arc,
        -- from where the bar is: held on past a stop it stays there.
        nudge = function(g, dx, dy, down)
            local h = g.handles[1]
            if not (down and h.held) then
                M.roundNudgeFree(g, dx, dy, down)
                return
            end
            local x, y = snapAt(snapAngle(g) + dx / M.SNAP.len)
            M.roundMouse(g, x, y, true)
        end,
        goal = function(g)
            if g.grab == nil then return "ready" end
            local r = g.r
            if r.at ~= nil and r.at ~= r.last then return "hold" end
            return "lever"
        end,
    }

    -- PRY: a crate's lid levered up, one nail point a round. The crowbar's tip is under the lid's
    -- edge; its handle is pulled down along its arc into the green band and kept there while the
    -- nails give. As they give the lid rises, so the band slides on down the arc and the hand
    -- follows it. Past the band's top edge by `gap` the board cracks: the red zone.
    M.PRY = { pivot = { 470, 236 }, len = 262, a0 = math.rad(-40), a1 = math.rad(25), grip = 44,
              from = 0.42, to = 0.72 }
    KINDS.pry = {
        deal = function(g)
            local d, P = g.def, M.PRY
            g.r = { fill = 0, center = P.from, half = d.half * g.ease, gap = d.gap * g.ease,
                    hold = d.hold * between(g, { 0.9, 1.1 }) }
            g.handles = { { id = "bar", kind = "arc", pivot = P.pivot, len = P.len, a0 = P.a0, a1 = P.a1, t = 0,
                            r = P.grip, active = true } }
        end,
        step = function(g, dt)
            local r, h = g.r, g.handles[1]
            r.center = lerp(M.PRY.from, M.PRY.to, r.fill)
            if not h.held then
                h.t = math.max(0, h.t - 2.5 * dt)
                r.fill = math.max(0, r.fill - 0.5 * dt)
                return
            end
            if h.t > r.center + r.half + r.gap then
                g.reason = "pry_crack"
                emit(g, "creak")
                return "fail"
            end
            local inBand = math.abs(h.t - r.center) <= r.half
            r.inBand = inBand
            if inBand then
                r.fill = math.min(1, r.fill + dt / r.hold)
                if r.fill >= 1 then return "clear" end
            else
                r.fill = math.max(0, r.fill - 0.5 * dt)
            end
        end,
        auto = function(g)
            local x, y = arcAt(g.handles[1], g.r.center)
            return x, y, true
        end,
    }

    -- ---- the defs ---------------------------------------------------------------------------------

    --- A track handle's grip at share `t` of its travel, without moving it.
    local function trackAt(h, t) return lerp(h.from[1], h.to[1], t), lerp(h.from[2], h.to[2], t) end

    -- PICK: one pin set a round, in the lock's own order (g.order, dealt once): a pin tumbler seen
    -- from the side, a tension wrench at the keyway's mouth and a hook pick in it. A press on a
    -- pin (anywhere up its column, from the picture's top to a grip under its foot: the grip
    -- waits at the pointer's height) slides the pick under it, `slide` px a second, and while
    -- held the pick lifts it by itself; let go, the pin springs
    -- back down at `fall`. Up to `feelAt` every pin rises loose, `loose` of the travel a second.
    -- Past it the pin that binds now is stiff: it rises at the def's `stiff` and ticks (`feel`)
    -- every `notch`; any other rises on loose to the top and is marked ruled out for this place
    -- (g.tried[place][pin], kept across fails). That never fails: a loose pin only springs back.
    -- The binding pin let go with its lift in the gold band (`line` +- the def's half x ease)
    -- sets: its driver rests on the plug and the round clears; a let go by a rest is no release
    -- (roundMouse), and the pin only springs back. Lifted past the band it jams: the
    -- one fail, and the survivor resets the pins set before during the hold. The lift is h.lift,
    -- written by step alone; h.t is only where the pointer holds the pin's column. The door's
    -- pick is the same game (DoorPick.lua, route "pick"). The goal line follows the held pin
    -- (`goal`: ready, lift, loose, stiff, release), and roundPickOnLine is "release" in play: the
    -- binding pin in the band, the moment ScenePick lights the line to let go on.
    -- ScenePick.lua and tools/dms-ui-art.py draw it: a pin's column runs colTop..colBot at its x,
    -- `travel` art px of lift is a lift of 1, and `line` of it puts the key pin's top on the
    -- shear line. The ghost lifts each pin in its turn (`demoTurn` s) to `demoLift` of `feelAt`,
    -- where a binding pin and a loose one rise alike: how, never the order. Its game (g.demo,
    -- roundDemoStep) holds the lift there whatever the frame, so it never marks or ticks a pin.
    -- On the arrows and the stick the pointer moves at the def's `pace`: the pins stand `dx` apart,
    -- and a faster hand a reaction late swings past the one it aims for and back.
    M.PICK = { cx = 600, dx = 48, colTop = 120, colBot = 252, grip = 24, travel = 50, line = 0.6, loose = 1.6,
               fall = 3.0, notch = 0.12, slide = 900, feelLeast = 0.25, demoTurn = 1.6,
               demoLift = 0.8 }
    --- The unset pin nearest the pointer's x, or nil once all are set.
    local function pickNearest(g, x)
        local best, bestD
        for _, h in ipairs(g.handles) do
            if not h.set then
                local d = math.abs(h.from[1] - x)
                if bestD == nil or d < bestD then best, bestD = h, d end
            end
        end
        return best
    end
    --- Is `h` the binding pin with its lift in the gold band: let go now, it sets.
    local function onLine(h, r) return h.pin == r.binding and h.lift >= r.lo and h.lift <= r.hi end
    --- Is the pin held the binding one, in the band: the moment to let go.
    function M.roundPickOnLine(g)
        for _, h in ipairs(g.handles) do
            if h.held then return onLine(h, g.r) end
        end
        return false
    end
    --- The pin the pick sits under now, or nil while it slides between two.
    function M.roundPickUnder(g)
        for _, h in ipairs(g.handles) do
            if h.from[1] == g.pickX then return h end
        end
        return nil
    end
    KINDS.pick = {
        init = function(g)
            local n = g.before + g.rounds
            g.pinCount, g.order, g.tried = n, {}, {}
            for i = 1, n do g.order[i] = i end
            for i = n, 2, -1 do
                local j = math.floor(rand(g) * i) + 1
                g.order[i], g.order[j] = g.order[j], g.order[i]
            end
            g.pickX = M.PICK.cx + (1 - (n + 1) / 2) * M.PICK.dx
        end,
        deal = function(g)
            local P, d = M.PICK, g.def
            local n, place = g.pinCount, g.before + g.index
            local half = d.half * g.ease
            local lo = P.line - half
            g.r = { place = place, binding = g.order[place], lo = lo, hi = P.line + half, stiff = d.stiff,
                    feelAt = clamp(lo - d.feel * g.ease, P.feelLeast, lo) }
            g.tried[place] = g.tried[place] or {}
            local setPin = {}
            for i = 1, place - 1 do setPin[g.order[i]] = true end
            g.handles = {}
            for pin = 1, n do
                local x = P.cx + (pin - (n + 1) / 2) * P.dx
                local h = { id = "pin" .. pin, pin = pin, kind = "track", from = { x, P.colTop }, to = { x, P.colBot },
                            t = 0.5, lift = 0, r = P.grip }
                if setPin[pin] then h.grab, h.set = false, true end
                g.handles[pin] = h
            end
        end,
        step = function(g, dt)
            local r, P = g.r, M.PICK
            local held
            for _, h in ipairs(g.handles) do if h.held then held = h end end
            -- The pick slides under the pin held, else under the one the pointer is nearest.
            local want = held or pickNearest(g, g.px)
            if want ~= nil then
                local d = want.from[1] - g.pickX
                local most = P.slide * dt
                g.pickX = math.abs(d) <= most and want.from[1] or g.pickX + (d > 0 and most or -most)
            end
            local span = P.colBot - P.colTop
            for _, h in ipairs(g.handles) do
                -- A pin is taken anywhere up its column: its grip waits at the pointer's height.
                if not h.held then h.t = clamp((g.py - P.colTop) / span, 0, 1) end
                if not h.set then
                    local released = h.released
                    h.released = nil
                    if h.held then
                        if g.pickX == h.from[1] then
                            local binds = h.pin == r.binding
                            if binds and h.lift >= r.feelAt then
                                h.lift = h.lift + r.stiff * dt
                            else
                                h.lift = math.min(1, h.lift + P.loose * dt)
                                -- The binding pin turns stiff where it is felt, within the step.
                                if binds and h.lift > r.feelAt then
                                    h.lift = r.feelAt + (h.lift - r.feelAt) / P.loose * r.stiff
                                end
                            end
                            if g.demo then h.lift = math.min(h.lift, r.feelAt * P.demoLift) end
                            if h.lift >= r.feelAt then
                                if binds then
                                    local notch = math.floor(h.lift / P.notch)
                                    if notch ~= h.notch then
                                        h.notch = notch
                                        emit(g, "feel")
                                    end
                                else
                                    g.tried[r.place][h.pin] = true
                                end
                            end
                            if binds and h.lift > r.hi then
                                g.reason = "pick_over"
                                emit(g, "drop")
                                return "fail"
                            end
                        end
                    elseif released and onLine(h, r) then
                        h.set, h.grab, h.lift = true, false, 0
                        return "clear"
                    else
                        h.lift = math.max(0, h.lift - P.fall * dt)
                        if h.lift < r.feelAt then h.notch = nil end
                    end
                end
            end
        end,
        -- The player's own let go, judged on the next step.
        release = function(_, h) h.released = true end,
        -- Nothing held: press a pin. Held under where it is felt: keep lifting. Past it, a loose
        -- pin: try another; the binding one stiff under the band: let go on the line; in it: now.
        goal = function(g)
            local r = g.r
            for _, h in ipairs(g.handles) do
                if h.held then
                    if onLine(h, r) then return "release" end
                    if h.lift < r.feelAt then return "lift" end
                    return h.pin == r.binding and "stiff" or "loose"
                end
            end
            return "ready"
        end,
        -- The unset pin whose column is under (x, y): within a grip of its x, anywhere from the
        -- picture's top down to a grip under its foot. Judged on the pointer, not the grip, which
        -- follows the pointer only as the round steps.
        under = function(g, x, y)
            local P = M.PICK
            if y < 0 or y > P.colBot + P.grip then return nil end
            local best, bestD
            for _, h in ipairs(g.handles) do
                local d = math.abs(h.from[1] - x)
                if not h.set and d <= P.grip and (bestD == nil or d < bestD) then best, bestD = h, d end
            end
            return best
        end,
        -- Every pin not yet set waits to be tried.
        lit = function(g)
            local out = {}
            for _, h in ipairs(g.handles) do if not h.set then out[#out + 1] = h end end
            return out
        end,
        aim = function(g) return g.handles[g.r.binding] end,
        -- Held until the lift reaches the band, so a hand a reaction late lets go inside it; a hand
        -- on any other pin lets it go.
        auto = function(g)
            local h = g.handles[g.r.binding]
            local x, y = gripOf(h)
            return x, y, h.held and h.lift < g.r.lo
        end,
        -- Each unset pin in its turn, lifted short of where a binding pin is felt and let go:
        -- below feelAt every pin rises alike, so the ghost shows how and never which pin binds.
        demo = function(g)
            local P, r = M.PICK, g.r
            local open = {}
            for _, h in ipairs(g.handles) do if not h.set then open[#open + 1] = h end end
            if #open == 0 then return nil end
            local turn = math.floor(g.t / P.demoTurn)
            local h = open[turn % #open + 1]
            local into = g.t - turn * P.demoTurn
            local x, y = gripOf(h)
            if into > P.demoTurn * 0.5 then return x, y, false end
            if g.grab == nil then return M.roundReach(g, h) end
            return x, y, h.held and h.lift < r.feelAt * P.demoLift
        end,
    }

    -- BATTERY: the keypad's battery compartment is open, its cover off. Round 1 (place 1): the
    -- dead cell is dragged out of its seat and let go clear of the compartment; it settles on the
    -- panel at `aside`, gliding there, hands off, and the round clears as it lands. Round 2: the
    -- new cell, lying on the panel the right way round, is dragged into the seat and let go
    -- there: its - end on the spring, its + end on the + plate. A cell let go anywhere else
    -- glides back where it lay (the dead one into its seat, the new one to its place), `glide`
    -- px a second. Nothing fails: the round only asks for the drag.
    -- tools/dms-ui-art.py: the cell is centred on its seat, home or aside spot; `half` is the
    -- cell's half size, `bay` the compartment's half size about the seat. Out means the whole
    -- cell is clear of the compartment; in means let go within `catch` of the seat.
    M.BATTERY = { seat = { 400, 150 }, home = { 560, 316 }, aside = { 300, 316 }, half = { 116, 40 },
                  bay = { 148, 58 }, grip = 44, catch = 48, glide = 1400 }
    --- Is the cell at (x, y) wholly clear of the compartment.
    local function batteryClear(x, y)
        local B = M.BATTERY
        return math.abs(x - B.seat[1]) >= B.bay[1] + B.half[1] or math.abs(y - B.seat[2]) >= B.bay[2] + B.half[2]
    end
    KINDS.battery = {
        deal = function(g)
            local B = M.BATTERY
            local out = g.before + g.index <= 1
            local dead = { id = "dead", kind = "free", r = B.grip, x = B.seat[1], y = B.seat[2] }
            local fresh = { id = "fresh", kind = "free", r = B.grip, x = B.home[1], y = B.home[2] }
            if out then
                dead.active, dead.rest, fresh.grab = true, B.seat, false
            else
                dead.x, dead.y, dead.grab = B.aside[1], B.aside[2], false
                fresh.active, fresh.rest = true, B.home
            end
            g.r = { stage = out and "out" or "seat", settling = false }
            g.handles = { dead, fresh }
        end,
        step = function(g, dt)
            local B, r = M.BATTERY, g.r
            local out = r.stage == "out"
            local h = g.handles[out and 1 or 2]
            local released = h.released
            h.released = nil
            if released then
                if out and batteryClear(h.x, h.y) then
                    h.rest, h.grab, r.settling = B.aside, false, true
                elseif not out and math.sqrt((h.x - B.seat[1]) ^ 2 + (h.y - B.seat[2]) ^ 2) <= B.catch then
                    h.x, h.y, h.seated = B.seat[1], B.seat[2], true
                    return "clear"
                else
                    emit(g, "drop")
                end
            end
            if h.held then return end
            local dx, dy = h.rest[1] - h.x, h.rest[2] - h.y
            local d = math.sqrt(dx * dx + dy * dy)
            local most = B.glide * dt
            if d <= most then
                h.x, h.y = h.rest[1], h.rest[2]
                if r.settling then return "clear" end
            else
                h.x, h.y = h.x + dx / d * most, h.y + dy / d * most
            end
        end,
        -- The player's own let go, judged on the next step; a rest's lets the cell glide back.
        release = function(_, h) h.released = true end,
        -- Nothing to take while the dead cell settles.
        lit = function(g)
            if g.r.settling then return {} end
            return { g.handles[g.r.stage == "out" and 1 or 2] }
        end,
        wait = function(g) return g.r.settling end,
        -- Toward the cell's spot, let go as soon as it would stay: the dead cell clear of the
        -- compartment, the new one well inside the catch.
        auto = function(g)
            local B = M.BATTERY
            if g.r.stage == "out" then
                local h = g.handles[1]
                return B.aside[1], B.aside[2], not batteryClear(h.x, h.y)
            end
            local h = g.handles[2]
            return B.seat[1], B.seat[2], math.sqrt((h.x - B.seat[1]) ^ 2 + (h.y - B.seat[2]) ^ 2) > B.catch / 2
        end,
        goal = function(g) return g.r.stage end,
    }

    -- KEY: one round, one press. The key is pushed into the keyway (its bow dragged right) until
    -- it seats; the hand keeps it and drags on down to turn it a quarter (the turn shown face on
    -- at `face`, a0 to a1). A lock that sticks (d.stick, less likely the easier) catches the turn
    -- at `stuckAt`: turned on past it by `force` it is forced and the round fails; worked back
    -- and forth `need` times it frees.
    M.KEY = { from = { 190, 214 }, to = { 330, 214 }, turnTo = { 330, 324 }, face = { 690, 210 }, a0 = math.rad(-90),
              a1 = math.rad(0), grip = 34, seat = 0.98, done = 0.95, back = 0.12, slide = 1.5, stiff = 22 }
    KINDS.key = {
        deal = function(g)
            local K, d = M.KEY, g.def
            g.r = { stage = "push", stuck = rand(g) < clamp(d.stick * (2 - g.ease), 0, 1),
                    stuckAt = between(g, { 0.3, 0.5 }), force = d.force * g.ease, need = d.need, wiggles = 0 }
            g.handles = {
                { id = "key", kind = "track", from = K.from, to = K.to, t = 0, r = K.grip, active = true },
                { id = "bow", kind = "track", from = K.to, to = K.turnTo, t = 0, r = K.grip, grab = false },
            }
        end,
        step = function(g, dt)
            local r, K = g.r, M.KEY
            local key, bow = g.handles[1], g.handles[2]
            if r.stage == "push" then
                if key.held and key.t >= K.seat then
                    key.t, key.grab, key.active = 1, false, false
                    bow.grab, bow.active = nil, true
                    r.stage = "turn"
                    -- Seated: the same hold turns it now.
                    key.held, bow.held, g.grab = false, true, bow.id
                    hold(bow, g.px, g.py)
                    emit(g, "tap")
                elseif not key.held then
                    key.t = math.max(0, key.t - K.slide * dt)
                end
                return
            end
            if not bow.held then return end
            if r.stuck then
                if bow.t > r.stuckAt + r.force then
                    g.reason = "key_forced"
                    return "fail"
                end
                if bow.t >= r.stuckAt - 0.03 then r.armed, r.caught = true, true end
                if r.armed and bow.t <= r.stuckAt - K.back then
                    r.armed, r.wiggles = false, r.wiggles + 1
                    emit(g, "tap")
                    if r.wiggles >= r.need then r.stuck = false end
                end
                return
            end
            if bow.t >= K.done then return "clear" end
        end,
        auto = function(g)
            local r, K = g.r, M.KEY
            if r.stage == "push" then
                local x, y = trackAt(g.handles[1], 1)
                return x, y, true
            end
            local bow = g.handles[2]
            local want = 1
            if r.stuck then
                if bow.t <= r.stuckAt - K.back - 0.02 then r.autoUp = true end
                if bow.t >= r.stuckAt - 0.01 then r.autoUp = false end
                want = r.autoUp and r.stuckAt or r.stuckAt - K.back - 0.04
            end
            local x, y = trackAt(bow, want)
            return x, y, true
        end,
        -- On the arrows and the stick a stuck lock is felt: from where it catches the bow turns at
        -- `stiff` px a second, so a hand a reaction late stops before it forces it.
        pace = function(g)
            local r, bow = g.r, g.handles[2]
            if r.stage == "turn" and r.stuck and bow.t >= r.stuckAt - M.KEY.back then return M.KEY.stiff end
            return M.ROUND_NUDGE_SPEED
        end,
        goal = function(g)
            if g.r.stage == "push" then return "push" end
            return (g.r.stuck and g.r.caught) and "stuck" or "turn"
        end,
    }

    --- How deep the whole job is, 0 .. 1: what earlier sessions did and this one's bar.
    function M.roundDepth(g)
        local saved = g.saved or 0
        return clamp(saved + (1 - saved) * M.roundShare(g), 0, 1)
    end

    --- The point of `h`'s spin `ahead` radians on from where it is.
    local function spinAt(h, ahead)
        local a = h.a + ahead
        return h.pivot[1] + h.len * math.cos(a), h.pivot[2] + h.len * math.sin(a)
    end

    -- SMASH: a crate's hasp knocked off with a sledge, one blow a round. The sledge's butt rests on
    -- the floor and its head on the hasp; its handle is drawn back up along its arc, and the
    -- height it is let go at is the blow's power: in the green band (lo .. hi, dealt each round)
    -- it swings down onto the hasp, short of it the head bounces off, past it the blow glances off
    -- the hasp onto the lid in front of it. Let go under `dead` it is only put down. The blow is the player's
    -- own release (release); a rest or a closed window lets go of it unswung, and it is put down.
    -- Ease: a wider band. On a pad or the keys A, Space or the stick (Down) held draws it back
    -- `pull` a second, and letting go of them all releases (nudge).
    -- tools/dms-ui-art.py: the sledge is Game/Smash_Sledge, turned about its butt at `pivot` on
    -- the floor; at a0 its head rests on the hasp's knuckle, at a1 it is drawn all the way back;
    -- a blow too hard skids it `miss` px right along the floor, the head onto the lid at `missAt`.
    M.SMASH = { pivot = { 616, 370 }, len = 240, a0 = math.rad(-153), a1 = math.rad(-100), grip = 40, dead = 0.12,
                pull = 0.5, lower = 2.0, fall = 30, band = { 0.45, 0.75 }, miss = 57, missAt = math.rad(-154) }
    --- How broken the hasp is, by the blows landed over the whole job (the sessions before
    --- included): 0 whole, 1 and 2 knocked further askew, 3 torn away, only at the last blow.
    function M.roundSmashStage(g)
        local total = g.before + g.rounds
        local landed = g.finished and total or g.before + g.cleared
        if landed >= total then return 3 end
        return math.min(2, math.floor(3 * landed / total))
    end
    KINDS.smash = {
        deal = function(g)
            local S = M.SMASH
            local half = clamp(g.def.half * g.ease, 0.09, 0.15)
            local c = between(g, S.band)
            g.r = { lo = c - half, hi = c + half, swing = false, v = 0, pull = false }
            g.handles = { { id = "sledge", kind = "arc", pivot = { S.pivot[1], S.pivot[2] }, len = S.len, a0 = S.a0,
                            a1 = S.a1, t = 0, r = S.grip, active = true } }
        end,
        step = function(g, dt)
            local r, h, S = g.r, g.handles[1], M.SMASH
            if r.swing then
                r.v = r.v + S.fall * dt
                h.t = math.max(0, h.t - r.v * dt)
                if h.t > 0 then return end
                -- When and how the head came down, for the picture's impact (kept across deals).
                g.hitAt, g.hitHow = g.t, r.verdict
                if r.verdict == "good" then return "clear" end
                g.reason = r.verdict == "soft" and "smash_soft" or "smash_hard"
                return "fail"
            end
            if h.held then
                if r.pull then
                    h.t = math.min(1, h.t + S.pull * dt)
                    g.px, g.py = gripOf(h)
                end
            elseif h.t > 0 then
                h.t = math.max(0, h.t - S.lower * dt)
            end
            r.pull = false
        end,
        -- The player let go of the drawn sledge: it swings, judged by the height it left from.
        release = function(g, h)
            local r = g.r
            if r.swing or h.t < M.SMASH.dead then return end
            r.swing, r.v = true, 0
            r.verdict = h.t < r.lo and "soft" or (h.t > r.hi and "hard" or "good")
            h.grab = false
            emit(g, "swing")
        end,
        lit = function(g)
            if g.r.swing then return {} end
            return { g.handles[1] }
        end,
        wait = function(g) return g.r.swing end,
        auto = function(g)
            local r, h = g.r, g.handles[1]
            local c = (r.lo + r.hi) / 2
            if math.abs(h.t - c) <= (r.hi - r.lo) / 4 then return g.px, g.py, false end
            local x, y = arcAt(h, c)
            return x, y, true
        end,
        -- A, Space or the stick pushed down takes the sledge and draws it back while held; let go
        -- of them all, it is released as the mouse's button is.
        nudge = function(g, _, dy, down)
            if g.r.swing then return end
            if down or dy > 0 then
                if not g.down then
                    g.px, g.py = gripOf(g.handles[1])
                    M.roundMouse(g, g.px, g.py, true)
                end
                g.r.pull = g.grab ~= nil
            elseif g.down then
                M.roundMouse(g, g.px, g.py, false)
            end
        end,
        goal = function(g)
            if g.r.swing then return "swing" end
            return g.grab ~= nil and "draw" or "ready"
        end,
    }

    -- DRILL: an eggbeater drill boring into the door's edge, toward the lock behind the steel. The
    -- soft steel bores while the survivor works; each round is a hard layer, bored by turning the
    -- drill's wheel by its knob, clockwise. The knob follows the hand 1:1, but the bit turns with
    -- the wheel's flywheel: the hand's pace (at most `most` turns a second a step, so a pointer
    -- swept across the hub is no burst) drives it through `hand` seconds of give, and the flywheel
    -- follows that over `fly` seconds. So a jerky hand at a fair pace reads steady, it takes about
    -- a second to bring the wheel up to speed, and one odd frame never moves the needle much. The
    -- bit bores the flywheel's turns while the knob is held and its speed is inside the green
    -- band; slower or faster bores nothing; past `over` the bit skates and the round fails. Let
    -- go, the turns done stay and the wheel runs down. Each layer's turns are dealt once
    -- (`turns`, more by `deep` the deeper the layer lies in the whole job, fewer for an easier
    -- hand), at most `fit` of its segment's time at the band's pace, so a layer always fits.
    -- The drill rides forward as the bore deepens: its wheel's centre is the knob's pivot, set at
    -- each deal (the bar never moves in a round). The whole job's `travel` brings its rim to the
    -- steel's skin and no further, so at any depth, played or worked, no part of the drill is in
    -- the steel, and its tip ends in the lock's case (tools/dms-ui-art.py --check).
    M.DRILL = { pivot = { 250, 210 }, travel = 162, len = 78, grip = 34, face = 520, reach = 270, hand = 0.25,
                fly = 0.7, most = 5 }
    local function drillPivot(g)
        local D = M.DRILL
        return D.pivot[1] + D.travel * M.roundDepth(g), D.pivot[2]
    end
    M.roundDrillPivot = drillPivot
    --- How far the drill's flywheel `v` comes toward `to` over `dt` seconds of a `tau` lag.
    local function drillEase(v, to, dt, tau) return v + (to - v) * (1 - math.exp(-dt / tau)) end
    KINDS.drill = {
        init = function(g)
            g.crankA = math.rad(-90)
            -- Every layer's turns, dealt once, so a layer dealt again after a skate is the same.
            local d, saved = g.def, g.saved or 0
            local most = math.max(1, d.speed * d.fit * g.seconds / g.rounds)
            g.needs = {}
            for i = 1, g.rounds do
                local depth = saved + (1 - saved) * (i - 1) / g.rounds
                g.needs[i] = clamp(between(g, d.turns) * (1 + d.deep * depth) / math.sqrt(g.ease), 1, most)
            end
        end,
        deal = function(g)
            local d, D = g.def, M.DRILL
            g.r = { done = 0, need = g.needs[g.index], speed = 0, hand = 0, last = 0, lo = d.speed - d.half * g.ease,
                    hi = d.speed + d.half * g.ease, whole = 0 }
            g.r.over = g.r.hi + d.over * g.ease
            g.handles = { { id = "crank", kind = "spin", pivot = { drillPivot(g) }, len = D.len, a = g.crankA, turned = 0,
                            r = D.grip, active = true } }
        end,
        step = function(g, dt)
            local r, h, D = g.r, g.handles[1], M.DRILL
            local turn = (h.turned - r.last) / (2 * math.pi)
            r.last = h.turned
            g.crankA = h.a
            if g.hitch then return end
            local pace = (h.held and dt > 0) and clamp(turn / dt, -D.most, D.most) or 0
            r.hand = drillEase(r.hand, pace, dt, D.hand)
            r.speed = drillEase(r.speed, r.hand, dt, D.fly)
            if not h.held then
                r.autoA = nil
                return
            end
            -- The perfect hand's pace: a lead it may build up when it lags, so a late hand keeps it.
            -- Never pulled up to the knob: a hand past it would set its own pace, faster each frame.
            r.autoA = math.min(h.a + 1.5, (r.autoA or h.a) + 2 * math.pi * g.def.speed * dt)
            if r.speed > r.over then
                g.reason = "drill_fast"
                emit(g, "skid")
                return "fail"
            end
            if r.speed >= r.lo and r.speed <= r.hi then
                r.done = r.done + r.speed * dt
                if r.done >= r.need then return "clear" end
                if math.floor(r.done) > r.whole then
                    r.whole = math.floor(r.done)
                    emit(g, "chatter")
                end
            end
        end,
        auto = function(g)
            local h = g.handles[1]
            local x, y = spinAt(h, math.max(0, (g.r.autoA or h.a) - h.a))
            return x, y, true
        end,
    }

    -- JIMMY: the lockbox's latch from above, a screwdriver slipped into the gap at its seam, one
    -- notch of the latch's tongue a round. The gap opens and closes by itself: shut, it opens to
    -- a peak, stays there `trip` + `hold` seconds and shuts again, then waits; `trip` is a hand's
    -- way back to the handle, its press and its push in, which no ease takes off. It is green while it is at
    -- least `clear` px wide, the blade's width with room to spare; an opening too narrow for the
    -- blade (a tease) stays red all through. The screwdriver's handle is pushed up 1:1 along its
    -- track: its tip crossing the gap's mouth while red skids (the round fails, the blade stopped
    -- at the mouth); while green the blade is in, and from then on it holds the gap open. Pushed
    -- on, its tip meets the tongue's bevel and shoves it back; at the track's end the tongue is a
    -- notch back and the round clears. Let go, the blade slides back out. Ease: openings held
    -- longer, coming sooner, fewer of them teases. On a pad or the keys a press (A, Space) or the
    -- stick pushed up thrusts the blade all the way in on its own (nudge).
    -- tools/dms-ui-art.py: the lid's plate ends at `face` (the gap's left side, fixed), the
    -- body's plate (Game/Jimmy_Jamb) beyond the gap; both end at the mouth. The blade runs up x
    -- `face` + `clear` / 2, its tip `reach` px over the handle's grip, from `rest` to the
    -- tongue: the bevel meets the tip at `hit` with the tongue thrown out and `throw` px further
    -- up with it all the way back, a notch of that a round. `arrow`, x, y, w, h: the up arrow
    -- SceneJimmy draws right of the handle, clear of the blade and its ring.
    M.JIMMY = { face = 360, mouth = 210, clear = 16, shut = 4, rest = 220, hit = 188, throw = 48, reach = 119,
                grip = 36, fall = 2.5, lead = 0.4, arrow = { 424, 236, 40, 92 }, settle = 60 }
    --- The notches the tongue backs over the session, a round each (Rounds.roundJimmyBack).
    local function jimmyStep(g) return M.JIMMY.throw / math.max(1, g.notches) end
    --- The blade's tip, its y on the picture.
    local function jimmyTip(g)
        local h = g.handles[1]
        local _, y = trackAt(h, h.t)
        return y - M.JIMMY.reach
    end
    M.roundJimmyTip = jimmyTip
    --- How wide the gap is drawn: the blade in it holds it at least `clear` open.
    function M.roundJimmyGap(g)
        local r = g.r
        if r.shown ~= nil then return r.shown end
        if r.inside then return math.max(r.gap, M.JIMMY.clear) end
        return r.gap
    end
    --- How far the tongue is back, px: the notches thrown before, and the bevel the tip pushes now.
    function M.roundJimmyBack(g)
        if g.finished then return M.JIMMY.throw end
        local step = jimmyStep(g)
        local before = step * (g.before + g.index - 1)
        local r = g.r
        if r == nil or not r.inside then return before end
        local contact = M.JIMMY.hit - before
        return before + clamp(contact - jimmyTip(g), 0, step)
    end
    --- The gap's width `at` seconds into the opening `r` describes (negative: still waiting).
    local function jimmyGapAt(r, at)
        local J = M.JIMMY
        if at <= 0 then return J.shut end
        if at < r.rise then return lerp(J.shut, r.peak, at / r.rise) end
        at = at - r.rise
        if at <= r.hold then return r.peak end
        at = at - r.hold
        if at < r.rise then return lerp(r.peak, J.shut, at / r.rise) end
        return J.shut
    end
    --- The next opening, after its wait: a tease (never two in a row) or one the blade fits.
    local function jimmyOpening(g, wait)
        local d, r = g.def, g.r
        local tease = not r.teased and rand(g) < clamp(d.tease / g.ease, 0, 0.6)
        r.teased = tease
        r.peak = between(g, tease and d.narrow or d.peak)
        r.hold = tease and d.hold or d.trip + d.hold * g.ease
        r.at = -(wait or between(g, d.wait) / g.ease)
    end
    --- Seconds the gap stays green from now: none while it is red.
    function M.roundJimmyGreenLeft(g)
        local r, J = g.r, M.JIMMY
        if r.gap < J.clear then return 0 end
        local close = r.rise * 2 + r.hold - r.rise * (J.clear - J.shut) / (r.peak - J.shut)
        return math.max(0, close - r.at)
    end
    --- Whether the perfect player goes for the blade now: once green long enough to get in, and
    --- then without turning back (r.autoGo, until the gap is red with the blade out), so a hand
    --- that does this a reaction late still goes in on green.
    local function jimmyGo(g)
        local r = g.r
        local left = M.roundJimmyGreenLeft(g)
        if left >= M.JIMMY.lead then
            r.autoGo = true
        elseif left <= 0 and not r.inside then
            r.autoGo = false
        end
        return r.inside or r.autoGo
    end
    KINDS.jimmy = {
        init = function(g) g.notches = g.before + g.rounds end,
        deal = function(g)
            local J, d = M.JIMMY, g.def
            local k = g.before + g.index
            local top = J.hit - jimmyStep(g) * k
            -- The last round's blade and gap, where they were: the blade slides back out and the
            -- gap eases shut from there, never in one frame.
            local was = g.handles ~= nil and g.handles[1] or nil
            local wasTip = was ~= nil and jimmyTip(g) or nil
            local wasGap = g.r ~= nil and M.roundJimmyGap(g) or J.shut
            g.r = { gap = J.shut, rise = d.rise, inside = false, entry = (J.rest - J.mouth) / (J.rest - top),
                    shown = wasGap }
            jimmyOpening(g, between(g, d.first))
            local x = J.face + J.clear / 2
            local h = { id = "blade", kind = "track", from = { x, J.rest + J.reach }, to = { x, top + J.reach },
                        t = 0, r = J.grip, active = true }
            if wasTip ~= nil and wasTip < J.rest then
                h.t = clamp((J.rest - wasTip) / (J.rest - top), 0, 1)
                h.grab, g.r.withdraw = false, true
            end
            g.handles = { h }
        end,
        step = function(g, dt)
            local r, h, J = g.r, g.handles[1], M.JIMMY
            if not h.held then h.t = math.max(0, h.t - J.fall * dt) end
            local tip = jimmyTip(g)
            -- The last round's blade on its way out: nothing is judged and it cannot be taken
            -- until it is back at rest.
            if r.withdraw then
                if h.t <= 0 then r.withdraw, h.grab = nil, nil end
            elseif r.inside then
                if tip >= J.mouth then r.inside = false end
            elseif tip < J.mouth then
                -- Judged on the gap as the player saw it last, before it moves on.
                if r.gap < J.clear then
                    h.t = r.entry
                    g.reason = "jimmy_skid"
                    return "fail"
                end
                r.inside = true
            end
            if r.inside and h.t >= 1 - 1e-6 then return "clear" end
            r.at = r.at + dt
            if r.at > r.rise * 2 + r.hold then jimmyOpening(g) end
            r.gap = jimmyGapAt(r, r.at)
            -- Only from the last round's gap: it eases to the real one at `settle` px a second, then
            -- the gap drawn is the real one again, which the timing is judged on.
            if r.shown ~= nil then
                local want = (r.inside or (r.withdraw and tip < J.mouth)) and math.max(r.gap, J.clear) or r.gap
                r.shown = r.shown + clamp(want - r.shown, -J.settle * dt, J.settle * dt)
                if math.abs(r.shown - want) < 1e-3 then r.shown = nil end
            end
        end,
        -- The pointer over the handle, hands off, until the gap is green long enough to get in;
        -- then the blade taken and pushed all the way. A press on the keys or a pad thrusts it, so
        -- only a green asks for one.
        wait = function(g) return not jimmyGo(g) end,
        auto = function(g)
            if not jimmyGo(g) then return g.px, g.py, false end
            local x, y = trackAt(g.handles[1], 1)
            return x, y, true
        end,
        -- A press, or the stick pushed up, thrusts the blade all the way in; held into the next
        -- deal it takes nothing (roundMouse takes on a press only).
        nudge = function(g, _, dy, down)
            local h = g.handles[1]
            local want = down or dy < 0
            if want then
                if not g.down then
                    g.px, g.py = gripOf(h)
                    M.roundMouse(g, g.px, g.py, true)
                end
                local x, y = trackAt(h, 1)
                M.roundMouse(g, x, y, true)
            elseif not want and g.down then
                M.roundMouse(g, g.px, g.py, false)
            end
        end,
        goal = function(g)
            if g.grab == nil then return "ready" end
            if g.r.inside or g.r.gap >= M.JIMMY.clear then return "push" end
            return "wait"
        end,
    }

    -- TORCH: the door's panel cut out along its chalk line, a stretch of it a round, clockwise
    -- round the panel from its top left. The torch's tip is taken at the cut's head and held
    -- there until the steel glows (`heat` seconds); then the cut follows the tip along the line
    -- at the flame's `speed`. Off the line by more than `lane` while it cuts, the flame gouges
    -- the door and the round fails; more than `lead` along it ahead of the cut, the flame skips
    -- off cold steel and it fails too fast. Let go, the cut stays and the steel must glow again.
    M.TORCH = { box = { 230, 90, 570, 310 }, sample = 8, wobble = 5, grip = 30, speed = 130 }
    local function seamOf(g)
        local T = M.TORCH
        local x0, y0, x1, y1 = T.box[1], T.box[2], T.box[3], T.box[4]
        local corners = { { x0, y0 }, { x1, y0 }, { x1, y1 }, { x0, y1 }, { x0, y0 } }
        local pts, cum = {}, {}
        local total = 2 * ((x1 - x0) + (y1 - y0))
        local ph1, ph2 = g.seamPh[1], g.seamPh[2]
        local run = 0
        for i = 1, 4 do
            local a, b = corners[i], corners[i + 1]
            local len = math.abs(b[1] - a[1]) + math.abs(b[2] - a[2])
            local nx, ny = (b[2] - a[2]) / len, -(b[1] - a[1]) / len
            local n = math.floor(len / T.sample)
            for k = (i == 1 and 0 or 1), n do
                local t = k / n
                local s = (run + t * len) / total
                -- The hand's wobble, none at the corners so the outline closes.
                local w = T.wobble * math.sin(math.pi * t) * (math.sin(2 * math.pi * (3 * s + ph1))
                    + 0.6 * math.sin(2 * math.pi * (7 * s + ph2)))
                pts[#pts + 1] = { lerp(a[1], b[1], t) + nx * w, lerp(a[2], b[2], t) + ny * w }
            end
            run = run + len
        end
        cum[1] = 0
        for i = 2, #pts do
            cum[i] = cum[i - 1] + math.sqrt((pts[i][1] - pts[i - 1][1]) ^ 2 + (pts[i][2] - pts[i - 1][2]) ^ 2)
        end
        return { pts = pts, cum = cum, len = cum[#cum] }
    end

    --- The point `at` px along the seam.
    local function seamPoint(seam, at)
        local pts, cum = seam.pts, seam.cum
        at = clamp(at, 0, seam.len)
        for i = 2, #pts do
            if cum[i] >= at then
                local t = (at - cum[i - 1]) / math.max(1e-9, cum[i] - cum[i - 1])
                return lerp(pts[i - 1][1], pts[i][1], t), lerp(pts[i - 1][2], pts[i][2], t)
            end
        end
        return pts[#pts][1], pts[#pts][2]
    end
    M.roundSeamPoint = seamPoint

    --- The nearest point to (x, y) on the seam between `from` and `to` px: how far along, how far off.
    local function seamNearest(seam, x, y, from, to)
        local pts, cum = seam.pts, seam.cum
        local bestAt, bestD = from, math.huge
        for i = 2, #pts do
            if cum[i - 1] > to then break end
            if cum[i] >= from then
                local ax, ay, bx, by = pts[i - 1][1], pts[i - 1][2], pts[i][1], pts[i][2]
                local vx, vy = bx - ax, by - ay
                local len2 = vx * vx + vy * vy
                local t = len2 > 0 and clamp(((x - ax) * vx + (y - ay) * vy) / len2, 0, 1) or 0
                local seg = cum[i] - cum[i - 1]
                local at = clamp(cum[i - 1] + t * seg, from, to)
                -- The point on this segment itself: a scan of the whole seam per segment is n squared.
                local u = clamp((at - cum[i - 1]) / math.max(1e-9, seg), 0, 1)
                local px, py = lerp(ax, bx, u), lerp(ay, by, u)
                local d = math.sqrt((x - px) ^ 2 + (y - py) ^ 2)
                if d < bestD then bestAt, bestD = at, d end
            end
        end
        return bestAt, bestD
    end

    KINDS.torch = {
        init = function(g)
            g.seamPh = { rand(g), rand(g) }
            g.seam = seamOf(g)
        end,
        deal = function(g)
            local d, seam = g.def, g.seam
            local total, place = g.before + g.rounds, g.before + g.index
            local from, to = seam.len * (place - 1) / total, seam.len * place / total
            g.r = { from = from, to = to, cut = from, heat = 0, hot = false, lane = d.lane * g.ease,
                    lead = d.lead * g.ease, heatT = d.heat / g.ease }
            local hx, hy = seamPoint(seam, from)
            g.handles = { { id = "torch", kind = "free", x = hx, y = hy, r = M.TORCH.grip, active = true } }
        end,
        step = function(g, dt)
            local r, h, seam = g.r, g.handles[1], g.seam
            local hx, hy = seamPoint(seam, r.cut)
            if not h.held then
                r.hot, r.heat, h.rail = false, 0, nil
                h.x, h.y = hx, hy
                return
            end
            if not r.hot then
                if math.sqrt((h.x - hx) ^ 2 + (h.y - hy) ^ 2) <= r.lane then
                    r.heat = r.heat + dt / r.heatT
                    if r.heat >= 1 then
                        r.hot, r.heat = true, 1
                        emit(g, "glow")
                    end
                else
                    r.heat = 0
                end
                return
            end
            local at, off = seamNearest(seam, h.x, h.y, r.cut, r.to)
            if off > r.lane then
                g.reason = "torch_off"
                emit(g, "skid")
                return "fail"
            end
            -- A hitch hides how long the flame burnt, so the cut takes the hand and no lead is judged.
            local most = g.hitch and math.huge or M.TORCH.speed * dt
            if at > r.cut then r.cut = math.min(at, r.cut + most) end
            if at - r.cut > r.lead then
                g.reason = "torch_fast"
                emit(g, "skid")
                return "fail"
            end
            if r.cut >= r.to - 0.5 then return "clear" end
        end,
        auto = function(g)
            local r = g.r
            if not r.hot then
                local x, y = seamPoint(g.seam, r.cut)
                return x, y, true
            end
            local x, y = seamPoint(g.seam, math.min(r.to, r.cut + 16))
            return x, y, true
        end,
        -- On the arrows and the stick the held tip rides the chalk line: the push along the line
        -- where the tip is moves it on or back, never off, and never back past the cut. Holding it
        -- still until the steel glows, and turning the push at each corner, stay the player's.
        nudge = function(g, dx, dy, down)
            local r, h, seam = g.r, g.handles[1], g.seam
            if not (down and h.held) then return M.roundNudgeFree(g, dx, dy, down) end
            local at = h.rail or r.cut
            local ax, ay = seamPoint(seam, at - 2)
            local bx, by = seamPoint(seam, at + 2)
            local len = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
            if len > 0 then at = at + (dx * (bx - ax) + dy * (by - ay)) / len end
            h.rail = clamp(at, r.cut, r.to)
            local x, y = seamPoint(seam, h.rail)
            M.roundMouse(g, x, y, true)
        end,
        goal = function(g)
            if g.grab == nil then return "ready" end
            return g.r.hot and "cut" or "heat"
        end,
    }

    -- MANIPULATE: the dial turned clockwise by its grip, 1:1, toward the contact, which sits on
    -- the printed number the session reveals: the authority hands that one digit over on the
    -- claim's answer (roundHear), and until it comes the round waits, its grip not to be taken.
    -- Every round of the session lands on that same number, at least `lead` radians on from
    -- where the dial stands, so on a turn of its own each time; the window narrows to `narrow`
    -- of itself by the last round. Within `feel` of the contact the stethoscope's meter rises;
    -- within `win` it clicks, and let go there the contact is found. Turned on past it, the round
    -- fails. The dial will not turn back: the hand that tries it holds it where it is. The ear
    -- (g.cue) widens or narrows both: a keen one hears the contact coming from further off and
    -- over a wider window. The dial sits on the door's middle, as on the safe in the world.
    -- tools/dms-ui-art.py: Dial/Face prints number p `p` tenths of a turn clockwise from its top,
    -- and SceneDial turns it by `a` - `top`, so number p stands under the index at `top` - p tenths
    -- of a turn (roundDialAt). It ticks on its ten printed numbers only, a `tick` apart, never its
    -- minor marks between them (user review 2026-11-29).
    M.DIAL = { pivot = { 400, 200 }, len = 84, grip = 32, top = -math.pi / 2, tick = 2 * math.pi / 10, fast = 170,
               slow = 14, hop = 0.95 }
    -- Short of the nearest contact (lead's 100 degrees) by more than the widest feel (24 x the
    -- keenest ear 1.5), so the ghost's meter never stirs.
    M.DIAL_DEMO_TURN = math.rad(25)
    --- The dial's angle, unwrapped to the nearest turn of none, with `digit` under the index.
    function M.roundDialAt(digit)
        return M.DIAL.top - digit * 2 * math.pi / 10
    end
    --- The printed number nearest the index with the dial at `a`.
    function M.roundDialNumber(a)
        local n = math.floor((M.DIAL.top - a) / (2 * math.pi / 10) + 0.5)
        return n - 10 * math.floor(n / 10)
    end
    -- What the stethoscope hears (roundDialHears): a hum up to `hum` within the feel, a mark's tap
    -- `tap` louder for `tapS` seconds as it passes, the contact's click full for `clickS`.
    M.DIAL_EAR = { hum = 0.6, tap = 0.3, tapS = 0.05, clickS = 0.15, floor = 0.04 }
    --- The stethoscope's level now, 0 .. 1, in step with the dial's sounds (its "turn" and
    --- "contact"), and whether the dial stands in the window to let go in.
    function M.roundDialHears(g)
        local r, E = g ~= nil and g.r or nil, M.DIAL_EAR
        if r == nil or r.target == nil or g.kind ~= "manipulate" then return 0, false end
        local playing = g.phase == "play" or g.phase == "ready"
        local near = playing and r.near or 0
        local level = E.floor + E.hum * near * near
        if r.tickAt ~= nil and g.t - r.tickAt < E.tapS then level = level + E.tap * (0.5 + 0.5 * near) end
        if r.clickAt ~= nil and g.t - r.clickAt < E.clickS then level = 1 end
        return clamp(level, 0, 1), playing and r.inWin == true
    end
    --- The digit the authority handed over, a whole 0 .. 9, else nil.
    local function dialDigit(v)
        v = M.finite(tonumber(v))
        if v == nil or v ~= math.floor(v) or v < 0 or v > 9 then return nil end
        return v
    end
    --- How far on from the dial's angle `a` the next contact on `digit` lies: clockwise, at least `lead`.
    local function dialAhead(a, digit, lead)
        local d = M.roundDialAt(digit) - a
        d = d - 2 * math.pi * math.floor(d / (2 * math.pi))
        if d < lead then d = d + 2 * math.pi end
        return d
    end
    KINDS.manipulate = {
        init = function(g) g.dialA = M.DIAL.top end,
        deal = function(g)
            local d, D = g.def, M.DIAL
            local last = math.max(1, g.rounds - 1)
            local narrow = lerp(1, d.narrow, clamp((g.index - 1) / last, 0, 1))
            g.r = { win = d.win * g.ease * math.sqrt(g.cue) * narrow, feel = d.feel * g.cue,
                    most = 0, near = 0, ticks = math.floor((g.dialA - D.top) / D.tick) }
            if g.digit ~= nil then g.r.target = dialAhead(g.dialA, g.digit, d.lead) end
            g.handles = { { id = "dial", kind = "spin", pivot = D.pivot, len = D.len, a = g.dialA, turned = 0,
                            r = D.grip, active = true, grab = g.digit ~= nil } }
        end,
        hear = function(g, digit)
            digit = dialDigit(digit)
            if digit == nil or g.digit ~= nil then return end
            g.digit = digit
            if not g.finished and g.r ~= nil and g.r.target == nil then KINDS.manipulate.deal(g) end
        end,
        wait = function(g) return g.r.target == nil end,
        lit = function(g)
            if g.r.target == nil then return {} end
            return { g.handles[1] }
        end,
        step = function(g)
            local r, h = g.r, g.handles[1]
            if r.target == nil then return end
            local released = h.released
            h.released = nil
            -- The dial stands where the pointer is, never behind its furthest: a pointer gone back
            -- must come round to the knob again before it turns on.
            local want = h.free or h.turned
            if want < r.most then
                h.a, h.turned = h.a + (r.most - h.turned), r.most
                r.backAt = g.t
            else
                h.a, h.turned = h.a + (want - h.turned), want
            end
            r.most = h.turned
            g.dialA = h.a
            local ticks = math.floor((h.a - M.DIAL.top) / M.DIAL.tick)
            if ticks > r.ticks then
                r.ticks, r.tickAt = ticks, g.t
                emit(g, "turn")
            end
            local off = h.turned - r.target
            r.near = clamp(1 - (r.target - h.turned) / r.feel, 0, 1)
            local inWin = math.abs(off) <= r.win
            r.inWin = inWin
            if inWin and not r.clicked then
                r.clicked, r.clickAt = true, g.t
                emit(g, "contact")
            end
            if released and inWin then return "clear" end
            if h.held and off > r.win then
                g.reason = "dial_past"
                return "fail"
            end
        end,
        auto = function(g)
            local r, h = g.r, g.handles[1]
            local left = r.target - h.turned
            if left <= r.win * 0.3 then
                local x, y = spinAt(h, 0)
                return x, y, false
            end
            -- A lead well ahead: every round is a turn of its own, which a hand a reaction late
            -- would otherwise take most of its segment over.
            local x, y = spinAt(h, math.min(left, 1.2))
            return x, y, true
        end,
        -- On the arrows and the stick the dial turns at `fast` px a second, slowing with the meter
        -- to `slow` at the contact: what the meter says, the hand feels, and a press let go a
        -- reaction late after the click still stops in the window.
        pace = function(g)
            local D = M.DIAL
            return lerp(D.fast, D.slow, g.r.near)
        end,
        -- A nudge moves the pointer at most `hop` of the window's width along the dial's rim: a
        -- long frame's pace x dt (a hitch, a slow machine) never jumps the dial over the window.
        nudge = function(g, dx, dy, down)
            local most = M.DIAL.hop * 2 * g.r.win * M.DIAL.len
            local d = math.sqrt(dx * dx + dy * dy)
            if d > most then dx, dy = dx / d * most, dy / d * most end
            M.roundNudgeFree(g, dx, dy, down)
        end,
        -- The player's own let go, judged on the next step; a rest's is no release (roundMouse).
        release = function(_, h) h.released = true end,
        -- The ghost turns the dial DIAL_DEMO_TURN from the round's start, lets go and stands back:
        -- the stop and the meter, still at rest, are the same whatever the contact.
        demo = function(g)
            local r, h = g.r, g.handles[1]
            if r.demoDone or r.target == nil then return nil end
            if g.grab == nil then return M.roundReach(g, h) end
            local stop = M.DIAL_DEMO_TURN
            if h.turned >= stop - 1e-3 then
                r.demoDone = true
                return nil
            end
            local x, y = spinAt(h, math.min(stop - h.turned, 0.5))
            return x, y, true
        end,
        goal = function(g)
            if g.r.target == nil then return "listen" end
            if g.grab == nil then return "ready" end
            return g.r.inWin and "release" or "play"
        end,
    }

    -- CUT: a footlocker's padlock, the near leg of its shackle bitten by bolt cutters, one bite a
    -- round: a session of two bites in, then through. The top handle is dragged down along its
    -- arc about the jaws' bolt toward the bottom one (t 0 open, 1 the jaws met). At `bite` the
    -- jaws meet the leg: from there the handle stiffens, going no further than the crunch lets it
    -- (roundCutStop), and the crunch fills while the hand pushes on at or past that stop, over
    -- `time` seconds, until the jaws meet: the round clears. Mid-crunch, the handle eased back
    -- more than `slack` short of the stop, or let go, fails: the jaws slip. Ease: a shorter
    -- crunch and more slack. On a pad or the keys, A or Space held (or the stick or the down
    -- arrow pushed) closes the handle at `squeeze` a second, over the nudge's dt.
    -- tools/dms-ui-art.py: Game/Cut_Handle is the top handle and the bottom jaw in one piece,
    -- turned about the bolt at `bolt`, its grip `len` out; the backdrop holds the bottom handle
    -- and the top jaw, the near leg standing through their mouth `mouth` px left of the bolt. At
    -- `bite` of the sweep the mouth is the leg's width. The padlock hangs on the picture's middle,
    -- as on the footlocker; `len` times the sweep is the grip's travel the play is tuned on (340 px
    -- over 21 degrees). What SceneCut draws beside the handle, x, y, w, h: the arrow and the
    -- crunch meter, both clear of the handle and its ring at every pose.
    M.CUT = { bolt = { 478, 228 }, len = 220, a0 = math.rad(-32.45), a1 = math.rad(0), grip = 44, bite = 0.6,
              squeeze = 1.6, reach = 250, mouth = 53, arrow = { 546, 16, 48, 120 }, meter = { 60, 30, 290, 12 } }
    --- Where the jaws let the handle go now: to the bite, and on through the crunch.
    local function cutStop(r) return M.CUT.bite + (1 - M.CUT.bite) * r.crunch end
    M.roundCutStop = cutStop
    local function cutSlip(g)
        g.reason = "cut_slipped"
        return "fail"
    end
    KINDS.cut = {
        deal = function(g)
            local d, C = g.def, M.CUT
            g.r = { crunch = 0, time = d.crunch / g.ease, slack = d.slack * g.ease }
            g.handles = { { id = "handle", kind = "arc", pivot = C.bolt, len = C.len, a0 = C.a0, a1 = C.a1, t = 0,
                            r = C.grip, active = true } }
        end,
        step = function(g, dt)
            local r, h = g.r, g.handles[1]
            if not h.held then return r.crunch > 0 and cutSlip(g) or nil end
            local stop = cutStop(r)
            if h.t >= stop then
                r.crunch = math.min(1, r.crunch + dt / r.time)
                if r.crunch >= 1 then
                    -- When it went through: the jaws spring open from then (SceneCut).
                    h.t, r.cutAt = 1, g.t
                    emit(g, "crunch")
                    return "clear"
                end
                h.t = math.min(h.t, cutStop(r))
            elseif r.crunch > 0 and h.t < stop - r.slack then
                return cutSlip(g)
            end
        end,
        auto = function(g)
            local C = M.CUT
            return C.bolt[1] + C.len * math.cos(C.a1), C.bolt[2] + C.len * math.sin(C.a1), true
        end,
        -- A or Space held, or the stick or the down arrow pushed, takes the handle and closes it
        -- at `squeeze` of its sweep a second; let go of all, it is let go.
        nudge = function(g, _, dy, down, dt)
            local h = g.handles[1]
            if not (dy > 0 or down) then
                if g.down then M.roundMouse(g, g.px, g.py, false) end
                return
            end
            if not g.down then
                g.px, g.py = gripOf(h)
                M.roundMouse(g, g.px, g.py, true)
            end
            if g.grab == nil then return end
            h.t = math.min(1, h.t + M.CUT.squeeze * dt)
            g.px, g.py = gripOf(h)
        end,
        goal = function(g)
            if g.r.crunch > 0 then return "crunch" end
            return g.grab ~= nil and "close" or "ready"
        end,
    }

    -- CLAW: the crate's lid nailed down, one nail drawn a round. The claw hammer is dealt hooked
    -- under the lit nail's head; its handle is rocked back along its arc about its fulcrum (t 0
    -- the nail flush, 1 drawn out), the nail rising on the claw. Off a stuck spot the hammer
    -- follows the hand; it never rocks forward again, so a nail let go keeps its height. At a
    -- stuck spot (dealt per nail: `at` and `len` of the sweep) the hammer holds back behind the
    -- hand and the strain climbs toward how far the hand pulls ahead of it, `hard` of the sweep
    -- (times the ease) reading full: at `rise` a second toward a harder pull, draining at `drain`
    -- toward an easier one or none. The nail creeps through only while pulled, the row's `creep`
    -- of the sweep a second times the strain up to `warn`; strained harder it binds, creeping
    -- slower until it stops at full (clawCreep). So a yank (a pull of twice full), or A held on
    -- through the warning, splits the board before it creeps through even the shortest spot, and
    -- a steady pull, under the warning, creeps as it always did. Ease: one stuck spot a nail
    -- instead of two,
    -- and more room to pull ahead before it strains.
    -- tools/dms-ui-art.py: the board's top at `board`; the nails from nails[1] to nails[2] along
    -- it; the hammer turns about its fulcrum, the middle of the curve its head rocks on, its claw's
    -- tip `claw` px out and `turn` on from its handle, so at a0 the tip is `head` px over the
    -- board under the nail's head, and the curve lies on the board from a0 to a1 (the art's
    -- --check holds Game/Claw_Hammer to these numbers and keeps it on the board, never in it).
    M.CLAW = { board = 300, nails = { 260, 640 }, len = 180, claw = 44, head = 8, turn = math.rad(70),
               a0 = math.rad(-40), a1 = math.rad(-100), grip = 36, done = 0.97, hard = 0.12, rise = 0.75,
               drain = 4, warn = 0.6, steady = 0.7, pull = 0.35, keys = 1.6 }
    --- The x of nail `i` of `n` along the board, drawn right to left: the hammer rocked back on
    --- one ends near where it takes the next.
    local function clawNailX(i, n)
        local C = M.CLAW
        if n <= 1 then return (C.nails[1] + C.nails[2]) / 2 end
        return lerp(C.nails[2], C.nails[1], (i - 1) / (n - 1))
    end
    M.roundClawNailX = clawNailX
    --- The hammer's fulcrum for the nail at x: its claw's tip under the nail's head at a0.
    local function clawPivot(x)
        local C = M.CLAW
        local c0 = C.a0 + C.turn
        return { x - C.claw * math.cos(c0), C.board - C.head - C.claw * math.sin(c0) }
    end
    M.roundClawPivot = clawPivot
    --- The stuck spot the nail is in now, or nil.
    local function clawStuck(r)
        local b = r.binds[r.on]
        if b ~= nil and r.t >= b.at then return b end
        return nil
    end
    M.roundClawStuck = clawStuck
    --- How fast the nail creeps at `strain`, as a share of the row's creep: the strain itself up
    --- to the warning, then falling to nothing at full.
    local function clawCreep(strain)
        local w = M.CLAW.warn
        if strain <= w then return strain end
        return math.max(0, w * (1 - strain) / (1 - w))
    end
    KINDS.claw = {
        init = function(g) g.nailCount = g.before + g.rounds end,
        deal = function(g)
            local C, d = M.CLAW, g.def
            local place = g.before + g.index
            local x = clawNailX(place, g.nailCount)
            -- The harder hand meets two stuck spots a nail, the easier one.
            local binds = {}
            if g.ease < 1 then
                binds[1] = { at = between(g, d.two[1]), len = between(g, d.span) }
                binds[2] = { at = between(g, d.two[2]), len = between(g, d.span) }
            else
                binds[1] = { at = between(g, d.one), len = between(g, d.span) }
            end
            -- t: the hammer's own share of its sweep, which the pointer only pulls on.
            g.r = { place = place, x = x, binds = binds, on = 1, t = 0, strain = 0, hard = C.hard * g.ease }
            g.handles = { { id = "hammer", kind = "arc", pivot = clawPivot(x), len = C.len, a0 = C.a0, a1 = C.a1,
                            t = 0, r = C.grip, active = true } }
        end,
        step = function(g, dt)
            local r, h, C = g.r, g.handles[1], M.CLAW
            -- The hand: where the pointer pulls the handle to while held, else where the hammer is.
            local hand = r.t
            if h.held then
                follow(h, g.px, g.py)
                hand = h.t
            end
            -- The pull on a stuck nail: how far the hand is ahead of the hammer as the step starts.
            local b = clawStuck(r)
            local pull = 0
            if h.held and b ~= nil then pull = clamp((hand - r.t) / r.hard, 0, 2) end
            -- A hitch carried the hand over more time than the step is told: the strain does not
            -- climb on it.
            if g.hitch then pull = math.min(pull, r.strain) end
            local k = pull > r.strain and C.rise or C.drain
            r.strain = pull + (r.strain - pull) * math.exp(-k * dt)
            if b ~= nil then
                r.t = math.max(r.t, math.min(hand, r.t + g.def.creep * clawCreep(r.strain) * dt))
                if r.t >= b.at + b.len then r.on = r.on + 1 end
            else
                local ahead = r.binds[r.on]
                r.t = math.max(r.t, math.min(hand, ahead ~= nil and ahead.at or 1))
                if ahead ~= nil and r.t >= ahead.at then emit(g, "bind") end
            end
            -- A hand a hitch carried far past the stuck nail slips from the hammer, the board
            -- whole; the button still down takes nothing until it is pressed again.
            if g.hitch and h.held and clawStuck(r) ~= nil and hand - r.t > r.hard then
                h.held, g.grab = false, nil
            end
            h.t = r.t
            if r.strain >= 1 then
                g.reason = "claw_split"
                emit(g, "creak")
                return "fail"
            end
            if r.t >= C.done then return "clear" end
        end,
        -- On the arrows and a pad, A or Space held takes the hammer and pulls it back by itself:
        -- the hand runs on at `pull` of the sweep a second but never further ahead of the hammer
        -- than a pull of `keys` times full, whose strain at a stuck spot climbs slowly enough that
        -- a hand a reaction late eases it by letting go; let go, it is let go. The stick plays no
        -- part.
        nudge = function(g, _, _, down, dt)
            local h, r, C = g.handles[1], g.r, M.CLAW
            if not down then
                if g.down then M.roundMouse(g, g.px, g.py, false) end
                return
            end
            if not g.down then
                r.hand = r.t
                g.px, g.py = arcAt(h, r.t)
                M.roundMouse(g, g.px, g.py, true)
            end
            if g.grab == nil then return end
            r.hand = math.min(1, math.max(r.hand or r.t, r.t) + C.pull * dt, r.t + C.keys * r.hard)
            g.px, g.py = arcAt(h, r.hand)
            M.roundMouse(g, g.px, g.py, true)
        end,
        -- Rocked back to the next stuck spot and held a steady `steady` of full ahead of the
        -- hammer while it sticks; let go while the strain reads high.
        auto = function(g)
            local r, h, C = g.r, g.handles[1], M.CLAW
            if r.strain >= C.warn then
                local x, y = arcAt(h, r.t)
                return x, y, false
            end
            local b = r.binds[r.on]
            local to = 1
            if b ~= nil then to = math.max(r.t, b.at) + C.steady * r.hard end
            local x, y = arcAt(h, math.min(1, to))
            return x, y, true
        end,
        goal = function(g)
            if g.r.strain >= M.CLAW.warn then return "ease" end
            if clawStuck(g.r) ~= nil then return "bind" end
            return g.grab ~= nil and "pull" or "ready"
        end,
    }

    -- FORCE: a steel lockbox's lid heaved up by a crowbar wedged in its seam at the box's corner,
    -- one bend a round. The handle is pulled down along its arc past the bottom mark (`mark`):
    -- each pass is a heave and bends the lid `per` on toward the line (1). The handle must come
    -- back up over `rearm` before the next heave counts; let go, the lid pushes it up there.
    -- Paused `pause` seconds after a heave, the lid springs back: the bend falls to nothing over
    -- `back` seconds, shown on the meter, and a heave in that time catches it. Fallen all the way,
    -- the round fails. Ease: more bend a heave and a slower spring back. On a pad or the keys a
    -- press (A, Space) or the stick pushed down is a heave on its own (nudge).
    -- tools/dms-ui-art.py: the crowbar is Game/Crowbar, turned about its tip at `pivot` in the
    -- seam at the box's right corner; the lid (Game/Force_Lid) hinges at the box's left end. The
    -- bar's tip lifts the lid's free end, so the pivot rides up `lift` px over the session's bend.
    -- What SceneForce draws beside the bar, x, y, w, h: the arrow (at the pivot's rest, riding up
    -- with it) and the bend meter, both clear of the bar (`reach` px from its tip) and its ring.
    M.FORCE = { pivot = { 400, 230 }, len = 262, a0 = math.rad(-34), a1 = math.rad(24), grip = 44, mark = 0.72,
                rearm = 0.5, rise = 4.0, lift = 28, reach = 302, arrow = { 724, 136, 56, 128 },
                meter = { 60, 30, 340, 12 } }
    --- The share of the session's bend done: the rounds before, and this one's bend so far.
    local function forceBent(g)
        if g.finished then return 1 end
        local bend = g.r ~= nil and g.r.bend or 0
        return clamp((g.before + g.index - 1 + bend) / math.max(1, g.before + g.rounds), 0, 1)
    end
    M.roundForceBent = forceBent
    --- The bar's tip in the seam, up with the lid it lifts.
    local function forcePivot(g)
        local F = M.FORCE
        return { F.pivot[1], F.pivot[2] - F.lift * forceBent(g) }
    end
    KINDS.force = {
        deal = function(g)
            local d, F = g.def, M.FORCE
            g.r = { bend = 0, per = clamp(d.per * g.ease, 1 / 3, 1 / 2), pause = d.pause, back = d.back * g.ease,
                    armed = true, idle = 0, springing = false, from = 0 }
            g.handles = { { id = "bar", kind = "arc", pivot = forcePivot(g), len = F.len, a0 = F.a0, a1 = F.a1, t = 0,
                            r = F.grip, active = true } }
        end,
        step = function(g, dt)
            local r, h, F = g.r, g.handles[1], M.FORCE
            h.pivot[2] = F.pivot[2] - F.lift * forceBent(g)
            if not h.held then h.t = math.max(0, h.t - F.rise * dt) end
            if h.t <= F.rearm then r.armed = true end
            -- Only a held bar gets down there: let go, it rises.
            if r.armed and h.t >= F.mark then
                r.armed, r.idle, r.springing = false, 0, false
                r.bend = math.min(1, r.bend + r.per)
                if r.bend >= 1 - 1e-6 then return "clear" end
                emit(g, "motion")
                return
            end
            -- Nothing bent yet, nothing to spring back.
            if r.bend <= 0 then return end
            r.idle = r.idle + dt
            if r.idle < r.pause then return end
            if not r.springing then r.springing, r.from = true, r.bend end
            r.bend = math.max(0, r.bend - r.from * dt / r.back)
            if r.bend <= 0 then
                g.reason = "force_sprang"
                return "fail"
            end
        end,
        auto = function(g)
            local F, h = M.FORCE, g.handles[1]
            local x, y = arcAt(h, g.r.armed and math.min(1, F.mark + 0.04) or math.max(0, F.rearm - 0.04))
            return x, y, true
        end,
        -- A press or the stick pushed down takes the bar and heaves it all the way down; let go
        -- of both, or the stick pushed up as the mouse drags it up, it is let go and rises.
        nudge = function(g, _, dy, down)
            local h = g.handles[1]
            if (down or dy > 0) and dy >= 0 then
                if not g.down then
                    g.px, g.py = gripOf(h)
                    M.roundMouse(g, g.px, g.py, true)
                end
                local x, y = arcAt(h, 1)
                M.roundMouse(g, x, y, true)
                return
            end
            if g.down then M.roundMouse(g, g.px, g.py, false) end
            -- The pointer rides the bar as it rises: what a press takes is where it is.
            g.px, g.py = M.roundGripOf(h)
        end,
        goal = function(g)
            if g.r.springing then return "spring" end
            if g.grab == nil and g.r.bend <= 0 then return "ready" end
            return "heave"
        end,
    }

    -- BYPASS: the keypad safe's wiring opened, `count` wires standing side by side, one live
    -- wire spliced a round in an order dealt once (g.order: the first `before` spliced in an
    -- earlier session). The test probe's handle is slid 1:1 along its track, its tip on the
    -- wires' line. The meter reads how near the tip is to the live wire: full on it, falling to
    -- nothing `feel` px off, so the needle peaks there and rises as the tip comes near; on a dead
    -- wire it twitches as well, `noise` / ease of the scale (dms-rounds holds it short of the
    -- peak). Held within `snap` of a wire not yet spliced, the splice fills over `splice` / ease
    -- seconds; off it, it empties. Filled on the live wire it is spliced: the round clears. Filled
    -- on a dead one it sparks: the round fails, the probe left where it sparked so the hand picks
    -- up from there. Let go, the probe stays where it was left. On the arrows and the stick the probe drags as
    -- the needle rises, down to `slow` px a second within a snap of the live wire, so a hand a
    -- reaction late stops on it.
    -- tools/dms-ui-art.py: the wires stand at x0 + gap * (i - 1) from top to bottom; the probe
    -- (Game/Bypass_Probe) stands upright, its tip at `tip` y on the wire it touches and its grip
    -- `reach` under it, riding from `from` to `to` x; the meter (Game/Bypass_Meter, x, y, w, h)
    -- stands right of the wires, clear of the probe and its ring.
    M.BYPASS = { count = 6, x0 = 120, gap = 80, tip = 200, reach = 150, from = 60, to = 580, grip = 36, snap = 12,
                 feel = 120, slow = 14, settle = 12, meter = { 604, 24, 180, 150 } }
    --- The x of wire `i`.
    local function bypassWireX(i) return M.BYPASS.x0 + M.BYPASS.gap * (i - 1) end
    M.roundBypassWireX = bypassWireX
    --- The probe's tip x.
    local function bypassTip(g)
        local h = g.handles[1]
        if h == nil then return M.BYPASS.from end
        return lerp(M.BYPASS.from, M.BYPASS.to, h.t)
    end
    M.roundBypassTip = bypassTip
    --- The wire the tip is on, within a snap, or nil.
    local function bypassOn(x)
        local B = M.BYPASS
        local i = math.floor((x - B.x0) / B.gap + 0.5) + 1
        if i < 1 or i > B.count or math.abs(x - bypassWireX(i)) > B.snap then return nil end
        return i
    end
    M.roundBypassOn = bypassOn
    --- How near the tip is to the live wire, 0 .. 1: 1 on it.
    local function bypassNear(g)
        local r = g.r
        if r == nil or r.live == nil then return 0 end
        return clamp(1 - math.abs(bypassTip(g) - bypassWireX(r.live)) / M.BYPASS.feel, 0, 1)
    end
    --- Where the meter's reading is now, before the needle's own lag: the live wire's pull, and
    --- the twitch of a dead wire under the tip.
    local function bypassReading(g)
        local r = g.r
        local read = bypassNear(g)
        local on = bypassOn(bypassTip(g))
        if on ~= nil and on ~= r.live and not g.made[on] then
            local k = 0.5 + 0.5 * math.sin(g.t * 13 + r.ph[1] + on * 1.7) * math.cos(g.t * 7.3 + r.ph[2] + on)
            read = read + r.amp * k
        end
        return clamp(read, 0, 1)
    end
    M.roundBypassReading = bypassReading
    --- The needle's reading from which the meter shows green: the live wire's within a snap.
    function M.roundBypassLive() return 1 - M.BYPASS.snap / M.BYPASS.feel end
    KINDS.bypass = {
        init = function(g)
            local n = M.BYPASS.count
            g.order, g.made, g.probeT, g.needle = {}, {}, 0, 0
            for i = 1, n do g.order[i] = i end
            for i = n, 2, -1 do
                local j = math.floor(rand(g) * i) + 1
                g.order[i], g.order[j] = g.order[j], g.order[i]
            end
            for i = 1, g.before do g.made[g.order[i]] = true end
        end,
        deal = function(g)
            local d, B = g.def, M.BYPASS
            g.r = { live = g.order[g.before + g.index], fill = 0, time = d.splice / g.ease,
                    amp = clamp(d.noise / g.ease, 0, 0.4), ph = { rand(g) * 6.28, rand(g) * 6.28 } }
            local y = B.tip + B.reach
            g.handles = { { id = "probe", kind = "track", from = { B.from, y }, to = { B.to, y }, t = g.probeT,
                            r = B.grip, active = true } }
        end,
        step = function(g, dt)
            local r, h = g.r, g.handles[1]
            g.probeT = h.t
            g.needle = g.needle + (bypassReading(g) - g.needle) * (1 - math.exp(-M.BYPASS.settle * dt))
            local on = h.held and bypassOn(bypassTip(g)) or nil
            if on ~= r.on then
                r.on, r.fill = on, 0
                if on ~= nil then emit(g, "tap") end
            end
            if on == nil or g.made[on] then return end
            r.fill = math.min(1, r.fill + dt / r.time)
            if r.fill < 1 then return end
            if on == r.live then
                g.made[on], r.doneAt = true, g.t
                return "clear"
            end
            g.reason, r.spark = "bypass_dead", on
            emit(g, "spark")
            return "fail"
        end,
        auto = function(g)
            local h = g.handles[1]
            local x, y = trackAt(h, (bypassWireX(g.r.live) - M.BYPASS.from) / (M.BYPASS.to - M.BYPASS.from))
            return x, y, true
        end,
        -- The ghost slides the probe from end to end over every wire, never stopping on one:
        -- how, not which.
        demo = function(g)
            local r, h = g.r, g.handles[1]
            if g.grab == nil then return M.roundReach(g, h) end
            if r.sweep == nil then r.sweep = h.t < 0.5 and 1 or 0 end
            if r.sweep == 1 and h.t >= 0.99 then r.sweep = 0 elseif r.sweep == 0 and h.t <= 0.01 then r.sweep = 1 end
            local x, y = trackAt(h, r.sweep)
            return x, y, true
        end,
        -- The probe drags as the needle rises: the hand feels what the meter says.
        pace = function(g)
            if g.grab == nil then return M.ROUND_NUDGE_SPEED end
            return lerp(M.ROUND_NUDGE_SPEED, M.BYPASS.slow, clamp(bypassNear(g) / M.roundBypassLive(), 0, 1))
        end,
        goal = function(g)
            if g.grab == nil then return "ready" end
            if g.r.on ~= nil and not g.made[g.r.on] then return "splice" end
            return "probe"
        end,
    }

    -- HOW EACH ROUTE PLAYS. kind: KINDS' key; rounds: { lo, hi } by ease, the most at the
    -- hardest; minRound: the fewest seconds a round's segment may have, so a short route plays
    -- fewer, unless `lock`: the count is the lock's pins, set by the hands (ease) and never cut by
    -- the clock; fastest: a round and its beat at the perfect hand, at the quickest (dms-rounds holds
    -- every deal to it), which the authority's floor is built on (roundShortest); pace: the arrows' and the stick's speed (roundNudgePace) where the default would carry
    -- a hand a reaction late past the round's fail line. The rest is the kind's own tuning at ease 1.
    M.ROUND_GAMES = {
        pry = { kind = "pry", rounds = { 3, 4 }, minRound = 3.0, fastest = 1.8, half = 0.07, gap = 0.08, hold = 1.1, pace = 70 },
        snap = { kind = "snap", rounds = { 2, 2 }, minRound = 2.5, fastest = 2.4, stop = { math.rad(28), math.rad(36) },
                 need = { 3, 4 }, set = { 0.12, 0.25 }, yank = { 4.5, 3.0 }, pace = 420 },
        pick = { kind = "pick", rounds = { 3, 7 }, lock = true, minRound = 1.8, fastest = 1.1, half = 0.18, feel = 0.16,
                 stiff = 0.48, pace = 160 },
        battery = { kind = "battery", rounds = { 2, 2 }, minRound = 0.5, fastest = 0.6 },
        key = { kind = "key", rounds = { 1, 1 }, minRound = 0.5, fastest = 0.5, stick = 0.35, force = 0.12, need = 1 },
        cut = { kind = "cut", rounds = { 1, 2 }, minRound = 1.5, fastest = 1.0, crunch = 0.25, slack = 0.05 },
        drill = { kind = "drill", rounds = { 4, 6 }, minRound = 8, fastest = 4.4, turns = { 1.5, 2.5 }, deep = 0.8, fit = 0.6,
                  speed = 0.55, half = 0.22, over = 0.3 },
        smash = { kind = "smash", rounds = { 2, 3 }, minRound = 1.8, fastest = 1.0, half = 0.1 },
        torch = { kind = "torch", rounds = { 3, 6 }, minRound = 6, fastest = 2.7, lane = 12, lead = 48, heat = 0.6, pace = 120 },
        manipulate = { kind = "manipulate", rounds = { 2, 2 }, minRound = 2.5, fastest = 0.95, win = math.rad(8), feel = math.rad(24),
                       lead = math.rad(100), narrow = 0.75 },
        jimmy = { kind = "jimmy", rounds = { 3, 5 }, minRound = 4.0, fastest = 1.35, rise = 0.3, hold = 0.6, trip = 0.45, peak = { 26, 34 },
                  narrow = { 6, 11 }, tease = 0.4, wait = { 0.5, 1.1 }, first = { 0.3, 0.7 } },
        claw = { kind = "claw", rounds = { 3, 4 }, minRound = 3.0, fastest = 2.4, creep = 0.18, one = { 0.3, 0.6 },
                 two = { { 0.12, 0.25 }, { 0.5, 0.62 } }, span = { 0.1, 0.13 } },
        force = { kind = "force", rounds = { 2, 4 }, minRound = 3.0, fastest = 0.9, per = 0.34, pause = 1.0, back = 1.2 },
        bypass = { kind = "bypass", rounds = { 2, 4 }, minRound = 5.0, fastest = 1.35, splice = 0.9, noise = 0.18 },
    }

    -- ---- the game ---------------------------------------------------------------------------------

    --- How many rounds a full session of `seconds` plays at `ease`.
    function M.roundCount(def, seconds, ease)
        local lo, hi = def.rounds[1], def.rounds[2]
        local k = clamp((M.PLAY_EASE_MAX - ease) / (M.PLAY_EASE_MAX - M.PLAY_EASE_MIN), 0, 1)
        local n = math.floor(lerp(lo, hi, k) + 0.5)
        local most = def.lock and hi or math.max(1, math.floor(seconds / def.minRound))
        return clamp(n, 1, most)
    end

    --- The whole job's rounds and this session's share of them, after `saved` of the job, for a
    --- session of `seconds`.
    local function sessionRounds(def, saved, seconds, ease)
        local full = M.roundCount(def, seconds / math.max(0.05, 1 - saved), ease)
        return full, math.max(1, math.ceil(full * (1 - saved) - 1e-9))
    end

    --- The shortest session `routeId` can honestly play, in seconds: its rounds at `ease` (the
    --- survivor's own, as the authority derived it; the easiest when nil, after `saved` of the
    --- job) at its fastest, never over `seconds`. A route with no rounds plays its whole `seconds`.
    function M.roundShortest(routeId, saved, seconds, ease)
        seconds = math.max(0, M.finite(seconds) or 0)
        local def = M.ROUND_GAMES[routeId]
        if def == nil then return seconds end
        ease = clamp(M.finite(ease) or M.PLAY_EASE_MAX, M.PLAY_EASE_MIN, M.PLAY_EASE_MAX)
        local _, count = sessionRounds(def, clamp(M.finite(saved) or 0, 0, 1), seconds, ease)
        return math.min(seconds, count * def.fastest)
    end

    local function dealRound(g)
        g.phase, g.roundT, g.grab = "ready", 0, nil
        g.reason = nil
        g.lastReason, g.lastAt = nil, nil
        KINDS[g.kind].deal(g)
    end

    --- The tools waiting to be taken now, each ringed on the picture.
    function M.roundLit(g)
        local lit = KINDS[g.kind].lit
        if lit ~= nil then return lit(g) end
        local h = activeHandle(g)
        if h.grab == false then return {} end
        return { h }
    end

    --- What the round asks now, a key under the kind's goals: its own stage, else ready or play.
    function M.roundGoal(g)
        local goal = KINDS[g.kind].goal
        if goal ~= nil then return goal(g) end
        return g.grab ~= nil and "play" or "ready"
    end

    --- What the authority told this session that its round needs (the dial's digit, Actions.lua);
    --- a kind that needs nothing ignores it.
    function M.roundHear(g, digit)
        local hear = g ~= nil and KINDS[g.kind] ~= nil and KINDS[g.kind].hear or nil
        if hear ~= nil then hear(g, digit) end
    end

    --- A new game for `routeId`, or nil for a route with none. play: route.play from Gates.route
    --- ({ ease }); saved: the share of the job done before this session; seconds: this session's
    --- length; seed: anything numeric, the same seed the same deal; box: the gate kind worked
    --- (Gates.KINDS' key), nil off a box (a door), which a route on more than one kind draws by.
    function M.roundNew(routeId, play, saved, seconds, seed, box)
        local def = M.ROUND_GAMES[routeId]
        if def == nil then return nil end
        play = type(play) == "table" and play or {}
        saved = clamp(M.finite(saved) or 0, 0, 1)
        seconds = math.max(0, M.finite(seconds) or 0)
        local ease = clamp(M.finite(play.ease) or 1, M.PLAY_EASE_MIN, M.PLAY_EASE_MAX)
        local s = math.floor(math.abs(M.finite(seed) or 1)) % 2147483647
        local full, count = sessionRounds(def, saved, seconds, ease)
        local g = {
            isRounds = true,
            route = routeId, def = def, kind = def.kind, box = box, ease = ease, rs = s == 0 and 1 or s,
            cue = clamp(M.finite(play.cue) or 1, 0.5, 1.5),
            seconds = seconds, rounds = count, before = full - count, index = 1, saved = saved,
            t = 0, shown = 0, cleared = 0, fails = 0, events = {}, marks = {},
            px = M.CANVAS_W / 2, py = M.CANVAS_H / 2, down = false, handles = {},
        }
        g.finished = seconds <= 0
        -- Park-Miller's first draws from a small seed are tiny (seed * 16807 / 2^31): spent here,
        -- so a box at a low id does not always deal the low end of every range.
        for _ = 1, 4 do rand(g) end
        if not g.finished then
            -- What holds across the rounds (a lock's order), dealt once.
            local init = KINDS[g.kind].init
            if init ~= nil then init(g) end
            dealRound(g)
        end
        return g
    end

    --- The session's length as the authority fixed it: what was done keeps its share.
    function M.roundRetime(g, seconds)
        seconds = math.max(0, M.finite(seconds) or 0)
        if g == nil or seconds <= 0 or g.seconds <= 0 then return end
        local k = seconds / g.seconds
        g.shown, g.seconds = g.shown * k, seconds
        if g.workLeft ~= nil then g.workLeft = math.min(M.ROUND_WORK_MAX, g.workLeft * k) end
    end

    local function segment(g) return g.seconds / g.rounds end

    --- The share of this session's work the bar shows, 0 .. 1.
    function M.roundShare(g)
        if g == nil or g.seconds <= 0 then return 0 end
        return clamp(g.shown / g.seconds, 0, 1)
    end

    --- The score of the session's play, 0 .. 1.
    function M.roundScore(g)
        if g == nil then return 0 end
        local n = g.cleared + g.fails
        return n > 0 and g.cleared / n or 0
    end

    --- Sounds and flashes since the last call, oldest first.
    function M.roundTakeEvents(g)
        local out = g.events
        g.events = {}
        return out
    end

    --- Is the survivor working now: a tool held, or the work phase's own work.
    function M.roundHandsOn(g)
        return g ~= nil and not g.finished and (g.grab ~= nil or g.phase == "work")
    end

    --- Hands off the work: whatever is held is let go (a rest, the window closed).
    function M.roundLetGo(g)
        if g == nil then return end
        local h = g.grab ~= nil and handleById(g, g.grab) or nil
        if h ~= nil then h.held, h.pa, h.free = false, nil, nil end
        g.grab, g.down = nil, false
    end

    local function takes(g) return not g.finished and (g.phase == "ready" or g.phase == "play") end

    --- The pointer, as the mouse puts it: (x, y) in art pixels and whether the button is down.
    function M.roundMouse(g, x, y, down)
        if g == nil then return end
        x, y = M.finite(x) or g.px, M.finite(y) or g.py
        -- The mouse back after the keys: a held tool is taken again where the mouse is now.
        if not g.nudging and g.input ~= "mouse" then
            for _, h in ipairs(g.handles) do if h.held then hold(h, x, y) end end
            g.input = "mouse"
        end
        local was = g.down
        g.px, g.py, g.down = x, y, down == true
        if not takes(g) then
            g.grab = nil
            return
        end
        if g.down and not was then
            -- A kind whose tools are taken by more than their grip (a pick's pin, up its column)
            -- names the one under the pointer itself.
            local under = KINDS[g.kind].under
            local h
            if under ~= nil then h = under(g, x, y) else h = handleAt(g, x, y) end
            if h ~= nil then
                g.grab, h.held = h.id, true
                hold(h, x, y)
                g.phase = "play"
                emit(g, "grab")
            else
                emit(g, "miss")
            end
        elseif not g.down and was then
            -- The player's own release, which a kind may act on (the smash's blow); a let go by a
            -- rest or a closed window (roundLetGo alone) is not one.
            local held = g.grab ~= nil and handleById(g, g.grab) or nil
            local release = KINDS[g.kind].release
            M.roundLetGo(g)
            if release ~= nil and held ~= nil then release(g, held) end
        end
        local h = g.grab ~= nil and handleById(g, g.grab) or nil
        if h ~= nil then follow(h, x, y) end
    end

    --- The pointer moved by the arrows or a stick, (dx, dy) in art pixels, and Space or A for the
    --- button: a press takes the tool the round lights, wherever the pointer was. dt: the seconds
    --- this nudge stands for, which a kind that moves its tool by itself while held (claw) reads.
    function M.roundNudge(g, dx, dy, down, dt)
        if g == nil then return end
        -- The keys or the stick after the mouse: a tool the mouse took off its grip's middle is
        -- held from its grip again, so a nudge moves it by the nudge and not by that offset too.
        if g.input ~= "keys" then
            for _, h in ipairs(g.handles) do
                if h.held then
                    local gx, gy = gripOf(h)
                    hold(h, gx, gy)
                    g.px, g.py = gx, gy
                end
            end
            g.input = "keys"
        end
        g.nudging = true
        -- A kind with its own controls (force's taps, claw's hold, torch's line) reads them its way.
        local nudge = KINDS[g.kind].nudge
        if nudge ~= nil and takes(g) then
            nudge(g, M.finite(dx) or 0, M.finite(dy) or 0, down == true, clamp(M.finite(dt) or 0, 0, M.ROUND_HITCH))
        else
            M.roundNudgeFree(g, dx, dy, down)
        end
        g.nudging = nil
    end

    --- The plain nudge, which a kind's own may hand on to: the press takes the nearest tool, the
    --- pointer moves from the tool held.
    function M.roundNudgeFree(g, dx, dy, down)
        if down == true and not g.down and takes(g) then
            -- The takeable tool nearest the pointer: the only one, or the pin it was moved over.
            -- Taken at the grip itself, so the press's own move turns it.
            local h = handleAt(g, g.px, g.py, true)
            if h ~= nil then
                g.px, g.py = gripOf(h)
                M.roundMouse(g, g.px, g.py, true)
            end
        end
        -- A held tool is moved from where it is: the pointer never wanders off its track, and the
        -- tool is held from its grip (a spin's turn is the pointer's own, which needs no hold).
        local held = g.grab ~= nil and handleById(g, g.grab) or nil
        if held ~= nil then
            g.px, g.py = gripOf(held)
            if held.kind ~= "spin" then hold(held, g.px, g.py) end
        end
        M.roundMouse(g, g.px + (M.finite(dx) or 0), g.py + (M.finite(dy) or 0), down)
    end

    --- How fast the arrows and a stick pushed all the way move the pointer now, art pixels a
    --- second: the kind's own pace where a precise stop needs a slower hand (a stiff pin, a stuck
    --- key, a dial near its contact), else ROUND_NUDGE_SPEED.
    function M.roundNudgePace(g)
        if g == nil then return M.ROUND_NUDGE_SPEED end
        local pace = KINDS[g.kind].pace
        if pace ~= nil then return pace(g) end
        return g.def.pace or M.ROUND_NUDGE_SPEED
    end

    --- One step of `dt` seconds: the round judged, the fail's hold, the work's bar.
    function M.roundStep(g, dt)
        if g == nil or g.finished then return end
        local raw = math.max(0, M.finite(dt) or 0)
        dt = math.min(M.ROUND_HITCH, raw)
        -- A hitch: the pointer moved over more time than this step is told, so no speed is judged.
        g.hitch = raw > dt
        g.t = g.t + dt
        if g.phase == "ready" or g.phase == "play" then
            g.roundT = g.roundT + dt
            local out = KINDS[g.kind].step(g, dt)
            if out == "clear" then
                g.cleared = g.cleared + 1
                g.marks[g.index] = g.marks[g.index] or "clean"
                M.roundLetGo(g)
                g.phase = "work"
                g.workLeft = clamp(segment(g) - g.roundT, M.ROUND_WORK_MIN, M.ROUND_WORK_MAX)
                -- The last round's beat only lets its clear land, nothing being left for the hand,
                -- unless that would end the session under the authority's floor (roundShortest).
                if g.index >= g.rounds then
                    local floor = math.min(g.seconds, g.rounds * g.def.fastest)
                    g.workLeft = clamp(floor - g.t, M.ROUND_WORK_MIN, g.workLeft)
                end
                emit(g, "good")
            elseif out == "fail" then
                g.fails = g.fails + 1
                g.marks[g.index] = "failed"
                M.roundLetGo(g)
                g.phase, g.failLeft = "fail", M.ROUND_FAIL_HOLD
                emit(g, "slip")
            end
        elseif g.phase == "fail" then
            g.roundT = g.roundT + dt
            g.failLeft = g.failLeft - dt
            if g.failLeft <= 0 then
                local roundT, reason = g.roundT, g.reason
                dealRound(g)
                g.roundT, g.lastReason, g.lastAt = roundT, reason, roundT
            end
        elseif g.phase == "work" then
            local goal = g.index * segment(g)
            -- What is left of the segment over what is left of the work.
            local rate = (goal - g.shown) / math.max(1e-6, g.workLeft)
            g.shown = math.min(goal, g.shown + rate * dt)
            g.workLeft = math.max(0, g.workLeft - dt)
            if g.shown >= goal - 1e-6 then
                g.shown = goal
                if g.index >= g.rounds then
                    g.shown, g.finished, g.phase = g.seconds, true, "done"
                else
                    g.index = g.index + 1
                    dealRound(g)
                    emit(g, "ready")
                end
            end
        end
    end

    -- ---- a perfect hand: the ghost, the tests, the probe ---------------------------------------

    --- Where a perfect player's pointer goes now, and whether it is down; nil once nothing waits.
    --- Go to `h`'s grip and press there.
    local function reach(g, h)
        local x, y = gripOf(h)
        local near = math.sqrt((g.px - x) ^ 2 + (g.py - y) ^ 2) <= (h.r or 36) * 0.5
        return x, y, near
    end
    M.roundReach = reach

    --- A kind's aim for the tool held, (x, y) where the tool's own grip should go, as the point the
    --- pointer goes to: the grab's hold undone, so a tool taken off its grip's middle still gets
    --- there. A let go (down false) stays where the kind says.
    local function heldAim(g, x, y, down)
        local h = handleById(g, g.grab)
        if x == nil or down ~= true or h == nil then return x, y, down end
        -- An arc's hold is its angle off the pointer's; a spin's, the pointer's lead on the knob.
        local turn = nil
        if h.kind == "arc" and h.off ~= nil then
            turn = -h.off
        elseif h.kind == "spin" and h.pa ~= nil then
            turn = turnFrom(h.a, h.pa)
        end
        if turn ~= nil then
            local c, s = math.cos(turn), math.sin(turn)
            local dx, dy = x - h.pivot[1], y - h.pivot[2]
            return h.pivot[1] + dx * c - dy * s, h.pivot[2] + dx * s + dy * c, down
        elseif h.kind == "track" and h.off ~= nil then
            return x - h.off * (h.to[1] - h.from[1]), y - h.off * (h.to[2] - h.from[2]), down
        elseif h.kind ~= "spin" and h.ox ~= nil then
            return x - h.ox, y - h.oy, down
        end
        return x, y, down
    end

    --- Where a perfect player's pointer goes now, and whether it is down; nil once nothing waits.
    --- A kind with several tools names the one to take (aim); its auto is asked once one is held.
    --- A kind that wants the hands off a while (wait: a nail giving) keeps the pointer up where it is.
    function M.roundAuto(g)
        if g == nil or not takes(g) then return nil end
        local kind = KINDS[g.kind]
        if g.grab == nil then
            if kind.wait ~= nil and kind.wait(g) then return g.px, g.py, false end
            local h = kind.aim ~= nil and kind.aim(g) or activeHandle(g)
            if h == nil then return nil end
            return reach(g, h)
        end
        return heldAim(g, kind.auto(g))
    end

    --- What the ghost shows: the kind's own demonstration where the perfect player would give the
    --- answer away (a pick's order), else the perfect player.
    function M.roundDemo(g)
        if g == nil or not takes(g) then return nil end
        local demo = KINDS[g.kind].demo
        if demo == nil then return M.roundAuto(g) end
        if g.grab == nil then return demo(g) end
        return heldAim(g, demo(g))
    end

    local function moveToward(g, dt, x, y, down, speed, dwell)
        if x == nil then
            if g ~= nil and g.down then M.roundMouse(g, g.px, g.py, false) end
            return
        end
        local dx, dy = x - g.px, y - g.py
        local d = math.sqrt(dx * dx + dy * dy)
        local most = speed * dt
        if d > most then dx, dy = dx / d * most, dy / d * most end
        local press = down == true and (g.grab ~= nil or d <= most)
        -- A press that would take a tool waits out the dwell first, the hand resting on the grip.
        if press and g.grab == nil and dwell ~= nil and dwell > 0 then
            g.demoRest = (g.demoRest or 0) + dt
            if g.demoRest < dwell then press = false end
        elseif g.grab == nil then
            g.demoRest = nil
        end
        M.roundMouse(g, g.px + dx, g.py + dy, press)
    end

    --- Move the pointer toward the perfect player's for `dt` seconds at the hand's speed.
    function M.roundAutoStep(g, dt)
        local x, y, down = M.roundAuto(g)
        moveToward(g, dt, x, y, down, M.ROUND_HAND_SPEED)
    end

    --- The ghost's hand for `dt` seconds (roundDemo), at a teacher's pace.
    function M.roundDemoStep(g, dt)
        -- A game the ghost plays is a demonstration (g.demo), which a kind may hold short.
        if g ~= nil then g.demo = true end
        local x, y, down = M.roundDemo(g)
        moveToward(g, dt, x, y, down, M.ROUND_DEMO_SPEED, M.ROUND_DEMO_DWELL)
    end

    --- A copy of `g` to play ahead on (the ghost's): the same deal, its own generator and state.
    function M.roundCopy(g)
        local seen = {}
        local function copy(v)
            if type(v) ~= "table" then return v end
            if seen[v] then return seen[v] end
            local out = {}
            seen[v] = out
            for k, x in pairs(v) do out[k] = (k == "def") and x or copy(x) end
            return out
        end
        return copy(g)
    end

    M.status(PART, true)
end
