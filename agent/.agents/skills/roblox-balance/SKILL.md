---
name: roblox-balance
description: "Check the numbers of a Roblox game: damage, prices, income, progress, drop chances, exploits of the economy. Use for too easy, too hard, grindy, inflation, one best weapon, or before new items get prices."
---
# Balance
Page: `docs/playbook/35-STUDIO-METHOD.md` sections 9 and 10. Growth formulas: 21 and 26.

1. List the inputs: Config files, goals in BRIEF or GDD, analytics, test notes. Found or missing. All missing: say "not assessed" and stop.
2. Make a table: value, goal, actual, off by. No goal: "not judged".
3. Work it out with a small script, not in your head. Simulate minute 1 to 60 for a slow, a normal and a fast player, and four friends together. Include every event, boost, gift and code (`extra` in `gamekit economy`), and look at the share of time with nothing left to buy.
4. Look for: one best choice, useless choices, endless money, gaps where nothing new comes, a wall that sells something.
5. Report the three worst, each with one proposed number and what it changes for players who already own things.
6. The owner decides. Then change Config, note it in `docs/DECISIONS.md`, run `python tools/gamekit/run.py keep`.

Real players beat the simulation. Look again after a day of real data.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
