# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
"""The brush: shapes become pixel art. Every part gets its own shading from one light and a dark line around it."""
import math

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

INK = (20, 12, 30)
S = 8  # shapes are drawn this much bigger, then every pixel takes what covers most of it


def rgb(h):
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def ramp(base, light=None, dark=None):
    """Four tones: light, base, shade, deep. Shades lean to purple, lights to yellow, like hand made pixel art."""
    b = rgb(base)
    hi = rgb(light) if light else mix(b, (255, 246, 214), 0.5)
    lo = rgb(dark) if dark else mix(b, (52, 18, 84), 0.36)
    return [hi, b, lo, mix(lo, (24, 8, 48), 0.42)]


def curve(pts, closed=True, n=8):
    """A soft line through the points"""
    out, k = [], len(pts)
    for i in range(k if closed else k - 1):
        g = lambda j: pts[j % k] if closed else pts[max(0, min(k - 1, j))]
        a, b, c, d = g(i - 1), g(i), g(i + 1), g(i + 2)
        for s in range(n):
            t = s / n
            out.append(tuple(0.5 * (2 * b[q] + (c[q] - a[q]) * t + (2 * a[q] - 5 * b[q] + 4 * c[q] - d[q]) * t * t + (3 * b[q] - a[q] - 3 * c[q] + d[q]) * t**3) for q in (0, 1)))
    if not closed:
        out.append(pts[-1])
    return out


def ring(x, y, rx, ry=None, turn=0, n=48, a0=0, a1=360):
    ry = ry or rx
    t = math.radians(turn)
    o = []
    for i in range(n + (a1 - a0 < 360)):
        a = math.radians(a0 + (a1 - a0) * i / n)
        u, v = math.cos(a) * rx, math.sin(a) * ry
        o.append((x + u * math.cos(t) - v * math.sin(t), y + u * math.sin(t) + v * math.cos(t)))
    return o


def limb(pts, widths):
    """A tube along the points"""
    c = curve(pts, False, 6)
    n = len(c)
    w = [np.interp(i / (n - 1), np.linspace(0, 1, len(widths)), widths) / 2 for i in range(n)]
    l, r = [], []
    for i, (x, y) in enumerate(c):
        a, b = c[max(0, i - 1)], c[min(n - 1, i + 1)]
        dx, dy = b[0] - a[0], b[1] - a[1]
        d = math.hypot(dx, dy) or 1
        l.append((x - dy / d * w[i], y + dx / d * w[i]))
        r.append((x + dy / d * w[i], y - dx / d * w[i]))
    return l + r[::-1]


class Pix:
    def __init__(self, w, h=None, ox=0, oy=0):
        """ox, oy: where 0, 0 of the drawing lies, so that nothing is cut off at the edge"""
        self.w, self.h, self.ox, self.oy = w, h or w, ox, oy
        self.a = np.zeros((self.h, self.w, 4), np.uint8)

    def mask(self, shapes):
        """shapes: one list of points or several"""
        if shapes and isinstance(shapes[0][0], (int, float)):
            shapes = [shapes]
        im = Image.new("L", (self.w * S, self.h * S))
        d = ImageDraw.Draw(im)
        for p in shapes:
            d.polygon([((x + self.ox) * S, (y + self.oy) * S) for x, y in p], fill=255)
        return np.asarray(im, np.float32).reshape(self.h, S, self.w, S).mean((1, 3)) > 127

    def put(self, m, c, alpha=255):
        self.a[m] = (*c, alpha)

    def part(self, shapes, tones, round_=5, line=True, light=(-0.55, -0.75), flat=False, clip=None, ink=INK, cut=(0.42, -0.3, -0.72)):
        m = shapes if isinstance(shapes, np.ndarray) else self.mask(shapes)
        if clip is not None:
            m = m & clip
        if isinstance(tones, str):
            tones = ramp(tones)
        if line:
            big = np.pad(m, 1)
            self.put(nd.binary_dilation(big)[1:-1, 1:-1] & ~m & (clip if clip is not None and line == "in" else True), ink)
        if flat:
            self.put(m, tones if isinstance(tones, tuple) else tones[1])
            return m
        d = nd.distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1]
        t = np.clip(d / round_, 0, 1)
        z = nd.gaussian_filter(np.sqrt(1 - (1 - t) ** 2) * round_, 0.8)
        gy, gx = np.gradient(z)
        v = -(gx * light[0] + gy * light[1])  # a slope that looks to the light is bright
        k = np.where(v > cut[0], 0, np.where(v > cut[1], 1, np.where(v > cut[2], 2, 3)))
        for i in range(4):
            self.put(m & (k == i), tones[i])
        return m

    def px(self, x, y, c, w=1, h=1):
        x, y = x + self.ox, y + self.oy
        self.a[y : y + h, x : x + w] = (*(rgb(c) if isinstance(c, str) else c), 255)

    def line(self, pts, c, w=1.0):
        m = self.mask(limb(pts, [w, w]))
        self.put(m, rgb(c) if isinstance(c, str) else c)
        return m

    def image(self):
        return Image.fromarray(self.a, "RGBA")
