# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""gamekit brain: a second brain for Obsidian. Copies the empty vault, or checks the links of yours."""
from __future__ import annotations

import re
from pathlib import Path

from .scaffold import KIT, _copy

LINK = re.compile(r"!?\[\[([^\]|#^]*)[^\]]*\]\]")


def make(dest: Path) -> tuple[list[str], list[str]]:
    src = KIT / "brain"
    if not src.is_dir():
        raise FileNotFoundError(f"{src} is missing. Run this from the full Roblox Prepkit folder, not from inside a game.")
    if dest.resolve() == KIT or KIT in dest.resolve().parents:
        raise ValueError("choose a folder outside the kit, your notes are private")
    dest.mkdir(parents=True, exist_ok=True)
    made: list[str] = []
    kept: list[str] = []
    _copy(src, dest, made, kept, dest)
    return made, kept


def check(vault: Path) -> list[str]:
    """Links that lead nowhere, notes nobody links to, and names that exist twice."""
    if not vault.is_dir():
        raise FileNotFoundError(f"{vault} is not a folder")
    files = [f for f in vault.rglob("*") if f.is_file() and not any(p.startswith(".") for p in f.relative_to(vault).parts)]
    notes = [f for f in files if f.suffix == ".md"]
    names: dict[str, list[Path]] = {}
    for f in files:
        names.setdefault((f.stem if f.suffix == ".md" else f.name).lower(), []).append(f)
    said, linked = [], set()
    for f in notes:
        if f.relative_to(vault).parts[0] == "Templates":
            continue
        text = re.sub(r"```.*?```|`[^`\n]*`", "", f.read_text(encoding="utf-8", errors="replace"), flags=re.S)
        for target in LINK.findall(text):
            name = target.replace("\\", "").strip().split("/")[-1].removesuffix(".md").lower()
            if not name:
                continue  # a link to a heading in the same note
            if name in names:
                linked.update(p for p in names[name] if p != f)
            else:
                said.append(f"{f.relative_to(vault).as_posix()}: [[{target.strip()}]] leads nowhere")
    free = {"home", "agents", "readme"}
    for f in notes:
        rel = f.relative_to(vault)
        if f not in linked and f.stem.lower() not in free and rel.parts[0] not in ("Templates", "Inbox"):
            said.append(f"{rel.as_posix()}: no note links to it")
    said += [f"'{ps[0].stem}' exists {len(ps)} times, links can't tell them apart" for n, ps in names.items()
             if n not in free and sum(p.suffix == ".md" for p in ps) > 1]
    return sorted(said)
