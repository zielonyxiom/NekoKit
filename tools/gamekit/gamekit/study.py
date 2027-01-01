# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit study: measure a game from a recording of it, or from prices you wrote down while you played.

Only looks at what every player sees and hears. It never opens a game's files.
"""
from __future__ import annotations

import array
import math
import shutil
import subprocess
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageStat

from .frames import _duration, _rate, board

# the seconds that decide whether somebody stays
MOMENTS = (0, 1, 2, 3, 5, 8, 12, 16, 20, 30, 45, 60, 90, 120, 180, 300, 420, 600)


def _clock(t: float) -> str:
    return f"{int(t // 60)}:{t % 60:04.1f}"


def _pictures(src: Path, rate: float, start: float, end: float, size: tuple[int, int], zone: tuple[float, ...] | None = None):
    """(second, small picture), one after the other, so a long recording never fills the memory"""
    W, H = size
    crop = f"crop=iw*{zone[2]}:ih*{zone[3]}:iw*{zone[0]}:ih*{zone[1]}," if zone else ""
    run = subprocess.Popen(["ffmpeg", "-v", "error", "-ss", f"{start:.3f}", "-t", f"{end - start:.3f}", "-i", str(src), "-an",
                            "-vf", f"{crop}fps={rate:g},scale={W}:{H}", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
                           stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    n = 0
    while len(raw := run.stdout.read(W * H * 3)) == W * H * 3:  # type: ignore[union-attr]
        yield start + n / rate, Image.frombytes("RGB", (W, H), raw)
        n += 1
    run.stdout.close()  # type: ignore[union-attr]
    run.wait()


def _differ(a: Image.Image, b: Image.Image) -> float:
    return sum(ImageStat.Stat(ImageChops.difference(a, b)).mean) / 3


def cuts(src: Path, start: float, end: float) -> list[float]:
    """Seconds where another shot begins. A cut is one big jump between two calm pictures, a flash or fast turn is not."""
    seen = [(t, im) for t, im in _pictures(src, 12, start, min(end, start + 900), (48, 27))]
    jump = [0.0] + [_differ(a[1], b[1]) for a, b in zip(seen, seen[1:])]
    out: list[float] = []
    for i in range(1, len(jump)):
        around = jump[max(1, i - 4):i] + jump[i + 1:i + 5]
        calm = sorted(around)[len(around) // 2] if around else 0
        back = _differ(seen[i - 1][1], seen[i + 1][1]) if i + 1 < len(seen) else jump[i]  # a flash goes back to the same picture
        if jump[i] > 22 and jump[i] > calm * 3 + 6 and back > 15 and (not out or seen[i][0] - out[-1] > 0.3):
            out.append(seen[i][0])
    return out


def hits(src: Path, start: float, end: float) -> list[float]:
    """Seconds where something new sounds: louder than the half second before it"""
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", f"{start:.3f}", "-t", f"{end - start:.3f}", "-i", str(src), "-vn",
                          "-af", "highpass=f=180", "-f", "s16le", "-ar", "8000", "-ac", "1", "-"], capture_output=True).stdout
    a = array.array("h", raw[:len(raw) // 2 * 2])
    step = 160  # 20 ms
    loud = [max(map(abs, a[i:i + step])) for i in range(0, len(a) - step, step)]
    out: list[float] = []
    for i in range(3, len(loud)):
        before = loud[max(0, i - 25):i]
        usual = sum(before) / len(before)
        if loud[i] > 1100 and loud[i] > usual * 2.2 and (not out or start + i * 0.02 - out[-1] > 0.18):
            out.append(start + i * 0.02)
    return out


def bursts(src: Path, start: float, end: float, zone: tuple[float, ...]) -> list[tuple[float, float]]:
    """When something moves inside the zone, from and to. For the length of a button's pop or a window that opens."""
    rate = min(60.0, _rate(src) or 30)
    last, out, since, quiet = None, [], None, 0
    t = start
    for t, im in _pictures(src, rate, start, end, (96, 54), zone):
        moved = last is not None and _differ(im, last) > 0.9
        if moved:
            since, quiet = since if since is not None else t - 1 / rate, 0
        elif since is not None:
            quiet += 1
            if quiet >= 4:
                out.append((since, t - quiet / rate))
                since = None
        last = im
    if since is not None:
        out.append((since, t))
    return out


