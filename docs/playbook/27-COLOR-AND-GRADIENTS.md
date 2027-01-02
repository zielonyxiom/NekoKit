# 27 · Color, palettes and gradients

## Build a palette in seven steps
1. **Feeling first**: two words from `DESIGN.md`, for example "warm, lonely". Not "blue".
2. **One lead color** for about 60% of the picture: ground, sky, walls. Usually calm.
3. **A partner** for 30%. Near on the color wheel = quiet. Opposite = tension.
4. **One accent** for 10%. It means "you can use this". The scenery never wears it.
5. **A dark and a light** that are not black and white. Tint them with the lead color.
6. **Meanings**: danger, good, money, rare. Each one color, everywhere, for the whole game.
7. **A ban**: one color that never appears. It does more for the look than any added one.

`python tools/gamekit/run.py palette board/` reads colors from your reference pictures. It finds what is **there**, not what is good. Start there, then change.
Ready ones are in `Presets/Palettes.luau`, in the order lead, partner, accent, dark, light.

## Ways to combine
| Way | How | Feels | Watch out |
|---|---|---|---|
| Near neighbors | hues within 30 to 40° | calm, one world | no focus: accent from the other side |
| Opposites | 180°, one large, one tiny | energy | never half and half |
| Split opposites | lead + the two beside its opposite | lively, softer | one of the three leads |
| Triad | 120° apart | toys, party | make two of them pale |
| One hue | light, dark, strong, grey of it | elegant, moody | accent must be a lamp or white |
| Warm against cold | warm light, cold shadow | depth, evening, film | don't tint everything orange and teal |

## Value beats hue
![The same scene in color and in grey. Left, wrong: house, path and coin melt into the hill. Right: all three stay visible](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/docs/pictures/value.webp)

Turn the capture grey. If player, enemy, path and exit still differ, the colors can be anything. If not, no color will save it.
Three planes: near dark or strong, middle in between, far light and pale. At night the other way round: things you need are lit.
Phones are used in the sun: important steps need a clear difference in brightness.

**Saturation**: a big area needs less than you think, a small one can take more. If everything is strong, nothing is.
**Shadows** move toward blue or violet and get a bit stronger in color, lights move toward yellow. Only adding black makes dirt.

## One palette over an old map
A map built by many hands had about 1,500 different part colors. One script gave it one style:
1. Save a copy of the place. Count the colors, and keep each part's old color in an attribute or a list.
2. Choose about 36 colors: the seven steps above, each in a few brightnesses.
3. Give every part without a texture the nearest one. Measure in OKLab, not in RGB, and let hue count more than lightness, or red bricks become brown wood.
4. Leave out grass, sand, water and other ground materials, lamps, glass, and colors with a meaning (teams, danger, rare).
5. Look at it from the same six places before and after, by day and by night.

## Color blind players
About 1 in 12 men sees red and green differently. Never let color be the only sign: add shape, icon, word or position. Safe pairs: blue and orange, dark and light.

## Text
Contrast ratio at least 4.5 for normal text, 3 for large titles. `python tools/gamekit/run.py contrast "#FFFFFF" "#38C172"` gives the number and says yes or no.
On a gradient measure the **worst** end. White text on yellow or light green fails nearly always, use dark text or an outline.

# Gradients

## Why they turn grey
`UIGradient` mixes red, green and blue directly. Blue to yellow goes through grey. Red to green goes through mud. The fix is steps in between, chosen in a color space that
follows the eye (OKLab, or OKLCH which walks around the color wheel):
```console
python tools/gamekit/run.py gradient "#2F7DF6" "#FFD23F" --mode wheel --steps 6 --name SkyGold --out docs/references/skygold.png
```
It prints a line for `Presets/Gradients.luau` and draws the plain mix above the better one. `--mode lab` is the calm way (no new hues), `--mode wheel` passes through real colors.

## Rules
- Two related colors, one direction, the same direction in the whole game. Light from above: light end on top. `Rotation = 90`.
- For buttons and panels the ends differ by 10 to 20% in brightness, not by a rainbow. The strong ones are for rare things.
- Turn the hue a little: gold is not light yellow to dark yellow, it is lemon to orange-brown.
- Uneven stops look more expensive than even ones. A narrow bright band at 45% reads as metal.
- At most 20 keypoints in a `ColorSequence`, first at 0, last at 1.
- A `UIGradient` **multiplies** with the object's own color. Set `BackgroundColor3` and text to white, or the result is dark and dirty.
- One gradient per object. Text, `UIStroke` and frame can each have their own.
- Transparency gradients are great for fading list edges and for soft shadows without a picture.
- Moving shine: change `Offset`, not the colors. Only on the one best thing on the screen, at most every 2 to 3 seconds. Stop it when the screen closes.

## Recipes
| For | Stops |
|---|---|
| Quiet panel | base, then base 6% darker |
| Button | light 12%, base, dark 8% at the foot, plus a 1 px light line on top |
| Gold | `#FFF4C2` 0 · `#F1C40F` .45 · `#FFE680` .55 · `#B8860B` 1, rotation 60 |
| Steel | `#F4F7FA` 0 · `#AEB8C4` .48 · `#E3E9EF` .52 · `#7C8896` 1 |
| Glass | white, transparency .55 → .9 from top to bottom |
| Danger, slow pulse | base ↔ 15% lighter, once per second, never fast |
| Rarity | pale and still → strong and still → strong with a shine. The top one breaks the rule of the others |

**Rarity without the same six colors as everybody**: use shape of the frame, number of points, material (wood, iron, glass, light), or how it moves. Color can be fifth.

## Gradients outside the UI
- **Sky**: `Atmosphere.Color` and `Decay` are your gradient from near to far. A skybox must fit both.
- **Light over the day**: keep a table of 5 to 7 moments (dawn, noon, evening, dusk, night) with `ClockTime`, ambient colors, exposure and fog, and blend between neighbors. Blending all at once at 18:00 looks like a switch.
- **Particles**: born light, dies dark and transparent. Fire: white-yellow → orange → dark red → smoke grey.
- **Trails and beams**: strong at the tool, clear at the end. `LightEmission` near 1 for energy in the dark, near 0 for dust. In front of a bright sky 1 shows nothing, because light added to white stays white. By day take 0.1 to 0.4, a solid edge, and a color instead of white.
- **Meshes**: a small palette texture with vertical ramps gives every face a gradient for one draw call. Light top, darker foot, and things stand better on the ground.
- **Terrain**: material colors 5 to 10% apart, never the default green.
- A tint on top of a dark night turns water black. The darker the light already is, the weaker the tint.
- **ColorCorrection** last and small: saturation within ±0.15, contrast within ±0.15. If you need more, the colors below are wrong.

## Check
- [ ] Grey picture readable
- [ ] Accent only on things you can use
- [ ] Seen in the darkest and brightest light of the game
- [ ] Text contrast measured on the worst spot
- [ ] Works without telling red from green
- [ ] The banned color is nowhere

<!-- nekokit -->
```text
   /\_/\
 _( o.o )_    NekoKit
|__u___u__|   github.com/zielonyxiom/NekoKit
```
