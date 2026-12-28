# The Eclipse

A standalone mod for **BLACK SOULS** (the first game, Steam version in English). It turns the whole game into a dark-fantasy nightmare in the spirit of *Berserk*: new mechanics, a new look, new dialogue, and much harder.

The sun has been eaten. You carry a Mark that draws the dead to you, a big piece of iron, and a rage that isn't entirely yours.

It works on any save, needs no other script, and nothing it does is permanent. Quests, prices, hints and endings stay as they are.

## Installing

The game has to be unpacked first: see [Installing](../README.md#installing) in the main README, up to "back up `Data/Scripts.rvdata2`".

- **Quick:** copy the [`Scripts.rvdata2`](Scripts.rvdata2) from this folder into the game's `Data` folder. It's the game with only The Eclipse added.
- **With the editor:** insert a slot above **Main** and paste in [`TheEclipse.rb`](TheEclipse.rb). Do it this way if you want it together with other scripts, such as the ones in this repository.

It's on as soon as it's installed. To uninstall it, copy your backup back.

## Settings

They're at the top of the script. Every part below can be switched off by itself, and `LEVEL` sets how hard it is:

| Level | |
|---|---|
| `:partial` | Hard |
| `:total` | Much harder: count on having to be about twice as strong. The default |
| `:black_sun` | Cruel |

To change them you need the editor: open the script's slot, edit the line, and save the project.

## How it plays

The numbers are for `:total`.

| Part | What it does |
|---|---|
| Fading sun | A sun in the corner of the map goes dark as you win fights, a step every 2 wins. Each of its 5 steps gives enemies 5% more HP and attack and 10% more souls, and makes the map darker. A bonfire brings it back. |
| The Feast | While the sun is gone, enemies of the area attack you out of nowhere as you walk. Bonfires, Unseen Powder and places without enemies are safe. |
| Rage | Fills as you hit and get hit. At 100% it's a command in battle: twice the attack and speed for 5 turns, and every swing hits all enemies. You can't control yourself, it burns 5% HP a turn, healing barely works, and you're slow afterwards. Below a quarter of your HP it starts by itself. |
| The Offering | If you fall while a companion is standing, you can offer them: they're gone for this fight and you get up with half your HP, for 6% of your max HP. Once a fight. |
| The Mark | Enemies pick you twice as often as a companion. On the map it glows when one that hunts you is near. |
| Enemies | 60% more HP, 30% more attack, faster. Bosses: 35% more HP, 15% more attack. |
| Eclipsed enemies | About one in six is dark red: another 60% HP and 25% attack, for twice the souls. |
| Bosses shed their shape | At half HP they grow, shake off ailments and debuffs, act almost at once, and stay 25% stronger. |
| No waiting | Enemies' gauges slowly fill while you choose. They stop just short of full, so nobody interrupts you. |
| Weak healing | Healing does a quarter less, and less again with every healing item in the same fight. Bonfires fill half your flasks. |
| Worse ailments | They hit you more often, and most last longer. Sleep, paralysis and the like don't. |
| Darkness | You only see clearly around you. |
| The hunt | Enemies notice you 2 steps sooner and are faster than walking, but not than running. |
| Hollowing | Each death takes 6% of your max HP, up to 30%. Picking up your lost souls or beating a boss gives it back. |
| Fewer souls | 30% fewer, shops charge half as much again, and running from a fight costs a tenth of what you carry. |
| Save at bonfires only | Off unless you set `SAVE_AT_BONFIRES` to `true`. |

## What it looks, sounds and reads like

| Part | What it does |
|---|---|
| Dialogue | About 60 rewritten lines, new ones from 21 people when you talk to them again (they change as the sun goes), 33 bosses who say something as they change, dreams at bonfires, an opening, and new battle and item texts. Quests, prices and hints stay as they are. |
| Look | Colors drain toward gray and red, ash falls, a black sun hangs over every fight, windows are dark red, and the title screen is new. |
| Blood | Critical hits slash across the screen, heavy hits spatter it, and its edges go red when you're nearly dead. |
| Sinking music | The music plays lower, and lower still without a sun. |

All the texts are at the bottom of the script, ready to edit.
