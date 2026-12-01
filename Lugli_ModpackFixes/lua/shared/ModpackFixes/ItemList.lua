--[[
Item List: the debug menu's "Items" window and the admin panel's item list (vanilla
ISItemsListViewer and ISItemsListTable).

What happens today. Every open splits getAllItems() by module and builds a full ISItemsListTable
for "All" and for every module. Each table adds its rows one at a time (two Java calls a row) and
sorts with a comparator that asks Java for both items' display names on every comparison. While
the window is open, ISScrollingListBox:prerender walks every row of the shown list each frame to
draw the thirty that fit, and every mouse move walks the rows again to find the one under the
cursor. A keystroke in a filter reads every item's name from Java again and re-adds every match.
With a large item list the window is slow to open and costs frame time while it is open.

What this part changes, with the same rows, order, counts and filter options in every tab:
  open    each item's name, type and categories are read once per window; "All" is sorted once,
          by the built-in comparison on unique keys (name, a separator, position), which orders
          names exactly as the vanilla comparator does; each module tab takes the "All" order
          filtered to its module and is filled the first time it is drawn.
  draw    the list draws, hit-tests and scrolls by index arithmetic over the visible rows: every
          row of this list has one height. A row of any other height hands the list back to the
          vanilla code for good.
  filter  each filter's constant work (lower-casing and checking the typed pattern, an "Any"
          choice) is done once per keystroke instead of once per item, and the matches are added
          in one pass. A typed pattern the game's matcher would raise on shows no rows, as it does
          today, without the error.
Each piece installs only over the game's own functions.
]]
require "ModpackFixes_Status"
local M = LugliModpackFixes

local VIEWER = "ISUI/AdminPanel/ISItemsListViewer.lua"
local TABLE = "ISUI/AdminPanel/ISItemsListTable.lua"
local LIST = "ISUI/ISScrollingListBox.lua"
local SEP = string.char(1)
-- The build whose Item List and ISScrollingListBox code this part repeats, as GameVersion.getInt().
local BUILD = 42022

local I = {}
M.ItemList = I
I.stats = { opens = 0, deferred = 0, filled = 0, fastFrames = 0, handback = 0, filters = 0, sortFallback = 0 }
I.pieces = {}

local V = {}            -- the game's filter functions, captured at install
local live = function() return false end
local trip = function() end
local FONT_HGT_SMALL = 0

local function pack(...)
    return { n = select("#", ...), ... }
end

-- ---------------------------------------------------------------------------- records and order

-- One record per script item and window: every field is a value the vanilla code reads from Java.
local function record(cache, item)
    local r = cache[item]
    if r then return r end
    local it = item:getItemType()
    r = {
        item = item, text = item:getDisplayName(), it = it, its = it:toString(),
        dc = item:getDisplayCategory(), lt = item:getLootType(),
    }
    cache[item] = r
    return r
end

local function byText(a, b) return a.text < b.text end

-- Orders rows by display name. Lua '<' on strings is String.compareTo, the comparison behind the
-- vanilla string.sort comparator, so name order is the same; rows with equal names are in no
-- particular order in either. The built-in comparison avoids a Lua call per comparison: a key is
-- the name, SEP and the row's position, so keys are unique and a name sorts before any longer
-- name it prefixes, as it does on its own.
local function sortRows(rows)
    local n = #rows
    local keys, byKey = {}, {}
    for i = 1, n do
        local text = rows[i].text
        if string.find(text, SEP, 1, true) then
            I.stats.sortFallback = I.stats.sortFallback + 1
            table.sort(rows, byText)
            return
        end
        local key = text .. SEP .. i
        keys[i] = key
        byKey[key] = rows[i]
    end
    if not pcall(table.sort, keys) then
        I.stats.sortFallback = I.stats.sortFallback + 1
        table.sort(rows, byText)
        return
    end
    for i = 1, n do rows[i] = byKey[keys[i]] end
end
I.sortRows = sortRows

local function rowsFor(cache, list)
    local rows = {}
    for i = 1, #list do
        local r = record(cache, list[i])
        rows[i] = { r = r, text = r.text, pos = i }
    end
    sortRows(rows)
    return rows
end

-- ---------------------------------------------------------------------------- open

local handoff = nil     -- rows the viewer has already ordered for the list it is about to fill

local function fillWith(view, list, rows)
    handoff = { list = list, rows = rows }
    view:initList(list)
    handoff = nil
end

