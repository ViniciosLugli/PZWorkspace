--[[
    WorkPanel
    The route action's work, played as rounds in the game window (Rounds.lua, GameWindow.lua,
    the Scene*.lua files): the glue between ISLugliDMSRouteAction and the game. The code route
    has none.

    BOUND TO ITS ACTION, NEVER IN CHARGE OF IT. ISLugliDMSRouteAction (Actions.lua) opens the
    work in start (workOpen deals the game and opens its window), ticks it in update (workTick)
    and closes it in stop and perform (workClose). The progress shown is the action's own over
    the progress the authority saved on the gate's tag. A survivor in danger stops the work.

    THE REST (Gates.WORK_CHOICES): a warm drill offers Ease off, a seam near the contents Stop,
    on the window's button. Either rests the work (the action holds its clock, the route's
    `eased` sound plays) for as long as the survivor likes: the drill's heat falls along
    Gates.coolHeat and the seam earns its cooling, the button reads Resume, and the rest ends by
    itself once the tool is cool. A red drill or a seam near the contents rests by itself. The
    rests ride on the release and the submit as `rests`, which the authority replays on its own
    clock: they can only spare the drill a wear or lower the burn chance. The drill heats only
    while the hands are on it (HANDS_MS): a round's ready or fail with the hands off is no
    drilling. Those seconds ride along as `drilled`, the rests placed on them.

    THE ACTION'S CLOCK IS THE GAME'S: it stands while the player does nothing and moves as the
    rounds fill the bar (Rounds.roundShare), so the timed action ends when the game does. The
    survivor's pose and the route's work sound follow the hands: the route's own while they
    work, a still pose and silence once they have rested HANDS_MS. The score rides on the
    release and the submit as `play`, the share of the work the bar shows as `done`. In
    multiplayer the work is put down, its progress kept, PLAY_CLAIM_MARGIN seconds before the
    authority's claim would lapse.
]]

