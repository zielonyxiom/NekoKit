# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Shared helpers: file discovery, output paths, result reporting."""
from __future__ import annotations

import json
import sys
from dataclasses import dataclass, field, asdict
from pathlib import Path
from typing import Iterable

IMAGE_EXT = {".png", ".tga", ".webp", ".bmp", ".gif"}
AUDIO_EXT = {".wav", ".mp3", ".ogg", ".flac", ".m4a", ".aac", ".aiff", ".aif"}


@dataclass
class Report:
    tool: str
    ok: list[str] = field(default_factory=list)
    skipped: list[str] = field(default_factory=list)
    failed: list[dict] = field(default_factory=list)
    notes: list[str] = field(default_factory=list)
    data: dict = field(default_factory=dict)

    def fail(self, path: Path | str, why: str) -> None:
        self.failed.append({"path": str(path), "error": why})

    def emit(self, as_json: bool) -> int:
        if as_json:
            print(json.dumps(asdict(self), indent=2))
        else:
            for p in self.ok:
                print(f"  ✓ {p}")
            for p in self.skipped:
                print(f"  · {p} (skipped)")
            for f in self.failed:
                print(f"  ✗ {f['path']}: {f['error']}", file=sys.stderr)
            for n in self.notes:
                print(f"  ! {n}")
            face = "(=x.x=)" if self.failed else "(=^.^=)"
            print(f"{face} {self.tool}: {len(self.ok)} ok, {len(self.skipped)} skipped, {len(self.failed)} failed")
        return 1 if self.failed else 0


def collect(paths: Iterable[str], exts: set[str], recursive: bool) -> list[Path]:
    found: list[Path] = []
    for raw in paths:
        p = Path(raw)
        if p.is_dir():
            it = p.rglob("*") if recursive else p.iterdir()
            found += sorted(x for x in it if x.is_file() and x.suffix.lower() in exts)
        elif p.is_file() and p.suffix.lower() in exts:
            found.append(p)
    # stable, de-duplicated
    seen: set[Path] = set()
    out = []
    for f in found:
        r = f.resolve()
        if r not in seen:
            seen.add(r)
            out.append(f)
    return out


def out_path(src: Path, mode: str, suffix: str | None = None, folder: str = "fixed") -> Path:
    """mode: 'overwrite' | 'folder' (sibling folder) | 'prefix' (fixed_ name)."""
    name = src.stem + (suffix or src.suffix)
    if mode == "overwrite":
        return src.with_name(name)
    if mode == "prefix":
        return src.with_name(f"{folder}_{name}")
    d = src.parent / folder
    d.mkdir(exist_ok=True)
    return d / name
