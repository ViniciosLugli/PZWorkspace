--[[
Literature window: a search keystroke without the stall (vanilla ISLiteratureUI).

What happens today. ISLiteratureUI:setLists fills every tab of the character screen's Literature
window, and runs when it opens, when it closes and on every keystroke in any of its three search
boxes. Each run walks every script item (two Java calls an item), sorts the learnable recipes with
a comparator that asks getKnownRecipes():contains twice per comparison, and rebuilds the recorded
media lists, which no search changes. With a large item list every keystroke stalls the game.

What this part changes, with the same rows, order, heights and counts in every tab:
  lists   what the item walk finds changes only through ISLiteratureUI.SetItemHidden, so it is kept
          from one vanilla run with every search empty (the window's first fill) until that is
          called. The recipes need one more walk of the items, done at the first refill so the
          first open costs what vanilla's does. A keystroke refills the three lists from it,
          reads what the character knows once, and sorts the recipes only when that has changed,
          giving table.sort the same input and the same answers as the vanilla comparator.
  media   each recorded media tab is refilled from the rows its first vanilla fill produced.
Rows are added as ISScrollingListBox:addItem adds them, with one setScrollHeight per list, while
the box's addItem is the game's. Each piece installs only over the game's own function.

Neat Rocco's Literature panel (NR_LiteraturePanel, shown instead of this window when its toggle is
on) copies the game's setLists and setMediaLists when it loads, before this part installs, and
fills the same lists. Those copies get the same pieces while its layout matches the pin.
]]
require "ModpackFixes_Status"
local M = LugliModpackFixes

local FILE = "ISUI/ISLiteratureUI.lua"
-- The build whose ISLiteratureUI and ISScrollingListBox this part repeats, as GameVersion.getInt().
local BUILD = 42022
local L = {}
M.Literature = L
L.stats = { fills = 0, harvests = 0, walks = 0, mediaWalks = 0, vanilla = 0, sorts = 0, mediaFills = 0, mediaHarvests = 0 }
L.pieces = {}
local V = {}
L.V = V

-- What the item walk found, shared by every window: nil until a vanilla run with empty filters,
-- and again after SetItemHidden.
local scan = nil
-- Each media tab's rows from its first vanilla fill.
local mediaRows = nil

local function row(r)
    return { item = r.item, text = r.text, lower = string.lower(r.text) }
end

local function filtersEmpty(self)
    return self.listbox1Filter:getInternalText() == "" and self.listbox2Filter:getInternalText() == ""
        and self.recipeListFilter:getInternalText() == ""
end

-- The table the game's setLists hands to setMediaLists, as the media piece saw it during a harvest.
local mediaSeen = nil

-- Runs the game's setLists, which fills the window, then keeps its two book lists and its media
-- table. The recipes wait for the first refill (collect), so a first open costs what vanilla's does.
local function harvest(self, original)
    mediaSeen = nil
    original(self)
    local s = { skill = {}, other = {}, isOther = {}, media = mediaSeen }
    mediaSeen = nil
    for i, r in ipairs(self.listbox1.items) do s.skill[i] = row(r) end
    for i, r in ipairs(self.listbox2.items) do
        s.other[i] = row(r)
        s.isOther[r.item] = true
    end
    scan = s
    L.stats.harvests = L.stats.harvests + 1
end