require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Gates"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Actions"
require "LugliDeadMansStash/GameWindow"
require "LugliDeadMansStash/ScenePry"
require "LugliDeadMansStash/SceneSnap"
require "LugliDeadMansStash/ScenePick"
require "LugliDeadMansStash/SceneBattery"
require "LugliDeadMansStash/SceneKey"
require "LugliDeadMansStash/SceneCut"
require "LugliDeadMansStash/SceneDrill"
require "LugliDeadMansStash/SceneSmash"
require "LugliDeadMansStash/SceneTorch"
require "LugliDeadMansStash/SceneDial"
require "LugliDeadMansStash/SceneJimmy"
require "LugliDeadMansStash/SceneClaw"
require "LugliDeadMansStash/SceneForce"
require "LugliDeadMansStash/SceneBypass"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local PART = "WorkPanel"

    -- EACH ROUTE'S WORK STEPS: steps, each playing the route's step sound (Sounds.lua) as it
    -- lands; capped: the route can fail at the authority, so its last step never lands before
    -- the answer does. Every route here plays in rounds (Rounds.ROUND_GAMES).
    M.WORK_LOOKS = {
        drill = { steps = 0 },
        claw = { steps = 4 },
        pry = { steps = 3 },
        force = { steps = 3 },
        snap = { steps = 3, capped = true },
        pick = { steps = 5, capped = true },
        jimmy = { steps = 3 },
        cut = { steps = 0 },
        torch = { steps = 0 },
        manipulate = { steps = 12 },
        bypass = { steps = 4, capped = true },
        smash = { steps = 0 },
        key = { steps = 0 },
        battery = { steps = 0 },
    }

    -- The drill's heat, 0..1 as SceneDrill.lua reads it: its last 10 s before the red start here.
    local RED_ZONE = 0.75

    -- The work's clock (Gates.workNowMs): a paused game holds the play, its heat and its rests.
    local function nowMs()
        return M.workNowMs()
    end

    -- ---- the model: pure, from the action ---------------------------------------------------------

    --- All of the gate's work done: the saved share plus this session's share of what was left.
    function M.workProgress(saved, delta)
        saved = M.clamp(M.finite(saved) or 0, 0, 1)
        return saved + (1 - saved) * M.clamp(M.finite(delta) or 0, 0, 1)
    end

    --- The visual step `progress` has reached; a capped route stops one short of its last.
    function M.workStep(look, progress)
        if look == nil or (look.steps or 0) <= 0 then return 0 end
        local step = math.floor(M.clamp(progress, 0, 1) * look.steps + 0.0001)
        if look.capped then step = math.min(step, look.steps - 1) end
        return step
    end

    local function jobDelta(action)
        local ok, d = pcall(function() return action:getJobDelta() end)
        return ok and M.finite(d) or 0
    end

    --- The seconds the rest running now has lasted, 0 with none.
    local function restNow(action)
        if action.workRestMs == nil then return 0 end
        return math.max(0, nowMs() - action.workRestMs) / 1000
    end

    --- How far the rest running now is, 0..1, `s` seconds in: the drill until its heat falls to cold,
    --- the seam until fully cooled, at most maxRest. r: the replay with this rest in it.
    local function restShareOf(c, r, s)
        local left
        if c.heatUp ~= nil then
            local startHeat = r.heat * math.exp(s / c.tau)
            left = startHeat > c.cold and c.tau * math.log(startHeat / c.cold) - s or 0
        else
            left = (1 - r.credit) * c.pause
        end
        left = math.max(0, math.min(left, c.maxRest - s))
        if s + left <= 0 then return 1 end
        return s / (s + left)
    end

    --- The session's rests, the one running now included as far as it has gone.
    local function restsSoFar(action)
        local out = {}
        for i, r in ipairs(action.workRests or {}) do out[i] = r end
        if action.workRestMs ~= nil then out[#out + 1] = { at = action.workRestAt or 0, s = restNow(action) } end
        return out
    end

    --- The drill's heat 0..1 for `heat` seconds: the last 10 s before the red fill RED_ZONE on.
    local function gaugeOf(c, heat)
        local warm = c.heatUp - 10
        if heat <= warm then return M.clamp(heat / warm, 0, 1) * RED_ZONE end
        return RED_ZONE + M.clamp((heat - warm) / 10, 0, 1) * (1 - RED_ZONE)
    end

    --- Where an action's work stands now, or nil for a route with no work to show.
    function M.workView(action)
        local look = M.WORK_LOOKS[action.routeId]
        if look == nil then return nil end
        local g = action.workGame
        local progress = M.workProgress(action.workSaved, g ~= nil and M.roundShare(g) or jobDelta(action))
        local rested = #(action.workRests or {})
        local v = { progress = progress, step = M.workStep(look, progress), offer = false, canRest = false }
        v.resting = action.workRestMs ~= nil
        local c = M.WORK_CHOICES[action.routeId]
        -- Real seconds drilled, as the authority replays them: the action's own clock runs up to
        -- 1.2x real time (and faster in single player's fast-forward).
        local work = (M.finite(action.workDrillMs) or 0) / 1000
        local r = c ~= nil and M.workReplay(action.routeId, action.workFrom, restsSoFar(action), work) or nil
        local room = c ~= nil and not v.resting and rested < c.max and progress < 1
        if c == nil then
            v.resting = false
        elseif c.heatUp ~= nil then
            v.red = r.heat >= c.heatUp - 0.001
            v.heat = gaugeOf(c, r.heat)
            v.cold = r.heat <= c.cold
            v.canRest = room and not v.cold
            -- Red for as long as the authority counts the red run: a rest too short to take the bit
            -- out of the red zone does not end it, so the work rests again at once. Never inside a
            -- round's beat, which would stand the bar still mid-fill: at most a second later.
            local g = action.workGame
            v.offer = room and r.run > 0 and (g == nil or (not g.finished and g.phase ~= "work"))
        elseif c.from ~= nil then
            -- The seam rests by itself between two cuts, never inside one nor after the last: at a
            -- round waiting for the hand whose stretch reaches the contents (ends past `from`).
            local g = action.workGame
            local waiting = g == nil or (not g.finished and g.phase == "ready" and g.grab == nil)
            local reaching = g ~= nil and waiting and M.workProgress(action.workSaved, g.index / g.rounds) > c.from
            v.near = progress >= c.from
            v.credit = r.credit
            v.cooled = r.credit >= 1
            v.canRest = room and (v.near or reaching) and not v.cooled
            v.offer = v.canRest and waiting and r.credit <= 0
        end
        if c ~= nil and v.resting then v.restShare = restShareOf(c, r, restNow(action)) end
        return v
    end

    --- Play the route's `slot` sound (Sounds.lua) once, on the route's channel (Actions.playWork).
    local function cue(action, slot)
        M.playWork(action, slot)
    end

    --- End the rest running now: it joins the session's rests and the work goes on, its sound
    --- with the hands (followHands).
    local function endRest(action)
        if action.workRestMs == nil then return end
        local c = M.WORK_CHOICES[action.routeId]
        local s = math.min(restNow(action), c.maxRest)
        if s > 0 then
            action.workRests = action.workRests or {}
            action.workRests[#action.workRests + 1] = { at = action.workRestAt or 0, s = s }
        end
        action.workRestMs, action.workRestAt, action.workAutoRest = nil, nil, nil
        action.workBusy = nil
    end

    --- The one button: rest now, the clock held where it is, or take the work up again from a
    --- rest. False when neither can be done now.
    function M.workChoose(action)
        if action == nil or not action.workOn then return false end
        -- The tick's view no longer holds: the window reads it fresh until the next tick.
        action.workShown = nil
        if action.workRestMs ~= nil then
            endRest(action)
            return true
        end
        local v = M.workView(action)
        if v == nil or not v.canRest then return false end
        action.workRestMs = nowMs()
        action.workRestAt = (M.finite(action.workDrillMs) or 0) / 1000
        pcall(function() action:hush() end)
        cue(action, "eased")
        return true
    end

    -- ---- danger, the controller, words ------------------------------------------------------------

    --- Is the survivor in trouble: dead, down, burning or under attack (a zombie or crawler in its
    --- attack or lunge within reach, IsoGameCharacter.getSurroundingAttackingZombies)?
    function M.workDanger(player)
        local ok, yes = pcall(function()
            return player:isDead() or player:isKnockedDown() or player:isOnFire()
                or player:getSurroundingAttackingZombies(true) > 0
        end)
        return ok and yes == true
    end

    local function padOf(player)
        if JoypadState == nil or JoypadState.players == nil then return nil end
        local ok, num = pcall(function() return player:getPlayerNum() end)
        if not ok or type(num) ~= "number" then return nil end
        local pad = JoypadState.players[num + 1]
        if pad == nil or pad.id == nil then return nil end
        return pad
    end


    --- The choice's words, with LB for a controller survivor; a mouse clicks the button they are on.
    function M.workChoiceText(action)
        local label = action.routeId == "torch" and M.T("Tooltip_LugliDMS_Work_Stop", "Stop")
            or M.T("Tooltip_LugliDMS_Work_EaseOff", "Ease off")
        if action.workRestMs ~= nil then label = M.T("Tooltip_LugliDMS_Work_Resume", "Resume") end
        if padOf(action.character) == nil then return label end
        return M.Tf("Tooltip_LugliDMS_Work_Press", "%1 [%2]", label, "LB")
    end

    -- ---- the action's hooks (Actions.lua) -----------------------------------------------------------

    --- The actions whose work is shown now.
    local live = {}

    --- The share of the work the authority saved on the gate before this session: 0 for a try
    --- that starts over.
    local function savedOf(action)
        local def = M.ROUTES[action.routeId]
        if def == nil or def.fresh then return 0 end
        local md = M.sealedGateOf(action.obj)
        local p = md ~= nil and type(md.progress) == "table" and M.finite(md.progress[action.routeId]) or nil
        return M.clamp(p or 0, 0, 1)
    end

    --- The play's seed: the same box or door and route play the same lock every time.
    local function seedOf(action)
        local x, y, z = 0, 0, 0
        pcall(function()
            local sq = action.obj:getSquare()
            x, y, z = sq:getX(), sq:getY(), sq:getZ()
        end)
        local h = (x * 92821 + y * 68917 + z * 1237) % 2147483647
        local id = tostring(action.routeId)
        for i = 1, #id do h = (h * 31 + string.byte(id, i)) % 2147483647 end
        return h
    end

    -- What this client last left each box's work as, by box object and route, on the same
    -- contract as the authority's own record (Gates.workResume).
    local leftWork = setmetatable({}, { __mode = "k" })

    --- The session's length in seconds, as the action holds it (the authority's, once adopted).
    local function secondsOf(action)
        return (M.finite(action.maxTime) or 0) / M.ACTION_UNITS_PER_SECOND
    end

    --- The resume the authority's claim answered with (World.claim: what it judges the session
    --- from, on its own clock): inside the claim in single player, before workOpen; a round trip
    --- after it in multiplayer, when the work is already showing.
    function M.workAdopt(action, from)
        if type(from) ~= "table" then return end
        local resume = { heat = M.finite(from.heat) or 0, credit = M.finite(from.credit) or 0 }
        action.workClaimFrom = resume
        if action.workOn then action.workFrom = resume end
    end

    function M.workOpen(action)
        local look = M.WORK_LOOKS[action.routeId]
        if look == nil or action.workOn then return end
        local okI, instant = pcall(function() return action.character:isTimedActionInstant() end)
        if okI and instant == true then return end
        action.workOn = true
        action.workSaved = savedOf(action)
        local left = leftWork[action.obj] and leftWork[action.obj][action.routeId] or nil
        -- The authority's resume (workAdopt) once its claim has answered, as single player's has by
        -- now; until then this client's own memory, on its own clock.
        local resume = action.workClaimFrom or M.workResume(action.routeId, left or { progress = action.workSaved },
            left and left.at or nil, nowMs())
        action.workFrom, action.workRests = resume, {}
        action.workStep = M.workStep(look, action.workSaved)
        action.workDrillMs, action.workLastMs, action.workStartMs = 0, nowMs(), nowMs()
        live[action] = true
        action.workGame = M.roundNew(action.routeId, action.playOf, action.workSaved, secondsOf(action),
            seedOf(action), M.boxKindOf(action.obj))
        M.gameWindowOpen(action)
    end

    --- The action's clock is the game's: where its bar is, and the end once it is done.
    local function driveClock(action)
        local g = action.workGame
        local maxTime = M.finite(action.maxTime) or 0
        if g == nil or maxTime <= 0 then return end
        if g.finished then
            action:setJobDelta(1)
            return
        end
        -- The delta too: the engine computed it from its own tick before this update ran. Never
        -- the end itself before the game says so: the engine performs at maxTime.
        action:setJobDelta(math.min(maxTime - 1, M.roundShare(g) * maxTime) / maxTime)
    end

    -- How long the hands may rest before the survivor stops working the box: the route's pose and
    -- work sound wait for the next move.
    local HANDS_MS = 600
    -- The pose of hands at the box, waiting.
    local WAIT_ANIM, WAIT_ANIM_RAISED = "LugliDMS_FineLow", "LugliDMS_FineMid"

    --- Are the hands working the box at `t`: on it within HANDS_MS, with no rest running.
    local function handsBusy(action, t)
        return action.workHandsAt ~= nil and t - action.workHandsAt < HANDS_MS and action.workRestMs == nil
    end

    --- The survivor works as the hands do: the route's own pose and work sound while they move,
    --- a still pose and silence once they have rested. A flame on a trigger (Sounds.LIT_BY_HAND)
    --- follows the hands at once, with no HANDS_MS grace: it lights with its `lit` sound as the
    --- torch is taken and goes out with its `out` as it is let go.
    local function followHands(action, g)
        local t = nowMs()
        local on = M.roundHandsOn(g)
        if on then action.workHandsAt = t end
        local flame = M.LIT_BY_HAND[action.routeId] == true
        local busy
        if flame then busy = on and action.workRestMs == nil else busy = handsBusy(action, t) end
        if busy == action.workBusy then return end
        local was = action.workBusy
        action.workBusy = busy
        -- An action may bring its own (a door is picked standing).
        local style = action.workStyle or M.routeStyle(action.routeId, action.obj)
        local anim = busy and style.anim or (style.wait or (M.boxRaised(action.obj) and WAIT_ANIM_RAISED or WAIT_ANIM))
        pcall(function()
            action:setActionAnim(anim)
            if anim == "Loot" then action:setAnimVariable("LootPosition", style.lootPosition or M.lootPositionOf(action.obj)) end
        end)
        if type(action.resound) ~= "function" then return end
        if busy then
            pcall(function() action:resound() end)
            if flame then cue(action, "lit") end
        else
            pcall(function() action:hush() end)
            if flame and was then cue(action, "out") end
        end
    end

    --- A loop that follows the crank (Sounds.LOOP_PITCHED) hears the hand's speed over the
    --- round's own each frame it runs (Actions pitchSound): the flywheel's, as the window's gauge
    --- draws it (Rounds.lua drill), so a round just dealt winds up from still.
    local function followSpeed(action, g)
        if not M.LOOP_PITCHED[action.routeId] or action.sound == nil or type(action.pitchSound) ~= "function" then return end
        local r, d = g.r, g.def
        local ratio = 0
        if type(r) == "table" and type(d) == "table" and type(r.speed) == "number" and type(d.speed) == "number"
            and d.speed > 0 then
            ratio = r.speed / d.speed
        end
        pcall(function() action:pitchSound(ratio) end)
    end

    -- A kind's own events and the plain one each always comes with (Rounds.roundTakeEvents).
    local STANDS_IN = { creak = "slip", skid = "slip", kick = "slip", spark = "slip", drop = "slip",
                        crunch = "good" }

    --- One frame of the play: the window's input in, the game on, its sounds and flashes out, the
    --- clock set from it. A rest stands the game still.
    local function playTick(action, dt)
        local g = action.workGame
        if g == nil then return end
        M.gameWindowFeed(action, dt)
        if action.workRestMs == nil then M.roundStep(g, dt) end
        local events = M.roundTakeEvents(g)
        for _, name in ipairs(events) do M.gameWindowFlash(action, name) end
        -- A kind's own sound for a slip or a landing (a crack, a skid, the crunch) stands in for
        -- the plain one it comes with, so one moment never sounds twice.
        local voiced = {}
        for _, name in ipairs(events) do
            local plain = STANDS_IN[name]
            if plain ~= nil and M.routeSound(action.routeId, M.boxKindOf(action.obj), name) ~= nil then
                voiced[plain] = true
            end
        end
        for _, name in ipairs(events) do
            if not voiced[name] then cue(action, name) end
        end
        followHands(action, g)
        followSpeed(action, g)
        driveClock(action)
    end

    --- The score this action's play earned, for its release and submit; nil with no game.
    function M.workPlayScore(action)
        local g = action ~= nil and action.workGame or nil
        if g == nil then return nil end
        return M.roundScore(g)
    end

    --- The real seconds this session drilled, for its release and submit; nil with no game or on
    --- a route that does not heat.
    function M.workDrilled(action)
        if action == nil or action.workGame == nil or action.workDrillMs == nil then return nil end
        local c = M.WORK_CHOICES[action.routeId]
        if c == nil or c.heatUp == nil then return nil end
        return action.workDrillMs / 1000
    end

    --- The rounds this action's play failed, for its release and submit: what the authority
    --- charges for (an overset pin, a sparked wire); nil with no game.
    function M.workFails(action)
        local g = action ~= nil and action.workGame or nil
        if g == nil then return nil end
        return g.fails
    end

    --- The share of this session's work done, for its release; nil with no game.
    function M.workDone(action)
        local g = action ~= nil and action.workGame or nil
        if g == nil then return nil end
        return M.roundShare(g)
    end

    --- In multiplayer the authority's claim lapses after Gates.playClaimSeconds of the play it
    --- covers, as its answer named it (Actions.adoptLength): the work is put down a little before,
    --- so the release still banks it. A claim not yet answered is waited on CLAIM_ANSWER_SECONDS:
    --- a dial cannot be played without the answer's digit, and the authority covers no work it
    --- never answered.
    M.CLAIM_ANSWER_SECONDS = 15
    local function claimLapsing(action, t)
        if not M.isMultiplayer() or action.workStartMs == nil then return false end
        if action.claimSeconds == nil then return t - action.workStartMs >= M.CLAIM_ANSWER_SECONDS * 1000 end
        local limit = M.playClaimSeconds(action.claimSeconds) - M.PLAY_CLAIM_MARGIN
        return t - action.workStartMs >= limit * 1000
    end

    function M.workTick(action)
        if not action.workOn then return end
        -- The real time drilled since the last tick: the hands on the box, a rest left out.
        local t = nowMs()
        local from = action.workLastMs or t
        if t > from and handsBusy(action, t) then action.workDrillMs = (action.workDrillMs or 0) + (t - from) end
        local dt = math.max(0, t - (action.workLastMs or t)) / 1000
        action.workLastMs = t
        if claimLapsing(action, t) then
            action.stoppedBy, action.stoppedFallback = "IGUI_LugliDMS_PutDown", "I put it down for now."
            action:forceStop()
            return
        end
        local c = M.WORK_CHOICES[action.routeId]
        if M.WORK_LOOKS[action.routeId] == nil then return end
        local v = action.workRestMs ~= nil and M.workView(action) or nil
        -- A rest ends by itself once the tool is cool, or at the longest rest the authority takes.
        if action.workRestMs ~= nil and (v.cold or v.cooled or restNow(action) >= c.maxRest) then endRest(action) end
        playTick(action, dt)
        v = M.workView(action)
        -- Read by the window's draws until the next tick (GameWindow, SceneDrill): one view a tick.
        action.workShown = v
        if v.step > (action.workStep or 0) then
            action.workStep = v.step
            cue(action, "step")
        end
        -- The game window takes LB and every key itself. A survivor in trouble stops: the window
        -- holds them still, and nobody plays a lock with a zombie on them.
        if M.workDanger(action.character) then
            action.stoppedBy, action.stoppedFallback = "Tooltip_LugliDMS_Game_Danger", "Not now, I'm in trouble."
            action:forceStop()
            return
        end
        -- The rounds rest by themselves when the tool asks it (a red drill, a seam near the
        -- contents): the hands are taken off, the window says why, and the work goes on once it
        -- has cooled.
        if v.offer and action.workRestMs == nil and M.workChoose(action) then action.workAutoRest = true end
    end

    function M.workClose(action)
        local c = M.WORK_CHOICES[action.routeId]
        if action.workOn and c ~= nil then
            -- A rest running now is one the work had: it rides on the release or the submit.
            endRest(action)
            if action.obj ~= nil then
                local progress = M.workProgress(action.workSaved, M.workDone(action) or jobDelta(action))
                local r = M.workReplay(action.routeId, action.workFrom, action.workRests or {},
                    (M.finite(action.workDrillMs) or 0) / 1000)
                leftWork[action.obj] = leftWork[action.obj] or {}
                leftWork[action.obj][action.routeId] = { heat = r.heat, credit = r.credit, progress = progress,
                    at = nowMs() }
            end
        end
        live[action] = nil
        action.workOn = false
        action.workRestMs, action.workRestAt = nil, nil
        action.workBusy, action.workHandsAt, action.workShown = nil, nil, nil
        -- The game stays on the action: its score rides on the release or submit sent after this.
        M.gameWindowClose(action)
    end

    M.addTeardown(PART, function()
        local all = {}
        for action in pairs(live) do all[#all + 1] = action end
        for i = 1, #all do M.workClose(all[i]) end
    end)

    M.status(PART, true)
end
