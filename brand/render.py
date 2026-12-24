# ~ prepkit ~
#            z  z
#    /\_/\  z _____
#   ( -.- )__/     \   @Zielonyziomek
#    \_________)_)__)  Roblox Prepkit
#                      github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""
Step 1: the pictures of this repo, built with the kit's own Blender tool (tools/blender/chunky.py).

    python brand/render.py [output folder] [--draft]      needs: pip install bpy shapely

Eight things lie in a foam tray, each in its own cut-out. Gives tray-light.png, tray-dark.png and one cut-out picture per thing.
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector
from shapely.geometry import Polygon
from shapely.ops import unary_union

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "tools/blender"))
import chunky as c  # noqa: E402

DRAFT = "--draft" in sys.argv
rest = [a for a in sys.argv[1:] if not a.startswith("--")]
OUT = Path(rest[0]) if rest else HERE / "out"
UP = (0, 0, 1)

c.reset()
wood = c.paint("Wood", "#DDA05A", grain=(3.4, 3.4, 0.3))
steel, pale = c.paint("Steel", "#8790A6"), c.paint("Pale", "#CDD4E0")
green, leaf = c.paint("Green", "#2DA44E"), c.paint("Leaf", "#6FCF86")
red, dark = c.paint("Red", "#DB4437"), c.paint("Dark", "#2B2D33")
paper, glass = c.paint("Paper", "#F3EFE4"), c.paint("Glass", "#A9D8F0")
yellow = c.paint("Yellow", "#F2B632")


def flat(x, y, w, d, z0, z1, mat, chamfer=0.07):
    """A block seen from above: middle, width, depth, from height z0 to z1."""
    return c.box("b", (x, y, (z0 + z1) / 2), (w, d, z1 - z0), mat, chamfer=chamfer)


def disc(x, y, r, z0, z1, mat, sides=12, rim=0.06):
    return c.turned("d", (x, y, z0), UP, [(r - rim, 0), (r, rim), (r, z1 - z0 - rim), (r - rim, z1 - z0)], mat, sides=sides)


def rod(x, y0, y1, r, z, mat, r2=None, sides=8):
    return c.turned("r", (x, y0, z), (0, 1, 0), [(r * 0.85, 0), (r, 0.06), (r2 or r, y1 - y0 - 0.06), ((r2 or r) * 0.85, y1 - y0)], mat, sides=sides)


def lay(parts):
    """Built standing in x and z, laid on its side."""
    o = c.join("o", parts)
    o.data.transform(Matrix.Rotation(-math.pi / 2, 4, "X") @ Matrix.Scale(-1, 4, (0, 0, 1)))
    o.data.flip_normals()
    return o


def axe():
    return lay([
        c.turned("foot", (0.10, 0, 0.0), UP, [(0.20, 0), (0.24, 0.12), (0.17, 0.62)], wood, sides=6),
        c.turned("handle", (0.08, 0, 0.55), (-0.04, 0, 1), [(0.17, 0), (0.15, 1.6), (0.17, 3.25)], wood, sides=6),
        *[c.turned("wrap", (0.065 - i * 0.012, 0, 0.75 + i * 0.32), (-0.04, 0, 1), [(0.20, 0), (0.225, 0.05), (0.225, 0.22), (0.20, 0.27)], dark, sides=6) for i in range(3)],
        c.box("poll", (-0.52, 0, 3.25), (0.55, 0.52, 0.72), steel, chamfer=0.12),
        c.box("cheek", (0.06, 0, 3.25), (0.72, 0.44, 0.62), red, chamfer=0.07),
        c.plate("blade", [(0.38, 3.00), (0.38, 3.52), (1.02, 3.80), (1.10, 2.50)], -0.15, 0.15, steel, chamfer=0.07),
        c.plate("edge", [(1.00, 2.52), (1.00, 3.80), (1.26, 3.92), (1.34, 2.36)], -0.09, 0.09, pale, chamfer=0.075),
    ])


def brick():
    parts = [flat(0, 0, 2.4, 2.4, 0, 0.8, green)]
    parts += [disc(x, y, 0.36, 0.76, 1.0, leaf, sides=16, rim=0.05) for x in (-0.6, 0.6) for y in (-0.6, 0.6)]
    return c.join("o", parts)


def book():
    return c.join("o", [
        flat(0.06, 0, 1.9, 2.55, 0.1, 0.5, paper, 0.02), flat(0, 0, 2.05, 2.75, 0, 0.14, yellow, 0.05), flat(0, 0, 2.05, 2.75, 0.46, 0.6, yellow, 0.05),
        flat(-0.92, 0, 0.3, 2.78, -0.01, 0.62, dark, 0.05), flat(0.12, 0.55, 1.2, 0.75, 0.58, 0.66, paper, 0.03), flat(0.12, 0.68, 0.8, 0.12, 0.64, 0.69, green, 0.01),
        flat(0.02, 0.44, 0.6, 0.12, 0.64, 0.69, steel, 0.01), flat(0.62, -1.42, 0.26, 0.5, 0.24, 0.3, red, 0.01)])


