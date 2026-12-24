# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""gamekit doctor: is this machine ready to build a Gamekit game?"""
from __future__ import annotations

import shutil
import subprocess

TOOLS = [
    ("codex", "the agent", "npm install -g @openai/codex"),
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


def check() -> list[dict]:
    rows = []
    for exe, job, fix in TOOLS:
        path = shutil.which(exe)
        version = ""
        if path:
            try:
                out = subprocess.run([path, "--version"], capture_output=True, text=True, timeout=10)
                version = (out.stdout or out.stderr).strip().splitlines()[0][:60] if (out.stdout or out.stderr) else ""
            except Exception:  # noqa: BLE001 - a broken tool is reported, not raised
                version = "?"
        rows.append({"tool": exe, "job": job, "ok": bool(path), "version": version, "fix": "" if path else fix})
    return rows
