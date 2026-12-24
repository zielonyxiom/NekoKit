# 24 · BlockForge from the inside

For an agent, or a person, who has never seen it. Read `07-BLOCKFORGE.md` to install it, this page to understand it.
Written from the source code (public repo `zielonyxiom/modelkit`, commit ce56993, December 2026). The examples marked **ran** were
run through the real app. What could not be tried is listed at the end.

## In one paragraph
BlockForge (now named ModelKit) is a small server on your PC plus a browser tab. The server owns **one list of simple parts**: boxes,
cylinders, spheres, wedges, and groups. Every change, from the mouse, the built-in AI or your agent, is a command on that list.
The browser tab draws the list with three.js, and only the browser can make pictures and measure them. It is not a sculpting tool and
it does not turn a picture into a finished mesh. It lets an agent **place parts, look, measure the difference, and fix**.

## How the pieces talk
```
agent ── stdio (JSON-RPC) ── mcp/mcp-server.js ── HTTP ── server (port 5177) ── events ── browser tab
                                                          owns the model            draws, renders, compares
                                                          saves projects/<name>/    exports .rbxmx and .lua
```
| You ask for | Done by | So you need |
|---|---|---|
| `add_parts`, `update_parts`, `mirror_part`, `get_model`, `check_geometry` | server only | app running |
| `render_views`, `render_vs_picture`, `check_sides`, `polish_model`, both exports | browser tab | app running **and** the tab open |
| `generate_mesh` | a Hugging Face Space, or your own ComfyUI | internet and free quota, or a GPU |
| `generate_references` | the picture service from Settings | that service, maybe a key |

One model is open at a time. Two agents on one app overwrite each other's project.

## The model format
```json
{ "name": "Potion Stand", "style": "smooth", "nextId": 5, "parts": [
  { "id": "p1", "type": "group", "name": "LeftPost", "parent": null, "pivot": [3.5, 3.4, -1.5], "rotation": [0, 0, 0], "visible": true },
  { "id": "p2", "type": "cube", "name": "LeftPost_Beam", "parent": "p1", "position": [3.5, 5.7, -1.5], "size": [0.6, 4.6, 0.6],
    "rotation": [0, 0, 0], "color": "#7a4a2b", "shape": "box", "material": "smooth", "visible": true } ] }
```
When you send parts with `add_parts` you write `kind` ("cube" or "group") and the parent's **name**. Ids are given by the server.

| Field | Meaning | Limits |
|---|---|---|
| `position` | **center** of the part in model space, never relative to the group | 3 decimals |
| `size` | width x, height y, depth z in studs | above 0, or the whole call fails |
| `rotation` | degrees, order XYZ. Part: around its center. Group: around its pivot, turns all children | |
| `pivot` | groups only, absolute. Put it at the joint | |
| `shape` | `box`, `cylinder` (stands along Y), `sphere` (fits the size, so eggs work), `wedge` (tall at −Z, runs down to +Z) | |
| `material` | 21 names: `smooth` `plastic` `neon` `glass` `metal` `wood` `woodplanks` `fabric` `ice` `slate` and more | |
| `color` | `#rrggbb`, a BrickColor name, or a simple word like `gold` | |
| `variant`, `gradientDecals` | only for the house style | |

Names are unique. A second `Leaf` becomes `Leaf_2`, so give good names yourself: later calls find parts by name.

## Directions, the thing most agents get wrong
- 1 unit = 1 stud. Y is up. The model stands on y = 0 and is centered on x = 0.
- It **faces +Z**. Its own left is **+X**. In the front picture its left side is on the **right** of the image.
- A box that stands on the ground has `position.y = height / 2`.
- Rotation X with a plus sign tips the top toward the front: a head nods, a roof slopes down to the front.
- Roblox faces −Z. The export turns everything 180° around Y for you. Don't turn it yourself. A post at x = 3.5 ends at x = −3.5 in the file. That is right, it is still the model's left. (ran)

## What a command does
Each call runs as one step: all of it works or **none** of it. One bad row in `update_parts` undoes the good rows too, and the
message says which one: `updates[1]: No part with id or name "nope"` (ran). Fix that row, send the call again. There are 200 undo steps in the app.

`mirror_part` copies a part or group to the other side of x = 0 and swaps Left and Right in names, also `_L` and `_R`. Build one side, mirror, then make a
few things on purpose uneven.

