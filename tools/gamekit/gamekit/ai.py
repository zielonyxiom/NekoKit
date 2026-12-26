# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit ai: the same rules, skills and helper agents for every AI tool.

One truth: AGENTS.md, .agents/skills and .agents/agents. Many tools read these by themselves. For the others this writes
small files that point there, and settings that let a tool start our checks by itself. Run it again after you changed a skill's description or a helper agent.
"""
from __future__ import annotations

import json
import re
import shutil
import sys
from pathlib import Path

from .cats import LINE

# what each tool needs on top of AGENTS.md and .agents/. Read in the tools' docs in December 2026
NEEDS = {
    "claude": ["claude-rules", "claude-skills", "claude-agents"],
    "codex": ["codex-agents"],
    "cursor": ["claude-agents"],
    "gemini": ["gemini-rules", "gemini-agents"],
    "antigravity": [],
    "copilot": ["copilot-agents"],
    "opencode": ["opencode-agents"],
    "windsurf": [],
    "cline": ["claude-skills"],
}
# tools that can start our checks by themselves: file, and event -> (its name there, which tools wake it)
HOOKS = {
    "claude": (".claude/settings.json", {"start": ("SessionStart", ""), "ask": ("UserPromptSubmit", ""), "edit": ("PostToolUse", "Edit|Write|.*luau.*|.*script.*"), "stop": ("Stop", "")}),
    "codex": (".codex/hooks.json", {"start": ("SessionStart", ""), "ask": ("UserPromptSubmit", ""), "edit": ("PostToolUse", "apply_patch|Edit|Write|.*luau.*|.*script.*"), "stop": ("Stop", "")}),
    "gemini": (".gemini/settings.json", {"start": ("SessionStart", ""), "ask": ("BeforeAgent", ""), "edit": ("AfterTool", "write_file|replace|.*luau.*|.*script.*"), "stop": ("AfterAgent", "")}),
    "cursor": (".cursor/hooks.json", {"start": ("sessionStart", ""), "edit": ("postToolUse", "Write"), "stop": ("stop", "")}),
    "antigravity": (".agents/hooks.json", {"start": ("SessionStart", ""), "ask": ("PreInvocation", ""), "stop": ("Stop", "")}),
}
SCRIPT = "tools/gamekit/hook.py"
START = ("claude", "codex", "gemini", "opencode")  # the command has the same name
MARK = "made by gamekit ai"
NOTE = f"{MARK}. Change .agents/ instead, then run it again"
# how hard a role thinks, for the tools that can set it. All others: high
EFFORT = {"growth": "medium", "qa": "medium", "researcher": "medium", "vfx_audio": "medium"}


def _read(path: Path) -> tuple[str, str, str]:
    """name, description, body of a skill or an agent"""
    text = path.read_text(encoding="utf-8").replace("\r\n", "\n")
    m = re.match(r"---\n(.*?)\n---\n(.*)", text, re.S)
    if not m:
        raise ValueError(f"{path}: must start with --- name, description ---")
    head = dict(line.split(":", 1) for line in m[1].split("\n") if re.match(r"[\w-]+:", line))
    name, about = (head.get(k, "").strip().strip("\"'") for k in ("name", "description"))
    if not name or not about:
        raise ValueError(f"{path}: name or description is missing")
    return name, about, m[2].split("<!-- nekokit -->")[0].strip()


def _page(name: str, about: str, body: str, extra: str = "") -> str:
    head = f"---\nname: {name}\ndescription: {json.dumps(about, ensure_ascii=False)}\n{extra}---\n"
    return f"{head}<!-- {NOTE} -->\n{body}\n\n<!-- {LINE} -->\n"


def _toml(name: str, about: str, body: str, effort: str) -> str:
    if '"""' in body or "\\" in body:
        raise ValueError(f".agents/agents/{name}.md: no backslash and no triple quotes, Codex can't read them")
    return (f"# {NOTE}\n# {LINE}\nname = {json.dumps(name)}\ndescription = {json.dumps(about, ensure_ascii=False)}\n"
            f'model_reasoning_effort = "{effort}"\ndeveloper_instructions = """\n{body}\n"""\n')


def files(game: Path, tools: list[str]) -> dict[str, str]:
    """path: content of everything the chosen tools need"""
    needs = {n for t in tools for n in NEEDS[t]}
    out: dict[str, str] = {}
    if "claude-rules" in needs:
        out["CLAUDE.md"] = f"<!-- {MARK}. The rules are in AGENTS.md, for every AI -->\n@AGENTS.md\n"
    if "claude-skills" in needs:
        for skill in sorted((game / ".agents/skills").glob("*/SKILL.md")):
            name, about, _ = _read(skill)
            body = f"Read `.agents/skills/{name}/SKILL.md` now, the whole file, and follow it. Other files of this skill are in that folder too."
            out[f".claude/skills/{name}/SKILL.md"] = _page(name, about, body)
    for role in sorted((game / ".agents/agents").glob("*.md")):
        name, about, body = _read(role)
        effort = EFFORT.get(name, "high")
        if "claude-agents" in needs:
            extra = f"effort: {effort}\n" + ("disallowedTools: Edit, Write, NotebookEdit\n" if name == "reviewer" else "")
            out[f".claude/agents/{name}.md"] = _page(name, about, body, extra)
        if "gemini-agents" in needs:
            out[f".gemini/agents/{name}.md"] = _page(name, about, body)
        if "copilot-agents" in needs:
            out[f".github/agents/{name}.agent.md"] = _page(name, about, body)
        if "opencode-agents" in needs:
            out[f".opencode/agents/{name}.md"] = _page(name, about, body, "mode: subagent\n")
        if "codex-agents" in needs:
            out[f".codex/agents/{name}.toml"] = _toml(name, about, body, effort)
    return out


