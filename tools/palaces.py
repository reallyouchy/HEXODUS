"""The seat of every people, in its own style and colours, and what only a city state can teach.
Run: python3 tools/palaces.py   (writes art/palaces.glb)"""
import os, re, sys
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

def nile(s, a):
    s.box(0, Y, 0, .084, .01, .09, 'd2ba86', STONE); s.colonnade(0, -.004, .008, .06, .04, .02, .0024, 6, 5, SAND)
    s.box(0, .016, .008, .066, .004, .046, a, STONE); s.box(0, -.004, -.024, .05, .034, .024, SAND, STONE, top=.92); s.box(0, .03, -.024, .05, .003, .026, G, METAL)
    for q in (-1, 1):
        s.box(q * .021, -.004, .041, .026, .04, .01, SAND, STONE, top=.86); s.box(q * .021, .036, .041, .026, .003, .011, a, STONE); flag(s, q * .034, .0, .048, .05, a)
        s.lathe(q * .011, -.004, .05, [(.0026, 0), (.0019, .036), (.0002, .041)], 'c9ab78', STONE, 4)
def hellene(s, a):
    s.box(0, Y, 0, .088, .008, .08, LIME, STONE); s.colonnade(0, -.006, .01, .074, .052, .017, .0014, 12, 8, LIME); s.box(0, .011, .01, .078, .003, .056, a, STONE)
    s.box(0, -.006, -.026, .076, .022, .024, WHITE, PLASTER); s.hip(0, .016, -.026, .078, .01, .026, CLAY, TILE, ridge=.7)
    s.temple(0, -.006, .036, .03, .018, .028, LIME, CLAY, 6, 4); s.lathe(0, -.006, .006, [(.007, 0), (.007, .004), (.002, .005), (.002, .014), (.0002, .017)], G, METAL, 10)
def mesopotamia(s, a):
    s.box(0, Y, 0, .09, .014, .08, MUD, STONE, top=.96); s.box(0, 0, -.012, .064, .022, .046, 'c79d6b', FACADE); s.box(0, .022, -.018, .042, .016, .03, 'cda678', FACADE); crenels(s, .064, .046, .022, MUD)
    with s.push(0, .038, -.018): crenels(s, .042, .03, 0, a, 5)
    for q in (-1, 1): s.box(q * .013, 0, .02, .013, .032, .013, a, TILE, top=.95); s.box(q * .013, .032, .02, .014, .002, .014, G, METAL); [s.dome(q * .032, .022, z, .005, .007, '4f7a3a', LEAF, 8) for z in (-.02, 0)]
    s.arch(0, 0, .021, .013, .024, .004, a, TILE); s.stairs(0, Y, .046, .016, .022, .014, 6, 'd2b184')
def persia(s, a):
    s.box(0, Y, 0, .09, .018, .084, 'cbb78f', STONE); s.colonnade(0, .004, .004, .056, .056, .034, .0013, 6, 6, 'e2d3ac'); s.box(0, .038, .004, .062, .004, .062, a, WOOD); s.box(0, .042, .004, .058, .002, .058, G, METAL)
    s.box(0, .004, -.012, .036, .03, .026, SAND, FACADE)
    for q in (-1, 1): s.box(q * .034, .004, .032, .012, .028, .012, SAND, STONE, top=.92); crenels(s, .09, .084, .004, SAND, 9); s.stairs(q * .012, Y, .05, .018, .016, .018, 6, 'd8c69a')
