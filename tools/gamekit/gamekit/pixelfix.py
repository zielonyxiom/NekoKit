# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""Pixel Fix: give fully transparent pixels the color of the nearest visible pixel.

Why: Roblox (like every GPU) filters textures, so transparent pixels' hidden RGB bleeds into edges when a
sprite is scaled. Most editors save them as black or white, which shows as a dark/light fringe. We flood
the nearest opaque color outward (multi-source BFS / dilation) and keep alpha exactly as it was.
"""
from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image


def fix_array(rgba: np.ndarray, threshold: int = 0) -> np.ndarray:
    """rgba: HxWx4 uint8. Pixels with alpha <= threshold get the RGB of the nearest pixel above it."""
    out = rgba.copy()
    alpha = rgba[..., 3]
    known = alpha > threshold
    if known.all() or not known.any():
        return out
    rgb = out[..., :3]
    h, w = known.shape
    # Iterative 8-neighbour dilation: each pass fills unknown pixels touching known ones with the
    # average of their known neighbours. Converges in O(max distance) passes, vectorised per pass.
    filled = known.copy()
    acc = rgb.astype(np.uint32)
    while not filled.all():
        total = np.zeros((h, w, 3), np.uint32)
        count = np.zeros((h, w), np.uint32)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dy == 0 and dx == 0:
                    continue
                src_y = slice(max(0, -dy), h - max(0, dy))
                dst_y = slice(max(0, dy), h - max(0, -dy))
                src_x = slice(max(0, -dx), w - max(0, dx))
                dst_x = slice(max(0, dx), w - max(0, -dx))
                m = filled[src_y, src_x]
                total[dst_y, dst_x] += acc[src_y, src_x] * m[..., None]
                count[dst_y, dst_x] += m
        newly = (~filled) & (count > 0)
        if not newly.any():
            break
        acc[newly] = total[newly] // count[newly][:, None]
        filled |= newly
    out[..., :3] = np.where(known[..., None], rgb, acc.astype(np.uint8))
    return out


def fix_file(src: Path, dst: Path, threshold: int = 0) -> bool:
    """Returns True if the image had transparency to fix."""
    with Image.open(src) as im:
        im.load()
        rgba = np.asarray(im.convert("RGBA"))
    if (rgba[..., 3] > threshold).all():
        return False
    fixed = fix_array(rgba, threshold)
    Image.fromarray(fixed, "RGBA").save(dst, format="PNG")
    return True
