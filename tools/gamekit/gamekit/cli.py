# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit: command line entry point."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from . import __version__
from .cats import banner
from .common import AUDIO_EXT, IMAGE_EXT, Report, collect, out_path


def _out_mode(a: argparse.Namespace) -> str:
    return "overwrite" if a.output == "overwrite" else ("prefix" if a.output == "prefix" else "folder")


def cmd_pixel_fix(a: argparse.Namespace) -> int:
    from .pixelfix import fix_file
    rep = Report("pixel-fix")
    for f in collect(a.paths, IMAGE_EXT, a.recursive):
        try:
            dst = out_path(f, _out_mode(a), ".png", "fixed")
            (rep.ok if fix_file(f, dst, a.threshold) else rep.skipped).append(str(dst if dst.exists() else f))
        except Exception as e:  # noqa: BLE001
            rep.fail(f, str(e))
    return rep.emit(a.json)


def cmd_audio(a: argparse.Namespace) -> int:
    from .audio import process
    rep = Report("audio")
    ext = "." + a.convert.lstrip(".") if a.convert else None
    for f in collect(a.paths, AUDIO_EXT, a.recursive):
        try:
            dst = out_path(f, _out_mode(a), ext or f.suffix, "normalized")
            if dst.resolve() == f.resolve():
                dst = f.with_name(f.stem + ".gamekit.tmp" + f.suffix)
                info = process(f, dst, a.target, a.ceiling, a.mono, a.rate, a.trim)
                dst.replace(f)
                dst = f
            else:
                info = process(f, dst, a.target, a.ceiling, a.mono, a.rate, a.trim)
            rep.ok.append(f"{dst}  (gain {info['gain_db']:+.1f} dB)")
            rep.data[str(dst)] = info
        except Exception as e:  # noqa: BLE001
            rep.fail(f, str(e))
    return rep.emit(a.json)


def cmd_icon(a: argparse.Namespace) -> int:
    from .images import icon
    rep = Report("icon")
    for f in collect(a.paths, IMAGE_EXT | {".jpg", ".jpeg"}, False):
        try:
            info = icon(f, Path(a.out), a.circle)
            rep.ok.append(str(f))
            rep.data[f.name] = info
            rep.notes += [f"{f.name}: {t}" for t in info["advice"]]
        except Exception as e:  # noqa: BLE001
            rep.fail(f, str(e))
    return rep.emit(a.json)


def cmd_thumb(a: argparse.Namespace) -> int:
    from .images import thumbnail
    rep = Report("thumb")
    for f in collect(a.paths, IMAGE_EXT | {".jpg", ".jpeg"}, False):
        try:
            info = thumbnail(f, Path(a.out))
            rep.ok.append(str(f))
            rep.data[f.name] = info
            rep.notes += [f"{f.name}: {t}" for t in info["advice"]]
        except Exception as e:  # noqa: BLE001
            rep.fail(f, str(e))
    return rep.emit(a.json)


def cmd_palette(a: argparse.Namespace) -> int:
    from .images import luau_palette, palette, swatch
    files = collect(a.paths, IMAGE_EXT | {".jpg", ".jpeg"}, a.recursive)
    rep = Report("palette")
    try:
        colors = palette(files, a.k)
        rep.data["colors"] = colors
        if a.swatch:
            swatch(colors, Path(a.swatch))
            rep.ok.append(a.swatch)
        if not a.json:
            for c in colors:
                print(f"  {c['hex']}  {c['share'] * 100:5.1f}%")
            print("\n  -- paste into src/shared/Presets/Palettes.luau")
            print("  " + luau_palette(a.name, colors))
    except Exception as e:  # noqa: BLE001
        rep.fail(", ".join(map(str, files)) or "(no images)", str(e))
    return rep.emit(a.json)