## Example 1: a potion stand, 13 parts (ran)
```json
add_parts {"parts":[
 {"kind":"group","name":"Counter","pivot":[0,0,0]},
 {"name":"Base","parent":"Counter","position":[0,1.5,0],"size":[7,3,3],"color":"#7a4a2b"},
 {"name":"Kickboard","parent":"Counter","position":[0,0.3,0],"size":[7.4,0.6,3.4],"color":"#4d2e1c"},
 {"name":"Top","parent":"Counter","position":[0,3.25,0],"size":[8,0.6,4],"color":"#b9793f"},
 {"kind":"group","name":"LeftPost","pivot":[3.5,3.4,-1.5]},
 {"name":"LeftPost_Beam","parent":"LeftPost","position":[3.5,5.7,-1.5],"size":[0.6,4.6,0.6],"color":"#7a4a2b"},
 {"name":"LeftPost_Cap","parent":"LeftPost","position":[3.5,8.1,-1.5],"size":[0.9,0.5,0.9],"color":"#4d2e1c"}]}
mirror_part {"id":"LeftPost"}          → RightPost, RightPost_Beam, RightPost_Cap
add_parts {"parts":[
 {"kind":"group","name":"Roof","pivot":[0,8,-0.5],"rotation":[12,0,0]},
 {"name":"Cloth","parent":"Roof","position":[0,8.5,0.2],"size":[8.8,0.5,5],"color":"#6b327c"},
 {"name":"Cloth_Edge","parent":"Roof","position":[0,8.15,2.6],"size":[8.8,0.9,0.4],"color":"#f5cd30"},
 {"kind":"group","name":"Potion","pivot":[-2,3.55,0.6]},
 {"name":"Glass","parent":"Potion","position":[-2,4.15,0.6],"size":[1.2,1.2,1.2],"shape":"sphere","material":"glass","color":"#04afec"},
 {"name":"Liquid","parent":"Potion","position":[-2,4.05,0.6],"size":[0.9,0.8,0.9],"shape":"sphere","material":"neon","color":"#12eed4"},
 {"name":"Neck","parent":"Potion","position":[-2,4.9,0.6],"size":[0.4,0.6,0.4],"shape":"cylinder","material":"glass","color":"#04afec"},
 {"name":"Cork","parent":"Potion","position":[-2,5.25,0.6],"size":[0.5,0.3,0.5],"shape":"cylinder","color":"#bc9b5d"}]}
render_views {}
export_roblox {}
```
What to learn from it: masses first; every thing overlaps its neighbor a little so nothing floats; the roof is a **group with one rotation**, its children
are written as if the roof were flat; the kickboard and top stick out, which gives three shadow lines for two extra parts.

## Example 2: a limb that can move later
```json
{"kind":"group","name":"LeftArm","pivot":[1.5,4,0]}
{"name":"LeftArm_Upper","parent":"LeftArm","position":[1.9,3.3,0],"size":[0.8,1.6,0.8]}
{"kind":"group","name":"LeftForearm","parent":"LeftArm","pivot":[1.9,2.5,0]}
{"name":"LeftArm_Lower","parent":"LeftForearm","position":[1.9,1.8,0],"size":[0.7,1.5,0.7]}
```
Pivots sit at shoulder and elbow. In Roblox the groups become Models. There are no joints in the file: add `Motor6D`s at those points yourself.

## Building from a picture
1. The owner drops the picture into the app. For stud models **count the studs**: a face with 9 by 3 studs is 9 wide and 3 rows high.
2. Optional scan: `generate_mesh`. The app cuts out the background, sends the picture to the chosen model, puts the result on y = 0, scales it to
   the target height and tries four rotations to find the front. Check it with `render_comparison`, fix with `set_mesh_transform {"yaw":90}`.
3. `mesh_slices {"axis":"y"}` cuts the scan into slabs and gives real sizes: where the legs end, how thick the body is.
4. Build the big masses, then compare.

| Tool | Compares | Read it like this |
|---|---|---|
| `render_vs_picture` | model and picture from the picture's own camera | the check that counts. Red = missing, blue = too much |
| `render_comparison` | model and scan, six sides | good for depth. Scans are lumpy, don't chase noise |
| `check_sides` | how much of the scan's outline is filled from front, back, left, right | below 0.8 at the back means the back is empty |
| `render_views` | nothing, only shows | you compare with your own eyes |

**The score** is IoU: pixels both have, divided by pixels either has. 1.0 is the same outline. It only sees the **outline**. A model can score 0.9 with wrong
colors, no face and an empty back. Aim for about 0.85, then stop looking at the number and look at the picture. Two rounds without gain: stop.

## What `polish_model` really does
For each part it tries small steps (0.5, 0.25, 0.1 studs; with `fine` 0.25, 0.1, 0.05): move, resize, tilt. After each try it renders the outline from five sides and from the
picture's camera. The picture counts 4, each scan side counts 1. A change stays only if the score rises more than a small cost for
leaving your design. So:
- It needs a scan. Without one it refuses.
- It improves a model that is nearly right. It never adds a missing part.
- It skips parts smaller than 0.25 cubic studs.
- It knows nothing about beauty. Look afterwards for crooked parts, and run it before the small details, not after.

`colors_from_picture` gives every group of same-colored parts one color, measured from the pixels they cover. Too few pixels (eyes, thin stripes) keep yours. The
light in the picture ends up in the color, so check in the game's own light.

