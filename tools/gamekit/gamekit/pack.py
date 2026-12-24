# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""gamekit pack: turn folders of model pictures into an art pack (folder + overview + readme + zip) for a picture model."""
from __future__ import annotations

import re
import shutil
import zipfile
from pathlib import Path

import numpy as np
from PIL import Image

from .frames import board

PICTURES = {".png", ".jpg", ".jpeg", ".webp"}
README = "READ-ME-FIRST.md"


def _slug(text: str) -> str:
    text = re.sub(r"^\d+[-_ .]+", "", text)  # "1-monsters" and "monsters" are the same section
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-") or "pictures"


def look(path: Path) -> list[str]:
    """Things a picture model will stumble over."""
    with Image.open(path) as im:
        w, h = im.size
        small = im.convert("RGBA").resize((160, max(16, round(160 * h / w))))
    a = np.asarray(small, np.float32)
    said = []
    if max(w, h) < 768:
        said.append(f"small ({w}x{h}), better 1024 or more")
    seen = a[..., 3] > 40
    if not seen.any():
        return said + ["empty"]
    light = a[..., :3][seen] @ np.array([0.2126, 0.7152, 0.0722], np.float32)
    if float(np.percentile(light, 90)) < 60:
        said.append("very dark, add one picture in normal light")
    edge = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])
    if (a[..., 3] < 40).mean() > 0.1:
        touch = float((edge[:, 3] > 128).mean())
    else:
        plain = np.median(edge[:, :3], axis=0)
        far = np.abs(edge[:, :3] - plain).max(axis=1) > 40
        # only on a plain background: a screenshot has things at its border on purpose
        touch = float(far.mean()) if far.mean() < 0.3 else 0.0
    if touch > 0.02:
        said.append("something touches the border, maybe cut off")
    return said


def _readme(name: str, sections: list[tuple[str, list[str]]]) -> str:
    out = [f"# {name}: art pack", "",
           "> The person who made this pack fills in every [ ]. Delete what doesn't fit. An empty readme gives pictures of some other game.", "",
           "## How to use this pack", "",
           "1. Open `0-overview.png`. It shows every picture with its number.",
           "2. Read this file to the end.",
           "3. **Before you draw**, say in your own words what the game is, how each character looks (count eyes, arms, legs, name the colors) and what must not be shown. Then wait for a yes.",
           "4. For each picture use only the files it needs, and keep their shapes and colors exactly.", "",
           "## The game", "", "[Two sentences: what do you do, what is in the way?]  Players: [1 to 4]. Age group: [9 and up].", "",
           "## The look", "", "- Shapes: [chunky, few faces, one sharp chamfer]", "- Surface: [flat paint, no realistic skin or fur]",
           "- Light: [one warm lamp against cold blue night]", "- It is **not**: [realistic, glossy, anime]", ""]
    for title, files in sections:
        out += [f"## {title.replace('-', ' ').capitalize()}", "", "| File | What it is | Count and colors | Never change |", "|---|---|---|---|"]
        out += [f"| `{f}` | [ ] | [eyes, arms, #hex] | [ ] |" for f in files]
        out.append("")
    out += ["## Not in the game yet, never show it", "", "- [ ]", "",
            "## Ideas", "", "| # | One sentence | Files |", "|---|---|---|", "| 1 | [Hero looks at us, the danger behind has not been noticed] | [ ] |",
            "| 2 | [The whole place from above, like a toy] | [ ] |", "| 3 | [One small light in a huge dark landscape] | [ ] |", "",
            "## Rules", "", "- One moment, one hero, one big danger or wish, one main light.", "- Only what these pictures show. No other characters, weapons or places.",
            "- The bottom fifth and all corners stay free. At most three big words, better none.",
            "- No blood, no weapon pointed at the viewer, no logos, brands, watermarks or real people.", "- Must be clear at 300 pixels wide.", "",
            "## Deliver", "", "- Thumbnails: 16:9, 1920x1080, two versions per idea, one picture at a time.", "- Icon: square, at least 512x512, one face or thing, no text.", ""]
    return "\n".join(out)


def pack(src: Path, name: str, out: Path, cols: int = 5) -> dict:
    src, out = src.resolve(), out.resolve()
    if not src.is_dir():
        raise NotADirectoryError(f"{src} is not a folder")
    if out == src or src in out.parents or out in src.parents:
        raise ValueError("--out must be outside the folder with the pictures")
    groups: dict[str, list[Path]] = {}
    for f in sorted(src.rglob("*")):
        if f.is_file() and f.suffix.lower() in PICTURES and not f.name.startswith(("0-overview", ".")):
            rel = f.relative_to(src).parts
            groups.setdefault(rel[0] if len(rel) > 1 else "pictures", []).append(f)
    if not groups:
        raise ValueError(f"no pictures (png, jpg, webp) in {src}")
    out.mkdir(parents=True, exist_ok=True)
    items: list[tuple[str, Path]] = []
    sections: list[tuple[str, list[str]]] = []
    notes: list[str] = []
    fresh: set[Path] = set()
    for i, (folder, files) in enumerate(groups.items(), 1):
        title, names = _slug(folder), []
        for f in files:
            inner = "-".join(_slug(p) for p in (*f.relative_to(src).parts[1:-1], f.stem))
            dst = out / f"{i}-{title}" / f"{inner}{f.suffix.lower()}"
            n = 2
            while dst in fresh:
                dst = dst.with_name(f"{inner}-{n}{f.suffix.lower()}")
                n += 1
            fresh.add(dst)
            dst.parent.mkdir(exist_ok=True)
            shutil.copyfile(f, dst)
            rel = dst.relative_to(out).as_posix()
            names.append(rel)
            items.append((rel, dst))
            notes += [f"{rel}: {t}" for t in look(dst)]
        sections.append((title, names))
    overview = out / "0-overview.png"
    board(items, overview, cols, 360)
    readme = out / README
    if readme.exists():
        text = readme.read_text(encoding="utf-8")
        notes += [f"{rel}: new, not in {README} yet" for rel, _ in items if rel not in text]
    else:
        readme.write_text(_readme(name, sections), encoding="utf-8")
    text = readme.read_text(encoding="utf-8")
    if "[ ]" in text:
        notes.append(f"{README} still has empty [ ] fields. Fill them in and run pack again to renew the zip")
    # pictures of an earlier run stay on disk, but the zip only holds what belongs to this one
    target = out.with_name(out.name + ".zip")
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
        for f in [readme, overview, *sorted(fresh)]:
            z.write(f, f"{out.name}/{f.relative_to(out).as_posix()}")
    size = target.stat().st_size / 1e6
    if size > 100:
        notes.append(f"the zip is {size:.0f} MB, many chats refuse that. Use jpg or fewer pictures")
    return {"folder": str(out), "zip": str(target), "pictures": len(items), "mb": round(size, 1), "notes": notes}
