# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
"""Emblems for guilds in plain white, the color comes from Roblox. And light and fire for the fight."""
import random
from heroes import *
E = {}
def emblem(name, plus, minus=()): E[name] = (plus, minus)
R = lambda *a, **k: ring(*a, **k)
both = lambda l: [l, [(32 - x, y) for x, y in l]]
def multi(*parts):
    o = []
    for q in parts: o += both(q) if isinstance(q[0], tuple) else q
    return o
legs = [limb([(14, 15 + i * 2), (6 - i % 2, 9 + i * 4), (3 + i, 2 + i * 8)], [2, 2, 1.2]) for i in range(4)]
emblem('Spider', multi(*legs) + [R(16, 20, 6, 7), R(16, 10, 4, 4)], [star(16, 20, 4, 1.4, 4)])
emblem('Storm', [R(10, 11, 7), R(18, 9, 8), R(24, 13, 6), rect(8, 11, 18, 7), [(17, 19), (22, 19), (18, 24), (22, 24), (12, 32), (14, 25), (11, 25)]])
emblem('Wings', multi([(14, 10), (2, 2), (1, 12), (5, 11), (3, 18), (8, 16), (7, 22), (14, 18)]) + [[(14.4, 4), (16, 0), (17.6, 4), (17.6, 25), (14.4, 25)], rect(11, 23, 10, 2.4), rect(15, 25, 2, 6)])
emblem('Skull', [R(16, 13, 12, 11), rect(10, 20, 12, 9)], [R(11.5, 14, 3, 3.4), R(20.5, 14, 3, 3.4), [(16, 17), (18, 21), (14, 21)], rect(12.4, 25, 1.3, 5), rect(15.4, 25, 1.3, 5), rect(18.4, 25, 1.3, 5)])
emblem('Wheel', [R(16, 16, 14.5)] , [R(16, 16, 10.5)])
emblem('Moon', [R(14, 16, 13.5), star(26, 9, 5, 1.6, 4), star(28, 21, 3.4, 1, 4)], [R(20, 13, 10.5)])
emblem('Sun', [star(16, 16, 15.5, 8.5, 12)], [ring(16, 16, 6.2)])
emblem('Glass', [rect(7, 2, 18, 3.4), rect(7, 26.6, 18, 3.4), [(9, 5), (23, 5), (17.4, 16), (23, 27), (9, 27), (14.6, 16)]], [[(12, 7), (20, 7), (16.6, 13), (15.4, 13)], [(16, 19), (18, 22), (14, 22)]])
emblem('Crown', [[(4, 24), (1, 8), (9, 15), (16, 3), (23, 15), (31, 8), (28, 24)], rect(4, 26, 24, 4)], [star(16, 18, 4, 1.4, 4)])
emblem('Wolf', multi([(16, 31), (9, 25), (2, 15), (4, 1), (12, 8), (16, 8)]), both([(7, 15), (13, 18), (9, 19)]) + [[(14, 25), (18, 25), (16, 28)]])
emblem('Demon', multi([(16, 31), (8, 27), (5, 16), (1, 1), (9, 9), (16, 11)]), both([(8, 16), (14, 19), (10, 21)]) + [[(10, 25), (13, 27), (16, 25), (19, 27), (22, 25), (20, 28), (12, 28)]])
emblem('Bull', multi([(16, 30), (11, 28), (9, 16), (2, 13), (0, 3), (5, 8), (11, 9), (16, 8)]), both(R(12.6, 17, 1.8)) + both(R(14, 26, 1.2)))
emblem('Phoenix', multi([(16, 24), (9, 22), (1, 12), (1, 2), (6, 9), (8, 5), (12, 13), (16, 14)]) + [[(16, 6), (19, 9), (18, 22), (22, 31), (16, 27), (10, 31), (14, 22), (13, 9)]])
emblem('Prism', [[(16, 0), (25, 16), (16, 32), (7, 16)], rect(0, 14.8, 5, 2.4), rect(27, 14.8, 5, 2.4)], [[(15, 6), (15, 26), (10, 16)]])
emblem('Blades', [rot(q, 16, 16, a) for a in (45, -45) for q in ([(14, 24), (14, 2), (16, -2), (18, 2), (18, 24)], rect(10, 23, 12, 2.6), rect(15, 25, 2, 7))])
emblem('Paw', [curve([(16, 15), (25, 22), (23, 29), (16, 27), (9, 29), (7, 22)]), R(5, 14, 3.4, 4.4), R(12, 7, 3.6, 5), R(20, 7, 3.6, 5), R(27, 14, 3.4, 4.4)])
emblem('Tree', [R(16, 9, 9), R(8, 14, 7), R(24, 14, 7), rect(14, 16, 4, 14), rect(9, 28, 14, 2.6)], [limb([(16, 24), (11, 15)], [1.4, 1]), limb([(16, 22), (21, 13)], [1.4, 1])])
emblem('Anchor', [R(16, 5, 4.6), rect(14.4, 8, 3.2, 21), rect(9, 11, 14, 3), curve([(1, 18), (8, 20), (7, 25), (16, 28), (25, 25), (24, 20), (31, 18), (28, 28), (16, 33), (4, 28)])], [R(16, 5, 2)])
emblem('Eye', [curve([(0, 16), (8, 7), (16, 4), (24, 7), (32, 16), (24, 25), (16, 28), (8, 25)])], [curve([(4, 16), (10, 10), (16, 8), (22, 10), (28, 16), (22, 22), (16, 24), (10, 22)])])
emblem('Cat', multi([(16, 30), (8, 28), (3, 19), (4, 2), (12, 9), (16, 9)]), both(R(10.5, 18, 2, 3)) + [[(14, 23), (18, 23), (16, 25.6)]])
emblem('Dragon', [curve([(4, 30), (2, 18), (9, 9), (19, 7), (30, 13), (29, 18), (20, 17), (15, 20), (17, 26), (24, 25), (18, 32)]), [(10, 10), (6, 0), (15, 7)], [(16, 8), (17, 0), (22, 8)], [(20, 18), (28, 19), (21, 23)]], [R(20, 12, 1.7)])
emblem('Bolt2', [[(20, 0), (5, 18), (14, 18), (10, 32), (27, 12), (18, 12)]])
emblem('Shell', [curve([(16, 2), (28, 9), (30, 20), (20, 29), (12, 29), (2, 20), (4, 9)])], [limb([(16, 27), (8, 8)], [1.3, 1.3]), limb([(16, 27), (24, 8)], [1.3, 1.3]), limb([(16, 27), (16, 5)], [1.3, 1.3])])
def draw(p, name):
    plus, minus = E[name]
    m = p.mask(plus)
    if minus: m &= ~p.mask(minus)
    if name == 'Wheel':
        for i in range(8): m |= p.mask(rot(rect(15, 0, 2, 32), 16, 16, i * 22.5) if i % 2 == 0 else [(0, 0), (0, 0), (0, 0)])
        m |= p.mask(R(16, 16, 4)); m &= ~p.mask(R(16, 16, 1.8))
    if name == 'Eye': m |= p.mask(R(16, 16, 5)) & ~p.mask(rect(15.2, 12, 1.6, 8))
    p.put(m, (255, 255, 255))
