--[[
    SceneDial
    The manipulate's picture (Rounds.KINDS.manipulate): the safe's dial on its door, its grip a
    boss on the face, the arrow beside it saying clockwise (red a moment when the hand tries
    back). At the left the stethoscope, its meter rising as the contact nears, and under it the
    trace of what it hears (Rounds.roundDialHears): flat far off, a tap at each mark that passes
    the index, a hum that grows near the contact and a spike on its click. While the dial stands
    in the window to let go in, and only then, the meter, the trace and the index all show green.
    Each mark that passes flicks the index and kicks the meter up a moment; the click swells the
    stethoscope.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local P = M.DIAL

    -- Dial/Plate and Dial/Face shown at FACE_S; Dial/Index's tip (20, 43) on the face's top edge.
    local FACE_S = 320 / 360
    local PLATE_W, FACE_HALF = 320, 128
    local INDEX_TIP = { 20, 43 }
    -- Dial/Face's numbers stand this far from its middle (tools/dms-ui-art.py NUMBER_R).
    local NUMBER_R = 79
    local SCOPE = { 56, 64, 128 }
    local METER = { 56, 222, 10, 14, 30, 4 }    -- x, y, segments, w, h, gap
    local TRACE = { 56, 268, 176, 64 }          -- x, y, w, h
    local ARROW = { 642, 48, 64 }
    local BOSS = 13
    local BACK_MS = 0.6
    local RIPPLE_S = 0.7
    local WHITE = { r = 1, g = 1, b = 1 }
    -- The trace's columns, each COL_S seconds of what the stethoscope heard, the newest at the right.
    local COLS, COL_S = 44, 1 / 30
    -- In a round's work the survivor turns the dial a little either way and back, slowly, its
    -- numbers never far from where it stopped: the turn, radians, and its pace, radians a second.
    local WORK_TURN, WORK_PACE = 0.09, 2 * math.pi / 2.2
    -- A mark passing the index flicks it KICK radians the turn's way about its base, sprung back
    -- over KICK_S (KICK_DAMP s decay, KICK_PACE radians a second); the meter jumps TAP_JUMP of
    -- its height and falls back over JUMP_S. On the contact the stethoscope swells PULSE of its size.
    local KICK, KICK_S, KICK_DAMP, KICK_PACE = math.rad(5), 0.2, 0.045, 2 * math.pi / 0.09
    local TAP_JUMP, JUMP_S = 0.2, 0.25
    local PULSE = 0.08

    -- Each game's trace, by game: { cols = { { level, open } ... }, at = the newest column's index }.
    local traces = setmetatable({}, { __mode = "k" })

    --- The grip, `turn` radians on round the dial's middle from where it is.
    local function boss(win, h, x, y, s, a, turn)
        local gx, gy = M.roundGripOf(h)
        if turn ~= 0 then
            local dx, dy, c, n = gx - P.pivot[1], gy - P.pivot[2], math.cos(turn), math.sin(turn)
            gx, gy = P.pivot[1] + dx * c - dy * n, P.pivot[2] + dx * n + dy * c
        end
        local disc = N.art("disc")
        if disc == nil then return end
        local d = (BOSS * 2 + 4) * s
        win:drawTextureScaled(disc, x + gx * s - d / 2, y + gy * s - d / 2, d, d, a, 0.86, 0.86, 0.82)
        d = BOSS * 2 * s
        win:drawTextureScaled(disc, x + gx * s - d / 2, y + gy * s - d / 2, d, d, a, 0.16, 0.16, 0.18)
    end

    local function face(win, g, x, y, s, a)
        local h = g.handles[1]
        if h == nil then return end
        local turn = g.phase == "work" and WORK_TURN * math.sin(g.t * WORK_PACE) or 0
        N.quad(win, "Dial/Face", x + P.pivot[1] * s, y + P.pivot[2] * s, FACE_HALF, FACE_HALF, turn + h.a - P.top,
            s * FACE_S, a)
        boss(win, h, x, y, s, a, turn)
    end

    --- The trace brought up to the game's clock: a column for every COL_S since the last, each
    --- what the stethoscope hears now, so a tick or a click lands in the column it was heard in.
    local function traceOf(g)
        local tr = traces[g]
        local now = math.floor(g.t / COL_S)
        if tr == nil then
            tr = { cols = {}, at = now }
            for i = 1, COLS do tr.cols[i] = { 0, false } end
            traces[g] = tr
        end
        local add = math.min(COLS, now - tr.at)
        if add > 0 then
            local level, open = M.roundDialHears(g)
            for _ = 1, add do
                table.remove(tr.cols, 1)
                tr.cols[#tr.cols + 1] = { level, open }
            end
            tr.at = now
        end
        return tr
    end

    local function trace(win, g, x, y, s, loud)
        local tx, ty, tw, th = TRACE[1], TRACE[2], TRACE[3], TRACE[4]
        win:drawRect(math.floor(x + tx * s), math.floor(y + ty * s), math.floor(tw * s), math.floor(th * s), 0.72,
            0.04, 0.05, 0.05)
        win:drawRectBorder(math.floor(x + tx * s), math.floor(y + ty * s), math.floor(tw * s), math.floor(th * s), 0.7,
            N.line.r, N.line.g, N.line.b)
        local mid = ty + th / 2
        win:drawRect(math.floor(x + (tx + 2) * s), math.floor(y + mid * s), math.floor((tw - 4) * s), math.max(1,
            math.floor(s)), 0.35, N.line.r, N.line.g, N.line.b)
        local cols = traceOf(g).cols
        local step = (tw - 4) / COLS
        local bw = math.max(1, math.floor((step - 1) * s))
        for i = 1, COLS do
            local level, open = cols[i][1], cols[i][2]
            local half = math.max(0.5, level * (th / 2 - 3))
            local c = open and N.good or N.text
            local al = (0.35 + 0.65 * i / COLS) * (open and 1 or loud)
            win:drawRect(math.floor(x + (tx + 2 + (i - 1) * step) * s), math.floor(y + (mid - half) * s), bw,
                math.max(1, math.floor(half * 2 * s)), al, c.r, c.g, c.b)
        end
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Door_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        local half = PLATE_W / 2
        N.draw(win, "Dial/Plate", math.floor(x + (P.pivot[1] - half) * s), math.floor(y + (P.pivot[2] - half) * s),
            math.floor(PLATE_W * s), math.floor(PLATE_W * s))
        face(win, g, x, y, s, 1)
        local r = g.r or {}
        local _, open = M.roundDialHears(g)
        open = open and not g.finished
        local top = P.pivot[2] - FACE_HALF * FACE_S
        -- In the window: a steady green ring on the number under the index, the cue to let go.
        if open then
            local d = 64 * s
            local ny = P.pivot[2] - NUMBER_R * FACE_S
            N.draw(win, "Work/Ripple", math.floor(x + P.pivot[1] * s - d / 2), math.floor(y + ny * s - d / 2),
                math.floor(d), math.floor(d), 0.9, N.good.r, N.good.g, N.good.b)
        end
        local ic = open and N.good or WHITE
        local tickAge = r.tickAt ~= nil and g.t - r.tickAt or math.huge
        local kick = 0
        if tickAge >= 0 and tickAge < KICK_S then
            kick = -KICK * math.exp(-tickAge / KICK_DAMP) * math.cos(tickAge * KICK_PACE)
        end
        N.quad(win, "Dial/Index", x + P.pivot[1] * s, y + (top - INDEX_TIP[2]) * s, INDEX_TIP[1], 0, kick, s, 1, ic)
        -- A dulled ear hears the contact faint: the ripple, the meter's lit bars and the trace dim with it.
        local loud = math.min(1, 0.5 + 0.5 * (g.cue or 1))
        if r.clickAt ~= nil and g.t - r.clickAt < RIPPLE_S then
            local k = (g.t - r.clickAt) / RIPPLE_S
            local d = (48 + 64 * k) * s
            N.draw(win, "Work/Ripple", math.floor(x + P.pivot[1] * s - d / 2), math.floor(y + top * s - d / 2),
                math.floor(d), math.floor(d), (1 - k) * loud)
        end
        local sd = SCOPE[3]
        if r.clickAt ~= nil and g.t - r.clickAt >= 0 and g.t - r.clickAt < RIPPLE_S then
            local k = 1 - (g.t - r.clickAt) / RIPPLE_S
            sd = SCOPE[3] * (1 + PULSE * k * k)
        end
        local so = (SCOPE[3] - sd) / 2
        N.draw(win, "Work/Stethoscope", math.floor(x + (SCOPE[1] + so) * s), math.floor(y + (SCOPE[2] + so) * s),
            math.floor(sd * s), math.floor(sd * s))
        local mx, my, n, mw, mh, gap = METER[1], METER[2], METER[3], METER[4], METER[5], METER[6]
        local jump = 0
        if tickAge >= 0 and tickAge < JUMP_S then
            local k = 1 - tickAge / JUMP_S
            jump = TAP_JUMP * k * k
        end
        local lit = math.min(n, math.floor(((r.near or 0) + jump) * n + 0.5))
        for i = 1, n do
            local c, al = N.line, 0.55
            if open then
                c, al = N.good, 1
            elseif i <= lit then
                c, al = N.text, (0.45 + 0.55 * i / n) * loud
            end
            local sx = mx + (i - 1) * (mw + gap)
            local sh = mh * (0.45 + 0.55 * i / n)
            win:drawRect(math.floor(x + sx * s), math.floor(y + (my + mh - sh) * s), math.floor(mw * s), math.floor(sh * s),
                al, c.r, c.g, c.b)
        end
        trace(win, g, x, y, s, loud)
        if not g.finished and g.phase ~= "work" then
            local back = r.backAt ~= nil and g.t - r.backAt < BACK_MS
            local c = back and N.bad or WHITE
            N.draw(win, "Dial/Turn_Right", math.floor(x + ARROW[1] * s), math.floor(y + ARROW[2] * s),
                math.floor(ARROW[3] * s), math.floor(ARROW[3] * s), back and 1 or 0.8, c.r, c.g, c.b)
        end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    --- The ghost's hand on the grip only: a second face would show every numeral twice.
    local function grip(win, g, x, y, s, a)
        local h = g.handles[1]
        if h ~= nil then boss(win, h, x, y, s, a, 0) end
    end

    M.ROUND_SCENES.manipulate = { draw = draw, tools = grip }
end
