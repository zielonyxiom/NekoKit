---
name: roblox-modeling
description: "Make 3D models for Roblox: props, tools, weapons, vehicles, creatures, buildings, trees. Choose between parts, cut shapes, Blender scripts, BlockForge or Studio generators, then check from all sides. Use for any new or improved model."
---
# Make a model
Page: `docs/playbook/06-MODELING.md`. Style: `docs/DESIGN.md`. No style there yet? Do a style test with two models first.

1. **Card** (`assets/models/<kind>/<name>/card.md`): use, distance, size in studs, palette, references, budget (from a full server down to one model), front axis, moving parts.
2. **Way.** Blocks or studs: Luau script. Chunky cut shapes: `tools/studio/Forge`. Picture to blocks: `blockforge-model`. Hero item or vehicle as one mesh: `tools/blender/chunky.py`, start from `example_axe.py`. Rare item with a swirl finish or aura: `docs/playbook/34-RARE-ITEMS.md` and `example_swirl_axe.py`. Fast background prop: `generate_mesh` or `generate_procedural_model`, then make it fit the style.
3. **Silhouette** first, in one color. Exaggerate the important part. Taper, bend, vary sizes.
4. Shapes, then two or three story details, then color. Texture only where it means something.
5. **Look yourself** at front, right, back, left, three-quarter, top. Something that moves: in a moved pose too. Write down three weaknesses, fix them, look again. At least one such round.
6. **Numbers**: `Audit.run` finds flicker, parts and triangles against the budget, stands on the ground, pivot right. An exported file: `gamekit mesh model.glb --loose` finds missing faces, pieces in the air, lost colors and heavy parts. Before every upload.
7. **In the game**: next to a player or in the hand, in the game's light, on phone size. Collision: walk against it, through it, into it.
8. Show the picture. After the yes: next model. Uploads only after the owner's yes.

A set (five tools, four shops): design all silhouettes side by side first, so that no two look alike and better looks better.

Studio joins: place saved, one or two models per call, nobody playing, keep the uncut source, `PreciseConvexDecomposition` if players touch it.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
