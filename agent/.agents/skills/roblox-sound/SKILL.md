---
name: roblox-sound
description: "Plan and build the sound of a Roblox game: effects, music, ambience, loudness, which sounds may be used. Use when the game is silent, too loud, repetitive or sounds cheap."
---
# Sound
Page: `docs/playbook/43-SOUND-AND-MUSIC.md`.

1. List the events of the first five minutes: what the player does, what answers, what warns. Mark the silent ones.
2. Table in `docs/systems/Sound.md`: event, feeling, layers, variants, loudness group, near or far, source and license.
3. Look how the game plays sound now (`Sound` or `AudioPlayer`). Stay with it. New game: look up the current audio objects first.
4. Files: short, no silence in front, `gamekit audio` for equal loudness. Search the Creator Store by the **action** (thud, whoosh, coin), not by the object. The owner uploads or approves.
5. One module that plays everything by name. Groups for master, music, effects, voice. Limit per kind. Settings in the menu, saved.
6. Order: actions, warnings, rewards, menu, ambience, music last.
7. Prove what you can: each event plays, nothing plays twice, loudness by numbers, nothing goes on after leaving.
8. **You can't hear.** Give the owner a list of ten moments to listen to with headphones and on a phone speaker.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
