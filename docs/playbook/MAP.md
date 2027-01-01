# Map of NekoKit

Everything in one place, one line each. Find the line that fits your job, open **only that file**. Paths are the ones inside a game.
In the kit itself, `.agents/` lies in `agent/`, and `tools/systems` is `systems`.

Not sure? `python tools/gamekit/run.py find <words>`

## Guides
`docs/playbook/`

- `00-ADAPT-TO-THIS-GAME.md`: first session of a game: what fits, what to leave out
- `01-RULES.md`: why each law exists
- `02-ANTIRULES.md`: before you show anything
- `03-WORKFLOW.md`: the way from idea to live game, with a stop after each step
- `04-GAME-DESIGN.md`: loop, first minutes, goals, difficulty
- `05-ART-DIRECTION.md`: write down one look
- `06-MODELING.md`: any 3D model
- `07-BLOCKFORGE.md`: block model from a picture, set up BlockForge
- `08-UI.md`: any screen, HUD, shop, icon, phone
- `09-WORLD-AND-LOADING.md`: map, light, streaming, loading, frame rate
- `10-GAME-FEEL.md`: hits, motion, camera, creatures, vehicles
- `11-CODE-DATA-SECURITY.md`: structure, saving, network messages, receipts
- `12-MISTAKES.md`: what went wrong for us, read the part you work on
- `13-TESTING.md`: test, proof, devices, several players
- `14-MONETIZATION.md`: passes, products, prices
- `15-LAUNCH-ADS-MARKETING.md`: page text, release day
- `16-STUDIO-MCP-AND-ROJO.md`: connect Studio, files or Studio as the truth, black pictures
- `17-MEMORY.md`: what the next session must know
- `18-REPOS.md`: a library or tool for this problem
- `19-PROMPTS.md`: sentences the owner can paste
- `20-MARKET-RESEARCH.md`: read charts, take another game apart
- `21-DEEP-GAME-DEV.md`: numbers and formulas: jumps, springs, enemies, levels by rule
- `22-WEBSITE.md`: a website
- `23-GITHUB-REPO.md`: commits, README, releases
- `24-BLOCKFORGE-DEEP.md`: BlockForge data, tools, blind spots
- `25-STYLES.md`: find a style nobody else has
- `26-GENRE-RECIPES.md`: what carries a genre and what kills it
- `27-COLOR-AND-GRADIENTS.md`: palettes, contrast, gradients
- `28-SECURITY.md`: attacks and defenses
- `29-ADS.md`: campaigns: goal, budget, reading numbers
- `30-DEEP-RESEARCH.md`: find and test ideas
- `31-THUMBNAILS-AND-ART-PACKS.md`: thumbnails, icons, art pack for picture models, 3D renders
- `32-TRAILERS-SHORTS-CLIPS.md`: trailers, Shorts, captions, voice
- `33-SECOND-BRAIN.md`: notes across games in Obsidian
- `34-RARE-ITEMS.md`: rare items, swirl finishes, auras
- `35-STUDIO-METHOD.md`: brief, first playable, keep, cut, gates
- `36-ANY-AI.md`: what each AI tool reads, two AIs on one game
- `37-FIRST-MINUTES-AND-UPDATES.md`: new players leave, live numbers, plan an update
- `38-CONTINUE-A-RUN.md`: long rounds that survive a restart
- `39-GUI-STYLES.md`: rebuild a look from screenshots, ready GUI presets
- `40-THE-STUDIO.md`: who does what, how deep, how work is checked
- `41-DEEP-ANALYSIS.md`: expensive questions: requirements, budgets, failure table, statistics
- `42-READY-SYSTEMS.md`: quests, loot, trading, waves and more, ready to use
- `43-SOUND-AND-MUSIC.md`: effects, music, loudness, licenses
- `44-LEVEL-DESIGN.md`: ways, measures, tension, grey blocks
- `45-CHECKS-IN-EVERY-AI.md`: the sign, self-checks, what each tool can enforce
- `46-PLAYING-TOGETHER.md`: co-op, invites, strangers, trading
- `47-RUNNING-A-LIVE-GAME.md`: updates, events, testers, moderation, reading numbers
- `48-BRAINROT-TEMPLATE.md`: a whole collecting game: light, colors, GUI, money, order, mistakes
- `49-PROMPTING.md`: say what you want so the AI builds it, and what the AI does with a short wish
- `50-LEARN-FROM-GAMES.md`: reverse engineering: money, waiting, motion and look out of a recording

