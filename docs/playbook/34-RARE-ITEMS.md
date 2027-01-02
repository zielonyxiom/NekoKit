# 34 · Rare items: shapes, finishes and auras

**Example from our game** (swirl finish, then story and aura):

[![Axes with a swirl finish](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/aurora-axes.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/aurora-axes.webp)
[![Epic axes with auras](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/epic-axes.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/epic-axes.webp)

How to make an item that players notice across the map: a sword, axe, pet, car, hat or tool.

## The ladder
Every step up changes the **shape** first. A recolored common item with sparkles is still a common item.

| Step | Shape | Surface | Moves |
|---|---|---|---|
| Starter | simple, honest, a bit worn | 2 or 3 flat colors | nothing |
| Better | one bold idea (curved edge, two blades) | one better material | nothing |
| Rare | a silhouette nobody else has | one glowing detail | sparkles now and then |
| Epic | the item tells a story (honey, gears, tide) | story materials | the story circles around it |
| Top | breaks one rule of the others | a finish only this one has | aura, trail and its own hit |

Your game may have three steps or none. A realistic or scary game can show rarity by engraving, wear and sound instead of light.

## 1. Shape
1. Write one sentence: "a hammer that is a beehive". No sentence, no epic item.
2. Draw six black silhouettes. Shrink them to 64 pixels. Keep the one you recognize.
3. Big head, slim handle. The important part is 40 to 60% of the item. On screen it is small.
4. Quiet parts next to loud parts: a dark, plain handle makes the blade look expensive.
5. Put all items of one kind side by side. Two that look alike in black: change one.
6. Look from the front too. Many blades are a paper sheet from there. Three thicknesses (flat, bevel, edge) fix it.

## 2. A blade that looks sharp
Build it as strips between two lines, the **inner** line at the handle and the **outer** line at the edge:

| Strip | From to | Half thickness |
|---|---|---|
| Flat | 0 to 60% | 0.20 to 0.17 |
| Bevel | 60 to 94% | 0.17 to 0.05 |
| Bright edge | 94 to 100% | 0.05 to 0.01, lighter color |

The thin bright line does most of the work. Runs in `tools/blender/example_swirl_axe.py`, 692 triangles.

## 3. The swirl finish
```console
gamekit.cmd swirl "#07132E" "#0B4F8C" "#12A5C9" "#7CF5D8" --seed 7 --out assets\swirl.png
```
- 2 to 6 colors from dark to light. Stay in one family and let the last one be the surprise. At least a third should be dark, otherwise it looks like marble cake.
- `--seed` gives another pattern, `--fold` goes from clouds (0) to wild (2). Make nine, look at them on the model, take one.
- The picture has no seams, so it can repeat.
- **How it works:** smooth noise is pushed around by other smooth noise three times, finer each time. That folds it like smoke. Then the brightness picks a color, and thin light folds are added.

**Put it on the model**
- *Blender:* `c.picture("Swirl", "swirl.png", studs=4)` lays it on from the side. `deliver` bakes it into the one texture of the mesh.
- *Studio:* a picture laid on like this needs a **mesh** with a texture. Joined cut shapes (unions) can't carry it. Keep blade, body and glowing parts as separate meshes: the blade can shine, the glow can be Neon.
- The shine is not in the picture. In Studio give the blade a `SurfaceAppearance` with low roughness, or try the Metal material. Judge it in the game's own light.
- Uploading meshes and pictures needs the owner's yes.

Swirl patterns are known from other games' weapon skins. Making your own is fine. **Don't use their names, textures or exact designs.**

## 4. The aura
`tools/client/Aura.luau` lets small models circle around an item, with trails, sparkles and a light.
```lua
local stop = Aura.attach(axe, {
	Bits = { Assets.Bee }, Count = 5, Around = 2.9, High = 1.5,
	Color = Color3.fromHex("FFD95A"), Face = true, Pace = 0.32,
})
```
| What flies | Settings |
|---|---|
| Bees, birds, ghosts, fish | `Face = true`, few (4 or 5), a big `Wave` |
| Shards, gears, coins | `Spin` 0.4 to 0.6, small `Wave` |
| Leaves, snow | many (8 or 9), slow `Pace` 0.18 |

- What flies belongs to the story. Give each item its **own** thing, number, lean and pace. Only another color looks cheap.
- `Own = true` for the item in the player's hands in first person. Fewer, closer, never over the middle of the screen.
- A hit throws the same bits outward for half a second. That ties the look to the action.
- It must never tell the server anything. Damage and reach are decided there.
- Only while the item is held, eight at once at most, off when far away. The tool does the last two.

### Auras around characters and pets
- **Judge it in the fullest scene, not on one model alone.** An aura that looked right alone became a wall of light with many side by side. One number for the size and one for the strength of **all** effects (`Aura.Size`, `Aura.Strong`), then a correction takes a minute.
- **Strong and cheap:** one big flipbook picture behind the character (4 x 4 pictures, 12 a second), a turning ring as a decal on the ground, two or three small emitters. Six full areas of these cost us 2 frames a second on one PC (101 without, 99 with). Weak devices show only ring and picture.
- A standing picture that starts at the ground is cut off by ground or water in a straight line. Leave its lowest sixth empty, fade it in slowly, and test it in water.
- No strong `Highlight` fill: details vanish and it looks cheap. Thin outline, light tint, even less on the face.
- Big versions: let the effect grow less than the model. Size to the power of 0.6 worked, but never under 80% of the full growth.
- Emitters run only while they are on the screen. For a picture in the editor aim the camera first, then wait about 8 seconds. Fresh uploads can fail to load for a minute, even when they are approved.

### Flames and light on a held weapon
- One big faint picture is nearly invisible. **One big flame behind the player plus many small ones along the barrel or blade** reads from the front and from behind.
- Effects off in three cases: a low graphics setting (`UserSettings():GetService("UserGameSettings").SavedQualityLevel`), far away, and while the own weapon is hidden in first person.
- An effect is gone in a playtest? Put a plain block with the same effect beside it first. In one test nothing showed any particles after switching the simulated device, and a fresh start was fine.

## 5. Skins: new looks for items people have
What made them look worth buying in one shooting game:
- The pattern covers the **whole** item, not one stripe.
- An own small 3D figure on it.
- A ladder where each rarity adds **one thing you can see**: shining lamps, then particles, then light and an own shot color, then flames and lamps that change.

**The preview shows the skin on the item the player has equipped**, not on a sample. One function decides the picture, every open picture registers, one watcher refreshes them. Shop, offers and bag then need no code of their own:
```luau
local open: { [ImageLabel]: string } = {} -- a normal table, never weak keys: those lost labels that were still on the screen
local function follow(label: ImageLabel, skin: string)
	open[label] = skin
	label.Image = pictureOf(skin, equipped())
	label.Destroying:Once(function()
		open[label] = nil
	end)
end
equippedChanged:Connect(function()
	for label, skin in open do
		label.Image = pictureOf(skin, equipped())
	end
end)
```
Test: change the equipped item **while** the window is open.

## 6. Selling them
Show the exact item, from every side, with its aura. Say what it does. Nothing random, unless you follow Roblox's rules for random items and show the odds. A strong paid item in a competitive game makes everybody else leave: sell looks there. More: `14-MONETIZATION.md`.

## Check
- [ ] Known from its shadow at 64 pixels
- [ ] Different from its neighbors without color
- [ ] Six sides looked at, the front is not paper
- [ ] In the hand it hides neither the aim nor the enemy
- [ ] The fullest scene of the game: still a picture, not a wall of light
- [ ] Phone with eight players and eight auras still runs well
- [ ] Aura gone after putting it away, dying and leaving, in a low graphics setting and with a hidden own weapon
- [ ] Icon made from the real model

Tested by us: the swirl tool, the example axe with its baked export, and the pictures. `Aura.luau` passed the type check, and was not played in Studio yet.

<!-- nekokit -->
```text
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )   NekoKit
 > ^ < > ^ < > ^ <    github.com/zielonyxiom/NekoKit
```
