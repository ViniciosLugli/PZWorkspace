--[[
    SceneDrill
    The drill's picture (Rounds.KINDS.drill): the door's edge cut through, an eggbeater drill
    boring into it, its wheel turned by the knob, and behind the steel the lock it bores toward,
    dim while the bore is far and clear once the tip is in its case. The hard layers wait in the
    steel as dark bands; the one the round bores is lit. The speed gauge under the drill shows
    the green band the flywheel is brought up to, amber past it, red where the bit skates; the
    turns done fill under it. The bit glows as the drill heats and buzzes as the flywheel spins
    up; a layer bored through sends a green ripple out from the tip.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local D = M.DRILL

    -- tools/dms-ui-art.py: the steel's edges and the bore's line; the wheel's centre; Game/Drill_Bit's
    -- centre line and where it sits on the wheel's hub, its chuck under the rim. Rounds.DRILL's
    -- travel ends with the wheel's rim on the skin, never in the steel (--check holds it to the art).
    local FACE, AXIS, TOP, BOT = 520, 210, 26, 374
    local WHEEL_C = { 100, 100 }
    local BIT_W, BIT_H, BIT_FROM = 290, 48, -20
    -- Game/Drill_Bit and Drill_Bit_1.., its flutes wound on a share of a turn each; the bit turns
    -- GEAR times for a turn of the wheel (the crown wheel on its pinion). In a round's work the
    -- survivor cranks the wheel at WORK_CRANK radians a second.
    local BIT_FRAMES = 4
    local BIT_KEYS = {}
    for k = 1, BIT_FRAMES - 1 do BIT_KEYS[k] = "Game/Drill_Bit_" .. k end
    local GEAR, WORK_CRANK = 3, 2 * math.pi * 1.2
    local BORE_H = 16
    -- A hard layer's band is as thick as the turns it takes: px a turn, the least, the most.
    local BAND_PER, BAND_LEAST, BAND_MOST = 3, 4, 16
    -- The lock's case behind the steel, x0, y0, x1, y1 (the backdrop's; its bolt and the jamb
    -- above it): veiled in the hollow's dark by VEIL while the bore is far, the veil lifting as
    -- the tip nears it, gone once the tip is in its front wall.
    local LOCK = { 674, 96, 782, 324 }
    local VEIL = 0.6
    local HOLLOW = { r = 40 / 255, g = 37 / 255, b = 35 / 255 }
    -- The gauge under the drill, x, y, w, h, and the turns' bar under it.
    local GAUGE = { 60, 336, 400, 16 }
    local TURNS_H, TURNS_GAP = 6, 6
    local ARROW = { 52, -150 }
    local HARD = { r = 0.34, g = 0.40, b = 0.50 }
    local AMBER = { r = 0.96, g = 0.70, b = 0.22 }
    local DARK = { r = 0.06, g = 0.06, b = 0.07 }
    local WHITE = { r = 1, g = 1, b = 1 }
    local BORE = { r = 0.07, g = 0.06, b = 0.06 }
    -- Work/Drill_Sparks: 64 px, its spray's source (the bit's lip) at SPARKS_FROM, landed on the
    -- tip; a fresh spray SPARK_RATE times a second, turned up to SPARK_TURN rad either way.
    local SPARKS_FROM = { 62, 2 }
    local SPARKS_SIZE, SPARK_RATE, SPARK_TURN = 64, 30, 0.3
    -- Work/Drill_Chips (48x32, its centre CHIP_C) shrunk to a shaving: CHIPS of them, each thrown
    -- back out of the bore's mouth, falling and fading out over CHIP_LIFE s before the next.
    local CHIP_C = { 24, 16 }
    local CHIPS, CHIP_LIFE, CHIP_FALL = 5, 0.8, 420
    -- The bit buzzes with the flywheel: up to BUZZ art px off its line at the skate's speed, a new
    -- offset BUZZ_RATE times a second. A layer bored through: a green ripple at the tip, grown from
    -- BURST_FROM to BURST_TO px over BURST_MS of the window's flash.
    local BUZZ, BUZZ_RATE = 1, 45
    local BURST_MS, BURST_FROM, BURST_TO = 450, 24, 96

    local function rect(win, x, y, s, rx, ry, rw, rh, a, c)
        win:drawRect(math.floor(x + rx * s), math.floor(y + ry * s), math.max(1, math.floor(rw * s)),
            math.max(1, math.floor(rh * s)), a, c.r, c.g, c.b)
    end

    --- Where the drill is now: it rides forward with the bar, through the work phase too (in a
    --- round the bar stands, so this is the knob's own pivot then).
    local function pivotOf(g)
        return M.roundDrillPivot(g)
    end

    local function heatOf(win)
        local a = win.action
        local v = a ~= nil and (a.workShown or (type(M.workView) == "function" and M.workView(a) or nil)) or nil
        return v ~= nil and v.heat or 0, v ~= nil and v.red == true, v ~= nil and v.resting == true
    end

    --- A steady pseudo-random 0..1 for the whole number `n`: one particle's own throw.
    local function hash(n)
        local v = math.sin(n * 12.9898) * 43758.5453
        return v - math.floor(v)
    end

    --- The spray off the bit's lip at the tip, a new one every 1/SPARK_RATE s.
    local function sparks(win, g, x, y, s, tip, axis, size)
        local k = math.floor(g.t * SPARK_RATE)
        local turn = (hash(k * 3 + 1) - 0.5) * 2 * SPARK_TURN
        local grow = size / SPARKS_SIZE * (0.8 + 0.35 * hash(k * 3 + 2))
        N.quad(win, "Work/Drill_Sparks", x + tip * s, y + axis * s, SPARKS_FROM[1], SPARKS_FROM[2], turn, s * grow,
            0.65 + 0.3 * hash(k * 3 + 3))
    end

    --- The swarf the bit throws back out of the bore's mouth: each shaving flies off, tumbles,
    --- falls clear of the skin and is gone by the end of its life, its next one thrown anew.
    local function chips(win, g, x, y, s, mouth)
        for i = 0, CHIPS - 1 do
            local c = g.t / CHIP_LIFE + i / CHIPS
            local n = math.floor(c)
            local u, seed = c - n, (n * CHIPS + i) * 7
            local t = u * CHIP_LIFE
            local cx = mouth - 4 - (60 + 70 * hash(seed + 1)) * t
            local cy = AXIS + (hash(seed + 2) - 0.5) * BORE_H * 0.6 - (20 + 50 * hash(seed + 3)) * t
                + 0.5 * CHIP_FALL * t * t
            local spin = hash(seed + 4) * 2 * math.pi + (hash(seed + 5) - 0.5) * 14 * t
            N.quad(win, "Work/Drill_Chips", x + cx * s, y + cy * s, CHIP_C[1], CHIP_C[2], spin,
                s * (0.28 + 0.12 * hash(seed + 6)), 0.9 * (1 - u))
        end
    end

    --- The wheel's turn as drawn: the knob's, cranked on by the survivor's `hands` in the work
    --- (the picture's own wheel, never the ghost's).
    local function shownA(g, h, hands)
        if hands and g.phase == "work" then return h.a + WORK_CRANK * g.t end
        return h.a
    end

    local function crank(win, g, x, y, s, a, hands)
        local h = g.handles[1]
        if h == nil then return end
        local px, py = pivotOf(g)
        N.quad(win, "Game/Drill_Wheel", x + px * s, y + py * s, WHEEL_C[1], WHEEL_C[2], shownA(g, h, hands), s, a)
    end

    local function wheel(win, g, x, y, s, a) crank(win, g, x, y, s, a, false) end

    --- The bit's frame: its flutes wound on as the wheel turns, GEAR turns of the bit a turn.
    local function bitFrame(g)
        local h = g.handles[1]
        if h == nil then return "Game/Drill_Bit" end
        local turns = shownA(g, h, true) * GEAR / (2 * math.pi)
        local k = math.floor(turns * BIT_FRAMES) % BIT_FRAMES
        if k ~= k or k < 1 then return "Game/Drill_Bit" end
        return BIT_KEYS[k]
    end

    --- How far off its line the bit is drawn now: a buzz that grows with the flywheel's speed,
    --- still while nothing turns it, frozen with the game's clock.
    local function buzzOf(g, resting)
        local r = g.r
        if g.finished or resting or r == nil or r.speed == nil or r.over == nil then return 0 end
        if g.phase ~= "ready" and g.phase ~= "play" and g.phase ~= "work" then return 0 end
        local k = math.floor(g.t * BUZZ_RATE)
        return (hash(k * 5 + 11) - 0.5) * 2 * BUZZ * M.clamp(r.speed / r.over, 0, 1)
    end

    --- The layer just bored through: a green ripple spreading from the tip while the clear's flash lasts.
    local function burst(win, g, x, y, s, tip)
        local f = win.flash
        if f == nil or f.name ~= "good" or g.phase ~= "work" then return end
        local age = M.workNowMs() - f.at
        if age < 0 or age >= BURST_MS then return end
        local k = age / BURST_MS
        local d = (BURST_FROM + (BURST_TO - BURST_FROM) * (1 - (1 - k) * (1 - k))) * s
        N.draw(win, "Work/Ripple", math.floor(x + tip * s - d / 2), math.floor(y + AXIS * s - d / 2), math.floor(d),
            math.floor(d), 0.9 * (1 - k), N.good.r, N.good.g, N.good.b)
    end

    --- The speed gauge: grey under the band, green in it, amber over it, red where the bit skates.
    local function gauge(win, g, x, y, s)
        local r = g.r
        local top = r.over * 1.3
        local gx, gy, gw, gh = GAUGE[1], GAUGE[2], GAUGE[3], GAUGE[4]
        local function at(v) return gw * M.clamp(v / top, 0, 1) end
        rect(win, x, y, s, gx - 2, gy - 2, gw + 4, gh + 4, 0.9, DARK)
        rect(win, x, y, s, gx, gy, at(r.lo), gh, 0.9, N.line)
        rect(win, x, y, s, gx + at(r.lo), gy, at(r.hi) - at(r.lo), gh, 0.95, N.good)
        rect(win, x, y, s, gx + at(r.hi), gy, at(r.over) - at(r.hi), gh, 0.9, AMBER)
        rect(win, x, y, s, gx + at(r.over), gy, gw - at(r.over), gh, 0.9, N.bad)
        local nx = gx + at(r.speed)
        rect(win, x, y, s, nx - 2, gy - 6, 4, gh + 12, 1, WHITE)
        local ty = gy + gh + TURNS_GAP
        rect(win, x, y, s, gx, ty, gw, TURNS_H, 0.9, DARK)
        rect(win, x, y, s, gx, ty, gw * M.clamp(r.done / r.need, 0, 1), TURNS_H, 1, N.good)
    end

    -- Each safe's own door edge and lock by the box worked (Rounds g.box); the dial safe's otherwise.
    local BACKDROPS = { keypadsafe = "Game/Drill_Backdrop_Keypad" }

    local function draw(win, g, x, y, s)
        N.draw(win, BACKDROPS[g.box] or "Game/Drill_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        local r = g.r or {}
        local px, py = pivotOf(g)
        local tip = px + D.reach
        -- The hard layers this session bores, each where its round begins and as thick as its
        -- turns; the one now lit.
        local saved = g.saved or 0
        for i = 1, g.rounds do
            local bx = FACE + D.travel * (saved + (1 - saved) * (i - 1) / g.rounds)
            local bw = M.clamp(BAND_PER * (g.needs ~= nil and g.needs[i] or 1), BAND_LEAST, BAND_MOST)
            local now = i == g.index and not g.finished and g.phase ~= "work"
            rect(win, x, y, s, bx, TOP, bw, BOT - TOP, now and 0.95 or 0.7, now and N.accent or HARD)
        end
        if tip > FACE then rect(win, x, y, s, FACE - 12, AXIS - BORE_H / 2, tip - FACE + 12, BORE_H, 0.95,
            BORE) end
        local veil = VEIL * (1 - M.clamp((tip - FACE) / (LOCK[1] - FACE), 0, 1))
        if veil > 0 then rect(win, x, y, s, LOCK[1], TOP, LOCK[3] - LOCK[1], LOCK[4] - TOP, veil, HOLLOW) end
        local heat, red, resting = heatOf(win)
        local axis = AXIS + buzzOf(g, resting)
        local bitTint = 1 - 0.35 * M.clamp((heat - 0.5) * 2, 0, 1)
        N.draw(win, bitFrame(g), math.floor(x + (px + BIT_FROM) * s), math.floor(y + (axis - BIT_H / 2) * s),
            math.floor(BIT_W * s), math.floor(BIT_H * s), 1, 1, bitTint, bitTint)
        if heat > 0.5 then
            local d = 96 * s
            N.draw(win, "Work/Heat_Soak", math.floor(x + tip * s - d / 2), math.floor(y + axis * s - d / 2),
                math.floor(d), math.floor(d), M.clamp((heat - 0.5) * 2, 0, 1) * (red and 1 or 0.7))
        end
        local h = g.handles[1]
        local boring = h ~= nil and h.held and r.speed ~= nil and r.speed >= r.lo and r.speed <= r.hi
        if not g.finished and not resting and (boring or g.phase == "work") then
            sparks(win, g, x, y, s, tip, axis, g.phase == "work" and 40 or 56)
            chips(win, g, x, y, s, math.min(tip, FACE))
        end
        burst(win, g, x, y, s, tip)
        crank(win, g, x, y, s, 1, true)
        if r.lo ~= nil and not g.finished and g.phase ~= "work" then
            gauge(win, g, x, y, s)
            N.draw(win, "Dial/Turn_Right", math.floor(x + (px + ARROW[1]) * s), math.floor(y + (py + ARROW[2]) * s),
                math.floor(64 * s), math.floor(64 * s), 0.85)
        end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.drill = { draw = draw, tools = wheel }
end
