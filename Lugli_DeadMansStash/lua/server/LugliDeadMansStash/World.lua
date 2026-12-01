--[[
    World
    The authority's side of every route: the wire handler, the claim clock, validation, and the
    one place a gate is opened (payout, noise, tool wear, XP, salvage).

    REBUILD, NEVER FORWARD (docs/13). A client sends only which gate and which route. The square,
    the tool, the traits and perks, the reach and the elapsed time all come from the authority's
    own view of that player, so a modified client can ask for anything and still get only what
    its survivor could do.

    THE CLAIM IS THE CLOCK. A route starts with a claim and ends with a submit; the authority
    refuses a submit that comes back sooner than the route takes, and a second survivor starting a
    gate somebody else is working on. Putting the work down records how far it got on the gate's
    store record, measured on the authority's clock, so a half-pried crate stays half pried. While
    a claim lasts the work is heard every WORK_NOISE_MS; a claim whose holder died, left, or stood
    out of reach for CLAIM_AWAY_MS is dropped for nothing, so the gate is free at once.

    THE GATE IS ITS STORE RECORD (Gating.lua). Every check and every write below goes to the
    record; the object's tag is only re-mirrored from it, and healed when a client forged it.

    A CLEARED SESSION OPENS, every time: nothing on the way to an open is rolled. A failed round
    is a retry in the game (Rounds.lua); what it costs is charged here, once a session, from the
    `fails` the submit or the release carries (Gates.playFails): a pick spends or wears its pick
    (an overset pin), a bypass sounds the alarm (a sparked wire), and a bypass put down after one
    is locked out as well. A key route matches only the key id on the gate's record (Keys.lua),
    never "any key".

    THE SAFES (docs/31 section 8) answer every submit with a NET_RESULT of their own outcome. A
    code is right (opened) or wrong (wrong, triesLeft), never per digit; the SafeTries-th wrong
    one is a lockout: a dial for half of SafeLockoutHours and quiet, a keypad for all of it and,
    with SafeAlarm, the alarm. The manipulation reveals one seeded digit a cleared session
    (revealed), and one with MANIPULATE_OPENS_AT found opens the dial. A drill wears
    on every session and a torch spends the fuel of the work each session did; both keep their
    progress, and a torch burns paper, money and food in the haul before the clients see it. A
    tool left alone cools for the time away: a drill keeps a share of its heat, a seam left near
    the contents earns that time's cooling (Gates.workResume). A bypass spends
    its scrap on every submit. A battery powers
    the keypad for good (powered). The rests in the work (Gates.WORK_CHOICES) ride on the submit
    and the release as `rests`: a finishing drill that ran red past its grace wears once more, a
    cooled seam burns at lower odds, and a rest is never credited as progress. The tag is
    re-mirrored after every answer, so tries left,
    the lockout, the found digits and the power are on the object between replies. The code
    never leaves the store, but for one digit: a manipulation's claim is answered with the digit
    its success would reveal (listenDigit), so its dial's contact sits on that number.

    THE SCORE (Rounds.lua) rides on the submit, and the drill's release, as `play`. Gates.playQ
    clamps it and Gates.playEffect turns it into a capped effect on the re-derived route: a
    quieter close, a skipped wear, gentler brute force,
    one nail more, a lower burn. Absent or garbage, it is 0: every number as it was.

    In single player sendClientCommand is broken (docs/13), so the client calls
    M.serverRequest directly and the reply comes back through M.onReply.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Config"
require "LugliDeadMansStash/Gates"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Codes"
require "LugliDeadMansStash/Gating"
require "LugliDeadMansStash/Payout"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local PART = "World"

    -- A submit is honoured once the claim is this share of the route old. The client's action
    -- runs 48 * multiplierBias units a second (GameTime.getTimeDeltaFromMultiplier, 42.22.2). The
    -- bias comes from SandboxOptions' private `speed`, which only its constructor sets (3: bias 1),
    -- so honest work lasts the full nominal; 0.7 leaves room for the network hop between claim
    -- and submit, and for a build that exposes the speed switch (its fastest case is bias 1.2).
    -- Single player and an instant-action survivor skip it: fast-forward and the cheat shorten
    -- honest work, and with one survivor there is nobody to defend (PowerGrid Repair.lua precedent).
    M.SUBMIT_FLOOR = 0.7
    -- AND A FIXED NETWORK ALLOWANCE, in seconds: the claim and the submit cross the wire apart, and
    -- a share alone leaves a short route no room. A half-second code was refused TooSoon on a local
    -- server, its claim landing 0.17 s late (MP harness, 2026-11-24); on a real connection the lag
    -- is larger. What it lets a forger skip is this much of a route, never more.
    M.SUBMIT_SLACK = 0.5
    -- The floor a claim of `seconds` on `route` is held to: a played route's share is of the
    -- shortest session its rounds allow (Rounds.roundShortest), since rounds end with the play.
    -- `ease` is the survivor's own (the claim's route.play), so a forged easy play is held to the
    -- floor of the game this survivor is really dealt.
    function M.submitFloor(seconds, route, saved, ease)
        return math.max(0, M.roundShortest(route, saved, seconds, ease) * M.SUBMIT_FLOOR - M.SUBMIT_SLACK)
    end
    -- Between two commands from one survivor.
    M.RATE_MS = 200
    -- What the claw salvages: nails, more with the trade.
    M.CLAW_NAILS = { min = 2, max = 4 }
    -- A client's tag write (ObjectModDataPacket) and its command travel on different streams
    -- (PacketTypes.java:509-510), so a forged tag can land after the request whose touch would
    -- have put it right. Every gate a request names is mirrored again this long after it.
    M.RESYNC_MS = 1000
    -- A safe's alarm: heard ALARM_RADIUS tiles out, once every ALARM_EVERY_MS for ALARM_MS.
    M.ALARM_RADIUS = 40
    M.ALARM_EVERY_MS = 5000
    M.ALARM_MS = 30000
    -- The manipulation finds at most this many digits; a success with them found opens the dial.
    M.MANIPULATE_OPENS_AT = 2
    -- A code submit without a 4-digit code.
    M.REASON_NO_ROUTE = "IGUI_LugliDMS_NoRoute"
    -- What a torch burns besides food and paper (Literature).
    M.BURN_TYPES = { ["Base.Money"] = true, ["Base.MoneyBundle"] = true }
    -- Between two resends for one survivor, apart from the routes' limit so a resend never makes
    -- a claim come back busy. The client asks at most once a second.
    M.RESEND_RATE_MS = 500
    -- Work under way is heard at its route's noise this often, between the claim and the outcome.
    M.WORK_NOISE_MS = 4000
    -- A claim's holder out of reach this long has stopped working: the claim is dropped.
    M.CLAIM_AWAY_MS = 3000
    -- The shortest lockout, one game minute, whatever SafeLockoutHours says.
    M.LOCKOUT_FLOOR_HOURS = 1 / 60
    -- The loud work's sounds one survivor may have relayed (workSound): a burst of SOUND_BURST, a
    -- sledge's swing and hit landing on one frame, refilled at SOUND_PER_SECOND.
    M.SOUND_BURST = 8
    M.SOUND_PER_SECOND = 4
    -- A running pitched loop's new pitch is passed on at most this often (the client sends one
    -- every SOUND_LOOP_EVERY_MS at most).
    M.LOOP_PITCH_MS = 1000

    local claims = {}
    local lastAt = {}
    local tracedAt = {}
    local resentAt = {}
    local wordsAt = {}
    local soundTokens = {}
    local resync = {}
    local alarms = {}

    local function now()
        return getTimestampMs ~= nil and getTimestampMs() or 0
    end

    local function nameOf(player)
        if M.isMultiplayer() then
            local ok, n = pcall(function() return player:getUsername() end)
            if ok and type(n) == "string" then return n end
        end
        return "local"
    end

    function M.reply(player, command, args)
        if M.isMultiplayer() then
            sendServerCommand(player, M.NET_MODULE, command, args)
        elseif M.onReply ~= nil then
            M.onReply(command, args)
        end
    end

    local function intArg(v)
        v = M.finite(v)
        if v == nil then return nil end
        return math.floor(v)
    end

    --- Is the survivor within M.REACH of the centre of square x,y on floor z?
    local function inReach(player, x, y, z)
        local dx, dy = player:getX() - (x + 0.5), player:getY() - (y + 0.5)
        return math.floor(player:getZ()) == z and dx * dx + dy * dy <= M.REACH * M.REACH
    end

    --- The gate a request names, if it exists, wherever the survivor is. nil plus a reason.
    local function locate(args)
        if type(args) ~= "table" then return nil, "IGUI_LugliDMS_Gone" end
        local x, y, z, i = intArg(args.x), intArg(args.y), intArg(args.z), intArg(args.i)
        if x == nil or y == nil or z == nil or i == nil then return nil, "IGUI_LugliDMS_Gone" end
        local obj, container, md = M.gateAt(x, y, z, i)
        if obj == nil then return nil, "IGUI_LugliDMS_Gone" end
        M.syncMirror(obj, md)
        if M.isMultiplayer() then
            resync[M.gateId(x, y, z, i)] = { x = x, y = y, z = z, i = i, at = now() + M.RESYNC_MS }
        end
        return { obj = obj, container = container, md = md, id = M.gateId(x, y, z, i), x = x, y = y, z = z,
            square = obj:getSquare() }
    end

    --- The gate a request names, if it exists and the survivor can reach it. nil plus a reason.
    local function resolve(player, args)
        local gate, why = locate(args)
        if gate == nil then return nil, why end
        if not inReach(player, gate.x, gate.y, gate.z) then return nil, "IGUI_LugliDMS_TooFar" end
        return gate
    end

    local function noise(player, gate, radius)
        local r = math.floor(radius + 0.5)
        if r <= 0 or addSound == nil then return end
        addSound(player, gate.x, gate.y, gate.z, r, r)
    end

    local function wear(player, tool)
        if tool == nil or tool.damageCheck == nil then return end
        local ok = pcall(function() tool:damageCheck(0, 1.0, true, true, player) end)
        if ok and M.isMultiplayer() then
            pcall(function() tool:syncItemFields() end)
        end
    end

    local function grantXp(player, xp)
        if type(xp) ~= "table" then return end
        M.grantXp(player, xp.perk, xp.amount)
    end

    --- A route's XP in another perk on an open (the pick's Lockpicking, with Neat Lockpicking).
    local function grantSkill(player, route)
        local skill = route ~= nil and route.skill or nil
        if type(skill) ~= "table" then return end
        M.grantXp(player, skill.perk, skill.opened)
    end

    --- What the score played on this try buys (Gates.playEffect), neutral for a route without one.
    local function playedOf(route)
        local played = route ~= nil and route.played or nil
        return type(played) == "table" and played or M.playEffect(nil, 0)
    end

    --- Is the tool's wear skipped, at `chance`? No draw at all for none, so an unplayed try keeps
    --- every roll it made before.
    local function wearSkipped(chance)
        chance = M.finite(chance) or 0
        return chance > 0 and ZombRand(1000) < chance * 1000
    end

    local function salvage(player, routeId, route)
        if routeId ~= "claw" then return end
        local inv = player:getInventory()
        local least = math.min(M.CLAW_NAILS.max, M.CLAW_NAILS.min + (M.finite(playedOf(route).salvage) or 0))
        local n = ZombRand(least, M.CLAW_NAILS.max + 1)
        if M.isCarpenter ~= nil and M.isCarpenter(player) then n = M.CLAW_NAILS.max end
        for _ = 1, n do
            local item = inv:AddItem("Base.Nails")
            if item ~= nil and M.isMultiplayer() then sendAddItemToContainer(inv, item) end
        end
    end

    --- The payout's damage level for a route: the sandbox's BruteDamage for full brute force, the
    --- light profile for light brute force unless BruteDamage is Off (1), 1 for a careful route.
    --- A gentle try (Gates.playEffect) takes full brute force one level lighter, never under Light (2).
    local function damageLevel(route)
        if route == nil then return 1 end
        local level = M.cfg("BruteDamage")
        if route.damage then
            if playedOf(route).gentle == true and level > 2 then return level - 1 end
            return level
        end
        if route.brute == "light" and level > 1 then return M.BRUTE_LIGHT end
        return 1
    end

    --- Paper, money and food: what a torch can set alight.
    local function burnable(item)
        if instanceof(item, "Food") or instanceof(item, "Literature") then return true end
        local ok, full = pcall(function() return item:getFullType() end)
        return ok and M.BURN_TYPES[full] == true
    end

    -- Bags inside bags the flame reaches: a rolled bag holds its own fill, rarely another bag.
    M.BURN_BAG_DEPTH = 3

    --- `bag` is the loose bag holding `container`, nil for the haul's own container.
    local function doomIn(container, chance, depth, doomed, bag)
        local items = container:getItems()
        for k = 0, items:size() - 1 do
            local item = items:get(k)
            if burnable(item) then
                if ZombRand(1000) < chance * 1000 then doomed[#doomed + 1] = { c = container, item = item, bag = bag } end
            elseif depth < M.BURN_BAG_DEPTH and instanceof(item, "InventoryContainer") then
                local inner = item:getInventory()
                if inner ~= nil then doomIn(inner, chance, depth + 1, doomed, bag or item) end
            end
        end
    end

    --- A TORCH SCORCHES THE HAUL, inside its bags as well as loose: each burnable item burns at
    --- `chance`, before the clients are sent the container. What burns loose goes in `gone`, what
    --- burns in a bag in `goneIn` as { c = the bag's container, item, bag }, its loose bag in `bags`.
    --- Returns how many burnt, and how many of those lay loose.
    local function burnHaul(container, chance, gone, goneIn, bags)
        local doomed = {}
        doomIn(container, chance, 0, doomed)
        local loose = 0
        for k = 1, #doomed do
            local d = doomed[k]
            d.c:Remove(d.item)
            if d.bag == nil then
                gone[#gone + 1] = d.item
                loose = loose + 1
            else
                goneIn[#goneIn + 1] = d
                M.addBag(bags, d.bag)
            end
        end
        return #doomed, loose
    end

    --- OPEN A GATE. The one place a payout is rolled.
    function M.openGate(player, gate, routeId, route)
        local md = gate.md
        if md.state ~= "sealed" then return nil end
        -- Opened before the payout: the fill it announces strips a gate still sealed (Gating.onFill).
        local was = { by = md.by, progress = md.progress }
        md.state = "opened"
        md.by = routeId
        md.progress = {}
        local paid, result = M.whileOpening(gate.id, function()
            local r = M.payout(gate.container, md, damageLevel(route)) or { added = 0, broken = 0 }
            r.gone = r.gone or {}
            r.goneIn = r.goneIn or {}
            r.bags = r.bags or {}
            r.burnt = 0
            local burn = route ~= nil and M.finite(route.burn) or 0
            if burn > 0 then
                local loose = 0
                r.burnt, loose = burnHaul(gate.container, burn, r.gone, r.goneIn, r.bags)
                r.added = math.max(0, r.added - loose)
            end
            return r
        end)
        -- NEVER OPENED AND UNPAID: a payout that throws puts the box back as it was, sealed, with
        -- its progress, and whatever it had put in stripped as a sealed gate's refill is.
        if not paid then
            md.state, md.by, md.progress = "sealed", was.by, was.progress
            M.onFill(nil, gate.container:getType(), gate.container)
            error(result, 0)
        end
        M.showOpened(gate.obj)
        M.syncMirror(gate.obj, md)
        if M.isMultiplayer() and sendItemsInContainer ~= nil then
            -- A fill handler may already have sent items (Guns of 93 sends each gun it makes), and
            -- a client drops a second send of an item it holds: what was taken since is taken
            -- there too, and what was worn is resent (removing an id a client lacks is a no-op).
            -- An item inside a bag cannot be named on the wire (ContainerID.set gives a bag in a
            -- box no index), so a bag whose contents changed is taken off and sent again whole.
            for _, item in ipairs(result.gone) do sendRemoveItemFromContainer(gate.container, item) end
            for _, bag in ipairs(result.bags) do sendRemoveItemFromContainer(gate.container, bag) end
            sendItemsInContainer(gate.obj, gate.container)
            for _, item in ipairs(result.worn or {}) do
                if item:getContainer() == gate.container then sendItemStats(item) end
            end
            -- Every other survivor's loot window still draws the lock until it next refreshes.
            sendServerCommand(M.NET_MODULE, M.NET_OPENED, { gateId = gate.id })
        end
        if route ~= nil then
            noise(player, gate, route.noise)
            if route.wear then wear(player, route.tool) end
            grantXp(player, route.xp)
            grantSkill(player, route)
        end
        salvage(player, routeId, route)
        M.debug(PART, nameOf(player) .. " opened " .. gate.id .. " by " .. tostring(routeId) .. ": "
            .. tostring(result.added) .. " item(s), " .. tostring(result.broken) .. " broken")
        return result
    end

    -- EVERY REFUSAL LEAVES A LINE, DebugLog or not: a player's "it always fails" names only a
    -- red message, and the console must say which rule refused and on what numbers. One line a
    -- survivor a second at most; the rate limit already caps what a spammer can send.
    M.TRACE_MS = 1000

    local function trace(player, gate, reason, detail)
        local who, t = nameOf(player), now()
        if M.within(t, tracedAt[who], M.TRACE_MS) then return end
        tracedAt[who] = t
        M.log(PART, "refused " .. who .. " at " .. tostring(gate and gate.id or "?") .. ": " .. tostring(reason)
            .. (detail ~= nil and (" (" .. detail .. ")") or "") .. (M.isMultiplayer() and "" or " [single player]"))
    end

    local function refuse(player, gate, reason, detail)
        trace(player, gate, reason, detail)
        M.reply(player, M.NET_RESULT, { gateId = gate and gate.id or nil, outcome = "refused", reason = reason })
    end

    -- FAIL CLOSED. Gates.route with no key id is the client's question, "any key the mod
    -- minted"; the authority always passes the record's own id, and a record with none passes an
    -- id no key carries, so it opens to no key at all.
    M.NO_KEY_ID = 0

    -- The gate's own square answers for a keypad's grid power.
    -- A keyed box adopted before adoption gave it its key id takes it now (Keys.assignKeyId).
    local function routeFor(player, md, routeId, square)
        local keyId = md.keyId or (M.assignKeyId ~= nil and M.assignKeyId(M.gateId(md.x, md.y, md.z, md.i)) or nil)
        return M.route(player, md, routeId, keyId or M.NO_KEY_ID, square)
    end

    -- ---- the alarm ---------------------------------------------------------------------------------

    --- Tell every client near x,y,z, so each plays the vanilla HouseAlarm there for its length.
    local function tellAlarm(x, y, z)
        local args = { x = x, y = y, z = z }
        if not M.isMultiplayer() then
            if M.onReply ~= nil then M.onReply(M.NET_ALARM, args) end
            return
        end
        local r2 = M.ALARM_RADIUS * M.ALARM_RADIUS
        M.forEachWorldPlayer(function(p)
            local dx, dy = p:getX() - (x + 0.5), p:getY() - (y + 0.5)
            if dx * dx + dy * dy <= r2 then sendServerCommand(p, M.NET_MODULE, M.NET_ALARM, args) end
        end)
    end

    local function alarmSound(a)
        if addSound ~= nil then addSound(nil, a.x, a.y, a.z, M.ALARM_RADIUS, M.ALARM_RADIUS) end
    end

    --- A SAFE'S ALARM at x,y,z: a world sound now and every ALARM_EVERY_MS until ALARM_MS, with no
    --- source, since whoever tripped it may be long gone, and the clients near it told once.
    --- Not doAlarm, which needs the building's alarm flag and grid power. Not M.soundAlarm, the
    --- client's ring: in single player both live on one table, and the ring is what tellAlarm calls.
    function M.raiseAlarm(x, y, z)
        local t = now()
        local a = { x = x, y = y, z = z, at = t + M.ALARM_EVERY_MS, ends = t + M.ALARM_MS }
        alarmSound(a)
        alarms[#alarms + 1] = a
        tellAlarm(x, y, z)
    end

    local function tickAlarms()
        local t = now()
        for k = #alarms, 1, -1 do
            local a = alarms[k]
            if a.at >= a.ends then
                table.remove(alarms, k)
            elseif t >= a.at then
                a.at = a.at + M.ALARM_EVERY_MS
                alarmSound(a)
            end
        end
    end

    -- ---- the safes -------------------------------------------------------------------------------

    --- Lock a safe out for `hours` game hours from now, never under LOCKOUT_FLOOR_HOURS, so even
    --- SafeLockoutHours 0 cannot be brute-forced back to back; its wrong tries start over. Returns
    --- the world-age hour it ends.
    local function lockOut(rec, hours)
        rec.tries = 0
        rec.lockedUntil = (M.worldHours() or 0) + math.max(M.LOCKOUT_FLOOR_HOURS, M.finite(hours) or 0)
        return rec.lockedUntil
    end

    local function isCode(code)
        return type(code) == "string" and string.find(code, "^%d%d%d%d$") ~= nil
    end

    --- The items a try used up, whatever its outcome: a bypass's scrap, a battery.
    local function spendConsumed(route)
        if type(route.consumes) ~= "table" then return end
        for k = 1, #route.consumes do
            local item = route.consumes[k]
            local container = item:getContainer()
            if container ~= nil then
                container:Remove(item)
                if M.isMultiplayer() then sendRemoveItemFromContainer(container, item) end
            end
        end
    end

    --- A torch session burns its fuel, `uses` uses of the tool.
    local function spendFuel(tool, uses)
        uses = math.floor(M.finite(uses) or 0)
        if tool == nil or uses <= 0 then return end
        for _ = 1, uses do
            local ok, left = pcall(function() return tool:getCurrentUses() end)
            if not ok or type(left) ~= "number" or left <= 0 then return end
            tool:UseAndSync()
        end
    end

    --- The position the manipulation finds next: a stable draw among the hidden ones, nil when
    --- none is. The claim and the submit both ask it, so the digit listened for is the one found.
    local function nextHidden(gate)
        local rec = gate.md
        if type(rec.code) ~= "string" then return nil end
        local revealed = type(rec.revealed) == "table" and rec.revealed or {}
        local hidden = {}
        for pos = 1, M.CODE_DIGITS do
            if revealed[pos] == nil then hidden[#hidden + 1] = pos end
        end
        if #hidden == 0 then return nil end
        return hidden[1 + M.hash("reveal|" .. gate.id .. "|" .. tostring(M.store().salt) .. "|" .. #hidden) % #hidden]
    end

    --- One more seeded digit the manipulation finds.
    local function revealDigit(gate)
        local rec = gate.md
        local pos = nextHidden(gate)
        if pos == nil then return false end
        if type(rec.revealed) ~= "table" then rec.revealed = {} end
        rec.revealed[pos] = string.sub(rec.code, pos, pos)
        return true
    end

    local function revealedCount(rec)
        local n = 0
        if type(rec.revealed) == "table" then
            for pos = 1, M.CODE_DIGITS do
                if rec.revealed[pos] ~= nil then n = n + 1 end
            end
        end
        return n
    end

    --- THE DIGIT A MANIPULATION LISTENS FOR, on its claim's answer and nowhere else: the one its
    --- success reveals, so the contact the player stops on is the number shown after. With the dial
    --- about to open, a success reveals nothing, so the contact is on a digit already found: a
    --- claim never tells more than a success would. Nil for a safe with no code.
    local function listenDigit(gate)
        local rec = gate.md
        if type(rec.code) ~= "string" then return nil end
        if revealedCount(rec) < M.MANIPULATE_OPENS_AT then
            local pos = nextHidden(gate)
            if pos ~= nil then return string.sub(rec.code, pos, pos) end
        end
        for pos = 1, M.CODE_DIGITS do
            if type(rec.revealed) == "table" and rec.revealed[pos] ~= nil then return rec.revealed[pos] end
        end
        return nil
    end

    --- Every player within SOUND_RELAY_RANGE of the box at x, y is sent `out`, but `who`, the
    --- worker, who plays its own.
    local function toNear(who, x, y, command, out)
        local r2 = M.SOUND_RELAY_RANGE * M.SOUND_RELAY_RANGE
        M.forEachWorldPlayer(function(p)
            if nameOf(p) == who then return end
            local dx, dy = p:getX() - (x + 0.5), p:getY() - (y + 0.5)
            if dx * dx + dy * dy <= r2 then sendServerCommand(p, M.NET_MODULE, command, out) end
        end)
    end

    --- THE ANSWER IS HEARD NEARBY. The worker plays it on its own reply (Actions.lua); a client's
    --- character sounds reach no one else, so the players near the box are told what it sounded
    --- like (Sounds.lua), by name, never by anything about the box itself.
    local function relaySound(player, gate, args)
        if not M.isMultiplayer() then return end
        local names = M.outcomeSounds(args, gate.md.kind)
        if #names == 0 then return end
        toNear(nameOf(player), gate.x, gate.y, M.NET_SOUND,
            { x = gate.x, y = gate.y, z = gate.z, sounds = table.concat(names, ";") })
    end

    --- A world route's running sound, relayed (workSound below), stops near the box: a rest, or
    --- the claim it ran on ending, however it ends.
    local function hushLoop(id, held)
        if held.loop == nil then return end
        held.loop = nil
        if M.isMultiplayer() then toNear(held.user, held.x, held.y, M.NET_LOOP, { key = id, stop = true }) end
    end

    local function invisible(player)
        local ok, v = pcall(function() return player:isInvisible() end)
        return ok and v == true
    end

    --- The worker's NET_RESULT, and its sound to the players near the box.
    local function sendResult(player, gate, args)
        M.reply(player, M.NET_RESULT, args)
        relaySound(player, gate, args)
    end

    --- A safe's answer, after its tag is re-mirrored, so the client reads it between replies.
    local function answer(player, safe, args)
        M.syncMirror(safe.obj, safe.md)
        args.gateId = safe.id
        sendResult(player, safe, args)
    end

    --- WHAT A SESSION'S FAILED ROUNDS COST, once a session however many (`fails`, playFails'):
    --- an overset pin uses up a paperclip or a handmade pick and wears a store lockpick (route
    --- spends); a sparked wire sounds the alarm (route alarm, with SafeAlarm), and on a session
    --- that did not open (`opened` false: a put-down) locks the keypad out for the full time.
    --- route is the re-derived one, or nil when it no longer derives (the tool gone): the alarm
    --- still sounds, nothing is spent. Returns { spent, alarm } for the answer.
    local function chargeFails(player, gate, routeId, route, fails, opened)
        local out = {}
        if fails <= 0 then return out end
        local def = M.ROUTES[routeId]
        if route ~= nil and route.ok and (route.spends == "use" or route.spends == "wear") then
            M.spendPick(route.tool, route.spends)
            out.spent = route.spends
        end
        if (route ~= nil and route.alarm == true) or (def ~= nil and def.alarm == true) then
            if not opened then lockOut(gate.md, M.cfg("SafeLockoutHours")) end
            out.alarm = M.cfg("SafeAlarm") == true
            if out.alarm then M.raiseAlarm(gate.x, gate.y, gate.z) end
            M.syncMirror(gate.obj, gate.md)
        end
        M.debug(PART, nameOf(player) .. " paid for " .. fails .. " failed round(s) on " .. gate.id .. " by "
            .. tostring(routeId) .. (out.spent ~= nil and (" (" .. out.spent .. ")") or "") .. (out.alarm and " (alarm)" or ""))
        return out
    end

    --- `fails` are the session's failed rounds, charged (chargeFails) only once the box has
    --- opened, as `spend` (the work's consumables, fuel and wear) is: a payout that throws leaves
    --- it sealed, costs nothing and is answered with a refusal, never with silence.
    local function openAndReply(player, gate, routeId, route, fails, spend)
        local ok, opened = pcall(M.openGate, player, gate, routeId, route)
        if not ok then
            M.defect(PART, "opening " .. tostring(gate.id) .. " by " .. tostring(routeId) .. " failed: " .. tostring(opened))
            return refuse(player, gate, "IGUI_LugliDMS_Refused")
        end
        if opened == nil then return refuse(player, gate, "IGUI_LugliDMS_AlreadyOpen") end
        if spend ~= nil then spend() end
        local cost = fails ~= nil and chargeFails(player, gate, routeId, route, fails, true) or {}
        sendResult(player, gate, { gateId = gate.id, outcome = "opened", route = routeId,
            added = opened.added, broken = opened.broken, burnt = opened.burnt, spent = cost.spent, alarm = cost.alarm })
    end

    --- A TYPED CODE: right opens, wrong costs a try, the last try locks it out.
    local function answerCode(player, gate, code, route)
        local rec = gate.md
        if type(rec.code) == "string" and code == rec.code then return openAndReply(player, gate, "code", route) end
        rec.tries = (M.finite(rec.tries) or 0) + 1
        if M.safeTriesLeft(rec) > 0 then
            return answer(player, gate, { route = "code", outcome = "wrong", triesLeft = M.safeTriesLeft(rec) })
        end
        local keypad = M.KINDS[rec.kind].keypad == true
        local hours = M.cfg("SafeLockoutHours")
        if not keypad then hours = hours / 2 end
        local alarm = keypad and M.cfg("SafeAlarm") == true
        local untilHour = lockOut(rec, hours)
        if alarm then M.raiseAlarm(gate.x, gate.y, gate.z) end
        M.debug(PART, nameOf(player) .. " locked out of " .. gate.id .. (alarm and " (alarm)" or ""))
        return answer(player, gate, { route = "code", outcome = "lockout", lockedUntil = untilHour, alarm = alarm,
            triesLeft = M.safeTriesLeft(rec) })
    end

    --- THE MANIPULATION: a cleared session finds a digit, or opens once enough are found; one
    --- with no digit left to find slips.
    local function manipulate(player, gate, route)
        if revealedCount(gate.md) >= M.MANIPULATE_OPENS_AT then return openAndReply(player, gate, "manipulate", route) end
        if not revealDigit(gate) then
            return answer(player, gate, { route = "manipulate", outcome = "slipped", reason = M.REASON_DIAL_SLIPS })
        end
        grantXp(player, route.xp)
        return answer(player, gate, { route = "manipulate", outcome = "revealed",
            revealed = M.maskedCode(gate.md.revealed), opened = false })
    end

    --- A BATTERY powers the keypad for good.
    local function powerUp(player, gate)
        gate.md.powered = true
        return answer(player, gate, { route = "battery", outcome = "powered" })
    end

    local function floorExempt(player)
        if not M.isMultiplayer() then return true end
        local ok, instant = pcall(function() return player:isTimedActionInstant() == true end)
        return ok and instant
    end

    -- A claim's expiry only keeps OTHER survivors off the gate. Single player has none, and a
    -- paused game must not expire the work it paused, so there a claim never expires.
    local function expired(held, t)
        return held.expires ~= nil and t >= held.expires
    end

    local function claim(player, args)
        local gate, why = resolve(player, args)
        if gate == nil then return refuse(player, nil, why) end
        -- The length is fixed here on the sandbox as it is now, as the client's action read it.
        M.refreshConfig()
        local route = routeFor(player, gate.md, args.route, gate.square)
        if not route.ok then return refuse(player, gate, route.reason) end
        local digit = nil
        if args.route == "manipulate" then
            digit = listenDigit(gate)
            if digit == nil then return refuse(player, gate, M.REASON_DIAL_SLIPS) end
        end
        local held = claims[gate.id]
        local who = nameOf(player)
        if held ~= nil and held.user ~= who and not expired(held, now()) then
            trace(player, gate, "IGUI_LugliDMS_Busy", "held by " .. tostring(held.user))
            return M.reply(player, M.NET_BUSY, { gateId = gate.id, reason = "IGUI_LugliDMS_Busy" })
        end
        local left = type(gate.md.workLeft) == "table" and gate.md.workLeft[args.route] or nil
        local resume = M.workResume(args.route, left or {
            progress = gate.md.progress and gate.md.progress[args.route] }, left and left.at or nil, now())
        -- The play this survivor gets: slower for an unhappy, drunk or hurt one (Gates.PLAY_SLOWEST).
        local length = M.playClaimLength(route.seconds, args.slow)
        if held ~= nil then hushLoop(gate.id, held) end
        -- `at` is on the work's clock (Gates.workNowMs): a paused single-player game is no work.
        claims[gate.id] = { user = who, route = args.route, at = M.workNowMs(), seconds = route.seconds,
            saved = route.saved, resumes = route.resumes ~= false, from = resume,
            -- Played work stands while its player waits (Rounds.lua), so the claim lives well past
            -- the route's own time; the client puts the work down before it lapses.
            expires = M.isMultiplayer() and (now() + M.playClaimSeconds(length) * 1000) or nil,
            player = player, x = gate.x, y = gate.y, z = gate.z, i = intArg(args.i), noise = route.noise,
            nextNoise = now() + M.WORK_NOISE_MS, ease = route.play ~= nil and route.play.ease or nil,
            kind = gate.md.kind }
        noise(player, gate, route.noise * 0.5)
        -- THE LENGTH IS THE AUTHORITY'S. The submit floor is a share of this, so the client's
        -- action takes it over (Actions.lua): two sides deriving it apart, from a perk, a trait or
        -- a sandbox read at a different moment, failed every try the moment they disagreed.
        -- THE RESUME IS THE AUTHORITY'S TOO: worked out on its clock alone, it is what the session is
        -- judged from, and a client setting the tag's stamp against its own clock was off by the skew.
        M.reply(player, M.NET_CLAIMED, { gateId = gate.id, seconds = route.seconds, claim = length, digit = digit,
            from = resume })
    end

    --- The claim's holder as the authority sees them now: nil when dead or no longer connected.
    local function holderOf(held)
        local found = nil
        if M.isMultiplayer() then
            M.forEachWorldPlayer(function(p)
                if found == nil and nameOf(p) == held.user then found = p end
            end)
        else
            found = held.player
        end
        if found == nil then return nil end
        local ok, dead = pcall(function() return found:isDead() end)
        if ok and dead == true then return nil end
        return found
    end

    --- EVERY LIVE CLAIM, once a second. Long work is heard for as long as it lasts, not only at
    --- its claim and its outcome. A claim on a gate that is gone or no longer sealed (a sledge,
    --- a carry), or whose holder died, left the server, or stood out of reach for CLAIM_AWAY_MS,
    --- is dropped, so the gate is free at once instead of at its expiry; it earns nothing, since
    --- only the holder's own release says which of that time was rest.
    local function tickClaim(id, held, t)
        local obj, _, md = M.gateAt(held.x, held.y, held.z, held.i)
        local holder = nil
        if obj ~= nil and md ~= nil and md.state == "sealed" then holder = holderOf(held) end
        if holder ~= nil and not inReach(holder, held.x, held.y, held.z) then
            held.awayAt = held.awayAt or t
            if t - held.awayAt >= M.CLAIM_AWAY_MS then holder = nil end
        elseif holder ~= nil then
            held.awayAt = nil
        end
        if holder == nil then
            claims[id] = nil
            hushLoop(id, held)
            M.debug(PART, "dropped " .. held.user .. "'s claim on " .. id)
            return
        end
        if (M.finite(held.noise) or 0) > 0 and t >= held.nextNoise then
            held.nextNoise = t + M.WORK_NOISE_MS
            noise(holder, held, held.noise)
        end
        -- The running sound again, for the players near the box now: one who walked into range
        -- hears it, and a client lets go of one it stops hearing of (Actions.lua).
        if held.loop ~= nil and t >= held.loopNext then
            if invisible(holder) then return hushLoop(id, held) end
            held.loopNext = t + M.SOUND_LOOP_EVERY_MS
            toNear(held.user, held.x, held.y, M.NET_LOOP, { key = id, x = held.x, y = held.y, z = held.z, sound = held.loop,
                pitch = held.loopPitch })
        end
    end

    local function tickClaims()
        local t = now()
        for id, held in pairs(claims) do
            local ok, err = pcall(tickClaim, id, held, t)
            if not ok then
                claims[id] = nil
                pcall(hushLoop, id, held)
                M.defect(PART, "claim " .. tostring(id) .. ": " .. tostring(err))
            end
        end
    end

    --- The work a claim did up to now, banked as progress on its route: the share of the session
    --- the client says its play did (`done`, Rounds.lua), never more than its wall time less the
    --- rests it says it took could have done at the fastest a game runs (Gates.PLAY_FASTEST). The
    --- release's, and a submit the floor refuses: an honest try that comes in early keeps what it
    --- worked, exactly as walking away would, so no disagreement about its length can strand a box.
    local function bank(player, gate, held, args)
        -- A claim walked away from earns nothing: the work stopped when it expired.
        if expired(held, now()) then return end
        if gate.md.state ~= "sealed" or held.seconds <= 0 then return end
        -- A try that starts over (a code, a manipulation, a bypass) keeps nothing.
        if not held.resumes then return end
        local before = gate.md.progress[held.route] or 0
        -- A rest the client says it took (Gates.WORK_CHOICES) is no work: it can only lower this.
        local session = M.workSession(held.route, args.rests, (M.workNowMs() - held.at) / 1000, 0, held.from,
            args.drilled)
        local done = math.min(M.clamp(M.finite(args.done) or 0, 0, 1), session.work / (M.roundShortest(held.route, held.saved, held.seconds, held.ease) * M.PLAY_FASTEST))
        -- No work, nothing to record: the box and the tool are as they were.
        if done <= 0 then return end
        -- NO PROGRESS WITHOUT ITS COST: a drill or a torch put away before the session was banked
        -- can be neither worn nor burnt for it, so that session banks nothing.
        local route = routeFor(player, gate.md, held.route, gate.square)
        local def = M.ROUTES[held.route]
        if not route.ok and def ~= nil and (def.wearsSession == true or (M.finite(def.fuel) or 0) > 0) then
            trace(player, gate, route.reason, tostring(held.route) .. ": the session's cost cannot be paid, nothing banked")
            return
        end
        local after = math.min(M.PROGRESS_CAP, before + (1 - before) * M.clamp(done, 0, 1))
        gate.md.progress[held.route] = after
        local c = M.WORK_CHOICES[held.route]
        if c ~= nil then
            if type(gate.md.workLeft) ~= "table" then gate.md.workLeft = {} end
            gate.md.workLeft[held.route] = { heat = session.heat, credit = session.credit, progress = after, at = now() }
        end
        M.syncMirror(gate.obj, gate.md)
        -- The session cost the tool: the drill wears once, the torch burns the fuel of the work done.
        if route.ok then
            -- The drill's session wear is the one wear a release's score can skip.
            if route.wearsSession and not wearSkipped(M.playEffect(held.route, M.playQ(args.play)).wearSkip) then
                wear(player, route.tool)
            end
            local fuel = M.fuelFor(M.ROUTES[held.route] and M.ROUTES[held.route].fuel, after - before)
            if fuel > 0 then spendFuel(route.tool, fuel) end
        end
    end

    --- A session that ends without an open: its failed rounds are paid (so putting the work down
    --- after a spark or an overset pin dodges nothing), then its work is banked.
    local function endUnopened(player, gate, held, args)
        local fails = M.playFails(args.fails)
        if fails > 0 and gate.md.state == "sealed" then
            chargeFails(player, gate, held.route, routeFor(player, gate.md, held.route, gate.square), fails, false)
        end
        bank(player, gate, held, args)
    end

    --- PUTTING THE WORK DOWN, from wherever the holder is now: it records the work up to here.
    local function release(player, args)
        local gate = locate(args)
        if gate == nil then return end
        local held = claims[gate.id]
        if held == nil or held.user ~= nameOf(player) then return end
        claims[gate.id] = nil
        hushLoop(gate.id, held)
        endUnopened(player, gate, held, args)
    end

    local function submit(player, args)
        local gate, why = locate(args)
        if gate == nil then return refuse(player, nil, why) end
        local held = claims[gate.id]
        local who = nameOf(player)
        if held == nil or held.user ~= who or held.route ~= args.route then
            if not inReach(player, gate.x, gate.y, gate.z) then return refuse(player, gate, "IGUI_LugliDMS_TooFar") end
            return refuse(player, gate, "IGUI_LugliDMS_NotClaimed", held == nil and (tostring(args.route) .. ": no claim held")
                or (tostring(args.route) .. ": the claim is " .. tostring(held.user) .. "'s " .. tostring(held.route)))
        end
        -- The holder's submit ends the claim whatever the answer: the client's try is over either way.
        claims[gate.id] = nil
        hushLoop(gate.id, held)
        -- A refusal of the holder's banks the work it did, exactly as a release would.
        if not inReach(player, gate.x, gate.y, gate.z) then
            endUnopened(player, gate, held, args)
            return refuse(player, gate, "IGUI_LugliDMS_TooFar")
        end
        if args.route == "code" and not isCode(args.code) then return refuse(player, gate, M.REASON_NO_ROUTE) end
        local exempt = floorExempt(player)
        local elapsed = (M.workNowMs() - held.at) / 1000
        local floor = M.submitFloor(held.seconds, held.route, held.saved, held.ease)
        if not exempt and elapsed < floor then
            endUnopened(player, gate, held, args)
            return refuse(player, gate, "IGUI_LugliDMS_TooSoon", string.format("%s after %.2f s of %.2f s, floor %.2f s",
                tostring(args.route), elapsed, held.seconds, floor))
        end
        -- THE RESTS (Gates.WORK_CHOICES), clamped there: honoured only when they were paid on this
        -- clock over the same floor, and then only a wear less or a lower burn.
        local session = M.workSession(args.route, args.rests, elapsed,
            exempt and 0 or floor, held.from, args.drilled)
        local route = routeFor(player, gate.md, args.route, gate.square)
        if not route.ok then
            endUnopened(player, gate, held, args)
            return refuse(player, gate, route.reason)
        end
        if type(gate.md.workLeft) == "table" then gate.md.workLeft[args.route] = nil end
        -- THE SCORE (Rounds.lua), clamped by Gates.playQ: a capped effect on this re-derived route, on
        -- the closing noise, never on the floor, the consumes, the fuel, the claim or the open.
        local played = M.playEffect(args.route, M.playQ(args.play))
        route.played = played
        route.noise = (M.finite(route.noise) or 0) * played.noise
        route.burn = (M.finite(route.burn) or 0) * session.burnFactor * played.burn
        if route.wear and wearSkipped(played.wearSkip) then route.wear = false end
        local function spendWork()
            if session.hot then
                for _ = 1, M.WORK_CHOICES[args.route].extraWear do wear(player, route.tool) end
            end
            spendConsumed(route)
            if (M.finite(route.fuel) or 0) > 0 then spendFuel(route.tool, route.fuel) end
        end
        if route.code or args.route == "manipulate" or args.route == "battery" then spendWork() end
        if route.code then return answerCode(player, gate, args.code, route) end
        if args.route == "manipulate" then return manipulate(player, gate, route) end
        if args.route == "battery" then return powerUp(player, gate) end
        openAndReply(player, gate, args.route, route, M.playFails(args.fails), spendWork)
    end

    local HANDLERS = { [M.NET_CLAIM] = claim, [M.NET_RELEASE] = release, [M.NET_SUBMIT] = submit }

    --- One of `who`'s relayed work sounds at `t`, when the bucket holds one.
    local function spendSound(who, t)
        local b = soundTokens[who]
        if b == nil then
            b = { tokens = M.SOUND_BURST, at = t }
            soundTokens[who] = b
        end
        b.tokens = math.min(M.SOUND_BURST, b.tokens + math.max(0, t - b.at) / 1000 * M.SOUND_PER_SECOND)
        b.at = t
        if b.tokens < 1 then return false end
        b.tokens = b.tokens - 1
        return true
    end

    --- THE LOUD WORK IS HEARD NEARBY (Sounds.ROUTE_CHANNEL). The holder of the claim on a gate,
    --- working a world route, says which slot of its work it just played; the players near the box
    --- are told the names Sounds.lua gives that slot on that box, never the worker, never anything
    --- else. The route is the claim's, not the request's. The running sound (LOOP_SLOT) is a loop
    --- kept alive from tickClaim until the work rests (LOOP_REST) or the claim ends; a pitched one
    --- (Sounds.LOOP_PITCHED) carries the pitch last sent with it, a new pitch on the running loop
    --- passed on at once but at most every LOOP_PITCH_MS, and never spending the sound budget. Its
    --- own limiter, apart from the routes' (RATE_MS): a work sound never makes a claim come back busy.
    local function workSound(player, args)
        if not M.isMultiplayer() or type(args) ~= "table" or type(args.slot) ~= "string" then return end
        local x, y, z, i = intArg(args.x), intArg(args.y), intArg(args.z), intArg(args.i)
        if x == nil or y == nil or z == nil or i == nil then return end
        local id = M.gateId(x, y, z, i)
        local held = claims[id]
        local who = nameOf(player)
        local t = now()
        if held == nil or held.user ~= who or held.route ~= args.route or expired(held, t) then return end
        if M.soundChannel(held.route) ~= "world" then return end
        if args.slot == M.LOOP_REST then return hushLoop(id, held) end
        if invisible(player) then return end
        local names = M.workSounds(held.route, held.kind, args.slot)
        if #names == 0 then return end
        local pitch = nil
        if args.slot == M.LOOP_SLOT and M.LOOP_PITCHED[held.route] and type(args.pitch) == "number" then
            pitch = M.loopPitch(args.pitch)
        end
        if args.slot == M.LOOP_SLOT and held.loop == names[1] and pitch ~= nil then
            if pitch == held.loopPitch or M.within(t, held.pitchAt, M.LOOP_PITCH_MS) then return end
            held.loopPitch, held.pitchAt = pitch, t
            return toNear(who, held.x, held.y, M.NET_LOOP, { key = id, x = held.x, y = held.y, z = held.z, sound = names[1],
                pitch = pitch })
        end
        if not spendSound(who, t) then return end
        if args.slot == M.LOOP_SLOT then
            held.loop, held.loopNext, held.loopPitch = names[1], t + M.SOUND_LOOP_EVERY_MS, pitch
            if pitch ~= nil then held.pitchAt = t end
            return toNear(who, held.x, held.y, M.NET_LOOP, { key = id, x = held.x, y = held.y, z = held.z, sound = names[1],
                pitch = pitch })
        end
        toNear(who, held.x, held.y, M.NET_SOUND, { x = held.x, y = held.y, z = held.z, sounds = table.concat(names, ";") })
    end

    --- The box this mod placed at x,y,z, when its square is loaded here: a store record names it.
    local function placedBoxAt(x, y, z)
        local square = getCell():getGridSquare(x, y, z)
        if square == nil then return nil end
        local objects = square:getObjects()
        for k = 0, objects:size() - 1 do
            local obj = objects:get(k)
            for i = 0, obj:getContainerCount() - 1 do
                if M.gateOf(obj, i) ~= nil then return obj end
            end
        end
        return nil
    end

    --- A CLIENT MISSED A BOX (docs/31 section 2a): send it again to every client near it, which
    --- drops it where it already has one (Actions.lua). Only the position is read off the wire;
    --- anything wrong is refused silently, since the asker is a background check, not a survivor.
    local function resend(player, args)
        if not M.isMultiplayer() or type(args) ~= "table" then return end
        local who = nameOf(player)
        local t = now()
        if M.within(t, resentAt[who], M.RESEND_RATE_MS) then return end
        resentAt[who] = t
        local x, y, z = intArg(args.x), intArg(args.y), intArg(args.z)
        if x == nil or y == nil or z == nil then return end
        if math.abs(player:getX() - (x + 0.5)) > M.RESEND_RANGE or math.abs(player:getY() - (y + 0.5)) > M.RESEND_RANGE then
            return
        end
        if getCell():getGridSquare(x, y, z) == nil then return end
        local obj = placedBoxAt(x, y, z)
        -- Taken away since it was announced (an admin's removal, a sledge, a pickup): said to the
        -- asker, whose client stops waiting for it.
        if obj == nil then
            M.reply(player, M.NET_PLACED, { x = x, y = y, z = z, gone = true })
            return
        end
        obj:transmitCompleteItemToClients()
        M.debug(PART, "resent the box at " .. x .. "," .. y .. "," .. z .. " for " .. who)
    end

    --- NOTES WITHOUT THEIR WORDS (Keys.lua): back to the survivor alone, the words of each note
    --- in their reach (notes), the ids of those the authority will not word (none), and every id
    --- it read (read), so the client tells a note out of reach from an ask that was dropped.
    local function words(player, args)
        if type(args) ~= "table" or type(args.ids) ~= "table" then return end
        local who = nameOf(player)
        local t = now()
        if M.within(t, wordsAt[who], M.WORDS_RATE_MS) then return end
        wordsAt[who] = t
        local notes, none, read = {}, {}, {}
        for i = 1, math.min(#args.ids, M.WORDS_ASK_MAX) do
            local id = intArg(args.ids[i])
            if id ~= nil then
                read[#read + 1] = id
                local w = M.noteWordsFor(player, id)
                if w then
                    notes[#notes + 1] = { id = id, words = w }
                elseif w == false then
                    none[#none + 1] = id
                end
            end
        end
        if #read > 0 then M.reply(player, M.NET_WORDS, { notes = notes, none = none, read = read }) end
    end

    -- ---- the admin commands (docs/31 section 7g) ---------------------------------------------------

    -- THE ROOM AN ADMIN'S BOX IS SEALED IN: no rich room, so its tier starts where its kind's does,
    -- and a box left unloaded rolls its kind's own theme.
    M.ADMIN_ROOMS = { crate = "bedroom", lockbox = "bedroom", footlocker = "bedroom", dialsafe = "office",
        keypadsafe = "office" }
    -- At most this many kinds of item in a box's loot: one entry a full type, with its count.
    M.ADMIN_LOOT_MAX = 100

    --- The wall a box set down at x,y backs onto, so its front (Spots.frontOfSprite) faces the admin.
    local function facing(player, x, y)
        local dx, dy = player:getX() - (x + 0.5), player:getY() - (y + 0.5)
        if dx ~= 0 and math.abs(dx) >= math.abs(dy) then return dx > 0 and "W" or "E" end
        return dy < 0 and "S" or "N"
    end

    --- What a bag holds, as { fullType, count } in the order first met; nil and why for no bag, an
    --- empty one, or one with more than ADMIN_LOOT_MAX kinds. Its own contents only: a bag inside
    --- it is one item.
    local function lootOf(bag)
        if bag == nil or not instanceof(bag, "InventoryContainer") then return nil, "IGUI_LugliDMS_AdminNoBag" end
        local items = bag:getInventory():getItems()
        local out, byType = {}, {}
        for k = 0, items:size() - 1 do
            local fullType = items:get(k):getFullType()
            local e = byType[fullType]
            if e == nil then
                if #out >= M.ADMIN_LOOT_MAX then return nil, "IGUI_LugliDMS_AdminTooMany" end
                e = { fullType = fullType, count = 0 }
                out[#out + 1] = e
                byType[fullType] = e
            end
            e.count = e.count + 1
        end
        if #out == 0 then return nil, "IGUI_LugliDMS_AdminBagEmpty" end
        return out
    end

    --- The sealed gate an admin command names, wherever the admin stands. nil plus a reason.
    local function adminGate(args)
        local gate, why = locate(args)
        if gate == nil then return nil, why end
        if gate.md.state ~= "sealed" then return nil, "IGUI_LugliDMS_NotSealed" end
        return gate
    end

    -- Each answers the fields of its reply, named one by one (never a record), and what the log
    -- says beside it. A refusal is a `reason`.
    local ADMIN = {}

    function ADMIN.place(player, args)
        local room = type(args.kind) == "string" and M.ADMIN_ROOMS[args.kind] or nil
        local x, y, z = intArg(args.x), intArg(args.y), intArg(args.z)
        local sq = room ~= nil and x ~= nil and y ~= nil and z ~= nil and getCell():getGridSquare(x, y, z) or nil
        if sq == nil or type(M.placeStash) ~= "function" then
            return { reason = "IGUI_LugliDMS_AdminNoPlace" }, "no kind or no loaded square"
        end
        local obj, md, taken = M.placeStash(sq, facing(player, x, y), room, args.kind)
        if obj == nil then return { reason = taken and "IGUI_LugliDMS_AdminTaken" or "IGUI_LugliDMS_AdminNoPlace" }, tostring(md) end
        -- An admin's own box: the only kind an admin may take away again (remove).
        md.admin = true
        M.syncMirror(obj, md)
        local id = M.gateId(md.x, md.y, md.z, md.i)
        return { gateId = id, kind = md.kind, no = md.no }, md.kind .. " at " .. id
    end

    function ADMIN.load(player, args)
        local gate, why = adminGate(args)
        if gate == nil then return { reason = why } end
        local loot, refused = lootOf(player:getPrimaryHandItem())
        if loot == nil then return { reason = refused, max = M.ADMIN_LOOT_MAX } end
        local n = 0
        for _, e in ipairs(loot) do n = n + e.count end
        gate.md.loot = loot
        return { gateId = gate.id, items = n, kinds = #loot }, n .. " item(s) of " .. #loot .. " kind(s) into " .. gate.id
    end

    function ADMIN.clear(player, args)
        local gate, why = adminGate(args)
        if gate == nil then return { reason = why } end
        if type(gate.md.loot) ~= "table" then return { reason = "IGUI_LugliDMS_AdminNoLoot" } end
        gate.md.loot = nil
        return { gateId = gate.id }, gate.id
    end

    --- What the box will pay, to the admin alone: the loot an admin gave it, named entry by entry,
    --- or none, so its own rolls.
    function ADMIN.show(player, args)
        local gate, why = adminGate(args)
        if gate == nil then return { reason = why } end
        local out = { gateId = gate.id, kind = gate.md.kind, no = gate.md.no, tier = gate.md.tier }
        if type(gate.md.loot) == "table" then
            local loot, n = {}, 0
            for _, e in ipairs(gate.md.loot) do
                loot[#loot + 1] = { fullType = e.fullType, count = e.count }
                n = n + e.count
            end
            out.loot, out.items = loot, n
        end
        return out, gate.id
    end

    --- A SEALED BOX AN ADMIN SET DOWN, TAKEN OUT OF THE WORLD with its record: one in the wrong
    --- place, or one no longer wanted. Never a box the town hid, whose building, key and notes name
    --- it. A box being worked is its worker's until that claim is put down.
    function ADMIN.remove(player, args)
        local gate, why = adminGate(args)
        if gate == nil then return { reason = why } end
        if gate.md.admin ~= true then return { reason = "IGUI_LugliDMS_AdminNotPlaced" } end
        local held = claims[gate.id]
        if held ~= nil and held.user ~= nameOf(player) and not expired(held, now()) then
            return { reason = "IGUI_LugliDMS_Busy" }
        end
        local kind, no = gate.md.kind, gate.md.no
        M.retireGate(gate.id)
        claims[gate.id], resync[gate.id] = nil, nil
        gate.square:transmitRemoveItemFromSquare(gate.obj)
        return { gateId = gate.id, kind = kind, no = no }, kind .. " at " .. gate.id
    end

    function ADMIN.key(player, args)
        local gate, why = adminGate(args)
        if gate == nil then return { reason = why } end
        local kind = M.KINDS[gate.md.kind]
        if kind == nil or kind.keyItem == nil or M.assignKeyId == nil or M.assignKeyId(gate.id) == nil then
            return { reason = "IGUI_LugliDMS_AdminNoKey" }
        end
        local inv = player:getInventory()
        local item = M.cutKey(gate.id, inv)
        if item == nil then return { reason = "IGUI_LugliDMS_AdminNoKey" } end
        if M.isMultiplayer() then sendAddItemToContainer(inv, item) end
        return { gateId = gate.id, no = gate.md.no }, gate.id
    end

    --- A safe's code, to the admin alone: an admin's safe has no building to hide its clues in.
    function ADMIN.code(player, args)
        local gate, why = adminGate(args)
        if gate == nil then return { reason = why } end
        if not isCode(gate.md.code) then return { reason = "IGUI_LugliDMS_AdminNoCode" } end
        return { gateId = gate.id, kind = gate.md.kind, code = gate.md.code }, gate.id
    end

    --- AN ADMIN'S COMMAND, asked of the authority every time: a client's menu is no permission.
    --- Answered on NET_ADMIN, refusals too. What went through is written to the console with who
    --- asked; a refusal is traced, one line a survivor a second, so no client floods the console.
    local function admin(player, args)
        if type(args) ~= "table" or type(args.op) ~= "string" or ADMIN[args.op] == nil then return end
        local who, t = nameOf(player), now()
        local out, note
        if not M.isAdmin(player) then
            out, note = { reason = "IGUI_LugliDMS_AdminOnly" }, "not an admin"
        elseif M.within(t, lastAt[who], M.RATE_MS) then
            out = { reason = "IGUI_LugliDMS_Wait" }
        else
            lastAt[who] = t
            out, note = ADMIN[args.op](player, args)
        end
        out.op = args.op
        out.ok = out.reason == nil
        if out.ok then
            M.log(PART, "admin " .. args.op .. " by " .. who .. ": " .. tostring(note or ""))
        else
            trace(player, nil, out.reason, "admin " .. args.op .. (note ~= nil and (", " .. note) or ""))
        end
        M.reply(player, M.NET_ADMIN, out)
    end

    --- Every request, from the wire or (single player) straight from the client.
    function M.serverRequest(player, command, args)
        if command == M.NET_RESEND then
            if player ~= nil then resend(player, args) end
            return
        end
        if command == M.NET_WORDS then
            if player ~= nil then words(player, args) end
            return
        end
        if command == M.NET_ADMIN then
            if player ~= nil then admin(player, args) end
            return
        end
        if command == M.NET_WORK_SOUND then
            if player ~= nil then workSound(player, args) end
            return
        end
        local fn = HANDLERS[command]
        if fn == nil or player == nil then return end
        local who = nameOf(player)
        local t = now()
        -- THE HOLDER'S OWN SUBMIT IS NEVER RATE LIMITED: a short route (TimeScale 0.4, an instant
        -- action) lands it inside the limit of its own claim, and refused it left the claim standing.
        local held = nil
        if command == M.NET_SUBMIT and type(args) == "table" then
            local x, y, z, i = intArg(args.x), intArg(args.y), intArg(args.z), intArg(args.i)
            if x ~= nil and y ~= nil and z ~= nil and i ~= nil then held = claims[M.gateId(x, y, z, i)] end
        end
        local holds = held ~= nil and held.user == who and held.route == args.route
        if M.within(t, lastAt[who], M.RATE_MS) and command ~= M.NET_RELEASE and not holds then
            trace(player, nil, "IGUI_LugliDMS_Wait", tostring(command) .. " " .. (t - lastAt[who]) .. " ms after the last")
            return M.reply(player, M.NET_BUSY, { reason = "IGUI_LugliDMS_Wait" })
        end
        lastAt[who] = t
        fn(player, args)
    end

    --- A SLEDGE IS A ROUTE TOO. Vanilla destroy dumps a container's contents on the floor
    --- (ISDestroyStuffAction.lua:132), which for a sealed gate is nothing: the payout is rolled
    --- here first, at the brute-force damage level, only when vanilla is about to destroy it.
    local function wrapDestroy()
        if ISDestroyStuffAction == nil or type(ISDestroyStuffAction.complete) ~= "function" then
            M.defect(PART, "ISDestroyStuffAction.complete is missing: a sledge empties a sealed gate", true)
            return
        end
        local original = ISDestroyStuffAction.complete
        ISDestroyStuffAction.complete = function(self)
            local refused = false
            local ok, err = pcall(function()
                local obj = self.item
                if obj == nil or obj:getSquare() == nil then return end
                -- A SEALED SAFE TAKES NO SLEDGE: its only ways in are its routes. Opened, it is
                -- furniture, and a sledge clears it away like any other.
                local kind, opened = M.kindOfSprite(M.liveSpriteName(obj))
                if M.isSafeKind(kind) and not opened then
                    refused = true
                    return
                end
                local sealed = {}
                -- A box the store lost is adopted first: destroyed as it is, it would dump unpaid.
                for i = 0, obj:getContainerCount() - 1 do
                    local rec, container = M.gateOrOrphan(obj, i)
                    if rec ~= nil and rec.state == "sealed" then sealed[#sealed + 1] = { i = i, rec = rec, container = container } end
                end
                if #sealed == 0 then return end
                -- A BOX BEING WORKED IS ITS WORKER'S: the sledge waits for that claim to be put down.
                local sq, who = obj:getSquare(), nameOf(self.character)
                for _, s in ipairs(sealed) do
                    local id = M.gateId(sq:getX(), sq:getY(), sq:getZ(), s.i)
                    local held = claims[id]
                    if held ~= nil and held.user ~= who and not expired(held, now()) then
                        trace(self.character, { id = id }, "IGUI_LugliDMS_Busy", "sledge, held by " .. tostring(held.user))
                        refused = true
                        return
                    end
                end
                -- Vanilla's own reach check, which a build before 42.21 does not make.
                if not self.character:isBuildCheat() and self.hasSledgehammerInRange ~= nil
                    and not self:hasSledgehammerInRange(self.character, obj) then return end
                if getServerOptions ~= nil and getServerOptions():getBoolean("SledgehammerOnlyInSafehouse") then
                    local role = self.character:getRole()
                    local privileged = role ~= nil and role:hasCapability(Capability.UseBuildCheat)
                    local safe = SafeHouse.isSafeHouse(obj:getSquare(), nil, false)
                    if not privileged and not (safe and safe:playerAllowed(self.character)) then return end
                end
                local square = obj:getSquare()
                for _, s in ipairs(sealed) do
                    local gate = { obj = obj, container = s.container, md = s.rec, x = square:getX(), y = square:getY(),
                        z = square:getZ(), id = M.gateId(square:getX(), square:getY(), square:getZ(), s.i) }
                    M.openGate(self.character, gate, "sledge", { damage = true, noise = 0 })
                end
            end)
            -- A payout that threw left its box sealed: destroyed now, it would dump an unpaid box.
            if not ok then
                M.defect(PART, "sledge payout: " .. tostring(err))
                refused = true
            end
            if refused then return false end
            return original(self)
        end
    end

    if M.isWorldAuthority() then
        if M.isMultiplayer() then
            -- ONE BAD REQUEST FAILS ALONE: a throw reaching M.addHandler would unregister the wire,
            -- and every route on the server with it.
            M.addHandler(PART, "OnClientCommand", function(module, command, player, args)
                if module ~= M.NET_MODULE then return end
                local ok, err = pcall(M.serverRequest, player, command, args)
                if not ok then M.defect(PART, tostring(command) .. " from " .. nameOf(player) .. " failed: " .. tostring(err)) end
            end)
        end
        M.addTicker(PART, 10, function()
            local t = now()
            for id, held in pairs(claims) do
                if expired(held, t) then
                    claims[id] = nil
                    hushLoop(id, held)
                end
            end
            for who, at in pairs(lastAt) do
                if t - at > 60000 then lastAt[who] = nil end
            end
            for who, at in pairs(tracedAt) do
                if t - at > 60000 then tracedAt[who] = nil end
            end
            for who, at in pairs(resentAt) do
                if t - at > 60000 then resentAt[who] = nil end
            end
            for who, at in pairs(wordsAt) do
                if t - at > 60000 then wordsAt[who] = nil end
            end
            for who, b in pairs(soundTokens) do
                if t - b.at > 60000 then soundTokens[who] = nil end
            end
        end)
        M.addTicker(PART, 1, function()
            local t = now()
            for id, r in pairs(resync) do
                if t >= r.at then
                    resync[id] = nil
                    local obj, _, md = M.gateAt(r.x, r.y, r.z, r.i)
                    if obj ~= nil then M.syncMirror(obj, md) end
                end
            end
        end)
        M.addTicker(PART, 1, tickAlarms)
        M.addTicker(PART, 1, tickClaims)
        M.addTicker(PART, 30, function() M.refreshConfig() end)
        M.addTeardown(PART, function()
            claims, lastAt, tracedAt, resentAt, wordsAt, soundTokens, resync, alarms = {}, {}, {}, {}, {}, {}, {}, {}
        end)
        wrapDestroy()
        M.status(PART, true)
    end
end
