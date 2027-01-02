# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit: command line entry point."""
from __future__ import annotations

import argparse
import errno
import json
import os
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


def cmd_slot(a: argparse.Namespace) -> int:
    from .images import slot
    rep = Report("slot")
    try:
        wide, high = (float(v) for v in a.slot.lower().split("x"))
        tilt = None if a.tilt == "best" else float(a.tilt)
        if min(wide, high) <= 0 or not 0 < a.fill <= 1:
            raise ValueError
    except ValueError:
        rep.fail("slot", "use --slot 96x96, --tilt with a number or best, --fill between 0 and 1")
        return rep.emit(a.json)
    for f in collect(a.paths, IMAGE_EXT, False):
        try:
            got = rep.data[f.name] = slot(f, (wide, high), tilt, a.fill)
            (w, h), (x, y) = got["size"], got["shift"]
            rep.ok.append(f"{f.name}: Size = UDim2.fromOffset({w:g}, {h:g}), Position = UDim2.new(0.5, {x:g}, 0.5, {y:g}), Rotation = {got['rotation']:g}"
                          + (f"  ({got['bigger_than_untilted']:g} times the size without a tilt)" if got["rotation"] else ""))
        except (OSError, ValueError) as e:
            rep.fail(f, str(e))
    rep.notes.append("AnchorPoint = Vector2.new(0.5, 0.5), and the slot needs ClipsDescendants off: empty edges of a picture may reach over it")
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


def cmd_faults(a: argparse.Namespace) -> int:
    from .faults import probe
    rep = Report("faults")
    files: list[Path] = []
    for p in map(Path, a.paths):
        files += sorted(p.rglob("*.luau")) if p.is_dir() else [p]
    try:
        info = probe(Path(a.root), files, a.run, a.most, a.seed, a.writes)
    except (OSError, ValueError) as e:
        rep.fail(", ".join(a.paths), str(e))
        return rep.emit(a.json)
    rep.data = info
    if info["tried"]:
        rep.ok.append(f"{info['caught']} of {info['tried']} small mistakes were noticed by the tests ({info['possible']} are possible here)")
    else:
        rep.notes.append("nothing in these files can be changed for a test")
    rep.notes += [f"nobody noticed: {m['file']}:{m['line']}  {m['change']}   {m['code'][:90]}" for m in info["missed"]]
    if info["missed"]:
        rep.notes.append("Not each of these needs a test: some changes make no difference. Money, saving, trading and limits first.")
    return rep.emit(a.json)


def cmd_mesh(a: argparse.Namespace) -> int:
    from .glb import MOST, loose, read
    rep, rep.data = Report("mesh"), {}
    for p in map(Path, a.paths):
        try:
            whole: list = []
            rows = read(p, whole)
        except (OSError, ValueError, KeyError, IndexError) as e:
            rep.fail(str(p), str(e) or type(e).__name__)
            continue
        rep.data[p.name] = rows
        total = sum(r["triangles"] for r in rows)
        rep.ok.append(f"{p.name}: {len(rows)} parts, {total:,} triangles")
        for r in rows if a.all else rows[:8]:
            say = " x ".join(f"{x:g}" for x in r["size"])
            rep.ok.append(f"  {r['name']}: {r['triangles']:,} triangles, {say}, middle at {', '.join(f'{x:g}' for x in r['middle'])}")
        if len(rows) > 8 and not a.all:
            rep.ok.append(f"  and {len(rows) - 8} smaller ones (--all shows them)")
        if not rows:
            rep.fail(p.name, "no mesh inside")
        if a.budget and total > a.budget:
            rep.notes.append(f"{p.name}: over the budget of {a.budget:,} triangles, start with the biggest parts above")
        for r in rows:
            if r["triangles"] > MOST:
                rep.fail(f"{p.name}: {r['name']}", f"{r['triangles']:,} triangles, Roblox refuses more than {MOST:,}")
            if r["open"]:
                rep.notes.append(f"{p.name}: {r['name']} has {r['open']} open edges: faces are missing. A fault until you measured that nobody can see it")
            if r["some_colors"] and not r["colors"]:
                rep.notes.append(f"{p.name}: {r['name']} has vertex colors on some of its pieces only")
            if r["uv"] and (r["uv"][0] < -0.0001 or r["uv"][1] > 1.0001):
                rep.notes.append(f"{p.name}: {r['name']} leaves its picture (UV {r['uv'][0]:g} to {r['uv'][1]:g}). Right only for a pattern that repeats")
        if a.loose:
            alone = loose([t for t, _ in whole], [n for _, n in whole])
            for x in alone:
                rep.notes.append(f"{p.name}: loose piece of {', '.join(x['parts'][:4])} at {', '.join(f'{v:g}' for v in x['middle'])} ({x['triangles']} triangles) touches nothing")
            if not alone:
                rep.ok.append(f"{p.name}: everything hangs together")
        without = [r["name"] for r in rows if not r["some_colors"]]
        if a.colors and without:
            rep.fail(p.name, f"no vertex colors on {', '.join(without[:6])}")
        double = sorted({r["name"] for r in rows if sum(x["name"] == r["name"] for x in rows) > 1})
        if double:
            rep.notes.append(f"{p.name}: the same name more than once: {', '.join(double[:6])}")
    return rep.emit(a.json)


