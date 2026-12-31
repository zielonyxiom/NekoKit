# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit system: ready game systems. Lists them, or puts some into a game."""
from __future__ import annotations

import re
import shutil
from pathlib import Path

from .state import KIT, is_kit

# what a genre usually needs first. The game's own docs decide, this is a start
SETS = {
    "simulator": ["Moments", "Upgrades", "Boosts", "Quests", "Daily", "Codes", "Loot", "Offline", "Playtime", "Board", "Events", "Falling", "Together", "Wishes"],
    "tycoon": ["Placement", "Upgrades", "Boosts", "Daily", "Codes", "Offline", "Board"],
    "survival": ["Inventory", "Waves", "Brain", "Hits", "Runs", "Loot"],
    "rpg": ["Inventory", "Loot", "Quests", "Brain", "Hits", "Trade"],
    "round-game": ["Rounds", "Hits", "Quests", "Daily", "Board"],
    "tower-defense": ["Waves", "Upgrades", "Placement", "Rounds", "Loot"],
    "pets": ["Moments", "Loot", "Inventory", "Trade", "Boosts", "Daily", "Codes"],
    "farm": ["Placement", "Inventory", "Upgrades", "Quests", "Daily", "Trade"],
    "driving": ["Suspension", "Upgrades", "Rounds", "Daily"],
    "horror": ["Brain", "Rounds", "Runs", "Inventory"],
}


def home() -> Path:
    """systems/ in the kit, tools/systems in a game"""
    for path in (KIT / "systems", KIT / "tools/systems"):
        if (path / "src").is_dir():
            return path
    raise FileNotFoundError("the systems folder is missing. In the NekoKit folder: gamekit update <game>")


def every() -> dict[str, str]:
    """name: what it does, from the first line of its own text"""
    out = {}
    for f in sorted((home() / "src").glob("*.luau")):
        text = re.sub(r"-- ~ nekokit ~.*?-- ~ ~ ~\n", "", f.read_text(encoding="utf-8").replace("\r\n", "\n"), flags=re.S)
        first = next(line for line in text.split("\n") if line.startswith("-- "))
        out[f.stem] = re.split(r"(?<=\w[.:]) ", first[3:], maxsplit=1)[0].rstrip(".:")
    return out


def put(names: str, game: Path) -> tuple[list[str], list[str], list[str]]:
    """(new, already there, next steps). Files that are there already stay."""
    have = every()
    by_low = {k.lower(): k for k in have}
    chosen: list[str] = []
    for word in (w.strip().lower() for w in names.split(",") if w.strip()):
        if word in SETS:
            chosen += SETS[word]
        elif word == "all":
            chosen += have
        elif word in by_low:
            chosen.append(by_low[word])
        else:
            raise ValueError(f"no system or set {word}. Systems: {', '.join(have)}. Sets: {', '.join(SETS)}")
    if not game.is_dir():
        raise FileNotFoundError(f"{game} is not a folder")
    if is_kit(game):
        raise ValueError("that is the kit itself; give the folder of your game")
    made, kept = [], []
    into = game / "src/shared/Systems"
    into.mkdir(parents=True, exist_ok=True)
    for name in dict.fromkeys(chosen):
        out = into / f"{name}.luau"
        if out.exists():
            kept.append(f"src/shared/Systems/{name}.luau")
        else:
            shutil.copy2(home() / f"src/{name}.luau", out)
            made.append(f"src/shared/Systems/{name}.luau")
    service = game / "src/server/Services/SystemsService.luau"
    steps = ["read the top of each file, it shows how to call it"]
    if (game / "src/server/Services/DataService.luau").is_file():
        if not service.exists():
            shutil.copy2(home() / "SystemsService.luau", service)
            made.append("src/server/Services/SystemsService.luau")
        template = game / "src/shared/Config/ProfileTemplate.luau"
        if template.is_file() and "Systems =" not in template.read_text(encoding="utf-8"):
            steps.append("add  Systems = {} :: { [string]: any },  to src/shared/Config/ProfileTemplate.luau and to ProfileData in src/shared/Types.luau")
        steps.append("SystemsService saves what a system remembers for each player")
    else:
        steps.append("save what a system remembers with your own data code, its state is a plain table")
    steps.append("the server runs them. A client only shows the result")
    return made, kept, steps
