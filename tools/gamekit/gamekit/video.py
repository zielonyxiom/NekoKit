# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit video: a cut list (json) -> finished video with crop moves, captions, voice, music and even loudness."""
from __future__ import annotations

import json
import math
import random
import shutil
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

from .frames import _duration, _rate, board, still

EFFECTS = {"punch", "flash", "shake", "fade"}
FONTS = ["C:/Windows/Fonts/ariblk.ttf", "C:/Windows/Fonts/arialbd.ttf", "/System/Library/Fonts/Supplemental/Arial Black.ttf",
         "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"]


def _pair(v: float | list[float]) -> tuple[float, float]:
    return (float(v[0]), float(v[1])) if isinstance(v, list) else (float(v), float(v))


def _font(plan: dict, root: Path, size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    if plan.get("font"):
        return ImageFont.truetype(str(root / plan["font"]), size)
    for f in FONTS:
        if Path(f).exists():
            return ImageFont.truetype(f, size)
    return ImageFont.load_default(size)


def load(file: Path) -> tuple[dict, list[str]]:
    """Read the plan and say everything that is wrong at once, before minutes of rendering."""
    plan = json.loads(file.read_text(encoding="utf-8"))
    root, wrong, notes = file.parent, [], []
    shots = plan.get("shots") or []
    if not shots:
        wrong.append("no shots")
    plan.setdefault("size", [1080, 1920])
    plan.setdefault("fps", 30)
    if any(v % 2 for v in plan["size"]):
        wrong.append("size: both numbers must be even")
    for i, s in enumerate(shots, 1):
        f = root / s.get("file", "")
        length = s.get("length", 0)
        if not s.get("file") or not f.is_file():
            wrong.append(f"shot {i}: {s.get('file')} not found")
        elif length <= 0:
            wrong.append(f"shot {i}: needs a length above 0")
        elif f.suffix.lower() not in {".png", ".jpg", ".jpeg", ".webp"} and s.get("start", 0) + length > _duration(f) + 0.05:
            wrong.append(f"shot {i}: {s['file']} ends at {_duration(f):.1f} s")
        if s.get("effect") and s["effect"] not in EFFECTS:
            wrong.append(f"shot {i}: effect must be one of {', '.join(sorted(EFFECTS))}")
        if min(_pair(s.get("zoom", 1))) < 1:
            wrong.append(f"shot {i}: zoom must be 1 or more")
        if s.get("dissolve", 0) < 0 or s.get("dissolve", 0) > length:
            wrong.append(f"shot {i}: dissolve must be between 0 and its length")
        if i == 1 and s.get("dissolve"):
            wrong.append("shot 1: nothing to dissolve from")
    for i, s in enumerate(plan.get("sounds", []), 1):
        if not s.get("file") or not (root / s["file"]).is_file():
            wrong.append(f"sound {i}: {s.get('file')} not found")
        elif not isinstance(s.get("at"), (int, float)) or s["at"] < 0:
            wrong.append(f"sound {i}: 'at' must be a second of the video")
    if plan.get("bars") and plan["bars"] < plan["size"][0] / plan["size"][1]:
        wrong.append(f"bars: {plan['bars']} is the shape of the picture between them and must be wider than the video, 2.39 for example")
    for key in ("voice", "music", "font"):
        if plan.get(key) and not (root / plan[key]).is_file():
            wrong.append(f"{key}: {plan[key]} not found")
    if wrong:
        raise ValueError("; ".join(wrong))
    total = sum(s["length"] for s in shots)
    for i, s in enumerate(plan.get("sounds", []), 1):
        if s["at"] >= total:
            notes.append(f"sound {i}: {s['file']} starts after the end")
    for c in plan.get("captions", []):
        if not 0 <= c["at"] < c["end"]:
            raise ValueError(f"caption '{c['text']}': end must be after at")
        if c["end"] > total + 0.05:
            notes.append(f"caption '{c['text']}' ends after the video")
        if len(c["text"].split()) > 4:
            notes.append(f"caption '{c['text']}' is long, 1 to 3 words read better")
    if plan.get("for") == "roblox":
        if plan.get("voice"):
            notes.append("Roblox page videos may not have a voice-over")
        if total > 30:
            notes.append(f"{total:.0f} s: Roblox's help page says up to 30 s, the upload page shows the limit you really have")
        if plan["size"][0] * 9 != plan["size"][1] * 16:
            notes.append("Roblox page videos are 16:9")
    elif total > 180:
        notes.append(f"{total:.0f} s: YouTube Shorts end at 3 minutes")
    return plan, notes


def _caption(c: dict, plan: dict, root: Path) -> Image.Image:
    """Text with outline and soft shadow, drawn once per caption."""
    W, H = plan["size"]
    size = round(plan.get("caption_size", 0.088 * min(W, H)))
    font, stroke = _font(plan, root, size), max(3, round(size * 0.12))
    words, gap = c["text"].split(), size * 0.28
    lines: list[list[str]] = [[]]
    for w in words:
        if lines[-1] and font.getlength(" ".join([*lines[-1], w])) > W * 0.82:
            lines.append([])
        lines[-1].append(w)
    pad, row = stroke * 4, round(size * 1.18)
    im = Image.new("RGBA", (W, row * len(lines) + pad * 2), (0, 0, 0, 0))
    pen = ImageDraw.Draw(im)
    for n, line in enumerate(lines):
        x = (W - sum(font.getlength(w) for w in line) - gap * (len(line) - 1)) / 2
        for w in line:
            hot = c.get("key") and w.strip(".,!?").lower() == c["key"].lower()
            pen.text((x, pad + n * row), w, font=font, fill=c.get("color", "#FFD23F") if hot else "#FFFFFF", stroke_width=stroke, stroke_fill="#0B0B0F")
            x += font.getlength(w) + gap
    shade = Image.new("RGBA", im.size, (0, 0, 0, 0))
    shade.putalpha(im.getchannel("A").filter(ImageFilter.GaussianBlur(size * 0.12)).point(lambda v: v * 0.6))
    under = Image.new("RGBA", im.size, (0, 0, 0, 0))
    under.paste(shade, (0, round(size * 0.07)))
    return Image.alpha_composite(under, im)


def _frames_of(shot: dict, root: Path, W: int, H: int, fps: int, count: int):
    """The source, scaled so it covers the picture even at the widest zoom."""
    f = root / shot["file"]
    z = max(_pair(shot.get("zoom", 1))) + (0.08 if shot.get("effect") in ("punch", "shake") else 0)
    if f.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp"}:
        with Image.open(f) as im:
            im = im.convert("RGB")
            k = max(W / im.width, H / im.height) * z
            im = im.resize((math.ceil(im.width * k), math.ceil(im.height * k)), Image.LANCZOS)
        for _ in range(count):
            yield im
        return
    probe = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height:stream_side_data=rotation",
                            "-of", "json", str(f)], capture_output=True, text=True, check=True)
    info = json.loads(probe.stdout)["streams"][0]
    w, h = info["width"], info["height"]
    if any(abs(int(d.get("rotation", 0))) in (90, 270) for d in info.get("side_data_list", [])):
        w, h = h, w  # phone videos are stored lying down
    k = max(W / w, H / h) * z
    w, h = math.ceil(w * k / 2) * 2, math.ceil(h * k / 2) * 2
    # Screen recordings are almost never exactly 30 pictures a second. Making them fit doubles one every now and then, and
    # the eye sees a stutter. So when the speed is close, every picture is taken once, as it is.
    rate, left = _rate(f), _duration(f) - shot.get("start", 0)
    close = abs(rate - fps) <= fps * 0.06 and left * rate >= count
    pace = f"setpts=N/({fps}*TB)" if close else f"fps={fps}"
    run = subprocess.Popen(["ffmpeg", "-v", "error", "-ss", str(shot.get("start", 0)), "-i", str(f), "-vf", f"{pace},scale={w}:{h}",
                            "-frames:v", str(count), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
    last = None
    try:
        for _ in range(count):
            raw = run.stdout.read(w * h * 3)  # type: ignore[union-attr]
            if len(raw) == w * h * 3:
                last = Image.frombytes("RGB", (w, h), raw)
            if last is None:
                raise RuntimeError(f"no picture could be read from {f.name}")
            yield last
    finally:
        run.stdout.close()  # type: ignore[union-attr]
        run.kill()
        run.wait()


def _view(im: Image.Image, shot: dict, t: float, since: float, W: int, H: int, dice: random.Random) -> Image.Image:
    ease = t * t * (3 - 2 * t)
    x0, x1 = _pair(shot.get("x", 0.5))
    y0, y1 = _pair(shot.get("y", 0.5))
    z0, z1 = _pair(shot.get("zoom", 1))
    zoom, effect = z0 + (z1 - z0) * ease, shot.get("effect")
    if effect == "punch":
        zoom += 0.08 * math.exp(-since * 9)
    if effect == "shake":
        zoom += 0.04
    k = max(W / im.width, H / im.height)  # smallest scale that still fills the picture
    w, h = min(im.width, W / k / zoom), min(im.height, H / k / zoom)
    x, y = (im.width - w) * (x0 + (x1 - x0) * ease), (im.height - h) * (y0 + (y1 - y0) * ease)
    if effect == "shake":
        push = 0.018 * W * math.exp(-since * 6)
        x += dice.uniform(-push, push)
        y += dice.uniform(-push, push)
    x, y = max(0, min(im.width - w, x)), max(0, min(im.height - h, y))
    out = im.resize((W, H), Image.BILINEAR, box=(x, y, x + w, y + h))
    if effect == "flash" and since < 0.12:
        out = Image.blend(out, Image.new("RGB", (W, H), (255, 255, 255)), 0.75 * (1 - since / 0.12))
    if effect == "fade" and since < 0.4:
        out = Image.blend(Image.new("RGB", (W, H)), out, since / 0.4)
    return out


def _bars(im: Image.Image, shape: float | None) -> Image.Image:
    """Black above and below, so that the picture between has this shape"""
    if shape:
        high = round((im.height - im.width / shape) / 2)
        im.paste((0, 0, 0), (0, 0, im.width, high))
        im.paste((0, 0, 0), (0, im.height - high, im.width, im.height))
    return im


def _sound(plan: dict, root: Path, total: float) -> tuple[list[str], str]:
    """ffmpeg inputs and filter for the mix. Input 0 is the picture."""
    args: list[str] = []
    parts: list[str] = []
    mix: list[str] = []
    n, at = 1, 0.0
    for s in plan["shots"]:
        if s.get("sound_db") is not None:
            args += ["-ss", str(s.get("start", 0)), "-t", str(s["length"]), "-i", str(root / s["file"])]
            parts.append(f"[{n}:a]volume={s['sound_db']}dB,aresample=48000,aformat=channel_layouts=stereo,adelay={round(at * 1000)}:all=1[s{n}]")
            mix.append(f"[s{n}]")
            n += 1
        at += s["length"]
    for s in plan.get("sounds", []):
        args += (["-ss", str(s["start"])] if s.get("start") else []) + (["-t", str(s["length"])] if s.get("length") else []) + ["-i", str(root / s["file"])]
        pan = max(-1.0, min(1.0, s.get("pan", 0)))
        parts.append(f"[{n}:a]volume={s.get('db', -6)}dB,aresample=48000,aformat=channel_layouts=stereo,"
                     f"pan=stereo|c0={min(1, 1 - pan):.3f}*c0|c1={min(1, 1 + pan):.3f}*c1,adelay={round(s['at'] * 1000)}:all=1[s{n}]")
        mix.append(f"[s{n}]")
        n += 1
    voice = None
    if plan.get("voice"):
        args += ["-i", str(root / plan["voice"])]
        parts.append(f"[{n}:a]aresample=48000,aformat=channel_layouts=stereo,apad,atrim=0:{total},asplit[voice][key]")
        mix.append("[voice]")
        voice = "[key]"
        n += 1
    if plan.get("music"):
        late = min(plan.get("music_at", 0), total)  # before it only the sounds: a scene without music, then it starts on a cut
        args += ["-stream_loop", "-1", "-ss", str(plan.get("music_start", 0)), "-i", str(root / plan["music"])]
        parts.append(f"[{n}:a]volume={plan.get('music_db', -18)}dB,aresample=48000,aformat=channel_layouts=stereo,atrim=0:{total - late},asetpts=PTS-STARTPTS,adelay={round(late * 1000)}:all=1,"
                     f"afade=t=out:st={max(0, total - 0.6)}:d=0.6[music]")
        if voice:
            parts.append(f"[music]{voice}sidechaincompress=threshold=0.03:ratio=6:attack=15:release=250[soft]")
            mix.append("[soft]")
        else:
            mix.append("[music]")
    elif voice:
        parts.append(f"{voice}anullsink")
    if not mix:
        return [], ""
    parts.append(f"{''.join(mix)}amix=inputs={len(mix)}:normalize=0,apad,atrim=0:{total},loudnorm=I=-14:TP=-1.2:LRA=11,aresample=48000[out]")
    return args, ";".join(parts)


def _streams_audio(f: Path) -> bool:
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a", "-show_entries", "stream=index", "-of", "csv=p=0", str(f)], capture_output=True, text=True)
    return bool(out.stdout.strip())


def render(file: Path, out: Path, stills: bool = False) -> dict:
    if not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
        raise RuntimeError("ffmpeg is missing. Install it: winget install Gyan.FFmpeg")
    plan, notes = load(file)
    root, (W, H), fps = file.parent, plan["size"], plan["fps"]
    for i, s in enumerate(plan["shots"], 1):
        if s.get("sound_db") is not None and not _streams_audio(root / s["file"]):
            notes.append(f"shot {i}: {s['file']} has no sound")
            s["sound_db"] = None
    texts = [(c, _caption(c, plan, root)) for c in plan.get("captions", [])]
    # cut points are rounded from the running time, so many short shots don't drift away from the voice
    cuts, at = [0], 0.0
    for s in plan["shots"]:
        at += s["length"]
        cuts.append(round(at * fps))
    total, dice = cuts[-1] / fps, random.Random(7)
    out.parent.mkdir(parents=True, exist_ok=True)

    def finish(im: Image.Image, now: float) -> Image.Image:
        for c, art in texts:
            if c["at"] <= now < c["end"]:
                k = min(1.0, 0.82 + 0.18 * (now - c["at"]) / 0.08)
                art = art if k >= 1 else art.resize((round(art.width * k), round(art.height * k)), Image.BILINEAR)
                y = round(H * c.get("y", plan.get("caption_y", 0.64 if H > W else 0.8)) - art.height / 2)
                im.paste(art, ((W - art.width) // 2, y), art)
        return im

    if stills:
        folder, items = out.with_suffix(""), []
        folder.mkdir(parents=True, exist_ok=True)
        for i, s in enumerate(plan["shots"]):
            half = s["length"] / 2
            one = {**s, "start": s.get("start", 0) + half}
            im = next(iter(_frames_of(one, root, W, H, fps, 1)))
            shot = folder / f"shot_{i + 1:02d}.jpg"
            finish(_bars(_view(im, s, 0.5, half, W, H, dice), plan.get("bars")), cuts[i] / fps + half).save(shot, quality=88)
            items.append((f"{cuts[i] / fps:.1f} s", shot))
        return {**board(items, folder / "board.png", 6 if H > W else 4, 220 if H > W else 420), "seconds": round(total, 2), "notes": notes}

    audio, mix = _sound(plan, root, total)
    cmd = ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(fps), "-i", "-", *audio]
    cmd += ["-filter_complex", mix, "-map", "0:v", "-map", "[out]", "-c:a", "aac", "-b:a", "192k"] if mix else ["-map", "0:v"]
    cmd += ["-c:v", "libx264", "-preset", "medium", "-crf", str(plan.get("crf", 19)), "-pix_fmt", "yuv420p", "-movflags", "+faststart", "-t", str(total), str(out)]
    run = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    try:
        tail: list[Image.Image] = []
        for i, s in enumerate(plan["shots"]):
            count = cuts[i + 1] - cuts[i]
            # the next shot melts into this one: a few pictures more of it, and they keep moving
            more = round(plan["shots"][i + 1].get("dissolve", 0) * fps) if i + 1 < len(plan["shots"]) else 0
            keep: list[Image.Image] = []
            for n, im in enumerate(_frames_of(s, root, W, H, fps, count + more)):
                frame = _view(im, s, min(1, n / max(1, count - 1)), n / fps, W, H, dice)
                if n >= count:
                    keep.append(frame)
                    continue
                if n < len(tail):
                    k = (n + 1) / (len(tail) + 1)
                    frame = Image.blend(tail[n], frame, k * k * (3 - 2 * k))
                run.stdin.write(finish(_bars(frame, plan.get("bars")), (cuts[i] + n) / fps).tobytes())  # type: ignore[union-attr]
            tail = keep
        run.stdin.close()  # type: ignore[union-attr]
    except BrokenPipeError:
        pass
    except BaseException:
        run.kill()
        raise
    if run.wait() != 0:
        raise RuntimeError("ffmpeg could not write the video, see the message above")
    mb = out.stat().st_size / 1e6
    if mb > 100:
        notes.append(f"{mb:.0f} MB: Roblox refused files over 100 MB when we tried. Raise crf in the plan")
    doubles = still(out)["doubles"]
    if len(doubles) > 2:
        notes.append(f"{len(doubles)} doubled pictures, it stutters there: {', '.join(f'{t:.1f} s' for t in doubles[:6])}. Look at your clips with: gamekit clip")
    if not mix:
        notes.append("no sound: add voice, music, or sound_db to a shot")
    return {"file": str(out), "seconds": round(total, 2), "mb": round(mb, 1), "shots": len(plan["shots"]), "notes": notes}
