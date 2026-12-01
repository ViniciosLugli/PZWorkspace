--[[
    SceneBattery
    The battery's picture (Rounds.KINDS.battery): the keypad's back laid flat, its battery
    compartment open and the cover off beside it. The compartment's - end is a coil spring, its
    + end a plate, each marked on the panel above. The dead cell sits in its seat; the new one
    lies on the panel the right way round, + to the right. The spring stretches out when the seat
    is empty and is pressed back by a cell in it. While the new cell is held its seat shows lit,
    and the keypad's light comes on once it is in. While it is held the + mark breathes, + to +;
    seated, the cell knocks into the spring, which gives and springs it back, and the + mark pops.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

do
    local M = LugliDeadMansStash
    local N = M.neat
    local B = M.BATTERY

    -- tools/dms-ui-art.py: a cell piece (Game/Battery_Cell, _Dead) is centred at CELL_AT of its
    -- own pixels, its - end CELL_END px left of that; the spring (Game/Battery_Spring) runs from
    -- the compartment's wall at SPRING_X, centred on the seat's row, as long as the seat leaves
    -- it, SPRING_MAX at most; the marks centred at MARKS; the light centred at LED.
    local CELL_AT, CELL_END = { 116, 40 }, 110
    local SPRING_X, SPRING_H, SPRING_MIN, SPRING_MAX = 256, 56, 20, 60
    local MARKS = { minus = { 292, 66 }, plus = { 508, 66 } }
    local LED = { 700, 92 }
    -- In a round's work the survivor works the cell just moved, pressing it toward the spring and
    -- letting it back: how far, art px, and the pace, radians a second.
    local WORK_PRESS, WORK_PACE = 6, 2 * math.pi / 1.0
    -- The seat's knock: how far into the spring the cell goes, px, its bounce's pace, radians a
    -- second, how fast it dies away and when it is gone, s. With WORK_PRESS it stays short of
    -- SPRING_MIN, so the spring is always against it.
    local KNOCK, KNOCK_PACE, KNOCK_DAMP, KNOCK_S = 5, 2 * math.pi / 0.22, 9, 0.6
    -- The + mark: how much it breathes while the new cell is held, at what pace, and how much it
    -- pops as the cell seats.
    local BREATHE, BREATHE_PACE, POP = 0.1, 2 * math.pi / 0.8, 0.25

    --- How long since the new cell seated, s, on the work's clock (the window's green flash, so a
    --- pause holds it); nil when it has not or that is long gone.
    local function seatedAge(win, g)
        local f, r = win.flash, g.r
        if g.phase ~= "work" or r == nil or r.stage ~= "seat" or f == nil or f.name ~= "good" then return nil end
        local age = (M.workNowMs() - f.at) / 1000
        if age < 0 or age >= KNOCK_S then return nil end
        return age
    end

    --- Where the picture draws cell `h` across: where it is, the one this round moved pressed in
    --- the work and knocked in by `knock` px (the ghost's cell, drawn by tools, stays where it is).
    local function xOf(g, h, knock)
        local r = g.r
        if g.phase ~= "work" or r == nil or h ~= g.handles[r.stage == "out" and 1 or 2] then return h.x end
        return h.x - WORK_PRESS * (1 - math.cos(g.t * WORK_PACE)) / 2 - knock
    end

    local function cell(win, key, cx, cy, x, y, s, a, c)
        local w, ht = N.size(key)
        if w == nil then return end
        local cr, cg, cb = 1, 1, 1
        if c ~= nil then cr, cg, cb = c.r, c.g, c.b end
        N.draw(win, key, math.floor(x + (cx - CELL_AT[1]) * s), math.floor(y + (cy - CELL_AT[2]) * s),
            math.floor(w * s), math.floor(ht * s), a, cr, cg, cb)
    end

    local function keyOf(h) return h.id == "dead" and "Game/Battery_Dead" or "Game/Battery_Cell" end

    --- The cell in hand, or waiting to be taken.
    local function tools(win, g, x, y, s, a)
        local r = g.r
        if r == nil then return end
        local h = g.handles[r.stage == "out" and 1 or 2]
        if h ~= nil then cell(win, keyOf(h), h.x, h.y, x, y, s, a) end
    end

    --- Where the spring ends: against a cell's - end in the seat's row, else stretched out.
    local function springEnd(g, knock)
        local right = SPRING_X + SPRING_MAX
        for _, h in ipairs(g.handles) do
            local left = xOf(g, h, knock) - CELL_END
            if math.abs(h.y - B.seat[2]) < 30 and left < right and left > SPRING_X + SPRING_MIN then right = left end
        end
        return right
    end

    --- A mark centred on `at`, `grow` times its size.
    local function mark(win, key, at, x, y, s, grow)
        local d = 48 * grow
        N.draw(win, key, math.floor(x + (at[1] - d / 2) * s), math.floor(y + (at[2] - d / 2) * s), math.floor(d * s),
            math.floor(d * s))
    end

    local function draw(win, g, x, y, s)
        N.draw(win, "Game/Battery_Backdrop", x, y, math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s))
        local dead, fresh = g.handles[1], g.handles[2]
        local age = seatedAge(win, g)
        local knock = age ~= nil and KNOCK * math.cos(age * KNOCK_PACE) * math.exp(-age * KNOCK_DAMP) or 0
        local grow = 1
        if age ~= nil then
            grow = 1 + POP * math.exp(-age * KNOCK_DAMP)
        elseif fresh ~= nil and fresh.held and g.r ~= nil and g.r.stage == "seat" then
            grow = 1 + BREATHE * (1 - math.cos(g.t * BREATHE_PACE)) / 2
        end
        mark(win, "Game/Mark_Minus", MARKS.minus, x, y, s, 1)
        mark(win, "Game/Mark_Plus", MARKS.plus, x, y, s, grow)
        local sw = springEnd(g, knock) - SPRING_X
        N.draw(win, "Game/Battery_Spring", math.floor(x + SPRING_X * s), math.floor(y + (B.seat[2] - SPRING_H / 2) * s),
            math.floor(sw * s), math.floor(SPRING_H * s))
        N.draw(win, fresh ~= nil and fresh.seated and "Work/Keypad_Led_On" or "Work/Keypad_Led_Off",
            math.floor(x + (LED[1] - 24) * s), math.floor(y + (LED[2] - 24) * s), math.floor(48 * s), math.floor(48 * s))
        if dead == nil or fresh == nil then return end
        -- The seat lit while the new cell is in hand: where it goes, + to +.
        if fresh.held and g.r ~= nil and g.r.stage == "seat" then
            cell(win, "Game/Battery_Cell", B.seat[1], B.seat[2], x, y, s, 0.4, N.accent)
        end
        -- The cell waiting its turn first, so the one in hand is drawn over it.
        if g.r ~= nil and g.r.stage == "out" then
            cell(win, "Game/Battery_Cell", xOf(g, fresh, knock), fresh.y, x, y, s, 1)
            cell(win, "Game/Battery_Dead", xOf(g, dead, knock), dead.y, x, y, s, 1)
        else
            cell(win, "Game/Battery_Dead", xOf(g, dead, knock), dead.y, x, y, s, 1)
            cell(win, "Game/Battery_Cell", xOf(g, fresh, knock), fresh.y, x, y, s, 1)
        end
    end

    M.ROUND_SCENES = M.ROUND_SCENES or {}
    M.ROUND_SCENES.battery = { draw = draw, tools = tools }
end
