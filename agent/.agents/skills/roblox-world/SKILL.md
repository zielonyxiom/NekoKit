---
name: roblox-world
description: "Build or fix a Roblox map, lobby, terrain, place, path, sign or lighting. Layout first, then art, then checks for floating props, invisible walls and streaming. Use for anything the player walks through."
---
# Build the world
Pages: `docs/playbook/05-ART-DIRECTION.md`, `09-WORLD-AND-LOADING.md`.

1. **Plan from above** as a small sketch or table: spawn, first action, goals, dangers, borders, walking seconds between them.
2. **Grey blocks.** Walk it with a real avatar. Is the next goal visible? Room for the camera? Two ways to important places?
3. **Owner looks** at the walk or the pictures.
4. **Art**, area by area: ground, big shapes, focal point, light, medium things, few small ones. One area finished before the next.
5. Every place has its own silhouette from afar, a reason to go in, and something to do.
6. Scatter by script with a fixed seed: distance, slope, not on paths, not in doorways.
7. **Checks**: `WorldCheck.report(folder)`, `Audit` on new models, walk in from outside, jump on edges, try to fall out, look at day and night. The owner likes to click? `gamekit plugin` puts the same checks, light and colors as buttons into Studio.
8. Streaming: what must arrive whole is Atomic. Client code waits for objects.
9. Pictures from spawn, from the path, from above.

Work in your own folder. Take a copy or save before changing terrain. Then check everything that stands on it.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
