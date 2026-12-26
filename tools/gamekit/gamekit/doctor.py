# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit doctor: is this machine ready to build a game?"""
from __future__ import annotations

import shutil
import subprocess

TOOLS = [
    ("rokit", "toolchain manager", "https://github.com/rojo-rbx/rokit"),
    ("rojo", "Studio sync", "rokit install"),
    ("wally", "packages", "rokit install"),
    ("stylua", "formatter", "rokit install"),
    ("selene", "linter", "rokit install"),
    ("luau-lsp", "type checker", "rokit install"),
    ("luau", "test runner (standalone Luau)", "https://github.com/luau-lang/luau/releases"),
    ("ffmpeg", "audio + video frames", "winget install Gyan.FFmpeg"),
    ("git", "version control", "winget install Git.Git"),
    ("node", "MCP servers (bloxscout, playwright)", "winget install OpenJS.NodeJS.LTS"),
]


AGENTS = ["claude", "codex", "cursor-agent", "gemini", "agy", "copilot", "opencode", "cline"]


def check() -> list[dict]:
    found = [a for a in AGENTS if shutil.which(a)]
    rows = [{"tool": "AI", "job": "one coding agent is enough", "ok": True, "version": ", ".join(found),
             "fix": "" if found else "none in this terminal. An app or editor with an agent is fine too: docs/playbook/36-ANY-AI.md"}]
    for exe, job, fix in TOOLS:
        path = shutil.which(exe)
        version = ""
        if path:
            try:
                out = subprocess.run([path, "--version"], capture_output=True, text=True, timeout=10)
                version = (out.stdout or out.stderr).strip().splitlines()[0][:60] if (out.stdout or out.stderr) else ""
            except Exception:  # noqa: BLE001 - a broken tool is reported, not raised
                version = "?"
        # rokit and aftman put a small stand-in on the PATH: it is found, but only runs where a list of tools is
        asleep = "failed to find tool" in version.lower()
        if asleep:
            version, fix = "", "found, but not for this folder. In the game's folder: rokit install"
        good = bool(path) and not asleep
        rows.append({"tool": exe, "job": job, "ok": good, "version": version, "fix": "" if good else fix})
    return rows