What players expect, genre by genre: `docs/genre-sheets/README.md`, then one sheet.

## Skills
`.agents/skills/<name>/SKILL.md`

- `blockforge-model`: Build a block or stud style Roblox model from a picture with BlockForge, now called ModelKit, through its MCP tools (add_parts, render_vs_picture, export_roblox)
- `game-website`: Design, build and check a website for a Roblox game or studio - landing page, press page, patch notes, wiki
- `github-repo`: Set up or clean a GitHub repo for a game, tool or kit - first commit, private repo, README, license, releases, issues, secret check before going public
- `neko-hello`: The very first meeting with the owner: say hello as a friend, explain NekoKit in a few words, ask what they want to make or renovate
- `neko-teacher`: Teach the owner Luau, Roblox Studio or game design step by step, with questions and small tasks in their own game, until they can do it alone
- `roblox-adopt-game`: Learn an existing Roblox game before changing it
- `roblox-ads`: Plan and read Roblox Ads Manager campaigns: goal, audience, budget, picture tests, results, when to pause
- `roblox-asset-prep`: Prepare pictures and sounds for Roblox before upload - fix dark fringes on icons, check sizes, make sounds equally loud, convert to ogg
- `roblox-balance`: Check the numbers of a Roblox game: damage, prices, income, progress, drop chances, exploits of the economy
- `roblox-brainrot-game`: Build a brainrot collecting game: catch funny creatures, fill a pen, earn money every second, open zones
- `roblox-bug-hunt`: Find the real cause of a Roblox bug and fix it: errors, things not loading, stuck players, wrong values, desync, broken UI
- `roblox-cut`: Finish a Roblox game: propose what to cut and what to polish, with reasons from the game itself, and set a freeze date
- `roblox-deep-analysis`: Think a big or risky thing through before building: money, saving, a new game, a big change, a problem that came back
- `roblox-deep-research`: Find, judge and cheaply test Roblox game ideas: sources with links and dates, teardown of hits and flops, 20 ideas, scores, tests with stop signs, one decision page
- `roblox-game-feel`: Improve how actions feel in Roblox: hits, swings, animation, sound, particles, camera, vehicles, enemy behavior, scares, rewards
- `roblox-game-teardown`: Study one Roblox game or a genre: numbers, first minute, loop, reasons to return, selling, look, weak spots, and what our game can learn without copying
- `roblox-gate`: Decide whether a Roblox game may go to the next stage (build, content, polish, release) and name the one next step
- `roblox-improve`: Find one thing in the code of a working Roblox game that is worth fixing, and prove the gain with a number from before and after
- `roblox-level-design`: Design where players go: levels, obbies, arenas, dungeons, race tracks, lobbies, open maps
- `roblox-modeling`: Make 3D models for Roblox: props, tools, weapons, vehicles, creatures, buildings, trees
- `roblox-monetization`: Plan, build and check fair Roblox passes, developer products, shops, prices and receipts
- `roblox-performance`: Make a Roblox game faster and load quicker: frame rate on phones, memory, server load, network, streaming, loading order, missing or late models and UI
- `roblox-playtest`: Test a Roblox game in Studio and report with proof: short check after a change or full test before release, new player view, devices, cheats, saving, multiplayer
- `roblox-polish`: Raise the quality of a Roblox game or area that already works: find what looks or feels cheap and fix the worst first, with before and after pictures
- `roblox-project-docs`: Create or update the documents of a Roblox game project (GDD, DESIGN, STATE, DECISIONS, MISTAKES, BOARD, PRODUCTS, QA, system specs)
- `roblox-prototype`: From an idea to a first playable, and safe changes after a test: one round of questions, one-page brief, small build, honest handover, keep or undo
- `roblox-references`: Turn reference pictures, screenshots or gameplay videos into concrete rules for our own Roblox game
- `roblox-release`: Prepare a Roblox release or update: readiness list, page text, icon and thumbnail plans, trailer, Shorts, ads plan, after-launch checks
- `roblox-security-review`: Attack review of a Roblox game: every way a client can reach the server, exploits against remotes, movement, economy, saves, purchases, places, free models, keys and roles
- `roblox-sound`: Plan and build the sound of a Roblox game: effects, music, ambience, loudness, which sounds may be used
- `roblox-start-game`: Start a new Roblox game from an idea
- `roblox-style-lab`: Find or invent the art style of a Roblox game so it doesn't look like every other one: 14 looks, mixes, palette, gradients, light, UI fit, three test versions
- `roblox-system`: Add or change a gameplay system in Roblox Luau: features, remotes, saving, rounds, enemies, inventories, upgrades
- `roblox-thumbnail-pack`: Make an art pack zip of the game's real models with rules and prompts for ChatGPT, Gemini or another picture model, then check the thumbnails, icons and logos it returns
- `roblox-ui`: Design or fix Roblox UI: HUD, menus, shop, prompts, icons, dialogs, loading screen, phone, PC and controller layout
- `roblox-video`: Plan, film, cut and check a Roblox page video, YouTube Short, TikTok or clip from real gameplay: story, shot list, Film camera, cut list, captions, voice, sound, upload rules
- `roblox-world`: Build or fix a Roblox map, lobby, terrain, place, path, sign or lighting
- `second-brain`: Work with the owner's Obsidian second brain: set up the vault, look up ideas and lessons, save decisions, sort the inbox, link notes, keep AI memory short

