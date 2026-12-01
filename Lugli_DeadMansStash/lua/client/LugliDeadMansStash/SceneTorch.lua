--[[
    SceneTorch
    The torch's picture (Rounds.KINDS.torch): the safe's own door face (the dial safe's green or
    the keypad safe's grey) with the panel to cut out
    chalked on it. The stretch this round cuts is lit as a lane the flame must stay in, its end
    ringed; the cut so far is a burnt slot, glowing behind the flame. Held at the cut's head the
    steel warms from cherry to white before the cut runs. The flame burns only while the torch is
    held or the survivor works the cut (Rounds.roundHandsOn, the loop's own rule in WorkPanel): it
    catches with a striker's flash and flickers while lit. Resting near the contents, the head of
    the cut cools from cherry to dark as the rest earns its cooling.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat

    -- Work/Torch_Body and Work/Torch_Flame share a frame: the flame's point in its pixels, and the
    -- torch held up and to the right.
    local TIP = { 6, 28 }
    local TORCH_ANGLE = math.rad(-40)
    local CHALK, KERF, EMBER = 8, 14, 14
    local DAB_STEP, EMBER_RUN = 3, 46
    local LANE = { r = 1, g = 0.96, b = 0.84 }
    -- The lane's rails: a dot every RAIL_EVERY dabs, RAIL px across, its inner edge on the width
    -- the cut fails past, at LANE_A until the flame is LANE_WARN of the way to one (or to the
    -- lead it may run ahead of the cut), then warming to red at full strength where the cut fails.
    local RAIL, RAIL_EVERY, LANE_A, LANE_WARN = 4, 2, 0.32, 0.5
    -- A rail dot nearer than its reach to a dab within RAIL_SEEK reaches along the seam is left
    -- out: inside a corner it would sit on the other leg's chalk, inside the lane.
    local RAIL_SEEK = 3
    -- Each safe's own door by the box worked (Rounds g.box); the dial safe's otherwise.
    local DOORS = { keypadsafe = "Game/Door_Backdrop_Keypad" }

    -- The seam's dabs, laid once per seam: its points every DAB_STEP px, with how far along each is.
    local dabCache = setmetatable({}, { __mode = "k" })
    local function dabsOf(seam)
        local d = dabCache[seam]
        if d ~= nil then return d end
        d = {}
        local at = 0
        while at <= seam.len do
            local px, py = M.roundSeamPoint(seam, at)
            d[#d + 1] = { px, py, at }
            at = at + DAB_STEP
        end
        dabCache[seam] = d
        return d
    end

    --- The lane's rail dots for a lane `lane` px each side of the seam, laid once per seam and
    --- lane: { x, y, at } with `at` the dab each stands off.
    local railCache = setmetatable({}, { __mode = "k" })
    local function railsOf(seam, lane)
        local cached = railCache[seam]
        if cached ~= nil and cached.lane == lane then return cached.dots end
        local dabs, dots = dabsOf(seam), {}
        local n, reach = #dabs, lane + RAIL / 2
        local seek = math.min(math.ceil(reach * RAIL_SEEK / DAB_STEP), math.floor((n - 1) / 2))
        local function clear(i, px, py)
            for j = i - seek, i + seek do
                local d = dabs[(j - 1 + n) % n + 1]
                if (d[1] - px) ^ 2 + (d[2] - py) ^ 2 < reach * reach * 0.9999 then return false end
            end
            return true
        end
        for i, p in ipairs(dabs) do
            if i % RAIL_EVERY == 0 then
                local q, o = dabs[math.min(n, i + 1)], dabs[math.max(1, i - 1)]
                local tx, ty = q[1] - o[1], q[2] - o[2]
                local len = math.sqrt(tx * tx + ty * ty)
                if len > 0 then
                    for side = -1, 1, 2 do
                        local rx, ry = p[1] - ty / len * side * reach, p[2] + tx / len * side * reach
                        if clear(i, rx, ry) then dots[#dots + 1] = { rx, ry, p[3] } end
                    end
                end
            end
        end
        railCache[seam] = { lane = lane, dots = dots }
        return dots
    end

    local function dab(win, key, x, y, s, px, py, size, a, c)
        local d = size * s
        N.draw(win, key, math.floor(x + px * s - d / 2), math.floor(y + py * s - d / 2), math.floor(d), math.floor(d), a,
            c and c.r, c and c.g, c and c.b)
    end

    -- How long the flame takes to catch, and how long the striker's flash shows at its point.
    local CATCH_S, FLARE_S, FLARE = 0.12, 0.18, 30
    -- The game time each game's flame caught at, while it burns.
    local litAt = setmetatable({}, { __mode = "k" })

    --- Is the flame burning: the torch held or the cut worked, never in a rest.
    local function burning(win, g)
        local a = win.action
        if a ~= nil and a.workRestMs ~= nil then return false end
        return M.roundHandsOn(g)
    end

    local function torch(win, g, x, y, s, a)
        local h = g.handles[1]
        if h == nil then return end
        local px, py = x + h.x * s, y + h.y * s
        N.quad(win, "Work/Torch_Body", px, py, TIP[1], TIP[2], TORCH_ANGLE, s, a)
        if not burning(win, g) then
            litAt[g] = nil
            return
        end
        local at = litAt[g]
        if at == nil or at > g.t then
            at = g.t
            litAt[g] = at
        end
        local age = g.t - at
        local flicker = 0.86 + 0.08 * math.sin(g.t * 31) + 0.06 * math.sin(g.t * 47 + 1.3)
        N.quad(win, "Work/Torch_Flame", px, py, TIP[1], TIP[2], TORCH_ANGLE, s,
            a * M.clamp(age / CATCH_S, 0, 1) * flicker)
        if age < FLARE_S then
            local d = FLARE * s * (0.6 + 0.4 * age / FLARE_S)
            N.draw(win, "Work/Spark", math.floor(px - d / 2), math.floor(py - d / 2), math.floor(d), math.floor(d),
                a * 0.9 * (1 - age / FLARE_S))
        end
    end

    --- Resting near the contents, the head of the cut cools from cherry to dark as the rest
    --- earns its cooling (WorkPanel's view, credit 0 to 1).
    local function cooling(win, g, x, y, s)
        local a = win.action
        if a == nil or a.workRestMs == nil or g.r == nil then return end
        local v = a.workShown
        local credit = v ~= nil and M.finite(v.credit) or 0
        local hx, hy = M.roundSeamPoint(g.seam, g.r.cut)
        dab(win, "Work/Seam_Puddle_Cherry", x, y, s, hx, hy, 40, 0.85 * (1 - M.clamp(credit, 0, 1)))
    end

    --- How near the held flame is to failing: off the seam still to cut over the lane's half
    --- width, or ahead of the cut along it over the lead allowed, whichever is nearer; 1 is where
    --- the cut fails. 0 while the steel has not run yet, as nothing fails then.
    local function offShare(g)
        local r, h = g.r, g.handles[1]
        if not (r.hot and h ~= nil and h.held) then return 0 end
        local best, bestAt = math.huge, r.cut
        for _, p in ipairs(dabsOf(g.seam)) do
            if p[3] >= r.cut and p[3] <= r.to then
                local d = (h.x - p[1]) ^ 2 + (h.y - p[2]) ^ 2
                if d < best then best, bestAt = d, p[3] end
            end
        end
        return math.max(math.sqrt(best) / r.lane, (bestAt - r.cut) / r.lead)
    end

    --- The lane the flame may wander in: a faint rail each side of the seam still to cut, its
    --- inner edge at exactly the width the cut fails past, warming to red as the flame nears one.
    local function lane(win, g, x, y, s)
        local r, disc = g.r, N.art("disc")
        if disc == nil then return end
        local k = M.clamp((offShare(g) - LANE_WARN) / (1 - LANE_WARN), 0, 1)
        local cr, cg, cb = LANE.r + (N.bad.r - LANE.r) * k, LANE.g + (N.bad.g - LANE.g) * k,
            LANE.b + (N.bad.b - LANE.b) * k
        local a = LANE_A + (1 - LANE_A) * k
        local d = RAIL * s
        for _, p in ipairs(railsOf(g.seam, r.lane)) do
            if p[3] >= r.cut and p[3] <= r.to then
                win:drawTextureScaled(disc, x + p[1] * s - d / 2, y + p[2] * s - d / 2, d, d, a, cr, cg, cb)
            end
        end
    end

    local function draw(win, g, x, y, s)
        N.draw(win, DOORS[g.box] or "Game/Door_Backdrop", x, y, math.floor(M.CANVAS_W * s),
            math.floor(M.CANVAS_H * s))
        local seam, r = g.seam, g.r
        if seam == nil then return end
        local cut = g.finished and seam.len or (r ~= nil and r.cut or 0)
        local live = r ~= nil and not g.finished and g.phase ~= "work"
        local disc = "disc"
        if live then lane(win, g, x, y, s) end
        for _, p in ipairs(dabsOf(seam)) do
            local at = p[3]
            if at <= cut then
                dab(win, "Work/Seam_Kerf", x, y, s, p[1], p[2], KERF, 1)
            else
                local bright = live and at >= r.from and at <= r.to
                dab(win, "Work/Seam_Chalk", x, y, s, p[1], p[2], bright and CHALK + 2 or CHALK, bright and 1 or 0.6)
            end
        end
        -- The cut glows behind the flame, white at its head.
        if r ~= nil and (r.hot or g.phase == "work") then
            -- Between rounds the survivor's flame works the head of the cut: it flickers there.
            local flick = 1
            if g.phase == "work" then flick = 0.7 + 0.18 * math.sin(g.t * 23) + 0.12 * math.sin(g.t * 37) end
            for _, p in ipairs(dabsOf(seam)) do
                local back = cut - p[3]
                if back >= 0 and back <= EMBER_RUN then
                    dab(win, "Work/Seam_Ember", x, y, s, p[1], p[2], EMBER, (1 - back / EMBER_RUN) * flick)
                end
            end
        end
        if live then
            local ex, ey = M.roundSeamPoint(seam, r.to)
            local art = N.art(disc)
            if art ~= nil then
                local d = 22 * s
                win:drawTextureScaled(art, x + ex * s - d / 2, y + ey * s - d / 2, d, d, 0.55, N.good.r, N.good.g,
                    N.good.b)
            end
            -- The steel warming under a held flame: cherry, then white once it runs.
            if not r.hot and r.heat > 0 then
                local hx, hy = M.roundSeamPoint(seam, r.cut)
                dab(win, "Work/Seam_Puddle_Cherry", x, y, s, hx, hy, 40, M.clamp(r.heat, 0, 1))
            elseif r.hot then
                local hx, hy = M.roundSeamPoint(seam, r.cut)
                dab(win, "Work/Seam_Puddle_White", x, y, s, hx, hy, 36, 0.9)
                if math.floor(g.t * 16) % 2 == 0 then dab(win, "Work/Spark", x, y, s, hx, hy, 40, 0.85) end
            end
        end
        cooling(win, g, x, y, s)
        if not g.finished then torch(win, g, x, y, s, 1) end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.torch = { draw = draw, tools = torch }
end
