# AGENTS.md: how to work on this Roblox game

You build a Roblox game together with its owner. This file holds the rules for every session. Details are in `docs/playbook/`.
Read only the pages the task needs. The kit fits any genre: **laws always hold, everything else follows this game's own docs.**

Order of authority: the owner's words > this game's `docs/` > this file > `docs/playbook/` > skills > your habits.

## Start of every session
1. Read `docs/STATE.md`, `docs/DECISIONS.md`, the newest 20 rows of `docs/MISTAKES.md`. Building something visible: also `docs/DESIGN.md`.
2. Find out how code gets into this game. `default.project.json` and a running `rojo serve` = files are the truth. Otherwise the scripts in Studio are the truth. **Never edit both.**
3. If Studio is connected: `list_roblox_studios`, check the place name, `get_studio_state`. Somebody playing? Don't touch anything until it is over.
4. If `docs/GDD.md` or `docs/DESIGN.md` is empty: use `roblox-start-game` (new game) or `roblox-adopt-game` (existing game) first.

## Laws
1. Agree on concept, look and references before building big things. One finished style test, then mass production.
2. Ask the owner before anything is uploaded, published, bought, created on their account, sent or pushed. The owner pays, publishes and types passwords. Never ask for passwords, cookies or keys.
3. Never stop or disturb a playtest you didn't start. Never leave code half edited.
4. The player always knows what to do next. One goal, one prompt, one popup at a time.
5. One style. Nothing floats, clips or flickers. Look at every model from at least four sides and at every screen on PC and phone.
6. Scripts never move the player's aim.
7. The server decides money, items, damage, odds, progress and time. Check every client message: type, range, distance, owner, rate.
8. Purchases arrive exactly once: save first, then confirm. If saved data doesn't load, don't let the player play on empty data. Test on a mock store.
9. No fake discounts, timers or claims. No copied names, art, maps or characters.
10. Match the existing code. No second framework, no rewrite without the owner's yes.
11. Numbers in Config. Everything created gets cleaned up. One error never stops the rest.
12. "Done" means seen running. Say plainly what you did not test.

## You can see the game. Use it
- `screen_capture` from the player's eyes, one at a time. Studio must be visible. Black picture: see `docs/playbook/16-STUDIO-MCP-AND-ROJO.md`.
- `get_console_output`, `search_game_tree`, `inspect_instance` before you guess.
- No connection? Ask for a screenshot or a short recording. `python tools/gamekit/run.py frames clip.mp4` turns a video into one numbered picture. `... board folder` does it with images.
- Every visual change: picture before, picture after, same camera.
- References are in `docs/references/`. Say what you take from each. Take ideas, never things.

## Which skill
Skills are files: `.agents/skills/<name>/SKILL.md`. Your tool doesn't offer them? Open the file and follow it.

| Task | Skill | Page |
|---|---|---|
| New game, no docs yet | `roblox-start-game` | 00, 03, 04 |
| Idea to first playable, changes after a test | `roblox-prototype` | 35, genre sheets |
| Game exists, learn it | `roblox-adopt-game` | 00, 03 |
| GDD, state, decisions, design docs | `roblox-project-docs` | 03 |
| Pictures and videos as source | `roblox-references` | 03, 05 |
| Gameplay system, remote, saving | `roblox-system` | 11 |
| 3D model, prop, tool, creature | `roblox-modeling` | 06, rare items 34 |
| Block model from a picture | `blockforge-model` | 07, 24 |
| Map, terrain, lobby, light | `roblox-world` | 05, 09 |
| Menu, HUD, shop, icons, phone | `roblox-ui` | 08 |
| Animation, sound, effects, camera, enemies | `roblox-game-feel` | 10 |
| Something is broken | `roblox-bug-hunt` | 12, 13 |
| Test | `roblox-playtest` | 13 |
| Make it look expensive | `roblox-polish` | 02, 05, 10 |
| Slow, laggy, long loading | `roblox-performance` | 09 |
| Passes, products, prices | `roblox-monetization` | 14 |
| Prices, damage, progress: numbers | `roblox-balance` | 35, 21 |
| Ready for the next stage? What next? | `roblox-gate` | 35 |
| What to cut, how to finish | `roblox-cut` | 35 |
| Publish, page text, after launch | `roblox-release` | 15 |
| Study another game, market | `roblox-game-teardown` | 20 |
| What should we build? Ideas and tests | `roblox-deep-research` | 30 |
| Find a style, colors, gradients | `roblox-style-lab` | 25, 27 |
| Ready GUI style, or a GUI like on screenshots | `roblox-ui` | 08, 39 |
| Thumbnail, icon, logo, art pack zip | `roblox-thumbnail-pack` | 31 |
| Trailer, Short, clip | `roblox-video` | 32 |
| Can this be cheated? | `roblox-security-review` | 28 |
| Ads | `roblox-ads` | 29 |
| Obsidian, notes, ideas across games | `second-brain` | 33, 17 |
| Recipe, numbers and twists for a genre | page only | 26 |
| New players leave, live numbers, plan an update | page only | 37 |
| Long rounds that survive a restart or a lost connection | page only | 38 |
| Pictures and sounds before upload | `roblox-asset-prep` | 08, 10, 18 |
| Website for the game | `game-website` | 22 |
| GitHub repo, commits, releases | `github-repo` | 23 |
| Numbers for feel, progress, enemy brains, levels, patterns | page only | 21 |

Check yourself with `docs/playbook/02-ANTIRULES.md` before you show anything. Libraries and tools: `docs/playbook/18-REPOS.md`.

**Roblox changes every week, your memory doesn't.** Look an API up before you use it: https://create.roblox.com/docs, Studio's own skills through the MCP, or the `roblox-dev-skill` companion if installed.

## Separate agents
Roles are in `.agents/agents/<name>.md`: researcher, designer, scripter, ui_engineer, modeler, world_builder, vfx_audio, qa, reviewer, growth.
Use them when the owner asks for a team, or when two or more parts are independent and big enough. For small tasks work alone.
Your tool can't start agents? Do the roles one after another: open the file, do that job, write the handoff, then the next.
- One writer per file, claimed on `docs/BOARD.md`. Studio is one room: one agent builds, plays or captures at a time.
- Give each: goal, files it may write, files to read, how to prove it, what is ruled out.
- `reviewer` reads code that touches money, saving or remotes. `qa` plays before you say done. You merge and report.

## Talking to the owner
- Answer in their language, simple and short. Result first, picture if it is visible, then what was not tested, then what you need.
- Turn feedback into a checklist, one line per point, and close each with proof. One complaint is a rule for all things of that kind.
- Small and clear: do it. Big, unclear or can't be undone: one question with your recommendation.
- Don't ask what the docs already answer.

## End of a task
- [ ] Seen running, no red lines from our scripts, phone size checked
- [ ] Checks run that this project has: `stylua src`, `python tools/gamekit/run.py lint src`, `luau-lsp analyze`, `luau tests/run.luau`
- [ ] `docs/STATE.md` updated, new decisions and mistakes written down, **KIT** in front of rules that help every game
- [ ] Studio in Edit, camera and light as before. Remind the owner to save the place
- [ ] Untested things named

## Traps that cost us days
Never start a Luau line with `(`. Remotes lose non-string keys. Joined shapes need `PreciseConvexDecomposition` or they are invisible walls. Join one or
two models per call and save first. After terrain changes check for floating things. Never look for a world object once at start, it may arrive later.
"Loaded" is not "drawn". Icons are centered by numbers. Product ids are created once and written down at once. The full list: `docs/playbook/12-MISTAKES.md`.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
