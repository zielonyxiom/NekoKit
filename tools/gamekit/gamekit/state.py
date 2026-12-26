# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""What NekoKit remembers: which kit files a game has (.nekokit/kit.json), the games on this PC, and safety copies."""
from __future__ import annotations

import hashlib
import json
import time
import zipfile
from pathlib import Path

KIT = Path(__file__).resolve().parents[3]
GAMES = KIT / "my-games.json"
KNOWN = Path(__file__).resolve().parents[1] / "known.txt"
CHECKS = ("full", "light", "off")
# never part of a safety copy: can be downloaded or made again
LEAVE = {"Packages", "ServerPackages", "node_modules", "__pycache__", ".git", "export"}


def is_kit(folder: Path) -> bool:
    return (folder / "agent/AGENTS.md").is_file() and (folder / "base").is_dir()


def digest(data: bytes) -> str:
    """The number git gives the same file, so old kit versions can be recognized. Windows line ends count as normal ones."""
    data = data.replace(b"\r\n", b"\n")
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()[:12]


def load(game: Path) -> dict:
    try:
        got = json.loads((game / ".nekokit/kit.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        got = {}
    return {"version": got.get("version", ""), "ai": got.get("ai", []), "checks": got.get("checks", "full"), "files": got.get("files", {})}


def save(game: Path, data: dict) -> None:
    home = game / ".nekokit"
    home.mkdir(exist_ok=True)
    (home / "kit.json").write_text(json.dumps(data, indent=1, sort_keys=True) + "\n", encoding="utf-8", newline="\n")
    ignore = home / ".gitignore"
    if not ignore.exists():
        ignore.write_text("# only for this PC\nsession.json\nhello\nnew/\nbefore/\n", encoding="utf-8", newline="\n")


def known() -> set[str]:
    """Every version of a kit file from before kits kept a list (1.x)"""
    return set(KNOWN.read_text(encoding="utf-8").split()) if KNOWN.is_file() else set()


def games() -> list[Path]:
    try:
        return [p for p in map(Path, json.loads(GAMES.read_text(encoding="utf-8"))) if p.is_dir()]
    except (OSError, ValueError):
        return []


def remember(game: Path) -> None:
    """The list stays on this PC, git ignores it."""
    here = game.resolve()
    if not is_kit(KIT) or here == KIT:
        return
    rest = [p for p in games() if p != here]
    GAMES.write_text(json.dumps([str(here), *map(str, rest)], indent=1) + "\n", encoding="utf-8")


def backup(game: Path, out: Path | None = None) -> tuple[Path, int]:
    """A zip of the whole folder next to it, in NekoKit-Backups. Place files are in it, packages are not."""
    game = game.resolve()
    if not game.is_dir():
        raise FileNotFoundError(f"{game} is not a folder")
    home = (out or game.parent / "NekoKit-Backups").resolve()
    if home == game or game in home.parents:
        raise ValueError("the safety copy must lie outside of the game's folder")
    home.mkdir(parents=True, exist_ok=True)
    base = f"{game.name}-{time.strftime('%Y-%m-%d-%H%M%S')}"
    path, n = home / f"{base}.zip", 1
    while path.exists():
        n += 1
        path = home / f"{base}-{n}.zip"
    count = 0
    half = path.with_suffix(".part")
    with zipfile.ZipFile(half, "w", zipfile.ZIP_DEFLATED, strict_timestamps=False) as z:
        for f in sorted(game.rglob("*")):
            rel = f.relative_to(game)
            if f.is_file() and not f.is_symlink() and not LEAVE & set(rel.parts):
                z.write(f, rel.as_posix())
                count += 1
    with zipfile.ZipFile(half) as z:
        bad = z.testzip()
    if bad:
        half.unlink()
        raise OSError(f"the safety copy is broken at {bad}")
    half.replace(path)
    return path, count
