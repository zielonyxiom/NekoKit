# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit check: the rules a script can prove. Hooks run it by themselves, git runs it before a commit, anybody can run it by hand.

It looks only at files that changed, so it stays fast and says nothing when everything is fine.
A game that lives only in Studio has no code files here. Then only documents and pins can be checked.
"""
from __future__ import annotations

import json
import re
import subprocess
from pathlib import Path

from . import keep
from .lint import Finding, lint_text

SKIP = {"Packages", "ServerPackages", "vendor", "node_modules", ".git", ".nekokit", "tools"}
STARTER = {"V001", "V003", "V006"}  # only true for the structure of the starter game
NEW_CODE = {"V004", "V012", "V017"}  # only a warning in old code, but nobody has to write it today
TEXT = {".luau", ".lua", ".json", ".md", ".toml", ".txt", ".py", ".js", ".ts", ".yml", ".yaml", ".env", ".ps1", ".sh", ".cmd"}
SECRETS = [
    ("a Roblox login cookie", re.compile(r"_\|WARNING:-DO-NOT-SHARE-THIS|\.ROBLOSECURITY\s*[=:]\s*[\"']?[\w|-]{40,}")),
    ("an AI key", re.compile(r"\bsk-(?:ant-|proj-)?[A-Za-z0-9_-]{24,}")),
    ("a GitHub key", re.compile(r"\b(?:ghp|gho|ghs|github_pat)_[A-Za-z0-9_]{30,}")),
    ("a Discord webhook", re.compile(r"discord(?:app)?\.com/api/webhooks/\d{10,}/[\w-]{30,}")),
]
# touched one of these? One sentence at the right moment beats a long rule at the start
KINDS = {
    "money": (re.compile(r"ProcessReceipt|BindReceiptHandler|PromptProductPurchase|PromptGamePassPurchase"),
              "Purchases: save first, then confirm. Each receipt counts once. Prices come from the server (guide 14)."),
    "saving": (re.compile(r"DataStoreService|ProfileStore|UpdateAsync|SetAsync|ProfileTemplate"),
               "Saving: no data loaded means no playing. New key needs a migration. Test leave and rejoin on a mock store (guide 11)."),
    "network": (re.compile(r"OnServerEvent|OnServerInvoke|Net\.handle\("),
                "Client messages: check type, range, distance, owner and rate on the server. Never take a price or damage from the client (guide 28)."),
    "screen": (re.compile(r"\"ScreenGui\"|UDim2\.|\"TextLabel\"|\"ImageButton\""),
               "Screens: look at it on PC and on a small phone before you say done (guide 08)."),
    "weak": (re.compile(r"__mode\s*="),
             "Weak tables: an Instance as weak key can vanish while it still lives. Use a normal table and clear it on Destroying (guide 08)."),
}
RISKY = ("money", "saving")


def code_files(game: Path) -> list[Path]:
    out = []
    for top in ("src", "tests"):
        for f in (game / top).rglob("*.lua*"):
            if f.suffix in (".lua", ".luau") and not SKIP & set(f.relative_to(game).parts):
                out.append(f)
    return out


def newer(game: Path, since: float) -> list[Path]:
    """Code files changed after this moment, whoever changed them"""
    return sorted(f for f in code_files(game) if f.stat().st_mtime > since)


def _git(game: Path, *args: str) -> str | None:
    try:
        run = subprocess.run(["git", *args], cwd=game, capture_output=True, timeout=20)
    except (OSError, subprocess.TimeoutExpired):
        return None
    return run.stdout.decode("utf-8", "replace") if run.returncode == 0 else None


def uncommitted(game: Path, staged: bool = False) -> list[Path] | None:
    """None: this is no git folder"""
    top = _git(game, "rev-parse", "--show-toplevel")
    if top is None:
        return None
    if staged:
        said = _git(game, "diff", "--cached", "--name-only", "-z", "--diff-filter=ACMR")
    else:
        a = _git(game, "diff", "HEAD", "--name-only", "-z", "--diff-filter=ACMR") or ""
        b = _git(game, "ls-files", "--others", "--exclude-standard", "-z", "--full-name") or ""
        said = a + b
    paths = {Path(top.strip()) / n for n in (said or "").split("\0") if n}
    home = game.resolve()
    return sorted(p for p in paths if p.is_file() and home in p.resolve().parents)


def _before(game: Path, path: Path) -> str:
    """The file as it was at the last commit, or nothing"""
    rel = path.resolve().relative_to(game.resolve()).as_posix()
    return _git(game, "show", f"HEAD:./{rel}") or ""


def code(game: Path, files: list[Path]) -> list[Finding]:
    """New mistakes only. What was in the file before is not this change's fault."""
    starter = (game / "src/shared/Net").is_dir()
    out: list[Finding] = []
    for f in files:
        if f.suffix not in (".lua", ".luau"):
            continue
        try:
            rel = f.resolve().relative_to(game.resolve())
        except ValueError:
            continue
        if SKIP & set(rel.parts) or not f.is_file():
            continue
        found = [x for x in lint_text(f.read_text(encoding="utf-8", errors="replace"), rel.as_posix())
                 if (x.severity == "error" or x.rule in NEW_CODE) and (starter or x.rule not in STARTER)]
        if not found:
            continue
        old: dict[str, int] = {}
        for x in lint_text(_before(game, f), rel.as_posix()):
            old[x.rule] = old.get(x.rule, 0) + 1
        for rule in sorted({x.rule for x in found}):
            same = [x for x in found if x.rule == rule]
            if len(same) > old.get(rule, 0):
                out += same[old.get(rule, 0):]
    return out


