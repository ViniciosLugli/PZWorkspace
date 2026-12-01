--[[
    SceneBypass
    The bypass's picture (Rounds.KINDS.bypass): the keypad safe's wiring, its cover off, the wires
    standing from the terminal block to the harness clamp. The test probe stands under them, its
    needle's point on the wire it touches; the meter right of the wires reads how near that point
    is to the live wire, its needle in the green on it and twitching on a dead one. Held on a wire,
    a ring of dots round the point fills green as it splices; a dead wire sparks there, the ring
    red. A spliced wire keeps a green sleeve over the joint for the rest of the job. While the
    probe waits to be taken, chevrons either side of its grip point the ways it slides. A dead
    wire's spark throws a few sprays of sparks that fall, and the meter's needle kicks and swings
    out its shock; a splice that takes sets it swinging gently as it settles.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local B = M.BYPASS

    -- tools/dms-ui-art.py: the probe's size and its needle's point in it, the sleeve's and the
    -- spark's sizes, the meter's pivot in Game/Bypass_Meter and its sweep (degrees clockwise from
    -- +x, nothing to full), the needle's pivot in Game/Bypass_Needle (--check holds these).
    local PROBE = { 48, 202 }
    local PROBE_TIP = { 24, 2 }
    local SPLICE = { 30, 44 }
    local SPARK = { 80, 80 }
    local PIVOT = { 90, 128 }
    local SWEEP = { 215, 325 }
    local NEEDLE_AT = { 8, 6 }
    -- Where on the sweep the live wire's least reading and a full one stand: the green runs from
    -- the first to the sweep's end, so the peak sits inside it, not on its edge.
    local GREEN = { 0.7, 0.88 }
    -- The splice's ring: DOTS dots RING px round the needle's point, each DOT px across.
    local DOTS, RING, DOT = 24, 24, 7
    -- The chevrons' middle in Game/Snap_Chevron, and how far each sits from the grip.
    local CHEVRON_MID, CHEVRON_OFF = { 14, 18 }, 72
    -- How long a splice's full green ring holds after it took.
    local DONE_S = 0.6
    -- In a round's work the survivor twists the splice, the probe working a little either side of
    -- its wire, never near the next: the twist, art px, and its pace, radians a second.
    local WORK_TWIST, WORK_PACE = 3, 2 * math.pi / 0.8
    -- A dead wire's sprays: one at each of SPRAYS s into the fail, SPARKS sparks of Work/Spark each,
    -- thrown up to THROW px a second up and to the side, falling FALL px/s/s, gone in SPARK_S s.
    local SPRAYS = { 0, 0.22, 0.45 }
    local SPARKS, THROW, FALL, SPARK_S = 5, { 260, 340 }, 1100, 0.35
    -- The needle's swing, degrees, its pace, radians a second, and how fast it dies away: a kick
    -- on a dead wire's spark, a small one as a splice takes.
    local KICK, SETTLE, SWING_PACE, SWING_DAMP = 14, 5, 2 * math.pi / 0.3, 5

    local function dab(win, x, y, s, ax, ay, c, a)
        local disc = N.art("disc")
        if disc == nil then return end
        local d = DOT * s
        win:drawTextureScaled(disc, x + ax * s - d / 2, y + ay * s - d / 2, d, d, a, c.r, c.g, c.b)
    end

    --- A steady pseudo-random 0..1 for the whole number `n`: one spark's own throw.
    local function hash(n)
        local v = math.sin(n * 12.9898) * 43758.5453
        return v - math.floor(v)
    end

    --- The sprays off wire `w`'s point `age` s into the fail.
    local function sprays(win, x, y, s, w, age)
        local cx = M.roundBypassWireX(w)
        for k = 1, #SPRAYS do
            local t = age - SPRAYS[k]
            if t >= 0 and t < SPARK_S then
                local u = t / SPARK_S
                for i = 1, SPARKS do
                    local seed = w * 31 + k * 7 + i
                    local px = cx + (hash(seed + 1) - 0.5) * 2 * THROW[1] * t
                    local py = B.tip - (THROW[2] * (0.35 + 0.65 * hash(seed + 2))) * t + 0.5 * FALL * t * t
                    local d = (10 + 6 * hash(seed + 3)) * (1 - 0.5 * u)
                    N.draw(win, "Work/Spark", math.floor(x + (px - d / 2) * s), math.floor(y + (py - d / 2) * s),
                        math.floor(d * s), math.floor(d * s), 1 - u * u)
                end
            end
        end
    end

    --- The needle's swing now, degrees: a kick dying away from a dead wire's spark, a small one
    --- from a splice taking.
    local function swing(g)
        local r = g.r
        if r == nil then return 0 end
        local age, size = nil, 0
        if g.phase == "fail" and r.spark ~= nil then
            age, size = M.ROUND_FAIL_HOLD - (g.failLeft or 0), KICK
        elseif g.phase == "work" and r.doneAt ~= nil then
            age, size = g.t - r.doneAt, SETTLE
        end
        if age == nil or age < 0 then return 0 end
        return size * math.sin(age * SWING_PACE) * math.exp(-age * SWING_DAMP)
    end

    --- The probe, twisted by the survivor's `hands` in the work (the picture's own, never the ghost's).
    local function probe(win, g, x, y, s, a, hands)
        if g.handles[1] == nil then return end
        local tx = M.roundBypassTip(g)
        if hands and g.phase == "work" then tx = tx + WORK_TWIST * math.sin(g.t * WORK_PACE) end
        N.draw(win, "Game/Bypass_Probe", math.floor(x + (tx - PROBE_TIP[1]) * s),
            math.floor(y + (B.tip - PROBE_TIP[2]) * s), math.floor(PROBE[1] * s), math.floor(PROBE[2] * s), a)
    end

    local function centred(win, key, size, x, y, s, cx, cy, a, c)
        N.draw(win, key, math.floor(x + (cx - size[1] / 2) * s), math.floor(y + (cy - size[2] / 2) * s),
            math.floor(size[1] * s), math.floor(size[2] * s), a, c and c.r, c and c.g, c and c.b)
    end

    --- The splice's ring round wire `w`'s point: `fill` of its dots in `c`, the rest grey.
    local function ring(win, x, y, s, w, fill, c, a)
        local cx = M.roundBypassWireX(w)
        local lit = math.floor(fill * DOTS + 0.5)
        for i = 0, DOTS - 1 do
            local an = -math.pi / 2 + 2 * math.pi * i / DOTS
            local on = i < lit
            dab(win, x, y, s, cx + RING * math.cos(an), B.tip + RING * math.sin(an), on and c or N.line,
                (on and 1 or 0.55) * a)
        end
    end

    local function meter(win, g, x, y, s)
        local m = B.meter
        N.draw(win, "Game/Bypass_Meter", math.floor(x + m[1] * s), math.floor(y + m[2] * s), math.floor(m[3] * s),
            math.floor(m[4] * s))
        local k, live = M.clamp(g.needle or 0, 0, 1), M.roundBypassLive()
        local at = GREEN[1] + (k - live) / (1 - live) * (GREEN[2] - GREEN[1])
        if k < live then at = k / live * GREEN[1] end
        local angle = math.rad(M.clamp(SWEEP[1] + (SWEEP[2] - SWEEP[1]) * at + swing(g), SWEEP[1], SWEEP[2]))
        N.quad(win, "Game/Bypass_Needle", x + (m[1] + PIVOT[1]) * s, y + (m[2] + PIVOT[2]) * s, NEEDLE_AT[1],
            NEEDLE_AT[2], angle, s, 1)
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Bypass_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        for w = 1, B.count do
            if g.made ~= nil and g.made[w] then
                centred(win, "Game/Bypass_Splice", SPLICE, x, y, s, M.roundBypassWireX(w), B.tip, 1, N.good)
            end
        end
        local r = g.r or {}
        if g.phase == "fail" and r.spark ~= nil then
            local fade = M.clamp((g.failLeft or 0) / M.ROUND_FAIL_HOLD, 0, 1)
            centred(win, "Game/Bypass_Spark", SPARK, x, y, s, M.roundBypassWireX(r.spark), B.tip, fade)
            sprays(win, x, y, s, r.spark, M.ROUND_FAIL_HOLD - (g.failLeft or 0))
        end
        probe(win, g, x, y, s, 1, true)
        if g.phase == "fail" and r.spark ~= nil then
            ring(win, x, y, s, r.spark, 1, N.bad, M.clamp((g.failLeft or 0) / M.ROUND_FAIL_HOLD, 0.3, 1))
        elseif g.phase == "work" and r.doneAt ~= nil and r.on ~= nil and g.t - r.doneAt < DONE_S then
            ring(win, x, y, s, r.on, 1, N.good, 1 - (g.t - r.doneAt) / DONE_S)
        elseif (g.phase == "ready" or g.phase == "play") and r.on ~= nil and not g.made[r.on] then
            ring(win, x, y, s, r.on, r.fill or 0, N.good, 1)
        end
        meter(win, g, x, y, s)
        -- Hands off the probe, the ways it slides from where it stands.
        local h = g.handles[1]
        if h ~= nil and not g.finished and g.grab == nil and (g.phase == "ready" or g.phase == "play") then
            local gx, gy = M.roundGripOf(h)
            if h.t < 0.98 then
                N.quad(win, "Game/Snap_Chevron", x + (gx + CHEVRON_OFF) * s, y + gy * s, CHEVRON_MID[1], CHEVRON_MID[2],
                    0, s, 0.9, N.accent)
            end
            if h.t > 0.02 and gx - CHEVRON_OFF - CHEVRON_MID[1] >= 0 then
                N.quad(win, "Game/Snap_Chevron", x + (gx - CHEVRON_OFF) * s, y + gy * s, CHEVRON_MID[1], CHEVRON_MID[2],
                    math.pi, s, 0.9, N.accent)
            end
        end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.bypass = { draw = draw, tools = probe }
end
