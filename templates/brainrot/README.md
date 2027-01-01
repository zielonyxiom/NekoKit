# Template: brainrot collecting game

Catch funny creatures, fill your pen, earn every second, open the next zone. Everything one finished game of this kind taught us, ready to copy.
You bring the creatures, the verb and the twist. The rest is in here.

## Light: seven looks in one file
![The seven looks](pictures/light.webp)
[`src/Sky.luau`](src/Sky.luau). One line changes the whole world: `Sky.set("Night", 6)`.

## Colors: everything in one place
![All colors](pictures/colors.webp)
[`src/Theme.luau`](src/Theme.luau). World, 12 zones, rarities, buttons, text.

## Screens: loud, round, easy to read
![Shop, index, reward and phone](pictures/screens.webp)
The ready style [Jelly Pop](../../gui-styles/jelly-pop/README.md), and the rules for it in [guide 48](../../docs/playbook/48-BRAINROT-TEMPLATE.md).

## World: few things, well made
![Pens, zones, giant and scope](pictures/world.webp)

## What else is inside
| File | What you get |
|---|---|
| [`PLAN.md`](PLAN.md) | one page to fill in before you build |
| [`economy.json`](economy.json) | prices that work: new zones after about 14, 39 and 63 minutes, no long wall |
| [`src/Numbers.luau`](src/Numbers.luau) | rarities, sizes, giants, pay while away |
| [`MISTAKES.md`](MISTAKES.md) | everything that went wrong for us, as short rules |
| [Guide 48](../../docs/playbook/48-BRAINROT-TEMPLATE.md) | the whole recipe, step by step |
| [Guide 49](../../docs/playbook/49-PROMPTING.md) | how to tell your AI what you want |

## Start
1. Make a game: `gamekit new "My Game" ../MyGame` (or `gamekit add` for one you have).
2. Tell your AI: **"Make a brainrot collecting game with the template. My creatures are ..., the verb is ..."** It finds the skill by itself.
3. By hand: put the three files of `src/` into ReplicatedStorage, and run this once in a LocalScript:
```lua
local Sky = require(game.ReplicatedStorage.Sky)
Sky.prepare() -- daylight
Sky.set("BloodMoon", 6) -- six seconds later the moon is red
```
4. In Studio, once: Lighting > LightingStyle = Soft, PrioritizeLightingQuality on.
5. Windows and buttons: `gamekit gui jelly-pop ../MyGame`.

**Pictures:** from our own finished game. They are not under the MIT license: look at them, don't use them in your game or ads. The code, colors and texts here are yours to use. Models, sky pictures and sounds are not included.