def secrets(game: Path, files: list[Path]) -> list[str]:
    out = []
    for f in files:
        if (f.suffix in TEXT or f.name.startswith(".env")) and f.is_file() and f.stat().st_size < 2_000_000:
            if f.name.startswith(".env"):
                continue  # its place, git ignores it. The staged check below looks at it
            text = f.read_text(encoding="utf-8", errors="replace")
            out += [f"{f.name}: looks like {what}. Take it out, and make a new one if it was shared" for what, rule in SECRETS if rule.search(text)]
    return out


def kinds(files: list[Path]) -> list[str]:
    text = "\n".join(f.read_text(encoding="utf-8", errors="replace") for f in files if f.is_file())
    return [k for k, (rule, _) in KINDS.items() if rule.search(text)]


def errors(game: Path, files: list[Path], staged: bool = False) -> list[str]:
    """What must be right before work is done. Empty means fine."""
    out = [f"{x.path}:{x.line} {x.message}" for x in code(game, files)]
    out += secrets(game, files)
    if staged:
        out += [f"{f.name}: this file holds keys and must not go into git" for f in files if f.name.startswith(".env") and not f.name.endswith(".example")]
    project = game / "default.project.json"
    if project.is_file():
        try:
            json.loads(project.read_text(encoding="utf-8"))
        except ValueError as e:
            out.append(f"default.project.json can't be read: {e}")
    if (game / "docs/BRIEF.md").is_file() and (game / "src/shared/Config").is_dir():
        out += [f"The owner loves this number: {m}" for m in keep.check(game)[1]]
    return out


def install_git(game: Path) -> str:
    """Before every commit, for every AI and for people. Another pre-commit script is never touched."""
    where = _git(game, "rev-parse", "--git-path", "hooks/pre-commit")
    if where is None:
        return "no git here yet"
    path = game / where.strip()
    text = ("#!/bin/sh\n# made by gamekit ai: checks the changed files before a commit\n"
            "[ -f tools/gamekit/run.py ] || exit 0\n"
            "for p in python3 python py; do\n"
            "  if \"$p\" -c 'import sys; sys.exit(sys.version_info < (3, 10))' >/dev/null 2>&1; then\n"
            "    exec \"$p\" tools/gamekit/run.py check --staged\n  fi\ndone\n"
            "echo 'NekoKit: no Python found, nothing was checked'\n")
    if path.exists() and "made by gamekit ai" not in path.read_text(encoding="utf-8", errors="replace"):
        return "you have your own pre-commit script, it was kept. Add to it: python tools/gamekit/run.py check --staged"
    if Path(_git(game, "rev-parse", "--show-toplevel").strip()).resolve() != game.resolve():
        return "this game is a part of a bigger git folder, no commit check was added"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")
    path.chmod(0o755)
    return ""
