# Neon Arena

Black frames with a line of light, slanted buttons and an aura of fire. One GUI for every ball game: choose a sport, and the ball, the icons, the moves and all words change with it.

## The screens
Drawn from the code by `../preview/play.mjs`, without Studio. Click one to see it big.

<table>
  <tr>
    <td width="50%" valign="top"><a href="preview/lobby.webp"><img src="preview/lobby.webp" width="100%" alt="Lobby"></a><br>Lobby</td>
    <td width="50%" valign="top"><a href="preview/match.webp"><img src="preview/match.webp" width="100%" alt="Match HUD: here basketball"></a><br>Match HUD: here basketball</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/soccer.webp"><img src="preview/soccer.webp" width="100%" alt="The same HUD for soccer"></a><br>The same HUD for soccer</td>
    <td width="50%" valign="top"><a href="preview/play.webp"><img src="preview/play.webp" width="100%" alt="Play: six sports and three modes"></a><br>Play: six sports and three modes</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/abilities.webp"><img src="preview/abilities.webp" width="100%" alt="Abilities with open chances"></a><br>Abilities with open chances</td>
    <td width="50%" valign="top"><a href="preview/spin.webp"><img src="preview/spin.webp" width="100%" alt="The reel runs"></a><br>The reel runs</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/styles.webp"><img src="preview/styles.webp" width="100%" alt="What you got and what is in there"></a><br>What you got and what is in there</td>
    <td width="50%" valign="top"><a href="preview/shop.webp"><img src="preview/shop.webp" width="100%" alt="Shop"></a><br>Shop</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/passes.webp"><img src="preview/passes.webp" width="100%" alt="Shop: passes"></a><br>Shop: passes</td>
    <td width="50%" valign="top"><a href="preview/inventory.webp"><img src="preview/inventory.webp" width="100%" alt="Inventory"></a><br>Inventory</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/career.webp"><img src="preview/career.webp" width="100%" alt="Career"></a><br>Career</td>
    <td width="50%" valign="top"><a href="preview/ranked.webp"><img src="preview/ranked.webp" width="100%" alt="Ranked"></a><br>Ranked</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/profile.webp"><img src="preview/profile.webp" width="100%" alt="Your card"></a><br>Your card</td>
    <td width="50%" valign="top"><a href="preview/clan.webp"><img src="preview/clan.webp" width="100%" alt="Clans"></a><br>Clans</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/settings.webp"><img src="preview/settings.webp" width="100%" alt="Settings"></a><br>Settings</td>
    <td width="50%" valign="top"><a href="preview/mvp.webp"><img src="preview/mvp.webp" width="100%" alt="Best player"></a><br>Best player</td>
  </tr>
</table>

## Use it
**Say to your AI:** "put Neon Arena into my game". It does the steps below and asks before it uploads the pictures.

1. Upload the 20 files that `src/Images.luau` names from `images/` to Roblox as images and write the ids there. `Hall.png` is only the room in the pictures above, your game doesn't need it.
2. Drag `NeonArena.rbxmx` into ReplicatedStorage and press Play. In a game folder: `gamekit gui neon-arena ../MyGame`. Changed something in `src/`? `python art/pack.py` makes the file again.
3. Put your own words, prices, bundles and clans into `Demo.luau` and set `Demo.Example = false`. The example match stops then, and buttons you did not connect yet say NOT OPEN YET.
4. Connect it from one client script:

```lua
local Live = require(game.ReplicatedStorage:WaitForChild("NeonArena"):WaitForChild("Live"))
Live.ready()
Live.on.Spin = function(kind, lucky) askServer("Spin", kind, lucky) end
Live.load({ Sport = "Soccer", Coins = 1250, Level = 3, Spins = { Abilities = 4, Styles = 1, Lucky = 0 } }) -- what your server saved
```

The screens never give anything themselves. Your server checks the price, rolls the chance and saves, then you call `Live.coins(900)`, `Live.spun("Styles", "3")` or `Live.got("BundleValue")`.

