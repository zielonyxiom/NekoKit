# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""gamekit swirl: a seamless, glossy looking swirl finish from your own colors, for blades, pets, cars, gems."""
from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image

from .color import parse


def _noise(rng: np.random.Generator, size: int, waves: float) -> np.ndarray:
    """Smooth random hills that continue over the edge. waves = about how many fit into the picture."""
    f = np.fft.fftfreq(size) * size
    far = np.hypot(f[None, :], f[:, None])
    hills = np.fft.ifft2(np.fft.fft2(rng.standard_normal((size, size))) * np.exp(-((far / waves) ** 2))).real
    return hills / hills.std()


def _at(a: np.ndarray, x: np.ndarray, y: np.ndarray) -> np.ndarray:
    n = len(a)
    return a[np.round(y).astype(int) % n, np.round(x).astype(int) % n]


def swirl(colors: list[str], size: int = 1024, seed: int = 1, fold: float = 1.0) -> Image.Image:
    """colors: dark to light, 2 to 6. fold: 0 = clouds, 1 = swirls, 2 = wild."""
    if not 2 <= len(colors) <= 6:
        raise ValueError("give 2 to 6 colors, dark to light")
    if not 64 <= size <= 4096 or not 0 <= fold <= 3:
        raise ValueError("size goes from 64 to 4096, fold from 0 to 3")
    ramp = np.array([parse(c) for c in colors])
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:size, 0:size].astype(float)
    # push the picture around by smooth noise, three times, finer each time. That folds it like smoke
    for push, waves in ((0.146, 2.2), (0.073, 4), (0.029, 8)):
        a, b = _noise(rng, size, waves), _noise(rng, size, waves)
        far = push * size * fold
        x, y = x + far * _at(a, x, y), y + far * _at(b, x, y)
    base, fine = _at(_noise(rng, size, 3), x, y), _at(_noise(rng, size, 22), x, y)
    t = np.clip(0.5 + base * 0.27 + fine * 0.03, 0, 1) * (len(ramp) - 1)
    i = np.clip(t.astype(int), 0, len(ramp) - 2)
    k = (t - i)[..., None]
    k = k * k * (3 - 2 * k)
    out = ramp[i] * (1 - k) + ramp[i + 1] * k
    line = np.clip(1 - np.abs(base + 0.15) * 9, 0, 1)[..., None] * 0.3  # thin bright folds look like polish
    out = out * (1 - line) + np.minimum(1, ramp[-1] * 1.1) * line
    return Image.fromarray(np.round(np.clip(out, 0, 1) * 255).astype(np.uint8))


def make(colors: list[str], out: Path, size: int = 1024, seed: int = 1, fold: float = 1.0) -> Path:
    out.parent.mkdir(parents=True, exist_ok=True)
    swirl(colors, size, seed, fold).save(out)
    return out
