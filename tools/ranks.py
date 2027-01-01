"""The companies and ships added in 0.70: what fills the gaps in the lines, and the new lines of submarines, carriers and
support. Run: python3 tools/ranks.py. Writes art/ranks.glb. A model is named after the order that raises it, so
src/troops.gd finds it without a table of its own. Lengths are in metres, fronts towards +z."""
import copy, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import troops as T
from troops import *
import future as Z
from future import AGE, suit, ring, flatring, jet, capital, plate, pane
R_ = []
def new(name): s = Shape(name, len(R_) + 23); R_.append(s); return s
def foot(name, *a, **k): s = new(name); start(s); s.solo = True; man(s, *a, **k); return s
CREWED.extend(('Bireme', 'Paralos', 'Quinquereme', 'Carrack', 'Frigate', 'Caravela redonda', 'Aircraft carrier'))
def like(name, pack, old, paint=None, k=1.0):
    """A copy of a model that stands already, painted over: paint takes a colour and its surface and gives the new colour."""
    s = copy.deepcopy(next(x for x in pack if x.name == old)); s.name = name; R_.append(s)
    if paint: s.c = [np.clip(paint(c, u[0]), 0, 1) for c, u in zip(s.c, s.u)]
    if k != 1.0: s.stack.append(s.stack[-1]); s.v = [np.array(v) * (1, 1, k) for v in s.v]
    return s
WHITE, CROSS, TEAL = 'eef0ea', 'c8322c', '2f8f8a'
def cross(s, x, y, z, r, c=CROSS, axis=2):
    """The sign of those who mend, on a white field. axis says which way it faces: 0 sideways, 1 up, 2 ahead."""
    d = lambda a, b, t: [(a, b, t), (t, a, b), (a, t, b)][axis - 2] if axis != 0 else (t, a, b)
    for w, h, t, cc in ((2.5, 2.5, .016, WHITE), (.62, 2.0, .034, c), (2.0, .62, .034, c)):
        a, b = r * w, r * h; W = (a, b, t) if axis == 2 else ((t, b, a) if axis == 0 else (a, t, b)); s.box(x, y - W[1] / 2, z, W[0], W[1], W[2], cc, PLAIN)
def satchel(s, x, y, z, c='8a5a34', r=.05): s.box(x, y, z, .16, .2, .26, c, HIDE_, top=.94); cross(s, x + (.088 if x > 0 else -.088), y + .1, z, r, axis=0)

# ---- Bronze and Iron
s = foot("Composite bowmen", 'a8532f', '6a4a34', skin=1, skirt=.34, hat='cone', hatc=BRONZE, armor='b98a45', **BOWMAN); bow(s, .16, 1.4, .4, .58, '8a3a24'); quiver(s, 'c9a25a')
for q in (-1, 1): s.loft([(.16, 1.4 + q * .5, .36), (.16, 1.4 + q * .6, .46), (.16, 1.4 + q * .66, .6)], [.018, .016, .008], 'e6d8b6', WOOD, 5, fine=2)
s = new("Mounted archers"); rider(s, '3f6a5a', 'b08a5c', skin=1, hat='cone', hatc='8e2c2a', armor='7a5a3a', **BOWMAN); bow(s, .16, 1.93, .35, .52, '5a3320'); quiver(s, 'c23a2e', 1.55); [s.box(q * .31, 1.02, -.12, .03, .34, .56, '8e2c2a', CLOTH) for q in (-1, 1)]; [s.box(q * .33, 1.0, -.12, .02, .05, .58, 'd9b04a', METAL) for q in (-1, 1)]
s = new("Mounted scouts"); rider(s, '6a7a4c', 'c2a27a', skin=2, hat='hood', hatc='4a5636', cape='4a5636', right=(-.12, .34, .2), left=(-.02, -.25, .36)); a = start(s); s.loft([(-.34, 2.36, .22), (-.37, 2.5, .44), (-.34, 2.62, .74)], [.03, .05, .085], 'e6d2a0', METAL, 9, fine=2); [s.rod((.3 + q * .05, 1.2, -.45), (.34 + q * .05, 2.5, -.75), .014, WOODC, WOOD) for q in (-1, 0, 1)]; s.loft([(-.28, 1.52, -.55), (.28, 1.52, -.55)], [.13, .13], 'a5502f', CLOTH, 9)
s = foot("Standard bearer", '9a2f2c', '6a4a34', skin=1, skirt=.32, hat='mane', hatc='b98a4a', armor=STEEL, cape='b98a4a', right=(-.06, -.02, .24), left=(-.26, -.24, .28)); a = start(s); s.rod((-.3, .04, .26), (-.3, 3.55, .26), .026, WOODC, WOOD); s.rod((-.72, 3.1, .27), (.12, 3.1, .27), .02, 'd9b04a', METAL)
s.loft([(-.3, 3.06, .29), (-.3, 2.7, .31), (-.3, 2.34, .29)], [(.38, .012), (.37, .012), (.38, .012)], 'b5202a', CLOTH, 6, up=(0, 0, 1)); s.box(-.3, 2.3, .29, .76, .06, .03, 'd9b04a', CLOTH); [s.box(-.62 + i * .16, 2.2, .29, .05, .1, .02, 'd9b04a', CLOTH) for i in range(5)]; s.lathe(-.3, 2.72, .315, [(.14, -.14), (.17, 0), (.14, .14)], 'd9b04a', METAL, 12, sz=.1)
ell(s, -.3, 3.66, .26, .07, .1, .07, 'd9b04a', METAL, 9, 6); [s.loft([(-.3, 3.68, .26), (-.3 + q * .2, 3.86, .24), (-.3 + q * .34, 3.8, .2)], [(.05, .03), (.06, .02), (.01, .01)], 'd9b04a', METAL, 6, fine=2) for q in (-1, 1)]