def cmd_sheet(a: argparse.Namespace) -> int:
    from .images import sheet
    rep = Report("sheet")
    files = collect(a.paths, IMAGE_EXT, a.recursive)
    try:
        info = sheet(files, Path(a.out), a.cell, a.pad)
        rep.ok += [a.out, str(Path(a.out).with_suffix(".luau"))]
        rep.data = info
    except Exception as e:  # noqa: BLE001
        rep.fail(a.out, str(e))
    return rep.emit(a.json)


def cmd_lint(a: argparse.Namespace) -> int:
    from .lint import lint
    root = Path(a.root).resolve()
    findings = lint([Path(p) for p in a.paths], root)
    errors = [f for f in findings if f.severity == "error"]
    if a.json:
        print(json.dumps([f.__dict__ for f in findings], indent=2))
    else:
        for f in findings:
            print(f)
        print(f"lint: {len(errors)} errors, {len(findings) - len(errors)} warnings")
    return 1 if errors else 0


def cmd_new(a: argparse.Namespace) -> int:
    from .scaffold import new_game
    try:
        steps = new_game(Path(a.dest), a.name, a.port, a.ai)
    except (OSError, ValueError) as e:
        print(f"  ✗ {e}")
        return 1
    print(f"created {a.dest}\nnext:")
    for s in steps:
        print(f"  {s}")
    return 0


def cmd_add(a: argparse.Namespace) -> int:
    from .scaffold import add_to_game
    try:
        made, kept, steps = add_to_game(Path(a.dest), a.ai)
    except (OSError, ValueError) as e:
        print(f"  ✗ {e}")
        return 1
    print(f"added {len(made)} files to {a.dest}, kept {len(kept)} that were already there")
    for k in kept[:20]:
        print(f"  kept {k}")
    print("next:")
    for s in steps:
        print(f"  {s}")
    return 0


def cmd_frames(a: argparse.Namespace) -> int:
    from .frames import frames
    rep = Report("frames")
    for f in map(Path, a.paths):
        try:
            info = frames(f, Path(a.out) / f.stem, a.count, a.start, a.end, a.cols, a.wide)
            rep.ok.append(info["file"])
            rep.data[f.name] = info
        except Exception as e:  # noqa: BLE001
            rep.fail(f, str(e))
    return rep.emit(a.json)


def cmd_board(a: argparse.Namespace) -> int:
    from .frames import board
    rep = Report("board")
    try:
        files = collect(a.paths, IMAGE_EXT | {".jpg", ".jpeg"}, a.recursive)
        rep.data = board([(f.stem, f) for f in files], Path(a.out), a.cols, a.wide)
        rep.ok.append(a.out)
    except Exception as e:  # noqa: BLE001
        rep.fail(a.out, str(e))
    return rep.emit(a.json)


def cmd_gradient(a: argparse.Namespace) -> int:
    from .color import draw, luau_gradient, ramp
    rep = Report("gradient")
    try:
        colors = ramp(a.start, a.end, a.steps, a.mode)
        rep.data["colors"] = colors
        if a.out:
            draw(colors, Path(a.out))
            rep.ok.append(a.out)
        if not a.json:
            print("  " + "  ".join(colors))
            print("\n  -- paste into src/shared/Presets/Gradients.luau")
            print("  " + luau_gradient(a.name, colors, a.rotation))
    except (OSError, ValueError) as e:
        rep.fail(f"{a.start} {a.end}", str(e))
    return rep.emit(a.json)


def cmd_swirl(a: argparse.Namespace) -> int:
    from .swirl import make
    rep = Report("swirl")
    try:
        rep.ok.append(str(make(a.colors, Path(a.out), a.size, a.seed, a.fold)))
    except (OSError, ValueError) as e:
        rep.fail(a.out, str(e))
    return rep.emit(a.json)