def rome(s, a):
    s.box(0, Y, 0, .092, .01, .086, 'd8cdb6', STONE)
    for y, w, d in ((-.004, .08, .05), (.014, .066, .04)):
        s.box(0, y, -.012, w, .017, d, 'e7dcc6', FACADE); n = 9
        for i in range(n): s.arch(-w / 2 + w * (i + .5) / n, y, -.012 + d / 2 + .001, w / n * .96, .015, .003, LIME, STONE)
        s.box(0, y + .017, -.012, w + .004, .0018, d + .005, LIME, STONE)
    s.hip(0, .033, -.012, .066, .009, .04, CLAY, TILE, ridge=.6); s.dome(0, .033, -.012, .013, .014, a, TILE, 16); s.box(0, -.004, .032, .05, .001, .024, '6f9a44', LEAF); s.box(0, -.003, .032, .012, .001, .018, '3f8fb0', WATER)
    [s.tree(q * .02, -.004, z, .016, 'cypress') for q in (-1, 1) for z in (.026, .038)]; [flag(s, q * .036, .014, .012, .026, a) for q in (-1, 1)]
def byzantium(s, a):
    s.box(0, Y, 0, .086, .01, .08, 'cfc4ae', STONE); s.box(0, -.004, 0, .05, .026, .05, 'd9a987', FACADE); s.dome(0, .024, 0, .017, .015, a, TILE, 20); s.rod((0, .038, 0), (0, .046, 0), .0008, G, METAL)
    for q in (-1, 1):
        s.box(q * .034, -.004, 0, .018, .018, .066, 'd6b195', FACADE); s.gable(q * .034, .015, 0, .018, .006, .066, CLAY, TILE); s.dome(0, .018, q * .025, .013, .011, a, TILE, 14); s.dome(q * .034, .015, .033, .008, .009, G, METAL, 12)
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
    for x in (-.02, 0, .02): s.dome(x, .032, 0, .0085, .012, a if x else WHITE, TILE, 14, bulge=.22); s.rod((x, .043, 0), (x, .05, 0), .0006, G, METAL)
    for q in (-1, 1):
        for z in (-1, 1): s.cyl(q * .036, -.002, z * .03, .006, .026, 'c8794f', STONE, 8); s.colonnade(q * .036, .024, z * .03, .006, .006, .007, .0006, 2, 2, WHITE, 5); s.dome(q * .036, .031, z * .03, .0055, .008, a, TILE, 10, bulge=.2)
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
    s.box(0, Y, 0, .09, .008, .084, 'd9c8a2', STONE); s.box(0, -.006, -.006, .056, .026, .046, 'e6d5ae', FACADE); s.dome(0, .02, -.006, .018, .022, a, TILE, 20, bulge=.2); s.rod((0, .041, -.006), (0, .05, -.006), .0007, G, METAL)
    s.box(0, -.006, .018, .02, .034, .006, a, TILE); s.arch(0, -.006, .022, .014, .028, .003, WHITE, TILE)
    for q in (-1, 1):
        s.lathe(q * .035, -.006, .022, [(.0044, 0), (.0036, .046), (.0054, .047), (.0054, .05), (.0034, .05), (.0034, .056), (.0002, .067)], WHITE, STONE, 12); s.dome(q * .02, .02, .008, .007, .009, a, TILE, 12, bulge=.2); s.arch(q * .018, -.006, .018, .012, .02, .003, LIME, STONE)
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
    s.box(0, Y, 0, .084, .008, .074, 'c4baa4', STONE); s.lathe(-.022, -.006, 0, [(.017, 0), (.017, .026), (.012, .026), (.012, .036), (.0002, .05)], 'd0c4ac', FACADE, 8, False); s.lathe(-.022, .036, 0, [(.0135, 0), (.0002, .015)], a, TILE, 8, False)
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
    c = '9a948a'; s.box(0, Y, 0, .088, .012, .08, c, STONE, top=.95); s.box(0, -.002, 0, .07, .01, .06, 'a69f92', STONE, top=.95)
    for x, z, w, d in ((0, -.018, .056, .016), (-.024, .008, .015, .03), (.024, .008, .015, .03)): s.box(x, .008, z, w, .014, d, 'b0a898', STONE, top=.93); s.box(x, .015, z, w * .985, .003, d * .985, G, METAL); s.gable(x, .022, z, min(w, d), .013, max(w, d), STRAW, THATCH, yaw=pi / 2 if w > d else 0)
    s.box(0, .008, .008, .024, .001, .026, G, METAL); s.lathe(0, .009, .008, [(.004, 0), (.004, .003), (.0055, .004), (.0055, .006), (.0002, .0065)], a, METAL, 14); s.stairs(0, Y, .044, .018, .016, .022, 6, 'a69f92')
