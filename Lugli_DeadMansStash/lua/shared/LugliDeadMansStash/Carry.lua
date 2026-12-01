--[[
    Carry
    AN OPENED BOX IS FURNITURE. Its opened tiles are IsMoveAble and CanScrap (tools/dms-tiles.py
    CARRY), so vanilla's moveables pick it up, turn it and place it as storage, and Disassemble or
    a sledge clears it away; a sealed tile is neither. Vanilla lifts only an empty container.
    AN OPENED BOX TURNS WITH WHAT IT HOLDS. Vanilla turns only an empty container
    (canRotateMoveableInternal asks isObjectNoContainerOrEmpty) and turns it by picking it up and
    placing a new one; for an opened box that one rule is not asked, everything else vanilla
    checks is, and the object only shows the new facing's tile (vanilla's rotateMoveableInternal
    way), so nothing it holds moves and its record stays.
    A BOX A ROUTE WRECKED STAYS WHERE IT IS: drilled, cut open with a torch or smashed in (a
    route with `wrecks`, Gates.lua), it is refused pickup and turning. Every other route undoes
    or breaks only the lock, and leaves a box that can be carried home.
    Vanilla's server never asks canRotateMoveable before rotateMoveable, so both the check and the
    turn itself are refused here.
    The authority judges from its store (Gating.gateOf); an MP client from the object's tag,
    which only draws the cursor: the server's own pickup asks again.
    A BOX THAT LEAVES ITS SQUARE LEAVES ITS RECORD BEHIND, so the authority retires a gate's
    record when its box is removed (Gating.retireGate): placed elsewhere, or a new one on its
    square, is an ordinary container. Sealed or opened alike: a sealed box no route opened that
    burns or another mod takes away keeps no record, and the key or notes its building still owes
    for it are never minted. The engine fires OnObjectAboutToBeRemoved on every square removal, in
    single player and on a dedicated server (IsoGridSquare.RemoveTileObject,
    RemoveItemFromSquarePacket, 42.22.2): a pickup, a turn, a Disassemble and a sledge. A chunk
    unloading is no removal.
    A BOX IS NEVER PUT DOWN ON A TABLE HOLDING ITEMS. A box tile is IsTableTop, so vanilla sets it
    on any table and would bury what lies there. canPlaceMoveableInternal is the one point the
    cursor (canPlaceMoveable) and the placement itself (placeMoveable, which the server runs from
    ISMoveablesAction:complete and Transactions.placeMoveable) both ask, so the server re-checks.
    The cursor says why in vanilla's own words (IGUI_ItemsSurface).
    A BOX PUT DOWN TAKES THE TILE FOR WHERE IT LANDS, in the facing the survivor turned it to: on
    the floor its tile against the square's edge, on a table its tile centred on that piece's
    top (Spots.setDownSprite), whichever tile it was lifted from. placeMoveableInternal is where
    vanilla makes the object from the sprite, on whichever side runs the placement (the server in
    MP: ISMoveablesAction:complete and Transactions.placeMoveable), so the tile is chosen there
    and the object goes out to the clients already showing it. The item, its modData with it, is
    vanilla's as ever, so the box is lifted again as any other.
]]

