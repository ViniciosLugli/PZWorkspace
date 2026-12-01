--[[
    ScenePick
    The pick's picture (Rounds.KINDS.pick), a box's lock and a door's alike: a pin tumbler cut
    open from the side behind the box's steel front, a tension wrench in the top of the keyway
    and a hook pick under the pins. Every chamber holds a spring, a driver and a key pin; at rest
    each driver crosses the gold shear line, so the lock reads locked. The pick is one rigid
    piece: it slides along the keyway to the pin it is under and lifts it by levering about the
    keyhole's lip, its handle dipping outside as its hook rises. The binding pin trembles, the
    hook with it, and ticks as it rises past where it is felt. A set pin's driver rests on the
    plug, its key pin back down, a gap at the shear line (the driver hopping onto the plug and the
    key pin falling the moment it sets); the plug's bores turn a hair once one is set. A pin
    ruled out at this place is dimmed and crossed. The gold band marks where to let go: it warms
    while the binding pin is stiff under it, and while that pin is in it (Rounds'
    roundPickOnLine) the band, the shear line over the pins and the key pin all light green, the
    moment to let go. When the binding pin jams, it stays up across the line, the band turns red
    and the set pins drop for the fail's hold.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local P = M.PICK

    -- tools/dms-ui-art.py: the shear line, the bores' top and width, the keyway's top (where the
    -- plug's bores end); a key pin and a driver as drawn; the pick (Work/Pick) levers about
    -- FULCRUM, the keyhole's lip on the box's outer face, where its shaft's centre line (art row
    -- SHAFT_Y) rests; its hook's tip is art pixel TIP_X, TIP_Y. The gold band runs BAND_X0..BAND_X1.
    local SHEAR_Y, BORE_TOP, BORE_W, KEYWAY_TOP = 166, 26, 26, 236
    local PIN_W, KEY_H, DRIVER_H = 22, 56, 76
    local FULCRUM_X, FULCRUM_Y, TIP_X, TIP_Y, SHAFT_Y = 360, 302, 712, 8, 58
    local BAND_X0, BAND_X1 = 420, 780
    local TURN, SHIVER = 2, 1.2
    -- In a round's work the survivor rakes the pick in and out along the keyway, the pins left as
    -- they are: the slide either way, art px, its tilt, radians, and its pace, radians a second.
    local WORK_RAKE, WORK_TILT, WORK_PACE = 8, 0.02, 2 * math.pi / 1.0
    -- A key pin's top at rest: `line` of the travel under the shear line.
    local REST_TOP = SHEAR_Y + P.line * P.travel
    local GOLD = { r = 0.98, g = 0.80, b = 0.28 }
    local SET = { r = 0.55, g = 1, b = 0.55 }
    local DIM = { r = 0.45, g = 0.45, b = 0.48 }
    local HOUSING_BORE = { r = 0.07, g = 0.075, b = 0.08 }
    local PLUG_BORE = { r = 0.09, g = 0.075, b = 0.05 }
    local SIDES = { -1, 1 }
    -- The band's fill: idle, warmed while the binding pin is stiff under it, lit while it is in it
    -- (pulsing up to BAND_PULSE more, PULSE_PACE radians a second), and jammed.
    local BAND_IDLE, BAND_WARM, BAND_LIT, BAND_PULSE, BAND_JAM = 0.22, 0.34, 0.42, 0.16, 0.38
    local PULSE_PACE = 2 * math.pi * 2.2
    -- The pin just set, over SET_MS of the clear's flash: its driver hops up to HOP px off the plug
    -- and lands, a smaller hop after, and its key pin falls from the shear line to rest.
    local SET_MS, HOP = 180, 5

    --- Has the plug turned its hair: a pin set, and the tension not lost to a jam.
    local function turned(g)
        if g.phase == "fail" and g.reason == "pick_over" then return false end
        for _, h in ipairs(g.handles) do if h.set then return true end end
        return false
    end

    --- Is `h` drawn set: set, and not dropped with the rest while a jam is held.
    local function shownSet(g, h)
        return h.set and not (g.phase == "fail" and g.reason == "pick_over")
    end

    local function rect(win, x, y, s, x0, y0, w, h, a, c)
        win:drawRect(math.floor(x + x0 * s), math.floor(y + y0 * s), math.max(1, math.floor(w * s)),
            math.max(1, math.floor(h * s)), a, c.r, c.g, c.b)
    end

    --- How far the binding pin trembles under the pick now, art px: only once it is past where it is felt.
    local function shiverOf(g, h)
        local r = g.r
        if h == nil or r == nil or not h.held or h.pin ~= r.binding or r.feelAt == nil or h.lift < r.feelAt then
            return 0
        end
        return math.sin(g.t * 70) * SHIVER
    end

    --- How far into its landing the pin `h` is, 0 .. 1, while the clear that set it flashes; nil after.
    local function landingOf(win, g, h)
        local f, r = win.flash, g.r
        if f == nil or f.name ~= "good" or g.phase ~= "work" or r == nil or h.pin ~= r.binding then return nil end
        local u = (M.workNowMs() - f.at) / SET_MS
        if u < 0 or u >= 1 then return nil end
        return u
    end

    --- One pin's stack: spring, driver and key pin, `a` faded; `body` leaves the spring out. With
    --- `landing` (the picture's own pins, never the ghost's) the pin just set lands.
    local function pin(win, g, h, x, y, s, a, body, landing)
        local r = g.r or {}
        local px, shift = h.from[1], turned(g) and TURN or 0
        local tint
        local tried = g.tried ~= nil and r.place ~= nil and g.tried[r.place] or {}
        if tried[h.pin] and not h.set then tint = DIM end
        local driverBottom, keyTop
        if shownSet(g, h) then
            driverBottom, keyTop = SHEAR_Y, REST_TOP
            local u = landing and landingOf(win, g, h)
            if u then
                local fade = 1 - u
                driverBottom = SHEAR_Y - HOP * math.abs(math.sin(2 * math.pi * u)) * fade * fade
                keyTop = SHEAR_Y + (REST_TOP - SHEAR_Y) * math.min(1, 2 * u) ^ 2
            end
        else
            keyTop = REST_TOP - h.lift * P.travel
            driverBottom = keyTop
            px = px + shiverOf(g, h)
        end
        local driverTop = driverBottom - DRIVER_H
        local function at(v) return math.floor(x + (v - PIN_W / 2) * s) end
        if not body then
            N.draw(win, "Work/Spring", at(h.from[1]), math.floor(y + BORE_TOP * s), math.floor(PIN_W * s),
                math.max(1, math.floor((driverTop - BORE_TOP) * s)), a, tint and tint.r, tint and tint.g, tint and tint.b)
        end
        local dc = shownSet(g, h) and SET or tint
        if h.held and M.roundPickOnLine(g) then tint = N.good end
        N.draw(win, "Work/Pin_Driver", at(shownSet(g, h) and h.from[1] or px), math.floor(y + driverTop * s),
            math.floor(PIN_W * s), math.floor(DRIVER_H * s), a, dc and dc.r, dc and dc.g, dc and dc.b)
        N.draw(win, "Work/Pin_Key", at(px + shift), math.floor(y + keyTop * s), math.floor(PIN_W * s),
            math.floor(KEY_H * s), a, tint and tint.r, tint and tint.g, tint and tint.b)
    end

    --- The pick: slid to g.pickX and turned about the fulcrum so its tip lifts the pin over it,
    --- raked by the survivor's `hands` in the work (the picture's own pick, never the ghost's).
    local function pick(win, g, x, y, s, a, hands)
        if g.pickX == nil then return end
        local h = M.roundPickUnder(g)
        local lift = (h ~= nil and not shownSet(g, h)) and h.lift * P.travel or 0
        local hook = SHAFT_Y - TIP_Y
        local d = g.pickX - FULCRUM_X
        -- Slid in by u along its own shaft and turned by `turn`, the tip lands on (pickX, its rest
        -- less the lift): the rest vector (u, hook) turned onto (d, hook + lift).
        local u = math.sqrt(d * d + 2 * hook * lift + lift * lift)
        local turn = math.atan2(hook + lift, d) - math.atan2(hook, u)
        local rake = hands and g.phase == "work" and math.sin(g.t * WORK_PACE) or 0
        -- Its hook stays under the binding pin as that trembles.
        local shiver = shiverOf(g, h)
        N.quad(win, "Work/Pick", x + FULCRUM_X * s, y + FULCRUM_Y * s, TIP_X - u - WORK_RAKE * rake - shiver, SHAFT_Y,
            -turn - WORK_TILT * rake, s, a)
    end

    --- The tick the binding pin gives each notch: a short flash beside its top.
    local function ticks(win, g, x, y, s)
        local r = g.r or {}
        local h = r.binding ~= nil and g.handles[r.binding] or nil
        if h == nil or not h.held or r.feelAt == nil or h.lift < r.feelAt then return end
        local into = (h.lift - math.floor(h.lift / P.notch) * P.notch) / P.notch
        local a = (1 - into) * (1 - into)
        local ty = REST_TOP - h.lift * P.travel
        for _, side in ipairs(SIDES) do
            local x0 = h.from[1] + side * (BORE_W / 2 + 3) - (side < 0 and 8 or 0)
            rect(win, x, y, s, x0, ty - 1, 8, 2, a, N.text)
        end
    end

    --- The ghost's pick and the pin it lifts. The pick runs behind the pins, so the other pins'
    --- bodies go back over it; the ghost shows only after the pins have fallen idle, as the
    --- picture's own.
    local function tools(win, g, x, y, s, a)
        local h = M.roundPickUnder(g)
        pick(win, g, x, y, s, a)
        for _, o in ipairs(g.handles) do
            if o ~= h then pin(win, g, o, x, y, s, 1, true) end
        end
        if h ~= nil and not h.set then pin(win, g, h, x, y, s, a) end
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Pick_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        local r = g.r or {}
        local shift = turned(g) and TURN or 0
        -- The bores: the housing's, then the plug's, a hair along once it has turned.
        for _, h in ipairs(g.handles) do
            local bx = h.from[1] - BORE_W / 2
            rect(win, x, y, s, bx, BORE_TOP, BORE_W, SHEAR_Y - BORE_TOP, 0.92, HOUSING_BORE)
            rect(win, x, y, s, bx + shift, SHEAR_Y, BORE_W, KEYWAY_TOP - SHEAR_Y, 0.92, PLUG_BORE)
        end
        -- The gold band a key pin's top is let go in, edged, and the shear line through it.
        local onLine = M.roundPickOnLine(g)
        if r.lo ~= nil and not g.finished then
            local y0 = SHEAR_Y - (r.hi - P.line) * P.travel
            local y1 = SHEAR_Y + (P.line - r.lo) * P.travel
            local c, a = GOLD, BAND_IDLE
            if g.phase == "fail" and g.reason == "pick_over" then
                c, a = N.bad, BAND_JAM
            elseif onLine then
                c, a = N.good, BAND_LIT + BAND_PULSE * (0.5 + 0.5 * math.sin(g.t * PULSE_PACE))
            elseif g.phase == "play" and M.roundGoal(g) == "stiff" then
                a = BAND_WARM
            end
            rect(win, x, y, s, BAND_X0, y0, BAND_X1 - BAND_X0, y1 - y0, a, c)
            rect(win, x, y, s, BAND_X0, y0, BAND_X1 - BAND_X0, 1, 0.8, c)
            rect(win, x, y, s, BAND_X0, y1 - 1, BAND_X1 - BAND_X0, 1, 0.8, c)
        end
        rect(win, x, y, s, BAND_X0, SHEAR_Y - 1, BAND_X1 - BAND_X0, 2, 0.95, GOLD)
        -- The pick behind the pins: its hook under the one it lifts.
        if not g.finished then pick(win, g, x, y, s, 1, true) end
        local tried = (g.tried ~= nil and r.place ~= nil) and g.tried[r.place] or {}
        for _, h in ipairs(g.handles) do
            pin(win, g, h, x, y, s, 1, false, true)
            if tried[h.pin] and not h.set then
                win:drawTextCentre("X", math.floor(x + h.from[1] * s), math.floor(y + (BORE_TOP + 6) * s),
                    N.bad.r, N.bad.g, N.bad.b, 1, UIFont.Medium)
            end
        end
        -- Let go now: the shear line lit over the pins, across the band.
        if onLine then rect(win, x, y, s, BAND_X0, SHEAR_Y - 1.5, BAND_X1 - BAND_X0, 3, 1, N.good) end
        if not g.finished then ticks(win, g, x, y, s) end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.pick = { draw = draw, tools = tools }
end