def steppe(s, a):
    s.box(0, Y, 0, .09, .003, .09, '8f9a5a', LEAF); T = lambda x, z, r, c: s.lathe(x, -.011, z, [(r, 0), (r, r * .75), (r * 1.05, r * .78), (r * .35, r * 1.35), (r * .22, r * 1.5), (r * .2, r * 1.5)], 'f0e8d6', THATCH, 18) and s.lathe(x, -.011 + r * .6, z, [(r * 1.03, 0), (r * 1.03, r * .14)], c, PLAIN, 18)
    T(0, -.006, .024, a); s.lathe(0, .026, -.006, [(.006, 0), (.005, .006), (.0002, .012)], G, METAL, 10); door(s, .0185, .012, .016, a, -.011)
    for i in range(5): t = pi * (i / 4 - .5) * 1.7 + pi; T(sin(t) * .038, cos(t) * .034, .0085, G if i % 2 else a)
    for q in (-1, 1): flag(s, q * .016, -.011, .036, .036, a); s.blob(q * .016, .026, .036, .003, '1c1512', FUR, 1.6)
def hunnic(s, a):
    s.box(0, Y, 0, .09, .004, .084, '8f9a5a', LEAF); s.box(0, -.01, -.008, .046, .02, .03, '7a5432', WOOD); s.gable(0, .01, -.008, .032, .018, .048, STRAW, THATCH, yaw=pi / 2); [s.rod((sin(t) * .044, Y, cos(t) * .04), (sin(t) * .045, .006, cos(t) * .041), .0018, OAK, WOOD) for t in [tau * i / 34 for i in range(34)] if abs(t) > .25 and t < 6.05]
    for q in (-1, 1): s.box(q * .024, -.01, -.008, .009, .036, .009, '86603a', WOOD); s.lathe(q * .024, .026, -.008, [(.0075, 0), (.0002, .012)], a, TILE, 4); flag(s, q * .01, -.01, .042, .03, a); s.lathe(q * .026, -.01, .022, [(.009, 0), (.009, .007), (.003, .013), (.0002, .014)], 'e4d8c0', THATCH, 12)
def sahel(s, a):
    s.box(0, Y, 0, .09, .006, .08, 'c99a62', STONE); s.box(0, -.008, -.006, .06, .024, .04, 'c08c55', PLASTER, top=.95)
    for i in range(5): x = -.028 + i * .014; h = .034 if i != 2 else .05; s.lathe(x, -.008, .015, [(.0065, 0), (.0045, h * .8), (.0002, h)], 'cb965d', PLASTER, 8); [s.rod((x - .006, y, .016), (x + .006, y, .016), .0005, OAK, WOOD) for y in (.006, .014)]
    for x in (-1, 1): s.lathe(x * .036, -.008, .026, [(.011, 0), (.011, .01), (.0125, .01), (.0002, .02)], 'b98450', PLASTER, 12); s.lathe(x * .036, .002, .026, [(.0135, 0), (.0002, .012)], STRAW, THATCH, 12); flag(s, x * .024, .016, -.02, .024, a)
    door(s, .0225, .008, .014, a, -.008)
def kraal(s, a):
    s.box(0, Y, 0, .09, .003, .086, 'b98f5c', STONE); s.dome(0, -.011, -.008, .02, .026, 'b8924e', THATCH, 16); s.lathe(0, -.011, -.008, [(.0205, 0), (.0205, .004)], a, PLAIN, 16); door(s, .0125, .009, .012, y=-.011)
    for i in range(9): t = pi * .22 + (tau - pi * .44) * i / 8; s.dome(sin(t) * .036, -.011, cos(t) * .036, .009, .012, STRAW, THATCH, 10)
    [s.rod((sin(t) * .05, Y, cos(t) * .049), (sin(t) * .051, .002, cos(t) * .05), .0012, OAK, WOOD) for t in [pi * .08 + (tau - pi * .16) * i / 48 for i in range(49)]]; [flag(s, q * .012, -.011, .042, .034, a) for q in (-1, 1)]
