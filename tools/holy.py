"""Holy ground: the eighteen houses of worship a faith may raise anywhere, and the twenty-two holy wonders of which there is one each.
Run: python3 tools/holy.py   (writes art/holy.glb)"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
import palaces
from palaces import flag, crenels, G, WHITE, STONE as _S
from palaces import CLAY, SLATE, STRAW, OAK, LIME
Y = -.014
OUT = []
RED, SAND, MARBLE, GREY, TURQ, BRICK = 'b0382c', 'd8c092', 'f2ede2', '9a968c', '2f8fa8', 'b0653f'
def make(name, seed=0): s = Shape(name, 300 + len(OUT)); OUT.append(s); return s
def pad(s, w, d, c='c9c0aa', h=.005): s.box(0, Y, 0, w, h, d, c, STONE)
def lawn(s, w=.092, d=.088, c='7f9a52'): s.box(0, Y, 0, w, .004, d, c, LEAF, top=.97)
def steps(s, n, w, d, h, col, y=-.012, top=.4, x=0, z=0):
    for i in range(n): k = 1 - (1 - top) * i / n; s.box(x, y + i * h, z, w * k, h * 1.02, d * k, col if isinstance(col, str) else col[i % len(col)], STONE, top=.97)
    return y + n * h
def spire(s, x, y, z, r, h, c=G, n=12): s.lathe(x, y, z, [(r, 0), (r * .5, h * .35), (r * .22, h * .6), (r * .06, h), (.0001, h * 1.02)], c, METAL, n)
def bell_stupa(s, x, y, z, r, h, c, code=PLASTER, n=26): s.lathe(x, y, z, [(r, 0), (r, h * .06), (r * .86, h * .09), (r * .84, h * .22), (r * .7, h * .36), (r * .4, h * .46), (r * .3, h * .5), (r * .2, h * .66), (r * .1, h * .84), (.0002, h)], c, code, n)
def shikhara(s, x, y, z, w, h, c, n=7):
    for i in range(n): k = 1 - (i / n) ** 1.7 * .72; s.box(x, y + h * i / n, z, w * k, h / n * .92, w * k, c, FACADE); s.box(x, y + h * (i + .86) / n, z, w * k * 1.07, h / n * .16, w * k * 1.07, mix(c, 'ffffff', .18), STONE)
    s.lathe(x, y + h, z, [(w * .2, 0), (w * .26, h * .03), (w * .2, h * .06), (w * .05, h * .1), (.0001, h * .17)], G, METAL, 14)
def tower(s, x, z, w, h, c, roof=SLATE, rh=.014, y=-.01): s.box(x, y, z, w, h, w, c, FACADE); s.hip(x, y + h, z, w * 1.12, rh, w * 1.12, roof, TILE, ridge=.02)
def cross(s, x, y, z, h, c=G): s.rod((x, y, z), (x, y + h, z), h * .07, c, METAL); s.rod((x - h * .28, y + h * .65, z), (x + h * .28, y + h * .65, z), h * .07, c, METAL)
def minaret(s, x, z, h, c, r=.0036, cap=TURQ): s.cyl(x, -.01, z, r, h * .8, c, PLASTER, 12, top=r * .8); s.lathe(x, -.01 + h * .66, z, [(r * .9, 0), (r * 1.6, h * .03), (r * 1.6, h * .05), (r * .8, h * .055)], c, PLASTER, 12); s.dome(x, -.01 + h * .8, z, r * .95, h * .13, cap, TILE, 12, bulge=.15); s.rod((x, h * .9 - .01, z), (x, h - .008, z), r * .12, G, METAL)
def tiers(s, x, y, z, w, n, h, wall, roof, k=.84, sweep=.4):
    for i in range(n): q = w * k ** i; s.box(x, y, z, q * .66, h, q * .66, wall, FACADE); s.hip(x, y + h * .85, z, q * 1.12, h * .55, q * 1.12, roof, TILE, ridge=.12, sweep=sweep); y += h * 1.12
    return y
# ---------------------------------------------------------------- a house of worship for every faith
def church(s):
    pad(s, .07, .092); W = 'e4dcc8'; s.box(0, -.009, .004, .022, .026, .06, W, FACADE); s.gable(0, .017, .004, .026, .014, .062, CLAY, TILE); s.box(0, -.009, -.012, .054, .024, .018, W, FACADE); s.gable(0, .015, -.012, .02, .012, .056, CLAY, TILE, yaw=pi / 2)
    s.lathe(0, -.009, -.03, [(.011, 0), (.011, .02), (.0002, .031)], W, FACADE, 14); s.box(0, -.009, .036, .016, .05, .014, W, FACADE); s.hip(0, .041, .036, .018, .026, .016, SLATE, TILE, ridge=.02); cross(s, 0, .066, .036, .012); s.arch(0, -.009, .0435, .007, .012, .001, OAK, WOOD); s.lathe(0, .018, .0432, [(.004, -.0004), (.004, .0004)], '5a7fa8', GLASS, 14)
    [s.box(e * .0125, -.009, -.0 + i * .012, .003, .018, .003, W, STONE, top=.6) for e in (-1, 1) for i in range(3)]
def mosque(s):
    pad(s, .088, .088, 'e2d6bc'); W = 'f0e6d0'; s.box(0, -.009, -.02, .06, .02, .036, W, FACADE); s.cyl(0, .011, -.02, .017, .006, W, PLASTER, 24); s.dome(0, .017, -.02, .017, .02, TURQ, TILE, 26, bulge=.12); s.rod((0, .036, -.02), (0, .046, -.02), .0006, G, METAL)
    for e in (-1, 1): s.dome(e * .023, .011, -.02, .006, .007, TURQ, TILE, 14, bulge=.1); s.box(e * .029, -.009, .02, .004, .011, .044, W, FACADE)
    s.box(0, -.009, .041, .062, .011, .004, W, FACADE); s.box(0, -.009, .041, .014, .019, .007, W, FACADE); s.arch(0, -.009, .0448, .008, .014, .001, TURQ, TILE); s.lathe(0, -.009, .02, [(.007, 0), (.007, .003), (.006, .0032)], '5fb0c4', WATER, 8); minaret(s, .036, -.036, .078, W)
def synagogue(s):
    pad(s, .078, .08); W = 'dcc79c'; s.box(0, -.009, -.004, .05, .03, .048, W, FACADE); s.gable(0, .021, -.004, .054, .011, .05, '6f8a78', METAL); [s.box(e * .026, -.009, .022, .011, .038, .011, W, FACADE) or s.dome(e * .026, .029, .022, .0066, .008, '6f8a78', METAL, 14) for e in (-1, 1)]
    [s.arch(-.012 + i * .012, -.009, .0205, .007, .013, .001, OAK, WOOD) for i in range(3)]; s.lathe(0, .014, .0205, [(.0065, -.0006), (.0065, .0006)], '4a7fb0', GLASS, 6); s.stairs(0, -.014, .034, .03, .005, .012, 3, 'cfc3a4'); [s.tree(x, -.01, .03, .02, 'cypress') for x in (-.034, .034)]
def mandir(s):
    y = steps(s, 3, .084, .086, .004, 'c89a68', -.014, .9); C = 'c8875a'; shikhara(s, 0, y, -.018, .03, .062, C); [shikhara(s, e * .017, y, -.018, .012, .03, C, 5) for e in (-1, 1)]
    s.box(0, y, .012, .028, .014, .026, C, FACADE); steps(s, 4, .032, .03, .004, C, y + .014, .3, 0, .012); s.colonnade(0, y, .033, .02, .008, .01, .0011, 4, 2, 'd8a878'); s.box(0, y + .01, .033, .024, .002, .012, C, STONE); flag(s, 0, y + .072, -.018, .016, 'f08a2a')
def vihara(s):
    pad(s, .09, .088, 'b8683f'); bell_stupa(s, 0, -.009, -.004, .019, .05, 'f6f2e8'); s.lathe(0, .03, -.004, [(.003, 0), (.0002, .016)], G, METAL, 10)
    for i in range(3): a = i * pi / 2 + pi / 2; s.box(cos(a) * .037, -.009, -.004 + sin(a) * .035 * -1, .011 if i != 1 else .066, .013, .06 if i != 1 else .011, 'c0744a', FACADE); s.box(cos(a) * .037, .004, -.004 - sin(a) * .035, .013 if i != 1 else .069, .0018, .063 if i != 1 else .013, 'd89a6a', STONE)
    [s.tree(x, -.01, .034, .026, 'round') for x in (-.03, .03)]
def shinto(s):
    lawn(s, .09, .092, '86985a'); s.box(0, -.0105, .02, .012, .001, .05, 'd8d0bc', STONE); V = 'c8402c'
    for z, h in ((.038, .03), (.02, .022)): [s.rod((e * .013, -.01, z), (e * .0125, h - .01, z), .0014, V, WOOD) for e in (-1, 1)]; s.box(0, h - .011, z, .036, .003, .004, '2a2426', WOOD); s.box(0, h - .016, z, .03, .0022, .0026, V, WOOD)
    s.box(0, -.009, -.018, .034, .004, .028, OAK, WOOD); s.box(0, -.005, -.018, .026, .013, .02, 'efe2c4', FACADE); s.gable(0, .008, -.018, .034, .015, .038, '6a5236', THATCH, yaw=pi / 2); [s.rod((e * .018, .022, -.018 - .0), (e * .021, .031, -.018), .0008, OAK, WOOD) for e in (-1, 1)]; [s.tree(x, -.01, z, h, 'pine') for x, z, h in ((-.034, -.03, .05), (.034, -.034, .056), (-.036, .006, .04), (.036, .004, .044))]
def gurdwara(s):
    pad(s, .09, .09, 'e8e0d0'); s.box(0, -.009, 0, .058, .02, .054, MARBLE, FACADE); s.box(0, .011, 0, .062, .002, .058, G, METAL); s.box(0, .013, 0, .03, .01, .028, MARBLE, FACADE); s.dome(0, .023, 0, .0125, .018, G, METAL, 22, bulge=.18); s.rod((0, .04, 0), (0, .049, 0), .0006, G, METAL)
    [s.dome(x * .026, .013, z * .024, .005, .008, G, METAL, 14, bulge=.16) for x in (-1, 1) for z in (-1, 1)]; [s.arch(-.018 + i * .012, -.009, .0275, .008, .013, .001, 'c9a24a', METAL) for i in range(4)]; s.rod((.038, -.01, .036), (.038, .056, .036), .001, 'e88a2a', WOOD); flag(s, .038, .04, .036, .018, 'e88a2a')
def derasar(s):
    y = steps(s, 4, .09, .09, .0035, 'f0ece2', -.014, .85); W = 'faf7f0'; shikhara(s, 0, y, -.016, .024, .048, W); [shikhara(s, x, y, z, .011, .024, W, 5) for x, z in ((-.027, -.02), (.027, -.02), (-.027, .008), (.027, .008))]; s.box(0, y, .012, .03, .012, .026, W, FACADE); s.dome(0, y + .012, .012, .013, .01, W, PLASTER, 20); s.colonnade(0, y, .03, .036, .01, .012, .0011, 6, 2, W); s.box(0, y + .012, .03, .04, .0018, .013, W, STONE)
def firetemple(s):
    pad(s, .086, .084, 'cbb58a'); C = 'd8bc88'; s.box(0, -.009, -.004, .044, .026, .04, C, FACADE); s.box(0, .017, -.004, .048, .003, .044, C, STONE); s.dome(0, .02, -.004, .016, .014, 'c9a870', PLASTER, 22)
    s.colonnade(0, -.009, .024, .044, .008, .022, .0016, 6, 1, 'e8d6ae'); s.box(0, .013, .024, .05, .004, .01, C, STONE); s.box(0, .017, .0245, .02, .006, .002, TURQ, TILE); s.lathe(0, -.009, .038, [(.004, 0), (.002, .006), (.0055, .012), (.0055, .014)], GREY, STONE, 12); s.lathe(0, .005, .038, [(.004, 0), (.003, .006), (.0002, .014)], 'ff9a3a', GLOW, 8)
def pylon(s):
    pad(s, .088, .092, 'd8c496'); C = 'dcc48e'
    for e in (-1, 1): s.box(e * .021, -.009, .028, .03, .04, .012, C, FACADE, top=.84); s.box(e * .021, .031, .028, .028, .003, .013, C, STONE); s.rod((e * .015, -.009, .036), (e * .015, .046, .036), .0008, OAK, WOOD); flag(s, e * .015, .034, .036, .012, (RED, '2f6fa0')[e > 0])
    s.box(0, -.009, .028, .012, .02, .01, C, FACADE); s.colonnade(0, -.009, .004, .05, .026, .018, .002, 6, 3, 'e6d2a4'); [s.box(e * .027, -.009, .004, .003, .02, .036, C, STONE) for e in (-1, 1)]; s.box(0, .009, .004, .058, .002, .034, C, STONE); s.box(0, -.009, -.026, .05, .024, .026, C, FACADE, top=.95); s.box(0, .015, -.026, .051, .003, .027, C, STONE)
    [s.lathe(e * .034, -.009, .04, [(.0022, 0), (.0016, .044), (.0001, .049)], 'c98a6a', STONE, 4, smooth=False) for e in (-1, 1)]
def peripteral(s):
    y = steps(s, 3, .062, .09, .003, MARBLE, -.014, .88); s.temple(0, y, 0, .05, .078, .026, MARBLE, CLAY, 6, 10); s.box(0, y, 0, .026, .024, .05, 'e8dcc4', PLASTER); [s.tree(x, -.012, z, .024, 'olive') for x, z in ((-.038, .03), (.038, -.03))]
def grove(s):
    lawn(s, .092, .09, '5f8a42'); [s.tree(sin(a) * r, -.011, cos(a) * r, h, 'round', c) for a, r, h, c in ((0.4, .036, .05, '4a7a34'), (1.5, .035, .058, '3f6f30'), (2.5, .036, .052, '5a8a3a'), (3.6, .034, .06, '4a7a34'), (4.6, .037, .05, '3f6f30'), (5.5, .035, .054, '5a8a3a'))]
    s.rock(0, -.012, 0, .014, .012, .012, GREY, ROCK); s.lathe(0, -.0105, .0, [(.018, 0), (.018, .0012), (.015, .0013)], 'b8b09a', STONE, 20); [s.lathe(sin(a) * .017, -.011, cos(a) * .017, [(.0022, 0), (.0018, .012), (.0003, .013)], GREY, ROCK, 6) for a in (0, 1.05, 2.1, 3.14, 4.2, 5.2)]
def hof(s):
    lawn(s); W = '6a4326'; s.box(0, -.01, 0, .03, .016, .062, W, WOOD); s.gable(0, .006, 0, .044, .018, .07, '4a3a2c', WOOD); s.box(0, .018, 0, .016, .012, .036, W, WOOD); s.gable(0, .03, 0, .022, .014, .042, '4a3a2c', WOOD); s.box(0, .04, 0, .007, .008, .014, W, WOOD); s.hip(0, .048, 0, .01, .016, .016, '4a3a2c', WOOD, ridge=.1)
    for z, e in ((.036, 1), (-.036, -1)): s.loft([(0, .023, z), (0, .031, z + e * .005), (0, .034, z + e * .011)], [.0016, .0014, .0006], G, WOOD, 6, fine=2)
    [s.rod((e * .019, -.01, z), (e * .019, .008, z), .0012, W, WOOD) for e in (-1, 1) for z in (-.026, -.009, .009, .026)]; s.box(0, -.01, .0315, .008, .013, .001, G, WOOD)
def ovoo(s):
    lawn(s, .09, .088, 'a89c58'); r = s.rng
    s.lathe(0, -.012, 0, [(.026, 0), (.02, .012), (.01, .025), (.002, .032)], '8f897c', ROCK, 16); [s.rock(sin(a) * q, -.011 + (.026 - q) * 1.15, cos(a) * q, .009, .007, .008, ('9a9486', '7f7a6e', 'aaa494')[i % 3], ROCK) for i, (a, q) in enumerate([(r.uniform(0, tau), r.uniform(.006, .027)) for _ in range(34)])]
    s.rod((0, .015, 0), (0, .058, 0), .001, OAK, WOOD)
    for i in range(8): a = tau * i / 8; b = (sin(a) * .04, -.008, cos(a) * .04); s.rod((0, .054, 0), b, .0003, 'e8e0d0', PLAIN); [s.box(b[0] * t, .054 + (b[1] - .054) * t - .003, b[2] * t, .004, .005, .0004, ('2f7fd0', 'f4f4f0', RED, 'e8c040', '3f9a5a')[(i + int(t * 10)) % 5], yaw=a) for t in (.25, .45, .65, .85)]
def stepshrine(s):
    C = 'c0a886'; y = steps(s, 6, .08, .08, .0075, (C, 'b89c78'), -.014, .32); s.stairs(0, -.014, .044, .018, .046, .036, 12, 'd6c4a4'); s.box(0, y, -.004, .02, .012, .016, RED, FACADE); s.box(0, y + .012, -.004, .022, .003, .018, 'e8dcc0', STONE); s.box(0, y + .015, -.007, .018, .008, .003, 'e0b850', STONE); [s.lathe(e * .013, y - .001, .012, [(.002, 0), (.0028, .003)], 'ff9a3a', GLOW, 8) for e in (-1, 1)]
def ahu(s):
    s.box(0, Y, 0, .092, .004, .086, '9a9a58', LEAF); B = '5a5552'; s.box(0, -.011, -.012, .08, .01, .024, B, ROCK, top=.95); [s.box(-.034 + i * .0135, -.011, .004, .012, .007, .008, ('6a6460', '4f4a48')[i % 2], ROCK) for i in range(6)]
    for i, h in enumerate((.026, .032, .036, .03, .025)): x = -.03 + i * .015; s.loft([(x, -.001, -.012), (x, -.001 + h * .5, -.012), (x, -.001 + h * .55, -.011), (x, -.001 + h, -.013)], [(.0048, .004), (.0045, .0036), (.0036, .0044), (.0032, .003)], '7a736a', ROCK, 8); s.box(x, h * .72, -.0085, .0014, h * .18, .003, '6a645c', ROCK); i % 2 == 0 and s.cyl(x, h - .001, -.0125, .0036, .005, '9a4a34', ROCK, 10)
    [s.tree(x, -.01, .03, .03, 'palm') for x in (-.036, .036)]
def circle(s):
    lawn(s, .092, .09, '8a9a58'); N = 11
    for i in range(N): a = tau * i / N; h = .02 + .008 * abs(sin(i * 2.1)); s.box(sin(a) * .034, -.012, cos(a) * .034, .008, h, .0045, ('9a968a', '8a867a')[i % 2], ROCK, yaw=a + .1 * sin(i * 5), top=.75)
    [s.box(q * .007, -.012, -.004, .006, .026, .004, 'a8a496', ROCK, top=.8) for q in (-1, 1)]; s.box(0, .014, -.004, .024, .0045, .005, 'a8a496', ROCK); s.box(0, -.012, .012, .012, .004, .007, '8a867a', ROCK)
# ---------------------------------------------------------------- the holy wonders
def gobekli(s):
    s.lathe(0, Y - .004, 0, [(.05, 0), (.046, .01), (.043, .0105)], 'c8b07a', EARTH, 36); C = 'd8c8a0'
    for cx, cz, R, n in ((-.013, -.008, .0235, 11), (.022, .02, .0155, 8)):
        s.lathe(cx, -.0085, cz, [(R, 0), (R, .011), (R - .003, .011), (R - .003, .0005)], 'b8a27a', ROCK, 30); s.lathe(cx, -.0078, cz, [(R - .003, 0), (.0001, .0002)], 'cbb890', STONE, 24)
        for i in range(n): a = tau * i / n + .2; x, z = cx + sin(a) * (R - .002), cz + cos(a) * (R - .002); s.box(x, -.008, z, .0045, .016, .0018, C, STONE, yaw=a); s.box(x, .008, z, .0052, .003, .005, C, STONE, yaw=a)
        for q in (-1, 1): x = cx + q * R * .24; s.box(x, -.0075, cz, .0022, .025, .0055, 'e2d4ae', STONE); s.box(x, .0175, cz, .0026, .005, .011, 'e2d4ae', STONE); s.box(x + .0012, .002, cz + .0008, .0003, .006, .003, 'a8925e', STONE); s.rod((x + .0013, .012, cz - .002), (x + .0013, .004, cz + .003), .0004, 'b8a274', STONE)
def delphi(s):
    s.rock(-.012, Y - .006, -.036, .085, .05, .026, 'a89a86', ROCK, n=12); y = -.002; s.box(0, Y, .002, .09, .012, .062, 'c4b48a', EARTH, top=.95); [s.box(0, y + i * .002, .0, .05 - i * .003, .0022, .036 - i * .003, MARBLE, STONE) for i in range(3)]
    with s.push(0, y + .006, 0, pi / 2): s.temple(0, 0, 0, .028, .044, .017, MARBLE, CLAY, 6, 11); s.box(0, 0, 0, .014, .015, .03, 'e0d2b4', PLASTER)
    s.lathe(.033, y, .02, [(.007, 0), (.007, .002), (.006, .0022)], MARBLE, STONE, 20); [s.cyl(.033 + cos(a) * .005, y + .002, .02 + sin(a) * .005, .0007, .009, MARBLE, STONE, 8) for a in (0, 1, 2.1)]; s.lathe(.033, y + .011, .02, [(.0062, 0), (.0062, .0014)], MARBLE, STONE, 20, sx=.9)
    [s.box(-.036 + i * .009, y, .026, .006, .006, .005, 'e2d6bc', FACADE) or s.gable(-.036 + i * .009, y + .006, .026, .0068, .0025, .0056, CLAY, TILE) for i in range(5)]; s.lathe(-.032, y, .013, [(.0018, 0), (.0024, .004), (.0004, .007)], WHITE, STONE, 10); s.rod((-.022, y, .012), (-.022, y + .015, .012), .0008, G, METAL); [s.tree(x, -.004, z, .016, 'olive') for x, z in ((-.041, -.008), (.041, -.004), (.04, .031), (.02, .032))]
def solomon(s):
    pad(s, .094, .094, 'dcca9c', .007); C = 'ecdcb4'; [s.box(x, -.007, z, w, .012, d, C, FACADE) for x, z, w, d in ((-.043, 0, .006, .088), (.043, 0, .006, .088), (0, -.042, .088, .006), (-.026, .042, .036, .006), (.026, .042, .036, .006))]; crenels(s, .092, .09, .005, C, 14)
    s.box(0, -.007, -.014, .026, .034, .05, 'f4e8c8', FACADE); s.box(0, .027, -.014, .029, .0025, .053, G, METAL); [s.box(e * .017, -.007, -.016, .009, .018, .044, C, FACADE) for e in (-1, 1)]; s.box(0, -.007, .015, .03, .044, .009, 'f4e8c8', FACADE); s.box(0, .037, .015, .032, .003, .011, G, METAL); s.box(0, -.007, .0198, .009, .026, .001, G, METAL)
    [s.lathe(e * .0085, -.007, .0245, [(.0018, 0), (.0018, .023), (.003, .026), (.0024, .03)], 'b8783a', METAL, 12) for e in (-1, 1)]; s.box(-.018, -.007, .03, .013, .008, .013, GREY, STONE); s.lathe(-.018, .001, .03, [(.004, 0), (.0002, .009)], 'ff9a3a', GLOW, 8); s.lathe(.02, -.007, .031, [(.004, 0), (.0075, .004), (.0078, .008), (.0068, .0078)], 'b8783a', METAL, 20)
def sepulchre(s):
    pad(s, .092, .092, 'cfc2a2'); C = 'dcc99c'; s.lathe(-.018, -.009, -.01, [(.022, 0), (.022, .026)], C, FACADE, 30); s.dome(-.018, .017, -.01, .021, .02, '8f9aa0', METAL, 30); cross(s, -.018, .036, -.01, .01); s.box(.018, -.009, -.012, .034, .024, .032, C, FACADE); s.lathe(.016, .015, -.012, [(.0115, 0), (.0115, .006)], C, FACADE, 22); s.dome(.016, .021, -.012, .0115, .012, 'c9b48a', PLASTER, 24); cross(s, .016, .032, -.012, .008)
    s.box(.004, -.009, .016, .036, .026, .012, C, FACADE); [s.arch(-.004 + q * .015 + .002, -.009, .0225, .01, .016, .001, '5a4632', WOOD) for q in (0, 1)]; [s.arch(-.004 + q * .015 + .002, .008, .0225, .008, .007, .001, '6a7a88', GLASS) for q in (0, 1)]; tower(s, -.022, .024, .015, .042, C, CLAY, .006); s.box(.02, -.009, .034, .03, .012, .014, C, FACADE); [s.tree(x, -.01, .04, .018, 'cypress') for x in (-.04, -.006)]
def djenne(s):
    M = 'c89a62'; s.box(0, Y, 0, .092, .012, .074, 'b98a56', EARTH, top=.95); s.box(0, -.002, -.006, .076, .024, .046, M, PLASTER, top=.96); r = s.rng
    for i in range(3): x = -.024 + i * .024; h = .046 if i == 1 else .038; s.box(x, -.002, .02, .012, h, .011, M, PLASTER, top=.72); s.lathe(x, h - .002, .02, [(.0032, 0), (.0008, .008), (.0014, .0092), (.0001, .011)], 'f4ecd8', PLASTER, 10); [s.rod((x + dx, .006 + k * .007, .0245), (x + dx, .006 + k * .007, .0295), .0006, OAK, WOOD) for k in range(int(h / .0085)) for dx in (-.003, 0, .003)]
    for i in range(12): x = -.036 + i * .00655; s.lathe(x, -.002, .0178, [(.0022, 0), (.0018, .024), (.0013, .028), (.0001, .032)], M, PLASTER, 8); s.lathe(x, -.002, -.029, [(.0022, 0), (.0018, .024), (.0001, .031)], M, PLASTER, 8)
    [s.lathe(e * .038, -.002, -.026 + j * .009, [(.0022, 0), (.0018, .024), (.0001, .031)], M, PLASTER, 8) for e in (-1, 1) for j in range(5)]; s.stairs(0, -.014, .038, .02, .012, .012, 6, 'b98a56'); [s.tree(x, -.012, z, .03, 'palm') for x, z in ((-.043, .034), (.043, .032))]
def samarra(s):
    pad(s, .094, .094, 'd8bc88'); C = 'c99a62'
    for w, d, x, z in ((.06, .003, .014, -.036), (.06, .003, .014, .03), (.003, .066, -.0155, -.003), (.003, .066, .0435, -.003)): s.box(x, -.009, z, w, .014, d, C, FACADE)
    [s.lathe(x, -.009, z, [(.0028, 0), (.0024, .0155)], C, STONE, 10) for x in np.linspace(-.0155, .0435, 8) for z in (-.036, .03)]; s.colonnade(.014, -.009, -.026, .05, .014, .009, .0012, 10, 3, 'e2c690'); s.box(.014, 0, -.026, .054, .0016, .017, 'dcc08a', STONE)
    x0, z0 = -.031, .012; s.box(x0, -.009, z0, .022, .003, .022, C, STONE); T = 5
    for i in range(T): r = .0115 * (1 - i * .15); s.cyl(x0, -.006 + i * .0125, z0, r, .0126, C, PLASTER, 26, top=r * .97)
    s.loft([(x0 + cos(t) * (.0128 - .0075 * t / (tau * T)), -.006 + .0615 * t / (tau * T), z0 + sin(t) * (.0128 - .0075 * t / (tau * T))) for t in np.linspace(0, tau * T, 120)], [(.0019, .0011)] * 120, 'e0b87c', STONE, 5); s.cyl(x0, .0565, z0, .0034, .006, C, PLASTER, 14); [s.tree(x, -.01, z, .022, 'palm') for x, z in ((.0, -.0), (.03, .012), (.014, .018))]
def mahabodhi(s):
    pad(s, .092, .09, 'c4ab86'); C = 'c8a47a'; s.box(0, -.009, 0, .042, .013, .042, C, FACADE); s.box(0, .004, 0, .044, .002, .044, 'dcc09a', STONE)
    def spike(x, z, w, h, n): [s.box(x, .006 + h * i / n, z, w * (1 - .72 * i / n), h / n * 1.02, w * (1 - .72 * i / n), (C, 'd8b890')[i % 2], FACADE) for i in range(n)]; s.lathe(x, .006 + h, z, [(w * .16, 0), (w * .2, h * .02), (w * .1, h * .05), (w * .02, h * .14), (.0001, h * .15)], G, METAL, 14)
    spike(0, 0, .025, .056, 13); [spike(e * .0165, q * .0165, .0085, .016, 6) for e in (-1, 1) for q in (-1, 1)]; s.arch(0, -.009, .0215, .009, .014, .0012, '5a3f28', WOOD)
    s.loft([(-.034, -.01, -.03), (-.035, .012, -.031)], [.0024, .0016], OAK, WOOD, 8); [s.blob(-.034 + dx, .02 + dy, -.031 + dz, .0095, '5f8f3a', LEAF) for dx, dy, dz in ((0, .004, 0), (.008, 0, .004), (-.007, 0, .003), (.002, 0, -.008))]; [bell_stupa(s, x, -.009, z, .004, .013, 'd8c4a0', STONE, 14) for x, z in ((.034, .032), (.034, .018), (-.034, .032), (-.034, .016), (.034, -.03))]
def ghats(s):
    s.box(0, Y - .006, .034, .094, .012, .028, '4f8f9a', WATER); C = 'd0a878'
    for i in range(9): s.box(0, Y - .004, .022 - i * .0042, .092, .006 + i * .0032, .0044, ('d8b48a', 'c89a70')[i % 2], STONE)
    y = .0205; s.box(0, Y, -.03, .092, .034, .034, C, EARTH); [shikhara(s, x, y, z, w, h, c, 6) for x, z, w, h, c in ((-.032, -.024, .012, .03, 'c8643c'), (0, -.03, .015, .042, 'd8a45a'), (.03, -.025, .012, .032, 'b8503a'))]
    [s.box(x, y, z, w, h, .013, c, FACADE) or s.box(x, y + h, z, w * 1.05, .0014, .0145, 'e8d4ac', STONE) for x, z, w, h, c in ((-.016, -.034, .012, .02, 'e0c090'), (.015, -.036, .012, .017, 'd89a7a'), (.042, -.036, .008, .02, 'e0c8a0'), (-.043, -.036, .007, .018, 'c8a0a0'))]
    for i in range(9): x = -.04 + i * .01; z = .012 + (i * 7 % 3) * .006; s.cyl(x, .0 - (z - .0) * .55, z, .0003, .009, OAK, WOOD, 5); s.lathe(x, .009 - z * .55, z, [(.0042, 0), (.0002, .0018)], ('e8d8a8', 'e88a3a', 'd8b45a')[i % 3], THATCH, 10)
    for x, z in ((-.03, .038), (.012, .042), (.034, .034)): s.loft([(x - .008, -.006, z), (x, -.0085, z), (x + .008, -.006, z)], [(.001, .001), (.003, .0018), (.001, .001)], '6a4326', WOOD, 7, fine=2)
def ise(s):
    lawn(s, .094, .094, '6f8a4a'); s.box(0, -.0104, .002, .056, .0012, .07, 'e8e4d8', STONE); K = '9a7444'
    for w, d in ((.056, .07), (.046, .058)): [s.box(e * w / 2, -.0095, .002, .0009, .007, d, K, WOOD) for e in (-1, 1)]; [s.box(0, -.0095, .002 + e * d / 2, w, .007, .0009, K, WOOD) for e in (-1, 1)]
    def hall(x, z, k):
        with s.push(x, -.0095, z, 0, k): [s.cyl(a, 0, b, .0009, .008, K, WOOD, 7) for a in (-.011, -.0037, .0037, .011) for b in (-.0065, .0065)]; s.box(0, .006, 0, .026, .0014, .017, K, WOOD); s.box(0, .0074, 0, .021, .0085, .012, 'b88a54', WOOD); s.gable(0, .0155, 0, .024, .0125, .032, '7a6038', THATCH, yaw=pi / 2); [s.rod((e * .0155, .0265, -.0028 * q), (e * .0165, .0345, .0035 * q), .0006, K, WOOD) for e in (-1, 1) for q in (-1, 1)]; [s.cyl(-.0125 + i * .0028, .0278, 0, .0008, .0001, G, METAL, 6) or s.rod((-.0125 + i * .0028, .0286, -.0026), (-.0125 + i * .0028, .0286, .0026), .0008, 'b88a54', WOOD) for i in range(10)]; s.stairs(0, 0, .0135, .006, .0074, .007, 6, K)
    hall(0, -.006, 1.0); hall(-.014, -.025, .55); hall(.014, -.025, .55)
    for z, k in ((.044, 1.), (.032, .6)): [s.rod((e * .008 * k, -.01, z), (e * .0074 * k, .014 * k, z), .0008, K, WOOD) for e in (-1, 1)]; s.rod((-.0115 * k, .0142 * k, z), (.0115 * k, .0142 * k, z), .0009, K, WOOD); s.rod((-.0085 * k, .0105 * k, z), (.0085 * k, .0105 * k, z), .0006, K, WOOD)
    [s.tree(x, -.011, z, h, 'pine', '3a6236') for x, z, h in ((-.041, -.036, .05), (.041, -.038, .056), (-.042, -.012, .044), (.042, -.008, .048), (-.04, .016, .04), (.041, .02, .042), (0, -.043, .052), (-.02, -.044, .046), (.021, -.043, .05))]
def harmandir(s):
    s.box(0, Y, 0, .096, .005, .096, MARBLE, STONE); s.box(0, -.0088, 0, .074, .0008, .074, '3f8fa8', WATER); [s.box(x, -.009, z, w, .009, d, 'f4eee0', FACADE) for x, z, w, d in ((-.044, 0, .008, .094), (.044, 0, .008, .094), (0, -.044, .08, .008), (-.024, .044, .03, .008), (.024, .044, .03, .008))]
    s.box(0, -.0085, .024, .006, .0014, .03, MARBLE, STONE); [s.lathe(e * .0028, -.007, .012 + i * .0045, [(.0004, 0), (.0004, .004), (.0009, .005)], G, METAL, 6) for e in (-1, 1) for i in range(6)]; s.box(0, -.0088, -.002, .028, .0016, .028, MARBLE, STONE); s.box(0, -.0072, -.002, .021, .008, .021, MARBLE, FACADE); s.box(0, .0008, -.002, .021, .0095, .021, G, METAL); s.box(0, .0103, -.002, .0235, .0014, .0235, G, METAL)
    s.box(0, .0117, -.002, .011, .004, .011, G, METAL); s.dome(0, .0157, -.002, .006, .0085, G, METAL, 20, bulge=.2, ); s.rod((0, .024, -.002), (0, .029, -.002), .0003, G, METAL); [s.dome(e * .0088, .0117, -.002 + q * .0088, .0022, .0036, G, METAL, 12, bulge=.2) for e in (-1, 1) for q in (-1, 1)]; [s.arch(-.0068 + i * .0045, .002, .0087, .003, .006, .0005, 'a87a24', METAL) for i in range(4)]
    s.box(0, -.009, .044, .014, .014, .01, MARBLE, FACADE); s.dome(0, .005, .044, .005, .006, MARBLE, PLASTER, 14, bulge=.15); [minaret(s, e * .038, .044, .042, 'c8643c', .0026, MARBLE) for e in (-1, 1)]
def yazd(s):
    pad(s, .092, .092, 'd8c29a'); C = 'e6cd9c'; s.box(0, -.009, -.016, .058, .022, .036, C, FACADE); s.box(0, .013, -.016, .06, .0025, .038, 'f2e4c4', STONE); s.colonnade(0, -.009, .009, .036, .008, .02, .0014, 6, 1, 'f4e8cc'); s.box(0, .011, .009, .044, .006, .012, C, STONE)
    s.lathe(0, .0195, .0155, [(.003, -.0005), (.003, .0005)], TURQ, TILE, 14); [s.loft([(0, .0195, .0155), (e * .008, .021, .0155), (e * .015, .0185, .0155)], [(.0016, .0006), (.0022, .0006), (.0003, .0004)], TURQ, TILE, 6, fine=2) for e in (-1, 1)]
    s.box(0, .0155, -.016, .016, .009, .016, C, FACADE); s.dome(0, .0245, -.016, .009, .01, TURQ, TILE, 20, bulge=.05); s.lathe(0, -.0088, .031, [(.013, 0), (.013, .0012), (.012, .0014), (.0118, .0006), (.0001, .0006)], '6fc0c8', WATER, 28); s.lathe(0, -.009, .031, [(.0032, 0), (.0016, .004), (.004, .008), (.004, .0095)], GREY, STONE, 12); s.lathe(0, .0005, .031, [(.003, 0), (.0024, .005), (.0002, .011)], 'ffa03a', GLOW, 8)
    for x in (-.034, .034): s.box(x, -.009, -.026, .008, .042, .008, C, FACADE); [s.box(x + dx, .02, -.0218, .001, .009, .0006, '6a5030', WOOD) for dx in (-.0025, 0, .0025)]; s.box(x, .033, -.026, .0095, .0015, .0095, 'f2e4c4', STONE)
    [s.tree(x, -.01, z, .03, 'cypress') for x, z in ((-.03, .02), (.03, .02), (-.038, .034), (.038, .034))]
def heaven(s):
    s.box(0, Y, 0, .096, .004, .096, 'c8c2a8', STONE); [s.lathe(0, -.01 + i * .0042, -.004, [(.036 - i * .0065, 0), (.036 - i * .0065, .0042)], 'f4f0e6', STONE, 40) for i in range(3)]; [[s.box(sin(a) * (.0353 - i * .0065), -.0058 + i * .0042, -.004 + cos(a) * (.0353 - i * .0065), .0008, .0022, .0008, WHITE, STONE) for a in np.linspace(0, tau, 36 - 6 * i, False)] for i in range(3)]
    y = .0026; s.lathe(0, y, -.004, [(.0145, 0), (.0145, .013)], 'a8322a', FACADE, 28)
    for r, h in ((.0195, .0), (.0152, .0115), (.0112, .0225)): s.lathe(0, y + .011 + h, -.004, [(r, 0), (r * .98, .0012), (r * .72, .0052), (r * .52, .0088)], '27407e', TILE, 36); s.lathe(0, y + .011 + h - .0024, -.004, [(r * .78, 0), (r * .92, .0026)], '3a8a6a', PLASTER, 30); s.lathe(0, y + .0195 + h, -.004, [(r * .54, 0), (r * .54, .003)], 'a8322a', FACADE, 24)
    s.lathe(0, y + .0422, -.004, [(.006, 0), (.0015, .004), (.002, .006), (.0002, .009)], G, METAL, 14); s.stairs(0, -.014, .034, .009, .017, .02, 9, WHITE); [s.box(x, -.01, .006, .012, .009, .034, 'a8322a', FACADE) or s.gable(x, -.001, .006, .016, .0055, .037, '27407e', TILE) for x in (-.041, .041)]; [s.tree(x, -.01, z, .022, 'cypress') for x, z in ((-.03, .042), (-.018, .044), (.018, .044), (.03, .042), (-.032, -.04), (.032, -.04))]
def borobudur(s):
    C = '8f877a'; y = Y
    for i in range(5):
        w = .092 - i * .0125; s.box(0, y, 0, w, .0062, w * .8, C, FACADE); s.box(0, y, 0, w * .8, .0062, w, C, FACADE); q = 12 - i * 2
        for j in range(q): p = (j / (q - 1) - .5) * w * .76; [bell_stupa(s, a, y + .0062, b, .0017, .0056, 'a39a8a', STONE, 7) for a, b in ((p, w * .48), (p, -w * .48), (w * .48, p), (-w * .48, p))]
        y += .0062
    for r, n in ((.0155, 16), (.011, 12), (.0068, 8)): s.lathe(0, y, 0, [(r + .002, 0), (r + .002, .0024)], C, STONE, 30); [bell_stupa(s, sin(a) * r, y + .0024, cos(a) * r, .0019, .0068, 'a89f8e', STONE, 9) for a in np.linspace(0, tau, n, False)]; y += .0024
    bell_stupa(s, 0, y, 0, .0052, .021, 'b0a796', STONE, 22)
def shwedagon(s):
    y = steps(s, 2, .096, .096, .004, 'e8e0cc', Y, .92); s.lathe(0, y, 0, [(.027, 0), (.026, .004), (.022, .007), (.0215, .01), (.0185, .013), (.018, .016), (.0145, .022), (.0125, .03), (.0085, .037), (.0062, .041), (.0066, .043), (.0045, .047), (.0052, .051), (.003, .056), (.0012, .064), (.0018, .066), (.0002, .076)], 'eebc42', METAL, 40)
    [bell_stupa(s, sin(a) * .0305, y, cos(a) * .0305, .0036, .0165, 'eebc42', METAL, 12) for a in np.linspace(0, tau, 20, False)]
    for a in (0, pi / 2, pi, -pi / 2):
        with s.push(sin(a) * .041, y, cos(a) * .041, a): tiers(s, 0, 0, 0, .012, 4, .0045, 'f0e4c8', 'b8402c', .74, .5); s.rod((0, .02, 0), (0, .029, 0), .0005, G, METAL)
    [s.tree(e * .042, y, q * .042, .022, 'palm') for e in (-1, 1) for q in (-1, 1)]
def karnak(s):
    pad(s, .096, .096, 'd8c08c'); C = 'dcc28c'
    for z, h, w in ((.036, .03, .034), (.006, .024, .028)):
        for e in (-1, 1): s.box(e * w * .62, -.009, z, w, h, .008, C, FACADE, top=.86); s.box(e * w * .62, h - .009, z, w * .9, .002, .0085, 'e8d4a4', STONE)
        s.box(0, -.009, z, .009, h * .55, .007, C, FACADE)
    [s.cyl(-.03 + i * .0066, -.009, -.006 - j * .0062, .0022, .022, 'e6d09c', FACADE, 9, top=.0019) or s.lathe(-.03 + i * .0066, .013, -.006 - j * .0062, [(.0019, 0), (.0034, .0035)], ('c86a3a', '3a8a9a')[(i + j) % 2], STONE, 9) for i in range(10) for j in range(4)]; s.box(0, .0165, -.0153, .013, .0018, .024, 'e8d4a4', STONE)
    s.box(0, -.009, -.037, .048, .018, .012, C, FACADE, top=.95); [s.lathe(x, -.009, -.003 + .02 * k, [(.0024, 0), (.0017, .042 - 8 * k * .001), (.0001, .047 - 8 * k * .001)], 'c98a68', STONE, 4, smooth=False) for x, k in ((-.012, 1.05), (.012, 1.05))]
    [s.blob(e * (.009 + i * .0072), -.0062, .0435, .0023, 'cdb27c', STONE, 1.5, 6) or s.blob(e * (.009 + i * .0072), -.004, .0462, .0014, 'cdb27c', STONE, 1, 6) for e in (-1, 1) for i in range(5)]; s.box(.036, -.0088, -.018, .018, .0006, .02, '4a9aa8', WATER); [s.tree(x, -.01, z, .024, 'palm') for x, z in ((.043, -.004), (.043, -.032), (-.043, -.012), (-.043, -.034))]
def newgrange(s):
    s.box(0, Y - .002, 0, .096, .005, .096, '7f9f4c', LEAF, top=.97); s.lathe(0, -.012, 0, [(.041, 0), (.041, .0075), (.036, .0125), (.026, .0165), (.012, .019), (.0001, .0195)], '7aa04a', LEAF, 44); s.lathe(0, -.012, 0, [(.0416, 0), (.0414, .0078), (.0405, .0082)], 'eeeae0', STONE, 44); r = s.rng
    [s.blob(sin(a) * .0418, -.012 + r.uniform(.001, .007), cos(a) * .0418, .0009, '4a4a50', ROCK, 1, 5) for a in [r.uniform(-1.2, 1.2) for _ in range(46)]]; [s.rock(sin(a) * .0432, -.0125, cos(a) * .0432, .0052, .0036, .003, ('9a9a94', '86867f')[i % 2], ROCK, yaw=a) for i, a in enumerate(np.linspace(0, tau, 46, False))]
    s.box(0, -.012, .0405, .0075, .0098, .006, '3a3630', PLAIN); [s.box(e * .0044, -.012, .0432, .0016, .0072, .003, '9a9a94', ROCK) for e in (-1, 1)]; s.box(0, -.0048, .0432, .011, .0018, .0036, '9a9a94', ROCK); s.box(0, .0008, .0425, .005, .0022, .002, 'ffd070', GLOW); s.rock(0, -.012, .0465, .011, .0046, .004, 'a8a89e', ROCK)
    [s.box(sin(a) * .0475, -.012, cos(a) * .0475, .0035, .009, .0024, '9a9a90', ROCK, yaw=a, top=.7) for a in (-.7, .7, 1.5, 2.4, 3.4, 4.6)]
def lalibela(s):
    R = 'b0604a'; W = .096; [s.box(x, Y, z, w, .024, d, 'b86a50', ROCK) for x, z, w, d in ((-.039, 0, .018, W), (.039, 0, .018, W), (0, -.039, .062, .018), (-.02, .04, .022, .016), (.02, .04, .022, .016))]; s.box(0, Y - .02, 0, .062, .0045, .062, '9a5240', ROCK)
    y = -.0296; [s.box(0, y, 0, a, .004, b, R, ROCK) for a, b in ((.043, .018), (.018, .043))]; [s.box(0, y + .004, 0, a, .037, b, R, FACADE) for a, b in ((.038, .0145), (.0145, .038))]; [s.box(0, y + h, 0, a, .0014, b, 'c87a60', STONE) for h in (.014, .026, .0405) for a, b in ((.0392, .0156), (.0156, .0392))]
    for k in (1., .72, .44): [s.box(0, y + .0415 + (1 - k) * .003, 0, a * k, .001, b * k, 'd8907a', STONE) for a, b in ((.036, .0125), (.0125, .036))]
    s.stairs(0, -.033, .038, .008, .022, .02, 9, '9a5240'); [s.box(x, .0098, z, .0016, .0044, .0016, 'f4ecd8') for x, z in ((-.034, .02), (-.036, -.01), (.035, .004), (.034, -.028), (-.01, -.036))]; [s.tree(x, .009, z, .022, 'olive') for x, z in ((-.042, -.038), (.042, .034), (.041, -.036), (-.042, .038))]
def teotihuacan(s):
    s.box(0, Y, 0, .096, .003, .096, 'b8a878', EARTH); C = 'c0a07a'; y = -.011
    for i, k in enumerate((1, .8, .62, .44, .28)): s.box(-.008, y, -.012, .062 * k, .0085, .058 * k, (C, 'b08a66')[i % 2], STONE, top=.9); s.box(-.008, y + .0085, -.012, .062 * k * .9, .0008, .058 * k * .9, 'd8c4a0', STONE); y += .0092
    s.stairs(-.008, -.011, .025, .012, .045, .034, 16, 'd8c4a0'); s.box(-.008, y, -.013, .01, .006, .008, 'a8402c', FACADE); s.box(-.008, y + .006, -.013, .011, .0016, .009, 'e8dcc0', STONE)
    s.box(.036, -.0112, 0, .012, .0006, .094, 'd8ccac', STONE)
    for i in range(6): z = -.038 + i * .0155; [s.box(.036 + e * .0095, -.011 + h * .0032, z, .0075 - h * .002, .0033, .011 - h * .003, ('a8503a', 'c9a884')[h % 2], STONE) for e in (-1, 1) for h in range(3)] if i else None
    for i, k in enumerate((1, .74, .5, .28)): s.box(.036, -.011 + i * .0048, -.041, .02 * k, .0048, .013 * k, (C, 'b08a66')[i % 2], STONE, top=.9)
def uppsala(s):
    s.box(0, Y, 0, .096, .004, .096, '8fa05a', LEAF, top=.97); W = '7a4a26'; [s.box(0, -.01, .0, .032, .016, .05, W, WOOD)]; s.gable(0, .006, 0, .046, .015, .058, 'd8a83a', TILE); s.box(0, .016, 0, .021, .013, .034, W, WOOD); s.gable(0, .029, 0, .029, .013, .041, 'd8a83a', TILE); s.box(0, .037, 0, .01, .011, .015, W, WOOD); s.hip(0, .048, 0, .0145, .017, .02, 'd8a83a', TILE, ridge=.15)
    [s.loft([(0, y, z * e), (0, y + .006, (z + .005) * e), (0, y + .0075, (z + .011) * e)], [.0015, .0013, .0004], G, METAL, 6, fine=2) for y, z in ((.021, .029), (.042, .0205)) for e in (-1, 1)]; [s.rod((sin(a) * .032, -.01, cos(a) * .037), (sin(a) * .032, -.003, cos(a) * .037), .0009, OAK, WOOD) for a in np.linspace(0, tau, 26, False)]
    t = [(sin(a) * .032, -.0035 - .0012 * (i % 2), cos(a) * .037) for i, a in enumerate(np.linspace(0, tau, 53))]; s.loft(t, [.0006] * 53, G, METAL, 5); [s.lathe(x, -.012, z, [(.0095, 0), (.006, .006), (.0001, .009)], '86a052', LEAF, 18) for x, z in ((-.036, -.036), (.0, -.042), (.036, -.036))]
    s.loft([(.038, -.012, .03), (.039, .016, .03), (.038, .034, .029)], [.003, .0022, .0008], OAK, WOOD, 9); [s.blob(.038 + sin(q * 1.7) * .008, .02 + q * .0036, .03 + cos(q * 1.7) * .007, .0072, ('4a7a34', '5f8f3e')[q % 2], LEAF) for q in range(6)]; s.lathe(-.036, -.0098, .034, [(.005, 0), (.005, .0012), (.0044, .0002)], '3f6f88', WATER, 14)
def athos(s):
    s.rock(0, Y - .012, -.006, .092, .036, .08, '9a9082', ROCK, n=14); s.box(0, Y - .012, 0, .08, .034, .062, '9a9082', ROCK, top=.86); y = .0095; C = 'd8ccb4'
    s.box(0, y - .002, .001, .06, .014, .046, C, FACADE); s.box(0, y + .0125, .001, .046, .0006, .032, 'c4b89c', STONE); [s.box(x, y + .012, z, w, .012, d, c, FACADE) or s.gable(x, y + .024, z, d if w > d else w, .006, w if w > d else d, SLATE, TILE, yaw=pi / 2 if w > d else 0) for x, z, w, d, c in ((0, -.02, .056, .008, 'e2c8a0'), (-.027, .002, .008, .04, C), (.027, .002, .008, .04, 'd8a890'), (0, .022, .056, .007, C))]
    [s.box(-.024 + i * .008, y + .015, .0262, .006, .004, .004, ('6a4a30', '8a3a2a', '3f6f7a')[i % 3], WOOD) for i in range(7)]; s.box(0, y + .012, 0, .017, .014, .017, 'b0382c', FACADE); [s.lathe(x, y + .026, z, [(r, 0), (r, r * 1.4)], 'b0382c', FACADE, 14) or s.dome(x, y + .026 + r * 1.4, z, r * 1.08, r, '7f8a90', METAL, 16) for x, z, r in ((0, 0, .0052), (-.006, -.006, .0024), (.006, -.006, .0024), (-.006, .006, .0024), (.006, .006, .0024))]; cross(s, 0, y + .038, 0, .007)
    s.box(-.021, y + .012, -.016, .011, .031, .011, C, FACADE);
    with s.push(-.021, y + .043, -.016): crenels(s, .011, .011, 0, C, 3)
    [s.tree(x, .003, z, .02, 'cypress') for x, z in ((-.038, .024), (.038, .02), (.037, -.018), (-.036, -.024))]
def ellora(s):
    B = '6f6458'; [s.box(x, Y, z, w, h, d, B, ROCK, top=.97) for x, z, w, d, h in ((-.041, -.004, .014, .088, .044), (.041, -.004, .014, .088, .044), (0, -.042, .07, .013, .05))]; s.box(0, Y, .002, .07, .003, .08, '9a8a76', STONE)
    C = 'c8b498'; s.box(0, -.011, -.012, .036, .011, .04, C, FACADE); y = 0
    for i in range(5): k = 1 - i * .165; s.box(0, y + i * .0078, -.02, .02 * k, .0074, .02 * k, C, FACADE); s.box(0, y + i * .0078 + .0064, -.02, .0215 * k, .0014, .0215 * k, 'e0d0b4', STONE)
    s.lathe(0, y + .039, -.02, [(.0036, 0), (.0042, .002), (.003, .0045), (.0002, .008)], 'e0d0b4', STONE, 8); s.box(0, y, .002, .022, .009, .02, C, FACADE); s.lathe(0, y + .009, .002, [(.009, 0), (.0085, .0012), (.0002, .0036)], 'e0d0b4', STONE, 16); s.box(0, -.011, .024, .011, .017, .009, C, FACADE); s.box(0, .006, .024, .0125, .0015, .0105, 'e0d0b4', STONE); s.box(0, -.0005, .0145, .005, .0012, .012, C, STONE)
    [s.box(e * .023, -.011, .022, .0022, .036, .0022, C, STONE, top=.7) or s.box(e * .023, .025, .022, .003, .002, .003, 'e0d0b4', STONE) for e in (-1, 1)]; [s.blob(e * .023, -.006, .034, .0042, '8a7c6c', STONE, 1.1, 8) or s.loft([(e * .023, -.004, .037), (e * .023, -.006, .0405), (e * .023, -.0105, .041)], [.0022, .0013, .0008], '8a7c6c', STONE, 6) for e in (-1, 1)]
    [s.box(e * .0338, -.011 + k * .013, -.032 + i * .0085, .0008, .0095, .006, '2f2822', PLAIN) for e in (-1, 1) for i in range(7) for k in range(3)]; [s.box(e * .0332, -.011 + k * .013, -.0277 + i * .0085, .0016, .0105, .0016, 'a89880', STONE) for e in (-1, 1) for i in range(6) for k in range(3)]; [s.box(-.027 + i * .009, -.011, -.0352, .006, .014, .0008, '2f2822', PLAIN) for i in range(7)]
def taputapuatea(s):
    s.box(0, Y - .003, .03, .096, .004, .036, '3f9fae', WATER); s.box(0, Y - .003, -.014, .096, .007, .066, 'd8c89a', EARTH, top=.98); B = '6f6860'; s.box(0, -.0098, -.012, .072, .0018, .046, '8a8278', STONE); r = s.rng
    [s.box(-.033 + i * .0073, -.0085, -.034, .0068, .012 + r.uniform(-.002, .003), .0045, (B, '5a544e', '847c72')[i % 3], ROCK, top=.88) for i in range(10)]; [s.box(-.033 + i * .0073, -.0085, -.029, .0066, .005, .005, 'e2dac4', STONE) for i in range(10)]
    [s.box(x, -.0082, z, .0032, h, .002, B, ROCK, top=.75) for x, z, h in ((-.024, -.014, .009), (-.01, -.01, .008), (.004, -.014, .01), (.018, -.01, .008), (.028, -.016, .009), (-.03, .002, .007), (.03, .002, .007))]; s.box(0, -.0082, -.004, .0042, .022, .0024, '847c72', ROCK, top=.7)
    for x, h in ((-.026, .026), (-.014, .03), (.014, .028), (.026, .024)): s.box(x, .0, -.036, .0032, h, .0008, 'a8402c', WOOD); [s.box(x, .004 + k * .006, -.0354, .0044, .0024, .0006, ('2a2220', 'f0e4c8')[k % 2], WOOD) for k in range(int(h / .0065))]
    for x, z in ((-.022, .034), (.018, .038)): s.loft([(x - .015, -.009, z), (x, -.0128, z), (x + .015, -.007, z)], [(.0006, .0008), (.0026, .0022), (.0006, .0008)], '6a4326', WOOD, 8, fine=3); s.loft([(x - .009, -.0118, z + .007), (x + .009, -.0118, z + .007)], [.0012, .0012], '6a4326', WOOD, 6); [s.rod((x + q, -.0095, z), (x + q, -.011, z + .007), .0005, OAK, WOOD) for q in (-.006, .006)]; s.rod((x, -.01, z), (x, .014, z), .0006, OAK, WOOD); s.add([(x, -.006, z + .0005), (x + .001, .013, z + .0005), (x + .011, .012, z + .001)], [(0, 1, 2), (2, 1, 0)], 'e2c890', THATCH, sheet=True)
    [s.tree(x, -.009, z, h, 'palm') for x, z, h in ((-.043, -.034, .042), (.043, -.036, .046), (-.042, -.01, .034), (.043, -.006, .038), (.041, .01, .03), (-.04, .008, .032))]
HOUSES = {"Church": church, "Mosque": mosque, "Synagogue": synagogue, "Mandir": mandir, "Vihara": vihara, "Shinto shrine": shinto, "Gurdwara": gurdwara, "Derasar": derasar, "Fire temple": firetemple, "Pylon temple": pylon, "Peripteral temple": peripteral, "Sacred grove": grove, "Hof": hof, "Ovoo": ovoo, "Step shrine": stepshrine, "Ahu": ahu, "Stone circle": circle}
WONDERS = {"Göbekli Tepe": gobekli, "Oracle of Delphi": delphi, "Temple of Solomon": solomon, "Church of the Holy Sepulchre": sepulchre, "Great Mosque of Djenné": djenne, "Great Mosque of Samarra": samarra, "Mahabodhi Temple": mahabodhi, "Varanasi ghats": ghats, "Ise Grand Shrine": ise, "Harmandir Sahib": harmandir, "Fire Temple of Yazd": yazd, "Temple of Heaven": heaven, "Borobudur": borobudur, "Shwedagon Pagoda": shwedagon, "Karnak": karnak, "Newgrange": newgrange, "Lalibela": lalibela, "Teotihuacan": teotihuacan, "Uppsala temple": uppsala, "Mount Athos": athos, "Ellora Caves": ellora, "Taputapuātea": taputapuatea}
if __name__ == "__main__":
    for k, f in HOUSES.items(): f(make(k))
    for k, f in WONDERS.items(): s = make(k); s.push(0, .06, 0, 0, 7.2); f(s); s.stack.pop()
    bake(OUT)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/holy.glb"), OUT); print(len(OUT), 'models', sum(s.tris() for s in OUT))
