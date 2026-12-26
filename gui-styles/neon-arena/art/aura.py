# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
# python3 aura.py player.png out_dir    fire around the shape of a player: Aura1 lies behind them, Aura2 in front.
# Both are white, so ImageColor3 gives them any color. Needs numpy, scipy and pillow.
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates, zoom

N = 768
rnd = np.random.default_rng(7)


def noise(cx, cy):
    """soft noise from 0 to 1 with cx times cy spots"""
    n = zoom(rnd.random((cy + 3, cx + 3)), (N / cy, N / cx), order=3)[:N, :N]
    return (n - n.min()) / (n.max() - n.min())


def fire(cx, cy):
    """thin bright lines that run upwards"""
    total, much, power = 0, 0, 1.0
    for k in range(5):
        total = total + power * (1 - abs(2 * noise(cx * 2**k, cy * 2**k) - 1)) ** 2
        much += power
        power *= 0.55
    return total / much


who = Image.open(sys.argv[1]).convert("RGBA").split()[3]
high = int(N * 0.74)
who = who.resize((who.width * high // who.height, high))
body = Image.new("L", (N, N))
body.paste(who, ((N - who.width) // 2, N - high - 30))
body = np.asarray(body) > 128
y, x = np.mgrid[0:N, 0:N].astype(float)
wave = (noise(7, 5) - 0.5) * 90
# above the player the fire is taller than at their sides
far = distance_transform_edt(~body)
up = map_coordinates(far, [np.minimum(y + 26 + 40 * noise(9, 4), N - 1), np.clip(x + wave * 0.5, 0, N - 1)], order=1)
near = np.minimum(far * 1.25, up)
glow = np.clip(1 - near / 125, 0, 1)
edge = np.minimum.reduce([x, N - x, y, N - y]) / 40
for name, light in (
    ("Aura1", np.clip(glow * 1.25 + (fire(11, 6) - 0.62) * 1.7, 0, 1) * (glow > 0) * np.clip(glow * 4, 0, 1)),
    ("Aura2", np.clip((fire(13, 7) - 0.45) * 2.6, 0, 1) * np.clip(1.25 - near / 60, 0, 1) * 0.8),
):
    light = np.clip(gaussian_filter(light, 0.8) * np.clip(edge, 0, 1), 0, 1)
    shade = 95 + 160 * np.clip(light * 0.75 + fire(16, 9) * 0.5 - 0.15, 0, 1)
    pic = np.dstack([shade, shade, shade, light**1.15 * 255]).astype("u1")
    Image.fromarray(pic, "RGBA").save(f"{sys.argv[2]}/{name}.png")
