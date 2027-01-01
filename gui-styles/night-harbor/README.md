# Night Harbor

Dark glass windows with waves and fish in the header, loud offers inside, and a golden winter event.

## The screens
Pictures from Roblox Studio. Click one to see it big.

<table>
  <tr>
    <td width="50%" valign="top"><a href="preview/hud.webp"><img src="preview/hud.webp" width="100%" alt="HUD with quests and slots"></a><br>HUD with quests and slots</td>
    <td width="50%" valign="top"><a href="preview/login.webp"><img src="preview/login.webp" width="100%" alt="Daily login"></a><br>Daily login</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/event.webp"><img src="preview/event.webp" width="100%" alt="Event pass"></a><br>Event pass</td>
    <td width="50%" valign="top"><a href="preview/store.webp"><img src="preview/store.webp" width="100%" alt="Exclusive store"></a><br>Exclusive store</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/store-spins.webp"><img src="preview/store-spins.webp" width="100%" alt="Exclusive store, further down"></a><br>Exclusive store, further down</td>
    <td width="50%" valign="top"><a href="preview/enchants.webp"><img src="preview/enchants.webp" width="100%" alt="Enchant store with index"></a><br>Enchant store with index</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="preview/luck.webp"><img src="preview/luck.webp" width="100%" alt="Luck machine"></a><br>Luck machine</td>
  </tr>
</table>

## Use it
**Say to your AI:** "put Night Harbor into my game". It does the steps below and asks before it uploads the pictures.

1. Upload the 9 files of `images/` to Roblox as images and write the ids into `src/Images.luau`.
2. Drag `NightHarbor.rbxmx` into ReplicatedStorage and press Play. In a game folder: `gamekit gui night-harbor ../MyGame`. Changed something in `src/`? `python art/pack.py` makes the file again.
3. Replace `Demo.luau` with your own data, and set `Live.on.Buy`, `Gift`, `Claim`, `Take`, `Crate`, `Look`, `Slot` and `Sound`. The screens never give anything themselves. Your server checks and decides, then you call `Live.claimed(day)` or `Live.taken(card, price)`.

| File | What it does |
|---|---|
| `Look.luau` | every color, gradient and font |
| `Images.luau` | where each picture is on its sheet |
| `Kit.luau` | glass window, rarity card, banner, button, price, gift, diamond close button, sparks |
| `Screens.luau` | all screens, built from Kit |
| `Motion.luau` | every TweenService move: pop, bump, cascade, shake, count, fly, loops |
| `Live.luau` | uses them: opening, closing, hover, press, claiming, unlocking, slots, messages, sizes for phones |
| `World.luau` | signs over things, yellow arrows on the ground |
| `art/` | draws the icons (Chrome) and the pets (Blender from pip) again |

From your own code: `Live.toast("Text")` shows the line at the top, `Live.coins(900)` lets the coins run to a new number, `Live.open("Store")` opens a window.

In the world, tags and attributes do the work:
- Tag a part `HarborSign` (attributes `Title`, `Color` as hex) and its name floats above it.
- Tag a part `HarborGuide` and yellow arrows lead to it. Take the tag away and they are gone.
- A ProximityPrompt with the attribute `Open` = `Luck`, `Enchants`, `Store`, `Event` or `Login` opens that window.

The screens live in one ScreenGui `NightHarbor` inside PlayerGui, so they don't mix with screens you already have. To move things by hand, write `require(game.ReplicatedStorage.NightHarbor.Screens).edit()` into the command bar of Studio. A ScreenGui `NightHarbor` with all screens is in StarterGui then, and Start uses it. Keep them inside it: Roblox deletes screens in a plain Folder when a player respawns. Windows are off, turn on `Enabled` to see one.

## The rules of the style
Every screen carries its own size (attributes `Wide`, `High` and `Tall` for phones). Live scales it to fit.

| Thing | Rule |
|---|---|
| Window | near black, 86% solid, 4 wide black line. Behind it the world is blurred and darker |
| Header | a lighter strip inside the window, not on its edge. Fish and waves at 76% clear, fading in from the title |
| Close | red diamond on the top right corner, half outside, light rim, red glow |
| Rarity card | black line 5, bright inner edge 5, color on top that turns to dark grey, rays and a soft pill behind the picture |
| Order of colors | white, lime, blue, purple, gold, red, then green to blue for the best one |
| Offer | 1328 wide, one strong color each, bright edge drawn over its decoration, picture left, price bottom right |
| Price | plain green with a darker foot, white numbers with a thick black line, golden gift button beside it |
| Event | gold frame with a rust line outside and a dark one inside, wine red, decoration only on the corners and the top |
| Locked | the same card under a dark veil, name still readable, one big word |
| Words | Montserrat Bold, white, dark line about 9% of the letter size. Fredoka One for the event titles, Arimo Bold on its cards |
| Motion | open 0.36 s with overshoot, cards follow one by one, stars blink out of step, ornaments swing. Reduced motion in the Roblox settings is respected |

## Where it breaks
- Decoration inside the window. It belongs on the edges, the middle is for the offer.
- Rays on every card at full strength. They stay below 40%.
- Two offers with the same color under each other.
- The event look on a normal window. Gold frames are for the event only.
