<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/banner-dark.webp">
    <img src="brand/banner-light.webp" width="100%" alt="prepkit. Everything your coding agent needs to build good Roblox games. A tray with eight low-poly tools: brick, book, camera, axe, controller, magnifier, brush and wrench.">
  </picture>
</p>

<p align="center">
  <a href="START-HERE.md"><b>Start here</b></a> &nbsp;·&nbsp;
  <a href="#what-is-in-the-tray">What is in it</a> &nbsp;·&nbsp;
  <a href="#models-from-code">Models</a> &nbsp;·&nbsp;
  <a href="docs/playbook">Guides</a> &nbsp;·&nbsp;
  <a href="docs/playbook/12-MISTAKES.md">Our mistakes</a> &nbsp;·&nbsp;
  <a href="LICENSE">MIT</a>
</p>

Rules, skills, tools and a starter game for **Codex**. Your agent plans first, looks at what it built, tests it, and doesn't repeat the mistakes we already made. It fits any kind of game, because the first page makes it ask what **your** game needs.

## Start

New game:
```console
gamekit.cmd new "My Game" ..\MyGame
```
A game you already have. Nothing gets overwritten:
```console
gamekit.cmd add ..\MyGame
```
Then open `codex` in that folder and type `$roblox-start-game` or `$roblox-adopt-game`. On Mac and Linux it is `./gamekit.sh`.
First time? [START-HERE.md](START-HERE.md) goes through the setup step by step.

## What is in the tray

<table>
  <tr>
    <td width="50%" valign="top"><img src="brand/things/book.webp" width="96" alt=""><br><b>24 guides</b><br>Rules, antirules, design, art, security, launch. Short pages, read only when needed.<br><a href="docs/playbook">Open the playbook</a></td>
    <td width="50%" valign="top"><img src="brand/things/brick.webp" width="96" alt=""><br><b>Starter game</b><br>Saving, checked network messages, shop receipts, UI, light presets, tests.<br><a href="base">Look inside</a></td>
  </tr>
  <tr>
    <td valign="top"><img src="brand/things/axe.webp" width="96" alt=""><br><b>3D models</b><br>Built by script, in Blender, in Studio or from a picture with BlockForge.<br><a href="docs/playbook/06-MODELING.md">Modeling guide</a></td>
    <td valign="top"><img src="brand/things/camera.webp" width="96" alt=""><br><b>Eyes for the agent</b><br>Screenshots, videos and references become pictures that Codex can read.<br><a href="docs/playbook/16-STUDIO-MCP-AND-ROJO.md">Studio, MCP and Rojo</a></td>
  </tr>
  <tr>
    <td valign="top"><img src="brand/things/lens.webp" width="96" alt=""><br><b>Bug hunting</b><br>Find the cause, fix it, prove it, write the lesson down.<br><a href="docs/playbook/12-MISTAKES.md">Mistakes that cost us days</a></td>
    <td valign="top"><img src="brand/things/pad.webp" width="96" alt=""><br><b>Game feel</b><br>Numbers for jumps, hits, cameras, enemies and progress.<br><a href="docs/playbook/21-DEEP-GAME-DEV.md">Deep game dev</a></td>
  </tr>
  <tr>
    <td valign="top"><img src="brand/things/brush.webp" width="96" alt=""><br><b>Screens and websites</b><br>Menus that fit a phone, centered icons, a page for your game.<br><a href="docs/playbook/08-UI.md">UI</a> · <a href="docs/playbook/22-WEBSITE.md">Website</a></td>
    <td valign="top"><img src="brand/things/wrench.webp" width="96" alt=""><br><b>Setup and tools</b><br>Windows installer that asks first, and 59 checked repos with their licenses.<br><a href="docs/playbook/18-REPOS.md">Repos</a> · <a href="docs/playbook/23-GITHUB-REPO.md">Your own repo</a></td>
  </tr>
</table>

## Models from code

This axe is [35 lines of Python](tools/blender/example_axe.py) and 384 triangles. The tool shows it from every side before it goes into a game. The things in the banner were [made the same way](brand/render.py).

<img src="tools/blender/example_turnaround.jpg" width="100%" alt="The example axe from the front, right, back, left, three-quarter and top">

## Ask for it by name

Type the skill in Codex, then say what you want. All 20 are in [`agent/AGENTS.md`](agent/AGENTS.md), and [ready prompts](docs/playbook/19-PROMPTS.md) are there to copy.

| I want to | Skill |
|---|---|
| plan a new game | `$roblox-start-game` |
| write or clean up the game's docs | `$roblox-project-docs` |
| build a system with saving and checks | `$roblox-system` |
| make a model | `$roblox-modeling` or `$blockforge-model` |
| fix a bug | `$roblox-bug-hunt` |
| make it look better | `$roblox-polish` |
| make a website | `$game-website` |
| set up a GitHub repo | `$github-repo` |

For big jobs there are ten helper agents: researcher, designer, scripter, UI engineer, modeler, world builder, effects and sound, tester, reviewer, growth.

## Folders

```text
docs/playbook/    the guides
agent/            what Codex reads in your game: AGENTS.md, skills, agents
base/             the starter game
tools/gamekit/    command line: pictures, sounds, video frames, icons, code check
tools/studio/     Studio: build, check, outlines, floating things
tools/client/     in the game: one popup at a time, centered icons, phone areas
tools/blender/    models by script
setup/            installer and repo list
brand/            pictures of this page
```

<details>
<summary><b>Tests, and what is not tested yet</b></summary>

```console
python -m unittest discover -s tools/gamekit/tests
luau tests/icon.luau
cd base && luau tests/run.luau
```
The kit was checked on Linux. A fresh Windows PC, Codex itself and the first Play in Studio are still open. The honest list is at the end of [START-HERE.md](START-HERE.md).

</details>

MIT. Work by others is listed in [CREDITS.md](CREDITS.md). Not made by or connected with Roblox or OpenAI.
