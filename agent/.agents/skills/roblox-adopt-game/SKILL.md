---
name: roblox-adopt-game
description: "Learn an existing Roblox game before changing it. Read its code and tree, play it, take screenshots, write state, design and problem list. Use at the first session in a game that already exists."
---
# Learn an existing game
Change nothing in this skill, except files in `docs/`.

0. Safety copy: `python tools/gamekit/run.py backup`. The place is only in Studio? Ask the owner: File, Save to File, into this folder, then the backup. `python tools/gamekit/run.py place Game.rbxl --scripts scripts-from-studio` shows what is in it, finds strange code from free models, and writes every script as a file you can read and search.

1. Source of truth: Rojo project or Studio scripts? Which places belong to the game? Write it down.
2. Read: tree of the main services, script list with sizes, the entry points, remotes, saving, purchases, Config. Search for `RemoteEvent`, `DataStore`, `ProcessReceipt`, `require(` with a number, `loadstring`.
   Look first for leftovers: tools that give test money, free effect packs, text in a second language inside the code. Does a script build part of the world at the start? Then changes to the placed copy are lost, change the script's numbers.
3. Play as a **brand new** player for five minutes (`roblox-playtest`, short). First search for `IsStudio` and test flags that skip the tutorial or give a finished save: they hide a broken start. Pictures of spawn, first action, each menu, each place, on PC and phone size. How many studs is it to the first thing to do? Longer than a minute on foot or by car is a finding.
   Count: how many different part colors (one look needs a few dozen, not a thousand), and every text a new player sees at the spawn and on the HUD.
4. Fill in from what is **there**, not from the kit: `docs/GDD.md` (what the game is), `docs/DESIGN.md` (dials, real colors, fonts, look), `docs/STATE.md` (where things live, what works, how to test).
5. Existing `AGENTS.md`? Merge `docs/playbook/AGENTS-TO-MERGE.md` into it: their rules win, no doubles, under 32 KiB. Show the difference before saving.
6. Lists, each at most ten, worst first: **dangers** (cheats, data loss, double purchases), **confusing for players**, **looks cheap**, **slow**.
7. Give the owner one page: what is good (keep it), the three things to fix first and why. Wait for their choice.
8. A big renovation starts with a plan, not with polish: the loop in one sentence, the first five minutes, the size of the map in travel time, the screen. Owner's yes, then build. Making the old map pretty first is wasted when the map itself has to change.

Don't move the game to the kit's framework. Take over single ideas when they solve a real problem.

Two repairs that change a whole old game at once, when its map and loop stay as they are and the owner says yes: one palette over the map (guide `27-COLOR-AND-GRADIENTS.md`), and one line with the next step instead of goal bar, cards, orders and messages. Remove text that repeats, decorates, or says what a card already shows.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