require "Moveables/ISMoveableSpriteProps"
require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Gates"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local PART = "Carry"

    M.WRECKED_TEXT = "IGUI_LugliDMS_Wrecked"

    local function wrecks(routeId)
        local def = type(routeId) == "string" and M.ROUTES[routeId] or nil
        return def ~= nil and def.wrecks == true
    end

    --- Did a wrecking route open this box? On the authority from the store, on a client from the tag.
    function M.isWrecked(obj)
        if obj == nil then return false end
        if M.isWorldAuthority() then
            if M.gateOf == nil then return false end
            local okCount, count = pcall(obj.getContainerCount, obj)
            if not okCount or type(count) ~= "number" then return false end
            for i = 0, count - 1 do
                local rec = M.gateOf(obj, i)
                if rec ~= nil and rec.state == "opened" and wrecks(rec.by) then return true end
            end
            return false
        end
        local rec = M.gateRecord(obj)
        return rec ~= nil and rec.state == "opened" and wrecks(rec.by)
    end

    --- The kind of an opened box object, or nil for anything else (a sealed box among them).
    function M.openedBoxKind(obj)
        local kind, opened = M.kindOfSprite(M.liveSpriteName(obj))
        if kind ~= nil and opened then return kind end
        return nil
    end

    --- Turn opened box `obj` in place to the facing of `target`, a tile of its own kind: it shows
    --- the tile for where it stands (putDownSprite), and MP clients are sent the new sprite. Nil
    --- when `target` is no opened tile of that kind.
    function M.turnBox(obj, target)
        local kind = M.openedBoxKind(obj)
        local toKind, opened = M.kindOfSprite(target)
        if kind == nil or toKind ~= kind or not opened then return nil end
        local tile = M.putDownSprite(target, obj:getSquare()) or target
        local sprite = getSprite(tile)
        if sprite == nil then return nil end
        obj:setSprite(sprite)
        obj:afterRotated()
        if isServer() then obj:transmitUpdatedSpriteToClients() end
        obj:flagForHotSave()
        if ISMoveableCursor ~= nil then ISMoveableCursor.clearCacheForAllPlayers() end
        return obj
    end

    --- The object on the square showing this sprite, as vanilla's own findOnSquare matches it.
    local function onSquare(square, spriteName)
        if square == nil or spriteName == nil then return nil end
        local objects = square:getObjects()
        for k = 0, objects:size() - 1 do
            local obj = objects:get(k)
            if M.liveSpriteName(obj) == spriteName then return obj end
        end
        return nil
    end

    --- Would a box showing `spriteName`, put down on `square`, stand on a table over world items?
    function M.buriesItems(spriteName, square)
        if square == nil or M.kindOfSprite(spriteName) == nil or not square:has("IsTable") then return false end
        local items = square:getWorldObjects()
        return items ~= nil and items:size() > 0
    end

    --- The tile an opened box showing `spriteName` takes put down on `square`, on the top table
    --- vanilla's getTopTable will stand it on, or nil for any other sprite.
    function M.putDownSprite(spriteName, square)
        local kind, opened = M.kindOfSprite(spriteName)
        if kind == nil or not opened or square == nil then return nil end
        local piece = ISMoveableSpriteProps:getTopTable(square)
        local top = nil
        if piece ~= nil then
            local props = piece:getProperties()
            top = { name = tostring(props:get("CustomName") or ""), facing = props:get("Facing") }
        end
        return M.setDownSprite(spriteName, top)
    end

    --- Is `object` the table a box stands on, on `square`? Vanilla refuses to turn a multi-tile
    --- table holding a tabletop (ISMoveableSpriteProps.lua:2819) but turns a one-tile one, which
    --- would leave a sealed box facing off its desk or turn an opened one past the wrecked check.
    --- Any other piece sharing the square (a wall shelf over a floor box) is vanilla's business.
    function M.underBox(square, object)
        if square == nil or object == nil then return false end
        local okP, isTable = pcall(function() return object:getProperties():has("IsTable") end)
        if not okP or not isTable then return false end
        local objects = square:getObjects()
        for k = 0, objects:size() - 1 do
            local obj = objects:get(k)
            if M.kindOfSprite(M.liveSpriteName(obj)) ~= nil then return true end
        end
        return false
    end

    --- Run `check`, and on any error answer `fallback`, reported once: a broken hook leaves vanilla's say.
    local function guarded(check, fallback)
        local ok, res = pcall(check)
        if ok then return res end
        M.defect(PART, tostring(res))
        return fallback
    end

    -- NICK'S MOVEABLE WORKSTATIONS LOADED AFTER THIS MOD wraps placeMoveableInternal above the
    -- wrap here with 3 of 42.22's 4 arguments, so the sprite name reaches this wrap nil. The
    -- outermost wrap, laid at OnGameBoot once every mod's Lua is in, keeps the name for this one
    -- and hands the placed object to that mod's repair under the name it never saw. Loaded
    -- before this mod, its file is replaced by NicksMoveableWorkstations/NMW_Serializer.lua here,
    -- which sets NMW_PLACE_FIXED, and nothing below runs.
    local nmwSprite = nil

    function M.fixNmwPlacement()
        local NMW = NicksMoveableWorkstations
        local R = NMW ~= nil and NMW.reconstruct or nil
        local P = ISMoveableSpriteProps
        if M.NMW_PLACE_FIXED or R == nil or P == nil or type(P.placeMoveableInternal) ~= "function"
            or type(R.stationForSprite) ~= "function" or type(R.repair) ~= "function" then return false end
        local above = P.placeMoveableInternal
        P.placeMoveableInternal = function(self, character, square, item, spriteName)
            local saved = nmwSprite
            nmwSprite = spriteName
            local obj = above(self, character, square, item, spriteName)
            nmwSprite = saved
            local station = obj and R.stationForSprite(spriteName)
            if not station then return obj end
            local ok, repaired = pcall(R.repair, obj, station)
            if ok and repaired then return repaired end
            return obj
        end
        M.NMW_PLACE_FIXED = true
        M.log(PART, "Nick's Moveable Workstations placement fix installed over its wrap")
        return true
    end
    Events.OnGameBoot.Add(M.fixNmwPlacement)

    local function install()
        local P = ISMoveableSpriteProps
        if P == nil or type(P.canPickUpMoveableInternal) ~= "function" or type(P.canRotateMoveable) ~= "function"
            or type(P.rotateMoveable) ~= "function" or type(P.getInfoPanelDescription) ~= "function"
            or type(P.canPlaceMoveableInternal) ~= "function" or type(P.placeMoveableInternal) ~= "function"
            or type(P.getTopTable) ~= "function" or type(P.new) ~= "function" then
            M.defect(PART, "ISMoveableSpriteProps is missing a hook: a wrecked box can be carried, a box can bury items", true)
            return
        end
        local placeInternal = P.placeMoveableInternal
        P.placeMoveableInternal = function(self, character, square, item, spriteName)
            if spriteName == nil then spriteName = nmwSprite end
            local target = guarded(function() return M.putDownSprite(spriteName, square) end, nil)
            if target == nil then return placeInternal(self, character, square, item, spriteName) end
            local props = P.new(target)
            -- Vanilla would turn a tabletop to its table's Facing (getFaceSpriteFromParentObject): the survivor chose it.
            props.ignoreSurfaceSnap = true
            return placeInternal(props, character, square, item, target)
        end
        local canPickUp = P.canPickUpMoveableInternal
        P.canPickUpMoveableInternal = function(self, character, square, object, isMulti)
            if not canPickUp(self, character, square, object, isMulti) then return false end
            return not guarded(function() return M.isWrecked(object) end, false)
        end
        -- An opened box is asked of with no object, which skips vanilla's empty rule alone.
        local canRotate = P.canRotateMoveable
        P.canRotateMoveable = function(self, square, object, origProps)
            local kind = guarded(function() return M.openedBoxKind(object) end, nil)
            if not canRotate(self, square, kind == nil and object or nil, origProps) then return false end
            if kind ~= nil then self.yOffsetCursor = object:getRenderYOffset() end
            return not guarded(function() return M.isWrecked(object) or M.underBox(square, object) end, false)
        end
        local rotate = P.rotateMoveable
        P.rotateMoveable = function(self, character, square, origSpriteName)
            local obj = onSquare(square, origSpriteName)
            if guarded(function() return M.isWrecked(obj) or M.underBox(square, obj) end, false) then return end
            if guarded(function() return M.openedBoxKind(obj) end, nil) ~= nil then
                return guarded(function() return M.turnBox(obj, self.spriteName) end, nil)
            end
            return rotate(self, character, square, origSpriteName)
        end
        local canPlace = P.canPlaceMoveableInternal
        P.canPlaceMoveableInternal = function(self, character, square, item, forceTypeObject)
            if not canPlace(self, character, square, item, forceTypeObject) then return false end
            return not guarded(function() return M.buriesItems(self.spriteName, square) end, false)
        end
        local describe = P.getInfoPanelDescription
        P.getInfoPanelDescription = function(self, square, object, player, mode)
            local info = describe(self, square, object, player, mode)
            if type(info) ~= "table" then return info end
            local reason = nil
            if (mode == "pickup" or mode == "rotate") and guarded(function() return M.isWrecked(object) end, false) then
                reason = M.T(M.WRECKED_TEXT, "Wrecked open: too damaged to move.")
            elseif mode == "rotate" and guarded(function() return M.underBox(square, object) end, false) then
                reason = "- " .. getText("IGUI_ItemsSurface")
            elseif mode == "place" and guarded(function() return M.buriesItems(self.spriteName, square) end, false) then
                reason = "- " .. getText("IGUI_ItemsSurface")
            end
            if reason ~= nil then
                local bhc = ISMoveableSpriteProps.bhc
                local r, g, b = 255, 64, 64
                if bhc ~= nil then r, g, b = bhc:getR() * 255, bhc:getG() * 255, bhc:getB() * 255 end
                info = ISMoveableSpriteProps.addLineToInfoTable(info, reason, r, g, b)
            end
            return info
        end
        M.status(PART, true)
    end
    install()

    --- Retire the store record of every gate in this object, about to leave the world.
    function M.retireRemoved(obj)
        if obj == nil or M.gateOf == nil then return 0 end
        local square = obj:getSquare()
        if square == nil then return 0 end
        local retired = 0
        for i = 0, obj:getContainerCount() - 1 do
            if M.gateOf(obj, i) ~= nil then
                M.retireGate(M.gateId(square:getX(), square:getY(), square:getZ(), i))
                retired = retired + 1
            end
        end
        return retired
    end

    if M.isWorldAuthority() then
        -- Every removal in the world comes through here: an error is reported, never let out to
        -- take the handler down with it.
        M.addHandler(PART, "OnObjectAboutToBeRemoved", function(obj)
            local ok, err = pcall(M.retireRemoved, obj)
            if not ok then M.defect(PART, "retire: " .. tostring(err)) end
        end)
    end
end
