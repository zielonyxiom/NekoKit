# ~ prepkit ~
#    /\_/\     _n__n_
#   ( ^.^ )   |      |   @Zielonyziomek
#   /  _  \o--|______|   Roblox Prepkit
#  (__/ \__)             github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""Example: a rare item. Same method as example_axe.py, plus a swirl finish and a bright edge.

    python tools/blender/example_swirl_axe.py [output folder]      needs: python -m pip install bpy pillow

Blender's own Python has no Pillow. Then make the picture first: gamekit.cmd swirl <colors> --out <output folder>/swirl.png

What makes it read as rare: a shape you know from far away, one strong color family, dark calm parts next to it,
a bright line only along the cutting edge, and a finish that nothing else in the game has.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "gamekit")]
import chunky as c  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ([] if "-b" in sys.argv else sys.argv[1:])
out = Path(args[0]) if args else Path("assets/models/items/swirl-axe")
finish = out / "swirl.png"
if not finish.exists():
    from gamekit.swirl import make  # needs Pillow
    make(["#07132E", "#0B4F8C", "#12A5C9", "#7CF5D8"], finish, 1024, seed=7)
c.reset()
swirl = c.picture("Swirl", finish, studs=4)
black, grey = c.paint("Black", "#1D1F28"), c.paint("Grey", "#3F4456")
metal, light = c.paint("Metal", "#DCE4F0", vary=0), c.paint("Light", "#9CFFE6", glow=1.2)

UP = (0, 0, 1)
# inner line (at the handle) and outer line (the edge) of the blade, from top to bottom
inner = [(0.22, 4.55), (0.22, 4.30), (0.22, 4.05), (0.24, 3.80), (0.42, 3.55), (0.72, 3.30)]
outer = [(0.95, 5.75), (1.75, 5.20), (2.15, 4.45), (2.20, 3.65), (1.95, 2.85), (1.35, 2.10)]


def between(a, b, k):
    return (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)


def blade(name, a, b, thick):
    """Strips that get thinner towards the edge: flat, bevel, bright edge."""
    made = []
    for i in range(len(a) - 1):
        for k0, k1, t0, t1, mat in ((0, 0.6, thick, thick * 0.85, swirl), (0.6, 0.94, thick * 0.85, 0.05, swirl), (0.94, 1, 0.05, 0.012, metal)):
            p = [between(a[i], b[i], k0), between(a[i + 1], b[i + 1], k0), between(a[i + 1], b[i + 1], k1), between(a[i], b[i], k1)]
            deep = [t0, t0, t1, t1]
            made.append(c.loft(name, [[c.Vector((x, side * d, z)) for (x, z), d in zip(p, deep)] for side in (-1, 1)], mat))
    return made


parts = [
    c.turned("pommel", (0, 0, 0), UP, [(0.10, 0), (0.30, 0.28), (0.30, 0.46), (0.20, 0.56)], metal, sides=6),
    c.turned("handle", (0, 0, 0.5), UP, [(0.21, 0), (0.18, 0.8), (0.18, 3.0), (0.22, 4.1)], black, sides=6),
    *[c.turned("wrap", (0, 0, 0.75 + i * 0.27), UP, [(0.21, 0), (0.25, 0.05), (0.25, 0.16), (0.21, 0.21)], grey, sides=6) for i in range(5)],
    c.turned("ring", (0, 0, 2.15), UP, [(0.22, 0), (0.29, 0.05), (0.29, 0.13), (0.22, 0.18)], metal, sides=6),
    c.plate("core", [(-0.36, 3.75), (-0.36, 4.55), (0, 4.95), (0.36, 4.55), (0.36, 3.75), (0, 3.35)], -0.32, 0.32, black, chamfer=0.07),
    c.turned("eye", (0, -0.42, 4.15), (0, 1, 0), [(0.13, 0), (0.2, 0.08), (0.2, 0.76), (0.13, 0.84)], light, sides=6),
    *blade("front", inner, outer, 0.2),
    *blade("back", [(-0.24, 4.45), (-0.24, 4.15), (-0.24, 3.85)], [(-0.95, 4.80), (-1.75, 4.55), (-0.95, 3.95)], 0.18),
]
print(c.deliver(c.join("SwirlAxe", parts), out, budget=1500))
