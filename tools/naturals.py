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

# Coast redwoods: fluted cinnamon trunks far taller than any other tree, bare for a third of their height, under a narrow
# crown of drooping boughs with some dead spikes below it.
def redwood(name, h, k):
    s = new(name); r = s.rng; b = h * .031
    s.stem([(0, -.03, 0), (0, h * .04, 0), (h * .002, h * .3, 0), (-h * .003, h * .65, h * .002), (0, h * .985, 0)], [b * 1.35, b * 1.2, b, b * .55, b * .08], '4a2c20', '9a6a50', 14, .09, 6, 1.1, 5, seed=k, reach=.07)
    for i in range(7): a = i * 2.4 + k; y = h * (.2 + .026 * i); s.rod((0, y, 0), (cos(a) * h * .05, y + h * .008, sin(a) * h * .05), b * .11, '6d4a38', BARK, b * .03, 3)
    rows = 17
    for i in range(rows):
        t = i / (rows - 1); y = h * (.36 + .6 * t); w = h * (.165 * (1 - t) ** .75 + .014) * (1 - .4 * max(0, .2 - t) / .2); n = 6 if t < .6 else 5 if t < .85 else 4
        for j in range(n):
            a = i * 1.37 + j * tau / n + r.uniform(-.3, .3); l = w * r.uniform(.75, 1.2); u = np.array((cos(a), 0, sin(a))); sag = l * (.5 - .55 * t) * r.uniform(.7, 1.2); root = u * b * .4 + (0, y, 0); q = r.random()
            lo, hi = mix(mix('14281a', '1f3a22', q), '3a5a2c', .4 * t), mix(mix('3c6634', '6b8f46', q), '8aa552', .35 * t)
            s.bough([root, root + u * l * .55 - (0, sag * .3, 0), root + u * l - (0, sag, 0)], l * .4, BOUGH, lo, hi, .4, u * .6 + (0, .5, 0))
    for a in (0, 1.6): s.card((0, h * .985, 0), (cos(a) * h * .02, 0, sin(a) * h * .02), (0, h * .04, 0), BOUGH, (cos(a), 1, sin(a)), '2a4a2a', '7f9f50')
for k, h in enumerate((.36, .44, .3)): redwood("Redwood_%d" % k, h, k)
# Geyser cone: chalky sinter terraces round a vent.
s = new("Geyser"); s.lathe(0, -.01, 0, [(.07, 0), (.055, .012), (.045, .014), (.032, .028), (.022, .031), (.014, .046), (.007, .047), (.005, .03)], 'dcd2c0', PLAIN, 16)
# Baobabs: bottle trunks as thick as a house, folded like hide, and a crown of stubby limbs that ends in small tufts of leaves.
for k, h in enumerate((.2, .225, .175)):
    s = new("Baobab_%d" % k); r = s.rng; b = h * .118
    s.stem([(0, -.02, 0), (0, h * .05, 0), (h * .01, h * .36, 0), (0, h * .62, h * .008), (0, h * .75, 0)], [b * 1.2, b * 1.12, b * 1.06, b * .86, b * .56], '7a604f', 'c4a690', 18, .05, 9, .5, 7, seed=k * 2, reach=.09)
    for i in range(9):
        a = i * 2.4 + k; d = h * (r.uniform(.23, .37) if i > 2 else .11); y = h * (r.uniform(.86, 1.0) if i > 2 else 1.05); e = np.array((cos(a) * d, y, sin(a) * d))
        s.stem([(cos(a) * b * .25, h * .66, sin(a) * b * .25), (cos(a) * d * .5, h * .79, sin(a) * d * .5), tuple(e)], [b * .34, b * .17, b * .06], '7a604f', 'b89a84', 7, .05, 3, fine=2, seed=i)
        for j in range(4): c = a + (j - 1.5) * .75; q = e + np.array((cos(c), .45, sin(c))) * h * .07; s.rod(tuple(e), tuple(q), b * .05, '8d7363', BARK, b * .02, 3); s.crown(q + (0, h * .012, 0), h * r.uniform(.05, .066), .55, BROAD, '3f5426', '96a55a', 5, .85, .5)
