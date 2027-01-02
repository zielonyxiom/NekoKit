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
    "V005": ("error", "'while true do' without a wait or a way out: it freezes the game"),
    "V006": ("error", "remote fired outside Shared/Net (use Net.send / Net.fire)"),
    "V007": ("error", "dynamic code loading (loadstring / require(assetId))"),
    "V008": ("warn", "TODO/FIXME left in shipped code"),
    "V009": ("warn", "service indexed directly (use game:GetService)"),
    "V010": ("warn", "client-trusted value: reading an Attribute the client can set for money/stats"),
    "V011": ("error", "a saving or web call and no pcall in this file: one bad answer from Roblox stops the script"),
    "V012": ("warn", "old Roblox API"),
    "V013": ("error", "a client script asks for something that exists only on the server"),
    "V014": ("error", "LocalPlayer is nil on the server: take the player from the event"),
    "V015": ("error", "used above the line that declares it, there it is an empty global (nil): move the 'local' up"),
    "V016": ("warn", "a script listens to its own end: Roblox cuts its connections when it is destroyed, so this clean-up may never run. Let a script that stays do it (ChildRemoved)"),
    "V017": ("warn", "the 'purchase finished' event is no proof: it also comes for a free trial, and cheaters may fake it"),
}

# old name -> what to write today
OLD_API = {
    "BodyVelocity": "LinearVelocity", "BodyPosition": "AlignPosition", "BodyGyro": "AlignOrientation",
    "BodyAngularVelocity": "AngularVelocity", "BodyForce": "VectorForce", "BodyThrust": "VectorForce",
    "FindPartOnRay": "workspace:Raycast", "FindPartOnRayWithIgnoreList": "workspace:Raycast",
    "FindPartOnRayWithWhitelist": "workspace:Raycast", "SetPrimaryPartCFrame": "PivotTo", "connect": "Connect",
}

_SAFE_LAST_WORDS = {"then", "do", "else", "repeat", "return", "and", "or", "not", "in", "local", "end", "true", "false", "nil"}
RE_HEADER = re.compile(r"\bfunction\b[^()]*\([^()]*\)\s*(:.*)?$")  # what follows is the body
RE_NUMBER = re.compile(r"(?<![\w.])\.?\d[\w.]*$")
RE_SUGAR = re.compile(r"(\w+|[)\]])\s*(\"\"|\{[^{}]*\})$")  # f"text" and f{...} are calls, "text" and {...} are not


def _ends_callable(code: str) -> bool:
    """Tried with Luau itself: only names, `)`, `]` and calls without brackets can be called on the next line"""
    code = code.rstrip()
    if not code or RE_HEADER.search(code) or RE_NUMBER.search(code):
        return False
    if code[-1] in "\"}":
        sugar = RE_SUGAR.search(code)
        return bool(sugar) and sugar.group(1) not in _SAFE_LAST_WORDS
    if not re.search(r"[\w)\]]$", code):
        return False
    word = re.search(r"(\w+)$", code)
    return not (word and word.group(1) in _SAFE_LAST_WORDS)


RE_DEPRECATED = re.compile(r"(?<![\w.:])(wait|spawn|delay)\s*\(")
RE_REMOTE_NEW = re.compile(r'Instance\.new\(\s*"(RemoteEvent|RemoteFunction|UnreliableRemoteEvent)"')
RE_FIRE = re.compile(r":(FireServer|FireClient|FireAllClients|InvokeServer|InvokeClient)\s*\(")
RE_LOAD = re.compile(r"\bloadstring\s*\(|\brequire\s*\(\s*\d+\s*\)")
RE_DIRECT = re.compile(r"\bgame\.(Players|Workspace|ReplicatedStorage|ServerStorage|ServerScriptService|Lighting|RunService)\b")
RE_ASYNC = re.compile(r":(GetAsync|SetAsync|UpdateAsync|IncrementAsync|RemoveAsync|GetSortedAsync|PostAsync|RequestAsync)\s*\(")
RE_OLD_NEW = re.compile(r'Instance\.new\(\s*["\'](Body\w+)["\']')
RE_OLD_CALL = re.compile(r":(FindPartOnRay\w*|SetPrimaryPartCFrame|connect)\s*\(")
RE_SERVER_ONLY = re.compile(r'GetService\(\s*["\'](ServerStorage|ServerScriptService|DataStoreService|ConfigService|MemoryStoreService)["\']')
RE_BOUGHT = re.compile(r"\.Prompt(GamePass|Product)PurchaseFinished\b")
RE_ATTR_MONEY = re.compile(r":GetAttribute\(\s*\"(Coins|Gems|Cash|Money|Level|Damage|Robux)\"", re.I)

