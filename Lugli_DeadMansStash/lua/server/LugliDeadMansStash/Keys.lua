--[[
    Keys
    The key to every keyed box (a lockbox or a footlocker): its id, which only the authority's
    store knows, and where the dead man left it.

    THE ID IS A HASH OF THE GATE AND THE WORLD'S SALT, in [KEY_ID_BASE, KEY_ID_BASE + KEY_ID_SPAN)
    (Gates.lua), probed forward on a collision so no two gates share one. It lives only on the
    gate's store record (store.gates[id].keyId): the object's tag is a mirror any client reads
    (docs/31 section 7), and Gating's view never copies it there.

    THE KEY IS MINTED ONCE PER GATE, in one place (mint), which checks and sets keyGiven on the
    gate's record. Every path goes through it: the building's own furniture once the building is
    fully streamed in, the retry on the building's next chunk, and the zombie fallback.

    WHERE IT GOES. Into a container of the same building that is no gate: another room than the
    box's first (the box's own room only when no other has one), and a desk, side table, dresser,
    wardrobe or counter before anything else. A safe's notes go the same way. Until the
    building is fully streamed in (BuildingDef.isFullyStreamedIn) the key waits on the building's
    stash record (store.stashes[bkey].keys) and Stash.visitBuilding retries it on every chunk of
    the building. A building with no container at all leaves it to the fallback: the first zombie
    killed within KEY_FALLBACK_RANGE tiles of the building carries it, minted at its death, since
    a zombie's own items are never saved (docs/31 section 1). OnZombieDead fires after the engine
    fills the zombie's inventory and before DoDeath turns it into the corpse
    (IsoZombie.onKilled, 42.22.2), so the key is on the body.

    A SAFE'S CLUE NOTES TAKE THE SAME QUEUE. Each is its own entry (noteId: the gate id, "|note|",
    its number), minted once (notesGiven on the safe's record) as a found paper: NOTE_FORMS[n] is
    its Literature item (the mod's own, scripts/lugli_deadmansstash_items.txt) and its name ("Crumpled note: the office safe", the form's key
    filled with Codes.clueNoteName), with one page, clue n of Codes.safeClues. Name and page are
    the note's words (Core's WORDS_TAG), as a key's name is: each machine says them in its own
    language, the authority only where it can. Notes 1 and 3 are placed like a key, in another
    room of the building than the safe's; note NOTE_ON_BODY never is: it waits for the fallback,
    so the first zombie killed near the building, the dead owner, carries it. Every note is read
    only, locked by NOTE_LOCKED_BY, which no player's username can be (Literature.lockedBy is
    saved, Literature.java:307/378), so vanilla offers Read Note even to a survivor with a pen
    (ISInventoryPaneContextMenu.lua:566); its script's CanBeWrite is what offers that menu at
    all. Each is tagged
    modData[Codes.NOTE_TAG] = the gate id. The queue table keeps its saved name, `keys`.

    A NOTE MINTED WITHOUT ITS WORDS (by an earlier version) was named and written in the
    authority's language, which a dedicated server lacks: it read its keys, and its page lost the
    clue's numbers. noteWordsFor gives it its words again, for a survivor who has it in reach
    only (carried, or in a container by them), so a note is never a way to ask for a clue without
    finding it. Its room is kept nowhere: a name that already says it keeps it, any other is
    named for "the safe".
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Config"
require "LugliDeadMansStash/Spots"
require "LugliDeadMansStash/Gates"
require "LugliDeadMansStash/Codes"
require "LugliDeadMansStash/Gating"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local PART = "Keys"

    M.KEY_NAME_PREFIX = "IG_UI_LugliDMS_Key_"
    M.KEY_FALLBACK_RANGE = 15
    -- Each note's paper, by number: its item, the key of its name, and the vanilla paper an
    -- earlier version minted it as, which saves still hold.
    M.NOTE_FORMS = {
        { item = "LugliDMS.NoteCrumpled", name = "IGUI_LugliDMS_NoteForm_1", legacy = "Base.Note" },
        { item = "LugliDMS.NoteTorn", name = "IGUI_LugliDMS_NoteForm_2", legacy = "Base.SheetPaper2" },
        { item = "LugliDMS.NotePad", name = "IGUI_LugliDMS_NoteForm_3", legacy = "Base.Notepad" },
    }
    M.NOTE_ON_BODY = 2
    -- A username no player can have: vanilla reads a note locked by anyone else as read only.
    M.NOTE_LOCKED_BY = "*LugliDMS dead owner*"
    -- Furniture a man keeps a spare key in.
    M.KEY_HOLDERS = { desk = true, sidetable = true, dresser = true, wardrobe = true, counter = true }

    --- Does this gate kind open to a key?
    function M.isKeyedKind(kind)
        local def = M.KINDS ~= nil and M.KINDS[kind] or nil
        if def == nil then return false end
        for i = 1, #def.routes do
            if def.routes[i] == "key" then return true end
        end
        return false
    end

    --- The stable id of a room, as Stash ranks and records it.
    function M.roomIdOf(roomDef)
        return roomDef:getX() .. "," .. roomDef:getY() .. "," .. roomDef:getZ() .. "," .. tostring(roomDef:getName())
    end

    --- The key id of a keyed gate, assigned on first call and kept on its store record. nil for a
    --- gate with no record or of a kind no key opens.
    function M.assignKeyId(gateId)
        local s = M.store()
        local rec = s.gates[gateId]
        if type(rec) ~= "table" or not M.isKeyedKind(rec.kind) then return nil end
        if M.isGateKeyId(rec.keyId) then return rec.keyId end
        if type(s.keyIds) ~= "table" then s.keyIds = {} end
        local offset = M.hash("key|" .. tostring(gateId) .. "|" .. tostring(s.salt)) % M.KEY_ID_SPAN
        -- A slot this gate holds is its own: a box whose record the store lost keeps its minted key.
        local owner = s.keyIds[tostring(M.KEY_ID_BASE + offset)]
        while owner ~= nil and owner ~= gateId do
            offset = (offset + 1) % M.KEY_ID_SPAN
            owner = s.keyIds[tostring(M.KEY_ID_BASE + offset)]
        end
        local id = M.KEY_ID_BASE + offset
        s.keyIds[tostring(id)] = gateId
        rec.keyId = id
        return id
    end

    -- ---- pending keys ------------------------------------------------------------------------------

    -- Buildings with a key still to place: at[bkey] = { x, y, w, h }, and n of them, what
    -- OnZombieDead reads first, so a death costs one comparison while nothing is pending (Kahlua
    -- has no next(), docs/15). cells["cx,cy"][bkey] = its rect, for every PENDING_CELL square
    -- the building's footprint grown by KEY_FALLBACK_RANGE meets, so a death reads only the
    -- buildings of its own cell. Built from the store on first use.
    M.PENDING_CELL = 32
    local pending = nil

    local function rectOf(bkey)
        local x, y, w, h = string.match(tostring(bkey), "^(%-?%d+),(%-?%d+),(%d+),(%d+)$")
        if x == nil then return nil end
        return { tonumber(x), tonumber(y), tonumber(w), tonumber(h) }
    end

    local function hasKeys(srec)
        if type(srec) ~= "table" or type(srec.keys) ~= "table" then return false end
        for _ in pairs(srec.keys) do return true end
        return false
    end

    --- Call fn(cellKey) for every cell the building's rect, grown by the fallback range, meets.
    local function eachCell(r, fn)
        local size, range = M.PENDING_CELL, M.KEY_FALLBACK_RANGE
        for cx = math.floor((r[1] - range) / size), math.floor((r[1] + r[3] + range) / size) do
            for cy = math.floor((r[2] - range) / size), math.floor((r[2] + r[4] + range) / size) do
                fn(cx .. "," .. cy)
            end
        end
    end

    local function mark(bkey, on)
        if pending == nil then return end
        local was = pending.at[bkey]
        if on and was == nil then
            local r = rectOf(bkey)
            pending.at[bkey] = r or false
            pending.n = pending.n + 1
            if r then
                eachCell(r, function(c)
                    local bucket = pending.cells[c]
                    if bucket == nil then
                        bucket = {}
                        pending.cells[c] = bucket
                    end
                    bucket[bkey] = r
                end)
            end
        elseif not on and was ~= nil then
            pending.at[bkey] = nil
            pending.n = pending.n - 1
            if was then
                eachCell(was, function(c)
                    local bucket = pending.cells[c]
                    if bucket ~= nil then bucket[bkey] = nil end
                end)
            end
        end
    end

    local function index()
        if pending ~= nil then return pending end
        pending = { at = {}, cells = {}, n = 0 }
        for bkey, srec in pairs(M.store().stashes) do
            if hasKeys(srec) then mark(bkey, true) end
        end
        return pending
    end
    M.addTeardown(PART, function() pending = nil end)

    --- The queue id of a safe's clue note n.
    function M.noteId(gateId, n) return tostring(gateId) .. "|note|" .. tostring(n) end

    --- Is this entry out of the queue for good: minted, or nothing left to mint it for? A key is
    --- queued under its gate's id; a note carries its gate and number.
    local function settled(id, entry)
        if type(entry) == "table" and entry.note ~= nil then
            local safe = M.store().gates[entry.gate]
            return type(safe) ~= "table" or not M.isSafeKind(safe.kind)
                or (type(safe.notesGiven) == "table" and safe.notesGiven[tostring(entry.note)] == true)
        end
        local gate = M.store().gates[id]
        return type(gate) ~= "table" or gate.keyGiven == true or not M.isGateKeyId(gate.keyId)
    end

    local function drop(bkey, id)
        local srec = M.store().stashes[bkey]
        if type(srec) ~= "table" or type(srec.keys) ~= "table" then return end
        srec.keys[id] = nil
        if not hasKeys(srec) then mark(bkey, false) end
    end

    --- A gate left the world (Gating.retireGate): its key and its notes leave every building's
    --- queue. Only the buildings with something queued are read.
    function M.dropQueued(gateId)
        local stashes = M.store().stashes
        for bkey in pairs(index().at) do
            local srec = stashes[bkey]
            if hasKeys(srec) then
                local ids = {}
                for id, entry in pairs(srec.keys) do
                    if id == gateId or (type(entry) == "table" and entry.gate == gateId) then ids[#ids + 1] = id end
                end
                for k = 1, #ids do drop(bkey, ids[k]) end
            end
        end
    end

    --- Queue the key of a freshly sealed keyed gate on its building's stash record. False when the
    --- building has no record, the gate no key id, or the key is already queued or minted.
    function M.queueKey(bkey, gateId, roomId)
        return M.queueDrop(bkey, gateId, { room = roomId })
    end

    --- Queue clue note n (1..Codes.CLUE_MAX) of a freshly placed safe in a room of `roomName`.
    --- False as queueKey is.
    function M.queueNote(bkey, gateId, n, roomId, roomName)
        -- A note with no clue to carry would wait in the queue for good.
        if type(n) ~= "number" or n ~= math.floor(n) or n < 1 or n > M.CLUE_MAX then return false end
        return M.queueDrop(bkey, M.noteId(gateId, n), { room = roomId, gate = gateId, note = n, name = roomName })
    end

    --- Put one entry on the building's drop queue, unless it is settled or already there.
    function M.queueDrop(bkey, id, entry)
        local s = M.store()
        local srec = s.stashes[bkey]
        if type(srec) ~= "table" or settled(id, entry) then return false end
        if type(srec.keys) ~= "table" then srec.keys = {} end
        if srec.keys[id] ~= nil then return false end
        srec.keys[id] = entry
        mark(bkey, true)
        return true
    end

    --- Note n's words: its form's name filled with its safe's room, the safe's number, and clue
    --- n as page 1.
    local function noteWords(n, roomName, no, clue)
        return { name = M.NOTE_FORMS[n].name, of = M.clueNoteName(roomName), no = no, page = clue.key,
            args = M.clueWords(clue) }
    end

    --- THE ONE PLACE A CLUE NOTE IS MADE: note n's paper, named for its form and the safe's room,
    --- read only, tagged with its safe, its one page clue n of the safe. nil when there is no clue n.
    function M.mintNote(entry, container)
        local safe = M.store().gates[entry.gate]
        local clue = M.safeClues(entry.gate, M.store().salt, entry.note)[entry.note]
        local form = M.NOTE_FORMS[entry.note]
        if clue == nil or form == nil then return nil end
        local item = container:AddItem(form.item)
        if item == nil then return nil end
        local plain = item:getName() .. M.numberSuffix(safe.no)
        item:setLockedBy(M.NOTE_LOCKED_BY)
        item:getModData()[M.NOTE_TAG] = tostring(entry.gate)
        item:getModData()[M.WORDS_TAG] = noteWords(entry.note, entry.name, safe.no, clue)
        M.voice(item, plain)
        if type(safe.notesGiven) ~= "table" then safe.notesGiven = {} end
        safe.notesGiven[tostring(entry.note)] = true
        M.debug(PART, "clue note " .. tostring(entry.note) .. " for " .. tostring(entry.gate) .. " minted")
        return item
    end

    --- The note's number, from the vanilla paper an earlier version minted it as: NOTE_FORMS gives
    --- each number its own. The mod's own papers were always minted with their words.
    local function legacyNumberOf(item)
        local fullType = item:getFullType()
        for n = 1, #M.NOTE_FORMS do
            if M.NOTE_FORMS[n].legacy == fullType then return n end
        end
        return nil
    end

    --- The item `itemId` in a container of `square` that `player` may open, a bag in one
    --- included, or nil.
    local function itemOnSquare(square, itemId, player, vehicles)
        local wobs = square:getWorldObjects()
        for i = 0, wobs:size() - 1 do
            local it = wobs:get(i):getItem()
            if it ~= nil then
                if it:getID() == itemId then return it end
                local inner = instanceof(it, "InventoryContainer") and it:getInventory() or nil
                local found = inner ~= nil and inner:getItemWithIDRecursiv(itemId) or nil
                if found ~= nil then return found end
            end
        end
        local sobs = square:getStaticMovingObjects()
        for i = 0, sobs:size() - 1 do
            local c = sobs:get(i):getContainer()
            local found = c ~= nil and c:getItemWithIDRecursiv(itemId) or nil
            if found ~= nil then return found end
        end
        local objects = square:getObjects()
        for i = 0, objects:size() - 1 do
            local obj = objects:get(i)
            for k = 0, obj:getContainerCount() - 1 do
                local found = obj:getContainerByIndex(k):getItemWithIDRecursiv(itemId)
                if found ~= nil then return found end
            end
        end
        local vehicle = square:getVehicleContainer()
        if vehicle ~= nil and not vehicles[vehicle] then
            vehicles[vehicle] = true
            for p = 0, vehicle:getPartCount() - 1 do
                local c = vehicle:getPartByIndex(p):getItemContainer()
                if c ~= nil and vehicle:canAccessContainer(p, player) then
                    local found = c:getItemWithIDRecursiv(itemId)
                    if found ~= nil then return found end
                end
            end
        end
        return nil
    end

    --- The item `itemId` within `player`'s reach as the authority has them standing: carried, or
    --- in what vanilla's loot window lists (ISInventoryPage.refreshBackpacks, 42.22): the floor,
    --- bodies, furniture and the vehicle parts they may open on the 3x3 squares around them that
    --- their own square reaches. nil when out of reach.
    function M.reachableItem(player, itemId)
        local inv = player:getInventory()
        local item = inv ~= nil and inv:getItemWithIDRecursiv(itemId) or nil
        if item ~= nil then return item end
        local here = player:getCurrentSquare()
        if here == nil then return nil end
        local cell, vehicles = getCell(), {}
        for dy = -1, 1 do
            for dx = -1, 1 do
                local sq = cell:getGridSquare(here:getX() + dx, here:getY() + dy, here:getZ())
                if sq ~= nil and (sq == here or here:canReachTo(sq)) then
                    local found = itemOnSquare(sq, itemId, player, vehicles)
                    if found ~= nil then return found end
                end
            end
        end
        return nil
    end

    --- The room an old note's name already says in this machine's words, so repairing it keeps
    --- it: on a host with the mod's translations an earlier version named it rightly. nil when
    --- its name says no room, as on a dedicated server, which named it by its keys.
    local function roomSaid(item, n, no, clue)
        local name = item:getName()
        for room in pairs(M.NOTE_ROOMS) do
            if M.wordsName(noteWords(n, room, no, clue)) == name then return room end
        end
        return nil
    end

    --- The words of the clue note `itemId` within `player`'s reach (reachableItem), given to a
    --- note minted without them first: nil when no such note is in reach, false for one the
    --- authority will not word. Item modData is the client's to write (SyncItemFieldsPacket
    --- replaces it on the server, 42.22.2) but its type and lockedBy are not, so only a vanilla
    --- paper an earlier version minted (its legacy type, locked by NOTE_LOCKED_BY) is worded,
    --- and while its safe has a record only as a note that safe gave. A safe's record can be gone
    --- (Carry retires an opened box carried off); its clue is its gate id's and the salt's, and
    --- the number is the one the note's name ends in.
    function M.noteWordsFor(player, itemId)
        local item = M.reachableItem(player, itemId)
        if item == nil then return nil end
        local gateId = M.noteGateOf(item)
        if gateId == nil then return false end
        local words = M.wordsOf(item)
        if words ~= nil then return words end
        local n = legacyNumberOf(item)
        if n == nil or item:getLockedBy() ~= M.NOTE_LOCKED_BY then return false end
        local safe, no = M.store().gates[gateId], nil
        if type(safe) == "table" then
            if type(safe.notesGiven) ~= "table" or safe.notesGiven[tostring(n)] ~= true then return false end
            no = safe.no
        else
            no = tonumber(string.match(item:getName(), " #(%d+)$"))
        end
        local clue = M.safeClues(gateId, M.store().salt, n)[n]
        if clue == nil then return false end
        words = noteWords(n, roomSaid(item, n, no, clue), no, clue)
        item:getModData()[M.WORDS_TAG] = words
        M.voice(item)
        M.debug(PART, "clue note " .. tostring(n) .. " for " .. tostring(gateId) .. " given its words")
        return words
    end

    --- THE ONE PLACE A KEY IS MADE: its kind's key into `container`, cut to the gate's stored id,
    --- named for its kind. nil for a gate of a kind no key opens. Never marks the key given: a
    --- key an admin is handed (World.lua) leaves the world's own key still to find.
    function M.cutKey(gateId, container)
        local gate = M.store().gates[gateId]
        local kind = type(gate) == "table" and M.KINDS[gate.kind] or nil
        local keyItem = kind ~= nil and kind.keyItem or nil
        if keyItem == nil then return nil end
        local item = container:AddItem(keyItem)
        if item == nil then return nil end
        item:setKeyId(gate.keyId)
        local plain = item:getName() .. M.numberSuffix(gate.no)
        item:getModData()[M.WORDS_TAG] = { name = M.KEY_NAME_PREFIX .. tostring(gate.kind), no = gate.no }
        M.voice(item, plain)
        return item
    end

    --- The gate's key minted once into `container`. nil when the key was already minted or the
    --- gate has no id. A note entry is minted as its note.
    local function mint(gateId, entry, container)
        if settled(gateId, entry) then return nil end
        if type(entry) == "table" and entry.note ~= nil then return M.mintNote(entry, container) end
        local item = M.cutKey(gateId, container)
        if item == nil then return nil end
        local gate = M.store().gates[gateId]
        gate.keyGiven = true
        M.debug(PART, "key for " .. tostring(gateId) .. " minted")
        return item
    end

    -- ---- the building's furniture ------------------------------------------------------------------

    local function furniture(obj)
        if instanceof(obj, "IsoDeadBody") or instanceof(obj, "IsoWorldInventoryObject")
            or instanceof(obj, "IsoMovingObject") then return false end
        return true
    end

    --- Every container of the building's furniture a key may go in: never one of the mod's boxes,
    --- recorded or not, sealed or opened (their container types are the gate kinds'). Each is
    --- { c, room = its room's id, holder = a key holder type, at = its place for the tie hash }.
    local function holdersOf(def)
        local cell = getCell()
        local out = {}
        local rooms = def:getRooms()
        for r = 0, rooms:size() - 1 do
            local room = rooms:get(r)
            local roomId = M.roomIdOf(room)
            local z = room:getZ()
            local rects = room:getRects()
            for k = 0, rects:size() - 1 do
                local rect = rects:get(k)
                for x = rect:getX(), rect:getX() + rect:getW() - 1 do
                    for y = rect:getY(), rect:getY() + rect:getH() - 1 do
                        local sq = cell:getGridSquare(x, y, z)
                        local objects = sq ~= nil and sq:getObjects() or nil
                        for o = 0, (objects ~= nil and objects:size() or 0) - 1 do
                            local obj = objects:get(o)
                            -- The count first: walls and floors hold none, and it is one call.
                            local count = obj:getContainerCount()
                            if count > 0 and furniture(obj) then
                                for i = 0, count - 1 do
                                    local c = obj:getContainerByIndex(i)
                                    local ctype = c ~= nil and c:getType() or nil
                                    if ctype ~= nil and M.kindForContainer(ctype) == nil then
                                        out[#out + 1] = { c = c, room = roomId, holder = M.KEY_HOLDERS[ctype] == true,
                                            at = x .. "," .. y .. "," .. z .. "," .. o .. "," .. i }
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        return out
    end

    --- The holder of `holders` the key goes in, or nil. The preferred room scores 2, a key holder
    --- type 1; ties go to a hash, so the choice is the same on every try. The preferred room is
    --- any other room of the building than the gate's, so a key or a note is not found beside its
    --- box; the gate's room is the fallback. `seed` joins the tie hash, so a safe's notes need not
    --- all land in one holder.
    local function scoreOf(h, roomId)
        local preferred = h.room ~= roomId
        return (preferred and 2 or 0) + (h.holder and 1 or 0)
    end

    local function pickHolder(holders, roomId, seed)
        local top = nil
        for n = 1, #holders do
            local score = scoreOf(holders[n], roomId)
            if top == nil or score > top then top = score end
        end
        if top == nil then return nil end
        -- Only the top score's holders are hashed: the hash is the dear part.
        local tail = "|" .. tostring(M.store().salt) .. (seed ~= nil and ("|" .. tostring(seed)) or "")
        local best, bestTie = nil, nil
        for n = 1, #holders do
            local h = holders[n]
            if scoreOf(h, roomId) == top then
                local tie = M.unit("h|" .. h.at .. tail)
                if bestTie == nil or tie < bestTie then best, bestTie = h.c, tie end
            end
        end
        return best
    end

    --- Place what keys this building still owes, once it is fully streamed in. Stash calls it on
    --- every visit. With a deadline (getTimestampMs) it stops once that passes, one entry minted
    --- at least. Returns how many it placed, and true when it stopped with entries left to try.
    function M.placeKeys(def, bkey, deadline)
        local srec = M.store().stashes[bkey]
        if not hasKeys(srec) then return 0 end
        local okFull, full = pcall(def.isFullyStreamedIn, def)
        if not okFull or full ~= true then return 0 end
        local placed = 0
        local holders = nil
        for id, entry in pairs(srec.keys) do
            if placed > 0 and deadline ~= nil and getTimestampMs() >= deadline then return placed, true end
            -- No container in the whole building: the key stays queued and the fallback carries it.
            -- A key or a note goes to another room than its box's; the body's note waits for a body.
            local isNote = entry.note ~= nil
            if not (isNote and entry.note == M.NOTE_ON_BODY) then
                if holders == nil then holders = holdersOf(def) end
                local container = pickHolder(holders, entry.room, isNote and id or nil)
                if container ~= nil then
                    local item = mint(id, entry, container)
                    if item ~= nil then
                        placed = placed + 1
                        if M.isMultiplayer() then sendAddItemToContainer(container, item) end
                    end
                end
            end
            if settled(id, entry) then drop(bkey, id) end
        end
        return placed
    end

    -- ---- the fallback ------------------------------------------------------------------------------

    --- Squared distance from x,y to the nearest point of a building's footprint.
    local function dist2(r, x, y)
        local dx = math.max(r[1] - x, 0, x - (r[1] + r[3]))
        local dy = math.max(r[2] - y, 0, y - (r[2] + r[4]))
        return dx * dx + dy * dy
    end

    --- The entry a body takes first: a body's note before anything else, so the dead owner
    --- carries it even when a key or another note waits on the same building.
    local function bodyFirst(keys)
        local list = {}
        for id, entry in pairs(keys) do
            if type(entry) == "table" and entry.note == M.NOTE_ON_BODY then
                table.insert(list, 1, { id = id, entry = entry })
            else
                list[#list + 1] = { id = id, entry = entry }
            end
        end
        return list
    end

    --- A zombie died: the first building with a key pending within range gives it the key, or
    --- the safe's body note before anything. The authority only. Returns the item, or nil.
    function M.onZombieDead(zombie)
        if not M.isWorldAuthority() then return nil end
        local idx = index()
        if idx.n <= 0 or zombie == nil then return nil end
        local zx, zy = zombie:getX(), zombie:getY()
        local bucket = idx.cells[math.floor(zx / M.PENDING_CELL) .. "," .. math.floor(zy / M.PENDING_CELL)]
        if bucket == nil then return nil end
        local range2 = M.KEY_FALLBACK_RANGE * M.KEY_FALLBACK_RANGE
        local stashes = M.store().stashes
        for bkey, r in pairs(bucket) do
            if dist2(r, zx, zy) <= range2 then
                local srec = stashes[bkey]
                if hasKeys(srec) then
                    local order = bodyFirst(srec.keys)
                    for i = 1, #order do
                        local id, entry = order[i].id, order[i].entry
                        local item = mint(id, entry, zombie:getInventory())
                        if settled(id, entry) then drop(bkey, id) end
                        if item ~= nil then return item end
                    end
                else
                    mark(bkey, false)
                end
            end
        end
        return nil
    end

    -- NOT M.addHandler, for Gating's reason: one odd zombie must not end the fallback.
    if M.isWorldAuthority() then
        if Events ~= nil and Events.OnZombieDead ~= nil then
            Events.OnZombieDead.Add(function(zombie)
                local ok, err = pcall(M.onZombieDead, zombie)
                if not ok then M.defect(PART, "zombie death: " .. tostring(err)) end
            end)
            M.status(PART, true)
        else
            M.defect(PART, "Events.OnZombieDead does not exist on this build", true)
        end
    end
end
