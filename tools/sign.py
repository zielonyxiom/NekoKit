# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""Puts the cat and the name at the top of the kit's own scripts.

  python tools/sign.py            write or renew all signatures
  python tools/sign.py --check    only look, exit code 1 if one is missing or old

Name and cats are in tools/gamekit/gamekit/cats.py. Files by others (base/vendor) are never signed.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools/gamekit"))
from gamekit.cats import cat  # noqa: E402

MARK = {".luau": "--", ".py": "#", ".ps1": "#", ".sh": "#", ".cmd": "::", ".cjs": "//"}
WHERE = [("base/", "sit"), ("tools/client/", "peek"), ("tools/studio/", "build"), ("tools/blender/", "build"),
         ("tools/", "walk"), ("tests/", "walk"), ("setup/", "sleep"), ("brand/", "sleep"), ("", "sit")]
SKIP = {"vendor", ".git", "Packages", "ServerPackages", "node_modules", "__pycache__", "licenses", "out"}
OPEN, CLOSE = "~ prepkit ~", "~ ~ ~"


def signed(path: Path) -> str:
    text = path.read_bytes().decode("utf-8")
    end = "\r\n" if "\r\n" in text else "\n"
    lines = text.replace("\r\n", "\n").split("\n")
    mark = MARK[path.suffix]
    first = f"{mark} {OPEN}"
    if first in lines[:8]:  # take the old one out
        a = lines.index(first)
        b = lines.index(f"{mark} {CLOSE}", a)
        del lines[a:b + 1]
    # lines that must stay first: shebang, @echo off, --!strict
    keep = 0
    while keep < len(lines) and re.match(r"#!|@echo off|--!", lines[keep]):
        keep += 1
    rel = path.relative_to(ROOT).as_posix()
    kind = "box" if path.suffix == ".cmd" else next(k for start, k in WHERE if rel.startswith(start))
    block = [first, *[f"{mark} {line}".rstrip() for line in cat(kind)], f"{mark} {CLOSE}"]
    return end.join(lines[:keep] + block + lines[keep:])


def main() -> int:
    check, old = "--check" in sys.argv[1:], []
    for path in sorted(ROOT.rglob("*")):
        if path.suffix not in MARK or not path.is_file() or SKIP & set(path.relative_to(ROOT).parts):
            continue
        new = signed(path).encode("utf-8")
        if new != path.read_bytes():
            old.append(path.relative_to(ROOT).as_posix())
            if not check:
                path.write_bytes(new)
    for name in old:
        print(("not signed: " if check else "signed: ") + name)
    print(f"{len(old)} {'to sign' if check else 'signed'}")
    return 1 if check and old else 0


if __name__ == "__main__":
    raise SystemExit(main())
