--[[
    SceneCut
    The cut's picture (Rounds.KINDS.cut): a footlocker's padlock, the bolt cutters' jaws open
    round the near leg of its shackle. The top handle (Game/Cut_Handle, with the bottom jaw) turns
    about the jaws' bolt; the backdrop holds the bottom handle and the top jaw. The handle's arc is
    a track: grey to the white bite mark, where the jaws meet the leg, then the crunch, green as
    far as it has gone; while it crunches a red bar on the track behind the handle marks how far
    it may ease back. The arrow right of it points down; the crunch meter along the top fills
    as the jaws go through. The leg shows the bites: the first notch fades in with its crunch and
    stays (Game/Cut_Notch); once the last goes through the leg is cut, its end sprung out and the
    lock sagged (Cut_Through), and after each bite the jaws spring open to show it, easing out. The
    bite going through flashes white at the jaws and throws a few chips of the shackle's steel
    out of the cut, falling. On a slip the moving jaw skids down the leg, leaving a bright scrape
    (Cut_Scrape), and springs back open.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local C = M.CUT

    -- tools/dms-ui-art.py: the bolt in Game/Cut_Handle, and where the bite's pieces go.
    local HANDLE_AT = { 130, 24 }
    local BITE_AT = { 411, 216, 28, 24 }
    local DROP_AT = { 322, 208, 160, 192 }
    -- The leg's middle, where the jaws meet it.
    local LEG_X = C.bolt[1] - C.mouth
    local SCRAPE = { 16, 28 }
    -- How far a slip skids the jaw down the leg, and how fast; how fast the jaws open after a bite.
    local SKID, SKID_S, OPEN_S = 5, 0.1, 0.25
    -- How fast the jaws spring back open after a slip's skid.
    local SLIP_OPEN_S = 0.4
    -- The bite going through: a white flash at the jaws, FLASH_D px across at its widest over
    -- FLASH_S s; CHIPS chips of steel thrown out of the cut, falling FALL px/s/s over CHIP_S s.
    local FLASH_S, FLASH_D = 0.22, 70
    local CHIPS, CHIP_S, FALL = 4, 0.55, 900
    local STEEL = { r = 0.66, g = 0.67, b = 0.7 }
    -- In a round's work the survivor nibbles the handles together and apart: how far they close,
    -- a share of the arc, and the pace, radians a second.
    local WORK_NIBBLE, WORK_PACE = 0.1, 2 * math.pi / 0.9
    local DOT = 12
    -- The track runs just outside the grip's ring at its widest breath (GameWindow: the grip's
    -- radius times 2.6 / 2 times 1.05), so neither the handle nor the ring hides a mark on it; the
    -- bite's bar reaches TICK either side of it, clear of the ring and of C.arrow.
    local TRACK_R = C.len + 70
    local TICK = 10
    local DARK = { r = 0.06, g = 0.06, b = 0.07 }
    local WHITE = { r = 1, g = 1, b = 1 }
    local TRACK = { r = N.TRACK, g = N.TRACK, b = N.TRACK }

    local function rect(win, x, y, s, rx, ry, rw, rh, a, c)
        win:drawRect(math.floor(x + rx * s), math.floor(y + ry * s), math.max(1, math.floor(rw * s)),
            math.max(1, math.floor(rh * s)), a, c.r, c.g, c.b)
    end

    local function angleAt(t) return C.a0 + (C.a1 - C.a0) * t end

    local function dab(win, x, y, s, ax, ay, c, a, size)
        local disc = N.art("disc")
        if disc == nil then return end
        local d = (size or DOT) * s
        win:drawTextureScaled(disc, x + ax * s - d / 2, y + ay * s - d / 2, d, d, a, c.r, c.g, c.b)
    end

    --- A bar across the track at share `t`, from `inner` to `outer` px about the track's radius.
    local function across(win, x, y, s, t, inner, outer, c)
        local a = angleAt(t)
        for d = inner, outer, 4 do
            dab(win, x, y, s, C.bolt[1] + (TRACK_R + d) * math.cos(a), C.bolt[2] + (TRACK_R + d) * math.sin(a), c, 1, 8)
        end
    end

    --- How far into a slip's hold, 0 to 1 over `span` seconds.
    local function slipped(g, span)
        return M.clamp((M.ROUND_FAIL_HOLD - (g.failLeft or 0)) / span, 0, 1)
    end

    local function easeOut(u) return 1 - (1 - u) ^ 3 end

    --- A steady pseudo-random 0..1 for the whole number `n`: one chip's own throw.
    local function hash(n)
        local v = math.sin(n * 12.9898) * 43758.5453
        return v - math.floor(v)
    end

    --- Where the handle is drawn: where it is, springing back open over a fail's hold and after
    --- a bite went through, nibbled by the survivor's `hands` in the work (the picture's own
    --- handle, never the ghost's).
    local function shownT(g, h, hands)
        if g.phase == "fail" then
            local open = M.clamp((M.ROUND_FAIL_HOLD - (g.failLeft or 0) - SKID_S) / SLIP_OPEN_S, 0, 1)
            return h.t * (1 - easeOut(open))
        end
        local at = g.r ~= nil and g.r.cutAt or nil
        local t = at ~= nil and h.t * (1 - easeOut(M.clamp((g.t - at) / OPEN_S, 0, 1))) or h.t
        if hands and g.phase == "work" then t =M.clamp(t + WORK_NIBBLE * (1 - math.cos(g.t * WORK_PACE)) / 2, 0, 1) end
        return t
    end

    local function handle(win, g, x, y, s, a, hands)
        local h = g.handles[1]
        if h == nil then return end
        local skid = g.phase == "fail" and SKID * slipped(g, SKID_S) or 0
        N.quad(win, "Game/Cut_Handle", x + C.bolt[1] * s, y + (C.bolt[2] + skid) * s, HANDLE_AT[1], HANDLE_AT[2],
            angleAt(shownT(g, h, hands)), s, a)
    end

    local function piece(win, key, x, y, s, box, a)
        N.draw(win, key, math.floor(x + box[1] * s), math.floor(y + box[2] * s), math.floor(box[3] * s),
            math.floor(box[4] * s), a)
    end

    --- The bites on the leg: cut through once the last is done, else notched once one is done or
    --- as far as the first has crunched; a slip's scrape below the jaws' line, fading.
    local function bites(win, g, x, y, s)
        local done = g.before + g.index - 1
        if g.finished or g.phase == "work" then done = done + 1 end
        if done >= g.before + g.rounds then
            piece(win, "Game/Cut_Through", x, y, s, DROP_AT, 1)
            return
        end
        local k = done >= 1 and 1 or 0
        if k == 0 and (g.phase == "ready" or g.phase == "play") then k = M.clamp((g.r or {}).crunch or 0, 0, 1) end
        if k > 0 then piece(win, "Game/Cut_Notch", x, y, s, BITE_AT, k) end
        if g.phase == "fail" then
            local fade = M.clamp((g.failLeft or 0) / (M.ROUND_FAIL_HOLD * 0.4), 0, 1)
            local reach = slipped(g, SKID_S)
            piece(win, "Game/Cut_Scrape", x, y, s, { LEG_X - SCRAPE[1] / 2, C.bolt[2] - 2, SCRAPE[1],
                SCRAPE[2] * (0.4 + 0.6 * reach) }, fade)
        end
    end

    --- The bite going through, `age` s ago: the flash at the jaws, and the chips out of the cut.
    local function through(win, g, x, y, s, age)
        if age < 0 or age >= CHIP_S then return end
        if age < FLASH_S then
            local u = age / FLASH_S
            dab(win, x, y, s, LEG_X, C.bolt[2], WHITE, 0.9 * (1 - u) ^ 2, 18 + (FLASH_D - 18) * easeOut(u))
        end
        local u = age / CHIP_S
        for i = 1, CHIPS do
            local seed = (g.before + g.index) * 17 + i * 5
            local cx = LEG_X - (50 + 110 * hash(seed + 1)) * age
            local cy = C.bolt[2] - (80 + 120 * hash(seed + 2)) * age + 0.5 * FALL * age * age
            dab(win, x, y, s, cx, cy, STEEL, 1 - u * u, 5 + 3 * hash(seed + 3))
        end
    end

    local function meter(win, g, x, y, s)
        local r = g.r
        local mx, my, mw, mh = C.meter[1], C.meter[2], C.meter[3], C.meter[4]
        rect(win, x, y, s, mx - 3, my - 3, mw + 6, mh + 6, 0.9, DARK)
        rect(win, x, y, s, mx, my, mw, mh, 0.9, TRACK)
        local fill = M.clamp(r.crunch, 0, 1)
        if fill > 0 then rect(win, x, y, s, mx, my, mw * fill, mh, 1, g.phase == "fail" and N.bad or N.good) end
        rect(win, x, y, s, mx + mw - 2, my - 8, 4, mh + 16, 1, WHITE)
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Cut_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        bites(win, g, x, y, s)
        local r = g.r or {}
        local playing = r.crunch ~= nil and g.handles[1] ~= nil and not g.finished
            and (g.phase == "ready" or g.phase == "play")
        if playing then
            local stop = M.roundCutStop(r)
            for i = 0, 48 do
                local t = i / 48
                local c, al = N.text, 0.5
                if t >= C.bite then
                    if t <= stop and r.crunch > 0 then c, al = N.good, 0.95 else c, al = WHITE, 0.9 end
                end
                local a = angleAt(t)
                dab(win, x, y, s, C.bolt[1] + TRACK_R * math.cos(a), C.bolt[2] + TRACK_R * math.sin(a), c, al)
            end
            local ar = C.arrow
            N.draw(win, "Game/Force_Arrow", math.floor(x + ar[1] * s), math.floor(y + ar[2] * s),
                math.floor(ar[3] * s), math.floor(ar[4] * s), r.crunch > 0 and 0.4 or 0.85)
            across(win, x, y, s, C.bite, -TICK, TICK, WHITE)
            -- How far back the hand may ease mid-crunch.
            if r.crunch > 0 then across(win, x, y, s, math.max(0, stop - r.slack), -TICK, TICK, N.bad) end
        end
        handle(win, g, x, y, s, 1, true)
        if r.cutAt ~= nil then through(win, g, x, y, s, g.t - r.cutAt) end
        if playing or g.phase == "fail" then meter(win, g, x, y, s) end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.cut = { draw = draw, tools = handle }
end
