# Lugli - Dead Man's Stash

Gated scavenging for Project Zomboid **B42**. Some of the dead left something behind: a stash
box tucked into the back corner of an attic, a closet, a storage room or a bedroom, that pays
out a better haul than the containers around it once you get it open. Every way in costs
something: time, noise, tool wear, a key you have to find, or the loot itself.

**On the Workshop:** [Lugli - Dead Man's Stash](https://steamcommunity.com/sharedfiles/filedetails/?id=3842379885).

Work in progress. This build has three stash boxes, the **nailed crate**, the **lockbox** and the
**footlocker**, and two safes, the **dial safe** and the **keypad safe**. Trapped survivor
holdouts follow, played and tuned before they ship.

## Where the boxes are

By default about one building in fourteen hides a stash, a little more often out in the country
and a little less in a crowded city block. A box is never in the open: it sits
against a wall, usually in a corner or beside furniture, away from doors and windows, in a room
the owner kept to themselves. Living rooms, kitchens, halls and bathrooms never hide one. Search
the back rooms. Now and then a lockbox sits on a desk, a dresser, a nightstand, low shelves, a
big table or a counter instead of on the floor, and a crate on a workbench, a tool cabinet, a big
table or a counter. An opened box you carry can be set down on a table too, when nothing
is lying on it. A box only stands where nothing else does, so it never shows through a TV, a
bush or a piece of furniture, and a building any safehouse covers hides none.

The room decides the box, the way the game itself furnishes it. Bedrooms, offices, closets,
locker rooms and the pawn shop stockroom hide a lockbox; gun stores and the army, police and
security rooms a military footlocker, and so do attics and basements, where an old army trunk
gets put away, and out in the country the garage, shed or barn, where it holds hunting and camping
gear; in town, garages, sheds, warehouses and every other back room hide a nailed crate. A
footlocker never turns up in a school, clinic or church.

A box in an army, gun store, police, pawn shop or bunker room is one step richer. A richer box is
also rarer: a room that would hide a Good box keeps it only 40 % of the time, a Rich one 20 %,
so a gun store usually hides an ordinary box. Every box also has its own luck: an Ordinary one
comes out Good about one time in six and Rich one time in twenty, a Good one (every safe starts
Good) comes out Rich about one time in eight, and a keypad safe in a bank vault or a jeweller's
back room is always Rich. Across a map that is about six boxes in ten Ordinary, three Good and one
Rich.

Right-click a box and pick how to open it, or inspect it first: the window shows its quality, a
hint of what it holds, any work already done, and every way in with its tool, time and noise. A
way you cannot take right now stays listed, greyed out, with the reason. Work that takes a while
is heard at that range every few seconds for as long as it lasts.

## The nailed crate

| Way in | Tool | Time | Heard up to | What it costs |
|---|---|---|---|---|
| Pry the lid off | crowbar or pry bar | about 12 s | 8 tiles | tool wear; nothing inside is damaged |
| Pull the nails out | hammer | about 20 s | 6 tiles | slow and wears the hammer; you keep the nails |
| Smash it open | sledgehammer or axe | about 4 s | 12 tiles | fragile things inside break, tools inside lose condition |

## The lockbox

| Way in | Tool | Time | Heard up to | What it costs |
|---|---|---|---|---|
| Unlock it with a key | its own key | about 1 s | silent | finding the key |
| Pick the lock | paperclip or screwdriver | about 15 s | 1 tile | a Burglar, a Locksmith or a reader of a lockpicking magazine; an overset pin can cost the paperclip (below) |
| Force the lid | crowbar or pry bar | about 6 s | 9 tiles | tool wear; a few fragile things inside may break |
| Jimmy the latch | screwdriver | about 30 s | 2 tiles | an Ordinary lockbox only; a better lock is too good to jimmy |

Set every pin and the lock opens, every time. Skill decides how many pins there are: about 6 or 7
for a clumsy novice, 5 for a Burglar starting out, down to 3 for a skilled Locksmith (Nimble, the
Locksmith trait, Dextrous, Lockpicking and a store lockpick all count; a screwdriver or a sturdier
box adds pins). Push a pin past the line during a session and the paperclip is used up once the
session ends, opened or not (a screwdriver survives).

## The footlocker

| Way in | Tool | Time | Heard up to | What it costs |
|---|---|---|---|---|
| Unlock it with a key | its own key | about 1 s | silent | finding the key |
| Cut the padlock | bolt cutters | about 3 s | 3 tiles | tool wear |
| Snap the padlock | crowbar | about 8 s | 10 tiles | Strength 4 or more; tool wear |

Finish the game and the padlock snaps, every time. More Strength makes the game easier.

## The safes

A dial safe hides in about one office, pawn shop or family house in ten; a keypad safe in more
than half the banks, police stations, jewellers, pharmacies and gun stores, in the back room: a
pharmacy's holds its medicine, a gun store's its guns and ammunition. Like the stashes, both turn
up a little more often out in the country and less often in a crowded city. Both take a four-digit code, and you type it yourself: on
the keypad's buttons, or by turning the dial right, left, right, left, each change of direction
setting the number under the mark (drag it, or use the turn buttons, the mouse wheel, the left
and right arrow keys or the d-pad; A and D walk, as they always do). Five wrong codes lock you out for two in-game hours (a dial
for one), and a keypad lockout sets off its alarm. The code window lists the notes you carry for
that safe and the codes you have already tried.

| Way in | Safe | Tool | Time | Heard up to | What it costs |
|---|---|---|---|---|---|
| Type the code | both | none | as soon as you press OK | silent | finding the notes, and the tries |
| Listen to the dial | dial | stethoscope | about 15 s a try | silent | Deaf cannot |
| Drill the lock | both | hand drill | about 2 minutes | 10 tiles | the drill wears every session; ease off before it stays in the red 6 s or it wears once more |
| Torch the door | both | blow torch | about a minute | 6 tiles | Welding 3 or a Welder, propane for the part cut, and some paper, money and food inside burns, less with each Welding level over 3; the rest before the cut that reaches what is inside burns less |
| Hotwire the keypad | keypad | screwdriver and electronics scrap | about 30 s | 2 tiles | Electrical 3 (an Electrician: 1); the scrap is spent, and a wire that sparks sets off the alarm when the session ends, and a lockout if it did not open |
| Put a battery in | keypad | a charged battery | about 3 s | silent | a keypad with no power, from the grid or a generator, takes no code and cannot be hotwired until it has one |

Every session of listening you finish gives you one digit of the code, which the code window
keeps; with two digits found, the next one opens the safe. Nimble, Keen Hearing, a Burglar and a
Locksmith make the game easier, Hard of Hearing harder. Keen Hearing also listens in three
quarters of the time, Hard of Hearing in twice the time. Finishing a hotwire opens the keypad
every time; Electrical makes it easier. Drilling and torching keep their progress when you put them down; typing, listening
and hotwiring start over.

You play the work in a game window (see Playing the work below).

Tools cool gradually. When the drill turns red, the work rests by itself until the bit has cooled,
then goes on. The torch
rests by itself between two cuts, before the cut that reaches what is inside, with its flame out,
while the head of the seam cools from cherry to dark. Ease off or Stop rests it by hand: Resume
takes it up again, and the rest ends by itself once the drill bit is cold (about 5 s from red) or
the seam has fully cooled (4 s). A short rest leaves the bit warm, so the red comes back sooner,
and every second of a torch's rest lowers what burns inside. Putting the work down cools a tool the
same way, so taking it up after 2 s keeps most of its heat and after 10 s none. A torch spends
propane only for the part of the seam it cut.

## Playing the work

Every way in except typing a code is played in a game window, in a few short rounds. In each
round you take the tool on the picture and do one plain thing with it: hold it in a band, follow
a line, let go on a mark. Between rounds your survivor works on alone and the bar fills. The line
at the top says what to do now, the tool you can take has a ring on it, and the first time you
play each way a faint hand shows you how. It shows again if you leave a round untouched for a few
seconds. Played right, each way takes about the time given above. Every game is animated, and the
tools sound the way you use them: the drill's sound follows how fast you crank, and the torch
burns, flame and sound, only while you hold it.

With the mouse, press on the tool and drag it. On the keyboard, the arrow keys move a pointer and
Space holds the tool. On a controller, the left stick moves it and A holds. A few ways are played
with a tap or a hold instead (forcing, jimmying, cutting, smashing, pulling nails), and the bar at
the bottom of the window says which. Esc, B or Stop work stops the work; on the drill and the
torch, Backspace or LB rests it. While the window is up your survivor stays where they are, and
being attacked stops the work.

| Way in | A round |
|---|---|
| Pick the lock (and a locked door) | the pins set in the lock's own order. Lift a pin: the one that binds is stiff and ticks, so let it go on the gold line. A loose pin is the wrong one: lifted to the line, the pins you set fall. Pins already found loose are marked. A harder lock has more pins |
| Pry the lid | pull the crowbar down into the green and hold it there while the nails give. Past the green the board cracks |
| Force the lid | heave the bar down past the mark and back up, again and again. Stop too long and the lid springs back |
| Snap the padlock | push the swinging bar the way it swings, once a swing, out to the marks. Against the swing it kicks back |
| Pull the nails | rock the hammer back to draw the nail. At a red mark it binds: let go and wait for it to give, then pull on |
| Jimmy the latch | the gap opens and closes by itself. Push the blade in while it shows green; into a red gap it skids |
| Cut the padlock | squeeze the top handle down. Where it stiffens, keep pushing until it crunches through; ease off and the jaws slip |
| Smash it open | draw the sledge back and let go in the green. Too soft and it bounces off, too hard and it misses the hasp |
| Listen to the dial | turn the dial clockwise. The meter rises near a contact: let go on the click. Turned past it, the round starts again |
| Hotwire the keypad | slide the probe along the wires. The meter's needle peaks on the live one: hold still there to splice it. Splice a dead wire and it sparks |
| Torch the door | take the torch and it lights; let go and it goes out. Hold the flame still at the end of the cut until the steel glows, then follow the chalk line. Off the line it gouges the door |
| Drill the lock | the soft steel drills by itself. On each hard layer, turn the wheel's knob round, keeping the needle in the green. Too fast and the bit skates |
| Put a battery in | drag the dead battery out of the compartment, then the new one in, its + end to the + mark |
| Use the key | push the key in until it stops, then drag down to turn it. If it sticks, work it up and back to free it first |

Getting a round wrong is not a loss. The window says what went wrong, and after a moment you try
that round again. It costs a little time and counts against how well you played. Clear every
round and the way in works, every time: there is no dice roll after the game. Two mistakes cost
something when the session ends, opened or put down: a pin pushed too far uses up a paperclip or
a handmade lockpick (a store lockpick wears one condition), and a wire that sparks while
hotwiring sets off the alarm. What playing well buys, at its best:

| Way in | At best |
|---|---|
| Pick, snap, listen, hotwire | nothing more: finishing is enough |
| Pry, force, pull nails | the last of the noise 30 % quieter, and half the chance of wearing the tool |
| Jimmy the latch | the last of the noise 30 % quieter |
| Smash | played nearly perfectly, what is inside takes one level less damage, never under Light |
| Smash, cut, snap, drill | half the chance of wearing the tool (a drill left red still wears) |
| Pull nails | one more nail saved |
| Torch | half the burn chance inside, on top of letting the seam cool |

The skills and traits that make a way faster also make its rounds easier: fewer of
them, wider bands and more time to act. Strength helps prying, forcing, smashing and snapping;
Carpentry and the Carpenter pulling nails; Dextrous prying, pulling nails, picking and jimmying,
and All Thumbs makes the same ones harder; a Locksmith picking and jimmying; Nimble, Lockpicking
and a store lockpick picking; Nimble, a Burglar and a Locksmith listening; Welding and the Welder
torching; Electrical hotwiring. Picking with a screwdriver is harder than with a pick or a
paperclip, and a better box is harder to pick, snap, listen to or hotwire. Keen Hearing hears the
dial's contact sooner and over a wider window, Hard of Hearing later and over a narrower one.
Drilling, cutting, the key and the battery play the same for everyone. A way your survivor cannot
take is never offered, so a Deaf survivor still cannot listen to a dial.

In multiplayer the server bounds what a played job can earn, so a modified client gets no more
than perfect play and never finishes faster than a quick hand could. Stopping keeps what you
already played, except listening to a dial, hotwiring a keypad and putting a battery in, which
start over; in multiplayer a job left untouched for a long while is put down for you, keeping
what it had.

## Keys

Every lockbox and footlocker has its own key, and no other key opens it. The dead man left it in
another container of the same building, in another room than the box's when he could, and in a
desk, side table, dresser, wardrobe or counter before anything else. A building with no container
at all leaves it to the first zombie killed within 15 tiles of the building, who carries it. The
key works from your main inventory or a key ring, like a door key; not from inside a bag, and a
key left in a bag is said to be there. The box's window says whether you carry a stash key, and if
not, that its key is somewhere close.

A safe's code is on the owner's notes instead: a crumpled note, a torn page, an old notepad, named
for the safe they are about. Each says something plain about the code ("The last number is 2, and
the first and third numbers are the same."), and none gives it away: one note leaves at least a
hundred codes, two leave 3 to 10, few enough to try. The first and third are hidden like a key, in
another room of the building; the second is on the owner, the first zombie killed near the
building. Read one the vanilla way, Read Note; nobody can write on them.

## Skills and traits

- **Strength** makes prying, forcing and smashing faster (Strength 5 is the baseline), and decides
  whether you can snap a padlock and how easy its game is.
- **Carpentry** and the Carpenter profession make pulling nails faster, and a Carpenter salvages
  every nail.
- **Dextrous** hands are quicker and **All Thumbs** slower at prying, pulling nails, picking and
  jimmying.
- A **Burglar** pries and forces more quietly, and picks stash locks and locked doors in the world
  (house, double and garage doors) with a paperclip or a screwdriver, quietly and without breaking
  them; a pin pushed too far bends the paperclip.
- **Locksmith** is the mod's own trait (cost 4), for any occupation: it picks what a Burglar picks,
  picks and jimmies in 80 % of the time, has fewer pins to set, and listens to a dial better than a
  Burglar does. Burglar and Locksmith exclude each other.
- A **lockpicking magazine** teaches anyone to pick stash locks and doors as a Burglar does, without
  the Locksmith's speed. With Neat Lockpicking on, its Lockpicking Magazine does it; without it, this
  mod's *Magazine: Picking Locks* turns up in bookstores, libraries and on living room shelves.
- **Keen Hearing**, **Hard of Hearing**, **Burglar** and **Locksmith** change how well you listen to a dial
  (the two hearing traits also how fast, and how early and over how wide a window you hear its
  contact while you turn it); a **Deaf** survivor cannot. An **Illiterate** survivor
  cannot read a safe's notes.
- An **Electrician** hotwires a keypad at Electrical 1 instead of 3; a **Welder** torches a safe
  without the Welding skill and burns half as much of what is inside.
- Prying, forcing and snapping train Strength, pulling nails trains Carpentry, picking and
  listening train Nimble, hotwiring trains Electrical, torching trains Welding.

Put the work down halfway and the box stays half opened. A sledge used the vanilla way destroys
the box and leaves what was inside on the floor, at brute-force damage. An opened box shows its
lid off, so you can tell from across the room that someone got there first.

A sealed box cannot be picked up or scrapped, and its haul is rolled once: a sealed box is never
refilled. Once opened and emptied, a box opened through its lock (key, pick, pry, claw, force, cut,
snap, code, listening or hotwire) can be picked up and placed as ordinary storage, a safe weighing
25 and needing a hammer. Where it stands, on the floor or on furniture, the rotate tool turns it
even with items inside. One drilled, torched or smashed open is too wrecked to move or turn.
Any opened box, wrecked or not, can be taken apart with Disassemble, as vanilla furniture of its
material is (a hammer for the wooden crate and footlocker, a blow torch and welding mask for the
metal lockbox and safes), or cleared away with a sledgehammer.
With loot respawn on, an opened box refills like any other container in its room.

## What is inside

Each roll draws from the lists below, so a box can hold any of them and none is promised.

| Box | Can hold |
|---|---|
| Nailed crate | what its room stores: tools, carpentry and metalwork, mechanics, farming, camping gear; medicine in a pharmacy or clinic storeroom; canned and dry food in a grocery or produce storeroom (never fresh produce, which would rot) |
| Lockbox | a handgun and its ammunition, medicine, jewellery, smokes and a little cash |
| Footlocker | an army locker's kit, camping and survival gear, ammunition; in an army storeroom or surplus store the army's guns, ammunition, medical kit and electronics; in a gun store or a police storeroom guns, plenty of ammunition and body armour |
| Pawn shop (lockbox or crate in its back room) | a mixed haul: a handgun, ammunition, gold and silver jewellery |
| Dial safe | a handgun, ammunition, medicine or jewellery |
| Keypad safe | at a police station its guns, ammunition and evidence; at a gun store its guns and plenty of ammunition; at a pharmacy its medicine; in a bank or a jeweller's, a handgun and its ammunition, medicine, gold and jewellery |

A better box rolls more often: one, two or three rolls at Ordinary, Good and Rich. Gems and cash
are worth little on their own; gold, silver and jewellery melt down at a forge. A box is never
filled past what it holds. Each kind of box has its own icon in the loot window, unless another mod
already gave that container one.

The haul follows the server's own loot settings: it is rolled the way vanilla rolls any container,
so per-category loot rarity, the item removal list, the loot rolls multiplier and loot decay over
time all apply. A category set to None never shows up in a box.

## Sandbox options

| Option | Default | What it does |
|---|---|---|
| Stash boxes | on | off: no new box is hidden; boxes already in the world can still be opened |
| Stash chance (%) | 7 | out of every hundred buildings, how many hide a box: up to 1.5 times as often out in the country, down to under half as often in a crowded city block, the same overall; 100 is every building; each building is judged once. A richer box is rarer still: a room that would hide one keeps it only 40 % of the time |
| Stash boxes per building | 2 | a building hides one, and one more per 1,000 tiles of floor plan, up to this; one per room |
| Payout rolls | 0 | a box rolls one loot list per step of quality (1, 2, 3); each point adds that many again |
| Brute force damage | Normal | Off, Light, Normal, Heavy. Only Smash it open, Force the lid and a sledgehammer damage what is inside; forcing does so at Light unless this is Off |
| Noise multiplier | 1 | every way in, while the work goes on (every 4 s) and when it ends, and a picked door; 0 is silent; a safe's alarm is not scaled |
| Time multiplier | 1 | scales every way in, and a picked door |
| Safe chance (%) | 10 | out of every hundred offices, pawn shops and big houses, how many hide a dial safe, judged apart from the stash boxes; at most one per building |
| Vault safe chance (%) | 60 | out of every hundred banks, police stations, jewelry stores, pharmacies and gun stores, how many keep a keypad safe; more often in the country, less in a crowded city |
| Safe code tries | 5 | wrong codes a safe takes before it locks you out |
| Safe lockout (hours) | 2 | in-game hours a keypad refuses every code after too many wrong ones; a dial locks for half as long; never under one in-game minute, even at 0 |
| Safe alarm | on | a keypad lockout or a wire sparked while hotwiring sets off a loud alarm |
| Clues per safe | 2 | notes with a hint to the code, 0 to 3; two together leave 3 to 10 codes to try, and no set gives the whole code |
| Debug log | off | a console line for every box hidden and opened |

## Multiplayer

Everything is decided by the server: where the boxes are, the keys, the haul, and whether a way
in was really finished. How well a round went is your game's word, so a modified client can skip
the cost of a mistake (a bent paperclip, a hotwire's alarm), never the time the work takes. A modified client can ask for anything and
still gets only what its survivor could do. Two survivors cannot work the same box at once. A box
in someone else's safehouse opens only where the game would let you loot its containers (the
server's safehouse loot option, or a safehouse war), and its locked doors only in a safehouse war.

Admins (anyone allowed to spawn items; in single player, a game run in debug mode) can set a box or safe down anywhere from the right-click
menu. Under Admin in any sealed box's menu they can fill it with a copy of what is in the bag in
their hand, see the list of what it will pay out, put it back on its own loot, take its key or
hear its code, and remove a box an admin set down. The box stays sealed until someone gets it open the usual way, then
holds exactly those items. Each item comes out new, so wear, uses left and what a bag inside the
bag holds are not copied.

On a server, an admin can also type it in chat, and `/dms help` lists the commands there: `/dms crate` sets a
crate down on the square in front of them, and `/dms dialsafe 10450 9800 0` sets a dial safe at
those coordinates (the floor can be left out). The kinds are `crate`, `lockbox`, `footlocker`,
`dialsafe` and `keypadsafe`. The square has to be loaded, so pick one near a player. Anyone else
who types `/dms` is told it is for admins, and nothing is sent.

## Compatibility

Build 42.20 and newer. Before 42.22 the game has no ladders, so only stairs lead to an upper floor's
box. Requires [NeatUI Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3508537032),
which draws the inspect window, the same framework Lugli Power Grid uses. Load order does not
matter. The boxes are the mod's own tiles, so no map or loot mod changes where they can go. A
proximity-loot mod or crafting from nearby containers sees a sealed box as empty, because its
haul does not exist until it is opened. Added to an existing save, boxes appear in buildings
the first time you come near them.

With [Neat Lockpicking](https://steamcommunity.com/sharedfiles/filedetails/?id=3783535220), its
lockpicks pick stash locks and locked doors, tried before a paperclip: a pin pushed too far uses up a
handmade lockpick and wears a store one down one condition. A store lockpick and each Lockpicking
level make the lock easier (fewer pins), and every lock picked trains Lockpicking. A Locksmith learns Neat's
lockpick recipe, so Neat's own lockpicking opens to it as to a Burglar. Neat's Lockpicking Magazine
teaches picking here too, so this mod adds no magazine of its own while Neat is on.

Fully compatible with [Project Viewpoint](https://steamcommunity.com/sharedfiles/filedetails/?id=3809306528).

[Nick's Moveable Workstations](https://steamcommunity.com/sharedfiles/filedetails/?id=3782735637) 1.1.0
passes 3 of build 42.22's 4 placement arguments, so with it on, any piece of furniture set down,
a carried stash box included, comes out with no sprite. This mod mends that call in either load
order, and that mod's own station repair still runs.

Map mods tested in game, boxes placed in their own buildings: Raven Creek, Fort Waterfront, Fort
Benning, Nellis Air Force Base, Dirkerdam Integrated, Real USA, Atlas Underground, Maplewood,
Big Bear Lake, Constown, Greenleaf, Rabbit Hash, Louisville Shipping Port, ValuTech Amusement
Park, West Point Military Tugboat, The Walking Dead Prison and Spencer Estate. Bunker 42 loads cleanly
but its storerooms are packed wall to wall, so no box finds a spot there. Rooms a map mod misnames
(`stroge`, `polistorage`, `gunshop` and the like) hide boxes as the room they stand for. Other
map mods work the same way when their rooms carry vanilla names, but are untested.

## Checking that it loaded

The console prints one line when the world starts. It opens with `[Lugli/DeadMansStash] loaded [build `,
then the date the mod was built, where it is running, and every part with its state:
`installed`, `skipped` with the reason, or `failed` with the error.
