# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
# python pack.py   puts src/ into JellyPop.rbxmx, one file to drag into Studio
import pathlib
from xml.sax.saxutils import escape
here = pathlib.Path(__file__).resolve().parent.parent
n = 0
def item(cls, name, inner="", source=None):
    global n
    n += 1
    code = "" if source is None else f'<ProtectedString name="Source">{escape(source)}</ProtectedString>'
    return f'<Item class="{cls}" referent="R{n}"><Properties><string name="Name">{escape(name)}</string>{code}</Properties>{inner}</Item>'
mods = "".join(item("ModuleScript", f.stem, "", f.read_text("utf-8")) for f in sorted((here / "src").glob("*.luau")) if ".client" not in f.name)
start = item("LocalScript", "JellyPopStart", "", (here / "src/Start.client.luau").read_text("utf-8"))
out = '<roblox version="4">' + item("Folder", "JellyPop", mods) + start + "</roblox>"
(here / "JellyPop.rbxmx").write_text(out, "utf-8")
print("JellyPop.rbxmx", len(out) // 1024, "KB")