OWN = r"script(?:\.Parent)*"
RE_OWN_NAME = re.compile(rf"\blocal\s+(\w+)\s*(?::[^=]+)?=\s*\(?\s*{OWN}\s*(?:::.*)?$")
RE_OWN_END = re.compile(rf"(?<![\w.])({OWN}|\w+)\.(?:Destroying|AncestryChanged)\b")

RE_BINDS = re.compile(r"\blocal\s+function\s+(\w+)|\blocal\s+([\w\s,:.?]+)|\bfor\s+([\w\s,:.?]+?)\s+in\b|\bfor\s+(\w+)|\bfunction\s+(\w+)\s*[(<]")
RE_PARAMS = re.compile(r"\bfunction\b[^()]*\(([^)]*)")
RE_TOP_LOCAL = re.compile(r"local\s+(?:function\s+)?(\w+)")
ALWAYS_THERE = set("game workspace script plugin shared math table string task os debug coroutine utf8 buffer bit32 vector print warn error assert type typeof "
                   "pairs ipairs next select unpack tostring tonumber pcall xpcall require wait spawn delay tick time newproxy rawget rawset rawequal rawlen "
                   "setmetatable getmetatable Enum Instance Vector2 Vector3 CFrame Color3 UDim UDim2 TweenInfo Random Ray RaycastParams NumberRange "
                   "NumberSequence ColorSequence Rect Region3 BrickColor DateTime Font".split())


def _names(code: str) -> set[str]:
    """names that this line declares: local, function, for, and what a function takes"""
    out: set[str] = set()
    for m in RE_BINDS.finditer(code):
        for part in next(g for g in m.groups() if g is not None).split(","):
            word = re.match(r"\s*(\w+)", part)
            if word:
                out.add(word.group(1))
    for m in RE_PARAMS.finditer(code):
        out.update(re.findall(r"(?:^|,)\s*(\w+)", m.group(1)))
    return out


