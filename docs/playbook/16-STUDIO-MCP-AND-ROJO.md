# 16 · Studio MCP and Rojo

## Connect Studio (choose ONE way, not both)
**A, easiest for Claude Code and Codex: Roblox's official plugin**
- Claude Code: `/plugin`, search **Roblox Studio**, install.
- Codex: `codex plugin marketplace add Roblox/roblox-studio-agent-plugin`, then `/plugins`, install **Roblox Studio**.

New session, then say "Get me set up with Roblox Studio."

**B, for every tool**: Studio → Assistant → … → Settings → MCP Servers → turn on **Enable Studio as MCP server**, and under Quick Connect turn on your tool. The list has Claude Code, Claude Desktop, Codex, Cursor, Gemini CLI, Antigravity and VS Code. Restart the tool.
Not in the list, or it doesn't work? Put this into the tool's MCP settings:
```json
{"mcpServers": {"Roblox_Studio": {"command": "cmd.exe", "args": ["/c", "%LOCALAPPDATA%\\Roblox\\mcp.bat"]}}}
```
Mac: `"command": "/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP"`, no args. Source: https://create.roblox.com/docs/studio/mcp

Check: `/mcp` in Claude Code, `codex mcp list` for Codex, the MCP page of other tools. Then ask: "list my open Roblox Studio windows".

In the same settings, choose the balanced permission preset. File access for uploads: only this game's folder. Never a Windows system folder.

## Working in Studio
1. `list_roblox_studios`: is it the right place? `get_studio_state`: Edit or Play? Is the owner playing? Then wait. Two places open: ask for the other one's state too, read the answer, and only then start a test. Never both in one go.
2. Read before writing: `search_game_tree`, `script_read`, `script_grep`.
3. Edit scripts with `multi_edit`, in one call per change. In Rojo projects edit files instead.
4. Build with `execute_luau`: small steps, everything in one named folder, printed result. Set one `ChangeHistoryService` recording so the owner can undo it.
5. Test: `start_stop_play`, `character_navigation`, `user_keyboard_input`, `user_mouse_input`, `get_console_output`.
6. Look: `screen_capture`, one at a time. Studio must be visible, not minimized.
7. Clean up: stop play, camera back, tools out.

| Problem | Do |
|---|---|
| Picture is black | Bring Studio to the front. Or `RayCam.shoot({{ from = ..., at = ... }}, 320, 200)` draws the scene with rays |
| Signs or prompts are missing in the picture | A capture can leave out `BillboardGui`s with `AlwaysOnTop`, also in Edit (seen in December 2026). Turn it off inside the playtest for the picture, never in the saved place |
| Hills cover a road after the camera jumped far | Far ground is rough until its detail has loaded. Wait about 5 seconds, then look again |
| Connection gone | Wait, list the Studios again. Don't open a second Studio |
| Long Luau call ends early | Smaller parts, `task.wait()` in loops, keep progress in an attribute |
| Script change has no effect | Modules are cached during play. Stop and start again. In a command, require a fresh clone (with a parent) |
| A setting changed from a command does nothing in the running game | `require` from a tool can give its own copy of the module. Press the real button, or build a test handle into the game |
| The camera jumps back in a playtest, but only while you test | The command tool resets the camera type after each command. Look for "changed camera type" in the log before you hunt a bug in your camera |
| A click lands on nothing | Click by the path of the button, not by screen coordinates you guessed |
| Long output or a long script comes back cut (seen at about 100,000 letters) | Read and write in parts, then compare the length with the file |
| A backup of scripts from Studio | Compare length and a checksum of every script with the live one after each copy. "Take the newest file" once picked old ones |
| Settings can't be written | Some properties need the owner's hand. Ask for exactly that one click |
| Studio freezes or crashes when a test starts, but not always | Save first. Then compare: an empty place, and the last good version of yours. Waiting a few minutes looked like a cure for us and wasn't, the cause is still unknown |
| In a test with two players a window is "not responsive" | It can say so for minutes and still answer. Ask each window directly before you give up |
| Starting a test with two players by script | `StudioTestService:ExecuteMultiplayerTestAsync(2, {})` inside `task.spawn`, because it waits until the test is over. Then speak to each window by its own id, and end it with `EndTest` from the server |
| Studio is slow | Fewer windows, no big joins, save, restart it only after the owner agrees |

