# Sunny Patch

Black see-through windows over a bright world, strong flat buttons, rounded comic letters, and an upgrade tree of hexagons.

## The screens
Pictures from Roblox Studio. Click one to see it big.

<table>
  <tr>
    <td width="50%" valign="top"><a href="preview/hud.webp"><img src="preview/hud.webp" width="100%" alt="HUD with day bar"></a><br>HUD with day bar</td>
    <td width="50%" valign="top"><a href="preview/upgrades.webp"><img src="preview/upgrades.webp" width="100%" alt="Upgrade tree"></a><br>Upgrade tree</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/shop.webp"><img src="preview/shop.webp" width="100%" alt="Exclusive shop"></a><br>Exclusive shop</td>
    <td width="50%" valign="top"><a href="preview/shop-offers.webp"><img src="preview/shop-offers.webp" width="100%" alt="Exclusive shop, further down"></a><br>Exclusive shop, further down</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/index.webp"><img src="preview/index.webp" width="100%" alt="Index, fruits"></a><br>Index, fruits</td>
    <td width="50%" valign="top"><a href="preview/index-pets.webp"><img src="preview/index-pets.webp" width="100%" alt="Index, pets"></a><br>Index, pets</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/rebirth.webp"><img src="preview/rebirth.webp" width="100%" alt="Rebirth"></a><br>Rebirth</td>
    <td width="50%" valign="top"><a href="preview/clans.webp"><img src="preview/clans.webp" width="100%" alt="Clans"></a><br>Clans</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/items.webp"><img src="preview/items.webp" width="100%" alt="Item shop"></a><br>Item shop</td>
  </tr>
</table>

## Use it
**Say to your AI:** "put Sunny Patch into my game". It does the steps below and asks before it uploads the pictures.

1. Upload the 5 files of `images/` to Roblox as images and write the ids into `src/Images.luau`.
2. Drag `SunnyPatch.rbxmx` into ReplicatedStorage and press Play. In a game folder: `gamekit gui sunny-patch ../MyGame`. Changed something in `src/`? `python art/pack.py` makes the file again.
3. Replace `Demo.luau` with your own data, and set `Live.on.Go`, `Buy`, `Gift`, `Upgrade`, `Item`, `Rebirth`, `Auto`, `Slot` and `Sound`. The screens never give anything themselves. Your server checks and decides, then you call `Live.bought(hexagon)`, `Live.got(row)` or `Live.reborn()`.

| File | What it does |
|---|---|
| `Look.luau` | every color, gradient and font |
| `Images.luau` | where each picture is on its sheet |
| `Kit.luau` | window, button, price, gift, offer, hexagon, red dot, picture with running arrows |
| `Screens.luau` | all screens, built from Kit |
| `Motion.luau` | every TweenService move: pop, bump, cascade, shake, count, fly, loops |
| `Live.luau` | uses them: opening, tabs, the tree you can drag, buying, clocks, sizes for phones |
| `World.luau` | words over pets, plants and stands |
| `art/` | draws the icons (Chrome) and the fruits, gnomes and pets (Blender from pip) again |

From your own code: `Live.money(900)` lets the money run to a new number, and every price, the red dot and the rebirth bar follow. `Live.earn(button, 500)` lets dollars fly to it. `Live.open("Index", "Pets")` opens a window on a side tab. `Live.day(left, long, night)` moves the sun or the moon, `Live.event("Pumpkin Night", 300)` sets the next event.

**The upgrade tree** is a list in `Demo.Tree`: column, row, kind, name, picture, price. One column is 108.5 pixels, one row half a hexagon. `Done` is bought, `Buy` is next, `Hidden` shows question marks until the one beside it is bought, `Group` opens the tree of its name.

In the world, tag a part `PatchSign` and give it the lines you need as attributes: `Left` (seconds, with a clock), `Stock`, `Title`, `Level`, `Price`, `Count`, `Color`. A ProximityPrompt with the attribute `Open` = `Items`, `Shop`, `Upgrades`, `Rebirth`, `Index` or `Clans` opens that window.

The screens live in one ScreenGui `SunnyPatch` inside PlayerGui, so they don't mix with screens you already have. To move things by hand, write `require(game.ReplicatedStorage.SunnyPatch.Screens).edit()` into the command bar of Studio. A ScreenGui `SunnyPatch` with all screens is in StarterGui then, and Start uses it. Keep them inside it: Roblox deletes screens in a plain Folder when a player respawns. Windows are off, turn on `Enabled` to see one.

## The rules of the style
Every screen carries its own size (attributes `Wide`, `High` and `Tall` for phones). Live scales it to fit.

| Thing | Rule |
|---|---|
| Window | black, 40% solid at the top to 55% at the bottom, black line 4, corners 8. Nearly solid for long lists |
| World behind it | soft, but as bright as before. Only the upgrade tree makes it dark, and keeps it sharp |
| Title | on a darker bar, big, left. Its icon may hang over the corner, gold letters only for the shop |
| Close | red square with X inside the bar. The tree has one big red button at the bottom |
| Button | one strong color from light to deep, black line 2 to 3, corners 6. No foot, no rim |
| Picked | the black line turns white, nothing else changes |
| Offer | 884 wide, white line inside a black one, name in pink or gold at the top, price bottom right |
| Money | always gold, the sign behind the number. Not enough: red |
| Not found yet | the same picture in black |
| Words | Comic Neue Angular Bold with a thin black line, Montserrat for names under icons and Robux prices |
| Motion | open 0.36 s with overshoot, hexagons pop in like a wave from the middle, buying sends out a ring of light. Reduced motion in the Roblox settings is respected |

## Where it breaks
- Two fonts in one line. Comic letters talk, Montserrat labels.
- A colored window. The world is colorful already, the window stays black.
- Long names on hexagons. They get smaller letters, so stay below 14.
- More than five buttons in the right column.
