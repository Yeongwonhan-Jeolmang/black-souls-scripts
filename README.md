# black-souls-scripts

Ruby (RGSS3) scripts for **BLACK SOULS** that make the game easier or completely effortless: God Mode, One-Hit Kill, enemies that never chase you, escapes that never fail, keeping your souls when you die, killing without gaining Sin, endless flasks and items, free weapon upgrades, a world map, an arrow that leads you anywhere, labels on every exit, arrows over missed chests, a message backlog, enemy HP numbers, trackers for quests, fairy tales, bosses and endings, an item giver, a soul editor, and resting and bonfire travel from anywhere.

- **42 scripts**, each works **on its own** in any combination.
- An optional **Mod Menu** (press **M**) to switch every mod and its options in-game.
- **Hotkeys** that work with or without the menu.

> Made for the first **BLACK SOULS**, the Steam version in English (RPG Maker VX Ace). Other versions, and BLACK SOULS II, use different scripts, events and switches, so don't use the ready-made pack on them.

---

## Contents

- [Installing](#installing)
- [Hotkeys](#hotkeys)
- [Mod Menu](#mod-menu)
- [Scripts](#scripts)
- [Configuring without the menu](#configuring-without-the-menu)
- [The Eclipse](#the-eclipse)
- [Tests](#tests)
- [Troubleshooting](#troubleshooting)
- [License](#license)

---

## Installing

There are two ways. The quick one needs no editor and installs every mod at once; the other lets you pick which mods you want.

### First: unpack the game

The game keeps its data in **`Game.rgss3a`**, and while that file is in the folder the game reads it and ignores any loose `Data` folder. If you haven't unpacked it yet:

1. Make a copy of the whole game folder and work on the copy.
2. Unpack `Game.rgss3a` with [RPGMakerDecrypter](https://github.com/uuksu/RPGMakerDecrypter), so `Data` and `Graphics` sit next to `Game.exe`.
3. Move `Game.rgss3a` out of the folder.

**Then back up `Data/Scripts.rvdata2`**, so you can undo everything by copying it back.

### Quick: the whole pack

1. Download [`Scripts.rvdata2`](Scripts.rvdata2) from this repository.
2. Copy it into the game's `Data` folder, replacing the file there.
3. Start the game from `Game.exe`.

**God Mode starts switched on.** Press **F7** to turn it off, or **M** for the Mod Menu.

### Pick your own: the editor

You need the **RPG Maker VX Ace** editor and a `Game.rvproj2` in the game folder. If there isn't one, make a text file with that name containing only `RPGVXAce 1.00`, then double-click it.

1. Open the **Script Editor** (F11 in the editor).
2. Scroll to the bottom of the list on the left. For each script you want:
   - right-click **Main** → **Insert**,
   - give the new slot a name (e.g. `God Mode`),
   - open the matching file from [`scripts/`](scripts) and paste its whole contents into the slot.
3. If you use [`ModMenu.rb`](scripts/ModMenu.rb), make it the **last** slot, directly above **Main**.
4. Click **OK**, save the project (Ctrl+S), and start the game from `Game.exe`.

Order doesn't matter for the other scripts.

### Uninstalling

Restore your backed-up `Scripts.rvdata2`, or delete a script's slot in the Script Editor.
Mod settings are saved in `ModToggles.dat` in the game folder; delete it to reset every setting.

---

## Hotkeys

| Key | Without Shift | With Shift |
|---|---|---|
| **F3** | Item Giver | Sin & Quest Tracker |
| **F4** | Stealth Mode on/off | Fairy Tale Tracker |
| **F6** | Chest Finder | — |
| **F7** | God Mode on/off | Ending Tracker |
| **F8** | One-Hit Kill on/off | Boss Tracker |
| **F11** | Bonfire Teleport | Soul Editor |
| **N** | World Map | — |
| **R** | Route Finder | — |
| **L** | Message Backlog | — |
| **E** | Remote Ezwald | — |
| **B** | Shop Anywhere | — |
| **T** | Loadouts: next set | Loadouts: list |
| **I** | Enemy Weaknesses (in battle) | — |
| **M** | Mod Menu | — |
| **Alt+Enter** or **F5** | Borderless Fullscreen | — |

- A hotkey only works if its script is installed.
- God Mode, One-Hit Kill and Stealth Mode show a short on/off banner.
- Enemy Weaknesses works in battle, while you choose what to do. The other screens open on the map, but not during cutscenes or conversations. The Message Backlog does open during conversations.
- The Mod Menu's **Hotkeys** setting turns all of these off except **M**, if you'd rather use only the menu.

---

## Mod Menu

[`ModMenu.rb`](scripts/ModMenu.rb) adds one screen for every mod.

| Key | Action |
|---|---|
| Enter | Switch the selected mod on/off, or open a tool |
| → or Shift | Open that mod's options (mods marked **›**) |
| Q / W (or Page Up / Page Down) | Other group: All, Cheats, Story, Battle, Map, Tools, Presets |
| Esc | Back / close |

**Presets** switch many mods at once:

| Preset | What it does |
|---|---|
| Normal | How the mods start: no cheats and no Story mods, everything else on |
| Plain game | Every mod off that can be switched |
| Story mods | Normal, with the Story mods on |
| Cheats | Normal, with all the cheats and Story mods on |
| My preset 1 and 2 | Your own: Enter saves what's on now, and later brings it back. → to save over it or empty it |
| Undo | Back to how it was before the last preset |

They leave options, No H-Scenes, Borderless Fullscreen and the hotkeys as they are.

- A mod whose script is missing shows greyed out as **not installed**, and selecting it does nothing.
- Settings are saved in `ModToggles.dat`, so they're the same in every save file and survive restarts.
- With the menu installed, **Keep Souls, Always Escape, No Sin, Infinite Flasks, Infinite Items, Free Upgrades and all the Story scripts except Kill Confirm and Choice Notes start off** until you switch them on. Without the menu they're on as soon as they're installed.

---

## Scripts

### Cheats

| Script | What it does | Menu options |
|---|---|---|
| [God Mode](scripts/GodMode.rb) · F7 | No damage, debuffs or harmful statuses for your party, summons included. Every death in this game comes from losing a battle, so you can't die while it's on, and anything the game only shows after a lost battle won't happen. | Block MP damage · Block TP damage · On/off banner |
| [One-Hit Kill](scripts/OneHitKill.rb) · F8 | Your attacks defeat enemies in one hit. Bosses still play their phase changes and last words first, so a boss with a second form takes a hit per form. | Never miss · On/off banner |
| [Keep Souls](scripts/KeepSouls.rb) | You don't drop your souls when you die. Souls you dropped earlier stay where they are, so you can still collect them. | — |
| [Always Escape](scripts/AlwaysEscape.rb) | Escaping from a battle always works. Fights where the game doesn't let you run (bosses, story fights) stay as they are. | — |
| [No H-Scenes](scripts/NoHScenes.rb) | Skips every H-scene and removes the choices that lead to one. Works on any save, whatever you answered to the "carnal acts" question. The story still goes on: covenants and giving souls count as usual. The "Rape" choice has its own setting: hidden completely, greyed out so it can't be picked, or off, which leaves it as the game has it (the scene is still skipped). Your save isn't changed. | Remove choices · "Rape" choice: Hidden / Greyed out / Off · Skip bathing |
| [No Sin](scripts/NoSin.rb) | Killing NPCs, cruel choices and everything else that adds a Sin no longer does. You still get the souls and items, and the NPC is still gone. Sins you already have stay. | Soul of Sinner works: that item still adds a Sin (on by default) |
| [Infinite Flasks](scripts/InfiniteFlasks.rb) | Herb Flasks and Herb Flasks M never run out, up to the number a bonfire gives you. | Only refill after battle: flasks are used up as normal, but you get them all back after each battle |
| [Infinite Items](scripts/InfiniteItems.rb) | Using an item doesn't use it up: herbs, bombs, throwing items, Homeward Bonedust and so on. Items the story takes from you, or that you sell or trade, still go. | Souls and boosts too: also souls, permanent stat boosts and spell scrolls (off by default, because one soul would then be endless souls) |
| [Free Upgrades](scripts/FreeUpgrades.rb) | Rops reinforces weapons without ore. He still says what he needs; just answer Yes. | — |

### Story

| Script | What it does | Menu options |
|---|---|---|
| [No Hunters](scripts/NoHunters.rb) | However many Sins you have, Lindamea (the Black Knight), Miranda and Hein leave you alone. Lindamea and Miranda still appear, but stand still: face them and press Enter to fight, so Miranda can still be recruited. Hein only fights if you choose to kill him. | Lindamea · Miranda · Hein |
| [No Deadlines](scripts/NoDeadlines.rb) | Elma, Jeanne and Catherine can still be recruited after the 4th princess, Goose after the 4th major boss, and Victoria after the Knight in Armor or an early trip to Fort Ivern. Also brings back Victoria, or one who has already turned into a beast, if you haven't killed them. Killing them and certain choices still lose them. | — |
| [Loyal Companions](scripts/LoyalCompanions.rb) | Jeanne and Catherine don't leave you at 10 Sins, and Goose stays after she's robbed you, also if you forgive her. The choices that lock Goose up still do. It can't bring back someone who already left, so switch it on first. | — |
| [Peaceful Covenants](scripts/PeacefulCovenants.rb) | Snow White accepts your covenant with the other princesses alive: just tell her you've killed them. | — |
| [Skeleton Key](scripts/SkeletonKey.rb) | Doors that need a Master Key open without one, and keys are never used up. | — |
| [Keep Levelling](scripts/KeepLevelling.rb) | Once the Prayer Master is dead, every bonfire also offers "Level Up", at the usual price. | Always at bonfires: also while he's alive |
| [Keep Everything](scripts/KeepEverything.rb) | Starting the next cycle doesn't take your fairy tales, key items and special rings, and the tales on the shelves come back to your bag. Leaf's Ring and Breadcrumbs are still taken, because they'd change the story. Switch it on before you start the cycle. | Fairy tales · Key items · Rings |
| [Kill Confirm](scripts/KillConfirm.rb) | Picking "Kill" in a conversation asks "Are you sure?" first, starting on No. | — |
| [Choice Notes](scripts/ChoiceNotes.rb) | Shows what the choice under the cursor does before you pick it: Sins, souls and items, someone who joins you or is lost, fights, and endings it locks you out of. Read from the game's own events and your save, up to the next choice. Contains spoilers. | Endings · No spoilers (only costs, Sins and fights) |

### Exploring

| Script | What it does | Menu options |
|---|---|---|
| [Stealth Mode](scripts/StealthMode.rb) · F4 | Enemies on the map never notice you, run at you or follow you, the Black Knight and Miranda included, and they can't start a fight by moving into you. Walking into one yourself still starts the fight. No step limit. Bosses and scripted ambushes aren't affected, and sneaking past the One Who Observes still takes real Unseen Powder. | No enemy bumps · See-through look · On/off banner |
| [Chest Finder](scripts/ChestFinder.rb) · F6 | Bouncing arrows over every unopened chest (gold) and glowing pickup (blue) on the map you're in, and a counter of how many are left with the distance to the nearest. Mimics get a red arrow. F6 opens a list of every zone and what's still there. With Route Finder installed, press Enter on "Nearest one I'm missing" and it leads you there, or press Enter on a zone for the nearest one in that zone. | Arrows on the map · Counter · Nearest one · Warn about Mimics |
| [World Map](scripts/WorldMap.rb) · N | The whole game on one map, with a marker where you are, every exit, and the chests and pickups you still need; the ones you've taken are ticked off. Press Enter on an area to see it up close, drawn from your game's own graphics, and Enter there to have the Route Finder lead you to it. The areas of endings C and D stay hidden until you're in them. | Chests and pickups · Ending areas (spoilers) |
| [Route Finder](scripts/RouteFinder.rb) · R | Pick a zone, bonfire or boss and a green arrow leads you there, exit by exit. It knows which doors are open in your save; if the way is closed it says where and what's missing. The arrow points straight at the next exit, so you still find your own way around walls. Places you can only leave by bonfire tell you which one to warp to. | Arrow · Line at the bottom |
| [Lost Souls Marker](scripts/LostSouls.rb) | After you die, says how many souls you left and where, and points a blue arrow at them on that map. Route Finder gets a "Lost souls" page that leads you back to them, and the World Map marks them. In a few areas the game has no spot for them; it says "gone for good" then. | Line at the bottom · Arrow · Guide me right away (starts Route Finder when you die) |
| [Exit Labels](scripts/ExitLabels.rb) | A label shows where a door, path or map edge leads when you get close: "To Rotten Burg". It follows the story, so an exit that changes gets the right name. Warps that ask you first have no label. | Same-zone exits: also label exits that stay in the same zone |

### Trackers

| Script | What it does | Menu options |
|---|---|---|
| [Sin & Quest Tracker](scripts/QuestTracker.rb) · Shift+F3 | Your Sins, deaths, princesses and companions, plus warnings about things you're about to lose for good and how to avoid it. A banner on the map tells you when one turns urgent. Contains spoilers. | Warnings on the map |
| [Fairy Tale Tracker](scripts/FairyTaleTracker.rb) · Shift+F4 | A checklist of all 32 fairy tales: in your bag, on the library shelf, or missing. Press Enter to show or hide where to find them. | Show where (spoilers) |
| [Boss Tracker](scripts/BossTracker.rb) · Shift+F8 | A checklist of every boss: where, beaten or not, HP at your difficulty, weaknesses, resistances and sure drops. Contains spoilers. | — |
| [Ending Tracker](scripts/EndingTracker.rb) · Shift+F7 | All 14 endings: what each needs, what you're missing, and whether you've locked yourself out. Contains spoilers. | — |

### Display

| Script | What it does | Menu options |
|---|---|---|
| [Enemy HP Display](scripts/EnemyHPDisplay.rb) | Shows HP numbers on the enemies' HP bars in battle. Very large numbers are shortened to fit. Status icons show how many of that enemy's turns they still last; no number means it doesn't wear off by itself, like poison. | Number style: HP / max, HP, or % · Turns of statuses |
| [Enemy Weaknesses](scripts/EnemyWeakness.rb) · I | Shows what an enemy is weak to, resists and is immune to, and which statuses work on it, while you pick a target. Press I while choosing what to do to look at the enemies one by one. In the skill list, "Weak" stands next to your skills that hit a weakness. | While picking a target · Statuses · In the skill list |
| [Damage Preview](scripts/DamagePreview.rb) | While you pick a target, shows how much your attack, skill or item will do to that enemy, whether it would kill it, and the chance to hit and to do a critical hit. Attacks that hit everyone show it while they're selected in the list. Uses the game's own damage formulas. A boss with another form isn't done yet when it says "Kills it". Also shows how much a healing skill or item heals, and how much of it is wasted. | Attacks on everyone · Chances · Healing |
| [Turn Order](scripts/TurnOrder.rb) | Shows who acts next while you choose what to do: you in green, enemies in red, grey if they can't move. Worked out from the gauges the game uses instead of turns, as things are now. Marks and counts the enemy turns before your next one ("3 hits before you"); an enemy may do something else than attack. | Hits before you |
| [Borderless Fullscreen](scripts/BorderlessFullscreen.rb) · Alt+Enter, F5 | Fills the screen with a borderless window. Your screen keeps its resolution and other windows stay as they are. Replaces the game's own Alt+Enter, which switches the whole screen to 640x480. If the game *starts* in the old fullscreen, this leaves it and goes borderless; to skip the blink that causes, press F1 and turn off "Launch in Full Screen". Writes what it did to `BorderlessFullscreen.log` in the game folder. | Start in fullscreen · Keep the shape (black sides; off stretches the picture) · Sharp pixels (exactly 2x or 3x the size, so letters stay even; off fills the height) |
| [Pickup Fix](scripts/PickupFix.rb) | Fixes a bug in the game: after about twelve summons, the "Item GET!" messages stopped showing. | None, always on |
| [Message Backlog](scripts/MessageBacklog.rb) · L | Scroll back through the last 300 messages and the choices you made, also in the middle of a conversation. It's kept in your save. | Keep new messages · Faces · Battles too |

### Tools

| Script | What it does | Menu options |
|---|---|---|
| [Item Giver](scripts/ItemGiver.rb) · F3 | Give yourself items, souls, ore, spells, weapons (every upgrade level) and rings. Story items are left out, because having them early can skip or change events. | Story items (risky): adds a tab with the fairy tales, quest items and story rings |
| [Soul Editor](scripts/SoulEditor.rb) · Shift+F11 | Add, remove or set your souls by any amount. Type the number or change it digit by digit; a preview shows the result first. Capped at the game's maximum of 99,999,999. Banked souls aren't touched. | — |
| [Bonfire Teleport](scripts/BonfireTeleport.rb) · F11 | **Rest here** heals and cures your party and refills your flasks, wherever you are. Below it, travel to any bonfire you've lit. Travelling runs the game's own warp steps, so music, weather and story steps happen as usual, and that bonfire becomes your respawn point. | Rest here |
| [Remote Ezwald](scripts/RemoteEzwald.rb) · E | Have Ezwald remove your Sins from anywhere, for his usual 5,000 souls each: one, or as many as you can pay for. You have to have met him, and he has to be alive. | Without him |
| [Loadouts](scripts/Loadouts.rb) · T | Five sets of your weapon and rings. T puts on the next one, Shift+T opens the list to save, change or clear them. Each set can also leave spells out of your list in battle; the game has no spell slots, so you can still cast them all with another set. Follows reinforced weapons, and tells you what you don't have anymore. Only for your own character. | — |
| [Shop Anywhere](scripts/ShopAnywhere.rb) · B | Open the shop of any seller you've met from anywhere, with their own goods and prices. Sellers who died or left are greyed out. "Find an item..." at the bottom lists everything they all sell and who sells it cheapest. | Gone sellers too |

### Mod Menu

| Script | What it does |
|---|---|
| [Mod Menu](scripts/ModMenu.rb) · M | One screen to switch every mod and its options, and open the tools. Install it last. |

---

## Configuring without the menu

Every script starts with a settings block you can edit in the Script Editor:

```ruby
module OneHitKill
  TOGGLE_KEY    = :F8
  START_ENABLED = false
  ALWAYS_HIT    = true
  ...
```

- `START_ENABLED` is whether God Mode, One-Hit Kill or Stealth Mode is on the very first time; after that your last choice is kept.
- `ENABLED = false` turns No H-Scenes, Enemy HP Display, Enemy Weaknesses, Damage Preview, Turn Order, Lost Souls Marker, Exit Labels, Infinite Items, Keep Souls, Always Escape, No Sin, Infinite Flasks, Free Upgrades or any of the Story scripts off without removing it.
- Hotkeys are set by `TOGGLE_KEY` (`:F7`, `:F8`, or a Windows virtual-key code for Stealth Mode) or `OPEN_KEY` (Windows virtual-key codes).
- When the Mod Menu is installed, anything changed in the menu takes priority over these values.

---

## The Eclipse

A separate, standalone mod: a Berserk-style, much harder version of the whole game. It isn't in the pack above. See [`the-eclipse/`](the-eclipse).

---

## Tests

[`debug-dev/`](debug-dev) holds the setup used to test the mods without opening the game, and the tool that builds `Scripts.rvdata2`. You don't need it to play.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| None of the mods do anything | `Game.rgss3a` is still in the game folder, so the game ignores your `Data` folder. Move it out (see [Installing](#first-unpack-the-game)). |
| A hotkey does nothing | Make sure the game window is focused and the script is installed. In the Mod Menu, check **Hotkeys** is ON. Screens don't open during cutscenes or conversations. |
| Bonfire Teleport shows no bonfires | You haven't lit one yet, or the game isn't allowing travel: you're on a vehicle, or in the prologue, an ending, one of the closed final routes or a scripted room. You can still rest. |
| A mod seems stuck on or off | Check it in the Mod Menu, or delete `ModToggles.dat` to reset all settings. |
| Error when the game starts | Check every script was pasted completely and that `Mod Menu` is the last slot above **Main**. |

---

## Notes

- Scripts hook into the game's existing code without replacing it, so the game's own features keep working.
- This is a fan project and isn't affiliated with the developers of BLACK SOULS. Apart from `Scripts.rvdata2`, which is the game's own script list with the mods added, the repository contains no game files.

## License

[MIT](LICENSE) © 2026 Rim Kyung-Mi & Qin Yuji
