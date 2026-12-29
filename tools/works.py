"""Infrastructure, buildings, houses, crops and deposits. Run: python tools/works.py. Writes art/works.glb.

Pieces are small on purpose. src/townscape.gd sets each one on the terrain by itself, so a farm follows its slope.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
S = []
def new(name, seed=None): s = Shape(name, seed if seed is not None else len(S) + 3); S.append(s); return s
OAK = '7a5a3c'; BARK = '5a4430'; STRAW = 'c2a262'; CREAM = 'e4d8bd'; BRICK = 'a4604a'; SLATE = '5b6470'; CLAY = 'b5653f'; GREY = '9b9a93'; STEEL = '8d979e'; WHITE = 'ecebe4'; RUST = '8a4f33'; DARK = '2c2622'

# ---------------------------------------------------------------- crops and plants
def blade(s, x, z, h, w, a, bend, low, tip, code=CROP):
    """One leaf that rises and arches over, seen from both sides."""
    dx, dz = cos(a), sin(a); p = [(x, -.004, z), (x + dx * bend * .3, h * .62, z + dz * bend * .3), (x + dx * bend, h * (1 - .25 * min(1, bend / h)), z + dz * bend)]; q = (-dz * w / 2, dx * w / 2)
    v = [(p[0][0] - q[0] * .7, p[0][1], p[0][2] - q[1] * .7), (p[0][0] + q[0] * .7, p[0][1], p[0][2] + q[1] * .7), (p[1][0] + q[0], p[1][1], p[1][2] + q[1]), (p[1][0] - q[0], p[1][1], p[1][2] - q[1]), p[2]]
    lo, hi = hexcol(low) * .55, hexcol(tip); s.add(v, [(0, 1, 2, 3), (3, 2, 4), (3, 2, 1, 0), (4, 2, 3)], low, code, sheet=True, cols=np.array([lo, lo, (lo + hi) / 2, (lo + hi) / 2, hi]), jitter=.12)
def crop_row(name, col, tip, h, n=11, w=.1, leaf=.0036, blades=4, bend=.35, ear=None, extra=None):
    """Three rows of plants, none quite like its neighbour. ear: length, thickness and colour of what ripens at the top."""
    s = new(name); r = s.rng
    for row in range(3):
        z = (row - 1) * .026
        for i in range(n):
            x = (i + .5) / n * w - w / 2 + r.uniform(-.0035, .0035); zz = z + r.uniform(-.006, .006); hh = h * r.uniform(.78, 1.15); a = r.random() * tau
            for q in range(blades): blade(s, x + r.uniform(-.0015, .0015), zz + r.uniform(-.0015, .0015), hh * r.uniform(.7, 1.), leaf, a + q * tau / blades + r.uniform(-.4, .4), hh * bend * r.uniform(.6, 1.4), col, tip)
            if ear: l, k, c = ear; lean = r.uniform(-.3, .3); top = (x + lean * l, hh * 1.02, zz + lean * l * .6); s.loft([(x, hh * .45, zz), top], [k * .22, k * .25], col, CROP, 3); s.loft([top, (top[0] + lean * l * .7, top[1] + l * .55, top[2] + lean * l * .3), (top[0] + lean * l * 1.8, top[1] + l, top[2] + lean * l)], [k * .5, k, k * .15], c, CROP, 4)
            if extra: extra(s, x, hh, zz, r)
    s.ao = False; return s
crop_row("Wheat", 'a8873c', 'dcb65c', .017, 13, ear=(.0062, .0011, 'e6c46e'), bend=.3); crop_row("Barley", 'a39a55', 'cfc47c', .015, 13, ear=(.0068, .001, 'e2d596'), bend=.45); crop_row("Greens", '5d7a34', '8fae52', .011, 10, leaf=.0056, blades=5, bend=.75)
crop_row("Corn", '4d6f2c', '86a644', .036, 8, leaf=.0036, blades=5, bend=.42, ear=(.006, .0009, 'c9a860'), extra=lambda s, x, h, z, r: s.loft([(x + .0016, h * .42, z), (x + .0028, h * .52, z), (x + .0036, h * .62, z)], [.0009, .0018, .0005], 'e0b63c', CROP, 5))
crop_row("Potatoes", '4a6630', '7a9a4c', .011, 8, leaf=.0056, blades=6, bend=.85, extra=lambda s, x, h, z, r: s.dot(x, h, z, .0015, 'efe9f2') if r.random() < .45 else None)
crop_row("Rice", '6f8f35', 'b2bd55', .015, 13, bend=.6, ear=(.0045, .0007, 'd8c878'))
s = new("Paddy")
v = [(sin(tau * i / 14) * .068 * (1 + .1 * sin(i * 2.1)), .002, cos(tau * i / 14) * .046 * (1 + .1 * cos(i * 1.7))) for i in range(14)]
s.sheet(v, [tuple(range(14))], '6d8d8c', WATER, (0, 1, 0)); s.ao = False
for i in range(14): a, b = v[i], v[(i + 1) % 14]; s.loft([(a[0], .001, a[2]), (b[0], .001, b[2])], [(.004, .0045)] * 2, '7a6a42', EARTH, 5)
def bush_row(name, col, dots=None, n=5, h=.017, trellis=False, dot=.0021):
    s = new(name); r = s.rng
    for row in (-1, 1):
        z = row * .019
        for i in range(n):
            x = (i + .5) / n * .11 - .055
            if trellis:
                s.rod((x - .011, -.004, z), (x - .011, h * 1.15, z), .0009, OAK, WOOD, n=4)
                s.blob(x, h * .72, z, .0115, col, sy=.62)
            else:
                for q in range(3): g = q * 2.1 + r.random(); s.blob(x + cos(g) * h * .2, h * (.36 + .14 * q), z + sin(g) * h * .2, h * r.uniform(.34, .42), mix(col, 'c8d070', .1 * q), sy=.85)
            # Leaves that stand off the bush and catch the light.
            for q in range(9): g = r.random() * tau; e = r.uniform(-.1, 1.2); k = h * (.46 if not trellis else .56); o = (x + cos(g) * cos(e) * k, h * (.48 if not trellis else .72) + sin(e) * k * .75, z + sin(g) * cos(e) * k); l = h * .2; u = np.array((cos(g), .5, sin(g))) * l; q_ = np.array((-sin(g), 0, cos(g))) * l * .45; o = np.array(o); s.add([o, o + u * .5 + q_, o + u, o + u * .5 - q_], [(0, 1, 2, 3), (3, 2, 1, 0)], mix(col, 'dfe090', r.uniform(.05, .4)), LEAF, sheet=True)
            if dots:
                for q in range(5): a = r.random() * tau; y = r.uniform(.3, .95); s.dot(x + cos(a) * h * .52, h * y, z + sin(a) * h * .5, dot, dots)
    if trellis:
        for row in (-1, 1): s.rod((-.057, h, row * .019), (.057, h, row * .019), .0004, GREY, METAL, n=3)
bush_row("Grapes", '58752f', '6a3560', trellis=True); bush_row("Cotton", '5f7440', 'f6f3ea', h=.016, dot=.0032); bush_row("Coffee", '35552c', 'b3352a', 4, .021); bush_row("Spices", '6a8136', 'd9622b', 5, .015); bush_row("Orchard", '55762f', 'd84f30', 3, .034, dot=.003)
s = new("Sugar"); r = s.rng
for i in range(34):
    x, z = r.uniform(-.055, .055), r.uniform(-.034, .034); h = r.uniform(.034, .046); l = r.uniform(-.005, .005); s.rod((x, -.004, z), (x + l, h * .7, z), .0011, 'a3a94e', CROP, n=4)
    for q in range(3): a = r.random() * tau; s.add([(x + l, h * .55, z), (x + l + cos(a) * .006 + sin(a) * .0014, h, z + sin(a) * .006), (x + l + cos(a) * .015, h * .78, z + sin(a) * .015), (x + l + cos(a) * .006, h, z + sin(a) * .006 + .0014)], [(0, 1, 2, 3), (3, 2, 1, 0)], '7f9a41', CROP, sheet=True)
s.ao = False
s = new("Dates"); 
for x, z, h in ((-.028, 0, .07), (.024, .018, .08), (.012, -.026, .064)): 
    s.tree(x, -.004, z, h, 'palm')
    for q in range(3): s.blob(x + h * .1 + cos(q * 2.1) * .006, h * .95, z + sin(q * 2.1) * .006, .004, 'a8602c', PLAIN, 1.4, 5)
s = new("Haystack"); s.lathe(0, 0, 0, [(.012, -.004), (.0135, .007), (.0128, .0125), (.0098, .018), (.0045, .0225), (.001, .0245)], STRAW, THATCH, 14); [s.rod((cos(i * 1.3) * .0128, .001, sin(i * 1.3) * .0128), (cos(i * 1.3 + .2) * .0165, -.0015, sin(i * 1.3 + .2) * .0165), .0009, STRAW, THATCH, .0003, 3) for i in range(9)]; s.rod((.004, .018, 0), (.006, .031, .001), .0006, '6e5338', WOOD, .0004, 4)
s = new("Fence"); 
for i in range(4): s.box(-.03 + .02 * i, -.008, 0, .002, .018, .002, OAK, WOOD)
for y in (.004, .0078): s.rod((-.031, y, 0), (.031, y, .0), .0008, OAK, WOOD, n=4)
s = new("Hedge"); 
for i in range(5): s.blob(-.026 + .013 * i, .003, s.rng.uniform(-.001, .001), .0082, '46622f', sy=.8)
s = new("Stump"); s.stem([(0, -.004, 0), (0, .0018, 0), (0, .0052, 0)], [.0052, .0042, .004], '4a3a2c', '8a7258', 12, .06, 5, .5, 5, fine=2); s.lathe(0, .0052, 0, [(.0039, 0), (.0036, .0004), (.0002, .0005)], 'd8b888', PLAIN, 12)
s = new("Pillar rock"); s.rock(0, -.01, 0, .03, .03, .026, '8f887a')

# ---------------------------------------------------------------- houses
def door(s, x, y, z, w=.005, h=.0085, c=DARK, yaw=0): s.box(x, y, z, w, h, .0008, c, WOOD, yaw=yaw)
def chimney(s, x, y, z, h, c='8b6a58'): s.box(x, y, z, .0035, h, .0035, c, STONE)
def cottage(name, wall, roof, code, roofcode, w=.03, d=.04, h=.014, rh=.014, frame=False, hipped=False, over=.16, annex=False, seed=None):
    s = new(name, seed); s.box(0, -.014, 0, w, h + .014, d, wall, code)
    if frame:
        for q in (-1, 1):
            for x in (-.5, -.17, .17, .5): s.box(x * w * .98, 0, q * d / 2, .0014, h, .0012, '5a4030', WOOD)
            for z in (-.5, 0, .5): s.box(q * w / 2, 0, z * d * .98, .0012, h, .0014, '5a4030', WOOD)
    (s.hip if hipped else s.gable)(0, h, 0, w, rh, d, roof, roofcode, over=over)
    if not hipped:
        for q in (-1, 1): s.sheet([(-w / 2, h, q * d / 2), (w / 2, h, q * d / 2), (0, h + rh * .92, q * d / 2)], [(0, 1, 2)], wall, code, (0, 0, q))
    door(s, 0, 0, d / 2 + .0004)
    for q in (-1, 1): s.box(q * (w / 2 + .0003), h * .4, d * .2, .0006, .0045, .004, DARK, PLAIN); s.box(q * (w / 2 + .0003), h * .4, -d * .22, .0006, .0045, .004, DARK, PLAIN)
    chimney(s, w * .22, h, -d * .2, rh * 1.15)
    if annex: s.box(w * .72, -.014, -d * .12, w * .6, h * .75 + .014, d * .5, wall, code); s.gable(w * .72, h * .75, -d * .12, d * .5, rh * .6, w * .62, roof, roofcode, yaw=pi / 2)
    return s
cottage("Hut_wood_0", 'a58a62', 'a98f58', WOOD, THATCH, .026, .034, .011, .017, over=.3); cottage("Hut_wood_1", '9d7c55', 'b39a63', WOOD, THATCH, .022, .028, .01, .016, over=.32)
cottage("House_wood_0", 'dccfb2', 'a56a48', PLASTER, TILE, frame=True); cottage("House_wood_1", 'd6c39c', '8f5a42', PLASTER, TILE, .028, .046, .018, .017, frame=True); cottage("House_wood_2", 'c2b8a4', '6c6a68', STONE, TILE, .034, .036, .014, .015, annex=True)
def adobe(name, c, k=1, up=False, dome=False, seed=None):
    s = new(name, seed); r = s.rng; w = .034 * k; d = .03 * k; h = .015
    s.box(0, -.014, 0, w, h + .014, d, c, PLASTER, top=.96); s.box(0, h - .0006, 0, w * .84, .0004, d * .82, mix(c, '7a5a3c', .3), EARTH)
    for x, z, ww, dd in ((0, d / 2 - .001, w, .002), (0, -d / 2 + .001, w, .002), (w / 2 - .001, 0, .002, d), (-w / 2 + .001, 0, .002, d)): s.box(x * .96, h, z * .96, ww * .96, .0024, dd, c, PLASTER)
    if up: s.box(-w * .2, h, -d * .12, w * .5, h * .8, d * .6, mix(c, 'e9d9b8', .4), PLASTER, top=.96)
    if dome: s.dome(w * .12, h, 0, d * .34, .011, mix(c, 'f1e7d2', .6), PLASTER, 12, 4)
    for q in range(4): s.rod((-w * .36 + q * w * .24, h * .82, d / 2 - .001), (-w * .36 + q * w * .24, h * .82, d / 2 + .003), .0006, BARK, WOOD, n=4)
    door(s, w * .1, 0, d / 2 * .985 + .0006); s.box(-w * .25, h * .5, d / 2 * .985, .004, .004, .0008, DARK, PLAIN)
    s.box(w * .2, h * .92, d * .7, w * .5, .0008, d * .34, 'b7663c', THATCH); s.rod((w * .02, 0, d * .85), (w * .02, h * .92, d * .85), .0006, OAK, WOOD, n=4)
adobe("Hut_dry_0", 'c69a6a'); adobe("Hut_dry_1", 'b98b5d', .82); adobe("House_dry_0", 'd9b98a', 1, True); adobe("House_dry_1", 'e3cda6', 1.08, False, True); adobe("House_dry_2", 'cfa474', .95, True)
def stilt(name, c, roof, w, d, k=1, tile=False):
    s = new(name); h = .011
    for x in (-1, 1):
        for z in (-1, 0, 1): s.rod((x * w * .44, -.016, z * d * .44), (x * w * .44, h, z * d * .44), .0009, BARK, WOOD, n=4)
    s.box(0, h, 0, w * 1.12, .0014, d * 1.12, OAK, WOOD); s.box(0, h + .0014, 0, w * .9, .011 * k, d * .86, c, WOOD); s.hip(0, h + .0124 * k, 0, w, .019 * k, d, roof, TILE if tile else THATCH, over=.34, ridge=.5, sweep=.3 if tile else 0)
    door(s, 0, h + .0014, d * .431); s.add([(-.004, h, d * .56), (.004, h, d * .56), (.004, -.004, d * .78), (-.004, -.004, d * .78)], [(0, 1, 2, 3), (3, 2, 1, 0)], OAK, WOOD, sheet=True)
stilt("Hut_wet_0", 'a88a58', 'a2905a', .026, .032); stilt("Hut_wet_1", '9c7f52', 'b09c64', .022, .026); stilt("House_wet_0", '9a6b42', '8c4f36', .03, .038, 1.1, True); stilt("House_wet_1", 'b48a5a', '7d5238', .034, .034, 1, True); stilt("House_wet_2", 'a47a4c', 'a2905a', .03, .044, 1.15)
def turf(name, w, d, k=1, plank=False):
    s = new(name); s.box(0, -.014, 0, w, .025 * k, d, '6b5138' if not plank else '8a4a38', WOOD); 
    for q in (-1, 1): s.loft([(-w * .55, .002, q * d * .5), (w * .55, .002, q * d * .5)], [(.003, .004)] * 2, '77756c', ROCK, 6)
    s.gable(0, .011 * k, 0, w, .017 * k, d, '66733f' if not plank else '5c5a58', THATCH if not plank else TILE, over=.3); s.sheet([(-w / 2, .011 * k, d / 2), (w / 2, .011 * k, d / 2), (0, .026 * k, d / 2)], [(0, 1, 2)], '6b5138' if not plank else '8a4a38', WOOD, (0, 0, 1)); door(s, 0, 0, d / 2 + .0005); chimney(s, 0, .02 * k, -d * .2, .013, '77756c')
turf("Hut_cold_0", .024, .036); turf("Hut_cold_1", .022, .028); turf("House_cold_0", .028, .042, 1.15, True); turf("House_cold_1", .03, .034, 1.25, True); turf("House_cold_2", .028, .046, 1.05)
# Industrial and modern blocks are shared by every climate; brick, render and glass travel.
def terrace(name, c, roof, floors, n=3, seed=None):
    s = new(name, seed); r = s.rng; w = .024
    for i in range(n):
        h = .0125 * floors + r.uniform(-.0015, .003); x = (i - (n - 1) / 2) * w; cc = mix(c, r.choice(['c9b79a', '8a5a48', 'd8d0c0', c]), .45); s.box(x, -.014, 0, w, h + .014, .036, cc, FACADE); s.box(x, h, 0, w, .0014, .038, 'd8cfbd', STONE)
        if r.random() < .7: s.gable(x, h + .0016, 0, .036, .012, w, roof, TILE, yaw=pi / 2, over=.02)
        else: s.box(x, h, 0, w * .9, .008, .03, roof, TILE, top=.78)
        chimney(s, x + w * .36, h, .0, .016); s.box(x, 0, .0185, w * .7, .006, .001, mix('2a4a4a', '6a2a2a', r.random()), GLASS)
terrace("Terrace_0", BRICK, SLATE, 2); terrace("Terrace_1", 'c9b28d', '6d5a55', 3); terrace("Terrace_2", '9c6650', '4e545c', 3, 2); terrace("Terrace_3", 'd3c4a4', '6c7a78', 4, 2)
def block(name, c, w, d, h, seed=None, code=FACADE):
    s = new(name, seed); r = s.rng; s.box(0, -.014, 0, w, h + .014, d, c, code); s.box(0, h, 0, w * 1.02, .0018, d * 1.02, mix(c, 'dddddd', .5), PLASTER); s.box(0, 0, 0, w * 1.03, .006, d * 1.03, '3f4a52', GLASS)
    for i in range(3): s.box(r.uniform(-.3, .3) * w, h + .001, r.uniform(-.3, .3) * d, r.uniform(.004, .009), r.uniform(.003, .007), r.uniform(.004, .008), 'aeb1ae', METAL)
    if r.random() < .5: s.cyl(w * .28, h, d * .25, .0035, .009, OAK, WOOD, 7); s.lathe(w * .28, h + .009, d * .25, [(.0038, 0), (.0002, .003)], RUST, METAL, 7)
block("Block_0", 'c7b396', .044, .036, .052); block("Block_1", 'b98d74', .036, .044, .064); block("Block_2", 'd8d3c6', .05, .034, .046); block("Block_3", 'a9a79d', .038, .038, .076)
def tower(name, c, w, h, kind):
    s = new(name)
    if kind == 0:
        for q, (k, t) in enumerate(((1.25, .16), (1, .62), (.78, .84), (.52, .97))): b = [0, .16, .62, .84][q] * h; s.box(0, b - (.014 if q == 0 else 0), 0, w * k, t * h - b + (.014 if q == 0 else 0), w * k, c, GLASS if q else FACADE)
        s.rod((0, h * .96, 0), (0, h * 1.16, 0), .0012, STEEL, METAL, .0003, 5)
    elif kind == 1: s.lathe(0, -.014, 0, [(w * .62, 0), (w * .62, .014), (w * .6, h * .5), (w * .5, h * .85), (w * .3, h), (.0005, h * 1.04)], c, GLASS, 20)
    elif kind == 2:
        n = 14; v = []; f = []
        for q in range(n + 1):
            a = q / n * 1.3; k = w * .56 * (1 - .32 * q / n)
            for i in range(4): t = a + i * pi / 2 + pi / 4; v.append((cos(t) * k * 1.2, h * q / n - (.014 if q == 0 else 0), sin(t) * k * 1.2))
        for q in range(n): f += [(q * 4 + i, q * 4 + (i + 1) % 4, q * 4 + 4 + (i + 1) % 4, q * 4 + 4 + i) for i in range(4)]
        f.append(tuple(range(n * 4, n * 4 + 4))); s.add(v, f, c, GLASS)
    elif kind == 3: s.box(0, -.014, 0, w * 1.1, h + .014, w * .72, c, GLASS); s.add([(-w * .55, h, -w * .36), (w * .55, h, -w * .36), (w * .55, h, w * .36), (-w * .55, h, w * .36), (-w * .55, h * 1.12, -w * .36), (w * .55, h * 1.12, -w * .36)], [(0, 1, 2, 3), (0, 4, 5, 1), (3, 2, 5, 4), (0, 3, 4), (1, 5, 2)], c, GLASS); s.box(-w * .57, -.01, 0, .003, h * 1.0, w * .3, 'c9cdcc', PLASTER)
    else:
        # Late-age arcologies: planted decks around a white spine.
        for q in range(7): k = w * (1.05 - q * .09); s.lathe(0, h * q / 7, 0, [(k * .62, -.014 if q == 0 else 0), (k * .56, h / 7 * .86), (k * .72, h / 7 * .9), (k * .72, h / 7)], WHITE if q % 2 else c, GLASS, 18); s.lathe(0, h * (q + 1) / 7, 0, [(k * .7, 0), (k * .66, .0035), (k * .4, .003)], '4f7a3c', LEAF, 14)
        s.lathe(0, h, 0, [(w * .2, 0), (w * .14, h * .16), (.0004, h * .3)], WHITE, METAL, 10); s.cyl(0, h * 1.12, 0, w * .16, .002, '9fe6ff', GLOW, 14)
tower("Tower_0", '6f8798', .036, .15, 0); tower("Tower_1", '7fa0ac', .034, .135, 1); tower("Tower_2", '5f7f95', .032, .165, 2); tower("Tower_3", '8a98a0', .038, .12, 3)
tower("Arc_0", 'a9c7cf', .06, .19, 4); tower("Arc_1", 'bcd2d2', .05, .25, 4); tower("Arc_2", '7fb0c4', .034, .29, 2)

# ---------------------------------------------------------------- infrastructure
s = new("Farmhouse"); s.box(0, -.014, 0, .036, .034, .03, CREAM, FACADE); s.gable(0, .02, 0, .036, .016, .031, CLAY, TILE); s.box(.03, -.014, .002, .026, .026, .024, CREAM, STONE); s.gable(.03, .012, .002, .024, .011, .027, CLAY, TILE, yaw=pi / 2); chimney(s, -.01, .022, -.006, .018)
for q in (-1, 1): s.sheet([(-.018, .02, q * .0151), (.018, .02, q * .0151), (0, .0355, q * .0151)], [(0, 1, 2)], CREAM, PLASTER, (0, 0, q))
door(s, 0, 0, .0155); s.box(.03, 0, .016, .011, .011, .003, OAK, WOOD)
s = new("Barn"); s.box(0, -.014, 0, .036, .031, .052, '9b4636', WOOD)
prof = [(-.021, .016), (-.0145, .029), (0, .035), (.0145, .029), (.021, .016)]; v = [(x, y, z) for z in (-.0275, .0275) for x, y in prof]
s.add(v, [(i, i + 1, i + 6, i + 5) for i in range(4)] + [(0, 5, 9, 4), (4, 3, 2, 1, 0), (5, 6, 7, 8, 9)], '6c6a66', TILE); s.sheet([(x * .86, y, .0278) for x, y in prof], [tuple(range(5))], '9b4636', WOOD, (0, 0, 1)); s.box(0, 0, .0264, .015, .014, .0014, 'e2ddd0', WOOD); s.box(0, 0, .0272, .012, .012, .0012, '6b2f26', WOOD); s.box(0, .021, .0278, .006, .006, .001, DARK)
s = new("Silo"); s.cyl(0, -.014, 0, .0095, .052, 'c4c6c2', METAL, 14); s.dome(0, .038, 0, .0095, .007, 'a9b0b0', METAL, 14, 4); s.rod((.0095, 0, .001), (.0095, .038, .001), .0009, GREY, METAL, n=4)
s = new("Windmill"); s.lathe(0, -.014, 0, [(.024, 0), (.022, .018), (.0145, .068), (.0165, .07), (.0165, .073)], 'e0d5bf', PLASTER, 14); s.lathe(0, .059, 0, [(.0165, 0), (.0155, .008), (.008, .018), (.001, .022)], '6a4a35', TILE, 14); s.rod((0, .068, .008), (0, .068, .024), .002, OAK, WOOD, n=6); door(s, 0, 0, .0225, .007, .012)
for y, z in ((.026, .0195), (.045, .0168)): s.box(0, y, z, .004, .005, .002, DARK)
s.moving(TURN, .068, 0)
for i in range(4):
    a = i * pi / 2 + .3; c, d = cos(a), sin(a); s.rod((0, .068, .024), (c * .056, .068 + d * .056, .024), .0011, OAK, WOOD, n=4)
    v = [(c * k + -d * w, .068 + d * k + c * w, .0246) for k, w in ((.012, .001), (.055, .001), (.055, .0125), (.012, .0125))]; s.add(v, [(0, 1, 2, 3), (3, 2, 1, 0)], 'eee6d2', THATCH, sheet=True)
    for q in range(5): k = .012 + q * .0108; s.rod((c * k, .068 + d * k, .0243), (c * k - d * .0125, .068 + d * k + c * .0125, .0243), .0005, OAK, WOOD, n=3)
s.still()
s = new("Turbine"); s.lathe(0, -.014, 0, [(.004, 0), (.0036, .014), (.0018, .124)], WHITE, METAL, 10); s.loft([(0, .112, -.008), (0, .112, .004), (0, .112, .008)], [(.0028, .003), (.0031, .0033), (.0014, .0014)], WHITE, METAL, 8); s.moving(TURN, .112, .5)
for i in range(3): a = i * tau / 3 + .2; c, d = cos(a), sin(a); s.loft([(c * .002, .112 + d * .002, .008), (c * .014, .112 + d * .014, .0085), (c * .058, .112 + d * .058, .0085)], [(.0011, .0009), (.0026, .0008), (.0006, .0003)], WHITE, METAL, 6, up=(0, 0, 1))
s.still()
s = new("Solar"); 
for i in range(3):
    x = (i - 1) * .034
    with s.push(x, .008, 0, 0, pitch=.55): s.box(0, 0, 0, .031, .0012, .021, '1f3352', GLASS); s.box(0, -.0008, 0, .032, .001, .022, 'b9bfc2', METAL); [s.box(-.0105 + q * .0105, .0012, 0, .0004, .0003, .021, 'c9d2d8', METAL) for q in range(3)]
    s.rod((x, -.006, .0), (x, .009, 0), .0011, STEEL, METAL, n=5)
s = new("Pylon"); 
for sx in (-1, 1):
    for sz in (-1, 1): s.rod((sx * .01, -.012, sz * .01), (sx * .0022, .062, sz * .0022), .0008, STEEL, METAL, n=3); s.rod((sx * .0022, .062, sz * .0022), (sx * .001, .082, sz * .001), .0006, STEEL, METAL, n=3)
for y, k in ((.012, .0085), (.028, .0065), (.045, .0045)):
    for sx in (-1, 1): s.rod((-k, y, sx * k), (k, y + .013, sx * k * .8), .0004, STEEL, METAL, n=3); s.rod((sx * k, y, -k), (sx * k * .8, y + .013, k), .0004, STEEL, METAL, n=3)
for y, w in ((.058, .024), (.068, .02), (.077, .013)): s.rod((-w, y, 0), (w, y, 0), .0009, STEEL, METAL, n=4); [s.cyl(q * w * .94, y - .005, 0, .0007, .005, '6d8a88', GLASS, 5) for q in (-1, 1)]
s = new("Headframe")   # mine shaft tower with winding wheel
for sx in (-1, 1):
    for sz in (-1, 1): s.rod((sx * .016, -.014, sz * .014), (sx * .005, .058, sz * .005), .0016, '6b513a', WOOD, n=4)
for y, k in ((.016, .0125), (.036, .0085)):
    for q in (-1, 1): s.rod((-k, y, q * k * .9), (k, y, q * k * .9), .001, '6b513a', WOOD, n=4); s.rod((q * k, y, -k * .9), (q * k, y, k * .9), .001, '6b513a', WOOD, n=4); s.rod((-k, y, q * k * .9), (k * .7, y + .02, q * k * .7), .0008, '6b513a', WOOD, n=4)
s.box(0, .056, 0, .014, .002, .014, OAK, WOOD); s.rod((0, .052, .003), (-.034, .012, .003), .0004, DARK, METAL, n=3); s.box(-.042, -.014, 0, .026, .026, .024, '94684c', STONE); s.gable(-.042, .012, 0, .026, .01, .025, '6c6a66', TILE); s.cyl(-.05, .012, -.006, .0022, .024, BRICK, STONE, 7)
s.moving(TURN, .064, 0)
for i in range(16): a, b = tau * i / 16, tau * (i + 1) / 16; s.rod((cos(a) * .009, .064 + sin(a) * .009, 0), (cos(b) * .009, .064 + sin(b) * .009, 0), .0008, DARK, METAL, n=4)
for i in range(4): a = pi * i / 4; s.rod((cos(a) * .009, .064 + sin(a) * .009, 0), (-cos(a) * .009, .064 - sin(a) * .009, 0), .0005, DARK, METAL, n=3)
s.still()
s = new("Adit"); s.rock(0, -.02, -.016, .07, .056, .05, '857a69', n=10, rows=5); s.rock(-.03, -.02, -.012, .04, .036, .045, '7a6f60'); s.rock(.032, -.02, -.014, .038, .04, .04, '8c8070'); s.box(0, -.004, .0085, .017, .019, .006, '14100e'); 
for x in (-.0098, .0098): s.box(x, -.01, .012, .0032, .031, .0032, OAK, WOOD)
s.box(0, .0195, .012, .026, .0034, .0036, OAK, WOOD)
for q in (-1, 1): s.rod((q * .0035, .0008, .006), (q * .0035, .0006, .058), .0006, '6e6f70', METAL, n=4)
for i in range(9): s.box(0, -.0016, .012 + i * .0055, .012, .0018, .0018, BARK, WOOD)
s.box(0, .0028, .04, .008, .007, .011, '5a4a3e', METAL, top=1.12); s.rock(0, .008, .04, .008, .004, .01, '3f3a38')
s = new("Spoil"); s.rock(0, -.01, 0, .05, .024, .042, '7d6e5c', EARTH, 9, .1); s.rock(.024, -.01, .012, .03, .016, .03, '6f6152', EARTH, 8, .1)
s = new("Quarry pit"); r = s.rng
for i in range(12): a = r.random() * tau; q = r.uniform(.01, .06); s.box(cos(a) * q, .002, sin(a) * q * .8, r.uniform(.009, .016), r.uniform(.006, .011), .01, mix('cfc7b6', 'a49b8b', r.random()), STONE, yaw=r.random() * 3)
s.rod((.03, 0, .02), (.022, .052, .012), .0016, OAK, WOOD); s.rod((.012, 0, .024), (.022, .052, .012), .0016, OAK, WOOD); s.rod((.022, .052, .012), (-.012, .066, -.006), .0014, OAK, WOOD); s.rod((-.012, .066, -.006), (-.012, .022, -.006), .0003, DARK, METAL, n=3); s.box(-.012, .012, -.006, .012, .01, .011, 'd2cab9', STONE)
s = new("Blocks"); 
for i, (x, y, z) in enumerate(((0, 0, 0), (.015, 0, .001), (.007, .008, 0), (-.013, 0, .008))): s.box(x, y - .003, z, .013, .009, .011, mix('d2cab9', 'b1a897', i / 3), STONE, yaw=.1 * i)
s = new("Sawmill shed"); s.box(0, -.014, 0, .044, .016, .062, GREY, STONE)
for x in (-1, 1):
    for z in (-1, 0, 1): s.box(x * .02, 0, z * .029, .0026, .02, .0026, OAK, WOOD)
s.gable(0, .02, 0, .046, .014, .064, '6f5138', WOOD); s.box(0, .002, .004, .012, .006, .05, '8a6a48', WOOD); s.rod((0, .0105, -.02), (0, .0105, .026), .0034, 'b08a5c', WOOD, n=8); s.moving(TURN, .011, 3); s.lathe(0, 0, 0, [(.0001, 0)] * 2, STEEL) if False else None
for i in range(12): a, b = tau * i / 12, tau * (i + 1) / 12; s.add([(0, .011, .0062), (cos(a) * .0085, .011 + sin(a) * .0085, .0062), (cos(b) * .0085, .011 + sin(b) * .0085, .0062)], [(0, 1, 2), (2, 1, 0)], 'b9c0c4', METAL, sheet=True)
s.still()
s = new("Logs"); 
for row, n in enumerate((5, 4, 3)):
    for i in range(n): x = (i - (n - 1) / 2) * .0074; y = .0035 + row * .0063; s.rod((x, y, -.022), (x, y, .022), .0036, '80603f', WOOD, n=7); [s.cyl(0, 0, 0, 0, 0, OAK) if False else s.sheet([(x + cos(tau * q / 7) * .0032, y + sin(tau * q / 7) * .0032, e * .02215) for q in range(7)], [tuple(range(7))], 'd2b080', WOOD, (0, 0, e)) for e in (-1, 1)]
s = new("Lodge cabin"); s.box(0, -.014, 0, .04, .027, .032, '7a5a3c', WOOD); s.gable(0, .013, 0, .034, .019, .042, '5b4d38', THATCH, yaw=pi / 2, over=.26); s.box(.021, -.01, 0, .007, .046, .009, '8b867b', STONE); door(s, -.004, 0, .0165); s.box(.0085, .005, .0164, .005, .004, .0008, 'ffcf80', GLOW)
for x in (-.034, -.052): s.rod((x, -.006, .012), (x, .019, .012), .001, BARK, WOOD, n=4)
s.rod((-.053, .018, .012), (-.033, .018, .012), .0008, BARK, WOOD, n=4); 
for i, c in enumerate(('8c5f3c', 'b98d5e', '6b4a35')): s.add([(-.05 + i * .006, .018, .0122), (-.0455 + i * .006, .018, .0122), (-.0465 + i * .006, .005, .0125), (-.049 + i * .006, .005, .0125)], [(0, 1, 2, 3), (3, 2, 1, 0)], c, FUR, sheet=True)
s = new("Fort")   # square bastioned fort, sized for the middle of a tile
for i in range(4):
    with s.push(yaw=i * pi / 2):
        s.box(0, -.05, .1, .17, .078, .016, 'a89a80', STONE, top=.99)
        for q in range(9): s.box(-.076 + q * .019, .028, .105, .009, .008, .005, 'b4a78e', STONE)
        s.cyl(.1, -.05, .1, .023, .096, 'a39579', STONE, 14, .021); s.cyl(.1, .046, .1, .0245, .005, 'b9ac92', STONE, 14)
        for q in range(8): a = tau * q / 8; s.box(.1 + sin(a) * .021, .051, .1 + cos(a) * .021, .007, .007, .004, 'b4a78e', STONE, yaw=a)
s.box(0, -.01, .1, .03, .05, .026, 'a39579', STONE); s.box(0, 0, .1135, .015, .024, .001, '3b2c20', WOOD); s.box(0, -.01, -.02, .056, .05, .05, 'b0a389', FACADE); s.box(0, .04, -.02, .06, .004, .054, 'c0b49a', STONE); s.box(-.05, -.01, .02, .03, .026, .06, 'a07f58', WOOD); s.gable(-.05, .016, .02, .03, .012, .062, '7d5a44', TILE); s.rod((0, .044, -.02), (0, .1, -.02), .0011, OAK, WOOD); s.add([(0, .099, -.02), (.026, .096, -.016), (.025, .083, -.018), (0, .084, -.02)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'c23f2c', PLAIN, sheet=True)
s = new("Pumpjack"); s.box(0, -.01, 0, .016, .012, .046, 'b7b2a6', STONE); s.rod((-.004, .002, -.002), (0, .026, 0), .0013, RUST, METAL); s.rod((.004, .002, -.002), (0, .026, 0), .0013, RUST, METAL); s.rod((0, .002, .012), (0, .026, 0), .0011, RUST, METAL); s.box(0, .002, -.017, .009, .009, .01, '3f6a5c', METAL); s.rod((0, .002, .021), (0, .016, .021), .0008, STEEL, METAL)
s.moving(HEAD, .027, 0); s.rod((0, .027, -.021), (0, .028, .019), .0018, 'c49a38', METAL, n=5); s.loft([(0, .034, .018), (0, .028, .0225), (0, .02, .02)], [(.0018, .003), (.0018, .0042), (.0018, .003)], 'c49a38', METAL, 6); s.box(0, .023, -.021, .006, .008, .006, '3a3a3a', METAL); s.still()
s = new("Derrick"); 
for sx in (-1, 1):
    for sz in (-1, 1): s.rod((sx * .014, -.01, sz * .014), (sx * .003, .092, sz * .003), .0011, '6f5a48', METAL, n=4)
for q in range(6):
    y = q * .0155; k = .0135 - q * .00185; 
    for i in range(4): a = i * pi / 2; c, d = [(1, 1), (-1, 1), (-1, -1), (1, -1)][i], [(1, 1), (-1, 1), (-1, -1), (1, -1)][(i + 1) % 4]; s.rod((c[0] * k, y, c[1] * k), (d[0] * k * .87, y + .0155, d[1] * k * .87), .0006, '6f5a48', METAL, n=3)
s = new("Tank"); s.cyl(0, -.012, 0, .016, .028, 'd3d5d0', METAL, 18); s.lathe(0, .016, 0, [(.016, 0), (.001, .003)], 'bfc2be', METAL, 18); s.rod((.016, 0, 0), (.028, .001, .0), .0012, GREY, METAL)
def cooling(s, x, z, k=1): s.lathe(x, -.014, z, [(.034 * k, 0), (.0285 * k, .03 * k), (.0235 * k, .058 * k), (.0225 * k, .07 * k), (.0245 * k, .088 * k), (.0225 * k, .088 * k), (.021 * k, .06 * k)], 'd5d1c6', PLASTER, 26)
def stack(s, x, z, h, r=.0045): s.lathe(x, -.014, z, [(r, 0), (r * .72, h), (r * .6, h)], 'c9c3b7', PLASTER, 12); [s.lathe(x, h * k - .014, z, [(r * (1 - .28 * k) * 1.03, 0), (r * (1 - .28 * k) * 1.02, h * .05)], 'b4473a', PLASTER, 12) for k in (.8, .92)]
s = new("Coal plant"); s.box(0, -.014, 0, .1, .044, .05, '9a8d7c', FACADE); s.box(-.02, .03, 0, .05, .022, .042, '8a9296', METAL); s.box(.034, .03, 0, .02, .034, .03, '8a9296', METAL); s.gable(0, .03, .0, .05, .006, .1, '6c6a66', METAL, yaw=pi / 2) if False else None
stack(s, -.03, -.036, .135); stack(s, .0, -.036, .135); cooling(s, .09, -.03, .8); s.rock(-.085, -.012, .02, .05, .02, .05, '24221f', EARTH, 10, .1); s.rock(-.08, -.012, -.03, .036, .015, .034, '24221f', EARTH, 9, .1); s.rod((-.075, .006, .015), (-.045, .044, .004), .003, '6d7478', METAL)
s = new("Nuclear plant"); cooling(s, -.075, -.04, 1.15); cooling(s, -.004, -.07, 1.15); s.cyl(.05, -.014, .02, .024, .036, 'dcd9cf', PLASTER, 22); s.dome(.05, .022, .02, .024, .022, 'e6e3da', PLASTER, 22, 6); s.box(-.01, -.014, .03, .07, .036, .034, 'b9beba', FACADE); s.box(.05, -.014, .062, .05, .024, .03, 'c9c6ba', FACADE); stack(s, .086, -.01, .09, .003); s.box(-.07, -.014, .04, .036, .022, .026, 'c9c6ba', FACADE)
s = new("Geothermal plant"); s.box(0, -.014, 0, .06, .034, .036, 'b9c4c2', FACADE); s.loft([(-.03, .02, 0), (.03, .02, 0)], [(.019, .009)] * 2, '7d9a9c', METAL, 10); 
for x, z in ((-.07, .03), (-.06, -.04), (.07, .036)): s.lathe(x, -.012, z, [(.009, 0), (.009, .014), (.001, .021)], 'd0d6d4', METAL, 12); s.loft([(x, .004, z), (x * .72, .006, z * .8), (x * .4, .004, z * .3)], [.0024] * 3, 'c2c8c8', METAL, 6, fine=2)
for i in range(3): s.cyl(.04, .0, -.03 + i * .001, .0001, .0001, STEEL) if False else s.cyl(-.015 + i * .015, .02, -.024, .0055, .02, 'cfd2ce', METAL, 10)
s = new("Hydro dam")   # crosses the river along x, downstream is +z
n = 12; v = []; f = []; prof = [(-.05, .05), (.0, .036), (.045, .008), (.056, .004), (.056, -.01), (-.05, -.018)]
for i in range(n + 1):
    t = i / n - .5; bend = -.03 * (1 - (2 * t) ** 2)
    for y, z in prof: v.append((t * .34, y, z + bend))
m = len(prof)
for i in range(n): f += [(i * m + q, i * m + (q + 1) % m, i * m + m + (q + 1) % m, i * m + m + q) for q in range(m)]
f += [tuple(range(m)), tuple(range(n * m, n * m + m))]; s.add(v, f, 'cfc8b8', PLASTER)
for i in range(5): x = (i - 2) * .034; s.box(x, .054, -.03 * (1 - (2 * x / .34) ** 2) - .003, .008, .016, .014, 'bdb6a6', STONE); s.sheet([(x - .009, .05, .004 - .03), (x + .009, .05, .004 - .03), (x + .011, -.02, .044 - .03), (x - .011, -.02, .044 - .03)], [(0, 1, 2, 3)], 'dbe8ea', WATER, (0, .5, 1)) if abs(i - 2) < 2 else None
s.box(.1, -.03, .045, .07, .055, .034, 'b3b0a2', FACADE); s.box(.1, .025, .045, .074, .003, .038, '8d9296', METAL)
s = new("Trawler"); s.loft([(0, .003, -.02), (0, .0025, -.008), (0, .003, .01), (0, .006, .023)], [(.0062, .0055), (.0078, .0062), (.007, .0062), (.0006, .004)], '365e7e', WOOD, 10, fine=2); s.box(0, .0066, -.001, .0128, .0012, .03, 'b48e62', WOOD, top=.94); s.box(0, .007, -.009, .0085, .0085, .009, WHITE, FACADE); s.box(0, .0155, -.009, .0098, .001, .0104, 'b4473a', WOOD); s.rod((0, .007, .004), (0, .03, .004), .0007, OAK, WOOD, n=4); s.rod((0, .012, .004), (0, .024, -.019), .0005, OAK, WOOD, n=4); s.rod((0, .028, .004), (0, .008, .021), .0002, DARK, METAL, n=3)
s = new("Skiff"); s.loft([(0, .002, -.013), (0, .0012, 0), (0, .003, .015)], [(.003, .003), (.0044, .0036), (.0004, .0026)], '8a6240', WOOD, 8, fine=2); s.box(0, .0038, 0, .0068, .0005, .02, '3e2c20', WOOD, top=.9); s.rod((0, .003, .001), (0, .026, .001), .0006, OAK, WOOD, n=4); s.add([(0, .0255, .001), (0, .006, .001), (.002, .007, -.0125), (.0015, .021, -.009)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'e6d8b6', THATCH, sheet=True); s.person(0, .003, .007, .01, '8a4636')
s = new("Net buoys"); 
for i in range(9): a = tau * i / 9; s.blob(cos(a) * .026, .001, sin(a) * .026, .0018, 'd9772f', PLAIN, n=5)
s = new("Villa"); s.box(0, -.014, 0, .05, .034, .034, WHITE, FACADE); s.hip(0, .02, 0, .05, .013, .034, '8a4b38', TILE); 
for i in range(6): s.column(-.024 + i * .0096, 0, .0215, .0011, .0195, WHITE, 6)
s.box(0, .0185, .02, .052, .0015, .008, WHITE, PLASTER); s.box(.05, -.014, -.004, .03, .024, .05, 'a07f58', WOOD); s.gable(.05, .01, -.004, .03, .011, .052, '8a4b38', TILE)
s = new("Ranch"); s.box(0, -.014, 0, .032, .028, .05, 'a07a50', WOOD); s.gable(0, .014, 0, .034, .013, .052, '7a4636', TILE); s.box(.026, 0, .0, .02, .0008, .05, '9a8a5a', EARTH)
for z in (-.02, 0, .02): s.rod((.034, -.006, z), (.034, .011, z), .0009, OAK, WOOD, n=4)
s.box(.026, .0105, 0, .02, .0012, .052, '7a4636', WOOD)

# ---------------------------------------------------------------- deposits
def lode(name, rock, ore, code=METAL, glint=0, k=1, sharp=False):
    """A broken outcrop with the ore showing: seams that run through the rock, a cluster of bright pieces on each block, and spill at its foot."""
    s = new(name); r = s.rng; rk, oc = hexcol(rock), hexcol(ore); lean = r.uniform(.5, 1.1)
    for i in range(6):
        a = tau * i / 6 + r.random() * .6; q = 0 if i == 0 else r.uniform(.019, .034) * k; w = r.uniform(.022, .034) * k * (1.45 if i == 0 else .85); h = w * r.uniform(.6, .9); x, z = cos(a) * q, sin(a) * q; n0 = len(s.v)
        s.rock(x, -.004, z, w, h, w * r.uniform(.8, 1), mix(rock, '6b655c', r.random() * .35), n=9, rough=.24, yaw=r.random() * 6, detail=2)
        for j in range(n0, len(s.v)):   # the seams
            p = s.v[j]; t = p[1] * lean + p[0] * .55 + p[2] * .35; g = abs(sin(t * 260 / k + 1.4 * sin(p[0] * 210) + i)); m = max(0, (g - .8) / .2) if not sharp else max(0, (g - .9) / .1) * .6; s.c[j] = s.c[j] * (1 - .85 * m) + oc * .85 * m
        for j in range(5 if i < 4 else 3):
            b = a + r.uniform(-1.4, 1.4) if i else r.random() * tau; f = r.uniform(.15, .8); ww = r.uniform(.0028, .0058) * k; g = w * .43 * math.sqrt(1 - f * f * .8); px, pz = x + cos(b) * g, z + sin(b) * g; y = -.004 + h * f
            if sharp:
                for e in range(3):
                    c = b + (e - 1) * .5; l = ww * r.uniform(1.8, 3.4); u = np.array((cos(c) * .6, 1, sin(c) * .6)); u /= np.linalg.norm(u); o = np.array((px, y - .001, pz)); s.loft([tuple(o), tuple(o + u * l * .75), tuple(o + u * l)], [ww * .36, ww * .4, .0001], mix(ore, 'ffffff', .12 * e), code, 6, False)
            else: s.rock(px, y - ww * .45, pz, ww * 1.7, ww * 1.25, ww * 1.4, mix(ore, 'ffffff', r.random() * .18), code, 6, .34, yaw=r.random() * 6, rows=2, detail=1 if ww > .004 else 0)
    for i in range(13):
        a = r.random() * tau; q = r.uniform(.03, .052) * k; w = r.uniform(.002, .005) * k; s.rock(cos(a) * q, -.001, sin(a) * q, w, w * .7, w * .9, mix(rock, ore, .75 * (i % 2)), code if i % 2 and code != GLASS else ROCK, 5, .3, rows=2, detail=0)
    if glint: s.blob(0, .01, 0, glint, ore, GLOW, n=6)
    s.c = [np.clip(c * 1.35 + .05, 0, 1) for c in s.c]; s.pale = True
lode("Copper", '7f7466', '3f8f78'); lode("Tin", '6f6c66', 'c3c7c9'); lode("Iron", '6a5148', '9a4a2e', ROCK); lode("Coal", '3a3836', '191919', METAL); lode("Gold", '8d8574', 'e3b23c'); lode("Silver", '77777a', 'dfe4e8'); lode("Uranium", '67695c', '9fbf3c', PLAIN); lode("Gems", '6d6470', 'b23a5e', GLASS, 0, 1, True); lode("Marble", 'e4e0d8', 'f7f5f0', PLASTER, 0, 1.15); lode("Stone", '938d80', 'a8a294', ROCK, 0, 1.2); lode("Aluminium", 'a2593c', 'dfe3e6', METAL); lode("Clay", 'a8633f', 'bd7850', EARTH); lode("Salt", 'e9e4dc', 'fbfaf6', PLASTER, 0, .9, True)
s = new("Seep"); s.pale = True
# Oil lies in a lobed pool with a dull rainbow at its rim, in ground that it has stained.
def pool(s, x, z, r, seed):
    n = 34; g = lambda a: 1 + .2 * sin(a * 2 + seed) + .13 * sin(a * 3 + seed * 2.3) + .06 * sin(a * 7 + seed); v = [(x, .0024, z)]; cc = [hexcol('040305')]; f = []
    for j, (k, y, c) in enumerate(((.55, .0024, '060508'), (.84, .0023, '0a090d'), (.93, .0021, '3b3350'), (1.0, .0018, '4a5a4a'), (1.18, .0012, '2e251c'), (1.42, -.001, '5a4a38'))):
        for i in range(n): a = tau * i / n; q = r * k * (g(a) + .06 * (j > 3) * sin(a * 11 + seed)); v.append((x + cos(a) * q, y, z + sin(a) * q * .85)); cc.append(mix(c, ('6a4a7a', '4a7a72', '8a7a4a')[int((a * 2.2 + seed) % 3)], .5) if j in (2, 3) else hexcol(c))
        for i in range(n): m = (i + 1) % n; f += [(0, 1 + m, 1 + i)] if j == 0 else [(1 + (j - 1) * n + i, 1 + (j - 1) * n + m, 1 + j * n + m, 1 + j * n + i)]
    for a, b, code in ((0, 1 + 0, GLOW), (1, 6, PLAIN)): s.sheet(v, [q for q in f if (max(q) <= n * 2) == (code == GLOW)], 'ffffff', code, (0, 1, 0), smooth=True, cols=np.array(cc), jitter=0)
pool(s, 0, 0, .034, 1); pool(s, .05, .03, .012, 4); pool(s, -.04, .034, .008, 2)
for i in range(9): a = i * 2.4; s.blob(.012 * cos(a) * (i % 3), .0022, .01 * sin(a) * (i % 3), .0016 + .0006 * (i % 2), '2a2636', METAL, .5, 7)
for i in range(6): a = i * 1.1; s.rock(cos(a) * .044, -.004, sin(a) * .036, .014, .008, .012, '4a4239')
def fish(s, x, y, z, k, yaw, col, pitch=0):
    with s.push(x, y, z, yaw, k, pitch):
        s.loft([(0, 0, -.5), (0, 0, -.3), (0, 0, .05), (0, 0, .35), (0, -.01, .5)], [(.01, .03), (.04, .07), (.09, .15), (.07, .11), (.01, .02)], col, METAL, 8, fine=2); s.add([(0, 0, -.42), (0, .16, -.66), (0, -.14, -.66)], [(0, 1, 2), (2, 1, 0)], col, METAL, sheet=True); s.add([(0, .12, .12), (0, .24, -.06), (0, .1, -.14)], [(0, 1, 2), (2, 1, 0)], col, METAL, sheet=True)
s = new("Fish"); r = s.rng; s.moving(BOB, .004, 1.7)
for i in range(7): a = tau * i / 7; fish(s, cos(a) * .034, .003 + .006 * (i % 3 == 0), sin(a) * .03, r.uniform(.016, .022), -a + (0 if i % 2 else .3), r.choice(['8fa6ad', '6f8f9c', 'c08a58']), -.7 if i % 3 == 0 else 0)
s.still()
s = new("Whales"); s.moving(BOB, .004, .8)
with s.push(0, -.006, 0, .4): 
    s.loft([(0, -.004, -.055), (0, .002, -.036), (0, .005, -.008), (0, .004, .022), (0, .001, .042)], [(.0015, .0015), (.006, .006), (.0135, .0125), (.0135, .0115), (.004, .004)], '3f4f5c', METAL, 14, fine=3)
    for q in (-1, 1): s.add([(0, .001, -.053), (q * .019, .006, -.066), (q * .013, .003, -.055)], [(0, 1, 2), (2, 1, 0)], '3f4f5c', METAL, sheet=True); s.add([(q * .012, .001, .016), (q * .03, .004, .0), (q * .012, .001, .004)], [(0, 1, 2), (2, 1, 0)], '4b5b66', METAL, sheet=True)
    s.lathe(0, .014, .024, [(.0008, 0), (.0012, .012), (.004, .02), (.0005, .022)], 'e4eef2', WATER, 7)
s.still()
s = new("Pearls"); 
for i in range(6): a = i * 1.05; x, z = cos(a) * .022, sin(a) * .02; s.lathe(x, -.001, z, [(.001, 0), (.0075, .002), (.008, .003)], '7d7368', ROCK, 10); s.lathe(x, .0025, z, [(.0074, 0), (.001, -.0006)], 'e8dfe2', METAL, 10); s.blob(x, .0042, z, .0021, 'f8f3ee', METAL, 1, 7)

# ---------------------------------------------------------------- city buildings, about .05 to .09 across
WIN = FACADE
s = new("Library"); s.temple(0, 0, 0, .06, .075, .056, 'e2d5b8', CLAY, 6, 7, 3); s.box(0, -.02, 0, .068, .021, .086, 'cfc2a4', STONE)
s = new("Temple"); s.temple(0, 0, 0, .05, .08, .055, 'ded1b4', 'a8613f', 5, 8, 4); s.box(0, -.02, 0, .062, .021, .092, 'cfc2a4', STONE)
s = new("Sacred site"); s.box(0, -.02, 0, .08, .024, .08, 'b9ad93', STONE); 
for i in range(8): a = tau * i / 8; s.box(sin(a) * .031, .004, cos(a) * .031, .008, .027, .005, 'a49a86', ROCK, yaw=a, top=.8)
s.box(0, .004, 0, .02, .009, .013, 'c9bea6', STONE); s.lathe(0, .013, 0, [(.004, 0), (.005, .003), (.0005, .013)], 'ffb14d', GLOW, 7)
s = new("Market"); r = s.rng; s.box(0, -.018, 0, .085, .02, .07, 'c0b194', STONE)
for i in range(6):
    x, z = (i % 3 - 1) * .027, (i // 3 - .5) * .034; c = ['c9503c', 'e2b64c', '4f8a86', 'd98746', '7a8a4a', 'b8577a'][i]
    for sx in (-1, 1):
        for sz in (-1, 1): s.rod((x + sx * .009, 0, z + sz * .008), (x + sx * .009, .012, z + sz * .008), .0006, OAK, WOOD, n=4)
    s.gable(x, .012, z, .022, .007, .02, c, PLAIN); s.box(x, .002, z, .016, .005, .01, OAK, WOOD); [s.blob(x + r.uniform(-.006, .006), .0078, z + r.uniform(-.003, .003), .0018, r.choice(['d2552e', 'e0b23a', '7a9a3a']), PLAIN, n=5) for _ in range(5)]
s = new("Workshop"); s.box(0, -.014, 0, .044, .034, .058, 'a97a5c', STONE); s.gable(0, .02, 0, .044, .016, .06, '6b5a50', TILE); s.box(.03, -.014, .008, .02, .024, .03, 'a97a5c', STONE); s.box(.03, .01, .008, .022, .002, .032, '6b5a50', TILE); s.box(-.012, .012, -.018, .008, .046, .008, '86543f', STONE); s.box(0, 0, .0294, .016, .014, .001, 'ffb060', GLOW); s.rock(.032, -.002, .036, .016, .008, .012, '3b3836')
s = new("Granary"); 
for x in (-.02, .02): s.lathe(x, -.014, 0, [(.0165, 0), (.017, .032), (.0205, .034), (.001, .054)], 'cdb58c', PLASTER, 14); s.box(x, .004, .0165, .005, .008, .002, OAK, WOOD)
s.box(0, -.014, -.028, .05, .03, .02, 'b89a70', WOOD); s.gable(0, .016, -.028, .02, .01, .052, STRAW, THATCH, yaw=pi / 2)
s = new("Harbor"); s.box(0, .004, .03, .012, .0025, .1, '8a6a48', WOOD); s.box(.03, .004, .055, .05, .0025, .01, '8a6a48', WOOD); [s.rod((x, -.03, z), (x, .0085, z), .0012, BARK, WOOD, n=5) for x, z in ((-.005, 0), (.005, 0), (-.005, .03), (.005, .03), (-.005, .078), (.005, .078), (.052, .059), (.052, .051))]; s.box(-.026, -.02, -.028, .034, .04, .028, 'a57052', STONE); s.gable(-.026, .02, -.028, .028, .012, .036, SLATE, TILE, yaw=pi / 2); s.rod((.016, 0, .055), (.016, .03, .055), .0011, OAK, WOOD); s.rod((.016, .03, .055), (.03, .036, .06), .0009, OAK, WOOD); [s.box(.024 + q * .007, .0065, .056, .005, .005, .005, 'b08a5c', WOOD) for q in range(3)]
s = new("Garden"); r = s.rng; s.box(0, -.014, 0, .085, .016, .085, '7a9148', EARTH); s.box(0, .0012, 0, .085, .0014, .008, 'd9cba9', EARTH); s.box(0, .0012, 0, .008, .0014, .085, 'd9cba9', EARTH); s.lathe(0, .001, 0, [(.012, 0), (.012, .005), (.0105, .005)], 'd5cbb6', STONE, 14); s.lathe(0, .0055, 0, [(.0105, 0), (.0003, .0002)], '6fa9b4', WATER, 14); s.lathe(0, .005, 0, [(.0012, 0), (.0008, .009), (.004, .0105), (.0002, .011)], 'dfeaec', WATER, 8)
for sx in (-1, 1):
    for sz in (-1, 1):
        for i in range(12): s.dot(sx * r.uniform(.01, .038), .003, sz * r.uniform(.01, .038), r.uniform(.0022, .0036), r.choice(['c8485a', 'e8c04c', '8a5a9a', '587a34', '587a34', 'f0ead8']))
        s.tree(sx * .036, .002, sz * .036, .034, 'cypress'); s.tree(sx * .022, .002, sz * .03, .03)
s = new("Watermill"); s.box(0, -.02, 0, .034, .042, .044, 'b3a68c', STONE); s.gable(0, .022, 0, .034, .017, .046, CLAY, TILE); door(s, 0, .001, .0225); s.rod((-.017, .008, .0), (-.032, .008, 0), .0012, OAK, WOOD); s.box(-.027, -.012, .0, .014, .006, .062, '6a9aa2', WATER)
with s.push(-.026, 0, 0, pi / 2):
    for i in range(12):
        a, b = tau * i / 12, tau * (i + 1) / 12
        for z in (-.004, .004): s.rod((cos(a) * .018, .008 + sin(a) * .018, z), (cos(b) * .018, .008 + sin(b) * .018, z), .0008, OAK, WOOD, n=4)
        s.box(cos(a) * .017, .008 + sin(a) * .017 - .002, 0, .003, .003, .009, OAK, WOOD); s.rod((0, .008, 0), (cos(a) * .018, .008 + sin(a) * .018, 0), .0005, OAK, WOOD, n=3)
s = new("Barracks"); s.box(0, -.014, 0, .03, .032, .08, 'a89878', STONE); s.gable(0, .018, 0, .03, .012, .082, '8a4b38', TILE); s.box(.036, -.012, 0, .04, .0125, .07, 'b79f74', EARTH); [s.rod((.03 + q * .012, 0, .02), (.03 + q * .012, .013, .02), .001, OAK, WOOD) for q in range(3)]; s.rod((.05, 0, -.03), (.05, .042, -.03), .0009, OAK, WOOD); s.add([(.05, .042, -.03), (.068, .04, -.028), (.068, .031, -.029), (.05, .031, -.03)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'b8392c', PLAIN, sheet=True)
s = new("Stable"); s.box(0, -.014, -.02, .07, .027, .024, 'a07a50', WOOD); s.gable(0, .013, -.02, .024, .012, .072, STRAW, THATCH, yaw=pi / 2); [s.box(-.027 + q * .0135, 0, -.0076, .008, .0095, .001, DARK) for q in range(5)]
for a, b in (((-.035, .035), (.035, .035)), ((-.035, -.006), (-.035, .035)), ((.035, -.006), (.035, .035))): [s.rod((a[0], y, a[1]), (b[0], y, b[1]), .0007, OAK, WOOD, n=4) for y in (.004, .008)]; [s.rod((a[0] + (b[0] - a[0]) * t, -.004, a[1] + (b[1] - a[1]) * t), (a[0] + (b[0] - a[0]) * t, .01, a[1] + (b[1] - a[1]) * t), .0009, OAK, WOOD, n=4) for t in (0, .33, .66, 1)]
s = new("City wall"); s.box(0, -.05, 0, .062, .07, .009, 'a89c86', STONE); [s.box(-.026 + q * .0104, .02, .003, .0055, .005, .003, 'b4a892', STONE) for q in range(6)]
s = new("City tower"); s.lathe(0, -.05, 0, [(.0125, 0), (.0115, .079), (.0135, .081), (.0135, .087)], 'a89c86', STONE, 12); s.lathe(0, .037, 0, [(.0145, 0), (.0002, .016)], '7c5444', TILE, 12)
s = new("Aqueduct"); [s.arch(0, -.01, 0, .034, .034, .01, 'c4b492', STONE, hole=.72, rise=.86), s.arch(-.0085, .024, 0, .017, .018, .008, 'c4b492', STONE, hole=.68, rise=.8), s.arch(.0085, .024, 0, .017, .018, .008, 'c4b492', STONE, hole=.68, rise=.8), s.box(0, .042, 0, .035, .004, .009, 'd0c2a2', STONE), s.box(0, .0452, 0, .035, .001, .0045, '6fa0a8', WATER)]; s.box(-.017, -.05, 0, .009, .045, .01, 'c4b492', STONE)
s = new("Bathhouse"); s.box(0, -.014, 0, .072, .032, .05, 'dccaa6', FACADE); s.dome(-.018, .018, 0, .016, .013, 'b08a72', TILE, 16, 5); s.dome(.018, .018, 0, .016, .013, 'b08a72', TILE, 16, 5); s.box(0, -.014, .034, .06, .016, .022, 'd0c2a2', STONE); s.box(0, .002, .034, .048, .001, .014, '6fb0b8', WATER); [s.column(-.028 + q * .0112, 0, .0465, .0012, .014, 'e8dec6', 6) for q in range(6)]
s = new("Theater"); 
for q in range(7):
    k0, k1 = .044 - q * .0045, .044 - (q + 1) * .0045; y = .024 - q * .0036; v = []; f = []; n = 18
    for i in range(n): a = pi / 2 + pi * i / (n - 1); v += [(cos(a) * k0 * 0 + sin(a - pi / 2) * 0 + cos(a) * k0, y, sin(a) * k0), (cos(a) * k1, y, sin(a) * k1), (cos(a) * k1, y - .0036, sin(a) * k1), (cos(a) * k0, -.014, sin(a) * k0)]
    v = [(z, y, -x) for x, y, z in v]
    for i in range(n - 1): b, c = 4 * i, 4 * i + 4; f += [(b, c, c + 1, b + 1)]
    s.sheet(v, f, mix('d6c8a8', 'bcae90', q % 2), STONE, (0, 1, 0))
    for i in range(n - 1): b, c = 4 * i, 4 * i + 4; p = np.array([v[b + 1], v[c + 1], v[c + 2], v[b + 2]]); s.sheet(p, [(0, 1, 2, 3)], 'bcae90', STONE, (-p.mean(0)[0], 0, -p.mean(0)[2]))
    if q == 0:
        for i in range(n - 1): b, c = 4 * i, 4 * i + 4; p = np.array([v[b], v[c], v[c + 3], v[b + 3]]); s.sheet(p, [(0, 1, 2, 3)], 'c4b492', FACADE, (p.mean(0)[0], 0, p.mean(0)[2]))
s.box(0, -.014, .012, .07, .034, .012, 'd2c4a4', FACADE); [s.column(-.03 + q * .01, 0, .004, .0011, .018, 'e8dec6', 6) for q in range(7)]
s = new("Park"); r = s.rng; s.lathe(0, -.012, 0, [(.048, 0), (.046, .0135), (.0002, .0145)], '6f9142', EARTH, 20); s.lathe(.012, .002, .008, [(.017, 0), (.0002, .0002)], '6a9fae', WATER, 14); [s.tree(cos(i * 2.4) * .012 * i ** .55, .002, sin(i * 2.4) * .012 * i ** .55, r.uniform(.022, .034)) for i in range(3, 12) if math.dist((cos(i * 2.4) * .012 * i ** .55, sin(i * 2.4) * .012 * i ** .55), (.012, .008)) > .019]; s.box(-.02, .002, .02, .0012, .003, .006, OAK, WOOD)
s = new("Train station"); s.box(0, -.014, -.022, .1, .036, .022, 'b47a5c', FACADE); s.gable(0, .022, -.022, .022, .01, .1, SLATE, TILE, yaw=pi / 2); s.box(0, -.014, -.022, .02, .056, .026, 'c79a76', FACADE); s.hip(0, .042, -.022, .02, .012, .026, SLATE, TILE); s.cyl(0, .036, -.0085, .004, .0001, WHITE) if False else s.box(0, .032, -.0088, .007, .007, .0008, 'f4edd8', GLOW); s.loft([(-.055, .001, .018), (.055, .001, .018)], [(.022, .026)] * 2, '7f97a2', GLASS, 12); [s.rod((-.075, .002, z), (.075, .002, z), .0006, '6e6f70', METAL, n=4) for z in (.012, .017, .023, .028)]
s = new("University"); s.box(0, -.014, -.028, .08, .038, .018, 'c5a27c', FACADE); [s.box(q * .033, -.014, .002, .016, .034, .05, 'c5a27c', FACADE) for q in (-1, 1)]; [s.gable(q * .033, .02, .002, .016, .01, .052, SLATE, TILE) for q in (-1, 1)]; s.gable(0, .024, -.028, .018, .01, .082, SLATE, TILE, yaw=pi / 2); s.box(0, -.014, -.024, .015, .066, .015, 'd2b592', FACADE); s.lathe(0, .052, -.024, [(.0095, 0), (.0002, .02)], '4f7d74', METAL, 8); s.box(0, -.012, .008, .048, .0135, .036, '7a9a48', EARTH); s.tree(-.012, .001, .01, .024); s.tree(.012, .001, .014, .022)
s = new("Observatory"); s.box(0, -.014, .0, .046, .028, .034, 'ded6c4', FACADE); s.cyl(0, .014, 0, .015, .012, 'ded6c4', STONE, 20); s.dome(0, .026, 0, .0155, .0155, 'cfd6d8', METAL, 22, 7); s.box(0, .028, .0102, .004, .0125, .0065, '2c3338', PLAIN); s.rod((0, .031, .006), (0, .042, .02), .0016, '4a4f55', METAL)
s = new("Museum"); s.temple(0, 0, .012, .04, .034, .042, WHITE, '8f9a9a', 6, 3, 3); s.box(0, -.014, -.014, .092, .042, .034, 'ddd6c6', FACADE); s.dome(0, .028, -.014, .013, .01, '6f938c', METAL, 18, 5)
s = new("Factory"); s.box(0, -.014, 0, .09, .032, .056, 'a86a52', FACADE)
for i in range(4): s.add([(-.045 + i * .0225, .018, -.028), (-.0225 + i * .0225, .018, -.028), (-.0225 + i * .0225, .018, .028), (-.045 + i * .0225, .018, .028), (-.045 + i * .0225, .03, -.028), (-.045 + i * .0225, .03, .028)], [(0, 3, 5, 4), (4, 5, 2, 1), (0, 4, 1), (3, 2, 5)], '7e8a90', METAL)
stack(s, -.03, -.036, .098, .0042); stack(s, -.012, -.036, .086, .0042); s.box(.056, -.014, .01, .02, .022, .03, 'b8b2a4', FACADE)
s = new("Foundry"); s.box(0, -.014, 0, .07, .036, .05, '7d6a5e', STONE); s.gable(0, .022, 0, .05, .013, .072, '55585a', METAL, yaw=pi / 2); s.box(0, 0, .0254, .02, .014, .001, 'ff8a34', GLOW); s.lathe(-.045, -.014, -.01, [(.014, 0), (.013, .04), (.009, .056), (.0075, .076), (.006, .076)], '6b5a52', STONE, 12); stack(s, .024, -.032, .09, .0038); s.rock(.044, -.008, .026, .024, .014, .02, '2a2725', EARTH)
s = new("Refinery"); 
for x, h in ((-.03, .07), (-.016, .09), (0, .058)): s.lathe(x, -.012, -.016, [(.0052, 0), (.0052, h), (.001, h + .004)], 'd0d4d2', METAL, 10); [s.lathe(x, h * t, -.016, [(.0072, 0), (.0072, .0012)], '8d979e', METAL, 10) for t in (.3, .55, .8)]
for x, z in ((.028, -.02), (.028, .018), (-.004, .024)): s.cyl(x, -.012, z, .0135, .026, 'e2e2dc', METAL, 16)
s.rod((-.03, .012, -.016), (.028, .012, -.02), .0016, 'c49a38', METAL); s.rod((-.016, .02, -.016), (-.004, .013, .024), .0014, STEEL, METAL); s.rod((.046, -.01, 0), (.046, .074, 0), .0014, STEEL, METAL); s.lathe(.046, .074, 0, [(.0015, 0), (.0028, .005), (.0002, .014)], 'ffa040', GLOW, 7); s.box(-.034, -.014, .026, .03, .022, .02, 'b8b2a4', FACADE)
s = new("Laboratory"); s.box(0, -.014, 0, .07, .032, .034, 'dfe3e0', GLASS); s.box(.02, .018, 0, .03, .014, .028, 'cfd6d6', GLASS); s.dome(-.02, .018, 0, .012, .011, 'a9cfe0', GLASS, 16, 5); s.rod((.03, .032, 0), (.03, .056, 0), .0006, STEEL, METAL)
s = new("Hospital"); s.box(0, -.014, 0, .03, .07, .04, WHITE, FACADE); s.box(0, -.014, 0, .084, .044, .026, WHITE, FACADE); s.box(0, .044, .0204, .003, .0095, .0006, 'c8302c'); s.box(0, .0473, .0204, .0095, .003, .0006, 'c8302c'); s.cyl(0, .056, 0, .009, .0008, '9aa0a0', PLASTER, 14)
s = new("Bank"); s.temple(0, 0, 0, .05, .05, .056, 'd9d2c2', '6d8a84', 6, 6, 4); s.box(0, -.02, 0, .06, .021, .062, 'c4bdad', STONE)
s = new("Courthouse"); s.temple(0, 0, .014, .044, .03, .046, 'e4ddcb', '8d8a84', 6, 3, 4); s.box(0, -.014, -.014, .076, .042, .034, 'e0d8c6', FACADE); s.lathe(0, .028, -.014, [(.011, 0), (.011, .01), (.0118, .011)], 'e4ddcb', STONE, 18); s.dome(0, .039, -.014, .0112, .0125, '6f938c', METAL, 18, 6); s.cyl(0, .051, -.014, .0014, .008, 'd9b25a', METAL, 6)
s = new("Monument"); s.stairs(0, -.012, 0, .044, .044, .02, 4, 'cfc6b2'); s.box(0, .008, 0, .0115, .006, .0115, 'd9d0bc', STONE); s.box(0, .014, 0, .0085, .062, .0085, 'd6c9ab', STONE, top=.62); s.box(0, .076, 0, .0053, .006, .0053, 'e3bb58', METAL, top=.02); [s.person(q * .016, .003, .016, .013, 'a98448') for q in (-1, 1)]
s = new("Broadcast tower"); s.box(0, -.014, 0, .036, .022, .028, 'c9c6ba', FACADE)
for i in range(3): a = tau * i / 3; s.rod((cos(a) * .011, 0, sin(a) * .011), (cos(a) * .0015, .12, sin(a) * .0015), .0008, 'c4473a', METAL, n=4)
for q in range(8): y = q * .014; k = .0105 - q * .0012; [s.rod((cos(tau * i / 3) * k, y, sin(tau * i / 3) * k), (cos(tau * (i + 1) / 3) * k * .9, y + .014, sin(tau * (i + 1) / 3) * k * .9), .0004, WHITE if q % 2 else 'c4473a', METAL, n=3) for i in range(3)]
s.rod((0, .118, 0), (0, .15, 0), .0008, WHITE, METAL); s.blob(0, .15, 0, .0018, 'ff4a34', GLOW, n=6); [s.lathe(.004, .08 + q * .014, .003, [(.001, 0), (.005, .002)], WHITE, METAL, 8) for q in range(2)]
s = new("Airport"); s.box(0, -.01, .012, .15, .0115, .018, '585a5c', STONE); [s.box(-.062 + q * .0138, .0016, .012, .006, .0003, .0012, WHITE) for q in range(10)]; s.box(.0, -.01, -.022, .1, .0114, .03, '8d8f8e', STONE); s.loft([(-.035, .003, -.032), (.035, .003, -.032)], [(.011, .012)] * 2, 'b7c6cc', GLASS, 12); s.lathe(.052, -.01, -.03, [(.0035, 0), (.003, .034), (.0065, .038), (.007, .044), (.002, .047)], WHITE, GLASS, 12)
for x in (-.028, .006, .034):
    with s.push(x, .0052, -.012, .2): s.loft([(0, 0, -.011), (0, .0002, -.004), (0, 0, .008), (0, -.0004, .0125)], [(.0005, .0008), (.0018, .0018), (.0018, .0018), (.0003, .0003)], WHITE, METAL, 8, fine=2); s.add([(0, 0, .004), (.0125, .0004, -.004), (.0125, .0004, -.0058), (0, 0, -.001), (-.0125, .0004, -.0058), (-.0125, .0004, -.004)], [(0, 1, 2, 3), (0, 3, 4, 5), (3, 2, 1, 0), (5, 4, 3, 0)], 'dfe3e4', METAL, sheet=True); s.add([(0, .001, -.0075), (0, .006, -.0112), (0, .0008, -.0108)], [(0, 1, 2), (2, 1, 0)], '2f6fa8', METAL, sheet=True)
s = new("Spaceport"); s.box(-.02, -.014, 0, .075, .018, .06, 'aaa69a', STONE); s.lathe(-.02, .004, 0, [(.0065, 0), (.0068, .05), (.005, .064), (.0005, .076)], WHITE, METAL, 16); [s.add([(-.02 + cos(i * pi / 2) * .0065, .004, sin(i * pi / 2) * .0065), (-.02 + cos(i * pi / 2) * .013, .003, sin(i * pi / 2) * .013), (-.02 + cos(i * pi / 2) * .0065, .02, sin(i * pi / 2) * .0065)], [(0, 1, 2), (2, 1, 0)], 'c4473a', METAL, sheet=True) for i in range(4)]; s.box(-.038, .004, 0, .008, .074, .008, 'b4473a', METAL); s.box(.05, -.014, -.01, .046, .062, .042, 'dedcd3', PLASTER); s.box(.05, 0, .0114, .014, .042, .001, '54575b', METAL)
s = new("Fusion plant"); s.lathe(0, -.014, 0, [(.044, 0), (.043, .022), (.036, .03), (.0002, .032)], 'dfe5e6', METAL, 28); s.lathe(0, .016, 0, [(.034, 0), (.0365, .005), (.034, .01), (.029, .01), (.0265, .005), (.029, 0)], '8fb3c4', GLASS, 28); s.lathe(0, .02, 0, [(.02, 0), (.0205, .004), (.0002, .006)], '7fe9ff', GLOW, 22); [s.rod((cos(i * pi / 3) * .034, .0, sin(i * pi / 3) * .034), (cos(i * pi / 3) * .058, -.004, sin(i * pi / 3) * .058), .004, WHITE, METAL, n=8) for i in range(6)]
s = new("Stock exchange"); s.temple(0, 0, .02, .044, .02, .05, 'd6d0c4', '8d8a84', 6, 3, 3); s.box(0, -.014, -.008, .05, .092, .034, '8a98a0', GLASS)
s = new("School"); s.box(0, -.014, 0, .07, .03, .026, 'b4674e', FACADE); s.gable(0, .016, 0, .026, .012, .072, SLATE, TILE, yaw=pi / 2); s.box(0, .018, 0, .009, .018, .009, WHITE, WOOD); s.hip(0, .036, 0, .009, .009, .009, SLATE, TILE, ridge=0); s.box(0, 0, .0134, .009, .011, .001, OAK, WOOD)
s = new("Recycling center"); s.box(0, -.014, 0, .064, .03, .04, '9db08a', METAL); s.loft([(-.032, .014, 0), (.032, .014, 0)], [(.021, .008)] * 2, '7a9a6a', METAL, 10); [s.box(-.024 + q * .016, -.006, .032, .011, .012, .009, ['3f78a8', 'c99a34', '5a8a48', 'a8483a'][q], METAL) for q in range(4)]
s = new("Amphitheater"); s.push(0, 0, 0, 0, .125); 
A = [x for x in S if x.name == "Theater"][0]; s.v = [list(p) for p in np.array(A.v) * np.array([1.15, 1.1, 1.15])]; s.n = list(A.n); s.c = list(A.c); s.u = list(A.u); s.u2 = list(A.u2); s.f = list(A.f)
s = new("Pagoda"); s.box(0, -.014, 0, .046, .02, .046, 'c2b8a2', STONE); y = .006
for q in range(5): w = .03 - q * .0042; s.box(0, y, 0, w, .0105, w, 'a63d2c', FACADE); s.hip(0, y + .0105, 0, w * 1.35, .0075, w * 1.35, '57636a', TILE, sweep=.5, ridge=.36); y += .0165
s.cyl(0, y, 0, .0008, .012, 'e3bb58', METAL, 5)
s = new("Stupa"); s.box(0, -.014, 0, .056, .02, .056, 'd2c6ac', STONE); s.lathe(0, .006, 0, [(.0235, 0), (.0235, .005), (.022, .0055), (.0205, .015), (.013, .024), (.004, .0275)], 'eee7d8', PLASTER, 24); s.box(0, .0325, 0, .0085, .005, .0085, 'e3bb58', METAL); s.lathe(0, .0375, 0, [(.004, 0), (.0002, .02)], 'e3bb58', METAL, 10); [s.arch(sin(i * pi / 2) * .031, .001, cos(i * pi / 2) * .031, .011, .015, .002, 'c9a06a', STONE, yaw=i * pi / 2) for i in range(4)]
s = new("Ger"); s.lathe(0, -.006, 0, [(.0145, 0), (.0145, .0145), (.0148, .015), (.004, .0225), (.0032, .0238)], 'ece3cf', THATCH, 16); s.lathe(0, .0115, 0, [(.0148, 0), (.0148, .0016)], 'b4583a', PLAIN, 16); s.box(0, 0, .0143, .0055, .0085, .0012, 'b4583a', WOOD)
s = new("Kiosk"); s.box(0, -.01, 0, .02, .022, .018, CREAM, FACADE); s.hip(0, .012, 0, .02, .007, .018, CLAY, TILE)
s = new("Pyramid shrine"); [s.box(0, -.012 + i * .0095 if i else -.02, 0, .062 - i * .0105, .0095 if i else .0175, .062 - i * .0105, 'c9b795', STONE) for i in range(5)]; s.box(0, .0355, 0, .016, .009, .014, 'b4583a', STONE); s.box(0, .0445, 0, .018, .002, .016, 'e2d5b8', STONE); [s.box(0, -.002 + .0095 * q * .5, .0315 - q * .0026, .012, .005, .003, 'ddd0b2', STONE) for q in range(9)]
s = new("Forge"); s.box(0, -.014, 0, .03, .028, .034, '7d6a5e', STONE); s.gable(0, .014, 0, .03, .014, .036, STRAW, THATCH); s.lathe(.026, -.012, .004, [(.0085, 0), (.0075, .018), (.005, .026), (.0045, .026)], 'a05a3e', STONE, 10); s.cyl(.026, .0125, .004, .0042, .0018, 'ff8a34', GLOW, 8)
s = new("Bridge"); s.box(0, -.002, 0, .034, .004, .09, 'b5a88e', STONE); [s.box(q * .0155, .002, 0, .003, .005, .09, 'c2b59b', STONE) for q in (-1, 1)]; [s.box(0, -.04, z, .03, .04, .008, 'a4987f', STONE) for z in (-.026, .026)]

s = new("Bananas"); r = s.rng
for x, z, h in ((-.02, -.008, .038), (.018, .014, .044), (.004, -.024, .032)):
    s.lathe(x, -.005, z, [(.0042, 0), (.0036, h * .6), (.0026, h)], '8a9a4a', CROP, 7); s.lathe(x, -.004, z, [(.0046, 0), (.004, h * .22)], '7a6a3a', WOOD, 7)
    for q in range(7):
        a = q * tau / 7 + r.uniform(-.25, .25); l = h * r.uniform(.72, .95); up = r.uniform(.3, .55); c, d = cos(a), sin(a); w = .0062
        pt = lambda t: (x + c * l * t, h * .92 + l * (up * t * 2 - (up + .55) * t * t * 1.5), z + d * l * t)
        v = []
        for t, k in ((.04, .3), (.3, 1.0), (.62, .95), (1.0, .08)): p = pt(t); v += [(p[0] - d * w * k, p[1] - .0016 * k, p[2] + c * w * k), p, (p[0] + d * w * k, p[1] - .0016 * k, p[2] - c * w * k)]
        f = [(i * 3 + j, i * 3 + j + 1, i * 3 + j + 4, i * 3 + j + 3) for i in range(3) for j in range(2)]
        s.add(v, f + [t[::-1] for t in f], ['6f9a3c', '5f8c34', '83aa48'][q % 3], CROP, sheet=True)
    a = r.random() * tau; bx, bz = x + cos(a) * .007, z + sin(a) * .007; s.rod((x, h * .9, z), (bx, h * .62, bz), .0008, '7f9a41', CROP, n=4)
    for t in range(3):
        for q in range(5): b = q * tau / 5 + t * .6; s.blob(bx + cos(b) * .0032, h * (.76 - t * .075), bz + sin(b) * .0032, .0021, ['f0c832', 'e6b91f', 'c9b23a'][t], PLAIN, 1.7, 5)
s.ao = False

# ---------------------------------------------------------------- finishing touches: what people leave about their doors
def of(name): return [q for q in S if q.name == name][0]
def window(s, x, y, z, w=.0042, h=.0058, yaw=0, c='3f5a48', lit='2a2f36'):
    """A framed window with shutters laid back and a sill, facing +z before the turn."""
    with s.push(x, y, z, yaw): s.box(0, 0, 0, w * 1.25, h * 1.15, .0008, 'e6dcc6', WOOD); s.box(0, h * .07, .0003, w, h, .0009, lit, GLASS); s.box(0, -h * .1, .0006, w * 1.5, h * .12, .0016, 'b8ab94', STONE); [s.box(q * w * .98, h * .04, .0005, w * .5, h * 1.04, .0006, c, WOOD) for q in (-1, 1)]
def barrel(s, x, z, y=0, k=1): s.lathe(x, y, z, [(.0016 * k, 0), (.0021 * k, .0022 * k), (.0016 * k, .0044 * k)], '8a623c', WOOD, 8); s.lathe(x, y + .0012 * k, z, [(.0021 * k, 0), (.0021 * k, .0004 * k)], '4a4640', METAL, 8)
def crate(s, x, z, y=0, k=1, yaw=.4): s.box(x, y, z, .004 * k, .0036 * k, .004 * k, 'a8804e', WOOD, yaw=yaw)
def flagstones(s, x, z, dx, dz, n): [s.box(x + dx * i + .0012 * sin(i * 3), -.001, z + dz * i + .001 * cos(i * 2), .0052, .0018, .0042, mix('a89c86', '8d8371', i % 2), STONE, yaw=.2 * sin(i * 5)) for i in range(n)]
s = of("Farmhouse"); [window(s, x, y, .0153) for x, y in ((-.0115, .0035), (.0115, .0035), (-.0115, .0125), (0, .0125), (.0115, .0125))]; [window(s, .0183 * q, .0125, z, yaw=q * pi / 2) for q in (-1,) for z in (-.007, .007)]; flagstones(s, 0, .0205, .0006, .0056, 5); [barrel(s, -.0195, .0175 - .005 * i) for i in range(2)]; crate(s, .018, .019); s.tree(-.03, -.002, -.004, .034, 'round', '5f7838'); [s.blob(x, .001, .0185, .0026, c) for x, c in ((-.0135, '5f7a3a'), (.013, '6d8642'))]; s.rod((.043, 0, .02), (.043, .0135, .02), .0006, OAK, WOOD); s.box(.03, .0118, .0165, .0245, .0009, .006, CLAY, TILE); [s.rod((x, 0, .019), (x, .012, .019), .0006, OAK, WOOD) for x in (.019, .041)]; s.cyl(-.03, -.002, .018, .0042, .006, '9a9080', STONE, 10); [s.rod((-.03 + q * .0036, .004, .018), (-.03 + q * .0036, .012, .018), .0005, OAK, WOOD) for q in (-1, 1)]; s.gable(-.03, .012, .018, .01, .0036, .007, CLAY, TILE)
s = of("Villa"); [window(s, x, y, .0174, .0046, .0068, c='6a4a3a') for x in (-.018, -.006, .006, .018) for y in (.0025,)]; s.cyl(0, -.001, .035, .008, .0028, 'd8cfbc', STONE, 16); s.cyl(0, .0012, .035, .0068, .0018, '5f9fb4', WATER, 16); s.lathe(0, .0015, .035, [(.0016, 0), (.0009, .004), (.0034, .0062), (.0008, .0068), (.0002, .01)], 'e4dccb', STONE, 10); [s.tree(x, -.001, z, .03, 'cypress') for x, z in ((-.03, .024), (.03, .026), (-.03, -.012))]; [s.box(q * .013, -.001, .035, .006, .0034, .02, '5a7038', LEAF) for q in (-1, 1)]; flagstones(s, 0, .046, 0, .0055, 3)
s = of("Ranch"); [window(s, .0164, .003, z, yaw=pi / 2, c='6a4030') for z in (-.016, 0, .016)]; [window(s, -.0164, .003, z, yaw=-pi / 2, c='6a4030') for z in (-.016, .016)]; door(s, 0, 0, .0254, .007, .0105); s.box(-.006, .012, -.012, .005, .022, .005, '8a7a6a', STONE); [s.rod((.05, 0, -.026 + i * .0105), (.05, .006, -.026 + i * .0105), .0007, OAK, WOOD) for i in range(6)]; [s.rod((.05, y, -.026), (.05, y, .0265), .0005, OAK, WOOD) for y in (.0028, .005)]; [s.lathe(.044, .001 + .0044 * (i == 2), -.018 + .0055 * i * (i < 2) + .0028 * (i == 2), [(.0024, 0), (.0024, .0046)], 'cdb064', THATCH, 9) for i in range(3)]; s.box(.043, 0, .016, .0045, .003, .011, '7a5a3c', WOOD); s.box(.043, .0022, .016, .0034, .0012, .0098, '6f9fae', WATER); barrel(s, .0195, .022)
s = of("Kiosk"); s.box(0, .0035, .0102, .013, .0052, .0022, '3a2c22', WOOD); s.box(0, .0028, .0115, .0145, .0012, .0036, OAK, WOOD); [s.add([(x, .0105, .0092), (x + .003, .0105, .0092), (x + .003, .0082, .0158), (x, .0082, .0158)], [(0, 1, 2, 3), (3, 2, 1, 0)], c, 18, sheet=True) for x, c in zip((-.0075, -.0045, -.0015, .0015, .0045), ('c4473a', 'efe6d2') * 3)]; [crate(s, x, .0165, 0, .7, x * 90) for x in (-.007, .0065)]; [s.blob(-.004 + .004 * i, .0046, .0118, .0011, c, PLAIN, 1, 6) for i, c in enumerate(('d8763a', 'c8a83a', '9a3a34'))]
s = of("Lodge cabin"); [s.rod((-.0205, -.001 + i * .0034, z), (.0205, -.001 + i * .0034, z), .0017, mix('7a5a3c', '9a7650', i % 2), 22, n=6) for i in range(5) for z in (-.0165, .0165)]; [s.rod((-.0208, .0007 + i * .0034, -.018), (-.0208, .0007 + i * .0034, .018), .0017, mix('8a6844', '6f5034', i % 2), 22, n=6) for i in range(4)]; window(s, .0085, .0035, .0186, .0055, .005, lit='ffcf80'); s.box(-.004, -.001, .0215, .015, .0018, .0075, OAK, WOOD); [s.rod((x, 0, .0245), (x, .0125, .0245), .0008, '6f5034', 22) for x in (-.0105, .0025)]; [s.rod((-.027, .001 + .0024 * j, -.008 + .003 * i + .0015 * (j % 2)), (-.0225, .001 + .0024 * j, -.008 + .003 * i + .0015 * (j % 2)), .0013, 'a07a4e', 22, n=6) for j in range(3) for i in range(5 - j)]; s.cyl(.018, 0, .025, .003, .0038, '8a6844', 22, 9); s.rod((.018, .004, .025), (.0215, .0105, .0265), .0005, OAK, WOOD); [s.tree(x, -.002, z, .042, 'cypress', '35523a') for x, z in ((-.032, .02), (.034, -.014))]
s = of("Monument"); [s.box(q * .0165, .006, z, .006, .0045, .006, 'd3cab6', STONE) for q in (-1, 1) for z in (-.0165,)]; [s.lathe(q * .0165, .0105, -.0165, [(.0014, 0), (.001, .002), (.0028, .005), (.0006, .0055)], 'a98448', METAL, 9) for q in (-1, 1)]; [s.box(0, .022 + i * .008, .0046 - i * .0004, .0042, .0026, .0008, 'b9a57c', STONE) for i in range(5)]; s.box(0, .015, .0046, .006, .005, .001, '8a6a3a', METAL)
s = of("Spaceport"); [s.rod((-.038 + a, .004, b), (-.038 + a, .077, b), .0007, 'd05a48', METAL, n=4) for a in (-.0055, .0055) for b in (-.0055, .0055)]; [s.rod((-.0435, .008 + i * .0095, e * .0055), (-.0325, .0175 + i * .0095, e * .0055), .0004, 'd05a48', METAL, n=3) for i in range(7) for e in (-1, 1)]; [s.box(-.0295, y, 0, .011, .0012, .0032, 'c8ccca', METAL) for y in (.026, .044, .06)]; s.lathe(-.02, .034, 0, [(.00665, 0), (.0067, .0035)], '2f4a7a', METAL, 16); [s.lathe(-.02 + cos(a) * .0052, .001, sin(a) * .0052, [(.0024, 0), (.0014, .0032)], '4a4c50', METAL, 9) for a in (0, 2.1, 4.2)]; [s.dome(.012 + i * .0095, .004, .02, .0045, .0045, 'eef0ee', METAL, 14, 4) for i in range(2)]; [s.box(.05, .006 + i * .0105, .0116, .034, .0016, .0008, 'b9bdb9', METAL) for i in range(4)]; s.box(.05, .0485, -.01, .038, .003, .03, '9aa0a2', METAL); [s.rod((x, .05, -.02), (x, .062, -.02), .0005, STEEL, METAL) for x in (.04, .06)]; s.box(-.02, .0042, .022, .05, .0004, .003, 'e0b43a', PLAIN)
s = of("Recycling center"); [s.box(-.03 + i * .01, .0, .0204, .0066, .0092, .0008, '55585c' if i % 2 else '6f7478', METAL) for i in range(7)]; [s.box(x, .0205, -.004, .009, .0009, .016, '2f4a66', GLASS, yaw=0) for x in (-.02, -.008, .004, .016)]; [s.blob(-.024 + q * .016 + .003 * (j - 1), .0065, .032, .0022, c, PLAIN, .8, 6) for q, c in enumerate(('6f98b8', 'd8b45a', '7aa86a', 'c0706a')) for j in range(3)]; s.rod((.038, .002, .012), (.03, .015, .004), .0016, 'd0a23a', METAL); s.cyl(.04, -.002, .0, .0055, .024, 'c9ccc6', METAL, 14); s.dome(.04, .022, .0, .0055, .003, 'b0b4ae', METAL, 14, 4)
s = of("Silo"); [s.lathe(0, -.012 + i * .0062, 0, [(.0097, 0), (.0099, .0006), (.0097, .0012)], '9da19e', METAL, 14) for i in range(8)]; [s.rod((.0085, .001 + i * .003, .0042), (.0085, .001 + i * .003, .0062), .0003, GREY, METAL, n=3) for i in range(12)]; [s.rod((.0085, 0, z), (.0085, .038, z), .0003, GREY, METAL, n=3) for z in (.0042, .0062)]
s = of("Hydro dam"); [s.box(-.034 + i * .0136, .0195, -.0005, .0012, .0032, .0012, 'e8e4da', METAL) for i in range(6)]
if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles")
    if '--list' in sys.argv: print({s.name: s.tris() for s in S})
    bake([s for s in S if not hasattr(s, 'pale')], 12); bake([s for s in S if hasattr(s, 'pale')], 12, deep=.34)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/works.glb"), S)