def lens():
    ring = [(0.86, 0), (0.98, 0.08), (0.98, 0.32), (0.86, 0.4)]
    hole = [(0.72, 0.4), (0.68, 0.3), (0.68, 0.1), (0.72, 0)]
    n = 20
    loops = [[Vector((math.cos(i * 2 * math.pi / n) * r, math.sin(i * 2 * math.pi / n) * r, h)) for i in range(n)] for r, h in ring + hole]
    verts = [v for r in loops for v in r]
    faces = [(a * n + i, a * n + (i + 1) % n, ((a + 1) % 8) * n + (i + 1) % n, ((a + 1) % 8) * n + i) for a in range(8) for i in range(n)]
    return c.join("o", [c._mesh("ring", verts, faces, steel), disc(0, 0, 0.72, 0.14, 0.26, glass, sides=20, rim=0.03),
                        rod(0, -1.25, -0.9, 0.13, 0.22, pale), rod(0, -2.6, -1.2, 0.24, 0.24, red, 0.19), rod(0, -2.72, -2.55, 0.26, 0.24, dark)])


def brush():
    tip = c.turned("tip", (0, 1.62, 0.24), (0, 1, 0), [(0.2, 0), (0.27, 0.3), (0.2, 0.62), (0.04, 0.95)], green, sides=8)
    return c.join("o", [rod(0, -2.1, 0.9, 0.1, 0.24, wood, 0.19), rod(0, 0.85, 1.65, 0.21, 0.24, pale, 0.22), rod(0, 1.02, 1.12, 0.235, 0.24, steel), tip])


def camera():
    return c.join("o", [
        flat(0, 0, 2.7, 1.75, 0, 0.75, paper, 0.12), flat(0, -0.1, 2.72, 0.95, 0.02, 0.79, dark, 0.05), flat(0.72, 0.98, 0.62, 0.3, 0.15, 0.6, dark, 0.06),
        disc(0.1, -0.1, 0.68, 0.7, 1.0, steel, sides=16), disc(0.1, -0.1, 0.5, 0.96, 1.08, dark, sides=16, rim=0.03), disc(0.1, -0.1, 0.33, 1.04, 1.12, glass, sides=16, rim=0.03),
        flat(-0.98, 0.6, 0.4, 0.26, 0.7, 0.82, yellow, 0.03), disc(1.06, 0.6, 0.14, 0.7, 0.84, red, sides=10, rim=0.03)])


def pad():
    hull = [(-1.5, 0.5), (-1.05, 0.88), (1.05, 0.88), (1.5, 0.5), (1.72, -0.75), (1.35, -1.08), (0.95, -0.92), (0.55, -0.35), (-0.55, -0.35), (-0.95, -0.92), (-1.35, -1.08), (-1.72, -0.75)]

    def loop(z, k):
        return [Vector((x * k, y * k, z)) for x, y in hull]
    dots = [disc(0.86 + dx, 0.32 + dy, 0.14, 0.62, 0.78, m, sides=10, rim=0.03) for dx, dy, m in ((0.27, 0, red), (-0.27, 0, glass), (0, 0.27, yellow), (0, -0.27, green))]
    return c.join("o", [c.loft("shell", [loop(0, 0.93), loop(0.1, 1), loop(0.52, 1), loop(0.66, 0.93)], paper), *dots,
                        flat(-0.86, 0.32, 0.62, 0.22, 0.62, 0.78, dark, 0.04), flat(-0.86, 0.32, 0.22, 0.62, 0.6, 0.77, dark, 0.04),
                        *[disc(x, -0.12, 0.23, 0.62, 0.9, dark, sides=12) for x in (-0.36, 0.36)], flat(0, 0.45, 0.36, 0.14, 0.62, 0.72, steel, 0.03)])


def wrench():
    jaw = [(-0.42, 0), (-0.62, 0.5), (-0.5, 1.0), (-0.2, 1.22), (-0.2, 0.62), (0, 0.5), (0.2, 0.62), (0.2, 1.22), (0.5, 1.0), (0.62, 0.5), (0.42, 0)]

    def head(y, s):
        rings = [[Vector((x * k * s, y + py * s * k, z)) for x, py in jaw] for z, k in ((0.02, 0.95), (0.08, 1), (0.36, 1), (0.42, 0.95))]
        return c.loft("jaw", rings, steel)
    return c.join("o", [flat(0, -0.3, 0.46, 2.9, 0.08, 0.36, steel, 0.08), flat(0, -0.45, 0.24, 1.6, 0.34, 0.42, green, 0.03), head(1.0, 1), head(-1.6, -0.85)])


