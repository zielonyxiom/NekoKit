# 09 · World, performance and loading

**Example from our game** (the lobby from the spawn point, and light that leads to the houses):

[![Lobby](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/lobby.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/lobby.webp)
[![Camp at night](https://raw.githubusercontent.com/zielonyxiom/NekoKit/main/showcase/camp-night.webp)](https://github.com/zielonyxiom/NekoKit/blob/main/showcase/camp-night.webp)

## Layout
1. Draw it from above first: spawn, first action, goals, dangers, borders, distances in seconds of walking (16 studs per second).
2. First action in sight from spawn.
3. Landmarks: from every place one of them is visible.
4. Loops, not dead ends. Two ways to every important place.
5. Signs at forks, light at entrances, paths where people really walk.
6. Lobby: simple. Clear start, few stands, open space. The start pads or button always say what they do and how many players wait.
7. Small and dense beats big and empty. Measure trips in seconds with the slowest vehicle, and fill what you have before you add land.
8. Block out with grey boxes and walk it. Then art.

## Terrain and props
- After each terrain change: check trees, houses, paths, spawn points and enemies for floating or buried. `WorldCheck.report`, or the button in the NekoKit panel (`gamekit plugin`).
- Raycasts see a terrain change about a second later.
- No tree on a road, in a doorway, or between a vehicle camera and the vehicle.
- Waterfalls need a source above, rock behind them and foam below. A sheet of water that begins in the air looks broken.
- Walk around every piece once, also behind it. That finds what floats.
- Things that bob on water: the lowest point of the movement stays above the surface, or they flicker on and off.
- A long view over many areas looks like one crowd. Draw moving things only in the near areas, further ones when the player zooms in or walks there.
- A big creature enters: keep its lane free of small ones, or nobody sees it come.
- Match a reference picture by measuring: read the colors at the same spots in both pictures. Correct the light first, textures second.
- Scatter by script with rules (minimum distance, slope, not on paths) and a fixed seed, so it can be repeated.

## Performance
| Check | Goal |
|---|---|
| Frame time on the weakest phone you support | 30 fps in the worst place, not on average |
| Memory on a phone | under about 1.2 GB |
| Server heartbeat, full server | under 5 ms of script time |
| Network per player | under about 50 KB/s |
| Part and particle count after 10 minutes | the same as after 1 minute |

Most useful fixes, in order: fewer different meshes and materials, join by color, `CastShadow = false` on small things, collision
off on decoration, fewer transparent layers, fewer lights with shadows, streaming, fewer per-frame scripts.
Shadows draw everything a second time. In one game only parts of 4 studs and more near the player kept their shadow: shadow draws went from 968 to 522, and nobody saw a difference.
In a crowded scene, shadows only for what is near **and** in view brought 2.0 down to 1.2 million shadow triangles and 83 up to 103 frames a second.
Measure before and after with the MicroProfiler or `Stats`, otherwise you are guessing.

## Far away
- Haze covers **flat pictures** too (a cloud, a moon, a sign on the horizon). Put them closer than the place where the haze begins, and make them smaller. They look the same size and stay clear.
- Look at far things from the real distance, and through the strongest zoom of the game.

## Streaming
`StreamingEnabled` is on in most games. Then:
- On the client nothing far away exists. Use `WaitForChild` with a time limit, `ChildAdded`, or CollectionService tags. Never index once at start.
- Models that must arrive whole: `ModelStreamingMode = Atomic`. Always needed: `Persistent`, for few things.
- **Long maps:** the world arrives only up to `StreamingTargetRadius`, 1,024 studs if you never changed it. The far end is missing at the start, while things that your own client code draws there still show and seem to float. Check: stand at the spawn, count the parts of each area on the client, look at the far end. A small map (under about 2,000 parts) can switch streaming off.
- Teleports: call `RequestStreamAroundAsync` first.

## Loading order
This took one of our games from about 50 s to under 10 s for real players on phones and PCs. Before, Studio had shown us 8 to 11 s and we believed it.
**Studio has everything on the disk. Only times from the live game count.** Let each device report how many seconds passed until the screen was free:
```luau
-- client. The server checks that it is a number from 0 to 300 and takes it once per join
local began = os.clock()
-- ... the world is on screen and the player can move:
Remotes.Loaded:FireServer(os.clock() - began, UserInputService.TouchEnabled)
```

What costs the time is usually not the size but the **number of different shapes**: each cut shape (union) and mesh is fetched and prepared one by one, in the order it arrives.
We had needed thousands before the start and got down to a few hundred.

1. The engine prepares cut shapes in the order they arrive, `ReplicatedStorage` first. A big model library there blocks the world the player looks at.
2. So: world first. Keep the model library in `ServerStorage` and hand out copies after the start, or in sets per phase.
3. Show finished pictures in the first menus instead of live models.
4. Things that are needed later can leave an empty **stand-in** with the same name in `ReplicatedStorage`. One function hands out the real model: it asks the server for it, waits, and keeps it. No script clones from the library directly any more, so nobody gets an empty one by accident.
5. Join the still parts of a stand or house into few shapes (`Melt`). Keep the original outside the place first, Undo doesn't bring back parts that a script destroyed.
6. Copies of one shape are cheap, new shapes are expensive. Three tree shapes, turned and scaled, instead of thirty.
7. Far places stream in by distance: `Atomic` models, a streaming radius you have tested.
8. Preload only what the first minute needs, with `ContentProvider:PreloadAsync` in small groups.
9. "Loaded" is not "drawn". `Kit/Drawn` compares drawn triangles with what should be there.
10. Things that swap models (a whole tree to a cut tree) must have the second model drawn before the first hit, or it turns invisible for a moment.
11. Every wait has an end, for example 10 s for the map, 30 s for the first models, 4 s for drawing. After that the game starts anyway, and a skip button shows up as soon as playing is possible.
12. Measure in the live game, per device, and count who leaves while it loads.

## Several places
- Lobby and game as two places: teleport with `TeleportAsync` and options, handle `TeleportInitFailed`, retry with growing waits, tell the player, and have a way back.
- While the game is private, other accounts can be refused ("restricted place"). Test with a second account after going public.
- Send ids and choices through teleport data, but trust only what the server saved.
- Long rounds that survive a restart or a lost connection: `38-CONTINUE-A-RUN.md`.
- Publish **both** places after a change to shared code.

<!-- nekokit -->
```text
   /\_/\
 _( o.o )_    NekoKit
|__u___u__|   github.com/zielonyxiom/NekoKit
```
