"""The seat of every people, in its own style and colours, and what only a city state can teach.
Run: python3 tools/palaces.py   (writes art/palaces.glb)"""
import os, random, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
G = 'd9b04a'; LIME = 'efe7d4'; SAND = 'dcc48e'; MUD = 'b98f62'; CLAY = 'b5613c'; OAK = '5b3d24'; STRAW = 'c2a468'; SLATE = '46505c'; WHITE = 'f3efe4'
Y = -.014

def flag(s, x, y, z, h, c):
    s.rod((x, y, z), (x, y + h, z), .0007, OAK, WOOD); s.box(x + .0055, y + h - .007, z, .011, .006, .0005, c)
def door(s, z, w=.01, h=.016, c='2c211c', y=0): s.box(0, y, z, w, h, .001, c)
def crenels(s, w, d, y, c, k=6):
    for i in range(k):
        t = -.5 + (i + .5) / k
        for q in (-1, 1): s.box(t * w, y, q * d / 2, w / k * .5, .004, .003, c, STONE); s.box(q * w / 2, y, t * d, .003, .004, d / k * .5, c, STONE)

def parapet(s, x, y, z, w, d, c, h=.0026, t=.0016, cap=None):
    """A flat roof is walked on: a low wall runs round it, with a coping."""
    for q in (-1, 1): s.box(x, y, z + q * (d - t) / 2, w, h, t, c, PLASTER); s.box(x + q * (w - t) / 2, y, z, t, h, d - 2 * t, c, PLASTER); s.box(x, y + h, z + q * (d - t) / 2, w + t * .6, h * .22, t * 1.6, cap if cap is not None else c, STONE); s.box(x + q * (w - t) / 2, y + h, z, t * 1.6, h * .22, d, cap if cap is not None else c, STONE)
def cavetto(s, x, y, z, w, d, c, a, k=1.):
    """The hollow Egyptian cornice: a roll, a painted band, a flaring lip."""
    s.box(x, y, z, w + .001, .0011 * k, d + .001, c, STONE); s.box(x, y + .0011 * k, z, w + .0002, .0016 * k, d + .0002, a, STONE); s.box(x, y + .0027 * k, z, w + .0024 * k, .0014 * k, d + .0024 * k, c, STONE)
def folk(s, spots, cs=('b8482f', 'd8c9a0', '3f6f8f', '8a5a3a', 'e8e0cc', '6a7a3f')):
    [s.person(x, y, z, .0052, cs[i % len(cs)], i * 1.7) for i, (x, y, z) in enumerate(spots)]
def lamps(s, spots, y, c='3a2c1e'):
    for x, z in spots: s.rod((x, y, z), (x, y + .008, z), .0004, c, WOOD); s.blob(x, y + .0088, z, .0009, 'ffcf70', GLOW, 1.2)
def beds(s, x, y, z, w, d, n, c='5f8a3a', bloom=('d8607a', 'e8d060', 'e8e4da')):
    """Clipped beds with a stone edge and something in flower."""
    s.box(x, y, z, w + .0012, .0009, d + .0012, 'cfc4a8', STONE); s.box(x, y + .0004, z, w, .0012, d, c, LEAF)
    for i in range(n): t = (i + .5) / n - .5; s.blob(x + (t * w if w > d else 0), y + .002, z + (t * d if d >= w else 0), min(w, d) * .3, c, LEAF, .8); s.blob(x + (t * w if w > d else 0) + .0006, y + .002 + min(w, d) * .25, z + (t * d if d >= w else 0), .0007, bloom[i % 3], PLAIN)
def pylon(s, x, z, w, h, d, a, y=-.004):
    s.box(x, y, z, w, h, d, SAND, STONE, top=.86); cavetto(s, x, y + h, z, w * .86, d * .86, SAND, a)
    for r in (-1, 1): s.loft([(x + r * w * .47, y, z + d * .48), (x + r * w * .42, y + h, z + d * .42)], [.0009, .0008], 'e8d3a0', STONE, 6)
    # A king cut in the face of it, and the slots for the flag masts.
    for q in (-.2, .16): s.box(x + q * w, y + h * .3, z + d * .47, w * .09, h * .34, .0012, 'b8955c', STONE, top=.7); s.blob(x + q * w, y + h * .69, z + d * .462, w * .045, 'b8955c', STONE, 1.2, 8); s.box(x + q * w + w * .08, y + h * .52, z + d * .465, w * .13, h * .035, .001, 'b8955c', STONE)
    s.box(x, y + h * .84, z + d * .44, w * .8, h * .05, .001, a, STONE)

