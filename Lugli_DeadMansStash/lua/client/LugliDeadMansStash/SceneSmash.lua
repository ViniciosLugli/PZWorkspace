--[[
    SceneSmash
    The smash's picture (Rounds.KINDS.smash): the nailed crate front on, its hasp over the lid's
    front edge, the sledge's butt on the floor and its head resting on the hasp's knuckle. The
    grip's arc is the power track: grey where the blow is too soft, green in the band, thin and
    red past it to the track's end, a white mark where the red begins. The dabs swell as the
    sledge is drawn back over them; chevrons ahead of the grip point the way up. Let go, it
    swings down. A blow that lands bursts bright and flat on the knuckle, throws three puffs of
    dust off it, kicks the head back up a little and knocks the hasp further askew (Rounds.roundSmashStage); the last tears it away, the head drops onto the lid and the
    torn hasp topples over its padlock onto the floor. A soft blow puffs grey and hops back off
    the knuckle; a hard one glances off it and skids the sledge along the floor, the head
    scraping onto the lid in front of the hasp.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local S = M.SMASH

    -- tools/dms-ui-art.py: the sledge's butt (Game/Smash_Sledge), where it turns on the floor.
    local BUTT = { 16, 52 }
    local DOT, FULL, THIN = 12, 18, 7
    -- The window's ring radius over a grip's r, lit and held (GameWindow.lua), and the chevrons'
    -- spacing along the track, art px.
    local RING_LIT, RING_HELD = 1.3, 1.05
    local CHEVRON_GAP, CHEVRON_STEP = 16, 24
    -- How the fails play out over their hold: the soft blow's hop, the hard one's skid.
    local HOP, HOP_S, SKID_S = 0.1, 0.32, 0.18
    -- tools/dms-ui-art.py: the hasp's pieces' top left on the picture (Game/Smash_Hasp_*), the
    -- knuckle's top where the head lands (GAME_SMASH_HASP), the torn hasp's leaf foot on its
    -- piece (GAME_SMASH_LEAF_FOOT) and on the picture, and the turn it topples through
    -- (GAME_SMASH_TORN_REST); the lid's top.
    local HASP_AT, KNUCKLE, LID = { 294, 269 }, { 330, 275 }, 281
    local HASP_KEYS = {}
    for stage = 0, 3 do HASP_KEYS[stage] = "Game/Smash_Hasp_" .. stage end
    local FOOT, FOOT_AT, TOPPLE, TOPPLE_S = { 36, 74 }, { 330, 375 }, math.rad(90), 0.4
    -- The impact: the burst's size and time, the hard blow's scrape along the lid to where it lands.
    local BURST, BURST_S, SCRAPE_S, SCRAPE_TO = 64, 0.3, 0.6, 387
    local WHITE = { r = 1, g = 1, b = 1 }
    local DUST = { r = 0.72, g = 0.66, b = 0.56 }
    -- A blow that lands: the head kicks back up off the knuckle, a share of the arc, and settles
    -- in KICK_S s; a flat white flash, FLAT art px wide and high, spreads on the knuckle over
    -- FLAT_S s; three dust puffs (discs) are thrown off it (art px over their PUFF_S s), growing
    -- from PUFF_SIZE[1] to PUFF_SIZE[2].
    local KICK, KICK_S = 0.035, 0.2
    local FLAT, FLAT_S = { 112, 26 }, 0.16
    local PUFFS, PUFF_SIZE, PUFF_S = { { -62, -20 }, { 58, -18 }, { -6, -46 } }, { 18, 44 }, 0.45
    -- In a round's work the survivor taps the hasp with short lifts of the head: the lift, a share
    -- of the handle's arc, and the pace, radians a second.
    local WORK_LIFT, WORK_PACE = 0.07, 2 * math.pi / 1.0

    local function dab(win, x, y, s, ax, ay, c, a, size)
        local disc = N.art("disc")
        if disc == nil then return end
        local d = size * s
        win:drawTextureScaled(disc, x + ax * s - d / 2, y + ay * s - d / 2, d, d, a, c.r, c.g, c.b)
    end

    local function angleAt(h, t) return h.a0 + (h.a1 - h.a0) * t end

    --- Seconds since the head last came down (Rounds keeps when), or forever.
    local function since(g) return g.hitAt ~= nil and g.t - g.hitAt or math.huge end

    --- Where the handle and the blows leave the sledge: its butt's x on the floor and its angle.
    local function restPose(g)
        local h, r = g.handles[1], g.r or {}
        local t = h.t
        if g.phase == "fail" and r.verdict ~= nil then
            local e = since(g)
            if r.verdict == "hard" then
                local k = M.clamp(e / SKID_S, 0, 1)
                return h.pivot[1] + S.miss * k, h.a0 + (S.missAt - h.a0) * k
            end
            t = HOP * math.sin(math.pi * M.clamp(e / HOP_S, 0, 1))
        end
        -- The hasp torn away, the head rests on the lid where it was.
        if t == 0 and M.roundSmashStage(g) == 3 then return h.pivot[1], S.missAt end
        return h.pivot[1], angleAt(h, t)
    end

    --- Where the sledge is drawn: where it rests, lifted a little and let fall by the survivor's
    --- `hands` in a round's work (the picture's own sledge, never the ghost's).
    local function pose(g, hands)
        local px, angle = restPose(g)
        if not hands or g.phase ~= "work" then return px, angle end
        local k = math.sin(g.t * WORK_PACE)
        local h = g.handles[1]
        local e = since(g)
        local kick = (g.hitHow == "good" and e < KICK_S) and KICK * math.sin(math.pi * e / KICK_S) or 0
        return px, angle + (h.a1 - h.a0) * (WORK_LIFT * (k > 0 and k * k or 0) + kick)
    end

    --- The hasp as the blows have left it; torn away, it topples over its padlock to the floor.
    local function hasp(win, g, x, y, s)
        local stage = M.roundSmashStage(g)
        N.piece(win, HASP_KEYS[stage], x, y, s, HASP_AT[1], HASP_AT[2])
        if stage == 3 then
            local k = M.clamp(since(g) / TOPPLE_S, 0, 1)
            N.quad(win, "Game/Smash_Hasp_Torn", x + FOOT_AT[1] * s, y + FOOT_AT[2] * s, FOOT[1], FOOT[2],
                TOPPLE * k * k, s, 1)
        end
    end

    local function burst(win, x, y, s, size, a, c)
        local d = size * s
        N.draw(win, "Game/Smash_Burst", math.floor(x + KNUCKLE[1] * s - d / 2), math.floor(y + KNUCKLE[2] * s - d / 2),
            math.floor(d), math.floor(d), a, c.r, c.g, c.b)
    end

    --- The moment the head comes down: a bright burst where it lands; a grey puff where it
    --- bounces; a glance and a scrape of dust along the lid where it skids.
    local function impact(win, g, x, y, s)
        local e, how = since(g), g.hitHow
        if how == "good" and e < PUFF_S then
            if e < BURST_S then
                local k = e / BURST_S
                burst(win, x, y, s, BURST * (0.8 + 0.6 * k), 1 - k, WHITE)
            end
            if e < FLAT_S then
                local k = e / FLAT_S
                local fw, fh = FLAT[1] * (0.5 + 0.5 * k) * s, FLAT[2] * (1 - 0.4 * k) * s
                N.draw(win, "Game/Smash_Burst", math.floor(x + KNUCKLE[1] * s - fw / 2),
                    math.floor(y + KNUCKLE[2] * s - fh / 2), math.floor(fw), math.floor(fh), 1 - k, 1, 1, 1)
            end
            local k = e / PUFF_S
            local out = k * (2 - k)
            local d = PUFF_SIZE[1] + (PUFF_SIZE[2] - PUFF_SIZE[1]) * k
            for i = 1, #PUFFS do
                local p = PUFFS[i]
                dab(win, x, y, s, KNUCKLE[1] + p[1] * out, KNUCKLE[2] + p[2] * out, DUST, 0.7 * (1 - k), d)
            end
        elseif how == "soft" and e < BURST_S then
            local k = e / BURST_S
            burst(win, x, y, s, BURST * (0.5 + 0.3 * k), 0.8 * (1 - k), N.line)
        elseif how == "hard" and e < SCRAPE_S then
            local k = e / SCRAPE_S
            if e < BURST_S then burst(win, x, y, s, BURST * 0.55, 0.8 * (1 - e / BURST_S), N.line) end
            local reach = KNUCKLE[1] + (SCRAPE_TO - KNUCKLE[1]) * M.clamp(e / SKID_S, 0, 1)
            for ax = KNUCKLE[1] + 14, reach, 7 do
                dab(win, x, y, s, ax, LID - 3, DUST, 0.85 * (1 - k), 9)
            end
        end
    end

    local function sledge(win, g, x, y, s, a, hands)
        local h = g.handles[1]
        if h == nil then return end
        local px, angle = pose(g, hands)
        N.quad(win, "Game/Smash_Sledge", x + px * s, y + h.pivot[2] * s, BUTT[1], BUTT[2], angle, s, a)
    end

    local function track(win, g, x, y, s)
        local h, r = g.handles[1], g.r
        local px, py = h.pivot[1], h.pivot[2]
        local function at(t)
            local a = angleAt(h, t)
            return px + h.len * math.cos(a), py + h.len * math.sin(a)
        end
        for i = 0, 48 do
            local t = i / 48
            local c, al, size = N.line, 0.5, DOT
            if t > r.hi then
                c, al, size = N.bad, 0.95, THIN
            elseif t >= r.lo then
                c, al = N.good, 0.95
            end
            if t <= h.t then size, al = math.max(size, FULL * (size == THIN and 0.6 or 1)), 1 end
            local ax, ay = at(t)
            dab(win, x, y, s, ax, ay, c, al, size)
        end
        -- The white mark where the red begins, across the track.
        local m = angleAt(h, r.hi)
        for d = -22, 22, 4 do
            dab(win, x, y, s, px + (h.len + d) * math.cos(m), py + (h.len + d) * math.sin(m), WHITE, 1, 6)
        end
        -- Chevrons up the soft stretch, past the grip's ring and short of the green.
        if not r.swing then
            local span = h.len * math.abs(h.a1 - h.a0)
            local ring = (h.r or 36) * (h.held and RING_HELD or RING_LIT)
            local t = h.t + (ring + CHEVRON_GAP) / span
            while t < r.lo - CHEVRON_GAP / span do
                local ax, ay = at(t)
                N.quad(win, "Game/Smash_Chevron", x + ax * s, y + ay * s, 16, 16, angleAt(h, t) + math.pi / 2, s, 0.85)
                t = t + CHEVRON_STEP / span
            end
        end
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Smash_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        hasp(win, g, x, y, s)
        local h = g.handles[1]
        if h ~= nil and g.r ~= nil and g.r.lo ~= nil and not g.finished and (g.phase == "ready" or g.phase == "play") then
            track(win, g, x, y, s)
        end
        sledge(win, g, x, y, s, 1, true)
        impact(win, g, x, y, s)
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.smash = { draw = draw, tools = sledge }
end
