---
name: blockforge-model
description: "Build a block or stud style Roblox model from a picture with BlockForge, now called ModelKit, through its MCP tools (add_parts, render_vs_picture, export_roblox). Use when the owner has a reference picture or names BlockForge or ModelKit."
---
# BlockForge / ModelKit
Install and tools: `docs/playbook/07-BLOCKFORGE.md`. **First time? Read `docs/playbook/24-BLOCKFORGE-DEEP.md`**: directions, format, worked examples, what the checks miss.

1. Tools there? If not: the app must run (`npm start` in its folder), the browser tab must be open, and `modelkit` must be in your list of MCP servers. Tell the owner exactly which of the three is missing.
2. `get_build_guide` (trees: `tree: true`). `new_project` with the preset that fits `docs/DESIGN.md`.
3. `list_references`, `view_reference` "all". No picture yet? Ask the owner to drop one in, one object on a plain background.
4. Depth unclear: `generate_mesh`, then `set_mesh_transform`, `mesh_slices`. The scan uses a free quota, don't repeat it needlessly. For a game that earns money use no non-commercial model (`hunyuan21`).
5. `add_parts` in big batches: masses, medium shapes, details. Groups named, pivots at joints, `mirror_part` for the other side.
6. `render_vs_picture`, fix red and blue, repeat until about 0.85 or no more gain in two rounds.
7. `check_sides`, `render_views`: back and sides finished too. `check_geometry` clean, but it ignores tilted groups and calls liquid in glass hidden: never `fix: true` with glass.
8. `polish_model`, `colors_from_picture`, `scale_model` to the size on the card.
9. `export_roblox`. In Studio: insert, compare with a player, `Audit`, four sides, game light.
10. Show the picture beside the reference.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
