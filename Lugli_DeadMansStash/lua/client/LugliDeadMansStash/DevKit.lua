--[[
    DevKit (client)
    A testing entry on the world right-click menu: set one sealed box of every kind down around
    the survivor and give every tool a way in asks for. A box's key and code are the admin's
    entries on its own menu (Menu.lua), which -debug single player opens too. Everything goes
    through the mod's own
    placement (Stash.placeStash) and the vanilla inventory, so a box set down here is the same as
    one the town hid, and a route worked on it is the real route.

    SHOWN ONLY WHEN THE GAME RUNS WITH -debug, AND ONLY IN SINGLE PLAYER. A player never launches
    with -debug, and a multiplayer client is no authority: a box or an item it made locally would
    exist only on its own screen. tools/dmsplay.sh opens a world for it (Power Grid's DevPanel is
    the same rule).
]]

require "LugliDeadMansStash/Core"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local PART = "DevKit"

    -- Every tool, item and spare a route asks for (Gates.ROUTES): four batteries, so a keypad can
    -- be tried, slipped and tried again. The Neat lockpick only when that mod is on.
    M.DEV_KIT_TOOLS = { "Base.Crowbar", "Base.Hammer", "Base.Sledgehammer", "Base.Paperclip", "Base.Screwdriver",
        "Base.BoltCutters", "Base.Stethoscope", "Base.HandDrill", "Base.BlowTorch",
        "Base.Battery", "Base.Battery", "Base.Battery", "Base.Battery", "NeatLockpicking.Lockpick" }

    -- One of each kind, in the room a town would hide it in, so its tier and loot read as found.
    function M.devKitBoxes()
        return {
            { kind = "crate", room = "bedroom" }, { kind = "lockbox", room = "bedroom" },
            { kind = "footlocker", room = "bedroom" }, { kind = "dialsafe", room = "office" },
            { kind = "keypadsafe", room = M.KEYPAD_ORDER ~= nil and M.KEYPAD_ORDER[1] or "vault" },
        }
    end

    -- The squares around the survivor, nearest first, two rings out.
    local RINGS = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 },
        { 2, 0 }, { 0, 2 }, { -2, 0 }, { 0, -2 }, { 2, 1 }, { 1, 2 }, { -2, 1 }, { -1, 2 } }

    function M.devKitShown()
        if M.isMultiplayer() then return false end
        local ok, on = pcall(function() return getCore():getDebug() end)
        return ok and on == true
    end

    --- Set the boxes down on free squares around the survivor. Returns how many were set and why
    --- the others were not.
    function M.devKitPlace(player)
        if not M.devKitShown() or type(M.placeStash) ~= "function" then return 0, { "not in a debug single-player game" } end
        local here = player:getCurrentSquare()
        if here == nil then return 0, { "the survivor stands on no square" } end
        local placed, why, r = 0, {}, 1
        for _, box in ipairs(M.devKitBoxes()) do
            local done = false
            while not done and r <= #RINGS do
                local d = RINGS[r]
                r = r + 1
                local sq = getCell():getGridSquare(here:getX() + d[1], here:getY() + d[2], here:getZ())
                if sq ~= nil and sq:isFree(false) and not here:isBlockedTo(sq) then
                    local obj, refused, taken = M.placeStash(sq, "N", box.room, box.kind)
                    if obj ~= nil then
                        placed, done = placed + 1, true
                    elseif not taken then
                        why[#why + 1] = box.kind .. ": " .. tostring(refused)
                    end
                end
            end
            if not done and r > #RINGS then why[#why + 1] = box.kind .. ": no free square left around the survivor" end
        end
        M.log(PART, "set " .. placed .. " box(es) down" .. (#why > 0 and (": " .. table.concat(why, "; ")) or ""))
        return placed, why
    end

    --- Give every tool. Returns how many items were added; an item this game does not know is skipped.
    function M.devKitGive(player)
        if not M.devKitShown() then return 0 end
        local inv, n = player:getInventory(), 0
        for _, fullType in ipairs(M.DEV_KIT_TOOLS) do
            local ok, item = pcall(function() return inv:AddItem(fullType) end)
            if ok and item ~= nil then n = n + 1 end
        end
        M.log(PART, "gave " .. n .. " of " .. #M.DEV_KIT_TOOLS .. " item(s)")
        return n
    end

    --- Every perk a way in reads (Gates.ROUTES: its knack and its perks, its skill, its XP, its
    --- floor, its burn), sorted. A perk no loaded mod defines is left to devKitSkills to skip.
    function M.devKitPerks()
        local seen, out = {}, {}
        local function add(name)
            if type(name) == "string" and not seen[name] then seen[name], out[#out + 1] = true, name end
        end
        for _, def in pairs(M.ROUTES or {}) do
            for _, field in ipairs({ "knack", "skill", "xp", "minPerk", "burn" }) do
                local t = def[field]
                if type(t) == "table" then
                    add(t.perk)
                    if type(t.perks) == "table" then for name in pairs(t.perks) do add(name) end end
                end
            end
        end
        table.sort(out)
        return out
    end

    --- Set every perk a way in reads to `level`, its XP with it, so a route plays as a survivor of
    --- that level would. Returns how many perks were set.
    function M.devKitSkills(player, level)
        if not M.devKitShown() then return 0 end
        local n = 0
        for _, name in ipairs(M.devKitPerks()) do
            local ok = pcall(function()
                local perk = Perks.FromString(name)
                if perk == nil or perk == Perks.MAX then error("no perk " .. name) end
                player:setPerkLevelDebug(perk, level)
                player:getXp():setXPToLevel(perk, level)
            end)
            if ok then n = n + 1 end
        end
        M.log(PART, "set " .. n .. " perk(s) to " .. tostring(level))
        return n
    end

    --- Fed, rested, calm and whole: every stat back to its start and the body healed.
    function M.devKitRestore(player)
        if not M.devKitShown() then return false end
        local ok = pcall(function()
            player:getStats():resetStats()
            player:getBodyDamage():RestoreToFullHealth()
        end)
        M.log(PART, ok and "restored the survivor" or "could not restore the survivor")
        return ok
    end

    --- The grid off (a keypad then needs a battery) or back to the day it was before. A generator
    --- still powers its squares.
    local gridWas = nil
    function M.devKitPower(player, on)
        if not M.devKitShown() then return false end
        local options = getSandboxOptions()
        if on then
            if gridWas == nil then return false end
            options:set("ElecShutModifier", gridWas)
            gridWas = nil
        else
            gridWas = gridWas or options:getElecShutModifier()
            options:set("ElecShutModifier", -1)
        end
        player:Say(on and "Power back on" or "Power cut")
        M.log(PART, on and "the grid is back" or "the grid is cut")
        return true
    end

    M.addHandler(PART, "OnFillWorldObjectContextMenu", function(playerIdx, context, worldObjects, test)
        if test or not M.devKitShown() then return end
        local player = getSpecificPlayer(playerIdx)
        if player == nil then return end
        local head = context:addOption("Dead Man's Stash test", worldObjects, nil)
        local sub = context:getNew(context)
        context:addSubMenu(head, sub)
        sub:addOption("Set one box of every kind down here", player, M.devKitPlace)
        sub:addOption("Give every tool", player, M.devKitGive)
        sub:addOption("Restore needs and health", player, M.devKitRestore)
        if gridWas == nil then
            sub:addOption("Cut the power", player, M.devKitPower, false)
        else
            sub:addOption("Bring the power back", player, M.devKitPower, true)
        end
        for _, level in ipairs({ 0, 5, 10 }) do
            sub:addOption("Set the way-in skills to " .. level, player, M.devKitSkills, level)
        end
    end)
    M.status(PART, true)
end
