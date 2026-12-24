"""Living animals. Run: python tools/beasts.py. Writes art/beasts.glb.

Each animal is one mesh. Legs, head and tail carry their pivots in UV2 so the shader can walk and graze a whole herd.
Lengths are in metres here and shrink to map scale at the end.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
S = []
def beast(name, seed=1): s = Shape(name, seed); S.append(s); return s

def quad(s, L, H, body, neck, head, leg, coat, belly=None, legcol=None, sag=0, hump=0, rump=1, n=12, hoof='2a2320', tail=None, headdrop=0, hair=None):
    """L body length, H shoulder height, body (half width, half depth), neck (length, rise, radius), head (length, radius), leg (radius)."""
    w, d = body; belly = mix(coat, 'd8c8a8', .3) if belly is None else belly; legcol = mix(coat, '1d1712', .35) if legcol is None else legcol; y = H - d * .9
    # Barrel of the body with shoulder, ribs and haunch.
    p = [(0, y + d * .25, -L * .5), (0, y + d * .16, -L * .46), (0, y + d * .06 * rump, -L * .3), (0, y - sag, 0), (0, y + d * .04 + hump * .5, L * .26), (0, y + d * .12 + hump * .3, L * .42), (0, y + d * .3, L * .5)]
    r = [(w * .2, d * .3), (w * .7, d * .68), (w * .98, d * .96), (w * 1.02, d * 1.0), (w * .93, d * 1.02 + hump * .5), (w * .66, d * .78 + hump * .2), (w * .34, d * .45)]
    s.loft(p, r, coat, FUR, n, fine=2, jitter=.03)
    s.loft([(0, y - d * .32, -L * .3), (0, y - d * .36 - sag, 0), (0, y - d * .28, L * .32)], [(w * .5, d * .5), (w * .72, d * .68), (w * .5, d * .56)], belly, FUR, 9, fine=2, jitter=.03)
    nl, nr, nk = neck; base = (0, y + d * .3 + hump * .2, L * .4); top = (0, y + d * .3 + nr, L * .4 + nl)
    s.moving(HEAD, base[1], base[2])
    mid = tuple((a + b) / 2 for a, b in zip(base, top)); s.loft([(0, base[1] - nk * .4, base[2] - nk * .5), (0, mid[1] + nk * .12, mid[2]), top], [(nk * .95, nk * 1.55), (nk * .8, nk * 1.1), (nk * .62, nk * .78)], coat, FUR, 10, fine=2, jitter=.03)
    hl, hr = head; hx = (top[0], top[1], top[2]); s.loft([(0, hx[1] + hr * .1, hx[2] - hr * .5), (0, hx[1] + hr * .1, hx[2] + hl * .16), (0, hx[1] - hl * .16 - headdrop, hx[2] + hl * .56), (0, hx[1] - hl * .3 - headdrop * 1.5, hx[2] + hl * .92), (0, hx[1] - hl * .33 - headdrop * 1.5, hx[2] + hl)], [(hr * .7, hr * .75), (hr, hr * 1.05), (hr * .66, hr * .72), (hr * .52, hr * .5), (hr * .3, hr * .3)], coat, FUR, 10, fine=2, jitter=.03)
    s.dot(0, hx[1] - hl * .3 - headdrop * 1.5, hx[2] + hl * 1.0, hr * .24, '1c1614')
    for q in (-1, 1): s.dot(q * hr * .82, hx[1] + hr * .22, hx[2] + hl * .3, hr * .15, '120d0b')
    s.still()
    for i, (x, z, ph) in enumerate(((-1, 1, 0), (1, 1, pi), (-1, -1, pi), (1, -1, 0))):
        front = z > 0; zz = L * (.31 if front else -.35); xx = x * w * .56; s.moving(LEG, y, ph)
        if front: pts = [(xx, y + d * .1, zz), (xx, y - d * .72, zz + leg * .1), (xx, H * .27, zz), (xx, H * .06, zz + leg * .05), (xx, 0, zz + leg * .25)]; rr = [(leg * 1.3, leg * 2.3), (leg * 1.25, leg * 1.5), (leg * .78, leg * .86), (leg * .62, leg * .66), (leg * .8, leg * .95)]
        else: pts = [(xx, y + d * .16, zz), (xx, y - d * .55, zz + leg * .8), (xx, H * .33, zz - leg * 1.1), (xx, H * .07, zz - leg * .3), (xx, 0, zz)]; rr = [(leg * 1.6, leg * 3.2), (leg * 1.35, leg * 2.1), (leg * .78, leg * .95), (leg * .62, leg * .68), (leg * .8, leg * .95)]
        s.loft(pts, rr, coat, FUR, 7, fine=2, cols=[hexcol(coat), hexcol(coat), legcol, legcol, hoof], jitter=.03)
    s.still()
    if tail:
        tl, tr, tc = tail; s.moving(TAIL, y + d * .4, 0); s.loft([(0, y + d * .4, -L * .47), (0, y + d * .1, -L * .54), (0, y + d * .4 - tl, -L * .56)], [tr, tr * .7, tr * 1.2], coat, FUR, 6, fine=2, cols=[coat, coat, tc]); s.still()
    s.at = dict(y=y, base=base, top=top, hl=hl, hr=hr, L=L, w=w, d=d, H=H); return s
def ears(s, k, col, out=1., up=1., n=1):
    a = s.at; t = a['top']; s.moving(HEAD, a['base'][1], a['base'][2])
    for q in (-1, 1): b = (q * a['hr'] * .7, t[1] + a['hr'] * .7, t[2] + a['hr'] * .1); e = (b[0] + q * k * out, b[1] + k * up, b[2] - k * .2); s.loft([b, ((b[0] + e[0]) / 2, (b[1] + e[1]) / 2, b[2]), e], [(k * .16, k * .1), (k * .28, k * .1), (k * .04, k * .03)], col, FUR, 6)
    s.still()
def horns(s, pts, r, col, r2=.004, spread=.6):
    """pts are offsets for the right side, mirrored for the left."""
    a = s.at; t = a['top']; s.moving(HEAD, a['base'][1], a['base'][2])
    for q in (-1, 1): p = [(q * (a['hr'] * spread + x), t[1] + a['hr'] * .75 + y, t[2] + a['hr'] * .2 + z) for x, y, z in pts]; n = len(p); s.loft(p, [r + (r2 - r) * i / (n - 1) for i in range(n)], col, PLAIN, 6, fine=2)
    s.still()
def antlers(s, k, col='c9b08a', palm=False):
    horns(s, [(0, 0, 0), (.12 * k, .22 * k, -.12 * k), (.2 * k, .5 * k, -.06 * k), (.12 * k, .78 * k, .1 * k)], .024 * k, col, .008)
    for z0, y0, dx, dy, dz in ((-.03, .06, .02, .16, .22), (-.1, .3, .08, .16, .2), (-.07, .5, .16, .12, .12), (0, .62, .1, .2, -.08)): horns(s, [((.05 + y0 * .22) * k, y0 * k, z0 * k), ((.05 + y0 * .22 + dx) * k, (y0 + dy) * k, (z0 + dz) * k)], .015 * k, col, .004)
def mane(s, col, k, z0=0): 
    a = s.at; b, t = a['base'], a['top']; s.moving(HEAD, b[1], b[2]); s.loft([(0, b[1] + k * 1.5, b[2] - k), (0, (b[1] + t[1]) / 2 + k * 1.6, (b[2] + t[2]) / 2 - k * .8), (0, t[1] + k * 1.3, t[2] - k * .2)], [(k * .35, k * .9), (k * .3, k), (k * .25, k * .5)], col, FUR, 6, fine=2); s.still()
def saddle(s): pass

s = quad(beast("Deer"), 1.25, 1.02, (.19, .27), (.28, .42, .1), (.31, .085), .045, 'a5713f', tail=(.18, .035, 'efe6d6')); antlers(s, .72); ears(s, .17, 'a5713f')
s = quad(beast("Hind"), 1.15, .94, (.18, .25), (.27, .38, .09), (.29, .08), .042, 'b07c4b', tail=(.16, .034, 'efe6d6')); ears(s, .17, 'b07c4b')
s = quad(beast("Reindeer"), 1.4, 1.08, (.23, .3), (.36, .2, .14), (.36, .095), .052, '8d7a66', 'd9d0c0', tail=(.14, .04, 'efe9df')); antlers(s, 1.02, 'b9a07c'); ears(s, .12, '8d7a66'); s.loft([(0, s.at['y'] - .05, .62), (0, s.at['y'] - .22, .7)], [(.13, .16), (.03, .05)], 'e8e1d4', FUR, 7)
s = quad(beast("Gazelle"), .85, .74, (.125, .175), (.17, .33, .06), (.21, .06), .028, 'c8955a', 'f1e8d8', tail=(.12, .02, '2a2320')); horns(s, [(0, 0, 0), (.04, .16, -.05), (.07, .3, -.02), (.05, .38, .04)], .014, '3a322c', .004); ears(s, .13, 'c8955a')
for q in (-1, 1): s.loft([(q * .11, s.at['y'] - .06, -.25), (q * .125, s.at['y'] - .07, 0), (q * .11, s.at['y'] - .04, .26)], [(.012, .022)] * 3, '4a3324', FUR, 6)
for nm, c, m in (("Wild horses", 'b08a56', '3a2c22'), ("Horse", '7d4f33', '241a15')):
    s = quad(beast(nm), 1.55, 1.42, (.25, .33), (.42, .5, .14), (.5, .115), .062, c, legcol='2f2620', tail=(.62, .06, m)); ears(s, .13, c, .3, 1.2); mane(s, m, .1)
s = quad(beast("Mouflon"), 1.05, .82, (.18, .24), (.2, .22, .11), (.27, .085), .04, '8a5c3c', 'e4d8c4', legcol='e4d8c4', tail=(.08, .025, '3a2c22')); horns(s, [(0, 0, 0), (.1, .1, -.14), (.2, -.02, -.24), (.24, -.18, -.12), (.2, -.2, .04)], .046, 'b59c74', .01); ears(s, .09, '8a5c3c')
s = quad(beast("Sheep"), .98, .74, (.25, .27), (.15, .14, .1), (.24, .075), .036, 'ece5d6', legcol='4a4038', headdrop=.02, tail=(.14, .04, 'ece5d6')); r = s.rng
for i in range(46):
    a = r.random() * tau; z = r.uniform(-.44, .42); k = 1 - abs(z) * .55; s.blob(sin(a) * .22 * k, s.at['y'] + cos(a) * .24 * k, z, r.uniform(.07, .1), mix('ece5d6', 'd2c7b2', r.random()), FUR, n=6)
s.moving(HEAD, s.at['base'][1], s.at['base'][2]); t = s.at['top']; s.loft([(0, t[1] + .01, t[2] + .03), (0, t[1] - .05, t[2] + .15), (0, t[1] - .08, t[2] + .245)], [(.077, .08), (.06, .062), (.035, .035)], '4a4038', FUR, 9); s.still(); ears(s, .1, '4a4038', 1.2, .1)
s = quad(beast("Aurochs"), 1.95, 1.62, (.36, .47), (.34, .1, .24), (.52, .16), .085, '3f2b20', '5a4030', hump=.12, tail=(.8, .045, '1c1410')); horns(s, [(0, 0, 0), (.22, .06, .02), (.38, .16, .16), (.36, .36, .28)], .05, 'e0d3b6', .012, .8); ears(s, .16, '3f2b20', 1.2, -.1)
s = quad(beast("Cow"), 1.75, 1.3, (.34, .42), (.32, .12, .19), (.46, .14), .075, 'b0663c', 'e8ddc8', sag=.02, tail=(.72, .04, 'e8ddc8')); horns(s, [(0, 0, 0), (.12, .03, .02), (.2, .12, .07)], .03, 'e0d3b6', .01, .8); ears(s, .15, 'b0663c', 1.2, -.1); s.lathe(0, s.at['y'] - .5, -.5, [(.03, 0), (.12, .06), (.14, .16)], 'd99c86', FUR, 8)
for q, z, k in ((1, .15, .2), (-1, -.2, .24), (1, -.45, .16)): s.loft([(q * .28, s.at['y'] + .06, z - k), (q * .335, s.at['y'] + .08, z), (q * .28, s.at['y'] + .04, z + k)], [(.02, .05), (.03, .16), (.02, .05)], 'efe6d4', FUR, 8, fine=2)
s = quad(beast("Bison"), 1.95, 1.62, (.36, .46), (.26, -.12, .26), (.48, .2), .075, '6a4a32', '4a3324', hump=.34, rump=.4, headdrop=.05, tail=(.5, .035, '1c1410')); a = s.at
s.loft([(0, a['y'] + .14, .1), (0, a['y'] + .1, .5), (0, a['y'] - .06, .85), (0, a['y'] - .1, 1.05)], [(.34, .56), (.4, .62), (.3, .42), (.2, .26)], '3a271b', FUR, 12, fine=2); horns(s, [(0, 0, 0), (.12, .02, 0), (.18, .16, .02)], .034, '2b2420', .008, .9)
s.moving(HEAD, a['base'][1], a['base'][2]); s.loft([(0, a['top'][1] - .16, a['top'][2] + .3), (0, a['top'][1] - .42, a['top'][2] + .24)], [(.09, .1), (.02, .03)], '241811', FUR, 7); s.still()
s = quad(beast("Boar"), 1.25, .84, (.24, .34), (.18, -.06, .2), (.46, .15), .045, '4a3c31', '5f4d3e', hump=.1, headdrop=.04, tail=(.22, .018, '2a201a')); ears(s, .13, '4a3c31', .5, 1.1); mane(s, '241c17', .1)
t = s.at['top']; s.moving(HEAD, s.at['base'][1], s.at['base'][2])
for q in (-1, 1): s.loft([(q * .06, t[1] - .24, t[2] + .38), (q * .11, t[1] - .2, t[2] + .42), (q * .1, t[1] - .1, t[2] + .41)], [.016, .013, .003], 'efe6d0', PLAIN, 5)
s.still()
s = quad(beast("Bear"), 1.7, 1.1, (.38, .46), (.2, .02, .24), (.42, .19), .115, '5b3d28', '4a3120', hump=.14, hoof='1c1511', n=14, headdrop=-.02, tail=(.1, .05, '5b3d28')); ears(s, .12, '5b3d28', .4, .5)
for nm, c, b in (("Wolves", '7d776d', 'c9c0b0'),):
    s = quad(beast(nm), 1.02, .8, (.15, .22), (.2, .14, .12), (.3, .095), .038, c, b, legcol='a89e8e', tail=(.44, .075, '4a453f')); ears(s, .12, c, .15, 1.1); mane(s, '4f4a43', .08)
s = quad(beast("Fox"), .66, .4, (.085, .115), (.11, .1, .065), (.2, .06), .02, 'c4682e', 'f1e8da', legcol='2c211b', tail=(.3, .06, 'f1e8da')); ears(s, .09, 'c4682e', .15, 1.1)
s = quad(beast("Lions"), 1.55, 1.02, (.22, .3), (.22, .16, .16), (.32, .13), .066, 'c49a5c', 'dcc293', legcol='b98f55', hoof='a07c4a', tail=(.72, .028, '3a2718')); a = s.at; s.moving(HEAD, a['base'][1], a['base'][2])
s.loft([(0, a['base'][1] - .12, a['base'][2] - .1), (0, a['base'][1] + .02, a['base'][2] + .06), (0, a['top'][1] - .02, a['top'][2] - .02), (0, a['top'][1] + .02, a['top'][2] + .09)], [(.2, .26), (.27, .33), (.26, .3), (.16, .17)], '6e4526', FUR, 12, fine=2); s.still(); ears(s, .07, 'c49a5c', .6, .6)
s = quad(beast("Lioness"), 1.45, .95, (.2, .27), (.24, .16, .13), (.3, .12), .06, 'c9a164', 'e2cba0', legcol='bd955a', hoof='a07c4a', tail=(.68, .026, '3a2718')); ears(s, .09, 'c9a164', .5, .7)
s = quad(beast("Tiger"), 1.75, 1.02, (.24, .31), (.24, .12, .16), (.34, .145), .07, 'cf7a2c', 'f2e6d2', legcol='c9772e', hoof='e2c9a2', tail=(.8, .045, '1c1410')); ears(s, .09, 'cf7a2c', .5, .6); a = s.at
for i in range(13):
    z = -.72 + i * .115; k = 1 - (abs(z) / 1.15) ** 2 * .5
    for q in (-1, 1): s.loft([(q * .03, a['y'] + a['d'] * k * 1.05, z), (q * .2 * k, a['y'] + a['d'] * .62 * k, z + .02), (q * .247 * k, a['y'] + .0, z + .05), (q * .21 * k, a['y'] - .13, z + .04)], [(.022, .012), (.026, .012), (.02, .012), (.005, .006)], '1f1511', FUR, 5, fine=2)
def elephant(nm, coat, ear, tusk, shag=0):
    s = quad(beast(nm), 2.7, 2.6, (.68, .82), (.3, .2, .42), (.62, .42), .2, coat, mix(coat, '3a332d', .2), legcol=coat, hoof=mix(coat, 'b8ab98', .4), n=16, hump=.3 if shag else .05, headdrop=.1, tail=(1.1, .05, '2a231e')); a = s.at; t = a['top']; s.moving(HEAD, a['base'][1], a['base'][2])
    s.blob(0, t[1] + .16, t[2] + .12, .43 if not shag else .5, coat, FUR, 1.1, 14)
    s.loft([(0, t[1] - .18, t[2] + .52), (0, t[1] - .62, t[2] + .74), (0, t[1] - 1.2, t[2] + .72), (0, t[1] - 1.72, t[2] + .66), (0, t[1] - 1.92, t[2] + .84)], [.2, .165, .12, .085, .07], coat, FUR, 10, fine=3)
    for q in (-1, 1):
        if shag: p = [(q * .2, t[1] - .36, t[2] + .5), (q * .42, t[1] - .95, t[2] + .85), (q * .52, t[1] - 1.2, t[2] + 1.45), (q * .3, t[1] - .85, t[2] + 1.95), (q * .04, t[1] - .5, t[2] + 2.0)]
        else: p = [(q * .2, t[1] - .34, t[2] + .5), (q * .28, t[1] - .72, t[2] + .85), (q * .26, t[1] - .74, t[2] + 1.25)]
        s.loft(p, [tusk * (1 - .8 * i / (len(p) - 1)) for i in range(len(p))], 'efe5cf', PLAIN, 8, fine=3)
        e = ear; s.add([(q * .38, t[1] + .32, t[2] + .02), (q * (.38 + .5 * e), t[1] + .38 * e, t[2] - .22), (q * (.38 + .66 * e), t[1] - .05, t[2] - .3), (q * (.38 + .5 * e), t[1] - .55 * e, t[2] - .2), (q * .42, t[1] - .34 * e, t[2] + .02)], [(0, 1, 2), (0, 2, 3), (0, 3, 4), (2, 1, 0), (3, 2, 0), (4, 3, 0)], mix(coat, 'a58a7c', .15), FUR, sheet=True)
    s.still()
    if shag:
        r = s.rng
        for i in range(74):
            q = r.choice((-1, 1)); z = r.uniform(-1.25, 1.2); y0 = a['y'] + r.uniform(-.35, .25); l = r.uniform(.4, .75); s.loft([(q * .66 * (1 - abs(z) * .16), y0, z), (q * .73 * (1 - abs(z) * .16), y0 - l * .5, z), (q * .6 * (1 - abs(z) * .16), y0 - l, z + .03)], [(.1, .09), (.09, .07), (.01, .01)], mix(coat, '2e1d13', r.random() * .7), FUR, 5)
        s.loft([(0, a['base'][1] + .3, a['base'][2] - .4), (0, a['base'][1] + .62, a['base'][2] - .05), (0, a['base'][1] + .4, a['base'][2] + .1)], [(.36, .3), (.4, .4), (.2, .2)], mix(coat, '2e1d13', .3), FUR, 10, fine=2)
    return s
elephant("Mammoth", '6b4429', .42, .1, 1); elephant("Elephant", '857b72', 1.25, .06)
s = elephant("Elephantry", '7f766e', 1.1, .075); a = s.at; top = a['y'] + a['d']
s.loft([(0, top - .28, -.75), (0, top - .24, 0), (0, top - .22, .62)], [(.74, .5)] * 3, 'a8322a', PLAIN, 14); s.loft([(0, top - .3, -.8), (0, top - .26, -.72)], [(.75, .51)] * 2, 'e0b04a', METAL, 14); s.loft([(0, top - .22, .56), (0, top - .22, .66)], [(.75, .51)] * 2, 'e0b04a', METAL, 14)
s.box(0, top + .2, -.1, .95, .12, 1.15, '6a4a30', WOOD); [s.rod((x, top + .3, z), (x, top + .82, z), .035, '6a4a30', WOOD, n=5) for x in (-.44, .44) for z in (-.62, .42)]; [s.box(x, top + .52, -.1, .04, .2, 1.1, 'c9983c', WOOD) for x in (-.45, .45)]
for x, z, c in ((-.2, .1, 'd9c39a'), (.2, -.35, 'c86a3a'), (0, .78, 'e8dcc0')): s.person(x, top + (.32 if z < .7 else .05), z, 1.15, c)
s.rod((.32, top + .5, -.3), (.42, top + 2.5, .1), .025, '6a4a30', WOOD); s.lathe(.42, top + 2.45, .1, [(.05, 0), (.001, .25)], 'c5ccd0', METAL, 6); s.rod((-.4, top + .3, -.6), (-.4, top + 2.4, -.6), .03, '6a4a30', WOOD); s.add([(-.4, top + 2.4, -.6), (-.4, top + 1.7, -.6), (-.35, top + 1.8, -1.4), (-.3, top + 2.3, -1.35)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'e0b04a', PLAIN, sheet=True)
# The great beasts of the ice age, gone before the first cities.
s = quad(beast("Sabertooth"), 1.6, 1.06, (.27, .34), (.24, .16, .19), (.35, .15), .082, 'b08146', 'e0c79c', legcol='a87b43', hoof='8d6a3c', hump=.1, tail=(.24, .035, '4a3323')); ears(s, .09, 'b08146', .5, .6); t = s.at['top']; a = s.at
s.moving(HEAD, a['base'][1], a['base'][2])
for q in (-1, 1): s.loft([(q * .055, t[1] - .1, t[2] + .29), (q * .062, t[1] - .24, t[2] + .31), (q * .055, t[1] - .37, t[2] + .26)], [.021, .016, .003], 'f3ead6', PLAIN, 6)
s.still()
for i in range(12):
    z = -.6 + i * .11
    for q in (-1, 1): s.dot(q * .25, a['y'] + .1 + .06 * (i % 2), z, .035, '7a5328')
s = quad(beast("Cave lions"), 1.75, 1.16, (.25, .33), (.24, .16, .17), (.35, .14), .075, 'b9a27c', 'dccdae', legcol='ac9670', hoof='8a7654', tail=(.74, .03, '5a4630')); ears(s, .09, 'b9a27c', .5, .6)
s = quad(beast("Dire wolves"), 1.22, .94, (.2, .28), (.22, .15, .16), (.36, .12), .052, '4c4640', '8f8474', legcol='5c544b', tail=(.46, .085, '2c2824')); ears(s, .12, '4c4640', .15, 1.1); mane(s, '2b2723', .11)
s = quad(beast("Cave bear"), 2.15, 1.42, (.5, .6), (.24, .0, .32), (.52, .24), .15, '4a3323', '3b281b', hump=.26, hoof='1c1511', n=14, tail=(.1, .06, '4a3323')); ears(s, .13, '4a3323', .4, .5)
s = quad(beast("Woolly rhino"), 2.5, 1.7, (.5, .62), (.28, -.16, .36), (.74, .24), .15, '6a4b34', '4a3323', hump=.34, headdrop=.1, hoof='2a211b', n=14, tail=(.5, .04, '2a1d15')); t = s.at['top']; a = s.at; r = s.rng
s.moving(HEAD, a['base'][1], a['base'][2])
for z0, hgt, k in ((.68, .86, .085), (.4, .34, .07)): s.loft([(0, t[1] - .12 - z0 * .22, t[2] + z0), (0, t[1] + .12 + hgt * .3, t[2] + z0 + .1), (0, t[1] - .05 + hgt, t[2] + z0 - .02)], [k, k * .6, .006], '3a3029', PLAIN, 7, fine=2)
s.still(); ears(s, .15, '6a4b34', .4, 1.)
for i in range(60):
    q = r.choice((-1, 1)); z = r.uniform(-1.05, 1.); y0 = a['y'] + r.uniform(-.3, .2); l = r.uniform(.3, .55); s.loft([(q * .48, y0, z), (q * .54, y0 - l * .5, z), (q * .44, y0 - l, z + .03)], [(.08, .08), (.07, .06), (.01, .01)], mix('6a4b34', '2e1d13', r.random() * .6), FUR, 5)
s = quad(beast("Giant elk"), 1.95, 1.72, (.3, .42), (.42, .5, .17), (.48, .12), .068, '7d5a3a', 'c9b794', hump=.12, tail=(.2, .04, 'c9b794')); ears(s, .2, '7d5a3a'); a = s.at
horns(s, [(0, 0, 0), (.35, .22, -.1), (.85, .5, -.05)], .055, 'cbb48c', .03)
for q in (-1, 1):
    s.moving(HEAD, a['base'][1], a['base'][2]); t = a['top']; x0 = a['hr'] * .6
    s.loft([(q * (x0 + .6), t[1] + .42, t[2] - .06), (q * (x0 + 1.0), t[1] + .74, t[2] - .02), (q * (x0 + 1.3), t[1] + 1.1, t[2])], [(.05, .16), (.05, .3), (.02, .1)], 'cbb48c', PLAIN, 7, fine=2)
    for i in range(5): f = i / 4; b = (q * (x0 + .75 + f * .5), t[1] + .55 + f * .5, t[2] + .16 - f * .05); s.loft([b, (b[0] + q * .1, b[1] + .16, b[2] + .24)], [.025, .004], 'cbb48c', PLAIN, 5)
    s.still()
s = quad(beast("Giant sloth"), 2.3, 1.75, (.62, .74), (.3, .2, .24), (.4, .15), .2, '8a6a48', '6f5338', rump=2.4, hoof='d8c9a6', n=14, tail=(1.2, .16, '6f5338')); ears(s, .08, '8a6a48', .5, .3); r = s.rng; a = s.at
for i in range(70):
    q = r.choice((-1, 1)); z = r.uniform(-1.1, .95); y0 = a['y'] + r.uniform(-.3, .4); l = r.uniform(.35, .6); s.loft([(q * .58, y0, z), (q * .66, y0 - l * .5, z), (q * .52, y0 - l, z + .03)], [(.09, .08), (.08, .06), (.01, .01)], mix('8a6a48', '4a3320', r.random() * .6), FUR, 5)
s = beast("Crocodile"); c = '5d6440'
s.loft([(0, .24, -2.3), (0, .2, -1.7), (0, .24, -1.0), (0, .3, -.6), (0, .32, 0), (0, .3, .5), (0, .28, .8)], [(.02, .05), (.08, .13), (.17, .17), (.29, .2), (.35, .22), (.27, .19), (.19, .15)], c, FUR, 12, fine=2, jitter=.06); s.loft([(0, .3, .72), (0, .34, 1.0), (0, .27, 1.3), (0, .25, 1.72)], [(.19, .13), (.18, .13), (.12, .08), (.08, .05)], c, FUR, 10, fine=2, jitter=.06)
s.loft([(0, .2, .9), (0, .19, 1.3), (0, .2, 1.66)], [(.15, .05), (.1, .04), (.07, .03)], 'b9ae84', FUR, 8)
for i in range(24):
    z = -2.1 + i * .115
    for q in ((-1, 1) if z > -1 else (0,)): h = .49 if z > -.7 else .3 + (z + 2.1) * .13; s.dot(q * .1, h if z < .6 else .44, z, .045, '474d30')
for q in (-1, 1):
    s.dot(q * .1, .49, 1.02, .05, '2a2a18'); s.box(q * .09, .22, 1.35, .015, .03, .7, 'efe8d2')
    for z, ph in ((.45, 0), (-.55, pi)): s.moving(LEG, .28, ph + (pi if q > 0 else 0)); s.loft([(q * .24, .28, z), (q * .52, .22, z), (q * .56, .03, z + .1), (q * .6, .01, z + .25)], [.1, .085, .05, .04], c, FUR, 7); s.still()

if __name__ == "__main__":
    # One metre is 1/150 of a tile's width: larger than life beside a mountain, but in step with houses and trees.
    K = 1 / 92
    for s in S:
        s.v = [np.array(p) * K for p in s.v]; s.u2 = [(a * K, b if u[1] in (LEG, TAIL) else b * K) for (a, b), u in zip(s.u2, s.u)]
        s.v = [p for p in s.v]
    print({s.name: s.tris() for s in S}); bake(S, 12)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/beasts.glb"), S)
