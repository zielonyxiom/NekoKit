---
name: roblox-playtest
description: "Test a Roblox game in Studio and report with proof: short check after a change or full test before release, new player view, devices, cheats, saving, multiplayer. Use before calling anything done."
---
# Playtest
Page: `docs/playbook/13-TESTING.md`.

**Before**: right place, Edit mode, nobody playing, place saved, mock store or a copy of the save.
**Short** (after each change): start, console, do it as a player with real input, picture from the player's eyes, do it wrong, stop.
**Full** (before a release): new player without help, death and rejoin, two players, all screen sizes, each product, cheats, each place on foot, ten minutes in one server, each claim on the page.

Tools: `start_stop_play`, `character_navigation`, `user_keyboard_input`, `user_mouse_input`, `execute_luau` to read values, `get_console_output`, `screen_capture` one at a time.

- Teleporting to a place doesn't prove that a player can walk in.
- Calling a function doesn't prove that the button works.
- No red lines doesn't prove that it looks right. Look at the picture.
- Stop your test when finished. Put save, camera and light back.

Report: tested (list) / broken / confusing / ugly / **not tested** (sound, real phones, real friends, real purchases, teleports). Bugs go into `docs/QA.md`, worst first.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
