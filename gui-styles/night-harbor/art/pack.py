# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
# python pack.py [folder]   folder: what flat.mjs and draw.py drew, packed on the sheets of images/. Then src/ goes into NightHarbor.rbxmx
import pathlib, sys
from xml.sax.saxutils import escape
here = pathlib.Path(__file__).resolve().parent.parent
if len(sys.argv) > 1:
    from PIL import Image, ImageFilter
    src = pathlib.Path(sys.argv[1])
    text = (here / "src/Images.luau").read_text("utf-8")
    names = text.split("local ICONS = [[")[1].split("]]")[0].split()
    pic = lambda n: Image.open(src / f"{n}.png").convert("RGBA")
    def stone(n, color):  # the carved spiral glows
        im = pic(n).resize((256, 256), Image.LANCZOS)
        mask = pic("tex/Swirl").resize((150, 150), Image.LANCZOS).getchannel("A")
        full = Image.new("L", (256, 256)); full.paste(mask, (50, 54))
        for blur, amount in ((9, 1.3), (3, 1)):
            glow = Image.new("RGBA", (256, 256), color)
            glow.putalpha(full.filter(ImageFilter.GaussianBlur(blur)).point(lambda v: min(255, int(v * amount))))
            im = Image.alpha_composite(im, glow)
        white = Image.new("RGBA", (256, 256), tuple(min(255, c + (255 - c) * 3 // 5) for c in color)); white.putalpha(full)
        return Image.alpha_composite(im, white)
    glows = {"StoneGold": (255, 236, 130), "StoneGrey": (255, 130, 235), "StoneRed": (255, 170, 120)}
    for s in range(0, len(names), 16):
        sheet = Image.new("RGBA", (1024, 1024))
        for i, n in enumerate(names[s:s + 16]):
            im = stone(n, glows[n]) if n in glows else pic(n)
            sheet.paste(im.resize((248, 248), Image.LANCZOS), (i % 4 * 256 + 4, i // 4 * 256 + 4))
        sheet.save(here / f"images/Icons{s // 16 + 1}.png")
    for part in ("Deco", "Light"):
        sheet = Image.new("RGBA", (1024, 1024))
        for line in text.split(f"local {part.upper()} = {{")[1].split("\n}")[0].strip().split("\n"):
            n, r = line.split("=", 1)
            x, y, w, h = (int(v) for v in r.strip(" ,{}\t").split(","))
            sheet.paste(pic("tex/" + n.strip()).resize((w - 4, h - 4), Image.LANCZOS), (x + 2, y + 2))
        sheet.save(here / f"images/{part}.png")
    for n in ("Fish", "Rocks", "Dots"):
        pic("tex/" + n).save(here / f"images/{n}.png")
n = 0
def item(cls, name, inner="", source=None, more=""):
    global n
    n += 1
    code = "" if source is None else f'<ProtectedString name="Source">{escape(source)}</ProtectedString>'
    return f'<Item class="{cls}" referent="R{n}"><Properties><string name="Name">{escape(name)}</string>{code}{more}</Properties>{inner}</Item>'
mods = "".join(item("ModuleScript", f.stem, "", f.read_text("utf-8")) for f in sorted((here / "src").glob("*.luau")) if ".client" not in f.name)
# RunContext 2 = Client: the script runs wherever the folder is
start = item("Script", "Start", "", (here / "src/Start.client.luau").read_text("utf-8"), '<token name="RunContext">2</token>')
out = '<roblox version="4">' + item("Folder", "NightHarbor", mods + start) + "</roblox>"
(here / "NightHarbor.rbxmx").write_text(out, "utf-8")
print("NightHarbor.rbxmx", len(out) // 1024, "KB")
