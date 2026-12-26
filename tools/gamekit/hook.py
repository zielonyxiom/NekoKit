# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""The part of NekoKit that doesn't depend on the memory of a model.

AI tools start it by themselves (gamekit ai writes their settings):
    hook.py start <tool>   a session begins: check the kit, show the sign, give the short rules
    hook.py ask <tool>     the person wrote something: which skill fits? (not in Cursor, it takes no words from here)
    hook.py edit <tool>    a file was written: look at it at once
    hook.py stop <tool>    the AI wants to end its turn: not with broken code

It reads and writes only inside the game's folder, sends nothing anywhere, and any fault in here lets the AI go on.
"""
from __future__ import annotations

import hashlib
import json
import os
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
GAME = Path(__file__).resolve().parents[2]
TRIES = 2  # so often the AI is sent back for the same work, then a person has to look

from gamekit import check, on, state  # noqa: E402
from gamekit.lint import lint_text  # noqa: E402
from gamekit.pick import pick  # noqa: E402


def memory(data: dict | None = None) -> dict:
    path = GAME / ".nekokit/session.json"
    if data is None:
        try:
            return json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            return {}
    path.parent.mkdir(exist_ok=True)
    half = path.with_suffix(f".{os.getpid()}.part")
    half.write_text(json.dumps(data), encoding="utf-8")
    half.replace(path)
    return data


def start(tool: str) -> dict:
    good, line, wrong = on.sign(GAME)
    text = [
        f"{line}",
        "Begin your first answer with exactly that line, so the person sees that the kit was really checked.",
        *(f"Broken: {w}" for w in wrong),
        "Rules: AGENTS.md. Scripts look at your files after each edit and before you stop. Fix what they say, don't argue with them.",
    ]
    if not on.said_hello(GAME):
        text.append("You have not met this person yet. Open .agents/skills/neko-hello/SKILL.md now and do it, before anything else.")
    text = "\n".join(text)
    if tool == "cursor":
        return {"additional_context": text}
    if tool == "antigravity":
        return {"injectSteps": [{"systemMessage": {"systemMessage": text}}]}
    return {"systemMessage": line, "hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": text}}


def ask(tool: str, event: dict, mine: dict) -> dict:
    """The person writes normal words, we name the skill. Their words are read here and not kept"""
    words = str(event.get("prompt") or event.get("lastUserInput") or "")
    mark = hashlib.sha1(words.encode("utf-8", "replace")).hexdigest()[:12]
    if tool == "antigravity" and mark == mine.get("heard"):
        return {}  # it asks again before every single step
    mine["heard"] = mark
    if not on.said_hello(GAME):
        return {}  # the hello comes first, and it leads to the right skill itself
    have = {p.parent.name for p in (GAME / ".agents/skills").glob("*/SKILL.md")}
    fits = [s for s in pick(words, have) if s not in mine.setdefault("skills", [])]
    if not fits:
        return {}
    mine["skills"] += fits
    text = (f"NekoKit: this message sounds like {' and '.join(f'.agents/skills/{s}/SKILL.md' for s in fits)}. Read it and work by it, unless they mean something else. "
            "They never have to name a skill. Say what you do in plain words.")
    if tool == "antigravity":
        return {"injectSteps": [{"systemMessage": {"systemMessage": text}}]}
    return {"hookSpecificOutput": {"hookEventName": "BeforeAgent" if tool == "gemini" else "UserPromptSubmit", "additionalContext": text}}


def studio_code(event: dict) -> list[str]:
    """Code that goes straight into Studio never becomes a file, so look at it on its way"""
    if "luau" not in str(event.get("tool_name", "")).lower() and "script" not in str(event.get("tool_name", "")).lower():
        return []
    given = event.get("tool_input")
    out = []
    for value in (given.values() if isinstance(given, dict) else []):
        if isinstance(value, str) and "\n" in value:
            out += [f"line {x.line} of the code you sent to Studio: {x.message}" for x in lint_text(value, "Studio") if x.rule in ("V002", "V004", "V005", "V007", "V012")]
    return out


def edit(tool: str, event: dict, mine: dict) -> dict:
    now = time.time()
    files = check.newer(GAME, mine.get("seen", mine["began"]))
    mine["seen"] = now - 1  # some disks count only whole seconds
    wrong = [f"{x.path}:{x.line} {x.message}" for x in check.code(GAME, files)] + check.secrets(GAME, files) + studio_code(event)
    fresh = [k for k in check.kinds(files) if k not in mine["kinds"]]
    mine["kinds"] += fresh
    hints = [check.KINDS[k][1] for k in fresh]
    if not wrong and not hints:
        return {}
    text = "\n".join((["NekoKit check, fix this now:", *wrong[:8]] if wrong else []) + (["NekoKit, for this kind of code:", *hints] if hints else []))
    if tool == "cursor":
        return {"additional_context": text}
    if tool == "gemini":
        return {"hookSpecificOutput": {"hookEventName": "AfterTool", "additionalContext": text}}
    if wrong:
        return {"decision": "block", "reason": text}
    return {"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext": text}}


def stop(tool: str, mine: dict, light: bool) -> dict:
    files = check.newer(GAME, mine["began"])
    wrong = check.errors(GAME, files) if files else []
    todo = []
    if files and not light:
        page = GAME / "docs/STATE.md"
        if page.is_file() and page.stat().st_mtime < min(f.stat().st_mtime for f in files) and "state" not in mine["asked"]:
            mine["asked"].append("state")
            todo.append("docs/STATE.md is older than your code. Write in one or two lines what works now, what is not tested, what comes next.")
        risky = [k for k in check.kinds(files) if k in check.RISKY and k not in mine["asked"]]
        if risky:
            mine["asked"] += risky
            todo.append(f"You touched {' and '.join(risky)}. Do the role .agents/agents/reviewer.md on these files once, and say what it found in five lines at most.")
    if not wrong:
        mine["tries"] = 0
    stubborn = sorted(wrong) == mine.get("gave_up")
    if wrong and not stubborn:
        mine["tries"] = mine.get("tries", 0) + 1
    if wrong and (stubborn or mine["tries"] > TRIES):
        mine["gave_up"], mine["tries"] = sorted(wrong), 0
        if not todo:
            note = "(=x.x=) NekoKit: not finished, a person has to look: " + " | ".join(wrong[:4])
            return {} if stubborn or tool in ("cursor", "antigravity") else {"systemMessage": note}
        wrong = []
    if not wrong and not todo:
        return {}
    text = "\n".join(["NekoKit check before you stop:", *wrong[:8], *todo, "Then finish your answer. Say plainly what you did not test."])
    if tool == "cursor":
        return {"followup_message": text}
    if tool == "antigravity":
        return {"decision": "continue", "reason": text}
    return {"decision": "deny" if tool == "gemini" else "block", "reason": text}


def main() -> int:
    what, tool = sys.argv[1], sys.argv[2]
    raw = b"" if sys.stdin.isatty() else sys.stdin.buffer.read()
    try:
        event = json.loads(raw.decode("utf-8-sig") or "{}")
    except ValueError:
        event = {}
    level = state.load(GAME)["checks"]
    if level == "off":
        return 0
    key = str(event.get("session_id") or event.get("conversation_id") or event.get("sessionId") or "one")
    everything = memory()
    rows = everything.setdefault("sessions", {})
    if what == "start" and event.get("source") not in ("compact", "resume"):
        rows.pop(key, None)
    mine = rows.setdefault(key, {"began": time.time() - 1, "kinds": [], "asked": []})
    if what == "start":
        mine["skills"] = []  # a shortened chat has forgotten what it read
    answer = start(tool) if what == "start" else ask(tool, event, mine) if what == "ask" else edit(tool, event, mine) if what == "edit" else stop(tool, mine, level == "light")
    mine["last"] = time.time()
    everything["sessions"] = dict(sorted(rows.items(), key=lambda r: r[1].get("last", 0))[-20:])
    if not event.get("selftest"):
        everything.setdefault("ran", {})[f"{tool} {what}"] = time.time()
        memory(everything)
    if answer:
        sys.stdout.write(json.dumps(answer))  # plain ASCII, so no console can break it
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as e:  # noqa: BLE001 - a broken check must never stop somebody's work
        print(f"NekoKit hook: {e}", file=sys.stderr)
        raise SystemExit(1) from None
