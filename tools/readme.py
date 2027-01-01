# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Keeps the front page true: counts, version, what's new, date, and entries nobody wrote into the tables.

    python tools/readme.py          writes README.md and docs/CONTENTS.md
    python tools/readme.py --check  only looks, ends with 1 when the page is old

GitHub runs it after every change (.github/workflows/readme.yml). It only touches text between
<!-- auto:name --> and <!-- /auto -->. Everything else on the page is written by hand.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAGES = ("README.md", "docs/CONTENTS.md")
AUTO = re.compile(r"(<!-- auto:([\w-]+) -->)(.*?)(<!-- /auto -->)", re.S)
MONTHS = "January February March April May June July August September October November December".split()


def _text(rel: str) -> str:
    return (ROOT / rel).read_text(encoding="utf-8").replace("\r\n", "\n")


def _front(path: Path) -> tuple[str, str]:
    """name and description of a skill or an agent"""
    head = path.read_text(encoding="utf-8").replace("\r\n", "\n").split("\n---", 1)[0]
    got = dict(re.findall(r"^(name|description): *(.+)$", head, re.M))
    return got["name"], got["description"].strip("\"'")


def _day(iso: str) -> str:
    d = date.fromisoformat(iso)
    return f"{MONTHS[d.month - 1]} {d.day}, {d.year}"


def _last_change() -> str:
    """Day of the newest change by a person. The robot's own commits don't count, or it would never rest."""
    said = subprocess.run(
        ["git", "log", "-1", "--format=%cs", "--perl-regexp", "--author=^((?!github-actions).)*$"],
        cwd=ROOT, capture_output=True, text=True, check=True,
    ).stdout.strip()
    return _day(said)


def _versions() -> list[tuple[str, str]]:
    """(version, first sentence), newest first"""
    out = []
    for m in re.finditer(r"^## (\d+\.\d+\.\d+)[^\n]*\n+([^\n]+)", _text("CHANGELOG.md"), re.M):
        out.append((m[1], re.split(r"(?<=[.!?]) ", m[2], maxsplit=1)[0]))
    return out


def _short(text: str) -> str:
    return re.split(r"(?<=[.!?]) ", text, maxsplit=1)[0].replace("|", "\\|")


def facts(page: str, rel: str = PAGES[1]) -> dict[str, str]:
    """rel is where the page lies, its links start there"""
    def link(p: Path) -> str:
        return os.path.relpath(p, (ROOT / rel).parent).replace(os.sep, "/")

    guides = sorted((ROOT / "docs/playbook").glob("[0-9][0-9]-*.md"))
    skills = sorted((ROOT / "agent/.agents/skills").glob("*/SKILL.md"))
    agents = sorted((ROOT / "agent/.agents/agents").glob("*.md"))
    commands = re.findall(r'\.add_parser\(\s*"([\w-]+)"(?:,\s*help="([^"]*)")?', _text("tools/gamekit/gamekit/cli.py"))
    presets = "base/src/shared/Presets/"
    count = {
        "guides": len(guides),
        "skills": len(skills),
        "agents": len(agents),
        "commands": len(commands),
        "sheets": len(list((ROOT / "docs/genre-sheets/sheets").glob("*.md"))),
        "repos": len(re.findall(r"^[^#\s]", _text("setup/repos.txt"), re.M)),
        "palettes": len(re.findall(r"^\t\w+ = \{$", _text(presets + "Palettes.luau"), re.M)),
        "lights": len(re.findall(r"^\t\w+ = \{$", _text(presets + "Lighting.luau"), re.M)),
    }
    empty = [k for k, n in count.items() if n == 0]
    if empty:
        raise SystemExit(f"counted nothing for: {', '.join(empty)}. Did a folder move?")
    versions = _versions()

    # what the hand-written part doesn't name yet
    hand = AUTO.sub("", page)

    def missing(rows: list[str], head: str) -> str:
        return "\n\n" + "\n".join([f"| {head} | |", "|---|---|", *rows]) + "\n\n" if rows else ""

    new_guides, new_skills, new_agents = [], [], []
    for p in guides:
        if f"]({link(p)}) |" not in hand:
            title = p.read_text(encoding="utf-8").split("\n", 1)[0].lstrip("# ").replace(" · ", " ", 1)
            new_guides.append(f"| [{title}]({link(p)}) | new |")
    for p in skills:
        if f"]({link(p)}) |" not in hand:
            name, about = _front(p)
            new_skills.append(f"| [`{name}`]({link(p)}) | {_short(about)} |")
    for p in agents:
        name, about = _front(p)
        if f"| `{name}` |" not in hand:
            new_agents.append(f"| `{name}` | {_short(about)} |")
    new_commands = [f"| `{name}` | {about.replace('|', '/')} |" for name, about in commands if f"`{name}`" not in hand]

    return {
        **{k: str(n) for k, n in count.items()},
        "status": (
            f"\n**Version {versions[0][0]}** · changed {_last_change()} · {count['guides']} guides · {count['skills']} skills · "
            f"{count['agents']} agents · {count['commands']} commands · {count['sheets']} genre sheets\n"
        ),
        "news": "\n" + "\n".join(f"- **{v}** {line}" for v, line in versions[:3]) + "\n",
        "new-guides": missing(new_guides, "Guide"),
        "new-skills": missing(new_skills, "Skill"),
        "new-agents": missing(new_agents, "Agent"),
        "new-commands": missing(new_commands, "Command"),
    }


def build(page: str, rel: str = PAGES[1]) -> str:
    know = facts(page, rel)
    used = {m[2] for m in AUTO.finditer(page)}
    if used - know.keys():
        raise SystemExit(f"{rel} asks for something unknown: {', '.join(sorted(used - know.keys()))}")
    return AUTO.sub(lambda m: m[1] + know[m[2]] + m[4], page)


def main() -> int:
    old = []
    for rel in PAGES:
        page = _text(rel)
        fresh = build(page, rel)
        if fresh != page:
            old.append(rel)
            if "--check" not in sys.argv[1:]:
                (ROOT / rel).write_text(fresh, encoding="utf-8", newline="\n")
    if old and "--check" in sys.argv[1:]:
        print(f"(=x.x=) {' and '.join(old)} old. Run: python tools/readme.py")
        return 1
    print(f"(=^.^=) {' and '.join(old)} updated" if old else "(=^.^=) the pages are up to date")
    return 0


if __name__ == "__main__":
    sys.exit(main())
