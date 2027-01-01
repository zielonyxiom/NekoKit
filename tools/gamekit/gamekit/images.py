# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Roblox image exports and checks: icons, thumbnails, pass/badge icons, palettes, sprite sheets."""
from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageOps

ICON = (512, 512)        # experience icon, game pass, badge, developer product
THUMB = (1920, 1080)     # experience thumbnail (16:9)
UPLOAD_MAX = 1024        # Roblox decal/image upload max side


def _fit(im: Image.Image, size: tuple[int, int]) -> Image.Image:
    return ImageOps.fit(im.convert("RGBA"), size, method=Image.Resampling.LANCZOS, centering=(0.5, 0.5))


def stats(im: Image.Image) -> dict:
    """Numbers that predict how an icon/thumbnail reads on the Roblox home feed."""
    small = np.asarray(im.convert("RGB").resize((256, int(256 * im.height / im.width)))).astype(np.float32) / 255
    lum = 0.2126 * small[..., 0] + 0.7152 * small[..., 1] + 0.0722 * small[..., 2]
    mx, mn = small.max(-1), small.min(-1)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    edges = np.asarray(Image.fromarray((lum * 255).astype(np.uint8)).filter(ImageFilter.FIND_EDGES)) > 40
    return {
        "brightness": round(float(lum.mean()), 3),
        "contrast": round(float(lum.std()), 3),
        "saturation": round(float(sat.mean()), 3),
        "clutter": round(float(edges.mean()), 3),
    }


def advice(s: dict) -> list[str]:
    tips = []
    if s["contrast"] < 0.16:
        tips.append("low contrast: subject will melt into the feed; darken the background or rim-light the subject")
    if s["saturation"] < 0.25:
        tips.append("low saturation: top icons sit around 0.35-0.6")
    if s["brightness"] < 0.3:
        tips.append("dark image: reads poorly next to bright simulator icons")
    if s["clutter"] > 0.22:
        tips.append("cluttered: too many edges, simplify to one subject")
    return tips


def icon(src: Path, out_dir: Path, circle: bool = False) -> dict:
    with Image.open(src) as im:
        big = _fit(im, ICON)
    out_dir.mkdir(parents=True, exist_ok=True)
    stem = src.stem
    big.save(out_dir / f"{stem}_512.png")
    # Feed preview: how it looks at real size on the home page, and circular (passes/badges are shown round).
    big.resize((150, 150), Image.Resampling.LANCZOS).save(out_dir / f"{stem}_preview150.png")
    if circle:
        mask = Image.new("L", ICON, 0)
        ImageDraw.Draw(mask).ellipse((0, 0, *ICON), fill=255)
        round_im = big.copy()
        round_im.putalpha(mask)
        round_im.save(out_dir / f"{stem}_circle512.png")
    s = stats(big)
    return {"stats": s, "advice": advice(s)}


def thumbnail(src: Path, out_dir: Path) -> dict:
    with Image.open(src) as im:
        th = _fit(im, THUMB).convert("RGB")
    out_dir.mkdir(parents=True, exist_ok=True)
    th.save(out_dir / f"{src.stem}_1920x1080.png")
    # Safe-zone overlay: keep the subject and any text inside the inner 80% (UI overlays and crops eat edges).
    ov = th.copy()
    d = ImageDraw.Draw(ov)
    w, h = THUMB
    d.rectangle((w * 0.1, h * 0.1, w * 0.9, h * 0.9), outline=(255, 122, 168), width=6)
    d.line((w / 3, 0, w / 3, h), fill=(255, 255, 255), width=2)
    d.line((2 * w / 3, 0, 2 * w / 3, h), fill=(255, 255, 255), width=2)
    d.line((0, h / 3, w, h / 3), fill=(255, 255, 255), width=2)
    d.line((0, 2 * h / 3, w, 2 * h / 3), fill=(255, 255, 255), width=2)
    ov.save(out_dir / f"{src.stem}_safezone.png")
    th.resize((384, 216), Image.Resampling.LANCZOS).save(out_dir / f"{src.stem}_preview384.png")
    s = stats(th)
    return {"stats": s, "advice": advice(s)}


def palette(srcs: list[Path], k: int = 5, seed: int = 7) -> list[dict]:
    """k-means over all visible pixels of all images. Returns colors sorted by share."""
    pixels = []
    for src in srcs:
        with Image.open(src) as im:
            rgba = np.asarray(im.convert("RGBA").resize((160, max(1, int(160 * im.height / im.width)))))
        px = rgba.reshape(-1, 4)
        pixels.append(px[px[:, 3] > 128][:, :3].astype(np.float32))
    data = np.concatenate(pixels) if pixels else np.zeros((0, 3), np.float32)
    if len(data) < k:
        raise ValueError("not enough visible pixels")
    rng = np.random.default_rng(seed)
    # k-means++ init
    centers = [data[rng.integers(len(data))]]
    for _ in range(1, k):
        d2 = np.min(((data[:, None, :] - np.array(centers)[None]) ** 2).sum(-1), axis=1)
        centers.append(data[rng.choice(len(data), p=d2 / d2.sum())])
    c = np.array(centers)
    for _ in range(25):
        labels = np.argmin(((data[:, None, :] - c[None]) ** 2).sum(-1), axis=1)
        new = np.array([data[labels == i].mean(0) if (labels == i).any() else c[i] for i in range(k)])
        if np.allclose(new, c, atol=0.5):
            break
        c = new
    share = np.bincount(labels, minlength=k) / len(labels)
    order = np.argsort(-share)
    out = []
    for i in order:
        r, g, b = (int(round(v)) for v in c[i])
        out.append({"hex": f"#{r:02X}{g:02X}{b:02X}", "share": round(float(share[i]), 3)})
    return out


