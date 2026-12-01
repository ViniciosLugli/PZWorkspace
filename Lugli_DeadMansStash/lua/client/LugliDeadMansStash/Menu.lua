--[[
    Menu
    Right-click on a sealed gate (a box or a safe): one submenu named for the gate, holding Inspect
    and every route of its kind in the kind's fixed order. A route this survivor cannot take now stays listed,
    greyed out, with the reason, so the player learns what it would need. The client only
    describes; the authority decides (World.lua).

    THE PLAN IS PURE. planFor decides the entries and their tooltips and touches no menu, so the
    suite and the live handler cannot drift apart.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Config"
require "LugliDeadMansStash/Gates"
require "LugliDeadMansStash/Actions"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local PART = "Menu"

    local GOOD = " <RGB:0.6,0.9,0.6> "
    local BAD = " <RGB:0.95,0.6,0.5> "
    local PLAIN = " <RGB:1,1,1> "


    local function toolName(item)
        if item == nil then return nil end
        local ok, name = pcall(function() return item:getDisplayName() end)
        if ok and type(name) == "string" then return name end
        return nil
    end

    --- The tooltip body for one route, as plain rich text.
    local function routeTip(route)
        local text = ""
        if not route.ok then
            text = BAD .. M.reasonText(route.reason) .. " <LINE> "
            if route.reason == M.REASON_NO_TOOL or route.reason == M.REASON_TOOL_BROKEN then
                text = text .. PLAIN .. M.T("Tooltip_LugliDMS_Needs_" .. tostring(route.id), "") .. " <LINE> "
            end
            return text
        end
        local tool = toolName(route.tool)
        if tool ~= nil then
            text = text .. GOOD .. M.T("Tooltip_LugliDMS_Tool", "Tool") .. ": " .. tool .. " <LINE> "
        end
        local key = toolName(route.key)
        if key ~= nil then
            text = text .. GOOD .. M.T("Tooltip_LugliDMS_Key", "Key") .. ": " .. key .. " <LINE> "
        end
        return text .. M.routeFactsTip(M.routeFacts(route))
    end

    -- ---- the admin's entries (World.lua's admin commands, docs/31 section 7g) ---------------------

    -- The kinds an admin can set down, in the order the ground's submenu lists them.
    M.ADMIN_KINDS = { "crate", "lockbox", "footlocker", "dialsafe", "keypadsafe" }

    --- An admin's entries on a sealed box, in their own submenu after its routes: what it will
    --- pay, fill it from the bag in the main hand, put its own loot back, its key or its code
    --- (whichever the kind has), and take it away. Only a menu: the authority asks again whether
    --- this survivor is an admin.
    local function adminEntries(player, md)
        local out = {}
        local function add(op, ok, tip)
            out[#out + 1] = { kind = "admin", op = op, ok = ok, label = M.T("ContextMenu_LugliDMS_Admin_" .. op, op),
                tipName = M.T("ContextMenu_LugliDMS_Admin_" .. op, op), tipText = tip }
        end
        add("show", true)
        local held = player:getPrimaryHandItem()
        add("load", held ~= nil and instanceof(held, "InventoryContainer"),
            PLAIN .. M.T("Tooltip_LugliDMS_AdminLoad", "Hold a bag in your main hand. The box will hold new copies of what is in it, and the bag keeps its own."))
        add("clear", true)
        local kind = M.KINDS[md.kind]
        if kind ~= nil and kind.keyItem ~= nil then add("key", true) end
        local box = M.GATE_BOXES[md.kind]
        if box ~= nil and box.safe == true then add("code", true) end
        if md.admin == true then
            add("remove", true, PLAIN .. M.T("Tooltip_LugliDMS_AdminRemove", "Takes the box out of the world, with its loot."))
        else
            add("remove", false, BAD .. M.T("IGUI_LugliDMS_AdminNotPlaced", "Only a box an admin set down can be removed."))
        end
        return out
    end

    --- Is there a box of the mod's, sealed or opened, on this square?
    local function boxOnSquare(sq)
        local list = sq:getObjects()
        for i = 0, list:size() - 1 do
            if M.kindOfSprite(M.liveSpriteName(list:get(i))) ~= nil then return true end
        end
        return false
    end

    --- WHERE AN ADMIN MAY SET A BOX DOWN: the first clicked square, when it holds none yet. nil for
    --- anyone else, or a square that has one. { x, y, z } of that square.
    function M.adminPlaceAt(player, worldObjects)
        if not M.isAdmin(player) or type(worldObjects) ~= "table" then return nil end
        for _, obj in ipairs(worldObjects) do
            local sq = M.squareOfObject(obj)
            if sq ~= nil then
                if boxOnSquare(sq) then return nil end
                return { x = sq:getX(), y = sq:getY(), z = sq:getZ() }
            end
        end
        return nil
    end

    --- What the authority's answer to an admin command says, and whether it went through.
    function M.adminReplyText(args)
        if args.ok ~= true then
            if args.reason == "IGUI_LugliDMS_AdminTooMany" then
                return M.Tf(args.reason, "That bag holds more than %1 kinds of item.", M.finite(args.max) or 0), false
            end
            return M.reasonText(args.reason), false
        end
        local title = M.T("ContextMenu_LugliDMS_Gate_" .. tostring(args.kind), "Stash box") .. M.numberSuffix(args.no)
        if args.op == "place" then return M.Tf("IGUI_LugliDMS_AdminPlaced", "Set down: %1", title), true end
        if args.op == "load" then
            return M.Tf("IGUI_LugliDMS_AdminLoaded", "It will hold %1 item(s) of %2 kind(s).",
                M.finite(args.items) or 0, M.finite(args.kinds) or 0), true
        end
        if args.op == "clear" then return M.T("IGUI_LugliDMS_AdminCleared", "It holds its own loot again."), true end
        if args.op == "remove" then return M.Tf("IGUI_LugliDMS_AdminRemoved", "Removed: %1", title), true end
        if args.op == "show" then
            if type(args.loot) ~= "table" then return M.T("IGUI_LugliDMS_AdminOwnLoot", "It holds its own loot, rolled when it is opened."), true end
            return M.Tf("IGUI_LugliDMS_AdminHolds", "It will pay out %1 items of %2 kinds:",
                M.finite(args.items) or 0, #args.loot), true
        end
        if args.op == "key" then return M.T("IGUI_LugliDMS_AdminKey", "Here is its key."), true end
        if args.op == "code" and type(args.code) == "string" then
            local c = args.code
            if args.kind == "dialsafe" then
                return M.Tf("IGUI_LugliDMS_AdminCombination", "Combination %1 (right, left, right, left)",
                    table.concat({ c:sub(1, 1), c:sub(2, 2), c:sub(3, 3), c:sub(4, 4) }, "-")), true
            end
            return M.Tf("IGUI_LugliDMS_AdminCode", "Code %1", c), true
        end
        return nil, false
    end

    local function itemName(fullType)
        local ok, name = pcall(function() return getScriptManager():FindItem(fullType):getDisplayName() end)
        if ok and type(name) == "string" then return name end
        return fullType
    end

    --- THE LIST AN ADMIN READS: the box's name, then what it will pay, one line a kind of item in
    --- the order they were loaded, or that it rolls its own. Rich text for a modal.
    function M.adminLootText(args)
        local title = M.T("ContextMenu_LugliDMS_Gate_" .. tostring(args.kind), "Stash box") .. M.numberSuffix(args.no)
        local text = " <CENTRE> <SIZE:medium> " .. title .. " <LINE> <SIZE:small> <LEFT> <LINE> "
        if type(args.loot) ~= "table" then
            return text .. M.T("IGUI_LugliDMS_AdminOwnLoot", "It holds its own loot, rolled when it is opened.") .. " <LINE> "
        end
        text = text .. M.Tf("IGUI_LugliDMS_AdminHolds", "It will pay out %1 items of %2 kinds:",
            M.finite(args.items) or 0, #args.loot) .. " <LINE> <LINE> "
        for _, e in ipairs(args.loot) do
            if type(e) == "table" and type(e.fullType) == "string" then
                text = text .. (M.finite(e.count) or 0) .. " x " .. itemName(e.fullType) .. " <LINE> "
            end
        end
        return text
    end

    local function showLoot(args)
        local player = getSpecificPlayer(0)
        -- Small to start: ISModalRichText:update grows it to its text, up to the screen, then scrolls.
        local w, h = 360, 160
        local x = (getCore():getScreenWidth() - w) / 2
        local y = (getCore():getScreenHeight() - h) / 2
        local modal = ISModalRichText:new(x, y, w, h, M.adminLootText(args), false, nil, nil,
            player ~= nil and player:getPlayerNum() or 0)
        modal:initialise()
        modal:addToUIManager()
    end

    --- The authority's answer to an admin command (Actions.onReply hands it over): said over the
    --- admin's head and written to the console; what a box will pay opens as a list.
    function M.onAdminReply(args)
        local text, good = M.adminReplyText(args)
        if text == nil then return end
        M.log(PART, "admin " .. tostring(args.op) .. ": " .. text)
        if args.op == "show" and good then
            local ok, err = pcall(showLoot, args)
            if not ok then M.defect(PART, "admin loot list: " .. tostring(err)) end
            return
        end
        local player = getSpecificPlayer(0)
        if HaloTextHelper == nil or player == nil then return end
        pcall(function()
            if good then HaloTextHelper.addGoodText(player, text) else HaloTextHelper.addBadText(player, text) end
        end)
    end

    --- THE WHOLE DECISION: the gate, the submenu's title and its entries in order.
    function M.menuPlanFor(player, worldObjects)
        local obj, md = M.gateAmong(worldObjects)
        if obj == nil then return nil end
        local plan = {
            obj = obj, md = md,
            title = M.T("ContextMenu_LugliDMS_Gate_" .. tostring(md.kind), "Stash box"),
            entries = { { kind = "inspect", label = M.T("ContextMenu_LugliDMS_Inspect", "Inspect") } },
        }
        -- The gate's square, so a keypad on the grid reads as powered.
        local routes = M.routes(player, md, M.squareOf(obj))
        for i = 1, #routes do
            local r = routes[i]
            plan.entries[#plan.entries + 1] = {
                kind = "route", id = r.id, ok = r.ok == true, reason = r.reason,
                label = M.T("ContextMenu_LugliDMS_Route_" .. tostring(r.id), tostring(r.id)),
                tipName = M.T("ContextMenu_LugliDMS_Route_" .. tostring(r.id), tostring(r.id)),
                tipText = routeTip(r),
            }
        end
        if M.isAdmin(player) then plan.admin = adminEntries(player, md) end
        return plan
    end

    -- A wholesale replacement of ISWorldObjectContextMenu that drops addToolTip must cost the
    -- tooltip, never the menu.
    local function attachTooltip(opt, name, text)
        local okTip, tip = pcall(function() return ISWorldObjectContextMenu.addToolTip() end)
        if not okTip or tip == nil then return end
        pcall(function() tip:setName(name) end)
        tip.description = text
        opt.toolTip = tip
    end

    local function onInspect(player, obj)
        M.startInspect(player, obj)
    end

    local function onRoute(player, obj, routeId)
        M.startRoute(player, obj, routeId)
    end

    local function onAdmin(player, obj, op)
        local args = M.gateArgs(obj, nil)
        if args == nil then return end
        args.op = op
        M.send(player, M.NET_ADMIN, args)
    end

    local function onAdminPlace(player, at, kind)
        M.send(player, M.NET_ADMIN, { op = "place", x = at.x, y = at.y, z = at.z, kind = kind })
    end

    --- The ground's admin entry, where DevKit adds its own: a box of any kind set down here.
    local function addAdminPlace(player, context, worldObjects)
        local at = M.adminPlaceAt(player, worldObjects)
        if at == nil then return end
        local head = context:addOption(M.T("ContextMenu_LugliDMS_Admin_place", "Admin: set a stash box here"), worldObjects, nil)
        local sub = context:getNew(context)
        context:addSubMenu(head, sub)
        for _, kind in ipairs(M.ADMIN_KINDS) do
            sub:addOption(M.T("ContextMenu_LugliDMS_Gate_" .. kind, kind), player, onAdminPlace, at, kind)
        end
    end

    local function onFillWorldObjectContextMenu(playerIdx, context, worldObjects, test)
        if test then return end
        local player = getSpecificPlayer(playerIdx)
        if player == nil then return end
        addAdminPlace(player, context, worldObjects)
        local plan = M.menuPlanFor(player, worldObjects)
        if plan == nil then return end

        -- First of all: the box is what was clicked. Under vanilla's first entry it sat below
        -- whatever else shares the square (Gardening on a lawn, user review 2026-11-19). Vanilla
        -- has filled the menu before this event fires.
        local head = context:addOptionOnTop(plan.title, worldObjects, nil)
        local sub = context:getNew(context)
        context:addSubMenu(head, sub)
        for _, e in ipairs(plan.entries) do
            if e.kind == "inspect" then
                sub:addOption(e.label, player, onInspect, plan.obj)
            else
                local opt = sub:addOption(e.label, player, onRoute, plan.obj, e.id)
                if opt ~= nil then
                    if not e.ok then opt.notAvailable = true end
                    attachTooltip(opt, e.tipName, e.tipText)
                end
            end
        end
        if plan.admin == nil then return end
        local adminHead = sub:addOption(M.T("ContextMenu_LugliDMS_Admin", "Admin"), worldObjects, nil)
        local adminSub = context:getNew(context)
        context:addSubMenu(adminHead, adminSub)
        for _, e in ipairs(plan.admin) do
            local opt = adminSub:addOption(e.label, player, onAdmin, plan.obj, e.op)
            if opt ~= nil then
                if not e.ok then opt.notAvailable = true end
                if e.tipText ~= nil then attachTooltip(opt, e.tipName, e.tipText) end
            end
        end
    end

    M.addHandler(PART, "OnFillWorldObjectContextMenu", onFillWorldObjectContextMenu)

    -- What vanilla's left click works on its own (ISObjectClickHandler.doClickSpecificObject on the
    -- press, doClick's radio window): over a box, these keep their click.
    local OWN_CLICK = { "IsoDoor", "IsoWindow", "IsoCurtain", "IsoLightSwitch", "IsoWaveSignal" }
    local function hasOwnClick(object)
        local ok, own = pcall(function()
            for _, cls in ipairs(OWN_CLICK) do
                if instanceof(object, cls) then return true end
            end
            return instanceof(object, "IsoThumpable") and object:isDoor()
        end)
        return ok and own == true
    end

    --- THE BOX A LEFT CLICK MEANS: the object, else the sealed gate on its square. The picker can
    --- rank the furniture under a box, or the floor, above the box itself (IsoObjectPicker), and the
    --- press and the release are picked a frame apart, so both, and the wrap below, resolve the
    --- same way. A door, window or switch over the box keeps its own click.
    local function clickedGate(object)
        if object == nil then return nil end
        if M.sealedGateOf(object) ~= nil then return object end
        if hasOwnClick(object) then return nil end
        local sq = M.squareOfObject(object)
        if sq == nil then return nil end
        return (M.gateOnSquare(sq))
    end

    -- A LEFT CLICK ON A SEALED BOX INSPECTS IT (user review 2026-11-19), on vanilla's own terms for
    -- a click on a door (ISObjectClickHandler.doClickSpecificObject, doClickDoor): not paused, not
    -- aiming or on a ladder, on the box's floor. Past reach it walks there as vanilla walks to a
    -- container (doClick: within AUTO_WALK_TILES, square to square, with the auto-walk option on),
    -- else it says the box is too far. An opened box is a container and keeps vanilla's click.
    M.CLICK_REACH = 2.5
    local AUTO_WALK_TILES = 3

    local function autoWalks(sq, at)
        local ok, on = pcall(function() return getCore():getOptionAutoWalkContainer() end)
        if not ok or on ~= true then return false end
        local dx, dy = sq:getX() - at:getX(), sq:getY() - at:getY()
        return dx * dx + dy * dy <= AUTO_WALK_TILES * AUTO_WALK_TILES
    end

    local function sayTooFar(player)
        local text = M.reasonText("IGUI_LugliDMS_TooFar")
        M.log(PART, "said: " .. tostring(text))
        if HaloTextHelper == nil then return end
        pcall(function() HaloTextHelper.addBadText(player, text) end)
    end

    function M.onBoxClick(object)
        object = clickedGate(object)
        if object == nil then return false end
        local player = getSpecificPlayer(0)
        if player == nil or player:isDead() then return false end
        local speed = UIManager.getSpeedControls ~= nil and UIManager.getSpeedControls() or nil
        if speed ~= nil and speed:getCurrentGameSpeed() == 0 then return false end
        if player:isAiming() or player:isIgnoreContextKey() then return false end
        -- Ladders, and these two calls, came with 42.22.
        if player.isClimbingLadder ~= nil and (player:isClimbingLadder() or player:isClimbingDownLadder()) then
            return false
        end
        local sq, at = object:getSquare(), player:getCurrentSquare()
        if sq == nil or at == nil or sq:getZ() ~= at:getZ() then return false end
        -- An open window is in its own reach (it closes out of it): startInspect brings it forward.
        local showing = type(M.inspectShowing) == "function" and M.inspectShowing(player, object) == true
        if sq:DistToProper(player) > M.CLICK_REACH and not showing and not autoWalks(sq, at) then
            sayTooFar(player)
            return false
        end
        return M.startInspect(player, object) == true
    end

    -- THE ENGINE FIRES THE UP EVENT ON EVERY FRAME THE BUTTON IS HELD (UIManager.update reads the
    -- previous frame's button), with whatever the pointer was last over in the world: a drag that
    -- starts on a window and crosses the box is a click on it each frame. Vanilla acts only on
    -- an Up over the object its own Down was on (ISObjectClickHandler.downObject); so does this,
    -- comparing the boxes the two picks mean. Every press starts afresh and any other release
    -- ends it, so a press let go elsewhere never clicks on a later release. A press a window
    -- takes reaches no Down handler at all.
    -- A build, move or destroy cursor owns the press (ISObjectClickHandler hands it the Down).
    local function cursorHeld()
        local ok, drag = pcall(function() return getCell():getDrag(0) end)
        return ok and drag ~= nil
    end
    local pressed = nil
    M.addHandler(PART, "OnObjectLeftMouseButtonDown", function(object)
        pressed = not cursorHeld() and clickedGate(object) or nil
    end)
    M.addHandler(PART, "OnObjectLeftMouseButtonUp", function(object)
        local gate = clickedGate(object)
        local down = pressed
        pressed = nil
        if gate == nil or gate ~= down then return end
        local player = getSpecificPlayer(0)
        if player ~= nil and M.workBusy(player) then return end
        M.onBoxClick(gate)
    end)

    -- A SEALED BOX IS NOT A CONTAINER YET. Vanilla's own left click opens any object with a
    -- container as a loot window (ISObjectClickHandler.doClick): in reach it would show the empty
    -- box beside the look, and beyond reach it would walk the survivor over to open it instead.
    -- A click the picker gave to the furniture under a sealed box is the box's too: the box wins,
    -- and the furniture's own loot stays on the context menu. Every other click stays vanilla's.
    local wrappedDoClick = nil
    function M.wrapBoxClick()
        if ISObjectClickHandler == nil or type(ISObjectClickHandler.doClick) ~= "function" then
            M.defect(PART, "ISObjectClickHandler.doClick is missing: a sealed box opens as a container", true)
            return false
        end
        if ISObjectClickHandler.doClick == wrappedDoClick then return true end
        local original = ISObjectClickHandler.doClick
        local failed = false
        wrappedDoClick = function(object, x, y)
            if not failed then
                local ok, sealed = pcall(function()
                    return clickedGate(object) ~= nil
                end)
                if not ok then
                    failed = true
                    M.defect(PART, "sealed click check removed after: " .. tostring(sealed))
                elseif sealed then
                    return
                end
            end
            return original(object, x, y)
        end
        ISObjectClickHandler.doClick = wrappedDoClick
        return true
    end
    M.addHandler(PART, "OnGameStart", M.wrapBoxClick)
    -- The server files load before this one in the game; a suite loads its stub before the target.
    if ISObjectClickHandler ~= nil then M.wrapBoxClick() end

    --- AN ADMIN'S CHAT COMMAND, the ground's place entry without the menu: `/dms <kind>` sets a box
    --- of that kind down on the square in front of the survivor, `/dms <kind> x y [z]` on that
    --- square (z the survivor's floor when left out). It is asked of the authority as the menu
    --- asks it (NET_ADMIN place), which decides who may and where a box fits. `/dms`, `/dms help`
    --- or any other word lists the commands in the chat; a survivor who is no admin is told so
    --- and nothing is sent.
    M.CHAT_COMMAND = "/dms"
    M.CHAT_HELP = { "IGUI_LugliDMS_AdminHelpTitle", "IGUI_LugliDMS_AdminHelpPlace", "IGUI_LugliDMS_AdminHelpMenu",
        "IGUI_LugliDMS_AdminHelpHelp" }

    --- What a chat line asks: nil for a line that is not this command, "help" for the list, false
    --- for a kind with no square it can read (the usage is shown), else the place request.
    function M.adminCommand(text, player)
        if type(text) ~= "string" then return nil end
        local words = {}
        for w in string.gmatch(text, "%S+") do words[#words + 1] = w end
        if #words == 0 or string.lower(words[1]) ~= M.CHAT_COMMAND then return nil end
        local kind = words[2] ~= nil and string.lower(words[2]) or nil
        local known = false
        for _, k in ipairs(M.ADMIN_KINDS) do
            if k == kind then known = true end
        end
        if not known then return "help" end
        if player == nil then return false end
        local floor = math.floor(player:getZ())
        local x, y, z
        if #words == 2 then
            local dir = player:getDir()
            x, y, z = math.floor(player:getX()) + dir:dx(), math.floor(player:getY()) + dir:dy(), floor
        elseif #words == 4 or #words == 5 then
            x, y = tonumber(words[3]), tonumber(words[4])
            z = #words == 5 and tonumber(words[5]) or floor
        else
            return false
        end
        local function whole(v) return v ~= nil and v == math.floor(v) end
        if not (whole(x) and whole(y) and whole(z)) then return false end
        return { op = "place", kind = kind, x = x, y = y, z = z }
    end

    local function usage(player)
        if HaloTextHelper == nil or player == nil then return end
        pcall(function()
            HaloTextHelper.addBadText(player, M.T("IGUI_LugliDMS_AdminUsage",
                "/dms crate, lockbox, footlocker, dialsafe or keypadsafe: in front of you; add x y z for another square."))
        end)
    end

    local function adminOnly(player)
        if HaloTextHelper == nil or player == nil then return end
        pcall(function() HaloTextHelper.addBadText(player, M.T("IGUI_LugliDMS_AdminOnly", "Only an admin can do that.")) end)
    end

    --- The commands as lines in the chat's open tab, as vanilla adds one (ISChat.addLineInChat reads
    --- a line's getTextWithPrefix, getAuthor and setText). False when there is no chat to take them.
    local function helpInChat()
        local chat = ISChat ~= nil and ISChat.instance or nil
        local tab = chat ~= nil and (chat.chatText or chat.defaultTab) or nil
        if tab == nil or tab.tabID == nil or type(ISChat.addLineInChat) ~= "function" then return false end
        local ok = pcall(function()
            for _, key in ipairs(M.CHAT_HELP) do
                local text = M.T(key, key)
                ISChat.addLineInChat({
                    getTextWithPrefix = function() return text end,
                    getAuthor = function() return nil end,
                    setText = function(_, t) text = t end,
                }, tab.tabID)
            end
        end)
        return ok
    end

    --- One chat line as the command: true when it was this one (sent, listed, or answered with its
    --- usage), so vanilla never sends it on to the server as an unknown command.
    function M.onChatLine(chat, text)
        local player = getSpecificPlayer(0)
        local req = M.adminCommand(text, player)
        if req == nil then return false end
        pcall(function() chat:unfocus() end)
        pcall(function() chat:logChatCommand(text) end)
        if not M.isAdmin(player) then
            adminOnly(player)
        elseif req == "help" then
            if not helpInChat() then usage(player) end
        elseif req == false then
            usage(player)
        else
            M.send(player, M.NET_ADMIN, req)
        end
        pcall(function() doKeyPress(false) end)
        chat.timerTextEntry = 20
        return true
    end

    -- The chat's text box takes the function when the window is made (ISChat.createChildren), so
    -- one already made is handed the wrapper too.
    local wrappedChat = nil
    function M.wrapChatCommand()
        if ISChat == nil or type(ISChat.onCommandEntered) ~= "function" then return false end
        if ISChat.onCommandEntered == wrappedChat then return true end
        local original = ISChat.onCommandEntered
        local failed = false
        wrappedChat = function(...)
            local chat = ISChat.instance
            if not failed and chat ~= nil and chat.textEntry ~= nil then
                local ok, handled = pcall(function() return M.onChatLine(chat, chat.textEntry:getText()) end)
                if not ok then
                    failed = true
                    M.defect(PART, "the /dms chat command removed after: " .. tostring(handled))
                elseif handled then
                    return
                end
            end
            return original(...)
        end
        ISChat.onCommandEntered = wrappedChat
        local entry = ISChat.instance ~= nil and ISChat.instance.textEntry or nil
        if entry ~= nil and entry.onCommandEntered == original then entry.onCommandEntered = wrappedChat end
        return true
    end
    M.addHandler(PART, "OnGameStart", M.wrapChatCommand)
    if ISChat ~= nil then M.wrapChatCommand() end
    M.status(PART, true)
end
