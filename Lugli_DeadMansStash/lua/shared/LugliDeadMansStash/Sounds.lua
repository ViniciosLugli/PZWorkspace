--[[
    Sounds
    Every sound the mod plays, in one table, so a route sounds the same for the survivor doing it,
    for the players near them, and in the code window. Pure: the client plays these and the
    authority relays the outcomes (World.lua), both through M.outcomeSounds, and the loud work,
    through M.workSounds.

    ONE CHANNEL PER ROUTE (ROUTE_CHANNEL), one line each so an ear review moves a route by its
    line. ui: the fine mechanism (a pin, a tick, a click), played on the survivor's client alone
    through the UI emitter (SoundManager.playUISound), which invisibility never mutes, as the code
    and game windows' own sounds are. world: the loud tool work (a pry, a sledge, a drill, a
    flame), played on the survivor's own emitter through playSoundImpl, which an invisible
    survivor still hears (playSound does not), and relayed by the authority to the players near
    the box. The answers are world on every route: what the box did is heard by everyone near it.

    ONE RULE PER MATERIAL. Wood gives way with vanilla's plank sounds (the crate), metal with its
    metal barricade sounds (the lockbox lid, the footlocker's shackle), a lock opened as made
    ends on vanilla's door unlock, and a safe of either kind opens on its metal door unlock, its
    bolts drawing back, whichever route got there. A lock that holds rattles (vanilla's locked
    metal door). Those and the click and knob are vanilla events raised to the mod's own clips
    (LugliDMS_LockOpens and the rest, lugli_deadmansstash_sounds.txt): played as made, they sat
    15 to 25 dB under them.

    THE ANSWER IS WHAT SOUNDS. No route plays its ending before the authority says how it went,
    so every ending is an outcome: opened, wrong, lockout, revealed, slipped or powered. A cleared
    session always opens, so no route has a failed ending. false is a silence chosen on purpose.

    THE MOVES ARE THE HAND'S OWN (Rounds.lua): good, slip, tap, turn (the dial ticking under the
    hand), swing (the sledge coming down), motion (a heave groaning), contact, spark and the
    kinds' own creak, skid, kick, crunch, chatter, glow, bind (a nail binding), feel (a pin giving)
    and drop (the pins falling) play on the survivor's client, on the route's channel: a world
    route's are relayed as its work (World.lua), never as an answer. A slip is a fumble, never an ending: the authority's answer alone says how it
    went. A kind's own slip or landing (creak, skid, kick, spark, drop; crunch) comes with the
    plain slip or good, and when the route gives it a sound that plays instead (WorkPanel.lua);
    left out, the plain one plays. A slot left out is one vanilla and the mod have no clip for.
    The step sounds as the work reaches its next step (a nail out, a pin set).

    ONE MOVE, ONE SOUND. Within a route no two moves share a name (a heave is not the step's
    hit), and a fine route's move never borrows another mechanism's: the dial's tick is the
    dial's, the splice's click the bypass's. Two fine cues are shared on purpose: the pin click (a
    set pin, the key's catch) and the small tool slipping out of the lock (the pick's drop, the
    jimmy's slip). Repeats vary in the clips: each one-shot heard more than once a session has
    three or four, one picked per play, and a world one-shot plays a little under its level, by
    chance (shotVolume), so a run of them does not land on one level.

    THE BEGIN SOUND FOLLOWS THE HANDS (WorkPanel.lua): it plays while they work the box and
    stops once they rest, so a player who stops hears the work stop. The hand drill is cranked,
    so it sounds only while the hands turn it, starting with its `catch` (the crank catching),
    and in LOOP_PITCHED its pitch follows the crank's speed (loopPitch), heard the same near the
    box. A route in LIT_BY_HAND is a flame on a trigger (the
    torch): its begin plays exactly while the torch is held or the survivor works the cut, never
    between, lighting with its `lit` sound and going out with its `out`.

    Vanilla names are media/scripts/generated/sounds; LugliDMS_* are the mod's own
    (assets/media/scripts/lugli_deadmansstash_sounds.txt): its recordings (art/dms-audio/SOURCES.md)
    and vanilla cues too quiet beside them, raised there on vanilla's own events (Click, Knob).
    tools/dms-sounds.sh checks every name here against both at build time.
]]

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash

    local SAFE_OPENS = "LugliDMS_SafeOpens"
    local LOCK_OPENS = "LugliDMS_LockOpens"
    local LOCK_HOLDS = "LugliDMS_LockHolds"
    local KEY_IN = "VehicleInsertIgnitionKey"
    -- Beats. A small tool slipping out of a mechanism is vanilla's failed screwdriver dismantle,
    -- the pair of the jimmy's own Dismantle; a bar or jaw that skids off and does not move it is
    -- the thump of a door that will not give, in the box's material.
    local TOOL_SLIPS = "DismantleFailed"
    local WOOD_BALKS = "WoodDoorBlocked"
    local METAL_BALKS = "MetalDoorBlocked"
    local TICK = "LugliDMS_DialTick"
    local CLICK = "LugliDMS_Click"
    local SPARK = "LightbulbBurnedOut"
    local NAIL_GIVES = "LugliDMS_NailSqueal"
    -- Steel bending under a heave, the lid's and the shackle's alike; the step stays the metal hit.
    local STEEL_GROANS = "LugliDMS_SteelGroans"


    --- route -> slot -> name, a list of names played together, or false. A kind's own subtable
    --- (the code route) overrides its route's slots for that kind.
    M.ROUTE_SOUNDS = {
        -- A board levered too far ahead of its other end cracks as a plank snapping.
        -- The nails squeal as they give each time both ends pass the notch.
        pry = { begin = "BeginRemoveBarricadePlankCrowbar", step = "HitBarricadePlank", opened = "RemoveBarricadePlank",
            good = NAIL_GIVES, creak = "PlankBreak", slip = WOOD_BALKS },
        -- A nail binding knocks the claw against the board; pulled on through it the board
        -- splits; rocked all the way back the board groans up off it; a nail comes out with a squeal.
        claw = { begin = false, step = NAIL_GIVES, opened = "RemoveBarricadePlank", good = "LugliDMS_BoardLifts",
            bind = "HitBarricadePlank", creak = "PlankBreak", slip = WOOD_BALKS },
        -- Each blow swings the sledge, then hits the lid or thuds off the hasp; the crate breaks
        -- as wood furniture.
        smash = { begin = false, step = false, opened = "BreakFurniture",
            swing = "SledgehammerSwing", good = "HitBarricadePlank", slip = WOOD_BALKS },
        -- The key goes in as the hands push it, catches with a click, turns the plug.
        key = { begin = KEY_IN, step = false, opened = LOCK_OPENS,
            tap = "LugliDMS_PickPin", good = "LugliDMS_KeyTurns", slip = "VehicleRemoveIgnitionKey" },
        -- A pin sets with its click; the binding one gives first, a lighter click of the same lock;
        -- a wrong pin lets the plug go and the set pins fall, the pick slipping out of the keyway.
        -- Every slip is such a drop, so the plain slip has no sound of its own.
        pick = { begin = false, step = false, opened = LOCK_OPENS,
            good = "LugliDMS_PickPin", feel = "LugliDMS_PinGives", drop = TOOL_SLIPS },
        -- Not vanilla "Screwdriver": its FMOD event (Carpentry/Screwing) is gone from the bank and plays nothing.
        -- The latch's tongue shoved back a notch is a latch's hit, not the dial's tick; reaching
        -- the next notch is a lighter click of the same lock, not the pick's pin.
        jimmy = { begin = false, step = "LugliDMS_LatchNotch", opened = LOCK_OPENS,
            good = "LugliDMS_LatchGives", slip = TOOL_SLIPS },
        -- A crowbar on a steel lid: the crowbar's own strike, then steel hits. Not
        -- BeginRemoveBarricadeMetal (the welding torch, Character/Survival/MetalWorking/Welding,
        -- user review 2026-11-19), nor the crowbar on planks (BarricadeWood/BeginRemoveCrowbar).
        -- The lid groans under each heave, and its catch snaps as the last one bends it past its mark.
        force = { begin = "CrowbarHit", step = "HitBarricadeMetal", opened = "RemoveBarricadeMetal",
            motion = STEEL_GROANS, good = "LugliDMS_LidGives", slip = METAL_BALKS },
        -- The cutter's own hit is the crunch through the leg; the opening stays the mod's bolt cut.
        cut = { begin = false, step = false, opened = "LugliDMS_BoltCut",
            crunch = "BoltCutterHit", slip = METAL_BALKS },
        -- The shackle groans as each bend works it, as the forced lid does; a bar yanked into the
        -- stop slips off the shackle and clatters.
        snap = { begin = "CrowbarHit", step = "HitBarricadeMetal", opened = "BreakLockOnWindow",
            motion = STEEL_GROANS, kick = "CrowbarDrop", slip = METAL_BALKS },
        code = {
            begin = false, step = false, opened = SAFE_OPENS, wrong = LOCK_HOLDS, lockout = LOCK_HOLDS,
            keypadsafe = { opened = { "LugliDMS_KeypadAccept", SAFE_OPENS }, wrong = "LugliDMS_KeypadDeny", lockout = "LugliDMS_KeypadDeny" },
        },
        -- The dial ticks as it turns; the contact is the wheel pack picking up, the same click a
        -- digit found answers with.
        manipulate = { begin = false, step = false, opened = SAFE_OPENS, revealed = "LugliDMS_DialContact", slipped = false,
            turn = TICK, contact = "LugliDMS_DialContact", good = "LugliDMS_Knob" },
        -- A cell let go off its spot lands back on the panel as a small metal piece set down; one
        -- let go in its seat snaps into the keypad's plastic catch.
        battery = { begin = false, step = false, powered = "LugliDMS_KeypadAccept", drop = "BoxOfRoundsPlaceOne",
            good = "LugliDMS_CellSeats" },
        -- Every slip of the probe is a spark on a dead wire (Rounds.lua bypass), so the plain slip
        -- has no sound of its own. Its tip ticks on each wire it lands on; a splice clicks home.
        bypass = { begin = "VehicleHotwireStart", step = false, opened = { "VehicleHotwireSuccess", SAFE_OPENS },
            tap = "LugliDMS_ProbeTap", good = CLICK, spark = SPARK },
        -- eased: the work rests (WorkPanel.lua), by the window's button or by itself.
        -- The bit chatters as it meets hardplate and squeals skating on it, and the press clunks
        -- as it bores a layer through; the flame pops skating off its line, surges as the steel
        -- turns white-hot and blasts through when a stretch of the cut is done. The crank catches
        -- each time the drill starts, over its loop.
        drill = { chatter = "LugliDMS_DrillChatter", skid = "LugliDMS_DrillSkid", good = "LugliDMS_DrillThrough",
            begin = "LugliDMS_HandDrill", catch = "LugliDMS_DrillStart", step = false, opened = SAFE_OPENS,
            eased = "LugliDMS_DrillEase" },
        -- The striker's crack and the gas catching light it; the valve closing puts it out, a
        -- skate off the line included, as the hand lets go there.
        torch = { lit = "LugliDMS_TorchPop", out = "LugliDMS_TorchOff", glow = "LugliDMS_TorchGlow",
            good = "LugliDMS_TorchThrough", begin = "LugliDMS_TorchLoop", step = false, opened = SAFE_OPENS },
    }

    --- The routes whose tool is a flame on a trigger: lit while held or worked, out otherwise (header).
    M.LIT_BY_HAND = { torch = true }

    --- WHO HEARS THE WORK: ui, the survivor alone; world, everyone near the box (header).
    M.ROUTE_CHANNEL = {
        key = "ui",
        pick = "ui",
        jimmy = "ui",
        manipulate = "ui",
        battery = "ui",
        bypass = "ui",
        code = "ui",
        pry = "world",
        claw = "world",
        smash = "world",
        force = "world",
        cut = "world",
        snap = "world",
        drill = "world",
        torch = "world",
    }

    --- The slots the survivor's own work plays, never an answer the authority relays.
    local WORK_SLOTS = {
        begin = true, step = true, eased = true,
        good = true, slip = true, tap = true, turn = true, swing = true, motion = true, contact = true, spark = true,
        creak = true, skid = true, kick = true, crunch = true, chatter = true, glow = true, bind = true,
        feel = true, drop = true, lit = true, out = true, catch = true,
    }

    --- The slot a world route's running sound starts on, relayed as a loop until the slot that
    --- rests it (the hands off the box, a rest) or the claim's end. Sent again every
    --- SOUND_LOOP_EVERY_MS while it runs, so a player who walks into range hears it; a client lets
    --- one go that it has not heard of for SOUND_LOOP_LAPSE_MS.
    M.LOOP_SLOT = "begin"
    M.LOOP_REST = "rest"
    M.SOUND_LOOP_EVERY_MS = 2000
    M.SOUND_LOOP_LAPSE_MS = 5000

    --- THE CRANK'S SPEED IS HEARD. A route here runs its loop at a pitch that follows the hand's
    --- speed over the round's own (Rounds.lua drill: r.speed over def.speed), in steps of `step`
    --- from `lo` to `hi`, a little quieter as it slows (loopVolume). A step is taken only once the
    --- speed is `band` steps past the one it holds, so a steady hand does not flutter between two
    --- (each FMODSoundEmitter.setPitch call is logged, and each is relayed).
    M.LOOP_PITCHED = { drill = true }
    M.LOOP_PITCH = { lo = 0.75, hi = 1.2, step = 0.05, band = 0.75 }

    local function finiteNumber(v)
        return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
    end

    --- The pitch a loop plays at for a speed `ratio` (1 is the round's own speed), held at `held`
    --- (the pitch it plays at now, nil for none) while the ratio stays inside the dead band. A ratio
    --- that is no number keeps `held`, or 1 with none: also the clamp the wire's pitch goes through.
    function M.loopPitch(ratio, held)
        local P = M.LOOP_PITCH
        if not finiteNumber(held) then held = nil end
        if not finiteNumber(ratio) then return held or 1 end
        local r = math.max(P.lo, math.min(P.hi, ratio))
        if held ~= nil and math.abs(r - held) < P.step * P.band then return held end
        return P.lo + math.floor((r - P.lo) / P.step + 0.5) * P.step
    end

    --- A pitched loop's volume at `pitch`: full from the round's own speed up, down to 0.85 slow.
    function M.loopVolume(pitch)
        if not finiteNumber(pitch) then return 1 end
        return math.max(0.85, math.min(1, 0.5 + 0.5 * pitch))
    end

    --- EVERY WORLD ONE-SHOT PLAYS A LITTLE UNDER ITS LEVEL, BY CHANCE: `lo` to `hi` of it, for `u`
    --- uniform in 0..1 (Actions.lua draws it). The flame's own work (LIT_BY_HAND: its lighting,
    --- going out, loop and beats) is steady: nil, its level left as it is.
    M.SHOT_VOLUME = { lo = 0.85, hi = 1 }
    local steadyNames = nil
    function M.shotVolume(name, u)
        if steadyNames == nil then
            steadyNames = {}
            for routeId in pairs(M.LIT_BY_HAND) do
                for slot in pairs(WORK_SLOTS) do
                    for _, n in ipairs(M.routeSounds(routeId, nil, slot)) do steadyNames[n] = true end
                end
            end
        end
        if type(name) ~= "string" or steadyNames[name] then return nil end
        local V = M.SHOT_VOLUME
        if not finiteNumber(u) then u = 1 end
        return V.lo + (V.hi - V.lo) * math.max(0, math.min(1, u))
    end

    --- The code window's own sounds, by kind: a key pressed, the dial turned one number, the code
    --- sent. The dial sends nothing of its own: the answer sounds (the handle holds or the bolts draw).
    M.CODE_WINDOW_SOUNDS = {
        dialsafe = { key = false, tick = "LugliDMS_DialTick", submit = false },
        keypadsafe = { key = "LugliDMS_KeypadKey", tick = false, submit = "LugliDMS_KeypadKey" },
    }

    --- The game window's own sounds, the same for every route: it opening, and the next round
    --- ready for the hand. UI sounds, heard by the player only.
    M.GAME_WINDOW_SOUNDS = { open = "UIActivateTab", ready = "UISelectListItem" }

    --- A tripped keypad safe's alarm: its own beeper in alarm, rung by the client (Actions.lua)
    --- where the authority says, looped and stopped by hand. Here so the name gate covers it.
    M.ALARM_SOUND = "LugliDMS_SafeAlarm"

    --- Players this near a box hear its outcome and world work sounds (World.lua relays them); FMOD fades each
    --- by its own distance inside that.
    M.SOUND_RELAY_RANGE = 30

    --- The slot's sound(s) for a route on a kind of box, as a list (empty for none).
    function M.routeSounds(routeId, kind, slot)
        local entry = M.ROUTE_SOUNDS[routeId]
        if entry == nil then return {} end
        local v = entry[slot]
        local own = kind ~= nil and entry[kind] or nil
        if type(own) == "table" and own[slot] ~= nil then v = own[slot] end
        if type(v) == "string" then return { v } end
        if type(v) == "table" then return v end
        return {}
    end

    --- The one sound a slot starts with (a begin or a step), or nil.
    function M.routeSound(routeId, kind, slot)
        return M.routeSounds(routeId, kind, slot)[1]
    end

    --- The channel a route's work plays on, "ui" or "world"; nil for no route.
    function M.soundChannel(routeId)
        return M.ROUTE_CHANNEL[routeId]
    end

    --- What a slot of the survivor's own work sounds like, never an answer: what the authority
    --- relays of a world route's work (World.lua).
    function M.workSounds(routeId, kind, slot)
        if type(slot) ~= "string" or not WORK_SLOTS[slot] then return {} end
        return M.routeSounds(routeId, kind, slot)
    end

    --- What the authority's answer sounds like: args is the NET_RESULT (route, outcome).
    function M.outcomeSounds(args, kind)
        if type(args) ~= "table" or type(args.route) ~= "string" then return {} end
        local slot = args.outcome
        if type(slot) ~= "string" or WORK_SLOTS[slot] then return {} end
        return M.routeSounds(args.route, kind, slot)
    end

    --- Every name above, once each, sorted: tools/dms-sounds.sh checks each one resolves.
    function M.allSoundNames()
        local seen, out = {}, {}
        local function add(v)
            if type(v) == "string" and not seen[v] then
                seen[v] = true
                out[#out + 1] = v
            elseif type(v) == "table" then
                for k, w in pairs(v) do
                    if type(k) == "number" then add(w) end
                end
            end
        end
        for _, entry in pairs(M.ROUTE_SOUNDS) do
            for _, v in pairs(entry) do
                if type(v) == "table" and v[1] == nil then
                    for _, w in pairs(v) do add(w) end
                else
                    add(v)
                end
            end
        end
        for _, window in pairs(M.CODE_WINDOW_SOUNDS) do
            for _, v in pairs(window) do add(v) end
        end
        for _, v in pairs(M.GAME_WINDOW_SOUNDS) do add(v) end
        add(M.ALARM_SOUND)
        table.sort(out)
        return out
    end

    --- True for a name this table can play: a relayed sound is played only when it is one.
    local modSounds = nil
    function M.isModSound(name)
        if type(name) ~= "string" then return false end
        if modSounds == nil then
            modSounds = {}
            for _, v in ipairs(M.allSoundNames()) do modSounds[v] = true end
        end
        return modSounds[name] == true
    end
end