## Roles
`.agents/agents/<name>.md`

- `analyst`: Reads live numbers after a release: where new players leave, who returns, what an update or an ad changed
- `designer`: Game design: concept, loop, first minutes, goals, economy tables, balance, specs
- `economist`: Prices, income, drop odds, upgrades, pacing
- `engineer`: Hard technical problems: physics, vehicles, network, frame rate, thousands of things, math
- `growth`: Page text, icon and thumbnail plans, trailers, Shorts, ad plans, update notes
- `level_designer`: Levels, obbies, arenas, lobbies: where players go, what they see first, where it gets hard
- `modeler`: 3D models: props, tools, vehicles, creatures, buildings
- `qa`: Plays the game and reports problems with proof
- `researcher`: Finds facts: market, other games, Roblox docs, API details, references
- `reviewer`: Reads code and finds real bugs, cheats and data loss
- `scripter`: Luau for server and shared code: systems, remotes, saving, enemies, rounds, purchases
- `ui_engineer`: Screens: HUD, menus, shops, prompts, icons, phone and controller layout
- `vfx_audio`: Animation, effects, sound, camera feel
- `world_builder`: Maps, terrain, lobby, places, light, signs, paths

## Ready systems
`tools/systems/src/`, put them in with `run.py system <names>`, guide 42

- `Board`: The best players of all servers, without running into the limits of the DataStore
- `Boosts`: Things that multiply for a while
- `Brain`: What an enemy does next
- `Codes`: Codes players type in
- `Daily`: Daily gift that counts days, not hours
- `Events`: Live events with a promised end
- `Falling`: Things that fall from the sky
- `Hits`: The server's check of a hit
- `Inventory`: A bag with slots, stacks and a limit
- `Loot`: Weighted drops with a promise
- `Moments`: Reward moments in three sizes, one after the other
- `Offline`: What a player earned while they were away
- `Placement`: Building on a grid
- `Playtime`: Gifts for minutes played today
- `Quests`: Quests that change every day
- `Rounds`: The clock of a round game
- `Runs`: A long run goes on after a restart or a lost connection
- `Suspension`: Wheels on springs that stand still at 15 frames a second too
- `Together`: A goal for the whole server
- `Trade`: A trade between two players that can't be used to cheat
- `Upgrades`: Prices that grow, buying many at once, and what a level is worth
- `Waves`: Buys enemies for a wave from a budget
- `Wishes`: One value, many who want to change it

