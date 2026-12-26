# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
# python pack.py [art]   art: draws every picture again and packs the sheets of images/ (pip install pillow numpy scipy). Then src/ goes into PixelKeep.rbxmx
import pathlib, sys
from xml.sax.saxutils import escape
here = pathlib.Path(__file__).resolve().parent.parent
if len(sys.argv) > 1:
    from fx import E, H, I, P, Image, Pix, boom, boss, draw, slash, wall
    text = (here / "src/Images.luau").read_text("utf-8")
    names = lambda key: text.split(f"{key} = [[")[1].split("]]")[0].split()
    def pack(list_, out, row, cell, size, zoom, ox, oy, make):
        sheet = Image.new("RGBA", (1024, 1024))
        for i, n in enumerate(list_):
            p = Pix(size, None, ox, oy)
            make(p, n)
            e = (cell - size * zoom) // 2
            sheet.paste(p.image().resize((size * zoom, size * zoom), 0), (i % row * cell + e, i // row * cell + e))
        sheet.save(here / f"images/{out}.png")
    def hero(p, n):
        if n in H: H[n](p)
        else:
            p.ox = p.oy = 0
            slash(p) if n == "Slash" else boom(p, int(n[-1]) - 1)
    pack(names("local HEROES"), "Heroes", 4, 256, 72, 3, 3, 6, hero)
    pack(names("local ICONS"), "Icons1", 8, 128, 36, 3, 2, 2, lambda p, n: (I.get(n) or P[n])(p))
    pack(names("Images.Emblems"), "Icons2", 8, 128, 36, 3, 2, 2, draw)
    p = Pix(176, 144, 8, 8); boss(p)
    sheet = Image.new("RGBA", (1024, 1024)); sheet.paste(p.image().resize((880, 720), 0), (0, 0)); sheet.save(here / "images/Boss.png")
    wall().resize((1024, 576), 0).save(here / "images/Village.png")
n = 0
def item(cls, name, inner="", source=None, more=""):
    global n
    n += 1
    code = "" if source is None else f'<ProtectedString name="Source">{escape(source)}</ProtectedString>'
    return f'<Item class="{cls}" referent="R{n}"><Properties><string name="Name">{escape(name)}</string>{code}{more}</Properties>{inner}</Item>'
mods = "".join(item("ModuleScript", f.stem, "", f.read_text("utf-8")) for f in sorted((here / "src").glob("*.luau")) if ".client" not in f.name)
# RunContext 2 = Client: the script runs wherever the folder is
start = item("Script", "Start", "", (here / "src/Start.client.luau").read_text("utf-8"), '<token name="RunContext">2</token>')
out = '<roblox version="4">' + item("Folder", "PixelKeep", mods + start) + "</roblox>"
(here / "PixelKeep.rbxmx").write_text(out, "utf-8")
print("PixelKeep.rbxmx", len(out) // 1024, "KB")
