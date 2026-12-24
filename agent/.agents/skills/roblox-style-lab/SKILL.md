---
name: roblox-style-lab
description: "Find or invent the art style of a Roblox game so it doesn't look like every other one: 14 looks, mixes, palette, gradients, light, UI fit, three test versions. Use before models are made, or when the game looks generic."
---
# Style lab
Pages: `docs/playbook/25-STYLES.md` (looks), `27-COLOR-AND-GRADIENTS.md`, `05-ART-DIRECTION.md`. Mood and genre: `26-GENRE-RECIPES.md`.

1. Two feeling words and the player's verb from `docs/GDD.md`. References in `docs/references/`: note what we take from each.
2. Offer **three really different** directions, in words: lead look, second look, one odd rule, one ban. At least one is not the usual choice for this genre.
3. For the chosen one fill in all nine decisions: silhouette, proportion, edge, surface, detail, color, light, line, movement.
4. Palette of five plus meanings (danger, good, money, rare) plus the banned color. `python tools/gamekit/run.py palette`, `gradient`, `contrast`.
5. Build one corner with the same content in up to three versions: character size, two props, one tool, one button, light. Same camera. `gamekit board` puts them side by side.
6. Ask the questions under "Do we look like everybody else?". More than two yes: change light, proportion or ban first, detail last.
7. The owner picks. Write the rules into `docs/DESIGN.md` so somebody else could follow them, with the picture.

Don't take over the look of the games this kit came from. Don't name artists or other games in prompts, describe the quality.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
