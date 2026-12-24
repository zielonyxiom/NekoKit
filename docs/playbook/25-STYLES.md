# 25 · Style lab: fourteen looks and how to invent your own

**Example from our game** (a style test, made before the game was built. Yours should look different):

[![Style test by day](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/forest-day.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/forest-day.webp)
[![Style test at night](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/forest-night.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/forest-night.webp)

Two games with the same loop can feel like different worlds. That comes from rules that are **kept**, not from more detail. Pick a look here, bend it, and write the
result into `docs/DESIGN.md`. Our own games were chunky low-poly. **That is not the default of this kit.**

## A style is nine decisions
1. **Silhouette**: round, blocky, spiky, thin, squashed. 2. **Proportion**: head to body, wheel to car, door to player. 3. **Edge**: sharp, one chamfer, rounded.
4. **Surface**: flat color, painted gradient, texture, real material. 5. **Detail**: big rest areas or busy, and where. 6. **Color**: how many, how strong, what is forbidden.
7. **Light**: soft, hard, colored, from where. 8. **Line**: none, on pictures, on everything. 9. **Movement**: bouncy, heavy, stepped, floating.

If two decisions fight, the game looks like bought assets. Example: rounded toy bodies with real rust textures.

## The looks
Read a row as a recipe. "Route" is the first tool to try. "Breaks when" is what your agent will do wrong.

### 1. Classic studs
Shape: whole-stud bricks, visible studs, few tilts. Color: 6 to 8 strong classic colors. Light: even, midday, `LightingStyle` Soft fits.
UI: thick frames, simple heavy font. Sound: plastic clicks, short pops. Route: BlockForge `roblox_studs`, or Parts.
Breaks when: one smooth mesh stands in it, or studs have different sizes. Fits: obby, tycoon, brainrot collecting, nostalgia.

### 2. Voxel
Shape: one cube size everywhere, stairs instead of slopes. Color: little noise per cube, 3 shades per material. Light: strong shadow in corners.
UI: pixel frame, pixel font for titles only. Sound: crunchy, dry. Route: MagicaVoxel or Blender, join into meshes.
Breaks when: cube sizes mix, or parts are rotated by odd angles. Fits: building, mining, survival.

### 3. Chunky low-poly
Shape: thick, few faces, one sharp chamfer, bent handles. Color: plain paint, grain only on wood. Light: clear sun, blue shadows.
UI: solid shapes, one outline rule. Sound: wood, thud, big. Route: `tools/blender/chunky.py`.
Breaks when: it gets smooth shading, thin sticks or tiny details. Fits: co-op, survival, simulators.

### 4. Smooth stylized
Shape: round bevels, pillow forms, big curves. Color: painted gradients, light top, dark foot. Light: soft with a warm bounce.
UI: big round corners, soft shadow. Sound: marimba, soft plucks. Route: Blender with real bevels and a painted texture.
Breaks when: polygons show on the outline, or all things are equally round. Fits: pets, farms, family games.

### 5. Anime cel
Shape: clean big planes, sharp hair and cloth tips. Color: two tones per surface, one hot accent. Light: hard edge between light and shadow, rim light.
Line: dark colored lines, not black. UI: slanted panels, speed lines, big numbers. Sound: sharp whoosh, metal ring, low hit. Route: Blender, two-tone texture, inverted shell or `Highlight` for the line.
Breaks when: soft shadows and realistic materials creep in. Fits: fighting, defense, RPG with powers.

### 6. Realistic
Shape: real sizes and wear where hands touch. Color: low saturation, many greys that lean warm or cool. Light: one source, dust, reflections, `LightingStyle` Realistic.
UI: thin, small, almost gone. Sound: recorded, with room echo. Route: PBR meshes (`SurfaceAppearance`), few, reused a lot.
Breaks when: one toy-like thing appears, or texture sizes differ. Costs the most on phones. Fits: horror, driving, military, showcases.

### 7. Clay and toy
Shape: soft lumps, tiny finger marks, slightly crooked. Color: warm, matte, 5 colors. Light: like a photo table, big soft light, short view.
UI: paper cut-outs, stickers. Movement: stepped, 12 poses a second for characters only. Sound: squish, tap. Route: Blender with a small noise in the shape.
Breaks when: surfaces shine or lines are perfectly straight. Fits: puzzle, cooking, short stories.

### 8. Retro 32-bit
Shape: very few polygons, sharp corners, fog close to the player. Texture: 64 to 128 pixels, dirty, visible pixels. Color: brown, green, sick yellow. Light: baked look, colored fog.
UI: small pixel text, blocky windows. Sound: low quality on purpose, hum. Route: Blender under 500 triangles, small textures.
Breaks when: modern bloom or smooth fonts join. Fits: horror, mystery, driving at night.

### 9. Paper and storybook
Shape: flat layers with thickness, folded edges, puppets on sticks. Color: ink plus three washes. Light: from the side so layers throw shadows.
UI: torn paper, handwriting for titles. Movement: swing around pins. Sound: paper, page turn, music box. Route: thin meshes with drawn textures.
Breaks when: things look solid from the side. Fix the camera. Fits: story, puzzle, side view.

### 10. Neon and synth
Shape: simple dark blocks, glowing edges. Color: near black plus two lights, for example cyan and magenta. Light: the lines are the light, wet floor.
UI: thin glowing frames, wide capital letters. Sound: synth bass, short clicks. Route: Parts, `Neon` in thin strips only.
Breaks when: everything glows. Rule: at most a tenth of the picture. Fits: rhythm, racing, arena, shooter.

### 11. Soft pastel and cozy
Shape: small, low, rounded, lots of small belongings. Color: light, close to each other, cream instead of white, brown instead of black. Light: late afternoon, lamps.
UI: cards with air, thin text, small icons. Sound: quiet, birds, kettle, soft steps. Route: smooth stylized with less contrast.
Breaks when: buttons shout or timers push. Fits: life sim, café, decorating, hangout.

### 12. Dark fairy tale
Shape: long, bent, too tall, too thin. Houses lean. Color: night blue and moss, one warm window. Light: moon behind things, mist low on the ground.
UI: old print, quiet. Sound: wood under stress, distant voice, silence. Route: chunky or smooth base with a bent silhouette.
Breaks when: it is only dark. Shapes must read against something lighter. Fits: scary co-op, adventure.

### 13. Minimal and abstract
Shape: spheres, planes, one thing in a big empty space. Color: two, a third for danger. Light: perfect gradients.
UI: one number. Sound: single notes that fit together. Route: Parts, exact spacing.
Breaks when: there is any filler. Fits: puzzle, precision obby, rhythm.

### 14. Silly and wrong
Shape: bad proportions on purpose, stretched photos you own, floppy bodies. Color: clashes, but the same clash everywhere. Movement: physics decides.
UI: looks like a cheap office program. Sound: mouth noises, squeaks. Route: anything, fast.
Breaks when: it is careless instead of silly. Controls must be excellent. Fits: party, physics comedy, meme games.

## Settings to start from
| Look | `LightingStyle` | Preset light | Palette | Corner radius | Motion |
|---|---|---|---|---|---|
| Studs | Soft | `BrightSim` | `Bricks` | 4 | snap, 0.1 s |
| Voxel | Realistic | `BrightSim` | `Meadow` | 0 | snap |
| Chunky | Realistic | `GoldenHour` | `Ember` | 8 | overshoot, 0.2 s |
| Smooth stylized | Realistic | `BrightSim` | `Candy` | 20 | bounce, 0.25 s |
| Anime cel | Soft | `CelNoon` | `Sakura` | 2, slanted | fast in, 0.08 s |
| Realistic | Realistic | `Overcast` | `Concrete` | 2 | linear fade |
| Clay | Realistic | `PhotoTable` | `Clay` | 12 | stepped |
| Retro 32-bit | Soft | `SickFog` | `Dither` | 0 | none |
| Paper | Realistic | `PhotoTable` | `Storybook` | 6 | swing |
| Neon | Realistic | `NeonCity` | `Synth` | 0 | hard cuts |
| Cozy | Realistic | `GoldenHour` | `Latte` | 16 | slow, 0.35 s |
| Dark fairy tale | Realistic | `MoonNight` | `Midnight` | 4 | slow fade |
| Minimal | Soft | `PaperWhite` | `CleanWhite` | 999 | smooth, 0.4 s |
| Silly | Soft | `BrightSim` | `Clash` | mixed | too much |

These are first guesses. Try them on the style test and change them by eye.

## Make a look of your own
**Mix two, one leads.** 70% from the first (shape, edge, surface), 30% from the second (color, light, UI). Studs with dark fairy tale light. Clay with neon signs.
**Take a rule from outside games.** A material (stained glass, knitting, circuit boards), a place and time (1970s bathrooms, a harbor at 5 a.m.), a craft (woodcut, enamel pins), a limit (only triangles, only three colors, no straight line).
**Write the ban.** The strongest line in a style guide is what never appears: "no pure white", "nothing round", "no text in the world".

Then the test: one corner, one character, one tool, one screen, one button. Three versions with a **different** lead, side by side, same camera (`gamekit board`). The owner picks one and says what they would steal from the others.

## Do we look like everybody else?
Answer before mass production. More than two yes: change something.
- Could the screenshot, without the title, be another game in our genre?
- Is it the first palette or font that came to mind, or the one from our last game?
- Do shop, HUD and loading screen look like every simulator: thick black outline, yellow title, green button?
- Do all props have the same height and the same amount of detail?
- Does the light come from an untouched template sky?
- Would the game work with another theme pasted over it, without anything feeling wrong?

Ways out, cheapest first: change the light and its color, change proportions by 30%, ban one color, change the camera height, give the UI the material of the world, give one common thing an odd shape that you repeat everywhere.

## Words for picture models
Say shape, surface, light, camera and what must not be there. "Low-poly" alone gives anything.
> Chunky low-poly game prop: a lantern. Thick shapes, few flat faces, one sharp chamfer on each edge, plain matte paint, no texture except wood grain. Warm key light from top left, cool shadow. Three-quarter view, whole object, plain light grey background, no text.

Swap the middle sentence for the look: *studs*: "built from toy bricks with visible studs, whole-stud sizes". *Cel*: "two flat tones per surface, hard shadow edge, thin dark blue lines". *Clay*: "hand-made clay, matte, slight finger marks, soft photo-table light".
*Retro*: "about 300 polygons, 64-pixel texture with visible pixels, muddy colors, thick fog". *Paper*: "layers of cut paper with thickness and small shadows, ink lines, three washes of color".

Don't write the name of a living artist or of another game. Describe what you like about it. You get a better picture and no trouble.

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
