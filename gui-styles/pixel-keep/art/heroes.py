# ~ nekokit ~
#    /\_/\
#   ( o.o )    @Zielonyziomek
#    > ^ <     NekoKit
#   /|   |\    github.com/zielonyxiom/NekoKit
#  (_|   |_)
# ~ ~ ~
"""Our own heroes, enemies, pets and the boss. All look to the right. 64 pixels, the boss 160 x 132."""
from icons import *

def leg(p, hip, knee, foot, cloth, shoe, w=(9, 8, 7), pants=None):
    p.part(limb([hip, knee, foot], w), cloth, 4)
    x, y = foot
    p.part(curve([(x - 4, y - 3), (x + 3, y - 3), (x + 8, y + 1), (x + 8, y + 4), (x - 4, y + 4)]), shoe, 3)

def arm(p, a, b, c, cloth, skin, w=(8, 7, 6), hand=3.6):
    p.part(limb([a, b, c], w), cloth, 4)
    p.part(ring(c[0], c[1], hand), skin, 3)

def face(p, skin, iris, brow, x=0, y=0, smile=False, girl=False):
    p.part(curve([(27 + x, 18 + y), (36 + x, 12 + y), (47 + x, 17 + y), (48 + x, 26 + y), (44 + x, 33 + y), (36 + x, 34 + y), (28 + x, 29 + y)]), skin, 9, cut=(0.5, -0.45, -0.85))
    for ex, w in ((37, 3), (44, 2)):
        X, Y = ex + x, 22 + y
        p.px(X, Y, INK, w, 6)
        p.px(X, Y + 3, iris, w, 2)
        p.px(X, Y + 1, 'FFFFFF', w - 1, 2)
        if girl: p.px(X - 1, Y, INK, 1, 2)
        p.px(X - 1, Y - 3, brow, w + 1, 1); p.px(X + (0 if w == 3 else -1), Y - 2, brow, w - 1, 1)
    p.px(41 + x, 31 + y, 'A03C48', 3, 1)
    if smile: p.px(41 + x, 32 + y, 'FFFFFF', 2, 1)
    p.px(35 + x, 28 + y, mix(skin[1], (255, 80, 100), .4), 2, 1)

SKB = ramp('C07A50', 'E8A878', '8A4640'); SK2 = ramp('FFD3B0', 'FFECD8', 'E89A80')
H = {}
def hero(f): H[f.__name__] = f; return f

@hero
def CoralBoxer(p):
    hair = ramp('FF6A7A', 'FFB8A8', 'D0305C'); teal = ramp('1EB8B0', '8AF4DC', '107088'); wh = WH; glove = ramp('F02838', 'FF8A78', 'A80C40')
    leg(p, (28, 46), (19, 50), (15, 58), SKB, wh); arm(p, (27, 38), (18, 40), (17, 34), teal, glove, hand=5.5)
    leg(p, (34, 46), (42, 49), (43, 58), SKB, wh)
    p.part([(24, 44), (39, 44), (43, 52), (34, 51), (31, 48), (27, 52), (20, 51)], ramp('F4F0FF'), 4)
    p.part(curve([(25, 35), (38, 35), (40, 46), (24, 46)]), teal, 5); p.part([(31, 35), (36, 35), (34, 46), (31, 46)], ramp('FFD23C'), 2, line=False)
    p.part(ring(17, 14, 8.5), hair, 7); p.part(ring(33, 6, 6.5), hair, 6)
    face(p, SKB, '1EB8B0', 'B02850', girl=True)
    p.part(curve([(24, 27), (22, 14), (30, 7), (42, 8), (50, 16), (47, 20), (42, 15), (36, 19), (31, 18), (30, 28)]), hair, 6)
    p.part(limb([(21, 17), (24, 20)], [4, 4]), G, 2)
    arm(p, (36, 39), (45, 42), (53, 36), teal, glove, hand=6.8); p.px(50, 32, 'FFFFFF', 2, 2)
