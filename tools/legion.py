"""The thirty companies added in 0.43, two for each age. Run: python tools/legion.py. Writes art/legion.glb.

Built from the same figures, horses, hulls and wheels as tools/troops.py, in metres. A model is named after the
order that raises it, so src/troops.gd finds it without a table of its own.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import troops
from troops import *
L = []
def new(name, seed=None): s = Shape(name, seed or len(L) + 41); L.append(s); return s
def foot(name, *a, **k): s = new(name); man(s, *a, **k); return s
HIDE, FLAX, RED, BLUE = '8a6a48', 'd8c9a2', '8e2c2a', '34567a'

def tall_shield(s, x, y, z, w, h, c, rim=WOODC, code=PLAIN, bulge=.07):
    """A curved board carried upright before the body, with a rim and a boss."""
    s.loft([(x - w / 2, y, z - bulge), (x - w * .25, y, z), (x + w * .25, y, z), (x + w / 2, y, z - bulge)], [(h / 2, .022)] * 4, c, code, 6, up=(0, 0, 1))
    for q in (-1, 1): s.loft([(x - w * .5, y + q * h * .49, z - bulge), (x, y + q * h * .49, z + .015), (x + w * .5, y + q * h * .49, z - bulge)], [.024] * 3, rim, WOOD, 5)
    s.blob(x, y, z + .04, .07, rim, METAL if rim in (STEEL, IRON, BRONZE) else WOOD, .9, 7)
def axe(s, a, b, head, blade=.2):
    s.rod(a, b, .022, WOODC, WOOD, .018)
    d = [j - i for i, j in zip(a, b)]; p = [i + v * .92 for i, v in zip(a, d)]
    s.loft([(p[0], p[1], p[2] - .05), (p[0], p[1], p[2] + .05), (p[0], p[1], p[2] + blade)], [(.012, .04), (.014, .05), (.004, .13)], head, METAL, 6)
def bag(s, x, y, z, r=.13, c='a5865c'): s.blob(x, y, z, r, c, PLAIN, 1.1, 7)
def sandbags(s, z, w, rows=2):
    for r in range(rows):
        for i in range(w - r): s.blob((i - (w - r - 1) / 2) * .42, .12 + r * .2, z + .03 * (i % 2), .22, ['a08e68', '94835f', 'aa986f'][(i + r) % 3], PLAIN, .55, 7)
def tyre(s, x, y, z, r, w=.28):
    with s.push(x, y, z, 0, 1, 0, pi / 2): s.lathe(0, -w / 2, 0, [(r * .8, 0), (r, w * .2), (r, w * .8), (r * .8, w)], '1e1e1d', PLAIN, 12); s.lathe(0, -w / 2 - .01, 0, [(r * .5, 0), (r * .5, w + .02)], '77797a', METAL, 8)

# Old Stone
s = foot("Stone thrower", HIDE, SKIN[2], skin=2, sleeve=SKIN[2], skirt=.26, hat='hair', right=(-.16, .42, -.12), left=(.08, -.02, .42)); s.blob(-.38, 1.9, -.13, .085, '8d8d86', STONE, .9, 7); bag(s, .24, .92, .06, .14); s.loft([(-.16, 1.52, .1), (.05, 1.25, .15), (.22, .98, .1)], [.018] * 3, LEATHER, PLAIN, 4)
for p in ((.3, .05, .3), (.42, .05, .16), (.36, .13, .23)): s.blob(*p, .07, '8d8d86', STONE, .8, 6)
s = foot("Fire raider", '5b4632', SKIN[1], skin=1, sleeve=SKIN[1], skirt=.3, hat='hair', hatc='1d1612', right=(-.1, .24, .26), left=(.12, -.22, .32)); s.rod((-.32, 1.4, .24), (-.38, 2.12, .4), .026, WOODC, WOOD); s.lathe(-.39, 2.08, .41, [(.05, 0), (.095, .08), (.06, .2), (.001, .36)], 'ff9a3a', GLOW, 7); s.rod((.33, 1.05, .32), (.4, 1.72, .5), .03, WOODC, WOOD, .05); s.loft([(0, 1.5, -.12), (0, 1.02, -.2)], [(.22, .05), (.2, .04)], 'c9b18a', FUR, 7)
# Middle Stone
s = foot("Slinger", 'c2a26c', SKIN[2], skin=2, sleeve=SKIN[2], skirt=.3, hat='hair', right=(-.18, .5, .05), left=(.1, .06, .44)); s.loft([(-.39, 1.95, .05), (-.55, 2.25, -.1), (-.42, 2.5, -.3)], [.012, .012, .014], LEATHER, PLAIN, 4, fine=2); s.blob(-.41, 2.52, -.31, .065, '8d8d86', STONE, .9, 6); bag(s, .23, .95, .08, .13, '9a7446')
s = foot("Ambusher", '4b5a34', '46402c', skin=1, skirt=.3, hat='hood', hatc='3d4a2a', cape='54633a', right=(-.1, -.28, .34), left=(.1, -.3, .3)); s.rod((-.31, .98, -.6), (-.31, 1.22, 1.15), .02, WOODC, WOOD); s.loft([(-.31, 1.22, 1.13), (-.31, 1.25, 1.35)], [(.045, .012), .002], '56585a', STONE, 4)
for i in range(7): a = i * .9; s.loft([(.16 * sin(a), 1.5 + .06 * (i % 3), -.16 + .06 * cos(a)), (.3 * sin(a), 1.68 + .1 * (i % 3), -.24)], [(.05, .012), (.01, .004)], ['5f7a35', '48622b'][i % 2], LEAF, 4)
# New Stone
s = foot("Shield bearer", 'b08a58', '6b4e34', skin=3, skirt=.3, hat='hair', right=(-.1, -.3, .24), left=(-.02, -.22, .34)); tall_shield(s, .1, .98, .46, .84, 1.5, 'c8a878', WOODC, FUR)
for q in (-.22, .1, .34): s.blob(q, 1.0 + .3 * q, .485, .09, '6b3f28', FUR, 1.3, 6)
s.rod((-.32, .7, .22), (-.32, 1.45, .3), .03, WOODC, WOOD, .055)
s = new("War canoe"); hull(s, 7.6, 1.0, .55, '7a5230', trim='d8b06a', bow=1.5, stern=.9); s.loft([(0, 1.0, 3.6), (0, 1.75, 3.95), (0, 1.95, 4.2)], [(.1, .16), (.08, .13), (.03, .05)], '9a2c28', WOOD, 6)
for i in range(4):
    for q in (-1, 1): z = -2.1 + i * 1.25; man(s, ['b5432f', 'd6a64a', '8a6a48'][(i + (q > 0)) % 3], SKIN[1], y=.05, x=q * .22, z=z, seat=True, skin=i, sleeve=SKIN[i % 4], left=(.1, -.2, .3), right=(-.1, -.2, .3)); s.rod((q * .5, 1.35, z + .35), (q * .95, -.12, z + .1), .025, 'b8925c', WOOD); s.loft([(q * .88, .1, z + .13), (q * .98, -.25, z + .08)], [(.08, .015), (.06, .012)], 'b8925c', WOOD, 5)
# Copper
s = foot("Axeman of copper", 'a4532f', 'c9b58a', skin=2, skirt=.42, hat='bowl', hatc='b8703a', right=(-.1, .02, .28), left=(.02, -.26, .28)); axe(s, (-.31, 1.15, .22), (-.33, 2.05, .5), 'c77a42', .22); s.loft([(0, 1.5, .14), (0, 1.15, .16)], [(.16, .03), (.14, .03)], 'c77a42', METAL, 6); round_shield(s, .27, 1.15, .33, .28, '7a4a2a', 'c77a42')
s = foot("Javelin thrower", 'd8c9a2', SKIN[2], skin=2, sleeve=SKIN[2], skirt=.34, hat='hair', right=(-.12, .45, -.16), left=(.06, -.02, .46)); s.rod((-.34, 1.86, -1.0), (-.34, 2.12, .8), .017, WOODC, WOOD); s.loft([(-.34, 2.12, .8), (-.34, 2.16, 1.05)], [(.03, .01), .002], 'c77a42', METAL, 4)
for q in (0, .07): s.rod((.24 + q, .95, .34), (.3 + q, 2.35, .52), .014, WOODC, WOOD); s.loft([(.3 + q, 2.35, .52), (.31 + q, 2.55, .55)], [(.028, .01), .002], 'c77a42', METAL, 4)
# Bronze
s = foot("Dagger-axeman", '3f5b6c', '4a3b2e', skin=3, skirt=.34, hat='helm', hatc=BRONZE, armor='6d5136', right=(-.08, -.05, .26), left=(-.22, -.28, .3)); s.rod((-.29, .05, .28), (-.29, 2.75, .36), .024, WOODC, WOOD); s.loft([(-.29, 2.55, .3), (-.29, 2.56, .62), (-.29, 2.46, .86)], [(.012, .08), (.012, .06), .003], BRONZE, METAL, 5); s.loft([(-.29, 2.72, .36), (-.29, 3.02, .37)], [(.04, .012), .002], BRONZE, METAL, 4); s.loft([(-.29, 2.45, .36), (-.29, 2.2, .42)], [(.05, .02), .01], RED, PLAIN, 5)
s = new("Boarding galley"); hull(s, 8.6, 1.9, .85, '6a4128', trim='8e2c2a', bow=.6, stern=1.1); oars(s, 9, 5.6, 1.9, .8); s.loft([(0, .15, 4.0), (0, .06, 5.3)], [(.2, .18), .04], BRONZE, METAL, 6); s.rod((0, .7, -.4), (0, 3.5, -.4), .08, WOODC, WOOD); sail(s, 0, 1.9, -.35, 2.8, 1.5, 'b5432f', stripe='e6d8b6')
s.loft([(0, 1.35, 1.6), (0, 2.5, 3.1), (0, 3.2, 4.0)], [(.42, .04), (.42, .04), (.4, .04)], 'a5804f', WOOD, 6); s.rod((0, 1.0, 1.5), (0, 3.6, 1.5), .06, WOODC, WOOD); s.rod((0, 3.5, 1.5), (0, 3.2, 3.9), .015, '3a2c1e', PLAIN); s.loft([(0, 3.2, 3.95), (0, 2.85, 4.1)], [.05, .004], IRON, METAL, 5)
for i in range(6): q = -1 if i % 2 else 1; man(s, ['8e2f28', '3f5b6c', 'b8854a'][i % 3], '4a3b2e', y=.85, x=q * .38, z=-1.6 + (i // 2) * 1.1, hat='helm', hatc=BRONZE, right=(-.08, -.05, .24), skin=i); spear(s, q * .38 - .29, .95, -1.35 + (i // 2) * 1.1, 1.7, BRONZE)
# Iron
s = foot("Heavy slinger", '6a7a4c', '5a4632', skin=1, skirt=.34, hat='bowl', hatc=IRON, armor='7d5a3a', right=(-.18, .52, .0), left=(.02, -.26, .28)); s.loft([(-.39, 1.98, .0), (-.6, 2.32, -.2), (-.4, 2.68, -.42)], [.014, .014, .018], LEATHER, PLAIN, 4, fine=2); s.blob(-.39, 2.7, -.43, .085, '55585c', METAL, .7, 6); round_shield(s, .27, 1.15, .33, .25, '6a7a4c', IRON); bag(s, .2, .9, -.12, .15, '6b4a2e')
s = new("Battering ram")
for q in (-1, 1):
    s.box(q * .78, .5, 0, .14, .16, 3.6, WOODC, WOOD)
    for z in (-1.3, 0, 1.3): wheel(s, q * .95, .42, z, .42, WOODC, .12, 10, 5)
    for z in (-1.5, 1.5): s.rod((q * .78, .6, z), (q * .5, 2.1, z), .07, WOODC, WOOD)
s.rod((0, 2.35, -1.75), (0, 2.35, 1.75), .07, WOODC, WOOD)
for q in (-1, 1): s.sheet([(0, 2.45, -1.9), (0, 2.45, 1.9), (q * 1.08, 1.45, 1.9), (q * 1.08, 1.45, -1.9)], [(0, 1, 2, 3)], '7d5f43', FUR, (q, 1, 0)); s.sheet([(0, 2.4, -1.9), (0, 2.4, 1.9), (q * 1.05, 1.42, 1.9), (q * 1.05, 1.42, -1.9)], [(0, 1, 2, 3)], '4a3626', WOOD, (-q, -1, 0))
s.loft([(0, 1.1, -2.0), (0, 1.1, 2.1)], [.2, .22], '80592f', WOOD, 9); s.loft([(0, 1.1, 2.05), (0, 1.12, 2.35), (0, 1.08, 2.65)], [.25, .24, .1], IRON, METAL, 9)
for q in (-1, 1): s.loft([(q * .17, 1.3, 2.25), (q * .32, 1.32, 2.12), (q * .3, 1.08, 2.3)], [.07, .06, .02], IRON, METAL, 6)
for z in (-1.2, 1.2): s.rod((0, 2.3, z), (0, 1.25, z), .02, '3a2c1e', PLAIN)
# Early Middle
s = new("Outrider"); rider(s, '4e6a48', '8a5c38', skin=1, hat='hood', hatc='3f5539', cape='5f7d58', right=(-.12, .3, .22), left=(-.02, -.25, .36)); s.rod((-.33, 2.0, .15), (-.33, 3.75, .1), .018, WOODC, WOOD); s.loft([(-.33, 3.55, .08), (-.33, 3.5, -.3), (-.33, 3.58, -.75)], [(.012, .16), (.012, .13), (.006, .02)], 'd9b04a', PLAIN, 5); s.loft([(.34, 1.7, -.3), (.36, 1.25, -.35)], [(.05, .14), (.04, .1)], LEATHER, PLAIN, 6)
s = foot("Shieldman", '6b4a7a', '3b332c', skin=3, hat='helm', hatc=IRON, armor=IRON, skirt=.36, right=(-.1, .05, .28), left=(-.04, -.2, .34)); axe(s, (-.31, 1.3, .22), (-.33, 2.15, .48), STEEL, .16); s.loft([(.1, 1.62, .44), (.1, 1.25, .47), (.1, .8, .45), (.1, .32, .4)], [(.36, .03), (.36, .04), (.26, .035), (.04, .02)], 'e4dcc6', PLAIN, 8); s.loft([(.1, 1.6, .475), (.1, .5, .47)], [(.045, .02), (.02, .015)], '6b4a7a', PLAIN, 5); s.box(.1, 1.22, .47, .58, .09, .03, '6b4a7a', PLAIN); s.blob(.1, 1.26, .5, .08, STEEL, METAL, .9, 7)
# High Middle
s = new("Mounted crossbowman"); rider(s, '7a4a2c', '5b4030', skin=0, hat='bowl', hatc=STEEL, armor='7d6a4c', right=(.1, -.18, .34), left=(-.12, -.14, .46)); s.rod((0, 2.0, .2), (0, 2.05, .95), .032, WOODC, WOOD); s.loft([(-.38, 1.99, .74), (0, 2.05, .92), (.38, 1.99, .74)], [.013, .026, .013], STEEL, METAL, 4, fine=2); s.loft([(-.36, 1.75, -.35), (-.38, 1.25, -.4)], [(.06, .1), (.05, .08)], RED, PLAIN, 6)
s = new("Arbalest"); 
for q in (-1, 1): s.rod((q * .5, .02, -.5), (0, 1.0, .1), .05, WOODC, WOOD)
s.rod((0, .02, .8), (0, 1.0, .1), .05, WOODC, WOOD); s.loft([(0, .95, -1.0), (0, 1.08, .1), (0, 1.16, 1.0)], [(.07, .08), (.09, .09), (.08, .07)], '80592f', WOOD, 6); s.loft([(-1.0, 1.08, .45), (-.55, 1.12, .8), (0, 1.15, .92), (.55, 1.12, .8), (1.0, 1.08, .45)], [.02, .04, .055, .04, .02], STEEL, METAL, 6, fine=2); s.rod((-1.0, 1.09, .45), (0, 1.1, -.35), .009, 'e8e0cc'); s.rod((1.0, 1.09, .45), (0, 1.1, -.35), .009, 'e8e0cc'); s.rod((0, 1.2, -.35), (0, 1.27, 1.25), .02, WOODC, WOOD); s.loft([(0, 1.27, 1.22), (0, 1.285, 1.42)], [.04, .003], STEEL, METAL, 5)
for x in (-.75, .75): tall_shield(s, x, .72, 1.05, .8, 1.4, 'b03a30' if x < 0 else 'd8c9a2', WOODC)
# Late Middle
s = foot("Handgunner", '8a3f2c', '3d3a34', hat='bowl', hatc=STEEL, armor='8b8f94', skirt=.24, right=(.0, -.16, .2), left=(-.22, -.1, .5)); s.rod((-.08, 1.34, -.45), (-.08, 1.3, .25), .032, WOODC, WOOD); s.loft([(-.08, 1.3, .2), (-.08, 1.32, .8), (-.08, 1.32, .84)], [.055, .05, .062], '3c4043', METAL, 8); s.loft([(.0, 1.32, .25), (.05, 1.45, .28)], [.01, .008], 'ff9a3a', GLOW, 4); bag(s, .22, .95, .06, .12, '5d4029'); s.rod((-.24, .85, -.1), (-.3, .3, -.35), .02, STEEL, METAL)
s = new("Bombard"); s.box(0, .12, -.1, 1.15, .22, 3.6, WOODC, WOOD)
for z in (-1.6, -.5, .6, 1.5): s.box(0, .02, z, 1.6, .14, .2, '5a3f28', WOOD)
for q in (-1, 1): s.box(q * .5, .32, .2, .14, .42, 2.6, WOODC, WOOD)
s.loft([(0, .68, -1.7), (0, .7, -1.65), (0, .72, -.55), (0, .74, -.5), (0, .82, 1.6)], [.2, .3, .3, .5, .5], '4a4d50', METAL, 14)
for i in range(6): z = -.35 + i * .38; s.loft([(0, .735 + (z + .5) * .038, z - .05), (0, .74 + (z + .5) * .038, z + .05)], [.55, .55], '35383a', METAL, 14)
s.loft([(0, .825, 1.6), (0, .826, 1.62)], [.36, .36], '0f0f10', PLAIN, 12)
for p in ((.95, .18, 1.0), (1.2, .18, .7), (1.1, .5, .86), (.85, .18, .6)): s.blob(*p, .23, '9a958a', STONE, 1, 9)
# Early Modern
s = new("Dragoon"); rider(s, '2f6048', '4f3322', hat='tricorn', hatc='1f1a17', right=(.02, -.18, .3), left=(-.16, -.1, .46), cape='27503c'); gun(s, -.05, 1.98, .3, 1.15); s.box(0, 1.95, .1, .07, .36, .03, 'e8e2d2'); s.loft([(-.38, 1.6, -.3), (-.4, 1.0, -.55)], [(.02, .05), (.015, .03)], '2a2a2c', METAL, 5); s.box(0, 1.46, -.62, .5, .2, .24, '6a3a2a', PLAIN)
s = new("Mortar"); s.box(0, .02, 0, 1.3, .3, 1.5, WOODC, WOOD, top=.94)
for q in (-1, 1): s.box(q * .48, .3, 0, .16, .5, .9, '80592f', WOOD, top=.7)
s.loft([(0, .52, -.42), (0, .6, -.3), (0, .95, .18), (0, 1.32, .68), (0, 1.36, .73)], [.12, .3, .33, .34, .4], '7d6a3c', METAL, 14); s.loft([(0, 1.355, .725), (0, 1.365, .74)], [.26, .26], '0f0f10', PLAIN, 12); s.rod((-.55, .62, -.05), (.55, .62, -.05), .09, '55503a', METAL)
for p in ((-.95, .17, .5), (-1.2, .17, .2), (-.98, .17, 0), (-1.05, .47, .25)): s.blob(*p, .2, '2f3133', METAL, 1, 9)
s.cyl(1.05, .02, -.2, .27, .62, '7a5230', WOOD, 11); s.cyl(1.05, .2, -.2, .285, .05, IRON, METAL, 11)
# Industrial
s = new("Machine gun")
for a in (.5, 2.6, 4.7): s.rod((0, .62, 0), (sin(a) * .75, .02, cos(a) * .75), .035, '4d5440', METAL)
s.box(0, .58, -.12, .16, .2, .62, '3a3f34', METAL); s.rod((0, .7, .15), (0, .74, .95), .075, '5a6048', METAL, n=9); s.rod((0, .74, .95), (0, .745, 1.15), .028, '22262a', METAL); s.box(.22, .5, -.05, .2, .2, .3, '5a6142', METAL); s.loft([(.12, .72, -.02), (.2, .7, -.03)], [(.012, .05), (.012, .05)], 'c9a04a', METAL, 5); s.rod((-.07, .66, -.42), (-.07, .78, -.5), .02, WOODC, WOOD); s.rod((.07, .66, -.42), (.07, .78, -.5), .02, WOODC, WOOD); sandbags(s, .85, 5, 2)
s = new("Torpedo boat"); hull(s, 7.8, 1.25, .62, '6f7d86', '59646c', .55, .05, METAL); s.box(0, .62, 1.0, .8, .5, 1.0, '7f8d96', METAL, top=.85); s.box(0, .9, 1.48, .6, .16, .05, '1c2a33', GLASS)
for z in (.1, -.8): s.loft([(0, .6, z), (0, 1.55, z - .15)], [.2, .19], '3a4147', METAL, 9)
for q in (-1, 1): s.loft([(q * .48, .82, -2.6), (q * .52, .84, -.7)], [.15, .15], '4d565d', METAL, 9); s.lathe(q * .52, .84, -.7, [(.13, -.04), (.13, .04)], 'b23a2c', METAL, 9)
s.rod((0, .7, 2.3), (0, .86, 3.1), .04, '2b3034', METAL); s.box(0, .62, 2.2, .3, .2, .4, '7f8d96', METAL, top=.7); s.rod((0, 1.1, .7), (0, 2.9, .6), .03, '4d565d', METAL)
# Information
s = new("Air defense"); c = '6a7050'; s.box(0, .55, 0, 1.7, .5, 4.4, c, METAL, top=.94); s.box(0, 1.0, 1.5, 1.6, .85, 1.2, c, METAL, top=.82); s.box(0, 1.32, 2.06, 1.2, .34, .08, '1c2a33', GLASS)
for z in (-1.5, -.45, 1.45):
    for q in (-1, 1): tyre(s, q * .82, .44, z, .44)
s.cyl(0, 1.03, -.7, .62, .3, '565c42', METAL, 12); s.box(0, 1.3, -.7, .7, .62, .8, c, METAL, top=.86)
for q in (-1, 1):
    with s.push(q * .72, 1.72, -.7, 0, 1, -.55):
        s.box(0, -.2, 0, .5, .46, 1.7, '4d5440', METAL)
        for i in range(4): s.lathe((i % 2 - .5) * .22, -.1 + .22 * (i // 2), .86, [(.08, -.02), (.08, .03), (.001, .1)], 'd8dcd2', METAL, 8)
    s.rod((q * .3, 1.62, -.4), (q * .32, 2.0, .7), .035, '2b3034', METAL)
with s.push(0, 2.05, -1.0, 0, 1, -.35): s.lathe(0, 0, 0, [(.02, 0), (.42, .16), (.44, .18)], '9aa08a', METAL, 12)
s = foot("Marine", '4a5a5f', '414f54', hat='bowl', hatc='3a474c', pack='2f3a3f', armor='55666c', right=(.02, -.2, .28), left=(-.2, -.12, .44), boot='1d1a18'); gun(s, -.05, 1.24, .3, 1.0, '1b1e20', '1b1e20', .15); s.box(0, 1.65, .115, .19, .06, .04, '1c2a33', GLASS); s.box(.2, .82, .05, .1, .2, .16, '2f3a3f', PLAIN); s.rod((.12, 1.8, -.3), (.13, 2.35, -.34), .008, '1b1e20', METAL)
s = new("Landing craft"); hull(s, 6.6, 2.3, .8, '5a686d', '4a555a', .1, .0, METAL); s.box(0, .5, -2.4, 1.6, 1.1, 1.0, '66757a', METAL, top=.86); s.box(0, 1.25, -1.9, 1.1, .24, .05, '1c2a33', GLASS); s.box(0, .3, 3.05, 1.7, 1.15, .1, '4a555a', METAL)
for i in range(8): man(s, '4a5a5f', '414f54', y=.35, x=(i % 2 - .5) * .85, z=-1.3 + (i // 2) * 1.0, hat='bowl', hatc='3a474c', armor='55666c', pack='2f3a3f')
# Planetary
s = new("Powered trooper"); P, D = 'c8cdd2', '2f3a46'
for q, ph in ((-1, 0), (1, pi)): s.moving(LEG, 1.05, ph); s.loft([(q * .17, 1.05, 0), (q * .2, .62, .06), (q * .2, .3, -.03), (q * .2, .05, .03)], [(.13, .15), (.11, .13), (.12, .14), (.13, .2)], P, METAL, 8, cols=[D, P, P, D]); s.box(q * .2, .52, .13, .15, .16, .08, D, METAL); s.still()
s.loft([(0, 1.0, 0), (0, 1.25, 0), (0, 1.62, .02), (0, 1.8, 0)], [(.24, .18), (.22, .17), (.36, .25), (.2, .16)], P, METAL, 10); s.box(0, 1.4, .22, .3, .22, .08, D, METAL, top=.8); s.box(0, 1.47, .265, .12, .05, .02, '6fe0ff', GLOW); s.blob(0, 1.96, .02, .16, P, METAL, 1.1, 9); s.box(0, 1.93, .14, .22, .08, .06, '6fe0ff', GLOW); s.box(0, 1.25, -.28, .44, .52, .22, D, METAL, top=.85)
for q in (-1, 1): s.blob(q * .4, 1.66, 0, .18, P, METAL, .9, 8); s.loft([(q * .42, 1.6, 0), (q * .48, 1.25, .06), (q * .36, 1.12, .42)], [.1, .1, .09], D, METAL, 7); s.lathe(q * .13, 1.12, -.36, [(.001, -.05), (.07, 0)], '8fd8ff', GLOW, 7)
s.loft([(-.3, 1.15, .0), (-.3, 1.16, .55), (-.3, 1.16, 1.15)], [(.07, .1), (.07, .09), (.035, .035)], D, METAL, 7); s.blob(-.3, 1.16, 1.17, .045, '6fe0ff', GLOW, 1, 6)
# Craft of the space ages: nose towards +z, a few metres to the ship so that they share this pack's scale.
def engine(s, x, y, z, r, c='7fd0ff'): s.lathe(x, y, z, [(r * .8, -r), (r, 0)], '2b3138', METAL, 10); s.push(x, y, z, 0, 1, -pi / 2); s.lathe(0, 0, 0, [(r * .82, 0), (.001, r * .9)], c, GLOW, 10); s.stack.pop()
s = new("Orbital interceptor"); s.loft([(0, 0, -1.8), (0, .06, -.6), (0, .04, .9), (0, 0, 2.6)], [(.35, .3), (.42, .36), (.3, .26), (.02, .02)], 'e2e5e8', METAL, 10, fine=2); s.loft([(0, .22, .1), (0, .38, .6), (0, .16, 1.4)], [.1, .19, .04], '3a6a8a', GLASS, 8)
for q in (-1, 1): s.add([(q * .3, 0, .4), (q * 1.9, -.1, -1.3), (q * 1.9, -.1, -1.8), (q * .3, 0, -1.6), (q * .3, .12, -.2), (q * .3, .12, -1.4)], [(0, 1, 2, 3), (4, 1, 0), (4, 5, 2, 1), (5, 3, 2)], 'c23b2a', METAL); s.loft([(q * 1.85, -.1, -1.7), (q * 1.9, -.1, .3)], [.07, .05], '3a4147', METAL, 6); engine(s, q * .3, .0, -1.85, .2)
s = new("Escort corvette"); s.loft([(0, 0, -2.6), (0, .05, -1), (0, .05, 1.2), (0, -.05, 3.2)], [(.5, .4), (.62, .46), (.5, .36), (.12, .08)], '8fa0ac', METAL, 8, fine=2); s.box(0, .4, -.6, .6, .42, 1.5, 'b5c2ca', METAL, top=.8); s.box(0, .62, .12, .42, .12, .05, 'ffe2a0', GLOW)
for q in (-1, 1): s.box(q * .95, -.12, -.8, .24, .26, 2.4, '5b6a76', METAL, top=.9); s.box(q * .7, -.04, -.8, .5, .08, .7, '5b6a76', METAL); engine(s, q * .95, 0, -2.05, .15); s.cyl(q * .4, .36, 1.0, .13, .12, '3a4147', METAL, 8); s.rod((q * .4, .46, 1.0), (q * .4, .5, 1.75), .035, '2b3034', METAL)
with s.push(0, 1.0, -1.0, 0, 1, -.4): s.lathe(0, -.12, 0, [(.02, 0), (.34, .12), (.36, .14)], 'd8dee2', METAL, 12)
engine(s, 0, .02, -2.65, .32)
s = new("Siege monitor"); s.box(0, -.45, -.2, 1.9, .9, 4.6, '6d6a62', METAL, top=.82); s.box(0, .4, -1.5, 1.2, .5, 1.4, '8a867b', METAL, top=.84); s.box(0, .6, -.78, .8, .14, .05, 'ffd98a', GLOW)
s.loft([(0, .55, -.6), (0, .58, .8), (0, .58, 4.4)], [(.42, .34), (.36, .32), (.3, .3)], '4d4a44', METAL, 10); s.lathe(0, .58, 4.4, [(.31, -.05), (.31, .05)], 'c98a3a', METAL, 10); s.blob(0, .58, 4.45, .2, 'ffb35a', GLOW, 1, 8)
for i in range(4): s.loft([(0, .575, 1.4 + i * .75), (0, .575, 1.55 + i * .75)], [.4, .4], 'c98a3a', METAL, 10)
for q in (-1, 1): s.box(q * 1.12, -.3, -.4, .34, .6, 3.2, '565249', METAL, top=.86); [s.box(q * 1.32, -.1, -1.4 + i * .8, .06, .3, .5, 'c98a3a', METAL) for i in range(3)]; engine(s, q * .55, -.05, -2.55, .28, 'ffb35a')
# Galactic
s = new("Phase skirmisher"); s.loft([(0, 0, -1.4), (0, .05, 0), (0, 0, 2.4)], [(.12, .1), (.34, .2), (.02, .02)], '2a2440', METAL, 8, fine=3); s.blob(0, .1, .1, .2, 'b07aff', GLOW, .7, 10)
for q in (-1, 1): s.loft([(q * .2, 0, .3), (q * 1.1, .15, -.3), (q * 1.7, .1, .6), (q * 1.75, .0, 1.9)], [(.2, .05), (.16, .05), (.1, .035), (.01, .008)], '4a3d78', METAL, 6, fine=3); s.loft([(q * .3, .07, .25), (q * 1.1, .21, -.3), (q * 1.66, .14, .6)], [.018] * 3, 'b07aff', GLOW, 5, fine=3)
for i in range(3): r = 1.0 - i * .18; s.loft([(r * sin(tau * j / 16), r * cos(tau * j / 16) * .5, -.6 - i * .45) for j in range(17)], [.022] * 17, 'b07aff', GLOW, 4)
s = new("Heavy line ship"); s.loft([(0, 0, -4.2), (0, .1, -2), (0, .1, 1.6), (0, 0, 4.6)], [(.95, .7), (1.25, .85), (1.0, .7), (.3, .16)], 'd9d2c0', METAL, 10, fine=2); s.box(0, .75, -1.8, 1.0, .6, 2.6, 'c2b99f', METAL, top=.8); s.box(0, 1.3, -2.2, .6, .5, 1.0, 'd9d2c0', METAL, top=.8); s.box(0, 1.5, -1.72, .42, .12, .05, '9fe8ff', GLOW)
for z in (-.2, 1.0, 2.1): s.lathe(0, .78 - max(0, z) * .1, z, [(.38, 0), (.34, .2), (.001, .26)], '8a8066', METAL, 10); [s.rod((q * .14, .92 - max(0, z) * .1, z + .1), (q * .14, 1.0 - max(0, z) * .1, z + 1.0), .05, '3a3730', METAL) for q in (-1, 1)]
for q in (-1, 1):
    s.loft([(q * 1.7, .0, -2.6), (q * 1.8, .0, 1.4)], [(.24, .5), (.18, .34)], 'a99f84', METAL, 8); s.box(q * 1.4, -.05, -1.0, .7, .12, 1.4, '8a8066', METAL); engine(s, q * 1.7, 0, -2.7, .34, '9fe8ff'); engine(s, q * .5, 0, -4.25, .36, '9fe8ff')
    for i in range(6): s.box(q * 1.99, -.04, -2.0 + i * .55, .03, .1, .26, '9fe8ff', GLOW)

# Lines of 0.47
s = foot("Maceman", 'c9a06a', SKIN[2], skin=2, sleeve=SKIN[2], skirt=.34, hat='helm', hatc=BRONZE, right=(-.16, .36, .06), left=(.02, -.22, .36)); s.rod((-.37, 1.72, .02), (-.44, 2.32, .12), .024, WOODC, WOOD); s.blob(-.45, 2.36, .125, .11, 'b8743a', METAL, 1.1, 8); tall_shield(s, .16, 1.12, .44, .56, .8, 'a8794a', WOODC, FUR)
s = foot("Halberdier", 'a83a2e', 'd9b04a', hat='bowl', hatc=STEEL, armor='a6abb0', skirt=.2, right=(-.06, -.12, .26), left=(-.2, -.3, .34)); s.rod((-.27, .05, .3), (-.27, 2.75, .27), .022, WOODC, WOOD); s.loft([(-.27, 2.72, .27), (-.27, 3.08, .27)], [(.03, .02), (.004, .004)], STEEL, METAL, 5)
s.loft([(-.27, 2.52, .29), (-.27, 2.54, .46), (-.27, 2.5, .6)], [(.012, .1), (.012, .15), (.004, .2)], STEEL, METAL, 6); s.loft([(-.27, 2.55, .24), (-.27, 2.5, .06)], [(.012, .05), (.004, .008)], STEEL, METAL, 5)
s = foot("Line infantryman", '2f4f86', 'e6e1d4', hat='shako', hatc='1a1a1c', pack='5b4030', right=(.0, -.16, .22), left=(-.2, -.08, .5)); gun(s, -.06, 1.32, .35, 1.3, '5a3b22', '3c4043', .0); s.rod((-.06, 1.34, 1.05), (-.06, 1.34, 1.5), .012, STEEL, METAL); s.loft([(-.17, 1.5, .13), (.17, 1.05, .14)], [(.035, .01)] * 2, 'f2efe6', PLAIN, 4); s.loft([(.17, 1.5, .13), (-.17, 1.05, .14)], [(.035, .01)] * 2, 'f2efe6', PLAIN, 4)
s = foot("Longbowman", '5a7a42', '6b5238', hat='hood', hatc='43603a', skirt=.26, right=(-.02, -.02, .02), left=(-.02, .04, .52)); s.loft([(.19, .55, .3), (.19, .95, .5), (.19, 1.48, .56), (.19, 2.0, .5), (.19, 2.4, .3)], [.012, .02, .026, .02, .012], '8a5a32', WOOD, 6, fine=2); s.rod((.19, .55, .3), (-.22, 1.42, .06), .006, 'e8e0cc'); s.rod((.19, 2.4, .3), (-.22, 1.42, .06), .006, 'e8e0cc'); s.rod((-.22, 1.42, .06), (.22, 1.48, .72), .01, 'd8c9a2', WOOD); s.box(-.12, 1.35, -.2, .12, .5, .1, '5d4029', PLAIN)
for i in range(4): s.rod((-.16 + i * .03, 1.8, -.2), (-.16 + i * .03, 1.98, -.21), .012, 'e8e0cc')
def fins(s, z, r, h, c): [s.box(q * r if w else 0, .72 + (0 if w else q * r), z, h if w else .03, .03 if w else h, .5, c, METAL, top=.7) for q in (-1, 1) for w in (0, 1)]
def cradle(s, l, c='3a4147'): s.box(0, .1, 0, .7, .14, l, c, METAL); [s.box(0, .26, z, .5, .3, .12, c, METAL) for z in (-l * .3, l * .3)]; [s.cyl(q * .4, .02, z, .14, .14, '1e1e1d', PLAIN, 10) for q in (-1, 1) for z in (-l * .4, l * .4)]
s = new("Kinetic lance"); cradle(s, 3.2); s.loft([(0, .72, -1.9), (0, .72, 1.4), (0, .72, 2.6)], [.15, .15, .01], '8b9096', METAL, 12); s.lathe(0, .72, -1.9, [(.24, -.2), (.24, .1)], '2b3138', METAL, 10); fins(s, -1.7, .28, .4, 'c23b2a')
for z in (-1.0, -.2, .6): s.loft([(0, .72, z), (0, .72, z + .1)], [.18, .18], 'c98a3a', METAL, 12)
s = new("Plasma torpedo"); cradle(s, 3.0, '2f3a46'); s.loft([(0, .76, -1.8), (0, .76, -1.2), (0, .76, .7), (0, .76, 1.6), (0, .76, 1.9)], [.24, .36, .36, .26, .05], 'd6dde2', METAL, 14); s.loft([(0, .76, -.5), (0, .76, .5)], [.385, .385], '6fe0ff', GLOW, 14)
for q in (-1, 1): s.loft([(q * .42, .76, -1.5), (q * .42, .76, .9)], [.05, .04], '2f3a46', METAL, 7)
engine(s, 0, .76, -1.85, .24)
s = new("Singularity missile"); cradle(s, 3.4, '2a2440'); s.loft([(0, .82, -2.0), (0, .82, -.9), (0, .82, -.7)], [.2, .32, .1], '4a3d78', METAL, 10); s.loft([(0, .82, .7), (0, .82, .9), (0, .82, 2.3)], [.1, .32, .02], '4a3d78', METAL, 10); s.blob(0, .82, 0, .3, '0a0812', PLAIN, 1, 14)
for a in range(3): r = .5 + a * .06; s.loft([(r * sin(tau * j / 18), .82 + r * cos(tau * j / 18) * (.35 + .3 * a), r * .7 * cos(tau * j / 18 + a)) for j in range(19)], [.022] * 19, 'b07aff', GLOW, 4)
for q in (-1, 1): s.rod((q * .28, .82, -.9), (q * .28, .82, .95), .035, '8a6cff', METAL)
engine(s, 0, .82, -2.05, .2, 'b07aff')

if __name__ == "__main__":
    K = .029
    bake(L, 14, reach=.22, deep=.45)
    for s in L:
        v = np.array(s.v); top = v[:, 1].max()
        for i in range(len(v)): s.c[i] = s.c[i] * (.78 + .3 * min(1, max(0, v[i, 1]) / top))
        s.v = [p * K for p in v]; s.u2 = [(a * K, b) for a, b in s.u2]
    print({s.name: s.tris() for s in L}, len(L), sum(s.tris() for s in L))
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/legion.glb"), L)
