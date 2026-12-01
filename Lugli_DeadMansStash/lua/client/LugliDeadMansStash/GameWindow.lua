--[[
    GameWindow
    The window a route's rounds are played in (Rounds.lua), the frame every minigame shares: the
    title, a goal line saying what to do now, the picture, a dot for each round and its count,
    the work's bar, a status line that names what went wrong (shouted over the picture too, in a
    word or two), the controls for the device in hand, and the buttons. It is the same frame as Power Grid's mini-games, and Neat's look.

    BOUND TO ITS ACTION. ISLugliDMSRouteAction opens it through WorkPanel.lua's workOpen and
    closes it on stop and perform; it only reads the action's game and hands the input on. It is
    centred on its survivor's view and sized to the picture: 800 x 400 art pixels at the font's
    scale, up to 1.25, never more than 0.9 of the screen's width or 0.6 of its height.

    IT TAKES THE CONTROLS while it is up, as a game window must: the survivor is held still
    (setBlockMovement, the previous value put back on every close), the mouse is captured while a
    tool is held so a drag that leaves the window never reaches the world, the arrows, Space,
    Backspace and Esc are kept from the game (isKeyConsumed), and a controller is handed the
    window. Esc, B or the Stop button stop the work, its progress kept. Danger stops it too.

    THE INPUT IS ONE POINTER (Rounds.roundMouse, roundNudge): the mouse, or the arrows and Space,
    or the left stick and A, whichever was used last; the controls bar shows that device's. While
    a tool is held the device holding it keeps it, so a mouse nudged beside a held A never lets
    go. The keyboard and mouse are the first player's alone, as vanilla's (ISCharacterScreen,
    ISMoveableInfoWindow): a splitscreen controller player's window never reads them.

    A GHOST HAND plays the round over the real picture (Rounds.roundCopy, roundAutoStep): the
    first time a kind is played, until its tool is first taken, and again whenever a round has
    waited GHOST_IDLE_MS untouched. Any input hides it. The kinds seen are kept in the profile
    (SEEN_FILE), so a player is shown each game once, not every time.
]]

require "ISUI/ISPanelJoypad"
require "LugliDeadMansStash/Core"
require "LugliDeadMansStash/Gates"
require "LugliDeadMansStash/Rounds"
require "LugliDeadMansStash/Neat"

LugliDeadMansStash = LugliDeadMansStash or {}