-- Recipes in the order vanilla collects them (script order), since table.sort is not stable and
-- that order decides which of two same-named recipes is listed; and the media table, when the
-- harvest did not see it.
local function collect(s)
    local recipes, media = {}, nil
    if s.media == nil then media = {} end
    local all = getScriptManager():getAllItems()
    for i = 0, all:size() - 1 do
        local item = all:get(i)
        if s.isOther[item] then
            local learned = item:getLearnedRecipes()
            for j = 0, learned:size() - 1 do
                local id = learned:get(j)
                local name = Translator.getRecipeName(id)
                recipes[#recipes + 1] = { id = id, name = name, lower = string.lower(name) }
            end
        end
        if media then
            local cat = item:getRecordedMediaCat()
            if cat then
                media[cat] = media[cat] or {}
                table.insert(media[cat], item)
            end
        end
    end
    s.recipes = recipes
    if media then
        s.media = media
        L.stats.mediaWalks = L.stats.mediaWalks + 1
    end
    L.stats.walks = L.stats.walks + 1
end

-- The row ISScrollingListBox:addItem appends, without its per-row setScrollHeight (a Java call):
-- the caller sets the same final height once. Only while the box's addItem is the game's.
local function append(box, text, item)
    local n = box.count + 1
    local listItem = { text = text, item = item, itemindex = n, height = box.itemheight }
    box.items[n] = listItem
    box.count = n
    return listItem
end

local function direct(box)
    return V.addItem ~= nil and box.addItem == V.addItem
end

-- Clears the box and adds the rows whose lower-cased text contains filter, as vanilla does.
local function fill(box, rows, filter)
    box:clear()
    if not direct(box) then
        for _, r in ipairs(rows) do
            if filter == "" or string.contains(r.lower, filter) then box:addItem(r.text, r.item) end
        end
        return
    end
    local added = 0
    for _, r in ipairs(rows) do
        if filter == "" or string.contains(r.lower, filter) then
            append(box, r.text, r.item)
            added = added + 1
        end
    end
    if added > 0 then box:setScrollHeight(box:getScrollHeight() + box.itemheight * added) end
end

-- The recipes in vanilla's order for what this character knows now, sorted again only when that
-- changed since this window last sorted them.
local function sortedRecipes(self, known)
    local last = self.uflLiterature
    if last and last.scan == scan then
        local same = true
        for id, k in pairs(known) do
            if last.known[id] ~= k then
                same = false
                break
            end
        end
        if same then return last.sorted end
    end
    local list = {}
    for i, r in ipairs(scan.recipes) do list[i] = r end
    table.sort(list, function(a, b)
        local ak, bk = known[a.id], known[b.id]
        if ak ~= bk then return ak end
        return a.name < b.name
    end)
    self.uflLiterature = { scan = scan, known = known, sorted = list }
    L.stats.sorts = L.stats.sorts + 1
    return list
end

local function fastSetLists(self, original)
    if scan == nil then
        if filtersEmpty(self) then return harvest(self, original) end
        L.stats.vanilla = L.stats.vanilla + 1
        return original(self)
    end
    L.stats.fills = L.stats.fills + 1

    -- Every read that can fail comes before the first list changes: if one does, the breaker
    -- runs the vanilla function on lists this call has not touched.
    if scan.recipes == nil then collect(scan) end
    local skillFilter = string.lower(self.listbox1Filter:getInternalText())
    local otherFilter = string.lower(self.listbox2Filter:getInternalText())
    local recipeFilter = string.lower(self.recipeListFilter:getInternalText())
    -- One read of the known list (a List<String>) answers what contains(id) would for every id.
    local knownRecipes = self.character:getKnownRecipes()
    local knownSet = {}
    for i = 0, knownRecipes:size() - 1 do knownSet[knownRecipes:get(i)] = true end
    local known = {}
    for _, r in ipairs(scan.recipes) do known[r.id] = knownSet[r.id] == true end
    local recipes = sortedRecipes(self, known)
    local metaKnowledge = getSandboxOptions():getOptionByName("MetaKnowledge"):getValue()
    local skillBox, otherBox, box, seedBox = self.listbox1, self.listbox2, self.recipeListBox, self.listbox5
    if not (skillBox and otherBox and box and seedBox) then error("a Literature list is missing") end
    local typeOfSeedList = {}
    for typeOfSeed in pairs(farming_vegetableconf.props) do
        table.insert(typeOfSeedList, { typeOfSeed = typeOfSeed, text = getText("Farming_" .. typeOfSeed) })
    end
    table.sort(typeOfSeedList, function(a, b) return not string.sort(a.text, b.text) end)

    fill(skillBox, scan.skill, skillFilter)
    fill(otherBox, scan.other, otherFilter)

    box:clear()
    local scrollHeight, done = 0, {}
    local add = direct(box) and append or box.addItem
    for _, r in ipairs(recipes) do
        if not done[r.name] and (recipeFilter == "" or string.contains(r.lower, recipeFilter)) then
            local listItem = add(box, r.name, r.id)
            if metaKnowledge == 3 and not known[r.id] then
                listItem.height = 0
            end
            scrollHeight = scrollHeight + listItem.height
            done[r.name] = true
        end
    end
    box:setScrollHeight(scrollHeight)

    self:setMediaLists(scan.media)

    seedBox:clear()
    for _, tos in ipairs(typeOfSeedList) do
        seedBox:addItem(tos.typeOfSeed, tos.typeOfSeed)
    end
end

local function fastSetMediaLists(self, scriptItems, original)
    mediaSeen = scriptItems
    local categories = getZomboidRadio():getRecordedMedia():getCategories()
    local n = categories:size()
    if mediaRows == nil or mediaRows.n ~= n then
        original(self, scriptItems)
        local kept = { n = n }
        for i = 1, n do
            local rows = {}
            for j, r in ipairs(self.listboxMedia[i].items) do rows[j] = { text = r.text, item = r.item } end
            kept[i] = rows
        end
        mediaRows = kept
        L.stats.mediaHarvests = L.stats.mediaHarvests + 1
        return
    end
    L.stats.mediaFills = L.stats.mediaFills + 1
    for i = 1, n do
        local box = self.listboxMedia[i]
        local category = categories:get(i - 1)
        box.scriptItem = scriptItems[category] and scriptItems[category][1] or nil
        fill(box, mediaRows[i], "")
    end
end

-- ctx.wrap builders: each wrapped class reruns its own original on a breaker trip.
local function listsOver(callOriginal)
    return function(self) return fastSetLists(self, callOriginal) end
end

local function mediaOver(callOriginal)
    return function(self, scriptItems) return fastSetMediaLists(self, scriptItems, callOriginal) end
end

local function coverNeatRocco(ctx, kept)
    local panel = NR_LiteraturePanel
    if type(panel) ~= "table" then return end
    local ok, note = M.checkPin("nr.litpanel")
    if not ok then
        kept[#kept + 1] = "Neat Rocco's panel kept: " .. tostring(note)
        return
    end
    -- A copy that is already this part's wrapper (the panel loaded after install) needs nothing.
    if M.isGameFunction(panel.setLists, FILE) then
        if L.pieces.lists then
            ctx.wrap(panel, "setLists", listsOver)
            L.pieces.nrLists = true
        else
            kept[#kept + 1] = "Neat Rocco's lists kept with the window's"
        end
    elseif panel.setLists ~= ISLiteratureUI.setLists then
        kept[#kept + 1] = "Neat Rocco's lists kept: its setLists is not the game's"
    end
    if M.isGameFunction(panel.setMediaLists, FILE) then
        if L.pieces.media then
            ctx.wrap(panel, "setMediaLists", mediaOver)
            L.pieces.nrMedia = true
        else
            kept[#kept + 1] = "Neat Rocco's media kept with the window's"
        end
    elseif panel.setMediaLists ~= ISLiteratureUI.setMediaLists then
        kept[#kept + 1] = "Neat Rocco's media kept: its setMediaLists is not the game's"
    end
end

local function check()
    if getCore():getGameVersion():getInt() < BUILD then return "written for build 42.22 or later" end
    if type(ISLiteratureUI) ~= "table" then return "ISLiteratureUI is missing" end
    if not M.isGameFunction(ISLiteratureUI.setLists, FILE) and not M.isGameFunction(ISLiteratureUI.setMediaLists, FILE) then
        return "setLists and setMediaLists are not the game's"
    end
end

local function install(ctx)
    local kept = {}
    if type(ISScrollingListBox) == "table" and M.isGameFunction(ISScrollingListBox.addItem, "ISUI/ISScrollingListBox.lua") then
        V.addItem = ISScrollingListBox.addItem
    else
        kept[#kept + 1] = "rows added one by one: ISScrollingListBox.addItem is not the game's"
    end

    if M.isGameFunction(ISLiteratureUI.setLists, FILE) and type(ISLiteratureUI.SetItemHidden) == "function"
            and type(string.contains) == "function" then
        ctx.wrap(ISLiteratureUI, "setLists", function(callOriginal)
            V.setLists = callOriginal
            return listsOver(callOriginal)
        end)
        -- Not through ctx.wrap: the walk has to be dropped even while the part is not live.
        local hide = ISLiteratureUI.SetItemHidden
        local function setItemHidden(fullType, hidden)
            scan = nil
            return hide(fullType, hidden)
        end
        ISLiteratureUI.SetItemHidden = setItemHidden
        if ISLiteratureUI.SetItemHidden ~= setItemHidden then error("SetItemHidden rejected the assignment") end
        ctx.undo(function()
            if ISLiteratureUI.SetItemHidden == setItemHidden then ISLiteratureUI.SetItemHidden = hide end
        end)
        L.pieces.lists = true
    else
        kept[#kept + 1] = "lists kept: setLists is not the game's"
    end

    if M.isGameFunction(ISLiteratureUI.setMediaLists, FILE) then
        ctx.wrap(ISLiteratureUI, "setMediaLists", function(callOriginal)
            V.setMediaLists = callOriginal
            return mediaOver(callOriginal)
        end)
        L.pieces.media = true
    else
        kept[#kept + 1] = "media kept: setMediaLists is not the game's"
    end
    coverNeatRocco(ctx, kept)
    if #kept > 0 then M.log("literature: " .. table.concat(kept, "; ")) end
end

M.addPart({
    name = "literature",
    switch = "Literature",
    title = "Literature window: no stall on each search keystroke",
    tip = "Every keystroke in the Literature window's search boxes made the game walk every item and sort every recipe again. This keeps what a keystroke cannot change and sorts again only when you learn or forget a recipe. Same rows in the same order.",
    kind = "perf",
    side = "client",
    phase = "boot",
    pins = { "vanilla.litsetlists", "vanilla.litmedia", "vanilla.lithidden", "vanilla.lbadd",
        "vanilla.lbclear" },
    check = check,
    install = install,
})
