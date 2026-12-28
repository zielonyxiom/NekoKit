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


def read(path: Path) -> list[dict]:
    """One row per part, biggest first."""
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
        rows.append({
            "name": node.get("name", f"part {i}"), "triangles": len(tris), "open": open_edges(points, tris), "pieces": len(pieces),
            "size": [round(max(w) - min(w), 3) for w in world], "middle": [round((max(w) + min(w)) / 2, 3) for w in world],
            "colors": colored == len(pieces), "some_colors": bool(colored),
            "uv": [round(min(x for u in uvs for x in u), 4), round(max(x for u in uvs for x in u), 4)] if uvs else None,
        })
    return sorted(rows, key=lambda r: -r["triangles"])
