---
name: roblox-adopt-game
description: "Learn an existing Roblox game before changing it. Read its code and tree, play it, take screenshots, write state, design and problem list. Use at the first session in a game that already exists."
---
# Learn an existing game
Change nothing in this skill, except files in `docs/`.

0. Safety copy: `python tools/gamekit/run.py backup`. The place is only in Studio? Ask the owner: File, Save to File, into this folder, then the backup.

1. Source of truth: Rojo project or Studio scripts? Which places belong to the game? Write it down.
2. Read: tree of the main services, script list with sizes, the entry points, remotes, saving, purchases, Config. Search for `RemoteEvent`, `DataStore`, `ProcessReceipt`, `require(` with a number, `loadstring`.
3. Play as a new player for five minutes (`roblox-playtest`, short). Pictures of spawn, first action, each menu, each place, on PC and phone size.
4. Fill in from what is **there**, not from the kit: `docs/GDD.md` (what the game is), `docs/DESIGN.md` (dials, real colors, fonts, look), `docs/STATE.md` (where things live, what works, how to test).
5. Existing `AGENTS.md`? Merge `docs/playbook/AGENTS-TO-MERGE.md` into it: their rules win, no doubles, under 32 KiB. Show the difference before saving.
6. Lists, each at most ten, worst first: **dangers** (cheats, data loss, double purchases), **confusing for players**, **looks cheap**, **slow**.
7. Give the owner one page: what is good (keep it), the three things to fix first and why. Wait for their choice.

Don't move the game to the kit's framework. Take over single ideas when they solve a real problem.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
