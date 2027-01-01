---
name: roblox-video
description: "Plan, film, cut and check a Roblox page video, YouTube Short, TikTok or clip from real gameplay: story, shot list, Film camera, cut list, captions, voice, sound, upload rules. Use for trailers, Shorts and clips."
---
# Video
Page: `docs/playbook/32-TRAILERS-SHORTS-CLIPS.md`. Limits change: read Roblox's current thumbnail and video rules before a page video.

1. Which of the three: page video (true game, up to 30 s, 16:9, no voice), Short (one story, 9:16), clip (one moment)?
2. One sentence story, three first lines. The owner picks.
3. Shot list with length, picture, camera, sound and **why**. For each shot check that it exists in the game.
4. Film: `tools/client/Film.luau`, the free camera, or the owner records. One still per shot first. Nobody else is playing, light is put back afterwards. `gamekit clip <files>` finds stutter, standing and black parts.
5. Cut list as json. `python tools/gamekit/run.py video cut.json --out export/x.mp4 --stills`, look at the board, fix, then render without `--stills`.
6. Look at the finished video through `gamekit frames`: first frame, captions, names, chat, black pictures.
7. Say plainly: you can't hear. You measured loudness, a person has to listen.
8. Hand over: file, title, first comment, and what to look at after 48 hours. The owner uploads.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
