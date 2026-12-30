# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit patch: many exact changes in many files, all of them or none. For a big update that has to fit on every newer copy of a game."""
from __future__ import annotations

import re
import shutil
from dataclasses import dataclass
from pathlib import Path

START = re.compile(r"^<{5,9} ?SEARCH(?: x(\d+))?\s*$")
MIDDLE = re.compile(r"^={5,9}\s*$")
END = re.compile(r"^>{5,9} ?REPLACE\s*$")
UNDO = ".nekokit/before-patch"


@dataclass
class Change:
    file: str
    old: str
    new: str
    times: int
    line: int


def read(text: str) -> list[Change]:
    """The form most AIs know: a line with the file, then SEARCH, =======, REPLACE. No file line: the same file as before"""
    out: list[Change] = []
    file, last = "", ""
    rows = text.replace("\r\n", "\n").split("\n")
    at = 0
    while at < len(rows):
        head = START.match(rows[at])
        if not head:
            if rows[at].strip() and not rows[at].startswith("```"):
                last = rows[at]
            at += 1
            continue
        begin = at + 1
        if last:
            file, last = last.strip().strip("#*` :").strip(), ""
        parts: list[list[str]] = [[], []]
        side = 0
        at += 1
        while True:
            if at >= len(rows) or START.match(rows[at]):
                raise ValueError(f"line {begin}: this change has no end (>>>>>>> REPLACE)")
            if END.match(rows[at]):
                break
            if side == 0 and MIDDLE.match(rows[at]):
                side = 1
            else:
                parts[side].append(rows[at])
            at += 1
        at += 1
        if not side:
            raise ValueError(f"line {begin}: ======= is missing between old and new")
        if not file:
            raise ValueError(f"line {begin}: which file? Write its name in the line above <<<<<<< SEARCH")
        old, new = ("\n".join(p) for p in parts)
        out.append(Change(file, old, new, int(head[1] or 1), begin))
    if not out:
        raise ValueError("no changes found. Each one looks like this: file name, <<<<<<< SEARCH, old lines, =======, new lines, >>>>>>> REPLACE")
    return out


def _where(root: Path, name: str) -> Path:
    file = root / name
    listed = root / "SCRIPTS.txt"
    if not file.is_file() and listed.is_file():  # the place in the game works too: ServerScriptService.Main
        for row in listed.read_text(encoding="utf-8").splitlines()[1:]:
            cells = row.split("\t")
            if cells[-1].removesuffix(" (switched off)") == name:
                file = root / cells[0]
                break
    if not file.resolve().is_relative_to(root.resolve()):
        raise ValueError(f"{name} is outside of {root}")
    return file


def _spots(rows: list[str], want: list[str]) -> list[int]:
    """Where these whole lines stand, one after the other"""
    out, at, first, n = [], 0, want[0], len(want)
    while at <= len(rows) - n:
        if rows[at] == first and rows[at:at + n] == want:
            out.append(at)
            at += n
        else:
            at += 1
    return out


def _count(text: str, piece: str) -> int:
    return len(_spots(text.split("\n"), piece.split("\n"))) if piece else 0


def _swap(text: str, old: str, new: str) -> str:
    """No new lines: the old ones disappear completely"""
    rows, want = text.split("\n"), old.split("\n")
    for at in reversed(_spots(rows, want)):
        rows[at:at + len(want)] = new.split("\n") if new else []
    return "\n".join(rows)


def _hint(text: str, old: str) -> str:
    rows, want = text.split("\n"), old.split("\n")
    slim = [r.strip() for r in rows]
    best, most = -1, 0
    for i in range(len(rows)):
        same = 0
        while same < len(want) and i + same < len(rows) and slim[i + same] == want[same].strip():
            same += 1
        if same > most and any(w.strip() for w in want[:same]):
            best, most = i, same
    if best < 0:
        return "not one of its first lines is there"
    if most == len(want):
        return f"line {best + 1} is the same, only spaces and tabs differ"
    there = rows[best + most].strip()[:80] if best + most < len(rows) else "(end of the file)"
    return f"fits from line {best + 1}, then line {best + most + 1} is different: {there}"


def plan(root: Path, changes: list[Change]) -> dict:
    """What would happen, nothing is written yet"""
    texts: dict[Path, str] = {}
    was: dict[Path, str] = {}
    done, already, wrong = [], [], []
    for c in changes:
        file = _where(root, c.file)
        say = {"file": c.file, "line": c.line}
        if file not in texts:
            if file.is_file():
                raw = file.read_bytes().decode("utf-8")
                was[file] = raw
                texts[file] = raw.replace("\r\n", "\n")
            elif c.old:
                wrong.append({**say, "why": "this file is not there"})
                continue
        if not c.old:  # nothing to look for: a new file
            if file not in texts:
                texts[file] = c.new + "\n"
                done.append(say)
            elif texts[file].rstrip("\n") == c.new.rstrip("\n"):
                already.append(say)
            else:
                wrong.append({**say, "why": "should be a new file, but there is one with this name"})
            continue
        text = texts[file]
        n, there = _count(text, c.old), _count(text, c.new)
        if _count(c.new, c.old):  # lines were added around the old ones, so the old ones are always found
            inside = there >= c.times and not _count(_swap(text, c.new, ""), c.old)
        else:  # the old ones are gone and the new ones are there. If the new ones are only a rest of the old ones, nobody can tell
            inside = n == 0 and there >= c.times and not _count(c.old, c.new)
        if inside:
            already.append(say)
            continue
        if n != c.times:
            why = _hint(text, c.old) if n == 0 else f"found {n} times, wanted {c.times}. Take more lines around it, or write SEARCH x{n}"
            wrong.append({**say, "why": why})
            continue
        texts[file] = _swap(text, c.old, c.new)
        done.append(say)
    changed = {f: t.replace("\n", "\r\n") if "\r\n" in was.get(f, "") else t for f, t in texts.items() if t != was.get(f, "").replace("\r\n", "\n") or f not in was}
    return {"done": done, "already": already, "wrong": wrong, "files": changed}


def write(root: Path, changed: dict[Path, str], out: Path | None = None) -> None:
    """Into the game itself (the old files are kept aside), or into a complete copy"""
    if out:
        if out.exists() and any(out.iterdir()):
            raise ValueError(f"{out} is not empty. Name a new folder")
        if out.resolve().is_relative_to(root.resolve()):
            raise ValueError("the copy can't lie inside the game itself")
        shutil.copytree(root, out, dirs_exist_ok=True, ignore=shutil.ignore_patterns(".git", "node_modules"))
    else:
        shutil.rmtree(root / UNDO, ignore_errors=True)
    for file, text in changed.items():
        rel = file.resolve().relative_to(root.resolve())
        if not out and file.is_file():
            aside = root / UNDO / rel
            aside.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(file, aside)
        to = (out or root) / rel
        to.parent.mkdir(parents=True, exist_ok=True)
        to.write_bytes(text.encode("utf-8"))