def cmd_contrast(a: argparse.Namespace) -> int:
    from .color import contrast
    rep = Report("contrast")
    try:
        ratio = min(contrast(a.text, b) for b in a.behind)
        rep.data["ratio"] = round(ratio, 2)
        rep.notes.append(f"{ratio:.1f} to 1: " + ("good for all text" if ratio >= 4.5 else "only for large titles" if ratio >= 3 else "too weak, use another color or an outline"))
        rep.ok.append(a.text)
    except ValueError as e:
        rep.fail(a.text, str(e))
    return rep.emit(a.json)


def cmd_pack(a: argparse.Namespace) -> int:
    from .pack import pack
    rep = Report("pack")
    try:
        info = pack(Path(a.folder), a.name, Path(a.out), a.cols)
        rep.data = info
        rep.notes = info["notes"]
        rep.ok += [info["folder"], info["zip"]]
    except (OSError, ValueError) as e:
        rep.fail(a.folder, str(e))
    return rep.emit(a.json)


def cmd_video(a: argparse.Namespace) -> int:
    from .video import render
    rep = Report("video")
    try:
        info = render(Path(a.plan), Path(a.out), a.stills)
        rep.data = info
        rep.notes = info["notes"]
        rep.ok.append(info["file"])
    except (OSError, ValueError, KeyError, RuntimeError) as e:
        rep.fail(a.plan, f"{e!r}" if isinstance(e, KeyError) else str(e))
    return rep.emit(a.json)


def cmd_brain(a: argparse.Namespace) -> int:
    from .brain import check, make
    rep = Report("brain")
    try:
        if a.check:
            rep.notes = check(Path(a.folder))
            rep.ok.append(a.folder)
        else:
            made, kept = make(Path(a.folder))
            rep.ok.append(f"{a.folder}: {len(made)} new files, {len(kept)} were already there")
            rep.notes.append("Obsidian: Open folder as vault, then choose this folder")
    except (OSError, ValueError) as e:
        rep.fail(a.folder, str(e))
    return rep.emit(a.json)


def cmd_gui(a: argparse.Namespace) -> int:
    from .gui import presets, put
    rep = Report("gui")
    try:
        if a.preset and not a.dest:
            raise ValueError("which game? gamekit gui <preset> <folder of your game>")
        if a.preset:
            made, kept, rep.notes = put(a.preset, Path(a.dest))
            rep.ok.append(f"{a.dest}: {len(made)} new files, {len(kept)} were already there")
        else:
            rep.data = presets()
            rep.ok = [f"{k}: {v['name']}, for {v['for']} ({', '.join(v['screens'])})" for k, v in rep.data.items()]
    except (OSError, ValueError) as e:
        rep.fail(a.preset or "gui-styles", str(e))
    return rep.emit(a.json)


def cmd_ai(a: argparse.Namespace) -> int:
    from .ai import pick, sync
    rep = Report("ai")
    try:
        changed, rep.ok, rep.notes = sync(Path(a.folder), pick(a.ai), a.check)
        if a.check:
            for c in changed:
                rep.fail(c, "missing or old. Run it without --check")
        else:
            rep.ok += changed
    except (OSError, ValueError) as e:
        rep.fail(a.folder, str(e))
    return rep.emit(a.json)


def cmd_keep(a: argparse.Namespace) -> int:
    from .keep import check
    rep = Report("keep")
    try:
        fine, moved = check(Path(a.folder))
        rep.ok = fine
        for m in moved:
            rep.fail("moved", m)
        if not fine and not moved:
            rep.notes.append("no pins under ## Keep in docs/BRIEF.md, so nothing was checked")
    except OSError as e:
        rep.fail(a.folder, str(e))
    return rep.emit(a.json)