# ---- Middle ages to the age of sail
s = foot("Field surgeon", '5a4a66', '3d3a34', hat='brim', hatc='2f2a2c', skirt=.5, right=(-.06, -.34, .26), left=(.04, -.12, .36)); s.loft([(0, 1.42, .165), (0, 1.05, .2), (0, .62, .26)], [(.17, .014), (.2, .016), (.24, .012)], 'e8e0cc', CLOTH, 8); satchel(s, -.38, .78, .24); s.rod((.36, 1.42, .36), (.36, 1.66, .5), .016, STEEL, METAL); s.loft([(.36, 1.66, .5), (.36, 1.8, .6)], [(.006, .03), (.003, .006)], STEEL, METAL, 5); cross(s, 0, 1.28, .2, .045)
s = foot("Greatswordsmen", 'b5532c', 'd9b04a', hat='slouch', hatc='7a2430', armor=STEEL, skirt=.24, right=(.07, -.12, .36), left=(-.27, -.3, .3)); sword(s, (-.08, 1.04, .27), (-.34, 2.78, .78), grip=.42); [s.loft([(q * .34, 1.5, .02), (q * .42, 1.34, .04), (q * .4, 1.2, .08)], [.1, .13, .09], c, CLOTH, 9) for q, c in ((-1, 'd9b04a'), (1, '2f5a7a'))]
[s.loft([(-.02, 1.93, -.12), (.14 + i * .05, 2.2 - i * .03, -.26), (.2 + i * .06, 2.1 - i * .05, -.5)], [(.03, .01), (.07, .012), (.01, .004)], c, FUR, 6, fine=3) for i, c in enumerate(('f0e6d0', 'd9503a'))]; s.box(-.13, 1.28, .33, .34, .035, .05, STEEL, METAL)
s = new("Cuirassiers"); rider(s, '27365f', '4a3020', hat='crest', hatc=STEEL, armor='c8ced2', cape='ece6d8', barding=None, right=(-.1, .32, .2), left=(-.02, -.25, .36)); sword(s, (-.31, 2.28, .2), (-.37, 3.22, .42)); s.loft([(.34, 1.62, -.25), (.38, 1.1, -.4)], [(.03, .05), (.02, .03)], STEEL, METAL, 6); s.box(0, 1.44, -.5, .66, .05, .5, 'a5262a', CLOTH); [s.box(q * .33, 1.1, -.5, .03, .36, .5, 'a5262a', CLOTH) for q in (-1, 1)]; [s.box(q * .35, 1.1, -.5, .02, .05, .5, 'd9b04a', METAL) for q in (-1, 1)]
s = new("Ranger"); rider(s, '5a6a44', '7a4f30', skin=0, hat='brim', hatc='8a6a42', right=(.02, -.18, .3), left=(-.16, -.1, .46)); gun(s, -.05, 1.98, .3, 1.3); s.loft([(-.3, 1.54, -.6), (.3, 1.54, -.6)], [.14, .14], 'b8a070', CLOTH, 10); [s.blob(q * .36, 1.12, -.35, .2, '6b4a2e', HIDE_, 1.1, 8) for q in (-1, 1)]; s.box(0, 1.83, .13, .3, .08, .05, 'b5432f', CLOTH)
s = engine(new("Field cannon"), .4); carriage(s, .62, 1.16); BR = 'b08a44'
for q in (-1, 1): s.loft([(q * .15, .8, .35), (q * .17, .78, -.1), (q * .17, .5, -.9), (q * .1, .14, -2.0)], [(.05, .13), (.05, .15), (.05, .12), (.05, .08)], '5f7264', WOOD, 6, fine=2, up=(0, 1, 0))
barrel(s, (0, .98, -.6), (0, 1.16, 1.7), .15, .09, BR, bands=3, kick=.3, n=16); s.rod((-.28, 1.02, .05), (.28, 1.02, .05), .05, BR, METAL, n=10); s.rod((0, .5, -1.0), (0, .96, -.55), .035, STRAP, METAL)
s.box(1.25, .5, -.9, .8, .42, .7, '5f7264', WOOD, top=.96); [wheel(s, 1.25 + q * .5, .45, -.9, .45, WOODC, .07, spokes=10) for q in (-1, 1)]; [ell(s, 1.05 + i * .2, 1.0, -.9, .085, .085, .085, '2f3133', METAL, 8, 6) for i in range(3)]

