"""Resource animals the wild herds of tools/beasts.py do not cover, one creature to a mesh. Run: python tools/shoal.py. Writes art/shoal.glb.

Camel and Llama are in metres like the other beasts. Creatures of the sea are cut at the size they are drawn, in tile widths.
Motions of their own, read by art/works.gdshader: SWIM bends a body from side to side, FLAP beats a fin, SPOUT breathes.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beasts
from beasts import *
from math import sqrt
S = beasts.S; S.clear()
SWIM, FLAP, SPOUT = 7, 8, 9
def new(n): return beasts.beast(n, len(S) * 5 + 3)

# On land ---------------------------------------------------------------------------------------
s = quad(new("Camel"), 1.8, 1.75, 'b98f58', 'cfae7c', leg='a98050', chest=.42, flank=.33, wide=.155, legs=.038, back=1.0, croup=.95, neck=(.5, 34, .12, .07), head=(.27, 18, .058, .066, 'ox'), ear=(.05, .9, .7), tail=(.3, .02, '6a4a2c', 0, .7, 1.6), kind='solid', hoof='8a6a44', muzzle='8a6644')
hull(s, [(-.5, 1.72, 1.5, .1), (-.36, 1.9, 1.4, .2), (-.18, 2.18, 1.3, .2), (-.02, 2.32, 1.3, .15), (.14, 2.2, 1.3, .19), (.34, 1.92, 1.4, .18), (.5, 1.74, 1.55, .08)], 'a87c48', 12, 2); fringe(s, [(.05 * sin(i * 2), 2.3 - .02 * abs(i - 3), -.2 + .06 * i) for i in range(7)], .1, '7a5430', .04)
a = len(s.v); A = s.at; fringe(s, [tuple(A['base'] + (A['poll'] - A['base']) * i / 8 + np.array((0, -.2 + .012 * i, .1))) for i in range(9)], .16, '7a5430', 0); heads(s, a); done(s)
s = quad(new("Llama"), 1.12, 1.12, 'e6d8bc', 'efe6d2', leg='d6c4a0', chest=.46, flank=.42, wide=.2, hips=.19, legs=.044, back=1.0, croup=1.0, neck=(.62, 72, .15, .092), head=(.27, 22, .062, .07, 'hoof'), ear=(.17, .35, 1.), tail=(.2, .06, 'f2ead8', .1, 1.2, 1.1), muzzle='4a3a30', n=18, fine=3,
         bump=lambda z, a: .06 * abs(sin(a * 4 + z * 8)) * abs(sin(z * 21 + a * 2))); a = len(s.v)
tone(s, 0, lambda v, n, c: c * (1 - .5 * smooth(.1, .5, sin(v[2] * 4 + 1.5) * smooth(.75, 1., v[1]) * (v[2] < .3))) + hexcol('9a6a42') * .5 * smooth(.1, .5, sin(v[2] * 4 + 1.5) * smooth(.75, 1., v[1]) * (v[2] < .3))); A = s.at
for q in (-1, 1): fringe(s, [(q * .2 * (1 - .3 * abs(i / 5 - 1) ** 3), .74 + .02 * sin(i), -.46 + .088 * i) for i in range(11)], .16, 'dccba6', .02, seed=q)
done(s)

# At sea ----------------------------------------------------------------------------------------
def fish(s, x, y, z, k, back, side, ph):
    with s.push(x, y, z, 0, k):
        s.moving(SWIM, .0032, ph)
        s.loft([(0, 0, .0105), (0, .0002, .006), (0, 0, 0), (0, 0, -.006), (0, 0, -.0105)], [(.0003, .0005), (.0016, .0026), (.0021, .0034), (.0012, .0019), (.0004, .0006)], back, METAL, 9, fine=2)
        s.loft([(0, -.0012, .0075), (0, -.0016, 0), (0, -.0011, -.007)], [(.0008, .001), (.0017, .002), (.0006, .0009)], side, METAL, 8, fine=2)
        for v, c in (([(0, .0024, .003), (0, .0062, -.0012), (0, .0026, -.003)], back), ([(0, 0, -.0098), (0, .0046, -.0148), (0, .0006, -.0128), (0, -.0036, -.0146)], back)): f = [tuple(range(len(v)))]; s.add(v, f + [f[0][::-1]], c, METAL, sheet=True)
        for q in (-1, 1): s.dot(q * .0012, .0008, .0072, .0004, '0c0c0c')
        s.still()
s = new("Fish")
for i in range(9): a = i * 2.4; q = .0125 * sqrt(i); fish(s, sin(a) * q, .0008 - .0012 * (i % 3), cos(a) * q * 1.4, .8 + .3 * ((i * 7) % 5) / 5, ['4f7f96', '3f6d88', '5c8f9c'][i % 3], 'd9e6e8', i * 1.3)
s = new("Whale"); s.moving(SWIM, .005, 0)
s.loft([(0, .001, .058), (0, .0025, .046), (0, .003, .026), (0, .0025, 0), (0, .0015, -.026), (0, .001, -.046), (0, .002, -.058)], [(.002, .003), (.0095, .0085), (.0135, .0115), (.0125, .0105), (.0072, .0068), (.0032, .0036), (.0016, .0016)], '2f4450', FUR, 18, fine=3)
s.loft([(0, -.004, .05), (0, -.0066, .024), (0, -.0058, -.004)], [(.0062, .0034), (.0105, .0056), (.0068, .004)], 'b9c6c8', FUR, 12, fine=2)
for q in (-1, 1): s.loft([(q * .001, .0022, -.056), (q * .009, .0032, -.061), (q * .0165, .0026, -.067)], [(.0036, .0009), (.0034, .0007), (.0006, .0003)], '2f4450', FUR, 7, up=(0, 1, 0)); s.dot(q * .0112, .0022, .038, .0008, '0c0c0c')
s.add([(0, .0098, -.018), (0, .0152, -.0265), (0, .0082, -.0285)], [(0, 1, 2), (2, 1, 0)], '2f4450', FUR, sheet=True)
for q in (-1, 1): s.moving(FLAP, .011, .7); s.loft([(q * .011, -.002, .026), (q * .02, -.0036, .019), (q * .027, -.0042, .009)], [(.0036, .0012), (.0034, .0009), (.0008, .0004)], '3b5360', FUR, 7, up=(0, 1, 0))
s.moving(SPOUT, .0125, 0); s.lathe(0, .0125, .036, [(.0006, 0), (.0012, .008), (.0034, .0155), (.0046, .0185), (.0006, .0195)], 'f2fafc', GLOW, 9); s.still()
s = new("Turtle"); s.moving(BOB, .0006, 1.1)
s.loft([(0, .0005, .0135), (0, .002, .0085), (0, .0024, 0), (0, .0014, -.009), (0, .0004, -.0135)], [(.002, .0008), (.0092, .0036), (.0112, .0046), (.0072, .003), (.0012, .0006)], '5a6b38', TILE, 14, fine=2); s.loft([(0, -.0002, .0105), (0, -.0008, 0), (0, -.0004, -.011)], [(.0062, .0016), (.0098, .0022), (.004, .0014)], 'd8c88a', FUR, 12, fine=2)
for i in range(7): a = i * tau / 6; q = 0 if i == 6 else .0062; s.blob(sin(a) * q, .0066 - .0022 * (q > 0), cos(a) * q * 1.2, .0026, '7c8246' if i % 2 else '6b7a3e', TILE, .45, 7)
s.loft([(0, .0008, .013), (0, .0016, .0168), (0, .0012, .0196)], [(.0016, .0014), (.0024, .002), (.0008, .0008)], '8b9a62', FUR, 9, fine=2)
for q in (-1, 1):
    s.moving(FLAP, .0065, .35); s.loft([(q * .0082, .0004, .0082), (q * .0155, .0002, .0072), (q * .0215, 0, .0008)], [(.0032, .0009), (.0034, .0007), (.0008, .0003)], '6d7d4a', FUR, 7, up=(0, 1, 0)); s.loft([(q * .0062, .0002, -.0088), (q * .0102, 0, -.0142)], [(.0024, .0007), (.0012, .0004)], '6d7d4a', FUR, 6, up=(0, 1, 0))
s.still()
def legs(s, n, x0, x1, z, c, r):
    """Pairs of bent legs that take turns to step."""
    for q in (-1, 1):
        for i in range(n): zz = z * (i / (n - 1) - .5); s.moving(LEG, .0042, i * pi + (q > 0) * pi); s.loft([(q * x0, .0036, zz), (q * (x0 + x1) * .56, .0058, zz * 1.4), (q * x1, 0, zz * 1.8)], [r, r * .9, r * .4], c, METAL, 5)
    s.still()
# A crab goes sideways, so its side is its front.
s = new("Crab")
with s.push(0, 0, 0, pi / 2):
    s.loft([(-.0074, .0042, 0), (-.0042, .0052, 0), (0, .0056, 0), (.0042, .0052, 0), (.0074, .0042, 0)], [(.0012, .001), (.0046, .0024), (.0056, .003), (.0046, .0024), (.0012, .001)], 'c4532c', METAL, 11, fine=2); s.loft([(-.005, .0036, 0), (0, .0032, 0), (.005, .0036, 0)], [(.0016, .0012), (.004, .002), (.0016, .0012)], 'e8b48a', METAL, 9, fine=2)
    for q in (-1, 1): s.loft([(q * .0052, .0048, .0032), (q * .0096, .0056, .0058), (q * .0082, .0052, .0092)], [.0011, .0012, .0012], 'b34824', METAL, 6, fine=2); s.loft([(q * .0082, .0052, .0088), (q * .0066, .0056, .0114), (q * .0044, .0052, .0134)], [(.0018, .0014), (.0024, .0018), (.0004, .0004)], 'd8683c', METAL, 7, fine=2); s.rod((q * .0016, .0066, .004), (q * .0019, .0086, .0046), .0003, '8a3a20', METAL, n=4); s.dot(q * .0019, .0088, .0047, .0006, '14100e')
for q in (-1, 1):
    for i in range(4): x = -.0032 + .0022 * i; s.moving(LEG, .0044, i * pi + (q > 0) * pi); s.loft([(x, .0042, q * .0058), (x * 1.5, .0072, q * .0098), (x * 2, 0, q * .0128)], [.0008, .0007, .0003], 'b34824', METAL, 5)
s.still()
s = new("Lobster"); s.loft([(0, .0036, .0125), (0, .0044, .008), (0, .0046, .002), (0, .004, -.001)], [(.0008, .0008), (.0028, .0026), (.0032, .003), (.0028, .0026)], '8c2f1e', METAL, 10, fine=2)
for i in range(5): s.blob(0, .0036 - .0004 * i, -.0022 - .0026 * i, .003 - .00028 * i, 'a03a24', METAL, .75, 9)
for i in range(5): a = (i - 2) * .42; s.loft([(sin(a) * .001, .0018, -.0142), (sin(a) * .0062, .0014, -.0142 - cos(a) * .0052)], [(.0009, .0004), (.0017, .0003)], 'b34a30', METAL, 6, up=(0, 1, 0))
legs(s, 4, .0026, .0088, .009, '7a2818', .0006)
for q in (-1, 1): s.loft([(q * .0024, .0036, .009), (q * .0066, .004, .0122), (q * .006, .0036, .0162)], [.0009, .001, .001], '8c2f1e', METAL, 6, fine=2); s.loft([(q * .006, .0036, .0158), (q * .0066, .004, .0198), (q * .0046, .0036, .0244)], [(.0014, .0012), (.0026, .0018), (.0004, .0004)], 'a83c24', METAL, 7, fine=2); s.rod((q * .0009, .0052, .0118), (q * .008, .0092, .0282), .00022, 'c4603c', METAL, n=4)

# Low wet rocks that break the surface, where shellfish gather. Their flat crowns lie .004 over the water.
def skerry(name, seed, parts):
    s = new(name); r = s.rng
    for x, z, w, d in parts:
        s.rock(x, -.03, z, w, .034, d, mix('57564e', '6f6a5c', r.random()), n=11, rows=4, rough=.14); s.cyl(x, .0002, z, w * .34, .0032, '6a6a52', ROCK, 11, w * .28, sz=d / w)
        for i in range(7): a = r.random() * tau; q = r.uniform(.3, .46); s.blob(x + cos(a) * w * q, .0005, z + sin(a) * d * q, .0021, mix('4b6b2c', '7c8a3c', r.random()), LEAF, .6, 6)
        for i in range(8): a = r.random() * tau; q = r.uniform(.2, .36); s.lathe(x + cos(a) * w * q, .003, z + sin(a) * d * q, [(.0011, 0), (.0005, .0013)], 'd9d4c4', STONE, 6)
skerry("Skerry_0", 1, ((0, 0, .06, .05), (.036, .018, .026, .03))); skerry("Skerry_1", 2, ((0, 0, .052, .058), (-.034, .02, .03, .024), (.02, -.036, .022, .02)))
def shell(s, x, z, k, yaw, open_):
    with s.push(x, .004, z, yaw, k):
        n = 12; rim = [(cos(pi * i / (n - 1)) * .0052, 0, sin(pi * i / (n - 1)) * .0078) for i in range(n)]
        for q, c in ((0, 'b9b2a0'), (open_, 'd8d2c2')):
            v = [(px, .0012 * (i % 2) + pz * sin(q), pz * cos(q)) for i, (px, _, pz) in enumerate(rim)] + [(0, .0032 if q else -.001, .0004)]; f = [(i, i + 1, n) for i in range(n - 1)]; s.add(v, f + [t[::-1] for t in f], c, METAL, sheet=True)
        s.blob(0, .0016, .0036, .0013, 'fffaf0', GLOW, 1, 9)
s = new("Oysters"); [shell(s, sin(i * 2.4) * .0066 * sqrt(i), cos(i * 2.4) * .0066 * sqrt(i), .75 + .1 * (i % 3), i * 1.9, .9) for i in range(6)]
s = new("Murex")
for i in range(5):
    a = i * 2.4; q = .0068 * sqrt(i)
    with s.push(sin(a) * q, .0042, cos(a) * q, a * 1.7, .9 + .1 * (i % 3)):
        s.loft([(0, .0026, .0062), (0, .0028, .003), (0, .003, 0), (0, .0026, -.003), (0, .002, -.0066)], [.0008, .0026, .0032, .002, .0003], 'd3bd9c', STONE, 9, fine=2); s.blob(.0018, .0022, .0026, .0016, '8a2f8c', METAL, 1, 8); [s.rod((cos(b) * .0024, .003 + sin(b) * .0024, z), (cos(b) * .0052, .003 + sin(b) * .0052, z + .0006), .0004, 'e6d6b8', STONE, n=4, r2=.0001) for b in (.3, 1.2, 2.1, 2.9) for z in (.0022, -.0012)]

if __name__ == "__main__":
    land = [s for s in S if s.name in ("Camel", "Llama")]; bake([s for s in S if s not in land], 12); ready(land)
    print({s.name: s.tris() for s in S}); write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/shoal.glb"), S)
