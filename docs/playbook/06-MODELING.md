# 06 · Modeling

**Example from our game** (one vehicle and one creature in the same style):

[![Truck from four sides](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/truck.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/truck.webp)
[![Vampire](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/vampire.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/vampire.webp)

## Pick the way per model, not per habit
| Way | Best for | Weak at |
|---|---|---|
| **Parts by script** in Studio (`execute_luau`) | stud and block looks, buildings, props, things that must change in game | organic shapes, very high part counts |
| **Forge** (`tools/studio/Forge`) | chunky cut shapes, rocks, trees, tools, no upload needed | heavy: can crash Studio if you do too much at once |
| **BlockForge / ModelKit** (`07-BLOCKFORGE.md`) | picture to block model, checked against the picture | smooth or thin shapes |
| **Blender by script** (`tools/blender/chunky.py`) | hero items, vehicles, one mesh with one texture, thumbnails | needs an upload (owner's yes) |
| **Studio's own AI tools** (`generate_mesh`, `generate_procedural_model`, `generate_material`) | fast props, first ideas, background things | style drifts, too many triangles, rate limits, uses the owner's account |
| **Creator Store** | placeholders, sounds, very common props | mixed styles, hidden scripts. Check every script inside, or delete them |

Never mix detail levels. If AI meshes are smooth and your world is blocky, restyle or don't use them.

## Pipeline for every model
1. **Card**: name, what it is for, how close the player gets, size in studs, palette, two references, budget.
2. **Silhouette**: only big shapes, one grey color. Shrink the picture to 64 pixels. Still clear? Go on.
   Check the one proportion that makes the thing what it is, by itself and with a number. A sniper rifle is at least 2.5 times as long as it is high, or it reads as a toy pistol.
   Right after this first rough build: set the total length in studs and count the triangles per mesh. Both are cheap to change now and expensive after the details.
3. **Shapes**: medium forms, bends, tapers, chamfers.
4. **Story detail**: two or three details that say who made it, who uses it, how old it is. A wrapped grip, a patched roof.
5. **Color**: main, second, accent. Test in the game's light.
6. **Check** with numbers: `Audit` for flicker, `WorldCheck` for floating, triangles and parts against the budget.
7. **Look** at front, right, back, left, three-quarter and top. Fix what you see. Look again.
   A collection: look at all of them in thumbnail size on their rarity color. Weak silhouettes show at once.
8. **In the game**: next to a player, in the hand, at the real distance, on a phone.
9. Show the owner the picture. Only then the next model.

## Size anchors
Player about 5 to 5.5 studs. Door 4.5 wide, 7.5 high, more if vehicles or groups pass. Storey 10 to 12. Table 3 high, seat 2.
Steps up to 2 studs are climbed without jumping. Rooms need more space than real ones: the camera has to fit in.
Walk through every door with a real avatar.

## Shape rules
- **Exaggerate the part that matters**: axe head, truck wheels, monster hands.
- Taper and bend. Straight pipes and equal boxes look dead. A trunk made of three segments with a small turn looks alive.
- Chamfers catch light. One flat chamfer = chunky and crisp. Many segments = soft plastic toy. Decide once for the whole game.
- Different sizes: one big, two medium, some small. Same-size pieces read as noise.
- Nothing thinner than about 0.15 to 0.2 studs. It shimmers.
- Bevel, strap, rivet, notch on hero items. Plain on background props.
- Symmetric things get one thing that is not symmetric.
- Better version of a tool: bigger, new silhouette, richer material, not only another color. It must still not block the view.
- Build the back too. Players walk around things.
- Every shop, enemy and zone gets its own silhouette. Test: fill them black. Can you still tell them apart?

## Color and material
- One hue family with 3 to 5 shades plus one accent.
- Texture only where it says something: grain on wood, not on metal, paint or snow.
- Large plank textures on thin parts look like bricks.
- Lighter on top, darker below makes simple shapes read well.
- Soft shade painted per vertex needs vertices. On one big flat face it turns into dark streaks: build flat ground pieces from rings.
- **Neon turns pale colors white.** It pushes every color channel above about half to full. A glow color needs at least one channel at 0.2 or less (51 of 255): `#FF1F78` stays pink, `#FF7AA8` goes white. A pale shape gets another material.
- Pure white glow and almost black base colors swallow the shape. Tint the glow, take a lighter dark and keep the darkest tone for the gaps.
- **A picture on a mesh (`TextureID`) covers its `Color`.** If color should show the level or the rarity, give each level its own picture, or leave these parts without one. Then put all levels side by side once and look.
- Neon only for things that glow. Glass only where you look through.
- Transparent layers behind each other sort badly. Use few.
- A joined part (union) keeps one color only if `UsePartColor` is on. Head and body meshes can ignore Material.

## No flicker, no floating, no crossing
- Two faces on one plane flicker. Offset by 0.04 to 0.05 studs or cut the overlap away.
- `Audit.run(model)` shoots rays and lists pairs that fight. `Audit.fix(model)` lifts the smaller part a hair.
- A part that ends inside another is fine. A part that pokes out at the far side is a bug.
- After a move, a rescale or a terrain change run `WorldCheck.report(map)`. Once, 223 of our trees were floating after one terrain edit.

## Joining and cutting (CSG)
- LAW. Save the place first. One or two models per call, then wait. Never during a playtest. Big jobs crashed Studio.
- Joining by color with `Melt` turned a forest from about 4,700 parts into 420 with the same look.
- LAW. Joined shapes that players touch need `CollisionFidelity = PreciseConvexDecomposition`, or a cave is one solid block.
  Small things nobody touches: `CanCollide = false`, `CanQuery = false`, `CanTouch = false`.
- Moving and glowing pieces stay separate, with clear names.
- Keep the source: script or uncut parts in `ServerStorage` or a file. A union can't be edited well later.

## Meshes
- Under 20,000 triangles or Roblox refuses. Hand item about 300 to 3,000, prop 100 to 1,500, vehicle 5,000 to 10,000.
- One mesh with one baked texture beats twenty meshes. Repeat the same mesh: the engine draws copies cheaply.
- Pivot at the place it turns around: wheel center, door hinge, grip.
- A `Part` with the shape Ball always stays round. An egg or a flat drop: a block with a `SpecialMesh` of type Sphere.
- Front along one agreed axis. Write it on the card.
- Import with the 3D Importer, check scale, collision, and that it still looks like the render.
- `generate_mesh`: ask for a few at a time. After about 15 at once we were blocked for a while.
- Generate in Edit mode, not while the game is playing.
- Look at generated hair, hats and helmets from the front, side and back, **on the head**. They can bring a white head or loose crumbs along. Crumbs: read the mesh with `EditableMesh`, find the pieces that hang together, remove the small ones below the hair, save it as a new mesh.

### Read the file back before you upload
![A small house. From the front it looks finished. From behind, with the inside painted pink, a whole wall is missing](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/docs/pictures/holes.webp)

`gamekit mesh model.glb --budget 3000` reads what was really exported, from any 3D program. A picture hides most of these.
- **Open edges** must be 0 for every part: an edge with a face on one side only means a face is missing. Treat each one as a fault until it is measured, "that rim is hidden anyway" was wrong for two of three parts. Measure: paint the inside of the faces in a loud color and render the part alone from about 40 directions. `chunky.py` does the same with rays (`inside_seen`).
- **Triangles per part**, not only the sum. The biggest four show where to save. Small round things need 5 to 8 sides, not 24. Save on round tubes and rings, not on thin curved shapes: those need small steps or the bend gets corners.
- **Loose pieces**: `--loose` names pieces that touch nothing, for a file with one model. A check like this found faults on 19 of 60 characters that looked fine in pictures: drops, tools and hands hung in the air next to the body.
- **Vertex colors** (`--colors` fails without them). Seen in Blender 4.1: the export wrote them only when the material uses them, so connect a Color Attribute node to the base color.
- **Pictures the right way up.** Load the exported file into an empty scene and look at it once: a texture can arrive upside down, and in the original scene you never see that.
- **UVs** a hair inside the picture, 0.001 to 0.999. At the very edge a pattern folds over.
- **After the upload** load the asset without placing it in the world, and compare the middle of each part with the numbers from the file. Take a part that is not symmetrical (a bolt, a handle on one side): it shows if the model arrived mirrored or turned.
  Measure direction, scale and part color on the real asset before you write code for it. The importer can set the part color to grey, which makes painted colors dull: set it to white. Still washed out under a bright sky? `Reflectance` to 0 and a light grey instead of pure white.
- **One file first.** Upload one as a test, check it in the game, then the rest.

### Soft edges without holes
- A corner must be rounder than the soft edge is wide. Otherwise the inner outline crosses itself and faces disappear. Tips the same: wider than two soft edges.
- Holes: a smaller soft edge than outside (half is good), and some flat space between two holes and up to the rim.
- Round only sharp corners (more than about 25 degrees), and only on plates thick enough to show it. Gentle arcs and thin plates gain nothing.
- Where two round shapes meet, let one go in short and steep. Two surfaces that meet slowly make a saw edge.

### Light versions of a model
First count: triangles of one model x how many are on screen. Do it before you build details, then maybe no light version is needed.
1. Remove what nobody can see: faces inside the body, under hats, where parts overlap. In one set of characters that was 15 to 40 percent, with no visible change.
2. Then reduce the rest. Keep eyes and the borders between colors out of it, they break first.
3. Put the detailed and the light one side by side, for every model. A busy model gets a bigger budget than a plain one.
4. The middle of a mesh moves when faces go. Place the parts by the numbers of the light file (`gamekit mesh` shows them), not by the old ones.

### A cheap black outline
A second copy of each part, a little larger along its normals, black, with its faces turned inside out. Only the far side of the shell is drawn, so a line stays around the part. It also works inside a `ViewportFrame`.
The shell must close over holes in the part, or the line breaks there. Count its triangles too: it doubles the part.

### Many skins for a set
Give all items of the set the same picture layout (barrel here, grip there). Then one skin is one upload and fits every item.
Draw all pictures first, then render. A render that reads a picture while it is being written shows black parts.
Judge a skin only on the model, never as a flat picture: stretching, seams and a pattern on the wrong spot show up there. Render every one.
Go through every sign on a skin and ask what else it means. Real runes and symbols are not decoration. Use moons, diamonds, dots.

### Placing parts
- Never by guessed numbers. Shoot a ray at the body and put the part where it hits. Shoot from outside inwards: a ray that starts inside a face plate puts the eyes behind it.
- Held things: move the grip to the nearest point of the hand or wing, then add a small hand around it.
- Give color regions before you move a part. Afterwards the color rule looks at the wrong place.
- One function places each part, once. Moved twice, a chest plate lands on the head.
- A model that opens or breaks (egg, chest, shell): every prop touches the piece it belongs to. Closed, it looks right anyway. Open, it hangs in the air. Look at it open, and check each half as its own file with `gamekit mesh --loose`.
- Thin stripes and straps: a tube along the surface, or subdivide first. Cut out of a coarse mesh they get torn edges.

**Swords, axes, pets and other things that should look rare:** shapes, a swirl finish and auras are in `34-RARE-ITEMS.md`.

## Characters and animals
- Rig before detail: Motor6Ds or bones with names. Joints at hip, knee, shoulder, elbow, neck.
- **Things put on later** (glowing eyes, hats, horns) hang on the joint they belong to, never at a fixed height above the feet: a taller body gets its eyes in the neck. Place = old place + (joint of this model - joint of the model it was made for). Then put **every** model in a row with it, one picture for each 15, and look.
- The `PrimaryPart` of an R6 avatar can be the head. For place and direction always take `HumanoidRootPart`.
- Look at a moved pose too, not only at rest: neck turned 40 degrees, wings or arms 60, one leg forward. Holes and collisions hide at rest.
- They need idle, walk, run, act, hurt. A model that glides is worse than no model.
- A crowd that only stands and cheers from afar needs no joints and no attachments. Taking them out cut our instances about in half.
- **A new model of a known kind:** measure it against the others of its kind in every place it is shown (world, hand, storage, picture), and compare its attributes with the last good one, before the first playtest. Ours looked right in the world and was half again as tall as the others in the hand, so its name left the screen.
- Try each model in every place where it will stand or move: ground, slope, water, a stand, a hand. One height doesn't fit all of them.
- Thick clothes swallow arms and wings. Move the limbs out by the thickness of the clothes, then look at the moved pose again.
- A see-through body (glass, slime, ghost) shows the neck of the head inside it. Cut the neck off at the body and hide the edge with a collar.
- Give weight: body drops on each step, head follows late, feet stay where they stand.
- Real animal references for how it walks. Bad animation looks worse on a good model. If it can't be made good, replace the creature.
- Scary: silhouette, stillness, eyes, wrong proportions. No blood and gore, and keep the age rating in mind.
- Always original designs. No characters from films, games or brands, not "inspired by" with the same outfit either.

## Buildings and places
- Outside: footprint that is not a rectangle, roof with overhang, foundation that meets the ground, one crooked thing.
- Openings bigger than you think. Light inside. A reason to enter visible from the door.
- Modular pieces on one grid (4 or 8 studs), then break the repetition with 3 variants and rotation.

## Pictures of models in menus
Run `Outline(model)` once so the picture is measured, then `Kit/Icon` centers and fills it. For long lists make finished
images: they show at once, live 3D views load late and cost phones a lot.

## Budgets (start values, then measure)
| Thing | Parts | Triangles |
|---|---|---|
| Held item | up to 40 | 3,000 |
| Prop | up to 60 | 1,500 |
| Pet or enemy | up to 80 | 5,000 |
| Hero building | up to 400 before joining | 20,000 |
| What the camera sees at once on a phone | - | about 300,000 to 500,000 |

**Agree on the budget for a full server before the first model.** Models a player owns x players x what is in view. Write triangles per rarity on the card. A set of characters came out at about twice the plan because nobody had divided it down.

Stud and voxel games use more parts and fewer triangles. Then stream, join by color and turn off shadows on small parts.

<!-- nekokit -->
```text
 /\_/\
( o.o )   NekoKit
 > ^ <    github.com/zielonyxiom/NekoKit
```
