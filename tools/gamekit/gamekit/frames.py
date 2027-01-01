# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit frames / board: turn a video or a folder of screenshots into one picture an agent can read."""
from __future__ import annotations

import math
import shutil
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageStat

VIDEO_EXT = {".mp4", ".mov", ".webm", ".mkv", ".avi", ".m4v"}


def _duration(src: Path) -> float:
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(src)],
                         capture_output=True, text=True)
    try:
        return float(out.stdout.strip())
    except ValueError as e:
        raise RuntimeError(f"can't read the length of {src.name}: {out.stderr.strip()[:200]}") from e


def _rate(src: Path) -> float:
    """pictures per second, as an average over the whole file"""
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=avg_frame_rate", "-of", "csv=p=0", str(src)],
                         capture_output=True, text=True).stdout.strip().strip(",")
    try:
        a, _, b = out.partition("/")
        return float(a) / float(b or 1)
    except (ValueError, ZeroDivisionError):
        return 0.0


def still(src: Path) -> dict:
    """Where the picture does not move. doubles: one picture twice between moving ones, that is a stutter.
    stops: three pictures or more the same. black: nothing to see. All in seconds."""
    W, H, rate = 320, 180, _rate(src) or 30
    run = subprocess.Popen(["ffmpeg", "-v", "error", "-i", str(src), "-an", "-vf", f"setpts=N/(30*TB),scale={W}:{H}", "-r", "30",
                            "-f", "rawvideo", "-pix_fmt", "gray", "-"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    moved: list[float] = []
    dark, count, last = [], 0, None
    while len(raw := run.stdout.read(W * H)) == W * H:  # type: ignore[union-attr]
        im = Image.frombytes("L", (W, H), raw)
        if ImageStat.Stat(im).extrema[0][1] < 24:
            dark.append(count / rate)
        if last is not None:
            moved.append(ImageStat.Stat(ImageChops.difference(im, last)).mean[0])
        last, count = im, count + 1
    run.stdout.close()  # type: ignore[union-attr]
    run.wait()
    doubles, stops, i = [], [], 0
    while i < len(moved):
        if moved[i] >= 0.12:
            i += 1
            continue
        j = i
        while j < len(moved) and moved[j] < 0.12:
            j += 1
        if j - i >= 2:
            stops.append((i / rate, (j + 1) / rate))
        elif 0 < i and j < len(moved) and min(moved[i - 1], moved[j]) > 0.5:  # it moves before and after
            doubles.append((i + 1) / rate)
        i = j
    return {"pictures": count, "rate": rate, "doubles": doubles, "stops": stops, "black": dark}


def clip(src: Path) -> tuple[dict, list[str]]:
    """Is this recording good enough to cut with?"""
    if not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
        raise RuntimeError("ffmpeg is missing. Install it: winget install Gyan.FFmpeg")
    length, got, wrong = _duration(src), still(src), []
    if got["pictures"] < 2:
        return {**got, "seconds": length}, ["broken: no moving picture in it, record it again"]
    share = len(got["doubles"]) / got["pictures"]
    if share > 0.02:
        wrong.append(f"{len(got['doubles'])} of {got['pictures']} pictures are doubled, it stutters. Was it saved again with another number of pictures per second? Take the first file")
    elif got["doubles"]:
        wrong.append("doubled picture at " + ", ".join(f"{t:.2f} s" for t in got["doubles"][:8]))
    for a, b in got["stops"][:6]:
        wrong.append(f"stands still from {a:.2f} to {b:.2f} s")
    if got["black"]:
        wrong.append(f"{len(got['black'])} black pictures, the first at {got['black'][0]:.2f} s")
    if got["rate"] < 24:
        wrong.append(f"only {got['rate']:.1f} pictures per second")
    return {**got, "seconds": length}, wrong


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
