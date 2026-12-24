"""The second set of wonders, on the common scale of tools/monuments.py, which builds them. Metres, ground at y = 0, front toward +z."""
from monuments import *

def spire(s, x, y, z, r, h, c, code=STONE, n=8, tip=G): s.lathe(x, y, z, [(r, 0), (r * .8, h * .25), (r * .5, h * .6), (.05, h)], c, code, n); s.lathe(x, y + h * .97, z, [(r * .12, 0), (r * .2, r * .3), (.01, r)], tip, METAL, 6)
def figure(s, x, y, z, h, c, yaw=0): s.box(x, y, z, h * .34, h * .72, h * .26, c, PLASTER, yaw=yaw, top=1.15); s.box(x, y + h * .74, z, h * .2, h * .24, h * .2, mix(c, 'ffffff', .2), PLASTER, yaw=yaw, top=.7)
def windows(s, x, y, z, w, h, n, c='2f3f52', yaw=0, lit=GLASS, gap=.42):
    """A row of pointed lights on a wall that faces z."""
    with s.push(x, y, z, yaw):
        for i in range(n): q = -w / 2 + (i + .5) * w / n; s.box(q, 0, 0, w / n * gap, h * .8, .3, c, lit); s.box(q, h * .8, 0, w / n * gap, h * .2, .3, c, lit, top=.1)
def giant(s, x, y, z, h, c, crown='d9b04a'):
    """A seated colossus with its hands on its knees, `h` tall."""
    with s.push(x, y, z, k=h / 20):
        s.box(0, 0, -1, 8, 9, 6, mix(c, '7a5c3c', .15), STONE)
        for q in (-1, 1): s.box(q * 2, 0, 5, 3, 8, 3, c, STONE, top=.9); s.box(q * 2, 7.6, 2.6, 3.2, 2.6, 8, c, STONE); s.box(q * 3.9, 8, .4, 1.7, 5.6, 2, c, STONE); s.box(q * 2, 0, 7, 2.6, 1, 2.4, c, STONE)
        s.box(0, 8.6, -.6, 7, 6, 4, c, STONE, top=1.12); s.lathe(0, 14.4, -.4, [(1.3, 0), (1.9, .8), (2, 2.2), (1.5, 3.4), (.1, 3.8)], c, STONE, 10)
        s.box(0, 13.4, -1, 5.6, 4.6, 1.8, c, STONE, top=.7); s.lathe(0, 17.6, -.4, [(1.7, 0), (2, 1.6), (1.2, 3), (1, 4.6), (.1, 5)], c, STONE, 9); s.box(0, 12.6, 1.4, .7, 1.8, .6, c, STONE)
def face(s, x, y, z, w, h, c, yaw=0):
    """One of the smiling stone faces of Angkor Thom."""
    with s.push(x, y, z, yaw):
        d = mix(c, '4b4637', .45); s.lathe(0, 0, 0, [(w * .4, 0), (w * .52, h * .22), (w * .52, h * .6), (w * .42, h * .84), (w * .1, h)], c, STONE, 10, sz=.55)
        k = w * .27; s.box(0, h * .36, k, w * .13, h * .24, w * .13, mix(c, 'ffffff', .1), STONE, top=.55); s.box(0, h * .22, k * .94, w * .44, h * .055, w * .12, d, STONE); s.box(0, h * .265, k * .95, w * .52, h * .035, w * .14, mix(c, 'ffffff', .12), STONE)
        for q in (-1, 1): s.box(q * w * .19, h * .5, k * .86, w * .2, h * .045, w * .12, d, STONE); s.box(q * w * .19, h * .57, k * .86, w * .25, h * .04, w * .15, mix(c, 'ffffff', .1), STONE); s.box(q * w * .52, h * .28, 0, w * .09, h * .42, w * .12, c, STONE)
        s.box(0, h * .72, 0, w * 1.02, h * .1, w * .56, d, STONE)

def redeemer():
    s = fresh("Christ the Redeemer", 2.0, 31); c = 'e6e3d8'
    # A narrow terrace on the bare summit: the land itself is the pedestal.
    s.lathe(0, -7, 0, [(9.5, 0), (8.6, 7.1), (8, 7.1)], '9a968a', STONE, 20); [s.box(sin(tau * i / 20) * 8.2, 0, cos(tau * i / 20) * 8.2, 2.4, .9, .3, 'c9c5b8', STONE, yaw=tau * i / 20) for i in range(20) if i not in (0, 1, 19)]
    s.box(0, 0, 0, 8.4, 8, 8.4, '3c3a38', STONE, top=.92); s.arch(0, 0, 4.2, 5, 6, .5, 'c9c5b8', STONE)
    s.lathe(0, 8, 0, [(3.7, 0), (3.2, 6), (2.7, 13), (2.9, 18), (3.1, 21), (2.2, 23.6), (1, 24.4)], c, STONE, 18, sz=.8)
    for i in range(9): a = pi * (i - 4) / 8; s.loft([(sin(a) * 3.8, 8, cos(a) * 3.1), (sin(a) * 3, 17, cos(a) * 2.5), (sin(a) * 2.6, 24, cos(a) * 2.1)], [.42, .34, .26], mix(c, 'b9b6aa', .3), STONE, 5)
    for q in (-1, 1):
        s.loft([(q * 1.6, 28.4, 0), (q * 6, 28.8, 0), (q * 11, 28.9, .2)], [(1.7, 1.9), (1.4, 1.6), (.9, .9)], c, STONE, 9); s.loft([(q * 2, 26.8, 0), (q * 6, 26.4, 0), (q * 9.6, 27.2, 0)], [(1.3, 2.2), (1.1, 2), (.8, .9)], mix(c, 'c4c0b2', .35), STONE, 8)
        s.loft([(q * 11, 28.9, .2), (q * 13.4, 28.8, .4)], [(.6, .42), (.4, .2)], c, STONE, 7)
    s.lathe(0, 30, 0, [(1.7, 0), (1, .9), (1, 1.5), (1.5, 2.4), (1.6, 3.9), (1, 5), (.1, 5.3)], c, STONE, 12); s.box(0, 31.4, 1, 1.3, 1.6, .9, mix(c, 'b9b6aa', .4), STONE, top=.8)
    steps(s, 0, 9, 4.5, 6, 10, 12, 'b9b5a7', y=-6); folk(s, 12, 6, 2, z=6.6); [s.lathe(sin(a) * 7.4, 0, cos(a) * 7.4, [(.3, 0), (.5, .8), (.2, 1)], 'fff0c8', GLOW, 6) for a in (.8, 2.3, 4, 5.5)]

def thom():
    s = fresh("Angkor Thom", 1.35, 32); c = '9c957f'; d = '857e69'
    s.box(0, -2, 0, 108, 3, 92, d, STONE, top=.99); r = s.rng
    for hw, hd, y, n in ((48, 40, 1, 13), (33, 27, 5, 9)):   # Two square galleries of pillars under vaulted roofs.
        for q in (-1, 1): s.box(0, y - .5, q * hd, hw * 2, 1.4, 7, d, STONE); s.box(q * hw, y - .5, 0, 7, 1.4, hd * 2, d, STONE); s.gable(0, y + 5.6, q * hd, 6.4, 2, hw * 2, c, TILE, yaw=pi / 2); s.gable(q * hw, y + 5.6, 0, 6.4, 2, hd * 2, c, TILE); s.box(0, y, q * hd, hw * 2, 5.4, 1.2, d, STONE); s.box(q * hw, y, 0, 1.2, 5.4, hd * 2, d, STONE)
        for i in range(n * 2): u = -1 + (i + .5) / n; [(s.box(u * hw, y, q * (hd + 2.5), .8, 5.4, .8, c, STONE), s.box(q * (hw + 2.5), y, u * hd, .8, 5.4, .8, c, STONE)) for q in (-1, 1)]
    s.box(0, 0, 0, 58, 5, 46, d, STONE, top=.97)
    def tower(x, y, z, w, h):
        s.box(x, y, z, w * 1.1, h * .3, w * 1.1, c, STONE, top=.95); [face(s, x + sin(a) * w * .3, y + h * .28, z + cos(a) * w * .3, w * .85, h * .5, mix(c, 'b5ad95', r.random()), a) for a in (0, pi / 2, pi, -pi / 2)]
        s.lathe(x, y + h * .74, z, [(w * .52, 0), (w * .6, h * .04), (w * .38, h * .1), (w * .42, h * .13), (w * .2, h * .2), (.1, h * .28)], d, STONE, 12)
    tower(0, 6, 0, 13, 36); s.lathe(0, 5, 0, [(15, 0), (15, 6), (12, 7), (12, 12), (9, 13)], c, STONE, 20)
    for i in range(8): a = tau * i / 8 + pi / 8; tower(sin(a) * 18, 6, cos(a) * 16, 7.5, 21)
    for x in (-1, 0, 1):
        for z in (-1, 0, 1):
            if x or z: tower(x * 33, 5, z * 27, 7, 19); tower(x * 48, 1, z * 40, 6.6, 18)
    steps(s, 0, 43, 9, 2, 7, 6, c); [s.lathe(q * 7, 0, 50, [(1.4, 0), (1, 1.6), (1.6, 2.6), (1, 4), (.1, 4.4)], c, STONE, 8) for q in (-1, 1)]; folk(s, 16, 40, 5, z=52, col=('d98a2b', 'e8dfca', '8a4a3a')); [torch(s, q * 11, 49) for q in (-1, 1)]

