--[[
    Gating
    The authority's record of every gate, and what makes an object one. A gate is a stash box
    this mod placed (Stash.lua): its container is empty and the store holds its record. The payout
    is rolled only when a route opens it (World.lua), so a sealed box is empty to every reader in
    between: the loot window, a proximity-loot mod, crafting, a sledge dump, a modified client
    (docs/31 section 1).

    A SEALED GATE THAT GETS REFILLED IS EMPTIED AGAIN. The box is placed explored, so the engine
    never rolls loot into it; this is the guard for anything that refills it anyway (loot
    respawn, another mod); every other container costs one store lookup. OnFillContainer fires only
    where loot is rolled: single player and the authority, never an MP client
    (ItemPickerJava.java:560). An opened gate is an ordinary container from then on.

    THE STORE IS THE ONLY TRUTH; THE OBJECT'S TAG IS A MIRROR. Any logged-in client can write an
    object's modData on the server (ObjectModDataPacket.parse, 42.22.2), so the tag is never read
    back here: a gate is a store record whose square holds a box sprite with a container at the
    record's index, and kind, tier, theme, state and progress come from the record alone. The
    tag is rewritten from the record (M.mirror) whenever the record changes, and whenever a
    request finds it forged, so the clients can draw it.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Config"
require "LugliDeadMansStash/Spots"
require "LugliDeadMansStash/Gates"
require "LugliDeadMansStash/Codes"
require "LugliDeadMansStash/Payout"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local PART = "Gating"

    -- Progress kept by an interrupted route never reaches the end: finishing is a submit.
    M.PROGRESS_CAP = 0.95
    -- 2: every gate record carries state, progress and by (1 kept them on the object alone).
    -- 3: a building drawn empty keeps no stash record (2 kept { none = chances } for each).
    M.STORE_VERSION = 3

    local store = nil

    --- A record from store version 1 ({ x, y, z, i, kind, tier, theme, opened }) in the current
    --- shape. Its state was always on the record as `opened`; only its progress lived on the
    --- object, and is read from it once, at the first resolve (`legacy`).
    local function migrate(rec)
        if type(rec) ~= "table" or rec.state ~= nil then return end
        rec.state = rec.opened ~= nil and "opened" or "sealed"
        rec.by = rec.opened
        rec.opened = nil
        rec.progress = {}
        if rec.state == "sealed" then rec.legacy = true end
    end

    --- The authority's own record, never transmitted: every gate, every building that holds a
    --- stash and the per-world salt the placement hashes with. Global ModData is loaded before
    --- the first chunk streams in (IsoWorld.java:2035 against WorldStreamer at :2208), so a lazy
    --- read at the first chunk already sees the saved table.
    function M.store()
        if store ~= nil then return store end
        local t = nil
        if ModData ~= nil then
            local ok, got = pcall(function() return ModData.getOrCreate(M.MODDATA_KEY) end)
            if ok and type(got) == "table" then t = got end
        end
        if t == nil then t = {} end
        if t.v == nil then t.v = M.STORE_VERSION end
        if type(t.gates) ~= "table" then t.gates = {} end
        if type(t.stashes) ~= "table" then t.stashes = {} end
        if t.v < 2 then
            for _, rec in pairs(t.gates) do migrate(rec) end
        end
        if t.v < 3 then
            local empty = {}
            for key, rec in pairs(t.stashes) do
                if type(rec) == "table" and rec.none ~= nil then empty[#empty + 1] = key end
            end
            for k = 1, #empty do t.stashes[empty[k]] = nil end
        end
        t.v = math.max(t.v, M.STORE_VERSION)
        if t.salt == nil then t.salt = tostring(ZombRand(1, 1000000000)) end
        store = t
        -- A box from before the numbers (2026-11-19) takes one at this load.
        for id, rec in pairs(t.gates) do
            if type(rec) == "table" and rec.no == nil then M.numberGate(rec, id) end
        end
        return store
    end

    --- THE BOX'S NUMBER, shown on it, its key and its notes so a survivor carrying several can
    --- tell which opens which (user review 2026-11-19), and never a sequence: a draw on the gate
    --- and the world's salt, so the numbers say nothing about how many boxes a world hides or in
    --- what order they were sealed. Probed forward on a collision, so no two boxes share one, and
    --- stored on the record, so a reload never changes it. The map holds each number's gate id
    --- (true in a world numbered before that): a number a retired gate's key or note still carries
    --- stays its gate's (M.retireGate), drawn again only by a box on that gate's square. M.NO_FIRST..M.NO_FIRST+M.NO_SPAN is the four-digit range; a world holding
    --- that many boxes at once numbers the next one past it, the lowest free number there.
    M.NO_FIRST = 1000
    M.NO_SPAN = 9000

    -- How many numbers of the four-digit range are taken, counted once for the store's map of
    -- them (countedFor): a full range is known without probing it.
    local inRange, countedFor = 0, nil

    local function isInRange(n) return n >= M.NO_FIRST and n < M.NO_FIRST + M.NO_SPAN end

    local function numbers()
        local s = M.store()
        if type(s.nos) ~= "table" then
            -- A world numbered before this map keeps its numbers, and a new draw avoids them.
            s.nos = {}
            for gid, other in pairs(s.gates) do
                if type(other) == "table" and M.finite(other.no) ~= nil then
                    s.nos[tostring(math.floor(other.no))] = gid
                end
            end
        end
        if countedFor ~= s.nos then
            countedFor, inRange = s.nos, 0
            for key in pairs(s.nos) do
                local n = tonumber(key)
                if n ~= nil and isInRange(n) then inRange = inRange + 1 end
            end
        end
        return s.nos
    end

    function M.numberGate(rec, gateId)
        if rec.no ~= nil then return rec.no end
        local nos = numbers()
        local n = nil
        if inRange < M.NO_SPAN then
            local offset = M.hash("box|" .. tostring(gateId) .. "|" .. tostring(M.store().salt)) % M.NO_SPAN
            for _ = 1, M.NO_SPAN do
                local owner = nos[tostring(M.NO_FIRST + offset)]
                if owner == nil or owner == gateId then
                    n = M.NO_FIRST + offset
                    if owner == nil then inRange = inRange + 1 end
                    break
                end
                offset = (offset + 1) % M.NO_SPAN
            end
            if n == nil then inRange = M.NO_SPAN end
        end
        if n == nil then
            n = M.NO_FIRST + M.NO_SPAN
            while nos[tostring(n)] ~= nil and nos[tostring(n)] ~= gateId do n = n + 1 end
        end
        nos[tostring(n)] = gateId or true
        rec.no = n
        return n
    end

    --- A gate's record leaves the store for good: its box left the world. Its number is free for
    --- another box unless a key or a note carries it (an old "#1234" must never name a new box);
    --- its key id never is (Keys.assignKeyId), since a key cut for it may still exist. What its
    --- building still owes for it leaves the queue (Keys.dropQueued). Returns the record.
    function M.retireGate(gateId)
        local s = M.store()
        local rec = s.gates[gateId]
        if rec == nil then return nil end
        s.gates[gateId] = nil
        local no = type(rec) == "table" and M.finite(rec.no) or nil
        local carried = type(rec) == "table" and rec.keyGiven == true
        if type(rec) == "table" and type(rec.notesGiven) == "table" then
            for _ in pairs(rec.notesGiven) do carried = true end
        end
        if no ~= nil and carried then
            -- A world numbered before owners were kept holds true here: the number is named its gate's.
            numbers()[tostring(math.floor(no))] = gateId
        elseif no ~= nil then
            local nos = numbers()
            local key = tostring(math.floor(no))
            if nos[key] ~= nil then
                nos[key] = nil
                if isInRange(math.floor(no)) then inRange = inRange - 1 end
            end
        end
        -- Keys.lua requires this file, so its dropQueued is reached at run time.
        if M.dropQueued ~= nil then M.dropQueued(gateId) end
        return rec
    end
    M.addTeardown(PART, function() store, inRange, countedFor = nil, 0, nil end)

    function M.gateId(x, y, z, i)
        return tostring(x) .. "," .. tostring(y) .. "," .. tostring(z) .. "," .. tostring(i)
    end

    --- The world object a container belongs to, when it is a placed object on a square. Bags,
    --- corpses, zombies and vehicle parts are never gates.
    local function worldParent(container)
        local obj = container:getParent()
        if obj == nil or not instanceof(obj, "IsoObject") then return nil end
        if instanceof(obj, "IsoDeadBody") or instanceof(obj, "IsoWorldInventoryObject")
            or instanceof(obj, "IsoMovingObject") then return nil end
        if obj:getSquare() == nil then return nil end
        return obj
    end

    --- A version-1 record's saved progress, read off its object once and never again.
    local function adoptLegacy(obj, rec)
        if not rec.legacy then return end
        rec.legacy = nil
        local ok, tag = pcall(function() return obj:getModData()[M.OBJ_KEY] end)
        local old = ok and type(tag) == "table" and tag.progress or nil
        if type(old) ~= "table" then return end
        for route, p in pairs(old) do
            p = M.finite(p)
            if type(route) == "string" and p ~= nil then rec.progress[route] = M.clamp(p, 0, M.PROGRESS_CAP) end
        end
    end

    --- A stash box shows its lid off once open. setSprite plus transmitUpdatedSpriteToClients is
    --- the engine's own sprite-change path (docs/28); anything not one of our sealed boxes stays.
    function M.showOpened(obj)
        local want = M.openedSpriteOf(M.liveSpriteName(obj))
        if want == nil or getSprite == nil then return false end
        local sprite = getSprite(want)
        if sprite == nil then return false end
        obj:setSprite(sprite)
        if M.isMultiplayer() then obj:transmitUpdatedSpriteToClients() end
        return true
    end

    -- Gates whose opening is under way (M.whileOpening): recorded opened, lid still on.
    local opening = {}
    M.addTeardown(PART, function() opening = {} end)

    --- Run `fn` under pcall while gate `gateId` is being opened: its record reads opened before
    --- its lid comes off, and gateOf leaves that alone. Returns pcall's results.
    function M.whileOpening(gateId, fn)
        opening[gateId] = true
        local ok, res = pcall(fn)
        opening[gateId] = nil
        return ok, res
    end

    --- The store record that makes container `i` of `obj` a gate, and that container, or nil:
    --- a record at the object's square and index, on a box tile of the record's kind, sealed or
    --- opened. THE TILE WINS over a sealed record: a store saved before the box was opened and a
    --- chunk saved after leave a sealed record on an opened box, which would pay out again, so
    --- the record is opened to match. THE RECORD WINS over a sealed tile: a store saved after the
    --- open and a chunk saved before it leave an opened record on a sealed, empty box, which no
    --- route opens; it pays nothing again (the payout may have reached a survivor's saved
    --- inventory), so its lid comes off. Never while a box is being opened (M.whileOpening): its
    --- record is opened before its lid comes off, and its payout's fill asks here.
    function M.gateOf(obj, i)
        if obj == nil or i == nil then return nil end
        local square = obj:getSquare()
        if square == nil then return nil end
        local rec = M.store().gates[M.gateId(square:getX(), square:getY(), square:getZ(), i)]
        -- The sprite it shows now, never getSpriteName: setSprite leaves that name stale.
        local kind, opened = M.kindOfSprite(M.liveSpriteName(obj))
        if type(rec) ~= "table" or kind ~= rec.kind then return nil end
        local container = obj:getContainerByIndex(i)
        if container == nil then return nil end
        local gid = M.gateId(square:getX(), square:getY(), square:getZ(), i)
        if opened and rec.state == "sealed" then
            rec.state = "opened"
            rec.progress = {}
            M.debug(PART, "a sealed record on an opened " .. kind .. " at " .. gid .. ": opened to match")
        elseif not opened and rec.state == "opened" and not opening[gid] and M.showOpened(obj) then
            M.syncMirror(obj, rec)
            M.log(PART, "an opened record on a sealed " .. kind .. " at " .. gid .. ": its lid taken off to match, unpaid")
        end
        adoptLegacy(obj, rec)
        return rec, container
    end

    --- Empties a container here and, in multiplayer, on every client that was sent its items.
    local function stripEverywhere(container)
        if M.isMultiplayer() and sendRemoveItemFromContainer ~= nil then
            local items = container:getItems()
            for k = 0, items:size() - 1 do sendRemoveItemFromContainer(container, items:get(k)) end
        end
        container:removeAllItems()
    end

    --- AN ORPHAN: a sealed box the map kept and the store lost (a chunk saved without the world's
    --- mod data, after a crash), which told the survivor it is not there any more. Sealed again:
    --- its tier, theme, number and code are drawn from its square and the world's salt, so they
    --- come back as they were while the salt holds, and its tag is never believed. Only the sealed
    --- tile of the kind its container is: the mod alone places those, and an opened box
    --- (furniture a player can carry) never becomes sealed again. A keyed box takes its key id
    --- again (Keys.assignKeyId, a draw on the gate and the salt), so a key minted for it still opens it,
    --- and owes its building its key and notes again (Stash.queueOwedAt): it cannot tell what it gave.
    local function adoptOrphan(obj, i)
        local kind, opened = M.kindOfSprite(M.liveSpriteName(obj))
        if kind == nil or opened then return nil end
        local container = obj:getContainerByIndex(i)
        if container == nil or M.kindForContainer(container:getType()) ~= kind then return nil end
        local square = obj:getSquare()
        local gid = M.gateId(square:getX(), square:getY(), square:getZ(), i)
        -- A record on another tile of the square keeps it: sealObject would refuse, after the strip.
        if M.store().gates[gid] ~= nil then return nil end
        local room = square:getRoom()
        -- No record, so no fill was ever stripped: the clients may hold a vanilla fill and an old tag.
        stripEverywhere(container)
        local rec = M.sealObject(obj, container, room ~= nil and room:getName() or nil)
        if rec == nil then return nil end
        -- Keys.lua requires this file, so its assignKeyId is reached at run time.
        if M.assignKeyId ~= nil then M.assignKeyId(gid) end
        -- Stash.lua requires this file, so its queueOwedAt is reached at run time.
        if M.queueOwedAt ~= nil then M.queueOwedAt(square, gid, kind) end
        if M.isMultiplayer() then obj:transmitModData() end
        M.debug(PART, "adopted an orphan " .. kind .. " at " .. gid)
        return rec, container
    end

    --- M.gateOf, or the orphan adopted when the store lost this box: what a sledge, a judge or a
    --- request about this one object asks.
    function M.gateOrOrphan(obj, i)
        local rec, container = M.gateOf(obj, i)
        if rec ~= nil then return rec, container end
        if obj == nil or i == nil or obj:getSquare() == nil then return nil end
        return adoptOrphan(obj, i)
    end

    --- The world object, its container and its store record at a gate id's coordinates, or nil.
    function M.gateAt(x, y, z, i)
        if getCell == nil then return nil end
        local square = getCell():getGridSquare(x, y, z)
        if square == nil then return nil end
        local objects = square:getObjects()
        for k = 0, objects:size() - 1 do
            local obj = objects:get(k)
            local rec, container = M.gateOf(obj, i)
            if rec ~= nil then return obj, container, rec end
        end
        -- sealObject never overwrites a record, so a record on another tile stays nothing here.
        for k = 0, objects:size() - 1 do
            local obj = objects:get(k)
            local rec, container = adoptOrphan(obj, i)
            if rec ~= nil then return obj, container, rec end
        end
        return nil
    end

    --- Is this gate kind one of the safes?
    function M.isSafeKind(kind)
        local box = M.GATE_BOXES[kind]
        return box ~= nil and box.safe == true
    end

    --- A safe's code with only the digits the manipulation found: "?4??". revealed[pos] is a digit.
    function M.maskedCode(revealed)
        local out = {}
        for pos = 1, M.CODE_DIGITS do
            local d = type(revealed) == "table" and revealed[pos] or nil
            out[pos] = (type(d) == "string" and string.find(d, "^%d$") ~= nil) and d or "?"
        end
        return table.concat(out)
    end

    --- Wrong codes a safe still takes before it locks out.
    function M.safeTriesLeft(rec)
        local tries = type(rec) == "table" and M.finite(rec.tries) or nil
        return math.max(0, math.floor(M.cfg("SafeTries")) - (tries or 0))
    end

    --- What a client may see of a record: a fresh copy, never the record itself, and nothing
    --- beyond what the client's M.gateRecord and M.route read. Never the key id, never a safe's
    --- code. A safe adds what its window reads between replies: the found digits masked, the
    --- tries left, the world-age hour its lockout ends (0 when free) and whether it has power.
    local function view(rec)
        local progress = {}
        if type(rec.progress) == "table" then
            for route, p in pairs(rec.progress) do progress[route] = p end
        end
        local out = { v = M.GATE_VERSION, kind = rec.kind, tier = rec.tier, theme = rec.theme, state = rec.state,
            progress = progress, by = rec.by, no = rec.no, admin = rec.admin == true or nil }
        if M.isSafeKind(rec.kind) then
            out.revealed = M.maskedCode(rec.revealed)
            out.triesLeft = M.safeTriesLeft(rec)
            out.lockedUntil = M.lockedFor(rec) > 0 and rec.lockedUntil or 0
            out.powered = rec.powered == true
        end
        return out
    end

    -- Recursion is bounded by `want`, which nests three deep: a deeper forged table fails at once.
    local function same(have, want)
        if type(have) ~= "table" or type(want) ~= "table" then return have == want end
        for k, v in pairs(have) do
            if not same(v, want[k]) then return false end
        end
        for k in pairs(want) do
            if have[k] == nil then return false end
        end
        return true
    end

    --- Write the record's view onto the object's tag. Returns true when the tag changed.
    function M.mirror(obj, rec)
        local want = view(rec)
        local md = obj:getModData()
        if same(md[M.OBJ_KEY], want) then return false end
        md[M.OBJ_KEY] = want
        return true
    end

    --- M.mirror, and send the tag to the clients when it changed.
    function M.syncMirror(obj, rec)
        if M.mirror(obj, rec) then obj:transmitModData() end
    end

    --- Make a placed object's container a sealed gate: emptied, recorded, tagged. Returns the
    --- gate's store record, or nil when the container's type is no gate kind. Stash.lua calls it
    --- on a box before the box is sent, so the tag travels with the object.
    function M.sealObject(obj, container, roomName)
        if obj == nil or container == nil or worldParent(container) ~= obj then return nil end
        local square = obj:getSquare()
        local ctype = container:getType()
        local kind = M.kindForContainer(ctype)
        if kind == nil then return nil end
        local i = obj:getContainerIndex(container)
        if i == nil or i < 0 then return nil end
        local x, y, z = square:getX(), square:getY(), square:getZ()
        local gid = M.gateId(x, y, z, i)
        local tier = M.luckyTier(gid, M.store().salt, M.tierFor(ctype, roomName))
        local theme = M.themeFor ~= nil and M.themeFor(roomName, ctype) or "default"
        -- A record is never overwritten: the gate it names would be left with no record at all.
        if M.store().gates[gid] ~= nil then return nil end
        container:removeAllItems()
        local rec = { x = x, y = y, z = z, i = i, kind = kind, tier = tier, theme = theme, state = "sealed", progress = {} }
        -- A safe's code is minted with its record and lives only there (view never copies it).
        if M.isSafeKind(kind) then rec.code = M.safeCode(gid, M.store().salt) end
        M.numberGate(rec, gid)
        M.store().gates[gid] = rec
        M.mirror(obj, rec)
        M.debug(PART, "sealed " .. kind .. " tier " .. tier .. " theme " .. theme .. " at " .. M.gateId(x, y, z, i)
            .. " (" .. tostring(roomName) .. ")")
        return rec
    end

    --- A fill reached a container. Returns "restrip" when it was a sealed gate's, else nil.
    function M.onFill(roomName, containerType, container)
        -- Every container in the world fills through here: only the mod's own types can be gates.
        if M.kindForContainer(containerType) == nil then return nil end
        if container == nil or not instanceof(container, "ItemContainer") then return nil end
        local obj = worldParent(container)
        if obj == nil then return nil end
        local rec = M.gateOf(obj, obj:getContainerIndex(container))
        if rec == nil or rec.state ~= "sealed" then return nil end
        -- Another fill handler may already have sent its items (Guns of 93 sends each gun it makes).
        stripEverywhere(container)
        return "restrip"
    end

    -- NOT M.addHandler. That drops a handler after its first failure, and this one runs once per
    -- container: one odd container would end the guard for the session. A failure here is a
    -- defect, rate-limited, and the next container is judged on its own.
    -- LAST IN LINE. Handlers run in the order added (Event.java:33), so a loot mod's handler added
    -- after this one could stock a sealed box after its strip: once every mod has loaded, this
    -- one goes again to the end.
    if M.isWorldAuthority() then
        if Events ~= nil and Events.OnFillContainer ~= nil then
            local function guard(roomName, containerType, container)
                local ok, err = pcall(M.onFill, roomName, containerType, container)
                if not ok then M.defect(PART, "fill of " .. tostring(containerType) .. ": " .. tostring(err)) end
            end
            local function goLast()
                Events.OnFillContainer.Remove(guard)
                Events.OnFillContainer.Add(guard)
            end
            Events.OnFillContainer.Add(guard)
            M.addHandler(PART, "OnGameStart", goLast)
            M.addHandler(PART, "OnServerStarted", goLast)
            M.status(PART, true)
        else
            M.defect(PART, "Events.OnFillContainer does not exist on this build", true)
        end
    end
end
