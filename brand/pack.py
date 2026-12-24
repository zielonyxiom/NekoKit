# ~ prepkit ~
#            z  z
#    /\_/\  z _____
#   ( -.- )__/     \   @Zielonyziomek
#    \_________)_)__)  Roblox Prepkit
#                      github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""Step 3: small files for the page.   python brand/pack.py <folder with the pictures>     needs: pip install Pillow"""
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
FROM = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "out"
for name in ("banner-light", "banner-dark"):
    Image.open(FROM / f"{name}.png").save(HERE / f"{name}.webp", quality=90, method=6)
Image.open(FROM / "social.png").convert("RGB").save(HERE / "social.jpg", quality=92)
(HERE / "things").mkdir(exist_ok=True)
for name in ("brick", "book", "camera", "pad", "lens", "axe", "brush", "wrench"):
    picture = Image.open(FROM / f"{name}.png")
    if name in ("brush", "wrench"):  # long things fill a square better when they lie diagonal
        picture = picture.crop(picture.getbbox()).rotate(45, Image.BICUBIC, expand=True)
        picture = picture.crop(picture.getbbox())
        side = int(max(picture.size) * 1.08)
        square = Image.new("RGBA", (side, side))
        square.paste(picture, ((side - picture.width) // 2, (side - picture.height) // 2))
        picture = square
    picture.resize((256, 256), Image.LANCZOS).save(HERE / "things" / f"{name}.webp", quality=92, method=6)
