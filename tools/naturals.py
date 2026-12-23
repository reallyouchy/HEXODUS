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
# Ice broken from the glacier: tilted blue-white blocks low in the water.
for k in range(2):
    s = new("Berg_%d" % k); r = s.rng
    for x, z, w, h in (((0, 0, .11, .075), (.06, .03, .06, .035)), ((0, 0, .08, .05), (-.05, .02, .07, .062), (.03, -.05, .04, .02)))[k]: s.rock(x, -.03, z, w, h + .03, w * .8, 'dcecf5', PLAIN, n=7, rough=.24, rows=3, yaw=r.random() * 6); s.lathe(x, -.012, z, [(w * .53, 0), (w * .5, .014)], '8cc4dc', PLAIN, 9, sz=.8)
if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles", {s.name: s.tris() for s in S}); bake(S, 12)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/naturals.glb"), S)
