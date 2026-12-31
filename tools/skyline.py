"""What gives each town an outline of its own. Run: python tools/skyline.py. Writes art/skyline.glb.

Crown_<family>: the great tower or temple a people raises over its roofs before the age of steel, several to a town.
Tower_<age>_<n>: towers from the Industrial age on; every town builds from a short list of its own. Block_<age>_<n>: the lower
buildings between them. src/skyline.gd chooses and src/townscape.gd places them. The door is at +z.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
S = []
def new(name): s = Shape(name, len(S) + 311); S.append(s); return s
OAK = '7a5a3c'; DARK = '2c2622'; WHITE = 'ecebe4'; STEEL = '8d979e'; PALE = 'dfe3e2'
def ring(n, r, a0=0): return [(cos(a0 + tau * i / n) * r, sin(a0 + tau * i / n) * r) for i in range(n)]
def base(s, w, d, h, c, code=STONE): s.box(0, -.014, 0, w, h + .014, d, c, code)
def tier(s, y, w, d, h, c, code=FACADE, trim=None, x=0, z=0):
    s.box(x, y - (.014 if y == 0 else 0), z, w, h + (.014 if y == 0 else 0), d, c, code)
    if trim: s.box(x, y + h, z, w * 1.03, .0016, d * 1.03, trim, STONE)

# ---------------------------------------------------------------- the great towers of each people
s = new("Crown_gothic"); c = 'b9b09a'  # a west front with two spires, one a little lower
base(s, .03, .036, .024, c); s.gable(0, .024, -.003, .02, .016, .04, '596470', TILE, over=.05)
for q, h in ((-1, .056), (1, .049)):
    x = q * .0105; s.box(x, -.014, .0155, .0098, h + .014, .0098, c, STONE); [s.box(x, y, .0155, .0108, .0012, .0108, 'd0c8b4', STONE) for y in (.013, .027, h - .001)]
    s.lathe(x, h, .0155, [(.0068, 0), (.0003, .034)], '53606b', TILE, 8, False); [s.lathe(x + a, h, .0155 + b, [(.0011, 0), (.0002, .0068)], c, STONE, 5) for a in (-.0043, .0043) for b in (-.0043, .0043)]
    [s.box(x, y, .0207, .0032, .0082, .0006, DARK, PLAIN) for y in (.016, h - .013)]
s.box(0, .013, .0184, .0072, .0072, .0008, '3d5f86', GLASS); s.box(0, 0, .0186, .0055, .0098, .0012, '4a2c1c', WOOD)
for q in (-1, 1): [s.box(q * .0165, -.01, -.013 + .0085 * i, .0036, .026, .0018, 'a59c88', STONE, top=.6) for i in range(3)]
s = new("Crown_onion")  # a white church under five gilt and green domes
base(s, .03, .03, .026, 'ece6d6', PLASTER); s.box(0, .026, 0, .0318, .0018, .0318, 'cdbf9e', STONE); s.box(0, 0, .0168, .013, .012, .006, 'ece6d6', PLASTER); s.gable(0, .012, .0168, .013, .005, .008, '3f6b58', TILE, over=.1); s.box(0, 0, .0202, .0045, .008, .0006, '5a2f22', WOOD)
def onion(x, z, y, r, h, col): s.cyl(x, y, z, r * .72, h, 'ece6d6', PLASTER, 12); s.lathe(x, y + h, z, [(r * .76, 0), (r * 1.12, r * .75), (r * .86, r * 1.55), (r * .3, r * 2.2), (r * .06, r * 2.9)], col, METAL, 14); s.rod((x, y + h + r * 2.8, z), (x, y + h + r * 3.9, z), .0004, 'd9b04a', METAL, n=4); s.box(x, y + h + r * 3.4, z, r * .5, .0005, .0005, 'd9b04a', METAL)
onion(0, 0, .026, .0082, .022, 'd9a93c'); [onion(q * .0102, p * .0102, .026, .0046, .0105, ['3f7a66', '3a6f8a'][(q * p > 0)]) for q in (-1, 1) for p in (-1, 1)]
[s.box(q * .0102, .006, .0154, .0022, .0125, .0006, DARK, PLAIN) for q in (-1, 0, 1)]
s = new("Crown_minaret")  # a tiled dome between slender towers
base(s, .036, .032, .0165, 'e2cfa8', PLASTER); s.box(0, .0165, 0, .0372, .0016, .0332, 'c9b184', STONE); s.cyl(0, .018, -.002, .0118, .0078, 'e2cfa8', PLASTER, 16); s.dome(0, .0258, -.002, .0126, .0165, '2f8f94', TILE, 18, 6, .0004, .12); s.rod((0, .042, -.002), (0, .049, -.002), .0005, 'd9b04a', METAL, n=5)
s.box(0, -.014, .0165, .0165, .038, .0032, 'e2cfa8', PLASTER); s.box(0, 0, .0183, .0112, .0185, .0008, '2c5d6e', PLASTER); s.box(0, 0, .0189, .0052, .0112, .0006, DARK, PLAIN)
for q, h in ((-1, .062), (1, .062)): x = q * .0205; s.cyl(x, -.014, .0135, .0029, h + .014, 'ead9b4', PLASTER, 10, .0021); s.lathe(x, h * .72, .0135, [(.0024, 0), (.0044, .0012), (.0044, .0024), (.0022, .003)], '2f8f94', TILE, 10); s.lathe(x, h, .0135, [(.0026, 0), (.0028, .0024), (.0002, .0125)], '2f8f94', TILE, 10)
s = new("Crown_pagoda"); base(s, .03, .03, .004, 'a9a294')  # seven roofs with lifted corners
y = .004
for i in range(7):
    w = .021 - .0018 * i; h = .0062 - .0003 * i; s.lathe(0, y, 0, [(w * .5, 0), (w * .5, h)], 'a8432f', PLASTER, 8, False); s.lathe(0, y + h, 0, [(w * .86, .0006), (w * .62, .0016), (w * .4, .0038)], '3f5a50', TILE, 8, False); s.lathe(0, y + h - .0004, 0, [(w * .5, 0), (w * .86, .0008)], '6d2f22', WOOD, 8, False); y += h + .0034
s.rod((0, y, 0), (0, y + .0165, 0), .0009, 'd9b04a', METAL, .0003, 6); [s.lathe(0, y + .003 + .003 * i, 0, [(.0022 - .0003 * i, 0), (.0022 - .0003 * i, .0008)], 'd9b04a', METAL, 9) for i in range(4)]; s.box(0, .004, .0102, .0042, .0052, .0008, DARK, PLAIN); s.stairs(0, -.004, .017, .009, .006, .008, 3, 'b8b1a2')
s = new("Crown_shikhara"); base(s, .034, .04, .006, 'c08a5c')  # a clustered tower of carved stone over its porch
def beehive(x, z, y, w, h, c): s.lathe(x, y, z, [(w, 0), (w * 1.02, h * .15), (w * .94, h * .4), (w * .76, h * .65), (w * .48, h * .86), (w * .3, h * .94)], c, STONE, 12, False); [s.lathe(x, y + h * q, z, [(w * k, 0), (w * k + .0007, .0005), (w * k, .001)], 'dcb27c', STONE, 12, False) for q, k in ((.18, 1.02), (.34, .97), (.5, .88), (.66, .76), (.8, .58))]; s.lathe(x, y + h * .93, z, [(w * .3, 0), (w * .5, h * .02), (w * .3, h * .05), (.0003, h * .12)], 'd9b04a', METAL, 12)
beehive(0, -.006, .006, .0108, .06, 'cd9a68'); [beehive(q * .0105, -.006 + p * .0085, .006, .0052, .03, 'c08a5c') for q in (-1, 1) for p in (-1, 1)]
s.box(0, .006, .0115, .017, .012, .013, 'cd9a68', STONE); [s.box(0, .018 + .0026 * i, .0115, .018 - .0042 * i, .0026, .014 - .0032 * i, ['c08a5c', 'dcb27c'][i % 2], STONE) for i in range(4)]; s.box(0, .006, .0182, .0052, .0082, .0006, DARK, PLAIN); s.stairs(0, -.004, .0225, .009, .006, .01, 4, 'c9a27a')
s = new("Crown_pyramid")  # steep steps to a painted shrine with a tall comb
for i in range(7): w = .046 - .0048 * i; s.box(0, -.014 if i == 0 else .0068 * i, 0, w, .0068 + (.014 if i == 0 else 0), w * .92, ['c9bda0', 'b8a98a'][i % 2], STONE, top=.95)
s.box(0, .0476, -.001, .0132, .0085, .0098, 'b5442f', PLASTER); s.box(0, .0561, -.001, .0145, .0018, .0112, 'e0cf9c', STONE); s.box(0, .0579, -.0025, .0112, .0135, .0022, 'c9583a', PLASTER, top=.8); s.box(0, .0476, .0042, .0036, .0062, .0006, DARK, PLAIN)
for i in range(14): s.box(0, -.006 + .0036 * i, .0275 - .00168 * i, .0092, .0062, .0032, 'e4dabd', STONE)
for q in (-1, 1): s.box(q * .0056, 0, .022, .0014, .0036, .0036, 'b5442f', PLASTER); s.blob(q * .0062, .0505, .0062, .0014, 'ff9a3c', GLOW, 1.2, 6)
s = new("Crown_mud"); c = 'b98652'  # a hall of earth with three great towers, studded with beams
base(s, .044, .026, .018, c, PLASTER); [s.lathe(x, .018, z, [(.0016, 0), (.0003, .005)], c, PLASTER, 6) for x in (-.02, -.0075, .0075, .02) for z in (-.0115, .0115)]
for x, h, w in ((0, .058, .0098), (-.0142, .043, .0082), (.0142, .043, .0082)):
    s.box(x, -.014, .0118, w, h + .014, w * .9, c, PLASTER, top=.62); s.lathe(x, h, .0118, [(w * .3, 0), (.0004, .0082)], c, PLASTER, 7); s.blob(x, h + .0088, .0118, .0011, 'f3ead2', PLASTER, 1.3, 6)
    for j in range(int(h / .0085) - 1): y = .0105 + .0085 * j; k = w * (1 - .38 * (y + .014) / (h + .014)); [s.rod((x + p * k * .3, y, .0118), (x + p * k * .3, y, .0118 + k * .45 + .003), .0005, '5a4028', WOOD, n=4) for p in (-1, 0, 1)]; s.rod((x - k * .5 - .0026, y, .0118), (x + k * .5 + .0026, y, .0118), .0005, '5a4028', WOOD, n=4)
[s.box(x, 0, .0172, .0034, .0082, .0008, DARK, PLAIN) for x in (-.0142, 0, .0142)]
s = new("Crown_classical"); base(s, .036, .036, .005, 'd9cfba')  # a domed rotunda in two rings of columns
s.cyl(0, .005, 0, .0118, .018, 'e6dcc6', STONE, 20); [s.column(x, .005, z, .001, .0165, 'f3ecdc', 7) for x, z in ring(16, .0155)]; s.lathe(0, .0215, 0, [(.0172, 0), (.0172, .0022), (.0118, .003)], 'f0e8d6', STONE, 24); s.cyl(0, .0235, 0, .0104, .0125, 'e6dcc6', STONE, 18); [s.column(x, .024, z, .0008, .0098, 'f3ecdc', 6) for x, z in ring(12, .0118)]; s.lathe(0, .034, 0, [(.013, 0), (.013, .0018), (.0102, .0026)], 'f0e8d6', STONE, 22); s.dome(0, .0362, 0, .0106, .0135, 'b0653e', TILE, 20, 6, .0014); s.cyl(0, .049, 0, .0021, .0052, 'f3ecdc', STONE, 9); s.dome(0, .0542, 0, .0024, .003, 'd9b04a', METAL, 9, 3); s.rod((0, .057, 0), (0, .063, 0), .0004, 'd9b04a', METAL, n=4)
s.stairs(0, -.004, .0205, .013, .007, .009, 4, 'd9cfba'); s.box(0, .005, .012, .0045, .0092, .0006, DARK, PLAIN)
s = new("Crown_obelisk"); c = 'd9bd8a'  # two great pylons with flags, and a pair of needles before them
for q in (-1, 1): s.box(q * .0135, -.014, 0, .0205, .046, .0105, c, STONE, top=.8); s.box(q * .0135, .032, 0, .0178, .002, .0098, 'e8d3a4', STONE); s.box(q * .0135, .011, .0048, .0115, .013, .0008, 'b5703c', PLASTER); [s.rod((q * .0135 + p * .0052, 0, .0062), (q * .0135 + p * .0052, .0445, .0052), .0006, OAK, WOOD, n=5) for p in (-1, 1)]; [s.sheet([(q * .0135 + p * .0052, .0435, .0052), (q * .0135 + p * .0052 + .0052, .0425, .0052), (q * .0135 + p * .0052, .0395, .0052)], [(0, 1, 2), (2, 1, 0)], ['b5392f', '2f6f8a'][p > 0], PLAIN, (0, 0, 1)) for p in (-1, 1)]
s.box(0, -.014, 0, .0085, .034, .009, c, STONE); s.box(0, 0, .0047, .0048, .0145, .0008, DARK, PLAIN); s.box(0, -.014, -.017, .036, .03, .024, 'cfae78', STONE); s.box(0, .016, -.017, .0372, .0016, .0252, 'e8d3a4', STONE)
for q in (-1, 1): s.box(q * .0072, -.008, .0165, .0058, .0105, .0058, c, STONE); s.box(q * .0072, .0025, .0165, .0042, .0485, .0042, 'c98f6a', STONE, top=.6); s.lathe(q * .0072, .051, .0165, [(.0018, 0), (.0001, .0042)], 'e8c35a', METAL, 4, False)
s = new("Crown_watch"); base(s, .017, .017, .034, '9b9282')  # a stout stone lookout with a timber gallery
s.box(0, .034, 0, .0235, .0022, .0235, OAK, WOOD); s.box(0, .0362, 0, .021, .0085, .021, '8a6844', WOOD); s.hip(0, .0447, 0, .021, .0165, .021, '6b4a34', TILE, over=.22, ridge=.05); [s.rod((q * .008, .024, p * .008), (q * .0112, .034, p * .0112), .0008, OAK, WOOD, n=4) for q in (-1, 1) for p in (-1, 1)]; s.rod((0, .06, 0), (0, .072, 0), .0005, OAK, WOOD, n=4); s.sheet([(0, .0715, 0), (.0085, .0695, 0), (0, .0672, 0)], [(0, 1, 2), (2, 1, 0)], 'b5382c', PLAIN, (0, 0, 1)); s.box(0, 0, .0087, .0052, .0092, .0008, DARK, PLAIN); [s.box(0, y, .0087, .0016, .0045, .0006, DARK, PLAIN) for y in (.0145, .0245)]; s.box(-.0145, -.014, -.002, .0135, .0245, .016, '9b9282', STONE); s.gable(-.0145, .0105, -.002, .0135, .009, .016, '6b4a34', TILE, over=.12)

# ---------------------------------------------------------------- 10 Industrial
s = new("Tower_10_0"); c = 'a5553c'  # a great mill: six floors of windows and a stack that smokes over them
tier(s, 0, .056, .03, .046, c, FACADE, 'd8c9a6'); s.box(-.0225, -.014, .0165, .0112, .075, .0112, c, FACADE); s.hip(-.0225, .061, .0165, .0112, .0095, .0112, '6f7a80', TILE, over=.16, ridge=.05); s.box(0, .0476, 0, .054, .003, .028, '7f878c', TILE, top=.9)
[s.box(-.012 + .0125 * i, .049, 0, .007, .0036, .02, 'a9c2c8', GLASS, top=.7) for i in range(3)]; s.box(.0205, -.014, -.0225, .0125, .028, .0125, c, STONE); s.cyl(.0205, .012, -.0225, .0044, .074, 'b4623f', STONE, 14, .0028); [s.cyl(.0205, y, -.0225, .0036, .0016, 'e0d2ae', STONE, 14) for y in (.0745, .084)]; [s.box(x, 0, .0155, .0052, .0068, .0008, '3a2c26', WOOD) for x in (-.006, .006, .018)]
s = new("Tower_10_1"); c = 'c07d58'  # a town hall with a clock tower
tier(s, 0, .05, .026, .026, c, FACADE, 'e3d6b8'); s.hip(0, .0275, 0, .05, .0115, .026, '66808a', TILE, over=.05); [(s.box(q * .02, -.014, .004, .0118, .046, .024, c, FACADE), s.hip(q * .02, .032, .004, .0118, .0125, .024, '66808a', TILE, over=.08)) for q in (-1, 1)]
s.box(0, -.014, .009, .0125, .076, .0125, c, FACADE); s.box(0, .044, .009, .0142, .0018, .0142, 'e3d6b8', STONE); [s.box(a * .0072, .0485, .009 + b * .0072, .0085 if b else .0006, .0085, .0085 if a else .0006, 'f6eed6', GLOW) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))]; s.box(0, .062, .009, .0145, .0022, .0145, 'e3d6b8', STONE); s.hip(0, .0642, .009, .0125, .0235, .0125, '66808a', TILE, over=.06, ridge=.02); s.rod((0, .086, .009), (0, .094, .009), .0005, 'd9b04a', METAL, n=4); s.box(0, 0, .0157, .0055, .0092, .0008, '4a2c1c', WOOD)
s = new("Tower_10_2")  # a gasholder in its frame of iron columns
s.cyl(0, -.012, 0, .0205, .038, '7d8c92', METAL, 24); s.dome(0, .026, 0, .0205, .0045, '8b9aa0', METAL, 24, 3); s.cyl(0, -.012, 0, .0232, .0145, 'a5644c', STONE, 24)
for x, z in ring(10, .0235): s.rod((x, 0, z), (x, .046, z), .0009, '39474c', METAL, n=5)
for y in (.0165, .031, .0455): s.loft([(cos(tau * i / 20) * .0235, y, sin(tau * i / 20) * .0235) for i in range(21)], [.0007] * 21, '39474c', METAL, 4)

# ---------------------------------------------------------------- 11 Information
s = new("Tower_11_0"); c = 'd9c7a0'  # limestone set back in steps to a steel crown
for y, w, d, h in ((0, .044, .034, .05), (.05, .034, .028, .045), (.095, .024, .022, .045), (.14, .015, .015, .018)): tier(s, y, w, d, h, c, FACADE, 'efe2c2'); [s.box(q * w * .28, y, d / 2 + .0004, w * .1, h, .0012, 'efe2c2', STONE) for q in (-1, 1)]
s.lathe(0, .158, 0, [(.0082, 0), (.0068, .008), (.0036, .017), (.0008, .026)], '9fb0b8', METAL, 8, False); s.rod((0, .182, 0), (0, .212, 0), .0007, PALE, METAL, .0002, 5); s.box(0, 0, .0176, .014, .0098, .0014, '3a3028', GLASS)
s = new("Tower_11_1")  # a black slab with bright bronze ribs
s.box(0, -.014, 0, .044, .152, .017, '33424c', GLASS); [s.box(-.02 + .008 * i, 0, 0, .0011, .138, .0184, 'b08a52', METAL) for i in range(6)]; s.box(0, .138, 0, .045, .0026, .018, 'b08a52', METAL); s.box(.008, .1406, 0, .012, .006, .011, '55626a', METAL); s.box(0, -.012, 0, .05, .0195, .026, '55626a', GLASS); [s.rod((.004 + .008 * q, .146, 0), (.004 + .008 * q, .163, 0), .0005, PALE, METAL, n=4) for q in (0, 1)]
s = new("Tower_11_2")  # a tapering shaft, its faces turned with the height, tinted gold
k = 9; v = []; f = []
for q in range(k + 1): y = -.014 if q == 0 else .19 * q / k; w = .0195 * (1 - .52 * (q / k) ** 1.3); a = .12 * q; v += [(cos(a + tau * (i + .5) / 4) * w * 1.35, y, sin(a + tau * (i + .5) / 4) * w * 1.35) for i in range(4)]
for q in range(k): f += [(q * 4 + (i + 1) % 4, q * 4 + i, q * 4 + 4 + i, q * 4 + 4 + (i + 1) % 4) for i in range(4)]
f.append(tuple(range(k * 4, k * 4 + 4))[::-1]); s.add(v, f, 'c2a46a', GLASS); s.rod((0, .19, 0), (0, .222, 0), .0008, PALE, METAL, .0002, 5); s.box(0, -.012, 0, .044, .0165, .04, 'cfd2ce', FACADE)
s = new("Tower_11_3")  # two white slabs joined by a bridge
for q, h in ((-1, .138), (1, .118)): s.box(q * .0125, -.014, q * .002, .0165, h + .014, .024, 'eceae2', FACADE); s.box(q * .0125, h, q * .002, .0172, .0022, .0248, 'c9ccc8', STONE); s.box(q * .0125, 0, q * .002 + .0122, .0052, h, .0012, '6fa3b8', GLASS)
s.box(0, .082, 0, .0145, .0082, .0125, '6fa3b8', GLASS); s.box(0, -.012, 0, .05, .0185, .032, '9aa7aa', GLASS); s.box(-.0125, .14, 0, .008, .0052, .008, 'c9ccc8', METAL)
s = new("Tower_11_4")  # a green glass prism with a sloping top
v = [(-.0165, -.014, -.0145), (.0165, -.014, -.0145), (.0165, -.014, .0145), (-.0165, -.014, .0145), (-.0165, .172, -.0145), (.0165, .128, -.0145), (.0165, .118, .0145), (-.0165, .158, .0145)]; s.add(v, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], '5f9c90', GLASS)
[s.box(x, 0, z, .0014, .118, .0014, PALE, METAL) for x in (-.0165, .0165) for z in (-.0145, .0145)]; s.box(0, -.012, 0, .042, .0155, .036, 'b9c2bf', FACADE)
s = new("Block_11_0")  # offices in brick and glass, plant on the roof
s.box(0, -.014, 0, .042, .054, .028, 'b08364', FACADE); s.box(.0125, -.014, .001, .0175, .064, .03, '7f9dab', GLASS); s.box(-.008, .04, 0, .014, .0042, .012, 'b7bab6', METAL); s.box(.0125, .05, 0, .0085, .0046, .012, 'c9ccc8', METAL); s.box(0, 0, .0145, .036, .0058, .0012, '3a4a52', GLASS)
s = new("Block_11_1")  # flats round a court, in cream
for x, z, w, d, h in ((0, -.0125, .046, .012, .036), (-.017, .003, .012, .022, .03), (.017, .003, .012, .022, .042)): s.box(x, -.014, z, w, h + .014, d, ['e6d9bd', 'dfc9a4', 'e9e2d2'][int(h * 1000) % 3], FACADE); s.box(x, h, z, w * 1.03, .0014, d * 1.03, 'b8b2a2', STONE)
s.box(0, -.0002, .003, .021, .0008, .019, '5f8040', LEAF); [s.blob(x, .0045, z, .0036, '4c7a34') for x, z in ((-.005, .002), (.005, .007))]
def suburb(name, wall, roof, w=.024):
    s = new(name); s.box(0, -.014, 0, w, .0245, .0185, wall, PLASTER); s.gable(0, .0105, 0, .0185, .0062, w, roof, TILE, yaw=pi / 2, over=.18); s.box(w * .56, -.014, .0015, .0105, .0215, .0145, wall, PLASTER); s.gable(w * .56, .0075, .0015, .0105, .0044, .0145, roof, TILE, over=.18); s.box(-.003, 0, .0096, .0036, .0068, .0008, '7a2f28', WOOD); [s.box(x, .0026, .0096, .0046, .0036, .0006, '9cc0cc', GLASS) for x in (-.0092, .0038)]; s.box(w * .56, 0, .0091, .0072, .0052, .0006, 'f4f3ee', WOOD); s.blob(-.0145, .003, .0125, .0036, '4f7f38'); s.box(-w * .3, .0125, -.004, .0026, .0085, .0026, 'a4604a', STONE)
suburb("Block_11_2", 'f4ead2', 'd98a62'); suburb("Block_11_3", 'e6ecea', 'a3b4c0', .022); suburb("Block_11_4", 'f0d8b0', 'c99468', .026)

# ---------------------------------------------------------------- 12 Planetary
def green(s, x, y, z, r, n=7, k=.003): [s.blob(x + cos(tau * i / n) * r, y, z + sin(tau * i / n) * r, k * (.8 + .5 * s.rng.random()), s.rng.choice(['5c8a42', '6f9d4a', '4b7a3c'])) for i in range(n)]
s = new("Tower_12_0")  # a sail of white shell with a glass edge
s.loft([(0, -.014, 0), (.002, .04, 0), (.0035, .09, 0), (.001, .135, 0), (-.0065, .172, 0)], [(.0185, .0098), (.0182, .0098), (.0152, .0085), (.0098, .0058), (.0012, .0012)], 'eef1ee', FACADE, 16, up=(0, 0, 1), fine=3); s.loft([(-.0165, 0, 0), (-.0152, .05, 0), (-.012, .1, 0), (-.0095, .14, 0), (-.0065, .176, 0)], [.0016] * 4 + [.0005], '7fd0dc', GLOW, 6, fine=3); s.cyl(0, -.012, 0, .0245, .0145, 'dfe5e2', PLASTER, 20); green(s, 0, .0042, 0, .0225, 9)
s = new("Tower_12_1")  # three round decks of forest held on a single stem
s.lathe(0, -.014, 0, [(.0085, 0), (.0058, .04), (.0048, .1), (.004, .15)], 'eef1ee', PLASTER, 14)
for y, r in ((.034, .0225), (.072, .0195), (.108, .0165), (.14, .0125)): s.lathe(0, y, 0, [(.005, -.0065), (r, 0), (r, .0085), (r * .94, .0098), (.004, .0098)], 'a9d3d6', GLASS, 22); s.lathe(0, y + .0092, 0, [(r * 1.03, 0), (r * 1.03, .0012), (r * .9, .0014)], 'f7f8f5', PLASTER, 22); green(s, 0, y + .0122, 0, r * .72, 7, .0034)
s = new("Tower_12_2")  # a slim blade with a ring of wind turbines at its head
s.loft([(0, -.014, 0), (0, .08, 0), (0, .15, 0), (0, .198, 0)], [(.0145, .0072), (.0115, .006), (.0072, .0042), (.001, .0008)], 'b8dbe0', GLASS, 12, up=(0, 0, 1), fine=2); [s.loft([(q * .0145, 0, 0), (q * .0116, .08, 0), (q * .0074, .15, 0), (0, .2, 0)], [.0011, .0009, .0007, .0004], 'f7f8f5', METAL, 6, fine=2) for q in (-1, 1)]; s.loft([(cos(tau * i / 24) * .0125, .128 + sin(tau * i / 24) * .0125, 0) for i in range(25)], [.0011] * 25, 'f7f8f5', METAL, 6); s.box(0, -.012, 0, .038, .0155, .026, 'e4ebe8', FACADE); green(s, 0, .0045, 0, .0165, 6)
s = new("Block_12_0")  # curved terraces like a hillside
for i in range(5): k = 1 - .15 * i; s.lathe(0, .0085 * i - (.014 if i == 0 else 0), -.0032 * i, [(.0235 * k, 0), (.0235 * k, .0062 + (.014 if i == 0 else 0))], '9ccdd2', GLASS, 20, sz=.66); s.lathe(0, .0085 * i + .0062, -.0032 * i, [(.0235 * k, 0), (.025 * k, .0006), (.025 * k, .0022), (.02 * k, .0023)], 'f3f5f1', PLASTER, 20, sz=.66); [s.blob(cos(a) * .0225 * k, .0085 * i + .0092, sin(a) * .0145 * k - .0032 * i, .0022, ['5c8a42', '6f9d4a'][i % 2]) for a in (.4, 1.1, 2.0, 2.7)]
# ---------------------------------------------------------------- 13 Stellar
s = new("Tower_13_0")  # a sheaf of silver needles
for x, z, h, r in ((0, 0, .215, .0085), (.0105, .004, .165, .0062), (-.0095, .006, .142, .006), (.002, -.0105, .182, .0062), (-.0075, -.0065, .115, .005)): s.lathe(x, -.014, z, [(r * 1.25, 0), (r, h * .2), (r * .82, h * .6), (r * .3, h * .92), (.0003, h)], ['aebccb', 'c4d0d9', '9fb1c2'][int(h * 1000) % 3], GLASS, 10); s.lathe(x, h * .55, z, [(r * .86, 0), (r * 1.3, .001), (r * .86, .002)], '7fd9ff', GLOW, 14)
s = new("Tower_13_1")  # stacked discs round a shaft of light, with ships at rest
s.cyl(0, -.014, 0, .0042, .176, 'e8f6ff', GLOW, 10, .002)
for i in range(7): y = .012 + .022 * i; r = [.021, .0175, .022, .0165, .0195, .014, .0098][i]; s.lathe(0, y, 0, [(.003, -.0042), (r * .82, -.001), (r, .0012), (r * .9, .0036), (.003, .0062)], ['b4c1cb', 'cfd9df'][i % 2], METAL, 24); s.lathe(0, y + .0008, 0, [(r * 1.0, 0), (r * 1.02, .0006), (r * 1.0, .0012)], '7fd9ff', GLOW, 24)
s = new("Tower_13_2")  # a great arch of hull plates with a landing deck at its crown
s.loft([(cos(a) * .0215, sin(a) * .12 - .01, 0) for a in [pi * i / 14 for i in range(15)]], [(.0062 - .0024 * sin(pi * i / 14), .0072) for i in range(15)], 'b9c6d0', GLASS, 10, up=(0, 0, 1)); s.lathe(0, .11, 0, [(.004, -.005), (.0165, 0), (.0165, .0018), (.004, .0026)], 'eef2f3', METAL, 24); s.lathe(0, .1122, 0, [(.0125, 0), (.0125, .0006), (.0112, .0006)], 'ffd76a', GLOW, 24); s.rod((0, .112, 0), (0, .16, 0), .0011, 'eef2f3', METAL, .0003, 6); s.box(0, -.012, 0, .05, .0135, .024, 'aab7c0', METAL)
# ---------------------------------------------------------------- 14 Galactic
def shard(s, x, y, z, r, h, c, lean=0, n=6): 
    with s.push(x, y, z, s.rng.random() * 3, 1, lean, lean * .5): s.lathe(0, 0, 0, [(r * .7, 0), (r, h * .3), (r * .7, h * .78), (.0003, h)], c, GLASS, n, False)
s = new("Tower_14_0")  # twin crystals that lean on one light
shard(s, -.0085, -.014, 0, .0092, .205, '8f86d8', .02); shard(s, .0092, -.014, .002, .0082, .17, 'c3b4f4', -.02); shard(s, 0, -.014, -.0095, .0062, .12, '7fa6e6'); s.blob(0, .108, .001, .0052, 'ffe9a8', GLOW, 1, 16); s.cyl(0, -.012, 0, .0225, .0135, 'e4def2', PLASTER, 18)
s = new("Tower_14_1")  # a stair of rings hung in the air about a pale core
s.lathe(0, -.014, 0, [(.0098, 0), (.0062, .03), (.0042, .1), (.0003, .2)], 'efeafa', PLASTER, 14); s.moving(BOB, .0016, .7)
for i in range(6): y = .034 + .026 * i; r = .0195 - .0022 * i; s.loft([(cos(tau * k / 24) * r, y + .004 * sin(tau * k / 24 + i), sin(tau * k / 24) * r) for k in range(25)], [(.0026 - .0002 * i, .0014)] * 25, ['a99be8', 'ffe9a8', '86a4ea'][i % 3], [GLASS, GLOW, GLASS][i % 3], 6)
s.still()
s = new("Tower_14_2")  # a broken moon held over a cup
s.lathe(0, -.014, 0, [(.0165, 0), (.0072, .03), (.0052, .07), (.0145, .098), (.0165, .108)], 'cfc6ea', METAL, 18); s.moving(BOB, .002, .9); s.blob(0, .13, 0, .0145, 'a99be8', GLASS, 1, 18); s.loft([(cos(tau * i / 28) * .0215, .13 + .006 * cos(tau * i / 28), sin(tau * i / 28) * .0215) for i in range(29)], [(.0022, .0006)] * 29, 'ffe9a8', GLOW, 5); s.still()
if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles", {s.name: s.tris() for s in S})
    bake(S, 14)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/skyline.glb"), S)