Uploads (`upload_image`, meshes), `generate_*`, products and publishing use the owner's account. Ask first.

## What is in the file, and what got lost
`File, Save to File` in Studio, then:
```bash
gamekit place Game.rbxl                                  # what is in it, strange code, scripts that never start
gamekit place Game.rbxl --scripts scripts-from-studio    # every script as a file. Again later: the files follow
gamekit place Game.rbxl --against Game-yesterday.rbxl    # what is gone, changed, cut off, new
```
<img src="../pictures/place.webp" width="100%" alt="gamekit place compares two saves: a shop is gone, a script was cut off, a free tree brought strange code">

It reads the file and never changes it. Save before each big edit and compare after it: an emptied folder or a script cut in half is in the first lines. **Bring back only the lost piece:** open the old file in a second Studio window, copy, paste. Put the scripts folder into git, and every save shows what changed.
It compares names, numbers and scripts, not colors or places of parts.

## Code changes for a game that lives only in Studio
No files, no git? Then deliver changes as a list, not as loose snippets:
1. Get the scripts as files: `gamekit place Game.rbxl --scripts scripts`. Write one text file with every change, old lines and new lines:
   ```text
   ServerScriptService/Main.server.luau
   <<<<<<< SEARCH
   local PRICE = 10
   =======
   local PRICE = 25
   >>>>>>> REPLACE
   ```
   Whole lines, exactly as they stand there. No old lines: a new file. Nothing below `=======`: the lines go away. `SEARCH x2`: it must be there twice.
2. `gamekit patch changes.md scripts` looks if all of them fit, `--out copy` writes a changed **copy**, `--write` changes the folder itself. One change that doesn't fit gets named, and then nothing is written at all. A newer copy of the game tomorrow? Run the same file again: it says what is in already and where the game has changed.
3. Type check and tests run on that copy.
4. The steps for a person who does it by hand are printed from the same list, so both always say the same. Before you hand them over, count each old text in the place that is open now: exactly one match.
5. The game moved on while you worked? Merge three ways (old state, theirs, yours) and run **all** tests again on the new copy. Red tests can also mean that the stand-in for a service is older than the game.
6. Before you trust a copy as a backup, search it for the mark of cut-off output ("truncated", "...").

## A script that builds the map
Such a script is a tool and a danger: running a broken one clears the finished map and builds nothing in its place.
1. Before every larger edit export a copy of the script and compare its checksum with the live one.
2. The edit removed more than you wanted? **Stop.** Don't run the builder. Restore the script from the copy or from the last saved version first.
3. The builder should build into a new folder, count the parts, and only then replace the old one.
4. **Bringing something back:** open the older saved version, take only the lost parts and put them into the open place. Going back to the old version as a whole throws away everything made since.

## Rojo
Files on disk ↔ scripts in Studio. Good for new projects, git and several agents.
```console
rokit install                 (tools from rokit.toml)
wally install                 (packages)
rojo plugin install           (once, the Studio plugin)
rojo serve                    (leave it running, then Connect in Studio's Rojo plugin)
```
- With Rojo connected, files win. Script edits made in Studio are lost.
- Map and models stay in Studio, unless you put them into the project on purpose. The owner saves the place.
- Another game already on the port? Change `servePort` in `default.project.json`.
- Existing Studio game: don't move it to Rojo on a whim. Copy the place first, move one folder at a time, test. Rojo has a `syncback` guide.

## git
Commit after each working step. Private repo until the owner says otherwise. Place files (`.rbxl`) are binary: keep a few dated copies, not each save.
Everything else about git and GitHub: `23-GITHUB-REPO.md`.

<!-- nekokit -->
```text
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )   NekoKit
 > ^ < > ^ < > ^ <    github.com/zielonyxiom/NekoKit
```