# ---- Engines
s = engine(new("Armored car"), .1); c = '6f7656'; d = mix(c, '000000', .25); [tyre(s, q * .88, .5, z, .5, .3, c) for q in (-1, 1) for z in (-1.35, 1.3)]; s.box(0, .48, 0, 1.2, .16, 3.5, '2e3126', METAL)
s.add([(q * w, y, z) for z, y0, y1, w0, w1 in ((-2.05, .62, 1.16, .62, .6), (-1.8, .56, 1.34, .7, .62), (.55, .56, 1.5, .78, .66), (1.1, .56, 1.34, .74, .6), (2.15, .66, 1.02, .58, .5)) for q, y, w in ((-1, y0, w0), (1, y0, w0), (1, y1, w1), (-1, y1, w1))], [(i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k) for i in range(4) for k in range(4)] + [(0, 1, 2, 3), (16, 17, 18, 19)], c, METAL)
for q in (-1, 1): [s.loft([(q * .88, .98, z - .62), (q * .88, 1.12, z - .3), (q * .88, 1.12, z + .3), (q * .88, .98, z + .62)], [(.19, .03)] * 4, d, METAL, 6, fine=2) for z in (-1.35, 1.3)]; ell(s, q * .46, .98, 2.08, .1, .1, .06, 'f0e6c4', GLASS, 10, 6); s.box(q * .2, 1.24, .98, .24, .05, .2, '12161a', GLASS)
T_ = (0, 1.45, -.15); a = start(s); s.loft([(0, 1.45, -.2), (0, 1.55, -.2), (0, 1.98, -.22), (0, 2.04, -.22)], [(.58, .66), (.6, .68), (.5, .56), (.4, .44)], c, METAL, 10, smooth=False, up=(0, 0, 1)); s.lathe(-.12, 2.02, -.3, [(.22, 0), (.22, .1), (.001, .13)], d, METAL, 14); s.rod((.3, 2.0, -.5), (.32, 3.1, -.7), .012, '23261d', METAL); bind(s, a, TURRET, (0, 0), T_, 0, T_)
barrel(s, (0, 1.78, .35), (0, 1.82, 1.75), .07, .045, d, brake=1, kick=.25, turret=T_); s.rod((.2, 1.74, .35), (.2, 1.76, .95), .025, '22262a', METAL); s.box(0, 1.2, -2.12, .8, .3, .16, '4a4f3a', METAL)
s = engine(new("Motorized scouts"), .08); c = '7a7f5e'; d = mix(c, '000000', .28); [tyre(s, q * .68, .42, z, .42, .22, c) for q in (-1, 1) for z in (-1.05, 1.15)]; s.box(0, .5, 0, 1.1, .16, 3.0, d, METAL); smooth_box(s, 0, .62, 1.25, .98, .42, 1.0, c, r=.08, top=.94); s.box(0, .64, -.35, 1.2, .1, 2.0, c, METAL)
for q in (-1, 1): s.box(q * .6, .7, -.75, .06, .34, 1.2, c, METAL); ell(s, q * .33, .84, 1.76, .1, .1, .05, 'f0e6c4', GLASS, 10, 6); s.loft([(q * .68, .86, .7), (q * .68, .96, .95), (q * .68, .96, 1.4), (q * .68, .84, 1.7)], [(.14, .025)] * 4, d, METAL, 6, fine=2); s.rod((q * .5, 1.04, .78), (q * .5, 1.5, .66), .02, d, METAL)
s.sheet([(-.5, 1.04, .78), (.5, 1.04, .78), (.5, 1.5, .66), (-.5, 1.5, .66)], [(0, 1, 2, 3)], 'a8c8d0', GLASS, (0, 0, 1)); s.rod((-.5, 1.5, .66), (.5, 1.5, .66), .02, d, METAL); [s.box(-.44 + i * .148, .7, 1.775, .06, .26, .02, '1d1f18', METAL) for i in range(7)]; tyre(s, 0, .95, -1.62, .36, .18, c)
man(s, '6a6e4a', '4c5238', x=-.28, z=.0, y=.72, seat=True, hat='bowl', hatc='5a5f3e', right=(.04, -.22, .36), left=(.02, -.22, .36)); man(s, '6a6e4a', '4c5238', x=.28, z=-.75, y=.78, hat='bowl', hatc='5a5f3e', right=(.1, -.1, .36), left=(-.1, -.1, .36), skin=1); s.rod((.28, 1.0, -.3), (.28, 1.72, -.3), .03, d, METAL); s.rod((.28, 1.76, -.5), (.28, 1.8, .55), .035, '22262a', METAL, n=8); s.rod((-.5, .9, -1.3), (-.54, 2.6, -1.5), .011, '23261d', METAL)
s = foot("Combat medic", '5a6142', '4c5238', hat='bowl', hatc='dfe2d6', right=(-.06, -.34, .22), left=(.1, -.34, .2), pack='8a8358', boot='231d18'); satchel(s, -.42, .72, .2, '8a8358', .055); s.lathe(.4, 1.24, .05, [(.078, 0), (.078, .1)], WHITE, CLOTH, 10); cross(s, 0, 1.86, .145, .035); cross(s, 0, 1.3, -.31, .07)
s = new("Stretcher"); [s.rod((q * .28, .62, -1.35), (q * .28, .62, 1.35), .024, WOODC, WOOD) for q in (-1, 1)]; s.box(0, .59, 0, .54, .04, 1.9, 'c8c2a6', CLOTH); s.loft([(0, .74, -.75), (0, .76, -.1), (0, .72, .62)], [(.2, .11), (.22, .13), (.17, .09)], '8a8f86', CLOTH, 10, fine=2); ell(s, 0, .76, .82, .11, .12, .13, 'c99a78', PLAIN, 9, 7); cross(s, 0, .895, -.15, .075, axis=1)
for z in (-1.05, 1.05): man(s, '5a6142', '4c5238', z=z * 1.35, hat='bowl', hatc='dfe2d6', right=(.06, -.5, .06), left=(-.06, -.5, .06), boot='231d18', skin=int(z > 0))
s = like("Medevac crew", T.S, "Helicopter", lambda c, u: mix('e8eae4', c, .12) if u == METAL and .25 < c.sum() / 3 < .42 else c)
start(s); [cross(s, q * .66, .16, .1, .13, axis=0) for q in (-1, 1)]; cross(s, 0, -.1, 2.32, .09); s.ride = AIR
s = like("Stealth bomber", Z.F, "Stratospheric bomber", lambda c, u: mix('2b2f38', c, .12) if u == METAL else (mix('d9a23a', c, .2) if u == GLOW else c))
s = like("Nuclear submarine", T.S, "Submarine", lambda c, u: mix('1e242b', c, .3) if u == METAL else c, 1.28)
start(s); [s.cyl(q * .2, .98, -3.6 + i * .62, .17, .09, '39424a', METAL, 12) for q in (-1, 1) for i in range(6)]; [s.loft([(q * .75, .2, 4.6), (q * 1.5, .2, 4.4)], [(.3, .03), (.16, .02)], '1e242b', METAL, 7, up=(0, 1, 0)) for q in (-1, 1)]; s.loft([(0, .55, 5.6), (0, .62, 5.0)], [(.3, .06), (.34, .05)], 'c2402e', METAL, 7); s.ride = SEA

