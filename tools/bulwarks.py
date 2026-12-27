"""Walls, towers, gates and forts for the five eras, the airfield, and the great house of money. Run: python tools/bulwarks.py. Writes art/bulwarks.glb.

One unit is the width of a map tile. A length of wall runs along x, its outer face towards +z; towers stand between lengths.
Eras: 0 stakes of the stone ages, 1 ancient brick, 2 cut stone of the middle ages, 3 concrete and steel, 4 shells that carry a field of light.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
B = []
def new(name): s = Shape(name, len(B) + 411); B.append(s); return s
OAK, PALE, STEEL, LIT = '6b4a2e', 'a07d55', '7f8b93', '7fe0ff'
L = .062
def stake(s, x, z, h, r=.0021, y=-.05, c=OAK): s.rod((x, y, z), (x, h - .004, z), r, c, WOOD, r * .92, 6); s.lathe(x, h - .004, z, [(r * .92, 0), (.0002, .0052)], PALE, WOOD, 6)
def merlons(s, y, n, w, z, c, h=.005, d=.003, span=L): [s.box(-span / 2 + span * (i + .5) / n, y, z, w, h, d, c, STONE) for i in range(n)]

# ---- Walls, .062 long
s = new("Bulwark_0")
for i in range(15): stake(s, -L / 2 + L * (i + .5) / 15, .0008 * (i % 3 - 1), .017 + .0022 * ((i * 7) % 5) / 4, .0021, c=[OAK, '755234', '614327'][i % 3])
for y in (.004, .0115): s.rod((-L / 2, y, -.0026), (L / 2, y, -.0026), .0011, PALE, WOOD)
s.box(0, -.05, -.0052, L, .053, .0055, '7b6a4c', EARTH, top=.98)
for i in range(5): x = -.026 + i * .013; s.rod((x, -.004, .0125), (x + .002, .0075, .0045), .0008, PALE, WOOD, .0002, 4)
s = new("Bulwark_1"); s.box(0, -.05, 0, L, .068, .0115, 'c79f6d', PLASTER, top=1); s.box(0, .018, 0, L, .0016, .013, 'd9b883', PLASTER); merlons(s, .0196, 7, .0052, .0048, 'd0aa76', .0046, .0032); s.box(0, .006, .0059, L, .0022, .0006, '3f7d86', PLAIN); [s.box(-.026 + i * .013, -.05, .0066, .0036, .066, .0026, 'bd9361', PLASTER, top=.96) for i in range(5)]
s = new("Bulwark_2"); s.box(0, -.05, 0, L, .0745, .0115, 'a59f94', STONE); s.box(0, -.05, .0045, L, .0555, .0085, '938d82', STONE, top=1); s.box(0, .0235, .0038, L, .002, .0092, 'b3ada1', STONE); merlons(s, .0255, 6, .0058, .0072, 'aaa498', .0062, .0026); [s.box(-.0245 + i * .0163, .0205, .0072, .0018, .003, .0028, '8c867b', STONE) for i in range(4)]; [s.box(-.018 + i * .018, .0095, .00585, .001, .0075, .0004, '1c1a18') for i in range(3)]; s.box(0, .0235, -.0068, L, .0012, .0035, OAK, WOOD); [s.rod((x, .012, -.0056), (x, .0236, -.0083), .0005, OAK, WOOD, n=3) for x in (-.022, 0, .022)]
s = new("Bulwark_3"); s.box(0, -.05, 0, L, .069, .0125, 'a7a8a4', PLASTER, top=1); s.box(0, .019, 0, L, .003, .0065, '8f918e', PLASTER); [s.box(-.0207 + i * .0207, -.05, .0064, .0012, .069, .0004, '7d7f7c') for i in range(3)]; s.box(0, .0065, .00645, L, .0045, .0004, 'c9a23a', PLAIN)
for i in range(5): x = -.0248 + i * .0124; s.rod((x, .021, 0), (x, .0295, .0022), .0004, STEEL, METAL, n=4)
for y, z in ((.0235, .0006), (.0262, .0013), (.0289, .002)): s.rod((-L / 2, y, z), (L / 2, y, z), .00018, 'c9d0d4', METAL, n=3)
for i in range(3): x = -.02 + i * .02; s.box(x, -.012, .0125, .009, .012, .0052, '9b9c97', PLASTER, top=.6)
s = new("Bulwark_4"); s.loft([(-L / 2, -.012, 0), (L / 2, -.012, 0)], [(.0075, .0235)] * 2, 'dde2e6', METAL, 8, smooth=False); s.box(0, -.05, 0, L, .042, .0145, '3a4652', METAL, top=.96); s.loft([(-L / 2, .0125, 0), (L / 2, .0125, 0)], [(.0022, .0022)] * 2, LIT, GLOW, 8); s.box(0, .0015, .0072, L, .0012, .0014, LIT, GLOW); s.box(0, .0145, 0, L, .0165, .0007, LIT, GLASS); [s.box(q * (L / 2 - .002), -.05, 0, .004, .068, .0165, '55636f', METAL, top=.9) for q in (-1, 1)]
# ---- Towers
s = new("Turret_0")
for q in (-1, 1): [stake(s, q * .0075, z, .034, .0017) for z in (-.0075, .0075)]
s.box(0, .0215, 0, .0205, .0016, .0205, PALE, WOOD); [s.box(x, .0231, z, w, .0045, d, '755234', WOOD) for x, z, w, d in ((0, .0098, .0205, .0009), (0, -.0098, .0205, .0009), (.0098, 0, .0009, .0205), (-.0098, 0, .0009, .0205))]; s.lathe(0, .0335, 0, [(.0165, 0), (.0004, .0125)], 'a88f55', THATCH, 9)
[s.rod((-.0075, .002, z), (.0075, .0205, z), .0006, PALE, WOOD, n=4) for z in (-.0075, .0075)]; s.rod((.0025, -.005, -.0125), (.0025, .022, -.0098), .0005, PALE, WOOD, n=3); s.rod((-.0025, -.005, -.0125), (-.0025, .022, -.0098), .0005, PALE, WOOD, n=3)
s = new("Turret_1"); s.box(0, -.05, 0, .0255, .083, .0255, 'c79f6d', PLASTER, top=.92); s.box(0, .033, 0, .0262, .0022, .0262, 'd9b883', PLASTER); [s.box(x * .0098, .0352, z * .0098, .0058, .0056, .0058, 'd0aa76', PLASTER, top=.8) for x in (-1, 0, 1) for z in (-1, 0, 1) if x or z]; [s.box(x, .0165, .0121, .0026, .0062, .0006, '3a2b1e') for x in (-.006, .006)]; s.box(0, .0085, .0123, .0236, .0024, .0006, '3f7d86', PLAIN)
s = new("Turret_2"); s.cyl(0, -.05, 0, .0142, .089, 'a59f94', STONE, 18, .0128); s.lathe(0, .036, 0, [(.0128, 0), (.0158, .003), (.0158, .0075)], 'b3ada1', STONE, 18); [s.box(sin(tau * i / 9) * .0146, .0435, cos(tau * i / 9) * .0146, .0055, .0052, .0024, 'aaa498', STONE, yaw=tau * i / 9) for i in range(9)]; s.lathe(0, .0445, 0, [(.0118, 0), (.0003, .0235)], '5a6472', TILE, 14); s.rod((0, .066, 0), (0, .08, 0), .0004, OAK, WOOD, n=4); s.add([(0, .0795, 0), (0, .0735, 0), (.0125, .0765, .001)], [(0, 1, 2), (2, 1, 0)], 'a8322c', PLAIN, sheet=True); [s.box(sin(a) * .01345, .014, cos(a) * .01345, .0012, .008, .0006, '1c1a18', yaw=a) for a in (-.9, 0, .9)]
s = new("Turret_3"); s.lathe(0, -.05, 0, [(.0165, 0), (.0158, .068), (.0135, .072)], 'a7a8a4', PLASTER, 8, smooth=False); s.box(0, .0095, .0135, .0175, .0028, .0052, '16191b'); s.cyl(0, .022, 0, .0062, .0135, '8f918e', PLASTER, 10); s.lathe(0, .0355, 0, [(.0068, 0), (.0112, .0035), (.0112, .0095)], '5c7f91', GLASS, 10); s.lathe(0, .045, 0, [(.0122, 0), (.0122, .0014), (.001, .0036)], '6d7276', METAL, 10); s.rod((0, .048, 0), (0, .064, 0), .0004, STEEL, METAL, n=4); s.blob(0, .0645, 0, .0011, 'ff5a3a', GLOW, 1, 5)
s.rod((.004, .0385, .0105), (.0125, .0405, .0195), .0013, '3a4147', METAL, n=6); s.lathe(-.0085, .0245, .009, [(.0021, 0), (.0015, .0052)], '4b5a44', METAL, 7); s.rod((-.0085, .0285, .009), (-.0085, .0315, .0235), .0009, '2b3034', METAL, n=6)
s = new("Turret_4"); s.lathe(0, -.05, 0, [(.0155, 0), (.0135, .045), (.0085, .062), (.0072, .082), (.0105, .089)], 'dde2e6', METAL, 14); [s.loft([(sin(a) * .0145, -.012, cos(a) * .0145), (sin(a) * .0135, .018, cos(a) * .0135), (sin(a) * .0075, .043, cos(a) * .0075)], [.0022, .0018, .0009], '3a4652', METAL, 6, fine=2) for a in (0, tau / 3, 2 * tau / 3)]; s.blob(0, .0475, 0, .0068, LIT, GLOW, 1, 12)
for r, y in ((.0115, .0475), (.0085, .0555)): s.loft([(r * sin(tau * i / 20), y, r * cos(tau * i / 20)) for i in range(21)], [.0006] * 21, 'eef2f4', METAL, 5)
s.lathe(0, .0025, 0, [(.0139, 0), (.0139, .0014)], LIT, GLOW, 14)
# ---- Gates for the eras that have none of their own: an opening along x, its road through z
s = new("Gateway_0"); [stake(s, q * x, 0, h, .0024) for q in (-1, 1) for x, h in ((.0135, .036), (.0182, .029), (.0228, .024))]; s.rod((-.0175, .0275, 0), (.0175, .0275, 0), .0019, OAK, WOOD); s.box(0, .029, 0, .031, .0012, .0125, PALE, WOOD); s.gable(0, .0335, 0, .0325, .0085, .0145, 'a88f55', THATCH, yaw=pi / 2); [s.rod((q * .0135, .03, z), (q * .0135, .0345, z), .0009, OAK, WOOD, n=4) for q in (-1, 1) for z in (-.005, .005)]; [s.box(q * .0115, -.004, .0065, .0011, .0225, .0125, '755234', WOOD, yaw=q * .5) for q in (-1, 1)]; s.lathe(0, .0268, .003, [(.0004, -.0032), (.0021, 0), (.0015, .0022)], 'd9cfb8', PLAIN, 7)
s = new("Gateway_3"); [s.box(q * .0195, -.05, 0, .0125, .0775, .0165, 'a7a8a4', PLASTER, top=.94) for q in (-1, 1)]; s.box(0, .024, 0, .0505, .0055, .0135, '8f918e', PLASTER); s.box(0, .0262, .0069, .017, .0024, .0004, 'ffe2a0', GLOW); s.box(-.0205, .0015, .0086, .006, .0075, .0006, '5c7f91', GLASS)
s.rod((-.013, .0065, .0125), (.0125, .0085, .0125), .0007, 'c23b2a', METAL, n=5); s.box(-.0142, -.006, .0125, .0035, .0135, .0035, 'c9a23a', METAL); [s.box(x, .0075, .0125, .0028, .0016, .0016, 'eeeeea') for x in (-.0075, -.001, .0055)]; s.box(.0085, 0, -.0045, .0095, .0225, .0014, '59646b', METAL); [s.rod((q * .0195, .0295, 0), (q * .0195, .0385, .003), .0005, STEEL, METAL, n=4) for q in (-1, 1)]
s = new("Gateway_4"); [s.loft([(q * .022, -.05, 0), (q * .0215, .006, 0), (q * .0165, .0275, 0), (q * .0005, .0365, 0)], [(.0058, .0095), (.0052, .0085), (.0038, .0062), (.003, .0045)], 'dde2e6', METAL, 10, fine=3) for q in (-1, 1)]; [s.loft([(q * .0166, -.008, .004), (q * .0163, .008, .004), (q * .0125, .0225, .0035), (q * .0005, .0322, .003)], [.0008] * 4, LIT, GLOW, 5, fine=3) for q in (-1, 1)]; s.blob(0, .0385, 0, .0036, LIT, GLOW, .8, 9); s.box(0, -.008, 0, .031, .034, .0005, LIT, GLASS, top=.72)
# ---- Forts, one for the middle of a tile, about .24 across
def flag(s, x, y, z, h=.034, c='a8322c'): s.rod((x, y, z), (x, y + h, z), .0006, OAK, WOOD, n=4); s.add([(x, y + h, z), (x, y + h - .0095, z), (x + .019, y + h - .005, z + .002)], [(0, 1, 2), (2, 1, 0)], c, PLAIN, sheet=True)
s = new("Fort_0"); R = .092
for i in range(64):
    a = tau * i / 64
    if abs(a - pi) > pi - .14: continue
    stake(s, R * sin(a), R * cos(a), .031 + .004 * ((i * 5) % 4) / 3, .0046, c=[OAK, '755234', '614327'][i % 3])
s.lathe(0, -.03, 0, [(.088, 0), (.088, .0345), (.0835, .0345)], '7b6a4c', EARTH, 30)
for q in (-1, 1):
    x = q * .022
    [stake(s, x + a * .0075, .092 + b * .0075, .05, .0021) for a in (-1, 1) for b in (-1, 1)]; s.box(x, .037, .092, .021, .0018, .021, PALE, WOOD); s.lathe(x, .049, .092, [(.0175, 0), (.0004, .0145)], 'a88f55', THATCH, 9)
s.lathe(-.032, -.006, -.02, [(.026, 0), (.026, .0165), (.032, .0165), (.001, .043)], '9a7f4d', THATCH, 14); s.box(.032, -.006, -.018, .03, .0205, .046, OAK, WOOD); s.gable(.032, .0145, -.018, .031, .018, .048, 'a88f55', THATCH); flag(s, 0, 0, -.055, .058); s.lathe(0, .0005, .024, [(.009, 0), (.0075, .003)], '55504a', STONE, 9); s.lathe(0, .003, .024, [(.0045, 0), (.0003, .012)], 'ffab4a', GLOW, 7)
for i in range(22): a = tau * (i + .5) / 22; (abs(a - pi) < pi - .3) and s.rod((.118 * sin(a), .015, .118 * cos(a)), (.1 * sin(a), -.004, .1 * cos(a)), .0015, PALE, WOOD, .0004, 4)
s = new("Fort_1"); W, D, R0 = 'b08c5e', '9c7a50', 'b08c5e'   # old mudbrick from the ground to the battlements, worn round by rain
wear = lambda i: ((i * 37 + 11) % 17) / 17
for i in range(4):
    with s.push(yaw=i * pi / 2):
        for q in (-1, 1):
            s.box(q * .054, -.05, .098, .08, .0565, .0245, R0, PLASTER, top=.8); s.box(q * .054, .005, .098, .08, .0215 + .002 * wear(i + q + 3), .019, W, PLASTER, top=.86)
            [s.box(q * (.026 + j * .0185), -.05, .1085, .0072, .0745, .009, D, PLASTER, top=.7) for j in range(3)]
        for j in range(13):
            x = -.09 + j * .015; w = wear(j + i * 13)
            if abs(x) > .02 and w > .22: s.box(x, .0245, .0985, .0095, .0035 + .0042 * w, .0062, 'ba966a', PLASTER, top=.62)
        s.box(.1, -.05, .1, .041, .058, .041, R0, PLASTER, top=.835); s.box(.1, .007, .1, .034, .038 - .007 * wear(i * 5), .034, W, PLASTER, top=.8)
        for j in range(3):
            for f in (0, 1): s.rod((.1 + (j - 1) * .009, .03, .111), (.1 + (j - 1) * .009, .03, .1225), .0011, OAK, WOOD, n=4) if f == 0 else s.rod((.111, .03, .1 + (j - 1) * .009), (.1225, .03, .1 + (j - 1) * .009), .0011, OAK, WOOD, n=4)
        [s.box(.1 + x * .0115, .0405 - .007 * wear(i * 5), .1 + z * .0115, .0072, .0036 + .0035 * wear(i * 9 + n), .0072, 'ba966a', PLASTER, top=.6) for n, (x, z) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1), (0, 1), (1, 0))) if wear(i * 9 + n) > .2]
        s.box(.1, .0235, .1158, .0045, .0075, .0008, '2f2318')
        if i: s.box(0, -.05, .098, .03, .0565, .0245, R0, PLASTER, top=.8); s.box(0, .005, .098, .03, .0165 if i == 2 else .021, .019, W, PLASTER, top=.86)
        for j in range(4): x = -.07 + j * .046 + .012 * wear(j + i * 7); s.rock(x, -.012, .118, .009 + .006 * wear(j), .008, .008, 'a58458', PLASTER, 7, .25)
for q in (-1, 1): s.box(q * .0235, -.05, .101, .021, .092, .029, W, PLASTER, top=.8)
[s.rod((-.022, .0265 + j * .0022, .094 + j * .007), (.022, .0265 + j * .0022, .094 + j * .007), .0021, OAK, WOOD) for j in range(3)]; s.box(0, .031, .101, .034, .0052, .022, 'ba966a', PLASTER, top=.85); s.box(.0065, -.004, .112, .0125, .029, .0012, '4a3422', WOOD, yaw=.5)
for x, z, w, d, h in ((-.052, -.04, .034, .042, .0175), (-.055, .014, .03, .034, .0145), (.05, -.05, .042, .03, .016), (.058, .0, .026, .042, .019), (.03, .036, .024, .022, .012)):
    s.box(x, -.006, z, w, h + .006, d, 'b99a6e', PLASTER, top=.93); s.box(x, h, z, w * .97, .0014, d * .97, 'a58a5e', PLASTER); [s.rod((x - w * .56, h - .0025, z + (j - 1) * d * .3), (x + w * .56, h - .0025, z + (j - 1) * d * .3), .0009, OAK, WOOD, n=4) for j in range(3)]; s.box(x, 0, z + d * .485, .006, .0095, .001, '2f2318')
s.box(-.002, -.006, -.034, .036, .034, .036, W, PLASTER, top=.86); s.box(-.002, .028, -.034, .024, .013, .024, 'ba966a', PLASTER, top=.85); [s.rod((-.002 + (j - 1) * .009, .0225, -.018), (-.002 + (j - 1) * .009, .0225, -.0125), .0011, OAK, WOOD, n=4) for j in range(3)]
s.lathe(-.006, -.004, .036, [(.0062, 0), (.0066, .0062), (.005, .0062)], R0, STONE, 10); s.gable(.052, .0125, .062, .03, .009, .024, 'a88f55', THATCH); [s.rod((.052 + a * .012, -.004, .062 + b * .01), (.052 + a * .012, .013, .062 + b * .01), .001, OAK, WOOD, n=4) for a in (-1, 1) for b in (-1, 1)]; flag(s, -.002, .04, -.034, .034, '9a3a26')
s = new("Fort_2"); W = 'a59f94'
for i in range(4):
    with s.push(yaw=i * pi / 2):
        s.box(0, -.05, .096, .17, .0905, .0135, W, STONE)
        for j in range(12): s.box(-.079 + j * .01437, .0405, .1008, .0082, .0072, .0036, 'b3ada1', STONE)
        s.cyl(.096, -.05, .096, .0225, .115, W, STONE, 16, .0205); s.lathe(.096, .062, .096, [(.0205, 0), (.0245, .004), (.0245, .0105)], 'b3ada1', STONE, 16); s.lathe(.096, .0705, .096, [(.0195, 0), (.0004, .037)], '5a6472', TILE, 14); [s.box(.096 + sin(a) * .0212, .022, .096 + cos(a) * .0212, .0018, .0125, .0008, '1c1a18', yaw=a) for a in (.1, .8, 1.5)]
[s.cyl(q * .0215, -.05, .102, .0145, .1085, W, STONE, 14, .0135) for q in (-1, 1)]; [s.lathe(q * .0215, .0575, .102, [(.0158, 0), (.0158, .0055)], 'b3ada1', STONE, 14) for q in (-1, 1)]; s.box(0, .0245, .102, .03, .0255, .019, W, STONE); s.box(0, -.004, .1128, .0165, .0265, .001, '3b2c20', WOOD)
s.box(0, -.01, -.018, .056, .098, .052, 'aca69a', STONE, top=.97); [s.box(x, .088, z, .0095, .0078, .0095, 'b3ada1', STONE) for x in (-.0225, -.0075, .0075, .0225) for z in (-.04, .0045)]; [s.box(x, y, .0085, .0038, .0098, .0008, 'ffd98a', GLOW) for x in (-.0145, 0, .0145) for y in (.036, .06)]; s.box(-.054, -.006, .02, .026, .0225, .05, 'c9b999', FACADE); s.gable(-.054, .0165, .02, .027, .0155, .052, '7c5444', TILE); flag(s, 0, .088, -.018, .042)
s = new("Fort_3"); C, G = 'a7a8a4', '5f6a4d'
for i in range(5):
    with s.push(yaw=tau * i / 5):
        s.box(0, -.05, .088, .116, .0645, .02, G, EARTH, top=.86); s.box(0, -.05, .078, .11, .0705, .0085, C, PLASTER)
        s.lathe(.066, -.05, .0905, [(.0245, 0), (.0215, .069), (.0165, .0755)], C, PLASTER, 8, smooth=False); s.box(.066, .0085, .1095, .025, .0042, .008, '16191b')
        [s.box(-.036 + j * .024, .0205, .078, .0012, .0095, .0012, STEEL, METAL) for j in range(4)]; [s.rod((-.045, y, .078), (.042, y, .078), .0004, 'c9d0d4', METAL, n=3) for y in (.0245, .0285)]
s.box(-.024, -.01, -.02, .052, .0265, .036, C, PLASTER); s.box(-.024, .0165, -.02, .055, .0025, .039, '8f918e', PLASTER); s.box(-.024, .004, -.0013, .044, .0052, .001, '5c7f91', GLASS); s.cyl(.036, -.01, -.03, .0072, .0585, C, PLASTER, 10); s.lathe(.036, .0485, -.03, [(.0085, 0), (.0138, .004), (.0138, .0115)], '5c7f91', GLASS, 10); s.lathe(.036, .06, -.03, [(.0152, 0), (.0152, .0018), (.0015, .0055)], '6d7276', METAL, 10); s.rod((.036, .065, -.03), (.036, .088, -.03), .0006, STEEL, METAL, n=4)
with s.push(-.028, .032, -.022, .5, 1, -.7): s.lathe(0, 0, 0, [(.002, 0), (.0135, .0055), (.0145, .0068)], 'dfe3e4', METAL, 14); s.rod((0, .002, 0), (0, .0135, 0), .0006, STEEL, METAL, n=4)
s.cyl(-.028, .018, -.022, .0032, .013, STEEL, METAL, 7); s.lathe(.028, -.006, .03, [(.0225, 0), (.0225, .0085)], '8f918e', PLASTER, 16); s.lathe(.028, .0026, .03, [(.0205, 0), (.0002, .0003)], '4a4f52', STONE, 16); [s.box(.028 + x, .0031, .03 + z, w, .0004, d, 'f0eee6') for x, z, w, d in ((-.0062, 0, .0022, .018), (.0062, 0, .0022, .018), (0, 0, .0115, .0022))]
s.box(-.034, .0005, .034, .0125, .0075, .021, G, METAL, top=.86); s.box(-.034, .008, .032, .009, .005, .0095, G, METAL, top=.8); s.rod((-.034, .0105, .036), (-.034, .0115, .056), .001, '2b3034', METAL, n=6); flag(s, .0, 0, .062, .05, '34567a')
s = new("Fort_4"); C = 'dde2e6'
s.lathe(0, -.05, 0, [(.112, 0), (.106, .05), (.094, .058)], '55636f', METAL, 6, smooth=False); s.lathe(0, .0083, 0, [(.0965, 0), (.0965, .0022)], LIT, GLOW, 6, smooth=False)
for i in range(6):
    a = tau * i / 6; x, z = sin(a) * .1, cos(a) * .1
    s.loft([(x * 1.03, -.02, z * 1.03), (x, .032, z), (x * .84, .064, z * .84)], [(.0095, .0125), (.0075, .009), (.0022, .0026)], C, METAL, 9, fine=3); s.blob(x * .82, .0665, z * .82, .0045, LIT, GLOW, 1, 9); s.loft([(x * 1.09, -.004, z * 1.09), (x * 1.04, .03, z * 1.04)], [.0012, .0008], LIT, GLOW, 5)
s.dome(0, .009, 0, .058, .04, C, METAL, 22, 7); s.lathe(0, .02, 0, [(.0575, -.002), (.0572, .003)], LIT, GLOW, 22); s.lathe(0, .047, 0, [(.016, 0), (.0135, .013), (.018, .017)], '3a4652', METAL, 14); s.rod((0, .061, .004), (0, .07, .044), .0036, C, METAL, .0024, 9); s.blob(0, .0705, .046, .0034, LIT, GLOW, 1, 8)
[s.lathe(sin(a) * .077, .008, cos(a) * .077, [(.0105, 0), (.0105, .002), (.0085, .0032)], '3a4652', METAL, 12) for a in (.52, 2.62, 4.71)]
# ---- The airfield: a crossing of runways, hangars, a tower, and what stands on the apron
def plane(s, x, y, z, yaw, c, swept=False):
    with s.push(x, y, z, yaw):
        s.loft([(0, .0045, -.0135), (0, .0045, -.004), (0, .0045, .008), (0, .004, .0145)], [(.0006, .001), (.0021, .0022), (.0021, .0022), (.0004, .0004)], c, METAL, 8, fine=2); [s.add([(q * .0012, .0045, .0035), (q * .0145, .005, -.0045 if swept else .0005), (q * .0145, .005, -.0072 if swept else -.0022), (q * .0012, .0045, -.0035)], [(0, 1, 2, 3), (3, 2, 1, 0)], c, METAL, sheet=True) for q in (-1, 1)]; [s.add([(q * .0004, .005, -.0105), (q * .0052, .0052, -.0132), (q * .0004, .005, -.0138)], [(0, 1, 2), (2, 1, 0)], c, METAL, sheet=True) for q in (-1, 1)]; s.add([(0, .0055, -.0095), (0, .0112, -.0135), (0, .0055, -.0138)], [(0, 1, 2), (2, 1, 0)], 'c23b2a', METAL, sheet=True); s.blob(0, .0062, .0085, .0013, '2b4a5c', GLASS, 1, 6)
def field(name, tar, line, late):
    s = new(name)
    for yaw, l, w, z in ((.0, .34, .038, .052), (1.15, .29, .03, -.02)):
        with s.push(0, 0, 0, yaw):
            s.box(0, -.03, z, l, .0312 if yaw == 0 else .0308, w, tar, STONE); y = .0013 if yaw == 0 else .0009
            [s.box(-l / 2 + l * (i + .5) / 13, y, z, l / 24, .0003, .0016, line, GLOW if late else PLAIN) for i in range(13)]; [s.box(q * (l / 2 - .013), y, z + (j - 2.5) * w / 7, .015, .0003, w / 13, line, GLOW if late else PLAIN) for q in (-1, 1) for j in range(6)]
            [s.blob(-l / 2 + l * (i + .5) / 10, .002, z + q * w * .54, .0011, LIT if late else 'ffe2a0', GLOW, 1, 5) for i in range(10) for q in (-1, 1)]
    s.box(-.015, -.03, -.085, .19, .0306, .072, '9a9c99' if not late else '66727c', STONE)
    if not late:
        for i, c in enumerate(('7c8a72', '8a8f92', '7c8a72')): s.loft([(-.085 + i * .042, 0, -.125), (-.085 + i * .042, 0, -.0865)], [(.0185, .0205)] * 2, c, METAL, 16); s.box(-.085 + i * .042, 0, -.0862, .0285, .0135, .0008, '3a4147', METAL)
        s.box(.056, 0, -.108, .046, .013, .024, 'd9d8d2', PLASTER); s.box(.056, .0035, -.0957, .043, .006, .0008, '5c7f91', GLASS); s.cyl(.092, 0, -.1, .0062, .043, 'c9c9c4', PLASTER, 10); s.lathe(.092, .043, -.1, [(.0075, 0), (.0118, .0035), (.0118, .0098)], '5c7f91', GLASS, 12); s.lathe(.092, .0528, -.1, [(.013, 0), (.013, .0015), (.001, .004)], 'c23b2a', METAL, 12); s.rod((.092, .056, -.1), (.092, .072, -.1), .0005, STEEL, METAL, n=4)
        [plane(s, -.078 + i * .036, 0, -.066, .25, c, i % 2) for i, c in enumerate(('87929b', '6d7a58', '87929b'))]; plane(s, .095, .001, .052, -pi / 2, 'e4e6e6', True)
        for i in range(3): s.cyl(.118, 0, -.075 - i * .019, .0072, .0085, 'dfe0da', METAL, 14)
        s.rod((.13, 0, .012), (.13, .017, .012), .0005, STEEL, METAL, n=4); s.loft([(.13, .0165, .012), (.139, .0155, .012), (.147, .0138, .012)], [.0028, .0022, .0016], 'e8762c', PLAIN, 7)
    else:
        for i in range(3): s.dome(-.08 + i * .044, 0, -.104, .0205, .0195, 'dde2e6', METAL, 18, 6); s.lathe(-.08 + i * .044, .004, -.104, [(.0208, 0), (.0206, .0016)], LIT, GLOW, 18); s.box(-.08 + i * .044, 0, -.0845, .0175, .0125, .004, '2f3a46', METAL, top=.9)
        s.lathe(.08, 0, -.1, [(.0105, 0), (.0055, .012), (.0045, .046), (.0135, .055), (.0145, .062), (.006, .067)], 'dde2e6', METAL, 16); s.lathe(.08, .0555, -.1, [(.0142, 0), (.0149, .0048)], LIT, GLASS, 16); s.blob(.08, .073, -.1, .0032, LIT, GLOW, 1, 8)
        for x, z in ((-.07, -.062), (-.024, -.062), (.03, -.07)): s.lathe(x, 0, z, [(.0165, 0), (.0165, .0018), (.0145, .0026)], '3a4652', METAL, 18); s.lathe(x, .0026, z, [(.0122, 0), (.0122, .0004), (.0105, .0004)], LIT, GLOW, 18); plane(s, x, .004, z, .4, 'c9d2d8', True)
        plane(s, .09, .004, .052, -pi / 2, 'e8edf0', True)
field("Airport", '55585b', 'eceae2', False); field("Airport_e", '39434d', LIT, True)
# ---- Oil burned for power: a boiler hall, its stacks, and the tanks that feed it
s = new("Oil plant"); s.box(-.012, -.014, 0, .078, .046, .046, 'a5a092', FACADE); s.box(-.03, .032, 0, .036, .02, .04, '8a9296', METAL); s.box(.012, .032, 0, .026, .009, .036, '737b80', METAL); [s.box(-.045 + i * .0132, .006, .0234, .0075, .0125, .0006, '4f6f80', GLASS) for i in range(6)]
for x in (-.038, -.012, .014): s.lathe(x, -.014, -.036, [(.0068, 0), (.0046, .118), (.0052, .121), (.0052, .124)], 'c9c6bd', PLASTER, 12); s.lathe(x, .078, -.036, [(.0056, 0), (.0053, .01)], 'b5452f', PLASTER, 12); s.rod((x, .02, -.03), (x, .02, -.02), .003, '6d7478', METAL)
for x, z in ((.058, -.028), (.058, .022)): s.cyl(x, -.014, z, .0205, .034, 'dcdcd4', METAL, 20); s.lathe(x, .02, z, [(.0205, 0), (.001, .0042)], 'c3c5c1', METAL, 20); s.lathe(x, .009, z, [(.0207, 0), (.0207, .0024)], 'c86a2a', METAL, 20); s.rod((x - .02, .002, z), (.027, .002, z * .5), .0016, 'b0703a', METAL, n=6)
s.box(-.05, -.014, .042, .026, .022, .018, 'c9c6ba', FACADE)
# ---- The house that keeps a people's gold
s.v = [np.array(p) * .62 for p in s.v]
s = new("National bank"); W, P = 'e3dccb', 'f2ecdf'
s.box(0, -.03, 0, .098, .0325, .088, 'c2b9a6', STONE); [s.box(0, .0025 + i * .002, 0, .092 - i * .003, .002, .082 - i * .003, 'cfc6b4', STONE) for i in range(3)]
s.box(0, .0085, -.006, .074, .031, .054, W, STONE); s.box(0, .0395, -.006, .079, .003, .059, P, STONE); s.box(0, .0425, -.006, .069, .0052, .049, W, STONE)
[s.box(-.0355 + i * .0101, .0425, z, .0022, .0042, .0022, P, STONE) for i in range(8) for z in (-.0338, .0218)]
for i in range(8): s.column(-.0301 + i * .0086, .0085, .0265, .0019, .0275, P, 9)
s.box(0, .036, .0258, .071, .0042, .0098, P, STONE); s.gable(0, .0402, .0225, .071, .0125, .0125, P, STONE, over=.04); s.box(0, .0425, .0298, .034, .0055, .0006, 'c9a04a', METAL, top=.3); s.box(0, .0085, .0213, .0125, .0205, .0008, 'a8742f', METAL)
s.cyl(0, .0477, -.007, .0205, .0105, W, STONE, 24); [s.column(sin(tau * i / 14) * .0218, .0477, -.007 + cos(tau * i / 14) * .0218, .0009, .0105, P, 6) for i in range(14)]; s.lathe(0, .0582, -.007, [(.0232, 0), (.0232, .0018)], P, STONE, 24); s.dome(0, .06, -.007, .0205, .0205, 'c9a04a', METAL, 24, 8); s.cyl(0, .08, -.007, .0035, .0058, P, STONE, 10); s.lathe(0, .0858, -.007, [(.0042, 0), (.0003, .0062)], 'c9a04a', METAL, 10)
for q in (-1, 1):
    [s.box(q * .0373, .0145, -.026 + i * .0125, .0008, .0135, .005, '2b3a44', GLASS) for i in range(4)]; s.box(q * .0385, .0025, .034, .0085, .0085, .0105, 'c2b9a6', STONE); s.loft([(q * .0385, .0125, .0305), (q * .0385, .0135, .0345), (q * .0385, .0165, .0385)], [(.0026, .0028), (.0024, .0028), (.0022, .0024)], 'c9a04a', METAL, 8, fine=2)
s = new("National bank_e"); C = 'dde2e6'; s.lathe(0, -.03, 0, [(.05, 0), (.048, .033), (.044, .036)], '55636f', METAL, 8, smooth=False)
for i in range(8): a = tau * i / 8; x, z = sin(a), cos(a); s.loft([(x * .04, .004, z * .04), (x * .036, .036, z * .036), (x * .017, .066, z * .017)], [(.0042, .0062), (.0032, .0042), (.0012, .0016)], C, METAL, 8, fine=3)
s.lathe(0, .004, 0, [(.031, 0), (.0315, .03), (.022, .05), (.004, .062)], 'e2b95a', GLASS, 22); s.blob(0, .031, 0, .0165, 'ffcf6a', GLOW, 1.1, 14); [s.loft([(r * sin(tau * i / 28), y, r * cos(tau * i / 28)) for i in range(29)], [.0011] * 29, 'c9a04a', METAL, 5) for r, y in ((.0365, .034), (.0295, .049))]; s.rod((0, .06, 0), (0, .088, 0), .0009, C, METAL, n=6); s.blob(0, .089, 0, .0026, 'ffcf6a', GLOW, 1, 8)

if __name__ == "__main__":
    bake(B, 14, reach=.05, deep=.5)
    print({s.name: s.tris() for s in B}, sum(s.tris() for s in B))
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/bulwarks.glb"), B)
