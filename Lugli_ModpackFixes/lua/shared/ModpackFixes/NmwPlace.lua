--[[
Nick's Moveable Workstations: moveables keep their sprite when they are set down.

What happens today. Nick's Moveable Workstations 1.1.0 wraps ISMoveableSpriteProps:placeMoveableInternal
(NMW_Serializer.lua) as (square, item, spriteName), but 42.22 calls it as (character, square, item,
spriteName). Its wrap hands vanilla the character as the square and drops the sprite name, so every
moveable placed while it is active (furniture picked up and set down, a carried Dead Man's Stash box,
its own stations) comes out an object with no sprite, and none stands on the square.

What this part changes. Two ways in, by load order. Loaded after that mod, this mod's
NicksMoveableWorkstations/NMW_Serializer.lua replaces that mod's file (the last mod shipping a path
supplies it) and lays the same wrap with 42.22's arguments; this part only reports it and gives it
its switch. Loaded before it, this part runs that mod's file itself, between two adapters, before the
game reaches it: the lower one hands vanilla a call in that mod's order with the character the upper
one kept, the upper one calls that mod's wrap in its own order (the approach of Nick's Moveable
Workstations - Furniture Fix, Workshop 3809993153). Either way that mod's stations are repaired once,
under their real sprite name.

Dead Man's Stash mends the same bug in both orders and stands down on its NMW_PLACE_FIXED, which every
fix here sets. When that mod's copy of the file or its own boot wrap is the one that runs, this part
skips. Because that mod has stood down for it, this part cannot be switched off while it is active.
]]
require "ModpackFixes_Status"
local M = LugliModpackFixes

local DMS = "Lugli_DeadMansStash"
local FURNITURE_FIX = "Nicks Moveable Workstations - Furniture Fix"

local function dmsCopyFixed()
    return type(LugliDeadMansStash) == "table" and LugliDeadMansStash.NMW_PLACE_FIXED == true
end

local function isLegacyCall(first)
    return instanceof(first, "IsoGridSquare")
end

local function holdForDms(def)
    if not M.isModActive(DMS) then return end
    def.forceOn = true
    LugliDeadMansStash = LugliDeadMansStash or {}
    LugliDeadMansStash.NMW_PLACE_FIXED = true
end

local function check()
    local P = ISMoveableSpriteProps
    if type(P) ~= "table" or type(P.placeMoveableInternal) ~= "function" then
        return "ISMoveableSpriteProps.placeMoveableInternal is missing"
    end
end

local function install(ctx)
    local def = ctx.def
    if M.nmwSerializerCopy then
        if M.isModActive(DMS) then def.forceOn = true end
        M.nmwPlaceStock = function() return not M.switchOn(def) end
        ctx.undo(function() M.nmwPlaceStock = nil end)
        return
    end
    if NicksMoveableWorkstations ~= nil then
        if dmsCopyFixed() then return ctx.skip("Dead Man's Stash's copy of NMW_Serializer mends it") end
        if M.isModActive(DMS) then return ctx.skip("Dead Man's Stash mends it") end
        if M.isModActive(FURNITURE_FIX) then return ctx.skip("Nick's Moveable Workstations - Furniture Fix mends it") end
        return ctx.standDown("Nick's Moveable Workstations loaded before this mod and its NMW_Serializer is its own")
    end

    local P = ISMoveableSpriteProps
    local character = nil
    local lower = ctx.wrap(P, "placeMoveableInternal", function(callOriginal)
        return function(self, first, second, third, fourth)
            if isLegacyCall(first) then return callOriginal(self, character, first, second, third) end
            return callOriginal(self, first, second, third, fourth)
        end
    end)
    require "NicksMoveableWorkstations/NMW_Serializer"
    if dmsCopyFixed() then return ctx.skip("Dead Man's Stash's copy of NMW_Serializer mends it") end
    if P.placeMoveableInternal == lower then
        return ctx.standDown("Nick's Moveable Workstations laid no placement wrap")
    end
    ctx.wrap(P, "placeMoveableInternal", function(callOriginal)
        return function(self, first, second, third, fourth)
            if isLegacyCall(first) then return callOriginal(self, first, second, third) end
            local outer = character
            character = first
            local obj = callOriginal(self, second, third, fourth)
            character = outer
            return obj
        end
    end)
    holdForDms(def)
end

M.addPart({
    name = "nmw-place",
    switch = "NmwPlace",
    title = "Nick's Moveable Workstations: placed moveables keep their sprite",
    tip = "Nick's Moveable Workstations passes the game's placement call on with its arguments shifted, so furniture and other moveables you set down come out without a sprite. This passes them on as the game sends them, in either load order. With Dead Man's Stash active this switch does nothing: that mod mends the same bug. Only active with Nick's Moveable Workstations.",
    kind = "fix",
    all = { "NicksMoveableWorkstations" },
    side = "both",
    phase = "load",
    pins = { "nmw.wrap" },
    check = check,
    install = install,
})