def strip(src: Path, out: Path, start: float, end: float, zone: tuple[float, ...], most: int = 40) -> dict:
    """The zone again and again, only when it changed: a column of numbers that can be read like a table"""
    size = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", str(src)],
                          capture_output=True, text=True).stdout.strip().strip(",").split(",")
    high = max(2, round(420 * float(size[1]) * zone[3] / (float(size[0]) * zone[2])))
    every = max(0.25, (end - start) / 900)
    rows: list[tuple[float, Image.Image]] = []
    last = None
    for t, im in _pictures(src, 1 / every, start, end, (420, high), zone):
        small = im.resize((96, 54))
        if last is None or _differ(small, last) > 1.2:
            rows.append((t, im))
            last = small
            if len(rows) >= most * 4:  # a long recording: keep every second one, so the memory stays small
                rows = rows[::2]
    if len(rows) > most:  # spread them, keep the first and the last
        rows = [rows[round(i * (len(rows) - 1) / (most - 1))] for i in range(most)]
    if not rows:
        raise RuntimeError("the zone is empty. Give x,y,width,height as shares of the picture, for example 0,0.8,0.2,0.1")
    tall, cols = rows[0][1].height + 4, max(1, math.ceil(len(rows) / 14))
    per = math.ceil(len(rows) / cols)
    sheet = Image.new("RGB", (cols * 500, per * tall + 4), (24, 24, 28))
    pen = ImageDraw.Draw(sheet)
    for i, (t, im) in enumerate(rows):
        x, y = i // per * 500, i % per * tall + 4
        pen.text((x + 8, y + tall // 2 - 8), _clock(t), fill=(255, 220, 90))
        sheet.paste(im, (x + 70, y))
    sheet.save(out)
    return {"file": str(out), "changes": len(rows)}


def study(src: Path, out: Path, start: float = 0, end: float | None = None, zone: tuple[float, ...] | None = None) -> tuple[dict, list[str]]:
    if not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
        raise RuntimeError("ffmpeg is missing. Install it: winget install Gyan.FFmpeg")
    if zone and (len(zone) != 4 or min(zone) < 0 or zone[0] + zone[2] > 1.001 or zone[1] + zone[3] > 1.001 or zone[2] * zone[3] == 0):
        raise ValueError("--zone needs x,y,width,height between 0 and 1, for example 0,0.8,0.2,0.1 for the bottom left")
    last = min(end, _duration(src)) if end else _duration(src)
    if last <= start:
        raise ValueError("start is after the end of the video")
    out.mkdir(parents=True, exist_ok=True)
    length, said = last - start, []
    info: dict = {"seconds": round(length, 1)}

    got = cuts(src, start, last)
    info["cuts"] = [round(t, 2) for t in got]
    each = length / (len(got) + 1)
    if len(got) > 3 and each < 6:
        said.append(f"edited video: {len(got)} cuts, a new shot every {each:.1f} s. Good for looks and the trailer's pace, useless for waiting times")
    else:
        said.append(f"gameplay in one piece, {_clock(length)} long, so the times in it are real" + (f". The whole picture changes at {', '.join(_clock(t) for t in got[:6])}: a window, a teleport or a cut" if got else ""))

    heard = hits(src, start, last)
    info["sounds"] = [round(t, 2) for t in heard]
    if heard:
        gaps = [(b - a, a) for a, b in zip([start, *heard], [*heard, last])]
        hole, at = max(gaps)
        early = sum(t - start < 60 for t in heard)
        said.append(f"something new sounds every {length / len(heard):.1f} s, {early} times in the first minute, longest silence {hole:.1f} s from {_clock(at)}")
    else:
        said.append("no single sounds heard: no sound recorded, or music covers them")

    shots = []
    for t in [m + start for m in MOMENTS if m + start < last - 0.05]:
        one = out / f"{src.stem}_s{t - start:03.0f}.jpg"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{t:.3f}", "-i", str(src), "-frames:v", "1", "-q:v", "3", str(one)], capture_output=True)
        if one.exists():
            shots.append((f"second {t - start:g}", one))
    info["first"] = board(shots, out / f"{src.stem}_first.png", 4, 480)["file"]
    for _, one in shots:
        one.unlink()
    said.append(f"the seconds that decide, on one sheet: {info['first']}")

    if zone:
        got_strip = strip(src, out / f"{src.stem}_zone.png", start, last, zone)
        info["zone"] = got_strip["file"]
        said.append(f"{got_strip['changes']} looks at the zone with their times, read the numbers here: {got_strip['file']}")
        if length <= 15:
            moves = [(a, b) for a, b in bursts(src, start, last, zone) if b - a > 0.05]
            info["moves"] = [[round(a, 2), round(b - a, 2)] for a, b in moves]
            for a, b in moves[:8]:
                said.append(f"moves in the zone from {a:.2f} s, for {b - a:.2f} s")
        else:
            said.append("for the length of a motion: stand still in the game, record it, then the same zone with --start and --end around it, 15 seconds or less")
    return info, said


def _line(x: list[float], y: list[float]) -> tuple[float, float]:
    n, mx, my = len(x), sum(x) / len(x), sum(y) / len(y)
    down = sum((a - mx) ** 2 for a in x)
    k = sum((x[i] - mx) * (y[i] - my) for i in range(n)) / down if down else 0
    return k, my - k * mx


def curve(prices: list[float], minutes: list[float] | None = None) -> tuple[dict, list[str]]:
    """Which rule is behind a row of prices? Prices in the order you can buy them."""
    if len(prices) < 3 or min(prices) <= 0:
        raise ValueError("at least three prices above 0, in the order you buy them. Leave a free first thing out")
    n = len(prices)
    step = [float(i + 1) for i in range(n)]
    logs = [math.log(p) for p in prices]
    k, b = _line(step, logs)
    p, c = _line([math.log(s) for s in step], logs)
    m, d = _line(step, prices)
    # the three rules, each as (what it is, price of thing number i)
    rules = {
        "times": (f"each costs {math.exp(k):.2f} times the one before", [math.exp(k * i + b) for i in range(1, n + 4)]),
        "power": (f"number of the thing to the power of {p:.2f}, times {math.exp(c):.3g}", [math.exp(c) * i ** p for i in range(1, n + 4)]),
        "plus": (f"each costs {m:.3g} more than the one before", [m * i + d for i in range(1, n + 4)]),
    }

    def off(name: str) -> float:
        return max(abs(a - q) / q for a, q in zip(rules[name][1], prices))
    best = min(rules, key=off)
    steps = [b / a for a, b in zip(prices, prices[1:])]
    info: dict = {"rule": best, "off": round(off(best), 3), "steps": [round(s, 2) for s in steps], "next": [float(f"{v:.3g}") for v in rules[best][1][n:]]}
    said = ["from one to the next: " + ", ".join(f"x{s:.2f}" for s in steps),
            f"closest rule: {rules[best][0]} (at most {off(best):.0%} off)"]
    if off(best) > 0.35:
        said.append("no simple rule fits. Prices set by hand, or two groups: try the cheap and the expensive ones alone")
    else:
        said.append("with it the next three would cost about " + ", ".join(f"{v:,.0f}" for v in info["next"]))
    big = max(steps)
    if big > 2.5 * sorted(steps)[len(steps) // 2]:
        said.append(f"a wall: x{big:.1f} before number {steps.index(big) + 2}. What do they sell or unlock there?")
    if minutes:
        if len(minutes) != n or any(b <= a for a, b in zip(minutes, minutes[1:])):
            raise ValueError("--minutes needs one rising time for each price: when you could buy it")
        waits = [b - a for a, b in zip(minutes, minutes[1:])]
        earn = [q / w for q, w in zip(prices[1:], waits)]
        info |= {"waits": waits, "per_minute": [float(f"{e:.3g}") for e in earn]}
        said.append("waiting, in minutes: " + ", ".join(f"{w:g}" for w in waits) + f". The longest: {max(waits):g}")
        said.append("so you earned about, for each minute: " + ", ".join(f"{e:,.0f}" for e in earn))
    return info, said