do
    local M = LugliDeadMansStash
    local N = M.neat
    local PART = "GameWindow"

    --- Each round kind's picture: { draw = fn(win, g, x, y, s), tools = fn(win, g, x, y, s, a) },
    --- x, y the picture's top left on the window and s the art pixel's size; tools draws only what
    --- the hand moves, for the ghost. Filled by Scene<Kind>.lua.
    M.ROUND_SCENES = M.ROUND_SCENES or {}

    -- Long enough idle that a player reading the picture is not interrupted; a loop long enough
    -- for the slower hand to finish what it shows, and a rest between loops to see how it ended.
    M.GHOST_IDLE_MS = 5000
    local GHOST_LOOP_S, GHOST_PAUSE_S = 9, 1.2
    local FLASH_MS, SHAKE_MS, SHAKE_PX = 450, 260, 6
    -- How long a fail stays named into the redeal, and its shout's fades.
    local REASON_SHOWN_S, SHOUT_IN_S, SHOUT_OUT_S = 2.5, 0.12, 0.6
    -- The shout's font: the largest the game has, a size over the title's.
    local SHOUT_FONT = UIFont.Large or N.TITLE_FONT
    local MOUSE_MOVED_PX = 3
    local STICK_DEAD = 0.25
    M.SEEN_FILE = "LugliDeadMansStash_seen.ini"

    -- The work's clock (Gates.workNowMs): a pause holds the ghost's idle wait and the flashes too.
    local function nowMs() return M.workNowMs() end

    -- ---- the kinds a player has been shown ------------------------------------------------------

    local seen = nil
    local function loadSeen()
        if seen ~= nil then return seen end
        seen = {}
        if getFileReader == nil then return seen end
        local ok, reader = pcall(getFileReader, M.SEEN_FILE, false)
        if not ok or reader == nil then return seen end
        local line = reader:readLine()
        while line ~= nil do
            local kind = string.match(line, "^(%S+)$")
            if kind ~= nil then seen[kind] = true end
            line = reader:readLine()
        end
        reader:close()
        return seen
    end

    local function markSeen(kind)
        local s = loadSeen()
        if s[kind] then return end
        s[kind] = true
        if getFileWriter == nil then return end
        local ok, writer = pcall(getFileWriter, M.SEEN_FILE, true, false)
        if not ok or writer == nil then return end
        for k in pairs(s) do writer:write(k .. "\n") end
        writer:close()
    end
    M.addTeardown(PART, function() seen = nil end)

    -- ---- the controller -------------------------------------------------------------------------

    local function padOf(playerNum)
        if JoypadState == nil or JoypadState.players == nil then return nil end
        local pad = JoypadState.players[(playerNum or 0) + 1]
        if pad == nil or pad.id == nil then return nil end
        return pad
    end

    local function padAxis(pad)
        if pad == nil or getJoypadMovementAxisX == nil then return 0, 0 end
        local okX, x = pcall(getJoypadMovementAxisX, pad.id)
        local okY, y = pcall(getJoypadMovementAxisY, pad.id)
        x, y = okX and M.finite(x) or 0, okY and M.finite(y) or 0
        if math.sqrt(x * x + y * y) < STICK_DEAD then return 0, 0 end
        return x, y
    end

    local KEYS = { up = { "KEY_UP", 200 }, down = { "KEY_DOWN", 208 }, left = { "KEY_LEFT", 203 },
                   right = { "KEY_RIGHT", 205 }, space = { "KEY_SPACE", 57 }, esc = { "KEY_ESCAPE", 1 },
                   back = { "KEY_BACK", 14 } }
    local function code(name)
        local k = KEYS[name]
        return Keyboard ~= nil and Keyboard[k[1]] or k[2]
    end
    local function keyDown(name)
        if isKeyDown == nil then return false end
        local ok, down = pcall(isKeyDown, code(name))
        return ok and down == true
    end

    -- ---- the window ---------------------------------------------------------------------------

    LugliDMSGameWindow = ISPanelJoypad:derive("LugliDMSGameWindow")
    local W = LugliDMSGameWindow

    --- The words for `key`, with its English for when a language has not caught up.
    local function T(key, english) return M.T("Tooltip_LugliDMS_Game_" .. key, english) end

    -- What each kind asks, as it waits and as the tool is held.
    M.ROUND_GOALS = {
        pry = { ready = "Grab the end of the crowbar and pull it down into the green.",
                play = "Keep the bar in the green while the nails give. Past it, the board cracks." },
        snap = { ready = "Grab the crowbar's handle and lever it all the way over to one side.",
                 lever = "Lever it all the way to the lit stop. Ease in: yank it and the bar slips off.",
                 hold = "Hold it firm against the stop while the shackle bends, then lever it back." },
        pick = { ready = "Press and hold a pin to lift it. The one that binds goes stiff and ticks.",
                 lift = "Keep holding while the pick lifts it. Stiff and ticking means this is the one.",
                 loose = "Loose: not this one. Let go and try another pin.",
                 stiff = "This one binds. Keep holding and let go when the gold line turns green.",
                 release = "On the line! Let go now." },
        battery = { out = "Drag the dead battery out of its compartment.",
                    seat = "Drag the new battery into the compartment, its + end to the + mark." },
        key = { push = "Drag the key into the lock until it stops.",
                turn = "Keep hold and drag down to turn it, to the green.",
                stuck = "It sticks. Drag it up and down to free it, then turn. Do not force it." },
        cut = { ready = "Grab the top handle of the cutters and squeeze it down to the bottom one.",
                close = "Squeeze on down. Where the jaws meet the shackle, it stiffens.",
                crunch = "Keep pushing while it crunches through. Ease off and the jaws slip." },
        drill = { ready = "A hard layer. Grab the knob on the drill's wheel and turn it round, clockwise.",
                  play = "Keep the needle in the green until the layer is through. Too fast and the bit skates." },
        torch = { ready = "Grab the torch by its flame, where the bright line starts.",
                  heat = "Hold the flame still on the line until the steel glows.",
                  cut = "Now follow the chalk line. Off the line, the flame gouges the door." },
        manipulate = { listen = "Your ear to the door, listening for the lock.",
                       ready = "Grab the dial's grip and turn it clockwise, slowly.",
                       play = "Turn on slowly. The trace grows as the number nears.",
                       release = "Click! Let go now, on this number." },
        jimmy = { ready = "Push the screwdriver into the gap while it shows green, wider than the blade.",
                  wait = "Red: the gap is narrower than the blade. Wait for green.",
                  push = "Green: push the blade in, all the way up to the latch." },
        claw = { ready = "Grab the hammer on the lit nail and rock it back.",
                 pull = "Rock it back to draw the nail. Where it sticks, pull slow and steady.",
                 bind = "It sticks. Keep a steady pull and watch the strain gauge.",
                 ease = "Too much strain: ease off or let go before the board splits." },
        force = { ready = "Grab the crowbar's handle and heave it down past the white mark.",
                  heave = "Down past the mark, back up, again. Keep heaving or the lid springs back.",
                  spring = "You paused: the lid is springing back. Heave again now." },
        smash = { ready = "Grab the sledge's handle and drag it back up, into the green.",
                  draw = "Let go in the green. Short of it, it bounces off; past it, it misses.",
                  swing = "It swings down onto the hasp." },
        bypass = { ready = "Grab the probe and slide it along the wires. Watch the meter.",
                   probe = "The needle peaks in the green on the live wire. Slide on until it does.",
                   splice = "Hold still to splice. Not in the green? Slide off before it sparks." },
    }
    -- Why the work waits, by route, while it rests by itself.
    M.ROUND_RESTING = {
        drill = "The drill is red hot. It cools a moment, then the work goes on.",
        torch = "Near the contents. The steel cools a moment so nothing inside burns.",
    }
    -- What the survivor's hands do in a round's work, by kind, as the picture shows it.
    M.ROUND_WORKING = {
        pry = "Your survivor works the crowbar, easing the nail free.",
        snap = "Your survivor rocks the crowbar, bending the shackle.",
        pick = "Your survivor rakes the pick, keeping the pin set.",
        battery = "Your survivor works the battery in its compartment.",
        key = "Your survivor works the key in the lock.",
        cut = "Your survivor works the bolt cutters on the shackle.",
        drill = "Your survivor keeps the drill turning through the steel.",
        torch = "Your survivor keeps the flame on the cut.",
        manipulate = "Your survivor turns the dial slowly, listening.",
        jimmy = "Your survivor works the blade in against the latch.",
        claw = "Your survivor rocks the hammer, drawing the nail.",
        force = "Your survivor heaves on the crowbar, bending the lid.",
        smash = "Your survivor taps away with the sledge.",
        bypass = "Your survivor twists the splice tight.",
    }
    -- What went wrong, by Rounds' g.reason.
    M.ROUND_REASONS = {
        pry_crack = "Too far: the board cracked. Stay in the green.",
        snap_yank = "Yanked into the stop: the bar slipped off the shackle. Ease it in.",
        pick_over = "Held too long: it jammed past the line, the set pins dropped. Let go as it turns green.",
        key_forced = "Forced it while it stuck: it jammed. Free it first, then turn.",
        cut_slipped = "You eased off mid-cut: the jaws slipped. Keep pushing until it gives.",
        drill_fast = "Too fast on the hard layer: the bit skated. Keep the needle in the green.",
        torch_off = "Off the line: the flame gouged the door. Keep it on the chalk.",
        torch_fast = "Ran ahead of the flame: it skipped off cold steel. Let the cut keep up.",
        dial_past = "Turned past the contact: it was lost. Let go on the click.",
        jimmy_skid = "Too narrow: the blade skidded. Wait for green.",
        claw_split = "Yanked it: the board split. Ease off when the gauge turns red.",
        force_sprang = "You stopped heaving: the lid sprang back. Keep heaving.",
        smash_soft = "Too soft: it bounced off. Draw it back into the green.",
        smash_hard = "Too hard: you missed the hasp. Let go before the red.",
        bypass_dead = "That wire is dead: it sparked. Splice only where the needle peaks.",
    }
    -- The same, in a word or two, shown big over the picture.
    M.ROUND_SHOUTS = {
        pry_crack = "Too far", snap_yank = "Too fast", pick_over = "Too high", key_forced = "Too hard",
        cut_slipped = "Eased off", drill_fast = "Too fast", torch_off = "Off the line", torch_fast = "Too fast",
        dial_past = "Too far", jimmy_skid = "Too narrow", claw_split = "Too hard", force_sprang = "Too slow",
        smash_soft = "Too soft", smash_hard = "Too hard", bypass_dead = "Dead wire",
    }
    -- A round's name in the count under the picture ("Nail 2 of 4"); a game of one round shows none.
    M.ROUND_NOUNS = { pry = "Nail %1 of %2", snap = "Crack %1 of %2", pick = "Pin %1 of %2", battery = "Step %1 of %2",
                      cut = "Bite %1 of %2",
                      drill = "Layer %1 of %2", torch = "Seam %1 of %2", manipulate = "Contact %1 of %2",
                      jimmy = "Notch %1 of %2",
                      claw = "Nail %1 of %2", force = "Bend %1 of %2", smash = "Blow %1 of %2",
                      bypass = "Wire %1 of %2" }
    -- The kinds a press or a push of the stick plays on its own (Rounds' nudge): their controls say
    -- what a tap does instead of holding and moving, and the arrow key that taps too.
    M.ROUND_TAPS = { cut = { tap = "Hold to squeeze", flick = "Push down to squeeze", key = "Down" },
                     force = { tap = "Tap to heave", flick = "Flick down to heave", key = "Down" },
                     jimmy = { tap = "Tap to push in", flick = "Flick up to push in", key = "Up" },
                     smash = { tap = "Hold, let go in the green", flick = "Hold down, let go in the green", key = "Down" } }
    -- The kinds whose button held moves the tool by itself (Rounds' nudge), the stick idle: their
    -- controls say what the hold does.
    M.ROUND_HOLDS = { claw = "Hold to pull the nail" }
    -- The kinds a held press plays where it lands, nothing dragged: what the mouse's controls say.
    M.ROUND_PRESSES = { pick = "Hold a pin, let go on the line" }

    function W:new(action)
        local player = action.character
        local playerNum = 0
        pcall(function() playerNum = player:getPlayerNum() end)
        local m = N.metrics()
        local fh, u = m.fh, m.u
        local sl, st, sw, sh = 0, 0, getCore():getScreenWidth(), getCore():getScreenHeight()
        pcall(function()
            sl, st = getPlayerScreenLeft(playerNum), getPlayerScreenTop(playerNum)
            sw, sh = getPlayerScreenWidth(playerNum), getPlayerScreenHeight(playerNum)
        end)
        local pad = m.pad
        -- The rows around the picture, top to bottom; the picture takes what the screen leaves.
        local inset = u(4)
        local hintH = math.max(m.btnH - u(4), fh + u(4))
        local above = m.head + pad + fh * 2 + m.gap + inset
        local below = inset + m.gap + u(4) + fh + m.gap + u(12) + m.gap + fh * 2 + m.gap + hintH + m.gap
            + m.btnH + pad
        local s = math.min(fh / 19, 1.25, (sw * 0.9 - pad * 2) / M.CANVAS_W, sh * 0.6 / M.CANVAS_H,
            (sh * 0.95 - above - below) / M.CANVAS_H)
        local sceneW, sceneH = math.floor(M.CANVAS_W * s), math.floor(M.CANVAS_H * s)
        local width = math.min(math.max(sceneW + pad * 2, fh * 22), sw)
        local o = ISPanelJoypad.new(self, 0, 0, width, 10)
        o.action, o.player, o.playerNum, o.m = action, player, playerNum, m
        o.s, o.sceneW, o.sceneH = s, sceneW, sceneH
        o.textW = width - pad * 2
        o.sceneX = math.floor((width - sceneW) / 2)
        o.inset = inset
        o.goalY = m.head + pad
        o.sceneY = above
        local y = o.sceneY + sceneH + inset + m.gap + u(4)
        o.dotsY, o.dot = y, math.max(u(10), math.floor(fh * 0.6))
        y = y + fh + m.gap
        o.barY, o.barH = y, u(12)
        y = y + o.barH + m.gap
        o.statusY = y
        y = y + fh * 2 + m.gap
        o.hintsY, o.hintH = y, hintH
        y = y + o.hintH + m.gap
        o.btnY = y
        o:setHeight(y + m.btnH + pad)
        o:setX(sl + math.floor((sw - width) / 2))
        o:setY(st + math.max(0, math.floor((sh - o.height) / 2)))
        o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
        o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
        o.moveWithMouse = false
        o.hasKeyboard = playerNum == 0
        o.device = (padOf(playerNum) ~= nil or not o.hasKeyboard) and "pad" or "mouse"
        o.inputAt = nowMs()
        o.flash = nil
        return o
    end

    function W:createChildren()
        ISPanelJoypad.createChildren(self)
        local m = self.m
        self.stopBtn = LugliDMSButton:new(m.pad, self.btnY, 1, m.btnH, "", self, W.onStop)
        self.stopBtn:initialise()
        self:addChild(self.stopBtn)
        if M.WORK_CHOICES ~= nil and M.WORK_CHOICES[self.action.routeId] ~= nil then
            self.restBtn = LugliDMSButton:new(m.pad, self.btnY, 1, m.btnH, "", self, W.onRest)
            self.restBtn:initialise()
            self:addChild(self.restBtn)
        end
        self.closeBtn = N.closeButton(self.width, m.head, self, W.onStop)
        self.closeBtn:initialise()
        self:addChild(self.closeBtn)
        self:fitButtons()
    end

    --- Size the buttons to their labels whenever one changes: Stop's names the device's key, the
    --- rest's its choice and the controller's LB. Stop keeps the right corner and its whole label
    --- first; the rest button takes what is left beside it, cut with an ellipsis past that.
    function W:fitButtons()
        local stop = self:stopLabel()
        local rest = nil
        if self.restBtn ~= nil then
            rest = type(M.workChoiceText) == "function" and M.workChoiceText(self.action) or ""
        end
        local kept = self.buttonsFit
        if kept ~= nil and kept.stop == stop and kept.rest == rest and kept.w == self.width then return end
        self.buttonsFit = { stop = stop, rest = rest, w = self.width }
        local m = self.m
        local room = self.width - m.pad * 2
        local stopW = N.fitButton(self.stopBtn, stop, room, m.btnPad)
        self.stopBtn:setX(self.width - m.pad - stopW)
        if self.restBtn ~= nil then
            N.fitButton(self.restBtn, rest, room - stopW - m.gap, m.btnPad)
            self.restBtn:setX(m.pad)
        end
    end

    function W:stopLabel()
        local word = T("Stop", "Stop work")
        if self.device == "pad" then return word .. " (B)" end
        return word .. " (Esc)"
    end

    -- ---- what it holds ------------------------------------------------------------------------

    --- Hold the survivor still while the window is up; the value before comes back on close.
    function W:hold()
        if self.holding then return end
        local ok, before = pcall(function() return self.player:isBlockMovement() == true end)
        self.wasBlocked = ok and before == true
        self.holding = true
        pcall(function() self.player:setBlockMovement(true) end)
    end

    function W:letGo()
        if not self.holding then return end
        self.holding = false
        pcall(function() self.player:setBlockMovement(self.wasBlocked == true) end)
    end

    function W:show()
        self:initialise()
        self:instantiate()
        self:addToUIManager()
        self:setVisible(true)
        self:setWantKeyEvents(true)
        self:hold()
        N.sound(M.GAME_WINDOW_SOUNDS.open)
        if padOf(self.playerNum) ~= nil then pcall(setJoypadFocus, self.playerNum, self) end
    end

    --- Off the screen and every hold given back. Safe to call twice.
    function W:close()
        if self.shut then return end
        self.shut = true
        self.mouseHeld = false
        pcall(function() self:setCapture(false) end)
        self:letGo()
        if padOf(self.playerNum) ~= nil then pcall(setJoypadFocus, self.playerNum, nil) end
        self:setVisible(false)
        self:removeFromUIManager()
    end

    function W:onStop()
        if self.action ~= nil and self.action.workOn then
            pcall(function() self.action:forceStop() end)
        end
        self:close()
    end

    function W:onRest()
        if type(M.workChoose) == "function" then M.workChoose(self.action) end
    end

    -- ---- input --------------------------------------------------------------------------------

    --- Is the tool held by the device that took it: its button down, or its stick or arrows pushed.
    function W:toolHeld()
        local g = self.action ~= nil and self.action.workGame or nil
        if g == nil or g.grab == nil then return false end
        if self.device == "mouse" then return self.mouseHeld == true end
        if self.device == "keys" then
            return keyDown("space") or keyDown("up") or keyDown("down") or keyDown("left") or keyDown("right")
        end
        local sx, sy = padAxis(padOf(self.playerNum))
        return self.padHeld == true or sx ~= 0 or sy ~= 0
    end

    --- Input from `device`: it becomes the window's, unless it is not this player's or another
    --- device holds the tool. False when refused.
    function W:touched(device)
        if device ~= "pad" and not self.hasKeyboard then return false end
        if device ~= self.device and self:toolHeld() then return false end
        self.device = device
        self.inputAt = nowMs()
        self.ghost = nil
        return true
    end

    --- Is (x, y) of the window on the picture.
    function W:onScene(x, y)
        return x >= self.sceneX and x < self.sceneX + self.sceneW and y >= self.sceneY and y < self.sceneY + self.sceneH
    end

    function W:onMouseDown(x, y)
        if self:onScene(x, y) then
            if not self:touched("mouse") then return true end
            self.mouseHeld = true
            self:setCapture(true)
            return true
        end
        return ISPanelJoypad.onMouseDown(self, x, y)
    end

    function W:releaseMouse()
        if not self.mouseHeld then return false end
        self.mouseHeld = false
        -- The 3D view's own capture (Neat.followView) stays.
        self:setCapture(self.lugliDMSCaptured == true)
        return true
    end

    function W:onMouseUp(x, y)
        if self:releaseMouse() then return true end
        return ISPanelJoypad.onMouseUp(self, x, y)
    end

    function W:onMouseUpOutside(x, y)
        if self:releaseMouse() then return true end
        return ISPanelJoypad.onMouseUpOutside(self, x, y)
    end

    --- The wheel would zoom the map under the window.
    function W:onMouseWheel(del)
        return true
    end

    local function keyName(key)
        for name in pairs(KEYS) do if key == code(name) then return name end end
        return nil
    end

    function W:isKeyConsumed(key)
        return self.hasKeyboard and keyName(key) ~= nil
    end

    --- On the release, as PowerGrid's window: the engine raises OnKeyPressed (the pause menu) on
    --- a key's release (GameKeyboard.update), so a window shut on the press would let Esc's
    --- release through to open the menu.
    function W:onKeyRelease(key)
        if not self.hasKeyboard or self.shut then return end
        local name = keyName(key)
        if name == "esc" then
            self:onStop()
        elseif name == "back" then
            self:onRest()
        end
    end

    function W:onJoypadDown(button)
        if Joypad == nil then return end
        if button == Joypad.BButton then
            self:onStop()
        elseif button == Joypad.LBumper then
            self:onRest()
        else
            -- A is held from its press to its release (JoyPadSetup sends both to the focus): there
            -- is no engine call that polls a pad's A.
            if button == Joypad.AButton then self.padHeld = true end
            self:touched("pad")
        end
    end

    function W:onJoypadButtonReleased(button)
        if Joypad ~= nil and button == Joypad.AButton then self.padHeld = false end
    end

    --- The picture's art pixel under screen pixel (x, y).
    function W:artAt(x, y)
        return (x - self:getAbsoluteX() - self.sceneX) / self.s, (y - self:getAbsoluteY() - self.sceneY) / self.s
    end

    --- One tick's input handed to the game: the device used last moves the pointer.
    function W:feed(g, dt)
        if g == nil then return end
        local pad = padOf(self.playerNum)
        local mx, my = getMouseX(), getMouseY()
        if self.lastMouse ~= nil and (math.abs(mx - self.lastMouse[1]) + math.abs(my - self.lastMouse[2]) > MOUSE_MOVED_PX) then
            self:touched("mouse")
        end
        self.lastMouse = { mx, my }
        local sx, sy = padAxis(pad)
        -- A pad plugged in after the window opened, its focus free, is handed the window. A release
        -- sent while another element had the focus never reaches us, so A counts as let go.
        if pad ~= nil and pad.focus == nil then pcall(setJoypadFocus, self.playerNum, self) end
        if pad == nil or pad.focus ~= self then self.padHeld = false end
        local aDown = self.padHeld == true
        if sx ~= 0 or sy ~= 0 then self:touched("pad") end
        local kx = (keyDown("right") and 1 or 0) - (keyDown("left") and 1 or 0)
        local ky = (keyDown("down") and 1 or 0) - (keyDown("up") and 1 or 0)
        local space = keyDown("space")
        if kx ~= 0 or ky ~= 0 or space then self:touched("keys") end
        -- A hitch moves the hand as far as the step it stands for (Rounds.roundStep), never further.
        dt = math.min(math.max(0, M.finite(dt) or 0), M.ROUND_HITCH)
        local step = M.roundNudgePace(g) * dt
        if self.device == "pad" then
            M.roundNudge(g, sx * step, sy * step, aDown, dt)
        elseif self.device == "keys" then
            local n = (kx ~= 0 and ky ~= 0) and 0.7071 or 1
            M.roundNudge(g, kx * step * n, ky * step * n, space, dt)
        else
            local ax, ay = self:artAt(mx, my)
            M.roundMouse(g, ax, ay, self.mouseHeld == true)
        end
        if g.grab ~= nil then markSeen(g.kind) end
    end

    -- ---- feedback -------------------------------------------------------------------------------

    --- A round cleared or failed: the frame flashes, and a fail shakes the picture.
    function W:flashFor(name)
        if name == "good" or name == "slip" then self.flash = { name = name, at = nowMs() } end
        if name == "miss" then self.miss = { at = nowMs() } end
        if name == "ready" then N.sound(M.GAME_WINDOW_SOUNDS.ready) end
    end

    function W:shakeOffset()
        local f = self.flash
        if f == nil or f.name ~= "slip" then return 0 end
        local age = nowMs() - f.at
        if age >= SHAKE_MS then return 0 end
        local side = (math.floor(age / 40) % 2 == 0) and 1 or -1
        return side * math.floor(SHAKE_PX * self.s * (1 - age / SHAKE_MS) + 0.5)
    end

    -- ---- the ghost ----------------------------------------------------------------------------

    function W:ghostWanted(g)
        if g == nil or g.grab ~= nil or g.finished or (g.phase ~= "ready" and g.phase ~= "play") then return false end
        if not loadSeen()[g.kind] then return true end
        return nowMs() - self.inputAt >= M.GHOST_IDLE_MS
    end

    function W:ghostStep(g, dt)
        if not self:ghostWanted(g) then
            self.ghost = nil
            return
        end
        local gh = self.ghost
        if gh == nil or gh.t > GHOST_LOOP_S or (gh.copy.phase ~= "ready" and gh.copy.phase ~= "play") then
            if gh ~= nil and gh.pause == nil then gh.pause = 0 end
            if gh ~= nil and gh.pause ~= nil and gh.pause < GHOST_PAUSE_S then
                gh.pause = gh.pause + dt
                return
            end
            local copy = M.roundCopy(g)
            local h = M.roundActive(copy)
            local x, y = M.roundGripOf(h)
            copy.px, copy.py, copy.down, copy.events = x + 70, y + 60, false, {}
            self.ghost = { copy = copy, t = 0 }
            return
        end
        gh.t = gh.t + dt
        M.roundDemoStep(gh.copy, dt)
        M.roundStep(gh.copy, dt)
        gh.copy.events = {}
    end

    -- ---- drawing --------------------------------------------------------------------------------

    --- Each line's wrap is kept by its place (the goal's, the status') until its text or the width
    --- changes; past `maxLines` (2) its last line ends in an ellipsis.
    function W:drawLines(text, y, c, maxLines)
        self.wrapped = self.wrapped or {}
        local kept = self.wrapped[y]
        maxLines = maxLines or 2
        if kept == nil or kept.text ~= text or kept.w ~= self.textW or kept.max ~= maxLines then
            kept = { text = text, w = self.textW, max = maxLines, lines = N.wrapCut(text, self.textW, N.FONT, maxLines) }
            self.wrapped[y] = kept
        end
        local lines = kept.lines
        for i = 1, #lines do
            self:drawText(lines[i], self.m.pad, y + (i - 1) * self.m.fh, c.r, c.g, c.b, 1, N.FONT)
        end
    end

    --- The fail's shout, centred high on the picture on a dark pill: fixed in place, unshaken, so
    --- only its alpha changes from frame to frame.
    function W:drawShout(g)
        local reason, a = self:failShown(g)
        if reason == nil or a <= 0 then return end
        local tm, u = getTextManager(), self.m.u
        local th = tm:getFontHeight(SHOUT_FONT)
        local fitW = self.sceneW - th * 3
        local kept = self.shoutFit
        if kept == nil or kept.reason ~= reason or kept.w ~= fitW then
            local text = N.fit(T("Shout_" .. reason, M.ROUND_SHOUTS[reason] or reason), fitW, SHOUT_FONT)
            kept = { reason = reason, w = fitW, text = text, tw = tm:MeasureStringX(SHOUT_FONT, text) }
            self.shoutFit = kept
        end
        local text, tw = kept.text, kept.tw
        local w, h = tw + th * 2, th + u(12)
        local x = self.sceneX + math.floor((self.sceneW - w) / 2)
        local y = self.sceneY + math.floor(self.sceneH * 0.1)
        local c = N.bad
        N.fillPill(self, x, y, w, h, 0.85 * a, N.INNER_TINT, N.INNER_TINT, N.INNER_TINT)
        N.pill(self, x, y, w, h, a, c.r, c.g, c.b)
        self:drawText(text, x + math.floor((w - tw) / 2), y + math.floor((h - th) / 2), c.r, c.g, c.b, a, SHOUT_FONT)
    end

    --- A rest running stands the scene still, so a pill over its middle says the tool is cooling,
    --- its bar filling until the work goes on by itself.
    function W:drawCooling(v)
        if v == nil or not v.resting or v.restShare == nil then return end
        local tm, u = getTextManager(), self.m.u
        local text = T("Cooling", "Cooling down")
        local th, tw = tm:getFontHeight(N.FONT), tm:MeasureStringX(N.FONT, text)
        local barH = u(6)
        local h = th + barH + u(18)
        local w = math.max(tw, u(140)) + h
        local x = self.sceneX + math.floor((self.sceneW - w) / 2)
        local y = self.sceneY + math.floor((self.sceneH - h) / 2)
        local c = N.accent
        N.fillPill(self, x, y, w, h, 0.85, N.INNER_TINT, N.INNER_TINT, N.INNER_TINT)
        N.pill(self, x, y, w, h, 1, c.r, c.g, c.b)
        self:drawText(text, x + math.floor((w - tw) / 2), y + u(7), N.text.r, N.text.g, N.text.b, 1, N.FONT)
        N.progress(self, x + math.floor(h / 2), y + u(11) + th, w - h, barH, v.restShare, c)
    end

    function W:ring(x, y, d, c, a)
        N.draw(self, "Work/Ripple", math.floor(x - d / 2), math.floor(y - d / 2), d, d, a, c.r, c.g, c.b)
    end

    function W:goalText(g)
        local goals = M.ROUND_GOALS[g.kind] or {}
        if g.finished then return T("Done", "Done.") end
        if self.action.workRestMs ~= nil then
            if self.action.workAutoRest and M.ROUND_RESTING[g.kind] ~= nil then
                return T("Resting_" .. g.kind, M.ROUND_RESTING[g.kind])
            end
            return T("Resting", "Resting. The work waits.")
        end
        if g.phase == "work" then return T("Working_" .. g.kind, M.ROUND_WORKING[g.kind] or "") end
        if g.phase == "fail" then return T("Again", "Try again.") end
        local goal = M.roundGoal(g)
        return T("Goal_" .. g.kind .. "_" .. goal, goals[goal] or "")
    end

    --- The fail named now, and how much of its shout shows (0 to 1): through the fail's hold, fading
    --- in from its first frame, and REASON_SHOWN_S into the redeal while the hands are off, fading
    --- out at its end. On the round's clocks alone, so the picture's own clock never moves it.
    function W:failShown(g)
        if g.reason ~= nil then
            return g.reason, math.max(0, math.min(1, (M.ROUND_FAIL_HOLD - (g.failLeft or 0)) / SHOUT_IN_S))
        end
        local since = g.roundT - (g.lastAt or 0)
        if g.phase == "ready" and g.lastReason ~= nil and since < REASON_SHOWN_S then
            return g.lastReason, math.min(1, (REASON_SHOWN_S - since) / SHOUT_OUT_S)
        end
        return nil, 0
    end

    function W:statusText(g)
        local reason = self:failShown(g)
        if reason ~= nil then return T("Fail_" .. reason, M.ROUND_REASONS[reason] or reason), N.bad end
        if g.phase == "work" then return T("Clean", "Clean."), N.good end
        if g.phase == "ready" and g.grab == nil then return T("YourTurn", "Your turn."), N.accent end
        return nil
    end

    --- Nothing left for the hand: the game is over, or its last round is in its work.
    function W:handsDone(g)
        return g.finished or (g.phase == "work" and g.index >= g.rounds)
    end

    local function hintRowsOf(self)
        local rest = self.restBtn ~= nil
        local g = self.action.workGame
        if g ~= nil and self:handsDone(g) then
            if self.device == "pad" then
                local r = { { pad = "BButton", key = "B", label = T("Stop", "Stop work"), keep = true } }
                if rest then r[#r + 1] = { pad = "LBumper", key = "LB", label = T("Hint_Rest", "Rest") } end
                return r
            end
            local r = { { key = "Esc", label = T("Stop", "Stop work"), keep = true } }
            if rest and self.device == "keys" then r[#r + 1] = { key = "Bksp", label = T("Hint_Rest", "Rest") } end
            return r
        end
        local taps = g ~= nil and M.ROUND_TAPS[g.kind] or nil
        if taps ~= nil and self.device ~= "mouse" then
            local tap = T("Hint_Tap_" .. g.kind, taps.tap)
            if self.device == "pad" then
                return { { pad = "AButton", key = "A", label = tap },
                         { key = T("Hint_Stick", "Left stick"), label = T("Hint_Flick_" .. g.kind, taps.flick) },
                         { pad = "BButton", key = "B", label = T("Stop", "Stop work"), keep = true } }
            end
            return { { key = "Space / " .. T("Hint_" .. taps.key .. "Key", taps.key), label = tap },
                     { key = "Esc", label = T("Stop", "Stop work"), keep = true } }
        end
        local hold = g ~= nil and M.ROUND_HOLDS[g.kind] or nil
        if hold ~= nil and self.device ~= "mouse" then
            local label = T("Hint_Hold_" .. g.kind, hold)
            if self.device == "pad" then
                return { { pad = "AButton", key = "A", label = label },
                         { pad = "BButton", key = "B", label = T("Stop", "Stop work"), keep = true } }
            end
            return { { key = "Space", label = label }, { key = "Esc", label = T("Stop", "Stop work"), keep = true } }
        end
        if self.device == "pad" then
            local r = { { pad = "AButton", key = "A", label = T("Hint_Hold", "Hold the tool") },
                        { key = T("Hint_Stick", "Left stick"), label = T("Hint_Move", "Move it") },
                        { pad = "BButton", key = "B", label = T("Stop", "Stop work"), keep = true } }
            if rest then r[#r + 1] = { pad = "LBumper", key = "LB", label = T("Hint_Rest", "Rest") } end
            return r
        elseif self.device == "keys" then
            local r = { { key = "Space", label = T("Hint_Hold", "Hold the tool") },
                        { key = T("Hint_Arrows", "Arrows"), label = T("Hint_Move", "Move it") },
                        { key = "Esc", label = T("Stop", "Stop work"), keep = true } }
            if rest then r[#r + 1] = { key = "Bksp", label = T("Hint_Rest", "Rest") } end
            return r
        end
        local press = g ~= nil and M.ROUND_PRESSES[g.kind] or nil
        local grab = press ~= nil and T("Hint_Press_" .. g.kind, press) or T("Hint_Grab", "Press on the tool and drag it")
        return { { mouse = "Mouse_Left", label = grab },
                 { key = "Esc", label = T("Stop", "Stop work"), keep = true } }
    end

    --- The rows are kept until what they follow changes: the device, the game's kind, the hands
    --- done, the rest button.
    function W:hintRows()
        local g = self.action.workGame
        local kind = g ~= nil and g.kind or nil
        local done = g ~= nil and self:handsDone(g) or false
        local rest = self.restBtn ~= nil
        local kept = self.hintsKept
        if kept == nil or kept.device ~= self.device or kept.kind ~= kind or kept.done ~= done or kept.rest ~= rest then
            kept = { device = self.device, kind = kind, done = done, rest = rest, rows = hintRowsOf(self) }
            self.hintsKept = kept
        end
        return kept.rows
    end

    function W:prerender()
        local action, g = self.action, self.action.workGame
        local m, s = self.m, self.s
        N.followView(self, true)
        N.window(self, 0, 0, self.width, self.height, m.head)
        local title = M.T("Tooltip_LugliDMS_Work_" .. tostring(action.routeId), "")
        N.title(self, N.fitTitle(title, self.width - m.pad * 2 - m.head), m.pad, m.head)
        if g == nil then return end
        self:drawLines(self:goalText(g), self.goalY, N.text)

        local dx = self:shakeOffset()
        local sx, sy = self.sceneX + dx, self.sceneY
        N.inner(self, self.sceneX - self.inset, sy - self.inset, self.sceneW + self.inset * 2,
            self.sceneH + self.inset * 2, 0.8)
        local scene = M.ROUND_SCENES[g.kind]
        N.crop(self, self.sceneX, sy, self.sceneW, self.sceneH, function()
            if scene ~= nil then scene.draw(self, g, sx, sy, s) end
            local now = nowMs()
            -- The tool waiting to be taken: a ring that breathes on its grip.
            if not g.finished and (g.phase == "ready" or g.phase == "play") then
                local held = nil
                for _, h in ipairs(g.handles) do if h.held then held = h end end
                local k = 0.5 + 0.5 * math.sin(now / 180)
                if held ~= nil then
                    local hx, hy = M.roundGripOf(held)
                    self:ring(sx + hx * s, sy + hy * s, (held.r or 36) * 2.1 * s, N.text, 0.35)
                else
                    local lit = M.roundLit(g)
                    -- Several tools side by side (a lock's pins): one lit ring, on the tool nearest
                    -- the pointer, its size clearing the next; the others a faint grey one.
                    local size = #lit > 1 and 2.0 or 2.6
                    local near, nearD = nil, math.huge
                    for _, h in ipairs(lit) do
                        local hx, hy = M.roundGripOf(h)
                        local dd = (hx - g.px) ^ 2 + (hy - g.py) ^ 2
                        if dd < nearD then near, nearD = h, dd end
                    end
                    for _, h in ipairs(lit) do
                        local hx, hy = M.roundGripOf(h)
                        local d = (h.r or 36) * size * s
                        if h == near then
                            self:ring(sx + hx * s, sy + hy * s, d * (0.9 + 0.15 * k), N.accent, 0.55 + 0.4 * k)
                        else
                            self:ring(sx + hx * s, sy + hy * s, d * 0.9, N.textDim, 0.2)
                        end
                    end
                end
            end
            if self.miss ~= nil and now - self.miss.at < FLASH_MS then
                self:ring(sx + g.px * s, sy + g.py * s, 60 * s, N.bad, 1 - (now - self.miss.at) / FLASH_MS)
            end
            -- The ghost: its tool faint, its hand at its pointer.
            local gh = self.ghost
            if gh ~= nil and scene ~= nil and scene.tools ~= nil then
                scene.tools(self, gh.copy, sx, sy, s, 0.4)
                -- 1.6 times a controls bar's mouse, from its own larger art.
                local mw = N.size("Hint/Mouse")
                local hw, hh = N.size("Hint/Mouse_Ghost")
                local k = 1.6 * s * mw / hw
                N.draw(self, "Hint/Mouse_Ghost", math.floor(sx + gh.copy.px * s), math.floor(sy + gh.copy.py * s),
                    math.floor(hw * k), math.floor(hh * k), gh.copy.down and 0.95 or 0.6)
            end
            -- Keys and pads move a pointer of their own: show it, but not over the survivor's own work.
            if self.device ~= "mouse" and not g.finished and g.phase ~= "work" then
                self:ring(sx + g.px * s, sy + g.py * s, 26 * s, N.text, 0.8)
            end
        end)
        local f = self.flash
        if f ~= nil and nowMs() - f.at < FLASH_MS then
            local c = f.name == "good" and N.good or N.bad
            local a = 1 - (nowMs() - f.at) / FLASH_MS
            for i = 0, 2 do
                self:drawRectBorder(self.sceneX - self.inset + i, sy - self.inset + i,
                    self.sceneW + (self.inset - i) * 2, self.sceneH + (self.inset - i) * 2, a, c.r, c.g, c.b)
            end
        end
        self:drawShout(g)
        local done = action.workShown or (type(M.workView) == "function" and M.workView(action) or nil)
        self:drawCooling(done)

        -- A dot a round: green clean, a red ring a round that failed, the one now in the accent.
        local total = g.before + g.rounds
        local x = m.pad
        for i = 1, total > 1 and total or 0 do
            local at = i - g.before
            local mark = at >= 1 and g.marks[at] or (at < 1 and "clean" or nil)
            local c, filled, failed = N.line, false, false
            if mark == "clean" then
                c, filled = N.good, true
            elseif mark == "failed" and (at < g.index or g.phase == "work") then
                c, filled, failed = N.bad, true, true
            end
            if at == g.index and not g.finished and g.phase ~= "work" then c, filled, failed = N.accent, true, false end
            local py = self.dotsY + math.floor((m.fh - self.dot) / 2)
            if failed then
                N.pipRing(self, x, py, self.dot, c)
            else
                N.pip(self, x, py, self.dot, filled, c)
            end
            x = x + self.dot + m.u(6)
        end
        if total > 1 then
            local shown, key = math.min(total, g.before + g.index), "Tooltip_LugliDMS_Game_Count_" .. g.kind
            local noun = M.Tf(key, M.ROUND_NOUNS[g.kind] or "%1 of %2", shown, total)
            self:drawText(noun, x + m.u(6), self.dotsY, N.textDim.r, N.textDim.g, N.textDim.b, 1, N.FONT)
        end

        N.progress(self, m.pad, self.barY, self.width - m.pad * 2, self.barH,
            done ~= nil and done.progress or M.roundShare(g), (g.finished or g.phase == "work") and N.good or N.accent)

        local text, c = self:statusText(g)
        if text ~= nil then self:drawLines(text, self.statusY, c) end
        N.hints(self, self:hintRows(), m.pad, self.hintsY, self.hintH, self.width - m.pad * 2)
        self:fitButtons()
        if self.restBtn ~= nil then
            local v = done
            self.restBtn:setEnable(v ~= nil and (v.canRest or v.resting))
            self.restBtn:setVisible(v ~= nil and (v.canRest or v.resting or v.offer))
        end
    end

    -- ---- the action's hooks (WorkPanel.lua) ----------------------------------------------------

    --- Open the window for `action`, whose game is already dealt.
    function M.gameWindowOpen(action)
        if action.gameWindow ~= nil then return action.gameWindow end
        local win = W:new(action)
        win:show()
        action.gameWindow = win
        return win
    end

    --- The tick's input, the ghost and the flashes; the game itself is stepped by the caller.
    function M.gameWindowFeed(action, dt)
        local win = action.gameWindow
        local g = action.workGame
        if win == nil or g == nil then return end
        if action.workRestMs ~= nil then
            M.roundLetGo(g)
        else
            win:feed(g, dt)
        end
        win:ghostStep(g, dt)
    end

    function M.gameWindowFlash(action, name)
        local win = action.gameWindow
        if win ~= nil then win:flashFor(name) end
    end

    function M.gameWindowClose(action)
        local win = action.gameWindow
        action.gameWindow = nil
        if win ~= nil then win:close() end
    end

    M.status(PART, true)
end
