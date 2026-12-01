--[[
    Lugli - Dead Man's Stash: a placement fix for Nick's Moveable Workstations (Workshop 3782735637,
    1.1.0), shipped at that mod's own path so it runs in its place when it loads before this mod.
    Its NMW_Serializer wraps ISMoveableSpriteProps:placeMoveableInternal as (square, item,
    spriteName) where 42.22 passes (character, square, item, spriteName): every moveable set down
    lost its sprite name and came out an object with no sprite, a carried stash box among them.
    This is the same wrap with 42.22's arguments: the object vanilla places goes to that mod's own
    repair (NMW.reconstruct) when its sprite is one of that mod's stations. When this mod loads
    first, that mod's file wins this path and LugliDeadMansStash/Carry.lua repairs the call
    instead. A call in that mod's own order (square, item, spriteName) is taken as well: Nick's
    Moveable Workstations - Furniture Fix (3809993153) adapts this file and calls it so. Without
    that mod, nothing here runs.
]]

local function nmwActive()
    if NicksMoveableWorkstations ~= nil then return true end
    local ok, on = pcall(function() return getActivatedMods():contains("NicksMoveableWorkstations") end)
    return ok and on == true
end

if not nmwActive() then return end

require "NicksMoveableWorkstations/NMW_Sprites"
require "NicksMoveableWorkstations/NMW_Reconstruct"

NicksMoveableWorkstations = NicksMoveableWorkstations or {}
local NMW = NicksMoveableWorkstations

local P = ISMoveableSpriteProps
if P == nil or type(P.placeMoveableInternal) ~= "function" or NMW.reconstruct == nil then
    print("[Lugli/DeadMansStash] Nick's Moveable Workstations placement fix NOT installed: a hook is missing")
    return
end

local placeMoveableInternal = P.placeMoveableInternal
function ISMoveableSpriteProps:placeMoveableInternal(first, second, third, fourth)
    local obj, spriteName
    if instanceof(first, "IsoGridSquare") then
        obj, spriteName = placeMoveableInternal(self, first, second, third), third
    else
        obj, spriteName = placeMoveableInternal(self, first, second, third, fourth), fourth
    end
    if not obj then return obj end
    local station = NMW.reconstruct.stationForSprite(spriteName)
    if not station then return obj end
    local ok, repaired = pcall(NMW.reconstruct.repair, obj, station)
    if ok and repaired then return repaired end
    return obj
end

LugliDeadMansStash = LugliDeadMansStash or {}
LugliDeadMansStash.NMW_PLACE_FIXED = true
print("[Lugli/DeadMansStash] Nick's Moveable Workstations placement fix installed in its NMW_Serializer's place")
