# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""The menu: gamekit without any words, or a double click on NekoKit.cmd. Everything here is a command too."""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

from . import __version__, ai, on, state

HOUSE = r"""
      /\_/\        N E K O K I T   {version}
     ( ^.^ )       your game studio
    __> ^ <__
   |  _   _  |     {games}
   | |_| |_| |
   |____H____|
"""


def ask(text: str, usual: str = "") -> str:
    got = input(f"  {text}{f' [{usual}]' if usual else ''}: ").strip().strip('"')
    return got or usual


def choose(rows: list[str], text: str = "Number") -> int:
    for n, row in enumerate(rows, 1):
        print(f"  {n}  {row}")
    got = ask(text)
    return int(got) - 1 if got.isdigit() and 1 <= int(got) <= len(rows) else -1


def pick_game(run) -> Path | None:
    known = state.games()
    if known:
        n = choose([*(p.name for p in known), "another folder"], "Which game")
        if 0 <= n < len(known):
            return known[n]
        if n != len(known):
            return None
    got = ask("Folder of the game (you can drag it into this window)")
    return Path(got) if got else None


def pick_ai() -> str:
    found = [t for t, exe in (("claude", "claude"), ("codex", "codex"), ("cursor", "cursor-agent"), ("gemini", "gemini"), ("opencode", "opencode")) if ai.shutil.which(exe)]
    got = ask(f"Which AI do you use? {', '.join(ai.NEEDS)}, or all", ",".join(found) or "all")
    return got


def meet(game: Path) -> None:
    word = next((t for t in state.load(game)["ai"] if t in ai.START), "your AI")
    print(f"\n  Now start your AI in this folder and just say hello:\n    cd \"{game}\"\n    {word}\n  It tells you what it can do and asks what you want to make.")


def new(run) -> None:
    name = ask("Name of your game")
    if not name:
        return
    dest = Path(ask("Folder", str(state.KIT.parent / "".join(c for c in name if c.isalnum()))))
    if run(["new", name, str(dest), "--ai", pick_ai()]) == 0:
        meet(dest)


def renovate(run) -> None:
    game = pick_game(run)
    if game:
        print("\n  First a safety copy, so nothing can get lost. Your place file from Studio: File, Save to File, into this folder.")
        if run(["add", str(game), "--ai", pick_ai()]) == 0:
            meet(game)


def mine(run) -> None:
    game = pick_game(run)
    if not game:
        return
    run(["on", str(game)])
    n = choose(["newest rules, skills and tools for this game", "safety copy now", "open its folder", "one page about it: what works, what is next", "look into a saved Studio file: what is in it, strange code", "back"])
    if n == 0:
        run(["update", str(game)])
    elif n == 1:
        run(["backup", str(game)])
    elif n == 3:
        run(["page", str(game)])
    elif n == 4:
        file = ask("The .rbxl file (you can drag it into this window)")
        older = ask("An older save to compare with, or just Enter") if file else ""
        if file:
            run(["place", file, *(["--against", older] if older else [])])
    elif n == 2:
        if sys.platform == "win32":
            os.startfile(game)  # noqa: S606
        else:
            subprocess.run(["open" if sys.platform == "darwin" else "xdg-open", str(game)], check=False)


def part(run) -> None:
    n = choose(["a game system: quests, daily rewards, loot, trading, waves ...", "a ready GUI: shop, HUD, daily login ...", "the NekoKit panel: checks, light and colors as buttons inside Roblox Studio"])
    if n == 0:
        run(["system"])
        names = ask("Which ones? Several with a comma")
        game = pick_game(run) if names else None
        if game:
            run(["system", names, str(game)])
    elif n == 1:
        run(["gui"])
        name = ask("Which one")
        game = pick_game(run) if name else None
        if game:
            run(["gui", name, str(game)])
    elif n == 2:
        run(["plugin"])


def talk(_run) -> None:
    print("""
  You talk to your AI like to a friend in your team. Good first sentences:

    Hello! What can you do?
    I want to make a fishing game where the fish are ghosts.
    Look at my game that is open in Studio. What would you improve first?
    Redo my shop. I put a screenshot of a shop I like into the chat.
    Something is broken: I click Buy and nothing happens. Find out why.

  Tell it when you don't like something. It writes that down and keeps to it.
  You publish and you pay. It never asks for your password.""")


ROWS = [
    ("make a new game", new),
    ("work on a game I already have", renovate),
    ("my games: is NekoKit on? overview, update, safety copy", mine),
    ("put something ready into a game", part),
    ("is everything installed on this PC?", lambda run: run(["doctor"])),
    ("search the kit", lambda run: run(["find", ask("What do you look for") or "start"])),
    ("how do I talk to my AI?", talk),
    ("bye", None),
]


def main(run) -> int:
    """run: starts a gamekit command and gives its exit code"""
    good, line, _ = on.sign(state.KIT) if state.is_kit(state.KIT) else (True, "", [])
    n = len(state.games())
    print(HOUSE.format(version=__version__, games=f"{n} game{'s' if n != 1 else ''} on this PC" if n else "no game yet. Let's make one!"))
    if not good:
        print(f"  {line}\n")
    while True:
        try:
            pick = choose([r[0] for r in ROWS], "What do you want to do? Number")
            if pick == len(ROWS) - 1:
                print("\n  (=^.^=) See you!")
                return 0
            if pick >= 0:
                print()
                ROWS[pick][1](run)
            print()
        except (EOFError, KeyboardInterrupt):
            print("\n  (=^.^=) See you!")
            return 0
