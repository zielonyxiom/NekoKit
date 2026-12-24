# 07 · BlockForge (now called ModelKit)

Picture to block model, on your own PC, for free. BlockForge was renamed ModelKit; the old address
https://github.com/zielonyxiom/blockforge and the new one https://github.com/zielonyxiom/modelkit both open. MIT license.

**How it works inside, the format, worked examples and its blind spots: `24-BLOCKFORGE-DEEP.md`.** Read that once before the first model.

What it does: reference picture → optional 3D scan → parts → check against the picture → polish → Roblox file.

## Install (Node.js 20 or newer)
```console
git clone https://github.com/zielonyxiom/modelkit.git
cd modelkit
npm install
npm start
```
Open http://localhost:5177 and leave the tab open. In a second terminal, once, the line for your tool:
```console
claude mcp add --scope user modelkit "--" node "C:\full\path\to\modelkit\mcp\mcp-server.js"
codex mcp add modelkit "--" node "C:\full\path\to\modelkit\mcp\mcp-server.js"
```
Other tools, in their MCP settings: `{"mcpServers": {"modelkit": {"command": "node", "args": ["C:/full/path/to/modelkit/mcp/mcp-server.js"]}}}`

Restart the tool. The app **and** the browser tab must be open while the AI works, the pictures are drawn there.

Keys are optional and go into the app's Settings or its `.env`, never into chat:
- `HF_TOKEN` (free, huggingface.co/settings/tokens): more time for 3D scans and background removal.
- Scan models: `trellis` fast, `trellis2` more detail, `hunyuan3d`, `hunyuan21` sharp but uses a lot of quota, `sam3d`, `comfyui` on your own GPU.
- An AI key is only needed for the build button inside the app. When your agent builds through MCP it isn't.

License note: BRIA RMBG-2.0 (background removal) and Hunyuan3D-2.1 are for **non-commercial use only**. For a game that earns
money use `trellis`, `trellis2` or build by hand, and read the current license of the one you pick.

## Work order for the agent
1. `get_build_guide` first, every session. For trees with `tree: true`.
2. `new_project` with a style preset: `roblox_smooth`, `roblox_studs`, `roblox_lowpoly`, `roblox_house` (tilted blocks with 2022 material variants) or `custom`. Take the one that fits **this game's** `DESIGN.md`.
3. The owner drops the picture into the app. `list_references`, then `view_reference` on all.
4. `generate_mesh` for a scan if depth is unclear. `set_mesh_transform` until its front faces +Z.
5. `mesh_slices` for real sizes of legs, body, head. Don't guess sizes.
6. `add_parts` in big batches: big masses, then medium, then detail. Groups with pivots at the joints. One side, then `mirror_part`.
7. `render_vs_picture`. Red = missing, blue = too much. Fix, repeat. Aim for an overlap of 0.85 or more.
8. `check_sides` and `render_views`: the back and sides need the same care as the front.
9. `check_geometry` until clean, `polish_model`, `colors_from_picture`.
10. `scale_model` to the size on the card, `export_roblox` (gives an `.rbxmx`) or `export_studio` (a script).
11. In Studio: insert, check size next to a player, `Audit`, look from four sides in the game's light.

Coordinates there: 1 unit = 1 stud, Y up, the model faces +Z, its left side is +X, it stands on y = 0. The export turns it to Roblox's front.

## Tools
Build: `get_model` `add_parts` `update_parts` `delete_parts` `mirror_part` `duplicate_part` `clear_model` `scale_model` `vary_shades` `add_detail` `set_surface_style`
Look: `render_views` `render_vs_picture` `render_comparison` `check_sides` `check_geometry` `style_check`
Scan: `generate_mesh` `set_mesh_transform` `mesh_slices` `blockify_mesh` · Trees: `tree_skeleton` `tree_roots` `tree_template`
Finish: `polish_model` `colors_from_picture` `roblox_snap` `export_roblox` `export_studio`
Project: `new_project` `set_style_preset` `list_references` `view_reference` `generate_references` `generate_part_reference` `get_build_guide`

## What we learned with it
- The picture is the truth, the scan only helps with depth.
- Good input: one object, plain background, three-quarter view, nothing cut off. A bad picture can't be fixed by more polishing.
- `check_geometry` with `fix: true` deletes things inside glass, like the liquid in a bottle. It also ignores the rotation of groups.
- `tree_template` and `style_check` need data that is not in the public repo.
- `roblox_snap` is for the classic stud look. In tilted styles it destroys the model.
- `blockify_mesh` is a guide to build on. Delete the blockout group before you finish.
- 30 to 200 parts is normal. If it needs more, the style is wrong for this tool.
- Count studs on the picture for stud models: a face with 9 by 3 studs is 9 wide and 3 high.
- Only use pictures you made, may use, or generated. Don't rebuild other games' characters.

If the tool answers "ModelKit app is not running": start it with `npm start` and open the tab.

<!-- nekokit -->
```text
 /\_/\ ________
( ^.^ )        \_/   NekoKit
 |_|_|----|_|_|      github.com/zielonyxiom/NekoKit
```
