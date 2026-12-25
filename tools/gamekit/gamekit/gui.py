# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit gui: the ready GUI presets of the kit. Lists them, or puts one into a game."""
from __future__ import annotations

import json
from pathlib import Path

from .scaffold import KIT, _copy


def presets() -> dict[str, dict]:
    """Every folder in gui-styles/ with a preset.json is a preset."""
    home = KIT / "gui-styles"
    if not home.is_dir():
        raise FileNotFoundError(f"{home} is missing. Run this from the full NekoKit folder, not from inside a game.")
    return {f.parent.name: json.loads(f.read_text(encoding="utf-8")) for f in sorted(home.glob("*/preset.json"))}


def put(preset: str, dest: Path) -> tuple[list[str], list[str], list[str]]:
    """Code to src/client/<folder>, pictures to assets/gui/<preset>. Files that are there already stay."""
    have = presets()
    if preset not in have:
        raise ValueError(f"no preset {preset}. There is: {', '.join(have)}")
    if not dest.is_dir():
        raise FileNotFoundError(f"{dest} is not a folder")
    if dest.resolve() == KIT or KIT in dest.resolve().parents:
        raise ValueError("that is the kit itself; give the folder of your game")
    folder = have[preset]["folder"]
    made: list[str] = []
    kept: list[str] = []
    _copy(KIT / "gui-styles" / preset / "src", dest / "src/client" / folder, made, kept, dest)
    _copy(KIT / "gui-styles" / preset / "images", dest / "assets/gui" / preset, made, kept, dest)
    steps = [
        f"upload the pictures of assets/gui/{preset} to Roblox once, write their ids into src/client/{folder}/Images.luau",
        f"put your own things into src/client/{folder}/Demo.luau, and connect Live.on to your server",
        "turn off the old HUD and menus of the game, or both show",
    ]
    return made, kept, steps
