"""The few parts of natural wonders that are not ground or running water: giant trees, geyser cones, drifting ice.
Run: python tools/naturals.py. Writes art/naturals.glb. Everything else is the planet's own terrain, shaped in src/landmarks.gd.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from math import sqrt, hypot
S = []
def new(name): s = Shape(name, len(S) + 41); S.append(s); return s

def value(x, z, seed=0):
    """Smooth value noise on arrays."""
    xi, zi = np.floor(x), np.floor(z); fx, fz = x - xi, z - zi; fx = fx * fx * (3 - 2 * fx); fz = fz * fz * (3 - 2 * fz)
    h = lambda a, b: np.modf(np.abs(np.sin(a * 127.1 + b * 311.7 + seed * 74.7) * 43758.5453))[0]
    return (h(xi, zi) * (1 - fx) + h(xi + 1, zi) * fx) * (1 - fz) + (h(xi, zi + 1) * (1 - fx) + h(xi + 1, zi + 1) * fx) * fz
def fbm(x, z, seed=0, n=4): return sum(value(x * 2 ** k, z * 2 ** k, seed + k) * .5 ** k for k in range(n)) / sum(.5 ** k for k in range(n))
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def frond(s, root, tip, wide, dark, light, out, sag=.0, fold=.35):
    """One flat spray of foliage: pointed, ridged along the middle, lit from above and dark beneath. `out` is the
    way the whole crown faces here, so that sprays are shaded as one mass and not each for itself."""
    a, b = np.array(root, float), np.array(tip, float); d = b - a; l = np.linalg.norm(d)
    side = np.cross(d, (0, 1, 0)); k = np.linalg.norm(side); side = side / k if k > 1e-9 else np.array((1., 0, 0))
    mid = a + d * .55 + np.array((0, wide * fold, 0)); edge = a + d * .48 - np.array((0, sag * l, 0))
    pts = [a, edge + side * wide, mid, edge - side * wide, b - np.array((0, sag * l, 0))]
    n = np.array(out, float) * .6 + np.array((0, .75, 0)); n /= np.linalg.norm(n)
    tint = [mix(dark, light, q) for q in (0, .6, .35, .6, 1)]
    for flip in (0, 1):
        k = len(s.v); q = -1 if flip else 1
        for i, p in enumerate(pts):
            m = n + side * (.4 if i == 1 else -.4 if i == 3 else 0); s.put(p, m * (1, q, 1) / np.linalg.norm(m), tint[i] * (.5 if flip else 1), LEAF)
        for t in ((0, 1, 2), (0, 2, 3), (1, 4, 2), (2, 4, 3)): s.f.append(tuple(k + x for x in (t[::-1] if flip else t)))

# Coast redwoods: bare cinnamon trunks far taller than any other tree, under a narrow crown of drooping, layered boughs.
for k, h in enumerate((.36, .44, .3)):
    s = new("Redwood_%d" % k); r = s.rng; b = h * .036
    s.loft([(0, -.03, 0), (0, .012, 0), (0, h * .3, 0), (.002, h * .7, 0), (0, h * .985, 0)], [(b * 1.8,) * 2, (b * 1.25,) * 2, (b,) * 2, (b * .6,) * 2, (b * .06,) * 2], '8a4a2e', WOOD, 9, cols=[mix('5f3322', 'a05a38', q) for q in (0, .5, 1, .8, .5)], up=(0, 0, 1))
    for i in range(4): a = i * 1.7 + k; s.rod((0, h * (.3 + .035 * i), 0), (cos(a) * h * .05, h * (.31 + .035 * i), sin(a) * h * .05), b * .16, '6d4230', WOOD, b * .05, 3)
    rows = 17
    for i in range(rows):
        t = i / (rows - 1); y = h * (.4 + .575 * t); w = h * (.155 * (1 - t) ** .72 + .012) * (1 - .35 * max(0, .16 - t) / .16)
        for j in range(6 if t < .75 else 4):
            a = i * 1.37 + j * tau / (6 if t < .75 else 4) + r.uniform(-.25, .25); l = w * r.uniform(.72, 1.18); u = np.array((cos(a), 0, sin(a))); x = np.array((-u[2], 0, u[0]))
            root = u * b * .3 + (0, y, 0); tip = u * l + (0, y - l * r.uniform(.12, .42) + h * .03 * t, 0); q = r.random()
            dark, light = mix('16301c', '213f22', q), mix('3f6532', '678a43', q * .7 + .3 * t)
            frond(s, root, tip, l * .27, dark, light, u, .1)
            for e in (-1, 1): m = root + (tip - root) * .42; frond(s, m, m + u * l * .34 + x * e * l * .36 - (0, l * .14, 0), l * .15, dark, light, u, .08)
    for a in range(3): frond(s, (0, h * .95, 0), (cos(a * 2.1) * h * .008, h * 1.02, sin(a * 2.1) * h * .008), h * .008, '213f22', '678a43', (cos(a * 2.1), .3, sin(a * 2.1)))
# Geyser cone: chalky sinter terraces round a vent.
s = new("Geyser"); s.lathe(0, -.01, 0, [(.07, 0), (.055, .012), (.045, .014), (.032, .028), (.022, .031), (.014, .046), (.007, .047), (.005, .03)], 'dcd2c0', PLAIN, 16)
# Baobabs: bottle trunks as thick as a house, and a crown of stubby limbs that ends in small tufts of leaves.
for k, h in enumerate((.2, .225, .175)):
    s = new("Baobab_%d" % k); r = s.rng; b = h * .125
    s.loft([(0, -.02, 0), (0, .006, 0), (.001, h * .35, 0), (0, h * .66, .001), (0, h * .74, 0)], [(b * 1.35,) * 2, (b * 1.12,) * 2, (b * 1.05,) * 2, (b * .82,) * 2, (b * .6,) * 2], '9a7f6c', WOOD, 11, cols=[mix('7c6354', 'bfa08a', q) for q in (0, .4, .9, .7, .5)], up=(0, 0, 1))
    for i in range(9):
        a = i * 2.4 + k; d = h * r.uniform(.17, .34); y = h * r.uniform(.84, 1.0); e = np.array((cos(a) * d, y, sin(a) * d)); m = (cos(a) * d * .55, h * .8, sin(a) * d * .55)
        s.loft([(cos(a) * b * .3, h * .68, sin(a) * b * .3), m, tuple(e)], [b * .3, b * .17, b * .06], '8d7363', WOOD, 5)
        for j in range(4): c = a + (j - 1.5) * .7; s.rod(tuple(e), tuple(e + np.array((cos(c), .5, sin(c))) * h * .06), b * .05, '8d7363', WOOD, b * .02, 3)
        w = h * r.uniform(.09, .13)
        for j in range(15):
            c = j * 2.4 + i; up = 1 - (j + .5) / 15; u = np.array((cos(c) * sqrt(1 - up * up), up * .55, sin(c) * sqrt(1 - up * up))); g = e + (0, h * .02, 0) + u * w * .28
            q = r.random(); frond(s, g, e + (0, h * .02, 0) + u * w * r.uniform(.85, 1.2), w * .3, mix('35491f', '46602a', q), mix('7d9544', 'a0ad58', q), u, .05)
# Moso bamboo: a stand of tall ringed canes that arch over at the tip under light feathery leaves.
for k, h in enumerate((.25, .29, .22)):
    s = new("Moso_%d" % k); r = s.rng
    for i in range(9):
        a = i * 2.4 + k; d = .034 * sqrt((i + .4) / 9); x, z = cos(a) * d, sin(a) * d; g = h * r.uniform(.8, 1.1); c = a + r.uniform(-.8, .8); lean = np.array((cos(c), 0, sin(c))) * g * r.uniform(.06, .17); q = r.random()
        at = lambda f: np.array((x, g * f - g * .05 * f ** 6, z)) + lean * max(0, f) ** 3.2
        path = [at(-.06)] + [at(f / 9) for f in range(1, 10)]; cane = [mix(mix('6f9a38', 'a3bf55', q), 'e0e0b0', .5 * (j % 2)) for j in range(10)]
        s.loft([tuple(p) for p in path], [.0044 * (1 - .75 * j / 9) for j in range(10)], '7e8f3e', WOOD, 5, cols=cane, up=(0, 0, 1))
        for j in range(17):
            f = .66 + .34 * j / 16; e = j * 2.4 + i; u = np.array((cos(e), 0, sin(e))); p = at(f); l = g * r.uniform(.07, .115)
            frond(s, p, p + u * l + (0, -l * r.uniform(.15, .6), 0), l * .17, mix('4a7024', '5f8a2e', q), mix('a9c653', 'd3dc7a', r.random()), u, .16)
# A giant tortoise of the islands.
s = new("Tortoise")
s.dome(0, .006, 0, .022, .021, '4a4236', STONE, 12, 5, sz=1.2)
s.lathe(0, .004, 0, [(.0235, 0), (.024, .003), (.021, .005)], '6a5c46', PLAIN, 12, sz=1.2)
for x in (-1, 1):
    for z in (-1, 1): s.cyl(x * .015, -.004, z * .017, .0052, .013, '5a4e3e', PLAIN, 6, top=.0045)
s.loft([(0, .012, .022), (0, .019, .033), (0, .026, .038)], [.0045, .0036, .0034], '6a5c46', PLAIN, 6); s.blob(0, .027, .042, .0055, '6a5c46', sy=.8, n=6)
# Dragon's blood trees: a bare grey trunk that forks over and over into one dense, flat umbrella.
for k in range(2):
    s = new("Dragon tree_%d" % k); r = s.rng; h = .1 + .02 * k
    s.loft([(0, -.01, 0), (0, h * .3, 0), (0, h * .55, 0)], [.0085, .0066, .006], '9a8a78', WOOD, 7)
    for i in range(7):
        a = i * tau / 7 + k; e = (cos(a) * h * .3, h * .86, sin(a) * h * .3); s.rod((0, h * .52, 0), e, .0032, '9a8a78', WOOD, .002, 4)
        for j in (-1, 1): s.rod(e, (cos(a + j * .3) * h * .5, h * .97, sin(a + j * .3) * h * .5), .0018, '8a7a68', WOOD, .001, 3)
    s.lathe(0, h * .9, 0, [(h * .1, -.002), (h * .5, .004), (h * .62, .011), (h * .56, .021), (h * .3, .031), (.001, .034)], '3f6a34', LEAF, 14)
    for i in range(30): a = i * 2.4; d = h * .58 * sqrt(i / 30); y = h * .9 + .03 - .02 * (d / h) ** 2 * 3; frond(s, (cos(a) * d, y - .006, sin(a) * d), (cos(a) * d * 1.12, y + .009, sin(a) * d * 1.12), .005, '35602c', '7f9c4a', (cos(a) * .4, 1, sin(a) * .4), .05)
# San Juan Parangaricutiro: the tower and the broken front of a church that the lava stopped at.
s = new("San Juan")
s.box(0, .012, 0, .05, .05, .012, 'b8a48c', STONE); s.box(.034, .03, 0, .02, .09, .02, 'c2ad93', STONE); s.box(.034, .082, 0, .024, .006, .024, 'a8937a', STONE); s.box(.034, .1, 0, .015, .03, .015, 'c2ad93', STONE); s.dome(.034, .114, 0, .009, .012, 'a8937a', STONE, 10, 4)
s.box(-.034, .008, 0, .02, .04, .02, 'b8a48c', STONE); s.box(0, .012, -.05, .046, .03, .008, '9f8c76', STONE)
for i in range(16): a = i * 2.4; s.rock(cos(a) * .055, -.004, sin(a) * .05, .034, .026, .03, '2a2624', PLAIN, n=6, rough=.3, rows=3, yaw=a)
# Ice broken from the glacier: tilted blue-white blocks low in the water.
for k in range(2):
    s = new("Berg_%d" % k); r = s.rng
    for x, z, w, h in (((0, 0, .11, .075), (.06, .03, .06, .035)), ((0, 0, .08, .05), (-.05, .02, .07, .062), (.03, -.05, .04, .02)))[k]: s.rock(x, -.03, z, w, h + .03, w * .8, 'dcecf5', PLAIN, n=7, rough=.24, rows=3, yaw=r.random() * 6); s.lathe(x, -.012, z, [(w * .53, 0), (w * .5, .014)], '8cc4dc', PLAIN, 9, sz=.8)
# A komodo dragon, belly low, tongue out.
s = new("Komodo dragon")
s.loft([(0, .008, -.075), (.004, .008, -.05), (0, .011, -.026), (0, .0135, -.01), (0, .0135, .008), (0, .013, .02), (0, .015, .03), (0, .0155, .037), (0, .013, .045)], [(.0008, .0008), (.0028, .003), (.0055, .005), (.0085, .0068), (.008, .0064), (.0052, .0048), (.0052, .0042), (.0042, .0032), (.002, .0014)], '6a5f4a', STONE, 9, fine=3)
for x in (-1, 1):
    for z in (-.012, .012): s.loft([(x * .006, .012, z), (x * .0135, .008, z + .002), (x * .014, 0, z + .005)], [.003, .0022, .0024], '5c5240', STONE, 6)
s.rod((0, .0125, .044), (0, .0118, .053), .0005, 'e8c860', PLAIN, .0003, 3)
# Saint Paul: a wall of karst with a black mouth in it, low over the water. It faces +z.
s = new("Saint Paul cave"); r = s.rng
for x, w, h, z in ((-.062, .05, .1, -.004), (.06, .052, .115, -.006), (-.028, .034, .14, -.022), (.026, .036, .155, -.024), (0, .04, .125, -.034), (-.09, .04, .066, .0), (.09, .038, .075, -.004)): s.rock(x, -.02, z, w, h, w * .9, '8f8f88', ROCK, n=9, rough=.2, rows=7, yaw=x * 30)
s.rock(0, .036, .0, .09, .05, .04, '9a9a92', ROCK, n=11, rough=.16, rows=5)
s.box(0, -.02, -.006, .062, .062, .004, '0a0e0c', PLAIN)
for i in range(9): x = -.026 + i * .0065; s.lathe(x, .037 - .012 * (i % 3) * .5, .012, [(.0004, -.012 - .006 * (i % 2)), (.002, 0)], '7f7f76', STONE, 5)
for i in range(26): a = i * 2.4; x = -.085 + .17 * r.random(); s.blob(x, .07 + .07 * r.random(), .004 + .012 * r.random(), .008 + .006 * r.random(), ('2f6a2a', '4a8238')[i % 2], LEAF, .7, 6)
# Jeju: gnarled black pines, and the maples and oaks of Hallasan in October.
s = new("Black pine"); s.loft([(0, -.004, 0), (.003, .018, .001), (0, .036, 0)], [.0022, .0016, .0008], '4a3a2e', WOOD, 5); [s.blob(x, y, z, r, c, LEAF, .42, 7) for x, y, z, r, c in ((.004, .02, .003, .013, '2f5230'), (-.006, .027, -.002, .012, '3a6236'), (.003, .034, -.003, .0105, '426b3a'), (0, .041, .001, .007, '4a7440'))]
for k, cs in enumerate((('a8441f', 'c8702a'), ('c89a32', 'b8742a'), ('8a3322', 'b8562a'))):
    s = new("Autumn wood_%d" % k)
    for q in range(5): a = q * 2.4; r = .017 * (q / 5) ** .5; x, z = r * cos(a), r * sin(a); s.rod((x, -.004, z), (x, .012, z), .001, '4a3a2e', WOOD, n=4); s.blob(x, .017 + .003 * (q % 3), z, .0105 - .001 * (q % 2), cs[q % 2] if q != 3 else '4a6a30', LEAF, .85, 7)
# O'Brien's Tower on the cliff top.
s = new("O'Brien's Tower"); s.cyl(0, -.004, 0, .0125, .036, '8a8578', STONE, 12); s.cyl(.0135, -.004, .002, .006, .044, '8a8578', STONE, 9)
for i in range(8): a = i * tau / 8; s.box(cos(a) * .0115, .032, sin(a) * .0115, .005, .005, .004, '8a8578', STONE, yaw=-a)
s.box(0, 0, .0125, .005, .01, .001, '2a241e', PLAIN); s.box(-.004, .018, .0122, .003, .006, .001, '2a241e', PLAIN)
# El Arco: the arch of the Cape, with the sky through it. The opening looks along z.
s = new("El Arco"); r = s.rng; G = ('c79a6c', 'b98a5e', 'd6ae80')
s.loft([(-.075, -.03, 0), (-.07, .03, 0), (-.055, .075, 0), (-.02, .098, 0), (.018, .092, 0), (.04, .062, 0), (.048, .025, 0), (.052, -.03, 0)], [(.03, .032), (.027, .03), (.026, .028), (.02, .024), (.016, .021), (.0145, .02), (.016, .021), (.022, .026)], G[0], ROCK, 11, cols=[G[i % 3] for i in range(8)], fine=2)
for x, z, w, h in ((-.105, .004, .06, .15), (-.13, -.02, .06, .115), (-.085, -.02, .05, .12), (-.15, .012, .05, .08), (.075, .008, .03, .035), (.1, -.01, .024, .022)): s.rock(x, -.03, z, w, h, w * .85, G[int(w * 1000) % 3], ROCK, n=9, rough=.24, rows=6, yaw=z * 60)
s = new("Savannah palm"); s.loft([(0, -.004, 0), (.002, .02, .001), (0, .042, 0)], [.0015, .0012, .001], '7a6648', WOOD, 5)
for q in range(9): a = q * 2.4; e = .35 + .5 * (q % 3) / 2; s.loft([(0, .042, 0), (cos(a) * .008, .042 + .007 * e, sin(a) * .008), (cos(a) * .0145, .041 - .004 * (1 - e), sin(a) * .0145)], [(.001, .0005), (.0046, .0007), (.0006, .0004)], ('5f7f35', '74923f', '86984a')[q % 3], LEAF, 5)
# A cardón cactus.
s = new("Cardon"); s.loft([(0, -.004, 0), (0, .03, 0), (0, .058, 0)], [.0042, .0046, .002], '5f7f45', LEAF, 7, fine=2)
for a, y, h in ((0, .016, .03), (2.3, .022, .026), (4.2, .013, .034)): s.loft([(cos(a) * .004, y, sin(a) * .004), (cos(a) * .012, y + .004, sin(a) * .012), (cos(a) * .0135, y + h, sin(a) * .0135)], [.0026, .003, .0014], '6a8a4c', LEAF, 6, fine=2)
# A kapok: buttressed grey trunk, bare to a great flat crown.
s = new("Kapok"); r = s.rng; s.loft([(0, -.01, 0), (0, .03, 0), (0, .1, 0), (.004, .16, 0)], [.0095, .0062, .0052, .004], '9a8f7e', WOOD, 8)
for i in range(6): a = i * tau / 6; s.loft([(cos(a) * .022, -.006, sin(a) * .022), (cos(a) * .009, .012, sin(a) * .009), (cos(a) * .004, .036, sin(a) * .004)], [(.0016, .003), (.0022, .008), (.0018, .003)], '8a806f', WOOD, 5)
for i in range(7): a = i * tau / 7; e = (cos(a) * .05, .17 + .014 * (i % 2), sin(a) * .05); s.rod((.002, .125, 0), e, .0026, '9a8f7e', WOOD, .0014, 4); s.blob(e[0], e[1] + .006, e[2], .029, ('2f6428', '3d7a30', '4c8a38')[i % 3], LEAF, .5, 9)
s.blob(0, .19, 0, .036, '4c8a38', LEAF, .5, 10)
# Victoria amazonica: round leaves with a turned-up rim, and a white flower.
s = new("Victoria lily"); r = s.rng
for x, z, q in ((0, 0, .013), (.024, .008, .01), (-.02, .016, .011), (.006, -.024, .009), (-.02, -.014, .007)): s.lathe(x, 0, z, [(q, .0022), (q * .97, .0006), (.0005, .0008)], '5f8f3a', LEAF, 14); s.lathe(x, 0, z, [(q * .93, 0), (q, .0024)], '9a5a4a', PLAIN, 14)
for x, z, c in ((.012, -.006, 'f8f0ee'), (-.006, .022, 'e8a8b8')): s.lathe(x, .001, z, [(.001, 0), (.0045, .003), (.001, .0035)], c, PLAIN, 8)
if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles", {s.name: s.tris() for s in S}); bake(S, 12)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/naturals.glb"), S)