| File | What it does |
|---|---|
| `Look.luau` | every color and the font. A frame needs one color |
| `Demo.luau` | the six sports, and every word, price, chance, bundle, clan and setting |
| `Images.luau` | where each picture is on its sheet |
| `Kit.luau` | neon tile, slanted button, window, card, bar, key, title, list, text field |
| `Screens.luau` | all screens, built from Kit |
| `Motion.luau` | every TweenService move: pop, bump, slam, cascade, flash, fire, the bands between two screens |
| `Live.luau` | makes it work: windows, spins, inventory, shop, career, clans, match, sizes for phones |
| `World.luau` | the sign over a player: name, clan, level, style |

## One sport or many
`Demo.Sport = "Soccer"` starts with soccer. `Demo.Choose = false` hides the row of sports, for a game with only one. `Live.sport("Tennis")` changes everything while the game runs.

A sport is one entry in `Demo.Sports`: its name, its ball, three moves without the ball (`Free`), three with it (`Mine`), tasks, styles, stats and the calls after a point. A new one, for example handball, is a copy of an entry with other words. There are 18 poses to choose from, `Images.luau` lists them. The ball is its own picture, so each pose works with every ball.

## A match, step by step
| Call | What happens |
|---|---|
| `Live.play()`, `Live.lobby()` | the HUD, and back. They wait when something is still moving |
| `Live.score(9, 7, 118)` | the points of both teams and the seconds that are left |
| `Live.ball(true)` | the three cards change to the moves with the ball |
| `Live.wait(1, 4)` | move 1 can't be used for 4 seconds, they run on the card |
| `Live.charge(0.6)` | how full the ability is. 1 means READY |
| `Live.call("SPIKE!", "Mia", "Magenta")` | big words over the field, and who it was |
| `Live.mvp({ Line = "Home team wins 15-11!", Name = "Mia", Stat = "9 points", Coins = 250, Exp = 120 })` | the best player. Point the camera at the character, the screen lies around it |

`Live.on.Act(id, down)` tells you when a move goes down and up, with mouse or thumb. Keys and gamepad belong to your game: call `Live.act("Spike", true)` and the card moves with the key.

To move things by hand, write `require(game.ReplicatedStorage.NeonArena.Screens).edit()` into the command bar of Studio. A ScreenGui `NeonArena` with all screens is in StarterGui then, and Start uses it. Keep them inside it: Roblox deletes screens in a plain Folder when a player respawns.

## Spins and money
- The chances stand beside the button, for normal and lucky spins, and a click on a row shows the chance of every name in it. Keep `Demo.Odds` and your server the same. Roblox asks for this as soon as a spin can be bought, also in a bundle.
- In some countries random things may not be sold for Robux. The GUI asks `PolicyService` and hides lucky spins there. Your server has to check it too, also for bundles with spins in them.
- The free help after many spins (`Demo.Pity`) is written under the question mark.

## The rules of the style
| Thing | Rule |
|---|---|
| Frame | black, a dark band outside, one bright line, light on both sides of the line. Never a filled frame |
| Slant | buttons and tiles lean to the right, all by the same angle. Windows stand straight |
| Full color | only for the one button that matters. All others are black with a line |
| Color | each place has one: green play, magenta spins, orange things of yours, cyan settings, purple shop |
| Icons | flat, two bright colors from top to bottom, nothing gray |
| Words | bold with a dark line. Names and tabs lean, numbers stand straight |
| Rare | the whole room takes the color of what you got: green, blue, red, gold, violet |
| Dots | small dots fade in at the edges of tiles and cards, never behind words |
| HUD | score at the top, three moves at the bottom, the field stays free |

## Where it breaks
- Light on everything. If each row in a list glows, nothing stands out. Lists are plain and dark here.
- One card for each move and sport. Moves come from data, or the sixth sport costs as much as the first.
- Moves that stay the same with and without the ball. Players then press a button that does nothing.
- Real clubs, players or anime heroes in the pictures. Draw your own.
