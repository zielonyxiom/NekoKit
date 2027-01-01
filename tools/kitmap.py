# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Writes docs/playbook/MAP.md: one line for every guide, skill, role, system and command, so any AI can see the whole kit at once.

    python tools/kitmap.py          write it
    python tools/kitmap.py --check  only look, ends with 1 when it is old

Run it after you add or rename something. A test compares it too.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools/gamekit"))
sys.path.insert(0, str(ROOT / "tools"))
from gamekit import ai, systems  # noqa: E402
from gamekit.cats import small  # noqa: E402

OUT = ROOT / "docs/playbook/MAP.md"
# when to open a guide. A new guide without a line here shows its title
WHEN = {
    "00": "first session of a game: what fits, what to leave out",
    "01": "why each law exists",
    "02": "before you show anything",
    "03": "the way from idea to live game, with a stop after each step",
    "04": "loop, first minutes, goals, difficulty",
    "05": "write down one look",
    "06": "any 3D model",
    "07": "block model from a picture, set up BlockForge",
    "08": "any screen, HUD, shop, icon, phone",
    "09": "map, light, streaming, loading, frame rate",
    "10": "hits, motion, camera, creatures, vehicles",
    "11": "structure, saving, network messages, receipts",
    "12": "what went wrong for us, read the part you work on",
    "13": "test, proof, devices, several players",
    "14": "passes, products, prices",
    "15": "page text, release day",
    "16": "connect Studio, files or Studio as the truth, black pictures",
    "17": "what the next session must know",
    "18": "a library or tool for this problem",
    "19": "sentences the owner can paste",
    "20": "read charts, take another game apart",
    "21": "numbers and formulas: jumps, springs, enemies, levels by rule",
    "22": "a website",
    "23": "commits, README, releases",
    "24": "BlockForge data, tools, blind spots",
    "25": "find a style nobody else has",
    "26": "what carries a genre and what kills it",
    "27": "palettes, contrast, gradients",
    "28": "attacks and defenses",
    "29": "campaigns: goal, budget, reading numbers",
    "30": "find and test ideas",
    "31": "thumbnails, icons, art pack for picture models, 3D renders",
    "32": "trailers, Shorts, captions, voice",
    "33": "notes across games in Obsidian",
    "34": "rare items, swirl finishes, auras",
    "35": "brief, first playable, keep, cut, gates",
    "36": "what each AI tool reads, two AIs on one game",
    "37": "new players leave, live numbers, plan an update",
    "38": "long rounds that survive a restart",
    "39": "rebuild a look from screenshots, ready GUI presets",
    "40": "who does what, how deep, how work is checked",
    "41": "expensive questions: requirements, budgets, failure table, statistics",
    "42": "quests, loot, trading, waves and more, ready to use",
    "43": "effects, music, loudness, licenses",
    "44": "ways, measures, tension, grey blocks",
    "45": "the sign, self-checks, what each tool can enforce",
    "46": "co-op, invites, strangers, trading",
    "47": "updates, events, testers, moderation, reading numbers",
    "48": "a whole collecting game: light, colors, GUI, money, order, mistakes",
    "49": "say what you want so the AI builds it, and what the AI does with a short wish",
    "50": "reverse engineering: money, waiting, motion and look out of a recording",
}


def _short(text: str) -> str:
    return re.split(r"(?<=[.!?]) ", text, maxsplit=1)[0].rstrip(".").replace("|", "/")


def build() -> str:
    out = ["# Map of NekoKit", "",
           "Everything in one place, one line each. Find the line that fits your job, open **only that file**. Paths are the ones inside a game.",
           "In the kit itself, `.agents/` lies in `agent/`, and `tools/systems` is `systems`.", "",
           "Not sure? `python tools/gamekit/run.py find <words>`", "", "## Guides", "`docs/playbook/`", ""]
    for p in sorted((ROOT / "docs/playbook").glob("[0-9][0-9]-*.md")):
        title = p.read_text(encoding="utf-8").splitlines()[0].split("·")[-1].strip("# ").lower()
        out.append(f"- `{p.name}`: {WHEN.get(p.name[:2], title)}")
    out += ["", "What players expect, genre by genre: `docs/genre-sheets/README.md`, then one sheet.", "", "## Skills", "`.agents/skills/<name>/SKILL.md`", ""]
    for p in sorted((ROOT / "agent/.agents/skills").glob("*/SKILL.md")):
        name, about, _ = ai._read(p)
        out.append(f"- `{name}`: {_short(about)}")
    out += ["", "## Roles", "`.agents/agents/<name>.md`", ""]
    for p in sorted((ROOT / "agent/.agents/agents").glob("*.md")):
        name, about, _ = ai._read(p)
        out.append(f"- `{name}`: {_short(about)}")
    out += ["", "## Ready systems", "`tools/systems/src/`, put them in with `run.py system <names>`, guide 42", ""]
    out += [f"- `{name}`: {about}" for name, about in systems.every().items()]
    out += ["", "## Commands", "`python tools/gamekit/run.py <command> --help`", ""]
    cli = (ROOT / "tools/gamekit/gamekit/cli.py").read_text(encoding="utf-8")
    out += [f"- `{name}`: {about}" for name, about in sorted(re.findall(r'\.add_parser\(\s*"([\w-]+)",\s*help="([^"]*)"', cli))]
    out += ["", "`new`, `add`, `update`, `gui` need the full NekoKit folder, the others work inside a game.", "",
            "## This game's own pages", "",
            "- `docs/STATE.md`: what works, what is next, how to test. Read it first",
            "- `docs/BRIEF.md`, `docs/GDD.md`: what the game is",
            "- `docs/DESIGN.md`: look, colors, fonts, words",
            "- `docs/DECISIONS.md`: what was agreed and why. Don't open it again without a reason",
            "- `docs/MISTAKES.md`: what went wrong here",
            "- `docs/BOARD.md`: who writes which file right now",
            "- `docs/PRODUCTS.md`: everything with a price and its id",
            "- `docs/QA.md`: tests and open problems",
            "- `docs/systems/`, `docs/research/`, `docs/references/`: one page per system, facts, pictures", "",
            "<!-- nekokit -->", "```text", *small(0), "```"]
    return "\n".join(out) + "\n"


def main() -> int:
    text = build()
    if OUT.is_file() and OUT.read_text(encoding="utf-8").replace("\r\n", "\n") == text:
        print("(=^.^=) MAP.md is up to date")
        return 0
    if "--check" in sys.argv[1:]:
        print("(=x.x=) MAP.md is old. Run: python tools/kitmap.py")
        return 1
    OUT.write_text(text, encoding="utf-8", newline="\n")
    print("(=^.^=) MAP.md written")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
