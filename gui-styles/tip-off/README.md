# Tip Off

Dark metal with cut corners, bright rims and big narrow letters. A basketball game with anime energy, from the loading screen to the vote for the next match.

## The screens
Click one to see it big. Ten of them are screenshots from Roblox Studio: lobby, shop (both), locker, places, result, title, loading, joining and codes. The match, the styles, the spins, the auras and the stats are still drawn from the code by `../preview/play.mjs`.

<table>
  <tr>
    <td width="50%" valign="top"><a href="preview/match.webp"><img src="preview/match.webp" width="100%" alt="Match HUD: score and shot clock and shot meter and aura"></a><br>Match HUD: score and shot clock and shot meter and aura</td>
    <td width="50%" valign="top"><a href="preview/lobby.webp"><img src="preview/lobby.webp" width="100%" alt="Lobby"></a><br>Lobby</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/styles.webp"><img src="preview/styles.webp" width="100%" alt="Styles: spins with open chances"></a><br>Styles: spins with open chances</td>
    <td width="50%" valign="top"><a href="preview/spin.webp"><img src="preview/spin.webp" width="100%" alt="What you got"></a><br>What you got</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/ten.webp"><img src="preview/ten.webp" width="100%" alt="Ten at once"></a><br>Ten at once</td>
    <td width="50%" valign="top"><a href="preview/auras.webp"><img src="preview/auras.webp" width="100%" alt="Auras"></a><br>Auras</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/shop.webp"><img src="preview/shop.webp" width="100%" alt="Shop"></a><br>Shop</td>
    <td width="50%" valign="top"><a href="preview/balls.webp"><img src="preview/balls.webp" width="100%" alt="Shop: one page"></a><br>Shop: one page</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/locker.webp"><img src="preview/locker.webp" width="100%" alt="Locker with the emote wheel"></a><br>Locker with the emote wheel</td>
    <td width="50%" valign="top"><a href="preview/teams.webp"><img src="preview/teams.webp" width="100%" alt="Pick your place"></a><br>Pick your place</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/result.webp"><img src="preview/result.webp" width="100%" alt="After the match with a vote"></a><br>After the match with a vote</td>
    <td width="50%" valign="top"><a href="preview/stats.webp"><img src="preview/stats.webp" width="100%" alt="Player stats"></a><br>Player stats</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/title.webp"><img src="preview/title.webp" width="100%" alt="Title"></a><br>Title</td>
    <td width="50%" valign="top"><a href="preview/loading.webp"><img src="preview/loading.webp" width="100%" alt="Loading with tips"></a><br>Loading with tips</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/join.webp"><img src="preview/join.webp" width="100%" alt="On the way into the match"></a><br>On the way into the match</td>
    <td width="50%" valign="top"><a href="preview/codes.webp"><img src="preview/codes.webp" width="100%" alt="Codes"></a><br>Codes</td>
  </tr>
</table>

## Use it
**Say to your AI:** "put Tip Off into my game". It does the steps below and asks before it uploads the pictures.

1. Upload the 20 files of `images/` to Roblox as images and write the ids into `src/Images.luau`.
2. Drag `TipOff.rbxmx` into ReplicatedStorage and press Play. In a game folder: `gamekit gui tip-off ../MyGame`. Changed something in `src/`? `python art/pack.py` makes the file again.
3. Put your own words, prices, teams and modes into `Demo.luau` and set `Demo.Example = false`. The clocks stop moving by themselves then, and buttons you did not connect yet say NOT OPEN YET.
4. Connect it from one client script:

```lua
local Live = require(game.ReplicatedStorage:WaitForChild("TipOff"):WaitForChild("Live"))
Live.ready()
Live.on.Spin = function(kind, lucky, many) askServer("Spin", kind, lucky, many) end
Live.load({ Stars = 1250, Level = 3, Spins = { Styles = 4, Auras = 1 } }) -- what your server saved
```

