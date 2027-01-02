# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit faults: would the tests notice a real mistake?

Puts one small mistake at a time into a copy of the code and runs the tests. A mistake that no test notices
shows where a test is missing. Your own files are never changed.
"""
from __future__ import annotations

import random
import re
import shutil
import subprocess
import tempfile
import time
from dataclasses import dataclass
from pathlib import Path

SWAPS = [
    (r"==", "~="), (r"~=", "=="), (r"<=", "<"), (r">=", ">"), (r"(?<![-<=>~])<(?![=<])", "<="), (r"(?<![-<=>~])>(?![=>])", ">="),
    (r"\+=", "-="), (r"-=", "+="), (r"(?<= )\+(?= )", "-"), (r"(?<= )-(?= )", "+"), (r"(?<= )\*(?= )", "/"),
    (r"\band\b", "or"), (r"\bor\b", "and"), (r"\btrue\b", "false"), (r"\bfalse\b", "true"),
    (r"\bmath\.min\b", "math.max"), (r"\bmath\.max\b", "math.min"), (r"\bmath\.floor\b", "math.ceil"),
]
# pictures, sound and models are not copied: tests of logic don't need them, and they are large
HEAVY = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".psd", ".mp3", ".ogg", ".wav", ".mp4", ".mov", ".webm", ".glb", ".gltf", ".fbx", ".obj", ".blend", ".rbxl", ".rbxlx",
         ".rbxm", ".rbxmx", ".zip", ".7z", ".exe", ".dll", ".pdf", ".ttf", ".otf"}
SKIP = {".git", "node_modules", "Packages", "ServerPackages", ".nekokit", "__pycache__"}
RE_TYPES = re.compile(r"^\s*(export\s+)?type\s|^\s*(local\s+)?function\b|^\s*\w+\s*:(?!\w+\()\s*[^=]*,?$")

# `data.Coins += 5`, `state.list[id] = nil`: what ends up in a save or is seen by others. Not `local x = 1`
RE_WRITE = re.compile(r"^\s*(?P<all>(?:[A-Za-z_]\w*(?:\.\w+|\[[^\]]*\])+(?:\s*,\s*[\w.\[\] ]+)*\s*(?:\.\.|[-+*/%^])?=(?!=).*\S"
                      r"|table\.(?:insert|remove|clear)\(.*\)|[\w.]+:(?:Set|Add|Give|Grant|Remove|Update)\w*\(.*\)))\s*$")
RE_GOES_ON = re.compile(r"^\s*(and|or|then|else|elseif|\.\.|[-+*/%^=<>~.:)}\]])(?!\w)")
FORGOT = "line left out"


@dataclass
class Fault:
    line: int
    at: int
    old: str
    new: str
    text: str


def _blank(text: str) -> str:
    """The same text with spaces where strings and comments are, so every place keeps its number"""
    gone = re.compile(r"--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|\"(?:\\.|[^\"\\\n])*\"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`", re.S)
    return gone.sub(lambda m: re.sub(r"[^\n]", " ", m[0]), text)


def _writes(code: str) -> re.Match | None:
    """A whole statement on one line that changes something outside of this function"""
    m = RE_WRITE.match(code)
    if not m or any(code.count(a) != code.count(b) for a, b in ("()", "{}", "[]")) or re.search(r"\bfunction\b|([-+*/%^=,]|\.\.|\b(and|or|not|then|else|if))\s*$", code):
        return None
    return m


def find(text: str, writes: bool = False) -> list[Fault]:
    lines, out, at = text.split("\n"), [], 0
    codes = _blank(text).split("\n")
    depth = 0  # inside `type X = { ... }`
    for n, code in enumerate(codes, 1):
        types = depth > 0 or bool(re.match(r"\s*(export\s+)?type\s", code))
        if types:
            depth += code.count("{") + code.count("(") - code.count("}") - code.count(")")
        elif not RE_TYPES.match(code):
            for rule, new in SWAPS:
                for m in re.finditer(rule, code):
                    out.append(Fault(n, at + m.start(), m[0], new, lines[n - 1].strip()))
            m = _writes(code)
            if m and not RE_GOES_ON.match(next((c for c in codes[n:] if c.strip()), "")):
                out.append(Fault(n, at + m.start("all"), lines[n - 1][m.start("all"):m.end("all")], "", lines[n - 1].strip()))
        at += len(code) + 1
    if writes:
        changing = {n for n, code in enumerate(codes, 1) if _writes(code)}
        out = [f for f in out if f.line in changing]
    return sorted(out, key=lambda f: f.at)


def _run(command: str, where: Path, seconds: float) -> tuple[int, str]:
    try:
        r = subprocess.run(command, cwd=where, shell=True, capture_output=True, timeout=seconds)  # noqa: S602 - the owner's own test command
        return r.returncode, (r.stdout + r.stderr).decode("utf-8", "replace")
    except subprocess.TimeoutExpired:
        return -1, "ran forever"


def probe(root: Path, files: list[Path], command: str, most: int = 60, seed: int = 1, writes: bool = False) -> dict:
    root = root.resolve()
    work = Path(tempfile.mkdtemp(prefix="gamekit-faults-"))
    try:
        copy = work / "copy"
        left: list[str] = []

        def leave(folder: str, names: list[str]) -> list[str]:
            out = [x for x in names if x in SKIP or ((Path(folder) / x).is_file() and Path(x).suffix.lower() in HEAVY)]
            left.extend(x for x in out if x != ".git")
            return out
        shutil.copytree(root, copy, ignore=leave)
        start = time.monotonic()
        code, said = _run(command, copy, 300)
        took = time.monotonic() - start
        if code != 0:
            raise ValueError(f"the tests fail already, before any mistake: {said.strip()[-300:]}"
                             + (f"\nThey ran in a copy without these, does a test need one? {', '.join(sorted(set(left))[:12])}" if left else ""))
        todo = []
        for f in files:
            rel = f.resolve().relative_to(root)
            text = (copy / rel).read_bytes().decode("utf-8")
            todo += [(rel, text, x) for x in find(text, writes)]
        total = len(todo)
        if total > most:
            todo = random.Random(seed).sample(todo, most)
            todo.sort(key=lambda t: (str(t[0]), t[2].at))
        caught, missed, void = 0, [], 0
        for rel, text, x in todo:
            place = copy / rel
            place.write_bytes((text[:x.at] + x.new + text[x.at + len(x.old):]).encode("utf-8"))
            code, said = _run(command, copy, took * 10 + 5)
            place.write_bytes(text.encode("utf-8"))
            if "syntax error" in said.lower():
                void += 1  # not a mistake a person could ship
            elif code != 0:
                caught += 1
            else:
                missed.append({"file": rel.as_posix(), "line": x.line, "change": f"{x.old} to {x.new}" if x.new else FORGOT, "code": x.text})
        return {"possible": total, "tried": caught + len(missed), "caught": caught, "missed": missed, "void": void}
    finally:
        shutil.rmtree(work, ignore_errors=True)
