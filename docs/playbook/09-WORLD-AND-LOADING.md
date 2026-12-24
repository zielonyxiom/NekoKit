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
7. Block out with grey boxes and walk it. Then art.

## Terrain and props
- After each terrain change: check trees, houses, paths, spawn points and enemies for floating or buried. `WorldCheck.report`.
- Raycasts see a terrain change about a second later.
- No tree on a road, in a doorway, or between a vehicle camera and the vehicle.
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
Measure before and after with the MicroProfiler or `Stats`, otherwise you are guessing.

## Streaming
`StreamingEnabled` is on in most games. Then:
- On the client nothing far away exists. Use `WaitForChild` with a time limit, `ChildAdded`, or CollectionService tags. Never index once at start.
- Models that must arrive whole: `ModelStreamingMode = Atomic`. Always needed: `Persistent`, for few things.
- Teleports: call `RequestStreamAroundAsync` first.

## Loading order (this took one of our games from 36 s to 8 s in Studio)
1. The engine prepares cut shapes in the order they arrive, `ReplicatedStorage` first. A big model library there blocks the world the player looks at.
2. So: world first. Keep the model library in `ServerStorage` and hand out copies after the start, or in sets per phase.
3. Show finished pictures in the first menus instead of live models.
4. Preload only what the first minute needs, with `ContentProvider:PreloadAsync` in small groups.
5. "Loaded" is not "drawn". `Kit/Drawn` compares drawn triangles with what should be there.
6. Things that swap models (a whole tree to a cut tree) must have the second model drawn before the first hit, or it turns invisible for a moment.
7. Measure in the real app on a phone, not only in Studio.

## Several places
- Lobby and game as two places: teleport with `TeleportAsync` and options, handle `TeleportInitFailed`, retry with growing waits, tell the player, and have a way back.
- While the game is private, other accounts can be refused ("restricted place"). Test with a second account after going public.
- Send ids and choices through teleport data, but trust only what the server saved.
- Publish **both** places after a change to shared code.

<!-- nekokit -->
```text
   /\_/\
 _( o.o )_    NekoKit
|__u___u__|   github.com/zielonyxiom/NekoKit
```
