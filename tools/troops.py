"""Soldiers, riders, engines and ships. Run: python tools/troops.py. Writes art/troops.glb.

Each figure is one small mesh; src/troops.gd arranges them into formations on the ground. Lengths are in
metres here. People come out a little taller than the houses so that an army reads at a glance.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
S = []
SKIN = ['8c5f42', 'a9754f', '6d4732', 'c08c66']
STEEL, BRONZE, IRON, WOODC, LEATHER = 'aab2b8', 'b98a45', '6f767c', '6b4a2e', '5d4029'
def new(name, seed=1): s = Shape(name, seed); S.append(s); return s

def man(s, coat, legs='4a3b2e', x=0, z=0, y=0, seat=False, skin=0, sleeve=None, skirt=0, hat=None, hatc=None, right=None, left=None, boot='2b211a', armor=None, cape=None, pack=None):
    """right and left are where the hands go, relative to the shoulders."""
    sk = SKIN[skin % 4]; sleeve = sleeve or coat
    hip = y + (.0 if seat else .92)
    for q, ph in ((-1, 0), (1, pi)):
        if seat: s.loft([(x + q * .1, hip + .04, z), (x + q * .27, hip - .05, z + .28), (x + q * .3, hip - .45, z + .2), (x + q * .3, hip - .5, z + .34)], [.1, .1, .07, .05], legs, PLAIN, 6, cols=[legs, legs, boot, boot])
        else:
            s.moving(LEG, hip, ph); s.loft([(x + q * .1, hip + .04, z), (x + q * .115, hip * .53 + y * .47, z + .025), (x + q * .115, y + .1, z), (x + q * .115, y + .02, z + .03)], [(.1, .115), (.078, .088), (.058, .065), (.06, .1)], legs, PLAIN, 7, cols=[legs, legs, boot, boot]); s.still()
    if skirt: s.lathe(x, hip - skirt, z, [(.25, 0), (.2, skirt * .6), (.165, skirt + .1)], coat, PLAIN, 9)
    a = armor or coat
    s.loft([(x, hip - .02, z), (x, hip + .2, z), (x, hip + .42, z + .01), (x, hip + .56, z), (x, hip + .62, z)], [(.16, .12), (.155, .12), (.215, .145), (.17, .105), (.07, .07)], a, METAL if armor else PLAIN, 9)
    s.lathe(x, hip + .02, z, [(.172, 0), (.172, .06)], LEATHER, PLAIN, 9, sz=.8)
    hy = hip + .77; s.blob(x, hy, z + .01, .112, sk, PLAIN, 1.15, 8)
    s.loft([(x, hip + .6, z), (x, hy - .06, z)], [.058, .058], sk, PLAIN, 6)
    sh = hip + .52
    for q, h in ((-1, right or (-.03, -.5, .06)), (1, left or (.03, -.5, .06))):
        p = (x + q * .21, sh, z); e = (p[0] + h[0], p[1] + h[1], p[2] + h[2]); d = sum((i - j) ** 2 for i, j in zip(p, e)) ** .5
        m = ((p[0] + e[0]) / 2 + q * .1 * max(.15, 1 - d / .6), (p[1] + e[1]) / 2 - .16 * max(.1, 1 - d / .6), (p[2] + e[2]) / 2 - .06)
        s.loft([p, m, e], [.068, .052, .042], sleeve, PLAIN, 6, cols=[sleeve, sleeve, sk]); s.blob(*e, .05, sk, PLAIN, 1, 5)
    if armor:
        for q in (-1, 1): s.blob(x + q * .215, sh + .02, z, .09, armor, METAL, .8, 6)
    if cape: s.loft([(x, hip + .56, z - .1), (x, hip + .1, z - .2), (x, hip - .5, z - .3)], [(.18, .02), (.24, .02), (.3, .02)], cape, PLAIN, 6)
    if pack: s.box(x, hip + .1, z - .27, .34, .42, .2, pack, PLAIN)
    c = hatc or '3a2a1e'; t = hy
    if hat is None or hat == 'hair': s.lathe(x, t + .01, z - .015, [(.122, 0), (.115, .08), (.05, .13), (.001, .14)], c, PLAIN, 8)
    elif hat == 'helm': s.lathe(x, t - .02, z, [(.135, 0), (.13, .08), (.09, .16), (.001, .2)], c, METAL, 9); s.box(x, t - .06, z - .1, .2, .1, .05, c, METAL)
    elif hat == 'crest': s.lathe(x, t - .02, z, [(.135, 0), (.13, .08), (.09, .15), (.001, .18)], c, METAL, 9); s.loft([(x, t + .1, z + .15), (x, t + .24, z), (x, t + .08, z - .2)], [(.025, .06)] * 3, 'a5302a', PLAIN, 5)
    elif hat == 'great': s.cyl(x, t - .12, z, .14, .28, c, METAL, 9); s.box(x, t + .02, z + .135, .2, .025, .02, '15120f')
    elif hat == 'cone': s.lathe(x, t + .04, z, [(.27, 0), (.12, .08), (.001, .17)], c, THATCH, 10)
    elif hat == 'hood': s.lathe(x, t - .12, z - .01, [(.15, 0), (.145, .14), (.09, .24), (.001, .29)], c, PLAIN, 8)
    elif hat == 'tricorn': s.lathe(x, t + .05, z, [(.21, .03), (.14, 0), (.12, .1), (.001, .12)], c, PLAIN, 6)
    elif hat == 'shako': s.cyl(x, t + .05, z, .115, .22, c, PLAIN, 9, .13); s.box(x, t + .05, z + .13, .18, .015, .09, '15120f')
    elif hat == 'bowl': s.lathe(x, t + .0, z, [(.165, 0), (.14, .05), (.12, .11), (.001, .16)], c, PLAIN, 10)
    elif hat == 'feather':
        s.lathe(x, t + .02, z, [(.122, 0), (.115, .06)], c, PLAIN, 8)
        for i in range(5): a = (i - 2) * .35; s.loft([(x, t + .08, z - .05), (x + sin(a) * .28, t + .1 + cos(a) * .3, z - .1)], [(.03, .01), (.012, .005)], ['c23b2a', '2f7f6a', 'd9a632'][i % 3], PLAIN, 4)
    return hip, sh

def spear(s, x, y, z, L=2.3, tip=STEEL, lean=0): s.rod((x, y, z - lean * .5), (x, y + L, z + lean), .02, WOODC, WOOD, .016); s.loft([(x, y + L, z + lean), (x, y + L + .08, z + lean * 1.05), (x, y + L + .28, z + lean * 1.15)], [.012, (.05, .014), .002], tip, METAL, 4)
def sword(s, a, b, c=STEEL): s.loft([a, tuple(i + (j - i) * .18 for i, j in zip(a, b))], [.022, .022], LEATHER, PLAIN, 4); s.loft([tuple(i + (j - i) * .2 for i, j in zip(a, b)), b], [(.035, .01), (.012, .004)], c, METAL, 4)
def round_shield(s, x, y, z, r, c, rim=BRONZE):
    with s.push(x, y, z, 0, 1, pi / 2): s.lathe(0, 0, 0, [(r, 0), (r * .8, .05), (.001, .09)], c, PLAIN, 12); s.lathe(0, -.01, 0, [(r * 1.04, 0), (r * 1.04, .035), (r * .9, .045)], rim, METAL, 12); s.lathe(0, .06, 0, [(r * .22, 0), (.001, .07)], rim, METAL, 8)
def gun(s, x, y, z, L=1.3, c='2b2f33', wood=WOODC, tilt=.35): s.loft([(x, y - .1, z - L * .3), (x, y, z), (x, y + L * .3 * tilt, z + L * .35)], [(.03, .06), (.025, .035), (.02, .025)], wood, WOOD, 5); s.rod((x, y + .02, z), (x, y + L * .65 * tilt, z + L * .72), .017, c, METAL)
def wheel(s, x, y, z, r, c=WOODC, w=.08, n=12, spokes=6):
    with s.push(x, y, z, 0, 1, 0, pi / 2):
        for i in range(n):
            a, b = tau * i / n, tau * (i + 1) / n; s.rod((r * sin(a), 0, r * cos(a)), (r * sin(b), 0, r * cos(b)), w * .5, c, WOOD, n=4)
        for i in range(spokes): a = tau * i / spokes; s.rod((0, 0, 0), (r * sin(a), 0, r * cos(a)), w * .3, c, WOOD, n=4)
        s.cyl(0, -w, 0, r * .16, w * 2, c, WOOD, 7)

def horse(s, coat, x=0, z=0, mane='1d1612', barding=None):
    H = 1.42
    s.loft([(x, 1.14, z - .8), (x, 1.17, z - .62), (x, 1.13, z - .2), (x, 1.12, z + .2), (x, 1.2, z + .58), (x, 1.3, z + .74)], [(.09, .12), (.25, .29), (.25, .29), (.25, .3), (.2, .27), (.1, .16)], barding or coat, PLAIN if barding else FUR, 11, fine=2)
    s.loft([(x, 1.2, z + .58), (x, 1.55, z + .85), (x, 1.84, z + 1.0)], [(.13, .22), (.1, .15), (.08, .1)], coat, FUR, 8, fine=2)
    s.loft([(x, 1.88, z + .94), (x, 1.84, z + 1.1), (x, 1.68, z + 1.32), (x, 1.58, z + 1.45)], [(.075, .09), (.09, .11), (.06, .075), (.05, .05)], coat, FUR, 8)
    for q in (-1, 1): s.loft([(x + q * .05, 1.94, z + .98), (x + q * .065, 2.07, z + .97)], [.03, .004], coat, FUR, 4)
    s.loft([(x, 1.98, z + .96), (x, 1.72, z + .74), (x, 1.4, z + .52)], [(.02, .06), (.025, .1), (.02, .05)], mane, FUR, 5)
    s.loft([(x, 1.26, z - .8), (x, 1.05, z - .95), (x, .55, z - .95)], [.045, .06, .02], mane, FUR, 5)
    for q, f, ph in ((-1, 1, 0), (1, 1, pi), (-1, -1, pi), (1, -1, 0)):
        zz = z + (.5 if f > 0 else -.6); s.moving(LEG, 1.1, ph); xx = x + q * .15
        s.loft([(xx, 1.12, zz), (xx, .62, zz + (.02 if f > 0 else .06)), (xx, .3, zz - (.0 if f > 0 else .1)), (xx, .02, zz)], [(.1, .15), (.06, .08), (.04, .045), (.06, .07)], coat, FUR, 6, cols=[coat, coat, mane, '1c1512']); s.still()
    s.box(x, 1.4, z - .22, .44, .05, .5, LEATHER, PLAIN)

def rider(s, coat, mount, **k): horse(s, mount, barding=k.pop('barding', None)); return man(s, coat, y=1.45, z=-.05, seat=True, **k)

# People of peace
s = new("Hunter"); man(s, '8a6a48', '7a5c3e', skirt=.28, hat='hair', right=(-.12, -.18, .28), sleeve=SKIN[0]); spear(s, -.33, .15, .28, 2.0, '8d8d86'); s.loft([(0, 1.5, -.12), (0, 1.1, -.18)], [(.2, .05), (.16, .04)], 'c0a27c', FUR, 7)
s = new("Huntress"); man(s, '9c7a55', '6b5038', skin=1, skirt=.34, hat='hair', hatc='1f1712', right=(-.05, -.25, .3), left=(.12, -.05, .42), sleeve=SKIN[1]); s.loft([(.33, .95, .42), (.33, 1.42, .55), (.33, 1.9, .42)], [.015, .022, .012], WOODC, WOOD, 4, fine=3)
s = new("Scout"); man(s, '4f5d3c', '5b4631', hat='hood', hatc='43502f', right=(-.12, -.18, .28), cape='3f4a2c', left=(.05, .2, .25)); s.rod((-.33, .02, .28), (-.33, 1.9, .28), .02, WOODC, WOOD)
s = new("Settler"); man(s, 'a88a5e', '5a4632', skin=1, hat='cone', hatc='c9ab6a', right=(-.1, -.2, .26), pack='7d5f3f'); s.rod((-.31, .02, .26), (-.31, 1.7, .26), .02, WOODC, WOOD)
s = new("Settler woman"); man(s, '8f4f3a', '8f4f3a', skin=0, skirt=.72, hat='hood', hatc='d8c39a', left=(-.12, -.28, .24), right=(.12, -.28, .24)); s.lathe(0, 1.12, .3, [(.12, 0), (.2, .16), (.18, .18)], 'b08d55', THATCH, 9)
s = new("Worker"); man(s, 'b59a6a', '4c4034', skin=2, hat='bowl', hatc='c7a866', right=(-.05, .05, .25), left=(-.05, -.25, .25)); s.rod((-.26, 1.55, .3), (.12, .95, .22), .02, WOODC, WOOD); s.box(-.3, 1.52, .3, .1, .1, .3, IRON, METAL)
s = new("Handcart"); s.box(0, .55, 0, .8, .1, 1.3, WOODC, WOOD)
for q in (-1, 1): s.box(q * .4, .6, 0, .05, .3, 1.3, WOODC, WOOD); wheel(s, q * .5, .45, 0, .45, WOODC, .07); s.rod((q * .35, .6, .6), (q * .3, .85, 1.4), .025, WOODC, WOOD)
for i in range(4): s.blob(-.2 + .4 * (i % 2), .85, -.35 + .6 * (i // 2), .24, ['b89a66', '8c6c44', 'a5502f', 'c7b48b'][i], PLAIN, .9)
s = new("Merchant"); man(s, '7a3d6b', '4b3527', skin=1, skirt=.6, hat='bowl', hatc='e0c987', cape='c28b3a', right=(-.1, -.2, .26)); s.rod((-.31, .02, .26), (-.31, 1.8, .26), .02, WOODC, WOOD)
s = new("Packhorse"); horse(s, '7a5638')
for q in (-1, 1): s.blob(q * .36, 1.1, -.2, .3, 'b4965f' if q > 0 else 'a5502f', PLAIN, 1.0)
s.box(0, 1.42, -.2, .5, .22, .7, '6b8a8f', PLAIN)
s = new("Priest"); man(s, 'e4dcc6', 'e4dcc6', skin=1, skirt=.8, hat='hood', hatc='e4dcc6', right=(-.1, -.1, .28)); s.rod((-.31, .02, .28), (-.31, 2.1, .28), .022, 'caa24a', METAL); s.blob(-.31, 2.18, .28, .1, 'e8c55a', METAL, 1)
s = new("Noble"); man(s, '3c4f8f', '2c2f45', skirt=.5, hat='bowl', hatc='d9b04a', cape='8e2c3a', right=(-.05, -.3, .25), left=(.05, -.1, .35))
# Foot
def foot(name, *a, **k): s = new(name, len(S)); s.tag = man(s, *a, **k); return s
s = foot("Spearman", '9c5a3c', '6b4a34', skirt=.24, hat='hair', right=(-.1, -.1, .22), left=(.0, -.3, .26)); spear(s, -.31, .1, .22, 2.2, BRONZE, .1); round_shield(s, .26, 1.18, .32, .36, 'b8854a', WOODC)
s = foot("Hoplite", '8e2f28', 'a9754f', skirt=.26, hat='crest', hatc=BRONZE, armor=BRONZE, right=(-.1, -.05, .22), left=(.0, -.28, .26)); spear(s, -.31, .1, .22, 2.4, STEEL, .1); round_shield(s, .26, 1.18, .33, .42, '8e2f28', BRONZE)
s = foot("Legionary", 'a12f28', 'a9754f', skirt=.3, hat='crest', hatc=STEEL, armor=STEEL, right=(-.08, -.24, .28), left=(.0, -.28, .26)); sword(s, (-.3, 1.2, .28), (-.3, 1.62, .55)); s.loft([(.1, 1.15, .4), (.26, 1.15, .46), (.44, 1.15, .4)], [(.5, .02), (.5, .03), (.5, .02)], 'a12f28', PLAIN, 6, up=(0, 0, 1)); s.blob(.26, 1.15, .5, .08, BRONZE, METAL)
s = foot("Swordsman", '37506e', '3b332c', skin=3, hat='helm', hatc=IRON, armor=IRON, skirt=.32, right=(-.08, -.1, .3), left=(.0, -.28, .24)); sword(s, (-.3, 1.34, .3), (-.34, 2.15, .52)); round_shield(s, .26, 1.18, .31, .33, '37506e', IRON)
s = foot("Samurai", '7c2430', '2b2622', skin=3, hat='helm', hatc='2a2226', armor='7c2430', skirt=.36, right=(.08, -.2, .34), left=(-.16, -.24, .3)); sword(s, (-.12, 1.2, .33), (-.3, 2.1, .62)); s.loft([(-.16, 2.0, .06), (0, 1.9, .12), (.16, 2.0, .06)], [.01, .022, .01], 'd9b04a', METAL, 4)
s = foot("Tribal", 'd6a64a', SKIN[2], skin=2, sleeve=SKIN[2], skirt=.3, hat='feather', hatc='8a5a2a', right=(-.1, -.05, .25), left=(.0, -.28, .26)); spear(s, -.31, .35, .25, 1.6, STEEL, .25); s.loft([(.26, .72, .33), (.26, 1.15, .36), (.26, 1.58, .33)], [(.03, .02), (.24, .03), (.03, .02)], 'e6dcc4', PLAIN, 8, fine=3); s.box(.26, .85, .37, .05, .6, .02, '3a2a1e')
s = foot("Pikeman", '6a6f3a', '7a3b2a', hat='bowl', hatc=STEEL, armor=STEEL, right=(-.05, -.05, .25), left=(-.3, -.3, .3)); spear(s, -.27, .1, .28, 4.2, STEEL, .35)
s = foot("Archer", '4c6a3d', '5a4632', skin=1, skirt=.26, hat='hood', hatc='3f5a33', left=(.1, .0, .5), right=(.12, .0, .2)); s.loft([(.31, .75, .42), (.31, 1.42, .62), (.31, 2.1, .42)], [.012, .026, .012], WOODC, WOOD, 4, fine=3); s.rod((.31, .77, .42), (.31, 2.08, .42), .004, 'e8e0cc'); s.rod((.0, 1.44, .2), (.31, 1.44, .9), .01, WOODC); s.cyl(-.12, 1.15, -.22, .07, .5, LEATHER, PLAIN, 6)
s = foot("Crossbowman", '7a4a2c', '40372f', hat='bowl', hatc=IRON, armor='7d6a4c', right=(.1, -.22, .3), left=(-.12, -.18, .42)); s.rod((0, 1.2, .2), (0, 1.26, .85), .03, WOODC, WOOD); s.loft([(-.36, 1.2, .62), (0, 1.26, .8), (.36, 1.2, .62)], [.012, .024, .012], IRON, METAL, 4, fine=2)
s = foot("Musketeer", '2f4a86', 'd8d2c0', hat='tricorn', hatc='231c18', right=(.02, -.22, .26), left=(-.2, -.12, .46), skirt=.28); gun(s, -.05, 1.24, .28, 1.5); s.box(0, 1.1, .13, .06, .42, .03, 'e8e2d2')
s = foot("Rifleman", '8e2c2a', '2e3440', hat='shako', hatc='1f1c1c', right=(.02, -.22, .26), left=(-.2, -.12, .46), pack='4a3b2c'); gun(s, -.05, 1.24, .28, 1.5); s.box(0, 1.1, .13, .06, .42, .03, 'e8e2d2')
s = foot("Trooper", '5a6142', '4c5238', hat='bowl', hatc='474d35', right=(.02, -.2, .26), left=(-.2, -.12, .42), pack='3f4430', boot='231d18'); gun(s, -.05, 1.24, .28, 1.05, '1f2224', '1f2224', .15)
s = foot("Missileer", '6a6e58', '555a48', hat='bowl', hatc='50553f', right=(.1, .02, .22), left=(-.25, -.1, .35), boot='231d18'); s.rod((-.2, 1.6, -.6), (-.2, 1.66, .75), .075, '3d4334', METAL, n=8); s.lathe(-.2, 1.58, .75, [(.09, 0), (.001, .16)], '9a3b2a', METAL, 7)
s = new("Mech"); 
for q, ph in ((-1, 0), (1, pi)): s.moving(LEG, 1.5, ph); s.loft([(q * .38, 1.5, 0), (q * .45, .95, .22), (q * .45, .42, -.12), (q * .45, .06, .05)], [(.17, .2), (.14, .17), (.1, .12), (.2, .28)], '7d8790', METAL, 7); s.still()
s.box(0, 1.45, 0, .95, .3, .62, '3b444c', METAL); s.box(0, 1.75, -.02, 1.15, .75, .8, '8a959d', METAL, top=.8); s.box(0, 2.05, .36, .52, .22, .14, '6fe0ff', GLOW); s.box(0, 2.5, -.1, .4, .18, .4, '3b444c', METAL)
for q in (-1, 1): s.blob(q * .74, 2.28, 0, .25, '8a959d', METAL, .9, 8); s.loft([(q * .78, 2.2, 0), (q * .84, 1.75, .12), (q * .8, 1.6, .6)], [.12, .11, .1], '59646c', METAL, 7); s.rod((q * .8, 1.6, .5), (q * .8, 1.6, 1.15), .055, '22272b', METAL, n=7)
# Mounted
s = new("Horseman"); rider(s, '6d4a2c', '7b5233', skin=1, hat='helm', hatc=IRON, right=(-.12, -.1, .3), left=(-.02, -.25, .36)); spear(s, -.33, 1.1, .3, 2.0, IRON, .35); round_shield(s, .34, 1.95, .2, .28, '8e4b2a', IRON)
s = new("Companion"); rider(s, 'b8b0a0', '4a3020', hat='crest', hatc=BRONZE, armor=BRONZE, cape='a5782a', right=(-.12, -.1, .3), left=(-.02, -.25, .36)); spear(s, -.33, 1.0, .3, 3.0, STEEL, .5)
s = new("Mandekalu"); rider(s, 'e2d9c2', '8d6a48', skin=2, hat='hood', hatc='e8c55a', cape='2f6a52', right=(-.12, -.1, .3), left=(-.02, -.25, .36)); spear(s, -.33, 1.1, .3, 2.3, STEEL, .3); round_shield(s, .34, 1.95, .2, .33, 'c08c3c', WOODC)
s = new("Knight"); rider(s, STEEL, '3a2f2a', hat='great', hatc=STEEL, armor=STEEL, barding='8e2c3a', right=(-.12, -.18, .3), left=(-.02, -.25, .36)); s.rod((-.33, 1.72, -.5), (-.3, 2.1, 2.3), .035, 'd8cfb8', WOOD, .015); s.loft([(.36, 2.25, .22), (.38, 1.95, .28), (.36, 1.55, .22)], [(.2, .02), (.18, .03), (.01, .01)], 'd9b04a', PLAIN, 7, up=(0, 0, 1))
s = new("Horse archer"); rider(s, '8b5a35', 'a37a4a', skin=1, hat='hood', hatc='5d3a24', left=(.1, .0, .46), right=(.12, .0, .2)); s.loft([(.31, 1.5, .4), (.31, 1.97, .58), (.31, 2.45, .4)], [.012, .026, .012], WOODC, WOOD, 4, fine=3); s.rod((0, 1.98, .15), (.31, 1.98, .85), .01, WOODC)
s = new("Hussar"); rider(s, '27508a', '5c3a26', hat='shako', hatc='1f1c1c', cape='8e2c2a', right=(-.1, .25, .2), left=(-.02, -.25, .36)); sword(s, (-.31, 2.24, .2), (-.36, 3.0, .45))
s = new("Chariot")
for q in (-.4, .4): horse(s, '6e4a30' if q < 0 else '8a6a4c', x=q, z=1.1)
s.rod((0, .7, -.6), (0, 1.15, 1.6), .04, WOODC, WOOD); s.box(0, .62, -1.1, 1.1, .08, .95, WOODC, WOOD); s.box(0, .7, -.64, 1.1, .7, .06, 'b8854a', PLAIN)
for q in (-1, 1): s.box(q * .54, .7, -.95, .05, .55, .6, 'b8854a', PLAIN); wheel(s, q * .7, .6, -1.1, .58, WOODC, .08)
man(s, '9c5a3c', y=.7, x=-.25, z=-1.0, hat='helm', hatc=BRONZE, right=(.02, -.25, .35), left=(.02, -.25, .35)); man(s, 'd8c39a', y=.7, x=.28, z=-1.15, hat='helm', hatc=BRONZE, left=(.05, 0, .4), right=(-.05, .1, .15)); spear(s, .02, 1.3, -.9, 1.9, BRONZE, .4)
# Engines
def carriage(s, r=.5, w=1.0):
    for q in (-1, 1): wheel(s, q * w * .5, r, 0, r)
    s.rod((-w * .5, r, 0), (w * .5, r, 0), .05, WOODC, WOOD)
s = new("Catapult")
for q in (-1, 1):
    s.box(q * .5, .45, 0, .14, .16, 2.4, WOODC, WOOD); s.rod((q * .5, .5, .2), (q * .5, 1.6, .5), .06, WOODC, WOOD); s.rod((q * .5, .5, 1.1), (q * .5, 1.6, .5), .05, WOODC, WOOD)
    for zz in (-.8, .8): wheel(s, q * .68, .38, zz, .36, WOODC, .1)
s.rod((-.6, 1.6, .5), (.6, 1.6, .5), .07, WOODC, WOOD); s.box(0, .42, -1.0, 1.0, .12, .14, WOODC, WOOD); s.loft([(0, .65, .5), (0, 1.3, -.4), (0, 1.75, -1.1)], [.07, .06, .05], '80592f', WOOD, 6); s.lathe(0, 1.72, -1.2, [(.04, 0), (.2, .1), (.18, .12)], '80592f', WOOD, 8); s.blob(0, 1.88, -1.2, .15, '8d8d86', STONE)
s = new("Trebuchet")
for q in (-1, 1): s.box(q * .7, .1, 0, .16, .18, 3.0, WOODC, WOOD); s.rod((q * .7, .2, -1.1), (q * .45, 3.1, 0), .08, WOODC, WOOD); s.rod((q * .7, .2, 1.1), (q * .45, 3.1, 0), .08, WOODC, WOOD)
s.box(0, .1, 0, 1.5, .14, .2, WOODC, WOOD); s.rod((-.6, 3.05, 0), (.6, 3.05, 0), .08, WOODC, WOOD); s.loft([(0, 2.3, 1.1), (0, 3.05, 0), (0, 5.2, -2.6)], [.12, .11, .05], '80592f', WOOD, 6); s.box(0, 1.3, 1.1, .7, .9, .7, '5b4a3a', WOOD, top=1.15)
s = new("Cannon"); carriage(s, .52, .95); s.loft([(0, .78, -.55), (0, .8, -.4), (0, .95, .4), (0, 1.08, 1.05), (0, 1.1, 1.12)], [.1, .19, .16, .12, .15], '3c4043', METAL, 10); s.loft([(0, .65, .2), (0, .5, -.6), (0, .1, -1.6)], [(.2, .1), (.17, .1), (.12, .08)], WOODC, WOOD, 6)
s = new("Howitzer"); carriage(s, .5, 1.15); s.rod((0, .95, -.6), (0, 1.75, 2.1), .1, '4d5440', METAL, .075, 9); s.box(0, .55, .1, 1.3, .95, .06, '5a6142', METAL)
for q in (-1, 1): s.loft([(q * .2, .6, 0), (q * .7, .1, -1.9)], [.08, .06], '4d5440', METAL, 5)
def tracks(s, w, L, h, c):
    for q in (-1, 1):
        s.loft([(q * w, h * .55, -L * .5), (q * w, h * .5, -L * .38), (q * w, h * .5, L * .38), (q * w, h * .6, L * .5)], [(.2, h * .25), (.24, h * .5), (.24, h * .5), (.2, h * .25)], '2a2a28', METAL, 8)
        for i in range(5): 
            with s.push(q * (w + .22), h * .42, -L * .34 + i * L * .17, 0, 1, 0, pi / 2): s.cyl(0, -.05, 0, h * .3, .1, c, METAL, 9)
s = new("Tank"); c = '5f6a45'; tracks(s, 1.05, 4.4, .95, c); s.box(0, .5, -.1, 1.9, .6, 4.1, c, METAL, top=.88); s.lathe(0, 1.08, -.3, [(.85, 0), (.8, .35), (.6, .52), (.001, .55)], c, METAL, 10, sz=1.15); s.rod((0, 1.38, .4), (0, 1.45, 3.1), .085, '3d4430', METAL, .07, 8); s.cyl(-.3, 1.55, -.5, .22, .14, c, METAL, 8)
s = new("Battle tank"); c = '8a7f62'; tracks(s, 1.25, 5.4, .95, c); s.box(0, .55, -.1, 2.7, .5, 5.0, c, METAL, top=.9); s.box(0, 1.05, -.5, 2.2, .55, 2.6, c, METAL, top=.72); s.rod((0, 1.35, .7), (0, 1.42, 4.2), .095, '4d4838', METAL, .075, 8); s.box(.5, 1.6, -.6, .4, .2, .5, '4d4838', METAL)
s = new("Rocket truck"); c = '5a6142'; s.box(0, .6, 0, 1.5, .3, 4.4, '3a3f2e', METAL); s.box(0, .85, 1.55, 1.5, 1.1, 1.2, c, METAL, top=.86); s.box(0, 1.35, 2.13, 1.2, .4, .1, '1c2a33', GLASS)
for zz in (-1.6, -.7, 1.5):
    for q in (-1, 1):
        with s.push(q * .72, .42, zz, 0, 1, 0, pi / 2): s.cyl(0, -.14, 0, .42, .28, '1e1e1d', PLAIN, 11)
with s.push(0, 1.15, -.9, 0, 1, -.42):
    for i in range(8): s.rod((-.5 + .33 * (i % 4), .15 + .33 * (i // 4), -1.2), (-.5 + .33 * (i % 4), .15 + .33 * (i // 4), 1.4), .14, '4d5440', METAL, n=8)
s = new("Missile"); s.box(0, .1, 0, 1.6, .25, 1.6, '50555a', METAL); s.lathe(0, .4, 0, [(.42, 0), (.42, 3.6), (.3, 4.3), (.001, 4.9)], 'dfe3e4', METAL, 14); s.lathe(0, 1.0, 0, [(.43, 0), (.43, .25)], 'b23a2c', PLAIN, 14); s.lathe(0, 3.3, 0, [(.43, 0), (.43, .25)], 'b23a2c', PLAIN, 14)
for i in range(4):
    with s.push(0, 0, 0, i * pi / 2): s.box(.6, .4, 0, .5, .8, .06, '7c858b', METAL, top=.7)
s.rod((1.1, .1, 0), (1.1, 4.4, 0), .09, 'a5483a', METAL); s.rod((1.1, 3.6, 0), (.4, 3.6, 0), .06, 'a5483a', METAL)
# Ships: bow towards +z, waterline at zero.
def hull(s, L, W, H, c, deck='a5804f', bow=.5, stern=.3, code=WOOD, n=12, trim=None):
    P = []; R = []
    for i in range(9):
        f = i / 8; z = -L / 2 + L * f; w = W / 2 * (1 - abs(2 * f - .85) ** 2.6 * (.82 if f > .43 else .35)); w = max(w, .04)
        P.append((z, w, H * (1 + bow * max(0, f - .55) ** 2 * 5 + stern * max(0, .4 - f) ** 2 * 6)))
    v = []; cc = []
    for z, w, h in P:
        for q, y in ((-1, 1), (-1.04, .45), (-.55, -.25), (.55, -.25), (1.04, .45), (1, 1)): v.append((q * w, h * y if y > 0 else H * y, z)); cc.append(hexcol(trim if trim and abs(y - 1) < .01 else c))
    f = []
    for i in range(8):
        for k in range(5): f.append((i * 6 + k, i * 6 + k + 1, i * 6 + k + 7, i * 6 + k + 6))
        f.append((i * 6 + 5, i * 6, i * 6 + 6, i * 6 + 11))
    f += [tuple(range(6))[::-1], tuple(range(48, 54))]; s.add(v, f, c, code, cols=cc)
    for (z0, w0, h0), (z1, w1, h1) in zip(P, P[1:]): s.sheet([(-w0 * .9, h0 + .01, z0), (w0 * .9, h0 + .01, z0), (w1 * .9, h1 + .01, z1), (-w1 * .9, h1 + .01, z1)], [(0, 1, 2, 3)], deck, code, (0, 1, 0))
    return P
def sail(s, x, y, z, w, h, c, belly=.35, stripe=None):
    v = []; f = []; cc = []
    for r in range(5):
        for k in range(7): u = k / 6 - .5; t = r / 4; v.append((x + w * u * (1 - .12 * t), y + h * t, z + belly * (1 - 4 * u * u) * sin(pi * (.25 + .6 * (1 - t))))); cc.append(hexcol(stripe if stripe and k % 2 else c))
    for r in range(4):
        for k in range(6): i = r * 7 + k; f.append((i, i + 1, i + 8, i + 7))
    s.add(v, f, c, PLAIN, cols=cc, sheet=True); s.add([(a, b, d - .03) for a, b, d in v], [q[::-1] for q in f], c, PLAIN, cols=cc, sheet=True); s.rod((x - w * .5, y + h, z), (x + w * .5, y + h, z), .05, WOODC, WOOD)
def oars(s, n, L, W, y):
    for i in range(n):
        for q in (-1, 1): z = -L / 2 + L * i / (n - 1); s.rod((q * W * .4, y, z), (q * (W * .5 + 1.1), -.1, z - .35), .03, 'b8925c', WOOD)
s = new("Galley"); hull(s, 8, 1.7, .8, '7a4a2a', trim='c08c3c', bow=.7, stern=1); s.rod((0, .7, .4), (0, 4.0, .4), .08, WOODC, WOOD); sail(s, 0, 1.9, .45, 3.0, 1.9, 'e6d8b6', stripe='b5432f'); oars(s, 7, 4.8, 1.7, .75); s.loft([(0, .1, 3.8), (0, .05, 4.9)], [.14, .03], BRONZE, METAL, 6)
s = new("Longship"); hull(s, 8.4, 1.6, .7, '5e3d24', trim='caa24a', bow=1.5, stern=1.5); s.rod((0, .6, 0), (0, 3.9, 0), .08, WOODC, WOOD); sail(s, 0, 1.6, .05, 3.2, 2.0, 'e8e0cc', stripe='9a2c28'); s.loft([(0, 1.5, 3.9), (0, 2.4, 4.2), (0, 2.6, 4.6)], [.1, .09, .05], 'caa24a', WOOD, 6)
for i in range(8):
    for q in (-1, 1):
        with s.push(q * .82, .72, -2.4 + i * .68, q * pi / 2, 1, pi / 2): s.lathe(0, 0, 0, [(.3, 0), (.001, .1)], ['b5432f', 'd9b04a', '37506e'][i % 3], PLAIN, 9)
s = new("Canoe")
for q in (-.75, .75): 
    with s.push(q): hull(s, 6.4, .6, .5, '6b4426', bow=1, stern=1)
s.box(0, .5, 0, 1.6, .08, 2.2, 'b8925c', WOOD); s.rod((0, .5, .4), (0, 3.6, .4), .06, WOODC, WOOD); s.add([(0, .8, .45), (0, 3.6, .45), (.35, 2.6, -1.4), (.03, .8, .45), (.03, 3.6, .45), (.38, 2.6, -1.4)], [(0, 1, 2), (5, 4, 3)], 'd8b878', PLAIN, sheet=True); [man(s, 'b5432f', SKIN[1], y=.45, x=x, z=z, skin=1, sleeve=SKIN[1]) for x, z in ((-.3, -.6), (.4, .2))]
s = new("Galleon"); hull(s, 9.5, 2.5, 1.5, '6b452a', trim='caa24a', bow=.5, stern=1.2); s.box(0, 1.6, -3.9, 2.0, 1.0, 1.7, '7d5230', WOOD, top=.9); s.box(0, 1.9, -4.78, 1.5, .4, .06, 'ffd98a', GLOW)
for z, h in ((2.6, 5.2), (0, 6.3), (-2.9, 4.8)): s.rod((0, 1.2, z), (0, h + .7, z), .1, WOODC, WOOD, .05); sail(s, 0, 2.5, z + .1, 3.4, (h - 2.5) * .55, 'eee4cc', .5); sail(s, 0, 2.6 + (h - 2.5) * .56, z + .1, 2.6, (h - 2.5) * .42, 'eee4cc', .4)
s.rod((0, 1.9, 4.5), (0, 2.9, 6.3), .07, WOODC, WOOD)
for i in range(6):
    for q in (-1, 1): s.box(q * 1.22, .75, -2.6 + i * .95, .12, .26, .3, '241a14')
s = new("Ironclad"); hull(s, 9.5, 2.3, 1.0, '3f4448', '8a6f4c', .25, .1, METAL, trim='b23a2c'); s.box(0, 1.0, -.2, 1.7, .9, 4.0, '565d62', METAL, top=.85); s.cyl(0, 1.8, -.4, .3, 1.9, '26282a', METAL, 10); s.cyl(0, 3.2, -.4, .32, .2, 'b23a2c', METAL, 10)
for z in (2.7, -3.1): s.cyl(0, 1.0, z, .6, .45, '565d62', METAL, 10); s.rod((0, 1.25, z), (0, 1.4, z + (1.5 if z > 0 else -1.5)), .09, '26282a', METAL)
for z in (1.6, -2): s.rod((0, 1.5, z), (0, 4.4, z), .06, WOODC, WOOD)
def warship(name, L, W, guns, c='7d8a94'):
    s = new(name); hull(s, L, W, 1.0, c, '66727b', .4, .05, METAL); s.box(0, 1.0, 0, W * .62, .8, L * .32, c, METAL, top=.9); s.box(0, 1.8, L * .06, W * .5, .8, L * .12, mix(c, 'ffffff', .12), METAL, top=.85); s.box(0, 2.2, L * .118, W * .42, .22, .06, '1c2a33', GLASS); s.rod((0, 2.6, L * .03), (0, 4.4, L * .03), .07, '4d565d', METAL); s.box(0, 3.7, L * .03, 1.0, .08, .1, '4d565d', METAL)
    for z in (-.03, -.12): s.cyl(0, 1.7, L * z, .3, 1.2, '4d565d', METAL, 9)
    for z, y in guns:
        s.box(0, y, L * z, W * .4, .42, W * .5, mix(c, '000000', .12), METAL, top=.8)
        for q in (-.18, 0, .18) if len(guns) > 2 else (0,): s.rod((q * W * .6, y + .25, L * z), (q * W * .6, y + .45, L * (z + (.13 if z > 0 else -.13))), .055, '3a4147', METAL)
warship("Destroyer", 11, 1.9, [(.3, 1.0), (-.32, 1.0)]); warship("Battleship", 13.5, 2.7, [(.3, 1.0), (.21, 1.45), (-.32, 1.0)], '6d7880')
s = new("Submarine"); s.loft([(0, .1, -5), (0, .15, -3.6), (0, .2, 0), (0, .2, 3.4), (0, .15, 4.7), (0, .12, 5)], [.1, .6, .85, .8, .42, .05], '2f3a42', METAL, 12, fine=2); s.box(0, .85, .8, .5, 1.0, 1.6, '2f3a42', METAL, top=.8); s.rod((0, 1.8, .8), (0, 2.5, .8), .05, '4d565d', METAL); s.box(0, .1, -4.6, 2.2, .08, .6, '2f3a42', METAL)
# Aircraft, nose towards +z
def wing(s, y, z, span, chord, sweep, c, t=.09): 
    for q in (-1, 1): s.loft([(q * .2, y, z), (q * span / 2, y + .06, z - sweep)], [(chord / 2, t), (chord * .22, t * .4)], c, METAL, 8, up=(0, 1, 0))
s = new("Fighter"); c = '6d7a58'; s.loft([(0, 0, -3.2), (0, .05, -1.5), (0, .08, .8), (0, .02, 2.0), (0, 0, 2.3)], [(.06, .12), (.3, .36), (.42, .48), (.38, .4), (.12, .12)], c, METAL, 11, fine=2); wing(s, -.1, .7, 6.4, 1.5, .2, c); wing(s, .1, -2.8, 2.4, .8, .15, c, .05); s.loft([(0, .1, -3.1), (0, 1.0, -3.2)], [(.05, .45), (.03, .22)], c, METAL, 6); s.loft([(0, .4, -.5), (0, .62, .2), (0, .42, .9)], [.1, .22, .1], '9fd0e0', GLASS, 8); s.lathe(0, 0, 2.32, [(.001, -.04), (.95, 0), (.001, .04)], 'cfd6d8', METAL, 3)
s = new("Bomber"); c = '7c8468'; s.loft([(0, 0, -5), (0, .1, -2.5), (0, .1, 1.5), (0, 0, 3.8), (0, 0, 4.1)], [(.1, .15), (.45, .5), (.62, .66), (.5, .5), (.2, .2)], c, METAL, 12, fine=2); wing(s, .15, .8, 11, 2.2, .5, c, .13); wing(s, .2, -4.5, 4.2, 1.1, .3, c, .06); s.loft([(0, .2, -4.7), (0, 1.7, -5)], [(.06, .7), (.03, .35)], c, METAL, 6); s.loft([(0, .5, 1.9), (0, .72, 2.5), (0, .4, 3.3)], [.15, .3, .15], '9fd0e0', GLASS, 8)
for x in (-3.4, -1.8, 1.8, 3.4): s.loft([(x, .1, .2), (x, .1, 1.7 - abs(x) * .06), (x, .1, 2.1 - abs(x) * .06)], [.12, .3, .2], '4d5440', METAL, 8)
s = new("Jet"); c = '87929b'; s.loft([(0, 0, -3), (0, 0, -1), (0, .05, 1), (0, 0, 2.8), (0, -.03, 4)], [(.34, .3), (.55, .4), (.42, .42), (.24, .26), (.02, .02)], c, METAL, 11, fine=2)
for q in (-1, 1): s.add([(q * .3, 0, 1.4), (q * 2.6, 0, -1.6), (q * 2.6, 0, -2.2), (q * .3, 0, -2.0), (q * .3, .08, .6), (q * .3, .08, -1.7)], [(0, 1, 2, 3), (4, 1, 0), (4, 5, 2, 1), (5, 3, 2)], c, METAL); s.add([(q * .3, 0, -2.0), (q * 1.4, .02, -3.2), (q * 1.4, .02, -3.6), (q * .25, 0, -3.1), (q * .3, .06, -2.6)], [(0, 1, 2, 3), (4, 1, 0), (4, 2, 1), (4, 3, 2)], c, METAL); s.add([(q * .4, .2, -1.6), (q * .8, 1.3, -2.9), (q * .8, 1.3, -3.3), (q * .4, .2, -3.0), (q * .46, .2, -2.3)], [(0, 1, 2, 3), (4, 1, 0), (4, 2, 1), (4, 3, 2)], c, METAL)
s.loft([(0, .3, .6), (0, .5, 1.3), (0, .22, 2.3)], [.12, .22, .06], 'e0b050', GLASS, 8); s.lathe(0, 0, -3.05, [(.001, -.1), (.24, 0)], 'ff9a40', GLOW, 8)
s = new("Helicopter"); c = '55604a'; s.loft([(0, .1, -1.4), (0, .1, -.4), (0, .05, 1.2), (0, -.1, 2.1)], [(.25, .3), (.6, .65), (.55, .6), (.15, .2)], c, METAL, 10, fine=2); s.loft([(0, .35, -1.0), (0, .55, -4.2)], [(.2, .24), (.07, .09)], c, METAL, 7); s.loft([(0, .5, -4.0), (0, 1.4, -4.5)], [(.04, .3), (.03, .16)], c, METAL, 5); s.loft([(0, .4, .6), (0, .35, 1.3), (0, .0, 1.9)], [.2, .45, .1], '7fb6c8', GLASS, 8); s.cyl(0, .7, 0, .12, .4, '33382e', METAL, 7)
for i in range(4): a = tau * i / 4 + .4; s.box(1.6 * cos(a), 1.08, 1.6 * sin(a), 3.1, .03, .18, '23261f', METAL, yaw=-a)
for q in (-1, 1): s.rod((q * .6, -.75, -1), (q * .6, -.75, 1.4), .05, '33382e', METAL); s.box(q * .95, -.1, .1, .8, .06, .5, c, METAL); s.rod((q * 1.15, -.2, -.3), (q * 1.15, -.2, .8), .12, '33382e', METAL, n=7)
s = new("Drone"); s.box(0, 0, 0, .7, .2, .9, '30363b', METAL, top=.7); s.box(0, .02, .46, .2, .1, .04, 'ff5a3a', GLOW)
for x in (-1, 1):
    for z in (-1, 1): s.rod((0, .1, 0), (x * .85, .16, z * .85), .05, '4d565d', METAL); s.cyl(x * .85, .1, z * .85, .08, .16, '22272b', METAL, 6); s.lathe(x * .85, .27, z * .85, [(.5, 0), (.5, .015)], 'aeb9bf', METAL, 12)

if __name__ == "__main__":
    K = .029
    for s in S:
        v = np.array(s.v); top = v[:, 1].max()
        for i in range(len(v)): s.c[i] = s.c[i] * (.72 + .34 * min(1, max(0, v[i, 1]) / top))
        s.v = [p * K for p in v]; s.u2 = [(a * K, b) for a, b in s.u2]
    print({s.name: s.tris() for s in S}, len(S), sum(s.tris() for s in S))
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/troops.glb"), S)
