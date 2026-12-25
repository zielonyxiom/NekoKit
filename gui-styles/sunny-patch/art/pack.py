# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
# python pack.py [folder]   folder: what flat.mjs and draw.py drew, packed on the sheets of images/. Then src/ goes into SunnyPatch.rbxmx
import pathlib, sys
from xml.sax.saxutils import escape
here = pathlib.Path(__file__).resolve().parent.parent
if len(sys.argv) > 1:
    from PIL import Image
    src = pathlib.Path(sys.argv[1])
    text = (here / "src/Images.luau").read_text("utf-8")
    names = text.split("local ICONS = [[")[1].split("]]")[0].split()
    pic = lambda n: Image.open(src / f"{n}.png").convert("RGBA")
    for s in range(0, len(names), 16):
        sheet = Image.new("RGBA", (1024, 1024))
        for i, n in enumerate(names[s:s + 16]):
            sheet.paste(pic(n).resize((248, 248), Image.LANCZOS), (i % 4 * 256 + 4, i // 4 * 256 + 4))
        sheet.save(here / f"images/Icons{s // 16 + 1}.png")
    for part in ("Light",):
        sheet = Image.new("RGBA", (1024, 1024))
        for line in text.split(f"local {part.upper()} = {{")[1].split("\n}")[0].strip().split("\n"):
            n, r = line.split("=", 1)
            x, y, w, h = (int(v) for v in r.strip(" ,{}\t").split(","))
            sheet.paste(pic("tex/" + n.strip()).resize((w - 4, h - 4), Image.LANCZOS), (x + 2, y + 2))
        sheet.save(here / f"images/{part}.png")
n = 0
def item(cls, name, inner="", source=None, more=""):
    global n
    n += 1
    code = "" if source is None else f'<ProtectedString name="Source">{escape(source)}</ProtectedString>'
    return f'<Item class="{cls}" referent="R{n}"><Properties><string name="Name">{escape(name)}</string>{code}{more}</Properties>{inner}</Item>'
mods = "".join(item("ModuleScript", f.stem, "", f.read_text("utf-8")) for f in sorted((here / "src").glob("*.luau")) if ".client" not in f.name)
# RunContext 2 = Client: the script runs wherever the folder is
start = item("Script", "Start", "", (here / "src/Start.client.luau").read_text("utf-8"), '<token name="RunContext">2</token>')
out = '<roblox version="4">' + item("Folder", "SunnyPatch", mods + start) + "</roblox>"
(here / "SunnyPatch.rbxmx").write_text(out, "utf-8")
print("SunnyPatch.rbxmx", len(out) // 1024, "KB")