def nile(s, a):
    s.box(0, Y, 0, .09, .01, .092, 'd2ba86', STONE); s.box(0, -.004, .0, .074, .0012, .078, 'dcc898', STONE)
    # Wings round a pillared court, a hypostyle hall behind, the king's rooms behind that.
    for q in (-1, 1): s.box(q * .033, -.004, .012, .008, .015, .05, SAND, PLASTER); cavetto(s, q * .033, .011, .012, .008, .05, SAND, a, .7); [s.box(q * .0288, .002, z, .0006, .006, .0026, '3a2c20') for z in np.linspace(-.006, .03, 6)]
    for q in (-1, 1):
        for i in range(5): x, z = q * .0225, -.004 + i * .0085; s.lathe(x, -.004, z, [(.0024, 0), (.0021, .001), (.0017, .0014), (.0021, .004), (.0019, .0115), (.0014, .0122), (.0027, .0146), (.0027, .015)], 'e2cd98', STONE, 12); s.lathe(x, .0076, z, [(.00205, 0), (.0020, .0014)], a, PLAIN, 12)
        s.box(q * .0225, .011, .013, .0046, .002, .043, SAND, STONE); s.box(q * .0262, .013, .013, .0125, .0014, .044, 'c9b078', STONE)
    s.box(0, -.004, -.024, .06, .021, .03, SAND, PLASTER); cavetto(s, 0, .017, -.024, .06, .03, SAND, a); parapet(s, 0, .021, -.024, .058, .028, SAND, .0022)
    s.box(0, -.004, -.026, .034, .034, .02, 'e4cf9c', FACADE); cavetto(s, 0, .03, -.026, .034, .02, SAND, G); s.box(0, .034, -.026, .03, .0016, .016, 'd8c290', STONE)
    for q in (-1, 1): [s.box(q * (.006 + .0065 * i), -.002, -.0086, .0028, .012, .0008, a if i % 2 else 'b0452f') for i in range(4)]; s.rod((q * .012, .0215, -.013), (q * .012, .03, -.013), .0006, OAK, WOOD); s.rod((q * .02, .0215, -.03), (q * .02, .03, -.03), .0006, OAK, WOOD)
    s.sheet([(-.014, .0295, -.0135), (.014, .0295, -.0135), (.014, .0285, -.008), (-.014, .0285, -.008)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'e8e0cc', PLAIN, (0, 1, .2)); [s.rod((q * .013, .021, -.0085), (q * .013, .0285, -.0085), .0005, OAK, WOOD) for q in (-1, 1)]
    s.box(0, -.004, -.0085, .008, .013, .0014, '2c211c'); s.box(0, .009, -.008, .012, .0022, .003, G, METAL)
    for q in (-1, 1):
        pylon(s, q * .021, .042, .024, .036, .0095, a); flag(s, q * .0315, .0, .0485, .052, a); flag(s, q * .012, .0, .0485, .052, G)
        s.lathe(q * .0085, -.004, .0525, [(.0022, 0), (.0022, .0016)], 'c9ab78', STONE, 4); s.lathe(q * .0085, -.0024, .0525, [(.0019, 0), (.0013, .032), (.0002, .0355)], 'c98a68', STONE, 4); s.lathe(q * .0085, .0296, .0525, [(.00135, 0), (.0002, .0036)], G, METAL, 4)
        s.tree(q * .041, -.004, -.034, .024, 'palm'); s.tree(q * .0405, -.004, .034, .02, 'palm')
        # The king sits twice before his own gate.
        s.box(q * .0155, -.004, .0505, .005, .0035, .0042, 'c0a06c', STONE); s.box(q * .0155, -.0005, .0495, .0046, .0055, .0024, 'c0a06c', STONE); s.loft([(q * .0155, .001, .0495), (q * .0155, .0035, .0515), (q * .0155, .0, .0528)], [(.0017, .0014)] * 3, 'c9a873', STONE, 8, fine=2); s.loft([(q * .0155, .003, .05), (q * .0155, .0072, .05), (q * .0155, .0084, .05)], [(.0015, .0011), (.0021, .0012), (.0008, .0008)], 'c9a873', STONE, 9, fine=2); s.blob(q * .0155, .0098, .0502, .0011, 'c9a873', STONE, 1.2, 9); s.box(q * .0155, .0082, .0497, .0032, .0022, .001, a, STONE, top=.7)
    s.box(0, .015, .041, .012, .006, .007, SAND, STONE); cavetto(s, 0, .021, .041, .013, .007, SAND, a, .8); s.box(0, .0165, .0448, .009, .002, .0006, G, METAL)
    s.box(0, -.0032, .012, .016, .0008, .016, '2f7f98', WATER); s.box(0, -.0034, .012, .018, .0008, .018, 'cbb482', STONE); [s.tree(q * .0115, -.003, z, .0085, 'round', '86a552') for q in (-1, 1) for z in (.003, .021)]
    folk(s, ((.004, -.003, .034), (-.005, -.003, .03), (.0, -.003, .058), (-.03, .0145, .02), (.02, .021, -.014)), ('f0ead8', 'e8dcc0', 'd8b070'))
def hellene(s, a):
    s.box(0, Y, 0, .092, .006, .086, 'd8ccb2', STONE); s.box(0, -.008, 0, .086, .0022, .08, LIME, STONE)
    M = 'f0e8d6'; B = 'a8432e'
    # A palace round a peristyle: four roofed ranges, the court open to the sky, a megaron at the back and a pillared porch.
    for x, z, w, d in ((0, -.03, .08, .018), (-.0335, .004, .013, .05), (.0335, .004, .013, .05)):
        s.box(x, -.006, z, w, .0145, d, WHITE, PLASTER); s.box(x, .006, z, w + .0006, .0014, d + .0006, B if w < .02 else a, PLASTER)
        (s.hip if w > d else s.gable)(x, .0085, z, w, .0065, d + .001, CLAY, TILE)
    for i in range(9): x = -.024 + i * .006; s.column(x, -.006, -.018, .00115, .013, M, 9); s.column(x, -.006, .027, .00115, .013, M, 9)
    for q in (-1, 1): [s.column(q * .024, -.006, -.012 + i * .0065, .00115, .013, M, 9) for i in range(6)]; s.box(q * .024, .007, .0045, .0026, .0018, .048, M, STONE); s.loft([(q * .0275, .0105, -.02), (q * .0275, .0105, .028)], [(.004, .0006)] * 2, CLAY, TILE, 6)
    for z in (-.018, .027): s.box(0, .007, z, .051, .0018, .0026, M, STONE); s.box(0, .0086, z, .0535, .0012, .0046, CLAY, TILE)
    s.box(0, -.0058, .0045, .043, .0006, .04, 'cdbb98', STONE); s.box(0, -.0053, .0045, .02, .0004, .02, 'b0885a', TILE)
    # The megaron, two floors, with a painted porch.
    s.box(0, -.006, -.031, .034, .026, .021, M, FACADE); s.gable(0, .02, -.031, .034, .0095, .023, CLAY, TILE); [s.column(x, -.006, -.0175, .0016, .0235, B, 10) for x in (-.012, -.004, .004, .012)]; s.box(0, .0175, -.018, .031, .0028, .005, M, STONE); s.box(0, .0187, -.0153, .0305, .0012, .0006, a, PLAIN); s.sheet([(-.0165, .0204, -.0155), (.0165, .0204, -.0155), (0, .0288, -.0155)], [(0, 1, 2)], '3a6a92', PLAIN, (0, 0, 1)); [s.loft([(x, .0208, -.0148), (x, .0208 + h, -.0148)], [.0008, .0006], G, METAL, 6) for x, h in ((0, .005), (-.004, .0036), (.004, .0036), (-.008, .002), (.008, .002))]; s.lathe(0, .0295, -.0205, [(.0011, 0), (.0005, .002), (.0015, .003), (.0002, .0046)], G, METAL, 8)
    # The front door is a small temple of its own.
    s.temple(0, -.008, .037, .03, .018, .019, M, CLAY, 6, 3); s.stairs(0, -.012, .049, .022, .006, .005, 4, M); [flag(s, q * .019, -.008, .046, .03, a) for q in (-1, 1)]
    s.lathe(0, -.0055, .0045, [(.0052, 0), (.0052, .0024), (.0045, .0024), (.0042, .0012)], M, STONE, 18); s.cyl(0, -.0045, .0045, .0043, .0018, '3f8fb0', WATER, 18); s.lathe(0, -.004, .0045, [(.0009, 0), (.0009, .0028), (.0028, .0044), (.0002, .0048)], M, STONE, 12)
    s.box(.0, -.0058, -.0085, .004, .004, .004, M, STONE); s.loft([(0, -.002, -.0085), (0, .002, -.0085), (.0003, .0055, -.0085)], [(.0011, .0009), (.0012, .001), (.0013, .0009)], G, METAL, 9, fine=2); s.blob(.0003, .0072, -.0085, .0009, G, METAL, 1.2, 9); s.rod((.0014, .005, -.0085), (.0032, .0085, -.0085), .0004, G, METAL); s.rod((.0032, -.002, -.0085), (.0032, .0105, -.0085), .0002, G, METAL)
    [s.tree(q * x, -.008, z, .02, 'cypress') for q in (-1, 1) for x, z in ((.043, .03), (.043, -.036), (.026, .038))]; [s.tree(q * .013, -.0055, .0165, .008, 'olive') for q in (-1, 1)]
    folk(s, ((.008, -.0055, .004), (-.01, -.0055, -.004), (.003, -.0115, .0535), (-.006, -.0115, .0535)), ('f0ead8', B, '3a6a92', 'e8d8b0'))
def mesopotamia(s, a):
    s.box(0, Y, 0, .092, .012, .086, MUD, STONE, top=.97); W = 'c79d6b'; T = mix(a, '2358a8', .7)
    def wall(x, y, z, w, h, d, c, n=8):
        """Mud brick in buttresses and recesses, with stepped battlements."""
        s.box(x, y, z, w, h, d, c, STONE)
        for q in (-1, 1):
            for i in range(n): t = (i + .5) / n - .5; s.box(x + t * w, y, z + q * d / 2, w / n * .52, h * .97, .0016, c, STONE); s.box(x + t * w, y + h, z + q * (d / 2 - .0008), w / n * .55, .0018, .002, c, STONE); s.box(x + t * w, y + h + .0018, z + q * (d / 2 - .0008), w / n * .25, .0014, .002, c, STONE)
            m = max(3, int(n * d / w))
            for i in range(m): t = (i + .5) / m - .5; s.box(x + q * w / 2, y, z + t * d, .0016, h * .97, d / m * .52, c, STONE); s.box(x + q * (w / 2 - .0008), y + h, z + t * d, .002, .0018, d / m * .55, c, STONE); s.box(x + q * (w / 2 - .0008), y + h + .0018, z + t * d, .002, .0014, d / m * .25, c, STONE)
        s.box(x, y + h * .86, z, w + .0022, h * .05, d + .0022, T, TILE)
    wall(0, -.002, -.008, .072, .015, .056, W, 12); wall(0, .013, -.016, .052, .014, .036, 'cda678', 9); wall(0, .027, -.02, .032, .013, .024, 'd4b082', 6); s.box(0, .04, -.02, .016, .009, .012, T, TILE); s.box(0, .049, -.02, .0175, .0013, .0135, G, METAL)
    # Trees and vines on every terrace.
    for i, (x, y, z, h, k) in enumerate(((-.031, .013, .012, .012, 'palm'), (.031, .013, .012, .012, 'palm'), (-.031, .013, -.004, .009, 'round'), (.031, .013, -.004, .009, 'round'), (-.021, .027, -.006, .009, 'palm'), (.021, .027, -.006, .009, 'palm'), (-.021, .027, -.022, .008, 'round'), (.021, .027, -.022, .008, 'round'), (-.0125, .04, -.012, .007, 'round'), (.0125, .04, -.012, .007, 'round'), (-.031, .013, -.024, .011, 'palm'), (.031, .013, -.024, .011, 'palm'))): s.tree(x, y, z, h, k)
    for x, y, z in ((-.018, .013, .0205), (.024, .013, .0205), (-.01, .027, .0025), (.013, .027, .0025)): [s.loft([(x + e * .0022, y + .001, z - .001), (x + e * .0022, y + .0006, z + .001), (x + e * .0024, y - .004 - .001 * e, z + .0013)], [.0009, .0011, .0004], '4f7f38', LEAF, 5) for e in (-1, 0, 1)]
    # The glazed gate, with its beasts in relief, and the stair.
    for q in (-1, 1):
        s.box(q * .0135, -.002, .0225, .0125, .031, .0125, T, TILE); s.box(q * .0135, .029, .0225, .014, .0016, .014, G, STONE)
        for i in range(4): [s.box(q * .0135 + (i - 1.5) * .0034, .0306, .0225 + e * .0058, .0019, .0026, .0019, T, TILE) for e in (-1, 1)]
        for j in range(3):
            for e in (-1, 1): u = q * .0135 + e * .003; v = .003 + j * .0078; s.box(u, v + .001, .0289, .0032, .0014, .0007, 'e8c070', PLASTER); [s.box(u + k, v, .0289, .0005, .0014, .0006, 'e8c070', PLASTER) for k in (-.0011, .0011)]; s.blob(u + .0018, v + .0026, .029, .0007, 'e8c070', PLASTER, 1.1, 7)
        for y in (.0008, .0255): s.box(q * .0135, y, .0289, .0125, .0008, .0006, 'f0e6cc', PLASTER)
        s.loft([(q * .0105, -.002, .0315), (q * .0105, .0008, .0315), (q * .0105, .0022, .033)], [(.0011, .0016), (.0012, .0015), (.0006, .0008)], 'd8cdb4', STONE, 9, fine=2); s.lathe(q * .0105, .003, .0327, [(.0008, 0), (.001, .001), (.0005, .0026)], 'd8cdb4', STONE, 9); s.loft([(q * .0105, .0014, .031), (q * .0105, .0044, .0296)], [(.0004, .001), (.0003, .0015)], 'c9bd9f', STONE, 5)
        lamps(s, ((q * .024, .034), (q * .038, .034)), -.002)
    s.box(0, -.002, .02, .015, .026, .008, T, TILE); s.arch(0, -.002, .0238, .0125, .022, .003, G, TILE); s.box(0, -.002, .0243, .0078, .0135, .001, '231a14'); s.stairs(0, Y, .046, .016, .02, .012, 7, 'd2b184'); [s.box(q * .0095, Y, .046, .002, .009, .02, W, STONE) for q in (-1, 1)]
    folk(s, ((.003, -.002, .0345), (-.02, -.002, .036), (.028, .013, .016), (.0, .0133, .008)), ('b8482f', 'e8dcc0', '3a5a8a'))
def persia(s, a):
    C = 'cbb78f'; M = 'e2d3ac'; s.box(0, Y, 0, .092, .016, .088, C, STONE); s.box(0, .0, 0, .094, .0022, .09, M, STONE)
    for q in (-1, 1): [s.box(q * .0462, -.012 + 0 * i, -.038 + i * .0076, .0012, .0125, .005, 'bfa97e', STONE) for i in range(11)]; [s.box(-.038 + i * .0076, -.012, q * .0442, .005, .0125, .0012, 'bfa97e', STONE) for i in range(11) if q < 0 or abs(i - 5) > 3]
    # The great hall on thirty six bull headed columns, porches on two sides, corner towers.
    s.box(0, .002, -.004, .066, .0024, .058, M, STONE); y = .0044
    for i in range(6):
        for j in range(5):
            x, z = -.0225 + i * .009, .016 - j * .0085
            if j and 0 < i < 5: continue
            s.lathe(x, y, z, [(.0019, 0), (.0015, .0014), (.0011, .0017), (.00095, .0205), (.0014, .0216), (.0011, .024)], 'efe4c8', STONE, 10); s.box(x, y + .0238, z, .0044, .0022, .0014, 'efe4c8', STONE); [s.blob(x + e * .0024, y + .0252, z, .0008, 'efe4c8', STONE, 1, 7) for e in (-1, 1)]
    s.box(0, y, -.009, .037, .026, .034, SAND, FACADE); s.box(0, y + .026, -.004, .055, .0026, .046, '7a4a2c', WOOD); s.box(0, y + .0286, -.004, .057, .0018, .048, a, STONE); s.box(0, y + .0304, -.004, .0585, .0012, .0495, G, METAL); s.box(0, y + .0312, -.004, .055, .0006, .046, 'c0a987', PLASTER); parapet(s, 0, y + .0316, -.004, .056, .047, C, .0026); s.box(0, y + .0316, -.006, .03, .0055, .024, SAND, FACADE); s.box(0, y + .0371, -.006, .0315, .0013, .0255, G, METAL); s.box(0, y + .0382, -.006, .029, .0008, .023, 'c0a987', PLASTER)
    for q in (-1, 1):
        for z in (-.0265, .0185): s.box(q * .0325, .002, z, .0115, .033, .0115, SAND, FACADE); s.box(q * .0325, .035, z, .0125, .0013, .0125, a, STONE); s.push(q * .0325, .0363, z).__enter__(); crenels(s, .011, .011, 0, C, 4); s.stack.pop()
        # The double stair with its procession in relief.
        s.stairs(q * .017, Y, .0475, .02, .006, .016, 9, 'd8c69a'); s.box(q * .017, Y, .0445, .03, .0158, .001, 'd4c194', STONE); [s.box(q * (.006 + i * .0032), Y + .003, .0506, .0012, .0052, .0008, ('b8955c', 'c9a873')[i % 2], STONE, top=.6) for i in range(8)]
        s.box(q * .0072, .002, .035, .0052, .021, .008, SAND, STONE); s.loft([(q * .0072, .002, .0392), (q * .0072, .0095, .0405), (q * .0072, .0135, .0412)], [(.0018, .0018), (.0021, .0022), (.0012, .0014)], 'd8c79f', STONE, 10, fine=2); s.blob(q * .0072, .0155, .0418, .0015, 'd8c79f', STONE, 1.2, 9); s.loft([(q * .0092, .009, .039), (q * .0105, .0165, .0365)], [(.0007, .0024), (.0003, .0012)], 'd8c79f', STONE, 6)
        [s.tree(q * .041, .002, z, .018, 'cypress') for z in (-.002, .03, -.036)]; flag(s, q * .043, .002, .041, .032, a)
    s.box(0, .023, .035, .0195, .003, .0085, SAND, STONE); s.box(0, .026, .035, .021, .0013, .0095, G, STONE)
    folk(s, ((0, .002, .027), (.012, .002, .029), (-.015, .002, .03), (.02, .0065, .021)), (a, 'e8dcc0', '6a3a7a'))
def rome(s, a):
    s.box(0, Y, 0, .092, .01, .086, 'd8cdb6', STONE)
    for y, w, d in ((-.004, .08, .05), (.014, .066, .04)):
        s.box(0, y, -.012, w, .017, d, 'e7dcc6', FACADE); n = 9
        for i in range(n): s.arch(-w / 2 + w * (i + .5) / n, y, -.012 + d / 2 + .001, w / n * .96, .015, .003, LIME, STONE)
        s.box(0, y + .017, -.012, w + .004, .0018, d + .005, LIME, STONE)
    s.hip(0, .033, -.012, .066, .009, .04, CLAY, TILE, ridge=.6); s.dome(0, .033, -.012, .013, .014, a, METAL, 16); s.box(0, -.004, .032, .05, .001, .024, '6f9a44', LEAF); s.box(0, -.003, .032, .012, .001, .018, '3f8fb0', WATER)
    [s.tree(q * .02, -.004, z, .016, 'cypress') for q in (-1, 1) for z in (.026, .038)]; [flag(s, q * .036, .014, .012, .026, a) for q in (-1, 1)]
def byzantium(s, a):
    s.box(0, Y, 0, .086, .01, .08, 'cfc4ae', STONE); s.box(0, -.004, 0, .05, .026, .05, 'd9a987', FACADE); s.dome(0, .024, 0, .017, .015, a, METAL, 20); s.rod((0, .038, 0), (0, .046, 0), .0008, G, METAL)
    for q in (-1, 1):
        s.box(q * .034, -.004, 0, .018, .018, .066, 'd6b195', FACADE); s.gable(q * .034, .015, 0, .018, .006, .066, CLAY, TILE); s.dome(0, .018, q * .025, .013, .011, a, METAL, 14); s.dome(q * .034, .015, .033, .008, .009, G, METAL, 12)
        s.arch(q * .012, -.004, .026, .01, .02, .003, LIME, STONE)
def china(s, a):
    s.box(0, Y, 0, .094, .008, .086, 'c9c1ae', STONE); s.box(0, -.006, -.008, .076, .006, .056, LIME, STONE); s.stairs(0, -.006, .026, .016, .016, .006, 4, WHITE)
    s.colonnade(0, 0, -.008, .062, .038, .016, .0016, 8, 5, 'a8301f'); s.box(0, 0, -.008, .052, .016, .028, 'b23a26', FACADE); s.hip(0, .016, -.008, .066, .011, .042, a, TILE, sweep=.5, ridge=.7)
    s.box(0, .026, -.008, .04, .008, .02, 'b23a26', FACADE); s.hip(0, .034, -.008, .046, .012, .028, a, TILE, sweep=.5, ridge=.75); [s.blob(q * .017, .046, -.008, .0018, G, METAL, 1.4) for q in (-1, 1)]
    for q in (-1, 1): s.box(q * .038, -.006, .022, .011, .012, .026, 'b23a26', FACADE); s.hip(q * .038, .006, .022, .013, .007, .03, a, TILE, sweep=.5)
def japan(s, a):
    s.box(0, Y, 0, .09, .006, .084, 'b9b2a0', STONE); s.box(0, -.008, -.01, .05, .004, .036, OAK, WOOD); s.box(0, -.004, -.01, .042, .014, .028, WHITE, FACADE); s.hip(0, .01, -.01, .056, .016, .042, SLATE, TILE, sweep=.45, ridge=.55); s.gable(0, .02, -.01, .02, .01, .034, SLATE, TILE, yaw=pi / 2)
    for q in (-1, 1):
        s.box(q * .034, -.006, .008, .014, .01, .03, WHITE, FACADE); s.hip(q * .034, .004, .008, .019, .009, .036, SLATE, TILE, sweep=.45); s.rod((q * .02, 0, -.004), (q * .034, 0, .004), .003, OAK, WOOD)
        s.rod((q * .008, -.008, .038), (q * .008, .014, .038), .0014, a, WOOD)
    s.box(0, .013, .038, .024, .002, .003, a, WOOD); s.box(0, .008, .038, .018, .0014, .002, a, WOOD); s.lathe(.022, -.0085, .03, [(.01, 0), (.0002, .001)], '3f8fb0', WATER, 12); s.tree(-.026, -.008, .034, .016, 'round', 'd98aa0')
def korea(s, a):
    s.box(0, Y, 0, .09, .008, .084, 'c4bca8', STONE); s.box(0, -.006, -.01, .064, .006, .044, WHITE, STONE); s.colonnade(0, 0, -.01, .054, .034, .015, .0015, 6, 4, '8e3527'); s.box(0, 0, -.01, .046, .015, .026, '3f7f6c', FACADE)
    s.hip(0, .015, -.01, .06, .009, .04, SLATE, TILE, sweep=.6, ridge=.6); s.box(0, .023, -.01, .036, .007, .018, '3f7f6c', FACADE); s.hip(0, .03, -.01, .044, .012, .026, SLATE, TILE, sweep=.6, ridge=.65); s.box(0, .013, -.01, .05, .002, .03, a, WOOD)
    for i in range(6): s.box(0, -.006, .018 + i * .004, .03, .0006, .001, WHITE, STONE); [s.box(q * .01, -.006, .018 + i * .004, .0016, .004, .0016, LIME, STONE) for q in (-1, 1)]
    for q in (-1, 1): s.box(q * .038, -.006, .012, .01, .01, .044, '8e3527', FACADE); s.hip(q * .038, .004, .012, .012, .006, .046, SLATE, TILE, sweep=.5)
def india(s, a):
    s.box(0, Y, 0, .09, .012, .084, 'c8794f', STONE); s.box(0, -.002, 0, .06, .02, .046, 'd2875a', FACADE); s.colonnade(0, .018, 0, .046, .032, .012, .0012, 6, 4, 'e0a376'); s.box(0, .03, 0, .052, .002, .038, 'd2875a', STONE)
    for x in (-.02, 0, .02): s.dome(x, .032, 0, .0085, .012, a if x else WHITE, METAL, 14, bulge=.22); s.rod((x, .043, 0), (x, .05, 0), .0006, G, METAL)
    for q in (-1, 1):
        for z in (-1, 1): s.cyl(q * .036, -.002, z * .03, .006, .026, 'c8794f', STONE, 8); s.colonnade(q * .036, .024, z * .03, .006, .006, .007, .0006, 2, 2, WHITE, 5); s.dome(q * .036, .031, z * .03, .0055, .008, a, METAL, 10, bulge=.2)
    s.arch(0, -.002, .0245, .016, .024, .004, WHITE, STONE)
def khmer(s, a):
    s.box(0, Y, 0, .094, .004, .088, '3f8fb0', WATER); s.box(0, Y, 0, .078, .012, .072, '9c917e', STONE); s.box(0, -.002, 0, .058, .01, .052, 'a89c86', STONE); s.box(0, .008, 0, .03, .016, .03, 'b0a48c', FACADE)
    P = lambda x, z, y, r, h: s.lathe(x, y, z, [(r, 0), (r * 1.05, h * .2), (r * .92, h * .22), (r * .95, h * .42), (r * .74, h * .44), (r * .74, h * .62), (r * .46, h * .65), (r * .42, h * .82), (.0002, h)], 'b7a98c', STONE, 10)
    P(0, 0, .024, .011, .032); [P(x * .022, z * .019, .008, .0075, .025) for x in (-1, 1) for z in (-1, 1)]; s.rod((0, .055, 0), (0, .062, 0), .001, G, METAL)
    s.box(0, Y, .046, .012, .01, .024, '9c917e', STONE); [s.gable(q * .029, .008, 0, .01, .008, .05, a, TILE) for q in (-1, 1)]
def java(s, a):
    s.box(0, Y, 0, .088, .008, .082, 'a8503a', STONE)
    for y, w, h in ((.004, .046, .008), (.016, .03, .008), (.027, .017, .009)): s.hip(0, y, -.008, w, h, w, '6a5033', THATCH, sweep=.3, ridge=.05)
    s.colonnade(0, -.006, -.008, .036, .036, .012, .0014, 4, 4, OAK); s.rod((0, .034, -.008), (0, .042, -.008), .001, G, METAL)
    for q in (-1, 1): s.box(q * .008, Y, .036, .008, .032, .008, 'b5583c', STONE, top=.45); s.box(q * .03, Y, .036, .032, .016, .004, 'b5583c', STONE); s.box(q * .032, -.006, 0, .014, .009, .026, 'b5583c', FACADE); s.hip(q * .032, .003, 0, .017, .008, .03, a, TILE, sweep=.3)
def islam(s, a):
    s.box(0, Y, 0, .09, .008, .084, 'd9c8a2', STONE); s.box(0, -.006, -.006, .056, .026, .046, 'e6d5ae', FACADE); s.dome(0, .02, -.006, .018, .022, a, METAL, 20, bulge=.2); s.rod((0, .041, -.006), (0, .05, -.006), .0007, G, METAL)
    s.box(0, -.006, .018, .02, .034, .006, a, TILE); s.arch(0, -.006, .022, .014, .028, .003, WHITE, TILE)
    for q in (-1, 1):
        s.lathe(q * .035, -.006, .022, [(.0044, 0), (.0036, .046), (.0054, .047), (.0054, .05), (.0034, .05), (.0034, .056), (.0002, .067)], WHITE, STONE, 12); s.dome(q * .02, .02, .008, .007, .009, a, METAL, 12, bulge=.2); s.arch(q * .018, -.006, .018, .012, .02, .003, LIME, STONE)
    s.box(0, -.0055, .036, .01, .001, .012, '3f8fb0', WATER)
def ottoman(s, a):
    islam(s, a); [s.lathe(q * .037, -.006, -.03, [(.0036, 0), (.003, .05), (.0046, .051), (.0046, .054), (.0028, .054), (.0002, .07)], 'cfd2d4', STONE, 12) for q in (-1, 1)]; [s.dome(x, .014, -.032, .007, .007, '8b98a5', METAL, 12) for x in (-.02, 0, .02)]
def castle(s, a):
    c = 'a8a498'; s.box(0, Y, 0, .078, .02, .07, c, STONE); crenels(s, .078, .07, .006, c, 9); s.box(0, .006, -.008, .032, .032, .028, 'b4afa2', FACADE)
    with s.push(0, .038, -.008): crenels(s, .032, .028, 0, 'b4afa2', 5)
    for x in (-1, 1):
        for z in (-1, 1): s.cyl(x * .038, Y, z * .034, .008, .036, 'b4afa2', STONE, 12); s.lathe(x * .038, .022, z * .034, [(.0098, 0), (.0002, .02)], a, TILE, 12)
        s.cyl(x * .009, Y, .036, .006, .03, 'b4afa2', STONE, 10)
    s.arch(0, Y, .036, .012, .026, .008, c, STONE); flag(s, 0, .038, -.008, .024, a); s.gable(-.024, .006, .006, .016, .012, .03, SLATE, TILE)
def carolingian(s, a):
    s.box(0, Y, 0, .084, .008, .074, 'c4baa4', STONE); s.lathe(-.022, -.006, 0, [(.017, 0), (.017, .026), (.012, .026), (.012, .036), (.0002, .05)], 'd0c4ac', FACADE, 8, False); s.lathe(-.022, .036, 0, [(.0135, 0), (.0002, .015)], a, METAL, 8, False)
    s.box(.02, -.006, 0, .036, .022, .024, 'd6ccb6', FACADE); s.gable(.02, .017, 0, .024, .013, .036, CLAY, TILE, yaw=pi / 2); s.box(.003, -.006, 0, .02, .01, .01, 'd0c4ac', FACADE); flag(s, .036, .016, .01, .026, a)
    [s.arch(.006 + i * .008, -.006, .013, .007, .018, .002, LIME, STONE) for i in range(5)]
def baroque(s, a, wall='efe0bd', roof=SLATE):
    s.box(0, Y, 0, .096, .006, .088, 'c9bfa8', STONE); s.box(0, -.008, -.02, .084, .024, .02, wall, FACADE); s.hip(0, .016, -.02, .084, .01, .021, roof, TILE, ridge=.8); s.box(0, -.008, -.016, .024, .032, .024, wall, FACADE); s.hip(0, .024, -.016, .024, .012, .024, roof, TILE, ridge=.4)
    s.colonnade(0, -.008, -.003, .02, .003, .026, .0011, 6, 2, WHITE); s.sheet([(-.012, .018, .0), (.012, .018, .0), (0, .026, .0)], [(0, 1, 2)], WHITE, STONE, (0, 0, 1))
    for q in (-1, 1): s.box(q * .036, -.008, .006, .013, .022, .036, wall, FACADE); s.hip(q * .036, .014, .006, .013, .009, .037, roof, TILE, ridge=.7); s.box(q * .014, -.008, .03, .016, .001, .016, '6f9a44', LEAF); s.box(q * .014, -.0072, .03, .004, .0012, .014, a, LEAF)
    s.lathe(0, -.008, .03, [(.007, 0), (.007, .003), (.0015, .003), (.0015, .009), (.003, .01), (.0002, .012)], LIME, STONE, 12); flag(s, 0, .034, -.016, .02, a)
def republic(s, a):
    s.box(0, Y, 0, .09, .006, .076, 'c9c2b0', STONE); s.box(0, -.008, 0, .076, .02, .026, 'b5583c' if s.name[-2:] == '19' else WHITE, FACADE); s.box(0, .012, 0, .078, .002, .028, WHITE, STONE); s.box(0, -.008, 0, .028, .026, .034, WHITE, FACADE)
    s.colonnade(0, -.008, .02, .024, .006, .022, .0014, 6, 2, WHITE); s.box(0, .014, .019, .029, .004, .01, WHITE, STONE); s.gable(0, .018, .012, .029, .007, .026, WHITE, STONE); s.cyl(0, .018, 0, .009, .012, WHITE, STONE, 14); s.dome(0, .03, 0, .009, .01, a, METAL, 16); s.rod((0, .04, 0), (0, .05, 0), .0008, G, METAL)
    s.stairs(0, Y, .032, .03, .014, .006, 3, WHITE)
def russia(s, a):
    s.box(0, Y, 0, .09, .008, .08, 'c4bcb0', STONE); s.box(0, -.006, 0, .07, .022, .036, 'c4533a', FACADE); s.box(0, .016, 0, .072, .002, .038, WHITE, STONE)
    for x, z, r, h, c in ((0, 0, .011, .03, G), (-.024, .008, .008, .02, a), (.024, .008, .008, .02, '3f7f6c'), (-.014, -.012, .006, .024, '2f6fa8'), (.014, -.012, .006, .024, a)):
        s.cyl(x, .016, z, r * .7, h * .6, WHITE, STONE, 10); s.lathe(x, .016 + h * .6, z, [(r * .7, 0), (r, r * .5), (r * .85, r * 1.1), (r * .3, r * 1.8), (.0002, r * 2.6)], c, METAL, 14); s.rod((x, .016 + h * .6 + r * 2.5, z), (x, .02 + h * .6 + r * 3, z), .0006, G, METAL)
    [s.arch(-.028 + i * .0112, -.006, .0185, .009, .018, .002, WHITE, STONE) for i in range(6)]
def meso(s, a):
    s.box(0, Y, 0, .092, .008, .086, 'cdbb93', STONE)
    for i in range(3): s.box(0, -.006 + i * .009, -.012, .066 - i * .014, .009, .044 - i * .01, 'd8c79d', STONE, top=.92); s.box(0, .001 + i * .009, -.012, .066 - i * .014, .002, .044 - i * .01, a, STONE)
    s.stairs(0, -.006, .014, .016, .022, .027, 9, 'e2d3ac'); s.box(0, .021, -.014, .032, .014, .016, 'c4533a', FACADE); s.box(0, .035, -.014, .034, .008, .017, 'e2d3ac', STONE, top=.7); [s.box(x, .021, -.0055, .004, .01, .001, '2c211c') for x in (-.009, 0, .009)]
    for q in (-1, 1): s.box(q * .038, -.006, .008, .012, .012, .05, 'd8c79d', FACADE); s.box(q * .038, .006, .008, .013, .002, .052, a, STONE); s.lathe(q * .012, -.006, .03, [(.003, 0), (.004, .004), (.0035, .004)], '5a4a3a', STONE, 8); s.blob(q * .012, .0, .03, .0028, 'f08a2c', PLAIN)
def andes(s, a):
    c = '9a948a'; s.box(0, Y, 0, .092, .008, .086, c, STONE, top=.97); s.box(0, -.006, -.002, .08, .007, .07, 'a69f92', STONE, top=.97); s.box(0, .001, -.004, .066, .006, .058, 'aca596', STONE, top=.97)
    def hall(x, z, w, d, h=.013, y=.007, r=.014):
        """Walls of fitted stone leaning in, sheets of gold along the eaves, a steep roof of ichu grass."""
        s.box(x, y, z, w, h, d, 'b0a898', STONE, top=.94); l = w > d; n = max(2, int(max(w, d) / .0085)); s.box(x, y + h * .74, z, w * .962, h * .16, d * .962, G, METAL); s.gable(x, y + h, z, min(w, d), r, max(w, d), 'b89858', THATCH, yaw=pi / 2 if l else 0)
        for i in range(n):
            t = ((i + .5) / n - .5) * max(w, d) * .94
            for q in (-1, 1): p = (x + t, z + q * d * .485) if l else (x + q * w * .485, z + t); s.box(p[0], y, p[1], .0032 if l else .0012, h * .56, .0012 if l else .0032, '2c241e', PLAIN, top=.8)
        for q in (-1, 0, 1): e = q * max(w, d) * .46; s.rod((x + (e if l else 0), y + h + r * 1.02, z + (0 if l else e)), (x + (e if l else 0), y + h + r * 1.2, z + (0 if l else e)), .0005, OAK, WOOD)
    hall(0, -.024, .056, .0145, .015, r=.016); hall(-.026, .002, .013, .026); hall(.026, .002, .013, .026); [hall(q * .032, .028, .011, .011, .009, .001, .01) for q in (-1, 1)]
    # The sun court: gold set in the paving, the disc on its stand, llamas, maize in gold.
    s.box(0, .007, .001, .03, .0008, .03, 'c0b8a6', STONE); s.cyl(0, .0076, .001, .0095, .0006, G, METAL, 24); s.lathe(0, .0082, .001, [(.0036, 0), (.0036, .002), (.002, .003), (.0015, .006)], 'b0a898', STONE, 12)
    s.lathe(0, 0, 0, [(.0002, 0)], G, METAL, 3); s.push(0, .0188, .001, 0, 1, pi / 2).__enter__(); s.cyl(0, -.0005, 0, .0042, .001, G, METAL, 20); [s.loft([(cos(t) * .004, 0, sin(t) * .004), (cos(t) * .0068, 0, sin(t) * .0068)], [(.0008, .0003), (.0001, .0001)], G, METAL, 4) for t in np.linspace(0, tau, 14, False)]; s.stack.pop()
    for q in (-1, 1): [s.box(q * (.0365 - .006 * j), -.006 + .007 * j + 0, .034 - .03 * j, .003, .0016, .012, '6f8f3f', CROP) for j in (0,)]; s.box(q * .0375, .001, -.012, .003, .002, .04, '6f8f3f', CROP); lamps(s, ((q * .012, .022), (q * .018, .031)), .007 if 0 else .001); flag(s, q * .0125, .007, .0165, .03, a)
    for x, z, y in ((-.012, .0275, .4), (.0135, .0285, 2.4), (-.0165, .0315, 1.4)):
        with s.push(x, .001, z, y, .0045): s.loft([(-.45, .85, 0), (0, .9, 0), (.4, .92, 0), (.52, 1.3, 0), (.56, 1.62, 0), (.8, 1.58, 0)], [(.2, .24), (.24, .27), (.18, .2), (.1, .1), (.1, .1), (.04, .04)], 'e8dcc8', FUR, 9, fine=2); [s.rod((e * .34, 0, f * .14), (e * .34, .85, f * .13), .055, 'd8ccb4', FUR) for e in (-1, 1) for f in (-1, 1)]; s.box(-.05, 1.05, 0, .5, .14, .56, a, PLAIN)
    s.stairs(0, Y, .045, .018, .014, .015, 7, 'a69f92'); s.stairs(0, .001, .0285, .012, .006, .006, 4, 'b0a898'); folk(s, ((.004, .0078, .012), (-.006, .0078, .009), (.006, .001, .034), (.0, -.013, .054)), ('b0342f', 'e8b040', '3a5a8a'))
def steppe(s, a):
    s.box(0, Y, 0, .09, .003, .09, '8f9a5a', EARTH); T = lambda x, z, r, c: s.lathe(x, -.011, z, [(r, 0), (r, r * .75), (r * 1.05, r * .78), (r * .35, r * 1.35), (r * .22, r * 1.5), (r * .2, r * 1.5)], 'f0e8d6', THATCH, 18) and s.lathe(x, -.011 + r * .6, z, [(r * 1.03, 0), (r * 1.03, r * .14)], c, PLAIN, 18)
    T(0, -.006, .024, a); s.lathe(0, .026, -.006, [(.006, 0), (.005, .006), (.0002, .012)], G, METAL, 10); door(s, .0185, .012, .016, a, -.011)
    for i in range(5): t = pi * (i / 4 - .5) * 1.7 + pi; T(sin(t) * .038, cos(t) * .034, .0085, G if i % 2 else a)
    for q in (-1, 1): flag(s, q * .016, -.011, .036, .036, a); s.blob(q * .016, .026, .036, .003, '1c1512', FUR, 1.6)
def hunnic(s, a):
    s.box(0, Y, 0, .09, .004, .084, '8f9a5a', EARTH); s.box(0, -.01, -.008, .046, .02, .03, '7a5432', WOOD); s.gable(0, .01, -.008, .032, .018, .048, STRAW, THATCH, yaw=pi / 2); [s.rod((sin(t) * .044, Y, cos(t) * .04), (sin(t) * .045, .006, cos(t) * .041), .0018, OAK, WOOD) for t in [tau * i / 34 for i in range(34)] if abs(t) > .25 and t < 6.05]
    for q in (-1, 1): s.box(q * .024, -.01, -.008, .009, .036, .009, '86603a', WOOD); s.lathe(q * .024, .026, -.008, [(.0075, 0), (.0002, .012)], a, TILE, 4); flag(s, q * .01, -.01, .042, .03, a); s.lathe(q * .026, -.01, .022, [(.009, 0), (.009, .007), (.003, .013), (.0002, .014)], 'e4d8c0', THATCH, 12)
def sahel(s, a):
    s.box(0, Y, 0, .094, .006, .088, 'c99a62', EARTH); W = 'c08c55'; L = 'cb965d'
    def pier(x, z, h, r=.0032, c=L):
        """An earthen buttress ends in a cone and bristles with palm beams the plasterers climb."""
        s.lathe(x, -.008, z, [(r * 1.25, 0), (r, h * .5), (r * .8, h * .86), (r * .5, h * .96), (r * .08, h * 1.08)], c, PLASTER, 10); [s.rod((x, y, z - r * 1.5), (x, y, z + r * 1.5), .00035, OAK, WOOD) for y in np.arange(.002, h * .8 - .008, .0052)]; [s.rod((x - r * 1.5, y + .001, z), (x + r * 1.5, y + .001, z), .00035, OAK, WOOD) for y in np.arange(.002, h * .8 - .008, .0052)]
    s.box(0, -.008, -.01, .064, .022, .042, W, PLASTER, top=.96); s.box(0, .0138, -.01, .059, .0012, .038, 'b8864f', EARTH); s.box(-.014, .014, -.016, .026, .013, .022, W, PLASTER, top=.95); s.box(-.014, .0268, -.016, .023, .001, .0195, 'b8864f', EARTH); s.box(.018, .014, -.02, .014, .008, .014, W, PLASTER, top=.95)
    for i in range(9): x = -.0315 + i * .0079; pier(x, .0112, .03 if i not in (3, 4, 5) else (.041, .054, .041)[i - 3], .0032 if i not in (3, 4, 5) else .0044); i % 4 == 0 and pier(x, -.031, .029)
    for i in range(5): [pier(q * .0322, -.028 + i * .0092, .028) for q in (-1, 1)]
    for x in np.linspace(-.024, -.004, 4): pier(x, -.0045, .043, .0022)
    [s.box(x, .0005, .0118, .0022, .0036, .001, '2c211c') for x in (-.0276, -.0197, .0197, .0276)]; [s.box(-.0265 + i * .0084, .018, -.0052, .0018, .003, .001, '2c211c') for i in range(4)]; s.box(-.004, -.008, .013, .0052, .011, .002, '2c211c'); s.box(.004, -.008, .013, .0052, .011, .002, '2c211c'); s.box(0, .0032, .0143, .015, .0013, .003, a, WOOD)
    # Granaries, a shade of poles and mats, and the court wall.
    for x, z, k in ((-.036, .03, 1.), (.036, .029, 1.05), (-.024, .036, .72)): s.lathe(x, -.008, z, [(.0074 * k, 0), (.0086 * k, .005 * k), (.0078 * k, .0112 * k)], 'b98450', PLASTER, 16); s.lathe(x, .0028 * k - .008 * (1 - k) * .3, z, [(.0108 * k, 0), (.0096 * k, .0022), (.0052 * k, .0072 * k), (.0002, .0122 * k)], STRAW, THATCH, 16); s.box(x, -.004, z + .0082 * k, .0024 * k, .0032 * k, .0012, OAK, WOOD); [s.rod((x + sin(t) * .0082 * k, -.008, z + cos(t) * .0082 * k), (x + sin(t) * .0086 * k, .001, z + cos(t) * .0086 * k), .0004, OAK, WOOD) for t in np.linspace(0, tau, 7, False)]
    [s.rod((.018 + e * .007, -.008, .028 + f * .005), (.018 + e * .007, .001, .028 + f * .005), .0005, OAK, WOOD) for e in (-1, 0, 1) for f in (-1, 1)]; s.box(.018, .001, .028, .0172, .0012, .0125, STRAW, THATCH); s.box(.018, -.008, .028, .008, .0014, .005, a, PLAIN)
    [s.lathe(x, -.008, z, [(.0009, 0), (.0018, .0018), (.0016, .0032), (.0008, .004), (.0011, .0046)], 'a0583a', TILE, 9) for x, z in ((-.012, .026), (-.0155, .0285), (-.0105, .0305))]; [s.tree(x, -.008, z, h, k) for x, z, h, k in ((.041, -.034, .024, 'palm'), (-.041, -.036, .022, 'palm'), (.041, .008, .017, 'acacia'))]
    [flag(s, q * .024, .013, -.022, .024, a) for q in (-1, 1)]; folk(s, ((.002, -.008, .024), (-.006, -.008, .034), (.012, -.008, .036), (.02, .015, .0), (-.016, .0278, -.012)), ('3a4a8a', 'f0e8d6', 'b8482f', 'e0a840'))
def kraal(s, a):
    s.box(0, Y, 0, .09, .003, .086, 'b98f5c', STONE); s.dome(0, -.011, -.008, .02, .026, 'b8924e', THATCH, 16); s.lathe(0, -.011, -.008, [(.0205, 0), (.0205, .004)], a, PLAIN, 16); door(s, .0125, .009, .012, y=-.011)
    for i in range(9): t = pi * .22 + (tau - pi * .44) * i / 8; s.dome(sin(t) * .036, -.011, cos(t) * .036, .009, .012, STRAW, THATCH, 10)
    [s.rod((sin(t) * .05, Y, cos(t) * .049), (sin(t) * .051, .002, cos(t) * .05), .0012, OAK, WOOD) for t in [pi * .08 + (tau - pi * .16) * i / 48 for i in range(49)]]; [flag(s, q * .012, -.011, .042, .034, a) for q in (-1, 1)]
def aksum(s, a):
    s.box(0, Y, 0, .092, .008, .086, 'a89a84', STONE); s.box(0, -.006, 0, .074, .006, .066, 'b4a68e', STONE, top=.97); W = 'bdaa86'; T = '6a4a30'
    def block(x, z, w, d, h, y=0.):
        """Aksumite walls: courses of rubble, let in and out, bound with timber whose ends stand proud."""
        s.box(x, y, z, w, h, d, W, STONE); [s.box(x + q * w * .3, y, z, w * .3, h, d + .0022, 'c6b592', STONE) for q in (-1, 1)]; [s.box(x, y, z + q * d * .3, w + .0022, h, d * .3, 'c6b592', STONE) for q in (-1, 1)]; n = max(2, int(h / .0085))
        for j in range(1, n + 1): v = y + h * j / n - .0016; s.box(x, v, z, w + .0026, .0011, d + .0026, T, WOOD); [s.box(x + (i / 5 - .5) * w * .92, v - .0003, z, .0013, .0016, d + .0052, T, WOOD) for i in range(6)]; [s.box(x, v - .0003, z + (i / 5 - .5) * d * .92, w + .0052, .0016, .0013, T, WOOD) for i in range(6)]
        s.box(x, y + h, z, w + .004, .0016, d + .004, 'cdbd9a', STONE); parapet(s, x, y + h + .0016, z, w + .002, d + .002, W, .0024)
    block(0, -.004, .04, .036, .026); block(0, -.004, .022, .02, .012, .0276)
    for x in (-1, 1): [block(x * .025, z, .0145, .0145, .037) or s.box(x * .025, .0412, z, .0085, .004, .0085, a, STONE, top=.6) for z in (-.022, .015)]
    s.box(0, 0, .0152, .009, .015, .001, '2c211c'); s.box(0, .0152, .0152, .0115, .0016, .002, T, WOOD); [s.box(q * .0098, .011, .0152, .0036, .006, .0012, '2c211c') or s.box(q * .0098, .0168, .0154, .0048, .001, .0016, T, WOOD) for q in (-1, 1)]; s.stairs(0, Y, .041, .02, .02, .014, 8, 'b4aa98')
    # The stelae of the kings, storeys cut in the stone and a rounded head.
    for x, h, z in ((-.039, .062, .034), (.039, .05, .036), (.041, .032, .018), (-.041, .026, .014)):
        s.box(x, -.006, z, .009, .002, .007, 'a89a84', STONE); s.box(x, -.004, z, .0052, h, .0036, 'b0a694', STONE, top=.68); s.loft([(x, h - .004, z - .0012), (x, h - .004, z + .0012)], [.0018, .0018], 'b0a694', STONE, 12); s.box(x, -.004, z + .0018, .0016, .0036, .0008, '4a4238')
        for j in range(1, int(h / .007)): t = j / (h / .007); s.box(x, -.004 + j * .007, z, .0055 * (1 - .32 * t), .0009, .0039 * (1 - .3 * t), '968c7a', STONE); [s.box(x + e * .0011 * (1 - .3 * t), -.0018 + j * .007, z + .0018 * (1 - .32 * t), .0009, .0022, .0004, '4a4238') for e in (-1, 1)]
    [s.tree(x, -.006, z, .018, 'acacia') for x, z in ((-.041, -.03), (.041, -.032))]; [flag(s, q * .014, -.006, .04, .036, a) for q in (-1, 1)]; folk(s, ((.004, -.012, .052), (-.02, -.006, .038), (.024, -.006, .036)), ('f4efe2', 'e8dcc0', a))
def pacific(s, a):
    s.box(0, Y, 0, .09, .01, .084, '4a4440', ROCK, top=.95); s.box(0, -.004, 0, .076, .002, .07, '7f9a4e', EARTH); s.box(0, -.003, -.008, .044, .014, .024, '7a4a2a', WOOD); s.gable(0, .011, -.008, .032, .026, .054, 'a58c4e', THATCH, yaw=pi / 2)
    for q in (-1, 1): s.rod((q * .026, .006, -.008), (q * .029, .04, -.008), .0016, a, WOOD); s.box(q * .02, -.003, .026, .006, .02, .006, '6b3f24', WOOD, top=.8); s.blob(q * .02, .018, .026, .005, a, WOOD, 1.1); s.tree(q * .036, -.004, -.024, .026, 'palm')
    s.box(0, -.003, .018, .034, .002, .014, 'a58c4e', THATCH)
def northern(s, a):
    s.box(0, Y, 0, .09, .004, .084, '7f8f52', EARTH); s.loft([(-.04, -.01, 0), (-.018, -.01, 0), (.018, -.01, 0), (.04, -.01, 0)], [(.013, .018), (.018, .02), (.018, .02), (.013, .018)], '5f4128', WOOD, 6)
    s.gable(0, .004, 0, .038, .026, .082, '6f7f3f', THATCH, yaw=pi / 2); [s.rod((q * .044, .026, -.004), (q * .049, .04, .003), .0014, G, WOOD) for q in (-1, 1)]; [s.rod((q * .044, .026, .004), (q * .049, .04, -.003), .0014, G, WOOD) for q in (-1, 1)]
    s.box(0, -.01, .02, .014, .018, .006, a, WOOD); s.gable(0, .01, .022, .017, .009, .012, '6f7f3f', THATCH); [s.cyl(-.03 + i * .01, -.004, .0185, .0032, .0012, a if i % 2 else G, PLAIN, 10) for i in range(7) if i not in (3,)]; [flag(s, q * .012, -.01, .036, .034, a) for q in (-1, 1)]
def celtic(s, a):
    s.lathe(0, Y, 0, [(.046, 0), (.044, .006), (.038, .006), (.036, .003)], '7f8f52', EARTH, 28); s.lathe(0, -.011, -.006, [(.022, 0), (.022, .01)], '8a7a5e', STONE, 18); s.lathe(0, -.001, -.006, [(.0265, 0), (.012, .02), (.0002, .034)], STRAW, THATCH, 18)
    [s.lathe(q * .027, -.011, .016, [(.009, 0), (.009, .006), (.0115, .006), (.0002, .018)], STRAW, THATCH, 12) for q in (-1, 1)]; door(s, .0165, .009, .012, a, -.011); [flag(s, q * .01, -.011, .034, .034, a) for q in (-1, 1)]
def longhouse(s, a):
    s.box(0, Y, 0, .09, .003, .086, '7f8f52', EARTH)
    for x, z, l in ((0, -.018, .07), (-.02, .016, .036), (.022, .016, .036)): s.loft([(x - l / 2, -.009, z), (x + l / 2, -.009, z)], [(.011, .017)] * 2, '8a6a44', THATCH, 12); s.box(x + l / 2 + .0003, -.011, z, .0012, .011, .007, a); [s.rod((x - l / 2 + l * t, -.011, z + .011), (x - l / 2 + l * t, .004, z + .009), .0008, OAK, WOOD) for t in (.1, .3, .5, .7, .9)]
    s.lathe(0, -.011, .036, [(.0022, 0), (.0022, .032)], '7a4a2a', WOOD, 7); s.blob(0, .024, .036, .004, a, WOOD); [s.rod((sin(t) * .049, Y, cos(t) * .047), (sin(t) * .049, .004, cos(t) * .047), .0011, OAK, WOOD) for t in [.3 + (tau - .6) * i / 44 for i in range(45)]]
def punic(s, a):
    s.box(0, Y, 0, .092, .01, .086, 'd6c6a0', STONE); W = 'efe8d8'; A = lambda x, y, z, w, d, c=W: (parapet(s, x, y, z, w, d, c, .0024))
    # White blocks stepped up a slope, roof terraces, a watch tower over the harbour road.
    for x, y, z, w, h, d in ((-.012, -.004, -.012, .056, .019, .046), (-.018, .015, -.018, .038, .012, .03), (-.022, .027, -.022, .02, .011, .018)): s.box(x, y, z, w, h, d, W, FACADE); A(x, y + h, z, w, d); s.box(x, y + h * .52, z, w + .0006, h * .05, d + .0006, a, PLASTER)
    s.box(.028, -.004, -.016, .018, .046, .018, 'e2d3b4', FACADE); s.box(.028, .042, -.016, .021, .002, .021, 'cdbb95', STONE); parapet(s, .028, .044, -.016, .021, .021, 'e2d3b4', .003); s.box(.028, .044, -.016, .01, .008, .01, W, FACADE); s.dome(.028, .052, -.016, .0056, .0052, a, METAL, 14); [s.box(.028 + q * .0085, .034, -.0065, .0012, .008, .0014, 'cdbb95', STONE) for q in (-1, 0, 1)]
    for i in range(10): x = -.0338 + i * .0075; s.column(x, -.004, .031, .0013, .0145, LIME, 9); s.column(x, -.004, .0235, .0011, .0145, LIME, 7)
    s.box(0, .0105, .0272, .074, .0022, .0115, LIME, STONE); s.hip(0, .0127, .0272, .072, .0042, .0118, CLAY, TILE, ridge=.9); s.box(0, .0112, .0333, .0742, .001, .0006, a, PLASTER)
    # Awnings on the roofs, a tank, date palms, the sign of the goddess by the door.
    for x, y, z, c in ((.006, .015, -.002, 'd8a860'), (-.004, .027, -.0125, a)): [s.rod((x + e * .005, y, z + f * .0035), (x + e * .005, y + .0062 + f * .0006, z + f * .0035), .0004, OAK, WOOD) for e in (-1, 1) for f in (-1, 1)]; s.sheet([(x - .0058, y + .0056, z - .0042), (x + .0058, y + .0056, z - .0042), (x + .0058, y + .0069, z + .0042), (x - .0058, y + .0069, z + .0042)], [(0, 1, 2, 3), (3, 2, 1, 0)], c, PLAIN, (0, 1, 0))
    s.box(.028, -.0036, .008, .015, .0014, .018, 'cdbb95', STONE); s.box(.028, -.0028, .008, .0125, .001, .0155, '3f8fb0', WATER); [s.tree(x, -.004, z, h, 'palm') for x, z, h in ((-.041, .012, .026), (.041, .018, .026), (.0405, .0, .021), (-.0415, -.03, .022), (.018, .012, .018))]
    s.box(.008, -.004, .0385, .004, .009, .0014, 'd8ccb0', STONE, top=.8); s.sheet([(.0066, -.0018, .0394), (.0094, -.0018, .0394), (.008, .0014, .0394)], [(0, 1, 2)], 'b0452f', PLAIN, (0, 0, 1)); s.blob(.008, .0026, .0392, .0008, 'b0452f', PLAIN, 1, 8); [s.lathe(-.028 + i * .0042, -.004, .0385, [(.0008, 0), (.0015, .0016), (.0013, .003), (.0006, .0036), (.0008, .0044)], 'b8683f', TILE, 9) for i in range(5)]
    flag(s, .028, .058, -.016, .016, a); s.stairs(0, Y, .046, .016, .007, .01, 5, LIME); s.box(-.012, -.004, .0112, .007, .0115, .001, '2c211c'); folk(s, ((-.006, -.004, .0385), (.016, -.004, .0385), (.002, .0174, .004), (.0, -.013, .0525)), ('5a2a6a', 'e8dcc0', 'b0452f'))
def gabled(s, a):
    s.box(0, Y, 0, .09, .005, .08, 'b9aa94', STONE)
    for i, (c, h) in enumerate((('b5583c', .026), ('8f4632', .03), ('c98a5a', .038), ('8f4632', .03), ('b5583c', .026))):
        x = -.032 + i * .016; s.box(x, -.009, -.006, .0155, h, .034, c, FACADE); s.gable(x, -.009 + h, -.006, .0155, .012, .034, SLATE, TILE); [s.box(x, -.009 + h + j * .004, .0118, .0155 - j * .004, .004, .002, c, FACADE) for j in range(3)]
    s.box(0, .03, -.006, .009, .02, .009, WHITE, FACADE); s.lathe(0, .05, -.006, [(.0068, 0), (.004, .006), (.0002, .018)], a, METAL, 8); s.box(0, -.0092, .03, .09, .001, .01, '3f7f98', WATER); door(s, .0118, .006, .01, a, -.009)

def tipis(s, a):
    s.box(0, Y, 0, .094, .004, .09, 'a08c52', EARTH, top=.95)
    for x, z, r, h, c in ((0, -.01, .02, .056, 'e8dcc0'), (-.032, .014, .012, .034, 'dccba4'), (.032, .012, .012, .035, 'e2d2ae'), (-.026, -.03, .011, .031, 'd4c096'), (.028, -.03, .012, .033, 'e8dcc0')):
        s.lathe(x, -.01, z, [(r, 0), (r * .52, h * .48), (r * .1, h * .92)], c, THATCH, 14); s.lathe(x, -.01, z, [(r * 1.01, 0), (r * .86, h * .13)], a, PLAIN, 14); s.lathe(x, -.01 + h * .62, z, [(r * .4, 0), (r * .24, h * .16)], '3a2a20', PLAIN, 14); [s.rod((x, -.01 + h * .85, z), (x + sin(q) * r * .3, -.01 + h * 1.14, z + cos(q) * r * .3), .0005, OAK, WOOD) for q in (0, 1.3, 2.6, 3.9, 5.2)]; s.box(x, -.01, z + r * .9, r * .4, h * .22, .001, '2c211c')
    s.rod((0, -.01, .034), (0, .03, .034), .0009, OAK, WOOD); s.box(.004, .016, .034, .0008, .013, .009, a); s.lathe(0, -.01, .034, [(.006, 0), (.004, .003)], '6a5a48', STONE, 9)
def registan(s, a):
    s.box(0, Y, 0, .094, .008, .09, 'd8c49a', STONE); T = '2f8fa8'
    for x, z, yw, w, h in ((0, -.03, 0, .04, .04), (-.034, .004, pi / 2, .034, .032), (.034, .004, -pi / 2, .034, .032)):
        with s.push(x, -.006, z, yw): s.box(0, 0, 0, w, h * .55, .018, 'dcc294', FACADE); s.box(0, 0, .008, w * .46, h, .006, T, TILE); s.arch(0, 0, .0115, w * .34, h * .84, .002, a, TILE); [s.lathe(q * w * .52, 0, .008, [(.0028, 0), (.0022, h * 1.1), (.0032, h * 1.12), (.0002, h * 1.2)], T, TILE, 10) for q in (-1, 1)]
    s.dome(.0, .018, -.036, .011, .016, a, METAL, 20, bulge=.12); s.dome(-.036, .013, .004, .008, .012, T, METAL, 16, bulge=.12); s.box(0, -.006, .008, .03, .001, .03, 'eadcb4', STONE)
def gopura(s, a):
    s.box(0, Y, 0, .092, .008, .09, 'c9b48a', STONE); crenels(s, .09, .088, -.006, 'd8c49a', 10)
    for x, z, w, n in ((0, -.014, .032, 7), (0, .036, .026, 5)):
        for i in range(n): k = 1 - i * .105; s.box(x, -.006 + i * .008, z, w * k, .0075, w * .66 * k, (a, 'd8a860', '4a9a8a', 'e0c890')[i % 4], FACADE); s.box(x, .0008 + i * .008, z, w * k * 1.06, .0012, w * .7 * k, LIME, STONE)
        y = -.006 + n * .008; s.loft([(x - w * .2, y + .002, z), (x + w * .2, y + .002, z)], [(.005, .005)] * 2, a, TILE, 10); [s.lathe(x + q * w * .13, y + .006, z, [(.0011, 0), (.0002, .006)], G, METAL, 8) for q in (-1, 0, 1)]
    s.colonnade(-.03, -.006, .008, .02, .05, .012, .001, 4, 7, 'b8a078'); s.box(-.03, .006, .008, .022, .002, .052, 'c9b48a', STONE); s.box(.03, -.006, .006, .022, .001, .03, '3f8fb0', WATER); [s.tree(.034, -.006, z, .022, 'palm') for z in (-.034, .032)]
def svan(s, a):
    s.box(0, Y, 0, .09, .012, .084, '7f8a5a', ROCK, top=.88); C = 'b0a48c'
    for x, z, h in ((-.022, -.018, .064), (.024, -.02, .052), (.004, .02, .046)): s.box(x, -.006, z, .011, h, .011, C, FACADE, top=.86); s.box(x, -.006 + h, z, .0125, .006, .0125, C, STONE); s.gable(x, h, z, .012, .006, .012, SLATE, TILE)
    s.lathe(0, -.004, -.012, [(.013, 0), (.013, .018)], 'd8c8a0', FACADE, 12); s.lathe(0, .014, -.012, [(.008, 0), (.008, .016)], 'd8c8a0', FACADE, 12); s.lathe(0, .03, -.012, [(.0095, 0), (.0002, .02)], a, TILE, 12); s.rod((0, .049, -.012), (0, .056, -.012), .0006, G, METAL)
    [s.box(x, -.006, z, .016, .012, .013, 'a89a80', FACADE) or s.gable(x, .006, z, .014, .006, .018, CLAY, TILE) for x, z in ((-.028, .014), (.028, .012), (-.012, .034))]
def wat(s, a):
    s.box(0, Y, 0, .094, .006, .09, 'cfc6b0', STONE); s.box(0, -.008, .012, .034, .006, .046, WHITE, STONE); s.box(0, -.002, .012, .026, .014, .038, WHITE, FACADE)
    for i, (w, l, y) in enumerate(((.042, .052, .012), (.032, .044, .017), (.022, .036, .022))): s.hip(0, y, .012, w, .011, l, (a, '3f8a5a', a)[i], TILE, sweep=.55, ridge=.8)
    for x, z, k in ((0, -.03, 1.3), (-.034, -.026, .7), (.034, -.026, .7), (-.036, .03, .55), (.036, .03, .55)): s.lathe(x, -.008, z, [(.012 * k, 0), (.012 * k, .004 * k), (.009 * k, .006 * k), (.0095 * k, .012 * k), (.005 * k, .02 * k), (.0025 * k, .026 * k), (.0002, .046 * k)], G if k > 1 else WHITE, METAL if k > 1 else PLASTER, 16)
def motte(s, a):
    s.box(0, Y, 0, .094, .005, .09, '7f9a52', EARTH, top=.96); s.lathe(-.014, -.01, -.016, [(.028, 0), (.015, .022), (.0148, .023)], '86a058', LEAF, 24); s.box(-.014, .012, -.016, .015, .026, .013, 'd8d0bc', FACADE); crenels(s, .001, .001, -1, OAK, 1)
    with s.push(-.014, .038, -.016): crenels(s, .015, .013, 0, 'd8d0bc', 4)
    [s.rod((-.014 + sin(q) * .0145, .012, -.016 + cos(q) * .0145), (-.014 + sin(q) * .0145, .02, -.016 + cos(q) * .0145), .0008, OAK, WOOD) for q in np.linspace(0, tau, 26, False)]; [s.rod((.012 + sin(q) * .03, -.01, .014 + cos(q) * .026), (.012 + sin(q) * .03, .002, .014 + cos(q) * .026), .0011, OAK, WOOD) for q in np.linspace(0, tau, 44, False)]
    s.box(.014, -.01, .008, .018, .01, .03, 'cbb48a', PLASTER); s.gable(.014, 0, .008, .032, .011, .022, STRAW, THATCH, yaw=pi / 2); [s.box(x, -.01, z, .01, .007, .01, 'b99a6a', PLASTER) or s.gable(x, -.003, z, .012, .006, .012, STRAW, THATCH) for x, z in ((.032, .024), (-.004, .026))]; flag(s, -.014, .038, -.016, .02, a); s.stairs(-.002, -.01, .0, .006, .02, .02, 7, OAK)
def kasbah(s, a):
    s.box(0, Y, 0, .094, .006, .09, 'c98a5a', STONE); W = 'c8694a'
    for q in (-1, 1): s.box(q * .038, -.008, 0, .006, .02, .08, W, FACADE); s.box(0, -.008, q * .037, .076, .02, .006, W, FACADE)
    for x in (-1, 1):
        for z in (-1, 1): s.box(x * .038, -.008, z * .037, .012, .03, .012, W, FACADE, top=.88); [s.box(x * .038 + dx, .022, z * .037 + dz, .003, .004, .003, W, STONE) for dx in (-.0035, .0035) for dz in (-.0035, .0035)]
    s.box(-.022, -.008, -.022, .0125, .058, .0125, 'd07a52', FACADE); [s.box(-.022, .006 + i * .014, -.0155, .008, .008, .0008, a if i % 2 else '2f8f7a', TILE) for i in range(3)]; s.box(-.022, .05, -.022, .0075, .012, .0075, 'd07a52', FACADE); [s.blob(-.022, .064 + i * .004, -.022, .0022 - i * .0005, G, METAL) for i in range(3)]
    s.box(.01, -.008, -.02, .036, .02, .02, 'e8cfa4', FACADE); s.hip(.01, .012, -.02, .04, .012, .024, '2f8f5a', TILE, ridge=.5); s.box(.004, -.0075, .012, .026, .002, .03, '3f9fb8', WATER); [s.box(.004 + x * .018, -.008, .012, .005, .004, .034, '6f9a44', LEAF) for x in (-1, 1)]
    [s.tree(x, -.008, z, .024, 'palm') for x, z in ((-.022, .02), (.03, .026), (.03, .0), (-.022, .002))]; s.box(0, -.008, .039, .018, .026, .008, 'd89a6a', FACADE); s.arch(0, -.008, .0435, .009, .018, .002, a, TILE)
def press(s):
    s.box(0, Y, 0, .078, .006, .066, 'cfc2a4', STONE)
    for x, h in ((-.024, .034), (0, .04), (.024, .032)): s.box(x, -.008, -.01, .022, h, .03, ('ecd9b0', 'd8b48a', 'e8cfae')[int(x * 100) % 3], FACADE); s.hip(x, h - .008, -.01, .025, .009, .033, CLAY, TILE, ridge=.4); [s.arch(x + q * .005, h * .45, .006, .005, .009, .001, '5a7a8a', GLASS) for q in (-1, 1)]
    s.rod((-.034, .008, .018), (.034, .008, .018), .0006, OAK, WOOD); [s.box(-.028 + i * .008, .001, .018, .006, .007, .0005, 'f6f0de') for i in range(8)]; s.box(.02, -.008, .024, .01, .008, .007, OAK, WOOD)
def cigar(s):
    s.box(0, Y, 0, .078, .006, .068, 'd8cbb0', STONE); s.box(0, -.008, -.008, .062, .036, .032, 'e8a860', FACADE); s.box(0, .028, -.008, .065, .003, .035, 'f6ead0', STONE); s.box(0, .031, -.008, .02, .01, .012, 'f6ead0', FACADE); s.dome(0, .041, -.008, .007, .008, '7a9a8a', METAL, 14)
    s.colonnade(0, -.008, .014, .062, .01, .018, .0011, 8, 2, 'f8f0e0'); s.box(0, .01, .014, .065, .002, .013, 'f6ead0', STONE); [s.tree(x, -.008, .026, .034, 'palm') for x in (-.03, .03)]; [s.box(-.022 + i * .011, -.008, .027, .006, .003, .005, '7a4a26', LEAF) for i in range(5)]
def pearl(s):
    for x, z, y in ((-.1, .02, .4), (.09, -.07, -.7), (.03, .13, 1.2)):
        with s.push(x, -.012, z, y): s.loft([(0, .01, -.07), (0, .0, -.03), (0, 0, .03), (0, .014, .075)], [(.004, .008), (.02, .014), (.02, .014), (.003, .01)], '7a4e2c', WOOD, 9, fine=3); s.rod((0, .0, .0), (.004, .11, -.005), .0022, OAK, WOOD); s.add([(0, .11, -.03), (.03, .03, .04), (.0, .025, -.06)], [(0, 1, 2), (2, 1, 0)], 'f4ead2', PLASTER, sheet=True); [s.blob(q * .006, .02, .02 - q * .03, .006, 'a86a44') for q in (-1, 1)]
    for x, z in ((-.03, -.11), (.13, .06), (-.13, .12)): s.blob(x, -.008, z, .008, 'c8483a'); s.blob(x + .014, -.008, z + .01, .006, 'f4efe2')
def dredge(s):   # afloat: the waterline is at 0, the bucket ladder digs ahead along +x
    s.loft([(-.1, .004, 0), (-.085, .003, 0), (.045, .003, 0), (.06, .005, 0)], [(.028, .008), (.036, .011), (.036, .011), (.026, .007)], '6a5a4a', WOOD, 8)
    s.box(-.02, .012, 0, .155, .0025, .074, '8a7458', WOOD)
    s.box(-.045, .0145, 0, .07, .03, .046, 'b8b0a0', METAL); s.gable(-.045, .0445, 0, .05, .014, .076, '8f5140', METAL, yaw=pi / 2); s.lathe(-.066, .05, .0, [(.006, 0), (.005, .04)], '3a3634', METAL, 10)
    for z in (-.012, .012): s.rod((.012, .014, z), (.03, .062, z), .0022, OAK, WOOD); s.rod((.048, .014, z), (.03, .062, z), .0022, OAK, WOOD)
    s.rod((.0, .05, 0), (.12, -.022, 0), .005, '6f7270', METAL); s.rod((.03, .062, 0), (.09, .0, 0), .0009, '3a3634', METAL)
    for i in range(8): s.box(.006 + i * .0145, .05 - i * .0087, 0, .009, .009, .015, '5a4636', METAL)
    s.rod((-.075, .036, 0), (-.15, .03, 0), .0045, '7d6a52', WOOD); s.rod((-.1, .012, 0), (-.13, .028, 0), .0016, OAK, WOOD)
STYLE = dict(zip(range(71), [nile, hellene, sahel, steppe, andes, china, pacific, northern, persia, japan, meso, nile, meso, rome, india, steppe, castle, kraal, baroque, republic, carolingian, islam, ottoman, india, republic, russia, celtic, korea, java, longhouse, kraal, byzantium, baroque, castle, islam, mesopotamia, mesopotamia, mesopotamia, mesopotamia, khmer, pacific, mesopotamia, nile, hellene, hellene, china, rome, aksum, punic, baroque, hunnic, baroque, gabled, mesopotamia, tipis, republic, persia, registan, baroque, india, gopura, svan, castle, sahel, baroque, northern, wat, carolingian, castle, motte, kasbah]))

def mulberry(s):
    s.box(0, Y, 0, .4, .004, .36, '8a9a52', LEAF)
    for i in range(5):
        for j in range(4): s.tree(-.16 + i * .08, -.01, -.13 + j * .07, .07, 'round', '5f8f3a')
    s.box(0, -.01, .14, .1, .035, .05, WHITE, PLASTER); s.gable(0, .025, .14, .055, .03, .1, CLAY, TILE, yaw=pi / 2); [s.box(-.12 + i * .02, .0, .15, .014, .022, .001, c) for i, c in enumerate(('c9372f', G, '3f7fb0'))]
def canals(s):   # beds between ditches that the land itself holds; the soil line is at 0
    for i in range(6):
        for side in (-1, 1): s.box(-.21 + i * .084, -.02, side * .107, .05, .026, .172, ('7fa83f', 'c9b04a', '5f8f3a')[(i + (side > 0)) % 3], CROP, top=.92)
        for j in range(16): s.blob(-.21 + i * .084 + .014 * ((j % 3) - 1), .008, (-1 if j < 8 else 1) * (.034 + (j % 8) * .021), .0065, ('6f9a38', 'b99f42', '527f34')[(i + (j >= 8)) % 3], LEAF, n=5)
    [s.tree(x, -.004, z, .08, 'palm') for x, z in ((-.245, .1), (.245, -.12), (.238, .19), (-.24, -.18))]
    for x in (-.126, .126): s.rod((x, 0, .026), (x, .04, .026), .003, OAK, WOOD); s.rod((x, .036, -.012), (x, .052, .07), .0022, OAK, WOOD); s.rod((x, .036, -.012), (x, .012, -.012), .0006, OAK, WOOD); s.blob(x, .01, -.012, .005, '6d5236', PLAIN)
def reef(s):
    for x, z, w, d in ((-.12, -.05, .18, .13), (.1, .06, .16, .14), (.07, -.13, .13, .09), (-.08, .13, .11, .08)):
        s.box(x, -.03, z, w, .045, d, '4b4a4c', ROCK, top=.95)
        for i in range(4): s.box(x, .015 + i * .006, z - d * .4, w * .9, .005, .012, '5b595a', ROCK); s.box(x - w * .4, .015 + i * .006, z, .012, .005, d * .8, '5b595a', ROCK); s.box(x + w * .4, .015 + i * .006, z, .012, .005, d * .8, '5b595a', ROCK)
        s.box(x, .015, z, w * .4, .02, d * .35, '7a5a38', WOOD); s.gable(x, .035, z, w * .45, .026, d * .45, STRAW, THATCH); s.tree(x + w * .25, .015, z + d * .25, .08, 'palm')
def mound(s):
    s.box(0, Y, 0, .36, .05, .3, '7f9a4e', LEAF, top=.8); s.box(0, .036, -.02, .22, .045, .18, '8aa356', LEAF, top=.82); s.box(0, .081, -.02, .09, .03, .06, 'b98f62', PLASTER); s.gable(0, .111, -.02, .075, .05, .1, STRAW, THATCH, yaw=pi / 2)
    s.stairs(0, Y, .13, .06, .12, .095, 12, 'a5875a'); [s.box(q * .14, .036, .08, .03, .015, .025, 'b98f62', PLASTER) or s.gable(q * .14, .051, .08, .034, .018, .028, STRAW, THATCH) for q in (-1, 1)]
def murex(s):
    s.box(0, Y, 0, .08, .01, .066, 'cdbd98', STONE); s.box(0, -.004, -.018, .06, .022, .022, WHITE, PLASTER); s.box(0, .018, -.018, .063, .003, .025, CLAY, TILE)
    for i in range(3): s.cyl(-.022 + i * .022, -.004, .01, .008, .006, 'b9a98a', STONE, 14); s.cyl(-.022 + i * .022, .0, .01, .0068, .0025, ('7a2a6a', 'a03a5a', '5a2a7a')[i], WATER, 14)
    s.rod((-.036, .016, .028), (.036, .016, .028), .0007, OAK, WOOD); [s.rod((q * .036, -.004, .028), (q * .036, .016, .028), .001, OAK, WOOD) for q in (-1, 1)]; [s.box(-.026 + i * .013, .001, .028, .01, .015, .0006, ('7a2a6a', 'c04a6a', '5a2a7a', '9a3a8a', 'c04a6a')[i]) for i in range(5)]
def papyrus(s):
    s.box(0, Y, 0, .074, .01, .064, 'd2ba86', STONE); s.box(0, -.004, -.006, .054, .022, .038, 'e6d5ae', FACADE); s.box(0, .018, -.006, .057, .003, .041, '2f7fa0', STONE)
    for i in range(5): s.lathe(-.022 + i * .011, -.004, .019, [(.0018, 0), (.0015, .016), (.0036, .021), (.0036, .022)], '6f9a44', STONE, 8)
    s.box(0, .018, .017, .054, .003, .012, 'c4533a', STONE); [s.rod((x, -.004, .034), (x + .002, .014, .034), .0007, '6f9a44', LEAF) or s.blob(x + .002, .015, .034, .0032, '8fae4a', LEAF) for x in (-.03, -.024, -.018, .018, .024, .03)]
def enclosure(s):
    c = '9a948a'; s.lathe(0, Y, 0, [(.045, 0), (.043, .028), (.038, .028), (.037, .004)], c, STONE, 30, sx=1.05); s.lathe(.014, -.01, -.006, [(.0095, 0), (.0075, .03), (.005, .04), (.0002, .043)], 'aaa498', STONE, 14)
    s.box(-.008, -.01, .006, .003, .018, .04, c, STONE, yaw=.5); [s.lathe(x, -.01, z, [(.008, 0), (.008, .008), (.0105, .008), (.0002, .018)], STRAW, THATCH, 12) for x, z in ((-.02, -.012), (.0, .022), (-.018, .012))]; s.box(0, Y, .044, .008, .018, .008, '2c211c')
def scriptorium(s):
    s.box(0, Y, 0, .076, .006, .07, '7f9a4e', LEAF); s.box(-.012, -.008, 0, .026, .02, .05, 'a8a294', FACADE); s.gable(-.012, .012, 0, .026, .016, .05, SLATE, TILE); s.lathe(.022, -.008, -.012, [(.0068, 0), (.0052, .05)], 'b4ae9e', STONE, 12); s.lathe(.022, .042, -.012, [(.0066, 0), (.0002, .013)], SLATE, TILE, 12)
    s.box(.02, -.008, .02, .018, .01, .014, 'a8a294', FACADE); s.gable(.02, .002, .02, .016, .009, .02, SLATE, TILE, yaw=pi / 2); s.box(.004, -.008, .03, .0022, .02, .0022, 'c4bdac', STONE); s.box(.004, .004, .03, .008, .002, .002, 'c4bdac', STONE); s.lathe(.004, .005, .03, [(.004, -.001), (.004, .001)], 'c4bdac', STONE, 12)

def dress(i, s, a):
    """What the older plans lack: planting, lamps, benches of flowers, people about their business, detail on roof and wall."""
    f = STYLE[i]; n = f.__name__; ro = s.rng; s.rng = random.Random(900 + i); B = -.0078 if n not in ('russia',) else -.006
    if n in ('baroque', 'republic', 'rome', 'russia', 'islam', 'ottoman', 'india', 'carolingian', 'byzantium', 'gabled', 'registan'):
        y = {'rome': -.004, 'byzantium': -.004, 'india': -.002, 'gabled': -.009, 'baroque': -.008, 'republic': -.008}.get(n, -.006); z = .038 if n not in ('gabled', 'registan') else .041
        lamps(s, [(q * x, z + .001) for q in (-1, 1) for x in (.011, .024, .037)], y); folk(s, [(s.rng.uniform(-.03, .03), y, z - s.rng.uniform(-.002, .004)) for _ in range(6)])
        kind = 'cypress' if n in ('islam', 'ottoman', 'registan', 'byzantium') else 'palm' if n in ('india',) else 'round'
        if n not in ('gabled', 'rome', 'registan'): [s.tree(q * .043, y, zz, .015 if kind != 'round' else .012, kind, *(('86a552',) if kind == 'round' else ())) for q in (-1, 1) for zz in (((-.036, -.02, .036) if n not in ('islam', 'ottoman', 'baroque', 'byzantium', 'russia') else (-.012, .002, .012)) if n != 'baroque' else (-.04, .034))]
    if n == 'baroque':
        W = 'f6f0e0'
        for x in np.linspace(-.036, .036, 9):
            if abs(x) > .012: s.box(x, -.008, -.0097, .0011, .0235, .0008, W, STONE); s.box(x, -.008, -.0303, .0011, .0235, .0008, W, STONE)
        for q in (-1, 1): [s.box(q * .0428, -.008, zz, .0008, .0215, .0011, W, STONE) for zz in (-.01, .0, .012, .023)]; [s.box(q * (.017 + .008 * j), .0195, -.0125, .0032, .0036, .004, W, PLASTER) or s.gable(q * (.017 + .008 * j), .0231, -.0125, .0032, .0017, .0042, SLATE, TILE) for j in range(3)]; [s.box(q * (.022 + .012 * j), .02, -.022, .0024, .0075, .0024, 'a8553c', STONE) for j in range(2)]; beds(s, q * .014, -.008, .0385, .014, .003, 5); [s.lathe(q * x, -.008, .046, [(.0008, 0), (.0006, .001), (.0013, .0026), (.0014, .0032)], W, STONE, 9) or s.blob(q * x, -.0042, .046, .0014, '5f8a3a', LEAF) for x in (.008, .022, .036)]
        [s.rod((x, -.008, .0475), (x, -.0045, .0475), .00025, '2a2a2a', METAL) for x in np.linspace(-.044, .044, 40) if abs(x) > .007]; [s.box(q * .0255, -.0048, .0475, .037, .0004, .0004, '2a2a2a', METAL) for q in (-1, 1)]; s.lathe(0, .035, -.016, [(.0038, 0), (.0038, .004), (.0044, .0044), (.0034, .0062), (.0002, .0092)], a, METAL, 12)
    if n == 'republic':
        W = 'f6f2e8'
        for q in (-1, 1): [s.box(q * (.0165 + .0072 * j), -.008, .0136, .0012, .0205, .0009, W, STONE) for j in range(4)]; s.hip(q * .026, .0141, 0, .0205, .0042, .0225, '7d8f8a', METAL, ridge=.4); parapet(s, q * .026, .014, 0, .024, .027, W, .002); [s.box(q * (.02 + .012 * j), .014, -.006, .0026, .0058, .0026, 'a8553c', STONE) for j in range(2)]; beds(s, q * .03, -.008, .0255, .02, .005, 6); beds(s, q * .03, -.008, .0335, .02, .0025, 5)
        for t in np.linspace(0, tau, 14, False): s.rod((sin(t) * .0096, .02, cos(t) * .0096), (sin(t) * .0096, .029, cos(t) * .0096), .0006, W, STONE)
        s.lathe(0, .029, 0, [(.0106, 0), (.0106, .0011), (.0094, .0012)], W, STONE, 22); s.lathe(0, .0398, 0, [(.0024, 0), (.0024, .0026), (.0002, .0046)], W, STONE, 10); flag(s, .02, .016, .004, .016, a); flag(s, -.02, .016, .004, .016, a)
    if n == 'castle':
        c = 'b4afa2'
        for x in (-1, 1):
            for z in (-1, 1): s.lathe(x * .038, .0185, z * .034, [(.0079, 0), (.0092, .0016), (.0092, .0036)], c, STONE, 14); [s.box(x * .038 + sin(t) * .008, .008 + .006 * (j % 2), z * .034 + cos(t) * .008, .0009, .0032, .0009, '2c2622') for j, t in enumerate(np.linspace(0, tau, 6, False))]; flag(s, x * .038, .041, z * .034, .009, a)
        for q in (-1, 1): s.lathe(q * .009, .0158, .036, [(.006, 0), (.0068, .001), (.0068, .0028)], c, STONE, 12); [s.box(q * .009 + sin(t) * .0062, .0186, .036 + cos(t) * .0062, .0018, .002, .0018, c, STONE) for t in np.linspace(0, tau, 7, False)]
        s.box(0, Y, .0405, .0065, .0135, .001, OAK, WOOD); s.box(.024, .006, -.012, .013, .011, .028, 'c4b494', FACADE); s.gable(.024, .017, -.012, .013, .0075, .028, CLAY, TILE); s.cyl(-.004, .006, .017, .0026, .0022, c, STONE, 12); s.stairs(0, Y, .051, .0075, .01, .002, 2, '8a7a62', WOOD); [s.box(x, .013 + 0, .0062, .0026, .0055, .0006, '3a2c20') for x in (-.008, 0, .008)]; [s.box(x, .026, .0062, .0026, .005, .0006, '3a2c20') for x in (-.008, 0, .008)]; folk(s, ((.004, .006, .022), (-.008, .006, .024), (.012, .006, .02)))
        [s.tree(x, Y, z, .013, 'round', '86a552') for x, z in ((-.047, .012), (.047, -.008), (.0465, .016))]
    if n == 'rome':
        for q in (-1, 1): beds(s, q * .031, -.004, .031, .008, .02, 5); [s.lathe(q * .0095, -.004, z, [(.0011, 0), (.0008, .0012), (.0015, .003), (.0016, .0036)], LIME, STONE, 9) or s.blob(q * .0095, .0002, z, .0015, '5f8a3a', LEAF) for z in (.024, .032, .04)]
        s.lathe(0, -.004, .0425, [(.0018, 0), (.0014, .001), (.0011, .0014), (.0009, .024), (.0015, .025), (.0015, .026)], LIME, STONE, 12); s.loft([(0, .022, .0425), (0, .0255, .0425), (0, .027, .0425)], [(.0007, .0006), (.001, .0007), (.0004, .0004)], G, METAL, 8); s.blob(0, .0278, .0425, .0006, G, METAL, 1.2, 7)
    if n in ('islam', 'ottoman'):
        for q in (-1, 1): [s.box(q * (.006 + .0055 * j) + q * .0, .02, zz, .0022, .0022, .0014, 'e6d5ae', STONE) for j in range(4) for zz in (.0165, -.0285)]; [s.lathe(q * .014, .02, zz, [(.0044, 0), (.0044, .0022), (.0046, .0024)], 'e6d5ae', STONE, 12) or s.dome(q * .014, .0222, zz, .0045, .005, a, METAL, 12, bulge=.18) for zz in (-.02,)]; beds(s, q * .0135, -.006, .036, .006, .013, 4)
        [s.box(sin(t) * .0172, .0215, -.006 + cos(t) * .0172, .0022, .0036, .0022, '2c4a5a', GLASS, yaw=t) for t in np.linspace(0, tau, 14, False)]; s.lathe(0, .0195, -.006, [(.0186, 0), (.0186, .0014), (.0176, .0015)], 'e6d5ae', STONE, 24)
    if n == 'india':
        for q in (-1, 1): [s.arch(q * (.0125 + .0068 * j), -.002, .0236, .0056, .013, .0016, 'e8b48a', STONE) for j in range(3)]; beds(s, q * .017, -.002, .0375, .013, .004, 5)
        parapet(s, 0, .018, 0, .059, .045, 'dc966a', .0022); s.box(0, -.0016, .036, .007, .0008, .015, '3f8fb0', WATER); [s.box(x, .0305, .0195, .054 if x == 0 else .001, .0012, .0022, 'e8b48a', STONE) for x in (0,)]
    if n == 'meso':
        for i in range(3): [s.box(q * (.026 - i * .007) * .9, -.004 + i * .009, .0105 - i * .005, .0032, .005, .0022, 'b0452f', STONE) or s.blob(q * (.026 - i * .007) * .9, .0014 + i * .009, .0112 - i * .005, .0011, 'e2d3ac', STONE) for q in (-1, 1)]
        for q in (-1, 1): s.loft([(q * .0095, -.006, .0315), (q * .0095, .004, .021), (q * .0095, .0145, .009), (q * .0095, .021, .0015)], [.0014] * 4, '7f9f6a', STONE, 8, fine=3); s.loft([(q * .0095, -.0055, .031), (q * .0095, -.0042, .0345), (q * .0095, -.0045, .0368)], [(.0018, .0016), (.0022, .0019), (.0012, .0008)], '8fae74', STONE, 9, fine=2); [s.box(q * .038, -.001, zz, .0125, .0055, .003, '2c211c') for zz in (-.008, .001, .01, .019)]; [s.tree(q * .043, -.006, zz, h, k) for zz, h, k in ((-.034, .02, 'palm'), (.0385, .013, 'palm'))]; flag(s, q * .015, .021, -.004, .022, a)
        s.box(0, .043, -.0185, .026, .0085, .0022, 'd8c79d', STONE); [s.box(-.01 + j * .005, .0445, -.0172, .0026, .0056, .0006, ('b0452f', a)[j % 2], STONE) for j in range(5)]; folk(s, ((.006, -.006, .037), (-.004, -.006, .0385), (.018, -.006, .036), (.003, .021, -.002)), ('3f9f8a', 'e8dcc0', 'c4533a'))
    if n in ('steppe', 'tipis'):
        for x, z, y in ((.038, .03, 2.), (-.036, .032, .6), (.031, .037, 2.8)):
            with s.push(x, -.0115, z, y, .0042): c = s.rng.choice(('5a3a24', '3a2a20', '8a6a44')); s.loft([(-.75, 1.1, 0), (0, 1.08, 0), (.55, 1.12, 0), (.85, 1.6, 0), (1.05, 1.85, 0), (1.4, 1.62, 0)], [(.24, .26), (.27, .3), (.23, .26), (.14, .17), (.13, .14), (.07, .07)], c, FUR, 9, fine=2); [s.rod((e * .55, 0, q * .15), (e * .55, 1.05, q * .14), .07, c, FUR) for e in (-1, 1) for q in (-1, 1)]; s.loft([(-.8, 1.2, 0), (-1.0, .95, 0), (-1.02, .45, 0)], [.05, .08, .02], '1c1410', FUR, 6)
        s.lathe(.012, -.011, .03, [(.0024, 0), (.0018, .001)], '4a4038', ROCK, 9); s.blob(.012, -.0098, .03, .0012, 'ff9a3a', GLOW, 1.4); folk(s, ((.016, -.011, .031), (.009, -.011, .033), (-.012, -.011, .034), (.0, -.011, .028)), (a, 'b8482f', '3a5a7a'))
    if n in ('china', 'korea', 'japan', 'java', 'wat', 'khmer'):
        y = {'korea': -.006, 'java': -.006, 'khmer': -.002}.get(n, -.006); lamps(s, [(q * .024, zz) for q in (-1, 1) for zz in (.028, .038)] if n != 'khmer' else [(q * .012, .031) for q in (-1, 1)], y, '7a2a20'); folk(s, [(s.rng.uniform(-.014, .014), y, s.rng.uniform(.028, .04)) for _ in range(4)] if n != 'khmer' else [(.004, y, .031), (-.006, y, .029)])
        if n in ('china', 'korea', 'japan'): [s.tree(q * .043, y, zz, .015, 'pine' if n == 'japan' else 'round', *(() if n == 'japan' else ('86a552',))) for q in (-1, 1) for zz in (-.034, .039)]
        if n == 'china':
            for q in (-1, 1): s.box(q * .013, -.006, .034, .0034, .0024, .0034, WHITE, STONE); s.loft([(q * .013, -.0036, .0335), (q * .013, -.001, .0336), (q * .013, .0006, .0346)], [(.0011, .0013), (.0013, .0013), (.001, .001)], G, METAL, 9, fine=2); [s.box(x, .0016, .0112, .0045, .009, .0006, '7a2a1c', FACADE) for x in ()]
            [s.box(q * .0385 * t, -.0002, zz, .0012, .0022, .0012, WHITE, STONE) for q in (-1, 1) for t in np.linspace(.26, 1, 9) for zz in (.0195,)]; [s.box(q * .0245, .0014, .0195, .029, .0006, .0008, WHITE, STONE) for q in (-1, 1)]
        if n == 'java': [s.tree(q * .042, y, zz, .02, 'palm') for q in (-1, 1) for zz in (-.034, .026)]
        if n in ('wat', 'khmer'): [s.tree(q * .044, Y + .002 if n == 'khmer' else -.008, zz, .022, 'palm') for q in (-1, 1) for zz in ((-.0385, .006) if n == 'wat' else (-.0405, .0405))]
    if n in ('northern', 'celtic', 'longhouse', 'kraal', 'hunnic', 'pacific', 'motte'):
        y = -.0105 if n != 'pacific' else -.002; r = .034 if n not in ('northern', 'pacific') else .036; folk(s, [(s.rng.uniform(-.013, .013), y, r - s.rng.uniform(0, .01)) for _ in range(5)], ('8a4a2f', '5a6a3f', 'b89a5a', a)); s.lathe(.0, y, r - .006, [(.0022, 0), (.0017, .001)], '4a4038', ROCK, 9); s.blob(0, y + .0014, r - .006, .0011, 'ff9a3a', GLOW, 1.5)
        for q in (-1, 1): s.rod((q * .017, y, .031), (q * .017, y + .007, .031), .0005, OAK, WOOD); s.rod((q * .017 + .0062, y, .031), (q * .017 + .0062, y + .007, .031), .0005, OAK, WOOD); s.rod((q * .017 - .001, y + .0066, .031), (q * .017 + .0072, y + .0066, .031), .0004, OAK, WOOD); [s.box(q * .017 + .0013 + j * .0018, y + .0026, .031, .0013, .0038, .0004, ('a8563a', 'c9b08a')[j % 2], THATCH) for j in range(3)]
        if n in ('northern', 'celtic', 'motte'): [s.tree(q * .042, -.0105, zz, .017, 'pine' if n == 'northern' else 'round', *(() if n == 'northern' else ('86a552',))) for q in (-1, 1) for zz in (-.034, .03)]
        for x, z in ((.03, .036), (-.031, .036)): [s.rod((x - .003, y + .0006 + .0011 * j, z + (j % 2) * .0002 + k * .0011), (x + .003, y + .0006 + .0011 * j, z + k * .0011), .00055, '7a5a3a', WOOD) for j in range(2) for k in range(3 - j)]
    s.rng = ro

if __name__ == "__main__":
    out = []
    src = open(os.path.join(ROOT, "src/rules.gd")).read(); src = src[src.index("const RULERS"):]
    accents = re.findall(r'^\["[^\n]*?"([0-9a-f]{6})"', src, re.M)
    assert len(accents) == 71, len(accents)
    for i in range(71): s = Shape("Palace_%d" % i, i + 1); a = mix(accents[i], '857a69', .5); STYLE[i](s, a); dress(i, s, a); out.append(s)
    for n, f in (("Mulberry grove", mulberry), ("Canal garden", canals), ("Reef islet", reef), ("Platform mound", mound), ("Murex dye works", murex), ("Papyrus house", papyrus), ("Great Enclosure", enclosure), ("Scriptorium", scriptorium), ("Printing quarter", press), ("Cigar hall", cigar), ("Pearl bank", pearl), ("Tin dredge", dredge)): s = Shape(n, 5); f(s); out.append(s)
    for s in out:
        v = np.array(s.v); n = np.array(s.n); lo, hi = v[:, 1].min(), v[:, 1].max()
        for i in range(len(v)): s.c[i] = (lambda c, l: l + (c - l) * (.74 if s.u[i][0] not in (METAL, SPRAY, LEAF) else .92))(s.c[i], float(s.c[i] @ (.3, .59, .11))) * (.7 + .3 * min(1, (v[i, 1] - lo) / (hi - lo + 1e-6) * 1.8)) * (.75 + .25 * min(1, max(0, n[i][1] + 1)))
    for s in out: s.u2 = [(1.75, 0.) if u[0] != SPRAY and u[1] < .5 else w for u, w in zip(s.u, s.u2)]   # they are drawn twice as large as other houses, so their courses are cut finer
    write(os.path.join(ROOT, "art/palaces.glb"), out); print(len(out), 'models', sum(s.tris() for s in out), 'triangles')
