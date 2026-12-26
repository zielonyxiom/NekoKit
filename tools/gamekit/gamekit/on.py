# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit on: is NekoKit really working here? It tests, it doesn't believe.

The sign is a short code from today's date and every kit file of this game. The AI shows it in its first answer. You get the same one when
you run this yourself, so nobody can make it up.
"""
from __future__ import annotations

import hashlib
import json
import subprocess
import sys
import time
from datetime import date
from pathlib import Path

from . import __version__, ai, state
from .lint import lint_text

BAD = "--!strict\nlocal a = b\n(a :: any).x = 1\nwhile true do\n\ta += 1\nend\n"


def said_hello(game: Path) -> bool:
    return (game / ".nekokit/hello").exists()


def _count(folder: Path, pattern: str, want: list[str]) -> tuple[int, list[str]]:
    have = {p.relative_to(folder).as_posix() for p in folder.glob(pattern)}
    return len(have), sorted(w for w in want if not (folder / w).is_file())


def look(game: Path, deep: bool = True) -> list[tuple[str, str, str]]:
    """(mark, part, what was seen). ok = right, bad = broken, todo = works but something is open"""
    rows: list[tuple[str, str, str]] = []
    kit = state.is_kit(game)
    home = game / "agent" if kit else game
    know = state.load(game)
    files = list(know["files"])

    rules = home / "AGENTS.md"
    text = rules.read_text(encoding="utf-8", errors="replace") if rules.is_file() else ""
    if not text:
        rows.append(("bad", "rules", "AGENTS.md is missing. Run: gamekit add"))
    elif "NekoKit" not in text:
        rows.append(("bad", "rules", "AGENTS.md is your own and doesn't name NekoKit. Let your AI merge docs/playbook/AGENTS-TO-MERGE.md into it"))
    else:
        rows.append(("ok", "rules", f"AGENTS.md, {len(text) / 1000:.1f} KB"))

    broken = []
    for part, pattern in (("skills", ".agents/skills/*/SKILL.md"), ("team", ".agents/agents/*.md"), ("guides", "docs/playbook/[0-9][0-9]-*.md")):
        where = game if kit and part == "guides" else home
        n, gone = _count(where, pattern, [f for f in files if Path(f).match(pattern)])
        for f in where.glob(pattern) if part != "guides" else []:
            try:
                ai._read(f)
            except (ValueError, OSError):
                broken.append(f.relative_to(where).as_posix())
        faults = gone + [b for b in broken if (part == "skills") == b.endswith("SKILL.md")]
        if not n or faults:
            rows.append(("bad", part, f"{n} found. Missing or broken: {', '.join(faults[:4]) or 'all'}"))
        else:
            rows.append(("ok", part, f"{n} found, all can be read" if part != "guides" else f"{n} found"))

    found = {x.rule for x in lint_text(BAD, "test")}
    rows.append(("ok", "code check", "found the two mistakes we hid in a test") if {"V002", "V005"} <= found else ("bad", "code check", "did not find our test mistakes"))

    if kit:
        rows.append(("ok", "place", "this is the kit itself. Games are made next to it"))
        return rows

    if know["ai"]:
        try:
            old, _, notes = ai.sync(game, know["ai"], check=True)
            if old:
                rows.append(("bad", "your AI", f"{len(old)} files are missing or old for {', '.join(know['ai'])}. Run: gamekit ai"))
            else:
                rows.append(("todo" if notes else "ok", "your AI", "; ".join(notes) or f"ready for {', '.join(know['ai'])}"))
        except (OSError, ValueError) as e:
            rows.append(("bad", "your AI", str(e)))
    else:
        rows.append(("todo", "your AI", "this game was made with an older kit. Run in the NekoKit folder: gamekit update <game>"))

    if know["checks"] == "off":
        rows.append(("todo", "self-checks", "turned off by you. On again: gamekit on --checks full"))
    elif deep:
        hook = game / "tools/gamekit/hook.py"
        try:
            run = subprocess.run([sys.executable, str(hook), "edit", "claude"], input=json.dumps({"selftest": True, "tool_name": "execute_luau", "tool_input": {"code": BAD}}),
                                 capture_output=True, text=True, timeout=30, cwd=game)
            works = "fix this now" in run.stdout
        except (OSError, subprocess.TimeoutExpired):
            works = False
        rows.append(("ok", "self-checks", f"working, level {know['checks']}") if works else ("bad", "self-checks", "tools/gamekit/hook.py doesn't answer. Run in the NekoKit folder: gamekit update <game>"))
        rows.append(ran(game, know["ai"]))

    empty = [d for d in ("GDD", "STATE") if not (game / f"docs/{d}.md").is_file() or "<date, by whom>" in (game / f"docs/{d}.md").read_text(encoding="utf-8", errors="replace")
             or "Verb → reward → upgrade → bigger verb. Loop length in seconds:\n\n" in (game / f"docs/{d}.md").read_text(encoding="utf-8", errors="replace")]
    rows.append(("todo", "game docs", f"{' and '.join(empty)} not filled in yet. Your AI does that with you") if empty else ("ok", "game docs", "GDD and STATE are filled in"))
    return rows


def ran(game: Path, tools: list[str]) -> tuple[str, str, str]:
    """Settings that exist prove nothing. This says when an AI really started the checks."""
    can = [t for t in tools if t in ai.HOOKS]
    if not can:
        return ("todo", "started by AI", "your AI tool can't start checks by itself. It runs them when it follows the rules, and git runs them at a commit")
    try:
        times = json.loads((game / ".nekokit/session.json").read_text(encoding="utf-8")).get("ran", {})
    except (OSError, ValueError):
        times = {}
    if not times:
        return ("todo", "started by AI", "never yet. Start your AI in this folder once and say yes when it asks to trust the folder or its hooks" + (" (Codex: type /hooks)" if "codex" in can else ""))
    name, when = max(times.items(), key=lambda t: t[1])
    ago = max(0, int((time.time() - when) / 60))
    return ("ok", "started by AI", f"last by {name.split()[0]}, {ago} minutes ago" if ago < 120 else f"last by {name.split()[0]}, {ago // 60} hours ago")


def sign(game: Path, rows: list[tuple[str, str, str]] | None = None) -> tuple[bool, str, list[str]]:
    """(good, the one line, what is broken)"""
    rows = rows or look(game, deep=False)
    wrong = [f"{part}: {seen}" for mark, part, seen in rows if mark == "bad"]
    if wrong:
        return False, f"(=x.x=) NekoKit {__version__} is NOT complete: {len(wrong)} broken. See: gamekit on", wrong
    total = hashlib.sha1(f"{__version__}{date.today().isoformat()}".encode())
    kit = state.is_kit(game)
    names = sorted(state.load(game)["files"]) or sorted(p.relative_to(game).as_posix() for p in (game / ("agent/.agents" if kit else ".agents")).rglob("*.md"))
    for name in names:
        path = game / name
        if path.is_file():
            total.update(f"{name}{state.digest(path.read_bytes())}".encode())
    n = {part: seen.split()[0] for _, part, seen in rows if part in ("skills", "team")}
    return True, f"(=^.^=) NekoKit {__version__} is ON - {n['skills']} skills, team of {n['team']} - sign {total.hexdigest()[:4].upper()}", []