@hero
def MossKnight(p):
    arm_ = ramp('8FA8A0', 'E4F4E4', '50687C'); moss = ramp('4CAE4A', 'B4EC7A', '1E6E58'); cape = ramp('2E7A4E', '58B868', '164A48')
    p.part([(24, 34), (32, 36), (26, 58), (17, 55), (12, 59), (8, 53), (16, 44)], cape, 5)
    leg(p, (28, 46), (21, 51), (17, 58), arm_, DK); leg(p, (36, 46), (42, 50), (43, 58), arm_, DK)
    p.part(curve([(23, 35), (40, 35), (42, 47), (24, 48)]), arm_, 6); p.part([(28, 44), (39, 44), (38, 54), (33, 50), (28, 54)], moss, 3)
    p.part(curve([(33, 8), (24, 1), (12, 3), (6, 12), (9, 22), (15, 14), (24, 13)]), moss, 6)
    p.part(curve([(23, 31), (22, 16), (29, 8), (41, 8), (49, 16), (49, 30), (40, 35), (30, 35)]), arm_, 9)
    p.part([(34, 19), (50, 18), (50, 25), (45, 25), (45, 33), (42, 33), (42, 25), (34, 25)], rgb('181026'), flat=True)
    p.px(37, 21, '8CFF9A', 3, 3); p.px(45, 21, '8CFF9A', 3, 3); p.px(38, 21, 'FFFFFF', 1, 1); p.px(46, 21, 'FFFFFF')
    p.part([(28, 10), (32, 9), (34, 18), (30, 19)], G, 2)
    q = lambda l: rot(l, 53, 44, 32)
    p.part(q([(51, 42), (51, 12), (54, 7), (57, 12), (57, 42)]), ramp('BCE8D0', 'FFFFFF', '5CA8A0'), 3); p.part(q(rect(48, 41, 12, 4)), G, 2); p.part(q(rect(52, 45, 4, 7)), WD, 2)
    arm(p, (38, 39), (45, 45), (52, 46), arm_, DK, hand=4)
    p.part(curve([(13, 36), (23, 33), (32, 37), (30, 49), (22, 56), (14, 49)]), WD, 6); p.part(curve([(17, 39), (23, 37), (28, 40), (27, 47), (22, 51), (17, 47)]), moss, 4); p.part(ring(22, 43, 2.6), G, 2)
@hero
def StarWitch(p):
    hair = ramp('C8A8FF', 'F4E8FF', '8258D8'); robe = ramp('4A2AA0', '8A68E8', '2A1468')
    p.part(curve([(26, 18), (17, 26), (13, 40), (8, 50), (17, 48), (22, 53), (31, 44), (34, 26)]), hair, 6)
    leg(p, (31, 50), (28, 55), (26, 58), DK, ramp('8A3CF0')); leg(p, (36, 50), (39, 55), (40, 58), DK, ramp('8A3CF0'))
    p.part([(27, 35), (39, 35), (47, 54), (40, 52), (36, 56), (30, 52), (22, 55)], robe, 6); p.part([(26, 45), (42, 45), (43, 48), (25, 48)], G, 2, line=False)
    face(p, SK2, '8A3CF0', '6A48B8', girl=True, smile=True)
    p.part(curve([(25, 32), (24, 18), (34, 13), (46, 16), (49, 24), (45, 21), (40, 17), (36, 22), (31, 20), (30, 34)]), hair, 5)
    p.part(curve([(13, 18), (24, 12), (45, 10), (57, 15), (55, 19), (38, 16), (22, 20)]), robe, 4)
    p.part(curve([(23, 14), (24, 6), (15, 3), (7, 9), (12, -1), (27, -2), (39, 4), (47, 12), (36, 13)]), robe, 6)
    p.part([(24, 11), (45, 9), (47, 12.5), (24, 15)], G, 2, line=False); p.part(star(35, 11, 4.6, 2), WH, 2)
    p.part(limb([(55, 60), (55, 24)], [3, 3]), WD, 2); p.part(ring(55, 20, 6.5, a0=100, a1=440), G, 3); p.part(star(55, 20, 5.6, 1.9, 4), ramp('8AF4FF', 'FFFFFF', '28A8F0'), 2)
    arm(p, (37, 38), (45, 43), (54, 40), robe, SK2, (8, 9, 9), 3.4)