## `check_geometry`: what it finds and what it misses
Finds: **crossing** (a part goes through another and comes out), **poke** (sticks out less than 0.12), **hidden** (fully inside), **edge** (corners past the
block below), **z-fight** (two faces in one plane, they flicker).

Misses, seen in the code and in runs:
- **Rotation of groups is ignored.** A tilted roof group is checked as if it were flat. Look at those places yourself.
- **Partly overlapping flush faces.** Two equal boxes shifted by half their width had flickering tops and the tool said clean (ran). It only reports when the middle of one face lies on the other.
- **Glass.** Liquid inside a bottle is reported as hidden (ran). With `fix: true` it would be **deleted**. Don't use `fix` on models with glass.
- The bounds in `get_model` ignore rotation as well.

After import run `Audit` in Studio too (`tools/studio/Audit.luau`).

## Styles and `roblox_snap`
| Preset | Parts look like | Snap |
|---|---|---|
| `roblox_smooth` | SmoothPlastic, free sizes | optional, 0.05 grid |
| `roblox_lowpoly` | same, bolder proportions, wedges as chamfers | optional |
| `roblox_studs` | whole studs, 0.4 / 1.0 / 1.2 heights, classic colors | yes, mode `studs` |
| `roblox_house` | tilted blocks with 2022 material variants and shading decals | **never** |
| `custom` | rules from your own pictures in `style/` | your call |

Snap in `studs` mode sets rotations to 90° steps, also those of groups: a head tilted by 30° stands straight afterwards (ran). `keep_tilt: true` keeps them.
`roblox_house` was made for one game's trees. It wants those material variants in your place and a shading picture from Roblox. For another game use another preset, or
your own variants. `tree_template` and `style_check` compare with 50 trees that are **not in the public repo**, so there they answer "missing". `tree_skeleton`,
`tree_roots` and `add_detail` work.

## Details without boring boxes
`add_detail` has 14 designed kinds: leaf, sprig, fruit, flower, crystal, studded_plate, ornament, lantern, spot, drip, star, mushroom, bolt, banana.
`{"kind":"crystal","scatter":{"on":"Rock","count":6,"faces":"top"}}` spreads them evenly around, also at the back. A crystal is about 12 parts, so watch the count.
`vary_shades {"amount":0.04}` makes big one-color areas less flat.

## Export
- `export_roblox` writes `projects/<name>/<name>.rbxmx`. Drag it into Studio. Groups become Models, everything is anchored.
- `export_studio` writes a Luau script. Run it through the Studio MCP in Edit, or paste it into the command bar. It finds the ground, and **deletes an older object with the same name in Workspace**. Use a name that nothing else has.
- Shapes are corrected for Roblox: cylinders lie along X there, wedges are tall at the other end. Eggs become a part with a sphere mesh.
- `scale_model {"height":10}` keeps it on the ground. Size next to a player: a character is a bit over 5 studs.

**After import, always:** collisions (all parts collide, small ones shouldn't), `CastShadow` off for tiny things, one main part for moving, join same-colored parts if it is used
many times (`06-MODELING.md`), look in the game's light.

## Without MCP
Everything the agent does is one HTTP call. Useful for scripts and for finding out what is wrong:
```console
curl http://127.0.0.1:5177/api/state
curl -X POST http://127.0.0.1:5177/api/tool -H "Content-Type: application/json" -d "{\"name\":\"get_model\",\"input\":{}}"
```

## When it goes wrong
| You see | Reason | Do |
|---|---|---|
| "ModelKit app is not running" | server is off or another port | `npm start`; other port: set `MODELKIT_URL` for the MCP server |
| Renders wait and then fail | no browser tab open | open http://localhost:5177 and leave it in front |
| Model is mirrored | left built at −X | rebuild on +X, or mirror and delete the wrong half |
| Lies on its face in Roblox | built facing +Y or turned by hand | face +Z, stand on y = 0 |
| Good from the front, empty behind | only looked at the picture | `check_sides`, `render_views` back |
| Score stuck at 0.7 | camera guessed badly, or a mass is missing | `render_vs_picture {"rematch": true}`, then look for one large red area |
| Looks like a pile of boxes | 60 parts of the same size | three sizes: few big, some medium, few small |
| Quota message from the scan | free GPU time is used up | wait, other backend, own token, or build without a scan |
| Tilted parts became straight | `roblox_snap` | undo, don't snap this style |

## When not to use it
Smooth organic bodies, cloth, faces with expressions, realistic things: use Blender or a mesh service (`06-MODELING.md`). A single crate: `Forge` in Studio is faster.
BlockForge is best for block, stud and simple low-poly things with a picture to match.

## Not tried
The scan services, `polish_model` and `colors_from_picture` with a real scan, the ComfyUI route, and the import in Studio were read in the code, not run for this page.
Classic stud surfaces are written into the file. Check in your Studio whether they are drawn; if not, use a stud material variant.

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
