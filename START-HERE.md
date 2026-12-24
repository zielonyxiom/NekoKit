# Start here

```text
   /\_/\
  ( o.o )/    NekoKit
_/  >  <
```

This kit teaches your AI how to make good Roblox games with you. It has rules, guides, skills, helper agents, a starter project and tools.
It fits any game. Our own games were a car crash game, a tree clicker and a co-op survival game. Your game can be completely different.

You need: Windows, Roblox Studio and one AI coding tool: Claude Code, Codex, Cursor, Gemini CLI, Antigravity, Copilot, OpenCode, Windsurf, Cline or another that can read files. About 15 minutes.
What each of them reads: `docs/playbook/36-ANY-AI.md`.

## 1. Unpack
Unpack the zip to a simple place, for example `Documents\NekoKit`. Open that folder, click into the address bar, type `powershell`, press Enter.

## 2. Install the tools
First only look. This changes nothing:
```powershell
powershell -ExecutionPolicy Bypass -File setup\setup-windows.ps1 -DryRun
```
Then install. It asks before each part, answer `y` or `n`:
```powershell
powershell -ExecutionPolicy Bypass -File setup\setup-windows.ps1
```
It asks which AI you use first. Without the question: `-Ai claude`, `-Ai codex`, `-Ai claude,codex` or `-Ai other`.

| Part | Do you need it? |
|---|---|
| Basics, your AI, Roblox Studio for your AI | Yes |
| Rokit and Rojo | Yes for a new game. For a game you build only in Studio: no |
| Two companion skills, ModelKit (BlockForge), PrepKit | Recommended |
| Research and browser, icon plugin, Blender | When you need them |
| Honcho memory | Recommended, but read this: it sends your chats to Honcho's cloud |
| All other repositories | To learn from. Takes the most space |

Close the window and open a new one afterwards. Then check:
```powershell
.\gamekit.cmd doctor
```

## 3a. New game
```powershell
.\gamekit.cmd new "My Game" ..\MyGame
cd ..\MyGame
git init
rokit install
wally install
rojo serve
```
Leave this window open. In Studio: new Baseplate, save it, Plugins, Rojo, **Connect**. Open a second PowerShell window in `MyGame` and start your AI there (`claude`, `codex`, `gemini`), or open the folder in your editor.
Say yes when it asks whether you trust the folder, otherwise it ignores part of the kit. Then write:
> Use the roblox-start-game skill. My game: ... Games I like: ... because ...

## 3b. You already have a game
Make a copy of your place file first. Then:
```powershell
.\gamekit.cmd add ..\MyExistingGame
cd ..\MyExistingGame
```
Start your AI in this folder. Game only in Studio? Make an empty folder for it and use that. `add` never overwrites your files and doesn't touch your code. Then write:
> Use the roblox-adopt-game skill. Look at the game that is open in Studio. Don't change anything yet.

## 4. Connect your AI with Studio
- **Claude Code:** `/plugin`, search **Roblox Studio**, install, new session, then write "Get me set up with Roblox Studio."
- **Codex:** `/plugins`, install **Roblox Studio**, `/new`, then write the same.
- **Others:** in Studio: Assistant, …, Settings, MCP Servers, turn on **Enable Studio as MCP server** and your tool under Quick Connect. Restart the tool.

Test: "List my open Studio windows and take a screenshot."
Problems: `docs/playbook/16-STUDIO-MCP-AND-ROJO.md`.

## 5. Show your AI the game. This matters most
- Paste screenshots into the chat.
- Let it take its own: "Take screenshots of the lobby from the player's eyes and tell me what looks bad."
- Video: `python tools\gamekit\run.py frames clip.mp4` makes one picture out of it that every AI can read.
- References: put pictures into `docs\references\` and write **what** you like about each.
- One complaint, exactly: what, where, when. "The axe hangs out of the button on my phone" beats "UI is bad".

## 6. Good habits
1. New big topic, new session. Your AI reads the docs again and knows where you were.
2. At the end of the day: "Update STATE, DECISIONS and MISTAKES."
3. Let it show pictures, not only say "done".
4. Test yourself on a real phone and with a friend. No agent can do that for you.
5. For big jobs: "Use separate agents: modeler, ui_engineer, scripter. Then reviewer and qa." It is faster but uses more of your limit.
6. You publish, you pay, you type passwords. Never paste passwords, cookies or keys into a chat.

Ready prompts for everything: `docs/playbook/19-PROMPTS.md`.

## 7. When the basics work
| You want | Type or open |
|---|---|
| an idea that is worth building | `roblox-deep-research` |
| a look that isn't like every other game | `roblox-style-lab` |
| thumbnails from ChatGPT or another picture model | `roblox-thumbnail-pack` |
| a trailer or a Short | `roblox-video` |
| to know if cheaters can get in | `roblox-security-review` |
| ads | `roblox-ads` |
| one place for ideas and lessons of all games | `.\gamekit.cmd brain "..\Second Brain"`, then `docs/playbook/33-SECOND-BRAIN.md` |

## Honest list: what we have not tested
- The kit was checked on Linux: installer flow with stand-in programs, starter project build, tools and tests. **Not** on a fresh Windows PC.
- The starter project builds with Rojo. The packages from Wally could not be downloaded in our test, so the first `wally install` and the first Play in Studio are yours. Parts of it come from games that run.
- We use Claude Code every day. The files for the other tools follow their docs from December 2026, but we have not worked with this kit in each of them. Codex, Gemini CLI and OpenCode do find the skills of a new game.
- The film camera (`Film.luau`), auras (`Aura.luau`) and the newest light setups were checked as code, but not played in Studio.
- The Obsidian skills inside the AI tools. The vault itself is plain text files.
- Honcho runs for us with Claude Code, not with other tools.

If something doesn't work, show your AI this folder and the error. It has its own `AGENTS.md` and can fix the kit.

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
