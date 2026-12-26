# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Puts the cat and the name at the top of the kit's own scripts.

  python tools/sign.py            write or renew all signatures
  python tools/sign.py --check    only look, exit code 1 if one is missing or old

Scripts and settings get a cat at the top, guides get a small one at the end, pages an agent reads often get one line.
Name and cats are in tools/gamekit/gamekit/cats.py. Files by others (base/vendor, the genre sheets) and the empty forms of a game (base/docs) are never signed.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools/gamekit"))
from gamekit.cats import LINE, cat, small  # noqa: E402

MARK = {".luau": "--", ".py": "#", ".ps1": "#", ".sh": "#", ".cmd": "::", ".cjs": "//", ".toml": "#", ".gitignore": "#", ".html": "", ".svg": ""}
ALSO = {"setup/repos.txt": "#"}
WHERE = [("base/", "sit"), ("tools/client/", "peek"), ("tools/studio/", "build"), ("tools/blender/", "build"),
         ("systems/", "sit"), ("tools/", "walk"), ("tests/", "walk"), ("setup/", "sleep"), ("brand/", "sleep"), ("agent/", "sit"), ("", "sit")]
GUIDES = ["docs/playbook/[0-9][0-9]-*.md", "docs/genre-sheets/README.md", "showcase/README.md", "brand/README.md", "brain/Home.md", "systems/README.md", "START-HERE.md", "CREDITS.md", "CHANGELOG.md"]
SHORT = ["agent/AGENTS.md", "agent/.agents/skills/*/SKILL.md", "agent/.agents/agents/*.md", "AGENTS.md", "brain/AGENTS.md", "base/assets/*/README.md"]
FOOT = "<!-- nekokit -->"
SKIP = {"vendor", ".git", "Packages", "ServerPackages", "node_modules", "__pycache__", "licenses", "out"}
OPEN, CLOSE = "~ nekokit ~", "~ ~ ~"


def signed(path: Path) -> str:
    text = path.read_bytes().decode("utf-8")
    end = "\r\n" if "\r\n" in text else "\n"
    lines = text.replace("\r\n", "\n").split("\n")
    rel = path.relative_to(ROOT).as_posix()
    mark = ALSO.get(rel) or MARK[path.suffix or path.name]
    page = not mark  # html and svg: one comment around everything
    first = f"<!-- {OPEN}" if page else f"{mark} {OPEN}"
    last = f"{CLOSE} -->" if page else f"{mark} {CLOSE}"
    if first in lines[:8]:  # take the old one out
        a = lines.index(first)
        b = lines.index(last, a)
        del lines[a:b + 1]
    # lines that must stay first: shebang, @echo off, --!strict
    keep = 0
    while keep < len(lines) and re.match(r"#!|@echo off|--!|<!doctype|<svg", lines[keep]):
        keep += 1
    kind = "box" if path.suffix == ".cmd" else next(k for start, k in WHERE if rel.startswith(start))
    block = [first, *[line if page else f"{mark} {line}".rstrip() for line in cat(kind)], last]
    return end.join(lines[:keep] + block + lines[keep:])


def footed(path: Path, foot: list[str]) -> str:
    text = path.read_text(encoding="utf-8").split(FOOT)[0].rstrip("\n")
    return "\n".join([text, "", FOOT, *foot]) + "\n"


def main() -> int:
    check, old = "--check" in sys.argv[1:], []

    def put(path: Path, text: str) -> None:
        new = text.encode("utf-8")
        if new != path.read_bytes():
            old.append(path.relative_to(ROOT).as_posix())
            if not check:
                path.write_bytes(new)

    for path in sorted(ROOT.rglob("*"), key=lambda p: p.as_posix()):
        known = path.suffix in MARK or path.name in MARK or path.relative_to(ROOT).as_posix() in ALSO
        if not known or not path.is_file() or SKIP & set(path.relative_to(ROOT).parts):
            continue
        put(path, signed(path))
    guides = [p for pattern in GUIDES for p in sorted(ROOT.glob(pattern))]
    for number, path in enumerate(guides):
        put(path, footed(path, ["```text", *small(number), "```"]))
    for pattern in SHORT:
        for path in sorted(ROOT.glob(pattern), key=lambda p: p.as_posix()):
            put(path, footed(path, [f"<!-- {LINE} -->"]))
    for name in old:
        print(("not signed: " if check else "signed: ") + name)
    print(f"{len(old)} {'to sign' if check else 'signed'}")
    return 1 if check and old else 0


if __name__ == "__main__":
    raise SystemExit(main())
