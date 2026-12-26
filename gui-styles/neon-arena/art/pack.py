# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
# python pack.py   puts src/ into NeonArena.rbxmx. The flat pictures of images/ come from flat.mjs
import pathlib
from xml.sax.saxutils import escape
here = pathlib.Path(__file__).resolve().parent.parent
n = 0
def item(cls, name, inner="", source=None, more=""):
    global n
    n += 1
    code = "" if source is None else f'<ProtectedString name="Source">{escape(source)}</ProtectedString>'
    return f'<Item class="{cls}" referent="R{n}"><Properties><string name="Name">{escape(name)}</string>{code}{more}</Properties>{inner}</Item>'
mods = "".join(item("ModuleScript", f.stem, "", f.read_text("utf-8")) for f in sorted((here / "src").glob("*.luau")) if ".client" not in f.name)
# RunContext 2 = Client: the script runs wherever the folder is
start = item("Script", "Start", "", (here / "src/Start.client.luau").read_text("utf-8"), '<token name="RunContext">2</token>')
out = '<roblox version="4">' + item("Folder", "NeonArena", mods + start) + "</roblox>"
(here / "NeonArena.rbxmx").write_text(out, "utf-8")
print("NeonArena.rbxmx", len(out) // 1024, "KB")
