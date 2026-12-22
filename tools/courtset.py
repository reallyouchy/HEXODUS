"""Set pieces for the leader audiences: columns, ships, tents, trees and monuments.
Run: python tools/courtset.py. Writes art/courtset.glb. Authored in metres at one sixteenth size (src/courts.gd scales them back).
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from math import sqrt, hypot
S = []
def new(name): s = Shape(name, len(S) + 71); S.append(s); s.push(k=1 / 16); return s
OAK = '6f4c30'; MARBLE = 'e6dfcf'; GOLD = 'd9a441'; IRON = '4a4c50'; CREAM = 'eadfc6'

def fluted(s, r, h, col, y=0, n=20, taper=.84, code=PLASTER):
    p = [(0, y + h * k / 6, 0) for k in range(7)]
    v, f = [], []
    for k in range(7):
        q = r * (1 - (1 - taper) * (k / 6) ** 1.5)
        for i in range(n * 2): a = pi * i / n; w = q * (1 if i % 2 else .91); v.append((cos(a) * w, y + h * k / 6, sin(a) * w))
    m = n * 2
    for k in range(6):
        for i in range(m): j = (i + 1) % m; f.append((k * m + i, k * m + j, k * m + m + j, k * m + m + i))
    s.add(v, f, col, code, smooth=True, jitter=.02)
s = new("Column_marble"); s.box(0, 0, 0, .95, .16, .95, MARBLE, PLASTER); s.lathe(0, .16, 0, [(.45, 0), (.47, .07), (.4, .13), (.43, .2), (.37, .26)], MARBLE, PLASTER, 28); fluted(s, .35, 3.6, MARBLE, .4)
s.lathe(0, 4.0, 0, [(.3, 0), (.34, .05), (.31, .09), (.44, .22)], MARBLE, PLASTER, 28)
for q in (-1, 1): s.loft([(q * .4, 4.2, -.38), (q * .4, 4.2, .38)], [.15, .15], MARBLE, PLASTER, 16); [s.lathe(q * .4, 0, 0, [(.001, 0)], MARBLE, PLASTER, 3) for _ in ()]
s.box(0, 4.3, 0, 1, .13, .9, MARBLE, PLASTER)
s = new("Column_lotus"); s.lathe(0, 0, 0, [(.62, 0), (.6, .18), (.42, .19), (.47, .5), (.46, 1.6), (.41, 3.3)], 'dcc194', PLASTER, 24)
for k in range(9): s.lathe(0, .62 + k * .3, 0, [(.48 - k * .007, 0), (.485 - k * .007, .05), (.485 - k * .007, .13), (.475 - k * .007, .18)], ('2f6f86', 'b8492f', 'd9a441')[k % 3], PLASTER, 24)
s.lathe(0, 3.3, 0, [(.41, 0), (.44, .1), (.5, .35), (.66, .72), (.8, .9), (.78, .96)], 'd7b87f', PLASTER, 24)
for k in range(12): a = k * tau / 12; s.loft([(cos(a) * .45, 3.35, sin(a) * .45), (cos(a) * .58, 3.75, sin(a) * .58), (cos(a) * .79, 4.2, sin(a) * .79)], [(.09, .02), (.1, .02), (.02, .01)], ('3f7f6a', 'b8492f')[k % 2], PLASTER, 6)
s.box(0, 4.26, 0, 1, .3, 1, 'dcc194', PLASTER)
s = new("Column_persian"); s.lathe(0, 0, 0, [(.5, 0), (.52, .12), (.4, .4), (.36, .5)], 'cbb68f', PLASTER, 28); fluted(s, .32, 3.8, 'd6c5a0', .5, 24)
for q in (-1, 1):
    s.loft([(0, 4.35, 0), (q * .35, 4.42, 0), (q * .55, 4.75, 0), (q * .72, 4.78, 0), (q * .92, 4.62, 0)], [(.24, .2), (.26, .25), (.2, .2), (.16, .15), (.1, .09)], 'cdb88e', PLASTER, 12, fine=3); [s.loft([(q * .6, 4.88, z * .1), (q * .62, 5.05, z * .2), (q * .7, 5.14, z * .16)], [.035, .03, .008], GOLD, METAL, 6, fine=2) for z in (-1, 1)]
s.box(0, 4.9, 0, .7, .3, .9, '8c3b2c', WOOD)
s = new("Column_lacquer"); s.lathe(0, 0, 0, [(.42, 0), (.46, .12), (.38, .24), (.32, .26)], 'b9b2a4', PLASTER, 20); s.cyl(0, .25, 0, .27, 3.9, '9c2a22', PLASTER, 20)
for y in (.3, 3.7): s.cyl(0, y, 0, .285, .16, GOLD, METAL, 20)
for k in range(3): s.box(0, 4.1 + k * .17, 0, .7 + k * .5, .13, .24, ('2f6a62', '9c2a22', '2c5c8a')[k], WOOD); s.box(0, 4.1 + k * .17, 0, .24, .13, .7 + k * .5, ('2f6a62', '9c2a22', '2c5c8a')[k], WOOD)
s = new("Post_carved"); s.box(0, 0, 0, .34, 4.2, .34, OAK, WOOD, top=.86)
for k in range(9):
    for z in (-1, 1): s.loft([(-.17, .4 + k * .4, z * .175), (0, .55 + k * .4, z * .2), (.17, .4 + k * .4, z * .175), (0, .25 + k * .4, z * .2), (-.17, .4 + k * .4, z * .175)], [.022] * 5, 'a9794a', WOOD, 5, fine=3)
s.loft([(0, 4.1, 0), (0, 4.4, .12), (0, 4.5, .4), (0, 4.36, .62)], [(.15, .16), (.13, .14), (.12, .1), (.05, .04)], 'a9794a', WOOD, 10, fine=3)
s = new("Balustrade"); s.box(0, 0, 0, 4, .14, .42, MARBLE, PLASTER); s.box(0, .82, 0, 4, .13, .4, MARBLE, PLASTER)
for i in range(14): s.lathe(-1.86 + i * .286, .14, 0, [(.08, 0), (.05, .06), (.105, .22), (.05, .5), (.045, .58), (.08, .68)], MARBLE, PLASTER, 12)
for nm, c in (("red", 'a3282c'), ("blue", '27447e'), ("purple", '5b2f73'), ("green", '2f6650'), ("white", 'efe8da')):
    s = new("Drape_" + nm); n = 40; m = 14; v = []; f = []
    for j in range(m + 1):
        t = j / m
        for i in range(n + 1): u = i / n; g = .75 + .25 * abs(2 * t - 1.1); v.append(((u - .5) * 1.7 * g + .35 * sin(pi * t) * .4, 4.4 * (1 - t) + .02, .09 * sin(u * 30 + 1.2 * sin(t * 3)) * (.5 + .6 * t)))
    for j in range(m):
        for i in range(n): a = j * (n + 1) + i; f += [(a, a + 1, a + n + 2, a + n + 1)]
    s.add(v, f, c, PLASTER, smooth=True, sheet=True, jitter=.02); s.add(v, [q[::-1] for q in f], c, PLASTER, smooth=True, sheet=True, jitter=.02)
    s.loft([(-.68, 1.9, 0), (0, 1.78, .16), (.72, 1.9, 0)], [.05] * 3, GOLD, METAL, 8, fine=3); s.ao = False
def tree(nm, h, trunk, tcol, blobs):
    s = new(nm); r = s.rng; s.loft([(0, -.2, 0), (h * .02, h * .25, 0), (-h * .01, trunk, h * .01)], [h * .035, h * .024, h * .014], tcol, WOOD, 9, fine=2)
    blobs(s, r, h, trunk); s.ao = True
def oak(cols, spread=.34, n=26, flat=.8):
    def f(s, r, h, t):
        for i in range(n):
            a = i * 2.4; d = spread * h * sqrt((i + .5) / n); y = t + (h - t) * (1 - (d / (spread * h)) ** 2 * .55) * r.uniform(.35, .95); s.blob(cos(a) * d, y, sin(a) * d, h * r.uniform(.09, .15), cols[i % len(cols)], sy=flat, n=9)
            if i % 4 == 0: s.rod((0, t * .8, 0), (cos(a) * d * .8, y, sin(a) * d * .8), h * .008, OAK, WOOD, n=5)
    return f
tree("Oak", 7, 2.6, '5d4632', oak(('4f6f33', '5f8040', '6f9148', '456230'))); tree("Blossom", 5, 2, '4a3630', oak(('f0c4cf', 'e6a9ba', 'f6dbe1'), .4, 30, .7)); tree("Acacia_court", 6.5, 4.6, '6b553c', oak(('70803a', '86934a', '5f7033'), .55, 30, .3))
def cyp(s, r, h, t):
    for i in range(34): y = h * (.06 + .92 * i / 34); w = h * .075 * sin(pi * min(.98, .12 + .84 * i / 34)) ** .7; a = i * 2.4; s.blob(cos(a) * w * .5, y, sin(a) * w * .5, w * 1.05, ('2f4a2c', '3a5a34', '446a3b')[i % 3], sy=1.3, n=8)
tree("Cypress", 9, 8, '4a3a2a', cyp)
def pine(s, r, h, t):
    for k in range(9):
        y = h * (.2 + .78 * k / 9); w = h * .24 * (1 - k / 9.6)
        for i in range(9): a = i * tau / 9 + k; s.loft([(0, y + w * .2, 0), (cos(a) * w * .6, y + w * .05, sin(a) * w * .6), (cos(a) * w, y - w * .28, sin(a) * w)], [(w * .1, .05), (w * .24, .06), (.02, .01)], ('2c4a34', '375a3d', '27412f')[(i + k) % 3], LEAF, 6)
tree("Pine_court", 9, 8.6, '4f3b2b', pine)
def palm(s, r, h, t):
    for i in range(15):
        a = i * 2.4; l = h * r.uniform(.3, .38); e = r.uniform(.1, .5); p = [(0, t, 0), (cos(a) * l * .4, t + l * e * .5, sin(a) * l * .4), (cos(a) * l * .8, t + l * (e * .4 - .1), sin(a) * l * .8), (cos(a) * l, t - l * .3, sin(a) * l)]
        s.loft(p, [(.05, .03), (.24, .03), (.2, .025), (.02, .01)], ('4c7a34', '5f8f3e', '6d7f3a')[i % 3], LEAF, 5, fine=3)
    for i in range(6): s.blob(cos(i) * .16, t - .15, sin(i) * .16, .13, 'a5622d', PLAIN, n=7)
tree("Palm_court", 7, 6.4, '8a6a48', palm)
s = new("War tent"); s.lathe(0, 0, 0, [(2.2, 0), (2.1, 1.7)], CREAM, PLASTER, 16, smooth=False)
for i in range(16): a0, a1 = i * tau / 16, (i + 1) * tau / 16; c = ('2f4f93', CREAM)[i % 2]; s.add([(2.5 * cos(a0), 1.6, 2.5 * sin(a0)), (2.5 * cos(a1), 1.6, 2.5 * sin(a1)), (0, 3.9, 0)], [(0, 1, 2), (2, 1, 0)], c, PLASTER, sheet=True)
s.rod((0, 3.8, 0), (0, 5, 0), .04, OAK, WOOD); s.add([(0, 4.9, 0), (.9, 4.75, .1), (0, 4.45, 0)], [(0, 1, 2), (2, 1, 0)], 'b52f35', PLASTER, sheet=True)
s = new("Cannon"); s.loft([(0, .8, -.8), (0, .84, -.6), (0, .9, .2), (0, .96, 1.1), (0, .965, 1.16)], [.13, .2, .16, .125, .16], '8f7336', METAL, 16)
for q in (-1, 1):
    with s.push(q * .55, .62, 0): 
        for i in range(12): a, b = i * tau / 12, (i + 1) * tau / 12; s.rod((0, sin(a) * .6, cos(a) * .6), (0, sin(b) * .6, cos(b) * .6), .055, OAK, WOOD, n=6); s.rod((0, 0, 0), (0, sin(a) * .58, cos(a) * .58), .035, OAK, WOOD, n=5)
        s.rod((-.1, 0, 0), (.1, 0, 0), .1, IRON, METAL, n=10)
s.rod((-.55, .62, 0), (.55, .62, 0), .06, OAK, WOOD); s.box(0, .55, -.4, .34, .22, 1.2, OAK, WOOD); s.rod((0, .6, -.6), (0, .08, -2.2), .1, OAK, WOOD, n=6)
for k in range(10): s.dot(1.1 + .24 * (k % 4), .13 + .2 * (k // 4), .3, .13, IRON, METAL)
def ship(nm, L, W, H, hull, masts, sail, trim, square=True):
    s = new(nm); n = 14; v = []; f = []
    for i in range(n + 1):
        t = i / n; w = W * sin(pi * (.08 + .88 * t)) ** .55 * (1 if t > .12 else .8); sh = H * (1 + .8 * abs(2 * t - 1) ** 2.4)
        for q, y in ((-1, sh), (-.94, H * .45), (-.45, -.35), (0, -.6), (.45, -.35), (.94, H * .45), (1, sh)): v.append((q * w / 2, y, (t - .5) * L))
    for i in range(n):
        for k in range(6): a = i * 7 + k; f.append((a, a + 1, a + 8, a + 7))
    s.add(v, f, hull, WOOD, sheet=True); s.add(v, [q[::-1] for q in f], hull, WOOD, sheet=True)
    for q in (0, 6): s.loft([v[i * 7 + q] for i in range(n + 1)], [.09] * (n + 1), trim, WOOD, 6)
    s.box(0, H * .55, 0, W * .8, .1, L * .8, '9a7750', WOOD)
    for z, h in masts:
        s.rod((0, 0, z), (0, h, z), .13, OAK, WOOD, r2=.06, n=8)
        for k in range(3 if square and h > 9 else 1):
            w = W * (1.5 - .35 * k) * (1 if square else 1.3); y1 = h * (.5 + .2 * k) if square and h > 9 else h * .92; y0 = y1 - h * (.24 if h > 9 else .62); m = 8; vv = []; ff = []
            for j in range(m + 1):
                for i in range(m + 1): a = i / m - .5; b = j / m; vv.append((a * w * (1.08 - .1 * b), y0 + (y1 - y0) * b, z + .15 + 1.0 * sin(pi * b) * cos(a * 2.6) * w * .16))
            for j in range(m):
                for i in range(m): a = j * (m + 1) + i; ff.append((a, a + 1, a + m + 2, a + m + 1))
            cc = [mix(sail, trim, 1.) if nm == "Longship" and int((q % (m + 1))) % 2 else hexcol(sail) for q in range(len(vv))]
            s.add(vv, ff, sail, PLASTER, sheet=True, smooth=True, cols=cc); s.add(vv, [q[::-1] for q in ff], sail, PLASTER, sheet=True, smooth=True, cols=cc); s.rod((-w * .52, y1, z + .1), (w * .52, y1, z + .1), .07, OAK, WOOD)
    s.ao = False; return s
s = ship("Galleon", 22, 6, 2.4, '6b4228', ((-6, 12), (0, 16), (6.4, 13)), 'efe6d2', GOLD); s.rod((0, 3.4, 10), (0, 6.4, 15), .16, OAK, WOOD); s.box(0, 2.4, -9.3, 4.4, 3.2, 3, '7c4d2c', FACADE, top=.9)
for z in range(-6, 8, 2): [s.box(q * 2.86, 1.1, z, .22, .5, .55, '241a14', PLAIN) for q in (-1, 1)]
for z, h in ((-6, 12), (0, 16), (6.4, 13)): s.add([(0, h, z), (0, h + .9, z), (.1, h + .45, z - 2)], [(0, 1, 2), (2, 1, 0)], 'b5282f', PLASTER, sheet=True)
s = ship("Longship", 15, 3, .8, '5a3a24', ((0, 7.5),), 'e9dcc0', 'a52a24', False)
for q in (-1, 1): s.loft([(0, 1.3, q * 7.2), (0, 2.3, q * 7.8), (0, 3.1, q * 7.7), (0, 3.2, q * 7.2)], [.15, .13, .11, .05], '7a5030', WOOD, 8, fine=3)
for i in range(12): z = -5 + i * .9; [s.lathe(0, 0, 0, [(.001, 0)], OAK, WOOD, 3) for _ in ()]; [s.loft([(q * 1.42 * (1 - (z / 9) ** 2), 1.0, z), (q * 1.52 * (1 - (z / 9) ** 2), 1.0, z)], [(.42, .42), (.3, .3)], ('a52a24', 'd9b25a', '2f4d6b')[i % 3], WOOD, 12) for q in (-1, 1)]
s = ship("Nile barque", 13, 2.6, .5, 'c9a14a', ((.6, 7),), 'f1e2bd', '2f7f8a', False); s.box(0, .5, -2.6, 1.8, 1.5, 2.4, 'b8492f', PLASTER); s.box(0, 2, -2.6, 2.1, .12, 2.7, GOLD, METAL)
s = new("Mud mosque"); E = 'c39a69'
s.box(0, 0, 0, 17, 5.2, 7, E, PLASTER, top=.97)
for x, h in ((-6.4, 8.2), (0, 10), (6.4, 8.2)): s.box(x, 0, 3.7, 2.7, h, 2.2, E, PLASTER, top=.62); s.lathe(x, h, 3.7, [(.75, 0), (.5, .8), (.12, 1.4)], E, PLASTER, 10); s.blob(x, h + 1.55, 3.7, .2, 'f1ead8', PLASTER); [s.rod((x - 1.1 + .55 * i, 1.8 + j * 1.2, 4.5), (x - 1.1 + .55 * i, 1.8 + j * 1.2, 5.35 - .1 * j), .07, OAK, WOOD) for i in range(5) for j in range(int(h / 1.5) - 1)]
for i in range(18): x = -8 + i * .94; s.box(x, 5.1, 3.4, .5, 1.1, .5, E, PLASTER, top=.3); s.box(x, 0, 3.6, .42, 5.1, .5, E, PLASTER, top=.8)
for x in (-3.2, 3.2): s.box(x, 0, 3.72, 1.1, 2.2, .4, '3a2618', WOOD)
s = new("Torii"); R = 'c23f2b'
for q in (-1, 1): s.cyl(q * 2.4, 0, 0, .28, 5.2, R, PLASTER, 16, top=.23); s.cyl(q * 2.4, 0, 0, .36, .6, '2a2422', PLASTER, 16)
s.box(0, 3.9, 0, 6, .32, .3, R, PLASTER); s.box(0, 4.2, 0, .5, .95, .16, GOLD, METAL); s.loft([(-3.9, 5.55, 0), (0, 5.2, 0), (3.9, 5.55, 0)], [(.24, .2)] * 3, R, PLASTER, 8, fine=4); s.loft([(-4.1, 5.88, 0), (0, 5.5, 0), (4.1, 5.88, 0)], [(.34, .15)] * 3, '2a2422', PLASTER, 8, fine=4)
s = new("Lion capital"); P = 'd0b58c'; s.cyl(0, 0, 0, .55, 8, P, PLASTER, 24, top=.42); s.lathe(0, 8, 0, [(.42, 0), (.6, .25), (.62, .5), (.45, .85), (.5, .9)], P, PLASTER, 24); s.cyl(0, 8.9, 0, .72, .4, P, PLASTER, 24)
for k in range(4): 
    with s.push(0, 9.3, 0, k * pi / 2): s.loft([(0, .1, .1), (0, .55, .28), (0, 1.0, .42), (0, 1.12, .62), (0, .98, .82)], [(.3, .3), (.33, .34), (.36, .36), (.24, .24), (.13, .11)], P, PLASTER, 12, fine=2); [s.loft([(q * .16, .5, .5), (q * .17, 0, .62)], [.09, .1], P, PLASTER, 8) for q in (-1, 1)]
s = new("Beehive hut"); s.dome(0, 0, 0, 2.2, 2.5, 'c2a062', THATCH, 24, 9, bulge=.1); s.box(0, 0, 2.05, .9, 1.1, .4, '3a2a1a', PLAIN)
for k in range(5): a = .2 + k * .27; s.loft([(cos(b * tau / 24) * 2.22 * cos(a), sin(a) * 2.5, sin(b * tau / 24) * 2.22 * cos(a)) for b in range(25)], [.035] * 25, '8a6a3a', WOOD, 5)
s = new("Shield stand")
for i in range(5):
    x = -1.6 + i * .8; c = ('efe8da', '7a4a2e', '231c18', 'b98a5a', 'efe8da')[i]; s.loft([(x, .35, 0), (x, .7, .02), (x, 1.3, .06), (x, 1.9, .02), (x, 2.25, 0)], [(.03, .02), (.3, .05), (.39, .07), (.3, .05), (.03, .02)], c, FUR, 14, fine=2)
    for y in (.8, 1.05, 1.3, 1.55, 1.8): s.box(x, y, .1, .12, .07, .04, '2a1f18' if i % 2 == 0 else 'efe8da', FUR)
    s.rod((x + .2, 0, -.1), (x + .32, 2.9, -.1), .022, OAK, WOOD); s.loft([(x + .32, 2.85, -.1), (x + .335, 3.05, -.1), (x + .35, 3.35, -.1)], [(.02, .01), (.07, .014), (.004, .004)], 'b9bec4', METAL, 6)
s = new("Standard eagle"); s.rod((0, 0, 0), (0, 3.6, 0), .04, '7a5030', WOOD, n=8); s.loft([(0, 3.62, 0), (0, 3.85, .04), (0, 4.0, .1), (0, 4.0, .22)], [(.07, .07), (.12, .13), (.07, .07), (.02, .02)], GOLD, METAL, 10, fine=2)
for q in (-1, 1): s.loft([(q * .08, 3.85, 0), (q * .35, 4.12, -.02), (q * .6, 4.05, -.04)], [(.1, .03), (.13, .025), (.03, .01)], GOLD, METAL, 8, fine=2)
s.box(0, 2.65, .04, .8, .8, .04, 'a3282c', PLASTER); s.box(0, 2.6, .05, .84, .06, .05, GOLD, METAL); [s.lathe(0, 1.5 + k * .28, .05, [(.16, 0), (.17, .05), (.14, .1)], GOLD, METAL, 16) for k in range(3)]
s = new("Horsetail banner"); s.rod((0, 0, 0), (0, 4.2, 0), .045, OAK, WOOD, n=8); s.lathe(0, 3.5, 0, [(.24, 0), (.26, .06), (.05, .2)], GOLD, METAL, 16); s.loft([(0, 4.15, 0), (0, 4.4, 0), (0, 4.75, 0)], [.04, .1, .004], 'c9ced2', METAL, 8)
for k in range(26): a = k * tau / 26; s.loft([(cos(a) * .22, 3.55, sin(a) * .22), (cos(a) * .3, 3.0, sin(a) * .3), (cos(a) * .24, 2.35, sin(a) * .24)], [.035, .04, .004], ('ece4d4', '2a2320')[k % 3 == 0], FUR, 5, fine=2)
s = new("Kush pyramid"); 
for k in range(16): w = 6.4 - k * .37; s.box(0, k * .62, 0, w, .62, w, mix('b0744a', 'c98d5c', (k * 7 % 5) / 5), STONE)
s.box(0, 0, 3.6, 2.2, 2.4, 2, 'bd8354', STONE); [s.box(q * .95, 0, 4.7, .8, 3.2, .7, 'bd8354', STONE, top=.8) for q in (-1, 1)]; s.box(0, 0, 4.72, .7, 1.7, .2, '2a1a12', PLAIN)
s = new("Obelisk"); s.box(0, 0, 0, 1.5, .5, 1.5, 'c99b7a', PLASTER); s.box(0, .5, 0, 1, 9, 1, 'c99b7a', PLASTER, top=.68); s.box(0, 9.5, 0, .68, .7, .68, GOLD, METAL, top=.02)
s = new("Step temple")
for k in range(8): w = 15 - k * 1.5; s.box(0, k * 1.15, 0, w, 1.15, w, mix('b9a689', 'cdbb9d', (k % 2) * .6), STONE, top=.97)
s.stairs(0, 0, 7.4, 3, .3, .1, 1, 'cdbb9d'); s.add([(-1.5, 0, 9.6), (1.5, 0, 9.6), (1.5, 9.3, 1.9), (-1.5, 9.3, 1.9), (-1.5, 0, 1.9), (1.5, 0, 1.9)], [(0, 1, 2, 3), (0, 3, 4), (1, 5, 2)], 'd6c5a6', STONE, sheet=True)
for q in (-1, 1): s.box(q * 1.0, 9.2, 0, 1.6, 2, 2.2, ('b23a2c', '2f7f8a')[q > 0], PLASTER); s.box(q * 1.0, 11.2, 0, 1.8, 1.2, 2.4, 'd8c8a6', PLASTER, top=.7)
s = new("Arch gate"); 
for q in (-1, 1): s.box(q * 4.2, 0, 0, 4, 11, 4.6, 'd8cbb0', STONE); s.box(q * 4.2, 1, 2.35, 2.4, 5, .3, 'c5b797', PLASTER)
s.arch(0, 0, 0, 4.6, 11, 4.6, 'd8cbb0', STONE, hole=.92, rise=.74, n=12); s.box(0, 11, 0, 13, .5, 5.2, 'cfc1a3', PLASTER); s.box(0, 11.5, 0, 12.4, 2.6, 4.6, 'd8cbb0', STONE); s.box(0, 14.1, 0, 13, .4, 5.2, 'cfc1a3', PLASTER)
if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles"); bake(S, 10)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/courtset.glb"), S)