@hero
def RivetGunner(p):
    hair = ramp('FF9A2A', 'FFE08A', 'D8501C'); coat = ramp('8A5434', 'D09A62', '542A34'); pan = ramp('3E5878', '7A9CC0', '223050')
    p.part(curve([(26, 16), (15, 10), (5, 16), (2, 30), (8, 26), (9, 36), (15, 28), (25, 25)]), hair, 6)
    leg(p, (28, 46), (20, 50), (16, 58), pan, WD); leg(p, (35, 46), (42, 50), (43, 58), pan, WD)
    p.part([(23, 35), (39, 35), (41, 46), (40, 53), (33, 48), (25, 54), (19, 50)], coat, 5); p.part(rect(23, 44, 18, 3.4), G, 2)
    face(p, SK, '2A8A6A', 'A84418', smile=True)
    p.part(curve([(24, 28), (22, 15), (30, 7), (43, 8), (50, 16), (48, 21), (43, 16), (39, 21), (34, 17), (31, 22), (30, 30)]), hair, 6)
    p.part(limb([(23, 15), (37, 10), (50, 14)], [3, 3, 3]), DK, 2)
    for x, y in ((35, 11), (45, 12)): p.part(ring(x, y, 5), G, 3); p.part(ring(x, y, 3), ramp('5AE0F0', 'FFFFFF', '1A8AC0'), 3, line=False)
    p.part(rect(36, 38, 20, 8), ramp('B87A3A', 'FFD88A', '7A3C2C'), 4); p.part(rect(54, 36, 6, 12), G, 3); p.part(rect(41, 34, 8, 5), ramp('5AE0F0'), 2); p.part([(40, 45), (45, 45), (43, 53), (38, 53)], WD, 2)
    arm(p, (30, 39), (33, 47), (41, 48), coat, SK, hand=3.6)
@hero
def SnowArcher(p):
    fur = WH; coat = ramp('5AA0D8', 'B8E4FF', '2C5CA0')
    leg(p, (28, 46), (20, 50), (16, 58), DK, fur); leg(p, (35, 46), (41, 50), (43, 58), DK, fur)
    p.part([(24, 35), (39, 35), (43, 50), (36, 48), (31, 53), (20, 50)], coat, 6); p.part(curve([(20, 48), (32, 50), (44, 48), (43, 53), (31, 56), (19, 53)]), fur, 3)
    p.part(curve([(22, 32), (18, 18), (26, 6), (40, 4), (52, 14), (52, 28), (44, 36), (30, 37)]), fur, 6)
    p.part([(22, 9), (22, -1), (31, 5)], fur, 3); p.part([(38, 4), (46, -1), (47, 9)], fur, 3)
    face(p, SK2, '2A7CF0', '5A7AA8', girl=True); p.part([(33, 12), (48, 14), (49, 20), (45, 18), (42, 21), (38, 17), (34, 21), (30, 20)], ramp('A8D8F4'), 3)
    p.part(limb([(50, 17), (60, 29), (61, 40), (56, 52), (49, 61)], [2, 3.4, 4, 3.4, 2]), ramp('6AD0F0', 'FFFFFF', '2C78C8'), 2); p.line([(50, 17), (38, 40), (49, 61)], 'E8F4FF', .9)
    p.part(rect(37, 39, 23, 2), WD, 1); p.part([(59, 36), (66, 40), (59, 44)], ramp('8AF4FF'), 2)
    arm(p, (30, 39), (28, 46), (38, 42), coat, fur); arm(p, (36, 38), (46, 41), (58, 41), coat, fur, (7, 6, 5), 3)
@hero
def InkNinja(p):
    suit = ramp('3C3C58', '7474A0', '20183A'); red = ramp('E8283C', 'FF8A6A', '98103C')
    p.part(curve([(27, 34), (16, 32), (6, 25), (1, 29), (7, 33), (3, 38), (15, 39), (27, 39)]), red, 4)
    leg(p, (28, 45), (17, 48), (10, 57), suit, DK); arm(p, (27, 38), (18, 43), (14, 40), suit, SK); leg(p, (35, 45), (45, 48), (47, 58), suit, DK)
    p.part(curve([(24, 34), (39, 34), (39, 47), (25, 47)]), suit, 5); p.part(rect(24, 43, 16, 3.5), red, 2)
    face(p, SK, 'E8283C', '20183A')
    m = p.part([(24, 28), (49, 27), (47, 34), (40, 38), (28, 37)], suit, 6)
    p.part(curve([(23, 32), (20, 17), (28, 6), (42, 6), (51, 15), (50, 20), (30, 20), (30, 32)]), suit, 8)
    p.part([(23, 14), (50, 12), (50.5, 17), (23, 19)], red, 2); p.part(rect(37, 11.5, 9, 6), ST, 2); p.part(limb([(24, 16), (14, 13), (7, 17)], [4, 5, 3]), red, 3)
    p.part(curve([(27, 36), (37, 38), (46, 34), (45, 40), (34, 43), (25, 41)]), red, 4)
    arm(p, (36, 39), (45, 43), (52, 38), suit, SK)
    p.part([(53, 37), (57, 27), (64, 22), (61, 31), (56, 39)], ST, 3)
