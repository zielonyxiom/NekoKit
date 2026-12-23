# Roblox Prepkit

Rules, guides, skills, agents, tools and a starter project that make a coding agent (Codex) build better Roblox games. Fits any genre.

**New here? Open [START-HERE.md](START-HERE.md).**

```console
gamekit.cmd new "My Game" ..\MyGame       a new game with everything in it
gamekit.cmd add ..\ExistingGame           rules, skills and tools for a game you have, never overwrites
gamekit.cmd doctor                        what is installed, what is missing
```
Mac and Linux: `./gamekit.sh`.

| Folder | What is in it |
|---|---|
| `docs/playbook/` | 24 short guides: rules, antirules, design, modeling, BlockForge, UI, world, feel, security, mistakes, tests, money, launch, MCP, memory, repos, prompts, research, deep game dev, website, GitHub |
| `agent/` | what Codex reads in your game: `AGENTS.md`, 20 skills, 10 agents |
| `base/` | starter game: saving, network with checks, shop receipts, UI, light presets, tests, empty project docs |
| `tools/gamekit/` | command line tool: pictures, sounds, video to frames, icons, thumbnails, code check |
| `tools/studio/` | Studio tools: model building, check, outlines, world check, ray camera |
| `tools/client/` | game modules: screen manager, icons that are always centered, phone safe areas, "is it drawn yet" |
| `tools/blender/` | low-poly models by script, with a turnaround picture |
| `setup/` | installer for Windows, list of 59 checked repositories with licenses |

## By job
| I want to | Guide | Skill |
|---|---|---|
| Write the game's docs | `03-WORKFLOW` | `$roblox-project-docs` |
| Fix a bug | `12-MISTAKES`, `13-TESTING` | `$roblox-bug-hunt` |
| Make 3D models | `06-MODELING`, `07-BLOCKFORGE` | `$roblox-modeling`, `$blockforge-model` |
| Make a website | `22-WEBSITE` | `$game-website` |
| Set up a repo | `23-GITHUB-REPO` | `$github-repo` |

## Tests
```console
python -m unittest discover -s tools/gamekit/tests
luau tests/icon.luau
cd base && luau tests/run.luau
```
What is untested is written at the end of [START-HERE.md](START-HERE.md). License: MIT, other people's work in [CREDITS.md](CREDITS.md).