def _hand(path: Path, now: str) -> str:
    """The owner wrote this file. What is left to do by hand, or nothing."""
    if path.name == "CLAUDE.md":
        return "" if "@AGENTS.md" in now else "your own file was kept. Add this line to it: @AGENTS.md"
    return "your own file was kept"


def python() -> str:
    """The word that starts Python 3.10 or newer on this PC"""
    for name in ("python", "python3", "py"):
        if shutil.which(name) and (name != "python" or sys.platform == "win32"):
            return name
    return "python"


def settings(tool: str, now: dict) -> dict:
    """The tool's own settings with our checks in them. Everything that was there stays."""
    out = json.loads(json.dumps(now))
    if tool == "gemini":
        names = out.setdefault("context", {}).get("fileName", ["GEMINI.md"])
        names = [names] if isinstance(names, str) else list(names)
        out["context"]["fileName"] = names if "AGENTS.md" in names else ["AGENTS.md", *names]
    if tool == "cursor":
        out.setdefault("version", 1)
    word = python()
    home = out.setdefault("NekoKit", {}) if tool == "antigravity" else out.setdefault("hooks", {})
    for what, (event, wakes) in HOOKS[tool][1].items():
        line = f"{word} {SCRIPT} {what} {tool}"
        if tool == "claude":  # no shell between, the folder may have spaces, and the AI may stand in another one
            one: dict = {"type": "command", "command": word, "args": ["${CLAUDE_PROJECT_DIR}/" + SCRIPT, what, tool], "timeout": 30}
        elif tool == "cursor":
            one = {"command": line, **({"matcher": wakes} if wakes else {}), **({"loop_limit": 3} if what == "stop" else {})}
        elif tool == "gemini":
            one = {"type": "command", "name": f"nekokit-{what}", "command": line, "timeout": 30000}
        else:
            one = {"type": "command", "command": line, "timeout": 30}
        group = one if tool == "cursor" else {**({"matcher": wakes} if wakes else {}), "hooks": [one]}
        rest = [g for g in home.get(event, []) if SCRIPT not in json.dumps(g)]
        home[event] = [*rest, group]
    return out


def put_settings(game: Path, tool: str, check: bool) -> tuple[str, bool, str]:
    """(file, was it already right, note)"""
    rel = HOOKS[tool][0]
    path = game / rel
    now: dict = {}
    if path.exists():
        try:
            now = json.loads(path.read_text(encoding="utf-8-sig"))
            new = settings(tool, now)
        except (ValueError, AttributeError, TypeError):
            return rel, True, f"your own file can't be read as plain JSON, it was kept. The self-checks for {tool} are not on"
    else:
        new = settings(tool, now)
    if new == now:
        return rel, True, ""
    if not check:
        if path.exists():
            keep = game / ".nekokit/before" / rel
            if not keep.exists():
                keep.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(path, keep)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(new, indent=2, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    return rel, False, ""


def sync(game: Path, tools: list[str], check: bool = False) -> tuple[list[str], list[str], list[str]]:
    """(written, or missing with check; already right; notes)"""
    if not (game / "AGENTS.md").is_file() or not (game / ".agents/skills").is_dir():
        raise FileNotFoundError(f"{game}: no AGENTS.md or no .agents/skills. First: gamekit add")
    changed: list[str] = []
    fine: list[str] = []
    notes: list[str] = []
    for rel, text in files(game, tools).items():
        path = game / rel
        if path.exists():
            now = path.read_text(encoding="utf-8").replace("\r\n", "\n")
            if now == text:
                fine.append(rel)
                continue
            if MARK not in now:
                todo = _hand(path, now)
                if todo:
                    notes.append(f"{rel}: {todo}")
                else:
                    fine.append(rel)
                continue
        changed.append(rel)
        if not check:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8", newline="\n")
    for tool in tools:
        if tool in HOOKS and (game / SCRIPT).is_file():
            rel, right, note = put_settings(game, tool, check)
            (fine if right else changed).append(rel)
            if note:
                notes.append(f"{rel}: {note}")
    return changed, fine, notes


def pick(text: str) -> list[str]:
    """ "claude,codex" or "all" """
    if text.strip().lower() == "all":
        return list(NEEDS)
    tools = [t.strip().lower() for t in text.split(",") if t.strip()]
    wrong = [t for t in tools if t not in NEEDS]
    if wrong or not tools:
        raise ValueError(f"unknown AI: {', '.join(wrong) or 'none'}. Known: all, {', '.join(NEEDS)}. Another tool: tell it to read AGENTS.md")
    return tools


def first_words(tools: list[str]) -> str:
    who = "claude, codex or your AI" if len(tools) == len(NEEDS) else " or ".join(t for t in tools if t in START) or "your AI"
    return f"start {who} here and just say hello. It asks you what you want to make."