@hero
def BonePirate(p):
    coat = ramp('A82848', 'F0707A', '5C1444'); bone = ramp('F4ECD8', 'FFFFFF', 'B8A48C'); navy = ramp('2C3468', '5C70B8', '181A40')
    leg(p, (28, 46), (21, 51), (17, 58), navy, WD); leg(p, (35, 46), (41, 50), (43, 58), navy, WD)
    p.part([(23, 35), (40, 35), (42, 48), (45, 56), (36, 50), (28, 50), (18, 57), (19, 46)], coat, 6); p.part([(31, 35), (38, 35), (37, 47), (31, 47)], bone, 3, line=False); p.part(rect(24, 44, 17, 3.6), G, 2)
    p.part(curve([(25, 28), (25, 17), (33, 11), (45, 13), (50, 21), (48, 28), (45, 30), (44, 35), (34, 35), (33, 31)]), bone, 8)
    p.part(ring(38, 23, 3.4, 4), INK, flat=True, line=False); p.part(ring(46.4, 23, 2.4, 3.8), INK, flat=True, line=False); p.px(38, 22, 'FFB83C', 2, 3); p.px(46, 22, 'FFB83C', 1, 3); p.px(43, 27, INK, 1, 2)
    for x in (37, 40, 43): p.px(x, 31, INK, 1, 4)
    p.part(curve([(14, 13), (24, 16), (36, 12), (55, 14), (59, 8), (48, 7), (42, -1), (28, -1), (23, 7), (12, 5)]), navy, 6); p.line([(14, 12), (25, 15), (36, 11), (54, 13)], 'FFC21A', 1.8); p.part(ring(38, 5, 3.4), bone, 2); p.px(37, 5, INK); p.px(39, 5, INK)
    p.part(curve([(23, 6), (12, 2), (4, 7), (9, 9), (5, 14), (16, 11)]), ramp('28C8C0'), 4)
    p.part(curve([(51, 41), (59, 34), (62, 22), (60, 12), (55, 22), (53, 32), (47, 38)]), ST, 4)
    p.part(ring(50, 42, 5.4), G, 3); arm(p, (37, 39), (43, 44), (50, 43), coat, bone, hand=3.2)
@hero
def TanukiChef(p):
    fur = ramp('A87850', 'E0B888', '6A4038'); cr = ramp('F4DCB8', 'FFFFFF', 'C89A78'); mk = ramp('4A3040'); ap = ramp('F4F0FF', 'FFFFFF', 'B0A8D8')
    p.part(curve([(25, 44), (12, 38), (3, 45), (4, 56), (13, 60), (25, 53)]), fur, 7); p.part(curve([(10, 39), (3, 45), (5, 56), (10, 58), (8, 49)]), mk, 4, line=False)
    leg(p, (28, 48), (25, 53), (23, 58), fur, mk); leg(p, (37, 48), (41, 53), (42, 58), fur, mk)
    p.part(curve([(22, 36), (41, 36), (44, 49), (33, 55), (21, 50)]), fur, 7); p.part(curve([(29, 37), (42, 37), (43, 49), (35, 53), (29, 49)]), ap, 5); p.part(ring(36, 45, 3), OR, 2, line=False)
    p.part([(20, 16), (17, 5), (28, 9)], fur, 4); p.part([(42, 9), (50, 4), (51, 16)], fur, 4)
    p.part(curve([(20, 26), (22, 12), (35, 7), (49, 12), (53, 24), (48, 34), (34, 37), (23, 34)]), fur, 9)
    p.part([curve([(31, 21), (39, 18), (42, 25), (36, 30), (29, 28)]), curve([(45, 18), (52, 21), (52, 28), (46, 26)])], mk, 4, line=False)
    p.part(curve([(39, 27), (47, 25), (55, 28), (53, 34), (44, 36), (38, 33)]), cr, 5); p.part(ring(52, 27, 2.6, 2), INK, flat=True, line=False); p.px(45, 32, INK, 5, 1)
    p.px(36, 22, 'FFFFFF', 3, 4); p.px(38, 22, INK, 1, 3); p.px(47, 21, 'FFFFFF', 2, 4); p.px(48, 21, INK, 1, 3)
    p.part([ring(27, 4, 6), ring(36, 1, 7), ring(45, 4, 6), rect(27, 4, 18, 9)], ap, 5); p.part([(26, 9), (46, 9), (46, 13), (26, 13)], RD, 2)
    p.part(limb([(50, 42), (55, 34)], [3.4, 3]), WD, 2); p.part(ring(59, 24, 6.4, 8.4, 20), DK, 5); p.part(ring(59, 24, 4.2, 6, 20), ramp('6A5C80', '9A8CB8'), 4, line=False)
    arm(p, (38, 40), (45, 45), (51, 41), fur, mk, hand=3.8)
