# Template: brainrot collecting game

Catch funny creatures, fill your pen, earn every second, open the next zone. Everything one finished game of this kind taught us, ready to copy.
It is a **starting kit, not a finished game**: light, colors, numbers, plan and mistakes. You bring the creatures, the verb and the twist.

| File | What you get |
|---|---|
| [`PLAN.md`](PLAN.md) | one page to fill in before anybody builds |
| [`src/Sky.luau`](src/Sky.luau) | the light: day, golden hour, night, blood moon, blizzard, storm, tornado |
| [`src/Theme.luau`](src/Theme.luau) | every color: world, 12 zones, rarities, buttons, text |
| [`src/Numbers.luau`](src/Numbers.luau) | rarities, variants, sizes, giant, offline and idle pay. Example values |
| [`economy.json`](economy.json) | a price list that runs in `gamekit economy` without a wall for most players |
| [`MISTAKES.md`](MISTAKES.md) | what went wrong for us, by topic, as rules |
| [Guide 48](../../docs/playbook/48-BRAINROT-TEMPLATE.md) | the whole recipe: loop, order, light, GUI, first minutes, money |
| [Guide 49](../../docs/playbook/49-PROMPTING.md) | how to ask your AI, so it builds what you mean |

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

Sky pictures, models and sounds are not in here. Make your own or use free ones with a clear license (`CREDITS.md`, guide 43).