def cmd_bundle(a: argparse.Namespace) -> int:
    from .bundle import bundle
    rep = Report("bundle")
    try:
        info = bundle(Path(a.folder), Path(a.out), a.most)
        rep.data, rep.notes = info, info["notes"]
        rep.ok += [f"{f['file']}: {f['pictures']} pictures" for f in info["files"]]
        rep.ok.append(f"{info['read']}: run this in Studio after the upload, it prints the picture ids")
        rep.notes.append("upload each .glb as a Model, after the owner's yes")
    except (OSError, ValueError) as e:
        rep.fail(a.folder, str(e))
    return rep.emit(a.json)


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
        if Path(a.dest).is_dir() and any(Path(a.dest).iterdir()) and not a.no_backup:
            _backup(Path(a.dest))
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


def cmd_clip(a: argparse.Namespace) -> int:
    from .frames import clip
    rep = Report("clip")
    for name in a.files:
        try:
            info, wrong = clip(Path(name))
            rep.data[name] = {k: v for k, v in info.items() if k != "black"} | {"black": len(info["black"])}
            rep.ok.append(f"{Path(name).name}: {info['seconds']:.1f} s, {info['rate']:.1f} pictures per second" + ("" if wrong else ", smooth"))
            rep.notes += [f"{Path(name).name}: {w}" for w in wrong]
        except (OSError, RuntimeError) as e:
            rep.fail(name, str(e))
    return rep.emit(a.json)


def cmd_study(a: argparse.Namespace) -> int:
    from .study import curve, study
    rep = Report("study")

    def numbers(text: str) -> list[float]:
        return [float(v) for v in text.replace(" ", ",").split(",") if v]

    try:
        if not a.files and not a.prices:
            raise ValueError("give a recording, or --prices 10,25,60,150")
        if a.prices:
            rep.data["prices"], said = curve(numbers(a.prices), numbers(a.minutes) if a.minutes else None)
            rep.ok += said
        for name in a.files:
            src = Path(name)
            rep.data[src.name], said = study(src, Path(a.out) / src.stem, a.start, a.end, tuple(numbers(a.zone)) if a.zone else None)
            rep.ok += said
    except (OSError, RuntimeError, ValueError) as e:
        rep.fail("study", str(e))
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
            from .check import install_git
            extra = install_git(Path(a.folder).resolve())
            if extra:
                rep.notes.append(extra)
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


def _backup(game: Path, out: Path | None = None) -> None:
    from .state import backup
    path, count = backup(game, out)
    print(f"safety copy: {path} ({count} files)")


def cmd_backup(a: argparse.Namespace) -> int:
    try:
        _backup(Path(a.folder), Path(a.out) if a.out else None)
    except (OSError, ValueError) as e:
        print(f"  ✗ {e}")
        return 1
    return 0


def cmd_update(a: argparse.Namespace) -> int:
    from .scaffold import update_game
    try:
        if Path(a.dest).is_dir() and not a.no_backup:
            _backup(Path(a.dest))
        new, renewed, kept, notes = update_game(Path(a.dest), a.ai)
    except (OSError, ValueError) as e:
        print(f"  ✗ {e}")
        return 1
    print(f"{a.dest} has NekoKit {__version__} now: {len(new)} new files, {len(renewed)} renewed, {len(kept)} kept because you changed them")
    for k in kept[:20]:
        print(f"  kept {k}")
    if kept:
        print("  the new versions of these are in .nekokit/new, let your AI compare them")
    for n in notes:
        print(f"  ! {n}")
    return cmd_on(argparse.Namespace(folder=a.dest, short=False, checks=None, hello=False, json=False))