@hero
def BloomHealer(p):
    hair = ramp('FF8AC8', 'FFD8EC', 'D8489C'); dr = ramp('F8F4E8', 'FFFFFF', 'B8C8A8'); lf = GN
    p.part(curve([(27, 14), (15, 20), (11, 34), (14, 47), (20, 42), (24, 50), (32, 38)]), hair, 6)
    leg(p, (31, 50), (29, 55), (27, 58), SK2, lf); leg(p, (36, 50), (38, 55), (40, 58), SK2, lf)
    p.part([(27, 35), (39, 35), (46, 53), (39, 55), (35, 52), (30, 56), (22, 53)], dr, 6); p.part([(25, 44), (42, 43), (43, 47), (24, 48)], lf, 2)
    face(p, SK2, '3CC05A', 'B03C80', girl=True, smile=True)
    p.part(curve([(24, 32), (22, 16), (31, 7), (43, 8), (50, 17), (49, 25), (45, 18), (40, 16), (35, 21), (30, 22), (30, 33)]), hair, 6)
    for x, y, c in ((27, 9, WH), (35, 6, G), (43, 8, WH)):
        for i in range(5): p.part(ring(x + math.cos(i * 1.257) * 2.6, y + math.sin(i * 1.257) * 2.6, 1.9), c, 2)
        p.px(x, y, 'E8283C', 1, 1)
    p.part(limb([(53, 60), (54, 40), (52, 22)], [3, 3, 3]), WD, 2); p.part(curve([(52, 24), (43, 19), (44, 12), (52, 17)]), lf, 3); p.part(curve([(53, 23), (62, 17), (61, 9), (53, 15)]), lf, 3); p.part(ring(53, 16, 4.4), PK, 3); p.px(52, 14, 'FFFFFF', 2, 1)
    arm(p, (37, 38), (45, 42), (53, 38), dr, SK2, (8, 8, 7), 3.4)
# enemies
@hero
def Bandit(p):
    cl = ramp('5C5478', '9A90B8', '342A50'); hide = ramp('6AA84A', 'B8E07A', '2E6450')
    leg(p, (28, 46), (21, 51), (17, 58), cl, WD); leg(p, (36, 46), (42, 50), (43, 58), cl, WD)
    p.part(curve([(23, 35), (40, 35), (42, 48), (23, 49)]), WD, 6); p.part(rect(23, 43, 19, 3.6), G, 2)
    p.part([(26, 20), (9, 11), (15, 27), (27, 29)], hide, 5)
    p.part(curve([(23, 26), (24, 13), (36, 8), (48, 13), (52, 24), (46, 34), (32, 35)]), hide, 9)
    p.part(curve([(50, 22), (59, 26), (50, 28)]), hide, 3)
    p.part(curve([(21, 20), (24, 8), (38, 3), (50, 11), (49, 16), (36, 14), (28, 18), (26, 28)]), cl, 6)
    p.px(36, 20, 'FFE04A', 5, 4); p.px(39, 21, INK, 2, 3); p.px(45, 20, 'FFE04A', 3, 4); p.px(46, 21, INK, 2, 3); p.px(35, 18, INK, 6, 2); p.px(45, 18, INK, 5, 2)
    p.px(37, 29, INK, 10, 1); p.px(39, 30, 'FFFFFF', 2, 2); p.px(44, 30, 'FFFFFF', 2, 2)
    p.part(limb([(49, 45), (55, 32), (59, 20)], [4, 7, 10]), WD, 4)
    for x, y in ((53, 22), (63, 22), (57, 12), (52, 30)): p.part(ring(x, y, 1.6), ST, 1)
    arm(p, (37, 39), (44, 45), (50, 43), cl, hide, hand=4)
