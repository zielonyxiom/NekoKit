# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""gamekit gradient / contrast: ramps that don't turn grey, and text you can read."""
from __future__ import annotations

import math
import re
from pathlib import Path

from PIL import Image, ImageDraw

RGB = tuple[float, float, float]


def parse(text: str) -> RGB:
    if not re.fullmatch(r"#?[0-9a-fA-F]{6}", text.strip()):
        raise ValueError(f"'{text}' is not a color. Write it like \"#38C172\"")
    h = text.strip().lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))  # type: ignore[return-value]


def to_hex(rgb: RGB) -> str:
    return "#" + "".join(f"{round(max(0.0, min(1.0, v)) * 255):02X}" for v in rgb)


def _linear(v: float) -> float:
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4


def _srgb(v: float) -> float:
    return 12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055


def to_oklab(rgb: RGB) -> RGB:
    r, g, b = map(_linear, rgb)
    l = math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    m = math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    s = math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    return (0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)


def _oklab_linear(lab: RGB) -> RGB:
    L, a, b = lab
    l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3
    m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3
    s = (L - 0.0894841775 * a - 1.2914855480 * b) ** 3
    return (4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)


def from_oklab(lab: RGB) -> RGB:
    """Back to a screen color. Too strong for the screen? Lower the strength, keep hue and brightness."""
    L, a, b = lab
    lo, hi = 0.0, 1.0
    if any(v < -1e-4 or v > 1 + 1e-4 for v in _oklab_linear(lab)):
        for _ in range(18):
            mid = (lo + hi) / 2
            fits = all(-1e-4 <= v <= 1 + 1e-4 for v in _oklab_linear((L, a * mid, b * mid)))
            lo, hi = (mid, hi) if fits else (lo, mid)
        a, b = a * lo, b * lo
    return tuple(_srgb(max(0.0, min(1.0, v))) for v in _oklab_linear((L, a, b)))  # type: ignore[return-value]


def ramp(start: str, end: str, steps: int, mode: str) -> list[str]:
    if not 2 <= steps <= 20:
        raise ValueError("steps: 2 to 20, a ColorSequence holds no more")
    p, q = to_oklab(parse(start)), to_oklab(parse(end))
    c0, c1 = math.hypot(p[1], p[2]), math.hypot(q[1], q[2])
    h0, h1 = math.atan2(p[2], p[1]), math.atan2(q[2], q[1])
    if c0 < 0.02:  # grey has no hue of its own, take the other one's
        h0 = h1
    if c1 < 0.02:
        h1 = h0
    turn = (h1 - h0 + math.pi) % (2 * math.pi) - math.pi
    out = []
    for i in range(steps):
        t = i / (steps - 1)
        L = p[0] + (q[0] - p[0]) * t
        if mode == "wheel":
            c, h = c0 + (c1 - c0) * t, h0 + turn * t
            lab = (L, c * math.cos(h), c * math.sin(h))
        else:
            lab = (L, p[1] + (q[1] - p[1]) * t, p[2] + (q[2] - p[2]) * t)
        out.append(to_hex(from_oklab(lab)))
    out[0], out[-1] = to_hex(parse(start)), to_hex(parse(end))
    return out


def luau_gradient(name: str, colors: list[str], rotation: int = 90) -> str:
    last = len(colors) - 1
    stops = ", ".join(f'{{ {round(i / last, 3):g}, "{c}" }}' for i, c in enumerate(colors))
    return f"{name} = g({rotation}, false, {stops}),"


def draw(colors: list[str], out: Path, wide: int = 900, tall: int = 120) -> None:
    """Top half: only the two ends, mixed like UIGradient does. Bottom half: with the steps in between."""
    im = Image.new("RGB", (wide, tall * 2 + 8), (24, 24, 28))
    pen = ImageDraw.Draw(im)
    for row, stops in enumerate(([colors[0], colors[-1]], colors)):
        rgb = [parse(c) for c in stops]
        for x in range(wide):
            t = x / (wide - 1) * (len(rgb) - 1)
            i = min(int(t), len(rgb) - 2)
            f = t - i
            mixed = tuple(round((rgb[i][k] * (1 - f) + rgb[i + 1][k] * f) * 255) for k in range(3))
            pen.line([(x, row * (tall + 8)), (x, row * (tall + 8) + tall - 1)], fill=mixed)
    out.parent.mkdir(parents=True, exist_ok=True)
    im.save(out)


def contrast(a: str, b: str) -> float:
    """WCAG contrast ratio, 1 to 21."""
    def light(c: str) -> float:
        r, g, bl = map(_linear, parse(c))
        return 0.2126 * r + 0.7152 * g + 0.0722 * bl
    x, y = sorted((light(a), light(b)), reverse=True)
    return (x + 0.05) / (y + 0.05)