def boom(p, n):
    """A blast that eats itself up: fire first, smoke last"""
    r = random.Random(4)
    for y in range(72):
        for x in range(72):
            X, Y = x // 2 * 2, y // 2 * 2
            d = math.hypot(X - 35, Y - 35) + r.uniform(-5, 5) if (x % 2 == 0 and y % 2 == 0) else None
            if d is None: continue
            k = (22, 30, 34)[n]; hole = (0, 8, 22)[n]
            if d > k or d < hole and r.random() < .85: continue
            q = d / k
            c = [('FFF8C0', .3), ('FFD23C', .48), ('FF8A1E', .64), ('E02818', .8), ('5A1424', .92), ('2A1430', 2)] if n == 0 else [('FF8A1E', .42), ('E02818', .62), ('5A1424', .78), ('241430', .9), ('5C5470', 2)] if n == 1 else [('5A1424', .5), ('241430', .78), ('6A6280', 2)]
            col = next(a for a, b in c if q <= b)
            p.a[y : y + 2, x : x + 2] = (*rgb(col), 255)
def slash(p):
    a = p.mask(R(24, 34, 33, 31)) & ~p.mask(R(12, 28, 34, 33)); p.part(a, ramp('8AECFF', 'FFFFFF', '4A8AF0'), 5, ink=(40, 60, 160))
