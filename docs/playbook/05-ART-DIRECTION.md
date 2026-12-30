# 05 · Art direction

**Fourteen complete looks, mixing them, and a test against looking like everybody else: `25-STYLES.md`. Palettes and gradients: `27-COLOR-AND-GRADIENTS.md`.**

## Find the look (before the first real model)
1. Pick one family: studs, voxel, chunky low-poly, smooth stylized, realistic, anime cel. Know why.
2. Reference board, 10 to 30 pictures. Mark on each what you take: shape, color, light, mood.
3. Palette: five colors (ground, main, second, accent, dark). `gamekit palette board/`, then adjust by eye in the game's light.
4. One light setup. Day and night if needed. Start from `Presets.applyLighting(...)` and tune.
5. **Style test**: one corner of the world, finished, with player, two props, one shop, the HUD. Owner says yes or no.
6. Write it into `docs/DESIGN.md` as rules somebody else could follow: edge size, texture yes or no, color list, outline yes or no.

*Example:* one of our games went from "too blocky" to "too smooth, too many polygons" to the version that was right: chunky
low-poly, one sharp chamfer, flat faces, plain paint, grain only on wood, few but big details. Three rounds on one truck and
one axe. Doing those rounds on 40 models would have cost a week.

## Composition
- One focal point per area: the tallest, brightest or most colorful thing. Paths lead to it.
- Big shapes first, then medium, then a few small. Rule of thumb 70 / 20 / 10.
- Ground is never one flat plane: height, a second color, edges, a few stones or plants in groups of 3 and 5.
- Leave empty space. A packed lobby reads as chaos.
- **"It looks sloppy" usually means three things:** too many objects in one place, plain shapes, weak textures. Adding more makes it worse. Take half away, make the rest well, leave open ground around it.
- Background layers: near things detailed, far things simple and bluer.

## Color
- World calmer than gameplay: things you can use are more saturated than the scenery.
- Enemies, rewards and buttons have colors the scenery does not use.
- Never judge a color in the picker. Judge it in a capture under the game's light.
- Check in greyscale: does the important thing still stand out?

## Light
- One main light direction. Every lamp has a visible source.
- Night needs contrast, not blackness: moon rim, warm lights, readable ground.
- `Lighting.LightingStyle` decides the base: **Realistic**, or **Soft** for a flat, retro Roblox look. `ShadowSoftness` only works in Realistic. Choose first, then tune. A running game can't write it: set it in Studio, or in `default.project.json` under `Lighting` if you use Rojo.
- **No `Sky` in Lighting, no haze:** Roblox then doesn't draw the `Atmosphere`. The presets add a Sky when there is none.
- Try all light presets with one click each: the NekoKit panel in Studio (`gamekit plugin`). The scene for a fair comparison is `brand/scene.luau`: same house, same camera.
- All 16 with the names for `Presets.applyLighting("Sunset")`:

![The same tea house in 16 kinds of light, each with its name](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/docs/pictures/lights.webp)

- Moon, sun and stars belong into the `Sky`. A giant ball as a moon model can look near and vanish in the fog.
- Shared Lighting is touched by one person at a time and restored after captures.

## Words in the world
Plain names, plain verbs. Names that players can read aloud. Same language and tone everywhere.

<!-- nekokit -->
```text
 /\_/\   *
( ^.^ ) /   NekoKit
 > # </     github.com/zielonyxiom/NekoKit
```
