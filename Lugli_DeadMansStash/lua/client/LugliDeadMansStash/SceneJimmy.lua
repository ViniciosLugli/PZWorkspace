--[[
    SceneJimmy
    The jimmy's picture (Rounds.KINDS.jimmy): the lockbox's latch from above. The lid's plate on
    the left, the body's plate on the right with the gap between them, which opens and closes as
    the body's plate moves; the latch's tongue runs out of the lock case across the gap into the
    keeper. The gap is tinted green while it is wide enough for the blade and red while it is not,
    and two white ticks at its mouth mark that width, so the body's plate's edge passing the right
    tick is green whatever the colour. The screwdriver stands under the mouth, its blade on that
    line; pushed in, its tip meets the tongue's bevel and the tongue backs with it
    (Rounds.roundJimmyBack). The arrow right of the handle points the way, bright while green.
    A notch thrown, the tongue ticks a little past it and settles back; on a slip the driver
    shakes at the mouth.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local J = M.JIMMY

    -- tools/dms-ui-art.py: Game/Jimmy_Jamb's size, the tongue's top left thrown out
    -- (GAME_JIMMY_TONGUE_AT) and its size, the driver's tip in its art (GAME_JIMMY_TIP) and size.
    local JAMB_W, JAMB_H = 368, 224
    local TONGUE_AT, TONGUE_W, TONGUE_H = { 176, 132 }, 232, 58
    local TIP, DRIVER_W, DRIVER_H = { 22, 2 }, 44, 164
    -- The ticks: TICK_W px wide, from TICK_UP over the mouth to TICK_DOWN under it.
    local TICK_W, TICK_UP, TICK_DOWN = 2, 18, 16
    local GAP_ALPHA = 0.55
    -- The picture's dark rim along its top, its soft edge and all (tools/dms-ui-art.py finish_edge):
    -- the gap's tint starts under it.
    local RIM = 3
    -- In a round's work the survivor eases the blade back off the latch and works it up again: how
    -- far back, art px, and the pace, radians a second.
    local WORK_BACK, WORK_PACE = 7, 2 * math.pi / 1.0
    -- The notch's tick: how far past it the tongue jumps, px, its swing's pace, radians a second,
    -- how fast it dies away and when it is gone, s.
    local TICK_PAST, TICK_PACE, TICK_DAMP, TICK_S = 4, 2 * math.pi / 0.18, 9, 0.6
    -- A slip's shake: how far either way, px, how many times a second and for how long.
    local SHAKE, SHAKE_HZ, SHAKE_S = 3, 14, 0.35
    local WHITE = { r = 1, g = 1, b = 1 }
    local DARK = { r = 0.06, g = 0.06, b = 0.07 }

    local function rect(win, x, y, s, rx, ry, rw, rh, a, c)
        win:drawRect(math.floor(x + rx * s), math.floor(y + ry * s), math.max(1, math.floor(rw * s)),
            math.max(1, math.floor(rh * s)), a, c.r, c.g, c.b)
    end

    --- How far past its notch the tongue is, px: a swing dying away from the round's clear (the
    --- window's green flash, on the work's clock, so a pause holds it).
    local function tick(win, g)
        local f = win.flash
        if g.phase ~= "work" or f == nil or f.name ~= "good" then return 0 end
        local age = (M.workNowMs() - f.at) / 1000
        if age < 0 or age >= TICK_S then return 0 end
        return TICK_PAST * math.sin(age * TICK_PACE) * math.exp(-age * TICK_DAMP)
    end

    --- The screwdriver, worked by the survivor's `hands` in the work and shaken by them on a slip
    --- (the picture's own, never the ghost's).
    local function driver(win, g, x, y, s, a, hands)
        if g.handles[1] == nil then return end
        local bx, tip = J.face + J.clear / 2, M.roundJimmyTip(g)
        if hands and g.phase == "work" then tip = tip + WORK_BACK * (1 - math.cos(g.t * WORK_PACE)) / 2 end
        if hands and g.phase == "fail" then
            local age = M.ROUND_FAIL_HOLD - (g.failLeft or 0)
            if age < SHAKE_S then bx = bx + SHAKE * (1 - age / SHAKE_S) * math.sin(age * SHAKE_HZ * 2 * math.pi) end
        end
        N.draw(win, "Game/Jimmy_Driver", math.floor(x + (bx - TIP[1]) * s), math.floor(y + (tip - TIP[2]) * s),
            math.floor(DRIVER_W * s), math.floor(DRIVER_H * s), a)
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Jimmy_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        local r = g.r
        local gap = r ~= nil and M.roundJimmyGap(g) or J.shut
        local shown = r ~= nil and not g.finished and (g.phase == "ready" or g.phase == "play" or g.phase == "fail")
        local green = gap >= J.clear
        if shown then
            local top, c = math.floor(y + RIM * s), green and N.good or N.bad
            win:drawRect(math.floor(x + J.face * s), top, math.max(1, math.floor(gap * s)),
                math.floor(y + J.mouth * s) - top, GAP_ALPHA, c.r, c.g, c.b)
        end
        N.draw(win, "Game/Jimmy_Jamb", math.floor(x + (J.face + gap) * s), y, math.floor(JAMB_W * s),
            math.floor(JAMB_H * s))
        local back = (r ~= nil and M.roundJimmyBack(g) or (g.finished and J.throw or 0)) + tick(win, g)
        N.draw(win, "Game/Jimmy_Tongue", math.floor(x + (TONGUE_AT[1] - back) * s), math.floor(y + TONGUE_AT[2] * s),
            math.floor(TONGUE_W * s), math.floor(TONGUE_H * s))
        driver(win, g, x, y, s, 1, true)
        if not shown then return end
        -- The blade's width at the mouth, each tick lined dark so it reads on the steel and the gap.
        for _, tx in ipairs({ J.face, J.face + J.clear }) do
            rect(win, x, y, s, tx - TICK_W / 2 - 1, J.mouth - TICK_UP - 1, TICK_W + 2, TICK_UP + TICK_DOWN + 2, 0.8, DARK)
            rect(win, x, y, s, tx - TICK_W / 2, J.mouth - TICK_UP, TICK_W, TICK_UP + TICK_DOWN, 1, WHITE)
        end
        local ar = J.arrow
        local c = green and N.good or N.line
        N.draw(win, "Game/Jimmy_Arrow", math.floor(x + ar[1] * s), math.floor(y + ar[2] * s), math.floor(ar[3] * s),
            math.floor(ar[4] * s), green and 0.9 or 0.35, c.r, c.g, c.b)
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.jimmy = { draw = draw, tools = driver }
end