def swatch(colors: list[dict], dst: Path) -> None:
    w = 120 * len(colors)
    im = Image.new("RGB", (w, 160), (250, 250, 252))
    d = ImageDraw.Draw(im)
    for i, col in enumerate(colors):
        d.rounded_rectangle((i * 120 + 10, 10, i * 120 + 110, 110), radius=16, fill=col["hex"])
        d.text((i * 120 + 18, 122), col["hex"], fill=(22, 22, 29))
    im.save(dst)


def luau_palette(name: str, colors: list[dict]) -> str:
    hexes = ", ".join(f'"{c["hex"]}"' for c in colors[:5])
    return f'{name} = {{ name = "{name}", mood = "", hex = {{ {hexes} }} }},'


def sheet(srcs: list[Path], dst: Path, cell: int | None = None, pad: int = 2) -> dict:
    """Grid sprite sheet ≤ 1024 px with a Luau map for ImageRectOffset/ImageRectSize."""
    ims = [(p.stem, Image.open(p).convert("RGBA")) for p in srcs]
    size = cell or max(max(im.size) for _, im in ims)
    per_row = max(1, (UPLOAD_MAX + pad) // (size + pad))
    rows = -(-len(ims) // per_row)
    w = min(len(ims), per_row) * (size + pad) - pad
    h = rows * (size + pad) - pad
    if h > UPLOAD_MAX:
        raise ValueError(f"sheet would be {w}x{h}; Roblox max is {UPLOAD_MAX}. Use --cell smaller or split.")
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rects = {}
    for i, (name, im) in enumerate(ims):
        im.thumbnail((size, size), Image.Resampling.LANCZOS)
        x = (i % per_row) * (size + pad)
        y = (i // per_row) * (size + pad)
        ox, oy = x + (size - im.width) // 2, y + (size - im.height) // 2
        canvas.alpha_composite(im, (ox, oy))
        rects[name] = (ox, oy, im.width, im.height)
    canvas.save(dst)
    lines = ["-- generated by gamekit sheet: ImageRectOffset / ImageRectSize per sprite", "return {"]
    for name, (x, y, ww, hh) in rects.items():
        lines.append(f'\t["{name}"] = {{ offset = Vector2.new({x}, {y}), size = Vector2.new({ww}, {hh}) }},')
    lines.append("}")
    dst.with_suffix(".luau").write_text("\n".join(lines) + "\n", encoding="utf-8")
    return {"size": [w, h], "sprites": len(rects)}


def slot(src: Path, frame: tuple[float, float], tilt: float | None = 0, fill: float = 0.9) -> dict:
    """How big and where a picture goes so that what you SEE of it fills a slot and sits in the middle.

    tilt is ImageLabel.Rotation in degrees. None tries -45 to 45 and takes the one that shows the thing biggest.
    """
    with Image.open(src) as im:
        seen = np.asarray(im.convert("RGBA"))[..., 3] > 24
    if not seen.any():
        raise ValueError("nothing to see in this picture")
    high, wide = seen.shape
    # the ends of every row are enough: nothing between them can stick out, however it is turned
    rows = np.flatnonzero(seen.any(1))
    left, right = seen[rows].argmax(1), wide - seen[rows][:, ::-1].argmax(1)
    x = np.concatenate([left, right, left, right]) - wide / 2
    y = np.concatenate([rows, rows, rows + 1, rows + 1]) - high / 2

    def turned(deg: float) -> tuple[float, float, float]:
        a = np.deg2rad(deg)
        u, v = x * np.cos(a) - y * np.sin(a), x * np.sin(a) + y * np.cos(a)
        size = min(frame[0] * fill / (u.max() - u.min()), frame[1] * fill / (v.max() - v.min()))
        return size, -size * (u.max() + u.min()) / 2, -size * (v.max() + v.min()) / 2

    if tilt is None:
        tilt = max(range(-45, 46, 5), key=lambda d: (round(turned(d)[0], 4), -abs(d)))
    size, dx, dy = turned(tilt)
    return {
        "rotation": tilt,
        "size": [round(float(wide * size), 1), round(float(high * size), 1)],
        "shift": [round(float(dx), 1) + 0.0, round(float(dy), 1) + 0.0],
        "bigger_than_untilted": round(float(size / turned(0)[0]), 2),
    }