## Commands
`python tools/gamekit/run.py <command> --help`

- `add`: add rules, skills, agents, docs and tools to a game you already have (never overwrites)
- `ai`: same rules, skills and helper agents for Claude Code, Codex, Cursor, Gemini and others
- `audio`: normalize loudness and convert (ffmpeg)
- `backup`: safety copy of a game as a zip next to it
- `board`: screenshots or references -> one numbered contact sheet
- `brain`: second brain for Obsidian: copy the empty vault, or --check the links of yours
- `bundle`: hundreds of pictures in a few uploads: packs PNGs into .glb files, Studio reads the ids
- `check`: rules a script can prove, for the files you changed: Luau traps, keys, loved numbers
- `clip`: is a recording smooth? finds doubled pictures, standing and black parts, broken files (ffmpeg)
- `contrast`: can this text be read on this background? (give both ends of a gradient)
- `doctor`: check the toolchain on this machine
- `economy`: price list (json) -> minutes until each thing, and where players hit a wall
- `errors`: the Output window in plain words: what each error means, where it is, what to do
- `faults`: hides small mistakes in a copy of your code and shows which ones no test notices
- `find`: where does the kit say something about this?
- `frames`: video -> numbered frames + one contact sheet the agent can look at (ffmpeg)
- `gradient`: two colors -> steps that don't turn grey in the middle (OKLab), as a Luau line
- `gui`: ready GUI presets: list them, or put one into a game (never overwrites)
- `icon`: 512 icon + 150 px feed preview (+ circle for passes/badges) + checks
- `keep`: did a number change that the owner loves? docs/BRIEF.md against src/shared/Config
- `lint`: Roblox-specific Luau checks (strict, remotes, yields, deprecated)
- `menu`: everything with numbers to pick from
- `mesh`: reads an exported .glb back: triangles per part, missing faces, colors, UVs, places
- `new`: create a new game folder: code, rules, skills, agents, docs, tools
- `on`: is NekoKit really working here? tests rules, skills, roles, self-checks, and shows the sign
- `pack`: folders of model pictures -> art pack for a picture model: overview, readme, zip
- `page`: your whole game on one page: what works, what is next, mistakes, prices, last changes
- `palette`: extract a 5-color palette (k-means) from reference images
- `patch`: many exact changes in many files, all of them or none, and it says where the game has changed
- `pick`: which skill fits these words? For the AI, so nobody has to know skill names
- `pixel-fix`: fill transparent pixels with the nearest edge color (no fringes)
- `place`: looks into a saved Studio file: what is in it, hidden code, all scripts as files, what got lost since an older save
- `plugin`: puts the NekoKit panel into Roblox Studio: checks, light and colors as buttons
- `sheet`: pack sprites into a ≤1024 sheet + Luau rect map
- `slot`: how big, where and how tilted an item picture fills its slot, from its visible pixels
- `study`: learn from another game: measures a recording of it (first minute, sounds, numbers on screen, motion), or finds the rule behind --prices
- `swirl`: your colors -> a seamless swirl finish for blades, pets, cars, gems
- `system`: ready game systems: list them, or put some into a game (never overwrites)
- `thumb`: 1920x1080 thumbnail + safe-zone overlay + checks
- `update`: newer rules, skills, guides and tools for a game with an older kit. What you changed stays
- `video`: cut list (json) -> Short or trailer with captions, voice and music (ffmpeg)

`new`, `add`, `update`, `gui` need the full NekoKit folder, the others work inside a game.

## This game's own pages

- `docs/STATE.md`: what works, what is next, how to test. Read it first
- `docs/BRIEF.md`, `docs/GDD.md`: what the game is
- `docs/DESIGN.md`: look, colors, fonts, words
- `docs/DECISIONS.md`: what was agreed and why. Don't open it again without a reason
- `docs/MISTAKES.md`: what went wrong here
- `docs/BOARD.md`: who writes which file right now
- `docs/PRODUCTS.md`: everything with a price and its id
- `docs/QA.md`: tests and open problems
- `docs/systems/`, `docs/research/`, `docs/references/`: one page per system, facts, pictures

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
