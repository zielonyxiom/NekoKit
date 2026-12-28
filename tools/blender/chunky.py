# ~ nekokit ~
#    /\_/\     _n__n_
#   ( ^.^ )   |      |   @Zielonyziomek
#   /  _  \o--|______|   NekoKit
#  (__/ \__)             github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""
chunky.py: build chunky low-poly game models in Blender from code, look at them from every side, bake and export them.

Install once:   python -m pip install bpy        (Blender as a Python module; it needs the exact Python version bpy asks for)
or run inside Blender:   blender -b --python my_model.py

Units: 1 = 1 stud. Z is up. The front of the model looks along +X. The model stands on z = 0.
Style knobs are arguments, not laws: chamfer, sides and noise decide whether it reads blocky, chunky or smooth.
See example_axe.py for a full model.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

MATS: dict[str, bpy.types.Material] = {}


def reset() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MATS.clear()


def lin(hexa: str) -> tuple[float, float, float, float]:
    """'#RRGGBB' (what you see) -> the linear color Blender works with."""
    h = hexa.lstrip("#")
    rgb = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb) + (1.0,)


def paint(name: str, hexa: str, grain: tuple[float, float, float] | None = None, vary: float = 0.03, glow: float = 0) -> bpy.types.Material:
    """Flat color. grain = stretched streaks for wood only, small number along the fibre, e.g. (3.4, 3.4, 0.3)."""
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nodes, links = m.node_tree.nodes, m.node_tree.links
    bsdf = nodes["Principled BSDF"]
    color = lin(hexa)
    m.diffuse_color = color
    bsdf.inputs["Roughness"].default_value = 0.85
    bsdf.inputs["Base Color"].default_value = color
    if glow:
        bsdf.inputs["Emission Color"].default_value = color
        bsdf.inputs["Emission Strength"].default_value = glow
    elif vary or grain:
        amount = max(vary, 0.28) if grain else vary
        coord, mapping = nodes.new("ShaderNodeTexCoord"), nodes.new("ShaderNodeMapping")
        noise, ramp = nodes.new("ShaderNodeTexNoise"), nodes.new("ShaderNodeValToRGB")
        mapping.inputs["Scale"].default_value = grain or (1, 1, 1)
        noise.inputs["Scale"].default_value = 1.5 if grain else 5
        ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[1].position = 0.4, 0.6
        ramp.color_ramp.elements[0].color = tuple(c * (1 - amount) for c in color[:3]) + (1,)
        ramp.color_ramp.elements[1].color = color
        links.new(coord.outputs["Object"], mapping.inputs[0])
        links.new(mapping.outputs[0], noise.inputs["Vector"])
        links.new(noise.outputs[0], ramp.inputs[0])
        links.new(ramp.outputs[0], bsdf.inputs["Base Color"])
    MATS[name] = m
    return m


def picture(name: str, path: str | Path, studs: float = 4, gloss: float = 0.8, glow: float = 0.2) -> bpy.types.Material:
    """A picture laid on from the side (x, z), for example from `gamekit swirl`. studs = how much of the model one picture covers.
    gloss and glow only show in the preview. In Studio the shine comes from the material or a SurfaceAppearance."""
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nodes, links = m.node_tree.nodes, m.node_tree.links
    bsdf, tex = nodes["Principled BSDF"], nodes.new("ShaderNodeTexImage")
    coord, mapping = nodes.new("ShaderNodeTexCoord"), nodes.new("ShaderNodeMapping")
    tex.image = bpy.data.images.load(str(Path(path).resolve()))
    mapping.inputs["Rotation"].default_value = (math.pi / 2, 0, 0)
    mapping.inputs["Scale"].default_value = (1 / studs,) * 3
    links.new(coord.outputs["Object"], mapping.inputs[0])
    links.new(mapping.outputs[0], tex.inputs[0])
    links.new(tex.outputs[0], bsdf.inputs["Base Color"])
    links.new(tex.outputs[0], bsdf.inputs["Emission Color"])
    bsdf.inputs["Emission Strength"].default_value = glow
    bsdf.inputs["Metallic"].default_value = 0.35
    bsdf.inputs["Roughness"].default_value = 1 - gloss
    MATS[name] = m
    return m


