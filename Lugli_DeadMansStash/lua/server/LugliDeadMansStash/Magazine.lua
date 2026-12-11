--[[
    Magazine
    Puts the lockpicking magazine (LugliDMS.LockpickingMag) where Neat Lockpicking puts its own,
    at the same weights, only while Neat is off: Neat's magazine teaches its pick recipe, which
    the pick gate already takes (Gates.canPick), so a second magazine would only crowd the shelves.
    Added at file load, as every mod's loot is: server Lua loads at world entry, before the engine
    parses the distribution tables.
]]

require "LugliDeadMansStash/Core"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local PART = "Magazine"

    M.MAGAZINE = "LugliDMS.LockpickingMag"
    -- Neat Lockpicking's own lists and weights, in a fixed order so the tables come out the same
    -- on every machine.
    M.MAGAZINE_LISTS = {
        { "BookstoreBooks", 2.0 }, { "BookstoreBlueCollar", 2.0 }, { "BookstoreCrimeFiction", 2.0 },
        { "CrateBooks", 1.4 }, { "LibraryBooks", 1.6 }, { "UniversityLibraryBooks", 1.2 },
        { "UniversityLibraryCinema", 1.2 }, { "LivingRoomShelf", 0.1 }, { "LivingRoomShelfClassy", 0.1 },
        { "LivingRoomShelfRedneck", 0.1 }, { "RecRoomShelf", 0.1 },
    }

    local function neatActive()
        local ok, on = pcall(function() return getActivatedMods():contains("NeatLockpicking") end)
        return ok and on == true
    end

    --- Adds the magazine to every list of M.MAGAZINE_LISTS that exists: how many took it, or nil
    --- while Neat Lockpicking is on.
    function M.placeMagazine()
        if neatActive() then return nil end
        local lists = ProceduralDistributions ~= nil and ProceduralDistributions.list or nil
        if type(lists) ~= "table" then return 0 end
        local placed = 0
        for i = 1, #M.MAGAZINE_LISTS do
            local name, weight = M.MAGAZINE_LISTS[i][1], M.MAGAZINE_LISTS[i][2]
            local items = type(lists[name]) == "table" and lists[name].items or nil
            if type(items) == "table" then
                items[#items + 1] = M.MAGAZINE
                items[#items + 1] = weight
                placed = placed + 1
            end
        end
        return placed
    end

    -- With Neat on, its own magazine is the one found: nothing to add, and nothing failed.
    if M.placeMagazine() == 0 then
        M.defect(PART, "none of the magazine's loot lists exists")
    else
        M.status(PART, true)
    end
end
