--[[
Lugli - B42 Modpack Compats & Fixes: a placement fix for Nick's Moveable Workstations (Workshop
3782735637, 1.1.0), shipped at that mod's own path so it runs in its place when this mod loads after
it (a path two mods ship runs once, at the first mod's slot, from the last mod's file).

Its NMW_Serializer wraps ISMoveableSpriteProps:placeMoveableInternal as (square, item, spriteName)
where 42.22 passes (character, square, item, spriteName): every moveable set down loses its sprite
name and comes out an object with no sprite. This is that wrap taking 42.22's arguments, and that
mod's own order too, for a mod that adapts the wrap and calls it so (Nick's Moveable Workstations -
Furniture Fix). Switched off (part nmw-place), a 42.22 call goes through as that mod's file sends it.

Dead Man's Stash ships the same fix at this path. Whichever copy runs sets that mod's NMW_PLACE_FIXED,
so neither lays a second wrap. When Nick's Moveable Workstations' own file wins the path,
ModpackFixes/NmwPlace.lua mends it instead. Without that mod, nothing here runs.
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
    print("[Lugli/ModpackFixes] Nick's Moveable Workstations placement fix NOT installed: a hook is missing")
    return
end

LugliModpackFixes = LugliModpackFixes or {}
local M = LugliModpackFixes

local function repairStation(obj, spriteName)
    if not obj then return obj end
    local station = NMW.reconstruct.stationForSprite(spriteName)
    if not station then return obj end
    local ok, repaired = pcall(NMW.reconstruct.repair, obj, station)
    if ok and repaired then return repaired end
    return obj
end

local placeMoveableInternal = P.placeMoveableInternal
function ISMoveableSpriteProps:placeMoveableInternal(first, second, third, fourth)
    if instanceof(first, "IsoGridSquare") or (M.nmwPlaceStock ~= nil and M.nmwPlaceStock()) then
        return repairStation(placeMoveableInternal(self, first, second, third), third)
    end
    return repairStation(placeMoveableInternal(self, first, second, third, fourth), fourth)
end

M.nmwSerializerCopy = true
local okDms, dms = pcall(function() return getActivatedMods():contains("Lugli_DeadMansStash") end)
if okDms and dms == true then
    LugliDeadMansStash = LugliDeadMansStash or {}
    LugliDeadMansStash.NMW_PLACE_FIXED = true
end
print("[Lugli/ModpackFixes] Nick's Moveable Workstations placement fix installed in its NMW_Serializer's place")
