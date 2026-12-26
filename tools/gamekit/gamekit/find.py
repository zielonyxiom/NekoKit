# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit find: where does the kit say something about this? One search over guides, skills, roles, systems and genre sheets."""
from __future__ import annotations

import re
from pathlib import Path

from .state import KIT, is_kit

WHERE = ["docs/playbook/*.md", ".agents/skills/*/*.md", ".agents/agents/*.md", "docs/genre-sheets/sheets/*.md", "docs/genre-sheets/*.md",
         "systems/src/*.luau", "tools/systems/src/*.luau", "systems/README.md", "tools/systems/README.md", "gui-styles/*/README.md", "tools/client/*.luau", "tools/studio/*.luau"]
# people don't always use the word the guide uses
SAME = {
    "lag": ["performance", "frame"], "slow": ["performance", "loading"], "robux": ["product", "purchase"], "hacker": ["exploit", "cheat"],
    "cheater": ["exploit", "cheat"], "gui": ["ui", "screen"], "ui": ["screen", "menu"], "sfx": ["sound"], "music": ["sound"], "map": ["world", "level"], "monster": ["enemy", "creature"],
    "mob": ["enemy", "creature"], "gacha": ["odds", "loot"], "egg": ["odds", "loot"], "crate": ["odds", "loot"], "save": ["saving", "profile"], "datastore": ["saving", "profile"],
    "car": ["vehicle", "suspension"], "quest": ["quests", "goal"], "icon": ["icons"], "thumbnail": ["thumbnails"], "phone": ["mobile", "touch"], "mobile": ["phone", "touch"],
}


def search(words: str, most: int = 8) -> list[dict]:
    ask = [w for w in re.findall(r"\w+", words.lower()) if len(w) > 1]
    if not ask:
        raise ValueError("search for what? gamekit find \"daily reward\"")
    homes = [KIT, KIT / "agent"] if is_kit(KIT) else [KIT]
    seen: set[Path] = set()
    out = []
    for home in homes:
        for pattern in WHERE:
            for f in sorted(home.glob(pattern)):
                if f in seen or f.name == "MAP.md":
                    continue
                seen.add(f)
                out += _parts(f, ask)
    out.sort(key=lambda r: -r["score"])
    got: list[dict] = []
    for row in out:  # at most two places from one file
        if sum(g["path"] == row["path"] for g in got) < 2:
            got.append(row)
        if len(got) == most:
            break
    return got


def _parts(path: Path, ask: list[str]) -> list[dict]:
    text = path.read_text(encoding="utf-8", errors="replace").split("<!-- nekokit -->")[0]
    if path.suffix == ".luau":
        text = re.sub(r"-- ~ nekokit ~.*?-- ~ ~ ~\n", "", text, flags=re.S)
    lines = text.split("\n")
    starts = [i for i, line in enumerate(lines) if re.match(r"#{1,3} ", line)] or [0]
    if starts[0] != 0:
        starts.insert(0, 0)
    out = []
    title = next((line.lstrip("# ") for line in lines if line.startswith("# ")), path.stem)
    for a, b in zip(starts, [*starts[1:], len(lines)]):
        body, head = "\n".join(lines[a:b]).lower(), f"{lines[a]} {title} {path.stem}".lower()
        score, hit = 0.0, 0
        for w in ask:
            best = 0.0
            for n, x in enumerate([w, *SAME.get(w, [])]):
                part = 1.0 if n == 0 else 0.5
                count = len(re.findall(rf"\b{re.escape(x)}", body))
                if count or x in head:
                    best = max(best, part * (min(count, 5) / 5 + (3 if re.search(rf"\b{re.escape(x)}", head) else 0) + 1))
            hit += best > 0
            score += best
        if hit:
            weight = 0.5 if "sheets" in path.parts else 1.0
            out.append({"path": path.relative_to(KIT).as_posix(), "line": a + 1, "title": lines[a].lstrip("# ").strip()[:90] if lines[a].startswith("#") else title[:90],
                        "score": round(score * weight * (hit / len(ask)) ** 2, 2)})
    return out
