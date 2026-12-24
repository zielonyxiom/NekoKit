---
name: roblox-game-feel
description: "Improve how actions feel in Roblox: hits, swings, animation, sound, particles, camera, vehicles, enemy behavior, scares, rewards. Use when something feels weak, stiff, silent, unfair or boring."
---
# Make it feel good
Page: `docs/playbook/10-GAME-FEEL.md`.

1. Record or step through the action now. Write the timeline: input, wind-up, contact, reaction, end, in milliseconds.
2. Compare with a reference, frame by frame. Name the weakest link. It is often the **target's reaction** or the missing sound, not the particles.
3. Change one thing at a time: contact at the right frame, short stop, reaction, sound layer, chips away from the hit, recovery.
4. Three variants, shuffled, pitch varied.
5. The aim must not move. Test: aim at a point, act 20 times, the camera direction is the same number as before.
6. Creatures: states, a visible tell, real paths, feet that match the speed, a reaction when hit. Watch one for two minutes in the real map.
7. Reduced motion respected, everything cleaned up, numbers in Config.
8. Show before and after. Ask the owner to **listen**, you can't.

More effect is not more feel. If the owner says "too much", take away the last two things.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
