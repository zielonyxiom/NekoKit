# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit plugin: the NekoKit panel for Roblox Studio, put together from the kit's own scripts and laid into Studio's plugin folder."""
from __future__ import annotations

import os
import sys
from pathlib import Path

NAME = "NekoKit.rbxmx"
PARTS = {"WorldCheck": "tools/studio/WorldCheck.luau", "Audit": "tools/studio/Audit.luau", "UiCheck": "tools/studio/UiCheck.luau"}


def folder() -> Path | None:
    """Where Studio looks for plugins of this PC. None: no Studio here"""
    if sys.platform == "win32":
        home = Path(os.environ.get("LOCALAPPDATA", "")) / "Roblox"
    elif sys.platform == "darwin":
        home = Path.home() / "Documents/Roblox"
    else:
        return None
    return home / "Plugins" if home.is_dir() else None


def _item(kind: str, name: str, source: str, inside: str = "") -> str:
    if "]]>" in source:
        raise ValueError(f"{name}: the text ]]> can't stand in a plugin")
    return (f'<Item class="{kind}"><Properties><string name="Name">{name}</string>'
            f'<ProtectedString name="Source"><![CDATA[{source}]]></ProtectedString></Properties>{inside}</Item>')


def build(kit: Path) -> str:
    def text(path: Path) -> str:
        return path.read_text(encoding="utf-8")

    presets = next((p for p in (kit / "base/src/shared/Presets", kit / "src/shared/Presets") if p.is_dir()), None)
    if not presets:
        raise ValueError("src/shared/Presets is missing here, the panel needs its light and colors. Run this in the NekoKit folder instead")
    looks = "".join(_item("ModuleScript", f.stem, text(f)) for f in sorted(presets.glob("*.luau")) if f.stem != "init")
    inside = "".join(_item("ModuleScript", name, text(kit / path)) for name, path in PARTS.items())
    inside += _item("ModuleScript", "Presets", text(presets / "init.luau"), looks)
    return '<roblox version="4">' + _item("Script", "NekoKit", text(kit / "tools/plugin/Panel.server.luau"), inside) + "</roblox>\n"


def put(kit: Path, out: Path | None = None) -> Path:
    where = out or folder()
    if where is None:
        raise ValueError("no Roblox Studio found on this PC. Name a folder: gamekit plugin --out FOLDER")
    where.mkdir(parents=True, exist_ok=True)
    (where / NAME).write_text(build(kit), encoding="utf-8")
    return where / NAME


def remove(out: Path | None = None) -> bool:
    file = (out or folder() or Path(".")) / NAME
    there = file.is_file()
    file.unlink(missing_ok=True)
    return there
