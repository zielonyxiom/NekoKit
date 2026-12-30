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
import unicodedata
from pathlib import Path

from . import __version__, ai, check, state

IGNORE = shutil.ignore_patterns("Packages", "ServerPackages", "sourcemap.json", "*.rbxl*", ".git", "__pycache__", "*.pyc")
KIT = state.KIT


def need_kit() -> None:
    for part in ("base", "agent", "docs/playbook", "docs/genre-sheets", "systems", "tools"):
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


def kit_files(dest: Path) -> list[tuple[Path, str]]:
    """Every file the kit owns in a game: (where it is in the kit, where it goes). The game's own code and docs are not in here."""
    client = "src/client/Kit" if (dest / "src/client/Kit").is_dir() else "tools/client"
    parts = [("agent", ""), ("docs/playbook", "docs/playbook"), ("docs/genre-sheets", "docs/genre-sheets"), ("licenses", "docs/playbook/licenses"),
             ("tools/gamekit", "tools/gamekit"), ("tools/studio", "tools/studio"), ("tools/plugin", "tools/plugin"), ("tools/blender", "tools/blender"), ("systems", "tools/systems"), ("tools/client", client)]
    out = []
    for src, where in parts:
        home = KIT / src
        for f in sorted(home.rglob("*")):
            if f.is_file() and not {"__pycache__", "tests"} & set(f.relative_to(home).parts):
                out.append((f, "/".join(x for x in (where, f.relative_to(home).as_posix()) if x)))
    return out


def _put(dest: Path, tools: list[str]) -> tuple[list[str], list[str], list[str], list[str]]:
    """Give a game the kit's files, or renew them. (new, renewed, kept because somebody changed them, notes)

    .nekokit/kit.json knows how each file looked when we wrote it. Still the same: it may be renewed. Different: it is yours now, it stays, and
    the new version lies in .nekokit/new. Deleted by you: it stays deleted.
    """
    know = state.load(dest)
    first = not know["files"]
    before = state.known() if first else set()
    new: list[str] = []
    renewed: list[str] = []
    kept: list[str] = []
    files = dict(know["files"])
    for src, rel in kit_files(dest):
        data = src.read_bytes()
        want = state.digest(data)
        out = dest / rel
        if out.is_file():
            now = state.digest(out.read_bytes())
            if now != want:
                if now != files.get(rel) and now not in before:
                    kept.append(rel)
                    side = dest / ".nekokit/new" / rel
                    side.parent.mkdir(parents=True, exist_ok=True)
                    side.write_bytes(data)
                    continue
                out.write_bytes(data)
                renewed.append(rel)
        elif rel in files:
            continue
        else:
            out.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, out)
            new.append(rel)
        files[rel] = want
    chosen = tools or know["ai"]
    state.save(dest, {"version": __version__, "ai": chosen, "checks": know["checks"], "files": files})
    written, _, notes = ai.sync(dest, chosen)
    extra = check.install_git(dest)
    if extra and "no git" not in extra:
        notes.append(extra)
    state.remember(dest)
    return new + [w for w in written if w not in renewed], renewed, kept, notes


def new_game(dest: Path, name: str, port: int, tools: str = "all") -> list[str]:
    need_kit()
    chosen = ai.pick(tools)
    if dest.exists() and any(dest.iterdir()):
        raise FileExistsError(f"{dest} exists and is not empty. For a game that already exists use: gamekit add \"{dest}\"")
    name = " ".join(name.split())
    # for the project and the save data: plain letters and digits. "Żółty Kot!" becomes ZoltyKot
    plain = unicodedata.normalize("NFKD", name.translate(str.maketrans("łŁøØßđĐ", "lLoOsdD")))
    safe = re.sub(r"[^A-Za-z0-9]", "", plain)[:30] or "Game"
    if not 2 <= len(name) <= 50 or re.search(r'[<>"\\|`]', name) or not any(c.isalnum() for c in name):
        raise ValueError('the name needs 2 to 50 characters, without < > " \\ | `')
    shutil.copytree(KIT / "base", dest, ignore=IGNORE, dirs_exist_ok=True)
    (dest / "src/client/Kit").mkdir(parents=True)
    git = check._git(dest, "rev-parse", "--git-dir") is not None or check._git(dest, "init", "-q") is not None
    _put(dest, chosen)
    proj = dest / "default.project.json"
    data = json.loads(proj.read_text(encoding="utf-8"))
    data["name"] = safe
    data["servePort"] = port
    proj.write_text(json.dumps(data, indent="\t") + "\n", encoding="utf-8")
    for doc in [dest / "README.md", *dest.glob("docs/*.md")]:
        text = doc.read_text(encoding="utf-8")
        if "<Game>" in text:
            doc.write_text(text.replace("<Game>", name), encoding="utf-8")
    store = dest / "src/shared/Config/Game.luau"
    store.write_text(store.read_text(encoding="utf-8").replace('"PlayerData_v1"', f'"{safe}_PlayerData_v1"'), encoding="utf-8")
    return [f'cd "{dest}"', *([] if git else ["git init", "python tools/gamekit/run.py ai   (adds the check before each commit)"]), "rokit install", "wally install", "rojo serve   (then press Connect in Studio's Rojo plugin)",
            ai.first_words(chosen)]


def add_to_game(dest: Path, tools: str = "all") -> tuple[list[str], list[str], list[str]]:
    """Rules, skills, agents, playbook, project docs and tools for a game that already exists. Its code is not touched."""
    need_kit()
    chosen = ai.pick(tools)
    if not dest.is_dir():
        raise FileNotFoundError(f"{dest} is not a folder")
    if dest.resolve() == KIT:
        raise ValueError("that is the kit itself; give the folder of your game")
    own_rules = (dest / "AGENTS.md").exists()
    made, _, kept, notes = _put(dest, chosen)
    for f in sorted((KIT / "base/docs").rglob("*.md")):
        out = dest / "docs" / f.relative_to(KIT / "base/docs")
        rel = out.relative_to(dest).as_posix()
        if out.exists():
            kept.append(rel)
        else:
            out.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, out)
            made.append(rel)
    steps = [f'cd "{dest}"', ai.first_words(chosen)] + notes
    if own_rules:
        extra = dest / "docs/playbook/AGENTS-TO-MERGE.md"
        shutil.copy2(KIT / "agent/AGENTS.md", extra)
        made.append(extra.relative_to(dest).as_posix())
        steps.insert(1, "your AGENTS.md was kept; ask your AI to merge docs/playbook/AGENTS-TO-MERGE.md into it")
    return made, kept, steps


def update_game(dest: Path, tools: str = "") -> tuple[list[str], list[str], list[str], list[str]]:
    """Newer rules, skills, guides and tools for a game that has an older kit. (new, renewed, kept, notes)"""
    need_kit()
    if not (dest / ".agents/skills").is_dir():
        raise FileNotFoundError(f"{dest} has no NekoKit yet. First: gamekit add")
    if dest.resolve() == KIT:
        raise ValueError("that is the kit itself. A newer kit: git pull, or download it again")
    chosen = ai.pick(tools) if tools else state.load(dest)["ai"] or _guess(dest)
    return _put(dest, chosen)


def _guess(dest: Path) -> list[str]:
    """Which AI an older game was made for"""
    signs = {"claude": "CLAUDE.md", "codex": ".codex/agents", "gemini": ".gemini", "copilot": ".github/agents", "opencode": ".opencode/agents"}
    return [t for t, path in signs.items() if (dest / path).exists()] or list(ai.NEEDS)
