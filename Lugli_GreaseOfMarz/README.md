# Lugli - Grease of Marz

![Lugli - Grease of Marz](art/gm-preview.gif)

Unofficial fixes for the Gunworks and Guns of Marz gun stack on Build 42. Not made by, or
affiliated with, the authors of those mods. Lua and reload animation nodes (AnimSet XML playing
Guns of Marz's own clips), no jar, no `require=`. Build 42.20 and newer.

## What it fixes

| Fix | Turns on when | What it does |
|---|---|---|
| LootIndex | Gunworks (`SWMG`) | Guns of Marz adds its guns to the loot tables through Gunworks' `Distribution.Insert`, which walks every loot table and asks every script item its name on each call. This replaces it with an indexed version that is checked against the original before it installs, and falls back to the original walk if the two ever disagree. |
| ReloadStart | Gunworks and Ultimate Marksman (`UltimateMarksman`) | Ultimate Marksman redefines `ISReloadWeaponAction:start` without calling the previous one, so Gunworks' `onReloadStart` (the reload prop in the off hand) never runs on guns without a magazine. This wraps the final `start` and runs that step only when the chain below did not, so it never runs twice. |
| RunAndReload | Gunworks and Run and Reload (`Run and Reload`) | Gunworks tells a reload's steps apart (opening stroke, round into the chamber, closing stroke) by values it adds to the reload action constructors, and loads a magazine with a chosen ammo type and round limit the same way (Easy Spare Magazine Reload adds one more value there). Run and Reload redefines those constructors in client Lua without calling them, so every step reads as a plain rack or load and the reload rules add strokes again until Gunworks stops them after six: lever, bolt and pump guns rack and reload over and over, and a magazine ignores the ammo type and limit. In multiplayer the server builds each action from the parameters the client's final constructor names, so it runs every stroke as a full rack and throws a live round out. This puts back the constructors Run and Reload replaced, so each action is built and sent to the server as the mods below it define, and applies Run and Reload's flags when the action is created, so reloading on the move still works. Client only: a dedicated server never loads Run and Reload's client Lua. |
| ReloadProp | Gunworks (`SWMG`) | To show a magazine, a shell or a ramrod in the reloading hand, Gunworks creates a real item in the inventory and deletes it when the hand lets go, so for that moment the inventory lists an extra, empty one: an M1911 with one magazine shows two while it ejects or inserts. In multiplayer the server creates it and syncs it to the player, so it stays listed for a round trip. The prop now only hangs in the hand and never enters an inventory: the server shows it to nearby players as before, and tells the reloading player which prop to show in their own hand. In multiplayer Gunworks also asks the server to clear the hand on every tick a gun with a part-state reload profile is held (Guns of Tien's Groza, seen in a test; the SVU, RPK, M249, MDR and SCAR-L run the same code), about 120 requests a second, until the game's limit drops every request after it, reloads included: that sweep now asks only while the server holds a prop, and a reload's own clears are sent as before. If Gunworks changes the functions this replaces, the fix stands down and Gunworks runs as it is. |
| LoadedLoot | Gunworks (`SWMG`) | Guns of Marz rolls a gun's magazine when the gun is created, and the game then loads every gun found as loot, carried by a zombie or placed in a scene. A gun that missed the roll came out loaded with no magazine on its model and none saved, so it looked empty while loaded and ejecting it put nothing in the hand. For a Gunworks gun in that state the gun's own magazine is put on and saved, the way Gunworks' insert leaves it: when you equip it, and when a magazine eject starts. In multiplayer the server, which owns the gun, does it as the equip completes and sends the gun to its owner, so everyone sees the same gun. |
| MagHand | Gunworks and Guns of Marz (`GunsOfMarz`) | Several Guns of Marz reload animations never reach for the magazine, so 28 Guns of Marz and Guns of Tien guns (the Uzi family, TMP, PM-63, Sa vz. 24 and 26, MP7, MP5K, TEC-9, Skorpion, Kiparis, Kedr, Vector, UMP, SCAR, AA-12, SV-98/99, Groza-2, HK416 .22, MAC-10) reloaded with nothing in the off hand and never looked empty. They now play Guns of Marz's own handgun, MP5 or rifle clips through reload nodes of this mod (their racks are unchanged; the Groza-2 and HK416 .22 move to Guns of Marz's FAMAS and AR-15 reloads, and the MAC-10, which Guns of Marz leaves without a reload profile, gets one), so the magazine leaves the gun into the hand and goes back in. Reload times follow the new clip. Where a gun has no hand pose of its own for its magazine, or only one copied from another gun, the magazine in the hand gets one worked out from the gun's own magazine well, so it meets the well as it goes in. Poses an author tuned for a gun are kept. The P90 family and the two-hand Uzi stay as they are: no Guns of Marz clip reaches their wells. |
| Headhunter | Guns of Marz (`GunsOfMarz`) and Undead Survivor (`UndeadSuvivor`) | The Headhunter and Deadly Headhunter rifles take `Base.308Bullets`, `Base.M14Clip` and `Base.308Box`, which Guns of Marz converts into its own items. When the world's sandbox settings convert the .308 round or the M14 magazine, both rifles take Guns of Marz's M14 set instead: `SWMG.762x51_Bullet`, `MarzGuns.762x51Magazine20_M14`, `MarzGuns.762x51_Box`. Decided per world, after the sandbox is loaded and before any item is. A gun reads these from its script when it is created or loaded, so rifles already in a save change too. |
| AttachmentsUI | Gunworks, Guns of Marz and Attachments UI (`AttachmentsUI`) | Attachments UI's workbench works on these guns without a hand-made weapon patch. It lists a slot only when an item script's text names the gun, so the Picatinny rail slots Guns of Tien adds at runtime never showed and the rail could not be fitted: every rail position Gunworks registers for a gun now gets its slot. Guns of Marz and Guns of Tien build their pistols, revolvers and machine pistols sights-down, as vanilla's handguns are, but the workbench only recognises vanilla's, so they showed upside down: for models of those two mods it reads up from the sight and the barrel instead, and frames them at vanilla's handgun zoom. A patch you saved with a vertical flip to turn one of them upright keeps looking the same: that flip is dropped as the patch loads, never from the file. Your other patch settings apply as before. An empty slot whose card line ended at the gun's centre now ends at the gun's own attachment point for it (`rail_left`, `light_left`, `laser_right`, ...), or at the rail the part mounts on. Gunworks bayonets attach only through their own right-click entry, so their slot, which could only say "Blocked", is hidden. So is a slot whose every part is a Gunworks magazine (speed loaders and stripper clips, `CanAttach = ..._AttachAndDetach.IsMagazine`, which always refuses): those go in by reloading. So is a slot none of whose parts can get the mount it needs (Gunworks `RequiredAttachment`) on this gun, through its MountOn, its rail kit or a built-in rail: Guns of Marz lists the CAR-15 for foregrips, but not for the lower rail they need. Guns are centred and sized in the view from a measured box per model (`AttachmentsUIFrames.lua`, `tools/aui-frames.py`); a model whose mesh or muzzle changed since keeps the workbench's own framing. |
| HotBrassCasings | Hot Brass (`HBVCEFb42`), Ammo Maker (`ammomaker`) and Guns of Marz (`GunsOfMarz`) | With Ammo Maker on, Hot Brass drops no casings of its own and leaves every spent round to Ammo Maker, which has no 2 Bore calibre, so the Double Deuce dropped no case at all. For `SWMG.2Bore_Bullet` Hot Brass now drops the casing Guns of Marz maps it to, exactly as it does with Ammo Maker off: when the gun is opened to reload or unload, from the server in multiplayer. Every other round still goes to Ammo Maker, and the moment any gun mod maps 2 Bore to an Ammo Maker calibre through Ammo Maker's public API tables, this steps aside. It reads and changes nothing of Ammo Maker's. |
| VfeModels | Gunworks and Complete Vanilla Firearms Expansion (`ExtendedVanillaWeapons`) | The pack watches the gun in the hand and, whenever its magazine or parts change, sets the model it has for that gun, or for any gun it has none for, the gun's script model. Gunworks picks the model of its guns from their parts: Guns of Tien's MP7, SCAR, Vector and HK416 fold their iron sights under an optic as models of their own. So with the pack active, fitting a sight or reloading put the plain model back, and the Vectors, the SCAR-H and the MP7 kept their sights up through a red dot after every reload. For a gun Gunworks reloads and the pack has no model for, that reset is skipped and the gun keeps the model Gunworks gave it. Guns in the pack's own table are left to it. |

`shared/FastLoading_Gunworks.lua` is the same file Lugli - Fast Loading ships, at the same path,
so with both mods active only one copy runs.

## Multiplayer

The fixes are `shared/` Lua, so they run on the server and on each client; install it on both.
AttachmentsUI is `client/` Lua: the workbench is client-side, and so is VfeModels, like the pack's
model watch. RunAndReload registers only on
clients: Run and Reload's constructors exist only there. ReloadProp needs the server too: there
the server stops creating the prop item, so a client alone still sees the extra item. MagHand
must run everywhere: the server reloads with the profiles it sets, and every machine builds the
same hand poses at boot, so the magazine another player holds shows in the same place.

## Checking that it loaded

The console prints one line at boot:

```
[Lugli/GreaseOfMarz] loaded [build <date> (<files>)], 10 part(s): Headhunter: installed; HotBrassCasings: installed; LoadedLoot: installed; LootIndex: installed; MagHand: installed; ReloadProp: installed; ReloadStart: installed; RunAndReload: installed; AttachmentsUI: installed; VfeModels: installed.
```

Each fix is `installed`, `skipped: <mod> not active`, `tripped: <reason>` (the mod it patches
changed, so the fix stands down silently), or `failed: <reason>`. A tripped or failed fix leaves
the game as it would be without this mod. Two more lines follow at world load:
`[Lugli/GunworksLoot] ... Insert() replaced, self-test passed` and
`[Lugli/GreaseOfMarz] Headhunter: retargeted ...` (or `stock: ...` when the sandbox leaves the
vanilla ammo alone, or `Headhunter: stood down for this session: <reason>` when Guns of Marz or
Undead Survivor changed the items it needs).

## Licence

MIT. No file from Gunworks, Guns of Marz, Guns of Tien, Attachments UI, Ultimate Marksman, Run and
Reload, Undead Survivor, Hot Brass, Ammo Maker or Complete Vanilla Firearms Expansion is included; the fixes reach their code only through what those mods
expose at runtime.