-- A module tab is filled when it is first drawn. Drawing is the one thing every way of showing a
-- tab does: ISTabPanel's tab drag sets activeView without calling onActivateView. It fills through
-- initList, so it fills the game's way once the part is off.
local function pendingPrerender(view)
    I.materialize(view)
    return getmetatable(view).prerender(view)
end

function I.materialize(view)
    local p = view.uflPending
    if not p then return end
    view.uflPending = nil
    view.prerender = nil
    I.stats.filled = I.stats.filled + 1
    fillWith(view, p.list, p.rows)
end

-- Every read, and every table it creates, comes before the first view is added: a failure leaves
-- the window as the game's own initList finds it.
local function viewerInitList(self)
    I.stats.opens = I.stats.opens + 1
    local cache = {}
    local all = getAllItems()
    local module, moduleNames, allItems, allRows, modulePos = {}, {}, {}, {}, {}
    for i = 0, all:size() - 1 do
        local item = all:get(i)
        if not item:getObsolete() and not item:isHidden() then
            local mn = item:getModuleName()
            local bucket = module[mn]
            if not bucket then
                bucket = {}
                module[mn] = bucket
                table.insert(moduleNames, mn)
            end
            bucket[#bucket + 1] = item
            allItems[#allItems + 1] = item
            local r = record(cache, item)
            r.mn = mn
            modulePos[r] = #bucket
            allRows[#allItems] = { r = r, text = r.text, pos = #allItems }
        end
    end
    table.sort(moduleNames, function(a, b) return not string.sort(a, b) end)
    sortRows(allRows)

    local moduleRows = {}
    for i = 1, #allRows do
        local r = allRows[i].r
        local rows = moduleRows[r.mn]
        if not rows then
            rows = {}
            moduleRows[r.mn] = rows
        end
        rows[#rows + 1] = { r = r, text = r.text, pos = modulePos[r] }
    end

    local w, h = self.panel.width, self.panel.height - self.panel.tabHeight
    local listBox = ISItemsListTable:new(0, 0, w, h, self)
    listBox:initialise()
    local tabs = {}
    for _, moduleName in ipairs(moduleNames) do
        if moduleName ~= "Moveables" then
            local cat1 = ISItemsListTable:new(0, 0, w, h, self)
            cat1:initialise()
            tabs[#tabs + 1] = { name = moduleName, view = cat1 }
        end
    end

    self.items, self.module, self.uflRecords = all, module, cache
    self.panel:addView(getText("ContextMenu_All"), listBox)
    fillWith(listBox, allItems, allRows)
    for _, tab in ipairs(tabs) do
        self.panel:addView(tab.name, tab.view)
        tab.view.uflPending = { list = module[tab.name], rows = moduleRows[tab.name] }
        tab.view.prerender = pendingPrerender
        I.stats.deferred = I.stats.deferred + 1
    end
    self.panel:activateView(getText("ContextMenu_All"))
end

local function recordsOf(self)
    local cache = (self.viewer and self.viewer.uflRecords) or self.uflRecords
    if not cache then
        cache = {}
        self.uflRecords = cache
    end
    return cache
end

-- Every read that can fail (Java reads, translations, the sorts) comes before the list and its
-- filter options change: a failure leaves them as the game's own initList finds them.
local function tableInitList(self, module)
    local rows
    if handoff and handoff.list == module then
        rows = handoff.rows
    else
        rows = rowsFor(recordsOf(self), module)
    end

    -- Categories are collected first-seen in the caller's order, as vanilla collects them.
    local cache = recordsOf(self)
    local categoryNames, displayCategoryNames, lootCategoryNames = {}, {}, {}
    local categoryMap, displayCategoryMap, lootCategoryMap = {}, {}, {}
    for _, v in ipairs(module) do
        local r = record(cache, v)
        if not categoryMap[r.its] then
            categoryMap[r.its] = true
            table.insert(categoryNames, r.it)
        end
        if not displayCategoryMap[r.dc] then
            displayCategoryMap[r.dc] = true
            table.insert(displayCategoryNames, r.dc)
        end
        if not lootCategoryMap[r.lt] then
            lootCategoryMap[r.lt] = true
            table.insert(lootCategoryNames, r.lt)
        end
    end
    table.sort(categoryNames, function(a, b) return not string.sort(getText(a:getTranslationName()), getText(b:getTranslationName())) end)
    table.sort(displayCategoryNames, function(a, b) return not string.sort(getText("IGUI_ItemCat_" .. a), getText("IGUI_ItemCat_" .. b)) end)
    table.sort(lootCategoryNames, function(a, b) return not string.sort(a, b) end)

    local map, datas = self.filterWidgetMap, self.datas
    local comboCategory = map[ISItemsListTable.COLUMN_CATEGORY]
    local comboDisplay = map[ISItemsListTable.COLUMN_DISPLAY_CATEGORY]
    local comboLoot = map[ISItemsListTable.COLUMN_LOOT_CATEGORY]
    local flagCombos = { map[ISItemsListTable.COLUMN_CRAFT], map[ISItemsListTable.COLUMN_FORAGE], map[ISItemsListTable.COLUMN_LOOT] }
    if not (datas and comboCategory and comboDisplay and comboLoot and flagCombos[1] and flagCombos[2] and flagCombos[3]) then
        error("an Item List column is missing")
    end

    self.totalResult = 0
    local items, ih, count = datas.items, datas.itemheight, datas.count
    local had = #items
    for i = 1, #rows do
        local row = rows[i]
        items[had + i] = { text = row.text, item = row.r.item, itemindex = count + row.pos, height = ih }
    end
    datas.count = count + #rows
    datas:setScrollHeight(datas:getScrollHeight() + ih * #rows)
    if had > 0 then
        -- Rows were already in the list: vanilla sorts the union, so do exactly that.
        table.sort(items, function(a, b) return not string.sort(a.item:getDisplayName(), b.item:getDisplayName()) end)
    end
    self.totalResult = #rows

    comboCategory:addOption(getText("IGUI_Any"))
    for _, categoryName in ipairs(categoryNames) do
        comboCategory:addOptionWithData(getText(categoryName:getTranslationName()), categoryName)
    end

    comboDisplay:addOption(getText("IGUI_Any"))
    comboDisplay:addOption(getText("IGUI_NoCategorySet"))
    for _, displayCategoryName in ipairs(displayCategoryNames) do
        comboDisplay:addOptionWithData(getText("IGUI_ItemCat_" .. displayCategoryName), displayCategoryName)
    end

    comboLoot:addOption(getText("IGUI_Any"))
    for _, lootCategoryName in ipairs(lootCategoryNames) do
        comboLoot:addOptionWithData(getText("Sandbox_" .. lootCategoryName .. "LootNew"), lootCategoryName)
    end

    for _, combo in ipairs(flagCombos) do
        combo:addOption(getText("IGUI_Any"))
        combo:addOptionWithData(getText("IGUI_False"), false)
        combo:addOptionWithData(getText("IGUI_True"), true)
    end
end

-- ---------------------------------------------------------------------------- draw

local FAST_METHODS = { "prerender", "rowAt", "topOfItem", "ensureVisible" }

local function handBack(box)
    for _, k in ipairs(FAST_METHODS) do box[k] = nil end
    box.uflFast = nil
    I.stats.handback = I.stats.handback + 1
end

-- Index arithmetic equals the vanilla walk only while every row has the list's item height.
-- Checked in full when the row table, its length or the item height changes; the rows in view are
-- checked again every frame.
local function uniform(box)
    local items, ih = box.items, box.itemheight
    if box.uflSeen == items and box.uflSeenN == #items and box.uflSeenH == ih then return true end
    for i = 1, #items do
        local h = items[i].height
        if h ~= nil and h ~= ih then return false end
    end
    box.uflSeen, box.uflSeenN, box.uflSeenH = items, #items, ih
    return true
end
I.uniform = uniform

local function fastRowAt(self, x, y)
    if not uniform(self) then handBack(self); return self:rowAt(x, y) end
    if y < 0 then return -1 end
    local i = math.floor(y / self.itemheight) + 1
    local v = self.items[i]
    if not v then return -1 end
    if not v.height then v.height = self.itemheight end
    return i
end

local function fastTopOfItem(self, index)
    if not uniform(self) then handBack(self); return self:topOfItem(index) end
    if not self.items[index] then return -1 end
    return (index - 1) * self.itemheight
end

local function fastEnsureVisible(self, index)
    if not uniform(self) then handBack(self); return self:ensureVisible(index) end
    if not index or index < 1 or index > #self.items then return end
    local y, height = (index - 1) * self.itemheight, self.items[index].height
    if not self.smoothScrollTargetY then self.smoothScrollY = self:getYScroll() end
    if y <= 0 - self:getYScroll() then
        self.smoothScrollTargetY = 0 - y
    elseif y + height > 0 - self:getYScroll() + self.height then
        self.smoothScrollTargetY = 0 - (y + height - self.height)
    end
end

-- ISScrollingListBox:prerender with its row loop bounded to the rows that can intersect the view.
-- Rows outside it are the ones vanilla's drawDatas returns from without drawing.
local function fastPrerender(self)
    if self.items == nil then return end
    if not uniform(self) then handBack(self); return self:prerender() end
    local items, ih, ys = self.items, self.itemheight, self:getYScroll()
    local n = #items
    -- drawDatas draws a row unless y + yscroll + itemheight < 0 or y + yscroll >= height.
    local first = math.max(1, math.ceil(-ys / ih))
    local last = math.min(n, math.ceil((self.height - ys) / ih))
    for i = first, last do
        local h = items[i].height
        if h ~= nil and h ~= ih then handBack(self); return self:prerender() end
    end
    I.stats.fastFrames = I.stats.fastFrames + 1

    local stencilX, stencilY, stencilX2, stencilY2 = 0, 0, self.width, self.height
    self:drawRect(0, -self:getYScroll(), self.width, self.height, self.backgroundColor.a, self.backgroundColor.r, self.backgroundColor.g, self.backgroundColor.b)
    if self.drawBorder then
        self:drawRectBorder(0, -self:getYScroll(), self.width, self.height, self.borderColor.a, self.borderColor.r, self.borderColor.g, self.borderColor.b)
        stencilX, stencilY, stencilX2, stencilY2 = 1, 1, self.width - 1, self.height - 1
    end
    if self:isVScrollBarVisible() then
        stencilX2 = self.vscroll.x + 3
    end
    if self:parentsHaveScrollChildren() then
        stencilX = self.javaObject:clampToParentX(self:getAbsoluteX() + stencilX) - self:getAbsoluteX()
        stencilX2 = self.javaObject:clampToParentX(self:getAbsoluteX() + stencilX2) - self:getAbsoluteX()
        stencilY = self.javaObject:clampToParentY(self:getAbsoluteY() + stencilY) - self:getAbsoluteY()
        stencilY2 = self.javaObject:clampToParentY(self:getAbsoluteY() + stencilY2) - self:getAbsoluteY()
    end
    self:setStencilRect(stencilX, stencilY, stencilX2 - stencilX, stencilY2 - stencilY)

    if self.selected ~= -1 and self.selected > n then
        self.selected = n
    end

    local altBg = self.altBgColor
    for i = first, last do
        local v = items[i]
        if not v.height then v.height = ih end
        local y = (i - 1) * ih
        local alt = i % 2 == 0
        if alt and altBg then
            self:drawRect(0, y, self:getWidth(), v.height - 1, altBg.r, altBg.g, altBg.b, altBg.a)
        end
        v.index = i
        local y2 = self:doDrawItem(y, v, alt)
        if self.stopPrerender then
            self.stopPrerender = false
            return
        end
        if y2 - y ~= ih then
            v.height = y2 - y
            self:clearStencilRect()
            handBack(self)
            return
        end
    end
    self.listHeight = n * ih
    self:setScrollHeight(n * ih)
    self:clearStencilRect()
    if self.doRepaintStencil then
        self:repaintStencilRect(stencilX, stencilY, stencilX2 - stencilX, stencilY2 - stencilY)
    end

    local mouseY = self:getMouseY()
    self:updateSmoothScrolling()
    if mouseY ~= self:getMouseY() and self:isMouseOver() then
        self:onMouseMove(0, self:getMouseY() - mouseY)
    end
    self:updateTooltip()

    if #self.columns > 0 then
        self:drawRectBorderStatic(0, 0 - self.itemheight, self.width, self.itemheight, 1, self.borderColor.r, self.borderColor.g, self.borderColor.b)
        self:drawRectStatic(0, 0 - self.itemheight, self.width, self.itemheight, self.listHeaderColor.a, self.listHeaderColor.r, self.listHeaderColor.g, self.listHeaderColor.b)
        local dyText = (self.itemheight - FONT_HGT_SMALL) / 2
        for _, v in ipairs(self.columns) do
            self:drawRectStatic(v.size, 0 - self.itemheight, 1, self.itemheight + math.min(self.height, self.itemheight * n - 1), 1, self.borderColor.r, self.borderColor.g, self.borderColor.b)
            if v.name then
                self:drawText(v.name, v.size + 10, 0 - self.itemheight - 1 + dyText - self:getYScroll(), 1, 1, 1, 1, UIFont.Small)
            end
        end
    end
    if self.useStencilForChildren then
        self:setStencilRect(0, 0, self.width, self.height)
    end
end

-- A list box's own copy of a method: the class method once the part is off, and on its first
-- error the part trips and the class method runs instead.
local function guarded(key, fast)
    return function(self, ...)
        if not live() then
            handBack(self)
            return self[key](self, ...)
        end
        local res = pack(pcall(fast, self, ...))
        if res[1] then return unpack(res, 2, res.n) end
        trip(res[2])
        handBack(self)
        return self[key](self, ...)
    end
end

local fastMethods = {
    prerender = guarded("prerender", fastPrerender),
    rowAt = guarded("rowAt", fastRowAt),
    topOfItem = guarded("topOfItem", fastTopOfItem),
    ensureVisible = guarded("ensureVisible", fastEnsureVisible),
}

local function attachDraw(self)
    local box = self.datas
    if box and getmetatable(box) == ISScrollingListBox then
        for _, k in ipairs(FAST_METHODS) do box[k] = fastMethods[k] end
        box.uflFast = true
    end
end

-- ---------------------------------------------------------------------------- filter

local PASS = "pass"
local FAIL_ALL = "fail"

-- Kahlua's matcher (StringLib.match) raises on reaching a broken pattern item, and a match only
-- succeeds after reaching every item, so a pattern with one matches no row: vanilla's filter then
-- raised (logged, and the debugger in debug mode) and showed nothing. Only captures and '%' items
-- can raise, so this reads just those. "raises": certain to raise when reached. "backref": %0-%9,
-- whose outcome depends on the row. checkStringPattern has already rejected '['.
local function patternKind(p)
    local i, n, open, level, backref = 1, #p, 0, 0, false
    while i <= n do
        local c = string.sub(p, i, i)
        if c == "(" then
            level = level + 1
            if level > 32 then return "raises" end
            open = open + 1
        elseif c == ")" then
            if open == 0 then return "raises" end
            open = open - 1
        elseif c == "%" then
            local e = string.sub(p, i + 1, i + 1)
            if e == "" or e == "f" then return "raises" end
            if e == "b" then
                if i + 3 > n then return "raises" end
                i = i + 2
            elseif string.find(e, "^%d$") then
                backref = true
            end
            i = i + 1
        end
        i = i + 1
    end
    if open > 0 then return "raises" end
    return backref and "backref" or "plain"
end
I.patternKind = patternKind

local function lowerName(r)
    local s = r.lname
    if not s then
        s = string.lower(r.text)
        r.lname = s
    end
    return s
end

local function lowerType(r)
    local s = r.ltype
    if not s then
        s = string.lower(r.item:getName())
        r.ltype = s
    end
    return s
end

-- One filter widget as a per-row test, with everything that does not depend on the row done once.
-- A filter that is not the game's (a mod's, or one some mod replaced) runs as it is. A pattern
-- that raises matches nothing, as the '[' that checkStringPattern rejects does. A back-reference
-- that raises on a row (Kahlua rejects even a valid one) marks state.bad, and no row can have
-- matched before it.
local function compile(w, state)
    local f = w.itemsListFilter
    if f ~= nil and (f == V.filterName or f == V.filterWeaponType) then
        local txt = string.lower(w:getInternalText())
        if not checkStringPattern(txt) then return FAIL_ALL end
        if txt == "" then return PASS end
        local kind = patternKind(txt)
        if kind == "raises" then return FAIL_ALL end
        local field = (f == V.filterName) and lowerName or lowerType
        if kind == "backref" then
            return function(r)
                local ok, m = pcall(string.match, field(r), txt)
                if ok then return m end
                state.bad = true
                return false
            end
        end
        return function(r) return string.match(field(r), txt) end
    end
    if f ~= nil and (f == V.filterCategory or f == V.filterDisplayCategory or f == V.filterLootCategory
            or f == V.filterCraft or f == V.filterForage or f == V.filterLoot) and w.selected == 1 then
        return PASS
    end
    return function(r) return f(nil, w, r.item) end
end
I.compile = compile

local function fastFilterChange(widget)
    I.stats.filters = I.stats.filters + 1
    local tbl = widget.parent
    I.materialize(tbl)

    local tests, failAll, state = {}, false, {}
    for _, w in ipairs(tbl.filterWidgets) do
        if w and w.itemsListFilter then
            local t = compile(w, state)
            if t == FAIL_ALL then
                failAll = true
                break
            elseif t ~= PASS then
                tests[#tests + 1] = t
            end
        end
    end

    local datas = tbl.datas
    if not datas.fullList then datas.fullList = datas.items end
    tbl.totalResult = 0
    datas:clear()
    local cache = recordsOf(tbl)
    local items, ih, n, nt = datas.items, datas.itemheight, 0, #tests
    if not failAll then
        for i, v in ipairs(datas.fullList) do
            local r = record(cache, v.item)
            local add = true
            for k = 1, nt do
                if not tests[k](r) then
                    add = false
                    break
                end
            end
            if state.bad then break end
            if add then
                n = n + 1
                items[n] = { text = i, item = v.item, itemindex = n, height = ih }
            end
        end
    end
    datas.count = n
    datas:setScrollHeight(datas:getScrollHeight() + ih * n)
    tbl.totalResult = n
end

-- ---------------------------------------------------------------------------- install

local FILTERS = { "filterName", "filterWeaponType", "filterCategory", "filterDisplayCategory",
    "filterLootCategory", "filterCraft", "filterForage", "filterLoot" }

local function openIsGame()
    return M.isGameFunction(ISItemsListViewer.initList, VIEWER) and M.isGameFunction(ISItemsListTable.initList, TABLE)
end

local function drawIsGame()
    for _, k in ipairs(FAST_METHODS) do
        if not M.isGameFunction(ISScrollingListBox[k], LIST) then return false end
    end
    return M.isGameFunction(ISItemsListTable.createChildren, TABLE)
end

local function filterIsGame()
    return M.isGameFunction(ISItemsListTable.onFilterChange, TABLE) and type(checkStringPattern) == "function"
end

local function check()
    if getCore():getGameVersion():getInt() < BUILD then return "written for build 42.22 or later" end
    if type(ISItemsListViewer) ~= "table" or type(ISItemsListTable) ~= "table" or type(ISScrollingListBox) ~= "table" then
        return "the Item List classes are missing"
    end
    if not openIsGame() and not drawIsGame() and not filterIsGame() then
        return "initList, the list draw and onFilterChange are not the game's"
    end
end

local function install(ctx)
    live = ctx.enabled
    trip = function(err) M.trip(ctx.def, err) end
    FONT_HGT_SMALL = getTextManager():getFontHeight(UIFont.Small)
    local kept = {}

    if openIsGame() then
        ctx.wrap(ISItemsListViewer, "initList", function() return viewerInitList end)
        ctx.wrap(ISItemsListTable, "initList", function() return tableInitList end)
        I.pieces.open = true
    else
        kept[#kept + 1] = "open kept: initList is not the game's"
    end

    if drawIsGame() then
        ctx.wrap(ISItemsListTable, "createChildren", function(callOriginal)
            return function(self, ...)
                callOriginal(self, ...)
                attachDraw(self)
            end
        end)
        I.pieces.draw = true
    else
        kept[#kept + 1] = "draw kept: the list box draw is not the game's"
    end

    if filterIsGame() then
        -- A filter compiles to the game's semantics only while it is the game's own function.
        for _, k in ipairs(FILTERS) do
            local f = ISItemsListTable[k]
            if M.isGameFunction(f, TABLE) then V[k] = f end
        end
        ctx.wrap(ISItemsListTable, "onFilterChange", function() return fastFilterChange end)
        I.pieces.filter = true
    else
        kept[#kept + 1] = "filter kept: onFilterChange is not the game's"
    end
    if #kept > 0 then M.log("item-list: " .. table.concat(kept, "; ")) end
end

M.addPart({
    name = "item-list",
    switch = "ItemList",
    title = "Item List: opens, scrolls and filters without the stall",
    tip = "The debug and admin Item List read every item's name from the game again on every open, every frame and every keystroke in a filter. This reads each item once per window, fills a module tab the first time you show it and draws only the rows on screen. Same rows in the same order.",
    kind = "perf",
    side = "client",
    phase = "boot",
    pins = { "vanilla.ilviewer", "vanilla.iltable", "vanilla.ilchildren", "vanilla.ilfilter",
        "vanilla.ilname", "vanilla.iltype", "vanilla.ilcategory", "vanilla.ildisplaycategory",
        "vanilla.illootcategory", "vanilla.ilcraft", "vanilla.ilforage", "vanilla.illoot",
        "vanilla.lbprerender", "vanilla.lbrowat", "vanilla.lbtop", "vanilla.lbvisible",
        "vanilla.lbclear" },
    check = check,
    install = install,
})