# name: (builder, x, y, turn in degrees, size)
THINGS = {
    "brick": (brick, -1.95, 1.8, 0, 1.0), "book": (book, 0.85, 1.72, 0, 1.0), "camera": (camera, 3.85, 1.85, 0, 1.0),
    "pad": (pad, -1.45, -1.85, 0, 1.0), "lens": (lens, 1.8, -1.95, 0, 0.8), "axe": (axe, 7.45, 0.0, 180, 1.2),
    "brush": (brush, 4.75, -0.55, -90, 0.78), "wrench": (wrench, 4.8, -2.35, -90, 0.88),
}


def corners(o):
    v = [x.co for x in o.data.vertices]
    return Vector([min(p[i] for p in v) for i in range(3)]), Vector([max(p[i] for p in v) for i in range(3)])


def shadow_shape(o):
    """What the thing covers, seen from above."""
    v = [x.co for x in o.data.vertices]
    faces = [Polygon([(v[i].x, v[i].y) for i in p.vertices]) for p in o.data.polygons]
    return unary_union([f.buffer(0.001) for f in faces if f.area > 1e-5])


def foam(holes, mat):
    """One sheet with soft edges and a cut-out for each thing."""
    cu = bpy.data.curves.new("foam", "CURVE")
    cu.dimensions, cu.fill_mode, cu.extrude, cu.bevel_depth, cu.bevel_resolution = "2D", "BOTH", 0.3, 0.07, 4
    for pts in [[(-60, -40), (60, -40), (60, 40), (-60, 40)], *holes]:
        s = cu.splines.new("POLY")
        s.points.add(len(pts) - 1)
        for p, q in zip(s.points, pts):
            p.co = (*q, 0, 1)
        s.use_cyclic_u = True
    o = bpy.data.objects.new("foam", cu)
    bpy.context.scene.collection.objects.link(o)
    o.location.z = 0.37
    cu.materials.append(mat)
    return o


def plain(name, hexa):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value, b.inputs["Roughness"].default_value = c.lin(hexa), 0.95
    b.inputs["Specular IOR Level"].default_value = 0.1
    return m


scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.samples = 24 if DRAFT else 64
scene.cycles.use_denoising = True
scene.view_settings.view_transform = "Standard"
world = bpy.data.worlds.new("w")
world.use_nodes = True
sky = world.node_tree.nodes["Background"]
scene.world = world
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
sun.data.angle, sun.rotation_euler = 0.12, (math.radians(-38), math.radians(-34), 0)
scene.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
cam.data.type, cam.data.clip_end = "ORTHO", 100
scene.collection.objects.link(cam)
scene.camera = cam

things, holes = {}, []
for name, (build, x, y, turn, size) in THINGS.items():
    o = build()
    o.name = name
    first, last = corners(o)
    mid, low = (first + last) / 2, first.z
    o.data.transform(Matrix.Translation((x, y, 0)) @ Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Scale(size, 4) @ Matrix.Translation((-mid.x, -mid.y, -low)))
    things[name] = o
    hole = shadow_shape(o).buffer(0.42).buffer(-0.22)
    for g in getattr(hole, "geoms", [hole]):
        holes.append(list(g.simplify(0.01).exterior.coords)[:-1])

OUT.mkdir(parents=True, exist_ok=True)


def shoot(path, middle, wide, w, h, clear=False):
    # a little from the front, so the things have height
    tilt = math.radians(12)
    cam.data.ortho_scale = wide
    cam.rotation_euler = (tilt, 0, 0)
    cam.location = Vector((middle[0], middle[1], 0)) + Vector((0, -math.sin(tilt), math.cos(tilt))) * 40
    scene.render.film_transparent = clear
    scene.render.image_settings.color_mode = "RGBA" if clear else "RGB"
    k = 50 if DRAFT else 100
    scene.render.resolution_x, scene.render.resolution_y, scene.render.resolution_percentage = w, h, k
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)


# the tray, once white and once dark
for look, sheet, ground, sunny, soft in (("light", "#F6F8FA", "#CDD4DE", 1.95, 0.52), ("dark", "#1A2029", "#0B0F14", 2.6, 0.75)):
    f = foam(holes, plain("foam-" + look, sheet))
    g = flat(0, 0, 120, 80, -0.4, 0, plain("ground-" + look, ground), 0)
    sun.data.energy, sky.inputs[1].default_value = sunny, soft
    sky.inputs[0].default_value = (1, 1, 1, 1)
    shoot(OUT / f"tray-{look}.png", (-0.6, -0.05), 20, 3200, 1280)
    bpy.data.objects.remove(f)
    bpy.data.objects.remove(g)

# each thing alone, without background
sun.data.energy, sky.inputs[1].default_value = 2.3, 0.75
for name, o in things.items():
    for other in things.values():
        other.hide_render = other is not o
    first, last = corners(o)
    mid, dim = (first + last) / 2, last - first
    shoot(OUT / f"{name}.png", (mid.x, mid.y + 0.05), max(dim.x, dim.y) * 1.14, 480, 480, clear=True)
print("done", OUT)
