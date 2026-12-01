--[[
    SceneClaw
    The claw's picture (Rounds.KINDS.claw): the crate's lid side on with its nails standing in a
    row, the claw hammer hooked under the lit one. The handle's arc is drawn as a track of dots:
    green behind the hammer, amber and heavier over the stuck spots still ahead, the stuck spot in
    hand coloured by its strain and throbbing past the warning. The nail rides up on the claw's tip
    as the handle is rocked back. The strain gauge in the corner fills as the hand pulls ahead
    of a stuck nail: green, amber, then red past the line where the goal says ease off, the
    red end shown faint so the danger is in sight before it fills. The board is drawn over the
    nails, so what is still in the wood stays hidden. Strained past the green the hammer
    trembles, harder toward the split; the nail drawn flies off the claw, turning, the hole puffing
    wood dust, and the work rocks the hammer alone.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local C = M.CLAW

    -- tools/dms-ui-art.py: the hammer's fulcrum (Game/Claw_Hammer), the nail's head underside
    -- centre and its length to the point (Game/Claw_Nail), short enough that the claw rocked all
    -- the way back draws it clear of the board (--check holds these to the art).
    local HAMMER_PIVOT = { 34, 46 }
    local NAIL_HEAD, NAIL_LEN = { 16, 7.5 }, 38
    local DOT = 12
    -- The lit nail's glow: discs of this size and strength behind its head, widest faintest.
    local GLOW = { { 40, 0.16 }, { 30, 0.22 }, { 20, 0.3 } }
    -- The strain gauge, x, y, w, h: top right, clear of the arc and the hammer at every angle.
    local GAUGE = { 560, 26, 200, 16 }
    -- Under this share of the warning line the gauge reads green, then amber up to the line.
    local CALM = 0.6
    -- The stuck spot's throb past the warning, radians a second.
    local THROB = 2 * math.pi * 3
    -- In a round's work the survivor rocks the hammer, the nail riding its claw: the rock either
    -- side, a share of the arc, and its pace, radians a second.
    local WORK_ROCK, WORK_PACE = 0.06, 2 * math.pi / 1.2
    -- The tremble under strain: the hammer's turn either way at full strain, radians, and its
    -- pace, radians a second.
    local TREMBLE, TREMBLE_PACE = math.rad(1.2), 2 * math.pi * 11
    -- The nail drawn: the middle it turns about (Game/Claw_Nail), its rise, drift and spin over
    -- its NAIL_S s off the claw's tip, over by the shortest work (Rounds.ROUND_WORK_MIN).
    local NAIL_MID, NAIL_S = { 16, 36 }, 0.5
    local NAIL_RISE, NAIL_DRIFT, NAIL_SPIN = 100, 40, 6
    -- The hole's wood dust: Work/Drill_Chips (its centre CHIP_C) shrunk to splinters, each thrown
    -- its own way (vx, vy art px a second, its size) and falling, gone in DUST_S s.
    local CHIP_C, DUST_S, DUST_FALL = { 24, 16 }, 0.5, 520
    local DUST = { { -100, -140, 0.28 }, { -30, -190, 0.22 }, { 40, -170, 0.26 }, { 100, -120, 0.2 } }
    local WOOD = { r = 1, g = 0.78, b = 0.52 }

    local function dab(win, x, y, s, ax, ay, c, a, size)
        local disc = N.art("disc")
        if disc == nil then return end
        local d = (size or DOT) * s
        win:drawTextureScaled(disc, x + ax * s - d / 2, y + ay * s - d / 2, d, d, a, c.r, c.g, c.b)
    end

    --- A nail standing in the board, its head's underside at (hx, hy), its point toward (px, below).
    local function nail(win, x, y, s, hx, hy, px)
        local lean = -math.asin(M.clamp((px - hx) / NAIL_LEN, -1, 1))
        N.quad(win, "Game/Claw_Nail", x + hx * s, y + hy * s, NAIL_HEAD[1], NAIL_HEAD[2], lean, s, 1)
    end

    --- Where the hammer is drawn along its arc: where it is, rocked by the survivor's `hands` in
    --- the work (the picture's own hammer, never the ghost's).
    local function shownT(g, h, hands)
        if not hands or g.phase ~= "work" then return h.t end
        return M.clamp(h.t + WORK_ROCK * math.sin(g.t * WORK_PACE), 0, 1)
    end

    --- The hammer's angle as drawn: along its arc, trembling in the survivor's `hands` once the
    --- strain is past the green, from nothing there to TREMBLE at full.
    local function shownAngle(g, h, hands)
        local angle = h.a0 + (h.a1 - h.a0) * shownT(g, h, hands)
        local r = g.r
        if not hands or g.phase ~= "play" or r == nil or r.strain == nil then return angle end
        local calm = C.warn * CALM
        if r.strain <= calm then return angle end
        return angle + TREMBLE * M.clamp((r.strain - calm) / (1 - calm), 0, 1) * math.sin(g.t * TREMBLE_PACE)
    end

    --- Seconds since the window flashed a round's clear, on the work's clock (a pause holds it).
    local function sinceClear(win)
        local f = win.flash
        if f == nil or f.name ~= "good" then return math.huge end
        return (M.workNowMs() - f.at) / 1000
    end

    --- The nail drawn, `e` s on: off the claw's tip where the hammer stands, flying up and
    --- turning, and the dust out of its hole at `holeX`.
    local function drawn(win, h, x, y, s, holeX, e)
        if e >= NAIL_S then return end
        local u = e / NAIL_S
        -- It leaves as it rode the claw (nail()): its head on the tip, leaning to its hole.
        local c = h.a0 + (h.a1 - h.a0) * h.t + C.turn
        local hx = h.pivot[1] + C.claw * math.cos(c)
        local hy = math.min(C.board, h.pivot[2] + C.claw * math.sin(c) + C.head)
        local lean = -math.asin(M.clamp((holeX - hx) / NAIL_LEN, -1, 1))
        local mid = NAIL_MID[2] - NAIL_HEAD[2]
        local mx = hx - mid * math.sin(lean) + NAIL_DRIFT * u
        local my = hy + mid * math.cos(lean) - NAIL_RISE * u * (2 - u)
        N.quad(win, "Game/Claw_Nail", x + mx * s, y + my * s, NAIL_MID[1], NAIL_MID[2], lean + NAIL_SPIN * u, s,
            1 - u * u)
        if e >= DUST_S then return end
        local k = e / DUST_S
        for i = 1, #DUST do
            local d = DUST[i]
            local cx = holeX + d[1] * e
            local cy = C.board + d[2] * e + 0.5 * DUST_FALL * e * e
            N.quad(win, "Work/Drill_Chips", x + cx * s, y + cy * s, CHIP_C[1], CHIP_C[2], i * 1.7 + 9 * e, s * d[3],
                0.9 * (1 - k), WOOD)
        end
    end

    local function hammer(win, g, x, y, s, a, hands)
        local h = g.handles[1]
        if h == nil then return end
        local angle = shownAngle(g, h, hands)
        N.quad(win, "Game/Claw_Hammer", x + h.pivot[1] * s, y + h.pivot[2] * s, HAMMER_PIVOT[1], HAMMER_PIVOT[2],
            angle, s, a)
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Claw_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        local r = g.r or {}
        local h = g.handles[1]
        local n = g.nailCount or 0
        local place = g.finished and n + 1 or (r.place or 1)
        for i = 1, n do
            local nx = M.roundClawNailX(i, n)
            if i > place then
                nail(win, x, y, s, nx, C.board, nx)
            elseif i == place and h ~= nil and g.phase ~= "work" then
                -- The lit nail's head rides the claw's tip; drawn, it has flown (drawn()).
                local c = shownAngle(g, h, true) + C.turn
                local tx, ty = h.pivot[1] + C.claw * math.cos(c), h.pivot[2] + C.claw * math.sin(c)
                local hy = math.min(C.board, ty + C.head)
                -- Lit while it waits on the hand: a soft glow behind its head, as the goal says.
                if not g.finished and (g.phase == "ready" or g.phase == "play") then
                    for _, glow in ipairs(GLOW) do
                        dab(win, x, y, s, tx, hy - NAIL_HEAD[2] / 2, N.accent, glow[2], glow[1])
                    end
                end
                nail(win, x, y, s, tx, hy, nx)
            end
        end
        N.draw(win, "Game/Claw_Board", x, math.floor(y + C.board * s), math.floor(M.CANVAS_W * s),
            math.floor((M.CANVAS_H - C.board) * s))
        if h ~= nil and r.x ~= nil and (g.phase == "work" or g.finished) then
            drawn(win, h, x, y, s, r.x, sinceClear(win))
        end
        if h ~= nil and r.binds ~= nil and not g.finished then
            local strain = M.clamp(r.strain or 0, 0, 1)
            local strained = strain >= C.warn and N.bad or (strain >= C.warn * CALM and N.accent or N.good)
            local stuck = M.roundClawStuck(r)
            -- Past the warning the stuck spot throbs, so the arc says ease off where the eye is.
            local throb = strain >= C.warn and 0.75 + 0.25 * math.sin(g.t * THROB) or 1
            -- The track along the handle's arc: green where the nail is already drawn, amber over
            -- the stuck spots ahead, the one in hand coloured by its strain as the gauge is.
            for i = 0, 48 do
                local t = i / 48
                local c, al, size = N.line, 0.45, DOT
                if t <= r.t then
                    c, al = N.good, 0.95
                else
                    for k = r.on, #r.binds do
                        local b = r.binds[k]
                        if t >= b.at and t <= b.at + b.len then
                            if b == stuck then
                                c, al, size = strained, 0.95 * throb, DOT * 1.4 * throb
                            else
                                c, al, size = N.accent, 0.8, DOT * 1.4
                            end
                        end
                    end
                end
                local a = h.a0 + (h.a1 - h.a0) * t
                dab(win, x, y, s, h.pivot[1] + h.len * math.cos(a), h.pivot[2] + h.len * math.sin(a), c, al, size)
            end
            -- The strain gauge. Flat: the window's crop is the one stencil there can be.
            local bw, bh = math.floor(GAUGE[3] * s), math.floor(GAUGE[4] * s)
            local lx, ly = math.floor(x + GAUGE[1] * s), math.floor(y + GAUGE[2] * s)
            local line = math.floor(bw * C.warn + 0.5)
            win:drawRect(lx, ly, bw, bh, 0.9, N.TRACK, N.TRACK, N.TRACK)
            win:drawRect(lx + line, ly, bw - line, bh, 0.3, N.bad.r, N.bad.g, N.bad.b)
            local c = strained
            local fw = math.floor(bw * strain + 0.5)
            if fw > 0 then win:drawRect(lx, ly, fw, bh, 1, c.r, c.g, c.b) end
            win:drawRect(lx + line, ly - math.floor(3 * s), math.max(1, math.floor(2 * s)), bh + math.floor(6 * s), 0.9,
                N.text.r, N.text.g, N.text.b)
        end
        hammer(win, g, x, y, s, 1, true)
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.claw = { draw = draw, tools = hammer }
end