def cmd_on(a: argparse.Namespace) -> int:
    from . import on, state
    game = Path(a.folder).resolve()
    if a.checks:
        know = state.load(game)
        if not know["files"]:
            print("  ✗ no NekoKit in this folder")
            return 1
        know["checks"] = a.checks
        state.save(game, know)
    if a.hello:
        (game / ".nekokit").mkdir(exist_ok=True)
        (game / ".nekokit/hello").write_text("we have met\n", encoding="utf-8")
    rows = on.look(game, deep=not a.short)
    good, line, wrong = on.sign(game, rows)
    if a.json:
        print(json.dumps({"on": good, "line": line, "rows": rows}, indent=2))
    elif a.short:
        print("\n".join([line, *(f"  ✗ {w}" for w in wrong)]))
    else:
        for mark, part, seen in rows:
            print(f"  {dict(ok='✓', bad='✗', todo='·')[mark]} {part:<14} {seen}")
        print(f"\n{line}")
        if good:
            print("Your AI must show this same line in its first answer. Another sign, or none: it didn't check.")
    return 0 if good else 1


def cmd_check(a: argparse.Namespace) -> int:
    from . import check
    rep = Report("check")
    game = Path(a.folder).resolve()
    files = None if a.all else check.uncommitted(game, a.staged)
    if files is None:
        files = check.code_files(game)
    for e in check.errors(game, files, a.staged):
        rep.fail("fix", e)
    rep.ok = [f"{len(files)} files looked at"] if not rep.failed else []
    rep.notes = [check.KINDS[k][1] for k in check.kinds([f for f in files if f.suffix in (".lua", ".luau")])] if not a.staged else []
    return rep.emit(a.json)


def cmd_system(a: argparse.Namespace) -> int:
    from .systems import SETS, every, put
    rep = Report("system")
    try:
        if a.names:
            made, kept, rep.notes = put(a.names, Path(a.dest or "."))
            rep.ok, rep.skipped = made, kept
        else:
            rep.data = {"systems": every(), "sets": SETS}
            rep.ok = [f"{k:<11} {v}" for k, v in rep.data["systems"].items()]
            rep.notes = ["sets: " + " · ".join(SETS), "take some: gamekit system Quests,Daily <your game>   or a set: gamekit system tycoon <your game>"]
    except (OSError, ValueError) as e:
        rep.fail(a.names or "systems", str(e))
    return rep.emit(a.json)


def _step(s: dict, every: bool) -> str:
    return f"{s['name']} {s['level']}" if every else s["name"]


def cmd_economy(a: argparse.Namespace) -> int:
    from .economy import WAYS, judge, picture, play, read
    rep = Report("economy")
    try:
        plan = read(Path(a.plan))
        for way in [a.way] if a.way else WAYS:
            got = play(plan, way)
            hints = judge(plan, got)
            rep.data[way] = {**got, "look_at": hints}
            if a.json:
                continue
            print(f"  {way}: {WAYS[way]}")
            firsts = [s for s in got["steps"] if s["level"] == 1]
            for s in got["steps"] if a.every else firsts:
                print(f"    {s['minute']:>7g} min  {_step(s, a.every):<28} waited {s['waited']:>6g}   then {s['income']:g} per minute")
            for h in hints:
                print(f"    ! {h}")
        rep.ok.append(a.plan)
        if a.picture:
            picture(plan, list(rep.data.values()), Path(a.picture))
            rep.ok.append(a.picture)
        if not plan.get("extra"):
            rep.notes.append("the list has no extra: gifts, events, boosts and codes give money too. Without them this is too slow")
        rep.notes.append("this is arithmetic, not a player. Compare it with real times from a test")
    except (OSError, ValueError, KeyError, TypeError) as e:
        rep.fail(a.plan, str(e))
    return rep.emit(a.json)