def burj():
    s = fresh("Burj Khalifa", 1.0, 33); c = 'a9bfcc'; m = 'd5dde2'; H = 250
    s.lathe(0, -1, 0, [(56, 0), (56, 1.4), (55, 1.5)], 'cfc9bb', STONE, 40)
    for i in range(27):   # Three wings step back in a spiral, one tier at a time.
        w = i % 3; f = i / 27; y1 = H * (.12 + .7 * f); a = w * tau / 3 + pi; L = 25 * (1 - (i // 3) / 9.6)
        with s.push(yaw=a):
            s.box(0, 1, L * .5, 9.4 * (1 - f * .45), y1, L, mix(c, '7f9db0', .25 * (i // 3 % 2)), FACADE); s.lathe(0, 1, L, [(4.7 * (1 - f * .45), 0), (4.7 * (1 - f * .45), y1), (.1, y1 + .8)], c, GLASS, 12)
            [s.box(q * 4.8 * (1 - f * .45), 1, L * .55, .3, y1, .7, m, METAL) for q in (-1, 1)]; s.box(0, y1 + .8, L * .5, 9.6 * (1 - f * .45), .5, L, m, METAL)
    s.lathe(0, 0, 0, [(7, 0), (6.4, H * .5), (4.6, H * .84), (3.4, H * .85), (3, H * .96), (1.8, H * .97), (1.4, H * 1.1), (.7, H * 1.11), (.4, H * 1.25), (.02, H * 1.3)], m, GLASS, 12)
    [s.lathe(0, H * q, 0, [(7.4 - q * 3, 0), (7.4 - q * 3, 1.5)], '56656f', METAL, 12) for q in (.3, .5, .68, .84)]; s.blob(0, H * 1.3, 0, .9, 'ff5a40', GLOW)
    for a in range(3):
        with s.push(yaw=a * tau / 3): s.box(0, 0, 33, 24, 6, 13, m, FACADE); s.lathe(0, 6, 33, [(9, 0), (8, 2), (.1, 2.6)], c, GLASS, 14, sz=.6); s.box(0, 0, 44, 7, .3, 10, 'e8e4da', STONE)
        with s.push(yaw=(a + .5) * tau / 3): [s.cyl(q * 7, 0, 42 - abs(q) * 2, .35, 5, '7d6342', WOOD, 5) or 0 for q in (-2, -1, 0, 1, 2)]; [s.blob(q * 7, 5.4, 42 - abs(q) * 2, 1.9, '5c7d3b', LEAF, sy=.5) for q in (-2, -1, 0, 1, 2)]
    for x, z, w, h in ((-46, -40, 15, 58), (44, -46, 16, 74), (-52, 8, 13, 44), (53, 2, 14, 62)): s.box(x, 0, z, w, h, w, c, FACADE); s.box(x, h, z, w * .7, h * .12, w * .7, m, GLASS); s.rod((x, h * 1.1, z), (x, h * 1.35, z), .3, m, METAL)
    folk(s, 16, 38, 4, z=48)

def pantheon():
    s = fresh("Pantheon", 1.55, 34); c = 'd8c7a4'; b = 'b98564'; g = 'a8a096'
    s.lathe(0, -1, -14, [(29, 0), (29, 11), (30, 11.4), (29, 12), (29, 20), (30, 20.4), (29, 21), (29, 27), (30, 27.6), (27.4, 28)], b, FACADE, 40)
    for i in range(7): r0 = 27.4 - i * 1.9; s.lathe(0, 27 + i * 1.25, -14, [(r0, 0), (r0, 1.25), (r0 - 1.9, 1.3)], mix('9a948a', 'c0b9aa', i / 7), STONE, 40)
    s.lathe(0, 35.6, -14, [(14.4, 0), (11, 3.4), (7, 5.3), (4.6, 5.9), (4.4, 6.3), (4, 5.8), (3.8, 3)], '9fa39c', STONE, 32); s.lathe(0, 40, -14, [(4, 0), (.1, .05)], '16130f', PLAIN, 16)
    s.box(0, 0, 14, 35, 26, 10, c, STONE); s.box(0, -1, 25, 37, 2.2, 18, 'c9bd9f', STONE)
    for i in range(8): s.column(-15.6 + i * 4.46, 1.2, 32, .95, 14, g, 10)
    for q in (-1, 1): [s.column(x * q, 1.2, z, .95, 14, 'b48d7c', 10) for x in (6.7, 15.6) for z in (27.5, 23)]
    s.box(0, 15.2, 24.5, 35, 2.8, 17.6, c, STONE); s.gable(0, 18.6, 24.5, 35, 7, 17.6, 'a5785c', TILE, over=.05); s.sheet([(-16, 18.3, 33.8), (16, 18.3, 33.8), (0, 24.6, 33.8)], [(0, 1, 2)], c, STONE, (0, 0, 1)); s.box(0, 15.9, 33.5, 27, 1.1, .3, '6b5a3f', STONE)
    s.box(0, 1.2, 19.3, 7.5, 11, .5, '6d6a42', METAL); steps(s, 0, 34, 35, 1.2, 4, 4, 'c9bd9f')
    s.box(0, 0, 52, 7, 1, 7, c, STONE); s.box(0, 1, 52, 4.4, 2.6, 4.4, c, STONE); s.box(0, 3.6, 52, 1.7, 15, 1.7, 'b5745a', STONE, top=.7); s.lathe(0, 18.6, 52, [(1, 0), (.02, 2)], G, METAL, 5); s.lathe(0, 0, 52, [(6.6, 0), (6.6, 1.1), (6, 1.1), (6, .5)], c, STONE, 20)
    for x, z, w, h, d in ((-46, 8, 16, 15, 28), (46, 10, 15, 17, 26), (-46, -28, 18, 12, 24), (45, -28, 18, 13, 26), (-44, 38, 14, 12, 18), (44, 40, 14, 11, 18)): s.box(x, 0, z, w, h, d, s.rng.choice(['d9a878', 'cf9468', 'dcc090']), FACADE); s.hip(x, h, z, w, 3.4, d, 'a85f42')
    folk(s, 26, 26, 8, z=47); [torch(s, q * 20, 33) for q in (-1, 1)]

def simbel():
    s = fresh("Abu Simbel", 1.5, 35); c = 'c99a63'; d = 'b5854f'
    s.box(0, -1, -9, 48, 33, 12, c, ROCK, top=.88); s.box(0, 30.8, -5, 43, 2, 6, d, STONE); [s.box(-20 + i * 2, 32.6, -3, 1.1, 2.4, 1.2, c, STONE, top=.7) for i in range(21)]
    s.rock(0, -2, -24, 78, 44, 30, 'bf8d58', n=14, rough=.12); s.rock(-34, -2, -14, 30, 30, 22, 'b98650', n=10); s.rock(33, -2, -14, 26, 33, 22, 'c49460', n=10)
    s.box(0, -1, 5, 52, 3, 20, d, STONE)
    for i, x in enumerate((-17.5, -7.6, 7.6, 17.5)):
        giant(s, x, 2, -1, 21 if i != 1 else 13, mix(c, 'd9b07a', .3 + .1 * i)); [s.person(x + q * 2.8, 2, 6, 5, d) for q in (-1, 1)]
    s.rock(-8, 2, 8, 5, 3, 4, c); s.box(0, 2, -2.6, 4.6, 12, 1.4, d, STONE); s.box(0, 2, -1.8, 2.8, 9, .4, DARK); s.person(0, 15, -2, 5.4, c); s.box(0, 24, -2.6, 36, 1.2, .5, d, STONE)
    steps(s, 0, 15, 8, 2, 6, 5, d); wall(s, 0, 4, 54, 24, 2.5, 1.2, d, gate=10)
    with s.push(48, 0, 4, -.5):   # The smaller temple of Nefertari.
        s.box(0, -1, -5, 27, 15, 8, c, ROCK, top=.9); s.rock(0, -2, -13, 34, 22, 18, 'bf8d58', n=11)
        for i in range(6): x = -10.5 + i * 4.2; s.box(x + 2.1 if i < 5 else x, 0, -.6, .9, 13, 2.2, d, STONE, top=.8); s.person(x, .4, .2, 9.4, mix(c, 'd9b07a', .5))
        s.box(0, 0, -.7, 2, 6, .6, DARK)
    folk(s, 14, 24, 6, z=24); [torch(s, q * 5, 14, 2) for q in (-1, 1)]

def terracotta():
    # As the First Emperor's craftsmen left it: painted ranks in earthen trenches, half of them already roofed with
    # logs, matting and soil, inside a rammed-earth bank with timber gate towers.
    s = fresh("Terracotta Army", 1.25, 36); r = s.rng; E = '9d8163'; T = '4a4f54'; R = '8e2f26'
    s.box(0, -4, 0, 108, 4.6, 78, '8f7557', PLASTER); robes = ['b23a2e', '3f7a4e', '6a3f86', '2f6fa0', 'c79a3a', '9c4b3b', 'a08163']
    for q in (-1, 1): s.box(0, .6, q * 36.5, 104, 5.2, 5, E, PLASTER, top=.8); s.box(q * 50, .6, 0, 5, 5.2, 70, E, PLASTER, top=.8)
    for i in range(1, 12): s.box(-48 + i * 8, .6, 0, 2.6, 4.2, 66, 'a48768', PLASTER, top=.8)
    for i in range(12):
        x = -44 + i * 8
        for j in range(17):
            z = 31 - j * 2.6
            if j in (6, 14) and i % 2:
                for q in (-1, 1): s.loft([(x + q * 1, 2.7, z - 1.8), (x + q, 2.8, z), (x + q, 2.9, z + 1.4), (x + q, 4.2, z + 2.3), (x + q, 4.1, z + 3)], [.5, .65, .6, .34, .26], r.choice(['6b4630', '3f322a', '8d6f52']), PLAIN, 6); [s.rod((x + q + a, .6, z + b), (x + q + a, 2.6, z + b), .16, '5f4a38', n=4) for a in (-.3, .3) for b in (-1.4, 1.2)]
                continue
            for q in (-1.3, 1.3): figure(s, x + q, .6, z, 3, r.choice(robes))
        for j in range(12 + (i % 3)): s.rod((x - 4.2, 5, -31 + j * 1.5 + r.uniform(-.1, .1)), (x + 4.2, 5, -31 + j * 1.5), .42, r.choice(['7a5636', '6b4a2e', '86613e']), WOOD, n=5)
    s.box(-6, 5.3, -27, 92, 1.5, 9, 'a58a55', THATCH, top=.96); s.box(-6, 6.6, -28.5, 90, 1.6, 6, '9a7a4c', PLASTER, top=.9)
    def pavilion(x, z, w, d, h):
        s.box(x, 0, z, w + 3, 2.4, d + 3, 'b9a27c', STONE, top=.94); s.box(x, 2.4, z, w * .8, h, d * .7, 'd8c7a2', PLASTER)
        [s.cyl(x + w * (u - .5) * .98, 2.4, z + q * d * .47, .42, h, R, WOOD, 7) for u in (0, .2, .4, .6, .8, 1) for q in (-1, 1)]; s.box(x, 2.4 + h, z, w * 1.06, .8, d * 1.04, R, WOOD); s.hip(x, 3.2 + h, z, w * 1.22, h * .85, d * 1.3, T, sweep=.14)
    pavilion(0, 50, 26, 11, 6); [pavilion(q * 47, 44, 9, 8, 9) for q in (-1, 1)]; [pavilion(q * 47, -42, 8, 7, 7) for q in (-1, 1)]
    steps(s, 0, 57, 8, 2.4, 4, 6, 'b9a27c'); s.gable(-30, 0, 49, 12, 3.4, 7, 'a8885a', THATCH); [s.cyl(-30 + a * 5, 0, 49 + b * 3, .25, 3.4, '6b4a2e', WOOD, 5) for a in (-1, 1) for b in (-1, 1)]
    for i in range(7): figure(s, -34 + i * 1.6, 0, 48 + (i % 2) * 2, 3, robes[i])
    s.lathe(30, 0, 50, [(4.4, 0), (4.2, 3), (2.6, 5.6), (1, 6.2), (1, 7.6)], 'a5673f', STONE, 12); s.box(30, 0, 54.2, 1.8, 2, .5, 'ff9a40', GLOW); folk(s, 16, 40, 6, z=59)

def prambanan():
    s = fresh("Prambanan", 1.25, 37); c = 'a39a8a'; d = '8b8274'
    s.box(0, -2, 0, 112, 3.4, 112, d, STONE, top=.99); wall(s, 0, 0, 110, 110, 3, 1.6, d, y=1, gate=8)
    def candi(x, z, w, h, y=1.4):
        s.box(x, y, z, w, h * .1, w, d, STONE, top=.94); s.box(x, y + h * .1, z, w * .62, h * .2, w * .62, c, STONE); [s.box(x + a * w * .32, y + h * .1, z + b * w * .32, w * (.3 if a == 0 else .18), h * .19, w * (.3 if b == 0 else .18), mix(c, 'a59b8c', .3), STONE) for a, b in ((0, 1), (0, -1), (1, 0), (-1, 0))]
        N = 6 if w > 12 else 3; M = 12 if w > 20 else (8 if w > 12 else 4)
        for i in range(N):
            f = i / N; q = w * .33 * (1 - f * .8); yy = y + h * (.3 + .6 * f); s.box(x, yy, z, q * 1.9, h * .6 / N, q * 1.9, mix(c, 'a59b8c', (i % 2) * .4), STONE, top=.86)
            for k in range(M): a = tau * (k + .5) / M; m = max(abs(sin(a)), abs(cos(a))); s.box(x + sin(a) / m * q * .92, yy + h * .02, z + cos(a) / m * q * .92, w * .07, h * .11, w * .07, c, STONE, top=.15)
        s.lathe(x, y + h * .88, z, [(w * .1, 0), (w * .12, h * .04), (w * .05, h * .1), (.02, h * .18)], c, STONE, 9); s.box(x, y + h * .1, z + w * .41, w * .1, h * .12, .3, DARK); steps(s, x, z + w * .5, w * .22, h * .1, w * .2, 6 if w > 12 else 2, c, y=y); [s.box(x + e * w * .49, y + h * .1, z, .5, h * .035, w, c, STONE) for e in (-1, 1)]
    candi(0, -16, 31, 52); candi(-34, -16, 21, 37); candi(34, -16, 21, 37); candi(0, 22, 15, 24); candi(-31, 22, 14, 23); candi(31, 22, 14, 23); candi(-17, 42, 6, 10); candi(17, 42, 6, 10)
    for i in range(15): q = -63 + i * 9; [candi(q, e * 63, 6.6, 12, 0) for e in (-1, 1) if e < 0 or abs(q) > 8]; [candi(e * 63, q, 6.6, 12, 0) for e in (-1, 1) if 0 < i < 14]
    folk(s, 14, 34, 5, y=1.4, z=34); [torch(s, q * 7, 53, 1.4) for q in (-1, 1)]

def bagan():
    s = fresh("Bagan", 1.4, 38); c = 'b5714a'; d = '9c5c3c'; r = s.rng
    def temple(x, z, w, h, gold=False, white=False, yaw=0):
        k = 'ece4d2' if white else mix(c, 'c98a5c', r.random()); t = G if gold else k
        with s.push(x, 0, z, yaw):
            s.box(0, -1, 0, w * 1.15, 1.6, w * 1.15, d, STONE); s.box(0, .6, 0, w, h * .26, w, k, FACADE); [s.box(a * w * .56, .6, b * w * .56, w * (.3 if a == 0 else .22), h * .2, w * (.3 if b == 0 else .22), k, STONE) for a, b in ((0, 1), (0, -1), (1, 0), (-1, 0))]
            [(s.box(a * w * .67, .6, b * w * .67, w * .12, h * .13, w * .12, DARK), s.gable(a * w * .57, h * .22, b * w * .57, w * .32, h * .08, w * .26, k, STONE, yaw=pi / 2 * abs(a))) for a, b in ((0, 1), (0, -1), (1, 0), (-1, 0))]
            y = h * .28
            for i in range(3): q = w * (.86 - i * .15); s.box(0, y, 0, q, h * .07, q, mix(k, 'd8a070', .2 * i), STONE); [s.lathe(a * q * .46, y + h * .07, b * q * .46, [(w * .035, 0), (w * .03, h * .02), (.02, h * .08)], k, STONE, 6) for a in (-1, 1) for b in (-1, 1)]; y += h * .07
            shikhara(s, 0, y, 0, w * .19, h * .36, t, 7)
    def zedi(x, z, R, k=c, code=STONE): [s.box(0 + x, i * R * .22, z, R * (3 - i * .45), R * .22, R * (3 - i * .45), k, STONE) for i in range(3)]; stupa(s, x, R * .66, z, R, k, code, 1.7, 16)
    temple(0, -6, 34, 52, True, True); temple(-41, 16, 21, 33); temple(42, 12, 22, 36, True); zedi(-38, -34, 9, G, METAL); temple(36, -36, 17, 27); temple(4, 40, 12, 19); zedi(-20, 44, 4.5); zedi(28, 44, 4.2, 'ece4d2', PLASTER)
    for x, z, w, h in ((-60, -10, 9, 14), (62, -14, 9, 15), (-60, 42, 9, 14), (60, 40, 10, 15), (-8, -48, 10, 16), (-60, -52, 8, 13), (60, -54, 9, 14), (-42, 58, 7, 11), (44, 60, 7, 11)): temple(x, z, w, h, yaw=r.uniform(-.2, .2))
    folk(s, 12, 24, 4, z=26); [torch(s, q * 8, 17) for q in (-1, 1)]

def tikal():
    s = fresh("Tikal", 1.35, 39); c = 'c3baa0'; d = 'a39a80'
    def pyr(x, z, w, h, yaw, n=9):
        with s.push(x, 0, z, yaw):
            for i in range(n): q = w * (1 - i / n * .62); s.box(0, h * i / n - (1 if i == 0 else 0), 0, q, h / n + (1 if i == 0 else 0), q * .92, mix(c, d, s.rng.random()), STONE, top=.965)
            s.loft([(0, .2, w * .52), (0, h, w * .2)], [(w * .13, .7), (w * .11, .7)], 'd3cbb3', STONE, 4); [s.box(0, h * (i + .5) / 26, w * (.53 - .33 * (i + .5) / 26), w * .22, .35, .5, d, STONE) for i in range(26)]
            t = w * .36; s.box(0, h, 0, t, h * .16, t * .72, c, STONE); s.box(0, h, t * .36, t * .22, h * .12, .5, DARK); s.box(0, h * 1.16, 0, t * 1.04, h * .07, t * .74, 'a5533c', STONE, top=.9)
            s.box(0, h * 1.22, -t * .15, t * .72, h * .2, t * .3, c, STONE, top=.8); s.box(0, h * 1.3, t * .02, t * .36, h * .09, .6, 'a5533c', STONE)
    pyr(-44, 4, 30, 38, pi / 2); pyr(44, 4, 32, 33, -pi / 2)
    for q in range(4): s.box(0, q * 3 - 1, -36, 74 - q * 9, 4, 34 - q * 6, mix(c, d, q % 2 * .5), STONE, top=.98)
    for x, w, h in ((-22, 13, 15), (0, 15, 19), (22, 13, 15)): 
        with s.push(x, 10.6, -38, k=1): s.box(0, 0, 0, w, 5, 11, c, STONE); s.box(0, 5, 0, w * 1.05, 2.4, 11, 'a5533c', STONE, top=.92); s.box(0, 7, -1, w * .7, h - 9, 3, c, STONE, top=.85); [s.box(q * w * .25, 0, 5.6, 1.6, 3.4, .3, DARK) for q in (-1, 0, 1)]
    steps(s, 0, -19, 34, 11, 13, 14, 'd3cbb3'); s.box(0, -1, 14, 52, 1.2, 46, 'c9c3a8', STONE)
    for i in range(9): s.box(-18 + i * 4.5, 0, -2, 1.7, 3.6, .7, c, STONE, top=.9); s.cyl(-18 + i * 4.5, 0, 1.6, 1, .9, d, STONE, 9)
    for q in range(3): s.box(0, q * 1.8 - 1, 48, 62 - q * 7, 2.8, 15 - q * 3, c, STONE); s.box(0, 4.4, 48, 44, 4, 7, d, FACADE)
    folk(s, 20, 20, 12, y=.2, z=16, col=('c9563c', 'e8dfca', '3f7f6a', 'd9a03a')); s.lathe(0, .2, 14, [(2.4, 0), (2, 1.4), (1, 1.2)], d, STONE, 10); s.lathe(0, 1.4, 14, [(1.2, 0), (1.3, 1), (.1, 4)], 'ff9d3c', GLOW, 7); [torch(s, q * 25, 16) for q in (-1, 1)]

def sagrada():
    s = fresh("Sagrada Família", 1.15, 40); c = 'd2bd97'; d = 'b9a27c'; r = s.rng
    s.box(0, -1, 0, 72, 2, 108, 'c9bfa8', STONE); s.box(0, 1, 0, 24, 40, 88, c, FACADE); s.gable(0, 41.6, 0, 24, 9, 88, d, TILE); [s.box(q * 17, 1, 0, 12, 26, 84, c, FACADE) for q in (-1, 1)]; s.box(0, 1, -10, 62, 38, 20, c, FACADE); s.gable(0, 39.6, -10, 20, 8, 62, d, TILE, yaw=pi / 2); s.lathe(0, 1, -44, [(17, 0), (17, 32), (13, 38), (.5, 48)], c, FACADE, 14)
    for q in (-1, 1):
        for i in range(10): z = -38 + i * 8.6; s.lathe(q * 23.4, 1, z, [(1.3, 0), (1.1, 28), (.2, 36)], d, STONE, 6); s.blob(q * 23.4, 37, z, 1, ('c9563c', '6f8f3a', 'd9a03a')[i % 3], PLASTER); windows(s, q * 23.2, 6, z + 4.3, 5, 17, 2, '4a6f8a', pi / 2 * q)
    def tower(x, z, R, h, tip):   # Pierced, tapering bells of stone.
        s.lathe(x, 1, z, [(R, 0), (R * 1.02, h * .3), (R * .92, h * .55), (R * .68, h * .78), (R * .36, h * .93), (R * .26, h)], c, STONE, 14)
        for k in range(9): f = .3 + k * .062; w = R * (1.02 - max(0, f - .3) * 1.05); [s.box(x + sin(a) * w * .97, 1 + h * f, z + cos(a) * w * .97, R * .17, h * .042, R * .2, '4d4030', STONE, yaw=a) for a in [tau * (j + k * .5) / 8 for j in range(8)]]
        s.lathe(x, 1 + h, z, [(R * .3, 0), (R * .44, h * .03), (R * .2, h * .06), (R * .36, h * .08), (.02, h * .12)], tip, PLASTER, 8); s.blob(x, 1 + h * 1.1, z, R * .2, 'f2ede0', PLASTER)
    for zz, yaw in ((46, 0), ):
        for i, x in enumerate((-15, -6, 6, 15)): tower(x, zz + 1, 4.6, 78 if i in (1, 2) else 68, ('c9563c', 'd9a03a')[i % 2])
    for q in (-1, 1): [tower(q * 33, z, 4, h, 'd9a03a') for z, h in ((-23, 62), (-14.5, 72), (-5.5, 72), (3, 62))]; s.gable(q * 32, 1, -10, 30, 34, 8, d, STONE, yaw=pi / 2); [s.arch(q * 36, 1, -10 + k * 9, 8, 15 - abs(k) * 3, 1.5, 'c4ad86', STONE, yaw=pi / 2) for k in (-1, 0, 1)]
    for x, z, R, h in ((0, -10, 8.4, 124), (0, -40, 7, 98), (-9, -1, 4.7, 96), (9, -1, 4.7, 96), (-9, -20, 4.7, 96), (9, -20, 4.7, 96)): s.lathe(x, 38, z, [(R, 0), (R * .86, (h - 38) * .4), (R * .5, (h - 38) * .8), (R * .22, h - 38)], mix(c, 'ffffff', .12), FACADE, 12); s.lathe(x, h, z, [(R * .3, 0), (R * .36, 2), (.05, 6)], G, METAL, 8)
    s.rod((0, 126, -10), (0, 138, -10), .9, 'f6f2e2', GLASS); [s.rod((-3.6, 133, -10), (3.6, 133, -10), .8, 'f6f2e2', GLASS), s.blob(0, 105, -40, 2.4, 'fff0c0', GLOW)]
    s.gable(0, 1, 52, 38, 26, 7, d, STONE); [s.arch(x, 1, 56, 10, h, 2, 'c4ad86', STONE) for x, h in ((-11, 14), (0, 21), (11, 14))]; [s.box(x, 1, 55, 5, 9, .5, '5a3a2a', WOOD) for x in (-11, 0, 11)]; s.lathe(0, 24, 50, [(4, 0), (4, .3)], '4a7aa0', GLASS, 16); steps(s, 0, 57, 36, 1, 4, 3, 'c9bfa8'); folk(s, 20, 28, 5, z=66)

def michel():
    s = fresh("Mont-Saint-Michel", 1.35, 41); c = 'd6cab0'; g = 'b5ad9a'; sl = '66717e'; r = s.rng
    s.rock(0, -4, -4, 92, 35, 78, '8f9668', n=22, rough=.1, rows=6)
    for i in range(30):   # The ramparts that ring the rock at the tide line.
        a = tau * i / 30; x, z = sin(a) * 53, cos(a) * 46; s.box(x, -3, z, 11.4, 10, 2, g, STONE, yaw=a); [s.box(x + cos(a) * q, 7, z - sin(a) * q, 1.4, 1.2, 2.1, g, STONE, yaw=a) for q in (-4, -1.3, 1.3, 4)]
        if i % 5 == 0: s.lathe(x, -3, z, [(4.4, 0), (4, 13), (4.6, 13.4), (4.6, 15)], g, STONE, 12); s.lathe(x, 12, z, [(4.8, 0), (.05, 7)], sl, TILE, 12)
    n = 0
    for R, y, m in ((45, 6, 26), (37.5, 13.5, 22), (30, 21, 15)):   # The village climbs in rings below the abbey.
        for i in range(m):
            a = -2.1 + 4.2 * (i + .5) / m; x, z = sin(a) * R * 1.02, cos(a) * R * .87 - 1; h = r.uniform(6, 8.5); w = r.uniform(4.6, 6)
            s.box(x, y - 6, z, w, h + 6, 6, r.choice(['cfc2a8', 'b9ab92', 'd9cdb4', 'a89a82']), FACADE, yaw=a); s.gable(x, y + h + .6, z, w, 4, 6, r.choice([sl, '5d5650', '6b4a3c']), TILE, yaw=a)
    for i in range(16): a = pi + r.uniform(-1, 1); q = r.uniform(26, 42); s.blob(sin(a) * q, 22 - q * .42, cos(a) * q * .87, r.uniform(2, 3.4), r.choice(['4a6a38', '587a42', '3f5c32']))
    s.box(0, 14, -4, 46, 15, 36, g, STONE, top=.93); s.box(-14, 14, -20, 34, 24, 13, c, FACADE); s.hip(-14, 38, -20, 34, 7, 13, sl); [s.box(-29 + i * 5, 12, -27, 1.5, 24, 2, g, STONE, top=.8) for i in range(7)]; [s.lathe(q * 23, 14, 14, [(3.4, 0), (3.2, 19), (3.6, 19.4), (.05, 26)], c, STONE, 10) for q in (-1, 1)]
    with s.push(0, 29, -4):
        s.box(0, 0, 0, 44, 17, 9, c, FACADE); s.gable(0, 17.8, 0, 9, 6, 44, sl, TILE, yaw=pi / 2); s.box(0, 0, 0, 44, 9, 17, c, FACADE); s.box(3, 0, 0, 9, 17, 27, c, FACADE); s.gable(3, 17.8, 0, 9, 6, 27, sl, TILE); s.lathe(22, 0, 0, [(8, 0), (8, 9), (4.6, 11), (4.6, 17), (.1, 23)], c, FACADE, 10)
        [s.lathe(6 + i * 5, 0, q * 9.6, [(1, 0), (.8, 11), (.02, 17)], c, STONE, 6) for i in range(5) for q in (-1, 1)]; windows(s, -10, 3, 8.7, 20, 5, 6)
        s.box(3, 17, 0, 10, 16, 10, c, STONE); [s.arch(3 + q * 2.4, 23, 5.1, 4, 7, .4, 'd3c8b0', STONE) for q in (-1, 1)]; [s.lathe(3 + a * 4.6, 33, b * 4.6, [(.9, 0), (.02, 7)], c, STONE, 6) for a in (-1, 1) for b in (-1, 1)]; s.lathe(3, 33, 0, [(5.4, 0), (3.4, 6), (.12, 34)], '5b6a70', METAL, 8); s.person(3, 66, 0, 4.4, G); [s.rod((3, 68, 0), (3 + q * 2, 70, 0), .3, G, METAL) for q in (-1, 1)]
    steps(s, 0, 20, 5, 13, 20, 16, 'c9bfa8', y=10); s.arch(0, -3, 47, 9, 12, 3, g, STONE); [s.lathe(q * 7, -3, 47, [(4, 0), (3.6, 14), (4.2, 14.4), (.05, 21)], g, STONE, 12) for q in (-1, 1)]
    s.box(0, -3, 64, 5, 3.6, 34, 'b0a58f', STONE); [s.box(0, -5, 52 + i * 6, 6.4, 2.8, 1.4, g, STONE) for i in range(6)]; folk(s, 10, 2, 13, y=.7, z=64)

def notre():
    s = fresh("Notre-Dame", 1.4, 42); c = 'ddd0b4'; d = 'c2b392'; sl = '65727c'
    s.box(0, -1, 0, 58, 1.8, 112, 'c9c0ab', STONE); s.box(0, .8, -8, 13, 32, 74, c, FACADE); s.gable(0, 34, -8, 13, 11, 74, sl, TILE); [s.box(q * 11, .8, -8, 10, 19, 74, c, FACADE) for q in (-1, 1)]; [s.box(q * 17.6, .8, -8, 6, 11, 72, c, FACADE) for q in (-1, 1)]
    s.box(0, .8, -12, 46, 32, 13, c, FACADE); s.gable(0, 34, -12, 13, 11, 46, sl, TILE, yaw=pi / 2)
    s.lathe(0, .8, -45, [(20, 0), (20, 11), (15, 12), (15, 19), (6.6, 20), (6.6, 32), (.2, 43)], c, FACADE, 18)
    for q in (-1, 1):
        s.lathe(q * 23.2, 17, -12, [(5, 0), (5, .5)], '43617f', GLASS, 20, sx=.1) if 0 else s.cyl(q * 23, 24, -12, .2, .2, c); [s.box(q * 23.2, 20, -12 + sin(tau * k / 12) * 3.6, .4, 1.5, 1.5, '4a5f9a' if k % 2 else '8a3f52', GLASS) for k in range(12)]
        for i in range(9):
            z = 23 - i * 7.6
            if -20 < z < -4: continue
            s.box(q * 22.4, .8, z, 2, 20, 1.6, d, STONE, top=.8); s.lathe(q * 22.4, 20.6, z, [(1, 0), (.02, 5)], d, STONE, 5); s.loft([(q * 22, 19, z), (q * 14, 27.6, z), (q * 6.6, 29, z)], [.55, .5, .5], d, STONE, 5); windows(s, q * 6.7, 21, z + 3.8, 5, 9, 2, '4a5f8a', pi / 2 * q); windows(s, q * 20.8, 3, z + 3.8, 5, 7, 2, '4a5f8a', pi / 2 * q)
    for i in range(9): a = pi + (i - 4) * .36; s.loft([(sin(a) * 23, 1, -45 + cos(a) * 23), (sin(a) * 23, 20, -45 + cos(a) * 23), (sin(a) * 14, 28, -45 + cos(a) * 14), (sin(a) * 6.6, 30, -45 + cos(a) * 6.6)], [.9, .6, .5, .5], d, STONE, 5)
    with s.push(0, .8, 33):   # The west front and its two towers.
        s.box(0, 0, 0, 43, 34, 13, c, STONE); s.box(0, 34, 0, 44, 1, 14, d, STONE)
        for q in (-1, 1):
            s.box(q * 14.4, 34, 0, 13.6, 27, 13, c, STONE); s.box(q * 14.4, 61, 0, 14.4, 1.4, 13.8, d, STONE); battlements(s, q * 14.4, 0, 13.6, 12.6, 62.4, c, 6, 1.4); [s.box(q * 14.4 + k * 2.7, 38, 6.6, 1.9, 17, .3, '6b5f4e', STONE) for k in (-1, 1)]; [s.box(q * 14.4 + 6.7 * e, 38, k * 2.7, .3, 17, 1.9, '6b5f4e', STONE) for k in (-1, 1) for e in (-1, 1)]
            [s.box(q * x, 0, 6.8, 2, 58 if x > 20 else 34, 2, d, STONE, top=.86) for x in (7.2, 21.4)]
        for x, h in ((-14, 12), (0, 14), (14, 12)): [s.arch(x, 0, 6.6 + k * .5, 11 - k * .8, h - k, .6, mix(c, d, k * .4), STONE) for k in range(3)]; s.box(x, 0, 6.6, 5.6, 8, .4, '6b3b28', WOOD)
        [s.person(-20 + i * 1.45, 15.4, 6.9, 3.6, d) for i in range(29)]; s.box(0, 14.8, 7, 42, .7, 1.4, d, STONE)
        [s.box(sin(tau * k / 16) * 4.4, 25.6 + cos(tau * k / 16) * 4.4, 6.7, 1.5, 1.5, .4, ('4a5f9a', '8a3f52', '5f8fb0')[k % 3], GLASS) for k in range(16)]; [s.box(sin(tau * k / 8) * 2, 25.6 + cos(tau * k / 8) * 2, 6.7, 1.2, 1.2, .4, '5f7fc0', GLASS) for k in range(8)]; [s.arch(q * 14, 20, 6.7, 9, 11, .4, d, STONE) for q in (-1, 1)]
    s.lathe(0, 44, -12, [(2, 0), (2, 9), (2.6, 9.6), (1.4, 12), (.05, 40)], sl, METAL, 8); [s.lathe(sin(a) * 2.6, 46, -12 + cos(a) * 2.6, [(.5, 0), (.02, 7)], sl, METAL, 5) for a in [tau * i / 8 for i in range(8)]]; s.blob(0, 84, -12, .7, G, METAL); folk(s, 24, 24, 7, z=50); [torch(s, q * 24, 42) for q in (-1, 1)]

def basil():
    s = fresh("Saint Basil's Cathedral", 1.75, 43); c = 'a84a36'; w = 'f1e8d8'; g = '4f7a55'
    s.box(0, -1, 0, 62, 3, 56, 'b9ab96', STONE, top=.98); s.box(0, 2, 0, 46, 7, 42, c, FACADE); [s.arch(-20 + i * 5, 2, z, 5, 6.4, 1.4, w, STONE) for i in range(9) for z in (21.4, -21.4)]; [s.arch(x, 2, -17.5 + i * 5, 5, 6.4, 1.4, w, STONE, yaw=pi / 2) for i in range(8) for x in (23.4, -23.4)]; s.hip(0, 9, 0, 48, 2.4, 44, g, TILE, ridge=.8)
    def onion(x, z, R, h, cols, twist, y=9):
        s.lathe(x, y - 2, z, [(R, 0), (R, h * .45), (R * 1.12, h * .47), (R * .8, h * .55), (R * .72, h)], c, FACADE, 8, smooth=False); [s.box(x + sin(a) * R * .9, y - 2 + h * .44, z + cos(a) * R * .9, R * .6, R * .5, .5, w, STONE, yaw=a, top=.3) for a in [tau * (i + .5) / 8 for i in range(8)]]; s.lathe(x, y - 2 + h * .96, z, [(R * .84, 0), (R * .84, h * .04)], w, STONE, 12)
        yy = y - 2 + h; O = R * 1.12; prof = [(.62, 0), (.9, .26), (1, .6), (.88, 1), (.56, 1.4), (.24, 1.72), (.05, 2.1)]; n = 16
        for i in range(n):   # Each gore of the dome turns as it climbs.
            path = []; rad = []
            for q, hh in prof: a = tau * i / n + twist * hh; path.append((x + sin(a) * O * q * .93, yy + hh * O, z + cos(a) * O * q * .93)); rad.append(max(.05, O * q * .235))
            s.loft(path, rad, cols[i % len(cols)], TILE, 5)
        s.lathe(x, yy, z, [(q * O * .93, hh * O) for q, hh in prof], cols[0], TILE, 14); s.rod((x, yy + O * 2, z), (x, yy + O * 2.9, z), .16, G, METAL); s.box(x, yy + O * 2.6, z, O * .5, .22, .2, G, METAL); s.blob(x, yy + O * 2.12, z, .4, G, METAL)
    onion(0, 16, 4.2, 19, ('c9402e', 'f1e8d8'), .9); onion(0, -16, 4.2, 20, ('3f6aa8', 'f1e8d8'), -.9); onion(-17, 0, 4.2, 21, ('4f8a4a', 'd9b04a'), .7); onion(17, 0, 4.2, 20, ('4f8a4a', 'c9402e'), -.7)
    onion(-13, 13, 3.1, 13, ('d9b04a', '4f8a4a'), 0); onion(13, 13, 3.1, 14, ('3f6aa8', 'e8dcc0'), .5); onion(-13, -13, 3.1, 13, ('c9402e', '4f8a4a'), -.5); onion(13, -13, 3.1, 14, ('d9b04a', 'c9402e'), .8)
    s.lathe(0, 7, 0, [(6.2, 0), (6.2, 18), (7, 18.6), (5.4, 21), (5.2, 27)], c, FACADE, 8, smooth=False); [s.box(sin(a) * 5.6, 24, cos(a) * 5.6, 3, 2.6, .6, w, STONE, yaw=a, top=.2) for a in [tau * (i + .5) / 8 for i in range(8)]]
    s.lathe(0, 33, 0, [(5.6, 0), (1.5, 15), (1.5, 17)], 'b85a42', TILE, 8, smooth=False); s.lathe(0, 50, 0, [(1.2, 0), (2, 1.2), (1.8, 2.6), (.1, 5)], G, METAL, 12); s.rod((0, 54, 0), (0, 59, 0), .2, G, METAL); s.box(0, 57, 0, 1.9, .25, .25, G, METAL)
    s.box(22, 2, -20, 6, 16, 6, c, FACADE); s.lathe(22, 18, -20, [(4.4, 0), (.1, 13)], g, TILE, 8, smooth=False); s.blob(22, 31.4, -20, .8, G, METAL); [(s.box(q * 15, 2, 25, 7, 5, 7, c, FACADE), s.lathe(q * 15, 7, 25, [(5.4, 0), (.1, 8)], g, TILE, 4, smooth=False)) for q in (-1, 1)]; [steps(s, q * 15, 28, 6, 2, 5, 5, 'c9bda6') for q in (-1, 1)]
    s.cyl(0, 0, 40, 6, 1.4, 'c9bda6', STONE, 20); folk(s, 26, 32, 6, z=40, col=('46657c', '8a3f38', '5a4a3c', 'e8dfca'))

def meenakshi():
    s = fresh("Meenakshi Temple", 1.2, 44); r = s.rng; cols = ('c9563c', '3f8f8a', 'd9a03a', '5f7fb5', 'c97a9a', '6f9f5a', 'ece0c4')
    s.box(0, -1, 0, 126, 1.5, 116, 'cdbb98', STONE); wall(s, 0, 0, 122, 112, 7, 2, 'c98a6a', gate=12); [s.box(-58 + i * 4, 1, z, 1.8, 6.2, .3, 'ece0c4', STONE) for i in range(30) for z in (57.2, -57.2) if abs(-58 + i * 4) > 7]
    def gate(x, z, w, h, yaw, n=9):
        with s.push(x, 0, z, yaw):
            s.box(0, 0, 0, w, h * .2, w * .62, 'b9a684', STONE, top=.97); s.box(0, 0, w * .31, w * .2, h * .15, .5, DARK); s.box(0, 0, -w * .31, w * .2, h * .15, .5, DARK)
            for i in range(n):
                f = i / n; q = w * (.92 - f * .5); y = h * (.2 + .66 * f); t = h * .66 / n; s.box(0, y, 0, q, t * .7, q * .6, cols[i % 7], STONE); s.box(0, y + t * .68, 0, q * 1.05, t * .32, q * .66, cols[(i + 3) % 7], PLASTER); m = max(5, 11 - i)
                for k in range(m): u = (-.5 + (k + .5) / m) * q; [figure(s, u, y + t * .02, e * q * .32, t * .8, r.choice(cols)) for e in (-1, 1)]
                for k in range(4): [figure(s, e * q * .52, y, (-.5 + (k + .5) / 4) * q * .56, t * .8, r.choice(cols)) for e in (-1, 1)]
            s.loft([(-w * .23, h * .89, 0), (w * .23, h * .89, 0)], [(w * .13, h * .06)] * 2, 'd9a03a', PLASTER, 12); [s.lathe(-w * .2 + k * w * .066, h * .94, 0, [(.7, 0), (.9, .8), (.05, 3)], G, METAL, 7) for k in range(7)]
    gate(0, 56, 25, 58, 0, 10); gate(0, -56, 25, 54, 0, 10); gate(61, 0, 24, 54, pi / 2, 10); gate(-61, 0, 24, 54, pi / 2, 10); gate(0, 26, 15, 30, 0, 7); gate(-8, -24, 14, 27, 0, 7); gate(34, 0, 14, 28, pi / 2, 7)
    s.box(4, 0, -4, 52, 7, 44, 'd8c8a4', STONE); [s.box(4, 7, -4 + q * 14, 48, 1.4, 8, 'c9b48c', PLASTER) for q in (-1, 0, 1)]; [shikhara(s, x, 8, z, 4.6, 12, G, 6) for x, z in ((14, -4), (-10, -4))]
    s.box(-36, 0, 22, 34, .9, 30, 'cdbb98', STONE); s.box(-36, .9, 22, 26, .15, 21, '4f8f8a', WATER); [s.box(-36 + a * 14.6, .9, 22 + b * 12.6, 1 if a else 30, .9, 1 if b else 26, 'dccdaa', STONE) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))]; s.colonnade(-36, .9, 22, 35, 31, 5, .5, 10, 2, 'c98a6a', 6); s.lathe(-36, .9, 22, [(1.5, 0), (.6, 1), (1.6, 3), (.1, 4.6)], G, METAL, 10)
    s.box(34, 0, -34, 36, 7, 28, 'd8c8a4', FACADE); s.colonnade(34, 0, -18, 34, 5, 7, .6, 10, 2, 'ece0c4', 6); folk(s, 32, 30, 7, z=66, col=cols); [torch(s, q * 9, 62) for q in (-1, 1)]

def vegas():
    s = fresh("Las Vegas Strip", 1.0, 45); r = s.rng; neon = ('ff4f8a', '4fd8ff', 'ffc93f', '8aff6a', 'c96aff', 'ff7a3a')
    s.box(0, -.4, 0, 17, .7, 172, '37393d', STONE); s.box(0, .3, 0, 2.4, .4, 172, '6f8f4a', LEAF); [s.box(q * 4.3, .32, -80 + i * 8, .3, .05, 3, 'f2efe0') for i in range(21) for q in (-1, 1)]; [s.box(q * 12, -.4, 0, 6, .9, 172, 'c9bfae', STONE) for q in (-1, 1)]
    def sign(x, y, z, w, h, k=None, yaw=0): s.box(x, y, z, w, h, .8, '2a2430', METAL, yaw=yaw); s.box(x, y + h * .1, z, w * .86, h * .8, 1.1, k or r.choice(neon), GLOW, yaw=yaw)
    def hotel(x, z, w, h, d, c, yaw=0):
        with s.push(x, 0, z, yaw): s.box(0, 0, 0, w, h, d, c, FACADE); s.box(0, h - 1.2, 0, w * 1.02, 1.2, d * 1.04, r.choice(neon), GLOW); s.box(0, h, 0, w * 1.03, .8, d * 1.05, 'cfc8b8', STONE); s.box(0, 0, d * .5 + 5, w * 1.1, 6, 12, mix(c, 'ffffff', .3), FACADE); s.box(0, 6, d * .5 + 11, w * .8, 1, .6, r.choice(neon), GLOW); sign(0, h * .72, d * .5 + .3, w * .4, h * .1)
    s.lathe(-42, 0, 62, [(27, 0), (.1, 34)], '23262b', GLASS, 4, smooth=False, yaw=pi / 4); s.blob(-42, 34.4, 62, 1.4, 'f4f8ff', GLOW); s.box(-17, 0, 62, 9, 5, 5, 'd9b77a', STONE); s.box(-16, 5, 62, 4, 6, 4, 'd9b77a', STONE, top=.8); s.box(-13.6, 7, 62, 1, 3, 3, 'c9a05a', STONE)   # Black pyramid and sphinx.
    hotel(40, 66, 34, 52, 13, 'c9a24e', -pi / 2); hotel(-46, 18, 30, 62, 13, 'd9ccb0', pi / 2)
    with s.push(-30, 0, 22, k=.42):   # The half-size iron tower.
        for a in (-1, 1): [s.loft([(a * 15, 0, b * 15), (a * 8, 22, b * 8), (a * 3, 60, b * 3), (0, 118, 0)], [2.2, 1.6, 1.1, .4], '6d5a48', METAL, 4) for b in (-1, 1)]
        s.box(0, 22, 0, 20, 2.4, 20, '7a6552', METAL); s.box(0, 58, 0, 9, 2, 9, '7a6552', METAL); s.blob(0, 118, 0, 1.8, 'ffd98a', GLOW); [s.box(0, 20 + 14 * i, 0, 15 - i * 2.2, .8, 15 - i * 2.2, 'ffd98a', GLOW) for i in range(6)]
    for i, (x, h) in enumerate(((31, 46), (36, 56), (42, 50), (48, 60), (54, 44), (45, 40))): s.box(x, 0, 24 + (i % 3) * 5, 6, h, 6, ('9fb0b5', 'b5685a', 'c9b48c', '7a94a5', 'a59a86', '8a9a8f')[i], FACADE); s.box(x, h, 24 + (i % 3) * 5, 3.6, h * .12, 3.6, 'd9d3c4', STONE, top=.3)   # Skyline of New York.
    s.box(28, 0, 40, 5, 4, 5, 'c9bfae', STONE); s.person(28, 4, 40, 11, '7fb09a')
    for q in (-1, 0, 1):   # Three curved wings.
        with s.push(-46, 0, -34, yaw=q * tau / 3 + pi / 2): s.box(0, 0, 13, 11, 66, 26, 'c98a4a', FACADE); s.box(0, 65, 13, 11.6, 1, 26.6, 'ffc93f', GLOW); s.box(0, 66, 13, 11.8, .8, 26.8, 'c98a4a', STONE)
    hotel(44, -20, 34, 58, 14, 'ece4d2', -pi / 2); hotel(42, -62, 30, 48, 13, 'a5553f', -pi / 2)
    s.lathe(-40, 0, -70, [(9, 0), (4, 14), (3, 60), (3, 74), (11, 82), (12, 86), (9, 91), (3, 93), (1.4, 97), (.1, 124)], 'dfe3e6', STONE, 16); s.lathe(-40, 84, -70, [(12.4, 0), (12.4, 1.6)], 'ff4f8a', GLOW, 16); s.blob(-40, 124, -70, 1, 'ff5a40', GLOW)
    with s.push(27, 0, -44, pi / 2):   # Observation wheel.
        for i in range(24): a = tau * i / 24; b = a + tau / 24; [s.rod((sin(a) * 21, 25 + cos(a) * 21, q), (sin(b) * 21, 25 + cos(b) * 21, q), .42, 'e8ecef', METAL, n=4) for q in (-1, 1)]; s.blob(sin(a) * 22.6, 25 + cos(a) * 22.6, 0, 1.25, neon[i % 6], GLOW)
        [s.rod((0, 25, 0), (sin(tau * i / 12) * 21, 25 + cos(tau * i / 12) * 21, 0), .12, 'cfd5d8', METAL, n=3) for i in range(12)]; [s.rod((q * 9, 0, e * 4), (0, 25, e * 1.6), .7, 'e8ecef', METAL) for q in (-1, 1) for e in (-1, 1)]
    for i in range(14): z = -78 + i * 12; [(s.cyl(q * 13.5, 0, z, .3, 6.4, '7d6342', WOOD, 5), s.blob(q * 13.5, 6.8, z, 2.1, '5c8a3b', LEAF, sy=.45)) for q in (-1, 1)]; sign((-1) ** i * 17, 2 + r.random() * 5, z + 5, 4.5, r.uniform(5, 11), None, pi / 2)
    for i in range(22): q = r.choice((-1, 1)); z = r.uniform(-82, 82); s.box(q * r.choice((2.8, 6)), .4, z, 1.8, 1.3, 4, r.choice(('c9402e', 'e8e4da', '2f4f7a', 'd9b04a', '3a3a3e')), METAL); s.box(q * 2.8, .5, z, .01, .01, .01, 'ffffff')
    s.box(0, .4, 80, .6, 7, .6, 'cfd5d8', METAL); s.lathe(0, 7, 80, [(.1, -3.4), (4.4, 0), (.1, 3.4)], 'f6f0dc', GLOW, 4, smooth=False, sz=.2); s.blob(0, 11.6, 80, 1, 'ff5a40', GLOW); folk(s, 26, 1.5, 78, y=.5); [s.person(q * 12, .5, r.uniform(-80, 80), 1.9, r.choice(neon)) for i in range(20) for q in (-1, 1)]

def opera():
    s = fresh("Sydney Opera House", 1.25, 46); w = 'f5f1e6'; g = '3c4d58'; p = 'b98f7a'
    s.box(0, -5, 0, 92, 9.6, 118, p, STONE, top=.985); s.box(0, 4.6, 8, 84, 2.4, 88, 'c49c86', STONE); steps(s, 0, 48, 66, 7, 18, 16, 'c9a48e'); [s.box(q * 45.6, .5, 0, .5, 2.4, 108, g, GLASS) for q in (-1, 1)]; s.box(0, .5, -58.6, 84, 2.6, .5, g, GLASS)
    def shell(z, W, H, L, face=1):
        """Two spherical leaves that meet along a ridge, with a glass wall across the mouth."""
        n = 9; m = 7
        for q in (-1, 1):
            v = []
            for i in range(n + 1):
                u = i / n; zc = L * (1 - u) ** 1.15 - L * .5; top = H * (1 - u ** 1.9) ** .62 if u < 1 else 0
                wide = W * .5 * (1 - u ** 2.4) ** .6 if u < 1 else 0
                for j in range(m + 1): t = j / m; v.append((q * wide * (1 - (1 - t) ** 1.9), 7 + top * (1 - t) ** .92, (z + face * (zc + (1 - t) * L * .42 * (1 - u)))))
            f = [(i * (m + 1) + j, i * (m + 1) + j + 1, (i + 1) * (m + 1) + j + 1, (i + 1) * (m + 1) + j) for i in range(n) for j in range(m)]; s.sheet(v, f, w, TILE, (q * .7, .7, 0))
            s.loft([v[j] for j in range(m + 1)], [.55] * (m + 1), 'd9d3c4', STONE, 5)
        [s.box(q * W * .5 * .72 * (k + .5) / 4, 7, z + face * (L * .5 + .4 + L * .1 * (1 - k / 4)), W * .085, H * (.62 - .155 * k), .4, g, GLASS) for k in range(4) for q in (-1, 1)]
    for x, k, yaw in ((-20, 1, .09), (21, .84, -.09)):
        with s.push(x, 0, 0, yaw):
            shell(-34 * k, 31 * k, 28 * k, 32 * k, -1); shell(-14 * k, 38 * k, 41 * k, 36 * k, -1); shell(8 * k, 34 * k, 33 * k, 30 * k, -1); shell(28 * k, 27 * k, 21 * k, 26 * k, 1)
    with s.push(-35, 0, 44, .3): shell(5, 13, 12, 14, 1); shell(-6, 12, 9, 12, -1)
    folk(s, 34, 36, 8, y=4.6, z=54); folk(s, 14, 36, 2, y=4.6, z=-55); [s.lathe(q * 44, 4.6, -50 + i * 14, [(.18, 0), (.18, 3), (.6, 3.2), (.1, 4)], 'fff0c8', GLOW, 6) for i in range(8) for q in (-1, 1)]

def artemis():
    s = fresh("Temple of Artemis", 1.25, 47); c = 'ece2cc'
    s.box(0, -1, 0, 118, 1.6, 78, 'd9cdb2', STONE); [s.box(0, .6 + i * .9, 0, 104 - i * 3, .9, 62 - i * 3, c, STONE) for i in range(5)]
    for a, b, n, m in ((46, 25, 21, 9), (40, 19, 18, 7)):
        for i in range(n): x = -a + 2 * a * i / (n - 1); [s.column(x, 5.1, q * b, 1.15, 17.4, c, 9) for q in (-1, 1)]
        for i in range(1, m - 1): z = -b + 2 * b * i / (m - 1); [s.column(q * a, 5.1, z, 1.15, 17.4, c, 9) for q in (-1, 1)]
    for z in (-12, -4, 4, 12): [s.column(x, 5.1, z, 1.15, 17.4, c, 9) for x in (28, 34)]
    for i in range(9): [s.cyl(q * 46, 5.1, -25 + i * 6.25, 1.5, 3.6, 'd3b98c', STONE, 10) for q in (-1, 1)]
    s.box(-6, 5.1, 0, 62, 17.4, 25, 'e3d6ba', FACADE); s.box(0, 22.4, 0, 97, 3.4, 55, c, STONE); s.box(0, 23.4, 0, 97.6, 1.2, 55.6, '4a6f9a', PLASTER); s.gable(0, 26.6, 0, 55, 10, 97, 'b8674a', TILE, yaw=pi / 2, over=.05)
    for q in (-1, 1): s.sheet([(q * 50, 26.2, -26), (q * 50, 26.2, 26), (q * 50, 35.4, 0)], [(0, 1, 2)], '9a3f34', PLASTER, (q, 0, 0)); [s.person(q * 50.4, 26.2, z, 7 - abs(z) * .24, 'f1ece0') for z in (-17, -11, -5, 0, 5, 11, 17)]; [s.lathe(q * 50, y, z, [(.8, 0), (1.6, 1.6), (.1, 3.6)], G, METAL, 7) for y, z in ((26.6, 28), (26.6, -28), (36.6, 0))]
    s.box(69, 0, 0, 14, 3, 26, c, STONE); s.box(69, 3, 0, 9, 1.2, 20, c, STONE); s.lathe(69, 4.2, 0, [(2.4, 0), (2.6, .8), (.1, 5)], 'ff9d3c', GLOW, 8); wall(s, 69, 0, 24, 40, 2.6, 1, 'd9cdb2')
    s.box(44, 5, 0, 5, 3, 5, G, METAL); s.lathe(44, 8, 0, [(1.7, 0), (1.3, 5), (1.8, 7), (1.2, 9), (1, 11.6), (.1, 12)], G, METAL, 10); folk(s, 26, 50, 5, z=37); [torch(s, 58, q * 14) for q in (-1, 1)]

def zeus():
    s = fresh("Statue of Zeus", 1.6, 48); c = 'e6dac0'; roof = 'b8674a'; iv = 'f3e6c8'
    [s.box(0, i * .9 - (2 if i == 0 else 0), 0, 42 - i * 2, .9 + (2 if i == 0 else 0), 74 - i * 2, c, STONE) for i in range(3)]
    for i in range(13): z = -32 + i * 64 / 12; [s.column(q * 16.4, 2.7, z, 1.15, 12.6, c, 10) for q in (-1, 1)]
    for i in range(1, 5): x = -16.4 + i * 32.8 / 5; [s.column(x, 2.7, q * 32, 1.15, 12.6, c, 10) for q in (-1, 1)]
    s.box(0, 2.7, -27, 23, 12.6, 1.5, 'd9cdb0', STONE); [s.box(q * 11, 2.7, -7, 1.5, 12.6, 40, 'd9cdb0', STONE) for q in (-1, 1)]
    for q in (-1, 1): s.box(q * 14, 15.2, 0, 8, 2.8, 68, c, STONE); s.box(0, 15.2, q * 31, 36, 2.8, 6, c, STONE); s.sheet([(-17.5, 18, q * 34.2), (17.5, 18, q * 34.2), (0, 24.6, q * 34.2)], [(0, 1, 2)], '9a4f40', PLASTER, (0, 0, q)); [s.person(x, 18, q * 34.5, 5.6 - abs(x) * .26, 'f1ece0') for x in (-13, -8.6, -4.3, 0, 4.3, 8.6, 13)]
    s.gable(0, 18.6, -26, 36, 7, 17, roof, TILE, over=.05); s.gable(0, 18.6, 28.5, 36, 7, 12, roof, TILE, over=.05)   # The roof stands open so that the god can be seen.
    for q in (-1, 1): s.sheet([(q * 19, 17.8, -18), (q * 19, 17.8, 23), (q * 10.4, 21.4, 23), (q * 10.4, 21.4, -18)], [(0, 1, 2, 3)], roof, TILE, (q * .3, .9, 0)); s.box(q * 10.4, 18, 2.4, 1, 3.2, 41, OAK, WOOD)
    with s.push(0, 2.7, -10):
        s.box(0, 0, 0, 13, 2.4, 14, '3f3a44', STONE); s.box(0, 2.4, -3, 10, 9.4, 6, '6b3f24', WOOD); s.box(0, 11, -5.4, 10.6, 11, 1.2, G, METAL, top=.9); [s.lathe(q * 5, 22, -5.4, [(.9, 0), (1.1, 1), (.1, 2.4)], G, METAL, 8) for q in (-1, 1)]
        for q in (-1, 1): s.loft([(q * 2.2, 11.6, -1), (q * 2.6, 11.4, 4.4)], [(1.9, 1.7), (1.6, 1.4)], G, METAL, 9); s.loft([(q * 2.6, 11.4, 4.6), (q * 2.7, 7, 5), (q * 2.7, 2.8, 5.2)], [1.4, 1.1, .8], G, METAL, 9); s.box(q * 2.7, 2.4, 6, 1.6, .8, 2.8, iv, PLASTER)
        s.lathe(0, 11, -2, [(3.6, 0), (3, 2.4), (3.5, 6), (3.7, 8.2), (1.6, 9.8), (1.1, 10.8)], iv, PLASTER, 14, sz=.72); s.loft([(-3.4, 19, -2), (-1, 15, 1.6), (3.4, 12, .6)], [1, 1.1, 1.3], G, METAL, 8)
        s.lathe(0, 21.4, -1.8, [(1, 0), (1.7, 1), (1.8, 2.6), (1.4, 3.8), (.1, 4.4)], iv, PLASTER, 12); s.lathe(0, 20.8, -1, [(.3, 0), (1.3, 1.6), (1.5, 2.2)], '8a5a2c', PLASTER, 9); s.lathe(0, 23.8, -1.8, [(1.95, 0), (2.1, .5), (1.7, .9)], '5f8a3a', LEAF, 12); s.blob(0, 25, -2.2, 1.7, '8a5a2c', PLASTER, sy=.5)
        s.loft([(3.4, 19, -2), (5.4, 15.4, 0), (6.2, 15, 4)], [1.1, .9, .7], iv, PLASTER, 8); s.person(6.2, 15.4, 4.4, 4.6, G); s.loft([(-3.4, 19, -2), (-6, 16.6, 0), (-6.6, 19, 3)], [1.1, .9, .7], iv, PLASTER, 8); s.rod((-6.8, 2.4, 3.4), (-6.8, 24, 3.4), .26, G, METAL); s.lathe(-6.8, 24, 3.4, [(.3, 0), (1.2, 1.4), (.1, 1.9)], G, METAL, 7)
        s.box(0, -.1, 13, 13, .16, 9, '2f4f58', WATER)
    steps(s, 0, 37, 12, 2.7, 7, 6, c); s.lathe(25, 0, 40, [(6, 0), (4.6, 2.6), (3, 5)], 'a89b84', STONE, 14); s.lathe(25, 5, 40, [(1.6, 0), (1.8, .8), (.1, 4)], 'ff9d3c', GLOW, 8)
    for i in range(6): s.temple(-46, 0, -34 + i * 10.6, 7, 9, 6, c, roof, 2, 4, 2, yaw=pi / 2)
    s.box(46, -1, 4, 22, 1.4, 58, 'd9cdb0', STONE); s.colonnade(46, .4, 4, 20, 54, 6.4, .5, 5, 13, c, 7); s.hip(46, 7.4, 4, 23, 3, 58, roof); folk(s, 22, 24, 6, z=46); [torch(s, q * 9, 40) for q in (-1, 1)]

def mausoleum():
    s = fresh("Mausoleum at Halicarnassus", 1.45, 49); c = 'ece3d0'; d = 'cfc3a8'
    s.box(0, -1, 0, 106, 2, 92, 'cbbfa3', STONE); wall(s, 0, 0, 104, 90, 5, 1.4, d, gate=14); s.temple(0, 0, 45, 11, 15, 8, c, 'b8674a', 4, 4, 2)
    for i, (w, dd, h) in enumerate(((42, 36, 8), (38, 32, 7), (34, 28, 6))): y = (0, 8, 15)[i]; s.box(0, y, 0, w, h, dd, mix(c, d, i % 2 * .4), STONE); s.box(0, y + h - 1, 0, w * 1.02, 1, dd * 1.02, c, STONE); [s.person(-w / 2 + 2 + k * (w - 4) / 11, y + h, e * (dd / 2 - .9), 3.6, 'f4efe2') for k in range(12) for e in (-1, 1)]; [s.person(e * (w / 2 - .9), y + h, -dd / 2 + 3 + k * (dd - 6) / 8, 3.6, 'f4efe2') for k in range(9) for e in (-1, 1)]
    s.box(0, 21, 0, 20, 12, 15, d, STONE)
    for i in range(11): [s.column(-14 + i * 2.8, 21, e * 11.6, .75, 12, c, 9) for e in (-1, 1)]
    for i in range(1, 8): [s.column(e * 14, 21, -11.6 + i * 2.9, .75, 12, c, 9) for e in (-1, 1)]
    s.box(0, 33, 0, 31, 2.6, 26, c, STONE); s.box(0, 33.9, 0, 31.4, .8, 26.4, '4a6f9a', PLASTER)
    for i in range(24): f = i / 24; s.box(0, 35.6 + i * .56, 0, 29 * (1 - f * .8), .56, 24 * (1 - f * .78), mix(c, d, i % 2 * .4), STONE)
    s.box(0, 49, 0, 6, 2, 5, c, STONE)
    with s.push(0, 51, 0):   # King Mausolus and Artemisia in a chariot of four.
        for q in (-1.9, -.65, .65, 1.9): s.loft([(q, 2, .4), (q, 2.1, 1.7), (q, 2.1, 3), (q, 3.4, 3.7), (q, 3.4, 4.5)], [.42, .55, .5, .3, .2], G, METAL, 6); [s.rod((q, 0, z), (q, 2, z), .14, G, METAL, n=4) for z in (.6, 3)]
        s.box(0, .8, -1.8, 3.6, 1.6, 2, G, METAL); [s.lathe(q * 2, 1, -1.8, [(1, -.1), (1, .1)], G, METAL, 9) for q in (-1, 1)]; [s.person(q * .8, 1.4, -1.8, 4, G) for q in (-1, 1)]
    for q in (-1, 1): s.box(q * 25, 0, 21, 5, 2.4, 7, d, STONE); s.loft([(q * 25, 4, 18.6), (q * 25, 4.2, 21), (q * 25, 5.2, 23), (q * 25, 6, 24)], [1.1, 1.3, 1.5, .8], 'e0d2ae', STONE, 8); [s.rod((q * 25 + a, 2.4, z), (q * 25 + a, 4, z), .4, 'e0d2ae', STONE) for a in (-.8, .8) for z in (19, 23)]
    folk(s, 22, 40, 8, z=32); [torch(s, q * 9, 38) for q in (-1, 1)]

def alhambra():
    s = fresh("Alhambra", 1.25, 50); c = 'c98a62'; d = 'b5744f'; roof = 'b5694a'; w = 'ecdcc0'
    s.box(0, -8, 0, 124, 9, 64, d, STONE, top=.985); wall(s, 0, 0, 122, 62, 9, 2, c, y=.5, gate=8); battlements(s, 0, 0, 122, 62, 9.5, c, 30, 1.4)
    def tower(x, z, a, h, tile=False): s.box(x, -6, z, a, h + 6, a, c, FACADE, top=.985); battlements(s, x, z, a - .8, a - .8, h, c, 5, 1.5) if not tile else s.hip(x, h, z, a, 4, a, roof); windows(s, x, h * .72, z + a / 2 + .05, a * .6, 3.4, 3, DARK, lit=PLAIN)
    for x, z, a, h, t in ((-55, 24, 12, 24, 0), (-55, -24, 13, 28, 0), (-36, 30, 11, 21, 0), (-30, -30, 10, 20, 0), (2, -30, 17, 33, 0), (28, -30, 10, 20, 1), (58, -26, 11, 22, 1), (58, 26, 11, 20, 0), (24, 31, 10, 18, 0)): tower(x, z, a, h, t)
    for x, z, a, b in ((2, -4, 26, 38), (36, -4, 32, 22)):   # Courts of the Myrtles and of the Lions.
        for q in (-1, 1): s.box(x + q * a / 2, 1, z, 6, 9, b + 6, w, FACADE); s.gable(x + q * a / 2, 10.6, z, 7, 2.6, b + 6, roof, TILE); s.box(x, 1, z + q * b / 2, a, 9, 6, w, FACADE); s.gable(x, 10.6, z + q * b / 2, 7, 2.6, a + 6, roof, TILE, yaw=pi / 2); arcade(s, x, 1, z + q * (b / 2 - 3.4), a - 7, 7, 7, w); arcade(s, x + q * (a / 2 - 3.4), 1, z, b - 7, 7, 8, w, pi / 2)
    s.box(2, .8, -4, 7, .6, 26, 'e8dcc6', STONE); s.box(2, 1.4, -4, 5.6, .1, 24.6, '4f9a98', WATER); [s.box(2 + q * 5, 1, -4, 1.4, 1.2, 25, '3f6a38', LEAF) for q in (-1, 1)]
    s.lathe(36, 1, -4, [(.8, 0), (.8, 1.4), (2.6, 2), (2.7, 2.4), (.1, 2.2)], 'f4efe2', STONE, 14); [s.box(36 + sin(a) * 2.2, 1, -4 + cos(a) * 2.2, .7, 1.2, 1.4, 'f4efe2', STONE, yaw=a) for a in [tau * i / 12 for i in range(12)]]; [s.box(36, 1.02, -4, a, .08, b, '4f9a98', WATER) for a, b in ((20, .7), (.7, 12))]
    # The Mexuar, its oratory and a garden court with a long pool.
    s.box(-26, 1, -10, 24, 9, 16, w, FACADE); s.hip(-26, 10, -10, 25, 3.4, 17, roof); s.box(-26, 1, 14, 24, 7, 9, w, FACADE); s.gable(-26, 8, 14, 9, 2.4, 25, roof, TILE, yaw=pi / 2); arcade(s, -26, 1, 9, 22, 6, 7, w)
    s.box(-26, .8, 3, 16, .5, 3, '4f9a98', WATER); [s.box(-26 + q * 6, .8, 3 + p * 3.4, 9, 1.2, 1.2, '3f6a38', LEAF) for q in (-1, 1) for p in (-1, 1)]; [s.tree(-40, .4, z, 8, 'cypress') for z in (-14, -6, 2, 10, 18)]
    for i in range(10): x = 14 + i * 4.6; s.tree(x, .4, 22, 9, 'cypress'); s.box(x, .5, 26, 3, 1.3, 1.2, '4a7038', LEAF)
    s.box(36, .5, 18, 34, .3, 3, '4f9a98', WATER); [s.lathe(24 + i * 6, .8, 18, [(.1, 0), (.24, 1), (.05, 2)], 'dff2f4', WATER, 5) for i in range(5)]; s.rod((-55, 28, -24), (-55, 37, -24), .2, OAK, WOOD); s.sheet([(-55, 36.6, -24), (-50, 36, -23), (-50, 33.4, -23), (-55, 34, -24)], [(0, 1, 2, 3)], 'b5402e', PLAIN, (0, 0, 1)); folk(s, 16, 40, 3, y=.6, z=24); [torch(s, q * 6, 33, -1) for q in (-1, 1)]

def himeji():
    s = fresh("Himeji Castle", 1.35, 51); w = 'f4f1e8'; t = '7d848a'; st = 'a8a08e'
    def keep(x, z, a, b, y, tiers, h=5.4, base=9):
        s.box(x, y - 5, z, a * 1.36, base + 5, b * 1.4, st, ROCK, top=.8); yy = y + base
        for i in range(tiers):
            f = 1 - i * .155; aa = a * f; bb = b * f; s.box(x, yy, z, aa, h, bb, w, PLASTER); s.box(x, yy, z, aa * 1.005, h * .1, bb * 1.005, '4a4038', WOOD); [(s.box(x + u * aa * .3, yy + h * .45, z, aa * .1, h * .22, bb * 1.01, '3b3530', WOOD), s.box(x, yy + h * .45, z + u * bb * .28, aa * 1.01, h * .22, bb * .1, '3b3530', WOOD)) for u in (-1, 0, 1)]; s.hip(x, yy + h * .92, z, aa * 1.26, h * .55, bb * 1.3, t, TILE, ridge=.72, sweep=.2)
            if i in (1, 2) and tiers > 3: [s.gable(x, yy + h * 1.02, z + q * bb * .44, aa * .5, h * .72, bb * .3, t, TILE, over=.16) for q in (-1, 1)]; [s.sheet([(x - aa * .24, yy + h * 1.0, z + q * bb * .605), (x + aa * .24, yy + h, z + q * bb * .605), (x, yy + h * 1.62, z + q * bb * .605)], [(0, 1, 2)], w, PLASTER, (0, 0, q)) for q in (-1, 1)]
            yy += h * 1.2
        f = 1 - (tiers - 1) * .155; s.gable(x, yy + h * .1, z, b * f * .72, h * .8, a * f * .95, t, TILE, yaw=pi / 2, over=.2); [s.loft([(x + q * a * f * .48, yy + h * .8, z), (x + q * a * f * .52, yy + h * 1.2, z), (x + q * a * f * .46, yy + h * 1.55, z)], [.5, .4, .1], G, METAL, 5) for q in (-1, 1)]
    s.box(0, -4, -4, 98, 8, 80, st, ROCK, top=.95); s.box(0, 3, -10, 66, 7, 50, st, ROCK, top=.93)
    keep(0, -14, 26, 20, 9, 5, 5.6, 9); keep(-25, -6, 12, 10, 9, 3, 4, 5); keep(-24, -28, 12, 10, 9, 3, 4, 5); keep(22, -30, 11, 10, 9, 2, 4, 5)
    for x, z, a, b in ((-25, -17, 5, 14), (-12, -30, 16, 5)): s.box(x, 9, z, a, 9, b, w, FACADE); s.hip(x, 18, z, a * 1.5, 2.4, b * 1.1, t, sweep=.15)
    def run(x, z, l, yaw, y=3.8):
        with s.push(x, y, z, yaw): s.box(0, 0, 0, l, 3.4, 1, w, PLASTER); s.gable(0, 3.6, 0, 2.2, 1, l, t, TILE, yaw=pi / 2); [s.box(-l / 2 + (i + .5) * 3, 1.4, 0, .6, .8, 1.1, DARK) for i in range(int(l / 3))]
    for x, z, l, a in ((0, 34, 92, 0), (0, -42, 92, 0), (-46, -4, 76, pi / 2), (46, -4, 76, pi / 2)): run(x, z, l, a)
    run(-8, 14, 50, .12, 9); run(24, 4, 24, pi / 2, 9); [keep(x, z, 9, 8, 3.6, 2, 3.8, 1) for x, z in ((-43, 31), (43, 31), (-43, -39), (43, -39))]
    s.box(0, 3.8, 34, 11, 5, 5, '5a4a3a', WOOD); s.box(0, 8.6, 34, 15, 4, 6, w, FACADE); s.hip(0, 12.4, 34, 19, 3.4, 9, t, sweep=.18); steps(s, 0, 37, 8, 3.8, 12, 9, 'b9b1a0')
    for i in range(24): x = s.rng.uniform(-40, 40); z = s.rng.uniform(18, 29); s.cyl(x, 3.4, z, .3, 3, '4f3a2e', WOOD, 5); s.blob(x, 7.4, z, 2.3, s.rng.choice(('f2c4d2', 'eab0c4', 'f7dbe4')))
    folk(s, 14, 6, 6, z=52, y=0, col=('46657c', '8a3f38', 'e8dfca'))

def pisa():
    s = fresh("Leaning Tower of Pisa", 1.35, 52); c = 'f0ebde'; d = 'd6cdb8'; lead = '8f9a9c'
    s.box(0, -.6, 4, 122, 1, 30, 'd9d0bb', STONE)
    with s.push(44, 0, -8, roll=-.085):
        s.cyl(0, -2, 0, 8.6, 3, d, STONE, 24); s.cyl(0, 1, 0, 6, 47, d, STONE, 20)
        s.cyl(0, 1, 0, 7.2, 9, c, STONE, 24); [s.box(sin(a) * 7.3, 1, cos(a) * 7.3, .7, 8.4, .6, d, STONE, yaw=a) for a in [tau * i / 15 for i in range(15)]]
        for i in range(7):
            y = 10 + i * 5.4; s.cyl(0, y, 0, 8.3, .7, c, STONE, 26)
            if i < 6: [s.cyl(sin(a) * 7.6, y + .7, cos(a) * 7.6, .3, 3.6, WHITE, STONE, 5) for a in [tau * k / 26 for k in range(26)]]; s.lathe(0, y + 4.2, 0, [(7, 0), (8, .3), (8, 1.2), (7, 1.2)], c, STONE, 26)
        s.cyl(0, 43, 0, 5.8, 7.4, c, STONE, 18); [s.arch(sin(a) * 5.7, 43.6, cos(a) * 5.7, 3.4, 6, .5, WHITE, STONE, yaw=a) for a in [tau * k / 8 for k in range(8)]]; s.lathe(0, 50.4, 0, [(6.1, 0), (6.1, .8), (5.4, .8)], c, STONE, 18); s.rod((0, 50, 0), (0, 57, 0), .14, OAK, WOOD); s.sheet([(0, 57, 0), (3.6, 56.6, 0), (3.6, 54.8, 0), (0, 55, 0)], [(0, 1, 2, 3)], 'b5402e', PLAIN, (0, 0, 1))
    with s.push(2, 0, -6, -pi / 2):   # The cathedral, striped in grey and white.
        s.box(0, 0, 0, 14, 25, 72, c, FACADE); s.gable(0, 26, 0, 14, 6, 72, lead, TILE); [s.box(q * 12, 0, 0, 11, 14, 70, c, FACADE) for q in (-1, 1)]; [s.box(0, 2 + i * 3, 0, 35.2, .5, 70.4, 'a5adab', STONE) for i in range(4)]; s.box(0, 0, -10, 58, 20, 15, c, FACADE); s.gable(0, 21, -10, 15, 5, 58, lead, TILE, yaw=pi / 2); s.lathe(0, 0, -36, [(7, 0), (7, 18), (.2, 23)], c, FACADE, 14)
        s.lathe(0, 24, -10, [(8.6, 0), (8.6, 5), (8, 5.4)], c, STONE, 20); s.dome(0, 29.4, -10, 8.2, 10, lead, METAL, 20, 7, tip=1); s.blob(0, 41, -10, .8, G, METAL)
        for k, (hw, y) in enumerate(((16.6, 0), (16.6, 11), (12, 16.4), (7, 21.8), (7, 26.4))): n = int(hw * .9); arcade(s, 0, y, 36.4, hw * 2, 11 if k == 0 else 5, 7 if k == 0 else n, WHITE, t=1)
        [s.box(x, 0, 36.2, 3, 7, .6, '6b4a30', METAL) for x in (-9.5, 0, 9.5)]
    s.cyl(-52, 0, -6, 14, 12, c, STONE, 28); [s.arch(-52 + sin(a) * 14.2, 0, -6 + cos(a) * 14.2, 4.4, 11, .7, WHITE, STONE, yaw=a) for a in [tau * k / 20 for k in range(20)]]; s.cyl(-52, 12, -6, 13.4, 7, c, STONE, 28); [s.gable(-52 + sin(a) * 13.6, 16, -6 + cos(a) * 13.6, 3.6, 4.6, 1, WHITE, STONE, yaw=a) for a in [tau * k / 20 for k in range(20)]]
    s.dome(-52, 19, -6, 13.2, 17, 'b5715a', TILE, 24, 8); s.lathe(-52, 35, -6, [(2.4, 0), (1.8, 3), (.1, 5)], lead, METAL, 10); s.person(-52, 40, -6, 3, G)
    s.box(0, 0, -46, 116, 13, 9, c, FACADE); s.gable(0, 13.6, -46, 9, 3, 116, lead, TILE, yaw=pi / 2); arcade(s, 0, 0, -41, 114, 10, 26, WHITE); folk(s, 26, 56, 8, z=14); [s.box(x, 0, 32, 1, 1, 1, d, STONE) for x in (-50, -25, 25, 50)]

def sigiriya():
    """Lion Rock: a sheer column of gneiss with a king's palace, pools and a well on its summit and a lion crouched at its stair."""
    s = fresh("Sigiriya", 1.1, 52); r = s.rng; b = 'b0704a'; d = '96593a'; t = 'a4512f'; p = 'e8dcc0'
    N = 84; lv = [(-78, 1.12), (-66, 1.08), (-54, 1.04), (-42, 1.0), (-30, .97), (-19, .99), (-9, 1.03), (-3, 1.01), (0, .96)]; A, B = 60, 38; v = []; cs = []
    lv = [(p[0] + (q[0] - p[0]) * t / 3, p[1] + (q[1] - p[1]) * t / 3) for p, q in zip(lv, lv[1:]) for t in range(3)] + [lv[-1]]
    ph = [r.random() * tau for _ in range(5)]; base = np.array(hexcol('c79a70')); dark = np.array(hexcol('7d6350')); pale = np.array(hexcol('e2c198'))
    for j, (y, k) in enumerate(lv):
        for i in range(N):
            a = tau * i / N; w = 1 + .035 * sin(3 * a + ph[0]) + .03 * sin(5 * a + ph[1]) + .018 * sin(11 * a + ph[2] + y * .05) + .012 * sin(19 * a + ph[3]) + .02 * sin(y * .21 + 2 * a + ph[4]) + (.05 * abs(sin(8 * a + ph[2] + .03 * y)) ** .5 - .05 + .016 * (r.random() - .5) - .03 * max(0, sin(y * .33 + 1.5 * sin(3 * a)))) * (y < -1)
            v.append((sin(a) * A * k * w, y, cos(a) * B * k * w)); m = max(0, sin(13 * a + ph[1]) * sin(7 * a + ph[3])); q = max(0, sin(9 * a + ph[2])) * .5
            cs.append((base * (1 - m) + dark * m) * (1 - q * .5) + pale * q * .5)
    f = [(j * N + i, j * N + (i + 1) % N, (j + 1) * N + (i + 1) % N, (j + 1) * N + i) for j in range(len(lv) - 1) for i in range(N)]
    s.add(v, f, None, ROCK, True, .04, cs, sheet=True)
    v = [(0, .1, 0)] + [v[(len(lv) - 1) * N + i] for i in range(N)]; s.sheet(v, [(0, 1 + i, 1 + (i + 1) % N) for i in range(N)], '8f9a52', EARTH, (0, 1, 0))
    # Brick terraces climb to the palace at the western end.
    for x, z, w, h, l in ((-6, -2, 92, 2.4, 52), (-22, -3, 54, 5, 42), (-25, -4, 44, 8, 32), (30, 4, 26, 3.6, 30)): s.box(x, 0, z, w, h, l, b, STONE, top=.985); s.box(x, h, z, w * .985, .3, l * .985, 'c98f66', STONE)
    def hall(x, y, z, w, l, h):
        s.box(x, y, z, w * .78, h, l * .7, p, PLASTER); [s.cyl(x + q * w * .46, y, z - l * .44 + i * l * .22, .4, h, '6b2f22', WOOD, 6) for q in (-1, 1) for i in range(5)]; [s.box(x + (i - 1) * w * .24, y, z + l * .36, 1.4, h * .7, .3, '4a2a1c', WOOD) for i in range(3)]
        s.hip(x, y + h, z, w * 1.16, h * .5, l * 1.16, t, sweep=.08); s.box(x, y + h * 1.42, z, w * .62, h * .5, l * .5, p, PLASTER); s.hip(x, y + h * 1.92, z, w * .84, h * .6, l * .74, t, sweep=.1); s.rod((x, y + h * 2.4, z), (x, y + h * 2.95, z), .25, G, METAL)
    hall(-29, 8.3, -5, 22, 22, 5.4); hall(-9, 5.3, -14, 12, 11, 4); hall(-9, 5.3, 9, 12, 10, 3.8); hall(33, 3.9, -4, 13, 11, 4)
    # The great cistern cut in the rock, a small pool, and the well with its winding post.
    for x, z, w, l, y in ((11, 0, 9, 28, 2.4), (35, 13, 10, 6, 3.9)):
        [s.box(x + q * (w / 2 + .8), y, z, 1.6, 1.3, l + 3.2, 'cbb591', STONE) for q in (-1, 1)]; [s.box(x, y, z + q * (l / 2 + .8), w, 1.3, 1.6, 'cbb591', STONE) for q in (-1, 1)]; s.box(x, y, z, w, .75, l, '3f8f92', WATER); [s.box(x - w / 2 + 1 + i * .9, y, z, .9, 1.25 - i * .16, l * .3, 'bfa77f', STONE) for i in range(4)]
    X, Y, Z = 23, 3.9, 11; s.lathe(X, Y, Z, [(3.6, 0), (3.6, 2.4), (2.8, 2.4), (2.8, .8)], 'd8c6a4', STONE, 16); s.lathe(X, Y + 1.6, Z, [(2.8, 0), (.05, .02)], '3f8f92', WATER, 14); s.lathe(X, Y, Z, [(5.2, 0), (5.2, .5), (.1, .52)], 'bda583', STONE, 16)
    for q in (-1, 1): s.cyl(X + q * 3.9, Y, Z, .34, 7, OAK, WOOD, 6)
    s.rod((X - 4.6, Y + 5.6, Z), (X + 4.6, Y + 5.6, Z), .42, OAK, WOOD); s.rod((X, Y + 5.6, Z), (X, Y + 2.6, Z), .1, 'cbb591', PLAIN); s.cyl(X, Y + 2.3, Z, .7, 1.2, OAK, WOOD, 7); s.hip(X, Y + 7, Z, 10, 2.8, 6, t)
    wall(s, 0, 0, 0, 0, 1, 1, b) if 0 else [s.box(sin(a) * A * .93, 0, cos(a) * B * .93, 6.6, 1.8, 1, b, STONE, yaw=math.atan2(cos(a) * A, -sin(a) * B) - pi / 2) for a in [tau * i / 44 for i in range(44)] if abs(sin(a)) > .12 or cos(a) < 0]
    for x, z in ((-46, 12), (-44, -18), (2, 20), (20, -20), (44, 14), (46, -8), (-40, 17), (22, 19), (4, -23)): s.tree(x, 1 if abs(x) < 40 else 0, z, r.uniform(5, 8), 'round')
    # The lion terrace on the northern flank: paws, jaws and mane of brick about the stair.
    s.box(0, -78, 52, 58, 46, 34, 'a08062', ROCK, top=.8); s.box(0, -32, 52, 46, 1, 27, b, STONE); [s.box(q * 23, -31, 52, 1, 1.8, 27, d, STONE) for q in (-1, 1)]
    for q in (-1, 1):
        s.loft([(q * 11, -30, 38), (q * 11.5, -28.6, 50), (q * 11.5, -28.4, 58), (q * 11.5, -29.4, 62)], [(4.6, 5), (4.4, 3.4), (4.8, 3.4), (3.6, 2)], 'c08457', STONE, 10, fine=2); [s.loft([(q * 11.5 + k * 2.5, -29.4, 60), (q * 11.5 + k * 2.5, -29.2, 63.6), (q * 11.5 + k * 2.5, -31, 65.4)], [(1.3, 1.6), (1.2, 1.5), (.3, .3)], 'dcb48a', STONE, 7) for k in (-1, 0, 1)]
        s.loft([(q * 13, -31, 36), (q * 12, -18, 37), (q * 8, -7, 38)], [(6.5, 6), (6, 6), (5, 5)], 'b87a50', STONE, 10, fine=2)
        s.blob(q * 5.4, -6.6, 50.6, 1.0, 'c9a36a', STONE); s.blob(q * 5.4, -6.5, 51.3, .55, '2a1712', PLAIN); s.loft([(q * 8, -3, 42), (q * 9.4, .6, 41.5)], [(2.2, 1.4), (.5, .4)], 'c08457', STONE, 7)
        [s.loft([(q * (2.6 + k * 2), -16.6, 51 - k), (q * (2.6 + k * 2), -19, 51.4 - k)], [.6, .1], 'f4ead2', STONE, 5) for k in (0, 1)]
    for i in range(13): a = pi * (i - 6) / 7; s.loft([(sin(a) * 9, -9 + cos(a) * 7, 42), (sin(a) * 13.4, -9 + cos(a) * 10.6, 40), (sin(a) * 14.6, -10.4 + cos(a) * 11.6, 38)], [(2.8, 2.6), (2.2, 2.2), (.6, .6)], ('9c5733', '86482b')[i % 2], STONE, 7)
    s.loft([(0, -9, 36), (0, -8.4, 44), (0, -8.8, 48.6)], [(9.4, 9), (9.2, 8.4), (7, 6)], 'c08457', STONE, 14, fine=2); s.loft([(0, -10.4, 47), (0, -11.4, 53), (0, -11.8, 54.6)], [(5, 4.2), (4.2, 3.2), (3, 2.2)], 'd09a6c', STONE, 12); s.box(0, -10.6, 54.8, 3, 1.6, 1, '3a221c', PLAIN)
    s.box(0, -31, 44, 9, 14.4, 7, '2a1712', PLAIN); steps(s, 0, 60, 7, 14, 14, 18, 'd6b78c', y=-31)
    # Mirror wall and painted gallery along the face, and the zigzag stair to the top.
    for i in range(11):
        a = .42 + i * .1; x, z = sin(a) * A * 1.05, cos(a) * B * 1.08; q = math.atan2(cos(a) * A, -sin(a) * B) - pi / 2; y = -31 + i * .5
        s.box(x, y, z, 6.8, .7, 4.6, d, STONE, yaw=q); s.box(x * 1.035, y, z * 1.05, 6.8, 3.2, .7, 'e0a85c', PLASTER, yaw=q); s.box(x * .985, y + 5, z * .985, 5, 3.6, 1.2, ('d98a4a', 'c7a04e', 'b5653f')[i % 3], PLASTER, yaw=q)
    for i in range(24): x = -9 - 13 * abs((i / 8) % 2 - 1); s.box(-16 + (x + 15), -16 + i * .68, 37.6 - i * .02, 2, .6, 4, 'd6b78c', STONE)
    folk(s, 14, 30, 6, z=16, y=2.7); folk(s, 12, 16, 5, z=57, y=-31); [torch(s, q * 6, 63, -31, 4) for q in (-1, 1)]

MORE = [sigiriya, redeemer, thom, burj, pantheon, simbel, terracotta, prambanan, bagan, tikal, sagrada, michel, notre, basil, meenakshi, vegas, opera, artemis, zeus, mausoleum, alhambra, himeji, pisa]
