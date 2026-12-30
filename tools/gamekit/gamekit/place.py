# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit place: opens a saved Roblox file (.rbxl .rbxm .rbxlx .rbxmx) without Studio. It only reads, the file is never changed.

What is in it, all scripts as files, what got lost since an older save, and code that hides in free models."""
from __future__ import annotations

import difflib
import hashlib
import re
import struct
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

from .unpack import MAGIC, lz4, zstd

HEAD = b"<roblox!\x89\xff\r\n\x1a\n"
SCRIPTS = {"Script": ".server.luau", "LocalScript": ".client.luau", "ModuleScript": ".luau"}
PARTS = {"Part", "MeshPart", "UnionOperation", "NegateOperation", "IntersectOperation", "WedgePart", "CornerWedgePart", "TrussPart", "SpawnLocation", "Seat", "VehicleSeat",
         "SkateboardPlatform", "FlagStand"}
WANTED = {"Name", "Source", "Disabled", "Enabled", "RunContext"}
LIST = "SCRIPTS.txt"


@dataclass
class Thing:
    cls: str
    name: str = ""
    above: Thing | None = None
    inside: list[Thing] = field(default_factory=list)
    source: str = ""
    off: bool = False
    context: int = 0

    def path(self) -> str:
        names, at = [], self
        while at and at.cls != "DataModel":
            names.append(at.name)
            at = at.above
        return ".".join(reversed(names))

    def service(self) -> str:
        at = self
        while at.above and at.above.cls != "DataModel":
            at = at.above
        return at.name

    def walk(self):
        todo = list(reversed(self.inside))
        while todo:
            at = todo.pop()
            yield at
            todo += reversed(at.inside)


def read(file: Path) -> Thing:
    data = file.read_bytes()
    try:
        if data.startswith(HEAD):
            return _binary(data)
        if data.lstrip()[:7] == b"<roblox":
            return _xml(data)
    except (struct.error, IndexError, KeyError, UnicodeDecodeError, SyntaxError) as e:
        raise ValueError(f"the file is damaged or cut off ({type(e).__name__}). Save it again in Studio: File, Save to File") from e
    raise ValueError("not a Roblox file. In Studio: File, Save to File")


def _ints(data: bytes, at: int, n: int) -> list[int]:
    """n numbers, stored as differences, their bytes sorted into four rows"""
    if len(data) < at + n * 4:
        raise IndexError
    a, b, c, d = (data[at + n * i:at + n * (i + 1)] for i in range(4))
    out, now = [], 0
    for w, x, y, z in zip(a, b, c, d):
        v = w << 24 | x << 16 | y << 8 | z
        now += v >> 1 ^ -(v & 1)
        out.append(now)
    return out


def _binary(data: bytes) -> Thing:
    things: dict[int, Thing] = {}
    kinds: dict[int, list[Thing]] = {}
    top = Thing("DataModel")
    at, whole = 32, False
    while at + 16 <= len(data):
        name = data[at:at + 4]
        packed, size, _ = struct.unpack_from("<III", data, at + 4)
        at += 16
        body = data[at:at + (packed or size)]
        at += packed or size
        if name == b"END\0":
            whole = True
            break
        if name not in (b"INST", b"PROP", b"PRNT"):
            continue
        if packed:
            body = zstd(body, size) if body[:4] == MAGIC else lz4(body, size)
        if name == b"INST":
            kind, n = struct.unpack_from("<II", body)
            cls = body[8:8 + n].decode()
            count = struct.unpack_from("<I", body, 9 + n)[0]
            row = kinds[kind] = [Thing(cls, cls) for _ in range(count)]
            things.update(zip(_ints(body, 13 + n, count), row))
        elif name == b"PROP":
            kind, n = struct.unpack_from("<II", body)
            _values(kinds[kind], body[8:8 + n].decode(), body[8 + n], body[9 + n:])
        else:
            count = struct.unpack_from("<I", body, 1)[0]
            for me, up in zip(_ints(body, 5, count), _ints(body, 5 + count * 4, count)):
                thing = things[me]
                thing.above = things.get(up, top)
                thing.above.inside.append(thing)
    if not whole:
        raise ValueError("the file is cut off, its end is missing. Take an older copy")
    return top


def _values(row: list[Thing], prop: str, kind: int, data: bytes) -> None:
    if prop not in WANTED:
        return
    n = len(row)
    if kind == 1 and prop in ("Name", "Source"):
        at = 0
        for thing in row:
            long = struct.unpack_from("<I", data, at)[0]
            text = data[at + 4:at + 4 + long].decode("utf-8", "replace")
            at += 4 + long
            _set(thing, prop, text)
    elif kind == 2:
        for thing, value in zip(row, data):
            _set(thing, prop, bool(value))
    elif kind == 0x12 and prop == "RunContext":
        for i, thing in enumerate(row):
            thing.context = data[n * 3 + i]


def _set(thing: Thing, prop: str, value) -> None:
    if prop == "Name":
        # a name can carry marks that would mess up the terminal
        thing.name = re.sub(r"[\x00-\x1f\x7f-\x9f\u200b-\u200f\u202a-\u202e\u2066-\u2069]", "?", value)[:120]
    elif prop == "Source":
        thing.source = value.replace("\r\n", "\n")
    elif prop == "Disabled":
        thing.off = thing.off or value
    elif prop == "Enabled" and thing.cls in SCRIPTS:
        thing.off = thing.off or not value


def _xml(data: bytes) -> Thing:
    import xml.etree.ElementTree as ET
    top = Thing("DataModel")
    todo = [(top, item) for item in ET.fromstring(data).findall("Item")]
    while todo:
        above, item = todo.pop(0)
        cls = item.get("class", "")
        thing = Thing(cls, cls, above)
        above.inside.append(thing)
        for p in item.find("Properties") if item.find("Properties") is not None else ():
            prop, text = p.get("name"), p.text or ""
            if prop == "RunContext":
                thing.context = int(text or 0)
            elif prop in WANTED:
                _set(thing, prop, text == "true" if p.tag == "bool" else text)
        todo += [(thing, i) for i in item.findall("Item")]
    return top


def scripts(top: Thing) -> list[Thing]:
    return [t for t in top.walk() if t.cls in SCRIPTS]


def lines(text: str) -> int:
    return text.rstrip("\n").count("\n") + 1 if text.strip() else 0


# what is in it -------------------------------------------------------------------------------------------------------
def overview(top: Thing) -> dict:
    places = []
    for service in top.inside:
        inner = Counter("script" if t.cls in SCRIPTS else "part" if t.cls in PARTS else "other" for t in service.walk())
        total = sum(inner.values())
        if total:
            places.append({"name": service.name, "things": total, "parts": inner["part"], "scripts": inner["script"]})
    code = scripts(top)
    return {
        "things": sum(p["things"] for p in places),
        "parts": sum(p["parts"] for p in places),
        "scripts": len(code),
        "lines": sum(lines(s.source) for s in code),
        "places": sorted(places, key=lambda p: -p["things"]),
        "longest": [{"path": s.path(), "lines": lines(s.source)} for s in sorted(code, key=lambda s: -lines(s.source))[:5]],
    }


# code that hides -----------------------------------------------------------------------------------------------------
ODD = [
    (re.compile(r"\brequire\s*\(?\s*(?:0x[\da-fA-F]+|\d{5,}|tonumber\b)"), "loads code from somebody else's account, and that code can change any day"),
    (re.compile(r"\bloadstring\s*\("), "runs text as code"),
    (re.compile(r"\b[gs]etfenv\s*[(\[]"), "changes what other code sees, often used to hide something"),
    (re.compile(r"\bInsertService\b|:\s*(?:LoadAsset|GetObjects)\s*\("), "brings in models while the game runs"),
    (re.compile(r"(?:\\x[\da-fA-F]{2}|\\\d{2,3}){12,}|\bstring\.char\s*\((?:\s*\d+\s*,){7,}"), "has a text written as numbers, so nobody can read it"),
    (re.compile(r"\S[ \t]{100,}[^\s-]"), "has code far to the right, where nobody looks"),
]


def _code(line: str) -> str:
    """The line without a comment at its end"""
    at = line.find("--")
    return line if at < 0 or line[:at].count('"') % 2 or line[:at].count("'") % 2 else line[:at]


def hidden(code: list[Thing]) -> list[dict]:
    out = []
    for s in code:
        seen = set()
        closing = ""
        for n, line in enumerate(s.source.split("\n"), 1):
            if closing:
                if closing not in line:
                    continue
                line, closing = line.split(closing, 1)[1], ""
            long = re.search(r"--\[(=*)\[", line)
            if long and f"]{long[1]}]" not in line[long.end():]:
                closing, line = f"]{long[1]}]", line[:long.start()]
            plain = _code(line)
            for rule, why in ODD:
                if why not in seen and rule.search(plain):
                    seen.add(why)
                    out.append({"path": s.path(), "line": n, "why": why})
            # a long line of map data is normal, a long line of commands is not
            if len(plain) > 1500 and "long" not in seen and len(re.findall(r"\b(?:function|local|then|return)\b", re.sub(r"\"[^\"]*\"|'[^']*'|\[(=*)\[.*?\]\1\]", "", plain))) >= 10:
                seen.add("long")
                out.append({"path": s.path(), "line": n, "why": f"has one line with {len(plain):,} letters of code, packed so nobody can read it"})
    return out


def _in_tool(s: Thing) -> bool:
    at = s.above
    while at:
        if at.cls == "Tool":
            return True
        at = at.above
    return False


def idle(code: list[Thing]) -> list[dict]:
    """Scripts that lie where Roblox never starts them"""
    out = []
    for s in code:
        way, first = s.path(), s.service()
        if s.off or not s.source.strip() or _in_tool(s):
            continue
        if s.cls == "LocalScript" and first in ("Workspace", "ServerScriptService") and ".StarterCharacter." not in way:
            out.append({"path": way, "why": f"a LocalScript doesn't run in {first}. Players' scripts go into StarterPlayerScripts, or set RunContext on a Script"})
        elif s.cls == "Script" and s.context == 0 and (way.startswith("StarterPlayer.StarterPlayerScripts.") or first in ("StarterGui", "ReplicatedFirst")):
            out.append({"path": way, "why": "a server Script doesn't run here. It belongs into ServerScriptService, or it should be a LocalScript"})
    return out


# scripts as files ----------------------------------------------------------------------------------------------------
def _safe(name: str) -> str:
    name = re.sub(r'[<>:"/\\|?*\x00-\x1f]', "_", name).strip(" .") or "_"
    return "_" + name if re.fullmatch(r"(?i)con|prn|aux|nul|com\d|lpt\d", name) else name[:80]


def files(top: Thing) -> dict[str, Thing]:
    """Which file each script becomes, in the way Rojo names them"""
    out: dict[str, Thing] = {}
    holds: dict[int, bool] = {}
    code = scripts(top)
    for s in code:
        at = s.above
        while at and not holds.get(id(at)):
            holds[id(at)] = True
            at = at.above

    def go(above: Thing, folder: str) -> None:
        taken: Counter = Counter()
        for thing in above.inside:
            if thing.cls not in SCRIPTS and not holds.get(id(thing)):
                continue
            name = _safe(thing.name)
            taken[name.lower()] += 1
            if taken[name.lower()] > 1:
                name += f"~{taken[name.lower()]}"
            here = f"{folder}{name}"
            if thing.cls in SCRIPTS:
                end = ".client.luau" if thing.cls == "Script" and thing.context == 2 else SCRIPTS[thing.cls]
                out[f"{here}/init{end}" if holds.get(id(thing)) else here + end] = thing
            if holds.get(id(thing)):
                go(thing, here + "/")

    import sys
    keep = sys.getrecursionlimit()
    sys.setrecursionlimit(max(keep, 5000))
    try:
        go(top, "")
    finally:
        sys.setrecursionlimit(keep)
    return out


def write(top: Thing, out: Path) -> dict:
    """Every script as a file, plus a list. A folder from an earlier time is brought up to date, any other full folder is refused"""
    listed = out / LIST
    old: dict[str, str] = {}
    if out.exists() and any(out.iterdir()):
        if not listed.is_file():
            raise ValueError(f"{out} is not empty and not from this command. Name another folder")
        for row in listed.read_text(encoding="utf-8").splitlines()[1:]:
            name, was = row.split("\t")[:2]
            if (out / name).resolve().is_relative_to(out.resolve()):
                old[name] = was
    new = files(top)
    touched = [name for name, was in old.items() if (out / name).is_file() and _sum((out / name).read_text(encoding="utf-8")) != was]
    if touched:
        raise ValueError(f"you changed files in {out}, for example {touched[0]} ({len(touched)} in all). That work would be lost. Name another folder")
    for name in old:
        if name not in new:
            (out / name).unlink(missing_ok=True)
    rows = ["file\tchecksum\tlines\tplace in the game"]
    for name, s in new.items():
        file = out / name
        file.parent.mkdir(parents=True, exist_ok=True)
        text = s.source if s.source.endswith("\n") or not s.source else s.source + "\n"
        file.write_text(text, encoding="utf-8", newline="\n")
        rows.append(f"{name}\t{_sum(text)}\t{lines(text)}\t{s.path()}{' (switched off)' if s.off else ''}")
    out.mkdir(parents=True, exist_ok=True)
    listed.write_text("\n".join(rows) + "\n", encoding="utf-8", newline="\n")
    return {"files": len(new), "gone": sum(1 for n in old if n not in new)}


def _sum(text: str) -> str:
    return hashlib.sha256(text.encode()).hexdigest()[:12]


# two saves -----------------------------------------------------------------------------------------------------------
def _size(things: list[Thing]) -> int:
    return len(things) + sum(1 for t in things for _ in t.walk())


def compare(old: Thing, new: Thing) -> dict:
    """What an older save has and the newer one doesn't, the largest piece first, and the scripts that changed"""
    gone: list[dict] = []
    came: list[dict] = []

    todo = [("", old.inside, new.inside)]
    while todo:
        way, before, after = todo.pop()
        a: dict[str, list[Thing]] = {}
        b: dict[str, list[Thing]] = {}
        for t in before:
            a.setdefault(t.name, []).append(t)
        for t in after:
            b.setdefault(t.name, []).append(t)
        for name in {**a, **b}:
            x, y = a.get(name, []), b.get(name, [])
            path = f"{way}.{name}" if way else name
            if len(x) != len(y):
                n, m = _size(x), _size(y)
                (gone if len(x) > len(y) else came).append({"path": path, "before": len(x), "after": len(y), "things": abs(n - m) or 1})
            if x and y:
                inner = [i for t in x for i in t.inside], [i for t in y for i in t.inside]
                if len(x) == len(y) and (inner[0] or inner[1]):
                    todo.append((path, *inner))
    was, now = _by_path(old), _by_path(new)
    changed = []
    for path, text in was.items():
        if path in now and now[path] != text:
            plus = minus = 0
            for row in difflib.unified_diff(text.split("\n"), now[path].split("\n"), lineterm="", n=0):
                plus += row.startswith("+") and not row.startswith("+++")
                minus += row.startswith("-") and not row.startswith("---")
            before, after = lines(text), lines(now[path])
            changed.append({"path": path, "plus": plus, "minus": minus, "before": before, "after": after,
                            "cut": before >= 40 and after < before * 0.7 and minus > plus * 2})
    lost, found = {p: t for p, t in was.items() if p not in now}, {p: t for p, t in now.items() if p not in was}
    moved = []
    for path, text in list(lost.items()):
        same = next((p for p, t in found.items() if t == text and p.split(".")[-1] == path.split(".")[-1]), None) if text.strip() else None
        if same:
            moved.append({"path": path, "to": same})
            del lost[path], found[same]
    return {
        "gone": sorted(gone, key=lambda r: -r["things"]),
        "new": sorted(came, key=lambda r: -r["things"]),
        "scripts_gone": [{"path": p, "lines": lines(t)} for p, t in lost.items()],
        "scripts_new": [{"path": p, "lines": lines(t)} for p, t in found.items()],
        "scripts_moved": moved,
        "changed": sorted(changed, key=lambda r: (not r["cut"], -r["minus"] - r["plus"])),
    }


def _by_path(top: Thing) -> dict[str, str]:
    out: dict[str, str] = {}
    for s in scripts(top):
        path, n = s.path(), 2
        way = path
        while way in out:
            way, n = f"{path}~{n}", n + 1
        out[way] = s.source
    return out