def wall(w=512, h=288):
    """The village on the mountain at night, our stage for the fight"""
    r = random.Random(7); im = Image.new('RGB', (w, h)); d = ImageDraw.Draw(im)
    sky = ['1A0C28', '220E30', '2C1238', '3A163E', '4C1C44']
    for y in range(h): d.line([(0, y), (w, y)], fill=rgb(sky[min(4, (y + (y % 4 // 2) * 6) // 40)]))
    for _ in range(90): x, y = r.randrange(w), r.randrange(120); d.point((x, y), fill=rgb(r.choice(['8A5A8A', 'FFD8A0', '5A3A6A'])))
    d.ellipse((330, 14, 378, 62), fill=rgb('FFB86A')); d.ellipse((334, 18, 374, 58), fill=rgb('FFD890')); d.ellipse((342, 26, 352, 34), fill=rgb('FFC478')); d.ellipse((358, 38, 366, 44), fill=rgb('FFC478'))
    for base, amp, c, s in ((130, 46, '3A1444', 3), (160, 34, '30103A', 9)): # mountains
        y = base; pts = [(0, h)]
        for x in range(0, w + 16, 16): pts.append((x, base - abs(math.sin(x * .013 + s)) * amp - r.randrange(10)))
        d.polygon(pts + [(w, h)], fill=rgb(c))
    def roof(x, y, w_, hh, c):
        for i in range(hh):
            k = (i / hh) ** 1.7 * 11
            d.line([(x - 4 - k, y + i), (x + w_ + 4 + k, y + i)], fill=rgb(c[0] if i < 2 else c[2] if i % 4 == 3 else c[1]))
        d.rectangle((x - 16, y + hh, x + w_ + 16, y + hh + 2), fill=rgb(c[3]))
        for q in (x - 18, x + w_ + 14): d.rectangle((q, y + hh - 4, q + 4, y + hh + 1), fill=rgb(c[0]))
    def window(x, y, a, b, warm):
        c = ('FFE08A', 'FFB84A', 'D8702A') if warm else ('FF5A48', 'D82838', '8A1430')
        d.rectangle((x - 2, y - 2, x + a + 1, y + b + 1), fill=rgb('3A0C1C'))
        for j in range(b): d.line([(x, y + j), (x + a - 1, y + j)], fill=rgb(c[0] if j < b * .4 else c[1] if j < b * .8 else c[2]))
        for i in range(5, a, 7): d.line([(x + i, y), (x + i, y + b - 1)], fill=rgb('6A1C20'))
        for j in range(6, b, 8): d.line([(x, y + j), (x + a - 1, y + j)], fill=rgb('6A1C20'))
    def lamp(x, y, c='E8283C'):
        d.line([(x + 3, y - 6), (x + 3, y)], fill=rgb('1A0C28')); d.rectangle((x, y, x + 6, y + 8), fill=rgb(c)); d.rectangle((x + 1, y + 2, x + 3, y + 5), fill=rgb('FFD890')); d.line([(x + 1, y - 1), (x + 5, y - 1)], fill=rgb('2A0C18')); d.line([(x + 1, y + 9), (x + 5, y + 9)], fill=rgb('2A0C18'))
    def house(x, y, w_, floors, near):
        c = [('B84A3A', '7A2430', '5A1828', '34101E'), ('8A2C38', '581A2C', '421226', '260A1A')][0 if near else 1]
        post = rgb('6A1A28' if near else '4A1226'); hh = 34 if near else 26
        for f in range(floors):
            g = f * 9; X, W, Y = x - g, w_ + 2 * g, y + f * (hh + 14)
            d.rectangle((X, Y + 12, X + W, Y + 14 + hh), fill=rgb('2A0C20'))
            n = max(1, W // 34)
            for i in range(n): window(X + 6 + i * (W - 6) // n, Y + 18, (W - 6) // n - 8, hh - 8, (i + f + x) % 3 != 0)
            for i in range(n + 1): d.rectangle((X + i * (W - 4) // n, Y + 12, X + i * (W - 4) // n + 3, Y + 14 + hh), fill=post)
            roof(X, Y, W, 12, c); d.rectangle((X - 10, Y + hh + 12, X + W + 10, Y + hh + 13), fill=rgb('8A2C2A' if near else '5A1828'))
            lamp(X - 9, Y + 20); lamp(X + W + 4, Y + 20)
    for x, y, a, f in ((92, 96, 50, 3), (190, 70, 62, 4), (300, 112, 46, 2), (392, 88, 58, 3)): house(x, y, a, f, False)
    for i in range(16): d.rectangle((236 + i * 4, 196 - i * 6, 268 + i * 4, 198 - i * 6), fill=rgb('A8482A')); d.rectangle((236 + i * 4, 199 - i * 6, 268 + i * 4, 201 - i * 6), fill=rgb('5A1C20'))
    for s in (0, 31): d.line([(236 + s, 184), (300 + s, 90)], fill=rgb('8A2C2A'), width=2)
    house(-22, 58, 74, 3, True); house(456, 46, 80, 3, True)
    for x in range(0, w, 1): # rope with lights
        y = 60 + ((x % 128) - 64) ** 2 / -170 + 24
        if x % 2: d.point((x, y), fill=rgb('1A0C28'))
        if x % 21 == 10: d.rectangle((x - 1, y + 1, x + 1, y + 4), fill=rgb(['FFD23C', 'FF6A4A', '6AE0F0'][x // 21 % 3]))
    d.rectangle((0, 174, w, 190), fill=rgb('2A0A1A'))
    for x in range(-6, w, 34): d.rectangle((x, 160, x + 7, 192), fill=rgb('8A2030')); d.rectangle((x, 160, x + 1, 192), fill=rgb('B8383A')); d.rectangle((x - 1, 157, x + 8, 160), fill=rgb('4A1022'))
    for y, c in ((165, 'A82C34'), (167, '6A1828'), (178, '8A2030'), (180, '4A1022')): d.rectangle((0, y, w, y + 1), fill=rgb(c))
    for x in (130, 330): d.rectangle((x, 132, x + 26, 158), fill=rgb('3A0C1C')); window(x + 3, 136, 20, 19, True); roof(x + 4, 126, 18, 7, ('B84A3A', '7A2430', '5A1828', '34101E')); d.rectangle((x + 9, 158, x + 17, 190), fill=rgb('4A1022'))
    y, k = 190, 0
    while y < h: # floor of planks, wider to the front
        t = 4 + k * 1.5; base = ('9A4424', 'A84C28', 'B0522A')[k % 3]
        d.rectangle((0, y, w, y + t), fill=rgb(base)); d.rectangle((0, y, w, y), fill=rgb('C8683A')); d.rectangle((0, y + t - 1, w, y + t), fill=rgb('6A2820'))
        for _ in range(26): x = r.randrange(w); l = r.randrange(8, 44); q = y + 2 + r.randrange(max(1, int(t) - 3)); d.line([(x, q), (x + l, q)], fill=rgb(r.choice(['8A3A22', 'BC6034', '94402A'])))
        for _ in range(4): x = r.randrange(w); d.line([(x, y), (x, y + t)], fill=rgb('6A2820'))
        y += t; k += 1
    for y in range(190, 198): d.line([(0, y), (w, y)], fill=rgb(('5A2020', '6A2620', '7A2E22')[min(2, (y - 190) // 3)]))
    return im
if __name__ == '__main__':
    W = Image.new('RGB', (12 * 38 * 4, 2 * 38 * 4 + 300), (40, 10, 30))
    for n, k in enumerate(E): p = Pix(36, None, 2, 2); draw(p, k); i = p.image().resize((144, 144), 0); W.paste(i, (n % 12 * 152, n // 12 * 152), i)
    for n in range(4):
        p = Pix(72); boom(p, n) if n < 3 else slash(p); i = p.image().resize((288, 288), 0); W.paste(i, (n * 296, 310), i)
    W.save('../z/e.png'); wall().resize((1536, 864), 0).save('../z/w.png')