@hero
def Shroom(p):
    st = ramp('F4E0C8', 'FFFFFF', 'C09A98'); cap = ramp('B03CE0', 'F0A0FF', '6418A0')
    leg(p, (26, 50), (24, 54), (22, 58), st, WD); leg(p, (38, 50), (41, 54), (42, 58), st, WD)
    p.part(curve([(19, 30), (46, 30), (48, 48), (40, 56), (24, 56), (17, 47)]), st, 9)
    p.part(curve([(4, 30), (8, 14), (24, 3), (44, 4), (58, 16), (61, 30), (46, 36), (32, 33), (17, 36)]), cap, 12)
    for x, y, r in ((17, 20, 5), (34, 12, 6), (50, 22, 4.6), (31, 27, 3)): p.part(ring(x, y, r, r * .85), WH, 4, line=False)
    p.px(33, 39, INK, 4, 6); p.px(43, 39, INK, 3, 6); p.px(34, 40, 'FFFFFF', 2, 2); p.px(43, 40, 'FFFFFF', 1, 2); p.px(31, 36, INK, 6, 2); p.px(43, 36, INK, 5, 2); p.px(37, 49, INK, 7, 2); p.px(38, 51, 'FFFFFF', 2, 2)
@hero
def Wisp(p):
    p.part(curve([(32, 60), (15, 55), (8, 40), (15, 26), (14, 14), (24, 20), (30, 3), (39, 17), (48, 9), (49, 26), (57, 40), (49, 55)]), ramp('2A9CF0', '8AF0FF', '2A3CC8'), 9)
    p.part(curve([(33, 57), (20, 50), (19, 39), (28, 27), (37, 31), (46, 38), (46, 50)]), ramp('BCF8FF', 'FFFFFF', '5AC8F8'), 8, line=False)
    p.px(32, 38, INK, 4, 7); p.px(42, 38, INK, 3, 7); p.px(33, 39, 'FFFFFF', 2, 2); p.px(42, 39, 'FFFFFF', 1, 2); p.part(ring(39, 50, 4, 2.6), INK, flat=True, line=False); p.px(38, 51, 'FF5A7A', 3, 1)
# pets, 32 pixels
P = {}
def pet(f): P[f.__name__] = f; return f
def eyes(p, x, y, gap=6): p.px(x, y, INK, 3, 4); p.px(x, y, 'FFFFFF', 1, 2); p.px(x + gap, y, INK, 2, 4); p.px(x + gap, y, 'FFFFFF', 1, 2)
@pet
def Emberling(p):
    p.part(curve([(9, 24), (2, 20), (3, 11), (7, 16), (13, 19)]), ramp('FF6A1E', 'FFD23C', 'E02818'), 3)
    for x in (11, 20): p.part(rect(x, 24, 4, 6), OR, 2)
    p.part(curve([(8, 19), (22, 17), (25, 25), (10, 27)]), OR, 5); p.part([(12, 9), (11, 0), (18, 5)], OR, 3); p.part([(22, 5), (28, 0), (28, 9)], OR, 3)
    p.part(curve([(11, 13), (14, 5), (25, 5), (30, 13), (26, 20), (15, 20)]), OR, 6); p.part(curve([(18, 16), (26, 14), (30, 16), (26, 20), (19, 20)]), WH, 3, line=False); eyes(p, 19, 10); p.px(28, 15, INK, 2, 1)
@pet
def Pebble(p):
    g = ramp('9A94B8', 'DCD8F4', '5C5484')
    for x in (7, 19): p.part(rect(x, 23, 6, 7), g, 3)
    p.part([(4, 17), (8, 7), (17, 3), (27, 7), (30, 17), (26, 26), (8, 26)], g, 6); p.part(curve([(8, 8), (17, 1), (27, 7), (22, 10), (15, 8)]), GN, 3); p.part(limb([(16, 4), (18, -1)], [2, 2]), GN, 1); eyes(p, 17, 13, 7); p.px(20, 20, INK, 4, 1)
@pet
def Bubble(p):
    b = ramp('28B8FF', 'B0F4FF', '1A60E0')
    p.part([(6, 18), (-1, 10), (0, 25)], b, 3); p.part(curve([(4, 17), (10, 7), (22, 6), (30, 15), (24, 26), (11, 26)]), b, 8); p.part([(12, 8), (17, 0), (22, 7)], G, 3); p.part(curve([(13, 18), (18, 20), (15, 26), (9, 24)]), G, 3); eyes(p, 21, 12, 5); p.px(26, 19, INK, 2, 1)