def cmd_doctor(a: argparse.Namespace) -> int:
    from .doctor import check
    rows = check()
    if a.json:
        print(json.dumps(rows, indent=2))
    else:
        for r in rows:
            mark = "✓" if r["ok"] else "✗"
            print(f"  {mark} {r['tool']:<9} {r['job']:<34} {r['version'] or r['fix']}")
    return 0 if all(r["ok"] for r in rows) else 1


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(prog="gamekit", description="Prep kit for Roblox games.")
    p.add_argument("--version", action="version", version=f"NekoKit, gamekit {__version__}")
    sub = p.add_subparsers(dest="cmd", required=True)

    def files(sp: argparse.ArgumentParser, out: bool = True) -> None:
        sp.add_argument("paths", nargs="+")
        sp.add_argument("-r", "--recursive", action="store_true")
        sp.add_argument("--json", action="store_true")
        if out:
            sp.add_argument("-o", "--output", choices=["folder", "overwrite", "prefix"], default="folder",
                            help="folder: write to a sibling folder (default); overwrite; prefix: fixed_name")

    s = sub.add_parser("pixel-fix", help="fill transparent pixels with the nearest edge color (no fringes)")
    files(s)
    s.add_argument("--threshold", type=int, default=0, help="alpha at or below this counts as transparent")
    s.set_defaults(fn=cmd_pixel_fix)

    s = sub.add_parser("audio", help="normalize loudness and convert (ffmpeg)")
    files(s)
    s.add_argument("--target", type=float, default=-14.0, help="RMS target dBFS (default -14)")
    s.add_argument("--ceiling", type=float, default=-1.0, help="peak ceiling dBFS (default -1)")
    s.add_argument("--convert", choices=["ogg", "mp3", "wav", "flac"])
    s.add_argument("--mono", action="store_true")
    s.add_argument("--rate", type=int)
    s.add_argument("--trim", action="store_true", help="trim leading/trailing silence")
    s.set_defaults(fn=cmd_audio)

    s = sub.add_parser("icon", help="512 icon + 150 px feed preview (+ circle for passes/badges) + checks")
    s.add_argument("paths", nargs="+")
    s.add_argument("--out", default="export/icons")
    s.add_argument("--circle", action="store_true")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_icon)

    s = sub.add_parser("thumb", help="1920x1080 thumbnail + safe-zone overlay + checks")
    s.add_argument("paths", nargs="+")
    s.add_argument("--out", default="export/thumbnails")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_thumb)

    s = sub.add_parser("palette", help="extract a 5-color palette (k-means) from reference images")
    files(s, out=False)
    s.add_argument("-k", type=int, default=5)
    s.add_argument("--name", default="NewPalette")
    s.add_argument("--swatch", help="write a swatch PNG here")
    s.set_defaults(fn=cmd_palette)

    s = sub.add_parser("sheet", help="pack sprites into a ≤1024 sheet + Luau rect map")
    files(s, out=False)
    s.add_argument("--out", default="export/sheet.png")
    s.add_argument("--cell", type=int)
    s.add_argument("--pad", type=int, default=2)
    s.set_defaults(fn=cmd_sheet)

    s = sub.add_parser("lint", help="Roblox-specific Luau checks (strict, remotes, yields, deprecated)")
    s.add_argument("paths", nargs="*", default=["src"])
    s.add_argument("--root", default=".")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_lint)

    ais = "all, or a list like claude,codex,cursor,gemini,antigravity,copilot,opencode,windsurf,cline"
    s = sub.add_parser("new", help="create a new game folder: code, rules, skills, agents, docs, tools")
    s.add_argument("name")
    s.add_argument("dest")
    s.add_argument("--port", type=int, default=34872)
    s.add_argument("--ai", default="all", help=ais)
    s.set_defaults(fn=cmd_new)

    s = sub.add_parser("add", help="add rules, skills, agents, docs and tools to a game you already have (never overwrites)")
    s.add_argument("dest")
    s.add_argument("--ai", default="all", help=ais)
    s.set_defaults(fn=cmd_add)

    s = sub.add_parser("ai", help="same rules, skills and helper agents for Claude Code, Codex, Cursor, Gemini and others")
    s.add_argument("folder", nargs="?", default=".")
    s.add_argument("--for", dest="ai", default="all", help=ais)
    s.add_argument("--check", action="store_true", help="only look")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_ai)

    s = sub.add_parser("frames", help="video -> numbered frames + one contact sheet the agent can look at (ffmpeg)")
    s.add_argument("paths", nargs="+")
    s.add_argument("--out", default="docs/references/frames")
    s.add_argument("--count", type=int, default=16)
    s.add_argument("--start", type=float, default=0.0, help="seconds")
    s.add_argument("--end", type=float, help="seconds")
    s.add_argument("--cols", type=int, default=4)
    s.add_argument("--wide", type=int, default=480)
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_frames)

    s = sub.add_parser("board", help="screenshots or references -> one numbered contact sheet")
    files(s, out=False)
    s.add_argument("--out", default="docs/references/board.png")
    s.add_argument("--cols", type=int, default=4)
    s.add_argument("--wide", type=int, default=480)
    s.set_defaults(fn=cmd_board)

    s = sub.add_parser("gradient", help="two colors -> steps that don't turn grey in the middle (OKLab), as a Luau line")
    s.add_argument("start")
    s.add_argument("end")
    s.add_argument("--steps", type=int, default=5)
    s.add_argument("--mode", choices=["lab", "wheel"], default="lab", help="lab: calm, no new hues; wheel: around the color wheel")
    s.add_argument("--rotation", type=int, default=90)
    s.add_argument("--name", default="NewGradient")
    s.add_argument("--out", help="write a comparison PNG here (top: plain mix, bottom: this one)")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_gradient)

    s = sub.add_parser("swirl", help="your colors -> a seamless swirl finish for blades, pets, cars, gems")
    s.add_argument("colors", nargs="+", help="2 to 6, dark to light, like \"#020A3A\"")
    s.add_argument("--out", required=True, help="PNG to write")
    s.add_argument("--size", type=int, default=1024)
    s.add_argument("--seed", type=int, default=1, help="another number, another pattern")
    s.add_argument("--fold", type=float, default=1.0, help="0 clouds, 1 swirls, 2 wild")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_swirl)

    s = sub.add_parser("contrast", help="can this text be read on this background? (give both ends of a gradient)")
    s.add_argument("text")
    s.add_argument("behind", nargs="+")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_contrast)

    s = sub.add_parser("pack", help="folders of model pictures -> art pack for a picture model: overview, readme, zip")
    s.add_argument("folder")
    s.add_argument("--name", required=True, help="name of the game")
    s.add_argument("--out", default="export/art-pack")
    s.add_argument("--cols", type=int, default=5)
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_pack)

    s = sub.add_parser("video", help="cut list (json) -> Short or trailer with captions, voice and music (ffmpeg)")
    s.add_argument("plan")
    s.add_argument("--out", default="export/video.mp4")
    s.add_argument("--stills", action="store_true", help="only one picture per cut and a contact sheet, to check first")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_video)

    s = sub.add_parser("brain", help="second brain for Obsidian: copy the empty vault, or --check the links of yours")
    s.add_argument("folder")
    s.add_argument("--check", action="store_true", help="only look: broken links, lonely notes, double names")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_brain)

    s = sub.add_parser("gui", help="ready GUI presets: list them, or put one into a game (never overwrites)")
    s.add_argument("preset", nargs="?", help="for example jelly-pop; without it you get the list")
    s.add_argument("dest", nargs="?", help="folder of your game")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_gui)

    s = sub.add_parser("keep", help="did a number change that the owner loves? docs/BRIEF.md against src/shared/Config")
    s.add_argument("folder", nargs="?", default=".")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_keep)

    s = sub.add_parser("doctor", help="check the toolchain on this machine")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_doctor)
    return p


def main(argv: list[str] | None = None) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")  # box-drawing and ✓ on Windows consoles
    args = build_parser().parse_args(argv)
    if not getattr(args, "json", False) and args.cmd not in ("lint",):
        print(banner())
    return args.fn(args)


if __name__ == "__main__":
    raise SystemExit(main())
