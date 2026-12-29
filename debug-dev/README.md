# BLACK SOULS mod tests

The setup used to test the mods without opening the game. It loads the game's
real script list and database into a stand-in for the RPG Maker engine (no
graphics or sound), adds the mods, and then checks what they do.

It is not the real engine. Passing tests mean the mods load, don't crash and
behave right in these situations, not that every in-game case works.

## What you need

- **Ruby 3.x** (on Windows: RubyInstaller, https://rubyinstaller.org)
- Your **BLACK SOULS game folder**, unpacked (it needs a `Data` folder)

## Setup

Put the game folder next to this README and name it `game`, or set `BS_GAME`
to where it is (PowerShell: `$env:BS_GAME = "C:\Games\BLACK SOULS"`; Command
Prompt: `set BS_GAME=C:\Games\BLACK SOULS`).

The first run copies the game's `Data` folder into `work\` and runs everything
there, so your game folder is never written to. It works with a game that
already has the mods installed: script slots named like the mods are skipped.

## Running

```
cd emu
ruby run_all.rb          (one line per test)
ruby run_all.rb -v       (also the checks that failed)
ruby souls_test.rb       (one test)
ruby standalone.rb ..\..\scripts\GodMode.rb   (one test, with only the mods listed)
ruby integration.rb ..\..\Scripts.rvdata2     (the whole game from a built pack)
```

| Test | What it covers |
|---|---|
| `engine_test.rb` | The stand-in itself, against RPG Maker's documentation: which methods there are, what skills can target, damage, experience and so on. If this fails, the others can't be trusted |
| `repo_test.rb` | Every mod is in the config, the Mod Menu and the READMEs; no mod undoes another; the new mod helper works |
| `integration.rb` | Whole game: Mod Menu contents, options, saved settings |
| `standalone.rb` | Every mod's hotkeys and screens, together and each alone |
| `partial_test.rb` | Mod Menu with only some mods installed |
| `battle_test.rb` | God Mode against every attack skill enemies have; One-Hit Kill against every enemy, and bosses with a last phase |
| `stealth_test.rb` | Stealth Mode with 49 real map enemies and the Black Knight |
| `escape_test.rb` | Always Escape with the game's own escape rules |
| `comfort_test.rb` | Infinite Flasks, Free Upgrades at the real smithy, and resting |
| `quest_test.rb` | Sin & Quest Tracker, with the game events that cause each loss |
| `fairy_test.rb` | Fairy Tale Tracker names and shelves |
| `boss_test.rb` | Boss Tracker against every boss fight in the game's maps |
| `keys_test.rb` | Every screen worked only by pressing keys, as a player does |
| `monkey_test.rb` | Random keys on every screen the mods add, with stricter graphics; finds crashes and things left in memory |
| `ending_test.rb` | Ending Tracker against the game's own ending checks, with random progress |
| `chest_test.rb` | Chest Finder: takes nearly every chest and pickup with the game's own events |
| `exits_test.rb` | Exit Labels: walks into every labelled exit to see where it really goes |
| `route_test.rb` | Route Finder: every exit against the game's, the arrow and the text |
| `route_new_game_test.rb`, `route_open_test.rb` | Whole routes from every bonfire, walked at the start of the game and with every door open |
| `map_test.rb` | World Map against the game's maps, and moving around in it |
| `pickup_test.rb` | Pickup Fix: reproduces the game's bug, then checks it's gone |
| `small_test.rb` | Enemy HP Display in every fight, Infinite Items, Message Backlog |
| `scenes_test.rb` | No H-Scenes with every choice in the game and every event that leads to a scene |
| `story_mods_test.rb` | The Story scripts on the game's own events, each off and on |
| `battle_info_test.rb` | Damage Preview against the game's own damage for every skill, Turn Order against its gauges in 600 fights |
| `souls_route_test.rb` | Lost Souls Marker with the real death event, and walking back to souls dropped all over the game |
| `loadouts_test.rb` | Loadouts with real key presses |
| `improvements_test.rb` | Chest Finder's nearest one (collects every chest in the game that way), finding an item in the shops, Choice Notes without spoilers, the Mod Menu's groups and presets |
| `battle_play_test.rb` | Whole fights in the game's own battle screen, played with keys: the damage, healing and turns the mods promise come true, and nothing covers the commands or HP bars |
| `battle_improvements_test.rb` | Healing in Damage Preview, hits before you in Turn Order, "Weak" in the skill list, turns on status icons |
| `helper_mods_test.rb` | Remote Ezwald, Shop Anywhere, Choice Notes on every choice in the game, Enemy Weaknesses for every enemy |
| `eclipse_test.rb` | The Eclipse (a separate mod, in `the-eclipse`): every part off and on with the game's own events; Rage, the Offering and bosses played in the battle screen; every rewritten line exists in the game and fits its box |
| `eclipse_fight_test.rb` | The Eclipse's newer half: deflecting and dodging with keys pressed on exact frames, posture, every boss gift, every boss fight in the game, hunters, keepsakes, stones, bonfire scenes and its menu page |
| `sin_test.rb` | No Sin with every event step that adds a Sin |
| `souls_test.rb` | Keep Souls with the game's real death event; the Soul Editor |
| `teleport_test.rb` | All 23 bonfires, and the places Teleport stays closed |
| `items_test.rb` | What the Item Giver lists and leaves out |
| `layout_test.rb` | Text fits its box, windows fit the screen |

### Writing a test

`emu/harness.rb` loads the game and the mods, and `emu/talk.rb` plays its
events. For fights there's `emu/battle_kit.rb`:

```ruby
require_relative 'harness'
require_relative 'talk'
require_relative 'battle_kit'
fresh(27)                                   # a new save, on map 27
b = Fight.new(:three, party: [13])          # any fight with 3 enemies, and Leaf
b.command('Sorcery')                        # or :attack, :item, :guard
b.pick('Fire')
b.aim(1)                                    # the 2nd enemy
check "says what it does", b.text(:damagepreview).include?('damage')
b.press(:C)                                 # Enter; the turn plays out
finish
```

The top of `battle_kit.rb` lists everything else it can do.

## Tools

Run these from the `debug-dev` folder.

**Starting a new mod**

```
ruby tools/new_mod.rb QuickSave "Quick Save" "Saves the game from anywhere." --group Tools --key P
ruby tools/new_mod.rb --check   (has every mod been added everywhere?)
ruby tools/new_mod.rb --keys    (which hotkeys are taken)
```

It makes the script from a template and adds it to the config, the Mod Menu and
the README. Without `--key` you get a mod that's only switched on and off.

**Finding your way in the scripts**

```
ruby tools/lookup.rb make_damage_value   (every script and mod that defines or changes a method, in order)
ruby tools/lookup.rb Scene_Battle        (everything in a class that's changed later)
ruby tools/lookup.rb -c Game_Actor#hp=   (with the code)
ruby tools/lookup.rb -u change_equip     (where it's used)
ruby tools/lookup.rb --mods              (what two or more mods change, and whether one undoes the other)
```

**Do the tests notice mistakes?**

```
ruby tools/break_test.rb TurnOrder       (breaks a copy of it in 10 small ways and runs its tests each time)
```

It lists what no test noticed. Some of those don't matter, like spacing or an
extra safety check. A mod takes a minute or more.

**Building and checking**

```
ruby tools/build_pack.rb      (rebuild ..\Scripts.rvdata2 and The Eclipse's own; run it after changing a script)
ruby tools/check_pack.rb      (is the pack up to date with the scripts?)
ruby tools/check_ruby19.rb    (does any script use something newer than the game's Ruby 1.9.2?)
ruby tools/bench.rb           (how much time every mod and screen takes)
```

**Borderless Fullscreen** is tested on real Windows calls, with a stand-in for
the game's window (Linux with Wine, Xvfb, ImageMagick and `pip install ziglang`):

```
sh window/run.sh
```

**Looking things up in the game**

```
ruby tools/dump.rb            (all events and the database as text, in work\dump)
ruby tools/find.rb "ring of"  (search it; run find.rb by itself for the other ways to search)
```

**Pictures of the mods' screens**, to check a layout without starting the game

```
ruby tools/preview.rb          (the menus and the map)
ruby tools/preview_battle.rb   (a fight; add a troop number for a certain one)
python tools/preview.py        (draws them: work\preview\*.png)
```

**The tables in the scripts.** Chest Finder, Route Finder and World Map contain
big tables made from the game's maps. To make them again, run these in order:

```
ruby tools/gen_chests.rb      (chests and pickups, for ChestFinder.rb)
ruby tools/export_maps.rb     (the maps as JSON)
ruby tools/gen_routes.rb      (what you can walk to from where)
python tools/render_maps.py   (draws every map)
python tools/build_world.py   (arranges them on one map; takes a minute or more)
python tools/gen_tables.py    (the tables for RouteFinder.rb and WorldMap.rb)
python tools/build_page.py    (optional: "BLACK SOULS world map.html")
```

`gen_chests.rb` and `gen_tables.py` only tell you what's different. Add
`--write` to put the new tables in the scripts, then run `build_pack.rb`.

The Python tools need **Python 3** with `pip install numpy pillow`, and the
game's unpacked `Graphics` folder. `preview.py` also needs its `Fonts` folder.
Pictures use the game's own window frame, icons and font. Enemies whose picture
isn't unpacked are grey shapes, and there are no animations.

Everything they make goes to the `work` folder. It holds copies of the game's
data and artwork, so `.gitignore` here keeps it and the `game` folder out of
the repository. Don't upload them.
