# The Eclipse

A standalone mod for **BLACK SOULS** (the first game, Steam version in English). It turns the whole game into a dark-fantasy nightmare in the spirit of *Berserk* and the *Souls* games: a new way of fighting, new enemies, new things to find, new dialogue, a new look, and much harder.

The sun has been eaten. You carry a Mark that draws the dead to you, a big piece of iron, and a rage that isn't entirely yours.

It works on any save, needs no other script, and nothing it does is permanent. Quests, prices of quests, hints and endings stay as they are.

## Installing

The game has to be unpacked first: see [Installing](../README.md#installing) in the main README, up to "back up `Data/Scripts.rvdata2`".

- **Quick:** copy the [`Scripts.rvdata2`](Scripts.rvdata2) from this folder into the game's `Data` folder. It's the game with only The Eclipse added.
- **With the editor:** insert a slot above **Main** and paste in [`TheEclipse.rb`](TheEclipse.rb). Do it this way if you want it together with other scripts, such as the ones in this repository.

It's on as soon as it's installed. To uninstall it, copy your backup back.

## Settings

In the game: main menu, **The Mark**, **Rules**. The level and every part can be changed there at any time, for that save. The same settings are at the top of the script, for new saves.

| Level | |
|---|---|
| Partial eclipse | Hard |
| Total eclipse | Much harder: if you answer about half of what comes at you, count on having to be nearly twice as strong. The default |
| Black sun | Cruel |

## Fighting

The numbers are for Total.

| Part | What it does |
|---|---|
| The ring | When something strikes at you, a ring closes in on it. **White** is a blade: press **Confirm** as it closes and you deflect it (30% of the damage, no ailment). **Red** is magic, attacks on everyone and worse: press **Cancel** and you dodge it. Right on time, a blow does nothing at all and your gauge fills. The wrong key or the wrong moment costs you 20% more. |
| Posture | The bar under an enemy. Hits, critical hits and most of all deflections fill it. When it's full the enemy is broken: it can't act, and your next blow is a deathblow (about 2x on bosses, 3x on others). |
| Taking back HP | Half of what a blow took is shown in orange. Hit something soon and you win it back. |
| Rage | Fills as you hit, answer and get hit. At 100% it's a command: twice the attack and speed, and every swing hits all enemies. You can't control yourself, it burns HP, healing barely works, and you're slow afterwards. Below a quarter of your HP it starts by itself. The dreams at bonfires end in a choice about what it becomes. |
| The Offering | If you fall while a companion is standing, you can offer them: they're gone for this fight and you get up with half your HP, for 6% of your max HP. Once a fight. They'll have something to say about it. |
| No waiting | Enemies' gauges slowly fill while you choose. They stop just short of full, so nobody interrupts you. |

## Enemies

| Part | What it does |
|---|---|
| Stats | About twice the HP and 80% more attack, faster. Bosses: 75% more HP and 60% more attack. A little less if you switch the ring off. |
| Eclipsed enemies | About one in six is dark red: another 60% HP and 25% attack, for twice the souls. |
| Bosses | Each has a title and gifts of its own: one more at half HP, another at a fifth. There are 14 gifts: one counts down to a blow for everybody, one swallows a companion, one learns your timing, one gets up again... You're told what each does, and each can be beaten. |
| Hunters | Four who have your scent and one who waits behind them. They come during the Feast, leave when it goes badly, and come back as wounded as you left them. The third time they stay. |

## The world

| Part | What it does |
|---|---|
| Fading sun | A sun in the corner of the map goes dark as you win fights, a step every 2 wins. Each of its 5 steps gives enemies 5% more HP and attack and 10% more souls, and makes the map darker. A bonfire brings it back. |
| The Feast | While the sun is gone, enemies of the area attack you out of nowhere as you walk. Bonfires, Unseen Powder and places without enemies are safe. |
| The Mark | Enemies pick you twice as often as a companion. On the map it glows when one that hunts you is near. |
| Keepsakes | 13 to find: from hunters, for what you've done, and from stones. You wear two; each gives something and costs something. |
| Carved stones | 40 stones with words somebody left, told in the order in which you find them, with some souls under each. Look for a red glow, stand on it and press Confirm. |
| Bonfires | Your companions talk, about you and with each other (32 scenes), and you dream (12 dreams, one story). |
| Weak healing | Healing does a quarter less, and less again with every healing item in the same fight. Bonfires fill half your flasks. |
| Worse ailments | They hit you more often, and most last longer. Sleep, paralysis and the like don't. |
| Keener enemies | They notice you 2 steps sooner and are faster than walking, but not than running. |
| Hollowing | Each death takes 6% of your max HP, up to 30%. Picking up your lost souls or beating a boss gives it back. |
| Fewer souls | 30% fewer, shops charge half as much again, and running from a fight costs a tenth of what you carry. |
| Save at bonfires only | Off unless you switch it on. |

## What it looks, sounds and reads like

| Part | What it does |
|---|---|
| Dialogue | 136 rewritten lines, two sets of new ones from 21 people when you talk to them again (they change as the sun goes), what they think of what you've done, 66 bosses who say something as they change, an opening, and new battle and item texts. |
| Look | Colors drain toward gray and red, ash falls, fires glow through the dark, eyes open in it once the sun is low, a black sun hangs over every fight, places and bosses are announced, windows are dark red, and the title screen is new. |
| Blood | Deathblows and critical hits cut across the screen, sparks fly, heavy hits spatter, and the edges go red when you're nearly dead. |
| Sinking music | The music plays lower, and lower still without a sun. |

All the texts are at the bottom of the script, ready to edit.
