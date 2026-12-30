# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit errors: the red and orange lines of the Output window in plain words, counted, with the line of code they come from.

Copy the Output window or the Developer Console (F9) into a file, or pipe it in:
    gamekit errors output.txt
    gamekit errors < output.txt
The first error is often the reason for the ones after it, so the list keeps the order in which they came.
"""
from __future__ import annotations

import re
from pathlib import Path

# what it looks like, what it means, what to do, guide. The first one that fits wins
KNOWN: list[tuple[str, str, str, str]] = [
    # luau while it runs
    (r"attempt to index nil with '?([^']*)'?", "Something is nil (not there), and the code asks it for '{0}'.",
     "Look at what stands left of '{0}'. FindFirstChild found nothing, a player left, or a table has no such entry. Check it with 'if not x then return end', and find out why it is missing", "11"),
    (r"attempt to index (?:a )?(\w+)(?: value)? with '?([^']*)'?", "The code asks for '{1}' on a {0}, and a {0} has no such thing.", "Print the value one line above. Usually a function gave back something else than expected", "11"),
    (r"attempt to call missing method '(\w+)' of (\w+)", "There is no function '{0}' on this {1}.", "Wrong name, or '.' and ':' mixed up. For a module: does it return the table with this function?", "11"),
    (r"attempt to call a nil value", "The code calls a function that does not exist here.", "Wrong name, or the 'local function' stands further down in the file. gamekit lint finds the second one", "11"),
    (r"attempt to perform arithmetic \((\w+)\) on (.+)", "Math ({0}) with something that is not a number: {1}.", "One of the two values is missing. For saved data: old players don't have a new key yet, give it a default", "11"),
    (r"attempt to compare (.+)", "Two things that can't be compared: {0}.", "One is nil or a text. tonumber(), or a default value", "11"),
    (r"attempt to concatenate (.+)", "Text joined with something that is not text: {0}.", "Use a text like `Hello {{name}}` with backticks, and find out why the value is missing", "11"),
    (r"attempt to get length of a nil value", "The code counts (#) a list that is not there.", "Give the list a default: list or {{}}", "11"),
    (r"attempt to iterate over a (\w+) value", "A 'for' loop got {0} and not a table.", "Check what the function in front of 'do' really returns", "11"),
    (r"attempt to modify a readonly table", "The code changes a table that is frozen on purpose, for example Config.", "Make a copy (table.clone) and change that. Values that change belong into data, not into Config", "11"),
    (r"invalid value \((\w+)\) at index (\S+) in table for 'concat'", "table.concat found a {0} at place {1}. It joins only texts and numbers.", "Turn each entry into a text first with tostring", "11"),
    (r"table index is (nil|NaN)", "A table entry is written with a key that is {0}.", "Check the key before writing. nil often means: the player or item is already gone", "11"),
    (r"stack overflow", "A function calls itself without an end.", "Two functions or two events that trigger each other. Add a way out", "12"),
    (r"invalid order function for sorting", "table.sort got a rule that contradicts itself.", "Use < and never <=, and compare the same thing for both sides", "11"),
    (r"Script timeout: exhausted allowed execution time|exhausted allowed execution time", "A loop ran so long without a pause that Roblox stopped it.", "task.wait() inside the loop, or split the work over several frames", "09"),
    (r"Maximum event re-entrancy depth exceeded", "An event triggers itself again and again.", "The handler changes the thing it listens to. Compare first and only write a new value", "11"),
    (r"Cannot call .* on a thread that is already 'waiting' in the task library", "A thread was woken up while task.wait still holds it.", "Keep the thread and task.cancel it, or use a BindableEvent instead of coroutine.resume", "11"),
    # modules
    (r"Requested module (?:was required recursively|experienced an error while loading)", "A module could not be loaded, so everything that needs it stops too.", "Its real error stands above this line. 'recursively': two modules require each other, move the shared part into a third", "11"),
    (r"Module code did not return exactly one value", "A ModuleScript has no 'return' at the end, or returns two things.", "Last line: return NameOfTheTable", "11"),
    # things and places
    (r"Infinite yield possible on '(.+?)'", "The code waits for something that does not come: {0}.", "Wrong name, wrong place, or it is made later. With streaming a client may not have it yet. Give WaitForChild a time and handle nil", "09"),
    (r"(\S+) is not a valid member of (.+)", "'{0}' does not exist in {1}.", "Wrong name, or it is not there yet: WaitForChild on the client, FindFirstChild when it may be missing", "11"),
    (r"The Parent property of (.+?) is locked", "Something was destroyed and then used again: {0}.", "Clone a new one, or hide it instead of Destroy when you need it again", "11"),
    (r"Unable to assign property (\w+)\. ?(.*)", "'{0}' got the wrong kind of value. {1}", "Position needs a Vector3, Color3 needs a Color3, Size in a GUI needs a UDim2", "11"),
    (r"Unable to cast (.+)", "Roblox wanted another kind of value: {0}.", "Look into the documentation of this function which types it takes, in which order", "11"),
    (r"The current (?:thread|identity|threadIdentity) (?:\(\d+\) )?cannot (\w+) '?(.+?)'?(?: \(lacking|$)", "A game script may not {0} {1}. Only Studio or a plugin can.", "Look for the way that is meant for games", "16"),
    (r"(?:invalid|missing) argument #(\d+)(.*)", "Value number {0} of a function call is wrong or missing.{1}", "Compare the call with the documentation, value by value", "11"),
    # server and client
    (r"Remote (?:event|function) invocation queue exhausted for (.+?);", "Messages arrive at {0} and nobody listens, so they are thrown away.", "Connect OnServerEvent or OnClientEvent early, before the first message is sent. The game also may send far too often", "11"),
    (r"(?:Fire|Invoke)(?:Server|Client|AllClients) can only be called from the (\w+)", "This call only works from the {0}.", "The script runs on the wrong side. Server: FireClient. Client: FireServer", "11"),
    # saving
    (r"\b(?:301|302|303|304|305|306)\b.*(?:request dropped|throttled)|request dropped\. Request was throttled|\w+(?:Experience|GameServer)Throttled", "Saving calls came faster than Roblox allows, and one was dropped.", "Save less often: every two minutes, on leaving and on closing. Never at each coin", "11"),
    (r"DataStore request was added to queue", "Saving calls come too fast. They wait in a queue, and a full queue drops them.", "Save less often, and never the same key twice within a few seconds", "11"),
    (r"(?:Studio access to APIs is not allowed|API access is not enabled|Can't write to DataStore from Studio)", "Saving is switched off for Studio.", "Publish the place, then Game Settings, Security, Enable Studio Access to API Services. For tests a mock store is safer", "13"),
    (r"You must publish this place to the web to access DataStore", "An unpublished place can't save.", "Normal in a fresh place. Publish it (private is fine), or test with a mock store", "13"),
    (r"Can(?:'t|not) (?:store|allow) (\w+) in DataStore", "A {0} can't be saved. Only numbers, texts, true, false and tables of them can.", "Save the numbers: x, y, z and not a Vector3, a name and not the model", "11"),
    (r"Serialized value exceeds|exceeds the 50 character limit", "The saved value or its key is too long.", "Keys up to 50 characters, values up to 4 MB. Save ids and counts, not whole things", "11"),
    # pictures, sounds, web
    (r"(?:Failed to load|Unable to download|Failed to preload|Asset).*(?:not approved|is not approved)", "Roblox has not checked this picture or sound yet, or refused it.", "Wait a few minutes after an upload. Still there: look at it in the Creator Hub", "15"),
    (r"(?:is not authorized to access Asset|not have permission to (?:access|use)|HTTP 403|Http(?:Error)?:? ?403)", "This game may not use that picture, sound or model.", "Give the game permission in the Creator Hub, or upload it to the account or group that owns the game", "15"),
    (r"(?:Failed to load sound|Failed to load animation|Animation failed to load|Failed to load)\s*(.*)", "A sound, picture or animation did not load. {0}", "Check the id. Animations must belong to the owner of the game", "10"),
    (r"Http requests are not enabled", "The game may not talk to web pages.", "Game Settings, Security, Allow HTTP Requests. Only on the server, and never with a secret key in the code", "28"),
    (r"HTTP 429|Too [Mm]any [Rr]equests", "Too many calls in a short time, the other side said stop.", "Fewer calls, remember the answers, wait longer after each failure", "28"),
    # reading the code
    (r"Expected (.+?) (?:when parsing|to close|\(to close)(.*?), got (.+)", "The code can't be read: {0} is missing before {2}.", "Count the 'end' and ')' above this line. After :Connect(function() the last line is 'end)'", "11"),
    (r"(?:Expected|Incomplete statement|Unknown global|Malformed)(.*)", "The code can't be read here.{0}", "Look at this line and the one above. gamekit lint src shows more", "11"),
]
STAMP = re.compile(r"^\s*(?:\[?\d{4}-\d\d-\d\d[T ])?\[?\d{1,2}:\d\d(?::\d\d)?(?:[.,]\d+)?\]?Z?\s*(?:--|-)?\s*")
TAIL = re.compile(r"\s+-\s+(Server|Client|Edit|Studio)(?:\s+-\s+(\S+?):(\d+))?\s*$")
AT = re.compile(r"^((?:[\w .@\-]+\.)*[\w @\-]+):(\d+): (.+)$")
STACK = re.compile(r"^\s*(?:Script '(.+?)', Line (\d+)|(\S+), line (\d+))")


def _same(text: str) -> str:
    return re.sub(r"\d+(?:\.\d+)?", "#", re.sub(r"Players\.[^.:' ]+", "Players.*", text))


def explain(text: str) -> dict | None:
    for look, means, do, guide in KNOWN:
        m = re.search(look, text)
        if m:
            words = [(g or "").strip() for g in m.groups()]
            return {"means": means.format(*words).strip(), "do": do.format(*words), "guide": guide}
    return None


def read(text: str) -> tuple[list[dict], int]:
    """(problems in the order they came, lines that are no problem)"""
    found: dict[tuple[str, str], dict] = {}
    other, last = 0, None
    for raw in text.splitlines():
        line = STAMP.sub("", raw).strip()
        if not line or line.startswith(("Stack Begin", "Stack End")):
            continue
        step = STACK.match(line)
        if step:
            if last is not None and not last["at"]:
                last["at"], last["line"] = step[1] or step[3], int(step[2] or step[4])
            continue
        side = where = number = None
        tail = TAIL.search(line)
        if tail:
            side, where, number = tail.groups()
            line = line[: tail.start()]
        at = AT.match(line)
        if at:
            where, number, line = at.groups()
        known = explain(line)
        if not known and not at:
            other += 1
            last = None
            continue
        key = (_same(where or ""), _same(line))
        last = found.get(key)
        if last:
            last["times"] += 1
            continue
        last = found[key] = {"message": line, "at": where or "", "line": int(number) if number else 0, "side": side or "", "times": 1, "known": known is not None, **(known or {})}
    return list(found.values()), other


def source(at: str, line: int, game: Path) -> tuple[str, str] | None:
    """The file behind ServerScriptService.Server.Services.Shop:12 and that line, if there is exactly one"""
    parts = [p for p in re.split(r"[./\\]", at) if p]
    if not parts or not line or not (game / "src").is_dir():
        return None
    files = [f for f in (game / "src").rglob("*.lua*") if f.name.split(".")[0] == parts[-1] or (f.name.startswith("init.") and f.parent.name.lower() == parts[-1].lower())]
    if len(files) > 1 and len(parts) > 1:
        files = [f for f in files if parts[-2].lower() in (p.lower() for p in f.parts)]
    if len(files) != 1:
        return None
    rows = files[0].read_text(encoding="utf-8", errors="replace").splitlines()
    return (files[0].relative_to(game).as_posix(), rows[line - 1].strip()) if line <= len(rows) else None
