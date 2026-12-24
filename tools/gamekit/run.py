# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""python tools/gamekit/run.py <command>   (works from any folder, nothing to install except Pillow and numpy)"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

try:
    import numpy  # noqa: F401
    import PIL  # noqa: F401
except ImportError:
    # new, add, lint and doctor work without them
    if len(sys.argv) > 1 and sys.argv[1] in ("icon", "thumb", "palette", "sheet", "pixel-fix", "frames", "board"):
        print("Missing Python packages. Run:  python -m pip install Pillow numpy")
        raise SystemExit(1)

from gamekit.cli import main  # noqa: E402

raise SystemExit(main())