The screens never give anything themselves. Your server checks the price, rolls the chance and saves, then you call `Live.stars(900)`, `Live.spun("Styles", { "Ghost" })` or `Live.got("Melon")`.

| File | What it does |
|---|---|
| `Look.luau` | every color and the font. A button needs one color, Kit makes its rim and shade |
| `Demo.luau` | every word, price, chance, team, mode and button of the game |
| `Images.luau` | where each picture is on its sheet |
| `Kit.luau` | plate, panel, well, tile, button, hexagon, bar, key, title, list, text field |
| `Screens.luau` | all screens, built from Kit |
| `Motion.luau` | every TweenService move: pop, bump, slam, cascade, flash, the bands between two screens |
| `Live.luau` | makes it work: windows, spins, shop, locker, teams, match, result, sizes for phones |
| `World.luau` | the sign over a player: name, level, what they play on |

## A match, step by step
| Call | What happens |
|---|---|
| `Live.teams({ Name = "TIDES", Color = "35F2C2" }, { ... })` | names and colors of both teams, on every screen |
| `Live.places(3)`, `Live.starts(20)` | three places each team, 20 seconds until it starts |
| `Live.join()`, `Live.play()`, `Live.lobby()` | the picture in between, the HUD, back to the lobby. They wait when something is still moving |
| `Live.score(9, 7, 118)`, `Live.shot(14)` | the score, the seconds, the shot clock |
| `Live.meter(0.6, 0.7, 0.82)`, `Live.release("Green")` | the shot meter while the button is held, then how good it was |
| `Live.sparks(2)`, `Live.energy(0.5)`, `Live.aura(1)` | lamps for good team play, stamina, the aura. Full means READY |
| `Live.ball(false)` | the buttons change to what you can do without the ball |
| `Live.cooldown("Style", 8)` | the seconds run on the button |
| `Live.call("DUNK!", "Home")` | big words over the court |
| `Live.result(data)`, `Live.votes(3, 1, 2)` | the board with both teams, the MVP and three modes to vote for. `Demo.Result` shows the form. `Live.result(nil)` closes it, and `Live.play()` does too |

`Live.on.Act(id, down)` tells you when a button of the match goes down and up, with mouse or thumb. Keys and gamepad belong to your game, the HUD only shows their names from `Demo.Match.Actions`.

**Another sport:** change the words and icons in `Demo.luau`, the places on the field in `Demo.Teams.Places`, and draw the field in `Screens.Teams`. No lamps, no shot clock, no shot meter? Leave them out in `Demo.Match`, or never call them.

To move things by hand, write `require(game.ReplicatedStorage.TipOff.Screens).edit()` into the command bar of Studio. A ScreenGui `TipOff` with all screens is in StarterGui then, and Start uses it. Keep them inside it: Roblox deletes screens in a plain Folder when a player respawns.

## The rules of the style
| Thing | Rule |
|---|---|
| Corner | two corners are cut, top right and low left. Never round ones, only the balls and places are round |
| Metal | a bright rim on top, the color, a darker foot, a dark line around all. Two pale stripes run over it |
| Color | says what it does: gold main thing, green yes and Robux, red away, blue other, violet auras, grey not now |
| Team colors | only for the teams. Everything that belongs to a team has its color, nothing else |
| Words | narrow bold capitals with a dark line. Titles are big and have a gradient. Longer texts stay white and small |
| Rare | the color of the card and its rays: blue, violet, gold, red |
| HUD | the middle of the screen stays free. Everything you need in a second is low in the middle, everything else sits at the edges |
| Motion | fast in, small overshoot, short stop. Big moments come with bands and rays. Reduced motion in the Roblox settings is respected |

## Where it breaks
- A shop with 40 things on one page. This one has a large offer, four beside it, and pages. The preview shows what you get before you pay.
- Chances that are hidden or do not add up to 100. They stand beside the spin button, and lucky spins show their own.
- Moving things in the middle of the HUD while somebody aims. Only the shot meter may be there.
- Pictures of real players, teams or anime heroes. Draw your own, they are what people remember.