@pet
def Moonbat(p):
    b = ramp('6A3CC0', 'B890F8', '3A1878')
    p.part([(10, 14), (0, 5), (-1, 20), (4, 17), (7, 22), (12, 20)], b, 4); p.part([(22, 14), (32, 5), (33, 20), (28, 17), (25, 22), (20, 20)], b, 4)
    p.part([(9, 9), (8, -1), (15, 5)], b, 3); p.part([(18, 5), (25, -1), (24, 9)], b, 3); p.part(ring(16.5, 14, 9.4, 9), b, 7); p.part(ring(17, 21, 5, 4), WH, 3, line=False); eyes(p, 14, 12, 6); p.px(17, 18, 'FFFFFF', 1, 2); p.px(20, 18, 'FFFFFF', 1, 2)
@pet
def Sprout(p):
    p.part(curve([(16, 9), (8, 7), (3, 0), (13, 0), (17, 6)]), GN, 3); p.part(curve([(17, 9), (19, 1), (28, -1), (27, 6), (20, 9)]), GN, 3)
    for x in (9, 18): p.part(rect(x, 25, 5, 5), WD, 2)
    p.part(curve([(5, 19), (10, 9), (22, 9), (28, 19), (24, 27), (9, 27)]), ramp('F4E0B0', 'FFFFFF', 'C89A68'), 7); eyes(p, 17, 15); p.px(19, 21, 'A03C48', 3, 1); p.px(14, 19, 'FF9AA8', 2, 1); p.px(25, 19, 'FF9AA8', 2, 1)
def egg(c, spot):
    def f(p):
        m = p.part(curve([(16, 2), (25, 11), (27, 20), (23, 28), (16, 30), (9, 28), (5, 20), (7, 11)]), ramp(c), 9)
        for x, y, r in ((11, 12, 3), (20, 9, 2.4), (23, 19, 3.2), (13, 22, 3.6), (19, 27, 2)): p.part(ring(x, y, r), ramp(spot), 2, line=False, clip=m)
    return f
