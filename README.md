<p align="center">
  <img src="brand/banner.webp" width="100%" alt="NekoKit. Good Roblox games, built with any AI. An indigo Japanese shop curtain with a lucky cat drawn in letters, holding a red brick.">
</p>

<p align="center">
  <a href="#start"><b>Start</b></a> &nbsp;·&nbsp;
  <a href="#what-it-can-make"><b>Showcase</b></a> &nbsp;·&nbsp;
  <a href="#what-it-teaches-your-ai">Wrong and right</a> &nbsp;·&nbsp;
  <a href="#what-is-in-the-kit">What is in it</a> &nbsp;·&nbsp;
  <a href="#the-guides">Guides</a> &nbsp;·&nbsp;
  <a href="#the-skills">Skills</a> &nbsp;·&nbsp;
  <a href="#the-tools">Tools</a> &nbsp;·&nbsp;
  <a href="docs/playbook/36-ANY-AI.md">Your AI</a> &nbsp;·&nbsp;
  <a href="#what-it-cannot-do">Limits</a> &nbsp;·&nbsp;
  <a href="LICENSE">MIT</a>
</p>

<p align="center">
  <a href="showcase/intro.mp4"><img src="showcase/intro.webp" width="100%" alt="Moving introduction: this is NekoKit, it turns your AI into a Roblox game studio. You say what you want, your AI builds a truck from 348 parts, menus in 6 styles, scenes from a real game."></a>
  <br><sub>NekoKit in 27 seconds. <a href="showcase/intro.mp4">With music, in full quality</a></sub>
</p>

NekoKit turns **your AI** into a small Roblox game studio on your PC. It works with Claude Code, Codex, Cursor, Gemini CLI, Antigravity, GitHub Copilot, OpenCode, Windsurf, Cline, and any other tool that can read files. You bring the idea. The kit gives the agent rules, 14 studio roles, working methods, tools, ready systems and a starter game, so it plans first, looks at what it built, tests it, and avoids the mistakes we already made.

It is for people who make Roblox games with an AI agent, alone or with friends, from the first game to a live one. It doesn't push one kind of game: before anything gets built, the agent asks what **your** game needs and leaves out the rest.

<!-- auto:status -->
**Version 2.23.0** · changed January 1, 2027 · 50 guides · 38 skills · 14 agents · 39 commands · 69 genre sheets
<!-- /auto -->

