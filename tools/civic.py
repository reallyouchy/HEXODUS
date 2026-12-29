"""Town buildings told apart by the work done in them, and homes that bear a close look. Run: python tools/civic.py. Writes art/civic.glb.
These take the place of the plainer models of the same name in works.glb. Floors lie at height zero and fronts face +z."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from math import sin, cos, pi, tau
L = []
def new(name, seed=None): s = Shape(name, seed or len(L) + 311); L.append(s); return s
OAK, BARK, PALE = '6e5238', '4b3626', '9a7a54'
STN, STN2, DARKST, SOOT = 'c4b796', 'a89b80', '7f7668', '4a423d'
CLAY, SLATE, STRAW, DARK = 'a8573c', '868e96', 'c0a25c', '2a211c'
WHITE, BRICK, COPPER, STEEL = 'e6e0d0', '9c5b45', '6d9288', '8a9298'

# Parts ---------------------------------------------------------------------------------------
def ground(s, w, d, c=STN2, code=STONE):
    """The trodden or paved ground a building stands on: ragged, rounded, and running out below the soil, never a slab."""
    # Bare yards are left to the land, which is worn brown around every building in its own color.
    if code == EARTH: s.box(0, -.03, 0, w * .6, .0285, d * .6, DARKST, STONE); return
    r = s.rng; n = 26; v = []; f = []; k = .8 if code == EARTH else .86; ph = r.uniform(0, tau)
    for i in range(n):
        a = tau * i / n; sq = (abs(sin(a)) ** 5 + abs(cos(a)) ** 5) ** -.2; wob = 1 + .06 * sin(3 * a + ph) + .04 * sin(5 * a - ph) + r.uniform(-.045, .045)
        x, z = sin(a) * w / 2 * sq * wob, cos(a) * d / 2 * sq * wob; v += [(x * k, .0004, z * k), (x, -.0022, z), (x * 1.06, -.012, z * 1.06), (x * 1.06, -.03, z * 1.06)]
    f.append(tuple(4 * i for i in range(n)))
    for q in range(3):
        for i in range(n): j = (i + 1) % n; f.append((4 * i + q, 4 * i + q + 1, 4 * j + q + 1, 4 * j + q))
    s.add(v, f, c, code)
    # Footings under the walls, for ground that falls away.
    s.box(0, -.03, 0, w * .6, .03, d * .6, DARKST, STONE)
def ring(s, y, r0, r1, h, col, n=28):
    for i in range(n):
        a, b = tau * i / n, tau * (i + 1) / n; q = [(sin(a) * r0, cos(a) * r0), (sin(b) * r0, cos(b) * r0), (sin(b) * r1, cos(b) * r1), (sin(a) * r1, cos(a) * r1)]; m = (a + b) / 2
        t = [(x, y + h, z) for x, z in q]; u = [(x, y, z) for x, z in q]
        s.sheet(t, [(0, 1, 2, 3)], col, STONE, (0, 1, 0)); s.sheet([u[2], u[3], t[3], t[2]], [(0, 1, 2, 3)], col, STONE, (sin(m), 0, cos(m))); s.sheet([u[0], u[1], t[1], t[0]], [(0, 1, 2, 3)], col, STONE, (-sin(m), 0, -cos(m)))
def window(s, x, y, z, w=.0045, h=.006, yaw=0, frame=PALE, shut=None):
    with s.push(x, y, z, yaw):
        s.box(0, 0, 0, w, h, .0009, '33464f', GLASS); s.box(0, -.0009, .0004, w + .0018, .0009, .002, frame, WOOD); s.box(0, h, .0003, w + .0014, .0008, .0014, frame, WOOD)
        if shut:
            for q in (-1, 1): s.box(q * (w * .5 + .0013), 0, .0005, .0021, h, .0008, shut, WOOD)
def door(s, x, y, z, w=.0055, h=.0095, yaw=0, c=OAK, frame=None):
    with s.push(x, y, z, yaw):
        s.box(0, 0, 0, w, h, .001, c, WOOD); s.box(0, h, .0003, w + .003, .0014, .0022, frame or BARK, WOOD if not frame else STONE)
        for q in (-1, 1): s.box(q * (w / 2 + .0007), 0, .0003, .0012, h, .0018, frame or BARK, WOOD if not frame else STONE)
        s.box(0, -.0012, .0022, w + .003, .0014, .004, STN2, STONE)
def gate(s, x, y, z, w, h, yaw=0, c=OAK):
    with s.push(x, y, z, yaw):
        for q in (-1, 1): s.box(q * w * .25, 0, 0, w * .47, h, .0012, c, WOOD); s.rod((q * w * .06, .001, .001), (q * w * .44, h - .001, .001), .0005, BARK, WOOD, n=3)
        s.box(0, h, .0004, w + .003, .0018, .002, BARK, WOOD)
def smoke_hole(s, x, y, z, h, r=.0032, c='8b6a58'):
    s.box(x, y, z, r * 1.3, h, r * 1.3, c, STONE); s.box(x, y + h, z, r * 1.8, .0012, r * 1.8, c, STONE); s.box(x, y + h + .0012, z, r * .8, .0004, r * .8, '1c1614', PLAIN)
def roof(s, x, y, z, w, h, d, c, code, yaw=0, over=.18):
    """A pitched roof with thickness: a paler board shows along the eaves and a cap runs along the ridge."""
    with s.push(x, y, z, yaw):
        s.gable(0, 0, 0, w, h, d, c, code, over=over); a = w / 2 * (1 + over); b = d / 2 * (1 + over * .7); t = h * .16
        for q in (-1, 1): s.box(q * a * .985, -t - .0009, 0, .001, .0011, b * 2, BARK, WOOD)
        s.box(0, h - .0006, 0, .0022, .0014, b * 2.01, mix(c, '3a2a22', .35), code)
def gable_end(s, x, y, z, w, h, d, c, code, yaw=0):
    with s.push(x, y, z, yaw):
        for q in (-1, 1): s.sheet([(-w / 2, 0, q * d / 2), (w / 2, 0, q * d / 2), (0, h * .94, q * d / 2)], [(0, 1, 2)], c, code, (0, 0, q))
def barrel(s, x, y, z, h=.007, c='7c5634'): s.lathe(x, y, z, [(h * .36, 0), (h * .45, h * .5), (h * .36, h)], c, WOOD, 7)
def crate(s, x, y, z, k=.006, yaw=0, c='a07c50'): s.box(x, y, z, k, k, k, c, WOOD, yaw=yaw)
def sack(s, x, y, z, r=.003, c='cdb98f'): s.blob(x, y + r * .8, z, r, c, THATCH, 1.05, 6)
def wheel(s, x, y, z, r):
    s.push(x, y, z, 0, 1, 0, pi / 2); s.lathe(0, -.0006, 0, [(r, 0), (r, .0012), (r * .8, .0012)], OAK, WOOD, 9, smooth=False); s.stack.pop()
def cart(s, x, y, z, yaw=0, load=True):
    with s.push(x, y, z, yaw):
        s.box(0, .0042, 0, .0085, .0008, .014, OAK, WOOD)
        for q in (-1, 1): s.box(q * .0042, .005, 0, .0006, .0024, .014, PALE, WOOD); wheel(s, q * .0055, .0038, -.001, .0038); s.rod((q * .0025, .0045, .007), (q * .002, .0015, .016), .0005, OAK, WOOD, n=3)
        if load: [sack(s, a, .005, b, .0026) for a, b in ((-.002, -.004), (.0022, -.003), (0, .0015), (-.0015, .0045))]
def logs(s, x, y, z, yaw=0, n=3, r=.0019, long=.013):
    with s.push(x, y, z, yaw):
        for i in range(n):
            for j in range(n - i): s.rod((-long / 2, r + i * r * 1.72, (j - (n - i - 1) / 2) * r * 2), (long / 2, r + i * r * 1.72, (j - (n - i - 1) / 2) * r * 2), r, '7a5b3a', WOOD, n=6)
def coal(s, x, y, z, k=.012): s.rock(x, y, z, k, k * .5, k * .85, '2b2826', EARTH, 7)
def portico(s, x, y, z, w, d, h, n, col, r=.0019, ped=True, roofc=CLAY):
    with s.push(x, y, z):
        for i in range(n): s.column(-w / 2 + r * 1.6 + (w - r * 3.2) * i / (n - 1), 0, d / 2 - r * 1.6, r, h, col, 8)
        s.box(0, h, 0, w, .0042, d, col, STONE); s.box(0, h + .0042, 0, w * 1.04, .001, d * 1.03, mix(col, 'ffffff', .3), STONE)
        if ped: s.gable(0, h + .0062, 0, w, w * .2, d, roofc, TILE, over=.04); gable_end(s, 0, h + .005, d * .02, w * .96, w * .19, d, mix(col, 'b0603c', .2), STONE)
def steps(s, x, y, z, w, n=3, rise=.0022, run=.003, c=STN):
    for i in range(n): s.box(x, y - .02, z - i * run, w - i * .001, .02 + (i + 1) * rise, run * 1.05 if i < n - 1 else run * 1.5, c if i % 2 else mix(c, 'ffffff', .15), STONE)
def statue(s, x, y, z, h, c='b9b09a'): s.box(x, y, z, h * .5, h * .35, h * .5, STN, STONE); s.person(x, y + h * .35, z, h, c)

# Food, craft and trade -------------------------------------------------------------------------
s = new("Granary"); ground(s, .088, .06, 'b3a27c', EARTH)
# The store stands off the ground on capped stones, so that neither damp nor rats get in.
for x in (-.034, -.018, -.002):
    for z in (-.017, .007): s.cyl(x, 0, z, .0021, .0075, STN2, STONE, 6, .0015); s.lathe(x, .0075, z, [(.0034, 0), (.003, .0012), (.001, .0018)], STN, STONE, 7)
s.box(-.018, .009, -.005, .042, .0018, .032, OAK, WOOD); s.box(-.018, .0108, -.005, .038, .016, .028, 'b8935f', WOOD)
for x in (-.036, -.027, -.018, -.009, 0): s.box(x, .0108, .0092, .0012, .016, .0008, BARK, WOOD)
gable_end(s, -.018, .0268, -.005, .028, .013, .038, 'b8935f', WOOD, pi / 2); roof(s, -.018, .0268, -.005, .028, .0135, .038, STRAW, THATCH, pi / 2, .24); gate(s, -.018, .011, .0098, .009, .011)
s.add([(-.0225, .0104, .011), (-.0135, .0104, .011), (-.0135, 0, .0285), (-.0225, 0, .0285)], [(0, 1, 2, 3), (3, 2, 1, 0)], PALE, WOOD, sheet=True)
for x, z, k in ((.024, -.013, 1), (.026, .0135, .8)):
    for i in range(5): a = tau * i / 5; s.cyl(x + sin(a) * .0095 * k, 0, z + cos(a) * .0095 * k, .0016, .0045, STN2, STONE, 5)
    s.lathe(x, .0045, z, [(.0125 * k, 0), (.0132 * k, .003), (.0128 * k, .021 * k), (.0128 * k, .021 * k)], 'd2bb90', PLASTER, 14); s.lathe(x, .0045 + .02 * k, z, [(.0172 * k, 0), (.0165 * k, .0018), (.006 * k, .0125 * k), (.0008, .017 * k)], STRAW, THATCH, 14); door(s, x, .012, z + .0129 * k, .004, .006); s.rod((x - .001, 0, z + .0175 * k), (x - .001, .0125, z + .0133 * k), .0004, PALE, WOOD, n=3); s.rod((x + .001, 0, z + .0175 * k), (x + .001, .0125, z + .0133 * k), .0004, PALE, WOOD, n=3)
cart(s, .003, .0008, .022, 2.4); [sack(s, x, .001, z) for x, z in ((-.03, .0225), (-.0335, .0215), (-.031, .026))]
s = new("Forge"); ground(s, .068, .056, '6f665a', EARTH)
# Blackened masonry on three sides, open to the yard, the fire at the back under its stack.
s.box(-.008, 0, -.0195, .044, .018, .004, SOOT, STONE); s.box(-.028, 0, -.006, .004, .018, .03, SOOT, STONE); s.box(.012, 0, -.006, .004, .018, .03, '5a5049', STONE)
for x in (-.027, -.008, .011): s.rod((x, 0, .009), (x, .018, .009), .0011, BARK, WOOD, n=5)
s.box(-.008, .017, .009, .042, .0016, .002, BARK, WOOD); gable_end(s, -.008, .018, -.0055, .031, .012, .042, SOOT, STONE, pi / 2); roof(s, -.008, .018, -.0055, .031, .0125, .042, '94705f', TILE, pi / 2, .16)
s.box(-.017, 0, -.013, .013, .007, .01, '5d4f48', STONE); s.box(-.017, .007, -.012, .009, .0012, .006, 'ff7a26', GLOW); s.box(-.017, .0082, -.0165, .0125, .009, .006, SOOT, STONE, top=.7)
s.box(-.017, 0, -.0225, .0095, .036, .008, '6b5a50', STONE, top=.82); s.box(-.017, .036, -.0225, .0088, .002, .0076, STN2, STONE); s.box(-.017, .038, -.0225, .005, .0005, .0042, 'c2481e', GLOW)
s.cyl(-.004, 0, .002, .0026, .0052, OAK, WOOD, 7); s.box(-.004, .0052, .002, .0032, .0026, .0065, '3a3d42', METAL, top=1.25); s.box(-.004, .0068, .0062, .0016, .001, .003, '3a3d42', METAL, top=.4)
s.box(.0055, 0, .002, .006, .0045, .003, PALE, WOOD); s.box(.0055, .0042, .002, .005, .0004, .0022, '4f7f8a', WATER); [s.rod((.0098, .005 + i * .003, -.012 + i * .005), (.0098, .0135, -.012 + i * .005), .0004, STEEL, METAL, n=3) for i in range(4)]
coal(s, .025, .0004, -.014, .018); logs(s, .025, .0008, .007, pi / 2, 4, .0017, .016); barrel(s, .0205, .0008, .021); wheel(s, .0168, .0045, .013, .0042); [s.box(-.026 + i * .006, .0008, .0205, .0045, .0012, .0075, '55585c', METAL, yaw=.2 * i) for i in range(3)]
s = new("Workshop"); ground(s, .068, .072, '93866f', EARTH)
s.box(-.005, 0, -.008, .044, .02, .044, 'a97a5c', STONE); gable_end(s, -.005, .02, -.008, .044, .016, .044, 'b48a64', WOOD); roof(s, -.005, .02, -.008, .044, .0165, .044, '6f4a3c', TILE); gate(s, -.009, 0, .0146, .015, .014); [window(s, x, .009, .0143, .0055, .006) for x in (.0085,)]; [window(s, .0174, .009, z, .006, .006, pi / 2) for z in (-.022, -.008, .006)]; window(s, -.005, .025, .0143, .006, .005)
s.box(-.018, .02, -.02, .0062, .03, .0062, '86543f', STONE); s.box(-.018, .05, -.02, .0074, .0014, .0074, STN2, STONE)
for x in (.021, .033):
    for z in (-.024, .004): s.rod((x, 0, z), (x, .0125 if x < .03 else .0095, z), .0009, BARK, WOOD, n=4)
s.add([(.018, .0135, -.028), (.036, .009, -.028), (.036, .009, .009), (.018, .0135, .009)], [(0, 1, 2, 3), (3, 2, 1, 0)], PALE, WOOD, sheet=True); logs(s, .027, .0005, -.014, pi / 2, 3, .002, .02)
s.box(-.018, .0045, .027, .015, .0014, .005, PALE, WOOD); [s.rod((-.018 + a * .006, 0, .027 + b * .0017), (-.018 + a * .006, .005, .027 + b * .0017), .0006, OAK, WOOD, n=3) for a in (-1, 1) for b in (-1, 1)]; wheel(s, .0035, .006, .026, .0055); crate(s, .013, .0008, .026); crate(s, .02, .0008, .024, .0075, .4); s.rod((.0115, 0, .02), (.0115, .02, .02), .0008, OAK, WOOD); s.rod((.0115, .02, .02), (.0115, .0225, .032), .0007, OAK, WOOD); s.rod((.0115, .0225, .032), (.0115, .009, .032), .0002, DARK, PLAIN, n=3)
s = new("Barracks"); ground(s, .088, .08, 'b39c74', EARTH)
s.box(-.002, 0, -.025, .074, .017, .02, 'b9a27a', STONE); gable_end(s, -.002, .017, -.025, .02, .01, .074, 'b9a27a', STONE, pi / 2); roof(s, -.002, .017, -.025, .02, .0105, .074, CLAY, TILE, pi / 2, .2)
[window(s, -.034 + i * .0128, .0085, -.0146, .004, .0045, 0, PALE, '7a2f28') for i in range(6) if i != 3]; door(s, .0045, 0, -.0146, .0065, .0105)
for x in (-.037, .037): s.box(x, -.02, 0, .006, .026, .062, STN2, STONE); [s.box(x, .006, z, .006, .0028, .004, STN2, STONE) for z in (-.02, -.008, .004, .016, .028)]
for x in (-.0265, .0265): s.box(x, -.02, .032, .024, .026, .005, STN2, STONE); [s.box(x + i * .0075, .006, .032, .004, .0028, .005, STN2, STONE) for i in (-1, 0, 1)]
for x in (-.0125, .0125): s.box(x, -.02, .032, .007, .037, .008, STN, STONE); s.box(x, .017, .032, .0082, .0018, .0092, STN2, STONE)
s.box(0, .0135, .032, .019, .004, .005, STN, STONE); s.rod((.0125, .018, .032), (.0125, .035, .032), .0005, OAK, WOOD); s.box(.0175, .0285, .032, .0095, .006, .0005, 'b23a2c', PLAIN)
for x in (-.024, -.016, -.008): s.rod((x, 0, .012), (x, .0105, .012), .0008, OAK, WOOD); s.rod((x - .003, .0075, .012), (x + .003, .0075, .012), .0007, OAK, WOOD); s.blob(x, .0112, .012, .0017, STRAW, THATCH, 1, 6); s.box(x, .0035, .0122, .0036, .005, .0018, STRAW, THATCH)
for x in (.012, .024): s.rod((x, 0, .004), (x, .008, .006), .0006, OAK, WOOD); s.lathe(x, .0055, .0065, [(.0002, 0), (.0002, .0001)], WHITE); s.push(x, .0075, .0066, 0, 1, pi / 2); [s.lathe(0, .0004 * i, 0, [(r, 0), (.0001, .0003)], c, THATCH, 10) for i, (r, c) in enumerate(((.0045, 'd9cba6'), (.003, 'b23a2c'), (.0013, 'e8d27a')))]; s.stack.pop()
s.rod((.02, .0045, -.0125), (.032, .0045, -.0125), .0006, OAK, WOOD); [s.rod((.021 + i * .0025, 0, -.0118), (.021 + i * .0025, .0145, -.0135), .0004, PALE, WOOD, n=3) for i in range(5)]
s = new("Stable"); ground(s, .08, .072, '9d8a5c', EARTH)
s.box(0, 0, -.022, .068, .013, .022, '9a7450', WOOD); gable_end(s, 0, .013, -.022, .022, .013, .068, '9a7450', WOOD, pi / 2); roof(s, 0, .013, -.022, .022, .0135, .068, STRAW, THATCH, pi / 2, .3)
for i in range(5): x = -.0265 + i * .0132; s.box(x, 0, -.0107, .009, .0098, .0006, DARK, PLAIN); s.box(x, 0, -.0101, .009, .0052, .0008, PALE, WOOD); s.box(x + .0066, 0, -.0102, .0014, .013, .0014, BARK, WOOD)
def horse(s, x, z, yaw, c):
    with s.push(x, 0, z, yaw):
        s.loft([(0, .0078, -.0045), (0, .008, 0), (0, .0082, .0045), (0, .0118, .0072)], [.0021, .0024, .0023, .0012], c, FUR, 6); s.loft([(0, .0122, .0068), (0, .0112, .0102)], [.0012, .0007], c, FUR, 5); [s.rod((a * .0012, .0075, b), (a * .0013, 0, b), .0006, mix(c, DARK, .4), FUR, n=4) for a in (-1, 1) for b in (-.004, .004)]; s.rod((0, .0085, -.0062), (0, .0042, -.0075), .0006, DARK, FUR, n=3)
horse(s, -.012, .012, .7, '6b4128'); horse(s, .013, .018, -1.9, '8d6b48')
for i in range(7):
    x = -.036 + i * .012; s.rod((x, -.01, .034), (x, .0068, .034), .0007, OAK, WOOD, n=4)
    if i < 6: [s.rod((x, y, .034), (x + .012, y, .034), .0005, PALE, WOOD, n=3) for y in (.003, .006)] if i != 3 else None
for q in (-1, 1): [s.rod((q * .036, -.01, z), (q * .036, .0068, z), .0007, OAK, WOOD, n=4) for z in (-.008, .006, .02)]; [s.rod((q * .036, y, -.01), (q * .036, y, .034), .0005, PALE, WOOD, n=3) for y in (.003, .006)]
s.box(.026, 0, .004, .012, .0035, .004, PALE, WOOD); s.box(.026, .0032, .004, .011, .0004, .003, '5f8a90', WATER); s.lathe(-.027, 0, .024, [(.005, 0), (.0055, .004), (.0004, .0095)], STRAW, THATCH, 9)
s = new("Market"); r = s.rng; ground(s, .092, .08, 'c0b194')
# A stone hall for the scales and the cloth, open below, with stalls in the square before it.
for i in range(5):
    for z in (-.031, -.015): s.box(-.03 + i * .015, 0, z, .003, .0095, .003, STN, STONE)
s.box(0, .0095, -.023, .066, .0105, .02, 'd3bd92', PLASTER); gable_end(s, 0, .02, -.023, .02, .012, .066, 'd3bd92', PLASTER, pi / 2); roof(s, 0, .02, -.023, .02, .0125, .066, CLAY, TILE, pi / 2, .2); [window(s, -.0255 + i * .0128, .0125, -.0127, .004, .0048, 0, PALE, '56705c') for i in range(5)]
s.box(0, .028, -.023, .007, .012, .007, 'd3bd92', PLASTER); s.hip(0, .04, -.023, .007, .008, .007, CLAY, TILE, ridge=0); s.rod((0, .046, -.023), (0, .052, -.023), .0004, 'd9b25a', METAL)
for i in range(6):
    x, z = (i % 3 - 1) * .029, (i // 3) * .021 + .004; c = ['c9503c', 'e2b64c', '4f8a86', 'd98746', '7a8a4a', 'b8577a'][i]
    for a in (-1, 1): s.rod((x + a * .0095, 0, z + .0065), (x + a * .0095, .0095, z + .0065), .0005, OAK, WOOD, n=3); s.rod((x + a * .0095, 0, z - .0065), (x + a * .0095, .0135, z - .0065), .0005, OAK, WOOD, n=3)
    for q in range(5): xx = x - .0112 + q * .00448; s.add([(xx, .0138, z - .0085), (xx + .00448, .0138, z - .0085), (xx + .00448, .0092, z + .0095), (xx, .0092, z + .0095)], [(0, 1, 2, 3), (3, 2, 1, 0)], c if q % 2 else 'eadfc4', PLAIN, sheet=True)
    s.box(x, 0, z + .001, .017, .0045, .007, PALE, WOOD); [s.blob(x - .0065 + q * .0026, .0053, z + r.uniform(-.001, .003), .0014, r.choice(['d2552e', 'e0b23a', '7a9a3a', 'a5522f']), PLAIN, n=5) for q in range(6)]
[barrel(s, .04, .001, z, .006) for z in (-.012, -.0055)]; [crate(s, -.04, .001, z, .0055, z * 40) for z in (-.01, .012)]; sack(s, -.0405, .001, .019); [s.person(x, .001, z, .0095, c, z * 90) for x, z, c in ((-.015, .0145, '7a5230'), (.0145, .0155, '3f5f78'), (.0025, .035, '8a3a34'), (-.028, .035, '6a6a3a'))]
s = new("Watermill"); s.box(0, -.04, 0, .034, .061, .04, 'b9ab8d', STONE); s.box(0, .021, 0, .034, .007, .04, 'd6c6a0', PLASTER); [s.box(x, .021, .0203, .0014, .007, .001, BARK, WOOD) for x in (-.016, -.008, 0, .008, .016)]; gable_end(s, 0, .028, 0, .034, .016, .04, 'd6c6a0', PLASTER); roof(s, 0, .028, 0, .034, .0165, .04, CLAY, TILE); door(s, .005, 0, .0205); window(s, -.008, .006, .0203); window(s, 0, .031, .0203, .005, .006); [window(s, .0173, .008, z, .005, .006, pi / 2) for z in (-.009, .009)]; smoke_hole(s, .009, .034, -.012, .014)
s.push(-.0245, .001, 0, 0, 1, 0, pi / 2); s.cyl(0, -.006, 0, .0016, .014, OAK, WOOD, 6); s.stack.pop()
for q in (-.0285, -.0215):
    for i in range(12): a, b = tau * i / 12, tau * (i + 1) / 12; s.rod((q, .001 + .019 * cos(a), .019 * sin(a)), (q, .001 + .019 * cos(b), .019 * sin(b)), .0009, OAK, WOOD, n=4); s.rod((q, .001, 0), (q, .001 + .019 * cos(a), .019 * sin(a)), .0005, PALE, WOOD, n=3) if i % 2 else None
for i in range(12): a = tau * i / 12; s.box(-.025, .001 + .0175 * cos(a) - .0004, .0175 * sin(a), .0078, .0009, .0055, PALE, WOOD)
s.box(-.025, .0215, -.026, .0065, .0014, .03, OAK, WOOD); s.box(-.025, .0226, -.026, .004, .0008, .03, '5f9aa4', WATER); s.rod((-.025, -.03, -.038), (-.025, .022, -.038), .0011, BARK, WOOD); [sack(s, .012 + i * .004, 0, .025) for i in range(3)]
s = new("Weir")   # a sill of rough stones across a river: one unit wide along x, water falls toward +z
for i in range(17):
    for j in range(3): s.rock(-.5 + i / 16 + .012 * ((i * 7 + j * 3) % 5 - 2), -.022, -.008 + j * .011, .075, (.027, .023, .018)[j] + .003 * ((i * 5 + j) % 3), .016, ('8f8a7e', '7d786d', 'a09a8c')[(i + j) % 3], ROCK, 7, .18, detail=0)
s = new("Harbor"); 
# Dry stone quay behind, timber pier before it over the water, a crane at the corner where ships lie.
s.box(-.012, -.05, -.034, .076, .052, .034, 'a99f8a', STONE); s.box(-.012, .0008, -.0165, .078, .0022, .003, STN, STONE)
s.box(-.026, .002, -.036, .036, .0165, .021, 'a57052', STONE); gable_end(s, -.026, .0185, -.036, .021, .0125, .036, 'a57052', STONE, pi / 2); roof(s, -.026, .0185, -.036, .021, .013, .036, SLATE, TILE, pi / 2, .16); gate(s, -.031, .002, -.0252, .0105, .0105); window(s, -.018, .008, -.0252); window(s, -.026, .02, -.0252, .0045, .005); s.rod((-.031, .024, -.026), (-.031, .0245, -.0185), .0006, OAK, WOOD); s.rod((-.031, .0243, -.019), (-.031, .0165, -.019), .0002, DARK, PLAIN, n=3); crate(s, -.031, .0125, -.019, .004)
s.box(.006, .0015, .032, .014, .0022, .1, '8f7050', WOOD); s.box(.032, .0015, .062, .044, .0022, .012, '8f7050', WOOD); [s.rod((x, -.055, z), (x, .0085 if i % 2 else .0055, z), .0015, BARK, WOOD, n=6) for i, (x, z) in enumerate([(x, z) for z in (-.008, .014, .036, .058, .08) for x in (-.0015, .0135)] + [(.034, .0555), (.034, .0685), (.053, .0555), (.053, .0685)])]; [s.rod((-.0015, -.03, z), (.0135, -.004, z), .0007, BARK, WOOD, n=4) for z in (.014, .036, .058)]
s.cyl(.02, .002, -.026, .0032, .003, OAK, WOOD, 8); s.rod((.02, .003, -.026), (.02, .024, -.026), .0014, OAK, WOOD, n=6); s.rod((.02, .021, -.026), (.032, .034, -.012), .001, OAK, WOOD); s.rod((.02, .012, -.026), (.028, .0295, -.0165), .0007, OAK, WOOD); s.rod((.032, .034, -.012), (.032, .013, -.012), .0002, DARK, PLAIN, n=3); s.box(.032, .0085, -.012, .006, .0045, .006, 'a07c50', WOOD); wheel(s, .0165, .0085, -.026, .0045)
[barrel(s, .0075, .002, z, .0062) for z in (-.043, -.0365)]; [crate(s, x, .002, z, .006, y) for x, z, y in ((-.003, -.042, .2), (-.0035, -.0345, 0), (.014, -.041, .5))]; crate(s, -.0035, .008, -.0385, .005, .6); [crate(s, .04 + i * .0058, .0037, .063, .0046, .3 * i) for i in range(3)]; barrel(s, .0095, .0037, .076, .0055); [s.lathe(x, .0037, z, [(.0009, 0), (.0007, .0024), (.0011, .0028)], '33363a', METAL, 6) for x, z in ((.0005, .025), (.0005, .05), (.0118, .072), (.05, .058))]
s.rod((-.046, .002, -.021), (-.046, .017, -.021), .0007, OAK, WOOD); s.box(-.046, .0165, -.021, .003, .004, .003, 'ffd08a', GLOW)

# Learning, worship, law ---------------------------------------------------------------------------
s = new("Library"); ground(s, .08, .082, 'cfc2a4'); W = 'e2d5b8'
s.box(0, .001, -.012, .062, .024, .046, W, STONE); s.box(0, .025, -.012, .066, .002, .05, 'efe6cf', STONE); s.hip(0, .027, -.012, .05, .008, .035, CLAY, TILE, ridge=.7); s.box(0, .027, -.012, .02, .0095, .016, W, STONE); [s.box(0, .0295, -.012 + q * .0082, .015, .005, .0006, '3a4c55', GLASS) for q in (-1, 1)]; s.hip(0, .0365, -.012, .02, .006, .016, CLAY, TILE)
steps(s, 0, 0, .037, .04, 3); s.box(0, 0, .0205, .042, .0066, .021, 'd8cbae', STONE); portico(s, 0, .0066, .0205, .042, .02, .0165, 6, W, .0014); door(s, 0, .0066, .0118, .008, .013, 0, OAK, W)
for q in (-1, 1): [window(s, q * .0313, .0085, -.027 + i * .0095, .0035, .0115, q * pi / 2, 'efe6cf') for i in range(4)]; statue(s, q * .029, .001, .03, .011); [s.box(q * (.0245 if i else .031), .003, .0114, .0016, .02, .0014, 'efe6cf', STONE) for i in range(2)]; window(s, q * .0275, .0085, .0114, .0035, .0115, 0, 'efe6cf')
s = new("Temple"); ground(s, .074, .096, 'cfc2a4')
s.temple(0, .001, -.008, .048, .07, .05, 'ded1b4', 'a8613f', 6, 9, 4, cella='c9a884'); steps(s, 0, .001, .04, .022, 4, .0021); s.box(0, .001, .0405 + .0025, .013, .0055, .0075, 'c9bda0', STONE) if False else None
s.box(-.027, .001, .037, .0085, .0062, .0065, 'd6caad', STONE); s.box(-.027, .0072, .037, .0098, .0012, .0078, 'e8dfc8', STONE); s.lathe(-.027, .0084, .037, [(.0022, 0), (.0028, .0014), (.0003, .0065)], 'ffab4a', GLOW, 7)
for z in (-.033, -.008, .017): s.tree(.0325, .001, z, .021, 'cypress'); s.tree(-.0325, .001, z, .021, 'cypress')
[s.lathe(x, .036 + .0078, .0302, [(.0007, 0), (.0012, .0014), (.0002, .003)], 'd9b25a', METAL, 5) for x in (-.0235, .0235)]; s.lathe(0, .0525, .0302, [(.0008, 0), (.0016, .0016), (.0002, .0042)], 'd9b25a', METAL, 5)
s = new("Bank"); ground(s, .07, .066, 'c4bdad'); W = 'd9d2c2'
# Closed walls, small barred windows and one heavy door.
s.box(0, .001, -.006, .056, .03, .044, W, STONE); s.box(0, .001, -.006, .059, .0065, .047, 'b0a896', STONE); s.box(0, .031, -.006, .061, .0028, .049, 'ebe5d8', STONE); [s.box(-.027 + i * .009, .0338, z, .0024, .003, .0024, 'ebe5d8', STONE) for i in range(7) for z in (-.0285, .0165)]; s.box(0, .0338, -.006, .036, .004, .026, COPPER, METAL, top=.8); s.dome(0, .0378, -.006, .0105, .0075, COPPER, METAL, 14, 5)
steps(s, 0, .001, .03, .026, 3); s.box(0, 0, .0185, .03, .0076, .009, 'c9c1b0', STONE); portico(s, 0, .0076, .0195, .032, .011, .0195, 4, W, .0019, True, COPPER); door(s, 0, .0076, .0163, .0085, .0145, 0, '4a3a2a', 'ebe5d8')
for x in (-.0215, .0215): window(s, x, .012, .0163, .0048, .0095, 0, 'ebe5d8'); [s.rod((x + q * .0014, .012, .0171), (x + q * .0014, .0215, .0171), .0002, '2d3033', METAL, n=3) for q in (-1, 0, 1)]; s.lathe(x, .001, .0245, [(.0018, 0), (.0012, .002), (.001, .009), (.0018, .0095)], '3a3d40', METAL, 6); s.blob(x, .012, .0245, .0017, 'ffe2a8', GLOW, 1, 6)
for q in (-1, 1): [window(s, q * .0284, .012, -.02 + i * .0135, .0045, .009, q * pi / 2, 'ebe5d8') for i in range(3)]
s = new("Courthouse"); ground(s, .084, .078, 'cfc6b2'); W = 'e4ddcb'
s.box(0, .001, -.014, .072, .025, .034, W, STONE); s.box(0, .026, -.014, .075, .0022, .037, 'f2ecdf', STONE); s.hip(0, .0282, -.014, .07, .006, .032, '8d8a84', TILE); [window(s, x, y, .0034, .0042, .0062, 0, 'f2ecdf') for x in (-.0315, -.0235, .0235, .0315) for y in (.0045, .0155)]; [window(s, q * .0363, y, z, .0042, .0062, q * pi / 2, 'f2ecdf') for q in (-1, 1) for y in (.0045, .0155) for z in (-.024, -.014, -.004)]
steps(s, 0, .001, .038, .034, 5, .0018, .0032); s.box(0, 0, .0125, .036, .0098, .02, 'd6cdb9', STONE); portico(s, 0, .0098, .012, .036, .018, .0175, 6, W, .0013, True, '8d8a84'); door(s, 0, .0098, .0038, .007, .0125, 0, OAK, W)
s.lathe(0, .029, -.014, [(.0125, 0), (.0125, .003), (.0105, .003), (.0105, .0125), (.012, .0135)], W, STONE, 16); [s.column(sin(tau * i / 8) * .0112, .032, -.014 + cos(tau * i / 8) * .0112, .0008, .0095, 'f2ecdf', 5) for i in range(8)]; s.dome(0, .0425, -.014, .0112, .0118, COPPER, METAL, 16, 6); s.lathe(0, .0538, -.014, [(.0022, 0), (.002, .0035), (.0003, .0075)], 'd9b25a', METAL, 7); s.rod((0, .06, -.014), (0, .069, -.014), .0004, 'd9b25a', METAL)
for q in (-1, 1): s.box(q * .023, .001, .029, .007, .007, .009, W, STONE); s.blob(q * .023, .011, .03, .0028, 'b8ae98', STONE, 1.1, 7); s.loft([(q * .023, .0095, .025), (q * .023, .0098, .03)], [.0026, .0028], 'b8ae98', STONE, 7)
s = new("Museum"); ground(s, .096, .07, 'd2c9b6'); W = 'ddd6c6'
s.box(0, .001, -.012, .088, .022, .034, W, STONE); s.box(0, .023, -.012, .091, .0022, .037, 'eee8da', STONE); s.box(0, .0252, -.012, .06, .003, .018, '9fc0cc', GLASS, top=.7); [s.box(q * .033, .001, -.007, .022, .0285, .044, W, STONE) for q in (-1, 1)]; [s.hip(q * .033, .0295, -.007, .023, .0055, .045, COPPER, METAL) for q in (-1, 1)]
for i in range(8): x = -.0195 + i * .00557; s.column(x, .0055, .0095, .0012, .0165, 'eee8da', 7)
s.box(0, 0, .0095, .044, .0055, .009, 'cfc6b4', STONE); s.box(0, .022, .0085, .044, .0035, .009, 'eee8da', STONE); steps(s, 0, .001, .0245, .034, 3, .0018); door(s, 0, .0055, .0057, .0065, .0125, 0, OAK, 'eee8da'); [window(s, q * .033 + x, y, .0153, .0045, .007, 0, 'eee8da') for q in (-1, 1) for x in (-.006, .006) for y in (.005, .017)]
[s.box(q * .013, .012, .0147, .0052, .009, .0004, c, PLAIN) for q, c in ((-1, '8a2f3a'), (1, '2f5a7a'))]; s.lathe(0, .001, .031, [(.007, 0), (.007, .0016), (.006, .0016)], 'cfc6b4', STONE, 12); s.lathe(0, .0022, .031, [(.006, 0), (.0002, .0001)], '6fa9b4', WATER, 12); [s.lathe(q * .03, .001, .026, [(.0015, 0), (.0024, .0028), (.0016, .0042)], '9a6a48', STONE, 7) for q in (-1, 1)]; [s.tree(q * .042, .001, .027, .013) for q in (-1, 1)]
s = new("School"); ground(s, .082, .058, 'a59a7c', EARTH)
s.box(0, .0, -.008, .068, .0165, .026, 'b4674e', STONE); s.box(0, 0, -.008, .0695, .003, .0275, STN2, STONE); gable_end(s, 0, .0165, -.008, .026, .0125, .068, 'b4674e', STONE, pi / 2); roof(s, 0, .0165, -.008, .026, .013, .068, SLATE, TILE, pi / 2, .14); s.box(0, 0, .0075, .014, .0165, .007, 'b4674e', STONE); gable_end(s, 0, .0165, .0065, .014, .0085, .0095, 'b4674e', STONE); roof(s, 0, .0165, .003, .014, .009, .016, SLATE, TILE); door(s, 0, .001, .0113, .0065, .0105, 0, '37564a', WHITE)
[window(s, x, .0052, .0053, .0055, .0085, 0, WHITE) for x in (-.029, -.0205, -.012, .012, .0205, .029)]; s.box(0, .024, -.008, .0085, .0115, .0085, WHITE, WOOD); s.box(0, .0285, -.008, .0055, .0048, .0092, DARK, PLAIN); s.lathe(0, .0292, -.0035, [(.0014, 0), (.0008, .0024)], 'd9a640', METAL, 7); s.hip(0, .0355, -.008, .0085, .0095, .0085, SLATE, TILE, ridge=0)
[s.rod((-.036 + i * .012, 0, .0265), (-.036 + i * .012, .0055, .0265), .0005, WHITE, WOOD, n=3) for i in range(7) if i != 3]; [s.rod((-.036, y, .0265), (-.006, y, .0265), .0004, WHITE, WOOD, n=3) for y in (.002, .0045)]; [s.rod((.006, y, .0265), (.036, y, .0265), .0004, WHITE, WOOD, n=3) for y in (.002, .0045)]; s.tree(-.026, 0, .018, .02); [s.person(x, 0, z, .0068, c) for x, z, c in ((.014, .0165, 'a83a34'), (.018, .02, '3a5f8a'), (.023, .0165, 'c99a34'))]
s = new("University"); ground(s, .094, .076, '8f9a5a', EARTH); W = 'c5a27c'
s.box(0, 0, -.027, .086, .024, .018, W, STONE); [s.box(q * .035, 0, .002, .016, .02, .046, W, STONE) for q in (-1, 1)]; [gable_end(s, q * .035, .02, .002, .016, .0105, .046, W, STONE) for q in (-1, 1)]; [roof(s, q * .035, .02, .002, .016, .011, .046, SLATE, TILE, 0, .12) for q in (-1, 1)]; gable_end(s, 0, .024, -.027, .018, .0115, .086, W, STONE, pi / 2); roof(s, 0, .024, -.027, .018, .012, .086, SLATE, TILE, pi / 2, .12)
[window(s, x, y, -.0177, .0036, .0065, 0, 'e2cda6') for x in (-.0215, -.0145, .0145, .0215) for y in (.004, .0145)]; [window(s, q * .0267, y, -.01 + i * .0095, .0036, .006, -q * pi / 2, 'e2cda6') for q in (-1, 1) for y in (.004, .012) for i in range(4)]; [window(s, q * .035, .005, .0253, .0055, .011, 0, 'e2cda6') for q in (-1, 1)]
s.box(0, 0, -.021, .016, .042, .016, 'd2b592', STONE); s.arch(0, 0, -.0125, .012, .015, .002, 'e2cda6', STONE); s.box(0, 0, -.0135, .007, .011, .001, OAK, WOOD); s.push(0, .0345, -.0127, 0, 1, pi / 2); s.lathe(0, 0, 0, [(.0038, 0), (.0038, .0005), (.0001, .0006)], 'f4edd8', GLOW, 12); s.stack.pop(); s.box(0, .042, -.021, .0175, .0018, .0175, 'e2cda6', STONE); [s.box(a * .0076, .0438, -.021 + b * .0076, .002, .0065, .002, 'e2cda6', STONE, top=.2) for a in (-1, 1) for b in (-1, 1)]; s.lathe(0, .0438, -.021, [(.0078, 0), (.0062, .003), (.0002, .02)], '4f7d74', METAL, 8)
s.box(0, .0003, .005, .042, .001, .003, 'd9cba9', EARTH); s.box(0, .0003, .008, .003, .001, .04, 'd9cba9', EARTH); [s.tree(x, .001, z, .019) for x, z in ((-.014, .016), (.014, .017), (-.014, -.004), (.014, -.004))]; statue(s, 0, .001, .006, .009, '8a7a5a')
s = new("Observatory"); ground(s, .058, .05, 'b7ae9c'); W = 'ded6c4'
s.box(0, .001, 0, .046, .015, .034, W, STONE); s.box(0, .016, 0, .048, .0016, .036, 'f0eadc', STONE); [window(s, x, .006, .0173, .004, .0065, 0, 'f0eadc') for x in (-.0175, -.0105, .0105, .0175)]; door(s, 0, .001, .0175, .0055, .0105, 0, OAK, 'f0eadc'); s.cyl(0, .0176, 0, .0155, .0085, W, STONE, 18); [s.box(sin(tau * i / 12) * .0157, .019, cos(tau * i / 12) * .0157, .0016, .006, .0016, 'f0eadc', STONE, yaw=tau * i / 12) for i in range(12)]; s.lathe(0, .0261, 0, [(.0168, 0), (.0168, .0014), (.0155, .0014)], 'a9b0b2', METAL, 20); s.dome(0, .0275, 0, .0156, .0155, 'cfd6d8', METAL, 20, 7)
[s.box(q * .0035, .029, .0095, .0012, .0142, .0085, 'b4bcc0', METAL) for q in (-1, 1)]; s.box(0, .0285, .0098, .0055, .0135, .0075, '20272c', PLAIN); s.rod((0, .0325, .004), (0, .0445, .0205), .0021, '4a4f55', METAL, .0025, 8); s.rod((0, .0445, .0205), (0, .046, .0226), .0028, 'd9b25a', METAL, n=8); [s.rod((q * .0225, .0176, -.0165 + i * .011), (q * .0225, .0205, -.0165 + i * .011), .0004, '4a4f55', METAL, n=3) for q in (-1, 1) for i in range(4)]; [s.rod((q * .0225, .0205, -.0165), (q * .0225, .0205, .0165), .0004, '4a4f55', METAL, n=3) for q in (-1, 1)]

# Gathering places -----------------------------------------------------------------------------------
def tiers(s, a0, a1, r0, r1, n, rise, m, c, base=-.02):
    """Rows of seats from the inner circle out, each a full block, so the bowl is solid from every side."""
    for q in range(n):
        ri = r0 + (r1 - r0) * q / n; ro = r0 + (r1 - r0) * (q + 1) / n; y = rise * (q + 1); v = []; f = []
        for i in range(m + 1): a = a0 + (a1 - a0) * i / m; v += [(sin(a) * ri, base, cos(a) * ri), (sin(a) * ri, y, cos(a) * ri), (sin(a) * ro, y, cos(a) * ro), (sin(a) * ro, base, cos(a) * ro)]
        for i in range(m):
            b, d = 4 * i, 4 * i + 4; am = a0 + (a1 - a0) * (i + .5) / m; cc = mix(c, '9c8f76', .3 * (q % 2))
            s.sheet([v[b], v[d], v[d + 1], v[b + 1]], [(0, 1, 2, 3)], cc, STONE, (-sin(am), 0, -cos(am))); s.sheet([v[b + 1], v[d + 1], v[d + 2], v[b + 2]], [(0, 1, 2, 3)], cc, STONE, (0, 1, 0))
            if q == n - 1: s.sheet([v[b + 2], v[d + 2], v[d + 3], v[b + 3]], [(0, 1, 2, 3)], cc, STONE, (sin(am), 0, cos(am)))
        if abs(a1 - a0) < 6.2:
            for i, nn in ((0, -1), (m, 1)): b = 4 * i; a = a0 if i == 0 else a1; s.sheet([v[b], v[b + 1], v[b + 2], v[b + 3]], [(0, 1, 2, 3)], c, STONE, (nn * cos(a), 0, -nn * sin(a)))
s = new("Theater"); ground(s, .096, .08, 'c3b490')
with s.push(0, 0, .004): tiers(s, pi / 2 + .12, 3 * pi / 2 - .12, .014, .043, 8, .0032, 16, 'd6c8a8'); s.lathe(0, .001, 0, [(.0135, 0), (.0002, .0002)], 'e0d3b4', STONE, 16); s.lathe(0, .001, 0, [(.0028, 0), (.0024, .0032), (.003, .0036)], 'c9bda0', STONE, 8)
# The stage and its painted front, with doors for the players.
s.box(0, .001, .024, .062, .0048, .011, 'b89a70', WOOD); s.box(0, .001, .033, .068, .02, .008, 'd2c4a4', STONE); s.box(0, .021, .033, .071, .0018, .0105, 'eadfc4', STONE); s.gable(0, .0236, .033, .0105, .0055, .068, CLAY, TILE, yaw=pi / 2); [s.column(-.03 + q * .0086, .0058, .0275, .001, .0152, 'eee4cc', 6) for q in range(8)]; [s.box(x, .0058, .0288, w, h, .0006, '5a2f26', WOOD) for x, w, h in ((-.0215, .0045, .009), (0, .0065, .0115), (.0215, .0045, .009))]; [s.box(x, .0075, .0287, .0045, .008, .0005, c, PLAIN) for x, c in ((-.0108, 'b8463a'), (.0108, '3f6f86'))]
for q in (-1, 1): s.box(q * .0385, .001, .027, .009, .014, .02, 'd2c4a4', STONE); s.hip(q * .0385, .015, .027, .009, .004, .02, CLAY, TILE)
s = new("Amphitheater"); ground(s, .1, .092, 'b8a47c', EARTH); s.push(0, 0, 0); s.stack[-1] = s.stack[-1] @ np.diag([1.08, 1, .9, 1])
tiers(s, 0, tau, .019, .043, 6, .0042, 28, 'd0c09c'); s.lathe(0, .001, 0, [(.0188, 0), (.0002, .0002)], 'd8bd86', EARTH, 24)
for i in range(28):
    a = tau * (i + .5) / 28
    for y, h in ((0, .012), (.0125, .0115)): s.box(sin(a) * .0435, y, cos(a) * .0435, .0052, h - .0015, .0016, '3a2c22', PLAIN, yaw=a, top=.8); s.box(sin(a + pi / 28) * .0441, y, cos(a + pi / 28) * .0441, .0017, h, .0024, 'e0d2b0', STONE, yaw=a + pi / 28)
for y in (.0118, .0242): ring(s, y, .0432, .0456, .0013, 'e6dabb')
for i in range(14): a = tau * i / 14; s.rod((sin(a) * .0435, .025, cos(a) * .0435), (sin(a) * .0435, .032, cos(a) * .0435), .0004, OAK, WOOD, n=3)
[s.person(sin(a) * .009, .0012, cos(a) * .009, .008, c, a) for a, c in ((.4, '8a3a34'), (2.6, '3f5f78'))]; s.stack.pop()
s = new("Bathhouse"); ground(s, .082, .076, 'd0c2a2'); W = 'dccaa6'
s.box(0, .001, -.014, .07, .0175, .034, W, STONE); s.box(0, .0185, -.014, .072, .0018, .036, 'efe3c8', STONE)
for x, r0 in ((-.021, .0125), (.0045, .0155)): s.cyl(x, .0203, -.014, r0, .0035, W, STONE, 16); s.dome(x, .0238, -.014, r0 * .97, r0 * .72, 'b5654a', TILE, 16, 5); s.lathe(x, .0238 + r0 * .7, -.014, [(.002, 0), (.002, .0016), (.0003, .003)], 'efe3c8', STONE, 7)
s.box(.026, .0203, -.014, .011, .0045, .024, 'b5654a', TILE, top=.7); smoke_hole(s, .0305, .0185, -.027, .018, .0038); logs(s, .037, .001, -.012, pi / 2, 3, .0014, .012); [window(s, -.0305 + i * .0102, .0085, .0033, .004, .0055, 0, 'efe3c8') for i in range(7) if i != 3]; door(s, 0, .001, .0035, .006, .011, 0, OAK, 'efe3c8')
s.box(0, .001, .0195, .056, .0012, .024, 'e4d8bc', STONE); s.box(0, .0014, .02, .042, .0012, .015, '6fb6be', WATER); [s.box(0, .001, .02 + q * .0085, .046, .0026, .002, 'efe3c8', STONE) for q in (-1, 1)]; [s.box(q * .022, .001, .02, .002, .0026, .018, 'efe3c8', STONE) for q in (-1, 1)]; [s.column(-.0305 + i * .0102, .001, .0335, .0011, .0105, 'efe3c8', 6) for i in range(7)]; [s.column(q * .0305, .001, z, .0011, .0105, 'efe3c8', 6) for q in (-1, 1) for z in (.008, .0165, .025)]; s.box(0, .0115, .0335, .066, .002, .0032, 'efe3c8', STONE); [s.box(q * .0305, .0115, .02, .0032, .002, .03, 'efe3c8', STONE) for q in (-1, 1)]; [s.person(x, y, z, .0072, 'b98a68') for x, y, z in ((-.009, -.001, .02), (.012, -.001, .022), (.026, .002, .012))]

# Industry and the modern town ---------------------------------------------------------------------------
def stack(s, x, z, h, r=.0045, c=BRICK, y=0): s.lathe(x, y, z, [(r * 1.25, 0), (r * 1.2, .006), (r, .007), (r * .72, h), (r * .82, h + .0005), (r * .82, h + .002), (r * .6, h + .002)], c, STONE, 12)
s = new("Factory"); ground(s, .104, .082, '8c8576', EARTH); W = 'a86a52'
s.box(0, 0, -.004, .084, .019, .046, W, STONE); s.box(0, 0, -.004, .0855, .0026, .0475, STN2, STONE)
for i in range(4):
    x = -.042 + i * .021; s.add([(x, .019, -.027), (x + .021, .019, -.027), (x + .021, .019, .019), (x, .019, .019), (x, .03, -.027), (x, .03, .019)], [(4, 5, 2, 1), (0, 4, 1), (3, 2, 5)], '6e777c', METAL); s.sheet([(x, .019, -.027), (x, .019, .019), (x, .03, .019), (x, .03, -.027)], [(0, 1, 2, 3)], '8fb0bc', GLASS, (-1, 0, 0)); s.box(x, .0296, -.004, .0012, .0012, .047, '4a5054', METAL)
    s.box(x + .0005, 0, .0193, .0016, .019, .0012, mix(W, '4a2a20', .3), STONE); window(s, x + .0105, .0055, .0193, .0115, .0095, 0, STN2) if i != 2 else gate(s, x + .0105, 0, .0194, .0125, .0135, 0, '4a5a52')
stack(s, -.03, -.0335, .078, .0046); stack(s, -.014, -.0335, .068, .0042); s.box(.012, 0, -.0335, .022, .012, .012, '7d6a5e', STONE); s.rod((.012, .012, -.0335), (.012, .021, -.0265), .0014, STEEL, METAL)
s.cyl(.0395, 0, -.0335, .0062, .0145, '8a949a', METAL, 12); s.lathe(.0395, .0145, -.0335, [(.0064, 0), (.0004, .0032)], '727c82', METAL, 12); coal(s, .03, 0, .031, .016); [crate(s, -.034 + i * .0072, 0, .0295, .006, .2 * i) for i in range(3)]; s.box(-.0085, .0002, .0325, .05, .0006, .0008, '4a4d50', METAL); s.box(-.0085, .0002, .0365, .05, .0006, .0008, '4a4d50', METAL); s.box(-.002, .0018, .0345, .0135, .005, .0058, '5a4438', WOOD); [wheel(s, -.002 + a * .0045, .0016, .0345 + b * .0028, .0016) for a in (-1, 1) for b in (-1, 1)]; coal(s, -.002, .0062, .0345, .0095)
s = new("Foundry"); ground(s, .1, .074, '6b6258', EARTH)
s.box(.006, 0, -.004, .058, .021, .042, '7d5a4c', STONE); gable_end(s, .006, .021, -.004, .042, .013, .058, '7d5a4c', STONE, pi / 2); s.gable(.006, .021, -.004, .042, .0135, .058, '55585a', METAL, yaw=pi / 2, over=.1); s.box(.006, .032, -.004, .046, .0055, .009, '4a4d50', METAL); s.gable(.006, .0375, -.004, .009, .004, .048, '55585a', METAL, yaw=pi / 2)
s.box(.006, 0, .0172, .018, .0145, .001, 'ff8a34', GLOW); [s.box(.006 + q * .0105, 0, .0176, .0022, .017, .0022, SOOT, STONE) for q in (-1, 1)]; s.box(.006, .0145, .0176, .023, .0024, .0022, SOOT, STONE); [window(s, x, .007, .0172, .0055, .0075, 0, STN2) for x in (-.015, .0265)]
# The blast furnace with its hoist and hot stoves.
s.lathe(-.0365, 0, -.004, [(.0125, 0), (.0118, .01), (.0132, .022), (.0095, .042), (.0065, .05), (.0065, .056)], '6b5a52', STONE, 14); [s.lathe(-.0365, y, -.004, [(r, 0), (r, .0014)], '4a4d50', METAL, 14) for y, r in ((.01, .0124), (.0215, .0138), (.0335, .0116), (.044, .0094))]; s.box(-.0365, 0, .0083, .0052, .005, .0012, 'ff6a1c', GLOW); s.box(-.0365, .0002, .0165, .0022, .0006, .016, 'ff8a34', GLOW); s.rod((-.0365, .056, -.004), (.0, .064, -.03), .0014, '4a4d50', METAL, n=6); s.add([(-.0385, 0, -.034), (-.0345, 0, -.034), (-.0345, .055, -.009), (-.0385, .055, -.009)], [(0, 1, 2, 3), (3, 2, 1, 0)], '5c6266', METAL, sheet=True)
for x in (.0, .0125): s.cyl(x, 0, -.0315, .0046, .036, '7a7f82', METAL, 10); s.dome(x, .036, -.0315, .0046, .004, '6a7074', METAL, 10, 3)
stack(s, .029, -.0315, .072, .0042, '6b5a52'); coal(s, .04, 0, .022, .017); [s.box(-.018 + i * .005, 0, .0265, .0035, .002, .011, '4c4f54', METAL) for i in range(4)]
s = new("Hospital"); ground(s, .092, .07, 'c9c8be')
s.box(0, 0, -.006, .028, .05, .034, WHITE, FACADE); [s.box(q * .029, 0, -.008, .032, .034, .024, WHITE, FACADE) for q in (-1, 1)]; s.box(0, .05, -.006, .0295, .0016, .0355, 'b9bdbb', PLASTER); [s.box(q * .029, .034, -.008, .033, .0016, .0255, 'b9bdbb', PLASTER) for q in (-1, 1)]
s.box(0, .042, .0115, .003, .0075, .0008, 'c8302c'); s.box(0, .0443, .0115, .0075, .003, .0008, 'c8302c'); s.box(0, .0085, .0195, .026, .0014, .019, 'dfe3e2', PLASTER); [s.rod((x, 0, .027), (x, .0085, .027), .0006, STEEL, METAL) for x in (-.0115, .0115)]; s.box(0, 0, .0113, .014, .008, .0008, '9fc8d4', GLASS); s.box(-.006, .0012, .0225, .0062, .0052, .0115, 'f2f2ee', METAL); s.box(-.006, .0046, .0283, .0056, .002, .0006, '3a4c55', GLASS); s.box(-.0092, .003, .0215, .0002, .002, .003, 'c8302c'); s.box(-.006, .0064, .025, .004, .0008, .0012, '4aa0ff', GLOW)
s.lathe(0, .0516, -.006, [(.0105, 0), (.0105, .0006), (.0001, .0008)], '55595b', PLASTER, 18); s.box(-.0022, .0525, -.006, .0011, .0002, .0065, WHITE); s.box(.0022, .0525, -.006, .0011, .0002, .0065, WHITE); s.box(0, .0525, -.006, .0045, .0002, .0011, WHITE); [s.box(q * .03 + a, .0356, -.012, .006, .0035, .005, 'aab0b0', METAL) for q in (-1, 1) for a in (-.006, .005)]; [s.tree(q * x, 0, .022, .014) for q in (-1, 1) for x in (.024, .036)]
s = new("Stock exchange"); ground(s, .066, .07, 'cdc6b8'); W = 'd6d0c4'
s.box(0, 0, -.008, .052, .03, .038, W, FACADE); s.box(0, .03, -.008, .055, .002, .041, 'ebe6db', STONE); s.box(0, .032, -.01, .034, .046, .026, '8a98a0', GLASS); s.box(0, .078, -.01, .026, .012, .02, '8a98a0', GLASS); s.box(0, .09, -.01, .028, .0014, .022, 'c9ced0', METAL); s.rod((0, .091, -.01), (0, .108, -.01), .0006, STEEL, METAL)
s.box(0, 0, .0175, .046, .006, .015, 'c9c1b0', STONE); steps(s, 0, 0, .0325, .036, 3, .002); portico(s, 0, .006, .017, .046, .013, .02, 6, W, .0018, True, '8d8a84'); s.box(0, .0225, .0122, .03, .0025, .0006, 'ffb03a', GLOW); door(s, 0, .006, .0113, .0075, .0125, 0, '4a3a2a', 'ebe6db')
s.box(.0265, 0, .03, .0055, .004, .0075, STN, STONE); s.loft([(.0265, .0075, .0268), (.0265, .008, .03), (.0265, .0078, .033)], [.0018, .0022, .0021], '7a5a34', METAL, 7); s.blob(.0265, .0082, .0355, .0014, '7a5a34', METAL, 1, 6); [s.rod((.0265 + a * .0012, .0065, b), (.0265 + a * .0012, .004, b), .0005, '7a5a34', METAL, n=4) for a in (-1, 1) for b in (.0275, .0325)]
s = new("Barn"); ground(s, .058, .064, '9d8a5c', EARTH); s.box(0, 0, 0, .036, .018, .046, 'a4402f', WOOD); v = [(-.018, 0), (-.0145, .009), (0, .015), (.0145, .009), (.018, 0)]
for q in (-1, 1): s.sheet([(x, .018 + y, q * .023) for x, y in v], [(0, 1, 2), (0, 2, 4), (2, 3, 4)], 'a4402f', WOOD, (0, 0, q))
for i in range(4):
    (xa, ya), (xb, yb) = v[i], v[i + 1]; k = 1.09; nn = (yb - ya) * 1., -(xb - xa) * 1.
    s.sheet([(xa * k, .0186 + ya, -.0255), (xb * k, .0186 + yb, -.0255), (xb * k, .0186 + yb, .0255), (xa * k, .0186 + ya, .0255)], [(0, 1, 2, 3)], '8a7f78', TILE, (-1 if i < 2 else 1, 1, 0)); s.sheet([(xa * k, .018 + ya, -.0255), (xb * k, .018 + yb, -.0255), (xb * k, .018 + yb, .0255), (xa * k, .018 + ya, .0255)], [(0, 1, 2, 3)], BARK, WOOD, (1 if i < 2 else -1, -1, 0))
s.box(0, 0, .0234, .0145, .0135, .0008, '7d2c20', WOOD); [s.rod((-.007, .0005, .0242), (.007, .013, .0242), .0006, WHITE, WOOD, n=3), s.rod((.007, .0005, .0242), (-.007, .013, .0242), .0006, WHITE, WOOD, n=3)]; [s.box(x, 0, .0236, .001, .0142, .001, WHITE, WOOD) for x in (-.0075, 0, .0075)]; s.box(0, .0135, .0236, .016, .001, .001, WHITE, WOOD); s.box(0, .0205, .0236, .0055, .0055, .0008, STRAW, THATCH); s.rod((0, .031, .02), (0, .0312, .0295), .0006, OAK, WOOD)
[window(s, q * .0183, .0065, z, .004, .005, q * pi / 2, WHITE) for q in (-1, 1) for z in (-.013, 0, .013)]; s.box(0, .032, -.006, .0055, .0055, .0055, WHITE, WOOD); s.hip(0, .0375, -.006, .0055, .004, .0055, '8a7f78', TILE, ridge=0); [s.cyl(x, 0, z, .0028, .0042, STRAW, THATCH, 8) for x, z in ((-.024, .02), (-.024, .0265), (.0235, .0265))]; [s.rod((.0225, .004, .008), (.0265, 0, .014), .0004, OAK, WOOD, n=3)]

# Homes ------------------------------------------------------------------------------------------------
def cottage(name, wall, rf, code, rc, w, d, h, rh, frame=False, annex=False, shut='5a6f5c', two=False):
    s = new(name); s.box(0, -.02, 0, w * 1.03, .0225, d * 1.02, STN2, STONE); s.box(0, .0025, 0, w, h - .0025, d, wall, code)
    if frame:
        for q in (-1, 1):
            for x in (-.49, -.18, .18, .49): s.box(x * w, .0025, q * d / 2, .0014, h - .0025, .0014, BARK, WOOD)
            for z in (-.49, 0, .49): s.box(q * w / 2, .0025, z * d, .0014, h - .0025, .0014, BARK, WOOD)
            s.box(0, h - .0012, q * d / 2, w, .0014, .0015, BARK, WOOD); s.rod((-w * .48, h * .3, q * (d / 2 + .0002)), (-w * .2, h * .92, q * (d / 2 + .0002)), .0005, BARK, WOOD, n=3)
        gable_end(s, 0, h, 0, w, rh, d, wall, code); [s.rod((0, h, q * (d / 2 + .0003)), (0, h + rh * .85, q * (d / 2 + .0003)), .0006, BARK, WOOD, n=3) for q in (-1, 1)]
    else: gable_end(s, 0, h, 0, w, rh, d, wall, code)
    roof(s, 0, h, 0, w, rh, d, rf, rc, 0, .2); door(s, w * .02, .001, d / 2 + .0006, .0052, .009); window(s, -w * .32, .0052, d / 2 + .0004, .0036, .0044, 0, PALE, shut); window(s, 0, h + rh * .28, d / 2 + .0004, .0032, .0036)
    for q in (-1, 1): [window(s, q * (w / 2 + .0004), .0052, z * d, .0038, .0044, q * pi / 2, PALE, shut) for z in (-.26, .26)]
    smoke_hole(s, w * .2, h, -d * .24, rh * 1.25)
    if annex: s.box(w * .72, -.02, -d * .1, w * .52, h * .72 + .02, d * .52, wall, code); s.add([(w * .5, h * 1.02, -d * .4), (w * 1.05, h * .66, -d * .4), (w * 1.05, h * .66, d * .2), (w * .5, h * 1.02, d * .2)], [(0, 1, 2, 3), (3, 2, 1, 0)], rf, rc, sheet=True); gate(s, w * .73, 0, d * .165, .007, h * .55); logs(s, w * .85, 0, d * .3, 0, 2, .0014, .009)
    else: barrel(s, w * .4, .0005, d / 2 + .0035, .0048)
cottage("House_wood_0", 'dccfb2', 'a5583c', PLASTER, TILE, .03, .038, .0145, .0145, True); cottage("House_wood_1", 'd6c39c', '8f4f3a', PLASTER, TILE, .028, .042, .0185, .0165, True, shut='7a4038'); cottage("House_wood_2", 'c2b8a4', '66686a', STONE, TILE, .032, .034, .0145, .015, False, True, '4f6274')
def adobe(name, c, k=1, up=False, dome=False, vine=False):
    s = new(name); w = .034 * k; d = .03 * k; h = .015; s.box(0, -.02, 0, w * 1.02, .0215, d * 1.02, mix(c, '7a5a3c', .35), EARTH); s.box(0, 0, 0, w, h, d, c, PLASTER, top=.965); s.box(0, h - .0006, 0, w * .86, .0005, d * .84, mix(c, '7a5a3c', .3), EARTH)
    for x, z, ww, dd in ((0, d / 2 - .0012, w, .0024), (0, -d / 2 + .0012, w, .0024), (w / 2 - .0012, 0, .0024, d), (-w / 2 + .0012, 0, .0024, d)): s.box(x * .965, h, z * .965, ww * .965, .0026, dd, mix(c, 'ffffff', .1), PLASTER)
    if up:
        s.box(-w * .2, h, -d * .12, w * .5, h * .8, d * .6, mix(c, 'e9d9b8', .4), PLASTER, top=.96); window(s, -w * .2, h + .004, d * .179, .0035, .0042, 0, PALE, '3f7a86'); s.box(-w * .2, h * 1.8, -d * .12, w * .5, .0016, d * .6, mix(c, 'e9d9b8', .5), PLASTER)
        for i in range(5): s.box(w * .16 + .001 + i * .0019, h, d * .25 - i * .0001, .002, .0095 - i * .0018, .0032, c, PLASTER)
    if dome: s.dome(w * .14, h, -.001, d * .33, .0105, mix(c, 'f1e7d2', .6), PLASTER, 14, 5); s.rod((w * .14, h + .0102, -.001), (w * .14, h + .013, -.001), .0004, OAK, WOOD, n=3)
    for q in range(5): s.rod((-w * .4 + q * w * .2, h * .84, d / 2 - .002), (-w * .4 + q * w * .2, h * .84, d / 2 + .0024), .0006, BARK, WOOD, n=4)
    door(s, w * .12, .0005, d / 2 * .99 + .0004, .005, .0088, 0, '3f7a86' if up else OAK); window(s, -w * .28, .006, d / 2 * .985, .0034, .004); [window(s, q * w / 2 * .985, .006, 0, .0034, .004, q * pi / 2) for q in (-1, 1)]
    a = [(-w * .02, .0125, d / 2), (w * .46, .0125, d / 2), (w * .46, .0105, d * .84), (-w * .02, .0105, d * .84)]; s.add(a, [(0, 1, 2, 3), (3, 2, 1, 0)], 'b7663c', THATCH, sheet=True); [s.rod((x, 0, d * .82), (x, .0106, d * .82), .0006, OAK, WOOD, n=4) for x in (w * .0, w * .44)]
    s.lathe(-w * .42, 0, d * .62, [(.0011, 0), (.0021, .002), (.0011, .0036), (.0014, .0041)], 'a5623c', PLASTER, 7); s.lathe(-w * .3, 0, d * .66, [(.0009, 0), (.0016, .0015), (.0009, .0028)], 'b5764a', PLASTER, 7)
    if vine: s.rod((w * .3, h + .0004, d * .2), (w * .3, h + .008, d * .2), .0004, OAK, WOOD, n=3); s.rod((-w * .35, h + .0004, d * .2), (-w * .35, h + .008, d * .2), .0004, OAK, WOOD, n=3); s.rod((w * .3, h + .0075, d * .2), (-w * .35, h + .0075, d * .2), .0002, PALE, PLAIN, n=3); [s.box(-w * .2 + i * .0055, h + .0042, d * .2, .004, .0034, .0003, q, PLAIN) for i, q in enumerate(('d8d0be', '9a4a3a', '4a6a86'))]
adobe("House_dry_0", 'd9b98a', 1, True); adobe("House_dry_1", 'e3cda6', 1.08, False, True); adobe("House_dry_2", 'cfa474', .97, True, False, True)
def stilt(name, c, rf, w, d, k=1, tile=False):
    s = new(name); h = .011
    for x in (-1, 1):
        for z in (-1, 0, 1): s.rod((x * w * .46, -.03, z * d * .46), (x * w * .46, h, z * d * .46), .001, BARK, WOOD, n=5)
        s.rod((x * w * .46, .001, -d * .46), (x * w * .46, h - .001, 0), .0005, BARK, WOOD, n=3)
    s.box(0, h, 0, w * 1.16, .0014, d * 1.2, OAK, WOOD); s.box(0, h + .0014, -d * .05, w * .9, .011 * k, d * .78, c, WOOD); y = h + .0014
    for x in (-.45, 0, .45): [s.box(x * w, y, -d * .05 + q * d * .39, .0012, .011 * k, .0012, BARK, WOOD) for q in (-1, 1)]
    (s.hip(0, y + .011 * k, 0, w, .019 * k, d, rf, TILE if tile else THATCH, over=.34, ridge=.5, sweep=.3 if tile else 0)); s.box(0, y + .0298 * k, 0, .002, .0016, d * .5, mix(rf, '3a2a22', .4), TILE if tile else THATCH) if tile else None
    door(s, w * .08, y, d * .342, .005, .0085); window(s, -w * .28, y + .004, d * .3415, .0036, .004, 0, PALE); [window(s, q * w * .4505, y + .004, -d * .05, .0045, .004, q * pi / 2, PALE) for q in (-1, 1)]
    for x in (-.55, -.28, .32, .55): s.rod((x * w, y, d * .575), (x * w, y + .0045, d * .575), .0004, PALE, WOOD, n=3)
    s.rod((-.55 * w, y + .0045, d * .575), (-.28 * w, y + .0045, d * .575), .0004, PALE, WOOD, n=3); s.rod((.32 * w, y + .0045, d * .575), (.55 * w, y + .0045, d * .575), .0004, PALE, WOOD, n=3)
    for i in range(5): s.box(w * .02, h - .0024 * (i + 1), d * .62 + i * .0022, .0085, .0008, .0022, OAK, WOOD)
    [s.rod((w * .02 + q * .0043, h, d * .6), (w * .02 + q * .0043, -.004, d * .6 + .013), .0005, BARK, WOOD, n=3) for q in (-1, 1)]; sack(s, -w * .3, 0, 0, .0024); logs(s, w * .1, 0, -d * .2, 0, 2, .0014, .01)
stilt("House_wet_0", '9a6b42', '8c4f36', .03, .038, 1.1, True); stilt("House_wet_1", 'b48a5a', '7d5238', .034, .034, 1, True); stilt("House_wet_2", 'a47a4c', 'a2905a', .03, .042, 1.15)
def turf(name, w, d, k=1, plank=False, c='6b5138'):
    s = new(name); h = .0115 * k; s.box(0, -.02, 0, w * 1.06, .0235, d * 1.05, '77756c', STONE); s.box(0, .0035, 0, w, h - .0035, d, c, WOOD)
    for i in range(3): [s.box(q * w / 2, .0045 + i * .0024 * k, 0, .0012, .0014, d * 1.03, mix(c, 'ffffff', .1), WOOD) for q in (-1, 1)]
    gable_end(s, 0, h, 0, w, .0165 * k, d, c, WOOD); roof(s, 0, h, 0, w, .017 * k, d, '66733f' if not plank else '55565a', THATCH if not plank else TILE, 0, .3); door(s, 0, .002, d / 2 + .0006, .0055, .0092, 0, '7a2f28' if plank else OAK); [window(s, x * w, .006, d / 2 + .0004, .003, .0036, 0, 'e0d8c4') for x in (-.32, .32)]; window(s, 0, h + .004, d / 2 + .0004, .003, .0034, 0, 'e0d8c4'); [window(s, q * (w / 2 + .0006), .0058, z * d, .0034, .0036, q * pi / 2, 'e0d8c4') for q in (-1, 1) for z in (-.2, .2)]; smoke_hole(s, 0, h + .012 * k, -d * .22, .0095, .0034, '77756c'); logs(s, w * .5 + .0035, 0, d * .12, pi / 2, 3, .0013, .011)
    if plank: [s.rod((q * w * .06, h + .0165 * k, d * .605), (-q * w * .1, h + .0225 * k, d * .605), .0006, OAK, WOOD, n=3) for q in (-1, 1)]
turf("House_cold_0", .028, .04, 1.15, True, '8a4a38'); turf("House_cold_1", .03, .034, 1.25, True, 'a8813f'); turf("House_cold_2", .028, .042, 1.05)
if __name__ == "__main__":
    bake(L, 18, reach=.05, deep=.55)
    print(len(L), "models", sum(s.tris() for s in L), "triangles", {s.name: s.tris() for s in L})
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/civic.glb"), L)