# Moso bamboo: a stand of tall ringed canes that arch over at the tip under light feathery leaves.
for k, h in enumerate((.25, .29, .22)):
    s = new("Moso_%d" % k); r = s.rng
    for i in range(9):
        a = i * 2.4 + k; d = .034 * sqrt((i + .4) / 9); x, z = cos(a) * d, sin(a) * d; g = h * r.uniform(.8, 1.1); c = a + r.uniform(-.8, .8); lean = np.array((cos(c), 0, sin(c))) * g * r.uniform(.06, .17); q = r.random()
        at = lambda f: np.array((x, g * f - g * .05 * f ** 6, z)) + lean * max(0, f) ** 3.2; body_ = mix('5f8a34', '9cb850', q); path = []; rad = []; cols = []
        # Every joint is a pale ring that stands out a little from the cane.
        for j in range(8): f = j / 7; w = .0043 * (1 - .75 * f); path += [tuple(at(f - .012)), tuple(at(f)), tuple(at(f + .012))]; rad += [w, w * 1.16, w]; cols += [mix(body_, 'e8e8c4', .1), mix(body_, 'e8e8c4', .65), body_]
        s.loft([(x, -.012, z)] + path, [.0043] + rad, '7e8f3e', PLAIN, 5, cols=[body_] + cols, up=(0, 0, 1))
        for j in range(8):
            f = .56 + .43 * j / 7; e = j * 2.4 + i; u = np.array((cos(e), 0, sin(e))); p = at(f); l = g * r.uniform(.09, .14) * (1.15 - .4 * f)
            s.bough([p, p + u * l * .6 + (0, l * .12, 0), p + u * l * 1.15 - (0, l * r.uniform(.2, .6), 0)], l * .62, LANCE, mix('45662a', '567a34', q), mix('8fae52', 'b4c46e', r.random()), .3, u * .5 + (0, .6, 0))
# A giant tortoise of the islands.
s = new("Tortoise")
s.dome(0, .006, 0, .022, .021, '4a4236', STONE, 12, 5, sz=1.2)
s.lathe(0, .004, 0, [(.0235, 0), (.024, .003), (.021, .005)], '6a5c46', PLAIN, 12, sz=1.2)
for x in (-1, 1):
    for z in (-1, 1): s.cyl(x * .015, -.004, z * .017, .0052, .013, '5a4e3e', PLAIN, 6, top=.0045)
s.loft([(0, .012, .022), (0, .019, .033), (0, .026, .038)], [.0045, .0036, .0034], '6a5c46', PLAIN, 6); s.blob(0, .027, .042, .0055, '6a5c46', sy=.8, n=6)
# Dragon's blood trees: a bare grey trunk that forks over and over into one dense, flat umbrella of stiff rosettes.
for k in range(2):
    s = new("Dragon tree_%d" % k); r = s.rng; h = .1 + .02 * k; BL, BH = '7d6f60', 'b5a592'
    s.stem([(0, -.01, 0), (h * .01, h * .28, 0), (0, h * .55, 0)], [.0088, .0068, .0064], BL, BH, 11, .07, 4, .5, 4, fine=3, seed=k)
    for i in range(7):
        a = i * tau / 7 + k; e = (cos(a) * h * .26, h * .8, sin(a) * h * .26); s.stem([(0, h * .5, 0), (cos(a) * h * .13, h * .66, sin(a) * h * .13), e], [.0042, .0032, .0024], BL, BH, 6, .04, 2, fine=2, seed=i)
        for j in (-1, 0, 1): b_ = a + j * .34; m = (cos(b_) * h * .42, h * .91, sin(b_) * h * .42); s.rod(e, m, .0019, BL, BARK, .0013, 4); [s.rod(m, (cos(b_ + t * .13) * h * .55, h * .97, sin(b_ + t * .13) * h * .55), .0011, BL, BARK, .0006, 3) for t in (-1, 1)]
    s.lathe(0, h * .9, 0, [(h * .08, .004), (h * .46, .006), (h * .58, .011), (h * .5, .017), (h * .26, .024), (.001, .026)], '34502c', LEAF, 14)
    for i in range(64):
        a = i * 2.39996; d = h * .61 * sqrt((i + .5) / 64); y = h * .9 + .023 - .042 * (d / h) ** 2; u = np.array((cos(a), 0, sin(a))); o = u * (d / h) * 1.5 + (0, 1, 0); o = o / np.linalg.norm(o); l = h * r.uniform(.075, .1); e = np.cross(o, (sin(a * 3), .1, cos(a * 3))); e = e / np.linalg.norm(e); t = r.random()
        s.card(u * d + (0, y, 0) + o * l * .55, e * l, o * l, GRASS, o + (0, .4, 0), mix('2c4a22', '3a5c2c', t), mix('7c9850', 'a8b86a', t))