# ---- Ships of oar and sail
def eyes(s, x, y, z): [(ell(s, q * x, y, z, .02, .1, .15, 'f2ead2', PLAIN, 10, 5), ell(s, q * (x + .025), y, z + .01, .015, .055, .06, '1d1510', PLAIN, 8, 4)) for q in (-1, 1)]
def ram(s, z, k=1.0): s.loft([(0, .15, z), (0, .1, z + .9 * k), (0, .1, z + 1.5 * k)], [(.18, .16), (.15, .13), (.1, .1)], BRONZE, METAL, 9); [s.loft([(0, .1 + y, z + 1.2 * k), (0, .1 + y * 1.3, z + 1.75 * k)], [(.16, .03), (.09, .015)], BRONZE, METAL, 5) for y in (-.1, .02, .13)]
def scroll(s, z, h, c): prow(s, [(0, 1.0, z), (0, 1.0 + h * .55, z - .45), (0, 1.0 + h, z - .1), (0, 1.1 + h, z + .5)], [(.1, .15), (.1, .14), (.08, .16), (.03, .05)], c)
def troop(s, n, z0, dz, y, coats, hatc, tall=1.7):
    for i in range(n): q = -1 if i % 2 else 1; man(s, coats[i % len(coats)], '4a3b2e', y=y, x=q * .36, z=z0 + (i // 2) * dz, hat='helm', hatc=hatc, right=(-.08, -.05, .24), skin=i); spear(s, q * .36 - .29, y + .1, z0 + .24 + (i // 2) * dz, tall, STEEL)
s = new("Bireme"); hull(s, 8.8, 1.55, .86, '7a4a2c', trim='2f6a72', bow=.6, stern=1.0); oars(s, 11, 6.0, 1.55, .74, z=-.1); oars(s, 10, 5.5, 1.42, .5, z=0, out=1.15, c='b8925c'); rowers(s, 11, 6.0, 1.5, .58, ['2f6a72', 'd8c39a', '8a6a48'], z=-.1, step=3); ram(s, 4.1, .8); eyes(s, .28, .66, 3.85); scroll(s, -4.2, 1.5, '2f6a72'); mast(s, .3, .6, 4.5, W=1.4, r=.08, flag='2f6a72'); sail(s, 0, 1.8, .42, 3.1, 2.1, 'd8b98a', stripe='2f6a72')
s = new("Paralos"); hull(s, 9.8, 1.6, .95, 'e6dcc4', trim='2f5f9a', bow=.55, stern=1.2); oars(s, 14, 7.2, 1.6, .8, z=-.2, out=1.5); oars(s, 13, 6.7, 1.45, .55, z=-.1, out=1.25, c='b8925c'); rowers(s, 14, 7.2, 1.5, .62, ['e8e4d8', '2f5f9a'], z=-.2, step=3); ram(s, 4.5); eyes(s, .3, .72, 4.3); scroll(s, -4.7, 2.0, 'd9b04a'); mast(s, .4, .7, 4.9, W=1.5, r=.085, flag='2f5f9a'); sail(s, 0, 1.9, .52, 3.6, 2.4, 'f2eee2'); a = start(s); s.lathe(0, 3.15, .98, [(.5, -.02), (.5, .02)], '2f5f9a', CLOTH, 16) if 0 else None
with s.push(0, 3.1, 1.02, 0, 1, pi / 2): s.lathe(0, 0, 0, [(.52, -.02), (.52, .02)], '2f5f9a', CLOTH, 18); s.lathe(0, .03, 0, [(.34, -.02), (.34, .02)], 'f2eee2', CLOTH, 16)
s = new("Quinquereme"); hull(s, 11.4, 2.5, 1.45, '6a3f26', trim='7a2f7a', bow=.5, stern=.9); oars(s, 15, 8.6, 2.5, 1.28, z=-.2, out=1.9); oars(s, 15, 8.4, 2.4, .9, z=-.05, out=1.55, c='b8925c'); oars(s, 14, 8.0, 2.25, .55, z=.05, out=1.2, c='a57d4a')
s.box(0, 1.62, -.4, 2.3, .1, 7.2, OAKD, WOOD); [s.box(q * 1.16, 1.5, -.4, .06, .5, 7.2, 'd9b04a' if 0 else '7a2f7a', WOOD) for q in (-1, 1)]; shields(s, 9, -3.6, .8, 1.2, 1.74, r=.3, cols=('eee8da', '7a2f7a', 'd9b04a')); ram(s, 5.2, 1.25); eyes(s, .46, .98, 4.9); scroll(s, -5.4, 2.6, 'd9b04a')
s.box(0, 1.72, 2.5, 1.5, 1.5, 1.3, '8a5a34', WOOD, top=.94); [s.box(x, 3.2, z, .26, .26, .2, '8a5a34', WOOD) for x in (-.6, 0, .6) for z in (1.95, 3.05)]; mast(s, -.3, 1.6, 6.3, W=2.2, r=.11, flag='7a2f7a'); sail(s, 0, 2.9, -.16, 4.6, 2.9, '7a2f7a', belly=.5); a = start(s)
with s.push(0, 4.35, .46, 0, 1, pi / 2): s.lathe(0, 0, 0, [(.5, -.02), (.5, .02)], 'd9b04a', CLOTH, 18); s.lathe(0, .03, .0, [(.36, -.02), (.36, .02)], '7a2f7a', CLOTH, 16)
troop(s, 6, -3.0, 1.0, 1.72, ['eee8da', '7a2f7a'], BRONZE); s.box(0, 1.75, -4.5, 1.5, .8, 1.3, '8a5a34', WOOD, top=.93); s.loft([(0, 2.55, -4.9), (0, 3.3, -4.6), (0, 2.6, -4.0)], [(.7, .03)] * 3, '7a2f7a', CLOTH, 6, fine=3)
s = new("Carrack"); hull(s, 9.0, 2.9, 1.5, '6b4426', trim='8e2c2a', bow=.9, stern=1.5); s.box(0, 1.9, -3.45, 2.1, 1.0, 2.0, '7d5230', WOOD, top=.94); s.box(0, 2.9, -3.7, 1.9, .8, 1.4, '8a5a34', WOOD, top=.94); s.box(0, 1.9, 3.2, 1.9, .9, 1.5, '7d5230', WOOD, top=1.06); s.box(0, 2.8, 3.4, 1.9, .42, 1.3, '8a5a34', WOOD, top=1.04); gallery(s, 1.8, 1.7, -4.5, '6b4426', 'd9b04a', 2)
[s.box(x, 3.22, 3.4 + z, .2, .22, .1, '8a5a34', WOOD) for x in (-.8, -.4, 0, .4, .8) for z in (-.6, .6)]; [s.box(x, 3.7, -3.7 + z, .2, .22, .1, '8a5a34', WOOD) for x in (-.7, -.25, .25, .7) for z in (-.62, .62)]; ports(s, 4, -1.9, 1.1, 9.0, 2.9, .8); mast(s, .2, 1.3, 7.2, W=2.6, r=.13, top=5.1, flag='8e2c2a'); sail(s, 0, 2.3, .38, 4.9, 3.2, 'ece2c8', belly=.65); sail(s, 0, 5.6, .36, 2.3, 1.1, 'ece2c8', .3); mast(s, 3.2, 3.0, 5.9, r=.08, flag='8e2c2a'); sail(s, 0, 3.5, 3.36, 2.6, 1.9, 'ece2c8', .4); mast(s, -3.2, 3.0, 5.6, r=.07); lateen(s, -3.2, 3.6, 2.7, 2.2, 'ece2c8')
for w, h in ((.3, 1.7), (1.5, .3)): a = start(s); s.box(0, 3.95 - h / 2, 1.12, w, h, .02, 'b5202a', CLOTH); bind(s, a, SAIL, (0, 0), (0, 0, .8), .8)
s.loft([(0, 2.5, 4.2), (0, 3.2, 5.4), (0, 3.7, 6.2)], [.1, .07, .04], '8a6338', WOOD, 7); man(s, '27407a', y=2.95, x=.4, z=-3.0, hat='hair'); man(s, 'b5432f', y=1.35, x=-.5, z=-1.2, hat='hair', skin=1)
s = new("Caravela redonda"); hull(s, 8.4, 2.4, 1.4, '7a4f2c', trim='2f7a4a', bow=.55, stern=1.3); s.box(0, 1.8, -3.1, 1.75, .85, 1.6, '8a6038', WOOD, top=.94); s.box(0, 2.66, -3.1, 1.72, .05, 1.65, 'eee8da', WOOD); gallery(s, 1.4, 1.6, -3.96, '8a6038', 'eee8da', 1); ports(s, 4, -1.5, .9, 8.4, 2.4, .68)
mast(s, 2.2, 1.3, 5.9, W=2.0, r=.1, top=4.2, flag='2f7a4a'); sail(s, 0, 2.1, 2.36, 3.5, 2.2, 'f2ecda', belly=.5); sail(s, 0, 4.4, 2.34, 2.2, 1.0, 'f2ecda', .3); mast(s, -.2, 1.2, 5.4, W=2.0, r=.09); lateen(s, -.1, 2.0, 4.2, 3.6, 'f2ecda', 'b5202a'); mast(s, -2.1, 1.4, 4.7, W=1.8, r=.07); lateen(s, -2.0, 2.3, 3.2, 2.7, 'f2ecda', 'b5202a')
for w, h in ((.22, 1.5), (1.3, .22)): a = start(s); s.box(0, 3.25 - h / 2, 2.98, w, h, .02, 'b5202a', CLOTH); bind(s, a, SAIL, (0, 0), (0, 0, .65), .8)
s.loft([(0, 1.9, 3.9), (0, 2.6, 5.0)], [.08, .04], OAKD, WOOD, 7); man(s, '27407a', y=2.72, x=.3, z=-2.8, hat='hair')
s = new("Frigate"); hull(s, 9.8, 2.1, 1.15, '33404c', trim='e8d9a8', bow=.35, stern=.5); ports(s, 9, -3.1, .74, 9.8, 2.1, .6, lid='e8d9a8'); [s.loft([(q * .98, .98, -3.8), (q * 1.05, .98, 0), (q * .8, 1.0, 2.9)], [(.03, .1)] * 3, 'e8d9a8', WOOD, 5, fine=3) for q in (-1, 1)]; gallery(s, 1.4, .95, -4.86, '33404c', 'd9b04a', 1)
ship_of_sail(s, ((3.0, 6.2), (.1, 7.2), (-2.7, 5.9)), 2.1, 1.1, 3, 'f2ecdc', '27407a', 1.45, .45); s.loft([(0, 1.35, 4.5), (0, 2.0, 5.9), (0, 2.4, 7.0)], [.09, .065, .03], '8a6338', WOOD, 7); jibs(s, 6.6, 2.25, 3.1, 5.7, 1.1, 'f2ecdc', 2); s.rod((0, 1.5, -4.8), (0, 3.0, -5.0), .03, WOODC, WOOD); pennant(s, (0, 2.8, -4.95), 1.2, .66, 'b5202a', '27407a'); [s.loft([(q * .93, 1.25, -1.0), (q * .97, 1.28, -.2), (q * .93, 1.3, .6)], [(.06, .1), (.14, .12), (.05, .1)], 'eee8da', WOOD, 7, fine=2) for q in (-1, 1)]

# ---- Steel
def flattop(name, L, W, H, c, deck, line='f0eee0', angle=True, lift=2):
    """A hull with a flight deck as long as the ship, its landing strip, its lines and its lifts."""
    s = new(name); P = hull(s, L, W * .62, H, c, deck, .18, .03, METAL); y = H * 1.16
    s.add([(x * W, yy, z * L) for yy in (y - .16, y) for x, z in ((-.3, -.5), (.34, -.5), (.44, -.3), (.44, .22), (.3, .5), (-.24, .52), (-.34, .3), (-.56 if angle else -.44, .1), (-.56 if angle else -.44, -.28), (-.36, -.44))], [tuple(range(10)), tuple(range(10, 20))] + [(i, (i + 1) % 10, (i + 1) % 10 + 10, i + 10) for i in range(10)], deck, METAL)
    for i in range(9): s.box(.02 * W, y + .004, (-.42 + i * .105) * L, .09, .012, L * .05, line, PLAIN)
    if angle:
        with s.push(-.24 * W, y + .008, -.1 * L, .13): [s.box(q * .16 * W, 0, 0, .05, .012, L * .66, line, PLAIN) for q in (-1, 1)]; [s.box(0, .004, -L * .22 + i * .3, .3 * W, .02, .03, '1c1f22', METAL) for i in range(4)]
    for i in range(lift): s.box(.36 * W, y + .003, (-.2 + i * .34) * L, .2 * W, .014, .11 * L, mix(deck, '000000', .25), METAL)
    return s, y
def parked(s, pack, name, spots, y, k):
    """Aircraft at rest on the deck, drawn small from the models they fly as."""
    m = next(x for x in pack if x.name == name); V = np.array(m.v); N = np.array(m.n); low = V[:, 1].min()
    for x, z, yaw in spots:
        b = len(s.v); cs, sn = cos(yaw), sin(yaw); M = np.array([[cs, 0, sn], [0, 1, 0], [-sn, 0, cs]])
        for v, n, c, u in zip((V - (0, low, 0)) @ M.T * k + (x, y, z), N @ M.T, m.c, m.u): s.put(v, n, c, u[0])
        s.f += [tuple(i + b for i in t) for t in m.f]; mark(s, b, BODY, (0, 0), (0, 0, 0), 0, (0, 0, 0), -1)
def island(s, x, y, z, c, tall=1.0):
    lt = mix(c, 'ffffff', .12); s.box(x, y, z, .62, .75 * tall, 2.1, c, METAL, top=.95); s.box(x, y + .75 * tall, z + .2, .58, .5 * tall, 1.3, lt, METAL, top=.93); s.box(x, y + .95 * tall, z + .2, .64, .13, 1.34, '1c2a33', GLASS); lattice(s, y + 1.25 * tall, y + 2.5 * tall, z + .15, .2)
    for v in s.v[-1:]: pass
s, y = flattop("Aircraft carrier", 13.5, 3.6, 1.25, '6f7c86', '8a6a4a', angle=False)
s.box(1.42, y, .3, .5, .8, 2.3, '6f7c86', METAL, top=.95); s.box(1.42, y + .8, .7, .46, .42, 1.1, '808d96', METAL, top=.93); s.box(1.42, y + .95, .7, .52, .12, 1.14, '1c2a33', GLASS); funnel(s, 1.42, y + .7, -.35, .2, 1.1, '5f6a72', '2a2d30', .15); s.rod((1.42, y + 1.2, .6), (1.42, y + 2.7, .55), .04, '4d565d', METAL); radar(s, 1.42, y + 2.1, .58, .7)
parked(s, T.S, "Fighter", [(-.75 + .1 * (i % 2), -5.4 + i * 1.15, .5) for i in range(4)] + [(.55, -5.2, -.5), (.0, 4.4, 0)], y + .02, .2); [gun_turret(s, y + .02, z, .5, .5, .26, '7d8a94', 2, .5, .04, base=.05) for z in (5.9,)]
s, y = flattop("Supercarrier", 15.5, 5.0, 1.4, '7a8690', '3a3f46', lift=3)
s.box(1.86, y, -1.6, .66, .95, 1.9, '8b97a0', METAL, top=.94); s.box(1.86, y + .95, -1.5, .62, .5, 1.3, '98a4ac', METAL, top=.92); s.box(1.86, y + 1.14, -1.5, .68, .14, 1.34, '1c2a33', GLASS); s.cyl(1.86, y + 1.45, -1.7, .1, 1.5, '6a757e', METAL, 10); radar(s, 1.86, y + 1.9, -1.15, .9); radar(s, 1.86, y + 2.8, -1.7, .6, 2.4)
parked(s, T.S, "Jet", [(1.5 - .03 * i, 2.0 + i * 1.02, -.7) for i in range(4)] + [(1.55, -4.0 - i * 1.0, -.6) for i in range(3)] + [(-.2, 5.2, 0), (-1.2, -4.6, .13)], y + .03, .2); parked(s, T.S, "Helicopter", [(.5, -6.3, .2)], y + .18, .2)
s = T.warship("Heavy cruiser", 12.5, 2.2, True, '8894a0') or T.S[-1]; s = T.S.pop(); R_.append(s); start(s); [s.box(q * .42, 1.62, 1.55 + i * .34, .3, .06, .28, ['b8c2ca', '5f6a74'][i % 2], METAL) for q in (-1, 1) for i in range(3)]; s.ride = SEA
for q in (-1, 1):
    with s.push(q * .72, 1.75, -1.1, q * .5, 1, -.35): [s.loft([(0, k * .24, -.5), (0, k * .24, .5)], [.1, .1], 'c8ced2', METAL, 9) for k in (0, 1)]

# ---- The three space ages
s = engine(new("Hydrofoil corvette"), SEA); P, D, Q, G = AGE[0]; s.loft([(0, 1.35, -3.6), (0, 1.4, -2), (0, 1.35, 1.0), (0, 1.55, 4.2)], [(.85, .36), (1.0, .46), (.85, .42), (.05, .07)], P, METAL, 10, fine=3); s.loft([(0, 1.95, -1.9), (0, 2.25, -.6), (0, 1.85, 1.1)], [(.46, .24), (.55, .36), (.18, .1)], P, METAL, 9, fine=2); pane(s, 0, 2.1, .15, .7, .16, .5, '3a6a8a')
for z, w in ((1.9, 1.5), (-2.4, 1.9)):
    for q in (-1, 1): s.loft([(q * .5, 1.2, z), (q * .8, .5, z - .1), (q * .9, -.1, z - .15)], [(.09, .3), (.07, .26), (.05, .22)], Q, METAL, 7, up=(0, 0, 1), fine=2); s.loft([(q * .1, -.12, z - .1), (q * w, .1, z - .35)], [(.36, .05), (.14, .03)], D, METAL, 7, up=(0, 1, 0))
for q in (-1, 1): jet(s, q * .5, 1.35, -3.65, .24, G); s.box(q * .92, 1.42, -.9, .05, .1, 2.8, G, GLOW); s.box(q * .55, 1.78, -2.5, .36, .3, 1.0, D, METAL, top=.85)
s.cyl(0, 1.72, 1.9, .3, .2, D, METAL, 12); s.rod((0, 1.94, 2.0), (0, 2.0, 3.3), .05, D, METAL, n=8); s.rod((0, 2.5, -1.0), (0, 3.4, -1.2), .03, Q, METAL); radar(s, 0, 3.4, -1.2, .7, 2.)
s = engine(new("Abyss hunter"), SEA); P, D, Q, G = AGE[1]; s.loft([(0, .1, -5.2), (0, .2, -3.6), (0, .25, -.5), (0, .2, 2.6), (0, .1, 4.4)], [(.12, .12), (.6, .5), (1.05, .72), (1.1, .6), (.5, .3)], P, METAL, 14, fine=3); s.loft([(0, .8, -1.6), (0, 1.25, -.5), (0, .8, 1.0)], [(.12, .1), (.3, .46), (.08, .08)], D, METAL, 9, fine=2); pane(s, 0, 1.18, -.1, .36, .14, .3, G)
for q in (-1, 1):
    s.loft([(q * .6, .2, 3.6), (q * .95, .15, 4.8), (q * .5, .1, 6.0)], [(.26, .2), (.2, .15), (.03, .03)], P, METAL, 8, fine=3); s.loft([(q * .85, .2, .4), (q * 2.1, .5, -.9), (q * 2.5, .9, -2.2)], [(.6, .09), (.4, .07), (.04, .02)], P, METAL, 8, fine=3); s.blob(q * .55, .55, 3.5, .16, G, GLOW, .8, 9); [s.blob(q * 1.06, .38, -2.6 + i * 1.0, .09, G, GLOW, 1, 7) for i in range(5)]; jet(s, q * .42, .15, -4.6, .22, G); s.loft([(q * .98, .6, -3.0), (q * 1.08, .66, 2.4)], [.05, .05], Q, METAL, 6)
s = engine(new("Phase cutter"), SEA); P, D, Q, G = AGE[2]; s.loft([(0, 1.0, -3.4), (0, 1.2, -1.2), (0, 1.15, 1.6), (0, 1.5, 5.0)], [(.1, .1), (.7, .36), (.5, .3), (.02, .03)], P, METAL, 11, fine=3); s.blob(0, 1.5, -.3, .3, G, GLOW, .8, 11); ring(s, 0, 1.25, -1.9, .95, .04, G, 24); ring(s, 0, 1.25, -2.7, .7, .03, G, 22)
for q in (-1, 1): s.loft([(q * .9, 1.0, 2.6), (q * 1.5, .6, .4), (q * 1.7, .3, -2.2), (q * 1.5, .25, -3.8)], [(.03, .04), (.2, .2), (.18, .16), (.01, .01)], P, METAL, 8, fine=3); s.loft([(q * 1.05, .98, 2.2), (q * 1.56, .74, .2), (q * 1.74, .45, -2.2)], [.03] * 3, G, GLOW, 5, fine=3); s.loft([(q * .45, 1.3, .2), (q * 1.2, 1.9, -1.2), (q * 1.5, 2.6, -2.8)], [(.3, .04), (.22, .03), (.01, .01)], P, METAL, 7, fine=3)
s, P, D, Q, G = capital("Swarm carrier", 0, 13.5, 3.4); R_.append(Z.F.pop()); s.box(0, 1.2, .2, 3.3, .18, 12.0, '4a545e', METAL, top=.97); s.box(0, 1.39, .2, .12, .02, 11.4, G, GLOW); s.box(1.25, 1.38, -2.4, .7, 1.2, 2.6, P, METAL, top=.8); s.box(1.25, 2.2, -1.25, .6, .16, .06, G, GLOW); radar(s, 1.25, 2.9, -2.4, .7)
for q in (-1, 1): [(s.box(q * 1.62, .55, -4.6 + i * 1.25, .1, .5, .8, D, METAL), s.box(q * 1.68, .62, -4.6 + i * 1.25, .03, .07, .66, G, GLOW)) for i in range(8)]
parked(s, Z.F, "Swarm fighter", [(x, z, 0) for x in (-1.0, -.3) for z in (-4.6, -3.3, -2.0, -.7)] + [(.45, 3.2, 0), (-.5, 4.4, 0)], 1.42, .19)
s, P, D, Q, G = capital("Grav carrier", 1, 14.5, 3.2); R_.append(Z.F.pop()); s.v = [np.array(v) + (0, .7, 0) for v in s.v]
for q in (-1, 1): s.add([(q * x, y, z) for y in (1.9, 2.06) for x, z in ((.3, -6.4), (2.6, -5.4), (2.7, 2.6), (.9, 6.6), (.3, 6.6))], [(0, 1, 2, 3, 4), (5, 6, 7, 8, 9)] + [(i, (i + 1) % 5, (i + 1) % 5 + 5, i + 5) for i in range(5)], '39434e', METAL); s.box(q * 1.45, 2.07, -1.0, .07, .02, 8.4, G, GLOW); s.loft([(q * 1.7, .5, -4.6), (q * 1.8, .45, 0), (q * 1.6, .5, 3.8)], [(.3, .2), (.4, .26), (.06, .06)], Q, METAL, 9, fine=2); s.loft([(q * 1.75, .22, -4.0), (q * 1.8, .18, 3.0)], [.07, .05], G, GLOW, 6); jet(s, q * .8, 1.3, -7.2, .4, G)
s.box(0, 2.05, -3.2, .9, 1.3, 2.0, P, METAL, top=.75); s.box(0, 3.0, -2.35, .7, .16, .08, G, GLOW); flatring(s, 0, 3.7, -3.3, .8, .06, Q, 24, METAL); flatring(s, 0, 3.64, -3.3, .8, .03, G, 24); parked(s, Z.F, "Star fighter", [(q * 2.0, z, q * -.25) for q in (-1, 1) for z in (-4.0, -2.4, -.8, .8)], 2.3, .19)
s = engine(new("Phase carrier"), SEA); P, D, Q, G = AGE[2]
for q in (-1, 1): s.loft([(q * 1.0, .6, -6.4), (q * 1.9, .8, -3.0), (q * 1.9, .8, 1.8), (q * .7, .7, 6.8)], [(.1, .2), (.55, .7), (.5, .62), (.03, .05)], P, METAL, 10, fine=3); s.loft([(q * 1.35, 1.15, -4.6), (q * 1.45, 1.2, 1.2), (q * .8, 1.05, 4.8)], [.05] * 3, G, GLOW, 6, fine=3); s.loft([(q * 1.9, 1.3, -3.4), (q * 2.5, 2.6, -4.4), (q * 2.2, 3.7, -5.8)], [(.5, .07), (.34, .05), (.01, .01)], P, METAL, 8, fine=3)
s.add([(x, y, z) for y in (1.34, 1.44) for x, z in ((-1.3, -5.2), (1.3, -5.2), (1.5, 1.4), (.4, 5.6), (-.4, 5.6), (-1.5, 1.4))], [tuple(range(6)), tuple(range(6, 12))] + [(i, (i + 1) % 6, (i + 1) % 6 + 6, i + 6) for i in range(6)], '241f42', METAL)
for i, z in enumerate((3.6, 1.2, -1.2)): ring(s, 0, 2.5, z, 1.35 - i * .05, .06, Q, 26, code=METAL); ring(s, 0, 2.5, z, 1.22 - i * .05, .03, G, 26)
s.blob(0, 2.5, -3.9, .46, '06050d', PLAIN, 1, 14); ring(s, 0, 2.5, -3.9, .66, .04, G, 22, tip=.3); ring(s, 0, 2.5, -3.9, .6, .035, G, 22, tip=-.34); parked(s, Z.F, "Phase fighter", [(-.6, -3.0, 0), (.6, -3.0, 0), (-.6, -.6, 0), (.6, -.6, 0), (0, 2.6, 0)], 1.55, .2)
for a, name in enumerate(("Nanite medics", "Star surgeons", "Void menders")):
    s = new(name); P, D, Q, G = AGE[a]; h, sh, hy = suit(s, a, (-.06, -.36, .3), (.1, -.14, .42), crest=a == 1, bulk=.92); L = ['7dffb0', '8affc0', '9affd0'][a]; cross(s, 0, h + .46, .255, .05, '1f9a6a'); cross(s, 0, h + .5, -.385, .08, '1f9a6a')
    s.box(-.4, h - .06, .3, .2, .24, .3, WHITE, METAL, top=.94); cross(s, -.505, h + .07, .3, .06, '1f9a6a', axis=0); p = (.43, sh - .08, .5); s.blob(*p, .1, L, GLOW, 1, 10)
    if a == 0:
        for i in range(14): t = i * 2.4; s.blob(p[0] + .3 * sin(t), p[1] + .2 * cos(t * 1.7), p[2] + .22 * cos(t), .026, L, GLOW, 1, 5)
    elif a == 1: [ring(s, *p, .2 + .09 * i, .014, [Q, L][i % 2], 18, code=[METAL, GLOW][i % 2], tip=.12 * (1 - i)) for i in range(3)]; s.rod((-.44, 0, .1), (-.44, 2.5, .1), .024, Q, METAL); [s.loft([(-.44 + .1 * sin(k * .9 + e), 1.3 + k * .09, .1 + .1 * cos(k * .9 + e)) for k in range(13)], [.02] * 13, L, GLOW, 5) for e in (0, pi)]
    else: [s.loft([p, (p[0] + .35 * sin(t), p[1] + .5, p[2] + .35 * cos(t)), (p[0] + .6 * sin(t), p[1] + .25, p[2] + .6 * cos(t))], [.03, .02, .004], L, GLOW, 5, fine=3) for t in (.3, 1.6, 2.9, 4.2, 5.5)]; flatring(s, 0, .12, 0, .75, .025, L, 26); [s.loft([(q * .2, sh + .1, -.3), (q * .7, sh + .7, -.5), (q * .8, sh + 1.3, -.4)], [(.18, .03), (.14, .02), (.01, .01)], L, GLASS, 6, fine=3) for q in (-1, 1)]

def done(i):
    """One model, shaded and bound. Each goes to a core of its own, for the plain shading is slow on the big decks."""
    s = R_[i]; finish([s], rays=8 if s.tris() > 12000 else 12); return s
if __name__ == "__main__":
    import multiprocessing as mp
    only = sys.argv[1].split(",") if len(sys.argv) > 1 else None
    print({s.name: s.tris() for s in R_}, len(R_), sum(s.tris() for s in R_), flush=True)
    with mp.get_context("fork").Pool(4) as pool: out = pool.map(done, sorted((i for i in range(len(R_)) if not only or R_[i].name in only), key=lambda i: -R_[i].tris()), chunksize=1)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/ranks.glb"), out)
