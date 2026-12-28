# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Reads an exported .glb back and counts: triangles, open edges, colors, UVs, size and place of every part. No Blender needed."""
from __future__ import annotations

import json
import struct
from collections import Counter
from pathlib import Path

MOST = 20000  # Roblox refuses a mesh with more triangles
KINDS = {5120: ("b", 1, 127), 5121: ("B", 1, 255), 5122: ("h", 2, 32767), 5123: ("H", 2, 65535), 5125: ("I", 4, 1), 5126: ("f", 4, 1)}
WIDE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def load(path: Path) -> tuple[dict, bytes]:
    data = path.read_bytes()
    if data[:4] != b"glTF" or len(data) < 20:
        raise ValueError(f"{path.name} is not a .glb file")
    doc, body, at = {}, b"", 12
    while at + 8 <= len(data):
        size, kind = struct.unpack_from("<I4s", data, at)
        chunk = data[at + 8:at + 8 + size]
        if kind == b"JSON":
            doc = json.loads(chunk)
        elif kind == b"BIN\0" and not body:
            body = chunk
        at += 8 + size
    return doc, body


def numbers(doc: dict, body: bytes, index: int) -> list[tuple]:
    a = doc["accessors"][index]
    if "sparse" in a or "bufferView" not in a:
        raise ValueError("packed in a way this reader doesn't know (sparse or compressed), export without compression")
    view = doc["bufferViews"][a["bufferView"]]
    letter, size, full = KINDS[a["componentType"]]
    wide = WIDE[a["type"]]
    step = view.get("byteStride") or size * wide
    start = view.get("byteOffset", 0) + a.get("byteOffset", 0)
    if start + step * (a["count"] - 1) + size * wide > len(body):
        raise ValueError("the file ends too early, export it again")
    rows = [struct.unpack_from(f"<{wide}{letter}", body, start + i * step) for i in range(a["count"])]
    return [tuple(x / full for x in r) for r in rows] if a.get("normalized") else rows