# San Juan Parangaricutiro: the tower and the broken front of a church that the lava stopped at.
s = new("San Juan")
s.box(0, .012, 0, .05, .05, .012, 'b8a48c', STONE); s.box(.034, .03, 0, .02, .09, .02, 'c2ad93', STONE); s.box(.034, .082, 0, .024, .006, .024, 'a8937a', STONE); s.box(.034, .1, 0, .015, .03, .015, 'c2ad93', STONE); s.dome(.034, .114, 0, .009, .012, 'a8937a', STONE, 10, 4)
s.box(-.034, .008, 0, .02, .04, .02, 'b8a48c', STONE); s.box(0, .012, -.05, .046, .03, .008, '9f8c76', STONE)
for i in range(16): a = i * 2.4; s.rock(cos(a) * .055, -.004, sin(a) * .05, .034, .026, .03, '2a2624', PLAIN, n=6, rough=.3, rows=3, yaw=a)
# Ice broken from the glacier: tilted blocks low in the water, white and weathered above, blue where they broke, with a wet foot.
def ice(s, x, z, w, h, d, yaw, lean=0.):
    r = s.rng; n = 13; rows = 9; v = []; f = []; cc = []; ph = [r.random() * 6 for _ in range(4)]; flat = [(r.random() * tau, r.uniform(.62, .9)) for _ in range(5)]
    for q in range(rows + 1):
        t = q / rows; y = -.035 + (h + .035) * t; g = (1 - .42 * t ** 1.6) * (.4 if q == rows else 1 - .16 * max(0, t - .8) / .2)
        for i in range(n):
            a = tau * i / n; u = (cos(a), sin(a)); k = 1.12
            for b, m in flat: c = cos(a - b); k = min(k, m / c) if c > .2 else k   # sheer broken faces
            k *= g * (1 + .05 * sin(a * 3 + t * 5 + ph[0]) + .04 * sin(a * 7 + t * 13 + ph[1])); top = .16 * h * t ** 3 * sin(a + ph[2]) + .06 * h * t ** 2 * sin(a * 3 + ph[3])
            v.append((u[0] * k * w / 2 + lean * t * w, y + top, u[1] * k * d / 2)); band = .5 + .5 * sin(y * 420 + a + ph[0]); c = mix('8fc4dc', 'e9f4f8', smooth(.0, .75, t + .12 * sin(a * 2 + ph[1]))); c = c + (mix('5fa8cc', '86c4dd', band) - c) * (.55 * (1 - t) * (band > .55)); cc.append(c * (.62 if y < -.004 else .86 if y < .004 else 1))
    for q in range(rows):
        for i in range(n): j = (i + 1) % n; f.append((q * n + i, q * n + j, q * n + n + j, q * n + n + i))
    f += [tuple(range(n))[::-1]]; m = len(v); v.append((lean * w, h * 1.03, 0)); cc.append(hexcol('f6fbfd')); f += [(rows * n + i, rows * n + (i + 1) % n, m) for i in range(n)]
    with s.push(x, 0, z, yaw): s.add(v, f, 'ffffff', PLAIN, True, cols=np.array(cc), jitter=.02)
for k in range(2):
    s = new("Berg_%d" % k); r = s.rng
    for x, z, w, h in (((0, 0, .11, .07), (.064, .026, .058, .034), (-.04, .05, .034, .013), (.03, -.052, .026, .01)), ((0, 0, .08, .046), (-.052, .016, .07, .066), (.034, -.046, .04, .018), (.05, .03, .022, .008)))[k]: ice(s, x, z, w, h, w * r.uniform(.7, .95), r.random() * 6, r.uniform(-.12, .12))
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
s = new("Black pine"); s.stem([(0, -.005, 0), (.004, .012, .001), (.0005, .024, .002), (.004, .037, 0)], [.0027, .0021, .0016, .0008], '3a2c24', '7a6350', 8, .08, 3, .5, 4)
for i, (x, y, z, q) in enumerate(((.0125, .02, .004, .0105), (-.011, .026, -.003, .0115), (.003, .029, -.011, .0095), (-.002, .031, .0105, .009), (.0045, .0385, .0005, .0105))): s.rod((.002, y - .006, .001), (x, y - .001, z), .0009, '4a3a2e', BARK, .0004, 4); s.crown((x, y, z), q, .42, BOUGH, '1c3826', '5a7c4a', 15, .46, .75)
for k, cs in enumerate((('8e2f16', 'e0843a', 'b8431e'), ('a86a1c', 'f0c250', 'd0902c'), ('6e1c18', 'd05a30', 'a02c22'))):
    s = new("Autumn wood_%d" % k)
    for q in range(5):
        a = q * 2.4; d = .0185 * (q / 5) ** .5; x, z = d * cos(a), d * sin(a); h = .017 + .0035 * (q % 3); lo, hi = (cs[0], cs[1]) if q % 2 else (cs[0], cs[2]); lo, hi = (lo, hi) if q != 3 else ('33501f', '8ba048')
        s.stem([(x, -.004, z), (x + .0008, h * .5, z), (x, h, z)], [.0013, .001, .0005], '54402f', '8a705a', 6, .05, 3, .4, 4, fine=2, seed=q)
        for j in range(3): b = j * 2.1 + q; s.crown((x + cos(b) * .0045, h + .0028 * (j % 2), z + sin(b) * .0045), .0078, .85, BROAD if q % 2 else FINE, lo, hi, 9, .72, .7)