def cmd_errors(a: argparse.Namespace) -> int:
    from .errors import read, source
    rep = Report("errors")
    try:
        if not a.file and sys.stdin.isatty():
            raise ValueError("copy the Output window into a file and name it here: gamekit errors output.txt")
        text = Path(a.file).read_text(encoding="utf-8", errors="replace") if a.file else sys.stdin.read()
    except (OSError, ValueError) as e:
        rep.fail(a.file or "errors", str(e))
        return rep.emit(a.json)
    found, other = read(text)
    for p in found:
        code = source(p["at"], p["line"], Path(a.game))
        if code:
            p["file"], p["code"] = code
    rep.data = {"problems": found, "other_lines": other}
    if a.json:
        return rep.emit(True)
    for n, p in enumerate(found, 1):
        times = f"  ({p['times']} times)" if p["times"] > 1 else ""
        where = f"{p.get('file') or p['at']}:{p['line']}" if p["at"] else ""
        print(f"  {n}. {p['message']}{times}")
        if where:
            print(f"     where  {where}{'  ' + p['side'] if p['side'] else ''}")
        if p.get("code"):
            print(f"     code   {p['code']}")
        if p["known"]:
            print(f"     means  {p['means']}")
            print(f"     do     {p['do']} (guide {p['guide']})")
        else:
            print("     means  not in our list. Read the line of code, and tell your AI the whole message")
        print()
    if len(found) > 1:
        rep.notes.append("start with number 1: the ones after it often come from it")
    if not found:
        rep.notes.append("no error that we know in here")
    print("\n".join(f"  ! {n}" for n in rep.notes))
    print(f"(={'x.x' if found else '^.^'}=) errors: {len(found)} different, {sum(p['times'] for p in found)} in all, {other} other lines")
    return 0


def cmd_page(a: argparse.Namespace) -> int:
    import webbrowser

    from .page import write
    rep = Report("page")
    game = Path(a.game)
    try:
        if not (game / "docs").is_dir() and not (game / "src").is_dir():
            raise ValueError("no game here. Go into the game's folder, or name it: gamekit page ..\\MyGame")
        file = write(game, Path(a.out) if a.out else None)
        rep.ok.append(str(file))
        if not a.no_open and not a.json:
            webbrowser.open(file.resolve().as_uri())
    except (OSError, ValueError) as e:
        rep.fail(a.game, str(e))
    return rep.emit(a.json)


def cmd_plugin(a: argparse.Namespace) -> int:
    from .plugin import put, remove
    from .state import KIT
    rep = Report("plugin")
    out = Path(a.out) if a.out else None
    try:
        if a.remove:
            (rep.ok if remove(out) else rep.skipped).append("NekoKit panel removed. Restart Studio" if not a.json else "removed")
        else:
            rep.ok.append(str(put(KIT, out)))
            rep.notes.append("restart Roblox Studio, then click NekoKit in the tab Plugins")
    except (OSError, ValueError) as e:
        rep.fail("plugin", str(e))
    return rep.emit(a.json)


def _few(rows: list, say, most: int) -> None:
    for r in rows[:most]:
        print(f"    {say(r)}")
    if len(rows) > most:
        print(f"    and {len(rows) - most:,} more (--most {len(rows)} shows all)")


