--[[
    SceneKey
    The key's picture (Rounds.KINDS.key): the box's own lock (the lockbox's keyed front or the
    footlocker's padlock) cut open, the key pushed along its track into
    the keyway, then dragged on down to turn it. The same lock face on at the right turns with
    it, so the drag reads as a turn. A lock that sticks shows where: a red stretch on the turn
    past the point it caught, and a pip for each wiggle it still owes. Pushed in, the key rides
    up and down a little as its cuts pass the pins, flat once seated; turned into the catch the
    face-on head swells a touch, so each wiggle that meets it is felt.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local K = M.KEY

    -- tools/dms-ui-art.py: the key's bow centre in its own pixels (Work/Key), the head's middle
    -- (Game/Key_Turn), the face-on keyway's slot.
    local BOW = { 30, 28 }
    local HEAD = { 100, 24 }
    local DOT = 12
    local SLOT_W, SLOT_H = 10, 56
    local PIP, PIP_GAP = 14, 24
    -- In the work (always after the turn: the key is one round) the survivor works the key a
    -- little either way: the turn, radians, and its pace, radians a second.
    local WORK_TURN, WORK_PACE = 0.06, 2 * math.pi / 0.9
    -- The cuts' play on the push: the key lifts PLAY px over each of CUTS cuts, none at either end.
    local PLAY, CUTS = 2, 5
    -- The catch: the head swells by POP of its size at the catch, none POP_W of the turn either side.
    local POP, POP_W = 0.08, 0.05
    -- Each keyed box's own lock by the box worked (Rounds g.box); the lockbox's otherwise.
    local BACKDROPS = { footlocker = "Game/Key_Backdrop_Footlocker" }

    local function dab(win, x, y, s, ax, ay, c, a)
        local disc = N.art("disc")
        if disc == nil then return end
        local d = DOT * s
        win:drawTextureScaled(disc, x + ax * s - d / 2, y + ay * s - d / 2, d, d, a, c.r, c.g, c.b)
    end

    --- The key, and its head once it turns, worked a little either way by the survivor's `hands`
    --- in the work (the picture's own, never the ghost's).
    local function tools(win, g, x, y, s, a, hands)
        local key, bow = g.handles[1], g.handles[2]
        if key == nil then return end
        local kx, ky = M.roundGripOf(key)
        ky = ky - PLAY * math.sin(key.t * CUTS * math.pi) ^ 2
        N.draw(win, "Work/Key", math.floor(x + (kx - BOW[1]) * s), math.floor(y + (ky - BOW[2]) * s),
            math.floor(260 * s), math.floor(56 * s), a)
        local r = g.r
        if r ~= nil and r.stage == "turn" then
            local work = hands and g.phase == "work" and WORK_TURN * math.sin(g.t * WORK_PACE) or 0
            local ang = K.a0 + (K.a1 - K.a0) * bow.t + work
            local pop = r.stuck and POP * M.clamp(1 - math.abs(bow.t - r.stuckAt) / POP_W, 0, 1) or 0
            N.quad(win, "Game/Key_Turn", x + K.face[1] * s, y + K.face[2] * s, HEAD[1], HEAD[2], ang, s * (1 + pop), a)
        end
    end

    local function draw(win, g, x, y, s)
        N.draw(win, BACKDROPS[g.box] or "Game/Key_Backdrop", x, y, math.floor(M.CANVAS_W * s),
            math.floor(M.CANVAS_H * s))
        local r = g.r or {}
        local turning = r.stage == "turn"
        if not g.finished then
            -- The push's track under the key, its seat green; then the turn's, down from the seat,
            -- its end green and, where the lock caught, red past the catch.
            local below = 40
            for i = 0, 18 do
                local t = i / 18
                local c, al = N.line, turning and 0.25 or 0.55
                if t >= K.seat - 0.03 then c, al = N.good, turning and 0.4 or 0.95 end
                dab(win, x, y, s, K.from[1] + (K.to[1] - K.from[1]) * t, K.from[2] + below, c, al)
            end
            for i = 0, 12 do
                local t = i / 12
                local c, al = N.line, turning and 0.55 or 0.2
                if t >= K.done then c, al = N.good, turning and 0.95 or 0.35 end
                if r.stuck and r.caught and t > r.stuckAt and t <= r.stuckAt + r.force + 0.05 then c, al = N.bad, 0.95 end
                dab(win, x, y, s, K.to[1], K.to[2] + (K.turnTo[2] - K.to[2]) * t, c, al)
            end
        end
        if not turning then
            win:drawRect(math.floor(x + (K.face[1] - SLOT_W / 2) * s), math.floor(y + (K.face[2] - SLOT_H / 2) * s),
                math.floor(SLOT_W * s), math.floor(SLOT_H * s), 0.95, 0.07, 0.06, 0.05)
        end
        tools(win, g, x, y, s, 1, true)
        if r.stuck and r.caught then
            local paid = r.wiggles or 0
            local x0 = K.face[1] - (r.need - 1) * PIP_GAP / 2
            for i = 1, r.need do
                N.pip(win, math.floor(x + (x0 + (i - 1) * PIP_GAP - PIP / 2) * s), math.floor(y + (K.face[2] + 84) * s),
                    math.floor(PIP * s), i <= paid, i <= paid and N.good or N.bad)
            end
        end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.key = { draw = draw, tools = tools }
end
