--[[
    SceneForce
    The force's picture (Rounds.KINDS.force): a steel lockbox side on, keyed, a crowbar wedged
    in its lid's seam at the box's right end. The handle's arc is drawn as a track with the white
    bottom mark across it and green past it, where a heave lands; a big arrow right of it points
    the way the bar goes next: down in green to heave, up in the accent while the bar must come
    back up, when the top of the track lights too.
    The bend meter at the top left fills a notch a heave toward its white line; under it the pause
    runs down, and once it has the fill turns red and drains as the lid springs back. The lid's
    free end rests on the bar's tip, both riding up with the bend (Rounds.roundForceBent).
    Each heave, and the last that clears, knocks rust flakes out of the seam; as the pause runs
    out and while the lid springs back, the bar trembles under it.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local F = M.FORCE

    -- tools/dms-ui-art.py: where the crowbar turns (its chisel's end in the seam, Game/Crowbar),
    -- and the lid's hinge (Game/Force_Lid) on the box's top left, the lid's span from it to the
    -- seam's end, where the bar's tip is.
    local BAR_TIP = { 20, 21 }
    local LID_AT, LID_HINGE = { 60, 230 }, { 2, 54 }
    local LID_SPAN = F.pivot[1] - LID_AT[1]
    local DOT = 12
    -- The pause under the meter (Rounds.FORCE.meter).
    local PAUSE_GAP, PAUSE_H = 8, 6
    local AMBER = { r = 0.96, g = 0.70, b = 0.22 }
    local DARK = { r = 0.06, g = 0.06, b = 0.07 }
    local WHITE = { r = 1, g = 1, b = 1 }
    local TRACK = { r = N.TRACK, g = N.TRACK, b = N.TRACK }
    -- In a round's work the survivor heaves on the bar in short strokes: the stroke, a share of
    -- the arc down from where it stands, and its pace, radians a second.
    local WORK_HEAVE, WORK_PACE = 0.06, 2 * math.pi / 1.1
    -- The tremble as the lid pushes back: from the last WARN_LEFT of the pause, the bar's turn
    -- either way growing to TREMBLE, held there while the lid springs back; its pace, radians a second.
    local WARN_LEFT, TREMBLE, TREMBLE_PACE = 0.35, math.rad(0.9), 2 * math.pi * 11
    -- The seam's rust flakes: Work/Drill_Chips (its centre CHIP_C) shrunk to flakes, each thrown
    -- its own way (vx, vy art px a second, its size) and falling, gone in FLAKE_S s.
    local CHIP_C, FLAKE_S, FLAKE_FALL = { 24, 16 }, 0.4, 600
    local FLAKES = { { -120, -130, 0.24 }, { -50, -190, 0.2 }, { 30, -170, 0.22 }, { 80, -110, 0.18 } }
    local RUST = { r = 1, g = 0.62, b = 0.4 }

    local function rect(win, x, y, s, rx, ry, rw, rh, a, c)
        win:drawRect(math.floor(x + rx * s), math.floor(y + ry * s), math.max(1, math.floor(rw * s)),
            math.max(1, math.floor(rh * s)), a, c.r, c.g, c.b)
    end

    local function angleAt(t) return F.a0 + (F.a1 - F.a0) * t end

    local function dab(win, x, y, s, ax, ay, c, a, size)
        local disc = N.art("disc")
        if disc == nil then return end
        local d = (size or DOT) * s
        win:drawTextureScaled(disc, x + ax * s - d / 2, y + ay * s - d / 2, d, d, a, c.r, c.g, c.b)
    end

    --- Where the bar is drawn along its arc: where it is, heaved on by the survivor's `hands` in
    --- the work (the picture's own bar, never the ghost's).
    local function shownT(g, h, hands)
        if not hands or g.phase ~= "work" then return h.t end
        return M.clamp(h.t + WORK_HEAVE * (1 - math.cos(g.t * WORK_PACE)) / 2, 0, 1)
    end

    --- The bar's tremble under the lid pushing back, none while the pause has time to spare.
    local function tremble(g)
        local r = g.r
        if r == nil or r.bend == nil or r.bend <= 0 or (g.phase ~= "ready" and g.phase ~= "play") then return 0 end
        local k = 1
        if not r.springing then k = M.clamp(1 - (1 - r.idle / r.pause) / WARN_LEFT, 0, 1) end
        return TREMBLE * k * math.sin(g.t * TREMBLE_PACE)
    end

    --- Seconds since the window flashed a round's clear, on the work's clock (a pause holds it).
    local function sinceClear(win)
        local f = win.flash
        if f == nil or f.name ~= "good" then return math.huge end
        return (M.workNowMs() - f.at) / 1000
    end

    --- Seconds since the last heave: the round's own pause while it plays, the clear's flash once
    --- the last one cleared it, else forever.
    local function sinceHeave(win, g)
        local r = g.r
        if r == nil or r.bend == nil then return math.huge end
        if g.phase == "work" or g.finished then return sinceClear(win) end
        if g.phase == "play" and r.bend > 0 and not r.springing then return r.idle end
        return math.huge
    end

    --- The rust a heave knocks out of the seam at the bar's tip, `e` s on.
    local function flakes(win, x, y, s, tip, e)
        if e >= FLAKE_S then return end
        local k = e / FLAKE_S
        for i = 1, #FLAKES do
            local d = FLAKES[i]
            local cx = tip[1] + d[1] * e
            local cy = tip[2] + d[2] * e + 0.5 * FLAKE_FALL * e * e
            N.quad(win, "Work/Drill_Chips", x + cx * s, y + cy * s, CHIP_C[1], CHIP_C[2], i * 1.7 + 9 * e, s * d[3],
                0.9 * (1 - k), RUST)
        end
    end

    local function bar(win, g, x, y, s, a, hands)
        local h = g.handles[1]
        if h == nil then return end
        local angle = angleAt(shownT(g, h, hands))
        if hands then angle = angle + tremble(g) end
        N.quad(win, "Game/Crowbar", x + h.pivot[1] * s, y + h.pivot[2] * s, BAR_TIP[1], BAR_TIP[2], angle, s, a)
    end

    local function meter(win, g, x, y, s)
        local r = g.r
        local mx, my, mw, mh = F.meter[1], F.meter[2], F.meter[3], F.meter[4]
        rect(win, x, y, s, mx - 3, my - 3, mw + 6, mh + 6, 0.9, DARK)
        rect(win, x, y, s, mx, my, mw, mh, 0.9, TRACK)
        local fill = M.clamp(r.bend, 0, 1)
        if fill > 0 then rect(win, x, y, s, mx, my, mw * fill, mh, 1, r.springing and N.bad or N.good) end
        -- A notch a heave, so the heaves still to go can be counted.
        local k = r.per
        while k < 1 - 1e-6 do
            rect(win, x, y, s, mx + mw * k - 1, my, 2, mh, 0.8, DARK)
            k = k + r.per
        end
        rect(win, x, y, s, mx + mw - 2, my - 8, 4, mh + 16, 1, WHITE)
        -- The pause left before the lid springs back.
        if r.bend > 0 and not r.springing then
            local left = M.clamp(1 - r.idle / r.pause, 0, 1)
            rect(win, x, y, s, mx, my + mh + PAUSE_GAP, mw * left, PAUSE_H, 0.95, AMBER)
        end
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Force_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        local lift = F.lift * M.roundForceBent(g)
        N.quad(win, "Game/Force_Lid", x + LID_AT[1] * s, y + LID_AT[2] * s, LID_HINGE[1], LID_HINGE[2],
            -math.atan(lift / LID_SPAN), s, 1)
        local r = g.r or {}
        local h = g.handles[1]
        local playing = r.bend ~= nil and h ~= nil and not g.finished and (g.phase == "ready" or g.phase == "play")
        if playing then
            local px, py = h.pivot[1], h.pivot[2]
            -- The track: the top lit while the bar must come back up, green past the mark.
            for i = 0, 48 do
                local t = i / 48
                local c, al = N.line, 0.45
                if t >= F.mark then
                    c, al = N.good, 0.95
                elseif t <= F.rearm and not r.armed then
                    c, al = N.accent, 0.95
                end
                local a = angleAt(t)
                dab(win, x, y, s, px + F.len * math.cos(a), py + F.len * math.sin(a), c, al)
            end
            -- The arrow points the way the bar goes next: down, green, to heave past the mark;
            -- up, in the accent, to bring it back to the lit top.
            local ar = F.arrow
            local cx, cy = ar[1] + ar[3] / 2, ar[2] + py - F.pivot[2] + ar[4] / 2
            N.quad(win, "Game/Force_Arrow", x + cx * s, y + cy * s, ar[3] / 2, ar[4] / 2,
                r.armed and 0 or math.pi, s, 0.9, r.armed and N.good or N.accent)
            -- The bottom mark, across the track.
            local m = angleAt(F.mark)
            for d = -34, 26, 4 do
                dab(win, x, y, s, px + (F.len + d) * math.cos(m), py + (F.len + d) * math.sin(m), WHITE, 1, 8)
            end
        end
        bar(win, g, x, y, s, 1, true)
        if h ~= nil then flakes(win, x, y, s, h.pivot, sinceHeave(win, g)) end
        if playing or g.phase == "fail" then meter(win, g, x, y, s) end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.force = { draw = draw, tools = bar }
end
