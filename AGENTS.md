# AGENTS.md: this folder is the kit, not a game

Someone opened the NekoKit itself. Don't build a game in here.

**First answer:** run `python tools/gamekit/run.py on --short` and copy the sign it prints. Never invent it. If there is no file `.nekokit/hello`, say hello as `agent/.agents/skills/neko-hello/SKILL.md` describes, in their language, then ask what they want. They may be a beginner: do the commands for them, explain in one sentence what happens.
Everything in one list: `docs/playbook/MAP.md`. Search: `python tools/gamekit/run.py find <words>`.

**The user wants to make a game:** ask for the name and whether a game already exists, then run
`gamekit.cmd new "Name" ..\Name` or `gamekit.cmd add ..\Folder` (Mac, Linux: `./gamekit.sh`). `add` makes a safety copy first. Tell them to open the game's folder and start their AI there.
The rules for games are in `agent/AGENTS.md`, not here.

**The user wants setup help:** follow `START-HERE.md`. Run `setup/setup-windows.ps1 -DryRun` first and explain it. Install only what they say yes to.

**The user wants to improve the kit:**
- `docs/playbook/` guides, `agent/` what every AI reads in a game. Rules, skills and roles exist once, `tools/gamekit/gamekit/ai.py` makes the form for each tool. Write for every AI, not for one, `base/` starter game, `systems/` ready game systems, `gui-styles/` GUI presets, `tools/`, `setup/`.
- Works for every genre. Our own games are only examples and are marked *Example*.
- No names, ids, keys, local paths or private links. No code from others without its license and a line in `CREDITS.md`.
- Short, simple English. No em-dashes. `agent/AGENTS.md` stays under 12 KB.
- A new lesson goes to `docs/playbook/12-MISTAKES.md` as: what happened, cause, rule.
- Standing rule of the owner: whatever makes one of their games better comes in here too, after each update. General words, proven things only, never the game's names, ids, numbers, code or models.
- Our own scripts, settings and guides carry the cat signature: run `python tools/sign.py` after adding one. Name and cats live in `tools/gamekit/gamekit/cats.py`. How the pages look: `brand/README.md`. Files by others keep their own header.
- `showcase/` holds pictures and small videos only, with their own license. Never the game's models.
- `brain/` is an empty template. Nobody's real notes go in there.
- A new repository: read it first, check the license file, then add a row to `setup/repos.txt` and `docs/playbook/18-REPOS.md`.
- New skill: folder in `agent/.agents/skills/`, its row in the list of `agent/AGENTS.md`, and its words with one real sentence in `tools/gamekit/gamekit/pick.py`, so nobody has to type its name. What an AI must always read stays short: a rule that a script can check belongs into `tools/gamekit/gamekit/check.py`, not into a text. New role: file in `agent/.agents/agents/`, only `name` and `description` on top.
- After a new guide, skill, role, system or command: `python tools/kitmap.py`.
- Before you say done: the tests from `README.md`, `stylua --check base/src tools systems`, then `new` and `add` into a temporary folder.
- Write the change into `CHANGELOG.md`. Its first sentence shows up on the front page.
- Counts, version, date and news in `README.md` stand between `<!-- auto:... -->` marks. GitHub fills them after every push with `tools/readme.py`, so never edit them by hand. A new guide, skill, agent or command appears there by itself until you give it its own row.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
