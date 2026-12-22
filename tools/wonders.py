"""World wonders. Run with a Python that has bpy: python tools/wonders.py [Name ...]. Writes art/wonders.glb."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
S = []
def wonder(name, seed=1): s = Shape(name, seed); S.append(s); return s

def stonehenge():
    s = wonder("Stonehenge", 4); r = s.rng; g = '9a958a'
    def slab(x, y, z, w, h, d, yaw, lean=0, c=None):
        with s.push(x, y - .01, z, yaw, pitch=lean):
            v = []
            for q in range(4):
                k = [1.06, 1, .95, .84][q]
                for i in range(8):
                    a = tau * (i + .5) / 8; sx = np.sign(cos(a)) * abs(cos(a)) ** .4; sz = np.sign(sin(a)) * abs(sin(a)) ** .4
                    v.append((sx * w / 2 * k * r.uniform(.9, 1.06), h * q / 3 + r.uniform(-1, 1) * h * .012 * (q == 3), sz * d / 2 * k * r.uniform(.86, 1.08)))
            f = [(q * 8 + i, q * 8 + (i + 1) % 8, q * 8 + 8 + (i + 1) % 8, q * 8 + 8 + i) for q in range(3) for i in range(8)] + [tuple(range(8))[::-1], tuple(range(24, 32))]
            s.add(v, f, c or mix(g, r.choice(['7e7a6c', 'a7a293', '87896f']), r.random()), ROCK, jitter=.09)
    n = 30; R = .235
    gone = {3, 11, 12, 13, 17, 21, 22, 24}
    for i in range(n):
        a = tau * i / n
        if i in gone:
            if i % 2: slab(sin(a) * (R + .03), .008, cos(a) * (R + .03), .03, .1, .018, a + 1.2 + r.random(), 1.5)
            continue
        slab(sin(a) * R, 0, cos(a) * R, .034, .118 * r.uniform(.95, 1.03), .018, a, r.uniform(-.04, .04))
        if (i + 1) % n not in gone:
            b = a + pi / n; slab(sin(b) * R, .12, cos(b) * R, .052, .018, .021, b)
    for i, a in enumerate((-1.15, -.6, 0, .6, 1.15)):
        a += pi; x, z = sin(a) * .125, cos(a) * .125; h = .15 + .022 * (2 - abs(i - 2)); ex, ez = cos(a), -sin(a)
        if i == 4: slab(x, 0, z, .044, h, .026, a); slab(x * .7, .012, z * .7, .044, h, .024, a + .4, 1.48); continue
        for q in (-.031, .031): slab(x + ex * q, 0, z + ez * q, .043, h, .026, a, r.uniform(-.03, .03))
        slab(x, h - .004, z, .118, .024, .03, a)
    for i in range(22):
        a = tau * i / 22 + .1
        if r.random() < .72: slab(sin(a) * .18, 0, cos(a) * .18, .014, r.uniform(.03, .055), .012, a, r.uniform(-.2, .2), '6f7a80')
    slab(0, .006, .012, .03, .085, .02, 1.6, 1.52, '8f8272'); slab(.02, 0, .37, .034, .1, .03, .3, .12)
    # The encircling bank and ditch, open to the avenue.
    for j in range(44):
        a = tau * j / 44
        if abs(a - 0) < .16 or a > tau - .16: continue
        with s.push(sin(a) * .335, -.012, cos(a) * .335, a): s.loft([(-.028, 0, 0), (0, .001, 0), (.028, 0, 0)], [(.018, .021)] * 3, '7d8a50', EARTH, 7)

def pyramids():
    s = wonder("Pyramids", 7); r = s.rng; c = 'd9bd86'
    def pyr(x, z, w, h, cap=0, n=22):
        for i in range(n):
            q = 1 - i / n; hh = h / n; ww = w * q
            s.box(x, h * i / n - (.03 if i == 0 else 0), z, ww, hh + (.03 if i == 0 else 0), ww, mix(c, 'b99762', r.uniform(0, .5)), STONE, top=(ww - w / n * .3) / ww)
        if cap:
            q = cap; ww = w * q * 1.06; s.box(x, h * (1 - q), z, ww, h * q * 1.03, ww, 'efe0bd', PLASTER, top=.01)
    pyr(-.07, -.13, .37, .235); pyr(.17, .09, .31, .205, .27, 20); pyr(.32, .28, .13, .08, 0, 11)
    for i in range(3): pyr(-.31 + .012 * i, -.24 + .085 * i, .062, .038, 0, 6); 
    for i in range(3): pyr(.215 + .063 * i, .375, .05, .03, 0, 6)
    # Mastaba tombs, temples and the causeway down to the Sphinx.
    for i in range(5):
        for j in range(3): s.box(-.36 + j * .038, 0, .04 + i * .034, .026, .011, .019, mix(c, 'a58250', r.random() * .5), STONE)
    s.box(.02, -.01, .275, .022, .016, .2, c, STONE, yaw=.52); s.box(.075, -.01, .185, .07, .026, .05, c, STONE)
    with s.push(-.06, 0, .36, -.62):
        s.box(0, -.01, 0, .075, .012, .17, 'cdb07a', STONE); s.box(0, -.01, .115, .1, .03, .05, 'cbb07c', STONE)
        s.loft([(0, .024, -.07), (0, .032, -.045), (0, .034, 0), (0, .037, .035), (0, .04, .046)], [(.018, .015), (.024, .023), (.02, .021), (.022, .025), (.012, .018)], 'c9a873', ROCK, 10, fine=2)
        for x in (-.016, .016): s.loft([(x, .011, .03), (x, .009, .075), (x, .008, .092)], [(.007, .009), (.006, .007), (.005, .005)], 'c9a873', ROCK, 6); s.loft([(x * 1.2, .018, -.06), (x * 1.35, .013, -.03)], [.012, .009], 'c9a873', ROCK, 6)
        s.loft([(0, .045, .048), (0, .058, .05), (0, .07, .05), (0, .077, .047)], [(.011, .011), (.013, .013), (.012, .012), (.004, .005)], 'cfae7a', ROCK, 10)
        s.loft([(0, .038, .04), (0, .058, .042), (0, .075, .043)], [(.024, .007), (.022, .01), (.009, .008)], 'bd9a63', STONE, 8)
    for p in ((-.2, .3), (-.24, .34), (-.02, .4), (.03, .385)): s.tree(p[0], 0, p[1], .04, 'palm')

def hanging():
    s = wonder("Hanging Gardens", 11); r = s.rng; c = 'c89f6c'
    W = .56; H = .068; levels = 5
    for i in range(levels):
        w = W * (1 - i * .175); d = w * .82; y = H * i
        s.box(0, y - (.04 if i == 0 else 0), 0, w - .03, H + (.04 if i == 0 else 0), d - .03, mix(c, '8c6240', .35), STONE)
        n = max(3, int(w / .062))
        for q in range(n):
            x = (q + .5) / n * w - w / 2
            for z, yaw in ((d / 2 - .006, 0), (-d / 2 + .006, pi)): s.arch(x, y, z, w / n, H, .02, mix(c, 'dcb987', r.random() * .5), STONE, yaw)
        m = max(3, int(d / .062))
        for q in range(m):
            z = (q + .5) / m * d - d / 2
            for x in (w / 2 - .006, -w / 2 + .006): s.arch(x, y, z, d / m, H, .02, c, STONE, pi / 2)
        s.box(0, y + H, 0, w, .007, d, 'ddc196', STONE); s.box(0, y + H + .005, 0, w - .02, .007, d - .02, '5e7038', LEAF)
        # Planting on each terrace spills over the parapet.
        inner = w * .82 if i < levels - 1 else 0
        for q in range(int(60 * (1 - i * .16))):
            a = r.random() * tau; k = max(abs(cos(a)), abs(sin(a))); e = r.uniform(.88, .99); x, z = cos(a) / k * w / 2 * e, sin(a) / k * d / 2 * e
            if i == levels - 1: x *= r.random(); z *= r.random()
            t = r.random()
            if t < .22: s.tree(x * .95, y + H + .008, z * .95, r.uniform(.045, .07), r.choice(['round', 'cypress', 'palm', 'round']))
            else: s.blob(x, y + H + .012, z, r.uniform(.008, .016), r.choice(['4f6d2e', '688a3a', '3e5c2c', '7c9142', 'a8506e', 'd08a4a']))
        for q in range(26 - i * 4):
            x = r.uniform(-w / 2, w / 2); z = d / 2 + .006; l = r.uniform(.015, .045)
            s.loft([(x, y + H + .01, z - .008), (x + r.uniform(-.004, .004), y + H - l * .4, z + .004), (x, y + H - l, z + .003)], [.006, .007, .001], r.choice(['55732f', '6d8b3b', '47632c']), LEAF, 5)
    for x in (-.1, .1):
        for i in range(levels - 1):
            w = W * (1 - i * .175); d = w * .82; y = H * i; s.box(x, y, d / 2 + .004, .012, H + .01, .004, 'c9e4ea', WATER)
    for i in range(12): s.box(0, 0, W * .41 + .075 - i * .0062, .075, .0055 * (i + 1), .0065, 'dcc194', STONE)
    s.box(0, -.01, W * .41 + .1, .3, .014, .06, '6fa5a5', WATER); s.box(0, -.012, W * .41 + .1, .32, .014, .08, 'dcc194', STONE)
    y = H * levels; s.lathe(0, y, 0, [(.045, 0), (.043, .035), (.05, .037), (.044, .05), (.025, .066), (.002, .072)], '3f7f96', TILE, 12)

def library():
    s = wonder("Great Library", 3); r = s.rng; c = 'e6d9bd'; roof = 'b0613f'
    for i in range(3): s.box(0, -.03 + i * .008, 0, .62 - i * .02, .038, .5 - i * .02, 'd3c5a6', STONE)
    y = .023
    # Colonnaded court with a pool and garden, halls on every side, a domed reading room behind.
    for x in (-.235, .235): s.box(x, y, .02, .085, .072, .36, c, FACADE); s.gable(x, y + .074, .02, .085, .028, .36, roof)
    s.box(0, y, -.165, .55, .085, .1, c, FACADE); s.gable(0, y + .087, -.165, .1, .034, .55, roof, yaw=pi / 2)
    s.colonnade(0, y, .035, .34, .27, .058, .0055, 13, 10, c); 
    for x in (-.178, .178): s.box(x, y + .058, .035, .03, .008, .3, c, STONE); s.box(x, y + .066, .035, .034, .005, .3, roof, TILE)
    for z in (-.107, .177): s.box(0, y + .058, z, .36, .008, .03, c, STONE); s.box(0, y + .066, z, .37, .005, .034, roof, TILE)
    s.temple(0, y, .215, .19, .1, .115, c, roof, 6, 4, 3)
    s.lathe(0, y, -.165, [(.082, 0), (.08, .115), (.088, .119), (.088, .127)], c, STONE, 24)
    for i in range(16): a = tau * i / 16; s.column(sin(a) * .088, y + .08, -.165 + cos(a) * .088, .004, .04, c)
    s.dome(0, y + .127, -.165, .08, .062, '5f8f86', METAL, 24); s.cyl(0, y + .187, -.165, .008, .012, 'd9b25a', METAL, 8)
    s.box(0, y - .002, .03, .13, .006, .1, '9b8f78', STONE); s.box(0, y + .001, .03, .115, .005, .086, '5d9aa2', WATER)
    for x, z in ((-.12, -.06), (.12, -.06), (-.12, .13), (.12, .13), (-.12, .035), (.12, .035)): s.tree(x, y, z, .065, 'palm' if z != .035 else 'cypress')
    for x in (-.06, .06): s.box(x, y, .29, .014, .016, .014, c, STONE); s.person(x, y + .016, .29, .035, 'c7ab74')
    for i in range(7): s.person(r.uniform(-.24, .24), y, .27 + r.uniform(0, .02), .014, r.choice(['e8e0cc', 'a55b42', '587a8c']))

def colossus():
    s = wonder("Colossus", 5); b = 'b98647'; hi = 'd5a860'
    for i in range(4): s.box(0, -.05 + i * .02 if i else -.08, 0, .34 - i * .035, .05 if i else .08, .3 - i * .035, 'd4c7a9', STONE)
    y = .06
    s.cyl(0, y, 0, .085, .045, 'e2d7bc', STONE, 16, .08); y = .105
    with s.push(0, y, 0, .25):
        # Contrapposto: weight on the right leg, torch raised, cloak falling behind to the plinth.
        s.loft([(.026, 0, .012), (.026, .03, .004), (.028, .085, .008), (.03, .11, .012), (.026, .165, .004), (.02, .205, 0)], [(.012, .017), (.0125, .013), (.021, .022), (.018, .019), (.029, .03), (.03, .032)], b, METAL, 12, fine=3)
        s.loft([(-.04, 0, .03), (-.038, .03, .018), (-.036, .085, .022), (-.034, .11, .028), (-.028, .165, .016), (-.02, .205, .002)], [(.012, .018), (.0125, .013), (.021, .022), (.018, .019), (.029, .03), (.03, .032)], b, METAL, 12, fine=3)
        for x, z in ((.026, .02), (-.04, .04)): s.loft([(x, .006, z - .02), (x, .008, z + .006), (x, .004, z + .026)], [(.011, .008), (.013, .008), (.009, .004)], b, METAL, 8)
        s.loft([(.002, .185, 0), (.002, .215, .002), (.004, .245, .004), (.004, .285, .006), (.004, .318, .002), (.004, .334, 0)], [(.042, .03), (.047, .035), (.04, .03), (.054, .037), (.058, .032), (.024, .02)], hi, METAL, 14, fine=3)
        s.loft([(.004, .195, .002), (.004, .175, .004), (0, .13, .008)], [(.05, .038), (.055, .044), (.06, .046)], 'a9773c', METAL, 14, fine=2)
        s.loft([(.004, .325, 0), (.004, .347, .002)], [.016, .014], b, METAL, 8)
        s.loft([(.004, .343, .004), (.004, .357, .007), (.004, .376, .006), (.004, .392, .003), (.004, .398, 0)], [(.012, .014), (.017, .02), (.0185, .021), (.014, .016), (.003, .003)], hi, METAL, 12, fine=2)
        s.loft([(.004, .364, .028), (.004, .37, .024)], [.003, .004], hi, METAL, 5)
        for i in range(9): a = pi * (i / 8 - .5) * 1.25; s.rod((.004 + sin(a) * .018, .384 + cos(a) * .009, .002), (.004 + sin(a) * .046, .386 + cos(a) * .046, -.002), .0035, 'f1c969', METAL, .0004, 4)
        s.loft([(.058, .312, 0), (.082, .33, .004), (.09, .375, .012), (.082, .43, .016)], [.02, .016, .0135, .009], b, METAL, 9, fine=3)
        s.lathe(.082, .43, .016, [(.006, -.012), (.007, .01), (.017, .026), (.015, .03)], hi, METAL, 10); s.lathe(.082, .458, .016, [(.012, 0), (.017, .014), (.009, .034), (.001, .058)], 'ffb04a', GLOW, 8)
        s.loft([(-.052, .31, 0), (-.074, .27, -.008), (-.07, .225, .01), (-.05, .205, .032)], [.02, .0155, .0125, .009], b, METAL, 9, fine=3)
        s.loft([(-.05, .318, -.02), (-.066, .26, -.03), (-.075, .17, -.034), (-.078, .08, -.032), (-.075, 0, -.03)], [(.02, .008), (.03, .01), (.034, .012), (.038, .015), (.04, .018)], '9d7038', METAL, 10, fine=3)
    for sx in (-1, 1): s.box(sx * .15, -.05, .16, .03, .075, .03, 'd4c7a9', STONE); s.lathe(sx * .15, .025, .16, [(.01, 0), (.014, .012), (.002, .03)], 'ffb04a', GLOW, 7)

def lighthouse():
    s = wonder("Great Lighthouse", 9); c = 'e2d6bb'; r = s.rng
    s.box(0, -.09, 0, .36, .1, .36, 'b9a98a', STONE); s.box(0, .008, 0, .34, .035, .34, c, STONE); s.box(0, .043, 0, .355, .007, .355, 'efe5cd', STONE)
    for sx in (-1, 1):
        for sz in (-1, 1): s.box(sx * .165, .0, sz * .165, .045, .07, .045, c, STONE); s.hip(sx * .165, .07, sz * .165, .045, .022, .045, 'b8653f', TILE)
    y = .05; s.box(0, y, 0, .135, .235, .135, c, FACADE, top=.84); s.box(0, y + .235, 0, .127, .012, .127, 'efe5cd', STONE)
    for sx in (-1, 1):
        for sz in (-1, 1): s.lathe(sx * .055, y + .247, sz * .055, [(.004, 0), (.008, .012), (.002, .026)], 'b98a4a', METAL, 6)
    s.lathe(0, y + .247, 0, [(.053, 0), (.053, 0), (.044, .115), (.05, .118), (.05, .124)], c, FACADE, 8, False)
    s.lathe(0, y + .371, 0, [(.031, 0), (.027, .05), (.034, .054), (.034, .058)], c, STONE, 14)
    for i in range(8): a = tau * i / 8; s.column(sin(a) * .024, y + .429, cos(a) * .024, .003, .034, c, 6)
    s.lathe(0, y + .429, 0, [(.012, 0), (.015, .012), (.008, .026), (.001, .036)], 'ffb850', GLOW, 8)
    s.dome(0, y + .463, 0, .03, .024, 'b98a4a', METAL, 14); s.person(0, y + .487, 0, .036, 'd8ae5c')
    for i in range(20): s.box(0, .043 - .0045 * i, .18 + .006 * i, .05, .006, .007, 'efe5cd', STONE)
    s.box(.0, y, .068, .024, .04, .004, '35281f', WOOD); s.arch(0, .008, .172, .06, .05, .012, c)
    for x, z, a in ((-.26, .16, .4), (.27, .05, -.6), (-.27, -.12, 1.2)): s.rock(x, -.05, z, .1, .07, .08, '8d8371', yaw=a)

def petra():
    s = wonder("Petra", 21); r = s.rng; c = 'd68f69'; hi = 'ecb48c'
    # Only the carving: the cliff it is cut into is the terrain itself.
    s.box(0, -.04, -.072, .215, .34, .05, 'bd6f50', ROCK)
    z = -.045; y = 0; W = .2
    for i in range(4): s.box(0, -.03 + i * .006, z + .055 - i * .01, W + .05 - i * .012, .034, .05, hi, STONE)
    y = .02
    for i in range(6): s.column(-W / 2 + .012 + (W - .024) * i / 5, y, z + .018, .0085, .105, mix(hi, 'e8b48c', .4), 9)
    s.box(0, y, z - .004, W, .105, .02, mix(c, '7d3f30', .25), STONE); s.box(0, y, z + .0075, .036, .074, .003, '2a1712')
    for x in (-.055, .055): s.box(x, y, z + .0075, .018, .045, .003, '3a1f18')
    s.box(0, y + .105, z + .01, W + .012, .016, .04, hi, STONE); s.box(0, y + .121, z + .01, W + .02, .005, .046, 'e8b48c', STONE)
    s.gable(0, y + .128, z + .01, W * .52, .03, .042, hi, STONE, over=.02)
    y2 = y + .132
    for sx in (-1, 1):
        s.box(sx * .074, y2, z, .048, .078, .026, c, STONE)
        for q in (-.019, .019): s.column(sx * .074 + q, y2, z + .017, .006, .075, hi, 8)
        s.box(sx * .074, y2 + .076, z + .004, .055, .009, .034, hi, STONE)
        s.add([(sx * .102, y2 + .084, z - .01), (sx * .102, y2 + .084, z + .02), (sx * .047, y2 + .084, z + .02), (sx * .047, y2 + .084, z - .01), (sx * .047, y2 + .108, z + .02), (sx * .047, y2 + .108, z - .01)], [(0, 1, 2, 3), (1, 4, 2), (0, 3, 5), (0, 5, 4, 1), (2, 4, 5, 3)], hi, STONE)
    s.cyl(0, y2, z + .004, .022, .076, c, STONE, 14)
    for i in range(7): a = -pi / 2 + pi * i / 6; s.column(sin(a) * .027, y2, z + .004 + cos(a) * .027, .005, .074, hi, 7)
    s.lathe(0, y2 + .074, z + .004, [(.034, 0), (.034, .009), (.03, .011), (.006, .032), (.005, .037), (.009, .042), (.007, .052), (.001, .056)], hi, STONE, 14)
    for i in range(5): s.person(r.uniform(-.09, .1), 0, r.uniform(.06, .24), .015, r.choice(['e7dcc6', '7c4a33', '3f5a70']))

def parthenon():
    s = wonder("Parthenon", 13); r = s.rng; c = 'e9dfc8'; m = 'ded0b0'
    # Acropolis rock with retaining walls under the temple platform.
    n = 22; v = []; f = []
    shape = [(.36 * (1 + .08 * sin(3 * tau * i / n + 1)) * (1.08 if i % 2 else 1), .27 * (1 + .1 * sin(2 * tau * i / n))) for i in range(n)]
    for i in range(n):
        a, b = tau * i / n, tau * (i + 1) / n; k = .96
        p, q = ((sin(a) * shape[i][0] * k, cos(a) * shape[i][1] * k), (sin(b) * shape[(i + 1) % n][0] * k, cos(b) * shape[(i + 1) % n][1] * k))
        l = math.dist(p, q); s.box((p[0] + q[0]) / 2, .045, (p[1] + q[1]) / 2, l * 1.05, .042, .012, 'cbbb97', STONE, yaw=math.atan2(q[0] - p[0], q[1] - p[1]) + pi / 2)
    y = .075
    with s.push(.02, y, -.03, pi / 2 + .12):
        w, d, h = .17, .36, .092
        for i in range(3): e = .022 - i * .008; s.box(0, i * .006, 0, w + e, .0065, d + e, m, STONE)
        s.colonnade(0, .018, 0, w - .012, d - .012, h * .74, .0068, 8, 17, c, 9)
        s.box(0, .018, 0, w * .64, h * .74, d * .72, c, STONE); s.box(0, .018, d * .361, w * .17, .055, .004, '2f2621')
        for q in range(6): s.column(-w * .3 + w * .6 * q / 5, .018, d * .41, .005, h * .73, c, 7)
        t = .018 + h * .74; s.box(0, t, 0, w, .012, d, c, STONE); s.box(0, t + .012, 0, w * 1.012, .009, d * 1.008, mix(c, '8a5a6a', .12), STONE)
        for q in range(34): s.box(w * .507, t + .0125, -d / 2 + d * (q + .5) / 34, .003, .008, .005, '7e8fa6', STONE); s.box(-w * .507, t + .0125, -d / 2 + d * (q + .5) / 34, .003, .008, .005, '7e8fa6', STONE)
        s.gable(0, t + .024, 0, w * 1.03, .033, d * 1.02, 'cbb793', TILE, over=.02)
        for z in (1, -1):
            for q in range(9): x = (q - 4) * w * .095; hh = .024 * (1 - abs(q - 4) / 4.6); s.person(x, t + .022, z * d * .519, max(.007, hh), 'e6d5b4')
    s.temple(-.2, y, .13, .055, .085, .062, c, 'cbb793', 4, 6, 2, yaw=1.4); s.box(-.215, y, .11, .03, .045, .03, c, STONE)
    s.temple(-.29, y - .012, -.03, .1, .06, .07, c, 'cbb793', 6, 3, 2, yaw=-1.57)
    s.box(.02, y, .13, .012, .018, .012, m, STONE); s.person(.02, y + .018, .13, .055, 'b58646')
    for x, z in ((.24, .13), (.27, .1), (-.09, .18), (.12, .17), (-.12, -.19), (.28, -.1)): s.tree(x, y - .004, z, .045, r.choice(['cypress', 'round']), '5c6e3c' if r.random() < .5 else None)
    for i in range(8): s.person(r.uniform(-.15, .2), y, r.uniform(.09, .17), .013, r.choice(['ece4d2', '9c4b3b', '46657c']))

def colosseum():
    s = wonder("Colosseum", 17); r = s.rng; c = 'd9c49c'
    N = 48; A, B = .33, .275; H = [.055, .05, .046, .044]
    def pt(a, k): return (sin(a) * A * k, cos(a) * B * k)
    y = 0
    for lv in range(4):
        for i in range(N):
            a = tau * (i + .5) / N
            broken = lv >= 2 and .9 < a < 3.0 or lv == 1 and 1.5 < a < 2.3
            if broken: continue
            p, q = pt(tau * i / N, 1), pt(tau * (i + 1) / N, 1); l = math.dist(p, q); yaw = math.atan2(q[0] - p[0], q[1] - p[1]) + pi / 2; x, z = (p[0] + q[0]) / 2, (p[1] + q[1]) / 2
            col = mix(c, 'b99d70', r.random() * .5)
            if lv < 3:
                s.arch(x, y, z, l * 1.02, H[lv], .022, col, STONE, yaw, .58, .74, 4)
                e = pt(tau * i / N, 1.035); s.cyl(e[0], y, e[1], .0042, H[lv] * .92, 'e6d6b4', STONE, 5)
            else: s.box(x, y, z, l * 1.02, H[lv], .02, col, STONE, yaw); s.box(x * 1.036, y + .018, z * 1.036, .008, .012, .002, '3c2f26', yaw=yaw)
            s.box(x * 1.012, y + H[lv] - .005, z * 1.012, l * 1.06, .006, .03, 'e8dabb', STONE, yaw)
        y += H[lv]
    # Inner ring, stepped seating and the arena floor over its cells.
    rows = 11
    for q in range(rows):
        k0 = .93 - q * .045; h = .15 * (1 - q / rows) ** 1.05 + .02; v = []; f = []
        for i in range(N):
            a = tau * i / N; hh = h * (.72 if 1.2 < a < 2.7 and q < 4 else 1)
            for k, yy in ((k0, hh), (k0 - .046, hh), (k0 - .046, max(.0, hh - .03))): x, z = pt(a, k); v.append((x, yy, z))
        for i in range(N): j = (i + 1) % N; f += [(3 * i, 3 * j, 3 * j + 1, 3 * i + 1), (3 * i + 1, 3 * j + 1, 3 * j + 2, 3 * i + 2)]
        s.sheet(v, f, mix(c, 'a08a64', (q % 2) * .35), STONE, (0, 1, 0))
    v = [(0, .02, 0)] + [(pt(tau * i / N, .45)[0], .02, pt(tau * i / N, .45)[1]) for i in range(N)]
    s.sheet(v, [(0, 1 + i, 1 + (i + 1) % N) for i in range(N)], 'd8bd88', EARTH, (0, 1, 0))
    for i in range(-5, 6): s.box(i * .02, .0195, -.05, .005, .003, .13, '7a6448', STONE)
    v = []; f = []
    for i in range(N):
        a = tau * i / N; top = .15 if not 1.2 < a < 2.7 else .11
        for k in (.93, .97): x, z = pt(a, k); v += [(x, 0, z), (x, top, z)]
    for i in range(N):
        j = (i + 1) % N; f += [(4 * i, 4 * j, 4 * j + 1, 4 * i + 1), (4 * i + 1, 4 * j + 1, 4 * j + 3, 4 * i + 3), (4 * i + 2, 4 * i + 3, 4 * j + 3, 4 * j + 2)]
    s.add(v, f, 'b89b6f', STONE, sheet=False)
    v = []; f = []
    for i in range(N): a = tau * i / N; v += [(*pt(a, 1.13)[:1], .004, pt(a, 1.13)[1]), (pt(a, .98)[0], .004, pt(a, .98)[1]), (pt(a, 1.13)[0], -.05, pt(a, 1.13)[1])]
    for i in range(N): j = (i + 1) % N; f += [(3 * i, 3 * j, 3 * j + 1, 3 * i + 1)]
    s.sheet(v, f, 'c4b391', STONE, (0, 1, 0))
    for i in range(12): a = r.random() * tau; p = pt(a, 1.1); s.person(p[0], .004, p[1], .015, r.choice(['ece4d2', '9c4b3b', '46657c', 'c9a24e']))
    s.box(-.2, 0, .3, .05, .06, .02, 'e0cfa9', STONE); s.arch(-.2, .0, .3, .06, .055, .024, 'e0cfa9', hole=.4)

def moai():
    s = wonder("Moai", 23); r = s.rng
    def head(x, y, z, h, yaw, hat=False, lean=0, c=None):
        c = c or mix('7f7b70', '96897a', r.random())
        with s.push(x, y, z, yaw, h, pitch=lean):
            s.loft([(0, -.05, -.02), (0, .1, 0), (0, .28, .01), (0, .42, 0)], [(.2, .13), (.215, .15), (.2, .14), (.12, .1)], c, ROCK, 12, fine=2)
            s.loft([(0, .38, .04), (0, .46, .065), (0, .56, .05), (0, .72, .035), (0, .88, .01), (0, 1, -.02)], [(.125, .1), (.145, .125), (.138, .12), (.142, .12), (.135, .11), (.105, .08)], c, ROCK, 12, fine=2)
            s.box(0, .785, .1, .27, .045, .09, c, ROCK, top=.94); s.loft([(0, .8, .13), (0, .7, .185), (0, .6, .21), (0, .575, .17)], [(.022, .03), (.03, .03), (.05, .032), (.03, .02)], c, ROCK, 7, fine=2)
            for e in (-1, 1): s.box(e * .07, .72, .137, .06, .05, .02, '2f2d2a'); s.loft([(e * .145, .82, 0), (e * .152, .7, .0), (e * .148, .54, .01)], [(.012, .035), (.016, .035), (.012, .02)], c, ROCK, 6); s.loft([(e * .2, .33, 0), (e * .225, .18, .03), (e * .19, .06, .1), (e * .08, .03, .14)], [.045, .04, .035, .025], c, ROCK, 7, fine=2)
            s.box(0, .515, .165, .13, .02, .03, c, ROCK); s.box(0, .49, .16, .12, .016, .03, c, ROCK)
            if hat: s.cyl(0, .97, 0, .17, .16, '8c4a38', ROCK, 12, .16); s.cyl(0, 1.13, 0, .08, .05, '7f4131', ROCK, 10)
    s.box(0, -.06, 0, .62, .1, .11, '75716a', STONE, top=.97); s.box(0, -.06, .1, .6, .065, .12, '86806f', ROCK, top=.9)
    for i in range(26): s.box(r.uniform(-.29, .29), .0, .16 + r.uniform(-.02, .03), .02, .008, .018, '8d8878', ROCK, yaw=r.random())
    hs = [.17, .2, .21, .235, .215, .2, .18]
    for i, h in enumerate(hs): head(-.255 + .085 * i, .04, -.005, h, r.uniform(-.05, .05), i in (1, 3, 4, 6))
    for x, z, h, a in ((-.22, .28, .13, -.4), (.08, .33, .16, .3), (.24, .27, .11, .7), (-.06, .25, .09, -.1)): head(x, -h * .35, z, h, a, False, r.uniform(-.2, .25), '85806f')
    for i in range(14): a = r.random() * tau; s.rock(cos(a) * r.uniform(.2, .36), -.01, abs(sin(a)) * .33 + .05, r.uniform(.015, .04), r.uniform(.01, .02), .03, '6e6a62')

def wall_pieces():
    s = wonder("Great Wall", 31); c = 'b3a187'; r = s.rng
    # Watch tower. Spans are separate so the wall can climb whatever ridge it is given.
    s.box(0, -.14, 0, .115, .26, .115, c, STONE, top=.92); s.box(0, .118, 0, .118, .01, .118, 'cbbda2', STONE)
    for i in range(5):
        for q in (-1, 1): s.box(-.048 + .024 * i, .128, q * .054, .013, .016, .008, c, STONE); s.box(q * .054, .128, -.048 + .024 * i, .008, .016, .013, c, STONE)
    s.box(0, .128, 0, .066, .036, .066, 'a5422f', WOOD); s.hip(0, .164, 0, .085, .032, .085, '5d6266', TILE, sweep=.35)
    for q in (-1, 1):
        for x in (-.028, .028): s.box(x, .062, q * .0545, .014, .024, .004, '2b2520')
    for i in range(3): s.rod((.05, .128, .05), (.05, .2, .05), .0015, '6a4a30', WOOD)
    s.sheet([(.05, .2, .05), (.05, .178, .05), (.09, .176, .056), (.088, .197, .044)], [(0, 1, 2, 3)], 'c33d2a', PLAIN, (0, 0, 1))
    s = wonder("Wall span", 32)
    s.box(0, -.12, 0, .05, .17, .1, c, STONE, top=.9); s.box(0, .05, 0, .05, .005, .1, 'c8b99c', STONE)
    for i in range(4):
        for q in (-1, 1): s.box(q * .022, .053, -.0375 + .025 * i, .006, .014, .0135, c, STONE)

def machu():
    s = wonder("Machu Picchu", 37); r = s.rng; g = '9b9685'
    # The citadel's halls, plaza and temple. Peaks and terraces are cut into the terrain.
    top = 0
    for q in range(2): s.box(-.03, top - .002 + q * .004, .0, .2 - q * .02, .006, .06, '86a049', LEAF)
    def hut(x, y, z, w, d, yaw, roof=False):
        with s.push(x, y, z, yaw):
            t = .005; hh = .022
            for sx in (-1, 1): s.box(sx * w / 2, 0, 0, t, hh, d, g, STONE); s.add([(sx * w / 2 - t / 2, hh, -d / 2), (sx * w / 2 - t / 2, hh, d / 2), (sx * w / 2 - t / 2, hh * 1.75, 0), (sx * w / 2 + t / 2, hh, -d / 2), (sx * w / 2 + t / 2, hh, d / 2), (sx * w / 2 + t / 2, hh * 1.75, 0)], [(0, 1, 2), (3, 5, 4), (0, 2, 5, 3), (1, 4, 5, 2)], g, STONE)
            s.box(0, 0, -d / 2, w, hh, t, g, STONE); s.box(-w * .32, 0, d / 2, w * .36, hh, t, g, STONE); s.box(w * .32, 0, d / 2, w * .36, hh, t, g, STONE)
            if roof: s.gable(0, hh, 0, d * 1.1, hh * .95, w * 1.15, 'a58a55', THATCH, yaw=pi / 2)
    for i in range(6):
        for j in range(2): hut(-.13 + i * .044, top, -.075 - j * .037, .034, .026, r.uniform(-.06, .06), r.random() < .5)
    for i in range(5): hut(-.12 + i * .047, top, .07 + (i % 2) * .008, .034, .024, pi, r.random() < .4)
    s.lathe(.13, top, .02, [(.028, 0), (.026, .03)], g, STONE, 12); s.box(.13, top, -.03, .035, .014, .03, 'aaa592', ROCK); s.box(.13, top + .014, -.03, .01, .016, .01, 'aaa592', ROCK)
    for x, z in ((-.02, .012), (-.07, -.01), (.03, .0)): s.loft([(x, top + .012, z - .007), (x, top + .013, z + .004), (x, top + .024, z + .009)], [(.004, .004), (.0045, .0045), .002], 'ded2bd', FUR, 6)

def inca():
    s = wonder("Inca house", 38); g = '9b9685'; w = .034; d = .024; t = .005; hh = .02
    s.box(0, -.012, 0, w + .012, .012, d + .012, '8f8a78', STONE)
    for sx in (-1, 1): s.box(sx * w / 2, 0, 0, t, hh, d, g, STONE)
    s.box(0, 0, -d / 2, w, hh, t, g, STONE); s.box(-w * .32, 0, d / 2, w * .36, hh, t, g, STONE); s.box(w * .32, 0, d / 2, w * .36, hh, t, g, STONE)
    s.gable(0, hh, 0, d * 1.1, hh * .95, w * 1.15, 'a58a55', THATCH, yaw=pi / 2)

def cloudforest():
    s = wonder("Cloud forest", 39); r = s.rng
    for i in range(5): a = i * 2.4; s.tree(sin(a) * .017 * (i > 0), -.006, cos(a) * .017 * (i > 0), r.uniform(.026, .038), 'round', r.choice(['35562a', '42652f', '56762f']))

def chichen():
    s = wonder("Chichen Itza", 41); r = s.rng; c = 'c9bfa3'; d = 'a79d84'
    s.box(0, -.05, 0, .37, .055, .37, 'b5ab90', STONE)
    n = 9; B = .25; H = .02; y = .005
    for q in range(n):
        w = B - q * .0205; s.box(0, y, 0, w, H * .86, w, c, STONE, top=.965); s.box(0, y + H * .86, 0, w * .985, H * .14, w * .985, mix(c, 'efe7cf', .4), STONE)
        for a in range(4):
            with s.push(0, y, 0, a * pi / 2):
                for sx in (-1, 1):
                    for i in range(3 if q < 6 else 2): s.box(sx * (w * .5 - .017 - i * .021), .003, w * .487, .013, H * .6, .004, d, STONE)
        y += H
    top = y
    for a in range(4):
        with s.push(0, 0, 0, a * pi / 2):
            for i in range(30): s.box(0, .005 + top * i / 30 * .985, B / 2 + .012 - (B / 2 - .03) * i / 30, .05, top / 30 + .002, .012, mix(c, 'efe7cf', .25), STONE)
            for sx in (-1, 1):
                s.add([(sx * .029 + q, yy, zz) for q in (-.004, .004) for yy, zz in ((.0, B / 2 + .024), (.012, B / 2 + .024), (top + .006, .046), (top - .012, .034))], [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6)], d, STONE)
                if a == 0: s.box(sx * .029, .0, B / 2 + .032, .011, .016, .02, 'd6ccb0', STONE); s.box(sx * .029, .014, B / 2 + .037, .013, .007, .018, 'd6ccb0', STONE)
    s.box(0, top, 0, .068, .036, .06, c, STONE); s.box(0, top + .036, 0, .074, .006, .066, 'dcd2b6', STONE); s.box(0, top + .042, 0, .06, .007, .052, c, STONE); s.box(0, top, .0302, .032, .026, .002, '241c17')
    for x in (-.007, .007): s.cyl(x, top, .031, .0028, .026, 'd6ccb0', STONE, 8)
    # The warriors' temple and its field of columns, with a small ball court opposite.
    for q in range(3): s.box(-.3, -.02 + q * .017, .1, .11 - q * .014, .018, .13 - q * .014, c, STONE, top=.96)
    s.box(-.3, .032, .1, .06, .02, .08, d, STONE)
    for i in range(6):
        for j in range(4): s.cyl(-.225 + .015 * j, -.01, .05 + .021 * i, .0032, .03, 'd1c7ab', STONE, 7)
    for sx in (-1, 1): s.box(.29 + sx * .032, -.02, .09, .022, .05, .17, c, STONE, top=.8)
    for i in range(7): s.person(r.uniform(-.12, .12), .005, r.uniform(.16, .18), .013, r.choice(['e8dcc4', 'b4533a', '4f7f6a']))

def potala():
    s = wonder("Potala Palace", 43); s.push(0, .2, 0); r = s.rng; w = 'efe9dc'; m = '7e2f2a'; k = '2c211c'; gd = 'd8a93c'
    # White palace wings step along the ridge; the red palace rises from their middle.
    def hall(x, z, wd, d, h, col, base=-.09):
        s.box(x, base, z, wd, h - base, d, col, PLASTER, top=.93)
        s.box(x, h, z, wd * .945, .007, d * .945, m, WOOD); s.box(x, h + .007, z, wd * .955, .003, d * .955, 'e8dcc0', STONE)
        rows = max(1, int((h + .01) / .021))
        for q in range(rows):
            y = h - .019 - q * .021
            f = 1 - .07 * (y - base) / (h - base); n = max(2, int(wd / .017))
            for i in range(n): s.box(x + (i - (n - 1) / 2) * wd * .9 / n * f, y, z + d / 2 * f + .0006, .0062, .0115, .002, k, GLASS); s.box(x + (i - (n - 1) / 2) * wd * .9 / n * f, y + .0115, z + d / 2 * f + .0016, .009, .002, .004, m, WOOD)
    hall(-.17, .0, .13, .1, .085, w); hall(.17, .0, .13, .1, .08, w); hall(-.245, .015, .06, .08, .05, w); hall(.245, .015, .06, .08, .045, w)
    hall(0, .01, .22, .13, .115, w); hall(0, -.005, .13, .12, .185, m)
    for x, z, h in ((-.035, -.02, .195), (.035, -.02, .195), (0, .02, .195)): s.box(x, h, z, .034, .009, .026, m, WOOD); s.hip(x, h + .009, z, .044, .014, .035, gd, METAL, sweep=.3); s.cyl(x, h + .021, z, .0012, .01, gd, METAL, 5)
    for x in (-.06, .06): s.cyl(x, .195, .045, .004, .012, gd, METAL, 8)
    hall(-.09, .06, .05, .05, .055, 'd9a441')
    # Long ramps zigzag up the face of the hill.
    for q, (x0, y0, x1, y1, z) in enumerate(((-.24, -.14, -.07, -.075, .215), (-.07, -.075, -.2, -.02, .165), (.24, -.14, .07, -.075, .21), (.07, -.075, .2, -.02, .16))):
        n = 16
        for i in range(n): t = (i + .5) / n; s.box(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t - .05, z - .02 * t, abs(x1 - x0) / n * 1.05, .057, .022, w, PLASTER); s.box(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + .007, z - .02 * t + .011, abs(x1 - x0) / n * 1.05, .006, .003, m, WOOD)
    for i in range(6): s.person(r.uniform(-.2, .2), 0, .085, .012, r.choice(['8c2f28', 'c9962f']))

def castle():
    s = wonder("Neuschwanstein", 47); s.push(0, .2, 0); r = s.rng; w = 'ebe5d8'; t = '4c5a6b'; b = 'c9b394'
    def tower(x, z, rad, h, cone, col=w, base=-.07):
        s.lathe(x, base, z, [(rad * 1.08, 0), (rad, .05), (rad, h - base)], col, PLASTER, 14); s.lathe(x, h, z, [(rad * 1.25, -.012), (rad * 1.3, 0), (rad * 1.3, .009)], col, STONE, 14); s.lathe(x, h + .009, z, [(rad * 1.38, 0), (rad * .72, cone * .5), (.0006, cone)], t, TILE, 14); s.cyl(x, h + .007 + cone, z, .0006, .012, 'd8a93c', METAL, 4)
        for q in range(int(h / .03)):
            for a in (.2, 2.3, 4.4): s.box(x + sin(a + q) * rad, .02 + q * .03, z + cos(a + q) * rad, .004, .009, .002, '3a4654', GLASS, yaw=a + q)
    def wing(x, z, wd, d, h, roof, yaw=0, col=w):
        with s.push(x, 0, z, yaw):
            s.box(0, -.07, 0, wd, .07 + h, d, col, PLASTER); s.gable(0, h, 0, d, roof, wd * 1.01, t, TILE, yaw=pi / 2, over=.05)
            for q in range(5): s.box((q - 2) * wd * .16, .0, 0, wd * .159, h * .97, d + .003, col, PLASTER)
            n = max(2, int(wd / .018))
            for q in range(int(h / .022)):
                for i in range(n):
                    for sz in (-1, 1): s.arch(( i - (n - 1) / 2) * wd * .88 / n, .006 + q * .022, sz * (d / 2 + .002), .008, .014, .003, 'd8ceb8') if q == int(h / .022) - 1 else s.box((i - (n - 1) / 2) * wd * .88 / n, .006 + q * .022, sz * (d / 2 + .0018), .0055, .011, .0016, '3a4654', GLASS)
    wing(-.07, -.005, .15, .062, .105, .05); wing(.045, -.04, .1, .036, .07, .03); wing(.05, .05, .09, .03, .052, .024); wing(.14, .0, .035, .075, .055, .03, 0, 'b0604a')
    tower(-.145, .028, .011, .13, .05); tower(-.145, -.036, .011, .13, .05); tower(.006, -.034, .0155, .2, .07); tower(.006, .028, .01, .145, .05); tower(.098, .052, .013, .09, .05); tower(.157, -.036, .01, .08, .035, 'b0604a'); tower(.157, .036, .01, .08, .035, 'b0604a')
    s.box(.075, -.07, .004, .1, .071, .07, b, STONE)
    # A bridge of arches carries the road to the gate.
    for i in range(4): s.box(.2 + i * .042, -.2, 0, .012, .19, .02, b, STONE); s.box(.2 + i * .042, -.012, 0, .044, .01, .026, b, STONE)
    for q in (-1, 1): s.box(.26, -.003, q * .012, .18, .006, .002, b, STONE)
    for x, z in ((-.16, .07), (-.1, .075), (-.04, .078), (.03, .08), (-.12, -.075), (-.02, -.08), (.1, -.075)): s.tree(x, -.01, z, .05, 'cypress', '35502f')

def sophia():
    s = wonder("Hagia Sophia", 41); r = s.rng; c = 'cd9a7c'; w = 'e2cdb0'; lead = '7d8a94'
    s.box(0, -.05, 0, .52, .058, .56, 'c9bca0', STONE); y = .008
    s.box(0, y, 0, .3, .1, .36, c, FACADE); s.box(0, y + .1, 0, .305, .008, .365, w, STONE)
    s.box(0, y, 0, .2, .175, .2, c, FACADE); s.box(0, y + .175, 0, .206, .007, .206, w, STONE)
    for sx in (-1, 1):
        for sz in (-1, 1): s.box(sx * .125, y, sz * .068, .07, .165, .04, mix(c, w, .3), STONE); s.gable(sx * .125, y + .167, sz * .068, .04, .013, .07, lead, METAL, yaw=pi / 2)
    y2 = y + .18; s.lathe(0, y2, 0, [(.098, 0), (.098, .026), (.102, .029)], c, FACADE, 24)
    for i in range(24): a = tau * i / 24; s.box(sin(a) * .1, y2, cos(a) * .1, .009, .032, .012, w, STONE, yaw=a)
    s.dome(0, y2 + .028, 0, .096, .066, lead, METAL, 32, 8); s.lathe(0, y2 + .093, 0, [(.006, 0), (.002, .006), (.005, .012), (.001, .03)], 'e3bb58', METAL, 7)
    for sz in (-1, 1):
        with s.push(0, y + .1, sz * .1, 0 if sz > 0 else pi):
            s.dome(0, .024, 0, .096, .052, lead, METAL, 24, 6); s.lathe(0, 0, 0, [(.097, 0), (.097, .025)], c, FACADE, 24)
            for sx in (-1, 1): s.dome(sx * .072, .005, .052, .046, .034, lead, METAL, 14, 5)
    s.box(0, y, .235, .3, .06, .11, w, FACADE); 
    for i in range(6): s.dome(-.125 + i * .05, y + .06, .26, .022, .014, lead, METAL, 10, 3)
    for sx in (-1, 1):
        for sz in (-1, 1):
            x, z = sx * .205, sz * .215; s.box(x, y, z, .034, .07, .034, w, STONE); s.lathe(x, y + .07, z, [(.0145, 0), (.0125, .015), (.0115, .16), (.018, .166), (.018, .176), (.0095, .177), (.0085, .235), (.013, .239), (.013, .245), (.007, .246), (.007, .262)], w, STONE, 12)
            s.lathe(x, y + .332, z, [(.0095, 0), (.0004, .06)], lead, METAL, 10); s.cyl(x, y + .39, z, .001, .014, 'e3bb58', METAL, 4)
    for sx in (-1, 1):
        for i in range(3): s.dome(sx * .19, y + .04, -.08 + i * .075, .03, .024, lead, METAL, 12, 4); s.cyl(sx * .19, y, -.08 + i * .075, .03, .04, w, FACADE, 8, smooth=False)
    for i in range(12): a = r.random() * tau; s.tree(sin(a) * .235, y, .28 * cos(a), .055, r.choice(['cypress', 'round']))
    s.lathe(0, y, .33, [(.022, -.04), (.022, .006), (.018, .007)], w, STONE, 8); s.lathe(0, y + .006, .33, [(.017, 0), (.001, .001)], '6fb0b8', WATER, 8)

def angkor():
    s = wonder("Angkor Wat", 43); r = s.rng; c = 'a59a82'; d = '8a7f6b'
    s.box(0, -.05, 0, .72, .045, .66, '6e7a54', EARTH)
    for x, z, w, l in ((0, .31, .7, .045), (0, -.31, .7, .045), (.33, 0, .045, .6), (-.33, 0, .045, .6)): s.box(x, -.02, z, w, .017, l, '4c7472', WATER)
    s.box(0, -.03, 0, .6, .034, .56, '7f8c58', EARTH); s.box(0, -.02, .28, .05, .032, .2, 'b5aa92', STONE)
    for q in range(12):
        for sx in (-1, 1): s.box(sx * .023, .012, .19 + q * .016, .003, .009, .004, c, STONE)
    y = .004
    def gallery(w, l, h, yy):
        for sx in (-1, 1): s.box(sx * w / 2, yy, 0, .024, h, l, c, FACADE); s.loft([(sx * w / 2, yy + h, -l / 2), (sx * w / 2, yy + h, l / 2)], [(.014, .013)] * 2, d, TILE, 8)
        for sz in (-1, 1): s.box(0, yy, sz * l / 2, w, h, .024, c, FACADE); s.loft([(-w / 2, yy + h, sz * l / 2), (w / 2, yy + h, sz * l / 2)], [(.014, .013)] * 2, d, TILE, 8)
        for sx in (-1, 1):
            for sz in (-1, 1): s.box(sx * w / 2, yy, sz * l / 2, .036, h * 1.3, .036, c, STONE); s.box(sx * w / 2, yy + h * 1.3, sz * l / 2, .032, .014, .032, d, TILE, top=.3)
        for sz in (-1, 1): s.box(0, yy, sz * l / 2, .06, h * 1.35, .042, c, STONE); s.gable(0, yy + h * 1.35, sz * l / 2, .06, .018, .05, d, TILE)
    def lotus(x, z, yy, r0, h):
        p = [(r0, 0), (r0, h * .28)]
        for q in range(9): t = q / 9; k = r0 * (1.02 * (1 - t ** 1.9)); p += [(k * 1.08, h * (.3 + .62 * t)), (k * .93, h * (.33 + .62 * t))]
        p += [(.0005, h)]; s.lathe(x, yy, z, p, mix(c, '7f745f', .3), STONE, 12, False)
        for a in range(4): s.box(x + sin(a * pi / 2) * r0 * .95, yy, z + cos(a * pi / 2) * r0 * .95, r0 * .8, h * .24, r0 * .7, c, STONE, yaw=a * pi / 2); s.gable(x + sin(a * pi / 2) * r0 * .95, yy + h * .25, z + cos(a * pi / 2) * r0 * .95, r0 * .8, h * .07, r0 * .7, d, TILE, yaw=a * pi / 2)
    s.box(0, -.01, -.03, .46, .024, .42, d, STONE); 
    with s.push(0, .012, -.03): gallery(.44, .4, .022, 0); s.box(0, 0, 0, .32, .03, .29, d, STONE); gallery(.3, .27, .024, .03); 
    s.stairs(0, .035, -.03, .2, .2, .05, 5, 'b0a58c', shrink=.5)
    with s.push(0, .085, -.03):
        gallery(.13, .13, .018, 0); lotus(0, 0, 0, .034, .175)
        for sx in (-1, 1):
            for sz in (-1, 1): lotus(sx * .066, sz * .066, 0, .022, .11)
    for sx in (-1, 1):
        for sz in (-1, 1): lotus(sx * .15, -.03 + sz * .135, .042, .019, .075)
        s.box(sx * .13, .004, .225, .05, .02, .028, c, STONE); s.gable(sx * .13, .024, .225, .028, .01, .05, d, TILE, yaw=pi / 2)
    s.box(0, .0, .275, .24, .024, .022, c, FACADE); s.loft([(-.12, .024, .275), (.12, .024, .275)], [(.013, .012)] * 2, d, TILE, 8); lotus(0, .275, .0, .019, .07)
    for i in range(34):
        a = r.random() * tau; k = max(abs(cos(a)), abs(sin(a))); x, z = cos(a) / k * .272, sin(a) / k * .25
        if abs(x) > .06: s.tree(x, .002, z, r.uniform(.045, .075), r.choice(['round', 'palm', 'round']))

def forbidden():
    s = wonder("Forbidden City", 47); r = s.rng; red = 'a63d2c'; gold = 'd29a37'; mar = 'e6e0d2'
    s.box(0, -.05, 0, .6, .055, .72, 'b7ab95', STONE)
    for x, z, w, l in ((0, .372, .64, .03), (0, -.372, .64, .03), (.312, 0, .03, .75), (-.312, 0, .03, .75)): s.box(x, -.03, z, w, .024, l, '587f86', WATER)
    for sx in (-1, 1): s.box(sx * .28, 0, 0, .022, .034, .68, red, STONE, top=.8); s.box(sx * .28, .034, 0, .024, .006, .68, gold, TILE)
    for sz in (-1, 1): s.box(0, 0, sz * .335, .56, .034, .022, red, STONE); s.box(0, .034, sz * .335, .56, .006, .024, gold, TILE)
    def hall(x, z, w, d, h, tiers=1, base=1, yaw=0):
        with s.push(x, .004, z, yaw):
            for q in range(base): e = (base - q) * .016; s.box(0, q * .009, 0, w + .03 + e * 2, .009, d + .03 + e * 2, mar, STONE)
            y = base * .009
            if base > 1:
                for q in range(6): s.box(0, 0, d / 2 + .018 + base * .016 + .012 - q * .008, w * .22, y * (q + 1) / 6, .009, 'f1ecdf', STONE)
            n = max(4, int(w / .022)); s.box(0, y, 0, w * .84, h, d * .7, mix(red, '6b2018', .3), FACADE)
            for i in range(n):
                for zz in (-1, 1): s.cyl(-w * .46 + w * .92 * i / (n - 1), y, zz * d * .43, .0035, h, red, WOOD, 6)
            s.box(0, y + h, 0, w * .96, .008, d * .92, '3f6f73', WOOD)
            t = y + h + .008
            if tiers == 2: s.hip(0, t, 0, w, .026, d, gold, sweep=.3, ridge=.3); s.box(0, t + .012, 0, w * .72, .024, d * .6, mix(red, '3f6f73', .4), WOOD); t += .036; s.hip(0, t, 0, w * .82, .036, d * .74, gold, sweep=.32, ridge=.1); s.box(0, t + .033, 0, w * .3, .005, .005, 'e7b84f', TILE)
            else: s.hip(0, t, 0, w, .034, d, gold, sweep=.32, ridge=.1); s.box(0, t + .03, 0, w * .4, .004, .004, 'e7b84f', TILE)
    # Meridian Gate, the Gate of Supreme Harmony, three great halls, inner court and corner towers.
    s.box(0, 0, .325, .2, .05, .05, red, STONE); 
    with s.push(0, .046, 0): hall(0, .325, .13, .045, .02, 2)
    for sx in (-1, 1): 
        s.box(sx * .1, 0, .37, .04, .05, .08, red, STONE)
        with s.push(0, .046, 0): hall(sx * .1, .345, .036, .036, .012); hall(sx * .1, .395, .036, .036, .012)
    for i in range(3): s.box(-.045 + i * .045, 0, .351, .016, .026, .003, '2b1b17')
    hall(0, .2, .12, .045, .024, 1, 2); s.box(0, .003, .02, .24, .006, .27, mar, STONE)
    hall(0, .055, .19, .085, .04, 2, 3); hall(0, -.03, .07, .055, .024, 1, 3); hall(0, -.105, .15, .065, .032, 2, 3); hall(0, -.205, .1, .05, .026, 2, 2); hall(0, -.275, .1, .045, .022)
    for sx in (-1, 1):
        for z, w in ((.2, .09), (.12, .07), (.03, .09), (-.07, .08), (-.16, .06), (-.25, .06)): hall(sx * .165, z, w * .7, .035, .017, yaw=pi / 2)
        for z in (-.2, -.27, -.13): hall(sx * .235, z, .05, .035, .014)
        for sz in (-1, 1):
            with s.push(0, .034, 0): hall(sx * .275, sz * .33, .045, .045, .014, 2)
        for i in range(7): s.tree(sx * r.uniform(.2, .255), .004, r.uniform(-.02, .28), .04)
    s.box(0, .0045, .27, .02, .002, .12, 'd9d2c0', STONE)
    for i in range(16): s.person(r.uniform(-.09, .09), .008, r.uniform(.1, .28), .011, r.choice(['a83a2c', '31506e', 'd2a23c']))

def taj():
    s = wonder("Taj Mahal", 53); r = s.rng; c = 'f1ece1'; red = 'a8604a'
    s.box(0, -.05, -.02, .5, .054, .74, red, STONE); s.box(0, .003, .16, .46, .003, .37, '6f8b45', EARTH)
    s.box(0, .005, .16, .034, .004, .35, 'd9cdb9', STONE); s.box(0, .0068, .16, .02, .004, .34, '6ea3b4', WATER); s.box(0, .005, .16, .44, .004, .03, 'd9cdb9', STONE); s.box(0, .005, .16, .06, .01, .06, c, STONE); s.box(0, .0135, .16, .046, .003, .046, '6ea3b4', WATER)
    for sx in (-1, 1):
        for i in range(12): s.tree(sx * .027, .006, .0 + i * .029, .038, 'cypress')
        for i in range(9): s.tree(sx * r.uniform(.07, .21), .005, r.uniform(.02, .33), r.uniform(.035, .05))
    z0 = -.2; s.box(0, .004, z0, .36, .024, .3, c, STONE); s.box(0, .028, z0, .364, .003, .304, 'ffffff', STONE); y = .031
    with s.push(0, y, z0):
        w = .165; k = .045; v = [(-w / 2 + k, -w / 2), (w / 2 - k, -w / 2), (w / 2, -w / 2 + k), (w / 2, w / 2 - k), (w / 2 - k, w / 2), (-w / 2 + k, w / 2), (-w / 2, w / 2 - k), (-w / 2, -w / 2 + k)]; h = .095
        s.add([(x, 0, z) for x, z in v] + [(x, h, z) for x, z in v], [tuple(range(8)), tuple(range(8, 16))] + [(i, (i + 1) % 8, 8 + (i + 1) % 8, 8 + i) for i in range(8)], c, PLASTER)
        for i in range(4):
            with s.push(yaw=i * pi / 2):
                s.box(0, 0, w / 2 + .001, .062, h * 1.13, .01, c, PLASTER); s.arch(0, .0, w / 2 + .005, .054, h * 1.04, .012, 'faf6ee', PLASTER, hole=.66, rise=.8); s.box(0, 0, w / 2 + .0068, .034, h * .7, .001, '8d8577', PLASTER)
                for sx in (-1, 1):
                    for q in (0, 1): s.box(sx * .046, .006 + q * h * .5, w / 2 + .0005, .02, h * .38, .003, 'b5ac9c', PLASTER)
                    s.cyl(sx * .033, 0, w / 2 + .005, .0022, h * 1.3, c, STONE, 6)
            with s.push(yaw=i * pi / 2 + pi / 4):
                for q in (0, 1): s.box(0, .006 + q * h * .5, w / 2 + .012, .022, h * .38, .004, 'b5ac9c', PLASTER)
        s.lathe(0, h, 0, [(.047, 0), (.047, .036), (.05, .038)], c, PLASTER, 28); s.lathe(0, h + .036, 0, [(.048, 0), (.056, .018), (.058, .034), (.052, .054), (.037, .073), (.018, .088), (.006, .097), (.001, .1)], 'fbf8f1', PLASTER, 32)
        s.lathe(0, h + .13, 0, [(.007, 0), (.002, .007), (.005, .012), (.0015, .018), (.0004, .036)], 'd6b257', METAL, 7)
        for sx in (-1, 1):
            for sz in (-1, 1):
                x, z = sx * .053, sz * .053
                for a in range(8): s.cyl(x + sin(a * pi / 4) * .016, h, z + cos(a * pi / 4) * .016, .002, .024, c, STONE, 5)
                s.lathe(x, h + .024, z, [(.021, 0), (.018, .003), (.02, .012), (.013, .024), (.001, .033)], 'fbf8f1', PLASTER, 14); s.cyl(x, h + .056, z, .0008, .012, 'd6b257', METAL, 4)
                X, Z = sx * .163, sz * .133; s.lathe(X, 0, Z, [(.0125, 0), (.011, .052), (.0155, .054), (.0155, .057), (.0105, .058), (.0095, .105), (.014, .107), (.014, .11), (.0085, .111), (.008, .15), (.0125, .152), (.0125, .155)], c, PLASTER, 12)
                for a in range(6): s.cyl(X + sin(a * pi / 3) * .007, .155, Z + cos(a * pi / 3) * .007, .0013, .014, c, STONE, 4)
                s.lathe(X, .169, Z, [(.0115, 0), (.011, .006), (.006, .014), (.0005, .022)], 'fbf8f1', PLASTER, 10)
    for sx in (-1, 1):
        s.box(sx * .215, .004, z0, .042, .05, .1, red, FACADE)
        for q in (-1, 0, 1): s.dome(sx * .215, .054, z0 + q * .032, .015 + .004 * (q == 0), .02 + .006 * (q == 0), c, PLASTER, 12, 5, bulge=.12)

def eiffel():
    s = wonder("Eiffel Tower", 59); r = s.rng; c = '7a6048'; H = .62
    s.box(0, -.03, 0, .56, .032, .56, 'b9ad94', STONE)
    for x, z in ((0, .2), (0, -.2)): s.box(x, .001, z, .12, .003, .13, '6f8b45', EARTH); s.box(x, .003, z, .03, .003, .11, '78a9b4', WATER)
    def half(y): t = y / H; return .125 * math.exp(-3.35 * t) + .0035 + .012 * max(0, .13 - t)
    def legw(y): return .036 * math.exp(-2.5 * y / H) + .002
    ys = [0, .035, .07, .105, .118, .16, .2, .228, .24]
    for sx in (-1, 1):
        for sz in (-1, 1):
            s.box(sx * .125, 0, sz * .125, .055, .012, .055, 'cfc3aa', STONE)
            for a, b in zip(ys, ys[1:]):
                P = []
                for y in (a, b): o = half(y); w = legw(y); P.append([(sx * (o + (.5 if i in (1, 2) else -.5) * w), y + .008, sz * (o + (.5 if i > 1 else -.5) * w)) for i in range(4)])
                for i in range(4):
                    j = (i + 1) % 4; s.rod(P[0][i], P[1][i], .0026, c, METAL, n=4); s.rod(P[0][i], P[1][j], .0014, c, METAL, n=3); s.rod(P[0][j], P[1][i], .0014, c, METAL, n=3); s.rod(P[1][i], P[1][j], .0013, c, METAL, n=3)
    ys = [.24 + (.545 - .24) * (i / 11) for i in range(12)]
    for a, b in zip(ys, ys[1:]):
        P = [[(sx * (half(y) + legw(y) * .5), y + .008, sz * (half(y) + legw(y) * .5)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y in (a, b)]
        for i in range(4): j = (i + 1) % 4; s.rod(P[0][i], P[1][i], .0024, c, METAL, n=4); s.rod(P[0][i], P[1][j], .0012, c, METAL, n=3); s.rod(P[0][j], P[1][i], .0012, c, METAL, n=3); s.rod(P[1][i], P[1][j], .001, c, METAL, n=3)
    for y, w in ((.115, .2), (.236, .112)): s.box(0, y, 0, w, .012, w, mix(c, 'a5866a', .3), FACADE); s.box(0, y + .012, 0, w * 1.05, .003, w * 1.05, c, METAL)
    s.box(0, .55, 0, .026, .012, .026, c, FACADE); s.box(0, .562, 0, .03, .002, .03, c, METAL); s.lathe(0, .564, 0, [(.008, 0), (.007, .01), (.002, .016), (.0008, .055)], c, METAL, 7); s.cyl(0, .575, 0, .003, .004, 'ffe9b0', GLOW, 6)
    for i in range(4):
        with s.push(yaw=i * pi / 2):
            pts = [(.098 * sin(a), .012 + .088 * cos(a), .115 - .0 * abs(cos(a))) for a in [pi / 2 * (q / 7 * 2 - 1) for q in range(8)]]
            s.loft(pts, [.0026] * 8, c, METAL, 4)
    for i in range(44): a = r.random() * tau; k = r.uniform(.2, .27); s.tree(cos(a) * k, .001, sin(a) * k, r.uniform(.03, .045)) if abs(cos(a) * k) > .075 else None
    for i in range(14): s.person(r.uniform(-.1, .1), .002, r.uniform(-.25, .25), .009, r.choice(['30333c', '8a3b33', 'd9d2c2']))

def liberty():
    s = wonder("Statue of Liberty", 61); c = '7fb09a'; hi = '93c2ab'; g = 'c3b79f'; r = s.rng
    v = []; n = 22
    for y, k in ((-.09, 1.04), (.02, 1), (.02, .93)): v += [(sin(tau * i / n) * (.27 if i % 2 else .2) * k, y, cos(tau * i / n) * (.27 if i % 2 else .2) * k) for i in range(n)]
    f = [(q * n + i, q * n + (i + 1) % n, q * n + n + (i + 1) % n, q * n + n + i) for q in range(2) for i in range(n)] + [tuple(range(2 * n, 3 * n))]
    s.add(v, f, 'a99b82', STONE); s.sheet([(sin(tau * i / n) * (.27 if i % 2 else .2) * .93, .0205, cos(tau * i / n) * (.27 if i % 2 else .2) * .93) for i in range(n)], [tuple(range(n))], '7e9455', EARTH, (0, 1, 0))
    s.box(0, .02, 0, .16, .03, .16, g, STONE, top=.9); s.box(0, .05, 0, .11, .035, .11, g, STONE, top=.84); s.box(0, .085, 0, .09, .008, .09, 'd9cfb9', STONE); s.box(0, .093, 0, .072, .06, .072, g, STONE, top=.92)
    for i in range(4):
        with s.push(yaw=i * pi / 2):
            for q in (-.018, 0, .018): s.cyl(q, .1, .036, .003, .042, 'd9cfb9', STONE, 6)
    s.box(0, .153, 0, .08, .009, .08, 'd9cfb9', STONE); y = .162
    with s.push(0, y, 0):
        # Robe in deep folds: a fluted loft rather than a smooth cone.
        rows = [(0, .034, .032, 0), (.03, .032, .03, .001), (.075, .029, .027, .003), (.12, .0265, .024, .004), (.15, .025, .021, .004), (.175, .0265, .02, .003), (.195, .024, .017, .002), (.205, .012, .011, .002)]
        v = []; f = []; n = 36
        for yy, a, b, z in rows:
            for i in range(n): t = tau * i / n; k = 1 + .1 * sin(t * 9 + yy * 14) * (1 - yy / .24) + .05 * sin(t * 5 - yy * 40); v.append((sin(t) * a * k, yy, cos(t) * b * k + z))
        for q in range(len(rows) - 1): f += [(q * n + i, q * n + (i + 1) % n, q * n + n + (i + 1) % n, q * n + n + i) for i in range(n)]
        s.add(v, f, c, METAL, True)
        s.loft([(-.022, .19, .012), (-.008, .15, .024), (.014, .1, .026), (.03, .07, .012)], [(.012, .005), (.014, .006), (.013, .006), (.008, .005)], hi, METAL, 8, fine=3)
        s.loft([(0, .2, .002), (0, .215, .003)], [.0085, .0075], c, METAL, 8); s.loft([(0, .212, .005), (0, .221, .007), (0, .232, .006), (0, .243, .003), (0, .247, 0)], [(.007, .008), (.0095, .011), (.0105, .0115), (.008, .009), (.002, .002)], hi, METAL, 12, fine=2)
        s.loft([(0, .23, -.004), (0, .222, -.012), (0, .213, -.011)], [(.01, .008), (.008, .007), .003], c, METAL, 8); s.lathe(0, .239, .002, [(.0115, 0), (.0125, .004), (.011, .005)], hi, METAL, 12)
        for i in range(7): a = (i - 3) * .42; s.rod((sin(a) * .011, .243, .002 + cos(a) * .004), (sin(a) * .029, .243 + cos(a) * .024, .002), .0022, hi, METAL, .0003, 4)
        s.loft([(.022, .192, .002), (.034, .214, .002), (.036, .25, .006), (.034, .285, .008)], [(.0095, .0095), (.0085, .0085), .0065, .0045], c, METAL, 9, fine=3); s.loft([(.026, .196, .002), (.037, .216, -.002), (.041, .2, -.004), (.036, .17, -.004)], [.009, .01, .009, .003], c, METAL, 8, fine=2)
        s.lathe(.034, .284, .008, [(.003, -.012), (.0035, .006), (.0085, .013), (.0085, .016), (.005, .017)], hi, METAL, 9); s.lathe(.034, .301, .008, [(.004, 0), (.0068, .006), (.004, .016), (.0005, .025)], 'ffcf5e', GLOW, 8)
        s.loft([(-.023, .19, .002), (-.034, .16, .004), (-.031, .14, .018), (-.024, .145, .026)], [.009, .0085, .007, .005], c, METAL, 8, fine=3); s.box(-.03, .14, .024, .006, .036, .024, hi, METAL, yaw=.4)
    for i in range(9): a = tau * i / 9 + .2; s.tree(sin(a) * .15, .02, cos(a) * .15, .034)

def hoover():
    s = wonder("Hoover Dam", 67); c = 'd6cdb9'; r = s.rng
    # Origin sits at the river. Water stands behind (-z); the arch faces downstream.
    N = 18; v = []; f = []; prof = [(-.1, .13), (0, .1), (.08, .055), (.16, .025), (.2, .016), (.2, -.012), (-.1, -.03)]
    def at(t, out): a = (t - .5) * 1.75; R = .3; return (sin(a) * (R - out), .235 - cos(a) * (R - out))
    for i in range(N + 1):
        for y, o in prof: x, z = at(i / N, -o if False else o); v.append((x, y, z))
    m = len(prof)
    for i in range(N): f += [(i * m + q, i * m + q + 1, i * m + m + q + 1, i * m + m + q) for q in range(m - 1)]
    f += [tuple(range(m)), tuple(range(N * m, N * m + m))]
    s.add(v, f, c, PLASTER)
    for i in range(N):
        a, b = at(i / N, .004), at((i + 1) / N, .004); s.box((a[0] + b[0]) / 2, .2, (a[1] + b[1]) / 2, math.dist(a, b) * 1.03, .007, .032, '7a7872', STONE, yaw=math.atan2(b[0] - a[0], b[1] - a[1]) + pi / 2)
        for o in (-.012, .02): a, b = at(i / N, o), at((i + 1) / N, o); s.box((a[0] + b[0]) / 2, .207, (a[1] + b[1]) / 2, math.dist(a, b) * 1.03, .005, .003, 'e6dfce', STONE, yaw=math.atan2(b[0] - a[0], b[1] - a[1]) + pi / 2)
    for t in (.36, .64): x, z = at(t, .018); s.box(x, .15, z, .024, .075, .016, 'e4dcc8', STONE, yaw=(t - .5) * -1.75); s.box(x, .225, z, .02, .008, .014, 'c9b98f', STONE)
    for x in (-.095, -.035, .035, .095): s.cyl(x, .02, -.155 + abs(x) * .5, .015, .2, 'e0d8c4', STONE, 12); s.cyl(x, .22, -.155 + abs(x) * .5, .018, .012, 'c4b893', STONE, 12); s.lathe(x, .232, -.155 + abs(x) * .5, [(.012, 0), (.01, .012), (.001, .018)], 'a9a08a', METAL, 10); s.box(x * .97, .2, -.11 + abs(x) * .48, .007, .004, .08, 'bfb59d', STONE)
    for sx in (-1, 1):
        with s.push(sx * .1, 0, .13, sx * -.45): s.box(0, -.06, 0, .035, .09, .16, 'dcd3bf', FACADE); s.box(0, .03, 0, .038, .005, .163, 'b7ae9a', STONE)
        s.loft([(sx * .235, .19, -.05), (sx * .22, .09, .1), (sx * .19, -.02, .24)], [.011] * 3, 'c8beab', PLASTER, 7, fine=3)
        for z in (.05, .2): b = (sx * .3, .2 - z * .3, z); s.rod(b, (b[0], b[1] + .07, b[2]), .0022, '8b8f92', METAL, n=4); s.box(b[0], b[1] + .055, b[2], .034, .002, .002, '8b8f92', METAL)

def apollo():
    s = wonder("Apollo Program", 71); r = s.rng; w = 'eeeee9'; k = '26282c'; red = 'b3402f'
    s.box(.08, -.04, .06, .3, .045, .28, 'b5b1a5', STONE); s.box(.08, .005, .06, .22, .02, .2, 'a5a196', STONE, top=.86); s.box(.08, .012, .06, .05, .014, .22, '35322f', STONE)
    x, z = .08, .06; s.box(x, .025, z, .09, .016, .075, '8d9196', METAL)
    y = .041
    s.lathe(x, y, z, [(.02, 0), (.0195, .014), (.0195, .118)], w, METAL, 18); s.lathe(x, y + .118, z, [(.0195, 0), (.0195, .008)], k, METAL, 18); s.lathe(x, y + .126, z, [(.0195, 0), (.0195, .067), (.0125, .082)], w, METAL, 18); s.lathe(x, y + .208, z, [(.0125, 0), (.0125, .048), (.0068, .066), (.0068, .078), (.0012, .092), (.001, .118)], w, METAL, 16)
    for i in range(4): a = i * pi / 2 + pi / 4; s.box(x + sin(a) * .0145, y + .02, z + cos(a) * .0145, .0125, .03, .0125, k, METAL, yaw=a); s.box(x + sin(a) * .0145, y + .085, z + cos(a) * .0145, .0125, .022, .0125, k, METAL, yaw=a); s.add([(x + sin(a) * .019, y + .001, z + cos(a) * .019), (x + sin(a) * .034, y - .002, z + cos(a) * .034), (x + sin(a) * .019, y + .022, z + cos(a) * .019)], [(0, 1, 2)], w, METAL, sheet=True); s.lathe(x + sin(a) * .011, y - .012, z + cos(a) * .011, [(.0065, 0), (.003, .013)], '55565a', METAL, 8)
    # Launch umbilical tower with its swing arms.
    X = x - .062; W = .017
    for q in range(20):
        a, b = .04 + q * .0155, .04 + (q + 1) * .0155; P = [(X + sx * W, z + sz * W) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for i in range(4): j = (i + 1) % 4; s.rod((P[i][0], a, P[i][1]), (P[i][0], b, P[i][1]), .0019, red, METAL, n=4); s.rod((P[i][0], a, P[i][1]), (P[j][0], b, P[j][1]), .001, red, METAL, n=3); s.rod((P[i][0], b, P[i][1]), (P[j][0], b, P[j][1]), .0011, red, METAL, n=3)
        if q % 2 == 0: s.box(X, b, z, W * 2, .0014, W * 2, '8c5a50', METAL)
    for yy in (.09, .14, .185, .225, .262, .3): s.box((X + W + x - .016) / 2, yy, z, x - .016 - X - W, .006, .008, '9a4538', METAL)
    s.rod((X, .35, z), (X + .055, .372, z), .003, red, METAL, n=4); s.rod((X, .35, z), (X, .385, z), .003, red, METAL, n=4); s.rod((X, .385, z), (X, .43, z), .0014, 'dcdcdc', METAL, n=4)
    # Assembly building, crawlerway, tanks and control centre.
    s.box(-.21, -.02, -.19, .15, .2, .13, 'dedcd3', PLASTER); s.box(-.21, .0, -.124, .036, .165, .003, '54575b', METAL); s.box(-.262, .0, -.124, .022, .16, .003, '6a6d72', METAL); s.box(-.16, .0, -.124, .024, .16, .003, '30507c', METAL); s.box(-.21, .0, -.1, .1, .05, .06, 'dedcd3', FACADE)
    s.box(-.3, 0, -.03, .09, .022, .04, 'e4e1d6', FACADE); s.box(-.3, .022, -.03, .03, .008, .03, '5a7c8c', GLASS)
    for i in range(12): t = i / 11; s.box(-.21 + (.0 + .24) * t, -.009, -.09 + (.12) * t, .045, .012, .04, 'b9a886', EARTH, yaw=-1.1)
    for p in ((.27, -.06), (.27, .16), (-.02, .27)): s.cyl(p[0], -.01, p[1], .004, .03, 'aab0b3', METAL, 6); s.lathe(p[0], .012, p[1], [(.004, 0), (.022, .012), (.026, .025), (.022, .038), (.004, .05)], 'f2f1ec', METAL, 14)
    for p in ((.24, .05), (-.08, .16), (.13, -.16)): s.rod((p[0], 0, p[1]), (p[0], .17, p[1]), .0022, 'c2c5c7', METAL, .001, 5); s.box(p[0], .168, p[1], .014, .01, .006, 'fff2cc', GLOW)
    s.box(.2, -.012, -.24, .19, .014, .1, '5f8f9f', WATER)

ALL = [stonehenge, pyramids, hanging, library, colossus, lighthouse, petra, parthenon, colosseum, moai, wall_pieces, machu, inca, cloudforest, chichen, potala, castle, sophia, angkor, forbidden, taj, eiffel, liberty, hoover, apollo]
if __name__ == "__main__":
    for f in ALL: f()
    if len(sys.argv) > 1 and sys.argv[1] != 'all': S[:] = [s for s in S if s.name in sys.argv[1:]]
    for s in S: print(s.name, s.tris())
    bake(S, 14)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/wonders.glb"), S)