# O'Brien's Tower on the cliff top.
s = new("O'Brien's Tower"); s.cyl(0, -.004, 0, .0125, .036, '8a8578', STONE, 12); s.cyl(.0135, -.004, .002, .006, .044, '8a8578', STONE, 9)
for i in range(8): a = i * tau / 8; s.box(cos(a) * .0115, .032, sin(a) * .0115, .005, .005, .004, '8a8578', STONE, yaw=-a)
s.box(0, 0, .0125, .005, .01, .001, '2a241e', PLAIN); s.box(-.004, .018, .0122, .003, .006, .001, '2a241e', PLAIN)
# El Arco: the arch of the Cape, with the sky through it. The opening looks along z.
s = new("El Arco"); r = s.rng; G = ('c79a6c', 'b98a5e', 'd6ae80')
s.loft([(-.075, -.03, 0), (-.07, .03, 0), (-.055, .075, 0), (-.02, .098, 0), (.018, .092, 0), (.04, .062, 0), (.048, .025, 0), (.052, -.03, 0)], [(.03, .032), (.027, .03), (.026, .028), (.02, .024), (.016, .021), (.0145, .02), (.016, .021), (.022, .026)], G[0], ROCK, 11, cols=[G[i % 3] for i in range(8)], fine=2)
for x, z, w, h in ((-.105, .004, .06, .15), (-.13, -.02, .06, .115), (-.085, -.02, .05, .12), (-.15, .012, .05, .08), (.075, .008, .03, .035), (.1, -.01, .024, .022)): s.rock(x, -.03, z, w, h, w * .85, G[int(w * 1000) % 3], ROCK, n=9, rough=.24, rows=6, yaw=z * 60)
s = new("Savannah palm"); r = s.rng; s.stem([(0, -.004, 0), (.0022, .018, .001), (.001, .042, 0)], [.0017, .0012, .001], '5f4f3a', '9a8668', 7, .03, 3, .5, 3)
def palmhead(s, at, l, count, low, high, wide=.16, old='8a7a4a'):
    """Fronds that rise, arch over and hang, the oldest dry against the stem."""
    at = np.array(at, float); r = s.rng
    for q in range(count):
        a = q * 2.39996; t = q / (count - 1); e = 1.15 - 1.75 * t; u = np.array((cos(a), 0, sin(a))); m = l * r.uniform(.85, 1.1); dry = t > .86
        p = [at, at + (u * .36 + (0, .3 * e + .1, 0)) * m, at + (u * .72 + (0, .34 * e - .06, 0)) * m, at + (u * (1. if not dry else .7) + (0, .16 * e - .36, 0)) * m]
        s.bough(p, m * wide * 1.5, FAN if s.name[0] == 'S' else PALM, mix(low, old, dry), mix(high, old, dry), .55, u * .4 + (0, .7, 0))
