---
name: roblox-thumbnail-pack
description: "Make an art pack zip of the game's real models with rules and prompts for ChatGPT, Gemini or another picture model, then check the thumbnails, icons and logos it returns. Use for thumbnail, icon, logo or key art work."
---
# Thumbnails with another model
Page with compositions, prompts and Roblox rules: `docs/playbook/31-THUMBNAILS-AND-ART-PACKS.md`.

1. Three sentences, three different compositions from the list. The owner picks one or two.
2. Collect pictures of the real things: characters from front, side, back and face, places, items, untouched gameplay. Plain background, 1024 pixels or more, no names, no UI. `RayCam` or Blender for turnarounds.
3. `python tools/gamekit/run.py pack <folder> --name "<Game>" --out export/<game>-art-pack`. Fix what it warns about.
4. Fill in **every** field of `READ-ME-FIRST.md` by looking at the pictures: count eyes, arms, legs, name colors as hex, size next to a player. List what isn't in the game yet. Run `pack` again for the final zip.
5. Give the owner the zip and three prompts to paste: first message, scene, one correction. The owner uploads it.
6. Results come back: picture next to model on one board. Count again. Wrong number of anything = one correction prompt, one change per message.
7. `gamekit thumb` and `gamekit icon`. Look at 300 and at 100 pixels, and in grey.

Never show what the game doesn't have. You upload nothing.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
