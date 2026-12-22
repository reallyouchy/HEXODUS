"""Natural wonders that a height field cannot hold: overhangs, towers, columns, falling water, giant trees.
Run: python tools/naturals.py. Writes art/naturals.glb. The rest of each landmark is sculpted in src/planet.gd.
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

def field(name, half, n, height, colour, code=PLAIN):
    s = new(name); g = np.linspace(-1, 1, n); x, z = np.meshgrid(g * half[0], g * half[1], indexing='ij')
    y = height(x, z); c = colour(x, y, z); v = np.stack([x, y, z], -1).reshape(-1, 3); f = []
    for i in range(n - 1):
        for j in range(n - 1):
            a = i * n + j; q = (a, a + 1, a + n + 1, a + n)
            if max(v[k][1] for k in q) > -.028: f.append(q)
    s.add(v, f, 'ffffff', code, smooth=True, jitter=0, cols=c.reshape(-1, 3)); return s

# Uluru: one steep-sided red dome, fluted by old rain.
def uluru_h(x, z):
    a = np.arctan2(z / .25, x / .37); r = np.hypot(x / .37, z / .25) * (1 + .07 * np.sin(a * 3 + 1) + .05 * np.sin(a * 5) + .1 * (fbm(x * 9 + 3, z * 9, 5) - .5))
    flute = .5 + .5 * np.cos(a * 46 + 3 * fbm(x * 12, z * 12, 2)); edge = smooth(1.0, .72, r + .03 * flute * smooth(.6, 1, r))
    return edge * (.17 + .075 * (1 - r * r) + .028 * fbm(x * 14, z * 14, 9) - .01 * smooth(.6, .9, r) * flute) - .035
def uluru_c(x, y, z):
    band = fbm(x * 6, y * 90 + x * 9, 3)[..., None]; dark = smooth(.6, .85, fbm(np.arctan2(z, x) * 16, y * 6, 8))[..., None] * smooth(.17, .1, y)[..., None]
    return (hexcol('c47a58') * (1 - band) + hexcol('e6a878') * band) * (1 - .34 * dark)
field("Uluru", (.44, .33), 120, uluru_h, uluru_c)

def tower(s, x, z, r, h, cols, top, code=ROCK, lean=.1, n=9, base=-.05):
    q = s.rng; m = 9; path, radii, cc = [], [], []; dx, dz = q.uniform(-lean, lean) * r, q.uniform(-lean, lean) * r
    for k in range(m):
        t = k / (m - 1); w = (1.12 - .3 * t + .14 * sin(k * 2.1 + x * 90)) * (1 if k < m - 1 else .62); path.append((x + dx * t * 2, base + (h - base) * t, z + dz * t * 2)); radii.append((r * w * q.uniform(.9, 1.12), r * w * q.uniform(.9, 1.12))); cc.append(mix(cols[0], cols[1], q.random()))
    s.loft(path, radii, cols[0], code, n, smooth=False, fine=0, cols=cc, up=(0, 0, 1), jitter=.1)
    tx, tz = x + dx * 2, z + dz * 2
    for k in range(top): a = k * 2.4 + x * 50; d = r * .75 * sqrt((k + .4) / max(1, top)); s.blob(tx + cos(a) * d, h + r * .05, tz + sin(a) * d, r * q.uniform(.34, .52), ('3f6132', '557a3a', '6a8a42')[k % 3], sy=1.05, n=6)

# Zhangjiajie: a crowd of quartz-sandstone pillars with pines on their heads.
s = new("Zhangjiajie Pillars"); r = s.rng; done = []
for k in range(220):
    a, d = r.random() * tau, .43 * sqrt(r.random()); x, z = cos(a) * d, sin(a) * d; w = r.uniform(.022, .05)
    if any(hypot(x - p[0], z - p[1]) < (w + p[2]) * 1.12 for p in done): continue
    done.append((x, z, w)); h = (.34 - .36 * d) * r.uniform(.62, 1.2); tower(s, x, z, w, h, ('a08a70', 'c4a988'), 7)
    for q in range(3): b = r.random() * tau; y = h * r.uniform(.25, .8); s.blob(x + cos(b) * w * .95, y, z + sin(b) * w * .95, w * .26, '4c6d36', sy=.8, n=5)
    if len(done) > 25: break
# Ha Long Bay: limestone islands, undercut at the waterline and shaggy with jungle.
s = new("Ha Long Bay"); r = s.rng; done = []
for k in range(300):
    a, d = r.random() * tau, .45 * sqrt(r.random()); x, z = cos(a) * d, sin(a) * d; w = r.uniform(.028, .072)
    if any(hypot(x - p[0], z - p[1]) < (w + p[2]) * 1.35 for p in done): continue
    done.append((x, z, w)); h = w * r.uniform(1.7, 3.2)
    path = [(x, -.09, z), (x, -.002, z), (x, .009, z), (x, h * .35, z), (x + w * .1, h * .68, z), (x + w * .12, h * .9, z), (x + w * .1, h, z)]; m = [.92, .8, .98, 1, .82, .52, .16]
    s.loft(path, [(w * q * r.uniform(.97, 1.03), w * q * r.uniform(.86, .94)) for q in m], '8f948c', ROCK, 11, smooth=False, cols=[mix('7c8078', 'b9bab0', r.random()) for _ in m], up=(0, 0, 1), jitter=.1)
    for q in range(38): b = q * 2.4; e = r.random(); y = h * (.42 + .55 * e); ww = w * (1.02 - .88 * max(0, (y / h - .35) / .65) ** 1.4); s.blob(x + cos(b) * ww * .86 + w * .1 * y / h, y, z + sin(b) * ww * .8, w * r.uniform(.22, .36), ('35582b', '47702f', '5d8638')[q % 3], sy=.85, n=6)
    if len(done) > 15: break
# Giant's Causeway: packed basalt columns stepping down to the surf (+Z).
s = new("Giant's Causeway"); r = s.rng; c = .0185
for i in range(-26, 27):
    for j in range(-22, 23):
        x = (i + .5 * (j % 2)) * c * 1.0; z = j * c * .866
        if hypot(x / .43, z / .38) + r.uniform(-.06, .06) > 1: continue
        t = (z / .38 + 1) / 2; lump = value(np.array(x * 9.), np.array(z * 9.), 4); h = .15 * (1 - t) ** 1.6 + .055 * float(lump) + r.uniform(-.008, .008) - .03 - .1 * min(1, hypot(x / .43, z / .38)) ** 5
        w = c * .56; ring = [(x + w * cos(q * pi / 3 + pi / 6), z + w * sin(q * pi / 3 + pi / 6)) for q in range(6)]; tone = mix('77736e', 'a89f90', r.random()); lichen = mix(tone, 'a3a06a', .35 * r.random())
        v = [(a, -.06, b) for a, b in ring] + [(a, h, b) for a, b in ring] + [(x, h + .0012, z)]
        s.add(v, [(q, (q + 1) % 6, 6 + (q + 1) % 6, 6 + q)[::-1] for q in range(6)], tone, PLAIN, jitter=.06); s.add(v[6:], [(q, (q + 1) % 6, 6)[::-1] for q in range(6)], lichen, PLAIN, jitter=.04)
# Delicate Arch: a free-standing loop of red sandstone on a slickrock bowl.
s = new("Delicate Arch"); r = s.rng
p, w, cc = [], [], []
for k in range(25):
    t = k / 24; a = pi * t; p.append((-.12 * cos(a) * (1 + .1 * sin(a)), -.03 + .275 * sin(a) ** .8, .012 * sin(k))); b = .021 + .016 * abs(cos(a)) ** 3 + .008 * sin(k * 1.7) + .012 * sin(a) ** 6; w.append((b * 1.05, b * 1.25)); cc.append(mix('c27a56', 'eebc90', .5 + .5 * sin(k * 1.9)))
s.loft(p, w, 'c86f3f', PLAIN, 12, cols=cc, up=(0, 0, 1), fine=2, jitter=.05)
for x, z, h, d in ((-.31, -.12, .15, .05), (.3, -.18, .2, .06), (.36, .1, .09, .045), (-.26, .2, .06, .05), (.08, -.32, .12, .06), (-.1, -.3, .08, .07)): s.rock(x, -.03, z, d * 2.2, h, d * 1.5, 'd49068', PLAIN, n=9, rough=.2, rows=6, smooth=True, cols=None)
# Victoria Falls: the lip, the curtain and the churned gorge. River arrives from -Z and leaves toward +Z.
s = new("Victoria Falls"); r = s.rng; N = 34; W = .8; H = .2
lip = lambda x: .035 * sin(x * 13) + .02 * sin(x * 31 + 1)
for i in range(N):
    x0, x1 = (i / N - .5) * W, ((i + 1) / N - .5) * W; z0, z1 = lip(x0), lip(x1); island = i in (6, 13, 14, 22, 29); col = mix('5a5148', '7d6f5e', r.random())
    s.add([(x0, -.05, z0), (x1, -.05, z1), (x1, H, z1), (x0, H, z0)], [(0, 1, 2, 3), (3, 2, 1, 0)], col, ROCK, jitter=.1, sheet=True)
    s.add([(x0, H, z0), (x1, H, z1), (x1, H - .003, z1 - .07), (x0, H - .003, z0 - .07)], [(0, 1, 2, 3), (3, 2, 1, 0)], '66823f' if island else '5f8f98', EARTH if island else WATER, sheet=True)
    if island: s.rock((x0 + x1) / 2, H - .01, (z0 + z1) / 2 - .01, .034, .03, .04, '6a6354', ROCK, n=7); s.blob((x0 + x1) / 2, H + .02, (z0 + z1) / 2 - .022, .016, '4d7434'); continue
    q = 6; v = []
    for k in range(q + 1):
        t = k / q; o = .006 + .03 * t ** .6; yy = H + .002 - (H + .045) * t; v += [(x0, yy, z0 + o), (x1, yy, z1 + o)]
    s.add(v, [(2 * k + 2, 2 * k + 3, 2 * k + 1, 2 * k) for k in range(q)] + [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(q)], 'e4f1f4', WATER, jitter=.05, sheet=True)
for i in range(30): x = r.uniform(-.4, .4); s.rock(x, -.06, lip(x) + r.uniform(.05, .11), r.uniform(.02, .05), r.uniform(.05, .08), r.uniform(.02, .05), '5c554b', ROCK, n=6)
for q in (-1, 1):
    for k in range(6): s.rock(q * (.42 + .03 * (k % 3)), -.06, -.15 + .07 * k, .1, H + .07 - .025 * k, .1, '6c6152', ROCK, n=8); s.blob(q * (.43 + .02 * k), H + .02 - .025 * k, -.15 + .06 * k, .024, ('46702f', '5b8136')[k % 2])
s.ao = False
# Coast redwoods: cinnamon trunks far taller than any other tree.
for k, h in enumerate((.36, .44, .3)):
    s = new("Redwood_%d" % k); r = s.rng; b = h * .038
    s.loft([(0, -.03, 0), (0, .012, 0), (0, h * .3, 0), (.002, h * .7, 0), (0, h * .97, 0)], [(b * 1.7,) * 2, (b * 1.25,) * 2, (b,) * 2, (b * .62,) * 2, (b * .1,) * 2], '8a4a2e', WOOD, 9, cols=[mix('5f3322', 'a05a38', q) for q in (0, .5, 1, .8, .5)], up=(0, 0, 1))
    for i in range(26): t = i / 25; y = h * (.36 + .62 * t); a = i * 2.4; w = h * (.105 * (1 - t) ** .8 + .016) * r.uniform(.8, 1.2); s.blob(cos(a) * w * .75, y, sin(a) * w * .75, w * .8, ('2f5230', '3d6535', '4c753a')[i % 3], sy=.55, n=7)
# Geyser cone: chalky sinter terraces round a vent.
s = new("Geyser"); s.lathe(0, -.01, 0, [(.07, 0), (.055, .012), (.045, .014), (.032, .028), (.022, .031), (.014, .046), (.007, .047), (.005, .03)], 'dcd2c0', PLAIN, 16)
if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles", {s.name: s.tris() for s in S}); bake(S, 12)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/naturals.glb"), S)
