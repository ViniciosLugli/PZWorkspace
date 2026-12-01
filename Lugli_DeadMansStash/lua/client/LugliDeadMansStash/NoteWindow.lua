--[[
    NoteWindow
    A clue note's own window, on NeatUI chrome: the note's name as its title and its one page,
    read only. It replaces both of vanilla's ways into a clue note: the inventory's double-click,
    which reads any Literature as a book (ISInventoryPane:doContextualDblClick, ISReadABook), and
    the context menu's Read Note, which opens the writable journal (ISUIWriteJournal). Every other
    item keeps vanilla's double-click and menu. One window per note; asked again it comes to the
    front. Like vanilla's Read Note it needs light and a survivor who can read. It closes when the
    survivor dies, walks out of reach of a note lying on the floor or in a container, or the note
    is gone.

    EVERY MINTED NAME IS SAID HERE. A key's or a note's name and page are its words (Core's
    WORDS_TAG), which the authority cannot say for this player: each container the inventory
    windows show has its items voiced as it is refreshed, before the pane reads their names, and
    a note opened is voiced first, and an open window says it again when its words change. A
    clue note with no words, minted by an earlier version, in any container a page shows or
    opened where it lies, is asked of the authority (NET_WORDS), which words it only within the
    survivor's reach; it is asked again after WORDS_REASK_MS when answered as out of reach, soon
    when the ask got no answer, and never once the authority says it will not word it.
]]

