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
| `ending_test.rb` | Ending Tracker against the game's own ending checks, with random progress |
| `chest_test.rb` | Chest Finder: takes nearly every chest and pickup with the game's own events |
| `exits_test.rb` | Exit Labels: walks into every labelled exit to see where it really goes |
| `route_test.rb` | Route Finder: every exit against the game's, then whole routes walked from bonfire to bonfire (`FULL=1` for all of them) |
| `map_test.rb` | World Map against the game's maps, and moving around in it |
| `small_test.rb` | Enemy HP Display in every fight, Infinite Items, Message Backlog |
| `scenes_test.rb` | No H-Scenes with every choice in the game and every event that leads to a scene |
| `sin_test.rb` | No Sin with every event step that adds a Sin |
| `souls_test.rb` | Keep Souls with the game's real death event; the Soul Editor |
| `teleport_test.rb` | All 23 bonfires, and the places Teleport stays closed |
| `items_test.rb` | What the Item Giver lists and leaves out |
| `layout_test.rb` | Text fits its box, windows fit the screen |

## Tools

```
ruby tools/build_pack.rb      (rebuild ..\Scripts.rvdata2; run it after changing a script)
ruby tools/check_pack.rb      (is the pack up to date with the scripts?)
ruby tools/check_ruby19.rb    (does any script use something newer than the game's Ruby 1.9.2?)
```