def aksum(s, a):
    s.box(0, Y, 0, .088, .012, .08, 'a89a84', STONE); s.stairs(0, Y, .044, .02, .018, .012, 4, 'b4aa98'); s.box(0, -.002, 0, .046, .028, .042, 'b4a68e', FACADE); s.box(0, .012, 0, .048, .002, .044, OAK, WOOD)
    for x in (-1, 1):
        for z in (-1, 1): s.box(x * .024, -.002, z * .022, .015, .038, .015, 'bfb299', FACADE); s.box(x * .024, .036, z * .022, .017, .003, .017, a, STONE)
        s.box(x * .037, Y, .034, .005, .06, .004, 'b8ae9a', STONE, top=.7); s.blob(x * .037, .046, .034, .0024, 'b8ae9a', STONE)
    s.box(0, .026, 0, .03, .008, .026, 'bfb299', FACADE)
def pacific(s, a):
    s.box(0, Y, 0, .09, .01, .084, '4a4440', ROCK, top=.95); s.box(0, -.004, 0, .076, .002, .07, '7f9a4e', LEAF); s.box(0, -.003, -.008, .044, .014, .024, '7a4a2a', WOOD); s.gable(0, .011, -.008, .032, .026, .054, 'a58c4e', THATCH, yaw=pi / 2)
    for q in (-1, 1): s.rod((q * .026, .006, -.008), (q * .029, .04, -.008), .0016, a, WOOD); s.box(q * .02, -.003, .026, .006, .02, .006, '6b3f24', WOOD, top=.8); s.blob(q * .02, .018, .026, .005, a, WOOD, 1.1); s.tree(q * .036, -.004, -.024, .026, 'palm')
    s.box(0, -.003, .018, .034, .002, .014, 'a58c4e', THATCH)
def northern(s, a):
    s.box(0, Y, 0, .09, .004, .084, '7f8f52', LEAF); s.loft([(-.04, -.01, 0), (-.018, -.01, 0), (.018, -.01, 0), (.04, -.01, 0)], [(.013, .018), (.018, .02), (.018, .02), (.013, .018)], '5f4128', WOOD, 6)
    s.gable(0, .004, 0, .038, .026, .082, '6f7f3f', THATCH, yaw=pi / 2); [s.rod((q * .044, .026, -.004), (q * .049, .04, .003), .0014, G, WOOD) for q in (-1, 1)]; [s.rod((q * .044, .026, .004), (q * .049, .04, -.003), .0014, G, WOOD) for q in (-1, 1)]
    s.box(0, -.01, .02, .014, .018, .006, a, WOOD); s.gable(0, .01, .022, .017, .009, .012, '6f7f3f', THATCH); [s.cyl(-.03 + i * .01, -.004, .0185, .0032, .0012, a if i % 2 else G, PLAIN, 10) for i in range(7) if i not in (3,)]; [flag(s, q * .012, -.01, .036, .034, a) for q in (-1, 1)]
def celtic(s, a):
    s.lathe(0, Y, 0, [(.046, 0), (.044, .006), (.038, .006), (.036, .003)], '7f8f52', LEAF, 28); s.lathe(0, -.011, -.006, [(.022, 0), (.022, .01)], '8a7a5e', STONE, 18); s.lathe(0, -.001, -.006, [(.0265, 0), (.012, .02), (.0002, .034)], STRAW, THATCH, 18)
    [s.lathe(q * .027, -.011, .016, [(.009, 0), (.009, .006), (.0115, .006), (.0002, .018)], STRAW, THATCH, 12) for q in (-1, 1)]; door(s, .0165, .009, .012, a, -.011); [flag(s, q * .01, -.011, .034, .034, a) for q in (-1, 1)]