def cmd_place(a: argparse.Namespace) -> int:
    from . import place
    rep = Report("place")
    try:
        top = place.read(Path(a.file))
        code = place.scripts(top)
        rep.data = {"file": a.file, **place.overview(top), "hidden": place.hidden(code), "idle": place.idle(code)}
        if a.against:
            rep.data["since"] = place.compare(place.read(Path(a.against)), top)
        if a.scripts:
            rep.data["written"] = place.write(top, Path(a.scripts))
    except (OSError, ValueError) as e:
        rep.fail(a.file, str(e))
        return rep.emit(a.json)
    if a.json:
        return rep.emit(True)
    d = rep.data
    print(f"  {Path(a.file).name}: {d['things']:,} things, {d['parts']:,} parts, {d['scripts']} scripts with {d['lines']:,} lines\n")
    if a.against:
        s = d["since"]
        print(f"  Since {Path(a.against).name}:")
        for name, key, say in (
            ("things gone", "gone", lambda r: f"{r['path']}  {'gone' if not r['after'] else str(r['before']) + ' -> ' + str(r['after'])}, {r['things']:,} things"),
            ("scripts gone", "scripts_gone", lambda r: f"{r['path']}  {r['lines']} lines"),
            ("scripts moved", "scripts_moved", lambda r: f"{r['path']}  ->  {r['to']}"),
            ("scripts changed", "changed", lambda r: f"{r['path']}  +{r['plus']} -{r['minus']}{'  CUT OFF? ' + str(r['before']) + ' -> ' + str(r['after']) + ' lines' if r['cut'] else ''}"),
            ("scripts new", "scripts_new", lambda r: f"{r['path']}  {r['lines']} lines"),
            ("things new", "new", lambda r: f"{r['path']}  {r['things']:,} things"),
        ):
            if s[key]:
                print(f"  {name}: {len(s[key]):,}")
                _few(s[key], say, a.most)
        if not any(s.values()):
            print("  the same things and the same scripts")
        if s["gone"] or s["scripts_gone"] or any(r["cut"] for r in s["changed"]):
            rep.notes.append("lost something? Open the older file in a second Studio window, copy only that piece, paste it into the new one")
        rep.notes.append("this compares names, numbers and scripts. It does not see a new color or a moved part")
    else:
        for p in d["places"][:10]:
            print(f"  {p['name']:<22} {p['things']:>8,} things  {p['parts']:>8,} parts  {p['scripts']:>4} scripts")
        if d["longest"]:
            print("\n  longest scripts")
            _few(d["longest"], lambda r: f"{r['path']}  {r['lines']:,} lines", 5)
    print()
    if d["hidden"]:
        print(f"  strange code: {len(d['hidden'])}. Read these lines before you trust them")
        _few(d["hidden"], lambda r: f"{r['path']}:{r['line']}  {r['why']}", a.most)
    else:
        rep.ok.append("no hidden or strange code found")
    if d["idle"]:
        print(f"  never start where they are: {len(d['idle'])}")
        _few(d["idle"], lambda r: f"{r['path']}  {r['why']}", a.most)
    if a.scripts:
        gone = d["written"]["gone"]
        rep.ok.append(f"{d['written']['files']} scripts in {a.scripts}{f', {gone} old ones removed' if gone else ''}. {place.LIST} says which file is which")
    return rep.emit(False)


def cmd_patch(a: argparse.Namespace) -> int:
    from . import patch
    rep, root = Report("patch"), Path(a.game)
    try:
        if not root.is_dir():
            raise ValueError(f"{root} is not a folder")
        got = patch.plan(root, patch.read(Path(a.changes).read_text(encoding="utf-8")))
        for w in got["wrong"]:
            rep.fail(f"{w['file']} (change in line {w['line']})", w["why"])
        files = got["files"]
        rep.data = {k: got[k] for k in ("done", "already", "wrong")} | {"files": [str(f) for f in files]}
        rep.skipped = [f"{d['file']} (line {d['line']}) has it already" for d in got["already"]]
        if got["wrong"]:
            rep.notes.append(f"nothing was written. {len(got['done'])} changes would fit. The game has changed at the places above: look there, then correct the list")
        elif not files:
            rep.notes.append("nothing to do")
        elif a.write or a.out:
            patch.write(root, files, Path(a.out) if a.out else None)
            rep.ok.append(f"{len(got['done'])} changes in {len(files)} files written{' into ' + a.out if a.out else ''}")
            rep.notes.append("now the type check and the tests" if a.out else f"the old files lie in {patch.UNDO}. Now the type check and the tests")
        else:
            rep.ok.append(f"all {len(got['done'])} changes fit, in {len(files)} files")
            rep.notes.append("only looked. --write does it, --out FOLDER does it in a copy")
    except (OSError, ValueError) as e:
        rep.fail(a.changes, str(e))
    return rep.emit(a.json)


def cmd_find(a: argparse.Namespace) -> int:
    from .find import search
    rep = Report("find")
    try:
        rows = search(" ".join(a.words), a.most)
        rep.data["found"] = rows
        rep.ok = [f"{r['path']}:{r['line']}  {r['title']}" for r in rows]
        if not rows:
            rep.notes.append("nothing. Try another word, or read docs/playbook/MAP.md")
    except ValueError as e:
        rep.fail("find", str(e))
    return rep.emit(a.json)


def cmd_pick(a: argparse.Namespace) -> int:
    from .pick import pick
    from .state import KIT, is_kit
    rep = Report("pick")
    home = "agent/.agents/skills" if is_kit(KIT) else ".agents/skills"
    rep.data["skills"] = pick(" ".join(a.words), {p.parent.name for p in (KIT / home).glob("*/SKILL.md")})
    rep.ok = [f"{home}/{s}/SKILL.md" for s in rep.data["skills"]]
    if not rep.ok:
        rep.notes.append("not clear from these words. Choose from the list in AGENTS.md, or ask one question")
    return rep.emit(a.json)


