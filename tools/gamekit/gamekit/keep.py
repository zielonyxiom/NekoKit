# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""gamekit keep: did a number change that the owner loves? Compares the pins in docs/BRIEF.md with src/shared/Config."""
from __future__ import annotations

import re
from pathlib import Path

PIN = re.compile(r"([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)+)\s+(-?\d+(?:\.\d+)?|true|false|\"[^\"]*\")")


def pins(brief: str) -> list[tuple[str, str, str]]:
    """(line in the owner's words, Path.To.Value, value) for each pin under ## Keep."""
    part = re.search(r"^## Keep\s*$(.*?)(?=^## |\Z)", brief, re.S | re.M)
    out = []
    for line in (part.group(1) if part else "").splitlines():
        if line.startswith("- ") and "pins:" in line:
            words, rest = line[2:].split("pins:", 1)
            out += [(words.strip(" ·"), name, value) for name, value in PIN.findall(rest)]
    return out


def find(config: Path, name: str) -> list[str]:
    """Every value the key has in its file. Movement.DashSpeed = key DashSpeed in Movement.luau, Shop.Axe.Price = Price inside Axe."""
    file, *inner = name.split(".")
    f = config / f"{file}.luau"
    if not f.is_file():
        return []
    text = re.sub(r"--\[\[.*?\]\]|--[^\n]*", "", f.read_text(encoding="utf-8"), flags=re.S)
    for group in inner[:-1]:
        at = re.search(rf"\b{group}\s*=\s*\{{", text)
        if not at:
            return []
        depth, i = 1, at.end()
        while i < len(text) and depth:
            depth += {"{": 1, "}": -1}.get(text[i], 0)
            i += 1
        text = text[at.end():i - 1]
    return [v.strip() for v in re.findall(rf"\b{inner[-1]}\s*=\s*([^,;\n}}]+)", text)]


def same(a: str, b: str) -> bool:
    try:
        return float(a) == float(b)
    except ValueError:
        return a.strip("\"'") == b.strip("\"'")


def check(game: Path) -> tuple[list[str], list[str]]:
    """(fine, moved)"""
    brief, config = game / "docs/BRIEF.md", game / "src/shared/Config"
    if not brief.is_file():
        raise FileNotFoundError(f"{brief} is missing")
    if not config.is_dir():
        raise FileNotFoundError(f"{config} is missing. A game that lives only in Studio: compare by hand")
    fine, moved = [], []
    for words, name, want in pins(brief.read_text(encoding="utf-8")):
        got = find(config, name)
        if not got:
            moved.append(f"{name} is gone (was {want}): {words}")
        elif len(got) > 1:
            moved.append(f"{name} exists {len(got)} times in the file, write the group too, like Shop.Axe.Price: {words}")
        elif not same(got[0], want):
            moved.append(f"{name} is {got[0]}, was {want}: {words}")
        else:
            fine.append(f"{name} {want}")
    return fine, moved