palmhead(s, (.001, .042, 0), .02, 15, '3f6428', 'a3b45a')
# A cardón cactus: columns with deep pleats and pale thorns along the ribs.
def pleated(s, path, radii, low, high, ribs=9, fine=3):
    n = ribs * 4; a0 = len(s.v); s.stem(path, radii, low, high, n, .13, ribs, code=PLAIN, fine=fine, twist=0); [s.c.__setitem__(i, s.c[i] + (hexcol('e6e0b8') - s.c[i]) * .5) for i in range(a0, len(s.v)) if (i - a0) % 4 == 0 and ((i - a0) // n) % 2 == 0]
s = new("Cardon"); pleated(s, [(0, -.004, 0), (0, .02, 0), (0, .046, 0), (0, .0585, 0), (0, .0605, 0)], [.0042, .0047, .0042, .0028, .0006], '2f4a2a', '86a564', 11)
for a, y, h in ((0, .014, .034), (2.3, .021, .028), (4.2, .011, .038), (5.3, .024, .02)): c, d = cos(a), sin(a); pleated(s, [(c * .002, y, d * .002), (c * .0095, y + .002, d * .0095), (c * .0128, y + .009, d * .0128), (c * .0132, y + h - .003, d * .0132), (c * .0132, y + h, d * .0132)], [.0024, .0027, .0029, .0022, .0005], '2f4a2a', '8fae6c', 9, 2)
# A kapok: buttresses taller than a man, a bare grey trunk, and a great flat crown on spreading limbs.
s = new("Kapok"); r = s.rng; s.stem([(0, -.01, 0), (0, .03, 0), (.002, .1, 0), (.003, .152, 0)], [.0064, .0062, .0052, .0042], '8a8070', 'c9bfae', 18, .05, 6, 1.6, 6, fine=4, seed=0, reach=.16)
for i in range(6): a = i * tau / 6; s.add([(cos(a) * .026, -.006, sin(a) * .026), (cos(a) * .015, .008, sin(a) * .015), (cos(a) * .007, .03, sin(a) * .007), (cos(a) * .0045, .05, sin(a) * .0045), (cos(a) * .003, -.006, sin(a) * .003)], [(0, 1, 2, 3, 4), (4, 3, 2, 1, 0)], 'a89e8c', BARK, sheet=True)
for i in range(8):
    a = i * tau / 8; d = .052 + .008 * (i % 2); e = (cos(a) * d, .172 + .014 * (i % 2), sin(a) * d); s.stem([(.002, .12 + .003 * i, 0), (cos(a) * d * .5, .152, sin(a) * d * .5), e], [.0028, .002, .0011], '8a8070', 'c0b6a4', 6, .04, 2, fine=2); q = r.random()
    s.crown((e[0], e[1] + .008, e[2]), .029, .5, BROAD, mix('1c4420', '2a5226', q), mix('5c7c44', '7f9a50', q), 16, .5, .74)
s.crown((0, .198, 0), .037, .48, BROAD, '24441f', '8aa052', 22, .42, .76)
# Victoria amazonica: round leaves with a turned-up rim, ribbed like a wheel, and white flowers.
s = new("Victoria lily"); r = s.rng
for x, z, q in ((0, 0, .013), (.0245, .008, .0105), (-.021, .016, .011), (.006, -.025, .0095), (-.021, -.0145, .008), (.021, -.017, .0055)):
    n = 26; rows = [(.02, .0010), (.35, .0009), (.72, .0011), (.93, .0012), (1., .0032)]; v = []; f = []; cc = []; g = r.random(); t0 = r.random() * 6
    for j, (k, y) in enumerate(rows):
        for i in range(n): a = tau * i / n + t0; b = q * k * (1 - .16 * (abs(((i + .5) / n) - .5) < .02)); v.append((cos(a) * b, y, sin(a) * b)); c = mix(mix('5d8f36', '7da646', g), 'b8c86a', .35 * (i % 2) * (k > .1)); cc.append(mix(c, 'a8574a', .8) if j == 4 else c * (.85 + .2 * k))
    for j in range(4):
        for i in range(n): m = (i + 1) % n; f.append((j * n + i, j * n + m, j * n + n + m, j * n + n + i))
    f += [t[::-1] for t in f]
    with s.push(x, 0, z): s.add(v, f, 'ffffff', PLAIN, True, cols=np.array(cc), sheet=True, jitter=.02)
for x, z, c in ((.0125, -.0075, 'fbf4f2'), (-.006, .022, 'eba6bc'), (-.012, -.026, 'fbf4f2')):
    for j in range(18): a = j * 2.4; t = j / 17; u = np.array((cos(a), 0, sin(a))); e = np.array((-u[2], 0, u[0])); l = .0052 * (1 - .45 * t); y = .3 + 1.2 * t; p = np.array((x, .0014, z)); m = p + u * l * .5 + (0, l * .3 * y, 0); s.add([p, m + e * l * .2, p + u * l + (0, l * .5 * y, 0), m - e * l * .2], [(0, 1, 2, 3), (3, 2, 1, 0)], mix(c, 'ffffff', .3 * t), PLAIN, sheet=True)
if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles", {s.name: s.tris() for s in S}); bake(S, 12)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/naturals.glb"), S)
