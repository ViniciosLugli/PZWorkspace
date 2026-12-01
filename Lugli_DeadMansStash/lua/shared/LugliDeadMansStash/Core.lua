--[[
    Core
    Environment election, logging, the part registry with its boot line, the mod's one OnTick and
    the wire names. The shape is Lugli - Power Grid's Core, cut down to what this mod needs.
]]

LugliDeadMansStash = LugliDeadMansStash or {}
LugliDeadMansStash.parts = LugliDeadMansStash.parts or {}
LugliDeadMansStash.partOrder = LugliDeadMansStash.partOrder or {}

do
    local M = LugliDeadMansStash

    M.TAG = "Lugli/DeadMansStash"
    M.MOD_ID = "Lugli_DeadMansStash"
    M.SANDBOX_PAGE = "LugliDMS"
    M.MODDATA_KEY = "LugliDMS"
    -- Tiles from the survivor to the gate's square centre, on the same floor: the authority's reach
    -- (World.lua), which the work and the code window hold too, so neither plays on past it.
    M.REACH = 2.5
    -- The key every gated world object carries in its own modData.
    M.OBJ_KEY = "LugliDMS"

    -- THE WIRE NAMES. OnClientCommand/OnServerCommand fire for every mod; the module string is the
    -- only thing separating them.
    M.NET_MODULE  = "LugliDMS"
    M.NET_CLAIM   = "claim"    -- client -> authority: I start this route on this gate
    M.NET_RELEASE = "release"  -- client -> authority: I put it down unfinished, keep my progress
    M.NET_SUBMIT  = "submit"   -- client -> authority: my timed action finished, resolve the route
    M.NET_RESULT  = "result"   -- authority -> that client: what the route did
    M.NET_CLAIMED = "claimed"  -- authority -> that client: the claim holds, and the work lasts `seconds`
    M.NET_BUSY    = "busy"     -- authority -> that client: refused silently (rate limit, someone else)
    M.NET_OPENED  = "opened"   -- authority -> every client: this gate is open, redraw what shows it
    M.NET_ALARM   = "alarm"    -- authority -> clients near it: a safe's alarm went off at x, y, z
    M.NET_PLACED  = "placed"   -- authority -> every client: a box went in at x, y, z, check you have it
    M.NET_RESEND  = "resend"   -- client -> authority: x, y, z is loaded here and holds no box, send it again
    M.NET_SOUND   = "sound"    -- authority -> clients near a box but not its worker: how its answer or loud work sounded
    M.NET_WORK_SOUND = "worksound" -- client -> authority: my world route's work just played this slot
    M.NET_LOOP    = "loop"     -- authority -> clients near a box but not its worker: its work's running sound, or its stop
    M.NET_WORDS   = "words"    -- client -> authority: these notes I carry have no words; and back: their words
    M.NET_ADMIN   = "admin"    -- an admin -> authority: place, load, clear, key or code; and back: how it went
    -- A words request names at most this many notes, and is honoured once a second per survivor.
    M.WORDS_ASK_MAX = 16
    M.WORDS_RATE_MS = 1000
    -- A resend is asked and honoured within this many tiles of the survivor on each axis: a client
    -- loads at most 19 chunks across (IsoChunkMap.java:120) centred on its own chunk
    -- (UdpConnection.isRelevantTo, :212), so 9 chunks and 7 tiles, 79, is the farthest it holds.
    M.RESEND_RANGE = 80

    local function boolCall(fn)
        if type(fn) ~= "function" then return false end
        local ok, v = pcall(fn)
        return ok and v == true
    end

    -- CACHED AT LOAD, AND THAT IS CORRECT. GameClient.client is set before the handshake, and the
    -- connect rebuilds the whole Lua VM with the flag already true, so an MP client re-reads it.
    local IS_SERVER = boolCall(isServer)
    local IS_CLIENT = boolCall(isClient)

    function M.isDedicatedServer() return IS_SERVER and not IS_CLIENT end
    function M.isMultiplayer()     return IS_SERVER or IS_CLIENT end

    --- Is this machine allowed to change the world? True on a dedicated server, on a co-op child
    --- server and in single player: exactly one process per world. isServer() is false in single
    --- player, so it cannot be the test.
    function M.isWorldAuthority() return not IS_CLIENT end

    --- MAY THIS SURVIVOR RUN THE ADMIN COMMANDS: in multiplayer a role with vanilla's item-spawn
    --- right (Capability.AddItem, as server/ClientCommands.lua asks), in single player only a game
    --- run with -debug. The authority asks on every command; a client asks only to show the menu.
    function M.isAdmin(player)
        if player == nil then return false end
        if M.isMultiplayer() then
            local ok, yes = pcall(function() return player:getRole():hasCapability(Capability.AddItem) end)
            return ok and yes == true
        end
        local ok, on = pcall(function() return getCore():getDebug() end)
        return ok and on == true
    end

    function M.envName()
        if M.isDedicatedServer() then return "dedicated server" end
        if IS_CLIENT then return "multiplayer client" end
        return "single player"
    end

    --- Outcome of one part. The first report fixes the part's place in the boot line.
    function M.status(part, ok, note, kind)
        if M.parts[part] == nil then M.partOrder[#M.partOrder + 1] = part end
        M.parts[part] = { ok = ok, note = note, kind = kind }
    end

    function M.partText(p)
        if p == nil then return "never reported" end
        if p.ok == true then return "installed" end
        if p.kind == "skipped" then return "skipped: " .. tostring(p.note) end
        return "failed: " .. tostring(p.note)
    end

    function M.bootLine()
        local items = {}
        for i = 1, #M.partOrder do
            local name = M.partOrder[i]
            items[i] = name .. ": " .. M.partText(M.parts[name])
        end
        local line = "[" .. M.TAG .. "] loaded [build " .. tostring(M.BUILD or "unstamped") .. "] on "
            .. M.envName() .. ", " .. #items .. " part(s)"
        if #items > 0 then line = line .. ": " .. table.concat(items, "; ") end
        return line
    end

    function M.log(part, msg)
        print("[" .. M.TAG .. "/" .. tostring(part) .. "] " .. tostring(msg))
    end

    --- A diagnostic, printed only when the sandbox asks for them.
    function M.debug(part, msg)
        if M.cfg == nil or M.cfg("DebugLog") ~= true then return end
        M.log(part, msg)
    end

    --- A failure that should not have happened. The first M.DEFECT_PRINTS from one part print with
    --- their running count, then every M.DEFECT_EVERY-th, so a recurring failure stays visible
    --- without flooding the log. `always` prints past that limit.
    M.DEFECT_PRINTS, M.DEFECT_EVERY = 5, 100
    local reported = {}
    function M.defect(part, note, always)
        M.status(part, false, note, "bug")
        local n = (reported[part] or 0) + 1
        reported[part] = n
        if not always and n > M.DEFECT_PRINTS and n % M.DEFECT_EVERY ~= 0 then return end
        print("[" .. M.TAG .. "/" .. tostring(part) .. "] DEFECT" .. (n > 1 and (" #" .. n) or "")
            .. ": " .. tostring(note))
    end

    --- An event handler that fails ONCE and then goes quiet. pcall does not suppress the engine's
    --- on-screen error box, so a handler that keeps failing keeps shouting.
    function M.addHandler(part, eventName, fn)
        if Events == nil or Events[eventName] == nil then
            M.defect(part, "Events." .. tostring(eventName) .. " does not exist on this build")
            return nil
        end
        local wrapped
        wrapped = function(...)
            local ok, err = pcall(fn, ...)
            if not ok then
                Events[eventName].Remove(wrapped)
                M.defect(part, eventName .. " handler removed after: " .. tostring(err))
            end
        end
        Events[eventName].Add(wrapped)
        return wrapped
    end

    -- ONE OnTick FOR THE WHOLE MOD. A ticker survives a failure: each one is a defect and a success
    -- resets the run. Only M.TICKER_GIVE_UP failures in a row drop it, because a ticker failing on
    -- every call would raise the engine's error box every period for the session.
    local tickers = {}
    local tickerHandler = nil
    M.TICKER_GIVE_UP = 20

    --- Whether `at` was less than `ms` ago. A time ahead of now (the machine's clock set back) is
    --- long past, so no wait or limit hangs on for as long as the clock went back.
    function M.within(now, at, ms)
        return at ~= nil and now >= at and now - at < ms
    end

    --- Run fn every `seconds` (a number, or a function returning one). Zero means every frame.
    function M.addTicker(part, seconds, fn)
        tickers[#tickers + 1] = { part = part, at = 0, every = seconds, fn = fn, streak = 0, failures = 0 }
        if tickerHandler == nil then
            tickerHandler = M.addHandler("Core", "OnTick", function()
                local now = getTimestampMs ~= nil and getTimestampMs() or 0
                for i = #tickers, 1, -1 do
                    local t = tickers[i]
                    local every = t.every
                    if type(every) == "function" then
                        local okE, v = pcall(every)
                        every = okE and v or 0
                    end
                    if type(every) ~= "number" or every < 0 then every = 0 end
                    if now >= t.at or t.at - now > every * 1000 then
                        t.at = now + every * 1000
                        local ok, err = pcall(t.fn)
                        if ok then
                            t.streak = 0
                        else
                            t.streak = t.streak + 1
                            t.failures = t.failures + 1
                            if t.streak >= M.TICKER_GIVE_UP then
                                table.remove(tickers, i)
                                M.defect(t.part, "ticker removed after " .. t.streak .. " failures in a row: "
                                    .. tostring(err), true)
                            else
                                M.defect(t.part, "ticker failed (" .. t.streak .. " in a row, " .. t.failures
                                    .. " in all): " .. tostring(err))
                            end
                        end
                    end
                end
            end)
            if tickerHandler == nil then return nil end
        end
        return true
    end

    --- Translate with arguments, treating an echoed key as a miss. The engine stores every %N of a
    --- translation as %N$s when it loads the file (Translator.formatFixer, 42.22.2) and fills it only
    --- from getText's own arguments, so a placeholder is never substituted after the fact.
    function M.Tf(key, fallback, ...)
        local args = { ... }
        if type(key) == "string" and getText ~= nil then
            local ok, s = pcall(getText, key, ...)
            if ok and type(s) == "string" and s ~= key then return s end
        end
        local text = fallback or (type(key) == "string" and key or "")
        for k = #args, 1, -1 do text = string.gsub(text, "%%" .. k, (string.gsub(tostring(args[k]), "%%", "%%%%"))) end
        return text
    end

    --- Translate, treating an echoed key as a miss.
    function M.T(key, fallback)
        if type(key) ~= "string" then return fallback or "" end
        if getText == nil then return fallback or key end
        local ok, s = pcall(getText, key)
        if ok and type(s) == "string" and s ~= key then return s end
        return fallback or key
    end

    --- Release everything a part owns when the world goes away.
    function M.addTeardown(part, fn)
        M.addHandler(part, "OnDisconnect", fn)
        M.addHandler(part, "OnMainMenuEnter", fn)
    end

    --- A finite number, or nil.
    function M.finite(v)
        if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return nil end
        return v
    end

    function M.clamp(v, lo, hi)
        if v < lo then return lo end
        if v > hi then return hi end
        return v
    end

    --- `bag` added to the list `bags` once.
    function M.addBag(bags, bag)
        for k = 1, #bags do
            if bags[k] == bag then return end
        end
        bags[#bags + 1] = bag
    end

    --- " #12" for a box numbered 12 (Gating.numberGate), "" for one with none: what a box's
    --- title, its key's name and its notes' names end in.
    function M.numberSuffix(no)
        local n = tonumber(no)
        if n == nil then return "" end
        return " #" .. tostring(math.floor(n))
    end

    -- THE AUTHORITY NEVER WRITES A PLAYER'S TEXT. A dedicated server's getText misses the mod's
    -- own translations (a clue note minted there read "IGUI_LugliDMS_NoteForm_1 #6614"), and a
    -- server that found them would still write its own language for every player. So a key or a
    -- clue note keeps its words as keys and numbers in modData[WORDS_TAG], and each machine names
    -- it and writes its page in its own language (voice):
    --   name  the key of its name, %1 filled with `of` when there is one
    --   of    the key filling the name's %1, or nil
    --   no    the box's number, ending the name as numberSuffix does, or nil
    --   page  the key of page 1, or nil for an item with no page
    --   args  the page's %1.., each a number or a key
    M.WORDS_TAG = "LugliDMSWords"
    local WORDS_ARGS_MAX = 8

    local function ownKey(v) return type(v) == "string" and string.find(v, "^IG_?UI_LugliDMS_") ~= nil end

    --- The item's words, or nil for an item minted without them or with any of them malformed.
    function M.wordsOf(item)
        if item == nil or not item:hasModData() then return nil end
        local w = item:getModData()[M.WORDS_TAG]
        if type(w) ~= "table" or not ownKey(w.name) then return nil end
        if (w.of ~= nil and not ownKey(w.of)) or (w.page ~= nil and not ownKey(w.page)) then return nil end
        if w.no ~= nil and M.finite(w.no) == nil then return nil end
        if w.args ~= nil then
            if type(w.args) ~= "table" or w.page == nil or #w.args > WORDS_ARGS_MAX then return nil end
            for i = 1, #w.args do
                if M.finite(w.args[i]) == nil and not ownKey(w.args[i]) then return nil end
            end
        end
        return w
    end

    --- getText of `key` with its args, or nil where this machine has no such translation.
    local function said(key, ...)
        local s = M.Tf(key, "", ...)
        if s == "" then return nil end
        return s
    end

    --- The name `w` gives an item here, or nil where any of its keys is missing.
    function M.wordsName(w)
        local s
        if w.of == nil then
            s = said(w.name)
        else
            local of = said(w.of)
            s = of ~= nil and said(w.name, of) or nil
        end
        if s == nil then return nil end
        return s .. M.numberSuffix(w.no)
    end

    --- The page `w` writes here, or nil for no page or where any of its keys is missing.
    function M.wordsPage(w)
        if w.page == nil then return nil end
        local args = {}
        for i = 1, #(w.args or {}) do
            local a = w.args[i]
            if type(a) == "string" then
                a = said(a)
                if a == nil then return nil end
            end
            args[i] = a
        end
        return said(w.page, unpack(args))
    end

    --- Name the item and write its page from its words, in this machine's language. Where this
    --- machine misses a key the item keeps what it has, or is named `fallback` when one is given.
    --- False for an item with no words.
    function M.voice(item, fallback)
        local w = M.wordsOf(item)
        if w == nil then return false end
        local name = M.wordsName(w) or fallback
        if name ~= nil and item:getName() ~= name then
            item:setName(name)
            item:setCustomName(true)
        end
        local page = M.wordsPage(w)
        if page ~= nil and item:seePage(1) ~= page then item:addPage(1, page) end
        return true
    end

    function M.squareOfObject(obj)
        local okSq, sq = pcall(function() return obj:getSquare() end)
        if okSq then return sq end
        return nil
    end

    --- The first sealed gate (M.sealedGateOf, Actions.lua) standing on this square.
    function M.gateOnSquare(sq)
        local list = sq:getObjects()
        for i = 0, list:size() - 1 do
            local o = list:get(i)
            local md = M.sealedGateOf(o)
            if md ~= nil then return o, md end
        end
        return nil
    end

    --- The first sealed gate among right-clicked objects, else on their squares: a click on the
    --- floor beside a crate, or on a shelf stacked over it, still finds it. The box's own menu and
    --- the test kit's both read it, so they find the same box.
    function M.gateAmong(worldObjects)
        if type(worldObjects) ~= "table" then return nil end
        for _, obj in ipairs(worldObjects) do
            local md = M.sealedGateOf(obj)
            if md ~= nil then return obj, md end
        end
        local seen = {}
        for _, obj in ipairs(worldObjects) do
            local sq = M.squareOfObject(obj)
            if sq ~= nil and not seen[sq] then
                seen[sq] = true
                local o, md = M.gateOnSquare(sq)
                if o ~= nil then return o, md end
            end
        end
        return nil
    end

    --- Every player this process can see. getOnlinePlayers() is the connected list on a server and
    --- EMPTY in single player; the local walk is empty on a dedicated server. Both, so the
    --- authority reaches everybody everywhere.
    function M.forEachWorldPlayer(fn)
        local seen = false
        if getOnlinePlayers ~= nil then
            local ok, list = pcall(getOnlinePlayers)
            if ok and list ~= nil then
                local okN, n = pcall(function() return list:size() end)
                if okN and type(n) == "number" and n > 0 then
                    for i = 0, n - 1 do
                        local p = list:get(i)
                        if p ~= nil then seen = true; fn(p) end
                    end
                end
            end
        end
        if seen then return end
        if getNumActivePlayers == nil or getSpecificPlayer == nil then return end
        local okN, n = pcall(getNumActivePlayers)
        if not okN or type(n) ~= "number" then return end
        for i = 0, n - 1 do
            local p = getSpecificPlayer(i)
            if p ~= nil then fn(p) end
        end
    end

    -- THE BOOT LINE. Server files load at world load, after shared and client, so the line waits
    -- for the world: OnGameStart in a game with a screen, OnServerStarted on a dedicated server.
    -- Whichever fires first prints it, once per world.
    local printed = false
    local function printBoot()
        if printed then return end
        printed = true
        print(M.bootLine())
    end
    M.addHandler("Core", "OnGameStart", printBoot)
    M.addHandler("Core", "OnServerStarted", printBoot)
    M.addTeardown("Core", function() printed = false end)
end