def _too_early(codes: list[str]) -> list[tuple[int, str]]:
    """(line, name) for a `local` of the file itself that is already used further up. Any other declaration of that name above it: silent."""
    declared: set[str] = set()
    used: dict[str, int] = {}
    found, taking = [], False
    for n, code in enumerate(codes, 1):
        top = RE_TOP_LOCAL.match(code)
        if top and top.group(1) in used and top.group(1) not in declared | ALWAYS_THERE:
            found.append((used[top.group(1)], top.group(1)))
        declared |= _names(code)
        if taking:  # one parameter per line
            declared.update(re.findall(r"(?:^|,)\s*(\w+)", code))
        taking = bool(re.search(r"\bfunction\b[^()]*\([^()]*$", code)) or (taking and ")" not in code)
        # not a field (.x), a method or a type (: x), a key (x =) or the name of a type
        if "->" in code or re.match(r"\s*(export\s+)?type\s", code):
            continue
        for m in re.finditer(r"(?<![\w.])([A-Za-z_]\w*)(?=\s*(\(|\[|\.\w|:\w|\)|,|$|[-+*/<>~]|==|then\b|and\b|or\b|do\b))", code):
            if not re.search(r"(:|->|\||&|<)\s*$", code[:m.start()]):
                used.setdefault(m.group(1), n)
    return found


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

    def add(rule: str, ln: int, more: str = "") -> None:
        sev, msg = RULES[rule]
        found.append(Finding(rel, ln, rule, sev, msg + more))

    if not lines or not lines[0].strip().startswith("--!strict"):
        add("V001", 1)
    place = "/" + rel.replace("\\", "/")
    on_server = "/server/" in place or place.endswith((".server.luau", ".server.lua"))
    on_client = "/client/" in place or place.endswith((".client.luau", ".client.lua"))
    has_pcall = "pcall" in text
    is_net = rel.replace("\\", "/").endswith("Net/init.luau")
    in_block = False
    codes: list[str] = []
    old_calls: list[tuple[int, str]] = []
    mine: set[str] = set()  # names for the script itself or a folder it stands in
    prev_code = ""  # last non-blank code line, to tell a new statement from a continued expression
    for idx, raw in enumerate(lines, 1):
        if re.search(r"--.*\b(TODO|FIXME)\b", raw):
            add("V008", idx)
        code, in_block = _strip_strings_and_comments(raw, in_block)
        codes.append(code)
        stripped = code.strip()
        if not stripped:
            continue
        # A line starting with `(` is only ambiguous when the line before ended in something callable
        # (a name, `)`, `]`, `f{}`, `f""`): Luau then reads it as a call. After anything else it is just an
        # argument or a fresh statement.
        if stripped.startswith("(") and _ends_callable(prev_code):
            add("V002", idx)
        prev_code = stripped
        old_global = RE_DEPRECATED.search(code)
        if old_global and not re.search(r"\bfunction\s+$", code[:old_global.start()]):
            old_calls.append((idx, old_global.group(1)))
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
        bought = None if on_client else RE_BOUGHT.search(code)
        if bought and bought.group(1) == "GamePass" and not re.search(r"UserOwnsGamePassAsync|GetPassOwnershipAsync", text):
            add("V017", idx, ". Ask UserOwnsGamePassAsync on the server before you give anything")
        elif bought and bought.group(1) == "Product" and not re.search(r"ProcessReceipt|BindReceiptHandler", text):
            add("V017", idx, ". Products are given in ProcessReceipt only")
        if not has_pcall and RE_ASYNC.search(code):
            add("V011", idx)
        old = RE_OLD_CALL.search(code) or ("Instance.new" in code and RE_OLD_NEW.search(raw))
        if old and old.group(1) in OLD_API:
            add("V012", idx, f": {old.group(1)} is now {OLD_API[old.group(1)]}")
        if on_client and "GetService" in code and RE_SERVER_ONLY.search(raw):
            add("V013", idx)
        if on_server and re.search(r"\bPlayers\.LocalPlayer\b", code):
            add("V014", idx)
        named = RE_OWN_NAME.search(code)
        if named:
            mine.add(named.group(1))
        ends = RE_OWN_END.search(code)
        if ends and (ends.group(1).startswith("script") or ends.group(1) in mine):
            add("V016", idx)
        if re.match(r"while\s+true\s+do\b", stripped):
            depth, body_yields = 1, False
            for j in range(idx, min(len(lines), idx + 200)):
                body, _ = _strip_strings_and_comments(lines[j], False)
                if re.search(r"\b[wW]ait\w*\s*\(|\w+Async\s*\(|coroutine\.yield|\b(break|return)\b", body):
                    body_yields = True
                depth += len(re.findall(r"\b(do|then|function)\b", body)) - len(re.findall(r"\bend\b", body))
                if depth <= 0:
                    break
            if not body_yields:
                add("V005", idx)
    own = set().union(*map(_names, codes)) if codes else set()  # a function of the file itself may be called wait
    for ln, name in old_calls:
        if name not in own:
            add("V004", ln)
    for ln, name in _too_early(codes):
        add("V015", ln, f": {name}")
    return sorted(found, key=lambda f: f.line)


def lint(paths: list[Path], root: Path, skip: tuple[str, ...] = ("Packages", "vendor", "ServerPackages", "node_modules")) -> list[Finding]:
    results: list[Finding] = []
    for p in paths:
        files = [p] if p.is_file() else sorted(p.rglob("*.luau")) + sorted(p.rglob("*.lua"))
        for f in files:
            if any(part in skip for part in f.parts):
                continue
            results += lint_file(f, root)
    return results
