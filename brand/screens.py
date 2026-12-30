# ~ nekokit ~
#            z  z
#    /\_/\  z _____
#   ( -.- )__/     \   @Zielonyziomek
#    \_________)_)__)  NekoKit
#                      github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Pictures of the kit at work. Every line in them is real output: this script runs the commands and photographs the answers.
Only the version is left out, or the pictures would be old after each update.

    python brand/screens.py            writes docs/pictures/*.webp
Needs node with playwright (set NODE_PATH to where it is installed) and pillow.
"""
from __future__ import annotations

import html
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

KIT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(KIT / "tools/gamekit"))
from gamekit import __version__  # noqa: E402
from gamekit.state import GAMES  # noqa: E402

OUT = KIT / "docs/pictures"
HOME = dict(os.environ)
RUN = [sys.executable, "-u", "tools/gamekit/run.py"]

# A service with three mistakes that weak models really make
BAD = '''--!strict
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("Candy")

local CandyService = { Name = "CandyService", Priority = 50 }

function CandyService.Start(_self: typeof(CandyService))
	Players.PlayerAdded:Connect(function(player)
		local candy = store:GetAsync(player.UserId)
		print(Players.LocalPlayer.Name, candy)
	end)
	while true do
		for _, player in Players:GetPlayers() do
			player:SetAttribute("Candy", 1)
		end
	end
end

return CandyService
'''

# Lines as Studio writes them, for the file above
LOG = """17:04:12.310  ServerScriptService.Server.Services.CandyService:11: attempt to index nil with 'Name'  -  Server - CandyService:11
17:04:13.402  Infinite yield possible on 'Players.Ann.PlayerGui:WaitForChild("Shop")'  -  Studio
17:04:13.402  Infinite yield possible on 'Players.Bob.PlayerGui:WaitForChild("Shop")'  -  Studio
17:04:14.000  DataStore request was added to queue. If request queue fills, further requests will be dropped. Try sending fewer requests. Key = 1  -  Studio
"""

# Two saves of an example place. The free cherry tree brought a script with it
LONG = "\n".join(f"print({n})" for n in range(212))


def thing(cls: str, name: str, inside: str = "", source: str = "") -> str:
    code = f'<ProtectedString name="Source"><![CDATA[{source}]]></ProtectedString>' if source else ""
    return f'<Item class="{cls}"><Properties><string name="Name">{name}</string>{code}</Properties>{inside}</Item>'


def save(file: Path, new: bool) -> None:
    table = thing("Model", "Table", thing("Part", "Top") + thing("Part", "Leg") * 4)
    oven = thing("Model", "Kitchen", thing("Model", "Oven", thing("Part", "Plate") * 36) + thing("Part", "Tile") * 170)
    spy = thing("Script", "Leaf", source="-- makes leaves move" + "\n" * 11 + "wait(5)" + " " * 240 + "require(4021337788)")
    tree = thing("Model", "Cherry Tree", thing("MeshPart", "Trunk") + thing("MeshPart", "Crown") + spy)
    world = thing("Folder", "Cafe", table * (9 if new else 12) + ("" if new else oven) + thing("Part", "Floor") * 48) + (tree if new else "")
    code = thing("Script", "Main", source="print('start')\nprint('ready')") + thing("ModuleScript", "GuestService", source="\n".join(LONG.split("\n")[:96]) if new else LONG) \
        + thing("ModuleScript", "MenuService", source="return 2\n-- cocoa" if new else "return 1")
    file.write_text(f'<roblox version="4">{thing("Workspace", "Workspace", world)}{thing("ServerScriptService", "ServerScriptService", code)}</roblox>', encoding="utf-8")


# An example game, for the page
STATE = """# State of Cat Cafe

## Works (seen running)
- Guests come in, sit down and order. Tested with 12 guests
- Coins, saving, leave and rejoin on the test store
- Shop with **four** big cards, on PC and phone

## Broken or half done
- Guests get stuck behind the big plant
- The oven has no sound yet

## Next
1. Path around the plant, then a test with 20 guests
2. Second room for 2,500 coins
3. Daily gift: connect `Daily` with the HUD

## Not tested yet
Two real players, a controller, real purchases
"""

PAGE = """<!doctype html><meta charset=utf8><style>
body{margin:0;background:transparent;font:500 17px/1.5 'JetBrains Mono','DejaVu Sans Mono',monospace;color:#DCE4F2;font-variant-ligatures:none}
.w{display:inline-block;min-width:%dpx;background:#111A2C;border:1px solid #2C4065;border-radius:12px;overflow:hidden}
.t{background:#22406F;padding:8px 16px;color:#F7F9FC;font-size:15px}.t b{color:#FF9B85;font-weight:500}
pre{margin:0;padding:14px 20px 18px;font:inherit;white-space:pre-wrap;max-width:%dpx;overflow-wrap:anywhere}
.r{padding-left:%dch;text-indent:-%dch;min-height:1.5em}.p{color:#8FA6CC}.c{color:#fff;font-weight:700}.x{color:#FF8A75}.o{color:#7FD6A2}.a{color:#F3C969}.s{color:#fff;font-weight:700}
</style><div class=w><div class=t><b>(=^.^=)</b> %s</div><pre>%s</pre></div>"""


def paint(text: str) -> str:
    rows = []
    for row in text.rstrip().split("\n"):
        kind = next((k for mark, k in (("✗", "x"), ("✓", "o"), ("!", "a"), ("(=", "s")) if row.lstrip().startswith(mark)), "")
        safe = html.escape(row)
        if kind in ("x", "o", "a"):
            mark = row.lstrip()[0]
            safe = safe.replace(mark, f"<span class={kind}>{mark}</span>", 1)
        elif kind:
            safe = f"<span class={kind}>{safe}</span>"
        rows.append(line(safe))
    return "".join(rows)


def line(safe: str) -> str:
    return f'<div class=r>{safe}</div>'


def browser(steps: str, sharp: float = 2) -> None:
    js = ("const{chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await b.newPage({deviceScaleFactor:%s,viewport:{width:1500,height:900}});%s;await b.close()})()" % (sharp, steps))
    subprocess.run(["node", "-e", js], check=True)


def shoot(name: str, title: str, parts: list[tuple[str, str]], width: int, tmp: Path, hang: int = 4) -> None:
    body = line("").join(line(f"<span class=p>&gt;</span> <span class=c>{html.escape(cmd)}</span>") + paint(text) if cmd else paint(text) for cmd, text in parts)
    (tmp / "p.html").write_text(PAGE % (width, width, hang, hang, html.escape(title), body), encoding="utf-8")
    browser(f"await p.goto('file://{tmp}/p.html');await p.locator('.w').screenshot({{path:'{tmp}/p.png',omitBackground:true}})")
    Image.open(tmp / "p.png").save(OUT / f"{name}.webp", quality=88, method=6)
    print(name, Image.open(tmp / "p.png").size)


def say(*words: str, cwd: Path, skip_cat: bool = True, stdin: str = "") -> str:
    got = subprocess.run([*RUN, *words], cwd=cwd, input=stdin, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", env=HOME).stdout
    if skip_cat and "github.com/zielonyxiom/NekoKit\n\n" in got:
        got = got.split("github.com/zielonyxiom/NekoKit\n\n", 1)[1]
    return got


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    tmp = Path(tempfile.mkdtemp())
    mine = GAMES.read_bytes() if GAMES.is_file() else None
    GAMES.unlink(missing_ok=True)
    try:
        HOME.update({"HOME": str(tmp), "USERPROFILE": str(tmp)})
        say("new", "Cat Cafe", str(tmp / "CatCafe"), cwd=KIT)
        game = tmp / "CatCafe"
        shoot("menu", "NekoKit.cmd", [("", say("menu", cwd=KIT, stdin="8\n").replace(__version__, "").split("Number:")[0].rstrip().rsplit("\n", 1)[0])], 620, tmp)
        shoot("on", "Cat Cafe", [("gamekit on", say("on", cwd=game).split("  · started")[0] )], 900, tmp, 21)
        # everything so far is saved in git, so only the new file gets checked
        for do in (["add", "-A"], ["-c", "user.name=neko", "-c", "user.email=neko@example.com", "commit", "-qm", "start", "--no-verify"]):
            subprocess.run(["git", *do], cwd=game, check=True)
        (game / "src/server/Services/CandyService.luau").write_text(BAD, encoding="utf-8")
        shoot("check", "Cat Cafe", [("gamekit check", say("check", cwd=game).replace("src/server/Services/", ""))], 1000, tmp)
        (tmp / "out.txt").write_text(LOG, encoding="utf-8")
        shoot("errors", "Cat Cafe", [("gamekit errors output.txt", say("errors", str(tmp / "out.txt"), cwd=game))], 1000, tmp, 12)
        save(game / "monday.rbxlx", False)
        save(game / "today.rbxlx", True)
        shoot("place", "Cat Cafe", [("gamekit place today.rbxlx --against monday.rbxlx", say("place", "today.rbxlx", "--against", "monday.rbxlx", cwd=game))], 1060, tmp)
        (game / "docs/STATE.md").write_text(STATE, encoding="utf-8")
        (game / "src/server/Services/CandyService.luau").write_text(BAD.replace("LocalPlayer.Name", "MaxPlayers").replace("\tend\nend\n\nreturn", "\t\ttask.wait(60)\n\tend\nend\n\nreturn"), encoding="utf-8")
        say("system", "Quests,Daily,Upgrades,Moments", cwd=game)
        say("page", "--no-open", cwd=game)
        browser(f"await p.setViewportSize({{width:1160,height:738}});await p.goto('file://{game}/.nekokit/page/index.html');await p.screenshot({{path:'{tmp}/p.png'}})", 1.5)
        Image.open(tmp / "p.png").save(OUT / "page.webp", quality=88, method=6)
        for name, file in (("economy", "example-economy"), ("economy-better", "example-economy-better")):
            say("economy", f"tools/gamekit/{file}.json", "--picture", str(tmp / "e.png"), cwd=KIT)
            Image.open(tmp / "e.png").save(OUT / f"{name}.webp", quality=90, method=6)
    finally:
        shutil.rmtree(tmp)
        GAMES.write_bytes(mine) if mine else GAMES.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
