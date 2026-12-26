---
name: roblox-system
description: "Add or change a gameplay system in Roblox Luau: features, remotes, saving, rounds, enemies, inventories, upgrades. Spec, server, client, cheat test, playtest. Not for pure visuals."
---
# Build a system
Page: `docs/playbook/11-CODE-DATA-SECURITY.md`.

1. **Look.** Is there a ready one? `python tools/gamekit/run.py system` lists quests, daily gift, loot, bag, trade, waves, rounds and more (`docs/playbook/42-READY-SYSTEMS.md`). Does something like it exist in the game already? How does this project name, load and connect modules? Follow that.
2. **Spec.** More than one script, money or saving: `docs/systems/<Name>.md` from the template, one page, with failure cases and cheats. Small thing: five lines in your answer.
3. **Config.** All numbers in one place.
4. **Server.** State and decisions. For each client message: type, known id, range, distance, owner, cooldown. No waiting between check and change.
5. **Client.** Shows at once, corrects itself when the server says no. Every action has feedback.
6. **Saving.** New fields with a default. Renamed or removed fields with a migration. Old saves must still load.
7. **Edges.** Leaves in the middle, dies, joins late, two at once, data not loaded, object not there yet, server closes.
8. **Proof.** Project checks, then a playtest: as a player, too fast, too far, too poor, wrong types, 50 calls in a second. Rejoin.
9. **Docs.** STATE, plus one sentence how to see it.

In the kit's starter project: a service in `src/server/Services`, messages in `src/shared/Net/Channels.luau` with `Guard`, money only through `EconomyService`, data only through `DataService`, pure math in `src/shared/Util` with a case in `tests/run.luau`.

`docs/DECISIONS.md` gets a line for each new library or pattern.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