P['EggLeaf'] = egg('8AE07A', '2E9A5A'); P['EggFire'] = egg('FFB04A', 'E8283C'); P['EggMoon'] = egg('B090FF', 'FFE04A')
def boss(p):
    """The Golden Toad Emperor on his cloud"""
    gd = ramp('F4B01A', 'FFE878', 'C06A0A'); bel = ramp('FFE8A8', 'FFFFFF', 'E0A050'); wh = WH; robe = ramp('2A5C5A', '4CA08A', '163244')
    for sx in (0, 1): # big hands of light
        X = lambda l: [(160 - x if sx else x, y) for x, y in l]
        for a0 in (150, 185, 220, 255, 290, 325): p.part(X(limb(ring(27, 34, 27, 34, a0=a0, a1=a0 + 22, n=6), [1, 4, 1])), ramp('FFD23C', 'FFF8C0', 'E07A08'), 2)
        for a, b in (((15, 32), (9, 15)), ((22, 28), (20, 5)), ((30, 28), (32, 5)), ((37, 32), (43, 14))): p.part(X(limb([a, b], [10, 8])), gd, 5)
        p.part(X(limb([(37, 46), (50, 35)], [10, 8])), gd, 5); p.part(X(curve([(11, 30), (26, 24), (41, 31), (40, 50), (30, 58), (18, 54)])), gd, 10)
        p.part(X(ring(26, 41, 7)), ramp('FFF0A0'), 5, line=False); p.part(X(star(26, 41, 6, 2.4, 4)), OR, 3, line=False)
    p.part([ring(24, 108, 15, 13), ring(136, 108, 15, 13), ring(45, 116, 17, 13), ring(80, 119, 24, 13), ring(115, 116, 17, 13), ring(12, 118, 10, 8), ring(148, 118, 10, 8)], wh, 10)
    p.part(curve([(38, 78), (20, 82), (12, 98), (22, 109), (48, 107)]), gd, 11); p.part(curve([(122, 78), (140, 82), (148, 98), (138, 109), (112, 107)]), gd, 11)
    p.part(curve([(46, 60), (114, 60), (128, 84), (118, 110), (80, 116), (42, 110), (32, 84)]), gd, 18)
    p.part(curve([(58, 66), (102, 66), (110, 86), (102, 106), (80, 111), (58, 106), (50, 86)]), bel, 16)
    p.part(curve([(44, 62), (57, 64), (50, 86), (60, 111), (40, 109), (26, 92)]), robe, 8); p.part(curve([(116, 62), (103, 64), (110, 86), (100, 111), (120, 109), (134, 92)]), robe, 8)
    for l in ([(57, 64), (50, 86), (60, 111)], [(103, 64), (110, 86), (100, 111)]): p.part(limb(l, [4, 4, 4]), G, 2)
    p.part(curve([(34, 50), (40, 34), (58, 28), (80, 32), (102, 28), (120, 34), (126, 50), (116, 66), (80, 73), (44, 66)]), gd, 18)
    for x in (56, 104):
        p.part(ring(x, 31, 12, 11), gd, 9); p.part(ring(x, 32, 8, 7), wh, 6); p.part(ring(x, 34, 5, 5), rgb('B01838'), flat=True, line=False); p.px(x - 5, 33, INK, 11, 3); p.part([(x - 13, 21), (x + 13, 21), (x + 11, 31), (x - 11, 31)], gd, 6)
    p.line([(42, 52), (60, 60), (80, 62), (100, 60), (118, 52)], INK, 2.2); p.px(74, 44, INK, 3, 2); p.px(84, 44, INK, 3, 2)
    for x in (47, 111): p.part([(x, 55), (x + 5, 56), (x + 2, 63)], wh, 2)
    for x, y in ((40, 45), (47, 41), (119, 44), (113, 40), (68, 38), (92, 37)): p.part(ring(x, y, 2.6), ramp('FFD84A'), 2, line=False)
    p.part([(62, 27), (57, 6), (69, 15), (80, 0), (91, 15), (103, 6), (98, 27), (80, 30)], G, 6); p.part(rect(62, 22, 36, 6), ramp('E8283C'), 3); p.part(ring(80, 17, 4.6), ramp('28D8B0'), 4)
    for x, y in ((57, 5), (80, 0), (103, 5)): p.part(ring(x, y + 1, 2.6), RD, 2)
    for i in range(9): t = i / 8; p.part(ring(54 + t * 52, 72 + math.sin(t * math.pi) * 13, 4.2), GN if i == 4 else (RD if i % 2 else G), 4)
    for sx in (0, 1):
        X = lambda l: [(160 - x if sx else x, y) for x, y in l]
        p.part(X(limb([(38, 74), (30, 88), (44, 97)], [15, 14, 11])), robe, 6); p.part(X(limb([(37, 92), (43, 97)], [15, 15])), G, 4)
        for q in ((50, 93), (54, 98), (51, 103)): p.part(X(limb([(45, 98), q], [8, 6])), gd, 4)
        p.part(X(curve([(38, 105), (58, 101), (68, 107), (64, 114), (40, 115)])), gd, 6)
    p.part([ring(38, 124, 14, 9), ring(62, 126, 13, 8), ring(97, 126, 14, 8), ring(121, 124, 14, 9)], wh, 8)
    for x, y, r in ((30, 113, 5), (128, 113, 5), (78, 124, 6), (20, 109, 4), (142, 109, 4)): p.line(ring(x, y, r, a0=170, a1=400, n=14), 'B8AEDC', 1.7)
    for x, y in ((62, 118), (92, 119), (104, 117)): p.part(ring(x, y, 4, 4.4), G, 3); p.px(x - 1, y - 2, 'C06A0A', 2, 4)
def view(d, size, z, cols, out):
    W = Image.new('RGB', (cols * (size + 4) * z, -(-len(d) // cols) * (size + 4) * z), (60, 48, 110))
    for n, k in enumerate(d):
        p = Pix(size, None, 2 if size < 40 else 3, 2 if size < 40 else 6); d[k](p); i = p.image().resize((size * z, size * z), 0); W.paste(i, (n % cols * (size + 4) * z, n // cols * (size + 4) * z), i)
    W.save(out)
if __name__ == '__main__':
    view(H, 72, 5, 6, '../z/h.png'); view(P, 36, 5, 8, '../z/pt.png'); p = Pix(176, 144, 8, 8); boss(p); i = p.image(); b = Image.new('RGB', i.size, (27, 20, 51)); b.paste(i, (0, 0), i); b.resize((880, 720), 0).save('../z/b.png')
