# Pixel Keep

Chunky pixel art: golden window frames, buttons with a foot, a pixel font with a dark line, and a team of heroes that fights behind the HUD.

## The screens
Drawn from the code by `../preview/play.mjs`, without Studio. Click one to see it big.

<table>
  <tr>
    <td width="50%" valign="top"><a href="preview/hud.webp"><img src="preview/hud.webp" width="100%" alt="HUD with a fight that runs by itself"></a><br>HUD with a fight that runs by itself</td>
    <td width="50%" valign="top"><a href="preview/boss.webp"><img src="preview/boss.webp" width="100%" alt="Secret boss"></a><br>Secret boss</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/bossfight.webp"><img src="preview/bossfight.webp" width="100%" alt="The boss in the fight"></a><br>The boss in the fight</td>
    <td width="50%" valign="top"><a href="preview/heroes.webp"><img src="preview/heroes.webp" width="100%" alt="Heroes and team"></a><br>Heroes and team</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/hero.webp"><img src="preview/hero.webp" width="100%" alt="One hero with all numbers"></a><br>One hero with all numbers</td>
    <td width="50%" valign="top"><a href="preview/bag.webp"><img src="preview/bag.webp" width="100%" alt="Bag"></a><br>Bag</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/pets.webp"><img src="preview/pets.webp" width="100%" alt="Pets: eggs with open chances"></a><br>Pets: eggs with open chances</td>
    <td width="50%" valign="top"><a href="preview/guild.webp"><img src="preview/guild.webp" width="100%" alt="Guild with a sign you paint"></a><br>Guild with a sign you paint</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/settings.webp"><img src="preview/settings.webp" width="100%" alt="Settings"></a><br>Settings</td>
    <td width="50%" valign="top"><a href="preview/stats.webp"><img src="preview/stats.webp" width="100%" alt="Battle stats"></a><br>Battle stats</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/players.webp"><img src="preview/players.webp" width="100%" alt="Players in this server"></a><br>Players in this server</td>
  </tr>
</table>

## Use it
**Say to your AI:** "put Pixel Keep into my game". It does the steps below and asks before it uploads the pictures.

1. Upload the 5 files of `images/` to Roblox as images and write the ids into `src/Images.luau`.
2. Drag `PixelKeep.rbxmx` into ReplicatedStorage and press Play. In a game folder: `gamekit gui pixel-keep ../MyGame`. Changed something in `src/`? `python art/pack.py` makes the file again.
3. Replace `Demo.luau` with your own data, and set `Live.on.Go`, `LevelUp`, `Awaken`, `Team`, `Hatch`, `Use`, `Guild`, `Request`, `Setting` and `Sound`. The screens never give anything themselves. Your server checks and decides, then you call `Live.level(hero, 5)`, `Live.hatched(egg, pet)` or `Live.gems(900)`.

| File | What it does |
|---|---|
| `Look.luau` | every color and the font. A button needs one color, Kit makes its light edge, shade and foot |
| `Images.luau` | where each picture is on its sheet, and the switch that keeps pixels sharp |
| `Kit.luau` | frame, panel, well, ribbon, button, tab, bar, slot, stars, text field |
| `Screens.luau` | all screens, built from Kit |
| `Motion.luau` | every TweenService move: pop, bump, cascade, shake, quake, count, fly, loops |
| `Fight.luau` | the battle behind the HUD: waves, hits, specials, damage numbers, the boss |
| `Live.luau` | makes the buttons work: windows, tabs, team, filters, eggs, guild sign, stats, sizes for phones |
| `art/` | draws every hero, icon, sign and the village again with Python. No picture is taken from anywhere |

**The fight** is a show. It moves pictures and counts numbers for the screens. In your game the server fights: set `Fight.Auto = false` and call `Fight.hit("Hero4", "Foe1", 63)` for each hit it reports, with `true` at the end for a special. `Fight.start(wave)` brings the next enemies, `Fight.boss()` the boss. No fight at all: take `"Stage"` out of `Screens.Order`.

**A new hero** is one line in `Demo.Heroes` and one picture on the sheet. `art/heroes.py` shows how they are drawn: big shapes first, then light from the top left, then a dark line around everything.

From your own code: `Live.open("Pets", "Eggs")` opens a window on a tab, `Live.team({ "RivetGunner", "", "MossKnight", "CoralBoxer" })` sets the team, `Live.say("WAVE CLEARED")` shows a short message, `Live.boss()` sends the boss offer with its countdown. A ProximityPrompt with the attribute `Open` = `Heroes`, `Bag`, `Pets`, `Guild`, `Settings`, `Stats` or `Players` opens that window.

To move things by hand, write `require(game.ReplicatedStorage.PixelKeep.Screens).edit()` into the command bar of Studio. A ScreenGui `PixelKeep` with all screens is in StarterGui then, and Start uses it. Keep them inside it: Roblox deletes screens in a plain Folder when a player respawns.

## The rules of the style
| Thing | Rule |
|---|---|
| Pixel | one pixel of a frame is 4 wide, everywhere. A corner is one missing pixel, never a UICorner |
| Button | one color, light on top and left, dark right, a foot of a fifth of its height. Pressed: the face goes down one pixel |
| Window | black line, gold line, black line, violet inside, a gold stud in each corner, the title on a yellow ribbon over the edge |
| Panel and well | a panel is raised: light on top. A well is a hole: dark on top. Numbers and pictures lie in wells |
| Picked | gold. Everything else in the row is grey |
| Color | says what it does: green yes, red no or fight, blue neutral, violet info, gold money and picked |
| Rare | the line around a thing: grey, blue, violet, gold, red, and many colors for secret |
| Words | Press Start 2P in capitals with a dark line that has sharp corners. Sentences may be small letters |
| Pictures | `ResampleMode` Pixelated, drawn at 3 times their size, never turned by an angle that is not 90 except for a moment |
| Motion | short, 0.1 to 0.3 s. Big hits shake the field. Reduced motion in the Roblox settings is respected |

## Where it breaks
- Round corners, gradients or soft shadows. One of them and it stops being pixel art.
- Pictures with another pixel size beside each other. Scale all by the same number.
- Long words. The font is as wide as it is high: count letters times size before you write a label.
- Egg chances that are not on the screen. Roblox wants them visible, so they stay in the card.
