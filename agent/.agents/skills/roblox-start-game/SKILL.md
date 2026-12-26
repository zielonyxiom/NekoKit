---
name: roblox-start-game
description: "Start a new Roblox game from an idea. Interview the owner briefly, set the dials for the genre, write the docs, plan a style test and a first playable slice. Not for games that already have code, use roblox-adopt-game there."
---
# Start a new game
Read `docs/playbook/00-ADAPT-TO-THIS-GAME.md`, `03-WORKFLOW.md`, `04-GAME-DESIGN.md`.

1. **Listen.** Take what the owner already said. Ask at most five questions in one message, each with your suggestion: the one sentence, games they like and why, look, players together, main device.
2. **Dials.** Fill in the table in `docs/DESIGN.md`. Mark guesses as "assumed".
3. **Concept page.** `docs/GDD.md`: sentence, loop with seconds, first 60 seconds, three reasons to return, what is **not** in version 1.
4. **Check the idea.** Three closest games and what is different (`roblox-game-teardown` for one of them). Score it honestly. Weak hook? Offer two twists.
5. **Stop.** Show the page. Go on after the owner's yes.
6. **References.** `roblox-references`.
7. **Tools.** `python tools/gamekit/run.py doctor`, Studio connected, right place open, Rojo or Studio decided and written into `docs/DECISIONS.md`.
   Rojo starter: `rokit install`, `wally install`, `rojo serve`, the owner presses Connect. Play once: `[Server] booted` and `[Client] booted` appear, no red lines. `rokit install` says "not marked as trusted"? Tell the owner which tools these are, then `rokit trust rojo-rbx/rojo UpliftGames/wally Kampfkarren/selene JohnnyMorganz/StyLua JohnnyMorganz/luau-lsp lune-org/lune`.
8. **Style test.** One small finished corner and two hero models. **Stop** for the owner's yes.
9. **Slice.** Board with tasks: spawn, verb, reward, one upgrade, saving, goal line. Owner plays it.
10. Write `docs/STATE.md`.

Small or first game: `roblox-prototype` is the shorter way. What players of the genre expect: `docs/genre-sheets/README.md`.

Don't: build menus, shops, lobbies or a big map before the verb is fun.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
