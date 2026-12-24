# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Who made this kit, and the cats that say so. Change HANDLE here, then run: python tools/sign.py"""
from __future__ import annotations

HANDLE = "@Zielonyziomek"
REPO = "github.com/zielonyxiom/NekoKit"

# {0} = handle, {1} = repo. Plain ASCII only: Windows PowerShell and cmd read these files too.
CATS = {
    # the starter game
    "sit": r"""
   /\_/\
  ( o.o )    {0}
   > ^ <     NekoKit
  /|   |\    {1}
 (_|   |_)
""",
    # tools for the running game: peeking over the edge
    "peek": r"""
      /\_____/\
     (  o   o  )    {0}
     (   =^=   )    NekoKit
 -----uu-----uu---- {1}
""",
    # Studio and Blender: builder with a brick
    "build": r"""
   /\_/\     _n__n_
  ( ^.^ )   |      |   {0}
  /  _  \o--|______|   NekoKit
 (__/ \__)             {1}
""",
    # command line
    "walk": r"""
  /\_/\ ________
 ( o.o )        \_/     {0}
  \_=_/  ______  \      NekoKit
    |_|_|     |_|_|     {1}
""",
    # setup and brand
    "sleep": r"""
           z  z
   /\_/\  z _____
  ( -.- )__/     \   {0}
   \_________)_)__)  NekoKit
                     {1}
""",
    # cmd files: no redirect characters
    "box": r"""
    /\_/\
   ( o.o )
  _(__u__)_    {0}
 |         |   NekoKit
 |_________|   {1}
""",
}


def cat(kind: str) -> list[str]:
    return [line.rstrip() for line in CATS[kind].strip("\n").format(HANDLE, REPO).split("\n")]


def banner() -> str:
    return "\n" + "\n".join(cat("walk")) + "\n"
