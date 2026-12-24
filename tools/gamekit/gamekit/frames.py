# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""gamekit frames / board: turn a video or a folder of screenshots into one picture an agent can read."""
from __future__ import annotations

import math
import shutil
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw

VIDEO_EXT = {".mp4", ".mov", ".webm", ".mkv", ".avi", ".m4v"}


def _duration(src: Path) -> float:
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(src)],
                         capture_output=True, text=True)
    try:
        return float(out.stdout.strip())
    except ValueError as e:
        raise RuntimeError(f"can't read the length of {src.name}: {out.stderr.strip()[:200]}") from e


def board(items: list[tuple[str, Path]], out: Path, cols: int, wide: int) -> dict:
    """A numbered contact sheet. The labels let you say "frame 7" or "the 0:12 one" to the agent."""
    if not items:
        raise ValueError("no pictures")
    cols = min(cols, len(items))
    tiles = []
    for label, path in items:
        with Image.open(path) as im:
            im = im.convert("RGB")
            im.thumbnail((wide, wide * 2))
            tiles.append((label, im.copy()))
    tall = max(t.height for _, t in tiles)
    bar = 22
    rows = math.ceil(len(tiles) / cols)
    sheet = Image.new("RGB", (cols * (wide + 6) + 6, rows * (tall + bar + 6) + 6), (24, 24, 28))
    pen = ImageDraw.Draw(sheet)
    for i, (label, im) in enumerate(tiles):
        x, y = 6 + (i % cols) * (wide + 6), 6 + (i // cols) * (tall + bar + 6)
        pen.text((x + 2, y + 5), f"{i + 1}  {label}", fill=(255, 220, 90))
        sheet.paste(im, (x, y + bar))
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    return {"file": str(out), "pictures": len(tiles), "size": list(sheet.size)}


def frames(src: Path, out: Path, count: int, start: float, end: float | None, cols: int, wide: int) -> dict:
    if not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
        raise RuntimeError("ffmpeg is missing. Install it: winget install Gyan.FFmpeg")
    last = min(end, _duration(src)) if end else _duration(src)
    if last <= start:
        raise ValueError("start is after the end of the video")
    out.mkdir(parents=True, exist_ok=True)
    items = []
    step = (last - start) / count
    for i in range(count):
        t = start + step * (i + 0.5)
        shot = out / f"{src.stem}_{i + 1:02d}.jpg"
        done = subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{t:.3f}", "-i", str(src), "-frames:v", "1", "-q:v", "3", str(shot)],
                              capture_output=True, text=True)
        if done.returncode == 0 and shot.exists():
            items.append((f"{int(t // 60)}:{t % 60:04.1f}", shot))
    if not items:
        raise RuntimeError("no frame could be read")
    return board(items, out / f"{src.stem}_board.png", cols, wide)
