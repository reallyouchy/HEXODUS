"""Every wonder, holy or not, on one scale with the houses of a city, plus the props that dress their grounds and the towns.
Writes art/wonders.glb. Run with a Python that has bpy: python tools/monuments.py [Name ...]

A tile is 210 metres across as the city's houses count it. Buildings are given in metres; `ease` lifts the small and
holds back the vast, so that each still reads beside the rest. Only masonry is modelled: the land, water and woods
around a wonder belong to its tile and are laid out by src/estates.gd. Ground level is always y = 0."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
import wonders as old
OUT = []; LAMP = 6; U = 1 / 210
G = 'd9b04a'; WHITE = 'f1ece0'; SAND = 'd9c193'; MUD = 'b98f62'; OAK = '5b3d24'; CLAY = 'b5613c'; DARK = '2a211c'

def fresh(name, ease, seed=3):
    s = Shape(name, seed); OUT.append(s); s.push(k=U * ease); return s
def again(fn, k, drop=None, dy=0):
    """An earlier model on the common scale, without the slabs and shrubs that the land itself now provides."""
    old.S.clear(); fn(); s = old.S[-1]; s.stack = [np.eye(4)]; s.k = k; s.dy = dy; OUT.append(s)
    if drop: s.f = [f for f in s.f if not drop(sum(np.array(s.v[i]) for i in f) / 3, s.u[f[0]][0])]
    return s
def green(p, c): return c in (LEAF, EARTH, WATER)
def settle(s):
    if hasattr(s, 'k'): s.v = [np.array((p[0] * s.k, (p[1] + s.dy) * s.k, p[2] * s.k)) for p in s.v]
    used = sorted({i for f in s.f for i in f}); at = {q: i for i, q in enumerate(used)}
    for a in 'vncu': setattr(s, a, [getattr(s, a)[i] for i in used])
    s.u2 = [s.u2[i] for i in used]; s.f = [tuple(at[i] for i in f) for f in s.f]
def tame(s):
    """One paint box for every work: hot reds, blues and oranges are brought towards the weathered colours of the rest."""
    for i, u in enumerate(s.u):
        if u[0] in (GLOW, METAL, WATER, LEAF): continue
        c = np.array(s.c[i], float); top = c[:3].max()
        if top <= 0: continue
        sat = 1 - c[:3].min() / top
        if sat > .72: c[:3] += (c[:3] @ (.3, .59, .11) - c[:3]) * (sat - .72) * .85; s.c[i] = c
def lamps(s):
    """Marks the walls that floodlights and torches warm after dark. UV2.x is how high their light climbs."""
    top = max(p[1] for p in s.v)
    for i, u in enumerate(s.u):
        if u[1] == 0 and u[0] not in (LEAF, WATER, GLOW, EARTH): s.u[i] = (u[0], LAMP); s.u2[i] = (top, 0)

# Details in metres -----------------------------------------------------------------------------
def wall(s, x, z, w, d, h, t, c, y=0, gap=0, gate=0, code=STONE):
    """A walled court, open for `gate` metres in the middle of its front."""
    for sx in (-1, 1): s.box(x + sx * w / 2, y, z, t, h, d + t, c, code)
    s.box(x, y, z - d / 2, w, h, t, c, code)
    if gate: e = (w - gate) / 2; [s.box(x + sx * (gate + e) / 2, y, z + d / 2, e, h, t, c, code) for sx in (-1, 1)]
    else: s.box(x, y, z + d / 2, w, h, t, c, code)
def battlements(s, x, z, w, d, y, c, n=8, h=1.6):
    for i in range(n):
        q = -.5 + (i + .5) / n
        for e in (-1, 1): s.box(x + q * w, y, z + e * d / 2, w / n * .5, h, 1, c, STONE); s.box(x + e * w / 2, y, z + q * d, 1, h, d / n * .5, c, STONE)
def steps(s, x, z, w, h, run, n, c, yaw=0, y=0):
    """A flight that climbs away from its foot, which lies `run` in front of (x, z)."""
    with s.push(x, y, z, yaw):
        for i in range(n): s.box(0, 0, run * (1 - (i + .5) / n), w, h * (i + 1) / n, run / n, c, STONE)
def folk(s, n, w, d, h=1.9, y=0, z=0, col=('e8dfca', '9c4b3b', '46657c', 'c9a24e', '6f7f4a')):
    for i in range(n): s.person(s.rng.uniform(-w, w), y, z + s.rng.uniform(-d, d), h, s.rng.choice(col))
def torch(s, x, z, y=0, h=3): s.cyl(x, y, z, .25, h, '4a3a2c', METAL, 5); s.lathe(x, y + h, z, [(.5, 0), (.7, .5), (.1, 1.7)], 'ffb04a', GLOW, 6)
def shikhara(s, x, y, z, r, h, c, n=9, cap=G, rows=None):
    """A curving temple tower with ribs and horizontal courses."""
    rows = rows or n
    for i in range(rows): f = i / rows; w = r * 2 * (1 - f ** 1.8 * .78); s.box(x, y + h * f, z, w, h / rows * .8, w, c, STONE, top=.97); s.box(x, y + h * f, z, w * .5, h / rows * .92, w * 1.12, mix(c, 'ffffff', .1), STONE); s.box(x, y + h * f, z, w * 1.12, h / rows * .92, w * .5, mix(c, 'ffffff', .1), STONE)
    s.lathe(x, y + h, z, [(r * .3, 0), (r * .52, h * .03), (r * .3, h * .07), (r * .12, h * .1), (r * .14, h * .13), (.01, h * .19)], cap, METAL, 12)
def stupa(s, x, y, z, r, c=G, code=METAL, spire=1.6, n=10): s.lathe(x, y, z, [(r * 1.1, 0), (r * 1.1, r * .2), (r, r * .25), (r * .92, r * .8), (r * .55, r * 1.15), (r * .3, r * 1.3), (r * .16, r * 1.7), (.02, r * (1.3 + spire))], c, code, n)
def tee(s, x, z, h, yaw, c): 
    with s.push(x, 0, z, yaw): s.box(0, 0, 0, h * .2, h * .76, h * .09, c, STONE, top=.94); s.box(0, h * .76, 0, h * .46, h * .22, h * .1, c, STONE)
def torii(s, x, z, w, h, c='8b6a45', yaw=0):
    with s.push(x, 0, z, yaw):
        for q in (-1, 1): s.cyl(q * w / 2, 0, 0, w * .055, h, c, WOOD, 7)
        s.box(0, h, 0, w * 1.45, h * .08, w * .1, c, WOOD); s.box(0, h * .78, 0, w * 1.1, h * .06, w * .07, c, WOOD)
def arcade(s, x, y, z, w, h, n, c, yaw=0, t=1.4):
    with s.push(x, y, z, yaw): [s.arch(-w / 2 + (i + .5) * w / n, 0, 0, w / n, h, t, c, STONE, n=4) for i in range(n)]
def block(s, x, z, w, h, d, c, dome=0, dc='d8cdb4', y=0):
    s.box(x, y, z, w, h, d, c, FACADE); s.box(x, y + h, z, w * 1.03, .6, d * 1.03, mix(c, 'ffffff', .25), STONE)
    if dome: s.dome(x, y + h + .5, z, dome, dome * .8, dc, PLASTER, 10, 4)

# Wonders that needed new models ------------------------------------------------------------------
def gobekli():
    s = fresh("Göbekli Tepe", 2.1, 5); c = 'd6c7a3'; e = 'ab9468'
    for x, z, R, n in ((-17, 6, 11.5, 11), (15, -9, 10, 10), (17, 17, 7, 8), (-13, -20, 6.5, 7)):
        for k, q in ((1.16, 2.2), (1, 1.3)):
            for i in range(34):
                a = tau * i / 34
                if abs(a - .4) < .14: continue
                s.box(x + sin(a) * R * k, -.4, z + cos(a) * R * k, R * k * .2, q * s.rng.uniform(.85, 1.2) + .4, 1.5, mix(e, c, s.rng.random()), STONE, yaw=a)
        for i in range(n): a = tau * i / n + .1; tee(s, x + sin(a) * R * .95, z + cos(a) * R * .95, 4 * s.rng.uniform(.85, 1.1), a + pi / 2, mix(c, 'a8987a', s.rng.random()))
        for q in (-1, 1):
            tee(s, x + q * R * .2, z, 5.8, pi / 2, 'e0d2ae'); s.box(x + q * R * .2, 0, z, 1.9, .4, 2.2, e, STONE)
            for h, l in ((1.3, .9), (2.4, .6), (3.3, 1)): s.box(x + q * R * .2 + q * .34, h, z, .1, .35, l, '9a8a66', STONE)
        s.lathe(x, -.02, z, [(R * .98, 0), (R * .98, .05)], 'c9b68e', EARTH, 20)
    for i in range(16): a = s.rng.random() * tau; q = s.rng.uniform(29, 38); s.rock(sin(a) * q, -.2, cos(a) * q, 2.5, 1.2, 2, 'b9aa87', yaw=a)
    tee(s, 2, 31, 4, .3, c); folk(s, 12, 26, 26); torch(s, -17, 6, 0, .6); torch(s, 15, -9, 0, .6)
def delphi():
    s = fresh("Oracle of Delphi", 1.45, 6); c = 'e6dcc4'; roof = 'b8674a'
    s.box(0, -3, 0, 72, 3.2, 34, 'b3a78c', STONE); s.temple(0, .2, 0, 24, 58, 17, c, roof, 6, 15, 3, yaw=pi / 2, cella='d9cdb2')
    with s.push(-24, 0, -31):   # The theatre looks out over the temple.
        for q in range(9):
            r = 9 + q * 2.1
            for i in range(15): a = pi * (i + .5) / 15 + pi / 2; s.box(sin(a) * r, -1, cos(a) * r, r * .222, 1.7 + q * 1.15, 2.2, mix(c, 'a89b80', (i % 5 == 0) * .6), STONE, yaw=a)
        s.lathe(0, -.1, 0, [(8, 0), (8, .25)], 'cdbf9e', STONE, 18); s.box(0, 0, 9, 17, 3, 2.4, c, STONE)
    for x, z, a in ((-34, 24, .3), (-20, 30, .1), (-4, 27, -.1), (12, 32, 0), (30, 27, -.2)): s.temple(x, 0, z, 6.5, 9, 7, c, roof, 2, 4, 2, yaw=a)
    s.lathe(38, 0, -22, [(8, 0), (8, .8), (7, .8), (7, 1.4)], c, STONE, 20); [s.column(38 + sin(tau * i / 14) * 6, 1.4, -22 + cos(tau * i / 14) * 6, .45, 6, c) for i in range(14)]; s.cyl(38, 1.4, -22, 4, 6.5, c, STONE, 16); s.lathe(38, 7.4, -22, [(7.2, 0), (6.8, .8), (.1, 4.2)], roof, TILE, 20)
    for i, (x, z) in enumerate(((-38, 14), (-28, 16), (-16, 21), (4, 20), (20, 22), (38, 8))): s.box(x, 0, z, 1.6, 2.2, 1.6, c, STONE); s.person(x, 2.2, z, 3, ('b08a45', 'ddd2b8')[i % 2])
    s.cyl(33, 0, 12, .5, 9, '6d8f74', METAL, 8); s.lathe(33, 9, 12, [(.4, 0), (1.6, 1.4), (.1, 1.6)], G, METAL, 8); s.lathe(20, .2, 0, [(1, 6), (3, 9), (4.5, 15), (.1, 19)], 'dfe3e6', PLAIN, 7) if 0 else None
    folk(s, 16, 34, 6, z=24); torch(s, 31, 5); torch(s, 31, -5)
def solomon():
    s = fresh("Temple of Solomon", 1.3, 7); c = 'e2d2ab'; w = 'cdb98d'
    s.box(0, -8, 0, 116, 8.2, 86, w, STONE, top=.985); wall(s, 0, 0, 112, 82, 5, 2, w, gate=12); battlements(s, 0, 0, 112, 82, 5, c, 26, 1.3)
    for x in (-1, 1): s.colonnade(x * 48, 0, 0, 7, 72, 5, .4, 2, 16, c, 6); s.box(x * 48, 5, 0, 9, .8, 74, '7a5232', WOOD); block(s, x * 9, 41, 7, 9, 7, c)
    s.box(0, 8.5, 41, 25, 1.4, 7, c, STONE); battlements(s, 0, 41, 25, 7, 9.9, c, 7, 1)
    with s.push(0, 0, -14):
        s.box(0, 0, 0, 34, 2, 50, c, STONE); s.box(0, 2, -3, 14, 19, 40, 'eadcb8', FACADE)
        for q in range(3): s.box(0, 2 + q * 4, -4, 28 - q * 3.2, 4, 40 - q, mix(c, 'ffffff', .1 * q), FACADE)
        s.box(0, 2, 19, 26, 26, 6, 'ecdfbd', STONE, top=.97); s.box(0, 28, 19, 27, 1.4, 7, G, METAL); battlements(s, 0, 19, 26, 6.4, 29.4, G, 7, 1.3); s.box(0, 21, -3, 15, 1, 41, G, METAL); battlements(s, 0, -3, 15, 41, 22, 'eadcb8', 9, 1)
        s.box(0, 2, 22.2, 8, 15, .5, G, METAL); s.box(0, 2, 22.5, 6.2, 13, .4, '6b2f3c', WOOD)
        for x in (-1, 1): s.cyl(x * 6.5, 2, 24.5, 1, 13, 'b5793a', METAL, 12); s.lathe(x * 6.5, 15, 24.5, [(1, 0), (1.7, 1), (1.9, 2.4), (1.2, 3.2)], G, METAL, 12)
        steps(s, 0, 25, 14, 2, 5, 6, c)
    s.box(-2, 0, 27, 10, 4, 10, 'b7a47c', STONE, top=.8); steps(s, -2, 32, 4, 4, 5, 6, c); s.lathe(-2, 4, 27, [(3, 0), (3.4, .8), (.2, 5)], 'ff9d3c', GLOW, 8)
    s.lathe(19, 1.6, 22, [(3.2, 0), (4.4, 1), (4.8, 2.6), (4.4, 2.5)], 'b5793a', METAL, 18); s.lathe(19, 3.6, 22, [(4.4, 0), (4.4, .15)], '4f8a96', WATER, 14); [s.box(19 + sin(tau * i / 8) * 3.5, 0, 22 + cos(tau * i / 8) * 3.5, 1, 1.7, 2.2, 'a86f36', METAL, yaw=tau * i / 8) for i in range(8)]
    for i in range(5): [s.lathe(x * 24, 0, -30 + i * 9, [(.3, 0), (.3, 1.6), (1.4, 2.4), (1.3, 2.7)], 'b5793a', METAL, 8) for x in (-1, 1)]
    folk(s, 22, 38, 12, z=26, col=('f2ece0', 'e2d8c4', '4d6a8a', '8a4a3a'))
def sepulchre():
    s = fresh("Church of the Holy Sepulchre", 1.5, 8); c = 'e0d0ab'; d = 'd3c19a'; lead = '7f8b93'
    s.lathe(-17, 0, -4, [(19, 0), (19, 15), (17.8, 15.5), (17.8, 21), (18.4, 21.4)], c, FACADE, 28); [s.cyl(-17 + sin(tau * i / 18) * 18, 15, -4 + cos(tau * i / 18) * 18, .7, 6, WHITE, STONE, 6) for i in range(18)]
    s.dome(-17, 21.4, -4, 17.4, 14, lead, METAL, 28, 7); [s.loft([(-17 + sin(a) * 17.6 * cos(t), 21.4 + 14.1 * sin(t), -4 + cos(a) * 17.6 * cos(t)) for t in (0, .5, 1, 1.45)], [.3] * 4, 'aab3b8', METAL, 4) for a in [tau * i / 14 for i in range(14)]]
    s.lathe(-17, 35, -4, [(3, 0), (3, 2.4), (.1, 4.5)], WHITE, GLASS, 10); s.rod((-17, 39, -4), (-17, 44, -4), .25, G, METAL); s.box(-17, 41.6, -4, 2.6, .5, .5, G, METAL)
    s.box(12, 0, -4, 38, 17, 26, c, FACADE); s.gable(12, 17.6, -4, 10, 3, 38, d, STONE, yaw=pi / 2); s.lathe(14, 17, -4, [(7.6, 0), (7.6, 8), (8.2, 8.4)], WHITE, FACADE, 18); s.dome(14, 25.4, -4, 7.8, 7, 'd9c9a2', PLASTER, 18, 6); s.rod((14, 32, -4), (14, 36.4, -4), .2, G, METAL); s.box(14, 34.4, -4, 2, .4, .4, G, METAL)
    s.lathe(33, 0, -4, [(9, 0), (9, 12), (.2, 15)], c, FACADE, 14)
    s.box(4, 0, 14, 25, 16, 11, d, STONE); s.box(4, 16, 14, 26, .8, 12, WHITE, STONE)
    for y in (0, 8.2):
        for x in (-1.9, 9.9): 
            for k, cc in ((1, WHITE), (.82, 'c9b68c')): s.arch(x, y, 19.4 + (1 - k), 9 * k, 7.6 * k, .8, cc, STONE)
            s.box(x, y, 19.2, 4.6, 5, .5, DARK if y else '5a3322', WOOD)
    s.box(-12.5, 0, 16, 9, 24, 9, c, FACADE); [s.arch(-12.5 + (q if a == 0 else 0), 18, 16 + (4.6 if a == 0 else q), 4, 5.6, .4, WHITE, STONE, yaw=a) for a in (0,) for q in (-2.2, 2.2)]; s.box(-12.5, 24, 16, 9.8, 1, 9.8, WHITE, STONE); s.hip(-12.5, 25, 16, 9, 2.4, 9, CLAY)
    for x, z, w, h, dd, o in ((-33, 22, 14, 9, 15, 4), (25, 24, 15, 10, 14, 4), (31, 13, 12, 7, 10, 3), (-36, -25, 16, 8, 14, 5), (2, -27, 24, 9, 12, 4), (26, -26, 14, 7, 12, 3), (-32, 7, 7, 11, 9, 0)): block(s, x, z, w, h, dd, mix(c, 'cdb68a', s.rng.random()), o)
    s.box(4, -.2, 27, 25, .4, 15, 'cfc0a0', STONE); folk(s, 20, 9, 5, z=27); [torch(s, x, 21) for x in (-3.8, 4, 11.8)]
def djenne():
    s = fresh("Great Mosque of Djenné", 1.45, 9); c = 'c79c69'; d = 'b58a59'
    s.box(0, -1, 0, 88, 3.6, 66, d, PLASTER, top=.985); y = 2.4
    s.box(0, y, -6, 72, 11.5, 40, c, PLASTER, top=.985); s.box(0, y + 11.3, -6, 69, .6, 37, 'a97f50', PLASTER)
    def fin(x, z, h, w=2.2): s.box(x, y, z, w, h, w, c, PLASTER, top=.72); s.lathe(x, y + h, z, [(w * .42, 0), (w * .4, .8), (.1, 3)], d, PLASTER, 6)
    for i in range(19): x = -36 + i * 4; fin(x, 14.3, 12.6); fin(x, -26.3, 12.6)
    for i in range(9): z = -22 + i * 4.4; fin(-36.3, z, 12.6); fin(36.3, z, 12.6)
    for x, h in ((-22, 17), (0, 20), (22, 17)):
        s.box(x, y, 16, 8.6, h, 6.4, mix(c, 'd8b07c', .5), PLASTER, top=.8)
        for q in (-1, 0, 1): s.lathe(x + q * 2.4, y + h, 16, [(1.2, 0), (1, 1.4), (.1, 4.4 if q == 0 else 3)], c, PLASTER, 7)
        s.blob(x, y + h + 4.8, 16, .8, 'f6f2e6', PLASTER)
        for r in range(int(h / 2.7)): [s.rod((x + q, y + 2.4 + r * 2.6, 18.6), (x + q, y + 2.4 + r * 2.6, 21), .16, OAK, WOOD, n=4) for q in (-3, -1.5, 0, 1.5, 3)]
        s.box(x, y, 19.3, 2.2, 4, .3, DARK)
    for r in range(3): [s.rod((-34 + i * 4, y + 3 + r * 3, 14.6), (-34 + i * 4, y + 3 + r * 3, 17), .15, OAK, WOOD, n=4) for i in range(18)]
    for i in range(9): [s.lathe(-28 + i * 7, y + 11.8, -20 + j * 7, [(.7, 0), (.8, .7), (.1, 1.2)], CLAY, PLASTER, 6) for j in range(5)]
    for x in (-34, 0, 34): steps(s, x, 32.5, 9, 2.5, 5, 6, d)
    for i in range(16):
        x = s.rng.uniform(-40, 40); z = s.rng.uniform(42, 60); s.box(x, 2.3, z, 4.4, .2, 3.6, s.rng.choice(['c9a24e', 'a85238', '3f6a80', 'dfd2b0']), THATCH, yaw=s.rng.random()); [s.rod((x + a, 0, z + b), (x + a, 2.4, z + b), .1, OAK, WOOD, n=4) for a in (-1.8, 1.8) for b in (-1.4, 1.4)]; s.box(x, 0, z, 3, .8, 2, 'b0884f', CROP)
    folk(s, 44, 42, 11, z=50); folk(s, 8, 30, 3, y=2.6, z=25)
def samarra():
    s = fresh("Great Mosque of Samarra", .6, 10); c = 'c99a62'; d = 'b98953'
    with s.push(0, 0, -34):
        W, D = 156, 210; h = 13
        wall(s, 0, 0, W, D, h, 3, c, gate=9)
        for i in range(13): [s.lathe(-W / 2 + W * i / 12, 0, q * D / 2, [(3.4, 0), (3, h + 1.5)], d, STONE, 9) for q in (-1, 1) if i != 6 or q < 0]
        for i in range(1, 16): [s.lathe(q * W / 2, 0, -D / 2 + D * i / 16, [(3.4, 0), (3, h + 1.5)], d, STONE, 9) for q in (-1, 1)]
        for z, dd, w in ((-72, 62, 146), (88, 26, 146)): s.box(0, 8.6, z, w, 1.6, dd, 'd3ad78', PLASTER); [s.box(-w / 2 + w * i / 14, 0, z + q * dd / 2, 1.8, 8.8, 1.8, d, STONE) for i in range(15) for q in (-1, 1)]
        for x in (-1, 1): s.box(x * 60, 8.6, 18, 26, 1.6, 116, 'd3ad78', PLASTER); [s.box(x * 47, 0, -38 + 116 * i / 13, 1.8, 8.8, 1.8, d, STONE) for i in range(14)]
        for z in range(5): [s.box(-65 + i * 10, 10.2, -96 + z * 12, 3, 1, 3, d, PLASTER) for i in range(14)]
        s.lathe(0, 0, 18, [(9, 0), (9, 1), (8, 1)], 'dcc090', STONE, 16); s.lathe(0, .9, 18, [(7.6, 0), (7.6, .15)], '5fa0a8', WATER, 14)
    with s.push(0, 0, 112, k=1.25):   # The spiral minaret.
        s.box(0, 0, 0, 33, 3, 33, d, STONE); n = 5 * 26
        for i in range(n):
            f = i / n; a = -f * 5 * tau; r = 14.5 * (1 - f * .72); s.box(sin(a) * r, 3 if f < .2 else 3 + 44 * (f - .2) , cos(a) * r, r * .3, 44 * min(f, .2) + 1.2, 4.6 - 2 * f, mix(c, 'dbb27c', (i % 26) / 26), STONE, yaw=a)
        s.lathe(0, 3, 0, [(14, 0), (10.4, 15), (7, 29), (4.4, 40), (4.2, 48), (4.4, 48.6), (3, 50)], c, STONE, 20); [s.box(sin(tau * i / 8) * 4.2, 44, cos(tau * i / 8) * 4.2, 1.2, 3.4, .5, DARK, yaw=tau * i / 8) for i in range(8)]
        s.box(0, 0, 24, 9, 2.6, 18, d, STONE)
    folk(s, 18, 50, 20, 2.6, z=90)
def mahabodhi():
    s = fresh("Mahabodhi Temple", 1.75, 11); c = 'cdb58d'; d = 'b79c72'
    s.box(0, -1, 0, 46, 1.6, 50, 'c8bba0', STONE); s.box(0, .5, 0, 24, 8, 24, c, FACADE); s.box(0, 8.5, 0, 25.5, 1, 25.5, d, STONE)
    for q in range(8): [s.arch(-10.5 + q * 3, 2, z, 2.6, 4.6, .6, d, STONE) for z in (12.2, -12.2)]; [s.arch(x, 2, -10.5 + q * 3, 2.6, 4.6, .6, d, STONE, yaw=pi / 2) for x in (12.2, -12.2)]
    n = 13
    for i in range(n):
        f = i / n; w = 14.5 * (1 - f * .66); y = 9.5 + 34 * f; s.box(0, y, 0, w, 34 / n * .82, w, mix(c, 'e0cba2', (i % 2) * .4), STONE, top=.97); s.box(0, y + 34 / n * .8, 0, w * 1.05, 34 / n * .2, w * 1.05, d, STONE)
        for a in range(4):
            with s.push(yaw=a * pi / 2): [s.box(w * q, y + .3, w * .5, w * .13, 34 / n * .5, .3, '8b7250', STONE) for q in (-.33, -.11, .11, .33)]
    s.lathe(0, 43.5, 0, [(3, 0), (3.6, 1), (3, 2.2), (1.2, 2.8), (1.6, 4), (.6, 6), (.4, 8), (.02, 11)], G, METAL, 14)
    for x in (-1, 1):
        for z in (-1, 1): shikhara(s, x * 9.6, 9.5, z * 9.6, 2.4, 10, c, 6)
    s.box(0, .5, 14.5, 9, 10, 6, c, STONE); s.arch(0, .5, 17.7, 7, 8.5, .8, 'dcc79c', STONE); s.box(0, .5, 17.2, 3.4, 6, .3, G, METAL)
    for i in range(26): a = i / 26; x, z = (-20 + 160 * a, 24) if a < .25 else (20, 24 - 192 * (a - .25)) if a < .5 else (20 - 160 * (a - .5), -24) if a < .75 else (-20, -24 + 192 * (a - .75)); s.box(x, .5, z, .7, 2.2, .7, 'cbb48c', STONE); s.box(x, 1.6, z, 3.4 if abs(z) > 23 else .4, .3, .4 if abs(z) > 23 else 3.4, 'cbb48c', STONE)
    for x in (-3, 3): s.cyl(x, .5, 27, .5, 7, c, STONE, 7)
    for y in (6, 7.6): s.box(0, y, 27, 10, .6, .7, c, STONE)
    s.loft([(0, .5, -18), (.6, 5, -18.4), (0, 9, -18)], [1.4, 1, .8], '6b533a', WOOD, 8); [s.blob(sin(i * 2.4) * (1.5 + i * .55), 9 + (i % 3) * 1.6, -18 + cos(i * 2.4) * (1.5 + i * .5), 3.2, s.rng.choice(['4f7a34', '5f8a3c', '42682c'])) for i in range(12)]
    for i in range(14): x = s.rng.choice((-1, 1)) * s.rng.uniform(25, 34); stupa(s, x, 0, s.rng.uniform(-28, 28), s.rng.uniform(.9, 1.8), 'c4b08a', STONE, 1.2, 8)
    folk(s, 18, 17, 3, y=.5, z=21, col=('c8642e', 'd98a35', '9c3f2c', 'efe6d2'))
def ghats():
    s = fresh("Varanasi ghats", 1.06, 12); r = s.rng; tone = ['d9b48a', 'cf9468', 'e3cba0', 'c77f5c', 'dcbf95']
    for i in range(14): s.box(0, -9.6, 8 + 2 * i, 170, 9.6 - .66 * i, 2.1, mix('cbae84', 'b9966c', (i % 2) * .6), STONE)
    for x in (-62, -34, -4, 26, 58): s.box(x, -9, 16, 5, 8.6, 17, 'c79a70', STONE); s.lathe(x, -.3, 23, [(3, 0), (3.2, .5)], 'd8b88c', STONE, 8); [s.cyl(x + sin(a) * 2.2, .2, 23 + cos(a) * 2.2, .25, 3, 'd8b88c', STONE, 5) for a in (.8, 2.4, 3.9, 5.5)]; s.dome(x, 3.2, 23, 2.9, 2.2, 'cf7a4c', PLASTER, 8, 4)
    x = -80
    while x < 78:
        w = r.uniform(12, 20); h = r.uniform(13, 25); c = r.choice(tone); s.box(x + w / 2, -1, -4, w * .96, h + 1, 18, c, FACADE); s.box(x + w / 2, h, -4, w, .9, 19, mix(c, 'ffffff', .3), STONE)
        [s.arch(x + (i + .5) * w / 4, h - 5, 5.2, w / 4 * .9, 4.4, .7, mix(c, 'ffffff', .25), STONE) for i in range(4)]
        for q in (0, 1):
            if r.random() < .6: s.lathe(x + w * (.1 + .8 * q), h + .5, 4, [(1.6, 0), (1.6, 2.4), (2, 2.6), (1.2, 4), (.05, 5.4)], mix(c, 'ffffff', .3), PLASTER, 8)
        x += w + .4
    for x, z, h, c in ((-48, 6, 24, 'b85a3a'), (-18, 4, 32, 'd8a24a'), (14, 6, 22, 'a8432f'), (44, 4, 28, 'c9704a')): s.box(x, -2, z, 9, 9, 9, c, FACADE); shikhara(s, x, 7, z, 3.6, h * .7, c, 9); s.rod((x + 2, 7 + h * .7, z), (x + 2, 14 + h * .7, z), .12, OAK, WOOD); s.sheet([(x + 2, 13.6 + h * .7, z), (x + 2, 11 + h * .7, z), (x + 5.4, 12.2 + h * .7, z)], [(0, 1, 2)], 'e8752a', PLAIN, (0, 0, 1))
    for i in range(26): xx = r.uniform(-78, 78); q = r.randrange(3, 13); s.lathe(xx, -.66 * q + 1.9, 8 + 2 * q, [(1.9, 0), (1.7, .4), (.05, 1.1)], r.choice(['d98b3a', 'c0b48f', 'b5573a', 'e0cf9d']), THATCH, 8); s.rod((xx, -.66 * q, 8 + 2 * q), (xx, 2.4 - .66 * q, 8 + 2 * q), .1, OAK, WOOD)
    for i in range(60): q = r.randrange(1, 14); s.person(r.uniform(-80, 80), -.66 * q, 8 + 2 * q, 1.9, r.choice(['e8752a', 'c23f4a', 'efe6d2', 'd9a93a', '3f7a8a']))
    for i in range(5): s.lathe(-70 + i * 5 + r.random(), -3.2, 18 + r.uniform(-2, 2), [(1, 0), (1.1, .7), (.05, 3)], 'ff9d3c', GLOW, 6)
    for i in range(14): xx = r.uniform(-78, 78); z = r.uniform(41, 58); s.loft([(xx - 3.4, -8.1, z), (xx, -8.9, z), (xx + 3.4, -8, z)], [(.15, .2), (1, .7), (.15, .2)], r.choice(['6a4326', '3f6a80', '8a3a2a']), WOOD, 8, fine=2)
def ise():
    s = fresh("Ise Grand Shrine", 1.75, 13); w = 'c3a066'; t = '9c8456'
    def fence(x, z, a, b, h): 
        n = int(a / 1.3)
        for i in range(n): [s.box(x - a / 2 + (i + .5) * a / n, 0, z + q * b / 2, .8, h, .16, w, WOOD) for q in (-1, 1) if not (q > 0 and abs(-a / 2 + (i + .5) * a / n) < 2.2)]
        m = int(b / 1.3); [s.box(x + q * a / 2, 0, z - b / 2 + (i + .5) * b / m, .16, h, .8, w, WOOD) for i in range(m) for q in (-1, 1)]
    def hall(x, z, a, b, h, logs=6):
        with s.push(x, 0, z):
            [s.cyl(i * a / 2 * .92, 0, j * b / 2 * .92, .3, h, w, WOOD, 6) for i in (-1, -.33, .33, 1) for j in (-1, 1)]
            s.box(0, h * .36, 0, a, h * .1, b * 1.15, w, WOOD); s.box(0, h * .44, 0, a * .9, h * .6, b * .9, 'cfae76', WOOD); s.box(0, h * .5, b * .455, a * .2, h * .46, .1, '8a6a40', WOOD)
            s.gable(0, h * 1.02, 0, b * 1.5, h * .95, a * 1.15, t, THATCH, yaw=pi / 2); s.box(0, h * 1.9, 0, a * 1.2, .5, .9, OAK, WOOD)
            for i in range(logs): xx = (-.5 + (i + .5) / logs) * a; s.rod((xx, h * 1.97 + .3, -.95), (xx, h * 1.97 + .3, .95), .27, w, WOOD, n=6); [s.box(xx, h * 1.97 + .05, q, .56, .56, .1, G, METAL) for q in (-1, 1)]
            for i in (-1, 1): [s.rod((i * a * .6, h * 1.1, q * b * .72), (i * a * .6, h * 2.6, -q * b * .3), .17, w, WOOD, n=4) for q in (-1, 1)]
            steps(s, 0, b * .55, 2.4, h * .4, 2.6, 5, w)
    s.box(0, -.3, 0, 36, .4, 46, 'dcdad2', PLASTER); hall(0, -6, 13, 7, 5.6, 10); [hall(x, -18, 7, 4.6, 4, 5) for x in (-9, 9)]
    fence(0, -8, 28, 27, 2.6); fence(0, -4, 34, 41, 3); s.gable(0, 3.6, 5.6, 4.4, 1.7, 5.4, t, THATCH, yaw=pi / 2); [s.cyl(x, 0, 5.6, .25, 3.8, w, WOOD, 6) for x in (-2.2, 2.2)]; hall(0, 18, 8, 4, 3.4, 5)
    s.box(42, -.3, -4, 34, .4, 41, 'e4e2da', PLASTER); hall(42, -10, 3, 3, 1.6, 0); fence(42, -4, 34, 41, 1.2)
    torii(s, 0, 27, 6, 6.2); torii(s, 4, 46, 7.5, 7.6); torii(s, -34, 22, 5, 5.4, yaw=.6)
    for i in range(7): [s.box(x, 0, 24 + i * 4, .9, 1.4, .9, '8d8f88', STONE) or s.box(x, 1.4, 24 + i * 4, .7, .7, .7, 'ffcf7a', GLOW) for x in (-4.6, 4.6)]
    folk(s, 12, 3, 12, z=36, col=('f2efe6', 'f2efe6', 'b03a30', '3f4a5c'))
def harmandir():
    s = fresh("Harmandir Sahib", 1.22, 14); m = 'f4f1ea'; g = 'd8a83a'
    # The pool itself is water on the land; the temple stands in its middle, y = 0 being the marble walk.
    s.box(0, -3, 0, 26, 3.4, 26, m, STONE); s.box(0, .4, 0, 17, 5.2, 17, m, FACADE); [s.arch(x, .4, 8.7, 3.2, 4.4, .5, 'e6d6ae', STONE) for x in (-5, 0, 5)]; [s.arch(x, .4, -8.7, 3.2, 4.4, .5, 'e6d6ae', STONE) for x in (-5, 0, 5)]; [s.arch(q * 8.7, .4, z, 3.2, 4.4, .5, 'e6d6ae', STONE, yaw=pi / 2) for z in (-5, 0, 5) for q in (-1, 1)]
    s.box(0, 5.6, 0, 18.6, .8, 18.6, g, METAL); s.box(0, 6.4, 0, 16.6, 5, 16.6, g, FACADE); s.box(0, 11.4, 0, 18, .8, 18, g, METAL); s.box(0, 12.2, 0, 8, 3.4, 8, g, FACADE)
    def onion(x, y, z, r, c=g, n=14): s.lathe(x, y, z, [(r * .8, 0), (r, r * .35), (r * .98, r * .8), (r * .6, r * 1.25), (r * .2, r * 1.5), (r * .12, r * 1.75), (.02, r * 2.4)], c, METAL, n)
    onion(0, 15.6, 0, 4.6, n=20)
    for x in (-1, 1):
        for z in (-1, 1): [s.cyl(x * 7.6 + a, 12.2, z * 7.6 + b, .2, 2.2, g, METAL, 5) for a in (-.9, .9) for b in (-.9, .9)]; onion(x * 7.6, 14.3, z * 7.6, 1.5, n=10)
    for i in range(7): [onion(-6.6 + i * 2.2, 12.1, q * 8.6, .5, n=6) or onion(q * 8.6, 12.1, -6.6 + i * 2.2, .5, n=6) for q in (-1, 1)]
    s.box(0, -3, 34, 6.4, 3.4, 44, m, STONE); [s.box(x, .4, 34, .3, 1, 44, 'e9dcae', STONE) for x in (-3, 3)]
    for i in range(9): [s.cyl(x, .4, 14 + i * 5, .16, 2.6, g, METAL, 5) or s.blob(x, 3.3, 14 + i * 5, .5, 'ffd98a', GLOW) for x in (-3, 3)]
    R = 66
    for a in range(4):
        with s.push(yaw=a * pi / 2):
            for x in (-1, 1): s.box(x * 38, 0, R, 60, 8, 9, m, FACADE); s.box(x * 38, 8, R, 61, .7, 10, 'e4dcc8', STONE); arcade(s, x * 38, 0, R - 5, 60, 5, 13, m); [onion(x * (12 + i * 13), 8.7, R, 1.3, m, 8) for i in range(5)]
            s.box(0, 0, R, 15, 12, 11, m, FACADE); s.arch(0, 0, R - 6, 9, 10.4, 1, 'e9dcc0', STONE); onion(0, 12, R, 3.4, m if a else g, 12); [onion(q * 6, 12, R, 1.5, m, 8) for q in (-1, 1)]
    for x in (-1, 1): s.lathe(x * 20, 0, R + 1, [(2.2, 0), (1.9, 26), (3, 26.6), (3, 27.6), (1.8, 28), (1.8, 31)], 'c9886a', STONE, 10); onion(x * 20, 31, R + 1, 2.2, m, 10)
    for x in (-3, 3): s.cyl(-34 + x, 0, 57, .3, 26, 'e88a2a', METAL, 6); s.sheet([(-34 + x, 26, 57), (-34 + x, 22, 57), (-29 + x, 23.6, 57)], [(0, 1, 2)], 'e88a2a', PLAIN, (0, 0, 1))
    folk(s, 40, 56, 3, z=57, col=('f3a53a', '3f6ab0', 'efe9dc', 'c2405a')); folk(s, 14, 2, 20, y=.4, z=34)
def yazd():
    s = fresh("Fire Temple of Yazd", 1.75, 15); c = 'e8d7b0'; b = '3f86a8'
    s.box(0, -1, 0, 46, 2.4, 30, 'd6c69e', STONE); y = 1.4; s.box(0, y, -3, 30, 9, 18, c, FACADE); s.box(0, y + 9, -3, 31.4, 1.2, 19.4, 'f3ead2', STONE)
    [s.column(x, y, 9.5, .7, 7.6, 'f0e6cc', 9) for x in (-12, -7.2, -2.4, 2.4, 7.2, 12)]; s.box(0, y + 7.6, 9, 29, 1.6, 6, 'f0e6cc', STONE); s.box(0, y + 9.2, 9, 30, .8, 7, 'f8f0da', STONE); s.box(0, y + 10, 8, 14, 3.6, 3, 'f3ead2', STONE, top=.7)
    # The winged guardian spreads over the porch.
    for q in (-1, 1): [s.loft([(q * .8, y + 13.6, 11.9), (q * (3.5 - .4 * i), y + 13.9 - i * .7, 11.8), (q * (7.4 - i), y + 13.4 - i * .9, 11.7)], [(.4, .4), (.6, .3), (.1, .1)], mix(b, 'e2c25a', i / 4), TILE, 6) for i in range(4)]
    s.lathe(0, y + 13.2, 12, [(1.2, 0), (1.5, .4), (1.2, .8)], G, METAL, 12); s.person(0, y + 14, 12, 3, G); s.box(0, y + 10.8, 11.9, 1.6, 2.4, .5, b, TILE, top=1.6)
    s.lathe(0, y + 10, -4, [(5, 0), (5, 3), (5.4, 3.3)], c, FACADE, 12); s.dome(0, y + 13.3, -4, 5.2, 5.4, b, TILE, 16, 6); s.rod((0, y + 18, -4), (0, y + 21, -4), .15, G, METAL)
    for x in (-19, 19):   # Wind towers draw the breeze down into the hall.
        s.box(x, 0, -8, 6, 17, 6, 'cfae7c', PLASTER, top=.94); [s.box(x + q, 11, -8 + z, .9, 5, .3, '5a4630') for q in (-1.8, -.6, .6, 1.8) for z in (-3, 3)]; [s.box(x + z, 11, -8 + q, .3, 5, .9, '5a4630') for q in (-1.8, -.6, .6, 1.8) for z in (-3, 3)]; s.box(x, 17, -8, 6.6, .8, 6.6, 'e0c491', PLASTER)
        s.box(x, 0, 4, 9, 6, 12, 'd9be8e', FACADE); [s.dome(x + q, 6, 4 + z, 1.7, 1.4, 'cdae7a', PLASTER, 8, 3) for q in (-2, 2) for z in (-3, 3)]
    steps(s, 0, 15, 14, 1.4, 3, 4, 'e0d2ac'); s.lathe(0, y, 13.4, [(1.2, 0), (.6, .8), (.6, 1.8), (1.6, 2.4), (1.5, 2.7)], 'b98a4a', METAL, 10); s.lathe(0, y + 2.6, 13.4, [(1.2, 0), (1.4, .8), (.05, 4)], 'ff9d3c', GLOW, 8)
    s.lathe(0, -.4, 32, [(11, 0), (11, 1.1), (9.8, 1.1), (9.8, .9)], 'e6dcc0', STONE, 28); s.lathe(0, .5, 32, [(9.8, 0), (9.8, .15)], '4f9ab0', WATER, 24)
    wall(s, 0, 10, 72, 74, 3.4, 1.2, 'cfae7c', gate=10, code=PLASTER); s.arch(0, 0, 47, 10, 8.6, 2.4, 'dcc08c', PLASTER); folk(s, 12, 18, 6, z=26, col=('f4f0e6', 'f4f0e6', '3f7a5a'))
def heaven():
    s = fresh("Temple of Heaven", 1.2, 16); m = 'efeae0'; red = 'a63a2c'; b = '27508c'
    for q in range(3):
        r = 45 - q * 9; y = q * 2.2; s.lathe(0, y - (1 if q == 0 else 0), 0, [(r, 0), (r, 2.2 + (q == 0))], m, STONE, 40); n = int(r * .9)
        for i in range(n): a = tau * i / n; s.box(sin(a) * (r - .4), y + 2.2, cos(a) * (r - .4), .5, 1.5, .5, m, STONE); s.box(sin(a + pi / n) * (r - .4), y + 2.5, cos(a + pi / n) * (r - .4), r * tau / n * .8, .7, .25, m, STONE, yaw=a + pi / n)
        for a in range(4): steps(s, sin(a * pi / 2) * r, cos(a * pi / 2) * r, 7, 2.2, 5, 6, 'e2dccf', yaw=a * pi / 2, y=y)
    s.cyl(0, 6.6, 0, 14, 9, red, WOOD, 28); [s.cyl(sin(tau * i / 12) * 14.4, 6.6, cos(tau * i / 12) * 14.4, .7, 9, 'c04a34', WOOD, 7) for i in range(12)]; [s.box(sin(tau * (i + .5) / 12) * 14.2, 7, cos(tau * (i + .5) / 12) * 14.2, 5, 6, .3, '7a2c22', WOOD, yaw=tau * (i + .5) / 12) for i in range(12)]
    y = 15.6
    for r, h in ((18, 6), (14.5, 6), (11.5, 11)):
        s.lathe(0, y - .2, 0, [(r * .8, -1.2), (r * .82, 0)], '3f8a70', TILE, 28); s.lathe(0, y - .2, 0, [(r, 0), (r * 1.02, .5), (r * .84, h * .3), (r * .7, h * .62) if h < 9 else (r * .55, h * .5), (r * .68, h * .8) if h < 9 else (r * .14, h * .93)], b, TILE, 36); s.lathe(0, y - .1, 0, [(r * 1.01, 0), (r * 1.03, .3)], G, METAL, 36)
        if h < 9: s.cyl(0, y + h * .7, 0, r * .7, h * .5, red, WOOD, 24)
        y += h + .6
    s.lathe(0, y - 1, 0, [(1.5, 0), (2, 1.4), (1.2, 2.8), (1.6, 3.8), (.05, 5.6)], G, METAL, 14)
    wall(s, 0, 4, 128, 122, 4.4, 1.4, red, gate=16, code=PLASTER); [s.box(x * 64, 4.4, 4, 2.6, .9, 123, b, TILE) for x in (-1, 1)]; s.box(0, 4.4, -57, 128, .9, 2.6, b, TILE); [s.box(x * 36, 4.4, 65, 56, .9, 2.6, b, TILE) for x in (-1, 1)]
    def hall(x, z, w, d, yaw=0):
        with s.push(x, 0, z, yaw): s.box(0, 0, 0, w * 1.12, 1.4, d * 1.4, m, STONE); s.box(0, 1.4, 0, w, 5.4, d, red, WOOD); [s.cyl(-w / 2 + w * i / 6, 1.4, d * .62, .4, 5.4, 'c04a34', WOOD, 6) for i in range(7)]; s.hip(0, 6.8, 0, w * 1.1, 5, d * 1.35, b, TILE, sweep=.3, ridge=.2)
    hall(-51, 20, 30, 9, pi / 2); hall(51, 20, 30, 9, -pi / 2); hall(0, 65, 26, 10); s.box(0, -.2, 57, 12, .5, 22, m, STONE)
    for x in (-24, 24): s.lathe(x, 0, 50, [(1.6, 0), (2, 1), (1.2, 2), (1.8, 3), (.1, 4.4)], '6f7a5a', METAL, 8)
    folk(s, 20, 26, 5, z=53, col=('3a5a9a', 'b03a30', 'd9b04a', '4a4a52'))
def borobudur():
    s = fresh("Borobudur", 1.05, 17); c = '8f897c'; d = '7a7468'; hi = 'a49d8e'
    for q in range(6):
        w = 118 - q * 13.5; y = q * 3.6; s.box(0, y - (1 if q == 0 else 0), 0, w, 3.6 + (q == 0), w * .74, c, STONE); s.box(0, y - (q == 0), 0, w * .74, 3.6 + (q == 0), w, c, STONE); s.box(0, y - (q == 0), 0, w * .89, 3.6 + (q == 0), w * .89, mix(c, d, .4), STONE)
        n = 11 - q
        for a in range(4):
            with s.push(yaw=a * pi / 2):
                for i in range(n):
                    x = (-.5 + (i + .5) / n) * w * .74
                    if abs(x) < 4: continue
                    s.box(x, y + 3.6, w / 2 - .8, w * .74 / n * .92, 1.5, 1, d, STONE); s.arch(x, y + 3.6, w / 2 - .7, 3, 3.6, 1.6, hi, STONE, n=3); s.lathe(x, y + 7, w / 2 - .7, [(1, 0), (.8, .8), (.05, 2)], c, STONE, 6)
    y = 21.6
    for r, n in ((24, 28), (17.5, 20), (11, 14)):
        s.lathe(0, y, 0, [(r, 0), (r, 1.7)], c, STONE, 32); y += 1.7
        for i in range(n): a = tau * i / n; s.lathe(sin(a) * (r - 2.2), y, cos(a) * (r - 2.2), [(1.7, 0), (1.7, .5), (1.55, 1.6), (.9, 2.6), (.35, 3), (.3, 3.6), (.05, 5)], hi, STONE, 8)
    s.lathe(0, y, 0, [(7.6, 0), (8, .8), (7.4, 1.6), (7, 5.4), (4.4, 8), (1.8, 8.8), (1.4, 11), (.9, 15), (.05, 19)], hi, STONE, 24)
    for a in range(4):
        with s.push(yaw=a * pi / 2):
            steps(s, 0, 24, 6, 21.6, 36, 24, 'a8a192')
            for q in range(5): z = 57 - q * 6.6; s.arch(0, 3.6 * (q + 1) - .4, z, 7, 7, 2, hi, STONE); s.box(0, 3.6 * (q + 1) + 6.4, z, 5, 1.4, 2, c, STONE, top=.6)
            [s.lathe(x, 0, 63, [(1.6, 0), (1.6, 1), (1, 1.2), (1.3, 2.4), (.7, 3.4)], hi, STONE, 6) for x in (-4.6, 4.6)]
    folk(s, 18, 40, 5, z=66, col=('e07a2a', 'e8dcc0', '7a3f8a', 'c9a24e'))
def shwedagon():
    s = fresh("Shwedagon Pagoda", .86, 18); g = 'e0ab34'; m = 'eee8da'; red = '9c2f25'
    s.box(0, -4, 0, 150, 4.2, 150, m, STONE, top=.98)
    for q in range(3): r = 37 - q * 3.4; s.lathe(0, .2 + q * 3.4, 0, [(r, 0), (r * .985, 3.4)], (m, g, g)[q], (STONE, METAL, METAL)[q], 8)
    s.lathe(0, 10.4, 0, [(28, 0), (27, 2.2), (25.4, 2.4), (24.4, 5), (22.6, 5.2), (21.6, 8), (20, 8.2), (20.6, 9.4), (18.6, 10.6), (17.6, 17), (15.4, 24), (11.4, 30), (8.2, 33), (8.8, 34.4), (7.4, 36), (7.8, 37.4), (6.4, 39), (6.8, 40.4), (5.4, 42), (5.6, 43.4), (4.4, 45), (5, 48), (3.4, 51), (4, 54), (4.6, 59), (3.4, 66), (1.9, 74), (2.6, 75), (2, 80), (.7, 86), (.5, 90)], g, METAL, 32)
    s.blob(0, 102, 0, 1.6, 'fff3cc', GLOW)
    for i in range(48): a = tau * i / 48; r = 42; stupa(s, sin(a) * r, .2, cos(a) * r, 2.2 if i % 12 else 5, g, METAL, 1.9, 8)
    def pyat(x, z, w, h, yaw=0, n=4):
        with s.push(x, .2, z, yaw):
            [s.cyl(i * w * .42, 0, j * w * .42, w * .045, h * .3, red, WOOD, 6) for i in (-1, 0, 1) for j in (-1, 1)]; s.box(0, 0, 0, w * .5, h * .26, w * .5, g, METAL); y = h * .28
            for q in range(n): k = w * (1 - q * .22); s.hip(0, y, 0, k, h * .13, k, mix(g, red, .5 * (q % 2)), TILE, sweep=.6, ridge=.1); s.box(0, y + h * .1, 0, k * .55, h * .08, k * .55, red, WOOD); y += h * .155
            s.lathe(0, y, 0, [(w * .1, 0), (w * .06, h * .1), (.03, h * .26)], g, METAL, 8)
    for a in range(4):
        with s.push(yaw=a * pi / 2):
            pyat(0, 54, 15, 25); [pyat(x, 58, 9, 17, 0, 3) for x in (-48, -25, 25, 48)]; steps(s, 0, 75, 16, 4, 14, 10, 'd8cdb6', y=-4)
            for i in range(3): s.gable(0, 7 - i * 2.4, 70 + i * 9, 15, 4, 10, red, TILE); [s.cyl(x, -4, 70 + i * 9, .5, 11 - i * 2.4, G, METAL, 6) for x in (-6, 6)]
            [s.lathe(x, -4, 92, [(3, 0), (3, 1.6), (2, 2), (2.6, 5), (1.6, 8), (.1, 10)], m, PLASTER, 8) for x in (-10, 10)]
    folk(s, 40, 62, 3, 2.4, y=.2, z=64, col=('a8352a', 'd98a35', 'efe6d2', 'd9a93a'))
def karnak():
    s = fresh("Karnak", .84, 19); c = 'd8bb82'; d = 'c5a468'
    def pylon(z, w, h, t):
        for q in (-1, 1):
            s.box(q * w * .29, -1, z, w * .42, h + 1, t, c, STONE, top=.88); s.box(q * w * .29, h, z, w * .39, 1.6, t * .98, 'e4cc98', STONE)
            for i in range(2): x = q * w * (.17 + i * .22); s.rod((x, 0, z + t * .56), (x, h * 1.22, z + t * .5), .6, '8a5a34', WOOD, n=6); s.sheet([(x, h * 1.2, z + t * .5), (x, h * 1.06, z + t * .5), (x + 7, h * 1.12, z + t * .5)], [(0, 1, 2)], ('b5442e', '3f7a9a')[i], PLAIN, (0, 0, 1))
            for i in range(3): s.box(q * w * .29 + (i - 1) * w * .11, h * .18, z + t * .49, w * .05, h * .5, .5, mix(d, '9a5a3a', .4), STONE, top=.8)
        s.box(0, 0, z, w * .17, h * .62, t * .8, c, STONE); s.box(0, 0, z + t * .42, w * .08, h * .46, .5, DARK); s.box(0, h * .62, z, w * .18, 1.6, t * .9, 'e4cc98', STONE)
    pylon(62, 104, 34, 13); pylon(8, 84, 26, 9); pylon(-46, 62, 20, 7); pylon(-66, 46, 15, 5)
    for x in (-1, 1): s.box(x * 41, 0, 34, 3, 13, 48, c, STONE); [s.column(x * 35, 0, 16 + i * 5.2, 1.2, 11, 'e2c78e', 7) for i in range(8)]; s.box(x * 35.5, 11, 34, 6, 1.4, 44, d, STONE); s.box(x * 34, 0, -20, 3, 16, 50, c, STONE); s.box(x * 24, 0, -80, 3, 11, 34, c, STONE)
    for i in range(10):
        for j in range(7):
            x = -27 + i * 6; z = -39 + j * 6.6; tall = i in (4, 5); s.cyl(x, 0, z, 1.7 if tall else 1.35, 20 if tall else 13, mix('e2c78e', 'c98a5a', (j % 2) * .3), STONE, 8); s.lathe(x, 20 if tall else 13, z, [(1.6, 0), (2.5, 2), (2.5, 2.4)], ('4f8a7a' if tall else 'c9a55c'), STONE, 8)
    for z in range(4): s.box(0, 22.4, -36 + z * 10, 10, 1.2, 5, d, STONE); [s.box(x * 18, 15.4, -36 + z * 10, 22, 1, 4.4, d, STONE) for x in (-1, 1)]
    for x, z, h in ((-9, -55, 30), (9, -55, 27), (-14, 74, 24), (14, 74, 24)): s.box(x, 0, z, 4.4, 1.4, 4.4, d, STONE); s.box(x, 1.4, z, 2.8, h, 2.8, 'c98a6a', STONE, top=.62); s.box(x, h + 1.4, z, 1.75, 2.6, 1.75, G, METAL, top=.01)
    s.box(0, 0, -84, 26, 9, 22, c, FACADE); s.box(0, 9, -84, 27, 1.2, 23, 'e4cc98', STONE)
    for i in range(7): [s.box(x, 0, 80 + i * 5.4, 2.2, 1.4, 4.4, d, STONE) or s.loft([(x, 2.3, 78.8 + i * 5.4), (x, 2.5, 80.6 + i * 5.4), (x, 3.4, 82 + i * 5.4)], [(.9, .8), (.9, .9), (.7, .7)], 'd2b67e', ROCK, 7) for x in (-8, 8)]
    for x in (-10, 10): s.box(x, 0, 71, 4, 4, 4, d, STONE); s.box(x, 4, 71, 3.6, 6, 3, 'c9a66a', STONE, top=.8); s.person(x, 8, 71, 6, 'c9a66a')
    folk(s, 26, 9, 14, 2.4, z=94)
def newgrange():
    s = fresh("Newgrange", 1.5, 20); r = s.rng; g = '6f8f42'
    n = 48; prof = [(1, 0), (1, .3), (.97, .34), (.88, .62), (.7, .86), (.45, .97), (.15, 1), (.001, 1)]; v = []; f = []
    for q, (k, h) in enumerate(prof):
        for i in range(n): a = tau * i / n; R = 40 * (1 + .03 * sin(3 * a + 1)) * k; v.append((sin(a) * R, h * 11.5 * (1 + .05 * sin(a * 5) * (1 - k)) - (.6 if q == 0 else 0), cos(a) * R))
    s.add(v, [(q * n + i, q * n + (i + 1) % n, q * n + n + (i + 1) % n, q * n + n + i) for q in range(len(prof) - 1) for i in range(n)], g, LEAF, True)
    for i in range(86):   # White quartz with dark cobbles faces the side of the winter sunrise.
        a = -1.25 + 2.5 * i / 85
        if abs(a) < .05: continue
        R = 40 * (1 + .03 * sin(3 * a + 1)) + .5; s.box(sin(a) * R, 0, cos(a) * R, 1.45, 4.2 * (1 - .35 * (abs(a) / 1.25) ** 3), 1.2, r.choice(['f2efe8', 'e6e2d8', 'faf8f2', '8f8c86']), ROCK, yaw=a)
    for i in range(58): a = tau * i / 58; R = 40 * (1 + .03 * sin(3 * a + 1)) + 1.8; s.box(sin(a) * R, -.3, cos(a) * R, 3.6, r.uniform(1.4, 2), 1.4, mix('8a897f', '6f6f68', r.random()), ROCK, yaw=a + r.uniform(-.05, .05), top=.85)
    for x in (-1.5, 1.5): s.box(x, 0, 42.4, .8, 3, 2, '7d7c74', ROCK)
    s.box(0, 3, 42.2, 5, .7, 2.6, '8a897f', ROCK); s.box(0, 3.9, 42, 1.7, .9, 1.6, 'ffd27a', GLOW); s.box(0, 4.8, 42, 3.6, .5, 2.2, '7d7c74', ROCK); s.box(0, 0, 41.9, 2.2, 3, .3, DARK)
    s.loft([(-2.4, .8, 46), (0, 1, 46), (2.4, .8, 46)], [(.6, .7), (.7, .9), (.6, .7)], '87857a', ROCK, 8)
    for q in range(3): [s.lathe(-1.4 + q * 1.4 + cos(t) * .1, .9, 46.75, [(.5 - .14 * i, 0), (.45 - .14 * i, .02)], ('b9b5a5', '5f5d54')[i % 2], STONE, 9) for i, t in enumerate((0, 1, 2))]
    for i in range(12): a = tau * i / 12 + .2; s.box(sin(a) * 52, -.4, cos(a) * 52, 1.8, r.uniform(2.2, 4.4), 1.3, '85847a', ROCK, yaw=a, top=.75)
    folk(s, 10, 9, 4, z=54, col=('8a6a45', '6a7a55', 'c2b08a'))
def lalibela():
    s = fresh("Lalibela", 3.0, 21); c = 'b8604a'; d = '9c4d3a'
    # The church is one stone with the floor of the trench around it, y = 0.
    def cross(w, a, y, h, col, top=1): s.box(0, y, 0, w, h, a, col, ROCK, top=top); s.box(0, y, 0, a, h, w, col, ROCK, top=top)
    for q in range(3): cross(14.6 - q * .8, 6.4 - q * .5, q * .45, .45, d)
    cross(12, 5, 1.3, 9, c, .985); [cross(12.3, 5.3, y, .3, 'c9745c') for y in (3.8, 6.6, 9.9)]
    for k in (1, .66, .34): cross(11.4 * k, 4.4 * k, 10.3, .28 + .28 * (1 - k), 'cc7a62' if k != .66 else d)
    for a in range(4):
        with s.push(yaw=a * pi / 2):
            for x in (-1.5, 1.5): s.box(x, 7.2, 5.95, 1, 1.5, .25, DARK); s.box(x, 8.7, 5.95, .5, .5, .25, DARK); s.box(x, 6.9, 6, 1.4, .25, .35, 'cc7a62', ROCK); s.box(x, 4.4, 5.98, .9, 1.2, .2, '3a221c')
            s.box(0, 1.35, 6, 1.7, 3.2, .3, '4a2a1c' if a == 0 else '8a4433', WOOD); [s.box(q * 6 * .985, 1.3 + i * 1.5, q2 * 2.5, .5, .4, .5, 'cc7a62', ROCK) for q in (-1, 1) for q2 in (-1, 1) for i in range(1, 6)]
    steps(s, 0, 7.3, 2.4, 1.3, 2, 5, d); s.lathe(8.6, 0, 8.2, [(1.9, 0), (1.9, .3), (1.6, .3)], d, ROCK, 10); s.lathe(8.6, .15, 8.2, [(1.6, 0), (1.6, .05)], '4a7a5a', WATER, 10)
    for a in range(4):
        with s.push(yaw=a * pi / 2):
            for x in (-1.5, 1.5): s.arch(x, 6.9, 6.02, 1.5, 2.2, .3, 'cc7a62', ROCK); s.box(x, 5.7, 6.02, 1.2, .16, .25, 'cc7a62', ROCK); s.box(x, 4.2, 6.02, 1.2, .16, .25, 'cc7a62', ROCK)
            [s.box(q * 2.45, 1.3, 5.9, .28, 9, .28, 'c9745c', ROCK) for q in (-1, 1)]; [s.rod((x, 10.05, 5.9), (x, 9.3, 6.5), .1, 'cc7a62', ROCK, n=5) for x in (-1.8, 1.8)]; s.box(0, 4.5, 6.02, 2.2, .3, .4, 'cc7a62', ROCK)
    folk(s, 12, 9.5, 1.3, 1.6, z=9.6, col=('f6f2e8', 'f6f2e8', 'e9c25a', 'f6f2e8')); s.person(0, 1.35, 6.9, 1.7, 'c0392b'); [torch(s, x, 8.8, 0, 1.4) for x in (-3, 3)]
def teotihuacan():
    s = fresh("Teotihuacan", .58, 22); c = 'b5936c'; red = 'a8492f'; pale = 'd9c7a0'
    def pyr(x, z, w, h, n, yaw=0, shrine=True):
        with s.push(x, 0, z, yaw):
            for q in range(n): k = w * (1 - q / n * .86); s.box(0, h * q / n - (2 if q == 0 else 0), 0, k, h / n * .84 + (2 if q == 0 else 0), k, mix(c, 'c9a67c', (q % 2) * .5), STONE, top=.86); s.box(0, h * (q + .84) / n, 0, k * .872, h / n * .16, k * .872, pale, STONE)
            for q in range(n): k0 = w * (1 - q / n * .86) / 2; steps(s, 0, k0 * .86, w * .16, h / n, k0 * .14 + w * .05, 7, pale, y=h * q / n)
            if shrine: s.box(0, h, -w * .02, w * .09, h * .13, w * .07, red, PLASTER); s.box(0, h * 1.13, -w * .02, w * .1, h * .03, w * .08, pale, STONE)
    def shrine(x, z, w, yaw, n=3):   # Slope and panel platforms line the Avenue of the Dead.
        with s.push(x, 0, z, yaw):
            for q in range(n): k = 1 - q * .2; s.box(0, q * 4.4, 0, w * k, 2.2, w * k, c, STONE, top=.92); s.box(0, q * 4.4 + 2.2, 0, w * k * .96, 2.2, w * k * .96, red if q % 2 == 0 else pale, PLASTER); s.box(0, q * 4.4 + 3.9, 0, w * k, .5, w * k, pale, STONE)
            steps(s, 0, w * .42, w * .34, n * 4.4, w * .2, 6, pale); s.box(0, n * 4.4, 0, w * .36, 4.6, w * .3, red, PLASTER); s.box(0, n * 4.4 + 4.6, 0, w * .4, 1.2, w * .34, pale, STONE)
    s.box(-20, -1.6, 24, 34, 2, 236, pale, STONE); pyr(62, 26, 150, 63, 5, -pi / 2); pyr(-20, -112, 96, 42, 5)
    for i in range(8): shrine(-52, -52 + i * 26, 20, pi / 2, 2 + i % 2)
    for i in (0, 1, 6, 7): shrine(12, -58 + i * 26, 19, -pi / 2, 2)
    s.box(-20, 0, 124, 90, 5, 3, c, STONE); shrine(-20, 112, 24, pi, 3); s.box(-20, 0, 40, 9, 2.4, 9, c, STONE)
    folk(s, 34, 13, 100, 3.4, z=20)
    for s_ in OUT[-1:]: s_.v = [np.array(p) for p in s_.v]
def uppsala():
    s = fresh("Uppsala temple", 1.75, 23); w = '6b4527'; g = 'd9a93a'; t = '54402b'; r = s.rng
    s.box(0, -.6, 0, 36, 1.6, 24, '8a857a', STONE); y = 1
    def dragon(x, y, z, k, yaw):
        with s.push(x, y, z, yaw): s.loft([(0, 0, 0), (0, 1.2 * k, .9 * k), (0, 2.3 * k, .8 * k), (0, 2.8 * k, 1.8 * k), (0, 2.5 * k, 2.6 * k)], [.34 * k, .3 * k, .24 * k, .34 * k, .08 * k], g, WOOD, 6, fine=2)
    for W, D, h, roof in ((31, 19, 4.6, 6), (22, 12.5, 4, 5.4), (13, 7.5, 3.6, 6.4)):
        s.box(0, y, 0, W * .84, h + 2, D * .8, w, WOOD); n = int(W / 2.6)
        for i in range(n + 1): [s.cyl(-W * .43 + W * .86 * i / n, y, q * D * .43, .34, h, '7d5230', WOOD, 6) for q in (-1, 1)]
        [s.cyl(q * W * .43, y, D * z, .34, h, '7d5230', WOOD, 6) for q in (-1, 1) for z in (-.22, 0, .22)]
        s.gable(0, y + h, 0, D, roof, W, t, WOOD, yaw=pi / 2, over=.14); s.box(0, y + h + roof - .2, 0, W * 1.12, .5, .5, g, METAL); [dragon(q * W * .56, y + h + roof - .3, 0, 1 + W * .02, q * pi / 2) for q in (-1, 1)]
        [s.box(q * W * .55, y + h - .3, z * D * .28, .3, .5, D * .62, g, WOOD, yaw=0) for q in (-1, 1) for z in (-1, 1)]; y += h + roof * .5
    s.loft([(0, y + 4.5, 0), (0, y + 9, 0)], [.5, .05], g, METAL, 6); s.box(0, 1, 7.9, 3.2, 4, .4, g, METAL); s.box(0, 1, 8.1, 2.3, 3.4, .4, '3a2417', WOOD); steps(s, 0, 12, 5, 1, 2.4, 3, '8a857a')
    for i in range(30): a = tau * i / 30; s.loft([(sin(a) * 17, 5.4 + .5 * (i % 2), cos(a) * 11), (sin(a + tau / 30) * 17, 5.4 + .5 * ((i + 1) % 2), cos(a + tau / 30) * 11)], [.16, .16], G, METAL, 4)
    with s.push(27, 0, 8):   # The evergreen by the spring.
        s.loft([(0, -1, 0), (.8, 6, 0), (.2, 13, .4)], [2, 1.2, .5], '5a4029', WOOD, 9)
        for i in range(24): a = i * 2.4; q = 1.6 + (i % 5) * 1.5; s.blob(sin(a) * q, 9 + (i % 7) * 1.6, cos(a) * q, 2.7, r.choice(['2f5a34', '3d6b38', '28502f']))
        s.lathe(-6, -.2, 5, [(2.2, 0), (2.2, 1), (1.7, 1)], '77756c', ROCK, 9); s.lathe(-6, .6, 5, [(1.7, 0), (1.7, .1)], '3f6f7c', WATER, 9)
    for i in range(18): a = tau * i / 18; s.box(-29 + sin(a) * 4 * (1 - .5 * abs(cos(a))), -.3, 4 + cos(a) * 14, 1, 1.4 + 1.6 * abs(cos(a)) ** 4, .8, '8b897f', ROCK, yaw=a)
    for x, z in ((-12, 18), (9, 19), (16, -16)): s.box(x, -.3, z, 2, 3.6, .7, '8b8a80', ROCK, top=.7); s.box(x, .8, z + .4, 1.1, 1.8, .1, 'b0402e')
    [torch(s, x, 12, 0, 2) for x in (-5, 5)]; folk(s, 14, 14, 4, z=17, col=('7a4a35', '3f5a70', '8a7a4a', 'b0a58a'))
def athos():
    s = fresh("Mount Athos", 1.4, 24); c = 'd6c6a2'; w = 'efe6d0'; red = 'a83e2e'; W, D = 74, 50
    s.box(0, -14, 0, W + 4, 14.4, D + 4, 'b3a68a', STONE, top=.95)
    for x, z, a, b, h in ((0, -D / 2 + 4, W, 9, 21), (-W / 2 + 4, 0, 9, D, 18), (W / 2 - 4, 0, 9, D, 19), (0, D / 2 - 4, W, 9, 15)):
        s.box(x, 0, z, a, h, b, c, STONE); s.box(x, h * .55, z, a * 1.01, h * .45, b * 1.02, w, FACADE); s.gable(x, h + .4, z, min(a, b), 3, max(a, b), 'b5613c', TILE, yaw=pi / 2 if a > b else 0)
    # Timber balconies hang over the drop.
    for i in range(9): x = -30 + i * 7.5; cc = ('b5533a', '3f7a94', 'd9a94a', '6f8a52')[i % 4]; s.box(x, 9, D / 2 + 1.6, 5.8, 4, 3.2, cc, FACADE); s.box(x, 13, D / 2 + 1.7, 6.2, .5, 3.8, CLAY, TILE); [s.rod((x + q, 9, D / 2 + 3), (x + q, 5.4, D / 2), .2, OAK, WOOD, n=4) for q in (-2.4, 2.4)]
    for i in range(6): z = -18 + i * 7; [s.box(q * (W / 2 + 1.4), 11, z, 3, 4, 5.4, ('3f7a94', 'b5533a')[i % 2], FACADE) or s.box(q * (W / 2 + 1.5), 15, z, 3.6, .5, 5.8, CLAY, TILE) for q in (-1, 1)]
    s.box(-W / 2 + 7, 0, -D / 2 + 6, 13, 34, 13, 'cbbb97', STONE, top=.96); battlements(s, -W / 2 + 7, -D / 2 + 6, 12.6, 12.6, 34, c, 5, 2); [s.box(-W / 2 + 7 + q, 24, -D / 2 + 12.4, 1, 3, .3, DARK) for q in (-2.6, 2.6)]
    s.box(4, 0, -1, 24, 10, 14, red, PLASTER); s.gable(4, 10, -1, 7, 2.4, 25, '6f7f86', METAL, yaw=pi / 2)
    for x, z, r, h in ((4, -1, 4, 14), (-5, -5, 2.3, 11.5), (-5, 3, 2.3, 11.5), (13, -5, 2.3, 11.5), (13, 3, 2.3, 11.5)): s.lathe(x, 10, z, [(r, 0), (r, h - 10), (r * 1.1, h - 9.7)], red, FACADE, 10); s.dome(x, h + .2, z, r * 1.06, r * .8, '6f7f86', METAL, 12, 5); s.rod((x, h + r * .8, z), (x, h + r * .8 + 2.2, z), .12, G, METAL); s.box(x, h + r * .8 + 1.5, z, 1, .22, .22, G, METAL)
    for q in (-1, 1): arcade(s, 0, 0, q * (D / 2 - 9), W - 18, 6, 11, w); arcade(s, q * (W / 2 - 9), 0, 0, D - 18, 6, 8, w, pi / 2)
    for i in range(7): x = -30 + i * 10; s.box(x, 18, -D / 2 + 8.6, 1.4, 5, 1.4, 'cbbb97', STONE); s.box(x, 23, -D / 2 + 8.6, 2, .5, 2, CLAY, TILE)
    s.lathe(-13, 0, -2, [(3, 0), (3, 1), (2.6, 1)], w, STONE, 12); s.lathe(-13, .7, -2, [(2.6, 0), (2.6, .05)], '4f9a98', WATER, 12); [s.cyl(-13 + sin(a) * 2.8, 0, -2 + cos(a) * 2.8, .2, 4, w, STONE, 6) for a in [tau * i / 8 for i in range(8)]]; s.dome(-13, 4, -2, 3.2, 2, 'a83e2e', TILE, 12, 4)
    s.tree(-20, 0, 8, 11, 'cypress'); s.tree(24, 0, 9, 10, 'cypress'); s.tree(-14, 0, 10, 8, 'cypress'); s.arch(12, 0, D / 2 + .8, 6, 8, 1.4, 'e6d9b8', STONE); s.box(12, 0, D / 2 + .5, 3.4, 5, .5, DARK)
    folk(s, 10, 15, 3, z=10, col=('1f1f22', '2a2a2e'))
def ellora():
    s = fresh("Ellora Caves", 1.65, 25); c = '8c7b69'; d = '6f6155'; hi = 'a3917c'
    # Kailasa temple, hewn down out of the hillside; the cliff around the court is the land.
    s.box(0, -.4, -6, 30, 8.4, 46, d, STONE, top=.97); [s.box(0, y, -6, 31.4, .7, 47.4, hi, STONE) for y in (1.4, 6.8)]
    for i in range(12):
        z = -26 + i * 3.8
        for q in (-1, 1):   # Elephants carry the whole temple on their backs.
            with s.push(q * 15.6, 1.6, z, q * pi / 2): s.loft([(0, 2, -1.4), (0, 2.4, 0), (0, 3, .9)], [(.9, 1), (1.2, 1.3), (.8, .9)], hi, ROCK, 7); s.loft([(0, 3, 1.2), (0, 1.8, 2), (0, .4, 1.8)], [.4, .28, .14], hi, ROCK, 5); [s.cyl(x, 0, zz, .4, 1.8, hi, ROCK, 5) for x in (-.6, .6) for zz in (-.8, .5)]
    y = 8; s.box(0, y, 2, 20, 7, 20, c, FACADE); s.box(0, y + 7, 2, 22, 1, 22, hi, STONE); s.lathe(0, y + 8, 2, [(6.4, 0), (6, .8), (3, 1.4), (1, 2.6)], hi, STONE, 16); [s.box(sin(a) * 4.6, y + 8.2, 2 + cos(a) * 4.6, 1.6, 1.4, 1.6, c, STONE, yaw=a) for a in (.78, 2.35, 3.93, 5.5)]
    [s.column(x, y, 13.6, .8, 6.6, hi, 8) for x in (-7, -2.6, 2.6, 7)]
    for q in range(5):
        w = 17 - q * 3; yy = y + 5.4 * q * .92; s.box(0, yy, -18, w, 4.4, w, c, STONE, top=.93); s.box(0, yy + 4.2, -18, w * 1.05, .8, w * 1.05, hi, STONE)
        for a in range(4):
            with s.push(0, 0, -18, a * pi / 2): [s.box(w * k, yy + .4, w * .48, w * .15, 3.4, 1, hi, STONE, top=.7) for k in (-.36, -.12, .12, .36)]
    s.lathe(0, y + 25, -18, [(2.6, 0), (3, 1.4), (2.2, 3), (.6, 3.8), (.05, 6)], hi, STONE, 8); [shikhara(s, x, y, z, 1.9, 8, c, 5, hi) for x in (-11.5, 11.5) for z in (-24, -10)]
    s.box(0, 0, 26, 11, 8, 11, d, STONE); s.box(0, y, 26, 9, 5, 9, c, FACADE); s.hip(0, y + 5, 26, 10, 2.6, 10, hi, STONE); s.box(0, 6.6, 18.4, 4, 1.4, 6, hi, STONE); s.box(0, 0, 40, 40, 9, 4, d, STONE); s.box(0, 0, 42.2, 5, 6, .4, DARK); [s.box(x, 9, 40, 4, 2.4, 4, hi, STONE, top=.6) for x in (-15, -8, 0, 8, 15)]
    for x in (-13, 13): s.box(x, 0, 27, 2.4, 14, 2.4, c, STONE, top=.8); s.box(x, 14, 27, 3, 1, 3, hi, STONE); s.lathe(x, 15, 27, [(1.2, 0), (1.4, .8), (.05, 3.4)], hi, STONE, 8); s.loft([(x, 1.8, 33), (x, 2.8, 35), (x, 3.6, 36.4)], [(1.3, 1.4), (1.7, 1.8), (1.1, 1.2)], hi, ROCK, 8)
    for q in (-1, 1): [s.box(q * 23.6, 0, -24 + i * 6, 1.8, 7, 1.8, hi, STONE) for i in range(9)]; s.box(q * 25, 7, 0, 5, 1.4, 52, d, STONE); s.box(q * 26.4, 0, 0, 1, 7, 52, '2b2420')
    folk(s, 16, 20, 1.6, z=33, col=('d98a35', 'c23f4a', 'efe6d2')); [torch(s, x, 38) for x in (-5, 5)]
def marae():
    s = fresh("Taputapuātea", 1.7, 26); r = s.rng; c = '55524c'; co = 'e2dccb'
    s.box(0, -.8, 0, 58, 1.1, 38, '6a665d', ROCK)
    for i in range(170): s.box(r.uniform(-28, 28), .2, r.uniform(-18, 18), r.uniform(1.4, 3), .2, r.uniform(1.2, 2.4), mix('77736a', '4a4741', r.random()), ROCK, yaw=r.random() * 3)
    s.box(0, 0, -15.5, 44, 2.6, 6.4, c, ROCK)
    for i in range(21): x = -21.5 + i * 2.15; h = r.uniform(3, 4.4); [s.box(x, 0, z, 1.9, h, .6, mix(co, 'a8a290', r.random() * .6), ROCK, top=.88, yaw=r.uniform(-.05, .05)) for z in (-12.2, -18.8)]
    for i in range(9):   # Carved boards stand over the altar.
        x = -18 + i * 4.5; h = 6.5 + (i % 3) * 1.4; s.box(x, 2.4, -15.5, 1.1, h, .3, 'a8452c', WOOD); s.box(x, 2.4 + h, -15.5, 1.7, 1.6, .35, ('e2c25a', '2b2420')[i % 2], WOOD); [s.box(x, 3.4 + q * 1.7, -15.3, .7, .8, .1, '2b2420', WOOD) for q in range(int(h / 1.8))]
    for i in range(14): s.box(r.uniform(-25, 25), .2, r.uniform(-6, 15), .9, r.uniform(1.6, 2.6), .6, c, ROCK, top=.8, yaw=r.random())
    s.box(0, 0, -4, 7, .5, 4, '8a6a45', WOOD); [s.cyl(x, .3, z, .3, 2, OAK, WOOD, 5) for x in (-3, 3) for z in (-5.6, -2.4)]; s.box(0, 2.3, -4, 7, .3, 4, '8a6a45', WOOD); [s.blob(q, 2.9, -4, .6, k, LEAF) for q, k in ((-2, 'd9a93a'), (0, 'b5533a'), (2, '6f8a3a'))]
    def fare(x, z, w, yaw):
        with s.push(x, 0, z, yaw): s.box(0, 0, 0, w, .5, 5, '6a665d', ROCK); [s.cyl(i * w / 2 * .9, .4, j * 2.1, .2, 3, OAK, WOOD, 5) for i in (-1, -.3, .3, 1) for j in (-1, 1)]; s.box(0, .4, -.4, w * .8, 2.6, 3.4, 'b29a62', THATCH); s.hip(0, 3.2, 0, w * 1.15, 4, 6.6, 'a08a52', THATCH, ridge=.1)
    fare(-34, 8, 12, .5); fare(35, 6, 13, -.4); fare(33, -12, 9, -1); fare(-35, -8, 8, 1.2)
    for z in (28, 36):   # Voyaging canoes drawn up on the shore.
        for q in (-1, 1): s.loft([(-9, 2.2, z + q * 1.7), (-6, .7, z + q * 1.7), (0, .4, z + q * 1.7), (6, .7, z + q * 1.7), (9.5, 3, z + q * 1.7)], [(.1, .3), (.7, .7), (.8, .8), (.7, .7), (.1, .3)], '7a4a2a', WOOD, 8, fine=2)
        s.box(0, 1.2, z, 9, .25, 4.4, 'a98a55', WOOD); s.cyl(1, 1.2, z, .16, 10, OAK, WOOD, 5); s.sheet([(1, 11, z), (1, 3, z), (-5, 4, z + .4), (-3.6, 10.6, z + .3)], [(0, 1, 2, 3)], 'd2b984', THATCH, (0, 0, 1))
    [torch(s, x, z, 0, 2) for x in (-24, 24) for z in (-9, 14)]; folk(s, 20, 20, 7, z=8, col=('b5402e', 'd9a93a', '8a5a3a', 'e2dccb'))

# Pieces the grounds and the towns are dressed with ------------------------------------------------
def ishtar():
    """Babylon's walls: glazed blue brick with gold bands and cream lions, and the gate of Ishtar."""
    B = '2458b4'; D = '1b4690'; G = 'e0b048'; W = 'f1e6cc'; L = 'c9a46a'
    def p(name): s = Shape(name, 7); OUT.append(s); s.k = 1; s.dy = 0; s.prop = True; return s
    def crown(s, w, y, z, n, d=.0035):
        for q in range(n): x = (q + .5) / n * w - w / 2; s.box(x, y, z, w / n * .62, .004, d, B, TILE); s.box(x, y + .004, z, w / n * .3, .0026, d, B, TILE)
    def beasts(s, w, y, z, n):
        for q in range(n): x = (q + .5) / n * w - w / 2; s.box(x, y, z, .0062, .0024, .0012, W, PLASTER); s.box(x + .0035, y + .0016, z, .0022, .0026, .0014, L, PLASTER); [s.box(x + a, y - .0024, z, .001, .0026, .0011, W, PLASTER) for a in (-.0024, .0024)]
    s = p("Glazed wall"); s.box(0, -.05, 0, .062, .054, .012, 'b59a72', STONE); s.box(0, .004, 0, .062, .024, .0105, B, STONE)
    for y in (.0055, .0235): s.box(0, y, 0, .0622, .0016, .0112, G, PLASTER)
    [beasts(s, .056, .013, q * .0055, 4) for q in (-1, 1)]; [crown(s, .062, .028, q * .0036, 6) for q in (-1, 1)]
    s = p("Glazed tower"); s.box(0, -.05, 0, .026, .054, .026, 'b59a72', STONE); s.box(0, .004, 0, .0235, .044, .0235, B, STONE)
    for y in (.006, .022, .044): s.box(0, y, 0, .0245, .0018, .0245, G, PLASTER)
    s.box(0, .048, 0, .0265, .004, .0265, D, STONE); [crown(s, .0265, .052, q * .0115, 4) for q in (-1, 1)]
    for a in (0, pi / 2, pi, -pi / 2):
        with s.push(yaw=a): beasts(s, .02, .013, .012, 2); beasts(s, .02, .031, .012, 2); s.box(-.012, .052, 0, .0035, .004, .006, B, TILE)
    s = p("Ishtar Gate")
    for q in (-1, 1):
        x = q * .026; s.box(x, -.05, 0, .025, .054, .034, 'b59a72', STONE); s.box(x, .004, 0, .023, .07, .032, B, STONE)
        for y in (.006, .026, .046, .068): s.box(x, y, 0, .0238, .002, .0328, G, PLASTER)
        for z in (-1, 1):
            for y in (.014, .034, .055):
                with s.push(x=x): beasts(s, .019, y, z * .0163, 2)
        s.box(x, .074, 0, .026, .004, .035, D, STONE)
        with s.push(x=x): [crown(s, .026, .078, z * .0155, 4) for z in (-1, 1)]
        for z in (-1, 1): [s.box(x + a * .0112, .078, z * .005, .0035, .006, .005, B, TILE) for a in (-1, 1)]
    s.box(0, -.05, 0, .03, .051, .03, 'cbb88c', STONE); s.arch(0, .001, 0, .03, .05, .026, B, STONE, hole=.62); s.box(0, .05, 0, .03, .006, .027, B, STONE); s.box(0, .056, 0, .031, .002, .028, G, PLASTER)
    [crown(s, .029, .058, z * .012, 5) for z in (-1, 1)]; s.box(0, .001, .0, .0186, .034, .003, '5a3c22', WOOD)
    [s.dot(-.012 + .006 * i, .053, z * .0142, .0014, G, METAL) for i in range(5) for z in (-1, 1)]
    s.box(0, -.04, .045, .02, .0425, .06, 'd2c096', STONE)