def _mesh(name: str, verts, faces, mat) -> bpy.types.Object:
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    me.update()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    if mat:
        me.materials.append(mat)
    for p in me.polygons:
        p.use_smooth = False
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    o.select_set(False)
    return o


def loft(name: str, rings: list[list[Vector]], mat) -> bpy.types.Object:
    """Skin over rings with the same number of points, closed at both ends. The base of every shape here."""
    k = len(rings[0])
    if any(len(r) != k for r in rings):
        raise ValueError(f"{name}: every ring needs the same number of points")
    verts = [v for r in rings for v in r]
    faces = [tuple(range(k - 1, -1, -1)), tuple(range((len(rings) - 1) * k, len(rings) * k))]
    for a in range(len(rings) - 1):
        for i in range(k):
            j = (i + 1) % k
            faces.append((a * k + i, a * k + j, (a + 1) * k + j, (a + 1) * k + i))
    return _mesh(name, verts, faces, mat)


def box(name: str, center, size, mat, chamfer: float = 0.08, rot: tuple[str, float] | None = None) -> bpy.types.Object:
    """Block with one flat chamfer on every edge. chamfer 0 = sharp. rot = ('X'|'Y'|'Z', radians)."""
    x, y, z = (s / 2 for s in size)
    verts = [(sx * x, sy * y, sz * z) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
    faces = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    o = _mesh(name, verts, faces, mat)
    c = min(chamfer, min(size) * 0.4)
    if c > 0:
        mod = o.modifiers.new("chamfer", "BEVEL")
        mod.width, mod.segments, mod.limit_method = c, 1, "NONE"
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.modifier_apply(modifier=mod.name)
        o.select_set(False)
    m = Matrix.Translation(Vector(center))
    if rot:
        m = m @ Matrix.Rotation(rot[1], 4, rot[0])
    o.data.transform(m)
    return o


def turned(name: str, base, axis, profile: list[tuple[float, float]], mat, sides: int = 8) -> bpy.types.Object:
    """Round things from few sides: profile = [(radius, height along the axis), ...]. sides 6-8 chunky, 12-16 smoother."""
    q = Vector((0, 0, 1)).rotation_difference(Vector(axis).normalized())
    rings = [[Vector(base) + q @ Vector((math.cos((i + .5) * 2 * math.pi / sides) * r, math.sin((i + .5) * 2 * math.pi / sides) * r, h))
              for i in range(sides)] for r, h in profile]
    return loft(name, rings, mat)


def plate(name: str, outline: list[tuple[float, float]], y0: float, y1: float, mat, chamfer: float = 0.1) -> bpy.types.Object:
    """A drawn outline (x, z) with thickness from y0 to y1 and chamfered rims: blades, signs, fenders. Keep it convex or nearly so."""
    c = sum((Vector((x, 0, z)) for x, z in outline), Vector()) / len(outline)
    s = 1 if y1 > y0 else -1

    def ring(y, inset):
        return [Vector((x, y, z)) + (c - Vector((x, 0, z))).normalized() * inset for x, z in outline]
    return loft(name, [ring(y0, chamfer), ring(y0 + s * chamfer, 0), ring(y1 - s * chamfer, 0), ring(y1, chamfer)], mat)


def join(name: str, parts: list[bpy.types.Object]) -> bpy.types.Object:
    small = sorted(((p.name, triangles(p), open_edges(p), inside_seen(p) if open_edges(p) else 0) for p in parts), key=lambda x: -x[1])
    bpy.ops.object.select_all(action="DESELECT")
    for p in parts:
        p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    o = parts[0]
    o.name = o.data.name = name
    o["parts"] = json.dumps(small)
    return o


def triangles(o: bpy.types.Object) -> int:
    o.data.calc_loop_triangles()
    return len(o.data.loop_triangles)


def open_edges(o: bpy.types.Object) -> int:
    """Edges with a face on one side only: a face is missing there. A picture from the front hides that."""
    count: dict = {}
    for p in o.data.polygons:
        for e in p.edge_keys:
            count[e] = count.get(e, 0) + 1
    return sum(1 for n in count.values() if n == 1)


def inside_seen(o: bpy.types.Object, directions: int = 40, rays: int = 90) -> int:
    """Looks at a part alone from many sides and counts how often it sees the inside of a face through a hole. 0 = nobody can see it."""
    from mathutils.bvhtree import BVHTree
    me = o.data
    tree = BVHTree.FromPolygons([v.co for v in me.vertices], [tuple(p.vertices) for p in me.polygons])
    mid = sum((Vector(c) for c in o.bound_box), Vector()) / 8
    far = max((v.co - mid).length for v in me.vertices)
    seen = 0
    for i in range(directions):
        z = 1 - (2 * i + 1) / directions
        r, turn = math.sqrt(1 - z * z), i * math.pi * (3 - math.sqrt(5))
        look = -Vector((r * math.cos(turn), r * math.sin(turn), z))
        side = look.orthogonal().normalized()
        up = look.cross(side)
        for a in range(rays):
            for b in range(rays):
                start = mid - look * far * 2 + side * far * ((2 * a + 1) / rays - 1) + up * far * ((2 * b + 1) / rays - 1)
                hit, normal, _, _ = tree.ray_cast(start, look)
                seen += hit is not None and normal.dot(look) > 1e-4
    return seen


def check(o: bpy.types.Object, budget: int = 5000) -> dict:
    """Numbers instead of a feeling: triangles (also of the biggest parts), missing faces, size, does it stand on the ground."""
    low = min((o.matrix_world @ v.co).z for v in o.data.vertices)
    info = {"name": o.name, "triangles": triangles(o), "size": [round(x, 2) for x in o.dimensions], "lowest_z": round(low, 3), "problems": []}
    parts = json.loads(o.get("parts", "[]"))
    info["biggest_parts"] = {f"{i + 1} {n}": t for i, (n, t, *_) in enumerate(parts[:4])}
    if not parts and open_edges(o):
        parts = [(o.name, 0, open_edges(o), inside_seen(o))]
    holes = [f"{n} ({k}, {'the inside can be seen' if seen else 'the inside was not seen from 40 sides'})" for n, _, k, seen in parts if k]
    if holes:
        info["problems"].append(f"open edges, faces are missing: {', '.join(holes)}")
    if info["triangles"] > budget:
        info["problems"].append(f"over the budget of {budget} triangles")
    if info["triangles"] > 20000:
        info["problems"].append("over 20,000 triangles, Roblox refuses the mesh")
    if abs(low) > 0.05:
        info["problems"].append("does not stand on z = 0")
    return info


def turnaround(o: bpy.types.Object, out: str | Path, size: int = 480, samples: int = 24) -> Path:
    """Front, right, back, left, three-quarter and top in one picture. Look at it before you call a model done."""
    out = Path(out).resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = samples
    scene.cycles.use_denoising = False
    scene.view_settings.view_transform = "Standard"
    scene.render.resolution_x, scene.render.resolution_y = size * 3, size * 2
    world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = lin("#CFE0EA")
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.8
    scene.world = world
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy, sun.rotation_euler = 3, (0.75, 0.15, 0.7)
    scene.collection.objects.link(sun)
    corners = [o.matrix_world @ Vector(c) for c in o.bound_box]
    mid = sum(corners, Vector()) / 8
    step = max((c - mid).length for c in corners) * 2.15
    up = Matrix.Translation(-mid)
    copies = []
    # the camera looks along +Y; the copy is turned so the named side faces it
    views = [("front", (0, 0, -math.pi / 2)), ("right", (0, 0, 0)), ("back", (0, 0, math.pi / 2)),
             ("left", (0, 0, math.pi)), ("threequarter", (0.45, 0, -math.pi / 4)), ("top", (math.pi / 2, 0, -math.pi / 2))]
    from mathutils import Euler
    for i, (_, turn) in enumerate(views):
        c = o.copy()
        scene.collection.objects.link(c)
        c.matrix_world = Matrix.Translation(((i % 3 - 1) * step, 0, (0.5 - i // 3) * step)) @ Euler(turn).to_matrix().to_4x4() @ up @ o.matrix_world
        copies.append(c)
    o.hide_render = True
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.type, cam.data.ortho_scale = "ORTHO", step * 3
    cam.location, cam.rotation_euler = (0, -step * 6, 0), (math.pi / 2, 0, 0)
    cam.data.clip_end = step * 20
    scene.collection.objects.link(cam)
    scene.camera = cam
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = str(out)
    bpy.ops.render.render(write_still=True)
    o.hide_render = False
    for x in [*copies, cam, sun]:
        bpy.data.objects.remove(x)
    return out


def bake(o: bpy.types.Object, out: str | Path, size: int = 1024) -> Path:
    """All paints (and wood grain) into one color picture, so the model arrives in Studio as one mesh with one texture."""
    out = Path(out).resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 4
    scene.render.bake.margin = 6
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.0015)
    bpy.ops.object.mode_set(mode="OBJECT")
    image = bpy.data.images.new(o.name + "_color", size, size)
    for m in o.data.materials:
        nodes, links = m.node_tree.nodes, m.node_tree.links
        bsdf, end = nodes["Principled BSDF"], nodes["Material Output"]
        emit = nodes.new("ShaderNodeEmission")
        source = bsdf.inputs["Base Color"]
        if source.links:
            links.new(source.links[0].from_socket, emit.inputs[0])
        else:
            emit.inputs[0].default_value = source.default_value
        links.new(emit.outputs[0], end.inputs[0])
        tex = nodes.new("ShaderNodeTexImage")
        tex.image = image
        nodes.active = tex
    bpy.ops.object.bake(type="EMIT")
    image.filepath_raw, image.file_format = str(out), "PNG"
    image.save()
    done = bpy.data.materials.new(o.name + "_baked")
    done.use_nodes = True
    tex = done.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = image
    bsdf = done.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.85
    done.node_tree.links.new(tex.outputs[0], bsdf.inputs["Base Color"])
    for p in o.data.polygons:
        p.material_index = 0
    o.data.materials.clear()
    o.data.materials.append(done)
    return out


def export(o: bpy.types.Object, folder: str | Path) -> list[Path]:
    """GLB and FBX. Import with Studio's 3D Importer. Uploading needs the owner's yes."""
    import addon_utils
    for a in ("io_scene_fbx", "io_scene_gltf2"):
        addon_utils.enable(a)
    folder = Path(folder).resolve()
    folder.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    glb, fbx = folder / f"{o.name}.glb", folder / f"{o.name}.fbx"
    bpy.ops.export_scene.gltf(filepath=str(glb), use_selection=True, export_format="GLB")
    bpy.ops.export_scene.fbx(filepath=str(fbx), use_selection=True, object_types={"MESH"}, path_mode="COPY", embed_textures=True)
    return [glb, fbx]


def deliver(o: bpy.types.Object, folder: str | Path, budget: int = 5000, texture: int = 1024) -> dict:
    """check -> turnaround -> bake -> export, plus card.json with the numbers."""
    folder = Path(folder)
    info = check(o, budget)
    info["picture"] = turnaround(o, folder / "turnaround.png").name
    info["texture"] = bake(o, folder / f"{o.name}_color.png", texture).name
    info["files"] = [p.name for p in export(o, folder)]
    (folder / "card.json").write_text(json.dumps(info, indent=2))
    return info