[![Tests](https://github.com/zielonyxiom/NekoKit/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/zielonyxiom/NekoKit/actions/workflows/tests.yml) [![Installer](https://github.com/zielonyxiom/NekoKit/actions/workflows/install.yml/badge.svg?branch=main)](https://github.com/zielonyxiom/NekoKit/actions/workflows/install.yml) The kit on Windows and Linux, a new game made from it, and the installer on a fresh PC.

**What is new**
<!-- auto:news -->
- **2.23.0** Trailers like in the cinema, and the lessons of a long release day.
- **2.22.0** Gift rain, meteors and giants without the usual faults.
- **2.21.2** Three small lessons about looks, from a finished game.
<!-- /auto -->

[All changes](CHANGELOG.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-start-dark.webp">
  <img src="brand/line-start-light.webp" width="100%" alt="">
</picture>

## Start

You need Windows, Roblox Studio and one AI coding tool. No experience needed.

1. **[Download the kit](https://github.com/zielonyxiom/NekoKit/archive/refs/heads/main.zip)** and unpack it, for example to `Documents\NekoKit`.
2. Double click **`INSTALL.cmd`**. It shows every step and what it installs.
3. Double click **`NekoKit.cmd`** and pick "make a new game" or "work on a game I already have". An old game gets a safety copy first.
4. Start your AI in the game's folder and **say hello**. It tells you what it can do and asks what you want to make.

<p align="center"><img src="docs/pictures/menu.webp" width="62%" alt="The menu of NekoKit.cmd: make a new game, work on a game I already have, my games, put something ready into a game, search, bye"></p>

[START-HERE.md](START-HERE.md) explains each step. Do you like commands more?
```console
gamekit.cmd new "My Game" ..\MyGame
gamekit.cmd add ..\GameIAlreadyHave
```
On Mac and Linux the command is `./gamekit.sh`, and you install the tools yourself.

## Is it really on?

Your AI starts its first answer with a sign like this:
```text
(=^.^=) NekoKit 2.23.0 is ON - 37 skills, team of 14 - sign 7F3A
```
<img src="docs/pictures/on.webp" width="100%" alt="Terminal: gamekit on checks rules, skills, team, guides, code check, your AI and self-checks">

It is a test, not a sentence: the code at the end comes from today's date and the kit files in your game. `gamekit on` shows you the same code. If something is missing, it says what.

**Rules that check themselves.** A small model forgets rules, so scripts look at the work: Luau traps, keys in files, unsafe network code, numbers you said you love. They cost nothing from your AI plan, and only what they find is read by the AI.

| Your AI | What happens |
|---|---|
| Claude Code, Codex, Gemini CLI, Cursor, Antigravity | Checked by itself while it works, before it stops, and at every commit. Codex needs your yes once: type `/hooks` |
| Copilot, OpenCode, Windsurf, Cline, others | Asked to run the checks. Git refuses a commit with new mistakes |

An example, a new file with three mistakes that AIs like to make. The kit names each one before you press Play:

<img src="docs/pictures/check.webp" width="100%" alt="Terminal: gamekit check finds a loop that freezes the game, saving without pcall, and LocalPlayer on the server">

And when something is red in Studio's Output window, `gamekit errors` says it in plain words, with the line of code and what to do:

<img src="docs/pictures/errors.webp" width="100%" alt="Terminal: gamekit errors explains attempt to index nil, Infinite yield possible and a full saving queue">

**Is something gone?** `gamekit place` opens a saved Studio file without Studio. It lists what is missing since an older save, and finds code that hides in free models:

<img src="docs/pictures/place.webp" width="100%" alt="Terminal: gamekit place compares two saves. A shop is gone, a script was cut off, and a free tree brought code that loads something from somebody else's account">

**Say:** "part of my map is gone, compare it with the old save"

Scripts can't check fun or taste. [How the checks work](docs/playbook/45-CHECKS-IN-EVERY-AI.md) · [How the studio works](docs/playbook/40-THE-STUDIO.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-showcase-dark.webp">
  <img src="brand/line-showcase-light.webp" width="100%" alt="">
</picture>

## What it can make

One real example for each kind of work. All of it is from our own game, built by an AI agent with the methods in this kit. Only the game icon was drawn by ChatGPT, from an art pack like the one this kit makes.

### Videos

<table>
  <tr>
    <td width="76%"><a href="showcase/trailer.mp4"><img src="showcase/trailer-preview.webp" width="100%" alt="Moving preview of the trailer: snowy camp, chopping, night, monsters, logo"></a></td>
    <td width="24%"><a href="showcase/short.mp4"><img src="showcase/short-preview.webp" width="100%" alt="Moving preview of the vertical Short with captions"></a></td>
  </tr>
  <tr>
    <td><b>Trailer</b>, 59 seconds. Click, then download, to watch it whole with sound</td>
    <td><b>Short</b>, 39 seconds, computer voice</td>
  </tr>
</table>

**Say:** "make a trailer from my recordings" &nbsp;·&nbsp; Read: [trailers, Shorts and clips](docs/playbook/32-TRAILERS-SHORTS-CLIPS.md)

### Thumbnails

<table>
  <tr>
    <td width="50%"><img src="showcase/thumbnail-1.webp" width="100%" alt="Thumbnail in two halves: a crying lumberjack with a zero dollar axe, then the same one grinning with a glowing rainbow axe and a truck"></td>
    <td width="50%"><img src="showcase/thumbnail-2.webp" width="100%" alt="Thumbnail: a grinning lumberjack chops a tree, a thin monster with a black hat waits right behind it, a red arrow points at it"></td>
  </tr>
  <tr>
    <td width="50%"><img src="showcase/thumbnail-3.webp" width="100%" alt="Thumbnail: four friends at a campfire, a red arrow points at the one with claws, text 1 is fake"></td>
    <td width="50%"><img src="showcase/thumbnail-4.webp" width="100%" alt="Thumbnail: two scared lumberjacks flee on a red truck at night, a werewolf and other monsters behind them, text Night 10"></td>
  </tr>
</table>

Built by an AI agent from our game's own models, posed, lit and rendered in Blender by script. The other way works too: `gamekit pack` makes an art pack, and a picture model draws from it, like [our game icon](showcase/game-icon.webp).

**Say:** "I need a thumbnail" &nbsp;·&nbsp; Read: [thumbnails and art packs](docs/playbook/31-THUMBNAILS-AND-ART-PACKS.md) · [what an art pack looks like](showcase/art-pack.webp)

### Models and rare items

<img src="showcase/aurora-axes.webp" width="100%" alt="Four low-poly axes with swirling blue, red, green and purple blades and shards circling around them">
<img src="showcase/epic-axes.webp" width="100%" alt="Eight epic axes: a beehive, a scorpion tail, a ghost lantern, gears, a wave, a living tree, a star and a rainbow crystal">

**Say:** "build me a legendary sword" &nbsp;·&nbsp; Read: [modeling](docs/playbook/06-MODELING.md) · [rare items](docs/playbook/34-RARE-ITEMS.md)

### Creatures and vehicles

<table>
  <tr>
    <td width="50%"><img src="showcase/vampire.webp" width="100%" alt="A vampire with a red and black coat and long claws"></td>
    <td width="50%"><img src="showcase/truck.webp" width="100%" alt="A red log truck from four sides"></td>
  </tr>
  <tr>
    <td width="50%"><img src="showcase/werewolf.webp" width="100%" alt="A werewolf comes up the road at night"></td>
    <td width="50%"><img src="showcase/scarecrow.webp" width="100%" alt="A tall scarecrow with a glowing eye in the fog"></td>
  </tr>
</table>

**Say:** "make a monster for the night" &nbsp;·&nbsp; Read: [modeling](docs/playbook/06-MODELING.md) · [game feel](docs/playbook/10-GAME-FEEL.md)

### Worlds and light

<img src="showcase/lobby.webp" width="100%" alt="A snowy lobby with shops, leaderboards and a big 3D logo">
<table>
  <tr>
    <td width="50%"><img src="showcase/camp-day.webp" width="100%" alt="The camp by day with a big wooden house, snowman and candy canes"></td>
    <td width="50%"><img src="showcase/camp-night.webp" width="100%" alt="The same camp at night, lit by lamps and fire"></td>
  </tr>
  <tr>
    <td width="50%"><img src="showcase/mine.webp" width="100%" alt="An ice cave with glowing blue crystals"></td>
    <td width="50%"><img src="showcase/ufo.webp" width="100%" alt="A green beam lifts a player over a frozen lake"></td>
  </tr>
</table>

The kit brings 16 kinds of light. One line of code, or one click in the panel below. The same small house in four of them:

<table>
  <tr>
    <td width="50%"><img src="docs/pictures/light-bright-sim.webp" width="100%" alt="Bright Sim: a small tea house by day under a clear blue sky"><br><b>Bright Sim</b></td>
    <td width="50%"><img src="docs/pictures/light-golden-hour.webp" width="100%" alt="Golden Hour: long shadows and a warm horizon"><br><b>Golden Hour</b></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/pictures/light-sunset.webp" width="100%" alt="Sunset: pink and orange sky, glowing windows"><br><b>Sunset</b></td>
    <td width="50%"><img src="docs/pictures/light-moon-night.webp" width="100%" alt="Moon Night: dark blue sky, warm light from the windows"><br><b>Moon Night</b></td>
  </tr>
</table>

[See all 16](docs/pictures/lights.webp)

**Say:** "my map looks empty" &nbsp;·&nbsp; Read: [world and loading](docs/playbook/09-WORLD-AND-LOADING.md) · [style lab](docs/playbook/25-STYLES.md)

### Menus

<table>
  <tr>
    <td width="50%"><img src="showcase/menu-axes.webp" width="100%" alt="Axe shop with five axes, power bars and prices"></td>
    <td width="50%"><img src="showcase/menu-sell.webp" width="100%" alt="Lumber yard menu with one big sell button"></td>
  </tr>
  <tr>
    <td width="50%"><img src="showcase/menu-skins.webp" width="100%" alt="Skin menu with a big preview"></td>
    <td width="50%"><img src="showcase/menu-robots.webp" width="100%" alt="Robot menu with levels"></td>
  </tr>
</table>

**Say:** "redo my shop, like this screenshot" &nbsp;·&nbsp; Read: [UI](docs/playbook/08-UI.md)

### Ready GUI presets

Whole sets of screens you can put into your game: code, icons and motion. Click one to see all its screens.

<table>
  <tr>
    <td width="50%"><a href="gui-styles/jelly-pop/README.md#the-screens"><img src="gui-styles/jelly-pop/preview/cover.webp" width="100%" alt="Jelly Pop: shop, collection book and free gift"></a><br><b>Jelly Pop</b>: round and loud, for simulators</td>
    <td width="50%"><a href="gui-styles/night-harbor/README.md#the-screens"><img src="gui-styles/night-harbor/preview/cover.webp" width="100%" alt="Night Harbor: exclusive store, event pass and daily login"></a><br><b>Night Harbor</b>: dark glass, fishing and winter events</td>
  </tr>
  <tr>
    <td width="50%"><a href="gui-styles/sunny-patch/README.md#the-screens"><img src="gui-styles/sunny-patch/preview/cover.webp" width="100%" alt="Sunny Patch: upgrade tree, shop and index"></a><br><b>Sunny Patch</b>: garden, comic letters, upgrade tree</td>
    <td width="50%"><a href="gui-styles/pixel-keep/README.md#the-screens"><img src="gui-styles/pixel-keep/preview/cover.webp" width="100%" alt="Pixel Keep: battle HUD, heroes and the secret boss"></a><br><b>Pixel Keep</b>: pixel art, heroes and bosses</td>
  </tr>
  <tr>
    <td width="50%"><a href="gui-styles/tip-off/README.md#the-screens"><img src="gui-styles/tip-off/preview/cover.webp" width="100%" alt="Tip Off: basketball match HUD, title and shop"></a><br><b>Tip Off</b>: basketball by night</td>
    <td width="50%"><a href="gui-styles/neon-arena/README.md#the-screens"><img src="gui-styles/neon-arena/preview/cover.webp" width="100%" alt="Neon Arena: match HUD, spins and the choice of six sports"></a><br><b>Neon Arena</b>: six sports, styles and ranks</td>
  </tr>
</table>

**Say:** "put Night Harbor into my game" &nbsp;·&nbsp; Read: [all presets](gui-styles/README.md) · [GUI styles](docs/playbook/39-GUI-STYLES.md)

### Icons and badges

<img src="showcase/items.webp" width="100%" alt="Sixteen item icons made from 3D models">
<img src="showcase/badges.webp" width="100%" alt="Ten round game badges">

**Say:** "make icons for my items" &nbsp;·&nbsp; Read: [UI](docs/playbook/08-UI.md) · [release](docs/playbook/15-LAUNCH-ADS-MARKETING.md)

[How each picture was made, and who may use it](showcase/README.md)

## What it teaches your AI

An AI without rules often builds the left side. These are pictures from the guides, and your AI reads the reason behind each one.

<img src="docs/pictures/window.webp" width="100%" alt="Left, wrong: the game shines through and twelve small cards touch. Right: dark and blurred behind, four big cards with gaps">
<img src="docs/pictures/reward.webp" width="100%" alt="Left, wrong: eight messages around a new pet. Right: the pet large, one name, one number">

<details>
<summary><b>Three more</b>: phone, colors, models</summary>

<img src="docs/pictures/phone.webp" width="100%" alt="Left, wrong: buttons under the walking thumb, the jump button and Roblox's own buttons. Right: all of them moved to free places">
<img src="docs/pictures/value.webp" width="100%" alt="The same scene in color and in grey. Left, wrong: house, path and coin melt into the hill. Right: all three stay visible">
<img src="docs/pictures/holes.webp" width="100%" alt="A small house looks finished from the front. From behind, with the inside painted pink, a whole wall is missing">

</details>

Read: [UI](docs/playbook/08-UI.md) · [game feel](docs/playbook/10-GAME-FEEL.md) · [color](docs/playbook/27-COLOR-AND-GRADIENTS.md) · [modeling](docs/playbook/06-MODELING.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-flow-dark.webp">
  <img src="brand/line-flow-light.webp" width="100%" alt="">
</picture>

## How a game gets made

1. **Ask.** Your AI asks about the idea, the players and games you like.
2. **Write.** Design, state and decisions go into `docs/` of your game. The next session reads them and goes on from there.
3. **Show.** You get pictures of the look and a small playable piece before the big work starts.
4. **Build.** One feature at a time, quick for small things, with a [deep analysis](docs/playbook/41-DEEP-ANALYSIS.md) before the expensive ones.
5. **Prove.** Screenshots and tests, not only "done".
6. **Learn.** A mistake becomes a rule in your game's docs.

Your AI keeps the notes, and `gamekit page` puts them on one page in your browser. **Say:** "give me an overview of my game".

<img src="docs/pictures/page.webp" width="100%" alt="A page about an example game: numbers, next steps, what is broken, what works, not tested yet, mistakes in the code">

You publish, you pay, you decide. The rules forbid the agent to do that for you.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-contents-dark.webp">
  <img src="brand/line-contents-light.webp" width="100%" alt="">
</picture>

## What is in the kit

<table>
  <tr>
    <td width="50%" valign="top"><img src="brand/tile-guides.webp" width="72" alt=""><br><b><!-- auto:guides -->50<!-- /auto --> guides</b><br>Rules, design, looks, security, ads, videos. Your AI reads only the ones a task needs.<br><a href="#the-guides">See all</a></td>
    <td width="50%" valign="top"><img src="brand/tile-starter.webp" width="72" alt=""><br><b>Starter game</b><br>Saving, checked network messages, shop receipts, game passes, messages on screen, statistics, light and color presets, tests that GitHub runs by itself.<br><a href="base">Look inside</a></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="brand/tile-models.webp" width="72" alt=""><br><b>3D models</b><br>By script, in Blender, in Studio, or from a picture with BlockForge.<br><a href="docs/playbook/06-MODELING.md">Modeling</a></td>
    <td width="50%" valign="top"><img src="brand/tile-film.webp" width="72" alt=""><br><b>Eyes and film</b><br>Screenshots and videos become sheets your AI can read. Gameplay becomes trailers and Shorts.<br><a href="docs/playbook/32-TRAILERS-SHORTS-CLIPS.md">Videos</a></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="brand/tile-bugs.webp" width="72" alt=""><br><b>Bug hunting</b><br>Find the cause, fix it, prove it, write the lesson down.<br><a href="docs/playbook/12-MISTAKES.md">Our mistakes</a></td>
    <td width="50%" valign="top"><img src="brand/tile-feel.webp" width="72" alt=""><br><b>Game feel</b><br>Numbers for jumps, hits, cameras, enemies and progress.<br><a href="docs/playbook/21-DEEP-GAME-DEV.md">Deep game dev</a></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="brand/tile-looks.webp" width="72" alt=""><br><b>Looks and screens</b><br>14 styles, <!-- auto:palettes -->20<!-- /auto --> palettes, menus that fit a phone, thumbnails that show the real game.<br><a href="docs/playbook/25-STYLES.md">Style lab</a></td>
    <td width="50%" valign="top"><img src="brand/tile-setup.webp" width="72" alt=""><br><b>Setup</b><br>A Windows installer with visible steps, a menu, and <!-- auto:repos -->76<!-- /auto --> checked repositories.<br><a href="START-HERE.md">Start here</a></td>
  </tr>
</table>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-looks-dark.webp">
  <img src="brand/line-looks-light.webp" width="100%" alt="">
</picture>

## Your game, your look

A horror game and a cafe shouldn't share one style. The starter game has these <!-- auto:palettes -->20<!-- /auto --> palettes, <!-- auto:lights -->16<!-- /auto --> light setups and matching gradients. The [style lab](docs/playbook/25-STYLES.md) describes 14 looks, how to mix them, and how to find one that nobody else has. [Genre recipes](docs/playbook/26-GENRE-RECIPES.md) do the same for how a game plays.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/looks-dark.webp">
  <img src="brand/looks-light.webp" width="100%" alt="The color palettes of the kit with names and moods, from Clean White to Clash. Each shows its main, second, accent, dark and light color.">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-blocks-dark.webp">
  <img src="brand/line-blocks-light.webp" width="100%" alt="">
</picture>

## BlockForge, explained

[BlockForge](https://github.com/zielonyxiom/modelkit), now called ModelKit, builds block models through an agent. Our guide explains it from the inside, so another model, agent or person can use it well: how a model is stored, what every tool changes, how groups and mirrors work, and which mistakes its own check doesn't see. We read its code and ran the examples in the real app. This is one of them:

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/blockforge-dark.webp">
  <img src="brand/blockforge-light.webp" width="100%" alt="Left: the calls add_parts, mirror_part, check_geometry and export_roblox. Right: the market stand they build, with a purple roof and a blue potion, from four sides.">
</picture>

[Set it up](docs/playbook/07-BLOCKFORGE.md) · [How it works inside](docs/playbook/24-BLOCKFORGE-DEEP.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-models-dark.webp">
  <img src="brand/line-models-light.webp" width="100%" alt="">
</picture>

## Models from code

The kit contains two complete examples. This rare axe is [a short Python script](tools/blender/example_swirl_axe.py), 692 triangles, and its finish comes from four colors and one command:
```console
gamekit.cmd swirl "#07132E" "#0B4F8C" "#12A5C9" "#7CF5D8" --seed 7 --out swirl.png
```
<img src="tools/blender/example_swirl_turnaround.jpg" width="100%" alt="The example axe with a blue swirl blade from the front, right, back, left, three-quarter and top">

The [simple axe](tools/blender/example_axe.py) shows the same method for everyday things. The tool pictures every model from six sides before it goes into a game.

## Ready systems

The rules of things that many games need, tested, without a look of their own. Your AI connects them with your saving and draws the screen in your style.

| For | Systems |
|---|---|
| Coming back | `Daily` · `Quests` · `Codes` · `Offline` · `Playtime` |
| Getting better | `Upgrades` · `Inventory` · `Boosts` |
| Luck, trade, fame | `Loot` · `Trade` · `Board` |
| Big moments, live events, one goal for all | `Moments` · `Events` · `Falling` · `Together` · `Wishes` |
| Action | `Waves` · `Rounds` · `Hits` · `Brain` |
| Building, long rounds, vehicles | `Placement` · `Runs` · `Suspension` |

```console
gamekit.cmd system Quests,Daily,Loot ..\MyGame
```
[What each one does, and sets for your genre](docs/playbook/42-READY-SYSTEMS.md). 

## Buttons inside Studio

A small panel for Roblox Studio, for the things you want to click yourself. It finds what hangs in the air or will fall, and flies you there. It changes light and colors, and Ctrl+Z takes everything back.

<img src="docs/pictures/panel.webp" width="100%" alt="The NekoKit panel beside a small tea house: it found a kite that hangs in the air and a barrel that will fall">

`gamekit.cmd plugin` puts it in, then restart Studio and click NekoKit in the tab Plugins. It sends nothing anywhere and touches no scripts. **Say:** "put the NekoKit panel into my Studio"

## Prices you can see

Write your prices into a small file, and `gamekit economy` plays them for three kinds of players, with gifts, events and boosts. Before:

<img src="docs/pictures/economy.webp" width="100%" alt="Timeline of a price list with five things: long red walls between them and grey time with nothing left to buy">

After more things and better prices:

<img src="docs/pictures/economy-better.webp" width="100%" alt="The better price list: something new every few minutes for all three kinds of players">

It is arithmetic and not a player, so compare it with a real test. **Say:** "are my prices good?" &nbsp;·&nbsp; Read: [game design](docs/playbook/04-GAME-DESIGN.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-memory-dark.webp">
  <img src="brand/line-memory-light.webp" width="100%" alt="">
</picture>

## A second brain

Ideas, lessons and scripts that belong to no single game need a home too. [`brain/`](brain) is an empty Obsidian vault with templates, a colored graph and rules for any AI that opens it.
```console
gamekit.cmd brain "..\Second Brain"
```
[The guide](docs/playbook/33-SECOND-BRAIN.md) shows how to use it, and when game docs, Obsidian or Honcho is the right memory.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-guides-dark.webp">
  <img src="brand/line-guides-light.webp" width="100%" alt="">
</picture>

## The guides

There are <!-- auto:guides -->50<!-- /auto --> short pages. Read what you need, in any order.

<details open>
<summary><b>Begin here</b>: how the kit works, rules, mistakes, prompts</summary>

| Guide | What you get |
|---|---|
| [00 Fit the kit to the game](docs/playbook/00-ADAPT-TO-THIS-GAME.md) | Fit the kit to **your** game: size, genre, mood, device. What to leave out |
| [01 Rules](docs/playbook/01-RULES.md) | What always holds, with the reason |
| [02 Anti-rules](docs/playbook/02-ANTIRULES.md) | What an agent must never do, and what to do instead |
| [03 Workflow: from idea to live game](docs/playbook/03-WORKFLOW.md) | From idea to live game, step by step, with a stop after each |
| [35 Studio method](docs/playbook/35-STUDIO-METHOD.md) | One round of questions, one-page brief, first playable, keep, cut, gates |
| [36 Works with every AI](docs/playbook/36-ANY-AI.md) | What Claude Code, Codex, Cursor, Gemini, Copilot and others read, and two AIs on one game |
| [40 The studio](docs/playbook/40-THE-STUDIO.md) | 14 roles, how deep a job goes, how work gets checked |
| [45 Checks that run by themselves](docs/playbook/45-CHECKS-IN-EVERY-AI.md) | The sign, what scripts check, which AI can be forced |
| [Map](docs/playbook/MAP.md) | Every guide, skill, role, system and command in one line each, made for AIs |
| [12 Our mistakes](docs/playbook/12-MISTAKES.md) | What went wrong for us: what happened, cause, rule |
| [19 Prompts to paste](docs/playbook/19-PROMPTS.md) | Prompts to copy for every kind of work |

</details>

<details>
<summary><b>Find and design a game</b>: ideas, market, genres, numbers, levels</summary>

| Guide | What you get |
|---|---|
| [30 Deep research](docs/playbook/30-DEEP-RESEARCH.md) | Where ideas come from, how to judge them, cheap tests with a stop sign |
| [20 Market and other games](docs/playbook/20-MARKET-RESEARCH.md) | Read charts and take other games apart without copying them |
| [04 Game design](docs/playbook/04-GAME-DESIGN.md) | Loop, first minutes, goals, difficulty, playing together |
| [26 Genre recipes](docs/playbook/26-GENRE-RECIPES.md) | 15 groups of genres: what carries each one and what kills it |
| [Genre sheets](docs/genre-sheets/README.md) | <!-- auto:sheets -->69<!-- /auto --> genres in detail, by [Donchitos](https://github.com/Donchitos/Claude-Code-Game-Studios) (MIT), with a key for reading them on Roblox |
| [21 Deep game dev](docs/playbook/21-DEEP-GAME-DEV.md) | Numbers for jumps, hits, cameras, enemies, progress, generated worlds |
| [41 Deep analysis](docs/playbook/41-DEEP-ANALYSIS.md) | Think like engineers before an expensive step: requirements, budgets, what can fail |
| [44 Level design](docs/playbook/44-LEVEL-DESIGN.md) | Ways, measures, tension, grey blocks first |
| [46 Playing together](docs/playbook/46-PLAYING-TOGETHER.md) | Co-op, invites, strangers, trading |

</details>

<details>
<summary><b>Look and sound</b>: style, color, models, menus, worlds, music</summary>

| Guide | What you get |
|---|---|
| [25 Style lab](docs/playbook/25-STYLES.md) | 14 looks from classic studs to ink and paper, and how to invent your own |
| [05 Art direction](docs/playbook/05-ART-DIRECTION.md) | One look, written down, so every model fits |
| [27 Color, palettes and gradients](docs/playbook/27-COLOR-AND-GRADIENTS.md) | Palettes, contrast, gradients that don't turn grey in the middle |
| [06 Modeling](docs/playbook/06-MODELING.md) | Shapes, joints, triangles, checks from every side |
| [34 Rare items](docs/playbook/34-RARE-ITEMS.md) | Shapes, swirl finishes and auras for the items everybody wants |
| [07 BlockForge](docs/playbook/07-BLOCKFORGE.md) | Set up BlockForge and build a model from a picture |
| [24 BlockForge from the inside](docs/playbook/24-BLOCKFORGE-DEEP.md) | How BlockForge works inside: data, tools, worked examples, its blind spots |
| [08 UI](docs/playbook/08-UI.md) | HUD, menus, shops and icons that fit a phone |
| [09 World, performance and loading](docs/playbook/09-WORLD-AND-LOADING.md) | Maps, light, streaming, loading, frame rate |
| [10 Game feel: motion, sound, camera, creatures](docs/playbook/10-GAME-FEEL.md) | Motion, sound, camera, creatures |
| [43 Sound and music](docs/playbook/43-SOUND-AND-MUSIC.md) | What needs a sound, loudness, music that follows the game, licenses |

</details>

<details>
<summary><b>Build it safely</b>: code, saving, security, ready systems, testing</summary>

| Guide | What you get |
|---|---|
| [11 Code, data, security](docs/playbook/11-CODE-DATA-SECURITY.md) | Structure, saving, network messages, receipts |
| [28 Security](docs/playbook/28-SECURITY.md) | Attacks and defenses, from remotes to free models to your own account |
| [38 Let a run go on](docs/playbook/38-CONTINUE-A-RUN.md) | Long rounds survive a restart or a lost connection |
| [42 Ready systems](docs/playbook/42-READY-SYSTEMS.md) | Twenty-three tested parts, and how to connect them |
| [39 GUI styles](docs/playbook/39-GUI-STYLES.md) | Rebuild a look from screenshots, with ready screens to take |
| [13 Testing](docs/playbook/13-TESTING.md) | What to test, on what, and what counts as proof |
| [16 Studio MCP and Rojo](docs/playbook/16-STUDIO-MCP-AND-ROJO.md) | Your AI sees and drives Studio, files sync into it |

</details>

<details>
<summary><b>Release and grow</b>: shop, page, ads, thumbnails, videos, updates</summary>

| Guide | What you get |
|---|---|
| [14 Earning fairly](docs/playbook/14-MONETIZATION.md) | Sell fairly: passes, products, prices, honest offers |
| [15 Release and page](docs/playbook/15-LAUNCH-ADS-MARKETING.md) | Page, release day, the first evening |
| [29 Managing ads](docs/playbook/29-ADS.md) | Ads Manager: goal, audience, budget, when to pause |
| [31 Thumbnails and art packs](docs/playbook/31-THUMBNAILS-AND-ART-PACKS.md) | Prompts for picture models, and a zip with your real models for them |
| [32 Trailers, Shorts and clips](docs/playbook/32-TRAILERS-SHORTS-CLIPS.md) | Film, cut, captions, voice, sound, upload |
| [37 First ten minutes and updates](docs/playbook/37-FIRST-MINUTES-AND-UPDATES.md) | Where new players leave, what to fix first, how to update a live game |
| [47 Running a live game](docs/playbook/47-RUNNING-A-LIVE-GAME.md) | Change numbers without publishing, errors, restarts, rules per country, languages, badges |
| [22 A website for the game](docs/playbook/22-WEBSITE.md) | A page for the game |

</details>

<details>
<summary><b>Keep it together</b>: memory, notes, repositories</summary>

| Guide | What you get |
|---|---|
| [17 Memory between sessions](docs/playbook/17-MEMORY.md) | What a new session must know, and where it is written |
| [33 Second brain](docs/playbook/33-SECOND-BRAIN.md) | Obsidian and AI: notes that link, with an empty vault to copy |
| [18 Repositories and tools](docs/playbook/18-REPOS.md) | <!-- auto:repos -->76<!-- /auto --> checked repositories with license and purpose |
| [23 The project on GitHub](docs/playbook/23-GITHUB-REPO.md) | Your project on GitHub: commits, README, releases |
<!-- auto:new-guides -->

| Guide | |
|---|---|
| [48 Template: brainrot collecting game](docs/playbook/48-BRAINROT-TEMPLATE.md) | new |
| [49 Writing good prompts](docs/playbook/49-PROMPTING.md) | new |

<!-- /auto -->

</details>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-skills-dark.webp">
  <img src="brand/line-skills-light.webp" width="100%" alt="">
</picture>

## The skills

**You never have to type these names.** Write what you want in normal words, like "the shop overlaps on my phone" or "make me a cool sword", and your AI picks the right skill by itself. In most tools a small script on your PC helps it choose. The list is only here so you see what it can do. [Example wishes](docs/playbook/19-PROMPTS.md)

<details>
<summary><b>All <!-- auto:skills -->38<!-- /auto --> skills</b></summary>

| | Skill | What it does |
|---|---|---|
| **Plan** | [`roblox-start-game`](agent/.agents/skills/roblox-start-game/SKILL.md) | asks a few questions, sets the direction, writes the first docs |
|  | [`neko-hello`](agent/.agents/skills/neko-hello/SKILL.md) | the first hello: what it can do, what do you want to make |
|  | [`roblox-prototype`](agent/.agents/skills/roblox-prototype/SKILL.md) | from an idea to a first playable, then safe changes |
|  | [`roblox-adopt-game`](agent/.agents/skills/roblox-adopt-game/SKILL.md) | learns a game you already have, before it changes anything |
|  | [`roblox-deep-research`](agent/.agents/skills/roblox-deep-research/SKILL.md) | finds and tests ideas, ends with one decision page |
|  | [`roblox-deep-analysis`](agent/.agents/skills/roblox-deep-analysis/SKILL.md) | one page before money, saving or a big change |
|  | [`roblox-game-teardown`](agent/.agents/skills/roblox-game-teardown/SKILL.md) | takes one game or genre apart |
|  | [`roblox-references`](agent/.agents/skills/roblox-references/SKILL.md) | turns pictures and videos into rules for your game |
|  | [`roblox-project-docs`](agent/.agents/skills/roblox-project-docs/SKILL.md) | writes and cleans up the game's docs |
| **Make** | [`roblox-style-lab`](agent/.agents/skills/roblox-style-lab/SKILL.md) | finds a look of your own, with three versions to compare |
|  | [`roblox-modeling`](agent/.agents/skills/roblox-modeling/SKILL.md) | props, vehicles, creatures, buildings |
|  | [`blockforge-model`](agent/.agents/skills/blockforge-model/SKILL.md) | block models from a picture |
|  | [`roblox-world`](agent/.agents/skills/roblox-world/SKILL.md) | maps, lobby, terrain, light |
|  | [`roblox-level-design`](agent/.agents/skills/roblox-level-design/SKILL.md) | ways, places and tension, in grey blocks first |
|  | [`roblox-ui`](agent/.agents/skills/roblox-ui/SKILL.md) | screens for phone, PC and controller |
|  | [`roblox-system`](agent/.agents/skills/roblox-system/SKILL.md) | a feature with saving, checks and a cheat test |
|  | [`roblox-game-feel`](agent/.agents/skills/roblox-game-feel/SKILL.md) | hits, sound, camera, animation |
|  | [`roblox-sound`](agent/.agents/skills/roblox-sound/SKILL.md) | which sound, how loud, when music changes |
|  | [`roblox-asset-prep`](agent/.agents/skills/roblox-asset-prep/SKILL.md) | pictures and sounds ready for upload |
| **Check** | [`roblox-bug-hunt`](agent/.agents/skills/roblox-bug-hunt/SKILL.md) | finds the cause first, then fixes it |
|  | [`roblox-playtest`](agent/.agents/skills/roblox-playtest/SKILL.md) | plays it and brings proof |
|  | [`roblox-performance`](agent/.agents/skills/roblox-performance/SKILL.md) | frame rate, memory, loading |
|  | [`roblox-balance`](agent/.agents/skills/roblox-balance/SKILL.md) | damage, prices, progress against their goals |
|  | [`roblox-gate`](agent/.agents/skills/roblox-gate/SKILL.md) | ready for the next stage? Names one next step |
|  | [`roblox-security-review`](agent/.agents/skills/roblox-security-review/SKILL.md) | attacks your own game |
|  | [`roblox-polish`](agent/.agents/skills/roblox-polish/SKILL.md) | finds what looks cheap, fixes the worst first |
|  | [`roblox-improve`](agent/.agents/skills/roblox-improve/SKILL.md) | one improvement in the code, proven with a number before and after |
| **Release** | [`roblox-cut`](agent/.agents/skills/roblox-cut/SKILL.md) | what to leave out, what to polish |
|  | [`roblox-monetization`](agent/.agents/skills/roblox-monetization/SKILL.md) | fair shop and safe receipts |
|  | [`roblox-release`](agent/.agents/skills/roblox-release/SKILL.md) | everything before you press Publish |
|  | [`roblox-thumbnail-pack`](agent/.agents/skills/roblox-thumbnail-pack/SKILL.md) | art pack and prompts for picture models |
|  | [`roblox-video`](agent/.agents/skills/roblox-video/SKILL.md) | trailer, Short or clip from real gameplay |
|  | [`roblox-ads`](agent/.agents/skills/roblox-ads/SKILL.md) | plans and reads campaigns |
| **Around it** | [`second-brain`](agent/.agents/skills/second-brain/SKILL.md) | works with your Obsidian notes |
|  | [`neko-teacher`](agent/.agents/skills/neko-teacher/SKILL.md) | teaches you scripting with questions and small tasks, if you want to learn |
|  | [`game-website`](agent/.agents/skills/game-website/SKILL.md) | a website for the game |
|  | [`github-repo`](agent/.agents/skills/github-repo/SKILL.md) | a clean repository |
<!-- auto:new-skills -->

| Skill | |
|---|---|
| [`roblox-brainrot-game`](agent/.agents/skills/roblox-brainrot-game/SKILL.md) | Build a brainrot collecting game: catch funny creatures, fill a pen, earn money every second, open zones. |

<!-- /auto -->

</details>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-agents-dark.webp">
  <img src="brand/line-agents-light.webp" width="100%" alt="">
</picture>

## The helper agents

For big jobs, say: "Use separate agents: modeler, ui_engineer, scripter. Then reviewer and qa." It is faster and uses more of your limit. A tool without helper agents does the roles one after another.

<details>
<summary><b>All <!-- auto:agents -->14<!-- /auto --> agents</b></summary>

| Agent | Job |
|---|---|
| `researcher` | finds facts and sources before a decision |
| `designer` | loop, first minutes, goals |
| `economist` | prices, income, odds, walls |
| `level_designer` | ways, places, tension |
| `scripter` | server and shared code, saving, purchases |
| `engineer` | structure, speed, load, what can fail |
| `ui_engineer` | everything the player reads or taps |
| `modeler` | one model or a small set per task |
| `world_builder` | maps, terrain, light, paths |
| `vfx_audio` | animation, effects, sound, camera |
| `qa` | plays and reports with proof, fixes nothing |
| `reviewer` | finds bugs, cheats and data loss, read only |
| `analyst` | reads live numbers and says what they don't prove |
| `growth` | page text, pictures, videos, ad plans, publishes nothing |
<!-- auto:new-agents --><!-- /auto -->

</details>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-tools-dark.webp">
  <img src="brand/line-tools-light.webp" width="100%" alt="">
</picture>

## The tools

`gamekit.cmd <command> --help` explains each one.

<details>
<summary><b>All commands</b></summary>

| Command | What it does |
|---|---|
| `menu` | all of it with numbers to pick, also by a double click on `NekoKit.cmd` |
| `new` · `add` | new game folder, or the kit for a game you have |
| `on` | is NekoKit on and working? Shows the sign |
| `check` | mistakes in the files you changed |
| `page` | your whole game on one page: what works, what is next, mistakes, prices, last changes |
| `errors` | the Output window in plain words: what an error means, which line, what to do |
| `place` | looks into a saved Studio file: what is in it, strange code, all scripts as files, what got lost since an older save |
| `patch` | many exact changes at once, all of them or none, and it says where the game has changed |
| `update` · `backup` | newest kit for a game, your own changes stay · safety copy |
| `plugin` | puts the NekoKit panel into Roblox Studio, `--remove` takes it out |
| `system` | lists the ready systems, or puts some into your game |
| `economy` | plays a price list with gifts and events, shows walls and time with nothing to buy, `--picture` draws it ([example](tools/gamekit/example-economy.json)) |
| `pick` | which skill fits these words? Your AI uses it, you don't have to |
| `find` | searches the whole kit |
| `frames` · `board` | video or screenshots become one sheet your AI can read |
| `icon` · `thumb` | right size for Roblox, small preview, safe areas, checks |
| `pack` | art pack zip of your models for a picture model |
| `video` | a cut list becomes a Short or trailer: captions, voice, music, single sounds, cinema bars, soft cuts |
| `clip` | is a recording smooth? finds stutter, standing and black parts |
| `palette` · `gradient` · `contrast` | colors from a picture, clean gradients, readable text |
| `swirl` | your colors become a seamless swirl finish |
| `pixel-fix` · `sheet` · `audio` | no dark fringes, sprite sheets, equal loudness |
| `bundle` | hundreds of pictures in a few uploads |
| `mesh` | reads an exported 3D model back: missing faces, loose pieces, triangles per part, colors |
| `lint` | Roblox mistakes in Luau code |
| `faults` | hides small mistakes in a copy of your code: would your tests notice? |
| `brain` | second brain: copy the vault, find dead links |
| `ai` | rules, skills and agents in the form each AI tool reads |
| `gui` | lists the ready GUI presets, or puts one into your game |
| `keep` | warns when a number changed that you love |
| `doctor` | what is missing on this PC |
<!-- auto:new-commands --><!-- /auto -->

</details>

<details>
<summary><b>Tools inside Studio and inside your game</b></summary>

| File | What it does |
|---|---|
| [`plugin/Panel`](tools/plugin/Panel.server.luau) | the panel with buttons, `gamekit plugin` puts it into Studio |
| [`studio/Forge`](tools/studio/Forge.luau) · [`Melt`](tools/studio/Melt.luau) | cut shapes from blocks, then join them. No upload needed |
| [`studio/Audit`](tools/studio/Audit.luau) | finds flickering faces |
| [`studio/UiCheck`](tools/studio/UiCheck.luau) | finds text under Roblox's buttons, tiny buttons and overlaps |
| [`studio/WorldCheck`](tools/studio/WorldCheck.luau) | finds floating models and other world mistakes |
| [`studio/Outline`](tools/studio/Outline.luau) · [`client/Icon`](tools/client/Icon.luau) | real models as centered icons |
| [`studio/RayCam`](tools/studio/RayCam.luau) | draws a picture of the place from any spot |
| [`client/Stage`](tools/client/Stage.luau) | decides what may be on the screen, so popups never pile up |
| [`client/Device`](tools/client/Device.luau) · [`Ui`](tools/client/Ui.luau) | phone, PC and console layout |
| [`client/Drawn`](tools/client/Drawn.luau) | knows when a model is really visible |
| [`client/Sounds`](tools/client/Sounds.luau) | every sound by name: variants, limits, sliders, music that fades over |
| [`client/Mouse`](tools/client/Mouse.luau) | pop-ups can be clicked in first person |
| [`client/Avatar`](tools/client/Avatar.luau) | puts hair, hats and limbs of a player's avatar in place, for a giant or a statue |
| [`client/Safe`](tools/client/Safe.luau) | one broken effect doesn't stop the others |
| [`client/Aura`](tools/client/Aura.luau) | things that circle around a rare item, with trails |
| [`client/Film`](tools/client/Film.luau) | camera moves for trailers, written as data: slides, flying behind a bullet, searching through a scope |
| [`blender/chunky.py`](tools/blender/chunky.py) | low-poly models by script |

</details>

<details>
<summary><b>What the starter game contains</b></summary>

Server: player data, economy, receipts for purchases, statistics. Client: data, HUD, theme. Shared: typed network channels with checks and rate limits, settings in one place, number formats, weighted random, and presets for palettes, gradients, light and materials.
With it: a Rojo project, tests, and empty forms for design, state, decisions, mistakes, products and tests in [`base/docs`](base/docs). Delete what your game doesn't need.

</details>

<details>
<summary><b>Folders</b></summary>

```text
docs/playbook/    the guides
docs/genre-sheets/  what players expect, one page per genre
agent/            what your AI reads in your game: AGENTS.md, skills, agents
systems/          ready game systems with tests
gui-styles/       ready GUI presets
base/             the starter game
brain/            empty Obsidian vault
tools/gamekit/    command line
tools/studio/     for Studio, while you build
tools/client/     for your game, while it runs
tools/blender/    models by script
showcase/         pictures of what we made with it
setup/            installer and repo list
brand/            pictures of this page
docs/pictures/    screenshots of the kit, wrong and right
```

</details>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/line-limits-dark.webp">
  <img src="brand/line-limits-light.webp" width="100%" alt="">
</picture>

## What it cannot do

- **It doesn't make a hit.** It saves you known mistakes. Whether the game is fun, only players can tell.
- **It doesn't replace a real phone and a friend** for testing.
- **Not tested yet:** the kit inside every AI tool (we use Claude Code), the starter game with several players and real purchases, and Honcho outside Claude Code. The installer runs on a fresh Windows PC at GitHub, but there is no Roblox Studio on it. The full list is in [START-HERE.md](START-HERE.md#honest-list-what-we-have-not-tested).
- **Facts get old.** Roblox rules, ads and prices were read in December 2026. The guides link to the source, so look again.

Something broken? Open an issue with the error and what you typed.

<details>
<summary><b>Run the tests</b></summary>

```console
python -m unittest discover -s tools/gamekit/tests
python tools/sign.py --check
python tools/readme.py --check
python tools/kitmap.py --check
cd base                             rokit.toml is here
lune run ../systems/run.luau
lune run tests/run.luau
```

</details>

```text
           z  z
   /\_/\  z _____
  ( -.- )__/     \
   \_________)_)__)   NekoKit
```

MIT, except the pictures and videos in [`showcase/`](showcase/README.md), which show our own game. Work by others is listed in [CREDITS.md](CREDITS.md), changes in [CHANGELOG.md](CHANGELOG.md). Not made by or connected with Roblox or OpenAI.