def props():
    def p(name, seed=1): s = Shape(name, seed); OUT.append(s); s.k = 1; s.dy = 0; s.prop = True; s.push(k=U * 1.35); return s
    def beast(s, c, neck, hump):
        s.loft([(0, 1.5, -1), (0, 1.62, 0), (0, 1.5, .8)], [(.36, .4), (.46, .46), (.36, .4)], c, FUR, 8, fine=2)
        if hump: s.blob(0, 2.1, -.1, .42, c, FUR)
        for q, (x, z) in enumerate(((-.24, .65), (.24, .65), (-.24, -.8), (.24, -.8))): s.moving(LEG, 1.4 * U * 1.35, (0, pi, pi, 0)[q]); s.cyl(x, 0, z, .1, 1.4, mix(c, DARK, .15), FUR, 5); s.still()
        s.loft([(0, 1.6, .8), (0, 1.5 + neck * .4, 1.25), (0, 1.5 + neck, 1.3)], [.24, .17, .15], c, FUR, 6, fine=2); s.loft([(0, 1.5 + neck, 1.2), (0, 1.55 + neck, 1.55), (0, 1.45 + neck, 1.85)], [.16, .19, .1], c, FUR, 6); [s.box(x, 1.65 + neck, 1.3, .07, .24, .06, c, FUR) for x in (-.1, .1)]
    s = p("~Camel"); s.push(k=1.5); beast(s, 'c49a63', 1, True); s.box(0, 1.75, -.1, 1, .5, .7, 'a8452c', PLAIN)
    s = p("~Llama"); s.push(k=1.25); beast(s, 'e6dac2', .9, False)
    s = p("Well"); s.lathe(0, 0, 0, [(1.4, 0), (1.4, 1), (1.1, 1), (1.1, .7)], 'a29a88', STONE, 10); [s.cyl(x, 0, 0, .12, 3, OAK, WOOD, 5) for x in (-1.2, 1.2)]; s.gable(0, 2.8, 0, 2.4, 1, 2.6, CLAY)
    s = p("Fountain"); s.lathe(0, 0, 0, [(3.4, 0), (3.4, .8), (3, .8), (3, .5)], 'd6ccb6', STONE, 16); s.lathe(0, .5, 0, [(3, 0), (3, .1)], '5f9db0', WATER, 14); s.lathe(0, .4, 0, [(.5, 0), (.3, 1.6), (1.5, 2), (1.5, 2.2), (.3, 2.2), (.2, 3.2), (.8, 3.5)], 'd6ccb6', STONE, 10); s.lathe(0, 3.4, 0, [(.7, 0), (1.3, -1), (1.5, -1.3)], 'cfe6ee', WATER, 9)
    for i, c in enumerate(('b5533a', '3f7a94', 'c9a24e')): s = p("Stall_%d" % i); [s.cyl(x, 0, z, .09, 2.3, OAK, WOOD, 4) for x in (-1.5, 1.5) for z in (-1.1, 1.1)]; [s.box(-1.5 + q * .75, 2.3, 0, .75, .12, 2.8, (c, 'ece2c8')[q % 2], PLAIN) for q in range(5)]; s.box(0, 0, .3, 2.8, .9, 1.2, '9a6f42', WOOD); [s.blob(-1 + q * .5, 1.05, .3, .22, k, CROP) for q, k in enumerate(('c0392b', 'd9a93a', '6f8a3a', 'b5703a', '8a3f5a'))]; s.person(.6, 0, -.7, 1.8, '46657c')
    s = p("Lamp"); s.cyl(0, 0, 0, .12, 4, '2f3438', METAL, 6); s.box(0, 4, 0, .6, .8, .6, 'ffd488', GLOW); s.box(0, 4.8, 0, .8, .2, .8, '2f3438', METAL)
    s = p("Torch"); torch(s, 0, 0, 0, 2.4)
    s = p("Cart"); s.box(0, .9, 0, 1.6, .8, 2.8, '8a6239', WOOD); s.box(0, 1.6, 0, 1.4, .5, 2.5, 'c9a24e', CROP); [s.lathe(x, .8, 0, [(.8, 0), (.8, .01)], '5b3d24', WOOD, 8) if 0 else s.rod((x - .1, .8, .2), (x + .1, .8, .2), .8, '5b3d24', WOOD, n=10) for x in (-1, 1)]; [s.rod((x, 1, 1.4), (x, .5, 3.4), .07, OAK, WOOD, n=4) for x in (-.5, .5)]
    s = p("Jetty"); s.box(0, .9, 5, 3, .3, 14, '8f6d47', WOOD); [s.cyl(x, -3, 0 + i * 3.4, .2, 5, OAK, WOOD, 5) for x in (-1.4, 1.4) for i in range(4)]; s.box(3.4, .9, 11, 4, .3, 3, '8f6d47', WOOD); [s.box(.6, 1.2, z, .8, .8, .8, 'a67a48', WOOD) for z in (3, 4.4)]
    s = p("Statue"); s.box(0, 0, 0, 2.6, .5, 2.6, 'cfc5b0', STONE); s.box(0, .5, 0, 1.6, 2.4, 1.6, 'd9d0bd', STONE); s.person(0, 2.9, 0, 3, '7d9a86')
    s = p("Rowboat"); s.loft([(0, .8, -2.6), (0, .1, -1.4), (0, 0, 0), (0, .1, 1.4), (0, .9, 2.7)], [(.1, .2), (.7, .5), (.9, .55), (.7, .5), (.05, .2)], '7a4a2a', WOOD, 8, fine=2); s.box(0, .5, 0, 1.4, .1, .4, 'a67a48', WOOD); s.person(0, .4, -.6, 1.8, 'b5533a')
    s = p("Kitchen garden"); r = s.rng; [s.box(-3 + q * 1.5, -.3, 0, 1, .55, 7, '5a4430', EARTH) for q in range(5)]; [s.blob(-3 + q * 1.5, .5, -3 + i * 1, .42, k, LEAF, n=5) for q, k in enumerate(('6f8a3a', '4f7a34', '8aa04a', '5f7f3a', 'a8506e')) for i in range(7)]
    s = p("Shade tree"); s.cyl(0, -.5, 0, .3, 3.4, '6a5038', WOOD, 6); [s.blob(sin(i * 2.4) * 1.3 * (i > 0), 4 + (i % 3) * .8, cos(i * 2.4) * 1.3 * (i > 0), 1.7, k) for i, k in enumerate(('4f7a34', '5f8a3c', '42682c', '6d9142', '4a7031'))]
    s = p("Cypress tree"); s.tree(0, -.4, 0, 9, 'cypress')
    s = p("Olive"); s.loft([(0, -.4, 0), (.3, 1, 0), (0, 2, .2)], [.4, .3, .2], '7a6a52', WOOD, 6); [s.blob(sin(i * 2.4) * .9, 2.6 + (i % 2) * .5, cos(i * 2.4) * .9, 1.1, k) for i, k in enumerate(('7f8f62', '92a072', '6f8055', '8a986a'))]
    s = p("Prayer flags"); r = s.rng; [s.cyl(x, -.5, 0, .12, 5, OAK, WOOD, 5) for x in (-7, 7)]
    for i in range(17): t = i / 16; x = -6.6 + 13.2 * t; y = 4.2 - 1.6 * sin(pi * t); s.sheet([(x - .34, y, 0), (x + .34, y, 0), (x + .34, y - .9, .1), (x - .34, y - .9, .1)], [(0, 1, 2, 3)], ('3f6ab0', 'f2efe6', 'b5402e', '4f8a4a', 'd9b04a')[i % 5], PLAIN, (0, 0, 1))
    s = p("Lotus"); r = s.rng; [s.lathe(r.uniform(-4, 4), .02, r.uniform(-4, 4), [(r.uniform(.5, .9), 0), (.01, .04)], '4f7f42', LEAF, 7) for i in range(18)]; [s.lathe(r.uniform(-3.6, 3.6), .1, r.uniform(-3.6, 3.6), [(.1, 0), (.34, .3), (.02, .34)], 'e79ab4', PLAIN, 6) for i in range(7)]
    s = p("Scaffold"); [s.rod((x, 0, z), (x, 10, z), .1, '9a7446', WOOD, n=4) for x in (-3, 0, 3) for z in (-.8, .8)]; [s.box(0, y, 0, 6.6, .16, 1.9, 'b08a55', WOOD) for y in (3.2, 6.4, 9.6)]; s.rod((-3, 0, .8), (0, 6.4, .8), .07, '9a7446', WOOD, n=4); s.rod((3, 3, .8), (0, 9.6, .8), .07, '9a7446', WOOD, n=4); [s.person(x, y, 0, 1.8, k) for x, y, k in ((-1.6, 3.36, 'c9a24e'), (1.2, 6.56, 'a55b42'), (-.6, 9.76, '46657c'))]
    s = p("Crane"); s.box(0, 0, 0, 3.4, .8, 3.4, '7a5a38', WOOD); s.rod((0, .5, 0), (0, 12, 0), .3, '8a6239', WOOD); s.rod((0, 11.6, -2.6), (0, 15, 8), .22, '8a6239', WOOD); [s.rod((x, .6, z), (0, 9, 0), .12, '8a6239', WOOD, n=4) for x in (-1.5, 1.5) for z in (-1.5, 1.5)]; s.rod((0, 14.9, 7.6), (0, 6, 7.6), .05, DARK); s.box(0, 4.8, 7.6, 1.8, 1.3, 1.3, 'd6ccb6', STONE); s.rod((-.3, 3, 0), (.3, 3, 0), 1.6, '8a6239', WOOD, n=12)
    s = p("Footing"); s.box(0, -7, 0, 11, 7.05, 10, 'a3967e', STONE, top=.96)
    s = p("Work yard"); r = s.rng; [s.box(r.uniform(-4, 4), 0, r.uniform(-3, 3), 1.6, 1, 1.1, 'd3c7ae', STONE, yaw=r.random()) for i in range(9)]; [s.rod((-4.4 + i * .4, .3 + (i % 2) * .3, -4), (-4.4 + i * .4, .3 + (i % 2) * .3, 2), .22, '9a7446', WOOD, n=6) for i in range(5)]; [s.person(r.uniform(-4, 4), 0, r.uniform(2.6, 5), 1.8, r.choice(['c9a24e', 'a55b42', '46657c', 'e8dfca'])) for i in range(7)]

