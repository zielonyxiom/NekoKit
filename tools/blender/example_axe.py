# ~ prepkit ~
#    /\_/\     _n__n_
#   ( ^.^ )   |      |   @Zielonyziomek
#   /  _  \o--|______|   Roblox Prepkit
#  (__/ \__)             github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""Example: one tool, built from code.

    python tools/blender/example_axe.py [output folder]                  with the bpy package
    blender -b --python tools/blender/example_axe.py -- [output folder]   with Blender installed

What makes it read well: a big head, a bent handle that gets thicker at the end, flat faces, three colors plus steel,
wood grain only on the wood, and one detail that tells a story (the wrapped grip).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import chunky as c  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ([] if "-b" in sys.argv else sys.argv[1:])
out = Path(args[0]) if args else Path("assets/models/items/axe")
c.reset()
wood = c.paint("Wood", "#D9984F", grain=(3.4, 3.4, 0.3))
steel, edge = c.paint("Steel", "#7E869C"), c.paint("Edge", "#C3CAD6")
red, dark = c.paint("Red", "#D23A2E"), c.paint("Dark", "#2B2D33")

parts = [
    # handle: slightly bent, thicker foot
    c.turned("foot", (0.10, 0, 0.0), (0, 0, 1), [(0.20, 0), (0.24, 0.12), (0.17, 0.62)], wood, sides=6),
    c.turned("handle", (0.08, 0, 0.55), (-0.04, 0, 1), [(0.17, 0), (0.15, 1.6), (0.17, 3.25)], wood, sides=6),
    # wrapped grip: three bands, a little apart
    *[c.turned("wrap", (0.065 - i * 0.012, 0, 0.75 + i * 0.32), (-0.04, 0, 1), [(0.20, 0), (0.225, 0.05), (0.225, 0.22), (0.20, 0.27)], dark, sides=6) for i in range(3)],
    # head
    c.box("poll", (-0.52, 0, 3.25), (0.55, 0.52, 0.72), steel, chamfer=0.12),
    c.box("cheek", (0.06, 0, 3.25), (0.72, 0.44, 0.62), red, chamfer=0.07),
    c.plate("blade", [(0.38, 3.00), (0.38, 3.52), (1.02, 3.80), (1.10, 2.50)], -0.15, 0.15, steel, chamfer=0.07),
    c.plate("edge", [(1.00, 2.52), (1.00, 3.80), (1.26, 3.92), (1.34, 2.36)], -0.09, 0.09, edge, chamfer=0.075),
    c.box("wedge", (-0.03, 0, 3.80), (0.12, 0.22, 0.10), edge, chamfer=0.02),
]
print(c.deliver(c.join("Axe", parts), out, budget=1500, texture=512))
