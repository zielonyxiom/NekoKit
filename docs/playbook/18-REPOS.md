# 18 · Repositories and tools

`setup\setup-windows.ps1` installs what you use every day and can clone all of them. Licenses were checked on December 23, 2026.
Look again before you ship something that contains their code.

**Rules**
- A repo is not a feature. Add a library when the game has the problem it solves, one at a time, and write it into `DECISIONS.md`.
- One library per job: one UI library, one network layer, one save layer.
- Take libraries through Wally or as an unchanged copy **with** its license file.
- Read what a script does before you run it. Prefer the original repo, never a re-upload.
- MIT and Apache: use freely, keep the license text. MPL: changes to its files stay open. AGPL: fine to run, careful with building on it. No license: read only.
- Skills from others can contradict this kit. The game's own `AGENTS.md` wins. Don't install five Roblox skill packs at once, every AI only has limited room for skill lists.

## Everyday tools (Rokit and winget install them)
| Tool | For |
|---|---|
| [Rokit](https://github.com/rojo-rbx/rokit) | installs the tools below in fixed versions |
| [Rojo](https://github.com/rojo-rbx/rojo) | files to Studio |
| [Wally](https://github.com/UpliftGames/wally) | packages |
| [StyLua](https://github.com/JohnnyMorganz/StyLua) · [selene](https://github.com/Kampfkarren/selene) | format, lint |
| [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) | types and checks |
| [Lune](https://github.com/lune-org/lune) · [Luau](https://github.com/luau-lang/luau) | run Luau outside Studio |
| [Playwright MCP](https://github.com/microsoft/playwright-mcp) | your AI can look at web pages |
| FFmpeg, Blender, Node.js, Python, git | video and sound, models, servers, this kit, history |

## PrepKit by nyaridev
[github.com/nyaridev/prepkit](https://github.com/nyaridev/prepkit), MIT, Windows. Two jobs every game needs:
- **Pixel Fix**: removes the dark or light fringe around transparent pictures. Icons, particles, decals.
- **Audio Convert**: makes all sounds equally loud and converts them. Needs FFmpeg.

Download `PrepKit.exe` from its Releases page for the window with drag and drop, or let your AI use its command line:
```console
prepkit.cmd pixel-fix <file or folder> --recursive --output folder --json
prepkit.cmd audio-convert <file or folder> --convert ogg --json
```
**Careful**: without `--output folder` or `--output prefix`, Pixel Fix overwrites the pictures. Audio always goes into `normalized/`.
Our own `gamekit pixel-fix` and `gamekit audio` do the same two jobs in Python and never overwrite by default. Use one of them, not both on the same file.

## Two companions we recommend
1. **[MSayib/roblox-dev-skill](https://github.com/MSayib/roblox-dev-skill)**: what the engine can do **today**. 20 short guides, each checked against a dated Studio version.
2. **[SaifMHAlrefay/game-design-studio](https://github.com/SaifMHAlrefay/game-design-studio)**: deep design knowledge with sources.

`setup-windows.ps1` can put both into `%USERPROFILE%\.agents\skills`. This kit says how **you** work, they know the facts. For special jobs copy single skills from
RoDesignerAI (effects, Blender export, NPCs) or kogical (audio, input, server authority), not all of them.

## Install and use
| Repo | License | What for |
|---|---|---|
| [zielonyxiom/modelkit](https://github.com/zielonyxiom/modelkit) | MIT | BlockForge, now ModelKit: picture to block model, MCP server for AI agents |
| [nyaridev/prepkit](https://github.com/nyaridev/prepkit) | MIT | PrepKit: Pixel Fix and Audio Convert, Windows app and command line for agents |
| [Chrrxs/robloxstudio-mcp](https://github.com/Chrrxs/robloxstudio-mcp) | MIT | other Studio connection: breakpoints, several players, profiler, video. Not together with the official one on the same job |

## Skills and plugins for your AI
| Repo | License | What for |
|---|---|---|
| [Roblox/roblox-studio-agent-plugin](https://github.com/Roblox/roblox-studio-agent-plugin) | MIT | official Studio plugin for Claude Code and Codex (install as plugin) |
| [kogical/roblox-skills](https://github.com/kogical/roblox-skills) | MIT | Roblox agent skills |
| [RoDesignerAI/roblox-skills](https://github.com/RoDesignerAI/roblox-skills) | MIT | Roblox agent skills, strong on design |
| [m4bwav/roblox-agent](https://github.com/m4bwav/roblox-agent) | MIT | Roblox agent setup |
| [Jaksenc/icon-design](https://github.com/Jaksenc/icon-design) | MIT | matching icon sets (install as plugin) |
| [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) | MIT | good taste for web pages, not for game UI |
| [Nutlope/hallmark](https://github.com/Nutlope/hallmark) | MIT | web pages that don't look machine-made |
| [ibelick/skills](https://github.com/ibelick/skills) | MIT | UI review and DESIGN.md skills |
| [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md) | MIT | examples of DESIGN.md |
| [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify) | Apache-2.0 | map of a big code base |
| [Donchitos/Claude-Code-Game-Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) | MIT | studio method and genre sheets for Claude Code. What fits Roblox is in `35-STUDIO-METHOD.md` and `docs/genre-sheets/` |
| [obsidianmd/obsidian-skills](https://github.com/obsidianmd/obsidian-skills) | MIT | official Obsidian skills: links, fields, tables, command line (install as plugin) |
| [MSayib/roblox-dev-skill](https://github.com/MSayib/roblox-dev-skill) | MIT | current engine facts, 20 guides, checked against a dated Studio version (our first choice for API facts) |
| [SaifMHAlrefay/game-design-studio](https://github.com/SaifMHAlrefay/game-design-studio) | MIT | deep game design: feel, levels, economy, playtesting, case studies (our first choice for design) |
| [janestreet/agent_skills](https://github.com/janestreet/agent_skills) | MIT | a strict tutor that teaches by asking. Our skill `neko-teacher` is made from it, for Roblox |
| [excaldev/ro-engineer](https://github.com/excaldev/ro-engineer) | MIT | project-aware engineering skill |
| [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) | Apache-2.0 | more than 80 game skills for many engines, with a router |
| [EL4CTEO/roblox-skills](https://github.com/EL4CTEO/roblox-skills) | MIT | 23 skills, every code example is type-checked against the current engine |
| [TabooHarmony/roblox-brain](https://github.com/TabooHarmony/roblox-brain) | MIT | only the facts an AI gets wrong about Roblox, 23 short files, good for small models |
| [PROROBLOX43/roblox-devkit-ai](https://github.com/PROROBLOX43/roblox-devkit-ai) | MIT | audits a project for cheats and coming engine changes, for Claude Code |

## Deep game dev: read and learn
| Repo | License | What for |
|---|---|---|
| [Roblox/creator-docs](https://github.com/Roblox/creator-docs) | CC BY 4.0, code MIT | all official Roblox docs as Markdown, your AI can search them offline |
| [Quenty/NevermoreEngine](https://github.com/Quenty/NevermoreEngine) | MIT | hundreds of modules from a long-running Roblox developer: cameras, ragdolls, animation, math |
| [Auburn/FastNoiseLite](https://github.com/Auburn/FastNoiseLite) | MIT | noise for terrain, caves, biomes. Read the algorithms, or port with license |
| [mxgmn/WaveFunctionCollapse](https://github.com/mxgmn/WaveFunctionCollapse) | MIT | the source of many level generators |
| [munificent/game-programming-patterns](https://github.com/munificent/game-programming-patterns) | mixed, read LICENSE | the book about game code patterns, free to read at gameprogrammingpatterns.com |
| [EgoMoose/Articles](https://github.com/EgoMoose/Articles) | no license: read only | CFrame, rotation and camera math for Roblox |
| [JonahPWR/Open-Source-Roblox-Games](https://github.com/JonahPWR/Open-Source-Roblox-Games) | MIT | small complete place files to open and read |
| [awesome-roblox/awesome-roblox](https://github.com/awesome-roblox/awesome-roblox) | no license: read only | link list for Roblox developers |
| [ellisonleao/magictools](https://github.com/ellisonleao/magictools) | MIT | huge link list: art, sound, tools, engines |
| [rodrigo-guerraa/roblox-hub](https://github.com/rodrigo-guerraa/roblox-hub) | MIT | lessons from shipped games: UI traps, rigs, saving, Open Cloud, with drop-in systems |
| [ferdiokt/roblox-agentic-boilerplate](https://github.com/ferdiokt/roblox-agentic-boilerplate) | MIT | a stricter agent team with fixed stages, good to compare with guide 40 |

## Libraries for the game
| Repo | License | What for |
|---|---|---|
| [MadStudioRoblox/ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | Apache-2.0 | saving with session lock (already in the starter project) |
| [MadStudioRoblox/Replica](https://github.com/MadStudioRoblox/Replica) | Apache-2.0 | server state to client (already in the starter project) |
| [centau/vide](https://github.com/centau/vide) | MIT | UI library used by the starter project |
| [dphfox/Fusion](https://github.com/dphfox/Fusion) | MIT | other UI library |
| [jsdotlua/react-lua](https://github.com/jsdotlua/react-lua) | MIT | React for Roblox |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | MIT | Trove, Signal, Shake and more small modules |
| [Ukendio/jecs](https://github.com/Ukendio/jecs) | MIT | entity component system for thousands of things |
| [evaera/roblox-lua-promise](https://github.com/evaera/roblox-lua-promise) | MIT | promises |
| [littensy/ripple](https://github.com/littensy/ripple) | MIT | springs and motion |
| [littensy/charm](https://github.com/littensy/charm) | MIT | state atoms |
| [1ForeverHD/ZonePlus](https://github.com/1ForeverHD/ZonePlus) | MIT | zones the player enters |
| [1ForeverHD/TopbarPlus](https://github.com/1ForeverHD/TopbarPlus) | MPL-2.0 + credit rule | buttons in the top bar |
| [evaera/cmdr](https://github.com/evaera/cmdr) | MIT | admin command line |
| [1Axen/blink](https://github.com/1Axen/blink) | MIT | typed network code from a schema |
| [red-blox/zap](https://github.com/red-blox/zap) | MIT | typed network code from a schema |
| [Fraktality/spr](https://github.com/Fraktality/spr) | MIT | spring motion in one line |
| [SirMallard/Iris](https://github.com/SirMallard/Iris) | MIT | debug windows and live tuning sliders |
| [centau/ecr](https://github.com/centau/ecr) | MIT | entity component system, small and typed |
| [matter-ecs/matter](https://github.com/matter-ecs/matter) | MIT | entity component system with a debugger |
| [stravant/goodsignal](https://github.com/stravant/goodsignal) | MIT | the classic signal module |
| [osyrisrblx/t](https://github.com/osyrisrblx/t) | MIT | runtime type checks |
| [boatbomber/BoatTEST](https://github.com/boatbomber/BoatTEST) | MPL-2.0 | test runner |
| [Intelfy-Co/rbx-headless](https://github.com/Intelfy-Co/rbx-headless) | MIT | run Luau tests with simulated players without Studio (needs Rust to build) |

## Market and research
| Repo | License | What for |
|---|---|---|
| [IvanKuria/bloxscout](https://github.com/IvanKuria/bloxscout) | MIT | MCP server with live Roblox game data |
| [erastushs/bloxatlas](https://github.com/erastushs/bloxatlas) | Apache-2.0 | momentum rankings |
| [Sirrseals03/roblox-trend-tracker](https://github.com/Sirrseals03/roblox-trend-tracker) | no license: read only, don't copy | hourly player counts with GitHub Actions |
| [Panniantong/Agent-Reach](https://github.com/Panniantong/Agent-Reach) | MIT | lets agents read social sites |

## Art helpers
| Repo | License | What for |
|---|---|---|
| [anupamdas2012/voxel-builder](https://github.com/anupamdas2012/voxel-builder) | MIT | voxel editor in the browser |
| [harukaappscreate/Voxel-Lab](https://github.com/harukaappscreate/Voxel-Lab) | MIT | pictures to voxel experiments |
| [shader-effects-inc/shaders](https://github.com/shader-effects-inc/shaders) | MIT | effects for web pages and trailers, not in the game |
| [KayKit-Game-Assets/KayKit-Dungeon-Remastered-1.0](https://github.com/KayKit-Game-Assets/KayKit-Dungeon-Remastered-1.0) | CC0 | free low-poly dungeon models, good to study proportions |
| [KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0) | CC0 | free rigged low-poly characters |
| [ahujasid/mcp-for-blender](https://github.com/ahujasid/mcp-for-blender) | GPL | MCP server that lets an AI drive an open Blender |
| [EL4CTEO/blender-skills](https://github.com/EL4CTEO/blender-skills) | MIT | 28 Blender skills with tools that render and check the export |

## Video, voice and pictures
| Repo | License | What for |
|---|---|---|
| [SYSTRAN/faster-whisper](https://github.com/SYSTRAN/faster-whisper) | MIT | speech to text with word times, for captions |
| [jianfch/stable-ts](https://github.com/jianfch/stable-ts) | MIT | steadier word times for captions |
| [thewh1teagle/kokoro-onnx](https://github.com/thewh1teagle/kokoro-onnx) | MIT | computer voice on your own PC, check the license of the voice model too |
| [WyattBlue/auto-editor](https://github.com/WyattBlue/auto-editor) | Unlicense | cuts silent parts out of long recordings |
| [danielgatis/rembg](https://github.com/danielgatis/rembg) | MIT | removes picture backgrounds, each of its models has its own license |
| [artemnovitckii/claude-animation-skills](https://github.com/artemnovitckii/claude-animation-skills) | MIT | animated Shorts made by code, without footage |

Not in the list: [Remotion](https://github.com/remotion-dev/remotion) makes videos from code, but has its own license that is not free for every company.

## Only to read or self-host
| Repo | License | What for |
|---|---|---|
| [rojo-rbx/rojo](https://github.com/rojo-rbx/rojo) | MPL-2.0 | files to Studio sync (installed by Rokit, clone only to read) |
| [plastic-labs/honcho](https://github.com/plastic-labs/honcho) | AGPL-3.0 | memory server, only for self-hosting |

## Which one when
| Problem | Take |
|---|---|
| Players lose data or duplicate items | ProfileStore |
| UI code is a mess | Vide or Fusion or react-lua, whichever you understand |
| Connections leak | Trove from RbxUtil |
| 1,000 enemies | jecs |
| Network too heavy, measured | Blink or Zap |
| Admin commands | Cmdr |
| "Is the player in this area" | ZonePlus, or a simple distance check |
| Block models from pictures | ModelKit |
| Fringes on icons, sounds not equally loud | PrepKit or `gamekit` |
| Agent writes outdated Roblox code | roblox-dev-skill, EL4CTEO/roblox-skills, creator-docs |
| Small model that gets Roblox facts wrong | roblox-brain |
| Test with 50 players, or a save that fails, without Studio | rbx-headless |
| Tune feel while playing | Iris sliders |

## What we left out on purpose
More than one big skill pack at the same time: five packs that all say something about saving confuse a model and cost space. Take **one** companion pack, and only if you miss something.
Knit and ProfileService (older, replaced by simpler or newer ones), big multi-agent frameworks (the AI tools have subagents), and every "free full game kit" with unknown origin.

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