def matrix(node: dict) -> list[list[float]]:
    if "matrix" in node:
        m = node["matrix"]
        return [[m[c * 4 + r] for c in range(4)] for r in range(4)]
    x, y, z, w = node.get("rotation", (0, 0, 0, 1))
    s, t = node.get("scale", (1, 1, 1)), node.get("translation", (0, 0, 0))
    turn = [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
            [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
            [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]
    return [[turn[r][c] * s[c] for c in range(3)] + [t[r]] for r in range(3)] + [[0, 0, 0, 1]]


def times(a: list[list[float]], b: list[list[float]]) -> list[list[float]]:
    return [[sum(a[r][k] * b[k][c] for k in range(4)) for c in range(4)] for r in range(4)]


def open_edges(points: list[tuple], tris: list[tuple[int, int, int]]) -> int:
    """Edges with a face on one side only. Points on the same place count as one, exports split them at hard edges and seams."""
    big = max((abs(x) for p in points for x in p), default=1) or 1
    grid = big * 1e-5
    same: dict[tuple, int] = {}
    ids = [same.setdefault(tuple(round(x / grid) for x in p), len(same)) for p in points]
    count: Counter = Counter()
    for t in tris:
        a, b, c = (ids[i] for i in t)
        if a != b and b != c and a != c:
            count.update((min(e), max(e)) for e in ((a, b), (b, c), (c, a)))
    return sum(1 for n in count.values() if n == 1)


def _box(points) -> tuple[list[float], list[float]]:
    return [min(p[k] for p in points) for k in range(3)], [max(p[k] for p in points) for k in range(3)]


def _meet(a, b, gap: float) -> bool:
    return all(a[0][k] <= b[1][k] + gap and b[0][k] <= a[1][k] + gap for k in range(3))


def _inside(p, tris) -> bool:
    """Shoots a ray along x and counts the walls."""
    hits = 0
    y, z = p[1] + 1.3e-6, p[2] + 1.7e-6
    for a, b, c in tris:
        area = (b[1] - a[1]) * (c[2] - a[2]) - (c[1] - a[1]) * (b[2] - a[2])
        if not area:
            continue
        u = ((y - a[1]) * (c[2] - a[2]) - (c[1] - a[1]) * (z - a[2])) / area
        v = ((b[1] - a[1]) * (z - a[2]) - (y - a[1]) * (b[2] - a[2])) / area
        if u >= 0 and v >= 0 and u + v <= 1 and a[0] + u * (b[0] - a[0]) + v * (c[0] - a[0]) > p[0]:
            hits += 1
    return hits % 2 == 1


def loose(tris: list[tuple], names: list[str]) -> list[dict]:
    """tris = three points each, names = the part of each. Pieces that touch nothing of the rest, seen as one model.
    Compares the boxes around single triangles, so it can miss a very small gap, but what it names really hangs in the air."""
    if not tris:
        return []
    low, high = _box([p for t in tris for p in t])
    size = max(high[k] - low[k] for k in range(3)) or 1
    grid, gap = size * 1e-5, size * 0.002
    root: list[int] = []

    def top(i: int) -> int:
        while root[i] != i:
            root[i] = root[root[i]]
            i = root[i]
        return i

    ids: dict[tuple, int] = {}
    corner = []
    for t in tris:
        three = []
        for p in t:
            key = tuple(round(x / grid) for x in p)
            if key not in ids:
                ids[key] = len(root)
                root.append(len(root))
            three.append(ids[key])
        root[top(three[1])] = top(three[0])
        root[top(three[2])] = top(three[0])
        corner.append(three[0])
    pieces: dict[int, list[int]] = {}
    for i, c in enumerate(corner):
        pieces.setdefault(top(c), []).append(i)
    groups = list(pieces.values())
    boxes = [_box(t) for t in tris]
    around = [_box([p for i in g for p in tris[i]]) for g in groups]
    root[:] = range(len(groups))
    for a in range(len(groups)):
        for b in range(a + 1, len(groups)):
            if top(a) == top(b) or not _meet(around[a], around[b], gap):
                continue
            near_a = [boxes[i] for i in groups[a] if _meet(boxes[i], around[b], gap)]
            near_b = sorted((boxes[i] for i in groups[b] if _meet(boxes[i], around[a], gap)), key=lambda x: x[0][0])
            touch = False
            for x in near_a:
                for y in near_b:
                    if y[0][0] > x[1][0] + gap:
                        break
                    if _meet(x, y, gap):
                        touch = True
                        break
                if touch:
                    break
            touch = touch or _inside(tris[groups[a][0]][0], [tris[i] for i in groups[b]]) or _inside(tris[groups[b][0]][0], [tris[i] for i in groups[a]])
            if touch:
                root[top(b)] = top(a)
    crowds: dict[int, list[int]] = {}
    for i in range(len(groups)):
        crowds.setdefault(top(i), []).extend(groups[i])
    out = []
    for g in sorted(crowds.values(), key=len, reverse=True)[1:]:
        lo, hi = _box([p for i in g for p in tris[i]])
        out.append({"parts": sorted({names[i] for i in g}), "triangles": len(g), "middle": [round((lo[k] + hi[k]) / 2, 3) for k in range(3)]})
    return out


def read(path: Path, whole: list | None = None) -> list[dict]:
    """One row per part, biggest first. whole gets (three points, name of the part) for every triangle."""
    doc, body = load(path)
    nodes, rows = doc.get("nodes", []), []
    children = {c for n in nodes for c in n.get("children", [])}
    todo = [(i, matrix(n)) for i, n in enumerate(nodes) if i not in children]
    while todo:
        i, m = todo.pop()
        node = nodes[i]
        todo += [(c, times(m, matrix(nodes[c]))) for c in node.get("children", [])]
        if "mesh" not in node:
            continue
        points, tris, uvs, colored, pieces = [], [], [], 0, doc["meshes"][node["mesh"]]["primitives"]
        for p in pieces:
            if p.get("mode", 4) != 4:
                continue
            here, first = numbers(doc, body, p["attributes"]["POSITION"]), len(points)
            points += here
            order = [x[0] for x in numbers(doc, body, p["indices"])] if "indices" in p else list(range(len(here)))
            tris += [tuple(first + x for x in order[k:k + 3]) for k in range(0, len(order) - 2, 3)]
            if "TEXCOORD_0" in p["attributes"]:
                uvs += numbers(doc, body, p["attributes"]["TEXCOORD_0"])
            colored += "COLOR_0" in p["attributes"]
        if not points:
            continue
        world = [[sum(m[r][k] * q[k] for k in range(3)) + m[r][3] for q in points] for r in range(3)]
        if whole is not None:
            name = node.get("name", f"part {i}")
            whole += [(tuple(tuple(world[r][q] for r in range(3)) for q in t), name) for t in tris]
        rows.append({
            "name": node.get("name", f"part {i}"), "triangles": len(tris), "open": open_edges(points, tris), "pieces": len(pieces),
            "size": [round(max(w) - min(w), 3) for w in world], "middle": [round((max(w) + min(w)) / 2, 3) for w in world],
            "colors": colored == len(pieces), "some_colors": bool(colored),
            "uv": [round(min(x for u in uvs for x in u), 4), round(max(x for u in uvs for x in u), 4)] if uvs else None,
        })
    return sorted(rows, key=lambda r: -r["triangles"])
