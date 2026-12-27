"""The look of a settlement in each of the fifteen ages. Run: python tools/ages.py [Name part]. Writes art/ages.glb.

Every age has homes of its own for the heart, the streets and the edge of a town, and two landmarks. Names:
Home_<age>_<climate>_<0 heart, 1 street, 2 edge, 3 other>, and Mark_<age>_<0 middle, 1 edge>. Ages without a climate
in the name build alike everywhere. src/townscape.gd chooses and places them.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
S = []
def new(name): s = Shape(name, len(S) + 71); S.append(s); return s
OAK = '7a5a3c'; BARK = '5a4430'; STRAW = 'c2a262'; DARK = '2c2622'; WHITE = 'ecebe4'; STEEL = '8d979e'; SLATE = '5b6470'; BRICK = 'a4604a'; GREY = '9b9a93'; HIDE = 'a88460'
# wall, second wall, roof, timber or trim, stone, thatch
CLIME = {"wood": ('dccfb2', 'c9ae84', 'a2583c', '5a4030', 'a09c90', 'a98f58'), "dry": ('dcb98a', 'cfa474', 'c07a4c', '7a5236', 'cdb48c', 'c2a262'),
         "wet": ('c89c68', 'a47a4c', '8c4f36', '5c3c28', '94907c', 'a2905a'), "cold": ('9a5444', '7d5f48', '5c6068', '3f332c', '8a8a86', '6f7a48')}
def foot(s, w, d, h, c, code=STONE, x=0, z=0): s.box(x, -.014, z, w, h + .014, d, c, code)
def door(s, x, y, z, w=.0055, h=.0088, c=DARK): s.box(x, y, z, w, h, .0009, c, WOOD)
def pane(s, x, y, z, w=.0038, h=.0046, side=False): s.box(x, y, z, .0009 if side else w, h, w if side else .0009, DARK, PLAIN)
def chimney(s, x, y, z, h, c='8b6a58', w=.0036): s.box(x, y, z, w, h, w, c, STONE); s.box(x, y + h, z, w * 1.3, .0012, w * 1.3, c, STONE)
def ends(s, w, h, d, rh, c, code, x=0, z=0):
    for q in (-1, 1): s.sheet([(x - w / 2, h, z + q * d / 2), (x + w / 2, h, z + q * d / 2), (x, h + rh * .94, z + q * d / 2)], [(0, 1, 2)], c, code, (0, 0, q))
def frame(s, w, y, h, d, c, n=4, brace=True):
    """Timbers over a plastered storey."""
    for q in (-1, 1):
        for i in range(n):
            x = (i / (n - 1) - .5) * w * .97; s.box(x, y, q * d / 2, .0013, h, .0013, c, WOOD)
        for yy in (y, y + h - .0014): s.box(0, yy, q * d / 2, w, .0014, .0014, c, WOOD)
        if brace:
            for i in (0, n - 2): a = (i / (n - 1) - .5) * w * .97; b = ((i + 1) / (n - 1) - .5) * w * .97; s.rod((a, y, q * d / 2), (b, y + h, q * d / 2), .0006, c, WOOD, n=4)
        for i in range(3): z = (i / 2 - .5) * d * .97; s.box(q * w / 2, y, z, .0013, h, .0013, c, WOOD)
        for yy in (y, y + h - .0014): s.box(q * w / 2, yy, 0, .0014, .0014, d, c, WOOD)
def pots(s, x, z, c='a8623c', n=3):
    for i in range(n): s.lathe(x + s.rng.uniform(-.004, .004), 0, z + s.rng.uniform(-.004, .004), [(.0009, 0), (.0021, .002), (.0012, .0042)], c, PLAIN, 7)
def wall_ring(s, w, d, h, c, gap='z', t=.0016, code=PLASTER, x=0, z=0):
    for q in (-1, 1): s.box(x + q * w / 2, -.008, z, t, h + .008, d, c, code)
    s.box(x, -.008, z - d / 2, w, h + .008, t, c, code)
    for q in (-1, 1): s.box(x + q * w * .31, -.008, z + d / 2, w * .38, h + .008, t, c, code)

# ---------------------------------------------------------------- 0 Old Stone: hides, brush and bones
s = new("Home_0_0")  # a dome of mammoth bones under hides
s.dome(0, -.003, 0, .015, .017, '8f7350', THATCH, 9, 4, jitter=.12)
for i in range(9): a = tau * i / 9 + .2; s.loft([(cos(a) * .0165, -.003, sin(a) * .0165), (cos(a) * .0145, .009, sin(a) * .0145), (cos(a) * .006, .0175, sin(a) * .006)], [.0011, .0009, .0004], 'e4dac2', PLAIN, 5)
for i in range(8): a = tau * i / 8; s.blob(cos(a) * .0175, .0005, sin(a) * .0175, .0028, 'd8ccb0', PLAIN, .8, 6)
s.box(0, -.002, .0145, .007, .0085, .004, DARK, PLAIN)
s = new("Home_0_1")  # a tent of hides on poles
v = [(sin(tau * i / 8) * .014, -.002, cos(tau * i / 8) * .014) for i in range(8)] + [(0, .024, 0)]
s.add(v, [(i, (i + 1) % 8, 8) for i in range(8)], HIDE, THATCH, jitter=.16)
for i in range(6): a = tau * i / 6 + .3; s.rod((cos(a) * .0135, 0, sin(a) * .0135), (-cos(a) * .003, .0285, -sin(a) * .003), .0006, BARK, WOOD, n=4)
s.box(0, -.002, .0118, .006, .009, .0022, DARK, PLAIN)
s = new("Home_0_2")  # a lean-to of branches
for i in range(11): x = -.015 + .003 * i; s.rod((x, -.003, -.012), (x + s.rng.uniform(-.001, .001), .0145, .005), .0011, s.rng.choice([OAK, BARK, '8a7a4c']), WOOD, n=4)
s.sheet([(-.016, -.003, -.0122), (.016, -.003, -.0122), (.016, .0135, .0042), (-.016, .0135, .0042)], [(0, 1, 2, 3)], '7f7a45', LEAF, (0, 1, -1))
for x in (-.015, .015): s.rod((x, -.004, .006), (x, .016, .005), .0009, BARK, WOOD, n=4)
s.rod((-.017, .0145, .005), (.017, .0145, .005), .0008, BARK, WOOD, n=4)
s = new("Mark_0_0")  # a cairn with antlers
for i in range(7): s.rock(s.rng.uniform(-.006, .006), -.002 + .003 * (i > 3) + .003 * (i > 5), s.rng.uniform(-.006, .006), .009, .007, .009, '948c7c')
for q in (-1, 1):
    s.loft([(0, .012, 0), (q * .007, .019, .001), (q * .006, .027, 0)], [.0008, .0007, .0003], 'e8dec4', PLAIN, 5)
    for t in (.4, .75): s.rod((q * .007 * t * 1.3, .012 + .012 * t, 0), (q * (.007 * t + .006), .02 + .011 * t, .001), .0005, 'e8dec4', PLAIN, n=4)
s = new("Mark_0_1")  # hides drying on a rack
for x in (-.014, .014):
    for q in (-1, 1): s.rod((x, -.003, q * .004), (x, .017, 0), .0008, BARK, WOOD, n=4)
s.rod((-.016, .0168, 0), (.016, .0168, 0), .0007, BARK, WOOD, n=4)
for i, c in enumerate((HIDE, '8a6446', 'b99a74')): x = -.0092 + .0092 * i; s.box(x, .004, 0, .0074, .0122, .0008, c, THATCH, top=.92)

# ---------------------------------------------------------------- 1 Middle Stone: sunk floors, bark and reed
s = new("Home_1_0")  # a turf house over a pit
s.lathe(0, -.004, 0, [(.019, 0), (.0165, .006), (.009, .0155), (.003, .019)], '6e7440', THATCH, 12, jitter=.1); s.cyl(0, .0145, 0, .0032, .0052, BARK, WOOD, 7)
for i in range(10): a = tau * i / 10; s.rod((cos(a) * .0185, -.002, sin(a) * .0185), (cos(a) * .0035, .0195, sin(a) * .0035), .0007, OAK, WOOD, n=4)
s.box(0, -.004, .0175, .008, .0095, .009, '6b5138', WOOD); s.box(0, -.003, .0222, .005, .0075, .0008, DARK, PLAIN)
s = new("Home_1_1")  # a long reed house, round over the top
for i in range(6):
    z = -.017 + .0068 * i; s.loft([(-.0115, -.004, z), (-.0105, .008, z), (0, .0155, z), (.0105, .008, z), (.0115, -.004, z)], [.0012] * 5, 'b59a58', THATCH, 5, fine=2)
v = []; f = []
for z in (-.017, .017): v += [(-.0112, -.004, z), (-.0102, .008, z), (-.006, .0132, z), (0, .0152, z), (.006, .0132, z), (.0102, .008, z), (.0112, -.004, z)]
f = [(i, i + 1, i + 8, i + 7) for i in range(6)] + [tuple(range(7)), tuple(range(13, 6, -1))]
s.add(v, f, 'a68c50', THATCH, jitter=.08); s.box(0, -.003, .0172, .006, .009, .001, DARK, PLAIN)
s = new("Home_1_2")  # a cone of birch bark
v = [(sin(tau * i / 10) * .0125, -.003, cos(tau * i / 10) * .0125) for i in range(10)] + [(0, .027, 0)]
s.add(v, [(i, (i + 1) % 10, 10) for i in range(10)], 'cfc3a6', WOOD, jitter=.14)
for i in range(7): a = tau * i / 7; s.rod((cos(a) * .0128, -.002, sin(a) * .0128), (-cos(a) * .0026, .0315, -sin(a) * .0026), .0006, BARK, WOOD, n=4)
s.box(0, -.003, .0112, .0055, .009, .002, DARK, PLAIN)
s = new("Mark_1_0")  # a carved post
s.cyl(0, -.006, 0, .0032, .038, '8a5f3c', WOOD, 8)
for i, c in enumerate(('b5482f', 'e2c37a', '3f6d72')): s.blob(0, .008 + .0095 * i, .0008, .0044, c, WOOD, .8, 8)
for q in (-1, 1): s.box(q * .0075, .0255, 0, .011, .0034, .0014, 'b5482f', WOOD); s.rock(q * .007, -.002, .004, .006, .005, .006, '948c7c')
s = new("Mark_1_1")  # fish drying by a dugout
for x in (-.012, .012): s.rod((x, -.004, 0), (x, .015, 0), .0008, BARK, WOOD, n=4)
for y in (.0085, .014): s.rod((-.014, y, 0), (.014, y, 0), .0005, BARK, WOOD, n=4)
for i in range(9): s.box(-.0105 + .0026 * i, .0088 if i % 2 else .0034, 0, .0012, .005, .0008, 'b7a68c', PLAIN)
s.loft([(-.017, .0025, .011), (-.008, .0012, .011), (.008, .0012, .011), (.017, .0025, .011)], [(.0008, .001), (.0028, .002), (.0028, .002), (.0008, .001)], '6d4b30', WOOD, 7)

# ---------------------------------------------------------------- 2 New Stone to 9 Early Modern: one set for each climate
def longhouse(name, wall, roof, k=1.0, code=THATCH):
    s = new(name); w = .021 * k; d = .058 * k; h = .0075; s.box(0, -.014, 0, w, h + .014, d, wall, PLASTER)
    s.gable(0, h, 0, w, .0165 * k, d, roof, code, over=.34); ends(s, w, h, d, .0165 * k, wall, WOOD)
    for i in range(7): z = (i / 6 - .5) * d; [s.box(q * w / 2, -.004, z, .0014, h + .004, .0014, BARK, WOOD) for q in (-1, 1)]
    door(s, 0, 0, d / 2 + .0006, .006, .0085); s.rod((0, h + .0165 * k, -d * .56), (0, h + .0165 * k, d * .56), .001, BARK, WOOD, n=5)
def cluster(name, a, b, trim, n=5):
    """Rooms built against each other and entered from the roof."""
    s = new(name); r = s.rng
    for i in range(n):
        x, z = ((-.0115, -.008), (.0105, -.0095), (-.009, .0105), (.012, .009), (0, 0))[i]; w = r.uniform(.017, .021); d = r.uniform(.015, .019); h = r.uniform(.0085, .0165)
        s.box(x, -.014, z, w, h + .014, d, mix(a, b, r.random()), PLASTER, top=.97); s.box(x, h, z, w * .86, .0005, d * .84, mix(a, '6a4a30', .4), EARTH)
        for q in (-1, 1): s.box(x + q * w * .47, h, z, .0012, .0018, d * .95, a, PLASTER); s.box(x, h, z + q * d * .47, w * .95, .0018, .0012, a, PLASTER)
        if i < 3: s.box(x + .003, h + .0004, z, .0034, .0004, .0034, DARK, PLAIN); s.rod((x + .002, h, z + .003), (x + .004, h + .006, z - .002), .0005, trim, WOOD, n=4)
def roundhouse(name, wall, roof, r=.0135, code=PLASTER, h=.0085, rh=.0165, eave=1.34, roofcode=THATCH):
    s = new(name); s.cyl(0, -.014, 0, r, h + .014, wall, code, 14); s.lathe(0, h, 0, [(r * eave, -.0028), (r * .55, rh * .52), (.0006, rh)], roof, roofcode, 14, jitter=.08)
    s.box(0, 0, r * .98, .0056, h * .92, .0016, DARK, PLAIN)
    for q in (-1, 1): s.box(q * .0036, 0, r * 1.0, .0012, h, .0016, BARK, WOOD)
    s.lathe(0, h + rh * .94, 0, [(.0018, 0), (.0004, .0034)], BARK, WOOD, 6)
for k, (wall, wall2, roof, trim, stone, thatch) in CLIME.items():
    N = lambda age, n: "Home_%d_%s_%d" % (age, k, n)
    # 2 New Stone: long houses of the first farmers, and rooms of mud brick in the dry lands
    if k == "dry": cluster(N(2, 0), wall, wall2, trim); cluster(N(2, 1), wall2, wall, trim, 4); roundhouse(N(2, 2), wall2, thatch, .0115)
    else: longhouse(N(2, 0), wall2, thatch, 1.05); longhouse(N(2, 1), mix(wall2, OAK, .4), mix(thatch, '7a7a50', .35), .84); roundhouse(N(2, 2), wall2, thatch, .012)
    # 3 Copper: round stone houses, and a yard with a kiln
    roundhouse(N(3, 0), stone, mix(thatch, roof, .15), .0165, STONE, .0125, .0185, 1.22)
    s = new(N(3, 1)); foot(s, .026, .02, .0125, wall2, PLASTER, 0, -.008)
    if k == "dry":
        s.box(0, .0125, -.008, .0268, .0016, .0208, wall, PLASTER); s.box(-.006, .014, -.008, .0125, .0085, .013, wall, PLASTER, top=.97)
    else: s.hip(0, .0125, -.008, .026, .0125, .02, thatch, THATCH, over=.26)
    door(s, .003, 0, .0024); wall_ring(s, .032, .022, .0062, stone, code=STONE, z=.0085); s.lathe(-.008, -.002, .012, [(.0055, 0), (.0062, .004), (.0045, .0095), (.0018, .013)], 'a8623c', PLASTER, 10); s.box(-.008, 0, .0178, .003, .0034, .0012, 'e8792c', GLOW); pots(s, .008, .012)
    roundhouse(N(3, 2), wall, thatch, .0115, PLASTER, .0095, .0135, 1.3)
    # 4 Bronze: flat roofs, courts and outside stairs
    s = new(N(4, 0)); r = s.rng; foot(s, .036, .036, .0135, wall, PLASTER)
    s.box(0, .0135, 0, .0125, .0006, .0125, mix(wall, '4a3020', .55), EARTH)
    for x, z, w, d, h in ((-.012, 0, .0118, .036, .0105), (.0125, -.0115, .0105, .0128, .0165), (.0125, .0118, .0105, .0118, .006)): s.box(x, .0135, z, w, h, d, mix(wall, wall2, r.random()), PLASTER, top=.98); s.box(x, .0135 + h, z, w * 1.04, .0016, d * 1.02, mix(wall, 'f2e6cc', .5), PLASTER); s.box(x, .0149 + h, z, w * .8, .0006, d * .86, mix(wall2, '6a4a30', .4), EARTH)
    for i in range(6): s.box(.0195, -.002, .016 - .0042 * i, .004, .0045 + .0024 * i, .0042, wall2, PLASTER)
    for q in range(4): s.rod((-.013 + .0085 * q, .012, .0178), (-.013 + .0085 * q, .012, .0212), .0006, trim, WOOD, n=4)
    door(s, -.004, 0, .0184, .006, .0092); [pane(s, x, .0065, .0184, .003, .003) for x in (-.012, .006, .013)]
    s = new(N(4, 1)); foot(s, .026, .03, .0145, wall2, PLASTER, 0, -.005)  # a hall behind a porch of painted columns
    for x in (-.0105, 0, .0105): s.cyl(x, 0, .0135, .0011, .0135, '9c3a28', PLASTER, 8, .0015); s.box(x, .0128, .0135, .004, .0018, .004, '2f4f5c', PLASTER)
    s.box(0, -.014, .0105, .027, .0142, .012, stone, STONE); s.box(0, .0145, .0005, .0285, .0018, .042, trim, WOOD); s.box(0, .0163, .0005, .027, .0014, .04, wall, PLASTER); s.box(0, .0177, -.006, .012, .005, .014, wall, PLASTER); s.box(0, .0227, -.006, .0135, .0014, .0155, wall2, PLASTER); door(s, 0, 0, .0104, .007, .0105)
    s = new(N(4, 2)); foot(s, .025, .022, .0115, wall, PLASTER); s.box(0, .0115, 0, .0262, .0014, .0232, wall2, PLASTER); s.box(.004, .0129, -.003, .013, .0075, .0125, wall, PLASTER, top=.97)
    for x in (-.0105, -.001): s.rod((x, .0125, .009), (x, .0195, .009), .0005, trim, WOOD, n=4)
    s.box(-.005, .0194, .0045, .013, .0006, .011, 'b7663c' if k != "cold" else HIDE, THATCH); door(s, -.004, 0, .0114); pots(s, .009, .014)
    # The three ages of tile and timber differ at a glance: white walls under orange tile, then grey stone under slate and
    # shingle with round towers, then red brick and bright plaster under deep crimson.
    kept = (wall, wall2, roof, stone, trim)
    wall, roof = {"wood": ('f1ebdd', 'b9603c'), "dry": ('efe2c6', 'c67a4c'), "wet": ('ecdcbc', 'b2603c'), "cold": ('e6dfd2', 'b9603c')}[k]
    # 5 Iron: tiled roofs round a court, tenements and shops
    s = new(N(5, 0)); s.box(0, -.014, 0, .046, .0152, .042, stone, STONE)
    for x, z, w, d in ((0, -.0145, .046, .013), (-.0165, .004, .013, .026), (.0165, .004, .013, .026), (0, .0145, .046, .011)): s.box(x, .0012, z, w, .0128, d, wall, PLASTER)
    for x, z, w, d, yaw in ((0, -.0145, .013, .046, pi / 2), (0, .0145, .011, .046, pi / 2), (-.0165, 0, .013, .024, 0), (.0165, 0, .013, .024, 0)): s.gable(x, .014, z, w, .0058, d, roof, TILE, yaw=yaw, over=.16)
    for x in (-.0075, 0, .0075):
        for z in (-.0065, .0075): s.cyl(x, .0012, z, .0008, .0105, 'efe6d2', STONE, 7)
    s.box(0, .001, .0005, .008, .0009, .007, '4c7d84', WATER); door(s, 0, .0012, .0204, .0065, .0095, '6a2f22'); [pane(s, x, .008, .0204, .0026, .0026) for x in (-.014, .014)]
    s = new(N(5, 1)); foot(s, .034, .028, .031, mix(wall, 'c08a64', .35), FACADE); s.box(0, .0098, 0, .037, .0016, .031, stone, STONE); s.hip(0, .031, 0, .034, .0085, .028, roof, TILE, over=.16)
    for i in range(4): s.box(-.0125 + .0083 * i, 0, .0142, .0055, .0082, .0012, mix('6a2f22', '2c2622', s.rng.random()), PLAIN)
    for y in (.0165, .0245): s.box(-.004, y, .0162, .018, .0008, .0036, trim, WOOD); s.box(-.004, y, .0178, .018, .0026, .0004, trim, WOOD)
    s = new(N(5, 2)); foot(s, .026, .032, .0112, wall, PLASTER); s.gable(0, .0112, 0, .026, .0088, .032, roof, TILE, over=.2); ends(s, .026, .0112, .032, .0088, wall, PLASTER)
    for x in (-.0095, -.0032, .0032, .0095): s.cyl(x, 0, .0208, .0009, .0092, 'efe6d2', STONE, 7)
    s.add([(-.013, .0112, .016), (.013, .0112, .016), (.013, .0088, .0225), (-.013, .0088, .0225)], [(0, 1, 2, 3), (3, 2, 1, 0)], roof, TILE, sheet=True); door(s, 0, 0, .0164)
    # 6 Early Middle: timber halls with bowed roofs, thatch almost to the ground
    s = new(N(6, 0)); w, d = .025, .056; v = []; f = []; n = 9
    for i in range(n): z = (i / (n - 1) - .5) * d; b = 1 - .3 * (2 * i / (n - 1) - 1) ** 2; v += [(-w / 2 * b * 1.22, .0052, z * 1.06), (-w * .24 * b, .0178 * b + .003, z * 1.06), (0, .0245 * b + .002, z * 1.06), (w * .24 * b, .0178 * b + .003, z * 1.06), (w / 2 * b * 1.22, .0052, z * 1.06)]
    for i in range(n - 1): f += [(i * 5 + j, i * 5 + j + 1, i * 5 + j + 6, i * 5 + j + 5) for j in range(4)]
    f += [(0, 1, 2, 3, 4), tuple(range((n - 1) * 5 + 4, (n - 1) * 5 - 1, -1))]; s.add(v, f, mix(trim, thatch, .55), TILE if k != "dry" else THATCH, jitter=.09); s.box(0, -.014, 0, w * .92, .022, d * .9, mix(wall2, OAK, .5), WOOD)
    for q in (-1, 1): s.rod((q * .0085, .0165, d * .53), (-q * .0062, .0292, d * .545), .0009, trim, WOOD, n=5); s.rod((q * .0085, .0165, -d * .53), (-q * .0062, .0292, -d * .545), .0009, trim, WOOD, n=5)
    door(s, 0, 0, d * .5, .0075, .0105, '6a2f22')
    s = new(N(6, 1)); foot(s, .024, .032, .0085, wall, PLASTER); frame(s, .024, 0, .0085, .032, trim, 3); s.gable(0, .0085, 0, .024, .0205, .032, thatch, THATCH, over=.36); ends(s, .024, .0085, .032, .0205, wall, PLASTER); door(s, 0, 0, .0166); s.box(.0165, -.01, -.004, .011, .0155, .016, mix(wall2, OAK, .5), WOOD); s.gable(.0165, .0055, -.004, .011, .0072, .016, thatch, THATCH, over=.3)
    s = new(N(6, 2)); foot(s, .02, .024, .0075, stone, STONE); s.gable(0, .0075, 0, .02, .0155, .024, mix(thatch, '66733f', .5), THATCH, over=.4); ends(s, .02, .0075, .024, .0155, mix(wall2, OAK, .4), WOOD); door(s, 0, 0, .0125); [s.rod((-.012 + .004 * i, -.004, .021), (-.012 + .004 * i, .0062, .021), .0006, OAK, WOOD, n=4) for i in range(7)]; s.rod((-.013, .0045, .021), (.013, .0045, .021), .0004, OAK, WOOD, n=4)
    wall, wall2, roof, stone = {"wood": ('b9b4a6', '8f8a7e', '5d6266', '8d8a83'), "dry": ('d9bd8e', 'bf9a68', '8f7a5a', 'c4a67a'), "wet": ('a88f6c', '86704f', '4f5a3e', '8a8478'), "cold": ('8c8378', '6a5a4a', '3f454c', '7a7a78')}[k]
    # 7 High Middle: stone below and timber above, steep roofs with their gables to the street
    s = new(N(7, 0)); foot(s, .025, .034, .0115, stone, STONE); s.box(0, .0115, .0008, .0282, .0118, .0372, wall, PLASTER); frame(s, .0282, .0115, .0118, .0388, trim, 4); s.gable(0, .0233, .0008, .0282, .0228, .0372, roof, TILE, over=.16); ends(s, .0282, .0233, .0388, .0228, wall, PLASTER, 0, 0)
    door(s, .004, 0, .0174, .006, .0095, '5a2f22'); [pane(s, x, .0148, .0198) for x in (-.007, 0, .007)]; pane(s, 0, .0285, .0198); chimney(s, .0085, .031, -.008, .0165, stone)
    s = new(N(7, 1)); w = .022
    for q in (-1, 1): x = q * .0112; hh = .0205 + .0026 * (q > 0); c = [wall, wall2][q > 0]; s.box(x, -.014, 0, w, hh + .014, .033, c, PLASTER); s.box(x, 0, .0166, w * .98, .0085, .0006, stone, STONE); s.gable(x, hh, 0, w, .0185, .033, [roof, mix(roof, SLATE, .5)][q > 0], TILE, over=.08); s.sheet([(x - w / 2, hh, .0168), (x + w / 2, hh, .0168), (x, hh + .0175, .0168)], [(0, 1, 2)], c, PLASTER, (0, 0, 1)); door(s, x + .003, 0, .0174); [pane(s, x + p, .0118, .0172) for p in (-.0052, .0052)]; [s.box(x + p, .0085, .0172, .0012, hh - .0085, .001, trim, WOOD) for p in (-.0095, 0, .0095)]
    s = new(N(7, 2)); foot(s, .023, .031, .0092, wall, PLASTER); frame(s, .023, 0, .0092, .031, trim, 4); s.gable(0, .0092, 0, .023, .0165, .031, mix(roof, thatch, .5), THATCH if k != "dry" else TILE, over=.24); ends(s, .023, .0092, .031, .0165, wall, PLASTER); door(s, -.003, 0, .0162); chimney(s, 0, .021, -.009, .0105, stone); [s.rod((.017, -.003, -.012 + .005 * i), (.017, .0055, -.012 + .005 * i), .0005, OAK, WOOD, n=4) for i in range(6)]
    s = new(N(7, 3)); s.cyl(0, -.014, 0, .0105, .0485, stone, STONE, 16); s.lathe(0, .0325, 0, [(.0122, 0), (.0122, .0048)], stone, STONE, 16); s.lathe(0, .0373, 0, [(.0135, 0), (.0062, .0125), (.0004, .0255)], roof, TILE, 16)
    s.box(.0145, -.014, .001, .02, .0265, .021, wall, STONE); s.gable(.0145, .0125, .001, .02, .0145, .021, roof, TILE, yaw=pi / 2, over=.1); door(s, .0165, 0, .0118); [s.box(0, y, .0105, .0016, .0046, .0008, DARK, PLAIN) for y in (.009, .022)]
    wall, wall2, roof, stone, trim = {"wood": ('e9c77e', 'e2a08c', '8a3226', 'b4553f', '3a2a22'), "dry": ('f0dcae', 'e3a878', '9c4428', 'c97f52', '5a3422'), "wet": ('d9c06c', '9fbfa8', '7c3420', 'a85a3c', '3c2a1e'), "cold": ('c4503c', 'dcb45c', '6e2a28', '8f3f34', '2c2422')}[k]
    # 8 Late Middle: three storeys leaning over the street, stepped gables of brick, arcades
    s = new(N(8, 0)); y = 0
    for i, (w, d, h) in enumerate(((.026, .033, .0108), (.0292, .0372, .0102), (.0322, .041, .0098))):
        s.box(0, y - (.014 if i == 0 else 0), 0, w, h + (.014 if i == 0 else 0), d, stone if i == 0 else wall, STONE if i == 0 else PLASTER)
        if i: frame(s, w, y, h, d, trim, 5); [pane(s, p * w, y + .003, d / 2 + .0008) for p in (-.36, -.12, .12, .36)]; [pane(s, w / 2 + .0008, y + .003, p * d, side=True) for p in (-.25, .25)]
        y += h
    s.gable(0, y, 0, .0322, .0258, .041, roof, TILE, over=.12); ends(s, .0322, y, .041, .0258, wall, PLASTER); [s.box(0, y + .003 + .0062 * j, .0206, .0262 - .0082 * j, .0012, .0012, trim, WOOD) for j in range(3)]; pane(s, 0, y + .0065, .0208)
    for q in (-1, 1): s.box(q * .0115, y + .0052, .004, .0085, .0055, .0065, wall, PLASTER); s.gable(q * .0115, y + .0107, .004, .0065, .004, .0085, roof, TILE, yaw=pi / 2)
    door(s, .005, 0, .0168, .0062, .0092, '5a2f22'); chimney(s, -.008, y + .012, -.012, .0195, BRICK)
    s = new(N(8, 1)); c = {"wood": 'a8604a', "dry": 'd6b080', "wet": 'b87a50', "cold": '96503f'}[k]; foot(s, .027, .036, .027, c, FACADE); s.gable(0, .027, 0, .026, .0182, .034, mix(roof, SLATE, .4), TILE, over=.02)
    for z in (-.0178, .0178):
        for i in range(5): s.box(0, .027 + .0042 * i, z, .0275 - .0052 * i, .0044, .0022, c, STONE)
    s.box(0, .048, .0178, .0034, .0052, .0024, 'e8dcc4', STONE); s.box(0, 0, .0184, .0245, .0088, .0012, 'e3d6bc', STONE); [s.box(x, 0, .0191, .0042, .0074, .0008, DARK, GLASS) for x in (-.0078, .0078)]; door(s, 0, 0, .0192, .005, .008)
    s = new(N(8, 2)); foot(s, .026, .031, .0165, wall, PLASTER); frame(s, .026, .0082, .0083, .031, trim, 5); s.box(0, 0, 0, .0264, .0082, .0314, stone, STONE); s.gable(0, .0165, 0, .026, .0182, .031, roof, TILE, over=.18); ends(s, .026, .0165, .031, .0182, wall, PLASTER); door(s, -.004, 0, .0162); [pane(s, x, .0108, .0164) for x in (-.0075, .0075)]; chimney(s, .007, .024, -.007, .0145, BRICK)
    wall, wall2, roof, stone, trim = kept
    # 9 Early Modern: ordered fronts, mansard roofs, scrolled gables and tall chimneys
    c1, c2 = {"wood": ('f0dfb8', 'd98f74'), "dry": ('ecd9b2', 'd8996a'), "wet": ('e6d3a0', '9fb3a2'), "cold": ('d8b56a', 'b4584a')}[k]; roof9 = {"wood": '93a5ba', "dry": 'c8744a', "wet": 'b86c48', "cold": '86a09c'}[k]
    s = new(N(9, 0)); foot(s, .05, .034, .0275, c1, FACADE); s.box(0, 0, 0, .0515, .0075, .0355, 'cfc4ae', STONE); s.box(0, .0168, 0, .0512, .0012, .0352, 'efe7d4', STONE); s.box(0, .0275, 0, .0528, .0018, .0368, 'efe7d4', STONE)
    s.box(0, .0293, 0, .0495, .0092, .0335, roof9, TILE, top=.84); s.hip(0, .0385, 0, .0412, .0048, .0278, roof9, TILE, over=.02); s.box(0, 0, .0172, .0155, .0305, .0036, 'efe7d4', FACADE); s.gable(0, .0305, .0165, .0155, .0062, .006, 'e3d9c4', STONE, over=.08)
    for x in (-.0058, -.002, .002, .0058): s.cyl(x, .0075, .0199, .0008, .0198, 'f3ecdc', STONE, 7)
    for x in (-.019, -.0125, .0125, .019): s.box(x, .0312, .0158, .0036, .005, .0036, 'efe7d4', PLASTER); s.box(x, .0318, .0177, .0024, .0034, .0006, DARK, GLASS)
    for x in (-.0215, .0215): chimney(s, x, .034, 0, .0135, BRICK, .0044)
    door(s, 0, 0, .0194, .005, .0068, '3f2a22'); s.box(0, -.006, .0218, .0155, .0072, .006, 'cfc4ae', STONE)
    s = new(N(9, 1)); r = s.rng
    for i in range(3):
        x = (i - 1) * .0182; h = r.uniform(.0275, .0322); c = [c1, {'wood': 'ecc67c', 'dry': c2, 'wet': 'c4d2c0', 'cold': 'd98f6c'}[k], {'wood': 'cfdad8', 'dry': 'f1e6cf', 'wet': c1, 'cold': 'c9d2cf'}[k]][i]; s.box(x, -.014, 0, .0178, h + .014, .034, c, FACADE); s.gable(x, h, 0, .0165, .0096, .032, 'dd8a56', TILE, over=.02); g = [(-.0089, 0), (.0089, 0), (.0089, .0032), (.0062, .0044), (.0056, .0088), (.0036, .0108), (.0024, .0142), (-.0024, .0142), (-.0036, .0108), (-.0056, .0088), (-.0062, .0044), (-.0089, .0032)]
        s.sheet([(x + a, h + b, .0174) for a, b in g], [tuple(range(12))], c, PLASTER, (0, 0, 1)); s.box(x, h + .0142, .0172, .0056, .0014, .0014, 'efe7d4', STONE); s.box(x, h + .004, .0177, .0032, .0042, .0006, DARK, GLASS); s.box(x, h - .0004, .0174, .0182, .001, .0014, 'efe7d4', STONE); s.box(x - .003, 0, .0174, .0092, .0072, .0008, '2f3f44', GLASS); door(s, x + .0055, 0, .0178, .0036, .0078, ['5a2f22', '274a42', '2b3a5a'][i]); chimney(s, x + .006, h + .004, -.008, .013, BRICK)
    s = new(N(9, 2)); foot(s, .032, .026, .0168, c2, FACADE); s.box(0, .0168, 0, .0335, .0014, .0275, 'efe7d4', STONE); s.hip(0, .0182, 0, .032, .0102, .026, roof9, TILE, over=.1); s.box(0, 0, .0134, .008, .0098, .0022, 'efe7d4', STONE); door(s, 0, 0, .0148, .0045, .008, '274a42'); [chimney(s, q * .0125, .019, 0, .0152, BRICK) for q in (-1, 1)]; [s.blob(q * .012, .001, .0185, .0034, '4c6a34') for q in (-1, 1)]

# ---------------------------------------------------------------- landmarks, 2 to 9
s = new("Mark_2_0")  # a ring of standing stones round an altar
for i in range(9): a = tau * i / 9; s.box(cos(a) * .022, -.008, sin(a) * .022, .0052, .008 + s.rng.uniform(.012, .018), .0036, '9a948a', ROCK, yaw=-a + pi / 2, top=.8)
for i in (0, 2, 5): a = tau * (i + .5) / 9; s.box(cos(a) * .0212, .0142, sin(a) * .0212, .0175, .0034, .0042, 'a39d92', ROCK, yaw=-a + pi / 2)
s.box(0, -.004, 0, .009, .0075, .0055, '8c867a', ROCK)
s = new("Mark_2_1")  # a granary on stilts
for x in (-.0065, .0065):
    for z in (-.0065, .0065): s.rod((x, -.008, z), (x, .0085, z), .001, BARK, WOOD, n=5); s.cyl(x, .0072, z, .0026, .0009, '948c7c', STONE, 7)
s.box(0, .0084, 0, .018, .0012, .018, OAK, WOOD); s.cyl(0, .0096, 0, .008, .0098, 'b48f58', WOOD, 10); s.lathe(0, .0194, 0, [(.0118, -.002), (.0055, .0062), (.0004, .0118)], STRAW, THATCH, 10); s.rod((0, -.002, .014), (0, .0105, .0085), .0008, OAK, WOOD, n=4)
s = new("Mark_3_0")  # a smelter on its terrace, with an idol
s.box(0, -.012, 0, .036, .0155, .03, 'b9a07a', STONE); s.lathe(-.007, .0035, 0, [(.0078, 0), (.0088, .006), (.006, .016), (.0036, .023), (.0042, .025)], 'a4603c', PLASTER, 12); s.box(-.007, .0045, .0082, .0048, .0052, .0014, 'ff9a3c', GLOW); s.cyl(-.007, .0282, 0, .0036, .0008, 'ff7a28', GLOW, 10)
s.box(.0105, .0035, -.004, .0055, .015, .004, 'cdb48c', STONE, top=.8); s.blob(.0105, .0205, -.004, .0036, 'c0783c', METAL, 1, 9); [s.box(.008 + .0035 * i, .0035, .0085, .0028, .0016, .0042, 'c97a48', METAL) for i in range(3)]; s.box(0, -.012, .0175, .012, .012, .006, 'b9a07a', STONE)
s = new("Mark_3_1")  # a pit of ore with a ladder and baskets
s.lathe(0, -.002, 0, [(.0165, 0), (.0135, .0042), (.0112, .0028), (.0104, .0006)], '8f7a5a', EARTH, 14, jitter=.12); s.cyl(0, -.004, 0, .0106, .0042, '3a2c22', EARTH, 14)
for q in (-1, 1): s.rod((q * .0016, -.001, .002), (q * .0016, .0135, .0085), .0005, OAK, WOOD, n=4)
for i in range(4): s.rod((-.0018, .0018 + .003 * i, .0032 + .0014 * i), (.0018, .0018 + .003 * i, .0032 + .0014 * i), .0004, OAK, WOOD, n=4)
for x, z in ((.0135, .009), (-.0145, .006), (.012, -.0105)): s.lathe(x, .0018, z, [(.0022, 0), (.003, .003)], 'a5803f', THATCH, 8); s.blob(x, .0048, z, .0024, '3f8f78', ROCK, .7, 6)
s = new("Mark_4_0")  # a stepped temple with a stair and a painted shrine
for i in range(4): w = .05 - .0105 * i; s.box(0, -.014 if i == 0 else .0085 * i, 0, w, .0085 + (.014 if i == 0 else 0), w * .86, ['c39a68', 'b9895a', 'cfa878', 'c39a68'][i], PLASTER, top=.94)
s.box(0, .034, 0, .0128, .0098, .0112, '3f6f86', PLASTER); s.box(0, .0438, 0, .0142, .0016, .0126, 'e6cf98', PLASTER); door(s, 0, .034, .0058, .0042, .007)
for i in range(9): s.box(0, -.004, .0385 - .003 * i, .0085, .008 + .0034 * i, .0032, 'dcbf90', PLASTER)
for q in (-1, 1): s.cyl(q * .0105, .034, .0085, .0012, .0052, 'b98a3c', METAL, 7); s.blob(q * .0105, .0402, .0085, .0018, 'ff9a3c', GLOW, 1.3, 6)
s = new("Mark_4_1")  # an obelisk and its lions
s.box(0, -.012, 0, .013, .0165, .013, 'cdb48c', STONE); s.box(0, .0045, 0, .0066, .038, .0066, 'd8b98a', STONE, top=.62); s.add([(-.00205, .0425, -.00205), (.00205, .0425, -.00205), (.00205, .0425, .00205), (-.00205, .0425, .00205), (0, .0478, 0)], [(0, 1, 2, 3), (0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], 'e8c35a', METAL)
for q in (-1, 1): s.box(q * .0125, -.006, .008, .0062, .0095, .0125, 'c9ac7c', STONE); s.loft([(q * .0125, .0055, .003), (q * .0125, .0058, .0115)], [(.0021, .002), (.0022, .0022)], 'c9a368', STONE, 7); s.blob(q * .0125, .0084, .0132, .0025, 'c9a368', STONE, 1, 7)
s = new("Mark_5_0")  # a triumphal arch
s.box(-.0125, -.014, 0, .0105, .038, .0135, 'e2d8c4', STONE); s.box(.0125, -.014, 0, .0105, .038, .0135, 'e2d8c4', STONE); s.arch(0, 0, 0, .0148, .024, .0132, 'e2d8c4', STONE, hole=.98, rise=.86, n=8); s.box(0, .024, 0, .0365, .0022, .0152, 'efe6d2', STONE); s.box(0, .0262, 0, .034, .0082, .0132, 'e2d8c4', STONE); s.box(0, .0344, 0, .036, .0014, .0148, 'efe6d2', STONE)
for x in (-.0172, -.0078, .0078, .0172):
    for z in (-.0076, .0076): s.column(x, 0, z, .001, .0238, 'f0e8d6', 7)
for q in (-1, 0, 1): s.blob(q * .004, .0385, 0, .0024, 'b58a3c', METAL, 1.2, 7); s.rod((q * .004, .0358, 0), (q * .004, .0395, .0032), .0008, 'b58a3c', METAL, n=5)
s = new("Mark_5_1")  # a theatre cut in a half ring
for i in range(6): s.lathe(0, -.01, 0, [(.026 - .0032 * i, 0), (.026 - .0032 * i, .0245 - .0036 * i), (.0228 - .0032 * i, .0245 - .0036 * i)], ['d8ccb2', 'cbbd9f'][i % 2], STONE, 24, False)
s.box(0, -.012, .0165, .06, .06, .033, 'd8ccb2', STONE) if False else None
s.cyl(0, -.004, 0, .0078, .0052, 'e4d3a8', EARTH, 16)
for i in range(12): a = tau * i / 12; s.box(cos(a) * .0258, -.008, sin(a) * .0258, .0026, .0225, .0022, 'efe6d2', STONE, yaw=-a + pi / 2)
s = new("Mark_6_0")  # a church of staves, roof upon roof
for i, (w, h, rh) in enumerate(((.034, .0085, .0095), (.0225, .0098, .0085), (.0125, .0092, .0082), (.0062, .0068, .0125))):
    y = [0, .0128, .0248, .0358][i]; s.box(0, y - (.014 if i == 0 else 0), 0, w, h + (.014 if i == 0 else 0), w * .92, '6d472c', WOOD); s.hip(0, y + h, 0, w, rh, w * .92, '4a3626', TILE, over=.24, ridge=.18)
for q in (-1, 1): s.box(0, 0, q * .0165, .0125, .0095, .0062, '6d472c', WOOD); s.gable(0, .0095, q * .0175, .0125, .0075, .008, '4a3626', TILE, over=.2); s.rod((q * .003, .0285, .0085), (q * .0062, .0338, .0105), .0007, '3c2a1c', WOOD, n=4)
s.rod((0, .054, 0), (0, .0615, 0), .0006, 'c9a24a', METAL, n=5); s.box(0, .0585, 0, .0036, .0008, .0008, 'c9a24a', METAL); door(s, 0, 0, .0202, .005, .0078)
s = new("Mark_6_1")  # a watchtower of logs behind a palisade
for i in range(16): a = tau * i / 16; s.rod((cos(a) * .0165, -.006, sin(a) * .0165), (cos(a) * .0165, .0098, sin(a) * .0165), .0017, ['7a5a3c', '6b4d33'][i % 2], WOOD, .0004, 5) if i not in (3, 4) else None
for x in (-.0052, .0052):
    for z in (-.0052, .0052): s.rod((x * 1.3, -.008, z * 1.3), (x, .025, z), .0011, OAK, WOOD, n=5)
for y in (.008, .0165): [s.rod((-.006, y, z), (.006, y + .004, z), .0006, OAK, WOOD, n=4) for z in (-.0058, .0058)]
s.box(0, .024, 0, .0158, .0012, .0158, OAK, WOOD); wall_ring(s, .0148, .0148, .0045, '6b4d33', code=WOOD); s.motion = (0, 0, 0)
for q in (-1, 1): s.box(q * .0074, .0252, 0, .001, .0042, .0148, '6b4d33', WOOD); s.box(0, .0252, q * .0074, .0148, .0042, .001, '6b4d33', WOOD); s.rod((q * .0068, .025, q * .0068), (q * .0068, .0355, q * .0068), .0008, OAK, WOOD, n=4); s.rod((q * .0068, .025, -q * .0068), (q * .0068, .0355, -q * .0068), .0008, OAK, WOOD, n=4)
s.hip(0, .0352, 0, .0148, .0085, .0148, 'a98f58', THATCH, over=.26, ridge=.05)
s = new("Mark_7_0")  # a stone church with a spire
c = 'b8b2a2'; s.box(0, -.014, -.006, .018, .0335, .038, c, STONE); s.gable(0, .0195, -.006, .018, .0128, .038, '66707a', TILE, over=.06); ends(s, .018, .0195, .038, .0128, c, STONE, 0, -.006)
for q in (-1, 1):
    s.box(q * .0128, -.014, -.006, .0082, .0235, .034, c, STONE); s.add([(q * .009, .0165, -.023), (q * .009, .0165, .011), (q * .0172, .0095, .011), (q * .0172, .0095, -.023)], [(0, 1, 2, 3), (3, 2, 1, 0)], '66707a', TILE, sheet=True)
    for i in range(5): z = -.021 + .0075 * i; s.box(q * .0178, -.01, z, .0024, .0178, .0016, 'a8a292', STONE, top=.7); s.box(q * .0171, .001, z + .0037, .0006, .0062, .0022, '35506a', GLASS); s.box(q * .0092, .0115, z + .0037, .0008, .0052, .0022, '35506a', GLASS)
s.box(0, -.014, .0185, .0128, .049, .0128, c, STONE); [s.box(0, y, .0185, .0138, .001, .0138, 'cbc5b4', STONE) for y in (.011, .022, .0345)]; s.lathe(0, .0355, .0185, [(.0088, 0), (.0002, .0305)], '5a646e', TILE, 8, False)
for x in (-.0052, .0052):
    for z in (.0133, .0237): s.lathe(x, .0355, z, [(.0013, 0), (.0002, .0062)], c, STONE, 5)
s.cyl(0, .0148, .0251, .0034, .0008, '4a6a8a', GLASS, 12) if False else s.box(0, .0135, .0252, .005, .005, .0006, '4a6a8a', GLASS); door(s, 0, 0, .0253, .0052, .0085, '4a2c1c'); s.box(0, .025, .0252, .0036, .0062, .0008, DARK, PLAIN)
s.lathe(0, -.014, -.0255, [(.009, 0), (.009, .0335), (.0003, .0435)], c, STONE, 10)
s = new("Mark_7_1")  # a round keep on a mound
s.lathe(0, -.012, 0, [(.0265, 0), (.0195, .0145), (.0155, .0185), (.0002, .019)], '6f7f42', EARTH, 16); s.cyl(0, .0055, 0, .0105, .0235, 'aaa392', STONE, 14, .0098); s.cyl(0, .029, 0, .0116, .0028, 'b6b09f', STONE, 14)
for i in range(9): a = tau * i / 9; s.box(cos(a) * .0106, .0318, sin(a) * .0106, .0036, .0032, .002, 'b6b09f', STONE, yaw=-a + pi / 2)
s.box(0, .0065, .0102, .0046, .0082, .0014, DARK, PLAIN); [s.box(cos(a) * .0102, .0195, sin(a) * .0102, .0012, .0045, .0012, DARK, PLAIN) for a in (.6, 2.4, 4.1, 5.4)]; s.rod((0, .0315, 0), (0, .0445, 0), .0005, OAK, WOOD, n=4); s.sheet([(0, .0438, 0), (.0085, .0418, 0), (0, .0392, 0)], [(0, 1, 2), (2, 1, 0)], 'b5382c', PLAIN, (0, 0, 1))
s = new("Mark_8_0")  # a belfry over a cloth hall
c = 'b98a62'; s.box(0, -.014, 0, .056, .0325, .02, c, FACADE); s.hip(0, .0185, 0, .056, .0125, .02, '5c5560', TILE, over=.08); s.box(0, 0, 0, .057, .0072, .0212, 'd8cbae', STONE)
for i in range(8): s.box(-.0245 + .007 * i, 0, .0108, .0042, .0058, .0008, DARK, PLAIN) if i not in (3, 4) else None; s.box(-.0245 + .007 * i, .0265 if False else .0185, .0104, .0036, .0032, .0022, 'd8cbae', STONE)
s.box(0, -.014, .003, .0142, .054, .0142, c, STONE); [s.box(0, y, .003, .0152, .0012, .0152, 'e3d6bc', STONE) for y in (.0205, .0315, .0402)]; s.box(0, .0414, .003, .0112, .0125, .0112, c, STONE); s.lathe(0, .0539, .003, [(.0076, 0), (.0062, .0032), (.0048, .0068), (.0006, .0195)], '4f5a62', TILE, 8, False)
for q in (-1, 1): s.lathe(q * .0062, .0414, .0092, [(.0015, 0), (.0015, .0075), (.0002, .0132)], c, STONE, 6); s.lathe(q * .0062, .0414, -.0032, [(.0015, 0), (.0015, .0075), (.0002, .0132)], c, STONE, 6)
s.cyl(0, .034, .0098, .0001, .0001, c); s.box(0, .0335, .0104, .0062, .0062, .0007, 'efe3c2', PLAIN); s.box(.0002, .0362, .0109, .0008, .0026, .0004, DARK, PLAIN); s.box(.001, .0362, .0109, .0022, .0007, .0004, DARK, PLAIN); s.box(0, .044, .0089, .0042, .0075, .0008, DARK, PLAIN); door(s, 0, 0, .0104, .0052, .0085)
s = new("Mark_8_1")  # a market cross with an open hall
s.box(0, -.012, 0, .034, .0135, .024, 'b0a898', STONE)
for x in (-.0135, -.0045, .0045, .0135):
    for z in (-.0092, .0092): s.box(x, .0015, z, .0017, .0098, .0017, '5a4030', WOOD)
s.box(0, .0113, 0, .0325, .0012, .0232, '5a4030', WOOD); s.box(0, .0125, 0, .0305, .0082, .0212, 'e3d6bc', PLASTER); frame(s, .0305, .0125, .0082, .0212, '5a4030', 6); s.hip(0, .0207, 0, .0305, .0118, .0212, 'a2583c', TILE, over=.16); s.box(0, .029, 0, .0052, .0062, .0052, 'e3d6bc', PLASTER); s.lathe(0, .0352, 0, [(.0042, 0), (.0003, .0092)], '4f5a62', TILE, 8, False)
[s.lathe(x, .0015, z, [(.0016, 0), (.0021, .0022), (.0016, .0044)], '8a5f3c', WOOD, 8) for x, z in ((-.009, .002), (-.0065, -.003), (.009, 0), (.0105, -.0035))]
s = new("Mark_9_0")  # a domed church, all order and lantern
c = 'e4dac6'; s.box(0, -.014, -.004, .024, .0335, .04, c, FACADE); s.box(0, -.014, -.006, .042, .0305, .018, c, FACADE); s.box(0, .0195, -.004, .0258, .0014, .0418, 'f2ead9', STONE); s.box(0, .0165, -.006, .0438, .0014, .0198, 'f2ead9', STONE); s.gable(0, .0209, -.004, .024, .0062, .04, '6d7f88', TILE, over=.05); s.gable(0, .0179, -.006, .018, .0062, .042, '6d7f88', TILE, yaw=pi / 2, over=.05)
s.cyl(0, .0225, -.006, .0112, .0105, c, FACADE, 18); s.cyl(0, .033, -.006, .0122, .0012, 'f2ead9', STONE, 18); s.dome(0, .0342, -.006, .0112, .0148, '5f8f86', METAL, 20, 7); [s.loft([(sin(a) * .0114, .0342, -.006 + cos(a) * .0114), (sin(a) * .0082, .0445, -.006 + cos(a) * .0082), (0, .0494, -.006)], [.0004] * 3, 'c9a24a', METAL, 4) for a in [tau * i / 8 for i in range(8)]]
s.cyl(0, .0482, -.006, .0024, .0052, 'f2ead9', STONE, 9); s.dome(0, .0534, -.006, .0024, .0032, 'd9b04c', METAL, 9, 4); s.rod((0, .0562, -.006), (0, .0612, -.006), .0004, 'd9b04c', METAL, n=4)
for i in range(6): s.column(-.0095 + .0038 * i, 0, .0195, .0011, .0168, 'f3ecdc', 7)
s.box(0, -.008, .0192, .0258, .0084, .0088, 'd8cfbd', STONE); s.box(0, .0168, .0182, .0245, .0024, .0072, 'f2ead9', STONE); s.gable(0, .0192, .0182, .0245, .0058, .0072, 'f2ead9', STONE, over=.04)
for q in (-1, 1): s.box(q * .0162, -.014, .0128, .0072, .0405, .0072, c, FACADE); s.box(q * .0162, .0265, .0128, .0082, .0012, .0082, 'f2ead9', STONE); s.cyl(q * .0162, .0277, .0128, .0027, .0062, c, STONE, 8); s.dome(q * .0162, .0339, .0128, .003, .0044, '5f8f86', METAL, 10, 4); s.rod((q * .0162, .038, .0128), (q * .0162, .042, .0128), .0003, 'd9b04c', METAL, n=4)
s = new("Mark_9_1")  # a round observatory in a formal garden
s.box(0, -.012, 0, .04, .0132, .04, 'cfc4ae', STONE); s.cyl(0, .0012, 0, .0102, .0165, 'e6d7b4', FACADE, 14); s.cyl(0, .0177, 0, .0112, .0014, 'f2ead9', STONE, 14); s.dome(0, .0191, 0, .0098, .0092, '7f9aa0', METAL, 16, 5); s.box(0, .0205, .0058, .0024, .0072, .0072, DARK, PLAIN); s.rod((0, .0225, .002), (0, .0315, .0138), .0013, 'c99a4a', METAL, .0017, 7); door(s, 0, .0012, .0103, .0042, .0078)
for x in (-.0148, .0148):
    for z in (-.0148, .0148): s.box(x, .0012, z, .0072, .0024, .0072, '4f6d35', LEAF); s.lathe(x, .0036, z, [(.0022, 0), (.0004, .0072)], '3f5c2e', LEAF, 7)
for q in (-1, 1): s.box(q * .0152, .0012, 0, .0052, .0006, .0105, '6fa0a8', WATER)

# ---------------------------------------------------------------- 10 Industrial: brick, soot, iron and steam
def rowhouse(name, n, c, roof, h=.0165):
    s = new(name); r = s.rng; w = .0136
    for i in range(n):
        x = (i - (n - 1) / 2) * w; cc = mix(c, '8a4a3a', r.uniform(0, .3)); s.box(x, -.014, 0, w, h + .014, .03, cc, STONE); s.gable(x, h, 0, .03, .0085, w, roof, TILE, yaw=pi / 2, over=.03)
        s.box(x, .0088, .0151, .0092, .0044, .0008, '3a4248', GLASS); s.box(x + .0032, .0014, .0151, .0046, .0046, .0008, '3a4248', GLASS); door(s, x - .0038, 0, .0154, .0034, .0074, ['5a2f22', '2f4438', '33384a'][i % 3]); s.box(x, .0062, .0152, w, .0008, .0008, 'c9b79a', STONE); s.box(x + w / 2, h - .002, .001, .0046, .0145, .0046, cc, STONE); [s.cyl(x + w / 2 + q, h + .0125, .001, .0007, .0022, 'b5653f', PLAIN, 6) for q in (-.0011, .0011)]
rowhouse("Home_10_1", 4, 'bd6a4e', '878d95'); rowhouse("Home_10_2", 3, 'ad5f48', '8d9197', .0148)
def tenement(name, c, w, d, h, roofkind):
    s = new(name); s.box(0, -.014, 0, w, h + .014, d, c, FACADE); s.box(0, 0, 0, w * 1.02, .0092, d * 1.02, mix(c, '4a4038', .55), FACADE); s.box(0, h, 0, w * 1.06, .0026, d * 1.06, 'cdbfa2', STONE); s.box(0, .0094, 0, w * 1.03, .001, d * 1.03, 'cdbfa2', STONE)
    n = int(h / .0088)
    for i in range(1, n):  # iron fire stairs
        y = .0088 * i + .002; s.box(w * .16, y, d / 2 + .002, w * .4, .0006, .004, '2f3336', METAL); s.rod((w * -.02, y, d / 2 + .0035), (w * .34, y + .0085, d / 2 + .0035), .0004, '2f3336', METAL, n=3) if i < n - 1 else None; s.box(w * .16, y + .0022, d / 2 + .004, w * .4, .0004, .0004, '2f3336', METAL)
    if roofkind: s.box(0, h + .0026, 0, w * .98, .0085, d * .98, '878d95', TILE, top=.8); [s.box(q * w * .26, h + .0036, d * .45, .0042, .0052, .003, 'cdbfa2', PLASTER) for q in (-1, 0, 1)]
    else:
        for q in (-1, 1): s.rod((q * .003 - w * .22, h + .002, -d * .2), (q * .0026 - w * .22, h + .0085, -d * .2), .0005, '3a3a3a', METAL, n=4)
        s.cyl(-w * .22, h + .0082, -d * .2, .0052, .0085, OAK, WOOD, 9); s.lathe(-w * .22, h + .0167, -d * .2, [(.0057, 0), (.0003, .0036)], '4a4a48', METAL, 9)
    for q in (-1, 1): chimney(s, q * w * .4, h, 0, .0105 if not roofkind else .0165, '7a4a3a', .0046)
tenement("Home_10_0", 'b0745a', .034, .03, .046, True); tenement("Home_10_3", '9a6450', .03, .032, .053, False)
s = new("Mark_10_0")  # a station: a clock front and a shed of iron and glass
for i in range(9): a = pi * i / 8; b = pi * (i + 1) / 8; s.sheet([(-cos(a) * .0205, sin(a) * .0215, -.033), (-cos(a) * .0205, sin(a) * .0215, .012), (-cos(b) * .0205, sin(b) * .0215, .012), (-cos(b) * .0205, sin(b) * .0215, -.033)], [(0, 1, 2, 3)], '7f9aa4', GLASS, (-cos((a + b) / 2), sin((a + b) / 2), 0)) if i < 8 else None
for z in (-.033, -.0218, -.0105, .001, .012): s.loft([(-cos(pi * i / 10) * .0208, sin(pi * i / 10) * .0218, z) for i in range(11)], [.0008] * 11, '39474c', METAL, 5)
s.box(0, -.012, -.0105, .0425, .0132, .048, '8a8378', STONE); s.box(0, -.014, .0165, .046, .0325, .0092, 'b56e52', FACADE); s.box(0, .0185, .0165, .0475, .0016, .0105, 'dccdb0', STONE); [s.arch(x, 0, .0212, .0092, .0125, .0014, 'dccdb0', STONE, hole=.7, rise=.86) for x in (-.0092, 0, .0092)]
for q in (-1, 1): s.box(q * .0195, -.014, .0165, .0092, .0405, .0112, 'b56e52', FACADE); s.hip(q * .0195, .0265, .0165, .0092, .0085, .0112, '4c5a5c', TILE, over=.12, ridge=.1)
s.box(0, .0185, .0165, .0098, .0135, .0098, 'b56e52', STONE); s.box(0, .0215, .0216, .0068, .0068, .0008, 'f3ead2', GLOW); s.hip(0, .032, .0165, .0098, .0102, .0098, '4c5a5c', TILE, over=.14, ridge=.05); [s.box(q * .007, .0002 + .0012, -.012, .0012, .0006, .05, '3a3a3a', METAL) for q in (-1, 1)]
s = new("Mark_10_1")  # a mill with a saw-tooth roof and two stacks
s.box(0, -.014, 0, .058, .0275, .036, 'a0604a', FACADE)
for i in range(5): x = -.0232 + .0116 * i; s.add([(x - .0058, .0135, -.018), (x + .0058, .0135, -.018), (x + .0058, .0135, .018), (x - .0058, .0135, .018), (x - .0058, .0215, -.018), (x - .0058, .0215, .018)], [(0, 1, 2, 3), (0, 4, 1), (3, 2, 5), (1, 4, 5, 2)], '8b9096', TILE); s.box(x - .0061, .0145, 0, .0006, .0062, .033, '9fb6bc', GLASS)
for x, h in ((-.02, .062), (-.0085, .053)): s.cyl(x, -.01, -.0255, .0042, h + .01, '9a5640', STONE, 12, .0027); s.cyl(x, h, -.0255, .0034, .0022, '6a3a2e', STONE, 12); s.cyl(x, h - .009, -.0255, .0033, .0012, 'dccdb0', STONE, 12)
s.box(.0225, -.014, -.0265, .0165, .0265, .0165, '8f5240', FACADE); s.gable(.0225, .0125, -.0265, .0165, .0072, .0165, '878d95', TILE, over=.06); [s.box(x, 0, .0186, .0062, .0085, .0008, '3a2c26', WOOD) for x in (-.018, .0, .018)]; [s.box(.012 + .0055 * i, 0, .0245, .0046, .0036, .0042, '7a6248', WOOD) for i in range(3)]

s = new("Home_10_4")  # a works: saw-tooth sheds, an engine house and two tall stacks
s.box(-.004, -.014, .002, .04, .0245, .03, 'b8644a', FACADE)
for i in range(4): x = -.019 + .01 * i; s.add([(x - .005, .0105, -.013), (x + .005, .0105, -.013), (x + .005, .0105, .017), (x - .005, .0105, .017), (x - .005, .0175, -.013), (x - .005, .0175, .017)], [(0, 1, 2, 3), (0, 4, 1), (3, 2, 5), (1, 4, 5, 2)], '8b9096', TILE); s.box(x - .0053, .0115, .002, .0006, .0054, .027, 'a9c2c8', GLASS)
s.box(.0195, -.014, -.004, .011, .032, .019, 'a85a44', FACADE); s.hip(.0195, .018, -.004, .011, .006, .019, '878d95', TILE, over=.08)
for x, z, h in ((-.0125, -.0185, .07), (.004, -.0185, .058)): s.box(x, -.012, z, .0098, .02, .0098, 'a85a44', STONE); s.cyl(x, .006, z, .0036, h - .006, 'a85a44', STONE, 12, .0024); s.cyl(x, h, z, .0031, .0024, '6a3a2e', STONE, 12); s.cyl(x, h - .009, z, .003, .0012, 'dccdb0', STONE, 12)
s.cyl(.02, -.01, .0135, .0052, .021, '8f9aa0', METAL, 14); s.cyl(.02, .011, .0135, .0055, .0008, '5c666c', METAL, 14); [s.box(-.018 + .012 * i, 0, .0175, .0062, .0072, .0008, '3a2c26', WOOD) for i in range(3)]

# ---------------------------------------------------------------- 11 Information: glass, concrete and screens
s = new("Home_11_0")  # a stepped tower with a crown of light
for w, d, a, b in ((.04, .034, 0, .062), (.032, .028, .062, .118), (.024, .022, .118, .158)): s.box(0, a - (.014 if a == 0 else 0), 0, w, b - a + (.014 if a == 0 else 0), d, '6f93a8', GLASS); s.box(0, b, 0, w * 1.02, .0018, d * 1.02, 'd5dadb', METAL)
for x in (-.02, .02): s.box(x, 0, 0, .0016, .062, .0348, 'd5dadb', METAL)
s.box(0, .16, 0, .0125, .0062, .0118, 'b9c6cc', METAL); s.box(0, .1625, 0, .0129, .0012, .0122, '5f8fae', GLOW); s.rod((0, .166, 0), (0, .192, 0), .0008, 'd5dadb', METAL, .0003, 5); s.box(0, .0002, .0186, .024, .0085, .0032, '2c3a42', GLASS); s.box(0, .0088, .0205, .026, .001, .0075, 'e8ecec', METAL)
s = new("Home_11_3")  # a glass tower that swells and narrows, ribbed in white
n = 11; v = []; f = []; m = 16
for q in range(n + 1):
    y = -.014 if q == 0 else .172 * q / n; k = .0165 * (1 + .22 * sin(q / n * pi) - .3 * (q / n) ** 3)
    for i in range(m): a = tau * i / m + q * .05; v.append((cos(a) * k * 1.12, y, sin(a) * k))
for q in range(n): f += [(q * m + i, q * m + (i + 1) % m, q * m + m + (i + 1) % m, q * m + m + i) for i in range(m)]
f.append(tuple(range(n * m, n * m + m))); s.add(v, f, '86b4c6', GLASS, True)
for q in range(1, n): k = .0165 * (1 + .22 * sin(q / n * pi) - .3 * (q / n) ** 3); s.lathe(0, .172 * q / n, 0, [(k * 1.05, 0), (k * 1.09, .0009), (k * 1.05, .0018)], 'eef1f1', METAL, m, sx=1.12)
s.rod((0, .172, 0), (0, .19, 0), .0007, 'd5dadb', METAL, .0002, 5)
s = new("Home_11_1")  # flats with balconies and panels on the roof
s.box(0, -.014, 0, .042, .062, .022, 'dcdad2', FACADE); s.box(-.0165, -.014, .002, .0092, .069, .0275, '9a5a48', FACADE)
for i in range(5): y = .0082 * i + .0062; s.box(.0045, y, .0132, .029, .0008, .0052, 'f0efe9', PLASTER); s.box(.0045, y + .0008, .0157, .029, .0026, .0004, '8fb4bf', GLASS)
s.box(0, .048, 0, .043, .0014, .023, 'b8b8b2', PLASTER)
for i in range(4): s.add([(-.008 + .0072 * i, .0502, .006), (-.002 + .0072 * i, .0502, .006), (-.002 + .0072 * i, .0545, -.004), (-.008 + .0072 * i, .0545, -.004)], [(0, 1, 2, 3), (3, 2, 1, 0)], '27466e', GLASS, sheet=True)
s = new("Home_11_2")  # a house with a garage, a lawn and a car
s.box(-.0045, -.012, 0, .023, .0215, .019, 'ece7da', PLASTER); s.gable(-.0045, .0095, 0, .019, .0072, .023, '5f5a58', TILE, yaw=pi / 2, over=.14); s.box(.0125, -.012, .0015, .0125, .0185, .0165, 'd8c7a8', PLASTER); s.box(.0125, .0065, .0015, .0138, .0012, .0178, '5f5a58', PLASTER); s.box(.0125, 0, .01, .0092, .0052, .0008, 'f4f3ee', WOOD); door(s, -.002, 0, .0098, .0036, .0068, '7a2f28'); [s.box(x, .0024, .0098, .0052, .0036, .0008, '5a7c8c', GLASS) for x in (-.0105, .005)]
s.add([(-.014, .0112, .0092), (-.0045, .0112, .0092), (-.0045, .0158, .0018), (-.014, .0158, .0018)], [(0, 1, 2, 3), (3, 2, 1, 0)], '27466e', GLASS, sheet=True); s.box(.0125, .0006, .0175, .0046, .0018, .0088, 'b5382c', METAL); s.box(.0125, .0024, .0172, .004, .0015, .0046, '2c3a42', GLASS); s.box(0, -.0002, .014, .034, .0005, .012, '5f8040', LEAF)
s = new("Mark_11_0")  # a tower with a ring of rooms and an aerial
s.lathe(0, -.014, 0, [(.0092, 0), (.0062, .02), (.0036, .07), (.0027, .138)], 'e2e3df', PLASTER, 14); [s.box(cos(a) * .0085, -.012, sin(a) * .0085, .0105, .038, .0022, 'd5d6d1', PLASTER, yaw=-a, top=.25) for a in (0, tau / 3, 2 * tau / 3)]
s.lathe(0, .116, 0, [(.003, 0), (.0118, .0062), (.0128, .0092)], 'c7ccca', METAL, 20); s.lathe(0, .1252, 0, [(.0128, 0), (.0132, .0058)], '5b7f92', GLASS, 20); s.lathe(0, .131, 0, [(.0136, 0), (.0118, .0036), (.003, .0068)], 'eef0ee', METAL, 20); s.cyl(0, .1375, 0, .0019, .026, 'b5382c', METAL, 8, .0012); s.cyl(0, .1635, 0, .0009, .022, WHITE, METAL, 6, .0003); s.blob(0, .186, 0, .0013, 'ff4a3c', GLOW, 1, 7); s.box(0, -.012, 0, .032, .0145, .026, '8fa3aa', GLASS)
s = new("Mark_11_1")  # a data hall with dishes
s.box(0, -.014, 0, .05, .0262, .03, 'd3d7d6', METAL); s.box(0, .0032, .0002, .0506, .0024, .0304, '3fc1e0', GLOW); s.box(0, .0122, 0, .0512, .0012, .0312, 'aeb4b4', METAL)
for i in range(6): s.box(-.0195 + .0078 * i, .0134, -.0065, .0058, .0042, .0092, 'b9bfbf', METAL); s.cyl(-.0195 + .0078 * i, .0176, -.0065, .0021, .0006, '3a4246', METAL, 10)
for x, k in ((-.014, 1), (.001, .8), (.014, 1)):
    with s.push(x, .0135, .0085, .5, k): s.cyl(0, 0, 0, .0012, .0046, 'c9cecd', METAL, 7); s.push(0, .0072, 0, 0, 1, -.75); s.lathe(0, 0, 0, [(.0006, -.0022), (.0038, -.0008), (.0056, .0022)], WHITE, PLASTER, 14); s.lathe(0, .0002, 0, [(.0054, .0021), (.0036, -.0006), (.0006, -.0019)], 'e4e8e8', PLASTER, 14); s.rod((0, -.0016, 0), (0, .0052, 0), .0003, STEEL, METAL, n=4); s.stack.pop()
[s.box(.0275, .0002, -.009 + .009 * i, .0032, .0085, .0052, '9aa2a2', METAL) for i in range(3)]

# ---------------------------------------------------------------- 12 Planetary: white shells, gardens and wind
def garden_tower(name, w, h, n, c='eef0ec'):
    s = new(name)
    for q in range(n):
        y = h * q / n; k = w * (1 - .34 * q / n); a = q * .42; s.lathe(0, y - (.014 if q == 0 else 0), 0, [(k * .8, 0), (k * .8, h / n * .7 + (.014 if q == 0 else 0))], '7fb7bd', GLASS, 16, sx=1.15, sz=.9, yaw=a); s.lathe(0, y + h / n * .7, 0, [(k * .84, 0), (k, .0014), (k, h / n * .22), (k * .8, h / n * .3)], c, PLASTER, 18, sx=1.15, sz=.9, yaw=a)
        for i in range(5): b = tau * i / 5 + q; s.blob(cos(b) * k * .84, y + h / n * 1.0, sin(b) * k * .72, .0026 + .001 * s.rng.random(), ['5c8a42', '6f9d4a', '4b7a3c'][i % 3])
    s.lathe(0, h, 0, [(w * .4, 0), (w * .3, .004), (.0005, .0072)], c, PLASTER, 14); return s
garden_tower("Home_12_0", .0215, .118, 7)
s = new("Home_12_3")  # twin blades with a turbine between
for q in (-1, 1): s.loft([(q * .0125, -.014, 0), (q * .0132, .05, 0), (q * .0108, .1, 0), (q * .0062, .138, 0)], [(.0092, .0056), (.0092, .0056), (.0068, .0044), (.0014, .001)], 'e9edec', FACADE, 12, up=(0, 0, 1)); s.box(q * .0128, .002, .0088 if False else 0, .0004, .0004, .0004, WHITE)
for y in (.03, .062, .092): s.rod((-.0125, y, 0), (.0125, y, 0), .0008, 'cfd6d6', METAL, n=6); s.moving(TURN, y, .6 + y * 4); [s.box(0, y, .0018, .0012, .0072, .0005, 'f7f8f7', PLASTER)]; s.box(0, y - .0072, .0018, .0012, .0072, .0005, 'f7f8f7', PLASTER); s.still()
s = new("Home_12_1")  # stacked modules with planted roofs
r = s.rng
for i, (x, y, z, w, d) in enumerate(((0, 0, 0, .042, .024), (-.006, .0125, .002, .032, .026), (.008, .025, -.002, .026, .022), (-.004, .0375, .001, .02, .02))): s.box(x, y - (.014 if i == 0 else 0), z, w, .0112 + (.014 if i == 0 else 0), d, ['eceee9', 'dfe7e4', 'f3f3ee', 'e4ebe8'][i], GLASS); s.box(x, y + .0112, z, w * 1.05, .0014, d * 1.05, 'f7f8f5', PLASTER); [s.blob(x + r.uniform(-.45, .45) * w, y + .0138, z + r.choice([-.42, .42]) * d, .0024, r.choice(['5c8a42', '6f9d4a'])) for _ in range(6)]
s.box(-.004, .0501, .001, .017, .0008, .017, '27466e', GLASS)
s = new("Home_12_2")  # a pod house half in the ground
s.dome(0, -.006, 0, .0165, .0172, 'eef0ec', PLASTER, 18, 6); s.lathe(0, .001, 0, [(.0163, 0), (.0158, .0042)], '6fb0ba', GLASS, 18); s.box(0, -.004, .0155, .0072, .0105, .0062, 'f7f8f5', PLASTER); s.box(0, -.002, .0188, .0046, .0076, .0006, '4a8a96', GLASS); s.dome(.0175, -.005, -.0065, .0088, .0102, 'e4ebe8', PLASTER, 14, 5); [s.blob(cos(a) * .021, .0005, sin(a) * .021, .0028, '5c8a42') for a in (.3, 1.0, 2.6, 3.4, 4.2)]
s = new("Mark_12_0")  # a garden under a great shell of glass
s.cyl(0, -.012, 0, .03, .0155, 'e9ece9', PLASTER, 28); s.lathe(0, .0035, 0, [(.0292, 0), (.0292, .0008), (.0004, .0009)], '6b9a48', LEAF, 24); [s.tree(cos(a) * q, .004, sin(a) * q, .0125) for a, q in ((.4, .012), (1.7, .016), (2.9, .009), (4.1, .017), (5.2, .012))]
for i in range(12):
    a = tau * i / 12; s.loft([(cos(a) * .0288, .0035, sin(a) * .0288), (cos(a) * .0245, .0175, sin(a) * .0245), (cos(a) * .0135, .0275, sin(a) * .0135), (0, .0312, 0)], [.0007] * 4, 'f7f8f5', METAL, 5, fine=2)
for h, q in ((.0125, .0268), (.0222, .0198)): s.lathe(0, h, 0, [(q, 0), (q + .0006, .0006), (q, .0012)], 'f7f8f5', METAL, 24)
s.cyl(0, .0305, 0, .0032, .0022, '8fe6ff', GLOW, 12)
s = new("Mark_12_1")  # a fusion ring with its cooling fins
s.box(0, -.012, 0, .044, .014, .044, 'c7cfcf', PLASTER); s.loft([(cos(tau * i / 24) * .0155, .0085, sin(tau * i / 24) * .0155) for i in range(25)], [.0052] * 25, 'e4e8e8', METAL, 10)
for i in range(10): a = tau * i / 10; s.box(cos(a) * .0155, .0015, sin(a) * .0155, .0035, .0138, .013, '5a6a72', METAL, yaw=-a + pi / 2)
s.cyl(0, .002, 0, .0062, .0165, 'e9edec', METAL, 14, .0046); s.cyl(0, .0185, 0, .0048, .002, '8fe6ff', GLOW, 14); [s.box(q * .0205, .002, 0, .0014, .0195, .022, 'eef0ec', PLASTER, top=.5) for q in (-1, 1)]

# ---------------------------------------------------------------- 13 Stellar: silver hulls, landing decks and rings
def hull(name, w, h, k=5, c='b9c4cc'):
    s = new(name); prof = [(w, -.014), (w * .92, h * .12), (w * .6, h * .4), (w * .46, h * .7), (w * .2, h * .92), (.0004, h)]; s.lathe(0, 0, 0, prof, c, GLASS, 20)
    for i in range(k): a = tau * i / k; s.loft([(cos(a) * w * 1.25, -.012, sin(a) * w * 1.25), (cos(a) * w * .98, h * .2, sin(a) * w * .98), (cos(a) * w * .56, h * .55, sin(a) * w * .56), (cos(a) * w * .1, h * 1.02, sin(a) * w * .1)], [.0022, .0018, .0012, .0004], 'f1f4f5', METAL, 6, fine=2)
    return s
s = hull("Home_13_0", .021, .185); [s.lathe(0, .185 * q, 0, [(k, 0), (k + .0022, .0008), (k + .0022, .0022), (k, .003)], '7fd9ff', GLOW, 24) for q, k in ((.3, .0162), (.56, .0118))]; s.lathe(0, .078, 0, [(.013, 0), (.0275, .0012), (.0275, .0026), (.013, .0042)], 'dfe5e8', METAL, 26)
s = new("Home_13_3")  # an open ring held between two spires
for q in (-1, 1): s.lathe(q * .0135, -.014, 0, [(.0078, 0), (.0066, .06), (.0042, .112), (.0003, .15)], 'aebac4', GLASS, 12); s.box(q * .0135, .02, 0, .0162, .0012, .0162, 'f1f4f5', METAL)
s.loft([(cos(tau * i / 28) * .0205, .082, sin(tau * i / 28) * .0205) for i in range(29)], [(.0026, .0018)] * 29, 'f1f4f5', METAL, 8); s.loft([(cos(tau * i / 28) * .0205, .0841, sin(tau * i / 28) * .0205) for i in range(29)], [.0008] * 29, '7fd9ff', GLOW, 5)
s = new("Home_13_1")  # terraced decks with a pad on top
for q in range(4): k = 1 - .19 * q; s.box(.003 * q, .0115 * q - (.014 if q == 0 else 0), 0, .044 * k, .0098 + (.014 if q == 0 else 0), .028 * k, '9fb0bc', GLASS); s.box(.003 * q, .0115 * q + .0098, 0, .0462 * k, .0017, .0302 * k, 'eef2f3', METAL); s.box(.003 * q, .0115 * q + .0101, .0152 * k, .0462 * k, .0009, .0004, '7fd9ff', GLOW)
s.cyl(.009, .046, 0, .0085, .0014, 'dfe5e8', METAL, 18); s.cyl(.009, .0474, 0, .006, .0003, '7fd9ff', GLOW, 18); s.loft([(.004, .0512, 0), (.0095, .0508, 0), (.015, .0502, 0)], [(.0006, .0004), (.0024, .0013), (.0012, .0008)], 'f4f6f6', METAL, 8)
s = new("Home_13_2")  # a pressure house of three linked shells
for x, z, r in ((-.011, 0, .0105), (.0095, .005, .0088), (.006, -.0105, .0072)): s.dome(x, -.004, z, r, r * 1.02, 'c9d2d8', METAL, 14, 5); s.lathe(x, .0008, z, [(r * .99, 0), (r * .95, .0026)], '7fd9ff', GLOW, 14)
s.loft([(-.006, .003, .001), (.006, .003, .004)], [.0032] * 2, 'eef2f3', METAL, 8); s.loft([(.0085, .003, .002), (.0065, .003, -.007)], [.0028] * 2, 'eef2f3', METAL, 8); s.box(-.011, -.003, .0102, .0046, .0072, .002, '3a4a56', GLASS); s.rod((-.011, .006, 0), (-.011, .0185, 0), .0004, 'eef2f3', METAL, n=4)
s = new("Mark_13_0")  # the foot of a sky cable
s.lathe(0, -.014, 0, [(.0265, 0), (.0235, .0165), (.0125, .0235), (.0062, .046), (.0046, .058)], 'c3ccd2', METAL, 20); s.lathe(0, .0165 - .014, 0, [(.0245, 0), (.0242, .0022)], '7fd9ff', GLOW, 24)
for i in range(6): a = tau * i / 6; s.loft([(cos(a) * .03, -.012, sin(a) * .03), (cos(a) * .0165, .026, sin(a) * .0165), (cos(a) * .005, .058, sin(a) * .005)], [.0026, .0018, .001], 'f1f4f5', METAL, 6, fine=2)
[s.rod((cos(a) * .0012, .056, sin(a) * .0012), (cos(a) * .0009, .33, sin(a) * .0009), .00045, 'e8f6ff', GLOW, n=4) for a in (0, tau / 3, 2 * tau / 3)]; s.lathe(0, .134, 0, [(.001, 0), (.0042, .0022), (.0042, .0072), (.001, .0095)], 'f1f4f5', METAL, 12); s.lathe(0, .232, 0, [(.001, 0), (.0032, .0018), (.0032, .0056), (.001, .0074)], 'f1f4f5', METAL, 12)
s = new("Mark_13_1")  # a landing field with a ship upon it
s.cyl(0, -.012, 0, .0245, .0142, 'aab4ba', METAL, 24); s.cyl(0, .0022, 0, .0205, .0004, '4a565e', METAL, 24); s.lathe(0, .0024, 0, [(.0172, 0), (.0172, .0004), (.0158, .0004)], 'ffd76a', GLOW, 24)
s.loft([(0, .0088, -.0145), (0, .0078, -.004), (0, .0072, .006), (0, .0066, .0162)], [(.0038, .0024), (.0056, .0034), (.0036, .0026), (.0004, .0004)], 'f1f4f5', METAL, 10, fine=2)
for q in (-1, 1): s.add([(q * .004, .0075, -.004), (q * .004, .0078, -.0125), (q * .0165, .0072, -.0145), (q * .0165, .0072, -.0115)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'c3ccd2', METAL, sheet=True); s.cyl(q * .0036, .0022, -.006, .0005, .004, '4a565e', METAL, 5); s.box(q * .0215, .0022, .006, .0032, .0115, .0032, 'dfe5e8', METAL); s.box(q * .0215, .0137, .006, .0036, .0012, .0036, '7fd9ff', GLOW)
s.box(0, .0098, .0052, .0028, .0012, .0042, '2c4a5e', GLASS)

# ---------------------------------------------------------------- 14 Galactic: crystal, light and things that float
def crystal(s, x, y, z, r, h, col, lean=0, code=GLASS, n=6):
    with s.push(x, y, z, s.rng.random() * 3, 1, lean, lean * .6): s.lathe(0, 0, 0, [(r * .78, 0), (r, h * .3), (r * .72, h * .78), (.0003, h)], col, code, n, False)
s = new("Home_14_0"); crystal(s, 0, -.014, 0, .0165, .225, '9d8fe0'); [crystal(s, cos(a) * .0155, -.014, sin(a) * .0155, .0082, h, c, 0) for a, h, c in ((.4, .11, 'b9a8f2'), (2.3, .145, '86a4ea'), (4.4, .09, 'c9b8f6'))]
for y, k in ((.092, .0245), (.138, .0195)): s.loft([(cos(tau * i / 28) * k, y + .003 * sin(tau * i / 28), sin(tau * i / 28) * k) for i in range(29)], [.0009] * 29, 'ffe9a8', GLOW, 5)
s = new("Home_14_3")  # a spire that stands on nothing
s.lathe(0, -.014, 0, [(.0175, 0), (.0155, .0185), (.0062, .026), (.0003, .034)], 'e9e4f6', METAL, 14); s.cyl(0, .02, 0, .0022, .024, 'ffe9a8', GLOW, 8, .0004); s.lathe(0, .036, 0, [(.0003, 0), (.0132, .026), (.0118, .058), (.0052, .118), (.0003, .152)], 'a99be8', GLASS, 14); s.lathe(0, .0605, 0, [(.0136, 0), (.0152, .0014), (.0136, .0028)], 'ffe9a8', GLOW, 20)
s = new("Home_14_1")  # petals round a lit court
for i in range(6): a = tau * i / 6; s.loft([(cos(a) * .0095, -.014, sin(a) * .0095), (cos(a) * .0165, .016, sin(a) * .0165), (cos(a) * .0142, .036, sin(a) * .0142), (cos(a) * .0062, .052, sin(a) * .0062)], [(.0072, .0032), (.0088, .0032), (.0062, .0024), (.0006, .0005)], ['d8d0f2', 'c3b6ee'][i % 2], GLASS, 8, up=(cos(a + pi / 2), 0, sin(a + pi / 2)), fine=2)
s.blob(0, .0245, 0, .0056, 'ffe9a8', GLOW, 1, 16); s.cyl(0, -.012, 0, .0205, .0132, 'e9e4f6', PLASTER, 18)
s = new("Home_14_2")  # a pearl on a stem over its garden
s.cyl(0, -.012, 0, .0155, .0134, 'e9e4f6', PLASTER, 16); s.lathe(0, .0014, 0, [(.0148, 0), (.0004, .0006)], '6aa38a', LEAF, 14); s.lathe(0, 0, 0, [(.0042, 0), (.0014, .0085), (.0016, .0145), (.0046, .0185)], 'd8d0f2', METAL, 10); s.blob(0, .0258, 0, .0092, 'cdbff4', GLASS, .86, 16); s.lathe(0, .0252, 0, [(.0093, 0), (.0112, .0006), (.0093, .0012)], 'ffe9a8', GLOW, 20); [s.blob(cos(a) * .0105, .0028, sin(a) * .0105, .0024, '7ab894') for a in (.5, 1.9, 3.2, 4.8)]
s = new("Mark_14_0")  # a gate: a standing ring with another sky inside
s.box(0, -.014, 0, .05, .0168, .024, 'e4def2', PLASTER); s.box(0, .0028, 0, .036, .0024, .018, 'f1eefa', PLASTER); R = .0285; s.loft([(cos(tau * i / 36) * R, .0345 + sin(tau * i / 36) * R, 0) for i in range(37)], [(.0042, .0036)] * 37, 'cfc6ea', METAL, 9); s.loft([(cos(tau * i / 36) * (R - .0038), .0345 + sin(tau * i / 36) * (R - .0038), 0) for i in range(37)], [.0011] * 37, 'ffe9a8', GLOW, 5)
s.sheet([(cos(tau * i / 28) * (R - .004), .0345 + sin(tau * i / 28) * (R - .004), 0) for i in range(28)], [tuple(range(28))], '6f7ff0', GLOW, (0, 0, 1)); s.sheet([(cos(tau * i / 28) * (R - .004), .0345 + sin(tau * i / 28) * (R - .004), -.0006) for i in range(28)], [tuple(range(28))], '6f7ff0', GLOW, (0, 0, -1)); [s.box(cos(a) * R, .0345 + sin(a) * R - .0024, 0, .0062, .0048, .0098, 'f1eefa', METAL) for a in [tau * i / 8 for i in range(8)]]
s = new("Mark_14_1")  # a floating crystal over four horns
s.cyl(0, -.012, 0, .0195, .0142, 'e4def2', PLASTER, 20); [s.loft([(cos(a) * .0172, 0, sin(a) * .0172), (cos(a) * .0195, .0165, sin(a) * .0195), (cos(a) * .0105, .0295, sin(a) * .0105)], [.0026, .0018, .0003], 'cfc6ea', METAL, 7, fine=2) for a in (pi / 4, 3 * pi / 4, 5 * pi / 4, 7 * pi / 4)]
s.moving(BOB, .0022, 1.1); s.lathe(0, .0185, 0, [(.0002, 0), (.0082, .0145), (.0002, .034)], '8fb4ff', GLASS, 6, False); s.lathe(0, .0325, 0, [(.0096, 0), (.0112, .0006), (.0096, .0012)], 'ffe9a8', GLOW, 18); s.still()

# ---------------------------------------------------------------- public buildings in the dress of their age
# <building>_a for the first four ages, _c for the Late Middle and Early Modern, _d for the Industrial and Information, _e
# for all that follows. The ages between wear the model of the same name in works.glb.
def flag(s, x, y, z, h, c='b5392f'): s.rod((x, y, z), (x, y + h, z), .0005, OAK, WOOD, n=5); s.box(x + .0036, y + h - .0046, z, .0068, .0042, .0004, c, THATCH)
def crowd_of_goods(s, spots):
    for i, (x, z) in enumerate(spots): [s.lathe(x, 0, z, [(.0022, 0), (.003, .0028)], 'a5803f', THATCH, 8), s.blob(x, .0032, z, .0026, ['c8502c', '7f9d3c', 'e0b84a', '8c4a7a'][i % 4], PLAIN, .7, 7)][0]

s = new("Market_a")  # hides on poles over mats, baskets and pots
for x, z, w, d, yaw, c in ((-.0135, -.009, .018, .015, .1, 'c99a5c'), (.0125, -.0105, .017, .014, -.2, 'b5633c'), (-.011, .0125, .017, .013, -.15, 'e0cfa4'), (.0135, .011, .016, .014, .25, '7d8c5a')):
    with s.push(x, 0, z, yaw):
        for q in (-1, 1):
            for e in (-1, 1): s.rod((q * w * .46, -.006, e * d * .46), (q * w * .46, .0125 + .0035 * (e < 0), e * d * .46), .0006, BARK, WOOD, n=5)
        s.add([(-w / 2, .0162, -d / 2), (w / 2, .0162, -d / 2), (w / 2, .0125, d / 2), (-w / 2, .0125, d / 2), (0, .0138, 0)], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (4, 1, 0), (4, 2, 1), (4, 3, 2), (4, 0, 3)], c, THATCH, sheet=True)
        s.box(0, .0002, 0, w * .8, .0008, d * .7, 'a8874e', THATCH); crowd_of_goods(s, [(-w * .25, 0), (w * .05, d * .12), (w * .28, -d * .1)])
pots(s, 0, .001, n=5)
s = new("Market_c")  # a cloth hall: open arches below, a steep roof and a clock turret
s.box(0, -.014, 0, .058, .0155, .032, 'b8ab92', STONE)
for i in range(7): x = -.0255 + .0085 * i; [s.box(x, .0015, z, .0016, .0105, .0016, 'd8ccb2', STONE) for z in (-.0145, .0145)]
s.box(0, .0015, 0, .05, .0105, .022, '4a3a2e', PLAIN); s.box(0, .012, 0, .058, .0115, .032, 'dcb27a', FACADE); s.box(0, .0118, 0, .0595, .0012, .0335, 'efe3c8', STONE); s.hip(0, .0235, 0, .058, .0165, .032, '8a3a2c', TILE, over=.08, ridge=.7)
s.box(0, .03, 0, .0095, .0195, .0095, 'e8d9b8', STONE); s.lathe(0, .0495, 0, [(.0074, 0), (.0056, .0052), (.0024, .0082), (.0018, .0125), (.0002, .0205)], '5f8f7c', METAL, 8); [s.cyl(0, .0435, q * .0049, .0026, .0004, 'f7f0dc', PLASTER, 12) for q in (1,)]; s.box(0, .0425, .005, .0044, .0044, .0004, 'f7f0dc', PLASTER)
for i in range(5): s.gable(-.022 + .011 * i, .0262, .0122, .0052, .0045, .0062, '8a3a2c', TILE, over=.1)
s = new("Market_d")  # an iron market hall: a barrel of glass between brick ends
s.box(0, -.014, 0, .062, .0225, .04, 'a85c44', FACADE); s.box(0, .0085, 0, .0632, .0012, .0412, 'e6dcc6', STONE); n = 12
for q in range(8):
    z = -.0185 + .0053 * q
v = [(-cos(pi * i / n) * .0195, .0095 + sin(pi * i / n) * .0205, z) for z in (-.0295, .0295) for i in range(n + 1)]
with s.push(0, 0, 0, pi / 2):
    s.add(v, [(i, i + 1, i + n + 2, i + n + 1) for i in range(n)], '9cc4cc', GLASS, smooth=True)
    for q in range(8): z = -.0295 + .059 * q / 7; s.loft([(-cos(pi * i / n) * .0199, .0095 + sin(pi * i / n) * .0209, z) for i in range(n + 1)], [.0006] * (n + 1), '3d5a52', METAL, 4)
    for q in (-1, 1): s.sheet([(-cos(pi * i / n) * .0195, .0095 + sin(pi * i / n) * .0205, q * .0296) for i in range(n + 1)], [tuple(range(n + 1))], 'b7d4d8', GLASS, (0, 0, q)); s.box(0, 0, q * .0312, .0135, .0125, .0036, 'e6dcc6', STONE); s.box(0, .0008, q * .0332, .0085, .0088, .0006, DARK, GLASS)
s.box(0, .0095, .0212, .03, .0034, .0008, 'd8a23c', METAL)
s = new("Market_e")  # white shells over a glowing floor
s.cyl(0, -.012, 0, .029, .0132, 'dfe4e3', PLASTER, 28); s.lathe(0, .0013, 0, [(.0262, 0), (.0262, .0006), (.0004, .0007)], '58d8e8', GLOW, 28)
for i in range(5):
    a = tau * i / 5
    with s.push(cos(a) * .0145, .001, sin(a) * .0145, -a): s.lathe(0, 0, 0, [(.0012, 0), (.0009, .012), (.0035, .0152), (.0115, .0182), (.0122, .0186), (.0112, .0192), (.0004, .0174)], 'f6f7f4', PLASTER, 18)
s.lathe(0, .001, 0, [(.0016, 0), (.0012, .0185), (.0045, .0225), (.0142, .0262), (.0148, .0268), (.0135, .0276), (.0004, .0252)], 'f6f7f4', PLASTER, 22); s.lathe(0, .0262, 0, [(.0149, 0), (.0149, .0007)], '8fe6ff', GLOW, 22)

s = new("Library_a")  # the house of the keepers: carved posts, painted walls, a roof of thatch
s.cyl(0, -.014, 0, .0165, .0265, 'd3a878', PLASTER, 16); s.lathe(0, .0125, 0, [(.0225, -.0032), (.0125, .0092), (.0006, .0195)], 'b99a54', THATCH, 16, jitter=.08); s.lathe(0, .0312, 0, [(.0024, 0), (.0008, .0062)], 'b5482f', WOOD, 7); s.box(0, 0, .0162, .0068, .0102, .0016, DARK, PLAIN)
for i in range(10): a = tau * i / 10; s.box(cos(a) * .0168, .005, sin(a) * .0168, .0009, .0026, .0046, ['b5482f', '2f5f6c', 'e2c37a'][i % 3], PLASTER, yaw=-a)
for a in (.9, 1.35, 1.8, 2.25): x, z = cos(a) * .026, sin(a) * .026; s.cyl(x, -.006, z, .0017, .0225, OAK, WOOD, 7); [s.blob(x, .0035 + .0045 * i, z, .0023, ['b5482f', 'e2c37a', '2f5f6c'][i % 3], WOOD, .8, 7) for i in range(3)]
s = new("Library_c")  # a rotunda under a copper dome
s.box(0, -.014, 0, .046, .0172, .046, 'cfc3ab', STONE); s.cyl(0, .0032, 0, .0185, .0195, 'eadfc6', FACADE, 24); [s.column(cos(tau * i / 14) * .0212, .0032, sin(tau * i / 14) * .0212, .0012, .0172, 'f4ecdb', 8) for i in range(14)]
s.lathe(0, .0204, 0, [(.0232, 0), (.0232, .0026), (.0205, .003)], 'efe5cf', STONE, 28); s.dome(0, .0232, 0, .0182, .0175, '6fa694', METAL, 26, 8); s.cyl(0, .0402, 0, .0034, .0062, 'f4ecdb', STONE, 10); s.dome(0, .0464, 0, .0036, .004, '6fa694', METAL, 12, 4)
s.stairs(0, -.004, .0255, .016, .0075, .0072, 4, 'cfc3ab') if hasattr(s, 'stairs') else None; s.gable(0, .0192, .0215, .0165, .006, .008, 'efe5cf', STONE, over=.05); door(s, 0, .0032, .0188, .0052, .0112, '4a2f22')
s = new("Library_d")  # a long hall of tall windows, with a block of glass behind it
s.box(0, -.014, .004, .058, .0405, .026, 'd9cdb4', STONE); s.box(0, .0265, .004, .0605, .0026, .0285, 'efe7d4', STONE); s.box(0, -.014, .004, .061, .0175, .029, 'b9ac92', STONE)
for i in range(7): x = -.0246 + .0082 * i; s.box(x, .0062, .0172, .0046, .0152, .0008, '35505c', GLASS); s.cyl(x + .0041, .0035, .0178, .0009, .0215, 'f4ecdb', STONE, 7) if i < 6 else None
s.box(0, -.014, -.0165, .044, .0605, .0165, '7fa3b0', GLASS); [s.box(0, .006 + .0092 * i, -.0165, .0446, .001, .0171, 'e4e8e6', METAL) for i in range(5)]; s.box(0, .0465, -.0165, .046, .0016, .018, 'e4e8e6', METAL)
s.stairs(0, -.004, .0225, .024, .0085, .0075, 5, 'cfc3ab') if hasattr(s, 'stairs') else None
s = new("Library_e")  # leaves of glass stacked about a shining core
s.cyl(0, -.012, 0, .024, .0138, 'dfe5e6', PLASTER, 26); s.cyl(0, .0015, 0, .0034, .06, '7fe0ff', GLOW, 12)
for i in range(7): a = i * .62; s.lathe(cos(a) * .0042, .006 + .0078 * i, sin(a) * .0042, [(.0004, .0004), (.0195 - .0013 * i, 0), (.02 - .0013 * i, .0007), (.0195 - .0013 * i, .0014), (.0004, .0018)], ['eef3f3', 'bfe0e6'][i % 2], GLASS if i % 2 else PLASTER, 22)

s = new("Granary_a")  # bins of wattle on stilts
for x, z, k_ in ((-.0125, -.006, 1), (.0115, -.0085, .88), (.0015, .0125, .8)):
    with s.push(x, 0, z, 0, k_):
        for i in range(5): a = tau * i / 5; s.rod((cos(a) * .0068, -.006, sin(a) * .0068), (cos(a) * .0068, .0065, sin(a) * .0068), .0008, BARK, WOOD, n=5)
        s.cyl(0, .0058, 0, .0092, .0009, OAK, WOOD, 12); s.lathe(0, .0066, 0, [(.0076, 0), (.0088, .0052), (.0074, .0105)], 'b98f5c', THATCH, 14); s.lathe(0, .0166, 0, [(.0118, -.0024), (.0062, .0052), (.0005, .0115)], 'c2a262', THATCH, 14, jitter=.1); s.box(0, .009, .0084, .0036, .0042, .0008, DARK, PLAIN)
s.rod((-.0125, -.004, .009), (-.0125, .009, .003), .0007, OAK, WOOD, n=5); pots(s, .0135, .0085, n=4)
s = new("Granary_c")  # a tall store with its hoist in the gable
s.box(0, -.014, 0, .026, .0455, .042, 'b0583f', FACADE); s.gable(0, .0315, 0, .026, .0205, .042, '4d4a4c', TILE, over=.05); ends(s, .026, .0315, .042, .0205, 'b0583f', STONE)
for y in (.0035, .0125, .0215, .031, .0395): s.box(0, y, .0213, .0056, .0062, .0008, '3a5c4a', WOOD); [s.box(q * .0085, y + .001, .0213, .0032, .004, .0008, '3a5c4a', WOOD) for q in (-1, 1)] if y < .03 else None
s.box(0, .0475, .0235, .0022, .0022, .0082, OAK, WOOD); s.rod((0, .0478, .0268), (0, .0195, .0268), .0003, DARK, WOOD, n=4); s.box(0, .016, .0268, .0036, .0036, .0036, 'c9a86a', THATCH); s.box(0, 0, 0, .0268, .0014, .0428, 'e2d3b2', STONE)
s = new("Granary_d")  # a row of concrete silos under one head house
for i in range(4):
    for z in (-.0062, .0062): s.cyl(-.0195 + .0125 * i, -.014, z, .0064, .062, 'd8d5cb', PLASTER, 16)
s.box(-.0008, .0475, 0, .052, .0082, .0125, 'c3c0b5', PLASTER); s.box(.0285, -.014, 0, .0125, .083, .0165, 'cbc7bb', FACADE); s.box(.0285, .069, 0, .0135, .0014, .0175, '8d8a80', METAL); s.rod((.0285, .066, 0), (-.0235, .0585, 0), .0012, '8d979e', METAL, n=6); s.box(-.0285, -.012, .002, .0085, .0195, .0195, '9a5a44', FACADE)
s = new("Granary_e")  # towers where the crop grows on every floor
for x, z, h in ((-.012, -.005, .058), (.0115, -.0085, .046), (.002, .0125, .034)):
    s.cyl(x, -.012, z, .0098, .0135, 'e4e9e7', PLASTER, 18); s.cyl(x, .001, z, .0084, h, 'a9d8c4', GLASS, 18); [s.cyl(x, .003 + .0068 * i, z, .0091, .0012, '5fae4c', LEAF, 18) for i in range(int(h / .0068))]; s.lathe(x, h, z, [(.0096, 0), (.0088, .003), (.0003, .0056)], 'f2f5f3', PLASTER, 18); s.cyl(x, .0012, z, .0024, h, 'ff9be0', GLOW, 8)

s = new("Workshop_a")  # a lean-to, a fire and the stones they strike
for x in (-.0125, 0, .0125): s.rod((x, -.006, .0062), (x, .0165, .0062), .0009, BARK, WOOD, n=5); s.rod((x, -.006, -.0125), (x, .0085, -.0125), .0009, BARK, WOOD, n=5)
s.add([(-.0165, .0082, -.0165), (.0165, .0082, -.0165), (.0165, .0182, .0092), (-.0165, .0182, .0092)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'b79a58', THATCH, sheet=True); s.box(0, .001, -.0118, .026, .0082, .0012, '8f7650', THATCH)
s.lathe(.0085, -.002, .0165, [(.0062, 0), (.0066, .0042), (.0042, .0098), (.0022, .0125)], 'a8623c', PLASTER, 11); s.box(.0085, .0005, .0228, .0036, .0036, .001, 'ff8a2c', GLOW); [s.rock(-.0095 + .0052 * i, -.001, .0135 + .002 * (i % 2), .0044, .0042, .004, '9a948a') for i in range(3)]; pots(s, -.013, -.004, n=4)
s = new("Workshop_c")  # a master's shop: wide doors, a tall chimney and timber stacked outside
s.box(0, -.014, 0, .04, .0285, .026, 'b2674a', FACADE); s.gable(0, .0145, 0, .026, .0155, .04, '5a5f66', TILE, yaw=pi / 2, over=.08); s.box(0, .0005, 0, .041, .002, .027, 'e2d3b2', STONE)
for x in (-.0125, 0, .0125): s.box(x, 0, .0133, .0085, .0098, .0008, '4f6a58' if x else '3a2a22', WOOD)
s.box(-.0165, -.01, -.0085, .0062, .0545, .0062, 'a0573e', STONE); s.box(-.0165, .0445, -.0085, .0074, .0016, .0074, 'e2d3b2', STONE); [s.rod((.0245, .001 + .0024 * i, -.0105), (.0245, .001 + .0024 * i, .0105), .0012, OAK, WOOD, n=6) for i in range(4)]; s.box(0, .021, .0125, .0075, .0055, .0065, 'e2d3b2', FACADE); s.gable(0, .0265, .0125, .0075, .004, .0075, '5a5f66', TILE)
s = new("Workshop_d")  # a shed with a saw of north lights
s.box(0, -.014, 0, .056, .0265, .036, '8f9a9c', METAL)
for i in range(5): x = -.0224 + .0112 * i; s.add([(x - .0056, .0125, -.018), (x + .0056, .0125, -.018), (x - .0056, .0215, -.018), (x - .0056, .0125, .018), (x + .0056, .0125, .018), (x - .0056, .0215, .018)], [(0, 2, 1), (3, 4, 5), (1, 2, 5, 4), (0, 3, 5, 2)], 'c25a3c', METAL); s.box(x - .0057, .0132, 0, .0006, .0072, .034, '8fc0cc', GLASS)
s.box(-.014, 0, .0183, .0115, .0098, .0008, 'd8a23c', METAL); s.box(.012, 0, .0183, .0115, .0098, .0008, 'd8a23c', METAL); s.cyl(.0235, -.01, -.0215, .0026, .056, 'c9cecd', METAL, 12, .0022); s.cyl(.0165, -.01, -.0215, .0026, .046, 'c9cecd', METAL, 12, .0022)
s = new("Workshop_e")  # a fabricator: arms at work over a lit bed
s.box(0, -.014, 0, .05, .0195, .036, 'dfe3e2', METAL, top=.97); s.box(0, .0055, 0, .036, .0008, .024, 'ffb04a', GLOW); s.box(0, .0025, .0182, .044, .0014, .0006, '58d8e8', GLOW)
for x in (-.0195, .0195): s.box(x, .0055, 0, .0036, .0245, .0062, 'f1c04a', METAL)
s.box(0, .0285, 0, .044, .0034, .0052, 'f1c04a', METAL)
for x, y in ((-.0085, .0115), (.0065, .0142)): s.rod((x, .0285, 0), (x + .002, .02, .002), .0014, '4a5358', METAL, n=7); s.rod((x + .002, .02, .002), (x, y, 0), .0009, '4a5358', METAL, n=7); s.blob(x, y, 0, .0011, 'bff4ff', GLOW, 1, 7)
s.box(.002, .0062, 0, .0145, .0048, .0095, 'aeb8ba', METAL)

s = new("Barracks_a")  # tents and spears inside a fence of stakes
for i in range(26): a = tau * i / 26; (s.rod((cos(a) * .0275, -.008, sin(a) * .0275), (cos(a) * .0272, .0098 + s.rng.uniform(-.001, .0014), sin(a) * .0272), .0011, s.rng.choice([OAK, BARK, '6b4f35']), WOOD, .0004, 5) if i not in (6, 7) else None)
for x, z, y in ((-.0115, -.0085, .3), (.0125, -.006, -.4), (-.0025, .0115, 1.2)):
    with s.push(x, 0, z, y): s.gable(0, -.0008, 0, .0125, .0125, .0155, s.rng.choice([HIDE, '8a6446', 'b99a74']), THATCH, over=0); s.box(0, 0, .008, .0036, .0078, .0006, DARK, PLAIN)
for q in range(4): s.rod((.0105 + .0016 * q, 0, .013), (.0125 + .0009 * q, .0165, .0112), .0004, OAK, WOOD, n=4)
s = new("Barracks_c")  # a gate, two long wings and a flag
for q in (-1, 1): s.box(q * .0185, -.014, 0, .0235, .0285, .02, 'e3cf9e', FACADE); s.hip(q * .0185, .0145, 0, .0235, .0092, .02, '7a3a2c', TILE, over=.08)
s.box(0, -.014, .001, .0155, .0365, .024, 'c9b48a', STONE); s.box(0, 0, .0132, .0068, .0118, .0008, DARK, PLAIN); s.box(0, .0225, .001, .0168, .0014, .0252, 'efe3c4', STONE); [s.box(x, .0239, z, .0026, .0028, .0026, 'c9b48a', STONE) for x in (-.007, 0, .007) for z in (-.0105, .0125)]; flag(s, 0, .0239, .001, .0195)
for q in (-1, 1): s.lathe(q * .0295, -.012, .0095, [(.0052, 0), (.0046, .0305)], 'c9b48a', STONE, 12); s.lathe(q * .0295, .0185, .0095, [(.0062, 0), (.0002, .0095)], '7a3a2c', TILE, 12)
s = new("Barracks_d")  # round-backed huts of iron, a yard and a mast
for x in (-.0185, 0, .0185):
    v = [(x - cos(pi * i / 10) * .0078, sin(pi * i / 10) * .0088, z) for z in (-.0165, .0165) for i in range(11)]; s.add(v, [(i, i + 1, i + 12, i + 11) for i in range(10)], '6f7a55', METAL, smooth=True)
    for q in (-1, 1): s.sheet([(x - cos(pi * i / 10) * .0078, sin(pi * i / 10) * .0088, q * .0166) for i in range(11)], [tuple(range(11))], '8a9468', METAL, (0, 0, q))
    s.box(x, 0, .017, .0036, .0062, .0006, DARK, PLAIN); s.box(x, -.012, 0, .0165, .0122, .0345, '9b9a93', PLASTER)
flag(s, .0285, 0, .0165, .026, '3f6d9a'); s.box(-.0295, -.006, .008, .0052, .0195, .0052, '7d6a4a', WOOD); s.box(-.0295, .0135, .008, .0075, .0044, .0075, '6f7a55', METAL)
s = new("Barracks_e")  # low armour, a mast and lit doors
s.lathe(0, -.012, 0, [(.0285, 0), (.0275, .0125), (.0185, .021), (.0004, .0238)], '56606a', METAL, 8, smooth=False)
for i in range(4): a = pi / 4 + pi / 2 * i; s.box(cos(a) * .0222, .001, sin(a) * .0222, .0042, .0072, .0085, '3c444c', METAL, yaw=-a); s.box(cos(a) * .0246, .0015, sin(a) * .0246, .0006, .0052, .0058, 'ff7a4a', GLOW, yaw=-a)
s.cyl(0, .011, 0, .0062, .0052, '7a858e', METAL, 8); s.rod((0, .016, 0), (0, .042, 0), .0008, 'c9cecd', METAL, n=6); s.lathe(0, .029, 0, [(.0004, 0), (.0042, .0016), (.0046, .0022)], 'c9cecd', METAL, 12); s.blob(0, .0425, 0, .0011, 'ff5a4a', GLOW, 1, 7)

s = new("Smelter_a")  # two shaft furnaces with bellows, charcoal and ingots
for x, z, k_ in ((-.0095, -.004, 1), (.0095, -.0065, .85)):
    with s.push(x, 0, z, 0, k_): s.lathe(0, -.006, 0, [(.0088, 0), (.0082, .012), (.0052, .0225), (.0044, .0285)], 'a8623c', PLASTER, 14); s.cyl(0, .0222, 0, .0036, .0006, 'ff9a3c', GLOW, 12); s.box(0, 0, .0076, .0044, .0048, .0016, 'ff7a24', GLOW); [s.box(q * .0034, 0, .0082, .0016, .0062, .0016, '7d4a30', PLASTER) for q in (-1, 1)]; s.blob(0, .0015, .0145, .0032, '6b4f35', FUR, .7, 8); s.rod((0, .0015, .0095), (0, .0015, .0125), .0009, BARK, WOOD, n=5)
s.lathe(.0015, -.002, .0185, [(.0075, 0), (.0045, .0042), (.0004, .0062)], '2c2622', EARTH, 10); [s.box(.0145 + .0002 * i, .0002 + .0014 * (i // 3), .0125 + .003 * (i % 3), .0052, .0012, .0022, 'c98a3c', METAL) for i in range(6)]
for x in (-.0195, .0195): s.rod((x, -.006, -.014), (x, .0245, -.014), .0009, BARK, WOOD, n=5); s.rod((x, -.006, .006), (x, .0285, .006), .0009, BARK, WOOD, n=5)
s.add([(-.0215, .0235, -.0165), (.0215, .0235, -.0165), (.0215, .029, .0002), (-.0215, .029, .0002)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'a08a50', THATCH, sheet=True)
s = new("Smelter_d")  # a furnace of steel with its skip hoist and stack
s.box(0, -.014, 0, .046, .0265, .026, '8a5644', FACADE); s.lathe(-.0095, .0095, 0, [(.0088, 0), (.0102, .0085), (.0062, .0255), (.0046, .034)], '6a6f72', METAL, 16); s.rod((.0145, .0065, 0), (-.0085, .044, 0), .0016, '4a5054', METAL, n=6); s.cyl(.0175, -.01, -.0085, .0034, .0685, 'a5644c', STONE, 14, .0024); s.cyl(.0175, .0565, -.0085, .0027, .0016, 'e6dcc6', STONE, 14); s.box(-.0095, 0, .0133, .0082, .0082, .0008, 'ff7a24', GLOW); s.box(.0095, 0, .0133, .0082, .0092, .0008, DARK, GLASS)

if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles")
    if '--list' in sys.argv: print({s.name: s.tris() for s in S})
    bake(S, 14)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/ages.glb"), S)
