# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Gamekit lint: Roblox-specific mistakes that StyLua/selene/luau-lsp don't catch.

Every rule here came from a real bug in one of our games (see docs/playbook/12-MISTAKES.md).
"""
from __future__ import annotations

import re
from dataclasses import dataclass
from pathlib import Path

NET_FILES = ("Net/init.luau", "Net\\init.luau")


@dataclass
class Finding:
    path: str
    line: int
    rule: str
    severity: str  # "error" | "warn"
    message: str

    def __str__(self) -> str:
        return f"{self.path}:{self.line}: {self.severity} {self.rule} {self.message}"


RULES = {
    "V001": ("error", "missing --!strict on the first line"),
    "V002": ("error", "statement starts with '(' (parses as a call on the previous line; assign to a local)"),
    "V003": ("error", "remote created outside Shared/Net (declare a channel in Net/Channels.luau)"),
    "V004": ("warn", "deprecated global (use task.wait / task.spawn / task.delay)"),
    "V005": ("error", "'while true do' with no yield in the loop body"),
    "V006": ("error", "remote fired outside Shared/Net (use Net.send / Net.fire)"),
    "V007": ("error", "dynamic code loading (loadstring / require(assetId))"),
    "V008": ("warn", "TODO/FIXME left in shipped code"),
    "V009": ("warn", "service indexed directly (use game:GetService)"),
    "V010": ("warn", "client-trusted value: reading an Attribute the client can set for money/stats"),
}

_SAFE_LAST_WORDS = {"then", "do", "else", "repeat", "return", "and", "or", "not", "in", "local"}


def _ends_callable(code: str) -> bool:
    code = code.rstrip()
    if not code or not re.search(r"[\w)\]}\"'`]$", code):
        return False
    word = re.search(r"(\w+)$", code)
    return not (word and word.group(1) in _SAFE_LAST_WORDS)


RE_DEPRECATED = re.compile(r"(?<![\w.:])(wait|spawn|delay)\s*\(")
RE_REMOTE_NEW = re.compile(r'Instance\.new\(\s*"(RemoteEvent|RemoteFunction|UnreliableRemoteEvent)"')
RE_FIRE = re.compile(r":(FireServer|FireClient|FireAllClients|InvokeServer|InvokeClient)\s*\(")
RE_LOAD = re.compile(r"\bloadstring\s*\(|\brequire\s*\(\s*\d+\s*\)")
RE_DIRECT = re.compile(r"\bgame\.(Players|Workspace|ReplicatedStorage|ServerStorage|ServerScriptService|Lighting|RunService)\b")
RE_ATTR_MONEY = re.compile(r":GetAttribute\(\s*\"(Coins|Gems|Cash|Money|Level|Damage|Robux)\"", re.I)


def _strip_strings_and_comments(line: str, in_block: bool) -> tuple[str, bool]:
    out = []
    i = 0
    n = len(line)
    while i < n:
        if in_block:
            end = line.find("]]", i)
            if end == -1:
                return "".join(out), True
            i = end + 2
            in_block = False
            continue
        if line.startswith("--[[", i) or line.startswith("--[=[", i):
            in_block = True
            i += 4
            continue
        if line.startswith("--", i):
            break
        ch = line[i]
        if ch in "\"'`":
            j = i + 1
            while j < n and line[j] != ch:
                j += 2 if line[j] == "\\" else 1
            out.append('""')
            i = j + 1
            continue
        out.append(ch)
        i += 1
    return "".join(out), in_block


def lint_file(path: Path, root: Path) -> list[Finding]:
    rel = str(path.relative_to(root)) if path.is_relative_to(root) else str(path)
    return lint_text(path.read_text(encoding="utf-8", errors="replace"), rel)


def lint_text(text: str, rel: str) -> list[Finding]:
    lines = text.splitlines()
    found: list[Finding] = []

    def add(rule: str, ln: int) -> None:
        sev, msg = RULES[rule]
        found.append(Finding(rel, ln, rule, sev, msg))

    if not lines or not lines[0].strip().startswith("--!strict"):
        add("V001", 1)
    is_net = rel.replace("\\", "/").endswith("Net/init.luau")
    in_block = False
    prev_code = ""  # last non-blank code line, to tell a new statement from a continued expression
    for idx, raw in enumerate(lines, 1):
        if re.search(r"--.*\b(TODO|FIXME)\b", raw):
            add("V008", idx)
        code, in_block = _strip_strings_and_comments(raw, in_block)
        stripped = code.strip()
        if not stripped:
            continue
        # A line starting with `(` is only ambiguous when the line before ended in something callable
        # (a name, `)`, `]`, `}`, a string, `end`): Luau then reads it as a call. After `,` `(` `=` an
        # operator or `then`/`do`/`return` it is just an argument or a fresh statement.
        if stripped.startswith("(") and _ends_callable(prev_code):
            add("V002", idx)
        prev_code = stripped
        if RE_DEPRECATED.search(code):
            add("V004", idx)
        if not is_net and RE_REMOTE_NEW.search(raw):
            add("V003", idx)
        if not is_net and RE_FIRE.search(code):
            add("V006", idx)
        if RE_LOAD.search(code):
            add("V007", idx)
        if RE_DIRECT.search(code):
            add("V009", idx)
        if RE_ATTR_MONEY.search(raw) and "/server/" in "/" + rel.replace("\\", "/"):
            add("V010", idx)
        if re.match(r"while\s+true\s+do\b", stripped):
            depth, body_yields = 1, False
            for j in range(idx, min(len(lines), idx + 200)):
                body, _ = _strip_strings_and_comments(lines[j], False)
                if re.search(r"task\.wait|:Wait\(|\.Wait\(|coroutine\.yield|task\.desynchronize|RunService\.\w+:Wait", body):
                    body_yields = True
                depth += len(re.findall(r"\b(do|then|function)\b", body)) - len(re.findall(r"\bend\b", body))
                if depth <= 0:
                    break
            if not body_yields:
                add("V005", idx)
    return found


def lint(paths: list[Path], root: Path, skip: tuple[str, ...] = ("Packages", "vendor", "ServerPackages", "node_modules")) -> list[Finding]:
    results: list[Finding] = []
    for p in paths:
        files = [p] if p.is_file() else sorted(p.rglob("*.luau")) + sorted(p.rglob("*.lua"))
        for f in files:
            if any(part in skip for part in f.parts):
                continue
            results += lint_file(f, root)
    return results
