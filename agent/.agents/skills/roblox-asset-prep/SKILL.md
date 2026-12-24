---
name: roblox-asset-prep
description: "Prepare pictures and sounds for Roblox before upload - fix dark fringes on icons, check sizes, make sounds equally loud, convert to ogg."
---
# Pictures and sounds before upload
Originals stay untouched. Work on copies.

**Pictures**
- `python tools/gamekit/run.py pixel-fix <file or folder>` removes dark or light fringes around transparent edges. Look at the result on a black **and** a white background.
- Or PrepKit by nyaridev: `prepkit.cmd pixel-fix <path> --recursive --output folder --json`. Without `--output` it **overwrites**.
- Square icons, only as large as they are shown, times two. Look at them at real size.

**Sounds**
- `python tools/gamekit/run.py audio <folder> --convert ogg`, or `prepkit.cmd audio-convert <path> --convert ogg --json` (results in `normalized/`). Both need FFmpeg. Ask before installing it.
- Same loudness is only the start. Final volume per sound is set in the game, by ear. Agents can't hear: ask the owner to listen.
- Cut silence at the start, or the hit feels late.

**Rights**: write source and license of every file into `assets/<kind>/README.md`. Unknown source means it isn't used.
**Upload** needs the owner's yes. Uploads are checked by Roblox and can't be fully taken back. Write the new id into Config and `docs/PRODUCTS.md` or `docs/STATE.md`.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
