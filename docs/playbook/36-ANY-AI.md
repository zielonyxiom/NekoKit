# 36 · Works with every AI

The kit has one set of rules, and each AI tool gets it in the form it reads. Use the tool you have, change it later, or use two.

| One truth | What it is |
|---|---|
| `AGENTS.md` | the rules |
| `.agents/skills/` | the skills, an open format that many tools share |
| `.agents/agents/` | the helper agents |
| `docs/` | guides, and what your game is. Plain text, every AI can read it |

`gamekit new` and `gamekit add` write the rest, and also the settings that let five of these tools start our checks by themselves (`45-CHECKS-IN-EVERY-AI.md`). Only for some tools: add `--ai claude,codex`.

## Your tool
| Tool | Rules | Skills | Helper agents | Force one skill |
|---|---|---|---|---|
| Claude Code | `CLAUDE.md` loads AGENTS.md | `.claude/skills`, each opens the real one | `.claude/agents` | `/roblox-ui` |
| Codex, ChatGPT app | AGENTS.md | `.agents/skills` | `.codex/agents` | `$roblox-ui` |
| Cursor | AGENTS.md | `.agents/skills` | `.claude/agents` | `/roblox-ui` |
| Gemini CLI | `.gemini/settings.json` loads AGENTS.md | `.agents/skills` | `.gemini/agents` | "Use the roblox-ui skill" |
| Antigravity | AGENTS.md | `.agents/skills` | `.agents/agents` | "Use the roblox-ui skill" |
| GitHub Copilot, VS Code | AGENTS.md | `.agents/skills` | `.github/agents` | `/roblox-ui` |
| OpenCode | AGENTS.md | `.agents/skills` | `.opencode/agents` | "Use the roblox-ui skill" |
| Windsurf, now Devin Desktop | AGENTS.md | `.agents/skills` | one role after another | "Use the roblox-ui skill" |
| Cline | AGENTS.md | `.claude/skills` | one role after another | `/roblox-ui` |

Read in each tool's own docs in December 2026. These things change: if a skill doesn't show up, look at the tool's page about skills.

**You never have to type a skill name.** Write "the shop overlaps on my phone", and the AI takes `roblox-ui` itself. Three things make sure of it: the tool knows what each skill is for, `AGENTS.md` has a list from wishes to skills, and in Claude Code, Codex, Gemini CLI and Antigravity a script reads your message on your PC and names the skill that fits. Cursor takes no words from such a script, there the list does it.
We tried the list alone with a small model (Claude Haiku) and twelve wishes, one of them in Polish: it chose fitting skills for all of them. We have not watched the script inside each tool.
The last column is only for when it chose wrong. "Use the roblox-ui skill." works everywhere.

**Checked by us:** Codex, Gemini CLI and OpenCode list the skills of a new game, and Codex and OpenCode also its rules or roles (on Linux, without an account, so no work was done with them). The rest follows the docs.

**A tool that isn't in the list,** but can read files. First message:
> Read AGENTS.md and follow it. Skills are in .agents/skills, open the one that fits the task. Helper roles are in .agents/agents.

**A chat without files** (ChatGPT, Claude, Gemini or another in the browser): it can't see your game or change it. Good for ideas, pictures and single scripts.
Upload `AGENTS.md`, `docs/GDD.md`, `docs/STATE.md`, the one guide you need and a screenshot. Copy the result back yourself.

**A small or local model, or a small plan:** one small task per chat, name the exact file, no helper agents. The rules in `AGENTS.md` are short for this reason, and scripts check what they can: guide 45. More in guide 40, part 6.

## You changed a skill or a role?
Change it in `.agents/`, then:
```console
python tools/gamekit/run.py ai
```
It renews its own files and never touches yours. `--check` only looks. `--for claude` does one tool.
The same skill is listed twice in your tool? It reads two folders. Delete the folder of the tool you don't use, for example `.claude`.

## Two AIs on one game
- One after the other is easy: both read `docs/STATE.md`, both write the end of the day into it.
- At the same time: each writes its files on `docs/BOARD.md`, one of them owns Studio, and you commit between turns.
- A strong pair: one builds, the **other** reviews. It doesn't defend its own work.
- Memory inside one tool isn't seen by the other. What matters belongs into `docs/`.

## Connect things
| | How |
|---|---|
| Roblox Studio | `16-STUDIO-MCP-AND-ROJO.md` |
| BlockForge (ModelKit) | `07-BLOCKFORGE.md` |
| Memory | `17-MEMORY.md` |
| Any MCP server | the tool's MCP settings. Most take this form: `{"mcpServers": {"name": {"command": "...", "args": ["..."]}}}`. VS Code and OpenCode use their own form |

## What differs
Not every AI is equally good at everything, and names change every month. Test instead of guessing: give two tools the same small job from your game, for example one prop and one menu, and compare the pictures.
What an agent can't do in any tool: feel whether the game is fun, test on a real phone, publish or pay for you.

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
