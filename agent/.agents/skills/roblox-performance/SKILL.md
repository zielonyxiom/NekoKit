---
name: roblox-performance
description: "Make a Roblox game faster and load quicker: frame rate on phones, memory, server load, network, streaming, loading order, missing or late models and UI. Use for lag, long loading or things that appear late."
---
# Performance and loading
Page: `docs/playbook/09-WORLD-AND-LOADING.md`.

1. **Measure first**: worst place, weakest device, numbers for frame time, memory, parts, triangles, network, heartbeat, seconds until the world is drawn. Write them down.
2. Client or server? Drawing or scripts? MicroProfiler, `Stats`, developer console. No guess fixes.
3. **Loading**: what arrives first? The world before the model library, pictures instead of live models in the first menu, library in `ServerStorage`, few different shapes, times from real devices in the live game, `Kit/Drawn` for the end of the loading screen.
4. **Drawing**: fewer different meshes, join by color (`tools/studio/Melt`), no shadows on small things, fewer transparent layers, fewer ViewportFrames.
5. **Scripts**: signals instead of loops, one Heartbeat per system, no new tables per frame, far things update rarely.
6. **Leaks**: same numbers after ten minutes? Connections, particles, clones.
7. **Late objects**: `ChildAdded`, tags or `WaitForChild` with a limit. One missing thing never stops the rest.
8. One change, measure again, same place. Keep what helps, take back what doesn't.

Report before and after numbers and on which device. Studio on a PC is not a phone, say so.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
