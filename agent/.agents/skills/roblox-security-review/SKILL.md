---
name: roblox-security-review
description: "Attack review of a Roblox game: every way a client can reach the server, exploits against remotes, movement, economy, saves, purchases, places, free models, keys and roles. Use before a release and after money, trading or teleport changes."
---
# Security review
Page: `docs/playbook/28-SECURITY.md`. You look and test in Studio only. No code changes until the owner says so.

1. **Map**: list all remotes, prompts, click detectors, tools, `Touched` handlers, parts players own, teleport and launch data, text fields, places, admin actions. Use `search_game_tree` and a text search, not memory.
2. For each: what may the client say, what does the server check, what is it worth?
3. **Attack** the ones worth something, on the mock store: wrong types, NaN, infinity, negative, huge, fast, twice at once, dead, far away, before loading, while leaving.
4. **Economy**: every place that adds money or items. Can two things pass the same check?
5. **Saves and receipts**: failed load, two servers, purchase twice, leaving in the middle.
6. **Foreign code**: scripts inside models, `require(number)`, `getfenv`, `loadstring`, far-right code. `gamekit place Game.rbxl` finds these in a saved place or a single model (.rbxm). Plugins and packages.
7. **Secrets**: keys, ids, unreleased things on the client side or in git history. Never print a found key, say where it is.
8. **Report** by damage: way in, attack, what happened, smallest fix, sure or suspected. Then what you did not test.
9. After the yes: fix one, run the same attack again, then an honest player's normal case.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
