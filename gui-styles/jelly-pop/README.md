# Jelly Pop

Loud, round and shiny. Black lines, one bright head per window, cards that glow, prices that hang over the edge.

![All screens](preview/overview.jpg)

## Use it
1. Upload the 8 files of `images/` to Roblox as images and write the ids into `src/Images.luau`.
2. Drag `JellyPop.rbxmx` into Studio. Folder `JellyPop` goes to ReplicatedStorage, `JellyPopStart` to StarterPlayerScripts. With Rojo: take `src/`. Changed something in `src/`? `python art/pack.py` makes the file again.
3. Replace `Demo.luau` with your own data, and set `Live.on.Buy`, `Live.on.Claim`, `Live.on.Sell`, `Live.on.Setting` and `Live.on.Sound`. The screens never give anything themselves. Your server checks and decides.

| File | What it does |
|---|---|
| `Look.luau` | every color, gradient and font |
| `Images.luau` | where each picture is on its sheet |
| `Kit.luau` | window, card, button, price, tile, bar, slider, toggle, badge |
| `Screens.luau` | all screens, built from Kit |
| `Live.luau` | opening, hover, press, tabs, sliders, sizes for phones |
| `art/` | draws the icons (Blender from pip) and the patterns (Chrome) again |

## The rules of the style
Sizes are for a screen 1040 high. Live scales them.

| Thing | Rule |
|---|---|
| Line | 3 black outside, on everything. Buttons take a very dark tone of their own color instead |
| Corners | window 11, card 9, button 6, tile 16 |
| Window head | 70 to 88 high, light to strong from top to bottom, pattern at 80% clear, light line and dark foot below |
| Icon of a window | hangs over the top left corner, about 1.3 times the head |
| Button | light yellow green to green, light rim that is clear at the top and full at the bottom |
| Card | face, 5 wide rim, foot 8 lower in a dark tone, glow of 22 around it, rays behind the picture |
| Price | sits on the bottom edge of the card, one third outside |
| Tile | edge gradient by rarity, 5 wide, dark inside of the same color. Not found: black shape and ??? |
| Words | heavy, white, line about 6% of the letter size. Headings get a gradient |
| Motion | open 0.28 s with overshoot, hover 1.05, press 0.92, rays turn slowly |

## Where it breaks
- More than one loud button on a card. The price is the only one.
- Thin icons without the thick outline.
- Rays, glow and pattern all strong at once. One leads, the others stay under 25%.
- The same head color for every window. Shop gets its own.