def cmd_menu(_a: argparse.Namespace) -> int:
    from .menu import main as menu

    def run(words: list[str]) -> int:
        args = build_parser().parse_args(words)
        return args.fn(args)
    return menu(run)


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

    s = sub.add_parser("slot", help="how big, where and how tilted an item picture fills its slot, from its visible pixels")
    s.add_argument("paths", nargs="+")
    s.add_argument("--slot", default="96x96", help="inside size of the slot in pixels")
    s.add_argument("--tilt", default="0", help="ImageLabel.Rotation in degrees, or best")
    s.add_argument("--fill", type=float, default=0.9)
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_slot)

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

    s = sub.add_parser("bundle", help="hundreds of pictures in a few uploads: packs PNGs into .glb files, Studio reads the ids")
    s.add_argument("folder", help="folder with .png files, the file name becomes the key")
    s.add_argument("--out", default="pictures.glb", help="gets a number per file: pictures_1.glb")
    s.add_argument("--most", type=int, default=35, help="pictures per file (default 35)")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_bundle)

    s = sub.add_parser("mesh", help="reads an exported .glb back: triangles per part, missing faces, colors, UVs, places")
    s.add_argument("paths", nargs="+", help=".glb files")
    s.add_argument("--budget", type=int, default=0, help="triangles for the whole file")
    s.add_argument("--loose", action="store_true", help="the file is one model: name pieces that hang in the air")
    s.add_argument("--colors", action="store_true", help="fail when a part has no vertex colors")
    s.add_argument("--all", action="store_true", help="show every part, not only the eight biggest")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_mesh)

    s = sub.add_parser("faults", help="hides small mistakes in a copy of your code and shows which ones no test notices")
    s.add_argument("paths", nargs="+", help="Luau files or folders with logic that your tests cover")
    s.add_argument("--run", default="lune run tests/run.luau", help="the command that runs the tests, it must fail when a test fails")
    s.add_argument("--root", default=".", help="the folder in which that command works")
    s.add_argument("--most", type=int, default=60, help="how many mistakes to try at most (default 60)")
    s.add_argument("--seed", type=int, default=1, help="another number picks other mistakes")
    s.add_argument("--writes", action="store_true", help="only lines that change a save or a state: each one is left out once, or gets a small mistake")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_faults)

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
    s.add_argument("--no-backup", action="store_true", help="without the safety copy of the folder")
    s.set_defaults(fn=cmd_add)

    s = sub.add_parser("on", help="is NekoKit really working here? tests rules, skills, roles, self-checks, and shows the sign")
    s.add_argument("folder", nargs="?", default=".")
    s.add_argument("--short", action="store_true", help="only the line for the AI's first answer")
    s.add_argument("--checks", choices=["full", "light", "off"], help="light: only errors, for small AI plans")
    s.add_argument("--hello", action="store_true", help="the AI and the person have met, don't introduce yourself again")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_on)

    s = sub.add_parser("check", help="rules a script can prove, for the files you changed: Luau traps, keys, loved numbers")
    s.add_argument("folder", nargs="?", default=".")
    s.add_argument("--all", action="store_true", help="every code file, not only changed ones")
    s.add_argument("--staged", action="store_true", help="what the next commit contains")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_check)

    s = sub.add_parser("update", help="newer rules, skills, guides and tools for a game with an older kit. What you changed stays")
    s.add_argument("dest", help="folder of your game")
    s.add_argument("--ai", default="", help=f"only to change it: {ais}")
    s.add_argument("--no-backup", action="store_true")
    s.set_defaults(fn=cmd_update)

    s = sub.add_parser("backup", help="safety copy of a game as a zip next to it")
    s.add_argument("folder", nargs="?", default=".")
    s.add_argument("--out", help="another folder for the zip")
    s.set_defaults(fn=cmd_backup)

    s = sub.add_parser("system", help="ready game systems: list them, or put some into a game (never overwrites)")
    s.add_argument("names", nargs="?", help="Quests,Daily or a set like tycoon; without it you get the list")
    s.add_argument("dest", nargs="?", help="folder of your game, normally the one you are in")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_system)

    s = sub.add_parser("economy", help="price list (json) -> minutes until each thing, and where players hit a wall")
    s.add_argument("plan")
    s.add_argument("--way", choices=["cheap", "clever", "order"], help="only one kind of player")
    s.add_argument("--every", action="store_true", help="every single purchase")
    s.add_argument("--picture", metavar="FILE.png", help="draw it: purchases, walls and time with nothing to buy on one line")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_economy)

    s = sub.add_parser("page", help="your whole game on one page: what works, what is next, mistakes, prices, last changes")
    s.add_argument("game", nargs="?", default=".")
    s.add_argument("--out", help="another file than .nekokit/page/index.html")
    s.add_argument("--no-open", action="store_true", help="only write it")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_page)

    s = sub.add_parser("plugin", help="puts the NekoKit panel into Roblox Studio: checks, light and colors as buttons")
    s.add_argument("--out", help="another folder than Studio's own")
    s.add_argument("--remove", action="store_true", help="takes it out again")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_plugin)

    s = sub.add_parser("place", help="looks into a saved Studio file: what is in it, hidden code, all scripts as files, what got lost since an older save")
    s.add_argument("file", help=".rbxl, .rbxm, .rbxlx or .rbxmx. In Studio: File, Save to File. It is only read, never changed")
    s.add_argument("--against", metavar="OLD", help="an older save: shows what is gone, new or changed since then")
    s.add_argument("--scripts", metavar="FOLDER", help="writes every script as a file, so your AI and git can read them")
    s.add_argument("--most", type=int, default=12, help="how many rows of each list")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_place)

    s = sub.add_parser("patch", help="many exact changes in many files, all of them or none, and it says where the game has changed")
    s.add_argument("changes", help="text file: file name, <<<<<<< SEARCH, old lines, =======, new lines, >>>>>>> REPLACE, and so on")
    s.add_argument("game", nargs="?", default=".", help="folder with the scripts, also one from gamekit place --scripts")
    s.add_argument("--write", action="store_true", help="really do it. The old files are kept in .nekokit/before-patch")
    s.add_argument("--out", metavar="FOLDER", help="write a changed copy instead")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_patch)

    s = sub.add_parser("errors", help="the Output window in plain words: what each error means, where it is, what to do")
    s.add_argument("file", nargs="?", help="a text file with the copied lines. Without it: what is piped in")
    s.add_argument("--game", default=".", help="game folder, to show the line of code")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_errors)

    s = sub.add_parser("find", help="where does the kit say something about this?")
    s.add_argument("words", nargs="+")
    s.add_argument("--most", type=int, default=8)
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_find)

    s = sub.add_parser("pick", help="which skill fits these words? For the AI, so nobody has to know skill names")
    s.add_argument("words", nargs="+", help="what the person wrote")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_pick)

    s = sub.add_parser("menu", help="everything with numbers to pick from")
    s.set_defaults(fn=cmd_menu)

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

    s = sub.add_parser("clip", help="is a recording smooth? finds doubled pictures, standing and black parts, broken files (ffmpeg)")
    s.add_argument("files", nargs="+")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_clip)
    s = sub.add_parser("study", help="learn from another game: measures a recording of it (first minute, sounds, numbers on screen, motion), or finds the rule behind --prices")
    s.add_argument("files", nargs="*")
    s.add_argument("--zone", help="x,y,width,height as shares of the picture: the money counter, a button, a window")
    s.add_argument("--start", type=float, default=0)
    s.add_argument("--end", type=float)
    s.add_argument("--prices", help="in the order you buy them: 10,25,60,150")
    s.add_argument("--minutes", help="when you could buy each of them: 0,2,5,11")
    s.add_argument("--out", default="export/study")
    s.add_argument("--json", action="store_true")
    s.set_defaults(fn=cmd_study)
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
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8")  # box-drawing and ✓ on Windows consoles
    words = sys.argv[1:] if argv is None else argv
    if not words and sys.stdin.isatty():
        words = ["menu"]
    args = build_parser().parse_args(words)
    try:
        if not getattr(args, "json", False) and args.cmd not in ("lint", "menu", "check") and not getattr(args, "short", False):
            print(banner())
        code = args.fn(args)
        sys.stdout.flush()
        return code
    except OSError as e:
        # somebody read only the first lines (| head). That is fine. Windows calls it EINVAL
        if not isinstance(e, BrokenPipeError) and not (os.name == "nt" and e.errno == errno.EINVAL):
            raise
        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())
        return 0


if __name__ == "__main__":
    raise SystemExit(main())