def longhouse(s, a):
    s.box(0, Y, 0, .09, .003, .086, '7f8f52', LEAF)
    for x, z, l in ((0, -.018, .07), (-.02, .016, .036), (.022, .016, .036)): s.loft([(x - l / 2, -.009, z), (x + l / 2, -.009, z)], [(.011, .017)] * 2, '8a6a44', THATCH, 12); s.box(x + l / 2 + .0003, -.011, z, .0012, .011, .007, a); [s.rod((x - l / 2 + l * t, -.011, z + .011), (x - l / 2 + l * t, .004, z + .009), .0008, OAK, WOOD) for t in (.1, .3, .5, .7, .9)]
    s.lathe(0, -.011, .036, [(.0022, 0), (.0022, .032)], '7a4a2a', WOOD, 7); s.blob(0, .024, .036, .004, a, WOOD); [s.rod((sin(t) * .049, Y, cos(t) * .047), (sin(t) * .049, .004, cos(t) * .047), .0011, OAK, WOOD) for t in [.3 + (tau - .6) * i / 44 for i in range(45)]]
def punic(s, a):
    s.box(0, Y, 0, .088, .01, .08, 'd6c6a0', STONE); s.box(-.012, -.004, -.006, .05, .024, .044, WHITE, FACADE); s.box(-.018, .02, -.01, .032, .014, .03, WHITE, FACADE); crenels(s, .05, .044, .02, WHITE, 6) if 0 else None; s.box(.026, -.004, -.01, .02, .042, .02, 'e9dcc0', FACADE); s.box(.026, .038, -.01, .022, .003, .022, a, STONE)
    s.colonnade(0, -.004, .03, .07, .008, .014, .0014, 9, 2, LIME); s.box(0, .01, .03, .074, .003, .012, a, STONE); [s.tree(q * .036, -.004, .012, .024, 'palm') for q in (-1, 1)]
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
    s.dome(.0, .018, -.036, .011, .016, a, TILE, 20, bulge=.12); s.dome(-.036, .013, .004, .008, .012, T, TILE, 16, bulge=.12); s.box(0, -.006, .008, .03, .001, .03, 'eadcb4', STONE)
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
    s.box(0, Y, 0, .094, .005, .09, '7f9a52', LEAF, top=.96); s.lathe(-.014, -.01, -.016, [(.028, 0), (.015, .022), (.0148, .023)], '86a058', LEAF, 24); s.box(-.014, .012, -.016, .015, .026, .013, 'd8d0bc', FACADE); crenels(s, .001, .001, -1, OAK, 1)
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

if __name__ == "__main__":
    out = []
    src = open(os.path.join(ROOT, "src/rules.gd")).read(); src = src[src.index("const RULERS"):]
    accents = re.findall(r'^\["[^\n]*?"([0-9a-f]{6})"', src, re.M)
    assert len(accents) == 71, len(accents)
    for i in range(71): s = Shape("Palace_%d" % i, i + 1); STYLE[i](s, mix(accents[i], '857a69', .42)); out.append(s)
    for n, f in (("Mulberry grove", mulberry), ("Canal garden", canals), ("Reef islet", reef), ("Platform mound", mound), ("Murex dye works", murex), ("Papyrus house", papyrus), ("Great Enclosure", enclosure), ("Scriptorium", scriptorium), ("Printing quarter", press), ("Cigar hall", cigar), ("Pearl bank", pearl), ("Tin dredge", dredge)): s = Shape(n, 5); f(s); out.append(s)
    for s in out:
        v = np.array(s.v); n = np.array(s.n); lo, hi = v[:, 1].min(), v[:, 1].max()
        for i in range(len(v)): s.c[i] = s.c[i] * (.7 + .3 * min(1, (v[i, 1] - lo) / (hi - lo + 1e-6) * 1.8)) * (.75 + .25 * min(1, max(0, n[i][1] + 1)))
    write(os.path.join(ROOT, "art/palaces.glb"), out); print(len(out), 'models', sum(s.tris() for s in out), 'triangles')
