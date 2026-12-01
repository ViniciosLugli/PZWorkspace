--[[
    ScenePry
    The pry's picture (Rounds.KINDS.pry): a crate, its lid's seam, and the crowbar wedged in the
    seam at the crate's corner. The handle's arc is drawn as a track: grey where it is safe, the
    green band where the nails give, red past it where the board cracks. The give fills under
    the band, and the lid rises as the work goes on. Past the band toward the red the bar
    trembles, harder near the crack; the nail that gives flies up off the lid's front edge,
    turning, and the seam puffs wood dust.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local P = M.PRY

    -- tools/dms-ui-art.py: where the crowbar turns (its chisel's end in the seam) and the lid's
    -- hinge, in their own pixels.
    local BAR_TIP = { 20, 21 }
    local LID_AT, LID_HINGE, LID_W = { 40, 236 }, { 0, 38 }, 440
    local DOT = 12
    -- The give's bar, x, y, w, h: top right, clear of the arc and the bar at every angle.
    local GIVE = { 560, 30, 200, 12 }
    -- In a round's work the survivor eases the bar down and back along its arc: the swing either
    -- side, a share of the arc, and its pace, radians a second.
    local WORK_SWING, WORK_PACE = 0.05, 2 * math.pi / 1.4
    -- The tremble past the band: the bar's turn either way at the crack's edge, radians, and its
    -- pace, radians a second.
    local TREMBLE, TREMBLE_PACE = math.rad(0.8), 2 * math.pi * 11
    -- The nail that gives: where it leaves the lid (Game/Pry_Lid's own pixels, its top edge), the
    -- middle it turns about (Game/Claw_Nail), its rise, drift and spin over its NAIL_S s, over by
    -- the shortest work (Rounds.ROUND_WORK_MIN).
    local NAIL_ON_LID, NAIL_MID, NAIL_S = { 380, 0 }, { 16, 36 }, 0.5
    local NAIL_RISE, NAIL_DRIFT, NAIL_SPIN = 110, 36, 5
    -- The seam's wood dust: Work/Drill_Chips (its centre CHIP_C) shrunk to splinters, each thrown
    -- its own way (vx, vy art px a second, its size) and falling, gone in DUST_S s.
    local CHIP_C, DUST_S, DUST_FALL = { 24, 16 }, 0.5, 520
    local DUST = { { -110, -150, 0.3 }, { -40, -200, 0.24 }, { 30, -180, 0.28 }, { 90, -130, 0.22 },
                   { -70, -90, 0.2 } }
    local WOOD = { r = 1, g = 0.78, b = 0.52 }

    local function arcPoint(t, r)
        local a = P.a0 + (P.a1 - P.a0) * t
        return P.pivot[1] + r * math.cos(a), P.pivot[2] + r * math.sin(a)
    end

    --- Where the bar is drawn along its arc: where it is, rocked by the survivor's `hands` in the
    --- work (the picture's own bar, never the ghost's).
    local function shownT(g, h, hands)
        if not hands or g.phase ~= "work" then return h.t end
        return M.clamp(h.t + WORK_SWING * math.sin(g.t * WORK_PACE), 0, 1)
    end

    --- The bar's tremble held past the band, none in it: growing to TREMBLE at the crack.
    local function tremble(g, h)
        local r = g.r
        if not h.held or r == nil or r.center == nil or r.gap <= 0 then return 0 end
        local over = (h.t - r.center - r.half) / r.gap
        if over <= 0 then return 0 end
        return TREMBLE * math.min(1, over) * math.sin(g.t * TREMBLE_PACE)
    end

    --- Seconds since the window flashed a round's clear, on the work's clock (a pause holds it).
    local function sinceClear(win)
        local f = win.flash
        if f == nil or f.name ~= "good" then return math.huge end
        return (M.workNowMs() - f.at) / 1000
    end

    local function bar(win, g, x, y, s, a, hands)
        local h = g.handles[1]
        if h == nil then return end
        local angle = P.a0 + (P.a1 - P.a0) * shownT(g, h, hands)
        if hands then angle = angle + tremble(g, h) end
        N.quad(win, "Game/Crowbar", x + P.pivot[1] * s, y + P.pivot[2] * s, BAR_TIP[1], BAR_TIP[2], angle, s, a)
    end

    --- The nail that gave, flying up off the lid turned `lidAngle`, and the seam's dust, `e` s on.
    local function gave(win, x, y, s, lidAngle, e)
        if e >= NAIL_S then return end
        local u = e / NAIL_S
        local dx, dy = NAIL_ON_LID[1] - LID_HINGE[1], NAIL_ON_LID[2] - LID_HINGE[2]
        local cs, sn = math.cos(lidAngle), math.sin(lidAngle)
        local nx = LID_AT[1] + dx * cs - dy * sn + NAIL_DRIFT * u
        local ny = LID_AT[2] + dx * sn + dy * cs - NAIL_RISE * u * (2 - u)
        N.quad(win, "Game/Claw_Nail", x + nx * s, y + ny * s, NAIL_MID[1], NAIL_MID[2], NAIL_SPIN * u, s, 1 - u * u)
        if e >= DUST_S then return end
        local k = e / DUST_S
        for i = 1, #DUST do
            local d = DUST[i]
            local cx = P.pivot[1] + d[1] * e
            local cy = P.pivot[2] + d[2] * e + 0.5 * DUST_FALL * e * e
            N.quad(win, "Work/Drill_Chips", x + cx * s, y + cy * s, CHIP_C[1], CHIP_C[2], i * 1.7 + 9 * e, s * d[3],
                0.9 * (1 - k), WOOD)
        end
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Pry_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        local r = g.r or {}
        local h = g.handles[1]
        -- The track along the handle's arc.
        if r.center ~= nil and not g.finished then
            local disc = N.art("disc")
            local d = DOT * s
            for i = 0, 64 do
                local t = i / 64
                local c, al = N.line, 0.45
                if math.abs(t - r.center) <= r.half then
                    c, al = N.good, 0.95
                elseif t > r.center + r.half + r.gap then
                    c, al = N.bad, 0.85
                end
                local px, py = arcPoint(t, P.len)
                if disc ~= nil then
                    win:drawTextureScaled(disc, x + px * s - d / 2, y + py * s - d / 2, d, d, al, c.r, c.g, c.b)
                end
            end
            -- The give, filling beside the band. Flat: the window's crop is the one stencil there
            -- can be, so N.progress (which crops its fill) cannot draw here.
            local bw, bh = math.floor(GIVE[3] * s), math.floor(GIVE[4] * s)
            local lx, ly = math.floor(x + GIVE[1] * s), math.floor(y + GIVE[2] * s)
            win:drawRect(lx, ly, bw, bh, 0.9, N.TRACK, N.TRACK, N.TRACK)
            local fw = math.floor(bw * M.clamp(r.fill or 0, 0, 1) + 0.5)
            if fw > 0 then win:drawRect(lx, ly, fw, bh, 1, N.good.r, N.good.g, N.good.b) end
        end
        bar(win, g, x, y, s, 1, true)
        -- The lid: up a little with each round's work, and with the lever now.
        local lift = 6 + 40 * M.roundShare(g) + 16 * (h ~= nil and shownT(g, h, true) or 0)
        local lidAngle = -math.atan(lift / LID_W)
        N.quad(win, "Game/Pry_Lid", x + LID_AT[1] * s, y + LID_AT[2] * s, LID_HINGE[1], LID_HINGE[2], lidAngle, s, 1)
        if g.phase == "work" or g.finished then gave(win, x, y, s, lidAngle, sinceClear(win)) end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.pry = { draw = draw, tools = bar }
end
