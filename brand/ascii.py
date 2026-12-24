# ~ nekokit ~
#            z  z
#    /\_/\  z _____
#   ( -.- )__/     \   @Zielonyziomek
#    \_________)_)__)  NekoKit
#                      github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Turns a drawing into ASCII art: for each cell the character whose shape fits best.   python brand/ascii.py cat.png 64 font.woff2 out-folder

Full cells spell the name. Red parts of the drawing stay red: cat.html holds them as <i>, cat.txt is the plain text.
"""
from __future__ import annotations

import sys
from itertools import groupby
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

CELL, NAME = (10, 20), "NEKOKIT"


def ascii_art(picture: Path, columns: int, font: Path) -> list[list[tuple[str, bool]]]:
    face = ImageFont.truetype(str(font), 40)
    wide, high = round(face.getlength("M")), round(face.getlength("M")) * 2
    soft = ImageFilter.GaussianBlur(1.2)

    def shape(im: Image.Image) -> np.ndarray:
        return np.asarray(im.filter(soft), float) / 255

    letters = [c for c in map(chr, range(32, 127)) if c not in "`\"&%$@"]
    shapes = []
    for c in letters:
        im = Image.new("L", (wide, high))
        ImageDraw.Draw(im).text((0, high / 2), c, 255, font=face, anchor="lm")
        shapes.append(shape(im.resize(CELL, Image.Resampling.BOX)))
    shapes = np.array(shapes)

    color = Image.open(picture).convert("RGB")
    color = color.crop(color.convert("L").getbbox())
    rows = round(color.height / color.width * columns / 2)
    color = color.resize((columns * CELL[0], rows * CELL[1]), Image.Resampling.LANCZOS)
    ink, green = color.getchannel("R"), np.asarray(color.getchannel("G"), float)
    out = []
    for r in range(rows):
        line = []
        for c in range(columns):
            x, y = c * CELL[0], r * CELL[1]
            cell = ink.crop((x, y, x + CELL[0], y + CELL[1]))
            full = np.asarray(cell, float).mean() / 255
            red = full > .04 and green[y:y + CELL[1], x:x + CELL[0]].mean() / 255 < full / 2
            if full > .93:
                letter = NAME[(c + r * 3) % len(NAME)]
            elif full < .04:
                letter = " "
            else:
                letter = letters[int(((shapes - shape(cell) * .62) ** 2).sum((1, 2)).argmin())]
            line.append((letter, bool(red)))
        out.append(line)
    return out


if __name__ == "__main__":
    art = ascii_art(Path(sys.argv[1]), int(sys.argv[2]), Path(sys.argv[3]))
    out = Path(sys.argv[4])
    (out / "cat.txt").write_text("\n".join("".join(c for c, _ in line).rstrip() for line in art) + "\n", encoding="utf-8")
    rows = []
    for line in art:
        parts = [("".join(c for c, _ in g).replace("&", "&amp;").replace("<", "&lt;"), red) for red, g in groupby(line, key=lambda p: p[1])]
        rows.append("".join(f"<i>{t}</i>" if red else t for t, red in parts))
    (out / "cat.html").write_text("\n".join(rows), encoding="utf-8")
