"""What joins buildings and roads to uneven ground: stone courses, steps, gates and bridges. Run: python tools/footings.py. Writes art/footings.glb."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from math import sin, cos, pi, tau
L = []
def new(name, seed=None): s = Shape(name, seed or len(L) + 91); L.append(s); return s
S1, S2, WD, WD2, IR = 'a39a88', '8d8474', '7a5a3a', '8f6f49', '565c61'

# One course of a footing, a unit wide, so that it can be drawn out to any footprint.
s = new("Plinth"); s.box(0, 0, 0, 1, .0385, 1, S2, STONE); s.box(0, .035, 0, 1.012, .005, 1.012, S1, STONE)
s = new("Steps")
for i in range(4): s.box(0, -.0375 - .0075 * 0, .0045 + i * .0075, .022, .0375 - i * .0075, .0078, [S1, S2][i % 2], STONE)
for q in (-1, 1): s.box(q * .0125, -.04, .016, .003, .043, .034, S2, STONE, top=.96)
# A gate through a town wall: two towers, a passage wide enough for a cart, and its road.
s = new("Town gate")
for q in (-1, 1):
    s.box(q * .031, -.06, 0, .021, .125, .024, S1, STONE, top=.95); s.box(q * .031, .065, 0, .024, .005, .027, S2, STONE)
    for i in range(3):
        for j in (-1, 1): s.box(q * .031 + (i - 1) * .009, .07, j * .0112, .005, .006, .004, S1, STONE)
    s.box(q * .0195, -.06, 0, .0045, .096, .02, S2, STONE); s.rod((q * .031, .07, 0), (q * .031, .098, 0), .0007, WD, WOOD); s.box(q * .031 + .0055, .087, 0, .011, .008, .0006, 'a33a2c', PLAIN)
for i in range(7):
    a = pi * i / 6; s.box(.0175 * cos(a), .032 + .013 * sin(a), 0, .0068, .0055, .021, S1 if i % 2 else S2, STONE)
s.box(0, .049, 0, .043, .016, .018, S1, STONE); s.box(0, .064, 0, .044, .004, .02, S2, STONE)
for i in range(4): s.box((i - 1.5) * .0105, .068, .0085, .005, .006, .003, S1, STONE)
for q in (-1, 1): s.box(q * .0135, -.004, .0145, .0025, .036, .0125, WD, WOOD)
# Bridges span one unit along z, their deck at height zero, a little over the width of a road.
W = .046
def parapet(s, c, code, h=.007, t=.0035):
    for q in (-1, 1): s.box(q * W / 2, -.002, 0, t, h + .002, 1, c, code)
s = new("Timber bridge"); s.box(0, -.005, 0, W, .005, 1, WD2, WOOD)
for i in range(6):
    z = (i - 2.5) * .18
    for q in (-1, 1): s.rod((q * W * .42, -.09, z), (q * W * .42, .012, z), .0025, WD, WOOD); s.box(q * W * .3, -.011, z, .022, .005, .012, WD, WOOD)
    s.rod((-W * .42, -.05, z), (W * .42, -.012, z), .0016, WD, WOOD)
for q in (-1, 1): s.box(q * W * .42, .0095, 0, .0025, .0022, 1, WD, WOOD)
def arched(name, n, c, d, code, thick):
    s = new(name); s.box(0, -.004, 0, W, .004, 1, d, code); m = 10; span = 1 / n
    for q in (-1, 1):
        for k in range(n):
            z0 = -.5 + k * span; r = span / 2 - thick
            for i in range(m):
                a, b = pi * i / m, pi * (i + 1) / m
                f = lambda t: (z0 + span / 2 - r * cos(t), -.052 + .044 * sin(t))
                (za, ya), (zb, yb) = f(a), f(b); x = q * W / 2
                s.sheet([(x, ya, za), (x, yb, zb), (x, 0, zb), (x, 0, za)], [(0, 1, 2, 3)], c, code, (q, 0, 0))
                if q > 0: s.sheet([(-x, ya, za), (-x, yb, zb), (x, yb, zb), (x, ya, za)], [(0, 1, 2, 3)], d, code, (0, -1, 0))
    for k in range(n + 1):
        z = -.5 + k * span; s.box(0, -.12, z, W * 1.04, .118, thick * 2 if 0 < k < n else thick * 2.4, c, code)
        if 0 < k < n:
            for q in (-1, 1): s.box(q * W * .56, -.12, z, .012, .085, thick * 1.5, d, code, top=.5)
    return s
s = arched("Stone bridge", 3, S1, S2, STONE, .022); parapet(s, S1, STONE)
s = new("Iron bridge"); s.box(0, -.006, 0, W, .006, 1, IR, METAL)
for q in (-1, 1):
    s.box(q * W / 2, .024, 0, .003, .0035, 1, IR, METAL); s.box(q * W / 2, -.003, 0, .003, .004, 1, IR, METAL)
    for i in range(8):
        z = -.5 + i / 8; s.rod((q * W / 2, 0, z), (q * W / 2, .025, z + .0625), .0014, IR, METAL); s.rod((q * W / 2, .025, z + .0625), (q * W / 2, 0, z + .125), .0014, IR, METAL)
for z in (-.47, 0, .47): s.box(0, -.12, z, W * 1.05, .115, .035, S2, STONE, top=.9)
for i in range(4): s.box(0, .025, -.375 + i * .25, W, .0025, .004, IR, METAL)
s = new("Modern bridge"); s.box(0, -.007, 0, W * 1.12, .007, 1, 'b4b3ad', PLASTER); s.box(0, -.014, 0, W * .6, .008, 1, '9c9b96', PLASTER)
for q in (-1, 1): s.box(q * W * .56, 0, 0, .0025, .006, 1, 'c4c3bd', PLASTER)
for z in (-.3, .3): s.box(0, -.12, z, W * .5, .108, .022, 'a3a29c', PLASTER, top=.8); s.box(0, -.018, z, W * .95, .006, .03, 'a3a29c', PLASTER)
for i in range(4):
    z = -.375 + i * .25; s.rod((W * .56, 0, z), (W * .56, .03, z), .0008, IR, METAL); s.box(W * .5, .03, z, .008, .0012, .0025, 'ffe2a8', GLOW)
# A sloping prop for a high wall.
s = new("Buttress"); s.box(0, -.05, .008, .008, .085, .02, S2, STONE, top=.45)
# Where an aqueduct begins and ends: a stone house over the tank, its channel at the height of the channel of the arches.
s = new("Cistern"); s.box(0, -.3, 0, .036, .33, .034, S1, STONE); s.box(0, .028, 0, .04, .004, .038, S2, STONE)
for q in (-1, 1): s.box(0, .032, q * .0145, .034, .018, .004, S1, STONE); s.box(q * .015, .032, .0, .004, .009, .026, S1, STONE)
s.box(0, .032, 0, .028, .009, .026, '6fa0a8', WATER); s.box(0, .05, 0, .038, .003, .036, S2, STONE); s.hip(0, .053, 0, .037, .014, .035, '9c5a42', TILE, ridge=0)
# Power cables hang from mast to mast: one unit along z, everything else to the measure of the mast.
s = new("Cables")
for y, w in ((.053, .0226), (.063, .0188), (.072, .0122)):
    for q in (-1, 1):
        P = [(q * w, y - .02 * (1 - (2 * t / 8 - 1) ** 2), t / 8 - .5) for t in range(9)]
        for a, b in zip(P, P[1:]): s.rod(a, b, .00035, '3a3d40', METAL, n=3)
# A low wall along the outer edge of a road cut into a hillside.
for n, a, b in (("White parapet", 'efe9dc', '7e2f2a'), ("Brick parapet", 'b0704a', '96593a')):
    s = new(n); s.box(0, -.06, 0, .03, .072, .005, a, PLASTER if a == 'efe9dc' else STONE); s.box(0, .012, 0, .03, .002, .0065, b, STONE)
if __name__ == "__main__":
    bake(L, 14, reach=.05, deep=.45)
    print({s.name: s.tris() for s in L})
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/footings.glb"), L)
