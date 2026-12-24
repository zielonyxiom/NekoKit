---
name: roblox-references
description: "Turn reference pictures, screenshots or gameplay videos into concrete rules for our own Roblox game. Use when the owner sends pictures, a video, or says make it like some game."
---
# From reference to our own version
1. Save originals under `docs/references/<topic>/`. Video: `python tools/gamekit/run.py frames clip.mp4 --count 16`, for a fast moment `--start 3 --end 5`. Many pictures: `run.py board folder`. Look at the result.
2. Per picture one line: source, **we take**, **we don't take**.
3. Measure instead of admiring: sizes against the player, number of elements, spacing as share of the screen, palette (`run.py palette folder`), light direction, edge width, timing in frames.
4. Write 5 to 10 rules into `docs/DESIGN.md` that somebody could follow without seeing the picture.
5. Build one small test. Put reference and own version side by side, same size. List five differences, fix those that matter, repeat at most three times.
6. Copy check: names, characters, icons, maps, texts are ours. A player must not call it a copy.

Can't open a link or video? Say so and ask for screenshots or a recording. Never pretend to have watched it.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
