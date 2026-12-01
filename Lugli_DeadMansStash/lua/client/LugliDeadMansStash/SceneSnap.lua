--[[
    SceneSnap
    The snap's picture (Rounds.KINDS.snap): the olive steel footlocker front on, its padlock on
    the hasp, a crowbar threaded through the shackle with its tip braced on the hasp's leaf,
    levered side to side by its grip. The grip's arc is drawn as a track between the two stops,
    each a mark across it: the stop the next bend is at in the accent (both at first), filling
    green while the bar is held there, red while the bar comes at it too fast; the other dim. A
    row of dots beside the lock counts the round's bends. Brought at a stop too fast the bar
    trembles as the stop warns; the bend that clears the round flashes white at the shackle's crown.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local S = M.SNAP

    -- tools/dms-ui-art.py: the crown drawn again over the bar.
    local CROWN_AT, CROWN_W, CROWN_H = { 376, 78 }, 48, 26
    -- The bend dots: the first's middle, and the step between them, clear of the bar at its stops.
    local PIPS, PIP_STEP = { 456, 116 }, 20
    -- The share of the yank limit from which the coming stop warns red.
    local WARN = 0.75
    local DOT = 12
    local WHITE = { r = 1, g = 1, b = 1 }
    -- In a round's work the survivor rocks the bar against the shackle: the rock either side,
    -- radians, and its pace, radians a second.
    local WORK_ROCK, WORK_PACE = 0.05, 2 * math.pi / 1.3
    -- The tremble of a bar brought in too fast: its turn either way, radians, and its pace,
    -- radians a second.
    local TREMBLE, TREMBLE_PACE = math.rad(1), 2 * math.pi * 11
    -- The clear's flash at the crown: Game/Smash_Burst (white) about its middle, growing from
    -- SPARK_SIZE[1] to SPARK_SIZE[2] art px and turning SPARK_TURN rad as it fades over SPARK_S s.
    local SPARK_MID, SPARK_SIZE, SPARK_TURN, SPARK_S = { 32, 32 }, { 40, 96 }, 0.6, 0.35

    --- Is the bar being brought at its coming stop faster than the stop warns at.
    local function rushed(g, r)
        return g.grab ~= nil and r.at == nil and r.speed ~= nil and r.speed > r.yank * WARN
    end

    --- Seconds since the window flashed a round's clear, on the work's clock (a pause holds it).
    local function sinceClear(win)
        local f = win.flash
        if f == nil or f.name ~= "good" then return math.huge end
        return (M.workNowMs() - f.at) / 1000
    end

    local function dab(win, x, y, s, ax, ay, c, a, size)
        local disc = N.art("disc")
        if disc == nil then return end
        local d = (size or DOT) * s
        win:drawTextureScaled(disc, x + ax * s - d / 2, y + ay * s - d / 2, d, d, a, c.r, c.g, c.b)
    end

    --- The point `r` px out from the crown at an angle of `th`.
    local function at(th, r) return S.pivot[1] + r * math.sin(th), S.pivot[2] + r * math.cos(th) end

    --- The bar, rocked by the survivor's `hands` in the work (the picture's own, never the ghost's).
    local function bar(win, g, x, y, s, a, hands)
        local rock = hands and g.phase == "work" and WORK_ROCK * math.sin(g.t * WORK_PACE) or 0
        if hands and g.phase == "play" and g.r ~= nil and g.r.stop ~= nil and rushed(g, g.r) then
            rock = TREMBLE * math.sin(g.t * TREMBLE_PACE)
        end
        N.quad(win, "Game/Crowbar", x + S.pivot[1] * s, y + S.pivot[2] * s, S.cross[1], S.cross[2],
            math.pi / 2 - M.roundSnapAngle(g) + rock, s, a)
    end

    --- The mark across the track at the stop on `side`, filled green from the inside `fill` of
    --- the way, the rest in `c`.
    local function mark(win, x, y, s, r, side, c, al, fill)
        for d = -30, 30, 4 do
            local px, py = at(side * r.stop, S.len + d)
            local lit = fill > 0 and math.abs(d) <= 30 * fill
            dab(win, x, y, s, px, py, lit and N.good or c, lit and 1 or al, 8)
        end
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Snap_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        local r = g.r or {}
        local playing = r.stop ~= nil and not g.finished and (g.phase == "ready" or g.phase == "play")
        if playing then
            for i = 0, 48 do
                local px, py = at(-r.stop + 2 * r.stop * i / 48, S.len)
                dab(win, x, y, s, px, py, N.line, 0.45)
            end
            local nextSide = M.roundSnapNext(g)
            local fast = rushed(g, r)
            for _, side in ipairs({ -1, 1 }) do
                if nextSide == nil or nextSide == side then
                    local fill = (r.at == side and r.set > 0) and math.min(1, r.press / r.set) or 0
                    mark(win, x, y, s, r, side, fast and N.bad or N.accent, 1, fill)
                else
                    mark(win, x, y, s, r, side, WHITE, 0.35, 0)
                end
            end
            for i = 1, r.need do
                local c, al = N.line, 0.8
                if i <= r.bends then c, al = N.good, 1 end
                dab(win, x, y, s, PIPS[1] + (i - 1) * PIP_STEP, PIPS[2], c, al, 10)
            end
        end
        bar(win, g, x, y, s, 1, true)
        N.draw(win, "Game/Snap_Crown", math.floor(x + CROWN_AT[1] * s), math.floor(y + CROWN_AT[2] * s),
            math.floor(CROWN_W * s), math.floor(CROWN_H * s))
        local e = (g.phase == "work" or g.finished) and sinceClear(win) or math.huge
        if e < SPARK_S then
            local k = e / SPARK_S
            local size = SPARK_SIZE[1] + (SPARK_SIZE[2] - SPARK_SIZE[1]) * k
            N.quad(win, "Game/Smash_Burst", x + S.pivot[1] * s, y + S.pivot[2] * s, SPARK_MID[1], SPARK_MID[2],
                SPARK_TURN * k, s * size / (2 * SPARK_MID[1]), 1 - k * k)
        end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.snap = { draw = draw, tools = bar }
end
