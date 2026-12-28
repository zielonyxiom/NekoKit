# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Many pictures in one upload: puts PNGs as textures on small named planes in .glb files. Studio reads one picture id per plane."""
from __future__ import annotations

import json
import struct
from pathlib import Path

PLANE = struct.pack("<12f", 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0) + struct.pack("<8f", 0, 1, 1, 1, 1, 0, 0, 0) + struct.pack("<6H", 0, 1, 2, 0, 2, 3)

READ = r"""-- in Studio, in Edit. IDS = the asset ids of the uploaded models. Prints a table for your Config
local IDS, out, seen = { 0 }, {}, {}
for _, id in IDS do
	local model = game:GetService("InsertService"):LoadAsset(id)
	for _, part in model:GetDescendants() do
		if part:IsA("MeshPart") then
			local picture = part.TextureID
			if picture == "" or seen[picture] then warn("missing or double:", part.Name, picture) end
			seen[picture] = true
			table.insert(out, `\t["{part.Name}"] = "{picture}",`)
		end
	end
	model:Destroy()
end
table.sort(out)
print(`{#out} pictures\n` .. table.concat(out, "\n"))"""


def size_of(png: bytes, name: str) -> tuple[int, int]:
    if png[:8] != b"\x89PNG\r\n\x1a\n" or png[12:16] != b"IHDR":
        raise ValueError(f"{name} is not a PNG")
    return struct.unpack(">II", png[16:24])


def one(pictures: list[Path]) -> bytes:
    body, views = bytearray(PLANE), [(0, 48), (48, 32), (80, 12)]
    for p in pictures:
        body += b"\0" * (-len(body) % 4)
        data = p.read_bytes()
        views.append((len(body), len(data)))
        body += data
    body += b"\0" * (-len(body) % 4)
    many = range(len(pictures))
    doc = {
        "asset": {"version": "2.0", "generator": "gamekit"}, "scene": 0, "scenes": [{"nodes": list(many)}],
        "nodes": [{"name": p.stem, "mesh": i, "translation": [i % 8 * 1.2, i // 8 * 1.2, 0]} for i, p in enumerate(pictures)],
        "meshes": [{"name": p.stem, "primitives": [{"attributes": {"POSITION": 0, "TEXCOORD_0": 1}, "indices": 2, "material": i}]} for i, p in enumerate(pictures)],
        "materials": [{"name": p.stem, "alphaMode": "BLEND", "pbrMetallicRoughness": {"baseColorTexture": {"index": i}, "metallicFactor": 0}} for i, p in enumerate(pictures)],
        "textures": [{"source": i} for i in many], "images": [{"name": p.stem, "bufferView": 3 + i, "mimeType": "image/png"} for i, p in enumerate(pictures)],
        "accessors": [{"bufferView": 0, "componentType": 5126, "count": 4, "type": "VEC3", "min": [0, 0, 0], "max": [1, 1, 0]},
                      {"bufferView": 1, "componentType": 5126, "count": 4, "type": "VEC2"}, {"bufferView": 2, "componentType": 5123, "count": 6, "type": "SCALAR"}],
        "bufferViews": [{"buffer": 0, "byteOffset": a, "byteLength": n} for a, n in views], "buffers": [{"byteLength": len(body)}],
    }
    text = json.dumps(doc, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    return (struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(body)) + struct.pack("<I4s", len(text), b"JSON") + text
            + struct.pack("<I4s", len(body), b"BIN\0") + bytes(body))


def bundle(folder: Path, out: Path, most: int = 35, megabytes: float = 19) -> dict:
    """out gets a number per file: icons_1.glb, icons_2.glb. Roblox takes 20 MB at most."""
    pictures = sorted(folder.rglob("*.png"))
    if not pictures:
        raise ValueError(f"no .png in {folder}")
    names: dict[str, Path] = {}
    notes = []
    for p in pictures:
        if p.stem in names:
            raise ValueError(f"two pictures are called {p.stem}: {names[p.stem]} and {p}. The name is how you find the id again")
        names[p.stem] = p
        wide, high = size_of(p.read_bytes(), p.name)
        if max(wide, high) > 1024:
            notes.append(f"{p.name} is {wide} x {high}, make it 1024 or smaller")
    groups: list[list[Path]] = [[]]
    weight = 0
    for p in pictures:
        size = p.stat().st_size
        if size > megabytes * 1e6:
            raise ValueError(f"{p.name} alone is too big for one upload")
        if groups[-1] and (len(groups[-1]) >= most or weight + size > megabytes * 1e6):
            groups.append([])
            weight = 0
        groups[-1].append(p)
        weight += size
    out.parent.mkdir(parents=True, exist_ok=True)
    files = []
    for i, g in enumerate(groups, 1):
        to = out.with_name(f"{out.stem}_{i}.glb")
        to.write_bytes(one(g))
        files.append({"file": str(to), "pictures": len(g)})
    read = out.with_name(f"{out.stem}_read.luau")
    read.write_text(READ + "\n", encoding="utf-8")
    return {"files": files, "read": str(read), "pictures": len(pictures), "notes": notes}