require "ISUI/ISPanelJoypad"
require "ISUI/ISInventoryPane"
require "ISUI/ISInventoryPaneContextMenu"
require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Codes"
require "LugliDeadMansStash/Neat"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local N = M.neat
    local PART = "NoteWindow"

    local FONT = N.FONT

    LugliDMSNoteWindow = ISPanelJoypad:derive("LugliDMSNoteWindow")
    LugliDMSNoteBody = NIScrollView:derive("LugliDMSNoteBody")
    N.movable(LugliDMSNoteWindow, "note", ISPanelJoypad)

    --- The open windows, by note item.
    local open = {}

    local function measure(s, font)
        local ok, w = pcall(function() return getTextManager():MeasureStringX(font or FONT, s) end)
        if ok and type(w) == "number" then return w end
        return #s * 6
    end

    local function isEsc(key)
        return Keyboard ~= nil and key == Keyboard.KEY_ESCAPE
    end

    local function playerNumOf(player)
        local ok, n = pcall(function() return player:getPlayerNum() end)
        if ok and type(n) == "number" then return n end
        return 0
    end

    local function isClueNote(item)
        if item == nil then return false end
        local ok, gate = pcall(M.noteGateOf, item)
        return ok and gate ~= nil
    end
    M.isClueNote = isClueNote

    --- Why the survivor cannot read a note now, as vanilla's Read Note words it, or nil when they can.
    function M.noteRefusal(player)
        local okDark, dark = pcall(function() return player:tooDarkToRead() end)
        if okDark and dark == true then return M.T("ContextMenu_TooDark", "Too dark to read.") end
        local okIll, ill = pcall(function() return player:hasTrait(CharacterTrait.ILLITERATE) end)
        if okIll and ill == true then return M.T("ContextMenu_Illiterate", "Don't know how to read.") end
        return nil
    end

    --- Tiles from the centre of the square a note lies on, itself or in a bag on the floor, past
    --- which its window closes. One carried, or in any other container, is at hand while it is
    --- there: a car's trunk has the car's centre as its square, too far off to measure from.
    M.NOTE_REACH = 3

    --- The square a world item lies on, nil once it was taken off it: removeFromSquare keeps
    --- the item's square, so the square is asked, as vanilla's ISGrabItemAction:isValid asks.
    local function lyingOn(world)
        local sq = world:getSquare()
        if sq == nil or not sq:getWorldObjects():contains(world) then return nil end
        return sq
    end

    --- Where the note is: "floor" and the square, lying there itself or in a bag on the floor;
    --- "held" in any other container; "gone" once it is nowhere, taken off the floor or out of
    --- every container (ItemContainer.DoRemoveItem clears its container).
    local function notePlace(item)
        local world = item:getWorldItem()
        if world == nil then
            local c = item:getContainer()
            if c == nil then return "gone" end
            local bag = c:getContainingItem()
            world = bag ~= nil and bag:getWorldItem() or nil
            if world == nil then return "held" end
        end
        local sq = lyingOn(world)
        if sq == nil then return "gone" end
        return "floor", sq
    end

    --- Can the survivor still read the note: held, or lying within M.NOTE_REACH on their floor.
    --- A read that throws (an engine change) keeps the window: only a known absence closes it.
    function M.noteAtHand(player, item)
        local ok, near = pcall(function()
            local place, sq = notePlace(item)
            if place ~= "floor" then return place == "held" end
            if math.floor(player:getZ()) ~= sq:getZ() then return false end
            local dx, dy = player:getX() - (sq:getX() + 0.5), player:getY() - (sq:getY() + 0.5)
            return dx * dx + dy * dy <= M.NOTE_REACH * M.NOTE_REACH
        end)
        return not ok or near == true
    end

    local function noteTitle(item)
        local ok, s = pcall(function() return item:getName() end)
        if ok and type(s) == "string" and s ~= "" then return s end
        return M.T("UI_LugliDMS_Note", "Note")
    end

    local function noteText(item)
        local ok, s = pcall(function() return item:seePage(1) end)
        if ok and type(s) == "string" then return s end
        return ""
    end

    --- The page's text as the lines that fit `width`, its own line breaks kept.
    local function pageLines(text, width)
        local out, pos = {}, 1
        while true do
            local s, e = string.find(text, "\n", pos, true)
            local para = string.sub(text, pos, (s or (#text + 1)) - 1)
            if string.find(para, "%S") == nil then
                out[#out + 1] = ""
            else
                for _, line in ipairs(N.wrap(para, width, FONT)) do out[#out + 1] = line end
            end
            if s == nil then break end
            pos = e + 1
        end
        while #out > 1 and out[#out] == "" do out[#out] = nil end
        if #out == 1 and out[1] == "" then out[1] = M.T("UI_LugliDMS_NoteBlank", "The page is blank.") end
        return out
    end

    -- ---- the layout ---------------------------------------------------------------------------

    local function metrics()
        local k = N.metrics()
        local u = k.u
        return { fh = k.fh, head = k.head, pad = k.pad, inset = u(12), scroll = k.scroll, read = u(380) }
    end

    --- The body's lines at `inner` width, and the height the body takes.
    function LugliDMSNoteWindow:build(inner)
        local m = self.m
        self.lines = pageLines(self.text, inner - m.inset * 2)
        self.box = { x = m.pad, y = m.pad, w = inner, h = m.inset * 2 + #self.lines * m.fh }
        return m.pad + self.box.h + m.pad
    end

    --- A reading width, wider for a title that needs it, never wider or taller than the screen. A
    --- body taller than the room left scrolls in its own strip.
    function LugliDMSNoteWindow:layout()
        local m = self.m
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        local want = math.max(m.read, measure(self.title, N.TITLE_FONT) + m.head - m.pad)
        local inner = math.min(want, sw - m.pad * 2)
        local contentH = self:build(inner)
        local scrolls = m.head + contentH > sh
        if scrolls and inner + m.pad * 2 + m.scroll > sw then
            inner = sw - m.pad * 2 - m.scroll
            contentH = self:build(inner)
        end
        self.contentH = contentH
        self.bodyH = scrolls and (sh - m.head) or contentH
        local w = inner + m.pad * 2 + (scrolls and m.scroll or 0)
        self.titleShown = N.fitTitle(self.title, w - m.pad - m.head)
        return w, m.head + self.bodyH
    end

    function LugliDMSNoteWindow:new(player, item)
        local o = ISPanelJoypad:new(0, 0, 1, 1)
        setmetatable(o, self)
        self.__index = self
        o.background = false
        o.moveWithMouse = true
        o.player, o.item = player, item
        o.playerNum = playerNumOf(player)
        o.m = metrics()
        o.title = noteTitle(item)
        o.text = noteText(item)
        local w, h = o:layout()
        o:setWidth(w)
        o:setHeight(h)
        N.place(o, "note", (getCore():getScreenWidth() - w) / 2, (getCore():getScreenHeight() - h) / 2)
        return o
    end

    --- Say the note again as it reads now, laid out anew, when its name or page changed while
    --- open: its words arrived, or this machine said them.
    function LugliDMSNoteWindow:refresh()
        local title, text = noteTitle(self.item), noteText(self.item)
        if title == self.title and text == self.text then return false end
        self.title, self.text = title, text
        local w, h = self:layout()
        self:setWidth(w)
        self:setHeight(h)
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        self:setX(math.max(0, math.min(self:getX(), sw - w)))
        self:setY(math.max(0, math.min(self:getY(), sh - h)))
        if self.body ~= nil then
            self.body:setWidth(w)
            self.body:setHeight(self.bodyH)
            self.body:setScrollHeight(self.contentH)
            self.body:setYScroll(0)
        end
        if self.closeBtn ~= nil then N.placeClose(self.closeBtn, w) end
        return true
    end

    function LugliDMSNoteWindow:createChildren()
        ISPanelJoypad.createChildren(self)
        self.body = LugliDMSNoteBody:new(self)
        self.body:initialise()
        self:addChild(self.body)
        self.closeBtn = N.closeButton(self.width, self.m.head, self, self.close)
        self:addChild(self.closeBtn)
        self:setWantKeyEvents(true)
    end

    function LugliDMSNoteWindow:close()
        self:setVisible(false)
        self:removeFromUIManager()
        N.padRelease(self.playerNum, self)
        if open[self.item] == self then open[self.item] = nil end
    end

    --- True keeps Esc from opening the pause menu under the window.
    function LugliDMSNoteWindow:isKeyConsumed(key)
        return isEsc(key)
    end

    function LugliDMSNoteWindow:onKeyRelease(key)
        if isEsc(key) and self:isVisible() then self:close() end
    end

    function LugliDMSNoteWindow:onJoypadDown(button)
        if button == Joypad.AButton or button == Joypad.BButton then self:close() end
    end

    function LugliDMSNoteWindow:onJoypadDirUp() self.body:onMouseWheel(-1) end
    function LugliDMSNoteWindow:onJoypadDirDown() self.body:onMouseWheel(1) end

    --- The wheel scrolls a body that scrolls from the title bar too: left to vanilla it zoomed the
    --- map there.
    function LugliDMSNoteWindow:onMouseWheel(del)
        if self.body == nil or self.contentH <= self.bodyH then return false end
        return self.body:onMouseWheel(del)
    end

    function LugliDMSNoteWindow:prerender()
        N.followView(self)
        local p = self.player
        local ok, dead = pcall(function() return p:isDead() end)
        if (ok and dead == true) or not M.noteAtHand(p, self.item) then
            self:close()
            return
        end
        local m = self.m
        N.window(self, 0, 0, self.width, self.height, m.head)
        N.title(self, self.titleShown, m.pad, m.head)
    end

    -- ---- the scrolling body -------------------------------------------------------------------

    function LugliDMSNoteBody:new(win)
        local o = NIScrollView.new(self, 0, win.m.head, win.width, win.bodyH)
        o.win = win
        o:setScrollSensitivity(win.m.fh * 2)
        o:setScrollHeight(win.contentH)
        return o
    end

    function LugliDMSNoteBody:prerender()
        NIScrollView.prerender(self)
        local win, m = self.win, self.win.m
        local b = win.box
        N.inner(self, b.x, b.y, b.w, b.h, 0.7)
        for i, line in ipairs(win.lines) do
            self:drawText(line, b.x + m.inset, b.y + m.inset + (i - 1) * m.fh, N.text.r, N.text.g, N.text.b, 1, FONT)
        end
    end

    -- ---- opening it ---------------------------------------------------------------------------

    --- Show `item`'s window. Asked again for the same note it comes to the front. Nil for an item
    --- that is no clue note.
    function M.openNote(player, item)
        if not isClueNote(item) then return nil end
        if not M.voice(item) then M.askNoteWords(player, item) end
        local num = playerNumOf(player)
        local cur = open[item]
        if cur ~= nil and cur:isVisible() then
            cur:refresh()
            cur:bringToTop()
            N.padFocus(num, cur)
            return cur
        end
        local win = LugliDMSNoteWindow:new(player, item)
        win:initialise()
        win:instantiate()
        win:addToUIManager()
        win:setVisible(true)
        N.sound("UIActivateTab")
        open[item] = win
        N.padFocus(num, win)
        return win
    end

    --- Read the note if the survivor can, else say why over their head.
    function M.readNote(player, item)
        local refusal = M.noteRefusal(player)
        if refusal ~= nil then
            M.log(PART, "said: " .. tostring(refusal))
            pcall(function() HaloTextHelper.addBadText(player, refusal) end)
            return nil
        end
        return M.openNote(player, item)
    end

    -- ---- the double-click ---------------------------------------------------------------------

    -- Only the note test is guarded: whatever it answers, any other item reaches vanilla's own
    -- double-click.
    local wrappedDblClick = nil
    function M.wrapNoteDblClick()
        if ISInventoryPane == nil or type(ISInventoryPane.doContextualDblClick) ~= "function" then
            M.defect(PART, "ISInventoryPane.doContextualDblClick is missing: a clue note reads as a book", true)
            return false
        end
        if ISInventoryPane.doContextualDblClick == wrappedDblClick then return true end
        local original = ISInventoryPane.doContextualDblClick
        wrappedDblClick = function(self, item)
            if isClueNote(item) then
                local player = getSpecificPlayer(self.player)
                if player ~= nil then
                    M.readNote(player, item)
                    return
                end
            end
            return original(self, item)
        end
        ISInventoryPane.doContextualDblClick = wrappedDblClick
        return true
    end
    -- After every other mod has had its turn at the class: CleanUI replaces the whole pane.
    M.addHandler(PART, "OnGameStart", M.wrapNoteDblClick)

    -- ---- the context menu ---------------------------------------------------------------------

    --- Does vanilla's option `opt` read a clue note: Read Note on one, or the book reading of a
    --- selection holding one.
    local function vanillaReadsNote(opt)
        local menu = ISInventoryPaneContextMenu
        if opt == nil or opt.onSelect == nil or menu == nil then return false end
        if opt.onSelect == menu.onWriteSomething then return isClueNote(opt.target) end
        if opt.onSelect == menu.onLiteratureItems and type(opt.target) == "table" then
            for _, it in ipairs(ISInventoryPane.getActualItems(opt.target)) do
                if isClueNote(it) then return true end
            end
        end
        return false
    end

    local function onFillInventoryObjectContextMenu(playerNum, context, items)
        local player = getSpecificPlayer(playerNum)
        if player == nil or type(items) ~= "table" then return end
        local note = nil
        for _, it in ipairs(ISInventoryPane.getActualItems(items)) do
            if isClueNote(it) then
                note = it
                break
            end
        end
        if note == nil then return end

        -- Removed by name, and only when that name is this option's, so a namesake stays.
        for i = #context.options, 1, -1 do
            local opt = context.options[i]
            if vanillaReadsNote(opt) and context:getOptionFromName(opt.name) == opt then
                context:removeOptionByName(opt.name)
            end
        end

        local opt = context:addOptionOnTop(M.T("ContextMenu_LugliDMS_ReadNote", "Read note"), player, M.openNote, note)
        if opt == nil then return end
        opt.itemForTexture = note
        local refusal = M.noteRefusal(player)
        if refusal ~= nil then
            opt.notAvailable = true
            local okTip, tip = pcall(function() return ISInventoryPaneContextMenu.addToolTip() end)
            if okTip and tip ~= nil then
                tip.description = refusal
                opt.toolTip = tip
            end
        end
    end

    -- ---- the words in the shown containers ------------------------------------------------------

    -- A note answered as out of reach is asked again after WORDS_REASK_MS; an ask with no answer
    -- at all (the authority drops one sent within WORDS_RATE_MS of the last) after WORDS_RETRY_MS,
    -- WORDS_RETRIES times before it waits as long as one out of reach. Asks go out no closer than
    -- WORDS_SEND_GAP_MS, the authority's limit with a margin for the wire bunching them.
    M.WORDS_REASK_MS = 10000
    M.WORDS_RETRY_MS = 2500
    M.WORDS_RETRIES = 3
    M.WORDS_SEND_GAP_MS = M.WORDS_RATE_MS + 250

    --- Each clue note without words seen here, by item id: { item, num = the local player asking,
    --- at = when it may be asked again, sent = when its unanswered ask went, misses = asks with
    --- no answer in a row, queued, never = the authority will not word it }.
    local asks = {}
    --- Ids waiting to be sent, oldest first.
    local queue = {}
    local lastSendAt = nil

    local function now() return getTimestampMs ~= nil and getTimestampMs() or 0 end

    --- Redraw `item`'s open window, if it has one.
    local function refreshOpen(item)
        local win = open[item]
        if win ~= nil and win:isVisible() then win:refresh() end
    end

    --- Queue an ask for `item`, a clue note without words that local player `num` sees, unless it
    --- is answered for good, on its way, or not due.
    local function want(item, num)
        local id = item:getID()
        local e = asks[id]
        if e == nil then
            e = { at = 0, misses = 0 }
            asks[id] = e
        end
        e.item, e.num = item, num
        if e.never or e.sent ~= nil or e.queued or now() < e.at then return end
        e.queued = true
        queue[#queue + 1] = id
    end

    --- Send the queue's oldest asks of one local player, at most WORDS_ASK_MAX, once the gap since
    --- the last send allows.
    local function flush()
        if #queue == 0 or M.send == nil then return end
        local t = now()
        if M.within(t, lastSendAt, M.WORDS_SEND_GAP_MS) then return end
        local num, ids, rest = nil, {}, {}
        for _, id in ipairs(queue) do
            -- A note answered while it waited here (a late answer to the ask before) is dropped.
            local e = asks[id]
            if e ~= nil then
                if num == nil then num = e.num end
                if e.num == num and #ids < M.WORDS_ASK_MAX then ids[#ids + 1] = id else rest[#rest + 1] = id end
            end
        end
        queue = rest
        if #ids == 0 then return end
        for _, id in ipairs(ids) do asks[id].queued = false end
        -- A survivor gone since: their notes are asked again when a page shows them.
        local player = getSpecificPlayer(num)
        if player == nil then return end
        -- Marked before the send: in single player the answer comes back inside it.
        for _, id in ipairs(ids) do asks[id].sent = t end
        lastSendAt = t
        M.send(player, M.NET_WORDS, { ids = ids })
    end

    --- An ask that got no answer is sent again, a few times.
    local function retry()
        local t = now()
        for _, e in pairs(asks) do
            if e.sent ~= nil and t - e.sent >= M.WORDS_RETRY_MS then
                e.sent = nil
                e.misses = e.misses + 1
                if e.misses >= M.WORDS_RETRIES then
                    e.misses, e.at = 0, t + M.WORDS_REASK_MS
                else
                    want(e.item, e.num)
                end
            end
        end
        flush()
    end

    --- Voice the items of `container`; its clue notes without words are asked about for local
    --- player `num`.
    local function voiceContainer(container, num)
        local items = container:getItems()
        for i = 0, items:size() - 1 do
            local item = items:get(i)
            if M.voice(item) then
                refreshOpen(item)
            elseif num ~= nil and isClueNote(item) then
                want(item, num)
            end
        end
    end

    --- Every container a page shows is the survivor's to ask about: the authority checks reach.
    function M.onRefreshInventoryWindowContainers(page, state)
        if state ~= "buttonsAdded" or type(page) ~= "table" or type(page.backpacks) ~= "table" then return end
        local num = type(page.player) == "number" and page.player or nil
        for _, button in ipairs(page.backpacks) do
            if button.inventory ~= nil then voiceContainer(button.inventory, num) end
        end
        flush()
    end

    --- The note `id`, as asked about, else in a local survivor's inventory.
    local function localNote(id)
        local e = asks[id]
        if e ~= nil and isClueNote(e.item) then return e.item end
        for i = 0, getNumActivePlayers() - 1 do
            local player = getSpecificPlayer(i)
            local inv = player ~= nil and player:getInventory() or nil
            local item = inv ~= nil and inv:getItemWithIDRecursiv(id) or nil
            if isClueNote(item) then return item end
        end
        return nil
    end

    --- The authority's answer: words for notes in reach, kept on the note and said; the ids it
    --- will not word, never asked again; the rest it read, asked again only after WORDS_REASK_MS.
    function M.onNoteWords(args)
        if type(args) ~= "table" then return end
        local t = now()
        if type(args.read) == "table" then
            for _, id in ipairs(args.read) do
                local e = asks[id]
                if e ~= nil and e.sent ~= nil then e.sent, e.misses, e.at = nil, 0, t + M.WORDS_REASK_MS end
            end
        end
        if type(args.none) == "table" then
            for _, id in ipairs(args.none) do
                local e = asks[id]
                if e ~= nil then e.never = true end
            end
        end
        local said = false
        for _, entry in ipairs(type(args.notes) == "table" and args.notes or {}) do
            local id = type(entry) == "table" and M.finite(entry.id) or nil
            local item = id ~= nil and localNote(id) or nil
            if item ~= nil then
                -- In single player the authority already gave this very item its words.
                local md = item:getModData()
                if M.wordsOf(item) == nil then
                    md[M.WORDS_TAG] = entry.words
                    if M.wordsOf(item) == nil then md[M.WORDS_TAG] = nil end
                end
                if M.voice(item) then
                    asks[id] = nil
                    refreshOpen(item)
                    said = true
                end
            end
        end
        if said and ISInventoryPage ~= nil and ISInventoryPage.dirtyUI ~= nil then ISInventoryPage.dirtyUI() end
    end

    --- A note opened where it lies, without its words, is asked about too.
    function M.askNoteWords(player, item)
        want(item, playerNumOf(player))
        flush()
    end

    M.addTeardown(PART, function()
        for _, win in pairs(open) do win:close() end
        asks, queue, lastSendAt = {}, {}, nil
    end)
    M.addTicker(PART, 0.5, retry)
    M.addHandler(PART, "OnRefreshInventoryWindowContainers", M.onRefreshInventoryWindowContainers)
    if M.addHandler(PART, "OnFillInventoryObjectContextMenu", onFillInventoryObjectContextMenu) ~= nil then
        M.status(PART, true)
    end
end