def secular():
    """The earlier set, brought to scale and finished."""
    r = random.Random(4)
    s = again(old.stonehenge, .6, lambda p, c: c == EARTH); [s.rock(x, -.01, z, .03, .035, .022, '96907f') for x, z in ((.29, .06), (-.29, -.06))]; [s.person(r.uniform(-.09, .09), 0, r.uniform(-.06, .08), .019, 'eae4d4') for i in range(9)]; s.lathe(0, 0, .02, [(.008, 0), (.01, .006), (.001, .024)], 'ff9d3c', GLOW, 7)
    s = again(old.pyramids, .98, lambda p, c: c in (LEAF, WOOD))
    for x, z, w, h in ((-.07, -.13, .37, .235), (.17, .09, .31, .205), (.32, .28, .13, .08)): s.box(x, h * .945, z, w * .062, h * .075, w * .062, G, METAL, top=.01); s.temple(x + w * .62, 0, z, .05, .05, .022, 'd9c193', 'c9ad74', 4, 4, 1); [s.box(x + q * w * .57, 0, z, .006, .009, w * 1.14, 'cdb07a', STONE) or s.box(x, 0, z + q * w * .57, w * 1.14, .009, .006, 'cdb07a', STONE) for q in (-1, 1) if x < .3 and q * x <= 0 or 1]
    for i in range(3): s.loft([(.36, .006, -.25 + i * .03), (.385, .002, -.25 + i * .03), (.41, .006, -.25 + i * .03)], [(.001, .002), (.006, .004), (.001, .002)], '7a4a2a', WOOD, 7)
    again(old.hanging, .82)
    s = again(old.library, .76); [s.lathe(x, 0, .3, [(.008, 0), (.006, .1), (.0004, .115)], 'c98a6a', STONE, 4) for x in (-.24, .24)]; [s.person(x, .1, .2, .03, 'd8ceb6') for x in (-.23, .23)]
    s = again(old.colossus, .56); [s.box(x, -.08, .24, .035, .1, .12, 'cbbd9c', STONE) for x in (-.12, .12)]; s.box(0, -.08, .13, .4, .075, .05, 'cbbd9c', STONE)
    s = again(old.lighthouse, .86, lambda p, c: c == ROCK); wall(s, 0, 0, .4, .4, .05, .012, 'd8cbab', y=0, gate=.06); s.blob(0, .447, 0, .02, 'ffdf9a', GLOW)
    # Buttresses, string courses, colonnades about the court, store rooms and fuel for the fire.
    for y, w in ((.1, .131), (.16, .126), (.22, .121)): s.box(0, y, 0, w + .008, .005, w + .008, 'efe5cd', STONE)
    for q in (-1, 1):
        for p in (-1, 1): s.box(q * .062, .05, p * .062, .016, .23, .016, 'd3c4a2', STONE, top=.7)
        for i in range(9): s.column(-.13 + i * .0325, .05, q * .15, .0035, .035, 'efe5cd', 7); s.column(q * .15, .05, -.13 + i * .0325, .0035, .035, 'efe5cd', 7)
        s.gable(0, .085, q * .155, .026, .012, .3, 'b8653f', TILE, yaw=pi / 2); s.gable(q * .155, .085, 0, .026, .012, .3, 'b8653f', TILE)
    for i in range(12): a = tau * i / 12; s.box(sin(a) * .046, .4, cos(a) * .046, .004, .02, .004, 'efe5cd', STONE, yaw=a)
    for i in range(10): s.rod((-.12, .052, -.1 + i * .005), (-.08, .052, -.1 + i * .005), .003, OAK, WOOD, n=5)
    for i in range(14): s.person(r.uniform(-.12, .12), .05, r.choice((-1, 1)) * r.uniform(.09, .13), .015, r.choice(['ece4d2', '9c4b3b', '46657c', 'c9a24e']))
    s = again(old.petra, .95)
    # Steps, tombs and an open theatre cut into the same rock, with camels resting before the doors.
    for x, w, h in ((-.17, .05, .12), (.165, .045, .1), (-.23, .04, .085), (.22, .042, .13)):
        s.box(x, -.02, -.05, w, h, .03, 'c97f5c', ROCK); s.box(x, .012, -.034, w * .3, h * .42, .003, '2a1712'); [s.column(x + q * w * .36, .0, -.032, .0035, h * .7, 'dd9a74', 7) for q in (-1, 1)]; s.box(x, h * .72 - .01, -.032, w * 1.05, .006, .008, 'ecb48c', STONE); s.gable(x, h * .72 - .004, -.032, w * .7, .012, .008, 'ecb48c', STONE)
        for i in range(4): s.box(x + (i - 1.5) * w * .22, h - .02, -.036, w * .1, .012, .006, 'ecb48c', STONE)
    for i in range(6): s.box(0, .098 - .0, -.0355, .19 - i * .002, .0016, .004, 'f2c49e', STONE)
    for i in range(16): s.box(-.094 + i * .0125, .1235, -.012, .004, .004, .004, 'f2c49e', STONE)
    for i in range(6): s.person(r.uniform(-.12, .12), 0, r.uniform(.03, .16), .014, r.choice(['e7dcc6', '7c4a33', '3f5a70', 'c9a24e']))
    pass; [s.box(q * .1, .02, -.03, .018, .05, .02, 'c97f5c', STONE) for q in (-1, 1)]
    s = again(old.parthenon, .86, lambda p, c: c in (LEAF, WOOD), -.072)
    with s.push(.29, .072, .02, -pi / 2): s.temple(0, 0, 0, .05, .04, .05, 'e9dfc8', 'cbb793', 4, 3, 2); [s.stairs(0, 0, .06, .05, .03, .012, 4, 'ded0b0') for q in (0,)]
    s = again(old.colosseum, 1.0); [s.rod((sin(tau * i / 40) * .32, .19, cos(tau * i / 40) * .267), (sin(tau * i / 40) * .328, .212, cos(tau * i / 40) * .273), .0012, OAK, WOOD, n=4) for i in range(40)]; [s.sheet([(sin(a) * .325, .207, cos(a) * .27), (sin(a + .15) * .325, .207, cos(a + .15) * .27), (sin(a + .15) * .2, .196, cos(a + .15) * .166), (sin(a) * .2, .196, cos(a) * .166)], [(0, 1, 2, 3)], ('d9cdb0', 'c9b48c')[i % 2], PLAIN, (0, 1, 0)) for i, a in enumerate([tau * i / 40 for i in range(40)]) if i % 10 < 6]
    old.S.clear(); old.wall_pieces()
    for s in list(old.S): s.stack = [np.eye(4)]; s.k = 1; s.dy = 0; OUT.append(s)
    s = OUT[-2]; [s.box(x, .03, q * .057, .02, .006, .006, 'cbbda2', STONE) for x in (-.03, .03) for q in (-1, 1)]; s.lathe(-.04, .128, -.04, [(.008, 0), (.01, .008), (.001, .03)], 'ff9d3c', GLOW, 7); s.box(.0, .0, .06, .03, .05, .01, DARK)
    # Arrow slits, drip courses, a stair on the span and a second roof beam give the wall its age.
    for y in (-.02, .03, .1): s.box(0, y, 0, .117, .003, .117, 'cbbda2', STONE)
    for q in (-1, 1): [s.box(q * .058, .062, x, .003, .024, .012, '2b2520') for x in (-.03, 0, .03)]; [s.cyl(q * .03, .128, p * .03, .003, .036, '8e2f26', WOOD, 6) for p in (-1, 1)]; [s.box(q * .04, .124, x, .034, .004, .004, 'cbbda2', STONE) for x in (-.04, -.02, 0, .02, .04)]
    for i in range(3): s.person(-.03 + i * .03, .128, .044, .016, ('8e2f26', '3f5a70', 'c79a3a')[i])
    s = OUT[-1]
    for i in range(6): s.box(0, .055, -.042 + i * .0166, .036, .0022, .0035, 'd6c8ac', STONE)
    for q in (-1, 1): s.box(q * .0245, .02, 0, .0025, .003, .1, 'cbbda2', STONE); [s.box(q * .0245, -.02 - .03 * k, -.03 + .03 * i, .002, .006, .016, mix('b3a187', '8f7f68', (i + k) % 2 * .6), STONE) for i in range(3) for k in range(2)]; s.box(q * .022, .052, 0, .006, .006, .1, 'bfae92', STONE)
    s = again(old.machu, 1.0)
    with s.push(-.03, 0, .012):   # Temple of the Sun, the ushnu platform and the long stair.
        s.box(-.05, 0, .035, .03, .012, .022, 'a7a28f', STONE); s.box(-.05, .012, .035, .02, .01, .014, 'a7a28f', STONE); [s.box(.075, -.002, .05 + i * .006, .012, .003 + .001 * i, .006, 'b3ae9b', STONE) for i in range(9)]; [s.person(r.uniform(-.08, .08), .006, r.uniform(-.02, .03), .009, r.choice(['b5402e', 'd9a93a', 'e8dfca'])) for i in range(12)]
    for f in (old.inca, old.cloudforest, old.moai): again(f, 1)
    again(old.chichen, .92, lambda p, c: c in (LEAF, WOOD)); s = again(old.potala, 1.02, None, -.12); s.stack = [np.eye(4)]
    for x, z in ((-.22, .19), (.24, .2)): stupa(s, x, .12, z, .016, 'f1ece0', PLASTER, 1.8, 10); s.lathe(x, .15, z, [(.004, 0), (.006, .008), (.0004, .024)], G, METAL, 8)
    s = again(old.castle, .84, None, -.2); s.stack = [np.eye(4)]; [s.box(.17 + i * .012, .2, -.02 + i * .004, .004, .02, .004, 'cbb48c', STONE) for i in range(5)]
    again(old.sophia, .78); s = again(old.angkor, 1.08, green)
    for z, x in ((.36, 0),): [s.box(x + q * .02, -.012, .36, .004, .02, .24, 'a59a82', STONE) for q in (-1, 1)]; s.box(0, -.03, .36, .044, .036, .26, 'b5aa92', STONE)
    again(old.forbidden, 1.0); again(old.taj, .98)
    s = again(old.eiffel, 1.72, lambda p, c: green(p, c) or c in (WOOD, PLAIN) and p[1] < .07 or c == STONE and p[1] < .0025 or c == PLASTER)
    for y in (.05, .12, .24, .36, .5): [s.blob(sin(a) * (.02 + .1 * exp(y)), y, cos(a) * (.02 + .1 * exp(y)), .0022, 'ffd98a', GLOW, n=5) for a in [tau * (i + .5) / 4 for i in range(4)]]
    again(old.liberty, .84, None); s = again(old.hoover, 1); again(old.apollo, 1.0, lambda p, c: c == WATER)
