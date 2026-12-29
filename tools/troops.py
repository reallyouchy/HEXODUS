"""Soldiers, riders, engines and ships. Run: python tools/troops.py. Writes art/troops.glb.

Each figure is one small mesh; src/troops.gd arranges them into formations on the ground. Lengths are in
metres here. People come out a little taller than the houses so that an army reads at a glance.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from engines import *
from math import radians
S = []
def new(name, seed=1): s = Shape(name, seed); S.append(s); return s

def foot(name, *a, **k): s = new(name, len(S)); start(s); s.solo = True; man(s, *a, **k); return s
# People of peace
s = foot("Hunter", '8a6a48', '7a5c3e', skirt=.28, hat='hair', right=(-.12, -.18, .28), sleeve=SKIN[0]); spear(s, -.33, .15, .28, 2.0, '8d8d86'); s.loft([(0, 1.5, -.12), (0, 1.1, -.18)], [(.2, .05), (.16, .04)], 'c0a27c', FUR, 7)
s = foot("Huntress", '9c7a55', '6b5038', skin=1, skirt=.34, hat='hair', hatc='1f1712', sleeve=SKIN[1], **BOWMAN); bow(s, .16, 1.4, .4, .52); quiver(s, '7a5636')
s = foot("Scout", '4f5d3c', '5b4631', hat='hood', hatc='43502f', right=(-.12, -.18, .28), cape='3f4a2c', left=(.05, .2, .25)); s.rod((-.33, .02, .28), (-.33, 1.9, .28), .02, WOODC, WOOD)
s = foot("Settler", 'a88a5e', '5a4632', skin=1, hat='cone', hatc='c9ab6a', right=(-.1, -.2, .26), pack='7d5f3f'); s.rod((-.31, .02, .26), (-.31, 1.7, .26), .02, WOODC, WOOD)
s = foot("Settler woman", '8f4f3a', '8f4f3a', skin=0, skirt=.72, hat='hood', hatc='d8c39a', left=(-.12, -.28, .24), right=(.12, -.28, .24)); s.lathe(0, 1.12, .3, [(.12, 0), (.2, .16), (.18, .18)], 'b08d55', THATCH, 9)
s = foot("Worker", 'b59a6a', '4c4034', skin=2, hat='bowl', hatc='c7a866', right=(-.05, .05, .25), left=(-.05, -.25, .25)); s.rod((-.26, 1.55, .3), (.12, .95, .22), .02, WOODC, WOOD); s.box(-.3, 1.52, .3, .1, .1, .3, IRON, METAL)
s = new("Handcart"); s.box(0, .55, 0, .8, .1, 1.3, WOODC, WOOD)
for q in (-1, 1): s.box(q * .4, .6, 0, .05, .3, 1.3, WOODC, WOOD); wheel(s, q * .5, .45, 0, .45, WOODC, .07); s.rod((q * .35, .6, .6), (q * .3, .85, 1.4), .025, WOODC, WOOD)
for i in range(4): s.blob(-.2 + .4 * (i % 2), .85, -.35 + .6 * (i // 2), .24, ['b89a66', '8c6c44', 'a5502f', 'c7b48b'][i], PLAIN, .9)
s = foot("Merchant", '7a3d6b', '4b3527', skin=1, skirt=.6, hat='bowl', hatc='e0c987', cape='c28b3a', right=(-.1, -.2, .26)); s.rod((-.31, .02, .26), (-.31, 1.8, .26), .02, WOODC, WOOD)
s = new("Packhorse"); horse(s, '7a5638')
for q in (-1, 1): s.blob(q * .36, 1.1, -.2, .3, 'b4965f' if q > 0 else 'a5502f', PLAIN, 1.0)
s.box(0, 1.42, -.2, .5, .22, .7, '6b8a8f', PLAIN)
s = foot("Priest", 'e4dcc6', 'e4dcc6', skin=1, skirt=.8, hat='hood', hatc='e4dcc6', right=(-.1, -.1, .28)); s.rod((-.31, .02, .28), (-.31, 2.1, .28), .022, 'caa24a', METAL); s.blob(-.31, 2.18, .28, .1, 'e8c55a', METAL, 1)
s = foot("Noble", '3c4f8f', '2c2f45', skirt=.5, hat='bowl', hatc='d9b04a', cape='8e2c3a', right=(-.05, -.3, .25), left=(.05, -.1, .35))
# Foot
s = foot("Spearman", '9c5a3c', '6b4a34', skirt=.24, hat='hair', right=(-.1, -.1, .22), left=(.0, -.3, .26)); spear(s, -.31, .1, .22, 2.2, BRONZE, .1); round_shield(s, .26, 1.18, .32, .36, 'b8854a', WOODC)
s = foot("Hoplite", '8e2f28', 'a9754f', skirt=.26, hat='crest', hatc=BRONZE, armor=BRONZE, right=(-.1, -.05, .22), left=(.0, -.28, .26)); spear(s, -.31, .1, .22, 2.4, STEEL, .1); round_shield(s, .26, 1.18, .33, .42, '8e2f28', BRONZE)
s = foot("Legionary", 'a12f28', 'a9754f', skirt=.3, hat='crest', hatc=STEEL, armor=STEEL, right=(-.08, -.24, .28), left=(.0, -.28, .26)); sword(s, (-.3, 1.2, .28), (-.3, 1.62, .55)); scutum(s, .27, 1.1, .44, .62, 1.08, 'a12f28')
s = foot("Swordsman", '37506e', '3b332c', skin=3, hat='helm', hatc=IRON, armor=IRON, skirt=.32, right=(-.08, -.1, .3), left=(.0, -.28, .24)); sword(s, (-.3, 1.34, .3), (-.34, 2.15, .52)); round_shield(s, .26, 1.18, .31, .33, '37506e', IRON)
s = foot("Samurai", '7c2430', '2b2622', skin=3, hat='helm', hatc='2a2226', armor='7c2430', skirt=.36, right=(.09, -.17, .36), left=(-.29, -.33, .31)); sword(s, (-.07, 1.05, .285), (-.3, 2.12, .63), grip=.31); s.loft([(-.17, 1.97, .1), (-.09, 1.84, .14), (0, 1.79, .155), (.09, 1.84, .14), (.17, 1.97, .1)], [(.003, .01), (.006, .014), (.012, .02), (.006, .014), (.003, .01)], 'd9b04a', METAL, 6, fine=2)
s = foot("Tribal", 'd6a64a', SKIN[2], skin=2, sleeve=SKIN[2], skirt=.3, hat='feather', hatc='8a5a2a', right=(-.1, -.05, .25), left=(.0, -.28, .26)); spear(s, -.31, .35, .25, 1.6, STEEL, .25); s.loft([(.26, .72, .33), (.26, 1.15, .36), (.26, 1.58, .33)], [(.03, .02), (.24, .03), (.03, .02)], 'e6dcc4', PLAIN, 8, fine=3); s.box(.26, .85, .37, .05, .6, .02, '3a2a1e')
s = foot("Pikeman", '6a6f3a', '7a3b2a', hat='bowl', hatc=STEEL, armor=STEEL, right=(-.05, -.05, .25), left=(-.3, -.3, .3)); spear(s, -.27, .1, .28, 4.2, STEEL, .35)
s = foot("Archer", '4c6a3d', '5a4632', skin=1, skirt=.26, hat='hood', hatc='3f5a33', **BOWMAN); bow(s, .16, 1.4, .4, .68); quiver(s)
s = foot("Crossbowman", '7a4a2c', '40372f', hat='bowl', hatc=IRON, armor='7d6a4c', right=(.1, -.22, .3), left=(-.12, -.18, .42)); s.rod((0, 1.2, .2), (0, 1.26, .85), .03, WOODC, WOOD); s.loft([(-.36, 1.2, .62), (0, 1.26, .8), (.36, 1.2, .62)], [.012, .024, .012], IRON, METAL, 4, fine=2)
s = foot("Musketeer", '2f4a86', 'd8d2c0', hat='tricorn', hatc='231c18', right=(.02, -.22, .26), left=(-.2, -.12, .46), skirt=.28); gun(s, -.05, 1.24, .28, 1.5); s.box(0, 1.1, .13, .06, .42, .03, 'e8e2d2')
s = foot("Rifleman", '8e2c2a', '2e3440', hat='shako', hatc='1f1c1c', right=(.02, -.22, .26), left=(-.2, -.12, .46), pack='4a3b2c'); gun(s, -.05, 1.24, .28, 1.5); s.box(0, 1.1, .13, .06, .42, .03, 'e8e2d2')
s = foot("Trooper", '5a6142', '4c5238', hat='bowl', hatc='474d35', right=(.02, -.2, .26), left=(-.2, -.12, .42), pack='3f4430', boot='231d18'); gun(s, -.05, 1.24, .28, 1.05, '1f2224', '1f2224', .15)
s = foot("Missileer", '6a6e58', '555a48', hat='bowl', hatc='50553f', right=(.1, .02, .22), left=(-.25, -.1, .35), boot='231d18'); s.rod((-.2, 1.6, -.6), (-.2, 1.66, .75), .075, '3d4334', METAL, n=8); s.lathe(-.2, 1.58, .75, [(.09, 0), (.001, .16)], '9a3b2a', METAL, 7)
# The first peoples, and what they made of stone. Once cut from code in src/stoneage.gd.
def flint(s, x, y, z, w, h, d, c='6a6f72'): s.loft([(x, y - h, z), (x, y - h * .4, z), (x, y + h * .5, z), (x, y + h, z)], [(w * .5, d * .4), (w, d), (w * .8, d * .8), (.004, .004)], c, STONE, 6, jitter=.12)
def binding(s, x, y, z, r=.032): s.loft([(x, y - .035, z), (x, y + .035, z)], [r, r], 'b79a63', CLOTH, 7)
def hide(s, c='c0a27c'): s.loft([(-.02, 1.5, -.1), (0, 1.32, -.17), (0, 1.02, -.2)], [(.2, .045), (.2, .045), (.12, .03)], c, FUR, 9); s.loft([(.17, 1.52, -.06), (.08, 1.42, .13), (-.08, 1.2, .14)], [(.05, .03), (.055, .02), (.02, .012)], c, FUR, 7, fine=2)
s = foot("Stone warrior", '8a6a48', SKIN[2], skin=2, sleeve=SKIN[2], skirt=.3, hat='hair', right=(-.1, -.1, .26), left=(-.0, -.34, .22), beard=.05); hide(s, 'a08a68'); a = start(s); s.rod((-.31, 1.1, .2), (-.33, 2.02, .42), .021, WOODC, WOOD, .024, 7); flint(s, -.33, 1.95, .43, .055, .13, .06); binding(s, -.33, 1.93, .4, .04); held(s, a, 'R', CUT)
s = foot("Club bearer", '9c7a55', SKIN[1], skin=1, sleeve=SKIN[1], skirt=.34, hat='hair', hatc='1f1712', right=(-.12, .02, .24), left=(.02, -.3, .24)); hide(s, '7d6248'); a = start(s); s.loft([(-.33, 1.24, .16), (-.33, 1.5, .26), (-.34, 1.8, .36), (-.34, 2.08, .45), (-.34, 2.16, .47)], [.018, .022, .04, .058, .03], '7a5632', WOOD, 8); [s.loft([(-.34 + .045 * sin(j * 1.3), 1.86 + .03 * j, .38 + .012 * j + .045 * cos(j * 1.3)), (-.34 + .1 * sin(j * 1.3), 1.9 + .03 * j, .39 + .012 * j + .1 * cos(j * 1.3))], [.013, .001], 'cfc9b8', STONE, 5) for j in range(6)]; held(s, a, 'R', CUT)
s = foot("Axeman", 'a88a5e', '5a4632', skin=1, sleeve=SKIN[1], skirt=.3, hat='hair', right=(-.1, -.12, .26), left=(-.02, -.3, .24), beard=.07); a = start(s); s.rod((-.31, 1.02, .2), (-.32, 1.95, .38), .02, WOODC, WOOD, .02, 7); s.loft([(-.32, 1.82, .3), (-.32, 1.83, .4), (-.32, 1.84, .52)], [(.022, .035), (.024, .05), (.004, .075)], '7d8478', STONE, 7); binding(s, -.32, 1.82, .36, .036); held(s, a, 'R', CUT)
s = foot("Quarrier", '9c7a55', '6b5038', skin=2, sleeve=SKIN[2], skirt=.32, hat='hair', right=(-.08, .0, .3), left=(-.04, -.22, .34)); a = start(s); s.rod((-.29, 1.3, .26), (-.3, 1.78, .38), .02, WOODC, WOOD, .02, 7); flint(s, -.3, 1.72, .39, .06, .1, .07, '9a948a'); binding(s, -.3, 1.7, .36, .036); held(s, a, 'R', CUT); a = len(s.v); s.rock(.17, 1.14, .36, .2, .15, .17, '9a948a', STONE); held(s, a, 'L')
s = foot("Spear thrower", 'a88a5e', SKIN[2], skin=2, sleeve=SKIN[2], skirt=.28, hat='hair', right=(-.12, .4, -.1), left=(.06, -.02, .44), beard=.04); hide(s, 'b08d5f'); a = start(s); s.rod((-.33, 1.82, -.85), (-.33, 2.06, .95), .014, '8a6338', WOOD, .013, 7); s.loft([(-.33, 2.06, .93), (-.33, 2.08, 1.04), (-.33, 2.1, 1.16)], [(.012, .008), (.03, .008), .001], '3f3a36', STONE, 5); s.rod((-.33, 1.78, .02), (-.33, 1.84, -.5), .014, '5a3c22', WOOD, n=6); s.loft([(-.33, 1.84, -.5), (-.33, 1.9, -.53)], [.012, .006], 'e0d6bc', PLAIN, 5); held(s, a, 'R', THROW); [s.rod((-.05 + .07 * j, .95, -.2), (.04 + .09 * j, 2.05, -.23), .012, '7a5530', WOOD, .008, 5) for j in range(2)]
s = foot("Bronze axeman", 'c9a06a', SKIN[2], skin=2, sleeve=SKIN[2], skirt=.34, hat='helm', hatc=BRONZE, right=(-.1, .02, .28), left=(.02, -.24, .3), beard=.06); axe(s, (-.31, 1.14, .22), (-.34, 2.08, .46), 'c9853a', .2); s.loft([(.02, .74, .4), (.1, 1.1, .45), (.18, 1.46, .4)], [(.2, .02), (.25, .03), (.2, .02)], 'a8794a', FUR, 9) if 0 else round_shield(s, .27, 1.16, .33, .32, 'a8794a', BRONZE); s.loft([(0, 1.5, .1), (0, 1.32, .15), (0, 1.16, .14)], [(.13, .02), (.14, .02), (.1, .02)], 'c9853a', METAL, 8)
# Mounted
s = new("Horseman"); rider(s, '6d4a2c', '7b5233', skin=1, hat='helm', hatc=IRON, right=(-.12, -.1, .3), left=(-.02, -.25, .36)); spear(s, -.33, 1.1, .3, 2.0, IRON, .35); round_shield(s, .34, 1.95, .2, .28, '8e4b2a', IRON)
s = new("Companion"); rider(s, 'b8b0a0', '4a3020', hat='crest', hatc=BRONZE, armor=BRONZE, cape='a5782a', right=(-.12, -.1, .3), left=(-.02, -.25, .36)); spear(s, -.33, 1.0, .3, 3.0, STEEL, .5)
s = new("Mandekalu"); rider(s, 'e2d9c2', '8d6a48', skin=2, hat='hood', hatc='e8c55a', cape='2f6a52', right=(-.12, -.1, .3), left=(-.02, -.25, .36)); spear(s, -.33, 1.1, .3, 2.3, STEEL, .3); round_shield(s, .34, 1.95, .2, .33, 'c08c3c', WOODC)
s = new("Knight"); rider(s, STEEL, '3a2f2a', hat='great', hatc=STEEL, armor=STEEL, barding='8e2c3a', right=(-.12, -.18, .3), left=(-.02, -.25, .36)); s.rod((-.33, 1.72, -.5), (-.3, 2.1, 2.3), .035, 'd8cfb8', WOOD, .015); s.loft([(.36, 2.25, .22), (.38, 1.95, .28), (.36, 1.55, .22)], [(.2, .02), (.18, .03), (.01, .01)], 'd9b04a', PLAIN, 7, up=(0, 0, 1))
s = new("Horse archer"); rider(s, '8b5a35', 'a37a4a', skin=1, hat='hood', hatc='5d3a24', **BOWMAN); bow(s, .16, 1.93, .35, .5); quiver(s, y=1.6)
s = new("Hussar"); rider(s, '27508a', '5c3a26', hat='shako', hatc='1f1c1c', cape='8e2c2a', right=(-.1, .25, .2), left=(-.02, -.25, .36)); sword(s, (-.31, 2.24, .2), (-.36, 3.0, .45))
s = new("Chariot")
for q in (-.4, .4): horse(s, '6e4a30' if q < 0 else '8a6a4c', x=q, z=1.1)
s.rod((0, .7, -.6), (0, 1.15, 1.6), .04, WOODC, WOOD); s.box(0, .62, -1.1, 1.1, .08, .95, WOODC, WOOD); s.box(0, .7, -.64, 1.1, .7, .06, 'b8854a', PLAIN)
for q in (-1, 1): s.box(q * .54, .7, -.95, .05, .55, .6, 'b8854a', PLAIN); wheel(s, q * .7, .6, -1.1, .58, WOODC, .08)
man(s, '9c5a3c', y=.7, x=-.25, z=-1.0, hat='helm', hatc=BRONZE, right=(.02, -.25, .35), left=(.02, -.25, .35)); man(s, 'd8c39a', y=.7, x=.28, z=-1.15, hat='helm', hatc=BRONZE, left=(.05, 0, .4), right=(-.05, .1, .15)); spear(s, .02, 1.3, -.9, 1.9, BRONZE, .4)
# Engines. Wheels, treads, hulls, barrels and wings come from tools/engines.py, and so do the ways they move.
OAKD, STRAP = '7d5a36', '4c4f50'
def beam(s, a, b, w=.13, h=None, c=OAKD): s.loft([a, b], [(w * .62, (h or w) * .62)] * 2, c, WOOD, 4, smooth=False, up=(0, 1, .01))
def pegs(s, pts, r=.03): [s.dot(*p, r, STRAP, METAL) for p in pts]
def coil(s, x0, x1, y, z, r, c='b79a63', n=5): [s.loft([(x0 + (x1 - x0) * (i + .1) / n, y, z), (x0 + (x1 - x0) * (i + .9) / n, y, z)], [r, r], mix(c, '000000', .1 * (i % 2)), CLOTH, 10) for i in range(n)]
s = engine(new("Catapult"), .22)
for q in (-1, 1):
    s.box(q * .52, .5, -.05, .15, .2, 2.7, OAKD, WOOD); beam(s, (q * .52, .68, .3), (q * .52, 1.78, .45), .15); beam(s, (q * .52, .68, 1.18), (q * .52, 1.62, .5), .1); beam(s, (q * .52, .68, -.5), (q * .52, 1.35, .38), .09)
    for z in (-.95, .95): wheel(s, q * .72, .4, z, .4, WOODC, .1, spokes=8)
    pegs(s, [(q * .61, .6, z) for z in (-1.2, -.6, 0, .6, 1.2)])
    with s.push(q * .63, .82, .3, 0, 1, 0, pi / 2): s.lathe(0, 0, 0, [(.17, -.05), (.17, .04), (.1, .06), (.001, .06)], STRAP, METAL, 14)
s.rod((-.66, .4, -.95), (.66, .4, -.95), .05, WOODC, WOOD, n=8); s.rod((-.66, .4, .95), (.66, .4, .95), .05, WOODC, WOOD, n=8)
for z in (-1.3, -.55, 1.2): s.box(0, .5, z, 1.0, .15, .14, OAKD, WOOD)
beam(s, (-.6, 1.76, .45), (.6, 1.76, .45), .17); s.loft([(-.36, 1.7, .36), (.36, 1.7, .36)], [.1, .1], '9a7c50', CLOTH, 10); coil(s, -.44, .44, .82, .3, .13)
with s.push(0, .62, -1.05, 0, 1, 0, pi / 2): s.lathe(0, 0, 0, [(.09, -.42), (.09, .42)], OAKD, WOOD, 12)
for q in (-1, 1): [s.rod((q * .5, .62, -1.05), (q * .5, .62 + .3 * sin(t), -1.05 + .3 * cos(t)), .018, OAKD, WOOD) for t in (.4, 1.97, 3.54, 5.11)]
a = start(s); s.loft([(0, .82, .3), (0, .98, -.25), (0, 1.2, -.95), (0, 1.27, -1.2)], [(.075, .085), (.075, .08), (.055, .06), (.05, .05)], '8a6338', WOOD, 8); [s.loft([(0, .82 + .3 * k, .3 - 1.02 * k), (0, .84 + .3 * k, .24 - 1.02 * k)], [.085, .085], 'b79a63', CLOTH, 8) for k in (.3, .62, .9)]
s.lathe(0, 1.24, -1.33, [(.05, -.03), (.19, .02), (.235, .1), (.215, .1), (.16, .04), (.001, .02)], '7a5632', WOOD, 16); ell(s, 0, 1.38, -1.33, .15, .14, .15, '8d8d86', STONE, 10, 7); bind(s, a, LEVER, (0, 1.25), (0, .82, .3))
s.rod((0, 1.14, -.85), (0, .7, -1.05), .014, 'b79a63', PLAIN)
[ell(s, x, y, z, .15, .14, .15, c, STONE, 9, 6) for x, y, z, c in ((1.15, .14, -.5, '8d8d86'), (1.42, .14, -.35, '9a968c'), (1.25, .14, -.15, '85857e'), (1.28, .37, -.33, '938f86'))]

s = engine(new("Trebuchet"), .06); H = 3.35
for q in (-1, 1):
    s.box(q * .78, .08, 0, .18, .2, 3.6, OAKD, WOOD); beam(s, (q * .78, .2, -1.45), (q * .5, H, -.05), .15); beam(s, (q * .78, .2, 1.45), (q * .5, H, .05), .15); beam(s, (q * .78, .2, 0), (q * .5, H, 0), .11); beam(s, (q * .7, 1.2, -.92), (q * .7, 1.2, .92), .1); beam(s, (q * .6, 2.25, -.46), (q * .6, 2.25, .46), .09); beam(s, (q * 1.4, .15, 0), (q * .66, 1.75, 0), .09)
    pegs(s, [(q * .62, H - .12, 0), (q * .74, 1.2, .9), (q * .74, 1.2, -.9)], .045)
for z in (-1.55, 0, 1.55): s.box(0, .1, z, 1.62 if z else 2.9, .16, .18, OAKD, WOOD)
s.rod((-.64, H, 0), (.64, H, 0), .075, STRAP, METAL, n=10)
# Cocked: the long arm hauled down behind, the weight up in front, the sling laid in its trough.
Q = radians(50); L_ = lambda k, d=0: (0, H - sin(Q) * k + cos(Q) * d, -cos(Q) * k - sin(Q) * d); PIN = L_(-1.12)
a = start(s); s.loft([L_(-1.25), L_(0), L_(2.0), L_(3.95)], [(.17, .19), (.16, .18), (.1, .11), (.05, .05)], '8a6338', WOOD, 8); [s.loft([L_(k - .05), L_(k + .05)], [r, r], 'b79a63', CLOTH, 8) for k, r in ((.45, .185), (1.2, .155), (2.1, .115), (3.0, .09))]
for q in (-1, 1): s.rod(L_(3.92), (q * .09, .3, -.95), .013, 'b79a63', PLAIN)
s.loft([(0, .34, -1.0), (0, .26, -.86), (0, .3, -.7)], [(.1, .04), (.15, .06), (.08, .04)], '6a4a2e', HIDE_, 8); ell(s, 0, .4, -.86, .14, .13, .14, '8d8d86', STONE, 9, 6); bind(s, a, LEVER, (1, 2.35), (0, H, 0))
a = start(s); y = PIN[1]; z = PIN[2]; s.rod((-.42, y, z), (.42, y, z), .05, STRAP, METAL, n=8); [beam(s, (q * .36, y, z), (q * .42, y - .75, z), .06, c=STRAP) for q in (-1, 1)]; smooth_box(s, 0, y - 1.55, z, 1.05, .85, .85, '6a4a2e', WOOD, .05); [s.box(0, y - 1.55 + e, z, 1.09, .07, .89, STRAP, METAL) for e in (.1, .66)]; [ell(s, u, y - .7, z + v, .17, .12, .16, '8d8d86', STONE, 7, 5) for u, v in ((-.3, .15), (.05, -.12), (.32, .14), (-.05, .25), (-.32, -.2), (.3, -.22))]; bind(s, a, LEVER, (1, 2.35), (0, H, 0), 1, PIN)
s.box(0, .14, -.6, .34, .1, 1.5, OAKD, WOOD)
with s.push(0, .55, -1.1, 0, 1, 0, pi / 2): s.lathe(0, 0, 0, [(.13, -.7), (.13, .7)], OAKD, WOOD, 12)
[ell(s, x, y, z, .16, .15, .16, c, STONE, 9, 6) for x, y, z, c in ((1.6, .15, -1.2, '8d8d86'), (1.9, .15, -1.05, '9a968c'), (1.72, .4, -1.12, '85857e'))]

s = engine(new("Cannon"), .4); carriage(s, .56, 1.06); BR = '9a7038'
for q in (-1, 1): s.loft([(q * .17, .74, .32), (q * .18, .72, -.1), (q * .19, .5, -.75), (q * .16, .2, -1.55), (q * .13, .1, -1.85)], [(.05, .15), (.05, .16), (.05, .13), (.05, .1), (.05, .07)], OAKD, WOOD, 6, fine=2, up=(0, 1, 0)); [s.box(q * .2, y, z, .1, .06, .1, STRAP, METAL) for y, z in ((.8, .2), (.45, -.8))]
for y, z in ((.56, -.55), (.24, -1.35)): s.box(0, y, z, .34, .1, .12, OAKD, WOOD)
barrel(s, (0, .86, -.62), (0, 1.08, 1.22), .19, .115, BR, bands=4, kick=.22, n=16); a = start(s); s.blob(0, .845, -.76, .075, BR, METAL, 1, 8); s.loft([(0, 1.06, 1.12), (0, 1.075, 1.24)], [.13, .165], BR, METAL, 16); s.rod((-.3, .92, .05), (.3, .92, .05), .06, BR, METAL, n=10); [s.loft([(q * .06, 1.08, -.05), (q * .06, 1.17, 0), (q * .06, 1.1, .12)], [.018] * 3, BR, METAL, 5, fine=2) for q in (-1, 1)]; s.loft([(0, 1.0768, 1.238), (0, 1.0775, 1.246)], [.085, .085], '0c0c0d', PLAIN, 14); bind(s, a, RECOIL, (0, 0), (0, .026, .22))
for i in range(a, len(s.v)): s.bone[i] = (0, .026, .22, *s.bone[i][3:])
s.rod((.42, .5, -1.5), (.42, .62, .4), .02, '8a6338', WOOD, n=6); s.loft([(.42, .62, .4), (.42, .635, .62)], [.06, .06], 'd8cdb0', FUR, 8); [ell(s, x, y, z, .095, .095, .095, '2f3133', METAL, 8, 6) for x, y, z in ((.95, .09, -.6), (1.14, .09, -.6), (1.04, .09, -.44), (1.05, .24, -.55))]

s = engine(new("Howitzer"), .3); c = '5f6a45'; [tyre(s, q * .72, .48, 0, .48, .24, c) for q in (-1, 1)]; s.rod((-.7, .48, 0), (.7, .48, 0), .07, '3a4030', METAL, n=8)
for q in (-1, 1):
    s.loft([(q * .2, .5, -.05), (q * .42, .32, -1.1), (q * .72, .1, -2.3)], [(.07, .1), (.07, .09), (.06, .06)], c, METAL, 6); s.loft([(q * .72, .22, -2.25), (q * .74, -.02, -2.45)], [(.16, .03), (.14, .02)], '3a4030', METAL, 5)
    s.sheet([(q * .16, .42, .28), (q * .92, .42, .1), (q * .92, 1.22, .04), (q * .7, 1.42, .06), (q * .16, 1.42, .22)], [(0, 1, 2, 3, 4)], c, METAL, (0, 0, 1)); s.sheet([(q * .16, .42, .25), (q * .92, .42, .07), (q * .92, 1.22, .01), (q * .7, 1.42, .03), (q * .16, 1.42, .19)], [(0, 1, 2, 3, 4)], mix(c, '000000', .25), METAL, (0, 0, -1)); pegs(s, [(q * x, y, .24 - x * .2) for x in (.3, .6, .86) for y in (.52, 1.12)], .02)
smooth_box(s, 0, .55, -.1, .34, .3, .6, c); smooth_box(s, 0, .84, -.5, .24, .26, .42, mix(c, '000000', .2)); barrel(s, (0, .98, -.5), (0, 1.5, 2.35), .125, .075, mix(c, '000000', .1), brake=1, kick=.42); s.loft([(0, .86, -.25), (0, 1.06, .85)], [(.09, .06)] * 2, mix(c, '000000', .15), METAL, 8); s.loft([(0, 1.1, -.4), (0, 1.27, .7)], [(.07, .05)] * 2, c, METAL, 8)
with s.push(-.3, .95, -.25, 0, 1, 0, pi / 2): s.lathe(0, 0, 0, [(.13, -.015), (.15, 0), (.13, .015)], '2b2f28', METAL, 14)
for i in range(3): s.loft([(1.05 + i * .17, .02, -1.2), (1.05 + i * .17, .36, -1.2), (1.05 + i * .17, .5, -1.2)], [.065, .065, .012], 'b08a3a', METAL, 9)

def stowage(s, x, y, z, w=.5, c='6a6248'): s.loft([(x - w / 2, y + .09, z), (x + w / 2, y + .09, z)], [.1, .1], c, CLOTH, 9); [s.loft([(x + q * w * .28 - .02, y + .09, z), (x + q * w * .28 + .02, y + .09, z)], [.108, .108], LEATHER, HIDE_, 9) for q in (-1, 1)]
s = engine(new("Tank"), .12); c = '66704a'; d = mix(c, '000000', .22); tracks(s, 1.08, 4.7, .98, c, n=6)
# The hull: a sloped nose, a raised deck over the engine, guards over the tracks.
s.add([(q * w, y, z) for z, y0, y1, w0, w1 in ((-2.35, .5, 1.0, .84, 1.0), (-2.2, .42, 1.12, .84, 1.0), (1.35, .42, 1.12, .84, 1.0), (2.45, .72, .8, .84, .86)) for q, y, w in ((-1, y0, w0), (1, y0, w0), (1, y1, w1), (-1, y1, w1))], [(i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k) for i in range(3) for k in range(4)] + [(0, 1, 2, 3), (12, 13, 14, 15)], c, METAL)
s.box(0, 1.12, -1.55, 1.7, .06, 1.2, d, METAL, top=.95); [s.box(-.55 + i * .275, 1.18, -1.55, .16, .015, .95, '23261d', METAL) for i in range(5)]; ell(s, .55, .98, 1.78, .12, .12, .12, d, METAL, 9, 6); s.rod((.55, .98, 1.8), (.55, .99, 2.12), .025, '2b2f28', METAL, n=7); smooth_box(s, -.42, 1.02, 1.42, .42, .16, .3, c); s.box(-.42, 1.09, 1.575, .3, .05, .02, '12161a', GLASS); [s.lathe(q * .72, .98, 2.0, [(.07, -.06), (.08, .04), (.001, .05)], '3a3f30', METAL, 9) for q in (-1, 1)]
[s.rod((q * .7, .62, 2.35), (q * .7, .62, 2.55), .04, d, METAL) for q in (-1, 1)]; [s.box(q * 1.08, 1.03, z, .44, .16, .6, mix(c, '000000', .1 * (z > 0)), METAL, top=.95) for q, z in ((1, -1.2), (-1, -.4))]; s.rod((-1.28, 1.08, -1.6), (-1.28, 1.08, .2), .025, WOODC, WOOD); s.box(-1.28, 1.05, .28, .16, .05, .24, '3a3f30', METAL)
[s.loft([(q * .55, .85, -2.4), (q * .55, .9, -2.62)], [.07, .06], '3a3029', METAL, 9) for q in (-1, 1)]
T_ = (0, 1.12, -.15); a = start(s); s.loft([(0, 1.12, -.15), (0, 1.2, -.15), (0, 1.42, -.17), (0, 1.62, -.22), (0, 1.7, -.25)], [(.78, .92), (.86, 1.02), (.8, .94), (.58, .68), (.3, .36)], c, METAL, 20, fine=2, up=(0, 0, 1)); s.box(0, 1.24, -1.28, .9, .3, .36, d, METAL, top=.9); stowage(s, 0, 1.52, -1.28, .85); s.lathe(-.3, 1.62, -.3, [(.25, 0), (.25, .13), (.21, .16), (.001, .17)], d, METAL, 14); [s.box(-.3 + .235 * sin(t), 1.66, -.3 + .235 * cos(t), .1, .05, .03, '12161a', GLASS, yaw=t) for t in [tau * i / 6 for i in range(6)]]
s.lathe(.32, 1.66, -.1, [(.19, 0), (.19, .05), (.001, .06)], d, METAL, 12); s.rod((.32, 1.72, -.1), (.32, 1.92, -.1), .02, '2b2f28', METAL); s.loft([(.32, 1.93, -.35), (.32, 1.93, .25)], [.035, .03], '2b2f28', METAL, 7); s.rod((.32, 1.94, .2), (.32, 1.95, .75), .016, '2b2f28', METAL); s.rod((-.6, 1.5, -.75), (-.68, 3.0, -1.0), .012, '23261d', METAL); smooth_box(s, 0, 1.2, .72, .62, .4, .34, d, r=.09); bind(s, a, TURRET, (0, 0), T_, 0, T_)
barrel(s, (0, 1.42, .8), (0, 1.48, 3.05), .1, .062, d, brake=1, kick=.4, turret=T_)

s = engine(new("Battle tank"), .1); c = '9a8c68'; d = mix(c, '2a2416', .3); tracks(s, 1.3, 5.9, 1.0, c, n=7, skirt=True, wide=.52)
s.add([(q * w, y, z) for z, y0, y1, w0, w1 in ((-2.95, .55, 1.12, 1.0, 1.52), (-2.8, .45, 1.2, 1.0, 1.52), (1.2, .45, 1.2, 1.0, 1.52), (2.95, .74, .9, 1.0, 1.5)) for q, y, w in ((-1, y0, w0), (1, y0, w0), (1, y1, w1), (-1, y1, w1))], [(i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k) for i in range(3) for k in range(4)] + [(0, 1, 2, 3), (12, 13, 14, 15)], c, METAL)
s.box(0, 1.2, -2.0, 2.3, .07, 1.5, d, METAL, top=.96); [s.box(q * .55, 1.27, -2.0, .8, .015, 1.2, '2a281f', METAL) for q in (-1, 1)]; [s.box(q * .55, 1.285, -2.5 + i * .2, .78, .012, .05, d, METAL) for q in (-1, 1) for i in range(6)]; s.box(0, 1.13, 1.35, .5, .1, .4, d, METAL, top=.8); s.box(0, 1.17, 1.56, .34, .05, .02, '12161a', GLASS); [s.box(q * 1.2, .9, 2.62, .22, .1, .1, '3a3a32', METAL) for q in (-1, 1)]; [s.box(q * 1.1, .72, -2.98, .3, .16, .04, 'a8322a', GLASS) for q in (-1, 1)]
T_ = (0, 1.2, -.2); a = start(s); V = [(-1.25, 1.24, -1.7), (1.25, 1.24, -1.7), (1.45, 1.24, .2), (.62, 1.24, 1.25), (-.62, 1.24, 1.25), (-1.45, 1.24, .2), (-1.1, 1.86, -1.6), (1.1, 1.86, -1.6), (1.18, 1.86, .1), (.5, 1.76, 1.0), (-.5, 1.76, 1.0), (-1.18, 1.86, .1)]
s.add(V, [(i, (i + 1) % 6, (i + 1) % 6 + 6, i + 6) for i in range(6)] + [(0, 1, 2, 3, 4, 5), (6, 7, 8, 9, 10, 11)], c, METAL); s.lathe(0, 1.18, -.2, [(1.15, 0), (1.15, .08)], '2a281f', METAL, 24); s.box(0, 1.3, -1.95, 2.2, .42, .44, d, METAL, top=.96); [stowage(s, x, 1.7, -1.95, .62, k) for x, k in ((-.7, '7a6f4e'), (0, '6a6248'), (.7, '857850'))]
s.lathe(-.42, 1.84, -.5, [(.29, 0), (.29, .12), (.24, .16), (.001, .17)], d, METAL, 14); s.lathe(.45, 1.84, -.6, [(.24, 0), (.24, .06), (.001, .08)], d, METAL, 14); smooth_box(s, .52, 1.84, .1, .36, .32, .36, c); s.box(.52, 1.92, .285, .24, .16, .02, '2a4a5a', GLASS); s.rod((-.42, 2.0, -.5), (-.42, 2.16, -.5), .03, '2b2b26', METAL); s.loft([(-.42, 2.2, -.8), (-.42, 2.2, -.15)], [(.05, .06), (.045, .05)], '2b2b26', METAL, 7); s.rod((-.42, 2.21, -.2), (-.42, 2.22, .5), .02, '2b2b26', METAL); [s.rod((q * .95, 1.85, -1.5), (q * 1.02, 3.3, -1.7), .012, '2a281f', METAL) for q in (-1, 1)]
[s.rod((q * 1.2 + q * .1 * (i // 3), 1.5 + .1 * (i % 3), .15), (q * 1.38 + q * .1 * (i // 3), 1.6 + .1 * (i % 3), .36), .035, '3a3a32', METAL, n=7) for q in (-1, 1) for i in range(3)]; smooth_box(s, 0, 1.34, 1.1, .8, .38, .4, d, r=.08); bind(s, a, TURRET, (0, 0), T_, 0, T_)
barrel(s, (0, 1.54, 1.2), (0, 1.6, 4.5), .11, .08, d, kick=.45, turret=T_); a = start(s); s.loft([(0, 1.575, 2.9), (0, 1.58, 3.25)], [.125, .125], d, METAL, 12); bind(s, a, RECOIL, (0, 1), (0, 0, .45), 0, T_)
for i in range(a, len(s.v)): s.bone[i] = (0, .01, .45, *s.bone[i][3:])

s = engine(new("Rocket truck"), .1); c = '666f48'; d = mix(c, '000000', .3)
for q in (-1, 1): s.box(q * .42, .68, -.2, .12, .18, 5.0, '2e3126', METAL); [tyre(s, q * .82, .48, z, .48, .34, c) for z in (-1.75, -.7, 1.7)]; s.loft([(q * .82, .92, 1.1), (q * .82, 1.08, 1.4), (q * .82, 1.1, 2.0), (q * .82, .9, 2.3)], [(.2, .03)] * 4, c, METAL, 6, fine=2); s.loft([(q * .82, .95, -2.3), (q * .82, 1.02, -1.8), (q * .82, 1.02, -.6), (q * .82, .95, -.1)], [(.2, .025)] * 4, d, METAL, 6)
s.add([(q * x, y, z) for x, y, z in ((.78, .85, .6), (.78, .85, 1.6), (.78, 1.5, 1.62), (.72, 2.05, 1.35), (.72, 2.05, .62)) for q in (-1, 1)], [(0, 2, 4, 6, 8), (1, 3, 5, 7, 9), (0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 9, 8), (8, 9, 1, 0)], c, METAL)
smooth_box(s, 0, .85, 2.02, 1.12, .52, .92, c, r=.08, top=.95); [s.box(q * .33, 1.56, 1.51, .56, .38, .03, '1c2c34', GLASS) for q in (-1, 1)]; [s.box(q * .765, 1.5, 1.08, .02, .38, .5, '1c2c34', GLASS) for q in (-1, 1)]; [s.box(-.36 + i * .144, .95, 2.485, .06, .32, .02, '1d1f18', METAL) for i in range(6)]; [ell(s, q * .72, 1.06, 2.42, .09, .09, .05, 'e8e2c8', GLASS, 9, 5) for q in (-1, 1)]; s.box(0, .66, 2.56, 1.8, .16, .12, d, METAL); s.box(0, .86, -1.2, 1.6, .1, 2.6, d, METAL); s.cyl(0, .95, -1.35, .5, .16, d, METAL, 14)
for q in (-1, 1): beam(s, (q * .42, 1.05, -1.6), (q * .42, 1.45, -1.1), .09, c=d); s.rod((q * .3, 1.0, -.7), (q * .3, 1.75, -.15), .05, '8a8f88', METAL, n=8)
with s.push(0, 1.6, -1.05, 0, 1, -.42):
    s.box(0, -.12, 0, 1.36, .08, 2.7, d, METAL)
    for r in range(3):
        for i in range(4):
            x, y = -.51 + .34 * i, .1 + .32 * r; s.loft([(x, y, -1.4), (x, y, 1.4)], [.15, .15], c if (r + i) % 2 else mix(c, '000000', .08), METAL, 11); s.loft([(x, y, 1.392), (x, y, 1.41)], [.118, .118], '121310', PLAIN, 10); s.loft([(x, y, 1.33), (x, y, 1.4), (x, y, 1.47)], [.09, .075, .01], 'b4432f', METAL, 9)
    for z in (-1.0, 0, 1.0): s.box(0, -.08, z, 1.42, 1.0, .07, d, METAL)
s = engine(new("Missile"), 0.); smooth_box(s, 0, .02, 0, 2.3, .26, 2.3, '6a6e6c', STONE, .06); s.lathe(0, .28, 0, [(.75, 0), (.62, .16), (.5, .16)], '3e4448', METAL, 18); w = 'e6e8e4'
s.lathe(0, .5, 0, [(.26, -.2), (.34, -.08), (.3, 0), (.46, .02), (.46, 1.7), (.47, 1.72), (.47, 1.86), (.42, 1.9), (.42, 3.5), (.43, 3.52), (.43, 3.62), (.39, 3.66), (.38, 4.1), (.31, 4.6), (.2, 4.98), (.08, 5.2), (.001, 5.26)], w, METAL, 22); [s.lathe(0, .5 + y, 0, [(r, 0), (r, h)], k, METAL, 22) for y, r, h, k in ((.35, .463, .3, 'b8362a'), (1.72, .474, .14, '2a2d30'), (3.52, .434, .1, '2a2d30'), (3.0, .423, .22, 'b8362a'))]
for i in range(4):
    with s.push(0, .5, 0, i * pi / 2 + .785): s.add([(x, y, z) for z in (-.022, .022) for x, y in ((.44, .02), (.84, -.12), (.84, .34), (.44, .9))], [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6)], 'b8362a' if i % 2 else 'c8cccc', METAL)
for q in (-1, 1):
    for k in (-1, 1): s.rod((1.3 + q * .22, .2, k * .22), (1.3 + q * .22, 5.2, k * .22), .035, 'a5483a', METAL)
for i in range(9): y = .3 + i * .55; [s.rod((1.3 + a_ * .22, y, b_ * .22), (1.3 + c_ * .22, y + .55 * e, d_ * .22), .02, 'a5483a', METAL, n=4) for a_, b_, c_, d_, e in ((-1, -1, 1, -1, 1), (1, 1, -1, 1, 1), (-1, -1, -1, 1, 0), (1, -1, 1, 1, 0), (-1, 1, 1, 1, 0), (-1, -1, 1, -1, 0))]
for y in (1.8, 3.9): beam(s, (1.1, y, 0), (.45, y, 0), .1, c='a5483a')
s.loft([(1.1, 3.0, .1), (.8, 2.7, .15), (.45, 2.9, .1)], [.03] * 3, '1f2022', METAL, 6, fine=3)

# The armoured walker: jointed legs, a cockpit, a gun on either arm.
def walker_leg(s, q, hip, knee, ankle, r, c, d, phase, stride=.34, foot=.3):
    a = start(s); s.loft([hip, tuple((i + j) / 2 for i, j in zip(hip, knee)), knee], [(r * .8, r), (r * 1.05, r * 1.25), (r * .7, r * .8)], c, METAL, 9); ell(s, *knee, r * .85, r * .85, r * .85, d, METAL, 9, 6); s.loft([knee, tuple(i * .6 + j * .4 for i, j in zip(knee, ankle)), ankle], [(r * .6, r * .65), (r * .85, r * 1.0), (r * .45, r * .5)], c, METAL, 9); s.rod((hip[0] + q * r * .9, hip[1] - .1, hip[2] - r), (knee[0] + q * r * .6, knee[1], knee[2] - r * .8), r * .2, 'b4bcc0', METAL, n=6); ell(s, *ankle, r * .6, r * .55, r * .6, d, METAL, 8, 5)
    s.loft([(ankle[0], .1, ankle[2] - foot * .7), (ankle[0], .12, ankle[2]), (ankle[0], .08, ankle[2] + foot), (ankle[0], .05, ankle[2] + foot * 1.4)], [(foot * .4, .1), (foot * .55, .13), (foot * .62, .08), (foot * .5, .05)], d, METAL, 8); leg(s, a, hip, knee, ankle, phase, stride)
s = engine(new("Mech"), BEAST); c = '87929a'; d = '3b444c'
for q in (-1, 1): walker_leg(s, q, (q * .36, 1.52, 0), (q * .43, .92, .2), (q * .43, .2, -.06), .17, c, d, 0 if q < 0 else pi)
smooth_box(s, 0, 1.36, 0, .98, .32, .6, d, r=.1); s.loft([(0, 1.62, -.02), (0, 1.9, .04), (0, 2.25, .05), (0, 2.5, -.02), (0, 2.58, -.06)], [(.4, .3), (.6, .46), (.66, .5), (.5, .4), (.26, .22)], c, METAL, 8, smooth=False, up=(.38, 0, 1)); s.loft([(-.3, 2.2, .42), (0, 2.22, .54), (.3, 2.2, .42)], [(.03, .1)] * 3, '6fe0ff', GLOW, 7, fine=2); s.loft([(-.34, 2.36, .36), (0, 2.4, .5), (.34, 2.36, .36)], [(.05, .05)] * 3, d, METAL, 6, fine=2); [s.box(q * .2, 1.86, .47, .14, .1, .05, d, METAL) for q in (-1, 1)]; smooth_box(s, 0, 1.75, -.55, .7, .6, .28, d, r=.07); [s.loft([(q * .2, 2.3, -.55), (q * .2, 2.62, -.62)], [.07, .06], '23282c', METAL, 9) for q in (-1, 1)]; s.rod((.4, 2.4, -.3), (.48, 3.2, -.45), .012, '22272b', METAL)
for q in (-1, 1): smooth_box(s, q * .8, 2.02, -.02, .42, .5, .56, c, r=.12, top=.86); s.loft([(q * .82, 2.2, 0), (q * .9, 1.82, -.02), (q * .86, 1.62, .25)], [.12, .11, .12], d, METAL, 9, fine=2); smooth_box(s, q * .86, 1.48, .42, .27, .28, .62, c, r=.05); s.loft([(q * .84, 2.52, -.04), (q * .9, 2.44, .2)], [(.12, .02)] * 2, 'd9b04a', METAL, 5)
a = start(s); [s.rod((-.86 + .045 * cos(t), 1.62 + .045 * sin(t), .7), (-.86 + .045 * cos(t), 1.62 + .045 * sin(t), 1.35), .02, '22272b', METAL, n=6) for t in (0, 1.05, 2.1, 3.14, 4.2, 5.24)]; s.loft([(-.86, 1.62, 1.12), (-.86, 1.62, 1.17)], [.075, .075], d, METAL, 10); bind(s, a, ROTOR, (1, 5.), (-.86, 1.62, .7)); [s.loft([(.86 + (i % 2 - .5) * .13, 1.56 + .13 * (i // 2), .7), (.86 + (i % 2 - .5) * .13, 1.56 + .13 * (i // 2), .76), (.86 + (i % 2 - .5) * .13, 1.56 + .13 * (i // 2), .84)], [.05, .05, .01], 'b8362a', METAL, 8) for i in range(4)]

# Ships: bow towards +z, waterline at zero.
def prow(s, pts, radii, c, n=8, code=WOOD): s.loft(pts, radii, c, code, n, fine=3)
def shields(s, n, z0, dz, w, y, r=.29, cols=('b5432f', 'd9b04a', '37506e'), W=None):
    for i in range(n):
        for q in (-1, 1):
            z = z0 + i * dz; x = w * (1 - max(0, abs(z) / 4.2 - .2) ** 2.2 * .55); c = cols[i % len(cols)]
            with s.push(q * (x + .04), y + .02 * z * z * .5 * (abs(z) > 1), z, q * pi / 2, 1, pi / 2): s.lathe(0, 0, 0, [(r, -.01), (r, .02), (r * .8, .05)], mix(c, '000000', .35), HIDE_, 14); s.lathe(0, 0, 0, [(r * .92, .035), (r * .5, .075), (.001, .09)], c, HIDE_, 14); s.lathe(0, .07, 0, [(r * .28, 0), (r * .2, .05), (.001, .07)], 'a8afb2', METAL, 9)
def rowers(s, n, L, W, y, coats, z=0, step=2):
    for i in range(0, n - 1, step):
        for q in (-1, 1): man(s, coats[(i // step + (q > 0)) % len(coats)], '5a4632', y=y, x=q * W * .24, z=z - L / 2 + L * i / max(1, n - 1) + .12, seat=True, skin=i + (q > 0), hat='hair', right=(-.02, -.2, .34), left=(.02, -.2, .34))
CREWED.extend(('Galley', 'Longship', 'Trireme', 'Galleon', 'Sangara', 'Jong', 'Caravel', 'Watergeus', 'Ship of the line', 'Canoe'))

s = new("Galley"); P = hull(s, 8, 1.7, .8, '8a5a34', trim='c08c3c', bow=.7, stern=1); oars(s, 9, 5.0, 1.7, .72, z=-.1); rowers(s, 9, 5.0, 1.7, .52, ['b5432f', 'd8c39a', '8a6a48'], z=-.1)
prow(s, [(0, .75, 3.9), (0, 1.5, 4.25), (0, 2.1, 4.1), (0, 2.25, 3.75)], [(.09, .14), (.08, .13), (.07, .1), (.03, .04)], 'c08c3c'); prow(s, [(0, 1.0, -3.9), (0, 1.9, -4.35), (0, 2.6, -4.0), (0, 2.75, -3.45)], [(.1, .15), (.1, .14), (.08, .16), (.03, .05)], 'c08c3c'); s.loft([(0, .12, 3.7), (0, .08, 4.5), (0, .06, 5.05)], [(.17, .14), (.14, .12), (.05, .05)], BRONZE, METAL, 9); [s.loft([(q * .06, .1, 4.4), (q * .17, .1, 4.85)], [(.03, .05), (.01, .02)], BRONZE, METAL, 5) for q in (-1, 1)]
for q in (-1, 1): ell(s, q * .3, .62, 3.55, .02, .1, .15, 'f2ead2', PLAIN, 10, 5); ell(s, q * .325, .62, 3.56, .015, .055, .06, '1d1510', PLAIN, 8, 4); s.rod((q * .75, .9, -3.3), (q * 1.05, -.5, -3.75), .035, WOODC, WOOD, n=6); s.loft([(q * 1.0, -.1, -3.65), (q * 1.08, -.6, -3.8)], [(.03, .12), (.03, .14)], WOODC, WOOD, 6)
mast(s, .4, .6, 4.35, W=1.5, r=.085, flag='b5432f'); sail(s, 0, 1.75, .52, 3.3, 2.2, 'e6d8b6', stripe='b5432f'); s.box(0, 1.15, -3.15, 1.0, .08, 1.0, OAKD, WOOD); man(s, 'e6dcc4', y=1.2, x=.1, z=-3.1, hat='hair')

s = new("Longship"); P = hull(s, 8.4, 1.6, .7, '6a4426', trim='caa24a', bow=1.5, stern=1.5); oars(s, 9, 5.0, 1.6, .66); rowers(s, 9, 5.0, 1.6, .44, ['7a3a2c', '4f6a78', '8a7a4a']); shields(s, 8, -2.4, .69, .8, .82)
prow(s, [(0, 1.1, 3.85), (0, 2.0, 4.35), (0, 2.75, 4.3), (0, 2.95, 4.0), (0, 3.02, 4.25), (0, 2.92, 4.75), (0, 2.8, 5.0)], [(.1, .16), (.09, .14), (.085, .11), (.09, .11), (.1, .13), (.075, .085), (.03, .035)], 'b98a3a', 9); [s.dot(q * .085, 3.02, 4.38, .032, '1b1410') for q in (-1, 1)]; [s.loft([(q * .04, 3.12, 4.15), (q * .12, 3.4, 3.9)], [.035, .006], 'b98a3a', WOOD, 5) for q in (-1, 1)]; [s.loft([(0, 2.1 + i * .2, 4.22 - i * .01), (0, 2.18 + i * .2, 4.02 - i * .01)], [(.02, .07), (.004, .01)], '8e2c2a', WOOD, 5) for i in range(5)]
prow(s, [(0, 1.1, -3.85), (0, 2.0, -4.4), (0, 2.8, -4.35), (0, 3.1, -3.95), (0, 2.85, -3.75), (0, 2.7, -3.95)], [(.1, .16), (.08, .13), (.07, .1), (.055, .07), (.04, .05), (.015, .02)], 'b98a3a')
mast(s, 0, .5, 4.3, W=1.4, r=.085, flag='c9a24a'); sail(s, 0, 1.55, .12, 3.6, 2.45, 'e8e0cc', stripe='9a2c28', belly=.45); s.rod((.8, 1.0, -3.0), (.95, -.55, -3.35), .035, WOODC, WOOD, n=6); s.loft([(.93, -.05, -3.25), (.96, -.65, -3.4)], [(.03, .13), (.03, .16)], WOODC, WOOD, 6); man(s, '4f3a5a', y=.75, x=.25, z=-3.0, hat='hair', hatc='b06a34', right=(.1, -.3, .1))

s = new("Canoe")
for q in (-.85, .85):
    with s.push(q): hull(s, 6.6, .56, .48, '6b4426', bow=1.1, stern=1.1, trim='caa56a'); prow(s, [(0, .7, 3.15), (0, 1.2, 3.5), (0, 1.55, 3.4)], [(.05, .1), (.045, .09), (.02, .03)], '4a2a18'); prow(s, [(0, .7, -3.15), (0, 1.35, -3.5), (0, 1.8, -3.3)], [(.05, .1), (.045, .09), (.02, .03)], '4a2a18')
[s.loft([(-1.0, .62, z), (0, .72, z), (1.0, .62, z)], [.045] * 3, 'a87e48', WOOD, 6, fine=2) for z in (-1.7, -.6, .5, 1.6)]; [s.box(-.5 + i * .2, .7, -.05, .17, .04, 2.5, mix('b8925c', '000000', .06 * (i % 2)), WOOD) for i in range(6)]
s.loft([(-.45, .74, -.9), (-.45, 1.1, -.9), (0, 1.32, -.9), (.45, 1.1, -.9), (.45, .74, -.9)], [(.4, .02)] * 5, 'c2a468', THATCH, 6, up=(0, 0, 1)) ; s.loft([(0, .7, .6), (0, 2.6, .5), (0, 4.1, .25)], [.06, .055, .03], WOODC, WOOD, 7)
V = []; A = []
for r in range(7):
    for k in range(7): t, u = r / 6, k / 6; p = np.array((0, .85 + 3.2 * t, .55 - .3 * t)); e = np.array((0, 1.15 + 3.3 * t + .1 * sin(pi * t), .5 - 2.1 * (t * (1.32 - t)) ** .62)); w = p * (1 - u) + e * u; am = sin(pi * t) * sin(pi * min(1, .15 + .85 * u)); V.append((w[0] + .3 * am, w[1], w[2])); A.append(am)
cloth(s, V, 7, 7, 'd0ad6c', (.3, 0, 0), A, THATCH); s.loft([V[k * 7 + 6] for k in range(7)], [.028] * 7, WOODC, WOOD, 5); pennant(s, (0, 4.15, .2), .8, .1, 'b5432f')
for x, z, c in ((-.85, -1.6, 'b5432f'), (-.85, .9, 'd9a632'), (.85, -.4, 'b5432f'), (.85, 1.8, '8a6a48')): man(s, c, SKIN[1], y=.28, x=x, z=z, seat=True, skin=1, sleeve=SKIN[1], hat='hair', hatc='17110e', right=(-.1, -.05, .3), left=(-.05, -.3, .3)); q = 1 if x > 0 else -1; a = start(s); s.rod((q * 1.12, 1.35, z + .1), (q * 1.35, .1, z + .25), .02, 'b8925c', WOOD, n=5); s.loft([(q * 1.34, .2, z + .24), (q * 1.4, -.2, z + .28), (q * 1.42, -.32, z + .29)], [(.02, .05), (.015, .1), (.01, .03)], 'b8925c', WOOD, 6); bind(s, a, OAR, (q, .1), (q * 1.12, 1.35, z + .1))
man(s, 'd9a632', SKIN[1], y=.74, x=.1, z=-.1, skin=1, sleeve=SKIN[1], hat='feather', hatc='b5432f')

def ports(s, n, z0, dz, L, W, y, c='1d1613', lid='7a2f28', gun_=True, flat=False):
    for i in range(n):
        for q in (-1, 1):
            z = z0 + i * dz; g = 2 * z / L + .15; x = W / 2 * (1 - abs(g) ** 2.4 * (.86 if g > -.14 else .32)) * .97 if not flat else W / 2; s.box(q * x, y, z, .07, .24, .26, c); s.loft([(q * (x + .02), y + .26, z), (q * (x + .16), y + .34, z)], [(.14, .015)] * 2, lid, WOOD, 4, smooth=False, up=(0, 1, .01))
            if gun_: a = start(s); s.loft([(q * (x - .05), y + .11, z), (q * (x + .2), y + .12, z), (q * (x + .24), y + .12, z)], [.055, .045, .055], '2a2c2e', METAL, 8); bind(s, a, RECOIL, (0, 0), (q * .2, 0, 0))
def gallery(s, w, y, z, c, trim, rows=2):
    for r in range(rows):
        s.box(0, y + r * .5, z, w * (1 - .06 * r), .42, .1, mix(c, '000000', .15), WOOD); s.loft([(-w * .5, y + r * .5 + .46, z - .04), (w * .5, y + r * .5 + .46, z - .04)], [.04, .04], trim, METAL, 6)
        for i in range(5): s.box((-.4 + .2 * i) * w * (1 - .06 * r), y + .08 + r * .5, z - .06, w * .13, .28, .04, 'ffd98a', GLOW)
    for q in (-1, 1): s.lathe(q * w * .42, y + rows * .5 + .1, z, [(.05, 0), (.09, .06), (.09, .2), (.02, .28)], 'ffd27a', GLOW, 8)
def ship_of_sail(s, masts_, W, base, sails=2, c='eee4cc', flag='b5202a', spread=1.45, belly=.5):
    for z, h in masts_:
        mast(s, z, base, h + .9, W=W * .86, r=.1, top=base + (h - base) * .56, flag=flag); lo = base + .85; H = h - lo; f = [.56, .4] if sails == 2 else [.42, .32, .22]; y = lo
        for i in range(sails): w = W * spread * (1 - .2 * i); sail(s, 0, y, z + .16, w, H * f[i], c, belly * (1 - .2 * i)); y += H * f[i] + .1
def jibs(s, z0, y0, z1, y1, base, c='eee4cc', n=2):
    for j in range(n):
        k = 1 - .3 * j; a = np.array((0, y0 - .05, z0 - .75 * j)); b = np.array((0, y1 * k + base * (1 - k), z1 + .15)); d = np.array((0, base + .55, z1 + .35)); V = []; A = []
        for r in range(6):
            for i in range(5): t, u = r / 5, i / 4; p = a * (1 - t) + b * t; q = d * (1 - t) + b * t; w = p * (1 - u) + q * u; am = sin(pi * u) * (1 - t) ** .6 * min(1, 4 * t + .2); V.append((w[0] + .28 * am, w[1], w[2])); A.append(am)
        cloth(s, V, 6, 5, c, (.28, 0, 0), A); s.rod(tuple(a), tuple(b), .01, '2f261d', PLAIN, n=3)
s = new("Galleon"); hull(s, 9.5, 2.5, 1.45, '7a4f2e', trim='caa24a', bow=.5, stern=1.2); s.box(0, 1.75, -3.85, 1.9, .85, 1.75, '7d5230', WOOD, top=.92); s.box(0, 2.6, -3.85, 1.9, .06, 1.85, 'caa24a', WOOD); s.box(0, 1.5, 3.05, 1.5, .55, 1.0, '7d5230', WOOD, top=.94); gallery(s, 1.75, 1.35, -4.78, '7a4f2e', 'caa24a', 2)
[s.rod((q * .92, 2.62, -4.7 + i * .42), (q * .92, 2.9, -4.7 + i * .42), .03, 'caa24a', WOOD) for q in (-1, 1) for i in range(5)]; [s.loft([(q * .92, 2.92, -4.72), (q * .92, 2.92, -3.0)], [.035, .035], 'caa24a', WOOD, 5) for q in (-1, 1)]; ports(s, 7, -2.9, .92, 9.5, 2.5, .72); s.loft([(0, 1.7, 4.4), (0, 2.5, 5.6), (0, 3.0, 6.6)], [.1, .075, .04], '8a6338', WOOD, 7); prow(s, [(0, 1.35, 4.5), (0, 1.7, 5.0), (0, 2.0, 5.2)], [(.14, .2), (.12, .16), (.05, .07)], 'caa24a')
ship_of_sail(s, ((2.5, 5.6), (-.1, 6.8)), 2.5, 1.25, 2); mast(s, -2.9, 1.3, 5.6, W=2.0, r=.08, flag='b5202a'); 
with s.push(0, 0, 0): lateen(s, -2.95, 2.6, 2.9, 2.5, 'eee4cc')
jibs(s, 6.2, 2.85, 2.5, 5.2, 1.2, n=1); pennant(s, (0, 3.7, -4.75), 1.1, .62, 'c9a24a', '2f5a4a'); s.rod((0, 2.6, -4.7), (0, 4.1, -4.85), .03, WOODC, WOOD); [man(s, c, y=y, x=x, z=z, hat='tricorn' if z < -3 else 'hair', hatc='1f1a18') for c, x, y, z in (('27407a', .3, 2.66, -3.6), ('b8a888', -.5, 1.33, -1.4), ('a8523a', .55, 1.33, 1.2))]

GREY = '7d8a94'
def railing(s, P, y=.3, step=2, c='9aa4aa'):
    for q in (-1, 1): pts = [(q * w * .93, h + y, z) for z, w, h in P[1:-1:step]]; s.loft(pts, [.012] * len(pts), c, METAL, 4); [s.rod((p[0], p[1] - y, p[2]), p, .01, c, METAL, n=3) for p in pts]
def funnel(s, x, y, z, r, h, c, band=None, rake=.12): s.loft([(x, y, z), (x, y + h * .9, z - h * rake), (x, y + h, z - h * rake * 1.1)], [(r, r * 1.45), (r * .92, r * 1.35), (r * .96, r * 1.4)], c, METAL, 14); s.loft([(x, y + h * 1.0, z - h * rake * 1.1), (x, y + h * 1.01, z - h * rake * 1.11)], [(r * .8, r * 1.2)] * 2, '15171a', PLAIN, 14); band and s.loft([(x, y + h * .66, z - h * rake * .73), (x, y + h * .84, z - h * rake * .93)], [(r * .97, r * 1.41), (r * .96, r * 1.4)], band, METAL, 14)
def gun_turret(s, y, z, w, d, h, c, n, L, r, back=1, base=.3):
    T_ = (0, y, z); a = start(s); q = back; s.lathe(0, y - base, z, [(w * .44, 0), (w * .44, base)], mix(c, '000000', .15), METAL, 18)
    f = q * d; V = [(-w * .5, y, z - f * .55), (w * .5, y, z - f * .55), (w * .52, y, z + f * .1), (w * .36, y, z + f * .5), (-w * .36, y, z + f * .5), (-w * .52, y, z + f * .1)]; V += [(v[0] * .9, y + h * (1 if i not in (3, 4) else .62), v[2] - (f * .08 if i in (3, 4) else 0)) for i, v in enumerate(V)]
    s.add(V, [(i, (i + 1) % 6, (i + 1) % 6 + 6, i + 6) for i in range(6)] + [(0, 1, 2, 3, 4, 5), (6, 7, 8, 9, 10, 11)], c, METAL); [s.box(e * w * .3, y + h, z - f * .1, w * .1, h * .18, d * .12, mix(c, '000000', .2), METAL) for e in (-1, 1)]; bind(s, a, TURRET, (1, 0), T_, 0, T_)
    for i in range(n): x = (i - (n - 1) / 2) * w * .27; barrel(s, (x, y + h * .42, z + f * .36), (x, y + h * .42 + L * .09, z + f * .36 + q * L), r, r * .68, mix(c, '000000', .3), kick=L * .16, turret=T_, n=9); s.loft([(x, y + h * .42, z + f * .38), (x, y + h * .44, z + f * .38 + q * L * .12)], [r * 1.7, r * 1.25], '33383c', HIDE_, 8)
def lattice(s, y0, y1, z, w, c='4d565d', n=4):
    for i in range(n):
        a_, b_ = i / n, (i + 1) / n; q0, q1 = w * (1 - .75 * a_), w * (1 - .75 * b_); y, Y = y0 + (y1 - y0) * a_, y0 + (y1 - y0) * b_
        for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1)): s.rod((u * q0, y, z + v * q0), (u * q1, Y, z + v * q1), .022, c, METAL, n=4); s.rod((u * q0, y, z + v * q0), (-v * q1, Y, z + u * q1), .014, c, METAL, n=3)
def radar(s, x, y, z, w=.9, rate=1.6, c='b8c0c4'):
    a = start(s); s.loft([(x - w / 2, y, z + .08), (x, y, z - .05), (x + w / 2, y, z + .08)], [(.14, .02)] * 3, c, METAL, 6, fine=2, up=(0, 0, 1)); s.rod((x, y - .2, z), (x, y, z), .03, '4d565d', METAL); bind(s, a, ROTOR, (0, rate), (x, y, z))
def boats(s, spots, c='d8d2c0'): [s.loft([(x, y, z - .45), (x, y, z - .2), (x, y, z + .2), (x, y, z + .5)], [(.05, .07), (.13, .11), (.13, .11), (.02, .06)], c, WOOD, 8) for x, y, z in spots]

s = new("Ironclad"); c = '4a5054'; P = hull(s, 9.6, 2.5, .95, c, '8a6f4c', .25, .12, METAL, trim='b23a2c'); railing(s, P)
s.add([(q * w, y, z) for y, k in ((.9, 1), (1.72, .84)) for q, w, z in ((-1, .62, -2.3), (1, .62, -2.3), (1, 1.0, -1.8), (1, 1.0, 1.4), (1, .62, 1.9), (-1, .62, 1.9), (-1, 1.0, 1.4), (-1, 1.0, -1.8)) for w, z in ((w * k, z * (.96 if k < 1 else 1)),)], [(i, (i + 1) % 8, (i + 1) % 8 + 8, i + 8) for i in range(8)] + [tuple(range(8)), tuple(range(8, 16))], mix(c, 'ffffff', .1), METAL)
ports(s, 4, -1.5, .9, 8, 1.88, 1.12, lid='33383c', flat=True); s.lathe(0, 1.7, 1.15, [(.42, 0), (.42, .36), (.36, .42), (.001, .43)], c, METAL, 14); [s.box(.41 * sin(t), 1.9, 1.15 + .41 * cos(t), .12, .06, .04, '12161a', GLASS, yaw=t) for t in (-.8, -.27, .27, .8)]; funnel(s, 0, 1.7, -.35, .3, 1.9, '2b2f32', 'b23a2c', .04); [s.loft([(q * .55, 1.7, -1.0), (q * .55, 2.15, -1.0), (q * .55, 2.3, -.85)], [.08, .08, .13], 'c8b48a', METAL, 9, fine=2) for q in (-1, 1)]
gun_turret(s, 1.25, 3.0, 1.15, 1.1, .5, mix(c, 'ffffff', .1), 2, 1.25, .1); gun_turret(s, 1.25, -3.3, 1.1, 1.1, .48, mix(c, 'ffffff', .1), 1, 1.2, .11, back=-1); mast(s, 1.75, 1.6, 4.9, W=1.5, r=.06, top=3.6, flag='b5202a'); mast(s, -1.75, 1.6, 4.4, W=1.5, r=.055); boats(s, ((-.72, 1.85, -.9), (.72, 1.85, -.9)))
s.loft([(0, .1, 4.5), (0, .0, 5.1)], [(.12, .3), (.03, .1)], '7a2f28', METAL, 7); s.rod((0, 1.05, -4.6), (0, 2.1, -4.75), .025, '8a6338', WOOD); pennant(s, (0, 2.0, -4.75), .8, .42, '2f5a4a', 'c9a24a')

def warship(name, L, W, big, c=GREY):
    s = new(name); P = hull(s, L, W, 1.0, c, '6a5a48' if big else '59636b', .42, .05, METAL); railing(s, P); k = L / 11; lt = mix(c, 'ffffff', .1); dk = mix(c, '000000', .22)
    def deckhouse(y, z, w, h, d, cc, top=.94): s.add([(q * ww * t, y + yy, z + zz * t) for yy, t in ((0, 1), (h, top)) for q, ww, zz in ((-1, w * .5, -d * .5), (1, w * .5, -d * .5), (1, w * .5, d * .28), (1, w * .26, d * .5), (-1, w * .26, d * .5), (-1, w * .5, d * .28))], [(i, (i + 1) % 6, (i + 1) % 6 + 6, i + 6) for i in range(6)] + [(0, 1, 2, 3, 4, 5), (6, 7, 8, 9, 10, 11)], cc, METAL)
    def windows_(y, z, w, d, h=.12): s.sheet([(-w * .27, y, z + d * .503), (w * .27, y, z + d * .503), (w * .27, y + h, z + d * .5), (-w * .27, y + h, z + d * .5)], [(0, 1, 2, 3)], '1c2a33', GLASS, (0, 0, 1)); [s.sheet([(q * w * .272, y, z + d * .505), (q * w * .505, y, z + d * .285), (q * w * .5, y + h, z + d * .28), (q * w * .268, y + h, z + d * .5)], [(0, 1, 2, 3)], '1c2a33', GLASS, (q, 0, 1)) for q in (-1, 1)]
    deckhouse(.95, -.1, W * .7, .62, L * .4, c); deckhouse(1.55, L * .085, W * .6, .55, L * .15, lt); windows_(1.86, L * .085, W * .59, L * .148); deckhouse(2.08, L * .07, W * .46, .42, L * .09, c); windows_(2.26, L * .07, W * .45, L * .089)
    [s.dot(q * W * .352, 1.25, -L * .15 + i * L * .05, .035, '1c2a33', GLASS) for q in (-1, 1) for i in range(6)]
    if big:
        s.loft([(0, 2.45, L * .055), (0, 3.6, L * .05), (0, 3.7, L * .05)], [(.42, .5), (.3, .36), (.5, .5)], c, METAL, 12); s.lathe(0, 3.7, L * .05, [(.5, 0), (.5, .3), (.4, .36), (.001, .4)], lt, METAL, 14); a = start(s); s.loft([(-.75, 4.2, L * .05), (.75, 4.2, L * .05)], [.07, .07], dk, METAL, 8); s.lathe(0, 4.05, L * .05, [(.2, 0), (.2, .26), (.001, .3)], lt, METAL, 10); bind(s, a, TURRET, (1, 0), (0, 4.2, L * .05), 0, (0, 4.2, L * .05)); lattice(s, 4.3, 5.6, L * .045, .2)
        radar(s, 0, 5.7, L * .045, 1.0); [funnel(s, 0, 1.5, z, .34, 1.6, c, '2a2d30', .1) for z in (-L * .03, -L * .11)]; lattice(s, 1.5, 4.4, -L * .17, .34); gun_turret(s, 1.42, L * .3, 1.75, 1.7, .52, lt, 3, 2.1, .1, base=.5); gun_turret(s, 2.02, L * .2, 1.7, 1.65, .52, lt, 3, 2.1, .1, base=1.05); gun_turret(s, 1.42, -L * .3, 1.75, 1.7, .52, lt, 3, 2.1, .1, back=-1, base=.5)
        for q in (-1, 1):
            for z in (-1.7, -.3, 1.0):
                with s.push(q * W * .4, 0, z, q * pi / 2): gun_turret(s, 1.35, 0, .62, .6, .32, lt, 2, .62, .045, base=.35)
        boats(s, ((-.8, 1.75, -L * .2), (.8, 1.75, -L * .2)))
    else:
        lattice(s, 2.45, 4.7, L * .05, .26); radar(s, 0, 4.85, L * .05); [funnel(s, 0, 1.5, z, .25, 1.25, c, '2a2d30', .2) for z in (-L * .045, -L * .125)]; gun_turret(s, 1.2, L * .31, .95, 1.0, .5, lt, 1, 1.2, .075); gun_turret(s, 1.62, L * .215, .95, 1.0, .5, lt, 1, 1.2, .075, base=.6); gun_turret(s, 1.2, -L * .33, .95, 1.0, .5, lt, 1, 1.2, .075, back=-1); boats(s, ((-.62, 1.75, -.35), (.62, 1.75, -.35)))
        for i in range(4): a = i - 1.5; s.loft([(a * .24, 1.22, -L * .24 - .45), (a * .24, 1.22, -L * .24 + .45)], [.1, .1], dk, METAL, 9)
        [s.cyl(q * .3, .95, -L * .455, .13, .3, dk, METAL, 9) for q in (-1, 1)]
    s.rod((0, 1.0, -L * .47), (0, 2.0, -L * .485), .02, dk, METAL); pennant(s, (0, 1.92, -L * .485), .75, .4, 'c9a24a', '2f5a4a'); [s.loft([(q * W * .15, .85, L * .46), (q * W * .19, .55, L * .47)], [.06, .09], '2a2d30', METAL, 7) for q in (-1, 1)]
warship("Destroyer", 11, 1.9, False); warship("Battleship", 13.5, 2.7, True, '747f87')

s = engine(new("Submarine"), SEA); c = '38444c'; s.loft([(0, .1, -5), (0, .15, -4.2), (0, .18, -2.8), (0, .2, 0), (0, .2, 3.0), (0, .17, 4.3), (0, .14, 4.9), (0, .13, 5.1)], [.07, .36, .7, .86, .82, .52, .22, .03], c, METAL, 20, fine=2); s.loft([(0, .92, -3.6), (0, 1.0, -2), (0, 1.02, 2), (0, .86, 3.9)], [(.12, .05), (.4, .08), (.42, .08), (.1, .04)], mix(c, '000000', .2), METAL, 8, fine=2)
s.loft([(0, 1.0, .85), (0, 1.5, .82), (0, 2.05, .75), (0, 2.12, .74)], [(.32, 1.05), (.29, .98), (.25, .85), (.2, .75)], c, METAL, 18, up=(0, 0, 1), fine=2); [s.loft([(q * .24, 1.68, 1.0), (q * 1.05, 1.68, .9)], [(.36, .04), (.22, .025)], mix(c, '000000', .15), METAL, 8, up=(0, 1, 0)) for q in (-1, 1)]; s.rod((0, 2.1, 1.0), (0, 2.85, 1.0), .045, '8a9298', METAL, n=7); s.box(0, 2.82, 1.03, .1, .13, .12, '2b3338', METAL); s.rod((0, 2.1, .6), (0, 2.6, .6), .035, '8a9298', METAL); radar(s, 0, 2.62, .6, .5, 1.2); s.rod((.08, 2.1, .25), (.08, 3.1, .15), .012, '2b3338', METAL)
for i in range(4):
    with s.push(0, .15, -4.45, 0, 1, 0, i * pi / 2): s.loft([(0, .2, 0), (0, 1.02, -.12)], [(.03, .36), (.02, .22)], mix(c, '000000', .15), METAL, 7, up=(0, 0, 1))
propeller(s, 0, .12, -5.05, .42, 5, 'a8803a', 4.); [s.dot(q * .1, 1.06, 2.6 - i * .5, .04, '1c2226', METAL) for q in (-1, 1) for i in range(9)]

# Aircraft, nose towards +z
ROUND = ('27407a', 'f2ecdc', 'b5302a')
def tailfin(s, z, y, h, chord, c, x=0, lean=0, t=.045, sweep=.35, code=METAL): s.loft([(x, y, z), (x + lean * h * .6, y + h * .6, z - sweep * .6), (x + lean * h, y + h, z - sweep)], [(t, chord / 2), (t * .8, chord * .4), (t * .4, chord * .2)], c, code, 9, up=(0, 0, 1), fine=2)
s = engine(new("Fighter"), AIR); c = '6f7d5a'; u = '9fb0b4'
s.loft([(0, .06, -3.3), (0, .06, -2.4), (0, .05, -1.2), (0, .06, .2), (0, .04, 1.3), (0, .02, 2.05), (0, .02, 2.25)], [(.04, .1), (.14, .2), (.3, .36), (.4, .46), (.4, .43), (.35, .36), (.26, .27)], c, METAL, 18, fine=3); s.loft([(0, -.1, -2.4), (0, -.17, -.6), (0, -.17, 1.0), (0, -.13, 2.0)], [(.08, .1), (.26, .24), (.32, .26), (.24, .2)], u, METAL, 12, fine=2)
wing(s, -.14, .55, 7.2, 1.75, .28, c, .1, .34, roundel=ROUND); wing(s, -.2, .55, 7.1, 1.6, .28, u, .06, .34); wing(s, .12, -2.75, 2.7, .85, .18, c, .05, .02, x0=.05); tailfin(s, -2.75, .1, 1.0, .95, c, sweep=.3); s.loft([(0, .55, -3.25), (0, 1.02, -3.28)], [(.03, .13), (.02, .1)], 'b5302a', METAL, 5, up=(0, 0, 1))
glass(s, [(0, .38, -.75), (0, .56, -.35), (0, .66, .1), (0, .5, .62)], [(.14, .1), (.21, .2), (.22, .24), (.12, .08)], 'a6d4e2', 3); propeller(s, 0, .02, 2.3, 1.12, 3, rate=31.); [s.loft([(q * .33, .12, 1.95 - i * .16), (q * .43, .08, 1.82 - i * .16)], [.035, .03], '2a2622', METAL, 6) for q in (-1, 1) for i in range(5)]; s.loft([(0, -.42, -.1), (0, -.45, .5), (0, -.3, .85)], [(.14, .08), (.17, .1), (.12, .05)], c, METAL, 8); [s.rod((q * (1.5 + i * .18), -.08, 1.2), (q * (1.5 + i * .18), -.07, 1.6), .025, '23262a', METAL, n=6) for q in (-1, 1) for i in range(2)]
for q in (-1, 1): s.loft([(q * .3, .18, -1.05), (q * .305, .18, -1.05)], [.2, .2], ROUND[0], PLAIN, 12, up=(0, 1, 0)); s.loft([(q * .305, .18, -1.05), (q * .315, .18, -1.05)], [.11, .11], ROUND[2], PLAIN, 12)
s.rod((0, .5, -.7), (0, .85, -.75), .012, '23262a', METAL)

s = engine(new("Bomber"), AIR); c = '7f8768'; u = '8f9a98'
s.loft([(0, .25, -5.4), (0, .2, -4.2), (0, .12, -2.2), (0, .1, .5), (0, .08, 2.6), (0, .02, 3.7)], [(.1, .16), (.28, .34), (.52, .58), (.64, .72), (.62, .68), (.46, .5)], c, METAL, 20, fine=3); s.loft([(0, -.12, -3), (0, -.2, 0), (0, -.2, 2.6), (0, -.1, 3.5)], [(.3, .3), (.52, .46), (.52, .44), (.36, .36)], u, METAL, 14, fine=2); glass(s, [(0, .02, 3.62), (0, .0, 4.05), (0, -.03, 4.4)], [(.45, .49), (.36, .4), (.08, .1)], '9cc8d8', 2, 14)
wing(s, .25, .8, 13, 2.35, .5, c, .15, .5, roundel=ROUND); wing(s, .18, .8, 12.8, 2.2, .5, u, .09, .5); wing(s, .3, -4.6, 4.6, 1.2, .25, c, .06, .06, x0=.05); [tailfin(s, -4.75, .05, 1.15, 1.05, c, q * 2.2, 0, .05, .2) for q in (-1, 1)]; tailfin(s, -4.4, .4, .5, 1.6, c, sweep=.5)
glass(s, [(0, .58, 1.5), (0, .85, 1.9), (0, .92, 2.4), (0, .6, 3.0)], [(.2, .1), (.33, .24), (.34, .26), (.2, .08)], '9cc8d8', 3); glass(s, [(0, .2, -5.35), (0, .22, -5.65), (0, .22, -5.85)], [(.24, .28), (.2, .24), (.04, .05)], '9cc8d8', 1); a = start(s); s.lathe(0, .72, -.8, [(.34, 0), (.33, .12), (.22, .3), (.001, .37)], '9cc8d8', GLASS, 14); [s.rod((q * .1, .9, -.6), (q * .1, .98, .35), .022, '23262a', METAL, n=6) for q in (-1, 1)]; bind(s, a, TURRET, (0, 0), (0, .8, -.8), 0, (0, .8, -.8)); [s.rod((q * .08, .22, -5.8), (q * .08, .24, -6.3), .02, '23262a', METAL) for q in (-1, 1)]
for x, z in ((-4.1, 1.35), (-2.0, 1.6), (2.0, 1.6), (4.1, 1.35)):
    y = .25 + abs(x) * .055; s.loft([(x, y, -.7), (x, y, .2), (x, y, z - .5), (x, y, z), (x, y, z + .12)], [(.06, .06), (.24, .26), (.34, .36), (.33, .35), (.24, .25)], c, METAL, 14, fine=2); s.loft([(x, y, z + .06), (x, y, z + .13)], [.23, .23], '2a2622', METAL, 12); propeller(s, x, y, z + .2, .98, 3, rate=29. + x * .3); s.loft([(x, y - .32, .3), (x, y - .34, -.1)], [.07, .06], '3a2f28', METAL, 7)
s.sheet([(-.34, -.655, -1.2), (.34, -.655, -1.2), (.34, -.665, 1.4), (-.34, -.665, 1.4)], [(0, 1, 2, 3)], '3a3f38', METAL, (0, -1, 0)); [s.loft([(q * .565, .3, -2.2), (q * .575, .3, -2.2)], [.26, .26], ROUND[0], PLAIN, 12) for q in (-1, 1)]

s = engine(new("Jet"), AIR); c = '8b97a0'; d = mix(c, '000000', .3)
s.loft([(0, .02, -3.3), (0, .02, -2.4), (0, .02, -1.0), (0, .05, .4), (0, .04, 1.6), (0, .0, 2.8), (0, -.04, 3.7), (0, -.05, 4.05)], [(.46, .3), (.56, .36), (.6, .38), (.5, .42), (.34, .38), (.24, .27), (.1, .12), (.012, .015)], c, METAL, 18, fine=3); s.rod((0, -.05, 4.0), (0, -.05, 4.55), .014, d, METAL)
def plane(s, pts, c, t0=.07, t1=.02, code=METAL, y=0):
    """A flat wing of a jet by its outline, thick at the root and thin at the edges."""
    m = np.mean([p for p in pts], axis=0); v = [(p[0], p[1], p[2]) for p in pts] + [(m[0], m[1] + t0, m[2]), (m[0], m[1] - t0 * .7, m[2])]; n = len(pts); s.add(v, [(i, (i + 1) % n, n) for i in range(n)] + [((i + 1) % n, i, n + 1) for i in range(n)], c, code)
for q in (-1, 1):
    plane(s, [(q * .4, .06, 1.5), (q * .85, .05, .6), (q * 3.0, .0, -1.5), (q * 3.0, .0, -2.05), (q * .5, .04, -2.1)], c); plane(s, [(q * .5, .02, -2.3), (q * 1.8, -.02, -3.3), (q * 1.8, -.02, -3.7), (q * .5, .02, -3.35)], c, .04); tailfin(s, -2.5, .2, 1.35, 1.25, c, q * .52, q * .28, .045, .75); s.loft([(q * .68, 1.05, -2.98), (q * .86, 1.5, -3.2)], [(.02, .22), (.015, .13)], 'b5302a', METAL, 5, up=(0, 0, 1))
    s.loft([(q * .5, -.08, 1.55), (q * .52, -.1, .9), (q * .48, -.08, -.3)], [(.2, .27), (.23, .29), (.2, .2)], c, METAL, 4, smooth=False); s.loft([(q * .5, -.08, 1.56), (q * .5, -.08, 1.6)], [(.165, .235)] * 2, '14171a', PLAIN, 4, smooth=False)
    s.loft([(q * .24, .02, -3.2), (q * .24, .02, -3.65)], [.25, .19], '3a3d40', METAL, 14); s.loft([(q * .24, .02, -3.66), (q * .24, .02, -3.63)], [.15, .15], 'ffa648', GLOW, 12); a = start(s); s.loft([(q * .24, .02, -3.6), (q * .24, .02, -4.0), (q * .24, .02, -4.5)], [.13, .09, .005], 'ff8a3a', GLOW, 9); bind(s, a, SAIL, (0, 0), (0, 0, -.3), .5)
    for x, z in ((1.7, -.2), (2.45, -.85)): s.loft([(q * x, -.12, z - 1.0), (q * x, -.12, z + .55), (q * x, -.12, z + .8)], [.055, .055, .006], 'e8e6de', METAL, 8); [s.box(q * x, -.12, z - .85, w, h, .24, 'a8adb0', METAL) for w, h in ((.3, .02), (.02, .3))]; s.box(q * x, -.08, z - .2, .04, .1, .5, d, METAL)
    s.loft([(q * 1.72, .045, -1.25), (q * 1.72, .06, -1.25)], [.26, .26], ROUND[0], PLAIN, 14, up=(0, 0, 1)); s.loft([(q * 1.72, .058, -1.25), (q * 1.72, .068, -1.25)], [.13, .13], ROUND[1], PLAIN, 12, up=(0, 0, 1))
glass(s, [(0, .3, .35), (0, .5, .95), (0, .5, 1.5), (0, .24, 2.35)], [(.12, .1), (.22, .22), (.21, .2), (.05, .05)], 'd6b25a', 2)
s = engine(new("Helicopter"), AIR); c = '59654c'; d = mix(c, '000000', .35)
s.loft([(0, .32, -1.5), (0, .2, -1.0), (0, .12, -.1), (0, .1, .9), (0, .0, 1.7), (0, -.12, 2.25), (0, -.16, 2.45)], [(.22, .22), (.52, .5), (.62, .66), (.58, .62), (.44, .46), (.18, .2), (.03, .04)], c, METAL, 18, fine=2); s.loft([(0, .4, -1.2), (0, .5, -2.8), (0, .62, -4.4)], [(.24, .28), (.13, .16), (.07, .1)], c, METAL, 12); tailfin(s, -4.25, .55, 1.0, .6, c, sweep=.5); wing(s, .55, -3.7, 1.9, .42, .08, c, .03, 0, x0=.05); s.loft([(0, .72, -1.1), (0, .95, -.3), (0, .9, .5)], [(.2, .12), (.36, .22), (.18, .1)], d, METAL, 10, fine=2)
glass(s, [(0, .5, .55), (0, .48, 1.05), (0, .3, 1.65), (0, .05, 2.1)], [(.28, .22), (.46, .3), (.36, .24), (.1, .08)], '7fb6c8', 2, 12); s.cyl(0, 1.0, -.1, .09, .4, d, METAL, 9)
a = start(s); s.lathe(0, 1.36, -.1, [(.2, 0), (.2, .07), (.08, .16), (.001, .17)], d, METAL, 10)
for i in range(4): t = tau * i / 4 + .4; e = (sin(t), cos(t)); s.loft([(e[0] * k, 1.42 + .05 * (k / 3.1) ** 2 - .02, -.1 + e[1] * k) for k in (.12, .8, 2.0, 3.1)], [(.07, .025), (.12, .016), (.12, .014), (.09, .01)], '23261f', METAL, 6, up=(0, 1, 0)); s.loft([(e[0] * k, 1.455, -.1 + e[1] * k) for k in (2.85, 3.11)], [(.115, .016), (.092, .012)], 'd9b23a', METAL, 6, up=(0, 1, 0))
bind(s, a, ROTOR, (0, 17.), (0, 1.4, -.1)); propeller(s, .14, 1.2, -4.55, .55, 4, '23261f', 30., axis=2)
for q in (-1, 1):
    s.loft([(q * .62, -.78, -1.2), (q * .62, -.8, 0), (q * .62, -.78, 1.5), (q * .62, -.6, 1.85)], [.04] * 4, d, METAL, 7, fine=2); [s.loft([(q * .3, -.4, z), (q * .6, -.76, z)], [.035, .03], d, METAL, 6) for z in (-.7, .8)]; s.loft([(q * .55, -.02, .1), (q * 1.45, -.06, .05)], [(.28, .04), (.2, .03)], c, METAL, 7); s.loft([(q * 1.2, -.24, -.45), (q * 1.2, -.24, .55), (q * 1.2, -.24, .72)], [.16, .16, .11], d, METAL, 12); [s.dot(q * 1.2 + .08 * cos(t), -.24 + .08 * sin(t), .7, .03, '0f1110') for t in [tau * i / 6 for i in range(6)]]; s.box(q * .625, .1, .1, .02, .62, .78, mix(c, '000000', .12), METAL); s.box(q * .637, .42, .1, .01, .26, .5, '1c2c34', GLASS)
a = start(s); s.lathe(0, -.55, 1.55, [(.001, -.1), (.12, -.06), (.14, .06)], d, METAL, 10); s.rod((0, -.6, 1.6), (0, -.64, 2.3), .03, '23262a', METAL, n=7); bind(s, a, TURRET, (0, 0), (0, -.55, 1.55), 0, (0, -.55, 1.55))
s = engine(new("Drone"), AIR); s.loft([(0, .02, -.5), (0, .06, -.2), (0, .06, .2), (0, .02, .52)], [(.12, .05), (.26, .13), (.26, .13), (.12, .06)], '343b41', METAL, 12, fine=2); s.box(0, .04, .5, .2, .05, .05, 'ff5a3a', GLOW); ell(s, 0, -.12, .28, .1, .1, .1, '20252a', GLASS, 10, 6)
for x in (-1, 1):
    for z in (-1, 1): s.loft([(x * .15, .08, z * .15), (x * .85, .16, z * .85)], [(.06, .035), (.035, .025)], '4d565d', METAL, 6); s.cyl(x * .85, .08, z * .85, .085, .18, '22272b', METAL, 9); a = start(s); [s.loft([(x * .85, .29, z * .85), (x * .85 + e * .25 * u, .3, z * .85 + e * .25 * v), (x * .85 + e * .5 * u, .295, z * .85 + e * .5 * v)], [(.03, .012), (.045, .007), (.02, .004)], '15181b', METAL, 5, up=(0, 1, 0)) for e in (-1, 1) for u, v in ((.8, .6),)]; bind(s, a, ROTOR, (0, 24. * x * z), (x * .85, .29, z * .85)); s.rod((x * .85, .1, z * .85), (x * .92, -.3, z * .92), .018, '4d565d', METAL)
[s.loft([(q * .2, -.1, -.3), (q * .2, -.1, .35), (q * .2, -.1, .48)], [.05, .05, .01], 'a8322a', METAL, 7) for q in (-1, 1)]

if __name__ == "__main__":
    finish(S)
    print({s.name: s.tris() for s in S}, len(S), sum(s.tris() for s in S))
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/troops.glb"), S)
