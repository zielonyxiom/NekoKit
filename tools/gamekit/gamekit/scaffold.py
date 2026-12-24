# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit new / gamekit add: start a game from this kit, or give an existing game its rules, skills and tools."""
from __future__ import annotations

import json
import re
import shutil
from pathlib import Path

from . import ai

IGNORE = shutil.ignore_patterns("Packages", "ServerPackages", "sourcemap.json", "*.rbxl*", ".git", "__pycache__", "*.pyc")
KIT = Path(__file__).resolve().parents[3]


def need_kit() -> None:
    for part in ("base", "agent", "docs/playbook", "docs/genre-sheets", "tools"):
        if not (KIT / part).exists():
            raise FileNotFoundError(f"{KIT / part} is missing. Run this from the full NekoKit folder, not from inside a game.")


def _copy(src: Path, dst: Path, made: list[str], kept: list[str], root: Path) -> None:
    """Copy a tree and never overwrite a file that is already there."""
    for f in sorted(src.rglob("*")):
        if f.is_dir() or "__pycache__" in f.parts:
            continue
        out = dst / f.relative_to(src)
        rel = out.relative_to(root).as_posix()
        if out.exists():
            kept.append(rel)
            continue
        out.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(f, out)
        made.append(rel)


def _agent_files(dest: Path) -> tuple[list[str], list[str]]:
    made: list[str] = []
    kept: list[str] = []
    _copy(KIT / "agent", dest, made, kept, dest)
    _copy(KIT / "docs/playbook", dest / "docs/playbook", made, kept, dest)
    _copy(KIT / "docs/genre-sheets", dest / "docs/genre-sheets", made, kept, dest)
    _copy(KIT / "licenses", dest / "docs/playbook/licenses", made, kept, dest)
    for part in ("gamekit", "studio", "blender"):
        _copy(KIT / "tools" / part, dest / "tools" / part, made, kept, dest)
    return made, kept


def new_game(dest: Path, name: str, port: int, tools: str = "all") -> list[str]:
    need_kit()
    chosen = ai.pick(tools)
    if dest.exists() and any(dest.iterdir()):
        raise FileExistsError(f"{dest} exists and is not empty. For a game that already exists use: gamekit add \"{dest}\"")
    if not re.fullmatch(r"[A-Za-z][A-Za-z0-9 _-]{1,40}", name):
        raise ValueError("name: letters, digits, space, _ or -, 2-41 chars, starting with a letter")
    shutil.copytree(KIT / "base", dest, ignore=IGNORE, dirs_exist_ok=True)
    _agent_files(dest)
    ai.sync(dest, chosen)
    shutil.copytree(KIT / "tools/client", dest / "src/client/Kit", ignore=IGNORE, dirs_exist_ok=True)
    proj = dest / "default.project.json"
    data = json.loads(proj.read_text(encoding="utf-8"))
    safe = re.sub(r"[^A-Za-z0-9]", "", name)
    data["name"] = safe
    data["servePort"] = port
    proj.write_text(json.dumps(data, indent="\t") + "\n", encoding="utf-8")
    for doc in dest.glob("docs/*.md"):
        text = doc.read_text(encoding="utf-8")
        if "<Game>" in text:
            doc.write_text(text.replace("<Game>", name), encoding="utf-8")
    store = dest / "src/shared/Config/Game.luau"
    store.write_text(store.read_text(encoding="utf-8").replace('"PlayerData_v1"', f'"{safe}_PlayerData_v1"'), encoding="utf-8")
    return [f'cd "{dest}"', "git init", "rokit install", "wally install", "rojo serve   (then press Connect in Studio's Rojo plugin)",
            ai.first_words(chosen, "roblox-start-game")]


def add_to_game(dest: Path, tools: str = "all") -> tuple[list[str], list[str], list[str]]:
    """Rules, skills, agents, playbook, project docs and tools for a game that already exists. Its code is not touched."""
    need_kit()
    chosen = ai.pick(tools)
    if not dest.is_dir():
        raise FileNotFoundError(f"{dest} is not a folder")
    if dest.resolve() == KIT:
        raise ValueError("that is the kit itself; give the folder of your game")
    own_rules = (dest / "AGENTS.md").exists()
    made, kept = _agent_files(dest)
    written, _, notes = ai.sync(dest, chosen)
    made += written
    _copy(KIT / "tools/client", dest / "tools/client", made, kept, dest)
    for f in sorted((KIT / "base/docs").rglob("*.md")):
        out = dest / "docs" / f.relative_to(KIT / "base/docs")
        rel = out.relative_to(dest).as_posix()
        if out.exists():
            kept.append(rel)
        else:
            out.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, out)
            made.append(rel)
    steps = [f'cd "{dest}"', ai.first_words(chosen, "roblox-adopt-game")] + notes
    if own_rules:
        extra = dest / "docs/playbook/AGENTS-TO-MERGE.md"
        shutil.copy2(KIT / "agent/AGENTS.md", extra)
        made.append(extra.relative_to(dest).as_posix())
        steps.insert(1, "your AGENTS.md was kept; ask your AI to merge docs/playbook/AGENTS-TO-MERGE.md into it")
    return made, kept, steps
