---
type: script
status: works
date: 2026-12-24
---
# Smooth follow

Up: [[Lua Scripts]]

Same speed at 30 and at 144 frames per second. A plain `Lerp(goal, 0.1)` every frame isn't.

```lua
value += (goal - value) * (1 - math.exp(-speed * dt))
```

**Used in**: camera, health bars. **Careful**: `speed` 8 to 15 feels quick, 3 feels heavy.