def exp(y): return math.exp(-3.35 * y / .62)

HOLY = [gobekli, delphi, solomon, sepulchre, djenne, samarra, mahabodhi, ghats, ise, harmandir, yazd, heaven, borobudur, shwedagon, karnak, newgrange, lalibela, teotihuacan, uppsala, athos, ellora, marae]
def shade(s): bake([s], 12, reach=.09, deep=.4); return s
if __name__ == "__main__":
    secular()
    for f in HOLY: f()
    sys.modules['monuments'] = sys.modules['__main__']; from monuments_more import MORE
    for f in MORE: f()
    props(); ishtar(); want = [a for a in sys.argv[1:] if a != '--sizes']
    if want: OUT[:] = [s for s in OUT if s.name in want]
    for s in OUT:
        settle(s); tame(s)
        if s.name not in ("Moai", "Cloud forest", "Inca house") and not hasattr(s, 'prop'): lamps(s)
        v = np.array(s.v); print('%-30s %6d  %.2f x %.2f x %.2f  from %.3f' % (s.name, s.tris(), *np.ptp(v, axis=0), v[:, 1].min()))
    if '--sizes' in sys.argv: sys.exit()
    from multiprocessing import Pool
    with Pool(4) as crew: OUT[:] = crew.map(shade, OUT, 1)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/wonders.glb"), OUT)
