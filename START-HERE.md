# Start here

```text
   /\_/\
  ( o.o )/    NekoKit
_/  >  <
```

This kit makes your AI work like a small game studio, and like a friend. It has rules, guides, skills, 14 studio roles, ready systems, a starter project and tools.
It fits any game. Our own games were a car crash game, a tree clicker and a co-op survival game. Your game can be completely different.

You need: Windows, Roblox Studio and one AI coding tool: Claude Code, Codex, Cursor, Gemini CLI, Antigravity, Copilot, OpenCode, Windsurf, Cline or another that can read files. About 15 minutes.
What each of them reads: `docs/playbook/36-ANY-AI.md`.

## 1. Unpack
Unpack the zip to a simple place, for example `Documents\NekoKit`.

## 2. Install the tools
Double click **`INSTALL.cmd`**. Windows may warn about a file from the internet: "More info", "Run anyway". Read the script first if you like, it is `setup\setup-windows.ps1`.

It asks which AI you use and how much you want:
| Answer | What you get |
|---|---|
| 1 easy | what everybody needs, without more questions |
| 2 choose | it asks before each part |
| 3 all | also research tools, icon plugin, PrepKit. It still asks before Honcho, Blender and all repositories |

| Part | Do you need it? |
|---|---|
| Basics, your AI, Roblox Studio for your AI | Yes |
| Rokit and Rojo | Yes for a new game. For a game you build only in Studio: no |
| Two companion skills, ModelKit (BlockForge), PrepKit | Recommended |
| Research and browser, icon plugin, Blender | When you need them |
| Honcho memory | Recommended, but read this: it sends your chats to Honcho's cloud |
| All other repositories | To learn from. Takes the most space |

Only look, without changing anything: open PowerShell in this folder and type
```powershell
powershell -ExecutionPolicy Bypass -File setup\setup-windows.ps1 -DryRun
```

## 3. Your game
Double click **`NekoKit.cmd`**.

**A new game:** number 1. Name, folder, your AI. Done.
**A game you have:** number 2. It makes a safety copy, never overwrites your files and doesn't touch your code. Game only in Studio? Make an empty folder, save the place into it (File, Save to File), and use that folder.

Then start your AI **in the game's folder**: type `claude`, `codex` or `gemini` there, or open the folder in your editor. Say yes when it asks whether you trust the folder. In Codex also type `/hooks` once and approve them, so the checks can run.

Write:
> Hello!

It shows the NekoKit sign, tells you what it can do, and asks what you want: a new game, renovate yours, a new GUI, repair something, or anything else.

From then on just write what you want, in normal words. You never have to type the name of a skill or a command, the AI picks what it needs by itself.

**Is it on?** The answer starts with `(=^.^=) NekoKit ... is ON` and a code. In `NekoKit.cmd`, "my games", you see the same code. No sign? Write: "Run the NekoKit check."

New game with files (Rojo), in the game's folder:
```powershell
rokit install
wally install
rojo serve
```
`rokit install` stops with "not marked as trusted"? Then the tools were not installed with `INSTALL.cmd`. Run `rokit trust rojo-rbx/rojo UpliftGames/wally Kampfkarren/selene JohnnyMorganz/StyLua JohnnyMorganz/luau-lsp lune-org/lune` once, these are the makers of the tools.
Leave this window open. In Studio: new Baseplate, save it, Plugins, Rojo, **Connect**.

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
Just say it. You don't have to remember any names:

| Write for example | Your AI then |
|---|---|
| "I have no idea what to build" | searches and tests ideas |
| "my game looks like every other game" | finds a look of your own |
| "I need a thumbnail" | makes an art pack for a picture model, or renders one |
| "make a Short from my recordings" | plans and cuts it |
| "can hackers get in?" | attacks your game and reports |
| "should we add trading?" | thinks it through on one page first |
| "add quests and a daily gift" | uses the ready systems, guide `42-READY-SYSTEMS.md` |
| "help me with my ads" | plans them and reads the numbers. You pay and publish |

Two things you start yourself, also in the menu of `NekoKit.cmd`:

| You want | Type |
|---|---|
| the newest kit for a game | `.\gamekit.cmd update ..\MyGame` |
| one place for ideas and lessons of all games | `.\gamekit.cmd brain "..\Second Brain"`, then guide `33-SECOND-BRAIN.md` |

## Honest list: what we have not tested
- The easy installation runs on a fresh Windows PC at GitHub after each change and once a week, up to a new game that builds. What it can't show there: Roblox Studio with Rojo's plugin, the questions the installer asks, and signing in to your AI.
- The starter game was played in Studio on a PC and as a phone, alone and not published. Not tested: real saving and coming back, two players, buying something for real, and the live switches of a published game.
- We use Claude Code every day. The files for the other tools follow their docs from December 2026, but we have not worked with this kit in each of them. Codex, Gemini CLI and OpenCode do find the skills of a new game.
- The self-checks were tested with the messages each AI tool sends, not inside all of these tools.
- The ready systems pass their tests, and all but the newest (`Events`, `Together`, `Wishes`) ran in Studio. They were not played inside a finished game with many players yet.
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
