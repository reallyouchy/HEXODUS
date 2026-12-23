"""The great people, one model each: the same figure walks the map and sits for the portrait in the menu.
Run: python3 tools/people.py   (writes art/people.glb), then tools/portraits.gd for art/people/*.webp"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
P = []
G, STEEL, IRON, OAK, WHITE, INK, SKINBAG = 'd9b04a', 'b4bcc2', '6f767c', '6b4a2e', 'eee8da', '1b1716', '7a5636'
A, B, C = .102, .148, .122      # half width, height and depth of a head
HY = 1.75                       # where its middle sits

def step(a, b, x): t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def head(az, el, off=0):
    """A point on the skull and face, az from the front, el from the ears up."""
    x, y, z = sin(az) * cos(el), sin(el), cos(az) * cos(el)
    low = max(0, -y); front = max(0, z)
    w = 1 - .34 * low ** 1.6 + .05 * max(0, y) * (1 - y)
    d = 1 - .1 * low * front + (.07 if z < 0 else 0) * max(0, y + .2) - (.3 * low if z < 0 else 0)
    p = [x * A * w, y * B, z * C * d]
    cheek = exp2(abs(p[0]) - .055, .03) * exp2(p[1] + .03, .035) * front; p[2] += .008 * cheek
    p[2] -= .012 * exp2(abs(p[0]) - .038, .022) * exp2(p[1] - .012, .02) * front
    p[2] += .012 * exp2(p[0], .035) * exp2(p[1] + .125, .03) * front
    k = 1 + off / .12
    return (p[0] * k, p[1] * k, p[2] * k)
def exp2(d, s): return math.exp(-(d / s) ** 2)
def shell(s, fn, col, na=22, ne=14, lo=-1.5, hi=1.5, code=PLAIN, jitter=.0):
    v = []; f = []
    for j in range(ne + 1):
        el = lo + (hi - lo) * j / ne
        for i in range(na):
            t = tau * i / na; az = t - .35 * sin(t)      # closer together over the face
            v.append(fn(az if az <= pi else az - tau, el))
    for j in range(ne):
        for i in range(na): k = (i + 1) % na; f.append((j * na + i, j * na + k, j * na + na + k, j * na + na + i))
    f += [tuple(range(na))[::-1], tuple(range(ne * na, ne * na + na))]
    s.add(v, f, col, code, True, jitter=jitter)
def ell(s, x, y, z, rx, ry, rz, col, code=PLAIN, n=8, m=5, jitter=0):
    v = [(x + rx * cos(e) * sin(a), y + ry * sin(e), z + rz * cos(e) * cos(a)) for e in [pi * (j / m - .5) * .97 for j in range(m + 1)] for a in [tau * i / n for i in range(n)]]
    f = [(j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i) for j in range(m) for i in range(n)]
    s.add(v, f + [tuple(range(n))[::-1], tuple(range(m * n, m * n + n))], col, code, True, jitter=jitter)

def person(name, skin, coat, legs='3a3028', sleeve=None, robe=0, hair='2a1c14', line=.72, thick=.018, long=0, bun=None, curl=0, side=-.5, beard=None, blen=0, mous=None,
           eye='4a3020', lady=False, right=(-.06, -.42, .16), left=(.06, -.42, .16), boot='2b211a', cape=None, sash=None, collar=None, belt='5d4029', brow=None, bare=False, gown=None, old=False, glove=None):
    s = Shape(name, len(P) + 70); P.append(s); sleeve = sleeve or coat; hip = .92; k = .9 if lady else 1; lip = mix(skin, 'a83a3a', .55 if lady else .3)
    for q, ph in ((-1, 0), (1, pi)):
        s.moving(LEG, hip, ph); s.loft([(q * .1, hip + .04, 0), (q * .112, .5, .025), (q * .112, .1, 0), (q * .112, .02, .035)], [(.1, .115), (.075, .085), (.055, .06), (.06, .11)], legs, PLAIN, 8, cols=[legs, legs, boot, boot]); s.still()
    if robe: s.lathe(0, hip - robe, 0, [(.2 + robe * .16, 0), (.19 + robe * .1, robe * .4), (.185, robe * .8), (.158 * k, robe + .12)], gown or coat, PLAIN, 14, sz=.88)
    # Chest and shoulders
    s.loft([(0, hip - .02, 0), (0, hip + .18, 0), (0, hip + .36, .012), (0, hip + .47, .008), (0, hip + .55, 0), (0, hip + .6, -.005)],
           [(.162, .125), (.142 * k, .112), (.19 * k, .138), (.215 * k, .13), (.15 * k, .1), (.07, .068)], skin if bare else coat, PLAIN, 14)
    if lady:
        for q in (-1, 1): ell(s, q * .07, hip + .37, .095, .068, .062, .055, coat)
    if belt: s.lathe(0, hip + .04, 0, [(.172 * k, 0), (.168 * k, .055)], belt, PLAIN, 14, sz=.8)
    s.loft([(0, hip + .52, -.012), (0, hip + .62, 0), (0, HY - .07, .012)], [(.075, .07), (.056, .058), (.056, .06)], skin, PLAIN, 10, jitter=0)
    sh = hip + .49
    for q, h in ((-1, right), (1, left)):
        p = (q * .19 * k, sh, 0); e = tuple(i + j for i, j in zip(p, h)); d = sum(i * i for i in h) ** .5
        m = ((p[0] + e[0]) / 2 + q * .09 * max(.15, 1 - d / .6), (p[1] + e[1]) / 2 - .15 * max(.1, 1 - d / .6), (p[2] + e[2]) / 2 - .05)
        w = tuple(m[i] + (e[i] - m[i]) * .84 for i in range(3)); slim = .88 if lady else 1
        s.loft([(p[0] - q * .05, sh + .035, 0), (p[0] + q * .01, sh - .02, 0), m, w], [.05, .068 * slim, .06 * slim, .055 * slim if sleeve != skin else .036], sleeve, PLAIN, 9, fine=2)
        s.loft([w, e], [.034, .032], glove or skin, PLAIN, 7, jitter=0); ell(s, *e, .037, .045, .04, glove or skin, n=7, m=4); ell(s, e[0] - q * .03, e[1] + .02, e[2] + .02, .014, .028, .014, glove or skin, n=5, m=3)
    if cape: s.loft([(0, hip + .56, -.07), (0, hip + .42, -.15), (0, hip, -.2), (0, hip - .6, -.3)], [(.16, .03), (.25, .03), (.27, .025), (.34, .02)], cape, PLAIN, 10)
    if collar: s.lathe(0, hip + .5, 0, [(.135 * k, 0), (.085, .09), (.075, .11)], collar, PLAIN, 14, sz=.78)
    if sash: s.loft([(-.16 * k, hip + .55, .06), (-.09, hip + .4, .145), (.05, hip + .2, .125), (.15, hip + .03, .08)], [(.02, .045)] * 4, sash, PLAIN, 6, fine=2)
    # Head and face
    s.push(0, HY, .01)
    shell(s, head, skin)
    dark = mix(skin, '3a1a10', .3); white = 'e9e4da'; bc = brow or (hair if hair else '3a2a20')
    s.loft([(0, .026, .108), (0, -.004, .126), (0, -.03, .144), (0, -.043, .128)], [(.008, .012), (.010, .014), (.0165, .013), (.017, .006)], skin, PLAIN, 8, fine=2, jitter=0)
    for q in (-1, 1):
        ell(s, q * .037, .012, .0965, .0185, .0115, .013, white, n=10, m=6); ell(s, q * .036, .0115, .1055, .0083, .0088, .0058, eye, n=8, m=4); ell(s, q * .036, .0115, .1092, .0042, .0046, .003, '0c0a09', n=6, m=3)
        s.loft([(q * .017, .013, .107), (q * .037, .0245, .1115), (q * .058, .012, .0985)], [(.004, .0036)] * 3, dark, PLAIN, 5, fine=3, jitter=0)
        s.loft([(q * .017, .041, .114), (q * .038, .05, .1115), (q * .064, .04, .093)], [(.004, .0055 if not lady else .0038), (.004, .0062 if not lady else .004), (.002, .003)], bc, PLAIN, 5, fine=2, jitter=0)
        ell(s, q * .104, -.005, -.005, .012, .032, .02, skin, n=7, m=5)
        if old: s.loft([(q * .024, -.03, .121), (q * .043, -.06, .108)], [.0022, .0015], dark, PLAIN, 4, jitter=0)
    s.loft([(-.027, -.0705, .105), (0, -.0665, .1175), (.027, -.0705, .105)], [(.003, .003), (.005, .0052), (.003, .003)], lip, PLAIN, 6, fine=3, jitter=0)
    s.loft([(-.023, -.0745, .1055), (0, -.0785, .1165), (.023, -.0745, .1055)], [(.003, .003), (.0055, .0062), (.003, .003)], mix(lip, skin, .3), PLAIN, 6, fine=3, jitter=0)
    if beard:
        def fuzz(az, el):
            a = abs(az); m = step(1.75, 1.35, a) * step(.0 if a > .75 else -.36 - .1 * step(.6, .2, a), -.2 if a > .75 else -.62, el)
            x, y, z = head(az, el, -.01 + (.024 + blen * .05) * m); pull = blen * m * step(-.5, -1.2, el); return (x * (1 - pull * .5), y - pull * .55, z + pull * .03)
        shell(s, fuzz, beard, 26, 16, -1.5, .3, FUR, .05)
        if blen > .12: s.loft([(0, -.12, .085), (0, -.15 - blen * .4, .095), (0, -.16 - blen, .08)], [(.062, .045), (.05 + blen * .06, .035), (.008, .008)], beard, FUR, 9, fine=2)
    if mous or beard:
        for q in (-1, 1): s.loft([(0, -.054, .124), (q * .024, -.057, .118), (q * .048, -.075, .097)], [(.006, .006), (.008, .0085), (.003, .003)], mous or beard, FUR, 6, fine=2)
    if hair:
        def locks(az, el):
            a = abs(az); top = line + (side - line) * step(.75, 1.4, a); m = step(top - .1, top + .12, el)
            r = curl * (sin(az * 9 + el * 5) * sin(el * 11 + az * 3)); return head(az, el, -.012 + (.012 + thick + r) * m)
        shell(s, locks, hair, 30, 18, -1.1, 1.5, FUR, .05)
        if long:
            for q in (-1, 1): s.loft([(q * .085, .06, -.02), (q * .11, -.08, -.03), (q * .115, -.1 - long * .6, -.01), (q * .1, -.1 - long, .02)], [(.03, .05), (.035, .055), (.034, .04), (.012, .012)], hair, FUR, 8, fine=2)
            s.loft([(0, .05, -.1), (0, -.1, -.11), (0, -.12 - long, -.13)], [(.095, .04), (.115, .04), (.09, .018)], hair, FUR, 10, fine=2)
        if bun: ell(s, 0, bun[0], bun[1], bun[2], bun[2] * .9, bun[2], hair, FUR, 10, 6, .05)
    s.stack.pop(); s.hc = (hip, sh); return s

# Things to wear, placed on the head (y from its middle) or the chest
def ring(s, y, r, h, col, code=PLAIN, r2=None, z=0): s.lathe(0, HY + y, .005 + z, [(r, 0), ((r + (r2 or r)) / 2 + .003, h * .5), (r2 or r, h)], col, code, 16, sz=1.1)
def cap(s, y, r, h, col, code=PLAIN, z=0, bulge=.1): s.dome(0, HY + y, z, r, h, col, code, 16, 5, .001, bulge, sz=1.1)
def brim(s, y, r, col, r0=.1, tilt=.012): s.lathe(0, HY + y, 0, [(r0, .012), (r, tilt), (r, tilt - .008), (r0, 0)], col, PLAIN, 20, sz=1.08)
def turban(s, col, y=.055, fat=.045, band=None):
    cap(s, y + .02, .1, .12, band or col)
    for i in range(3):
        with s.push(0, HY + y + i * .035, -.005, i * 1.1, 1, .1 - i * .1, .12 * (-1) ** i): s.lathe(0, 0, 0, [(.108 - i * .012 + fat * r, h * fat) for r, h in ((0, -.7), (.6, -.5), (.8, 0), (.6, .5), (0, .7))], col, PLAIN, 14, sz=1.1)
def veil(s, col, down=.35, y=.0, inner=None):
    def f(az, el):
        a = abs(az); m = step(.55, 1.05, a + max(0, el - .55) * 2.2); x, yy, z = head(az, el, -.012 + .038 * m); low = step(-.1, -1.0, el) * m; return (x * (1 + low * .55), yy - low * down * .45, z - low * .02 * (1 + cos(az)))
    with s.push(0, HY, .01):
        shell(s, f, col, 28, 16, -1.3, 1.5)
        s.loft([(0, .05, -.1), (0, -.12, -.13), (0, -.14 - down, -.17)], [(.1, .04), (.15, .05), (.23, .04)], col, PLAIN, 10, fine=2)
    if inner: s.loft([(-.1, HY - .02, .07), (-.085, HY - .11, .085), (0, HY - .165, .095), (.085, HY - .11, .085), (.1, HY - .02, .07)], [(.012, .02)] * 5, inner, PLAIN, 6, fine=2); s.lathe(0, 1.4, .0, [(.17, 0), (.1, .15), (.075, .2)], inner, PLAIN, 14, sz=.85); s.loft([(-.095, HY + .06, .075), (0, HY + .088, .112), (.095, HY + .06, .075)], [(.01, .02)] * 3, inner, PLAIN, 6, fine=3)
def drape(s, col, trim=None):
    s.loft([(.2, 1.44, -.05), (.17, 1.5, .03), (.05, 1.36, .135), (-.1, 1.12, .13), (-.17, .95, .05)], [(.03, .06), (.04, .075), (.03, .1), (.03, .1), (.02, .06)], col, PLAIN, 8, fine=2); s.loft([(.19, 1.47, -.06), (.06, 1.2, -.14), (-.14, .98, -.1)], [(.03, .08), (.03, .12), (.03, .1)], col, PLAIN, 8, fine=2)
def beads(s, cols, r=.14, y=1.42, n=13, size=.016, drop=.1):
    for i in range(n): a = (i / (n - 1) - .5) * 2.5; ell(s, r * sin(a), y - drop * cos(a), .07 + .085 * cos(a), size, size, size, cols[i % len(cols)], n=6, m=4)
def pectoral(s, cols):
    for i, c in enumerate(cols): s.lathe(0, 1.49 - i * .036, .012, [(.142 + i * .03, 0), (.108 + i * .03, .04)], c, PLAIN, 18, sz=.92)
def lapels(s, shirt=WHITE, tie=None, coat='22242a', bow=None):
    s.loft([(0, 1.5, .075), (0, 1.35, .147), (0, 1.12, .125)], [(.055, .012), (.045, .012), (.01, .01)], shirt, PLAIN, 6, fine=2); s.lathe(0, 1.49, 0, [(.078, 0), (.066, .055)], shirt, PLAIN, 14)
    if tie: s.loft([(0, 1.5, .088), (0, 1.38, .16), (0, 1.15, .142)], [(.012, .008), (.02, .007), (.006, .006)], tie, PLAIN, 5, fine=2)
    if bow:
        for q in (-1, 1): ell(s, q * .03, 1.51, .092, .028, .02, .012, bow)
    for q in (-1, 1): s.loft([(q * .062, 1.525, .05), (q * .085, 1.4, .142), (q * .012, 1.12, .14)], [(.022, .01), (.032, .01), (.008, .008)], mix(coat, '000000', .25), PLAIN, 5, fine=2)
def cravat(s, col=WHITE): [ell(s, 0, 1.5 - i * .035, .085 + i * .022, .034 - i * .003, .03, .024, col) for i in range(4)]; s.lathe(0, 1.49, 0, [(.08, 0), (.068, .07)], col, PLAIN, 14)
def buttons(s, c, n=4, x=0): [ell(s, x, 1.38 - i * .08, .152 - i * .008, .012, .012, .008, c, METAL, 6, 3) for i in range(n)]
def glasses(s, col=INK, r=.026, cat=False):
    for q in (-1, 1):
        n = 10; v = [(q * .038 + r * cos(tau * i / n), HY + .01 + r * .85 * sin(tau * i / n) + (.008 if cat and cos(tau * i / n) * q > .5 else 0), .128 - abs(r * cos(tau * i / n) + .038) * .12) for i in range(n)]
        for i in range(n): s.rod(v[i], v[(i + 1) % n], .0028, col, METAL, n=4)
        s.rod((q * .064, HY + .014, .12), (q * .104, HY + .014, .0), .0025, col, METAL, n=4)
    s.rod((-.013, HY + .014, .128), (.013, HY + .014, .128), .0025, col, METAL, n=4)
def staff(s, x, z, h=2.0, col=OAK, r=.017): s.rod((x, .02, z), (x, h, z), r, col, WOOD, n=7)
def scroll(s, x, y, z, w=.13, col='e6d4a4'): s.box(x, y - .1, z, w * 1.5, .2, .008, col); [s.rod((x - w * .85, y + q * .1, z + .005), (x + w * .85, y + q * .1, z + .005), .016, col, n=7) for q in (-1, 1)]; [s.box(x, y - .07 + i * .035, z + .005, w * 1.1, .007, .003, '5a4028') for i in range(5)]
def book(s, x, y, z, col, w=.2, h=.25): s.box(x, y - h / 2, z, w, h, .05, col); s.box(x + .006, y - h / 2 + .008, z, w, h - .016, .038, WHITE); s.box(x, y - .03, z + .027, w * .5, .05, .004, G, METAL)
def quill(s, x, y, z): s.loft([(x, y, z), (x + .02, y + .12, z + .01), (x + .07, y + .24, z)], [(.003, .003), (.022, .004), (.003, .002)], WHITE, PLAIN, 5, fine=2)
def star_wig(s, col, y=0): [ell(s, q * .115, HY - .02 - i * .045 + y, -.005 + .006 * (i % 2), .034, .027, .05, col, FUR, 8, 5, .04) for q in (-1, 1) for i in range(5)]
def fringe(s, col, y=.055): [s.loft([(x, HY + y + .045, .085), (x * 1.02, HY + y, .125 - abs(x) * .4)], [(.012, .016), (.012, .008)], col, FUR, 5) for x in (-.07, -.045, -.02, .005, .03, .055, .075)]
UP = (-.02, -.12, .3); HOLD = (-.08, -.2, .27); HOLDL = (-.06, -.2, .27); REST = (.05, -.42, .16)

# In the order they lived
s = person("Imhotep", '9a6540', WHITE, bare=True, sleeve='9a6540', robe=.7, gown=WHITE, hair=None, brow=INK, right=HOLD, left=HOLDL, belt=G); cap(s, .055, .114, .1, '3f6f94'); pectoral(s, [G, '2f8fa8', 'b5432f']); scroll(s, 0, 1.24, .3); s.loft([(0, HY - .14, .11), (0, HY - .21, .12)], [.009, .012], INK, FUR, 6)
s = person("Enheduanna", 'a8714a', 'c4763e', robe=.88, lady=True, hair='17110e', long=.3, thick=.03, curl=.008, right=UP, left=HOLDL, belt=G); ring(s, .062, .122, .04, G, METAL); cap(s, .1, .115, .05, G, METAL); beads(s, ['b5432f', '2f5fa8', G]); beads(s, ['2f5fa8', G], .1, 1.46, 11, .013, .06); s.box(.05, 1.15, .3, .17, .2, .04, 'b98f62', EARTH); [s.box(.05, 1.18 + i * .035, .322, .12, .01, .004, '6b4a2e') for i in range(4)]; s.rod((-.2, 1.25, .32), (-.13, 1.4, .33), .008, 'c2a468')
for i in range(6): s.lathe(0, .1 + i * .13, 0, [(.36 - i * .032, 0), (.31 - i * .03, .12)], ['c4763e', 'd89a5a'][i % 2], THATCH, 14, sz=.9)
s = person("Hammurabi", 'a06a44', '7e2f3a', robe=.88, hair='1c1410', beard='1c1410', blen=.24, curl=.006, right=UP, left=REST, belt=G, sleeve='a06a44'); cap(s, .045, .125, .13, 'c9a86a', FUR); ring(s, .04, .13, .055, 'b8925a', FUR); drape(s, '7e2f3a', G); s.rod((-.23, 1.0, .3), (-.23, 1.6, .32), .016, G, METAL); s.lathe(-.23, 1.6, .32, [(.05, 0), (.05, .02)], G, METAL, 12); s.rod((.1, HY - .3, .14), (.1, HY - .3, .15), .01, G)
s = person("Hatshepsut", 'a8714a', WHITE, robe=.88, lady=True, hair=None, brow=INK, right=(.08, -.17, .24), left=(-.08, -.17, .24), belt=G, eye='2a1a10')
for i in range(9): ring(s, .055 + i * .011, .125 - i * .003 if i > 3 else .128, .017, [G, '2a5a9a'][i % 2], METAL)
cap(s, .13, .108, .05, G, METAL); pectoral(s, ['2a5a9a', G, 'b5432f', G]); s.loft([(0, HY + .085, .13), (0, HY + .13, .165), (0, HY + .16, .145)], [.012, .018, .01], G, METAL, 6)
for q in (-1, 1): s.loft([(q * .115, HY + .06, .0), (q * .15, HY - .08, .02), (q * .1, HY - .3, .12)], [(.03, .06), (.05, .05), (.045, .015)], [G, G][0], METAL, 8, fine=2); s.rod((q * -.1, 1.2, .24), (q * .16, 1.62, .2), .012, ['b5432f', '2a5a9a'][q > 0], METAL); [s.rod((q * .055, HY + .012, .102), (q * .085, HY + .008, .07), .003, INK) for _ in (0,)]
s = person("Zoroaster", 'b98458', 'f0ead8', robe=.88, hair='b9b0a2', beard='c9c1b4', blen=.26, long=.18, right=HOLD, left=(.02, -.1, .3), belt='c9a24a', old=True); turban(s, 'f4efe2', fat=.05); drape(s, 'e6dcc0', G); staff(s, -.28, .28, 1.95); s.lathe(.22, 1.34, .32, [(.03, 0), (.06, .04), (.065, .05)], G, METAL, 10); s.lathe(.22, 1.39, .32, [(.045, 0), (.03, .07), (.001, .15)], 'ff9a30', GLOW, 8)
s = person("Pythia", 'd2a07c', 'a8344a', robe=.88, lady=True, hair='4a2f1c', long=.12, bun=(.03, -.14, .05), right=(-.06, -.05, .28), left=(-.06, -.25, .27), belt=G, sleeve='d2a07c', eye='5a6a4a'); drape(s, 'c85a5e', G)
for q in (-1, 1): [s.loft([(q * sin(a) * .118, HY + .075 + i * .004, cos(a) * .13), (q * sin(a) * .15, HY + .115 + i * .004, cos(a) * .155)], [(.004, .018), (.002, .002)], ['5a8a3a', '6f9a44'][i % 2], LEAF, 5) for i, a in enumerate([.15, .5, .85, 1.2, 1.55, 1.9])]
s.lathe(.12, 1.17, .3, [(.02, 0), (.09, .03), (.1, .05)], G, METAL, 12); s.loft([(-.25, 1.3, .3), (-.26, 1.5, .31), (-.22, 1.62, .3)], [.006, .005, .003], '5a7a3a'); [s.loft([(-.255, 1.36 + i * .05, .305), (-.255 + (-1) ** i * .06, 1.4 + i * .05, .31)], [(.016, .004), (.002, .002)], '5a8a3a', LEAF, 5) for i in range(5)]
s = person("Sappho", 'c9946c', '6a5aa0', robe=.88, lady=True, hair='2a1812', curl=.01, thick=.026, bun=(.05, -.13, .055), right=(.12, -.24, .26), left=(-.0, -.22, .26), belt=G, sleeve='c9946c'); ring(s, .062, .12, .018, G, METAL); drape(s, '8f7fc4', G)
for q in (-1, 1): s.loft([(.05 + q * .05, 1.12, .32), (.05 + q * .13, 1.25, .32), (.05 + q * .1, 1.42, .32), (.05 + q * .12, 1.5, .32)], [.014, .014, .012, .01], 'c2904a', WOOD, 6, fine=2)
s.lathe(.05, 1.03, .32, [(.03, 0), (.1, .04), (.09, .12), (.04, .14)], '9a6a34', WOOD, 12, sz=.4); s.rod((-.07, 1.45, .32), (.17, 1.45, .32), .01, 'c2904a', WOOD); [s.rod((.0 + i * .025, 1.1, .345), (.0 + i * .025, 1.45, .335), .0022, WHITE) for i in range(5)]
s = person("Abraham", 'b07c54', 'd8c6a0', robe=.88, hair='dcd6ca', line=.7, long=.2, beard='e8e2d6', blen=.26, right=HOLD, left=(-.02, -.1, .3), belt='7a4a2a', old=True, eye='3a2416', cape='6a4630'); veil(s, 'cdb48a', .3, inner='e6d8b8'); ring(s, .06, .128, .022, '5a3a24'); staff(s, -.29, .27, 2.0, '7a5636'); [s.box(.0, 1.34 - i * .1, .145, .3 - i * .01, .02, .02, '8a5a34') for i in range(2)]
s = person("Buddha", 'c4905e', 'd98a2a', bare=True, sleeve='c4905e', robe=.88, gown='d98a2a', hair='17151c', line=.78, thick=.02, curl=.014, bun=(.15, -.01, .05), right=(-.0, .0, .27), left=(-.1, -.34, .24), belt=None, eye='2a1a12'); drape(s, 'd98a2a'); [ell(s, q * .108, HY - .05, 0, .011, .032, .013, 'c4905e') for q in (-1, 1)]; ell(s, 0, HY + .052, .125, .006, .006, .004, 'f0e0b0')
s = person("Jesus", 'c08a60', 'f0e8d6', robe=.88, hair='3a2416', line=.74, long=.28, thick=.022, side=0, beard='3a2416', blen=.075, right=(-.04, .02, .28), left=(.0, -.24, .28), belt='c9b48a', eye='3a2616', cape='8a2f2a'); s.loft([(.15, 1.5, .06), (.1, 1.3, .15), (-.02, 1.08, .15), (-.13, .94, .1)], [(.06, .014)] * 4, '8a2f2a', PLAIN, 6, fine=2)
s = person("Nanak", 'c89066', 'e8a83a', robe=.88, hair='ece8e0', beard='f2eee6', blen=.24, right=(-.02, .0, .28), left=(-.08, -.22, .28), belt=None, old=True, eye='2a1a12', cape='f2ecdc'); turban(s, 'e8902a', fat=.05, band='f2ecdc'); beads(s, ['7a4a24', '9a6234'], .11, 1.45, 15, .012, .1); s.loft([(.15, 1.52, .05), (.1, 1.3, .14), (.03, 1.1, .15)], [(.045, .012)] * 3, 'f2ecdc', PLAIN, 6, fine=2)
# As in the old Ottoman and Persian paintings, the Prophet of Islam wears a white veil over his face and a halo of flame.
s = person("Muhammad", 'c08a60', 'f2ecdc', robe=.88, hair=None, right=(-.02, -.02, .28), left=(-.08, -.22, .28), belt='c9a24a', cape='1f7a4a', eye='2a1a12'); turban(s, 'f6f2e8', fat=.055, band='1f7a4a')
s.loft([(0, HY + .06, .092), (0, HY + .0, .116), (0, HY - .09, .116), (0, HY - .19, .124), (0, HY - .29, .135)], [(.088, .035), (.09, .06), (.088, .068), (.084, .05), (.06, .02)], 'f7f1e2', PLAIN, 14, fine=3); s.loft([(0, HY + .0, .03), (0, HY - .12, .04), (0, HY - .26, .05)], [(.112, .11), (.115, .115), (.135, .12)], 'f6f2e8', PLAIN, 16, fine=2)
for i in range(17):
    a = -2.0 + 4.0 * i / 16; h = .3 + .075 * (i % 2) + .07 * cos(a); s.loft([(.1 * sin(a), HY + .02 + .1 * cos(a), -.13), (.21 * sin(a), HY + .02 + .21 * cos(a), -.135), (h * sin(a + .06), HY + .02 + h * cos(a + .06), -.14)], [(.036, .008), (.03, .008), (.002, .004)], 'ffc03a' if i % 2 else 'f0952a', GLOW, 6, fine=2)
s = person("Laozi", 'd8ab82', '6f7f92', robe=.88, hair='ece8e0', line=1.0, bun=(.17, -.01, .04), beard='f2efe8', blen=.38, right=HOLD, left=HOLDL, belt=WHITE, old=True, eye='2a1c14'); s.rod((-.08, HY + .17, 0), (.08, HY + .17, 0), .006, OAK); s.loft([(-.05, 1.52, .07), (.03, 1.35, .15), (.1, 1.1, .13)], [(.012, .02)] * 3, WHITE, PLAIN, 5, fine=2); staff(s, -.29, .27, 1.98, '8a6238'); s.loft([(-.29, 1.98, .27), (-.25, 2.08, .27), (-.19, 2.04, .27)], [.02, .022, .016], '8a6238', WOOD, 6, fine=2); scroll(s, .12, 1.22, .3, .09, 'c9ab6a')
s = person("Mahavira", 'b07a50', 'f7f4ec', bare=True, sleeve='b07a50', robe=.86, gown='f7f4ec', hair='15100d', line=.7, curl=.012, thick=.016, bun=(.14, -.02, .045), right=(-.02, .0, .26), left=(-.1, -.36, .22), belt=None); drape(s, 'f7f4ec'); [ell(s, q * .108, HY - .045, 0, .012, .025, .014, 'b07a50') for q in (-1, 1)]; ell(s, 0, HY + .05, .125, .006, .009, .004, 'b5432f')
s = person("Sun Tzu", 'cf9f74', '7a1f28', robe=.6, hair='17120f', beard='17120f', blen=.13, bun=(.16, -.01, .045), right=(-.06, -.5, .1), left=(-.06, -.18, .28), belt='2a2226', eye='1f140e', sleeve='3a2226'); s.box(0, HY + .13, -.01, .07, .07, .07, G, METAL, top=.8)
for i in range(5):
    for j in range(5): s.box(-.12 + j * .06, 1.02 + i * .085, .135 + (.012 if i > 2 else 0) - abs(j - 2) * .018, .054, .075, .02, '5a2a28' if (i + j) % 2 else '6b3230', METAL)
[s.loft([(q * .14, 1.52, 0), (q * .24, 1.47, 0), (q * .28, 1.34, 0)], [(.08, .03), (.1, .03), (.09, .015)], '5a2a28', METAL, 8) for q in (-1, 1)]; [s.box(.08 + i * .025, 1.1, .3 + i * .002, .022, .25, .012, 'c9a868', WOOD) for i in range(7)]; s.rod((-.3, 1.0, .05), (-.33, .35, -.2), .018, '2a2226'); s.rod((-.28, 1.0, .08), (-.27, 1.12, .12), .02, G, METAL)
s = person("Herodotus", 'c08a62', 'e8dfc8', robe=.86, hair='8a7a68', curl=.012, thick=.022, beard='8a7a68', blen=.15, right=(-.0, -.16, .28), left=(-.1, -.2, .27), sleeve='c08a62', belt=None, old=True); drape(s, '4f7a8a', G); scroll(s, .07, 1.22, .3, .12); quill(s, -.2, 1.27, .32)
s = person("Archimedes", 'c9966c', 'c9b48a', robe=.86, hair='d8d2c6', line=1.15, side=-.2, curl=.012, beard='e0dbd0', blen=.17, right=(-.02, -.1, .3), left=(-.06, -.22, .28), sleeve='c9966c', belt=None, old=True); drape(s, 'eae2cc', '8a3a2a'); [s.rod((-.22, 1.56, .3), (-.22 + q * .06, 1.3, .31), .007, G, METAL) for q in (-1, 1)]; s.blob(.15, 1.27, .32, .075, '4a86a8', GLASS, 1, 9); ring(s, -.49, .078, .008, G, METAL) if False else s.lathe(.15, 1.262, .32, [(.079, 0), (.079, .012)], G, METAL, 14)
s = person("Zhang Qian", 'd0a076', '2f5f58', robe=.86, hair='17120f', beard='17120f', blen=.07, bun=(.13, -.03, .05), right=HOLD, left=(-.06, -.24, .26), belt='8a3a2a', eye='1f140e', cape='7a5a34'); s.box(0, HY + .1, -.01, .15, .07, .17, INK, top=.86); s.box(0, HY + .17, -.03, .06, .05, .1, INK); s.loft([(.06, 1.54, .06), (-.02, 1.38, .15), (-.1, 1.1, .13)], [(.012, .022)] * 3, 'c9a24a', PLAIN, 5, fine=2); staff(s, -.29, .27, 2.1, 'a07a44'); [s.lathe(-.29, 1.98 - i * .13, .27, [(.02, 0), (.05, -.05), (.045, -.09)], 'd8cfc0', FUR, 8) for i in range(3)]; scroll(s, .13, 1.2, .3, .08, 'ded0a4')
s = person("Nagarjuna", 'a56c44', 'c8742c', robe=.88, sleeve='a56c44', hair='1a1310', line=.75, thick=.006, right=(.02, -.0, .26), left=(-.1, -.3, .24), belt=None); drape(s, 'a8421f', 'e0a83c'); beads(s, ['6a3a20'], .11, 1.45, 13, .014, .12); [s.loft([(sin(a) * .06, HY + .12 + cos(a) * .06, -.13), (sin(a) * .2, HY + .1 + cos(a) * .2, -.1), (sin(a) * .23, HY + .1 + cos(a) * .23, -.05)], [(.02, .012), (.03, .012), (.012, .012)], ['4a8a5a', '3a7a6a'][i % 2], PLAIN, 6, fine=2) for i, a in enumerate([-1.2, -.8, -.4, 0, .4, .8, 1.2])]
s = person("Mani", 'c48f64', '3a6fae', robe=.88, hair='2a1a12', long=.2, beard='2a1a12', blen=.1, right=UP, left=HOLDL, belt=G, cape='c23f5a'); cap(s, .05, .115, .2, WHITE); ring(s, .045, .124, .045, G, METAL); s.loft([(0, 1.5, .09), (0, 1.3, .15), (0, 1.0, .13)], [(.03, .008)] * 3, G, PLAIN, 5, fine=2); book(s, .09, 1.24, .3, '8a2a3a', .2, .24); s.rod((-.23, 1.28, .32), (-.19, 1.45, .33), .006, OAK)
s = person("Hypatia", 'd2a07a', 'f0ebde', robe=.88, lady=True, hair='5a3420', curl=.008, thick=.022, bun=(.03, -.15, .055), right=(-.0, -.08, .3), left=(-.08, -.22, .27), belt='4a7aa8', eye='4a6a5a', sleeve='d2a07a'); drape(s, '4a7aa8', G); ring(s, .065, .118, .014, 'b98a45', METAL); scroll(s, .1, 1.2, .3, .08)
for a in (0, 1.05, 2.1):
    n = 14; v = [(-.21 + .075 * cos(tau * i / n) * cos(a), 1.46 + .075 * sin(tau * i / n), .32 + .075 * cos(tau * i / n) * sin(a)) for i in range(n)]; [s.rod(v[i], v[(i + 1) % n], .005, G, METAL, n=4) for i in range(n)]
s.blob(-.21, 1.46, .32, .022, '4a86a8'); s.rod((-.21, 1.3, .32), (-.21, 1.385, .32), .008, G, METAL)
s = person("Adi Shankara", 'a8703f', 'e07a2a', robe=.88, sleeve='a8703f', hair=None, brow=INK, right=HOLD, left=(-.04, -.08, .28), belt=None); drape(s, 'ea8a34'); cap(s, .06, .114, .09, 'e07a2a'); [s.box(0, HY + .062 + i * .014, .121 - i * .006, .07, .006, .006, 'f4efe2') for i in range(3)]; beads(s, ['5a2f1c'], .12, 1.45, 15, .014, .14); staff(s, -.29, .27, 2.05, '9a6a3a'); s.box(-.27, 1.82, .28, .1, .14, .02, 'e07a2a'); book(s, .15, 1.4, .31, 'b08850', .16, .07)
s = person("Murasaki Shikibu", 'eed3b8', 'b03a5a', robe=.9, lady=True, hair='100c0c', line=.82, long=.62, thick=.016, right=(.0, -.2, .28), left=(-.08, -.22, .27), belt=None, eye='1f140e', brow='4a3a34')
for i, c in enumerate(['e8dcc4', '6a9a5a', 'e0a83c', 'b03a5a', '6a3a7a']):
    for q in (-1, 1): s.loft([(q * (.05 + i * .016), 1.555 - i * .004, .03), (q * (.02 + i * .02), 1.4, .13 + i * .008), (q * -.05 + q * i * .022, 1.05, .13 + i * .009)], [(.012, .016)] * 3, c, PLAIN, 5, fine=2)
[s.loft([(q * .2, 1.42, 0), (q * .27, 1.2, .1), (q * .16, 1.12, .25), (q * .18, .85, .24)], [.06, .09, .09, (.07, .02)], '6a3a7a', PLAIN, 8, fine=2) for q in (-1, 1)]; scroll(s, .09, 1.25, .33, .09, 'f0e6cc'); s.rod((-.2, 1.2, .33), (-.15, 1.4, .34), .006, INK)
s = person("Ibn Sina", 'c08c60', '27506a', robe=.88, hair='241812', beard='241812', blen=.17, right=(-.02, -.1, .3), left=HOLDL, belt='c9a24a', cape='1f3a50'); turban(s, 'f2ecdc', fat=.055, band='8a2f2a'); s.loft([(0, 1.5, .09), (0, 1.3, .15), (0, 1.0, .13)], [(.035, .008)] * 3, 'e6dcc0', PLAIN, 5, fine=2); book(s, .12, 1.22, .3, '6a2f22', .2, .25); s.lathe(-.23, 1.38, .31, [(.035, 0), (.045, .05), (.015, .1), (.02, .13)], '7fc0b0', GLASS, 10)
s = person("Hildegard of Bingen", 'e2b896', '23222a', robe=.9, lady=True, hair=None, brow='7a5a40', right=UP, left=HOLDL, belt=OAK, eye='5a7a94'); veil(s, '23222a', .4, inner='f4f0e6'); beads(s, [G], .06, 1.42, 7, .009, .14); s.box(0, 1.2, .165, .018, .1, .012, G, METAL); s.box(0, 1.25, .165, .06, .018, .012, G, METAL); book(s, .09, 1.22, .3, '7a2a2a', .22, .26); quill(s, -.22, 1.3, .32)
s = person("Ibn Battuta", 'a06c42', 'd8c79a', robe=.88, hair='1c1410', beard='1c1410', blen=.09, right=HOLD, left=(-.04, -.2, .28), belt='8a3a2a', cape='7a3a2a'); turban(s, 'e8dcc0', fat=.05, band='2f7a6a'); s.loft([(0, 1.52, .085), (0, 1.3, .15), (0, 1.05, .13)], [(.02, .008)] * 3, '2f7a6a', PLAIN, 5, fine=2); s.loft([(.18, 1.5, .06), (.02, 1.25, .16), (-.17, 1.0, .1)], [(.01, .014)] * 3, SKINBAG, PLAIN, 5, fine=2); s.box(-.22, .82, .08, .1, .18, .2, SKINBAG); staff(s, -.29, .28, 1.95); s.lathe(.16, 1.27, .31, [(.06, 0), (.06, .02)], G, METAL, 14)
s = person("Zheng He", 'd4a478', 'a82a30', robe=.86, hair='17120f', right=(-.03, -.1, .3), left=(-.02, -.4, .16), belt='2f5a9a', eye='1f140e', cape='2f4a7a'); cap(s, .045, .118, .11, INK); s.box(0, HY + .1, -.05, .16, .12, .08, INK, top=.9); [ell(s, q * .17, HY + .1, -.06, .075, .022, .01, INK) for q in (-1, 1)]; s.box(0, 1.2, .14, .19, .19, .02, G, METAL); s.box(0, 1.215, .152, .15, .16, .01, '2f6a8a'); s.loft([(-.05, 1.23, .16), (0, 1.32, .165), (.05, 1.27, .16)], [.01, .014, .006], G, METAL, 5, fine=3); s.rod((-.24, 1.34, .28), (-.19, 1.44, .56), .02, G, METAL, .028, 9)
s = person("Joan of Arc", 'ecc4a2', STEEL, legs='8a9299', boot='6f767c', lady=True, hair='5a3a22', line=.62, thick=.03, side=-.75, right=(-.06, -.1, .28), left=(.03, -.42, .14), belt=OAK, glove=STEEL, eye='5a7a94'); fringe(s, '5a3a22', .05)
s.lathe(0, 1.02, 0, [(.165, 0), (.15, .1), (.19, .3), (.2, .4), (.12, .48)], STEEL, METAL, 16, sz=.82); s.lathe(0, 1.48, 0, [(.11, 0), (.082, .06), (.088, .075)], 'cfd6da', METAL, 14); [ell(s, q * .2, 1.43, 0, .085, .07, .085, 'cfd6da', METAL, 10, 6) for q in (-1, 1)]; [ell(s, q * .2, 1.38, 0, .078, .05, .08, STEEL, METAL, 10, 5) for q in (-1, 1)]; s.lathe(0, .7, 0, [(.24, 0), (.165, .24)], WHITE, PLAIN, 14, sz=.9); s.rod((-.26, .4, .28), (-.26, 2.5, .28), .017, OAK, WOOD, n=7); s.add([(-.26, 2.45, .28), (-.26, 1.95, .28), (-.8, 2.2, .24), (-.26, 2.45, .29), (-.26, 1.95, .29), (-.8, 2.2, .25)], [(0, 1, 2), (5, 4, 3)], WHITE, sheet=True); [s.box(-.38 - i * .1, 2.17, .283 - i * .008, .03, .07, .02, G) for i in range(3)]; s.rod((.24, .95, .02), (.3, .3, -.1), .016, OAK)
s = person("Kabir", 'a26a40', 'e8dcc0', robe=.8, hair='d8d2c6', beard='e6e0d4', blen=.12, right=(.04, -.24, .27), left=(-.08, -.2, .28), belt=None, old=True, cape=None); cap(s, .045, .12, .13, 'c85a2a'); ring(s, .04, .124, .03, 'e0a83c'); s.loft([(0, HY + .17, 0), (.03, HY + .22, -.01)], [.012, .004], 'e8e0d0', FUR, 5); beads(s, ['7a4a24', '9a6234'], .11, 1.45, 13, .013, .1); s.loft([(.15, 1.5, .05), (.19, 1.2, .13), (.2, .95, .12)], [(.05, .012)] * 3, 'c85a2a', PLAIN, 6, fine=2); s.lathe(.14, 1.18, .33, [(.05, 0), (.07, .05), (.05, .12)], '9a5a2a', WOOD, 10); s.rod((.14, 1.3, .33), (-.18, 1.62, .33), .011, 'b07a40', WOOD); s.rod((.14, 1.26, .39), (-.16, 1.61, .35), .002, WHITE)
s = person("Leonardo da Vinci", 'dcae88', '8a3a3a', robe=.75, hair='cdc4b6', long=.2, line=1.0, beard='d8d0c2', blen=.3, right=(-.0, -.1, .3), left=HOLDL, belt=OAK, cape='3a2f3a', old=True, eye='5a6a5a'); s.lathe(0, HY + .085, -.01, [(.115, 0), (.155, .02), (.15, .05), (.08, .08), (.001, .085)], '2a2028', PLAIN, 16, sz=1.1); s.loft([(0, 1.5, .09), (0, 1.35, .148), (0, 1.1, .13)], [(.04, .008), (.03, .008), (.02, .008)], WHITE, PLAIN, 5, fine=2); s.box(.1, 1.08, .3, .24, .28, .015, 'e6d4a4'); [s.rod((.1 + .07 * cos(i * tau / 10), 1.22 + .07 * sin(i * tau / 10), .311), (.1 + .07 * cos((i + 1) * tau / 10), 1.22 + .07 * sin((i + 1) * tau / 10), .311), .003, '6a4024', n=4) for i in range(10)]; s.rod((.1, 1.15, .311), (.1, 1.28, .311), .003, '6a4024'); s.rod((.04, 1.24, .311), (.16, 1.24, .311), .003, '6a4024'); s.rod((-.23, 1.3, .32), (-.18, 1.48, .34), .007, OAK)
s = person("Magellan", 'd8a880', '3a2a34', robe=.32, legs='6a2a30', hair='1f1512', beard='1f1512', blen=.14, thick=.03, side=-.7, right=(-.02, -.1, .3), left=(-.06, -.22, .28), belt=G, cape='6a2a30'); s.lathe(0, HY + .085, -.01, [(.11, 0), (.165, .015), (.16, .035), (.1, .06), (.001, .07)], '1c1518', PLAIN, 16, sz=1.1); s.lathe(0, 1.49, 0, [(.085, 0), (.095, .05), (.08, .055)], WHITE, PLAIN, 16); beads(s, [G], .13, 1.44, 13, .013, .1); s.blob(.15, 1.28, .32, .09, '3f7fa8', PLAIN, 1, 10); [ell(s, .15 + x, 1.28 + y, .39, .03, .025, .016, '8aa860') for x, y in ((-.03, .03), (.035, -.02))]; s.rod((-.23, 1.34, .29), (-.2, 1.42, .5), .016, G, METAL, .024, 9)
s = person("Martin Luther", 'e6b996', '1f1d22', robe=.88, hair='3a261a', line=.66, side=-.35, thick=.02, right=(-.02, -.06, .29), left=HOLDL, belt=None, eye='4a3a2a'); s.lathe(0, HY + .075, -.01, [(.112, 0), (.15, .012), (.145, .04), (.08, .065), (.001, .07)], '15131a', PLAIN, 4 * 4, sz=1.1); s.lathe(0, 1.48, 0, [(.085, 0), (.07, .06)], WHITE, PLAIN, 14); [s.loft([(q * .07, 1.53, .06), (q * .06, 1.35, .15), (q * .055, .95, .135)], [(.03, .012)] * 3, '35313a', PLAIN, 5, fine=2) for q in (-1, 1)]; book(s, .09, 1.24, .3, '5a2f1f', .22, .28); s.box(.09, 1.15, .328, .02, .14, .006, G, METAL); s.box(.09, 1.225, .328, .08, .02, .006, G, METAL)
s = person("Teresa of Ávila", 'dcae88', '6b4630', robe=.9, lady=True, hair=None, brow='3a261a', right=(.1, -.12, .24), left=(-.1, -.12, .24), belt=OAK); veil(s, '1d1a1e', .32, inner='f4f0e6'); s.loft([(0, 1.4, .15), (0, 1.0, .16), (0, .5, .24)], [(.09, .008)] * 3, '5a3826', PLAIN, 6); s.loft([(0, 1.54, -.1), (0, 1.2, -.17), (0, .5, -.28)], [(.2, .03), (.28, .03), (.34, .02)], 'efe6d2', PLAIN, 10); beads(s, ['3a2418'], .05, 1.3, 9, .01, .16); s.box(0, 1.03, .24, .016, .1, .014, G, METAL); s.box(0, 1.085, .24, .055, .016, .014, G, METAL)
s = person("William Shakespeare", 'e8bf9c', '2a2430', robe=.24, legs='4a2f38', hair='4a2f1e', line=1.12, side=-.75, thick=.026, beard='4a2f1e', blen=.02, right=(.0, -.1, .3), left=(-.08, -.2, .28), belt=G); s.lathe(0, 1.5, 0, [(.07, .02), (.16, 0), (.165, .02), (.07, .05)], WHITE, PLAIN, 24); [ell(s, .155 * sin(tau * i / 18), 1.51, .155 * cos(tau * i / 18), .02, .018, .02, ['f8f5ec', 'ded8cc'][i % 2], n=6, m=4) for i in range(18)]; buttons(s, G, 5); quill(s, -.22, 1.32, .32); s.box(.09, 1.12, .3, .17, .23, .01, 'f0e6cc'); [s.box(.09, 1.16 + i * .025, .307, .12, .006, .003, '3a2a20') for i in range(7)]; s.lathe(-.106, HY - .035, .0, [(.008, 0), (.008, .012)], G, METAL, 8)
s = person("Isaac Newton", 'eac4a4', '6a2f26', robe=.4, legs='3a2a24', hair='d2c8ba', line=.78, long=.32, thick=.03, curl=.012, right=(-.02, -.06, .3), left=HOLDL, belt=None, eye='5a6a7a'); star_wig(s, 'd2c8ba'); cravat(s); buttons(s, G, 4, .07); s.blob(-.23, 1.42, .33, .05, 'b5302a', PLAIN, .95, 9); s.rod((-.23, 1.46, .33), (-.22, 1.5, .33), .004, OAK); book(s, .1, 1.22, .3, '3a3a5a', .2, .26)
s = person("Johann Sebastian Bach", 'e8bc9a', '2f3a5a', robe=.4, legs='c9bfa8', hair='e6e0d4', line=.74, thick=.034, curl=.01, side=-.7, right=(-.0, -.06, .3), left=HOLDL, belt=None, brow='6a5a4a', old=True); star_wig(s, 'e6e0d4', .01); star_wig(s, 'dcd5c8', -.02); cravat(s); buttons(s, STEEL, 5, .07); s.box(.1, 1.1, .3, .22, .26, .01, 'f4ecd6'); [s.box(.1, 1.14 + j * .06 + i * .008, .307, .18, .002, .003, INK) for j in range(3) for i in range(4)]; [ell(s, .03 + i * .035, 1.155 + (i * 7 % 3) * .06, .31, .007, .005, .004, INK, n=5, m=3) for i in range(5)]; quill(s, -.22, 1.35, .32)
s = person("Adam Smith", 'ecc4a4', '8a6a4a', robe=.4, legs='d8cfb8', hair='ddd6ca', line=.8, thick=.024, side=-.5, right=(-.0, -.12, .3), left=HOLDL, belt=None, brow='7a6a5a', eye='6a7a8a'); [ell(s, q * .115, HY - .03 - i * .04, .0, .022, .022, .045, 'ddd6ca', FUR, 8, 5) for q in (-1, 1) for i in range(2)]; s.loft([(0, HY - .05, -.12), (0, HY - .22, -.15)], [.03, .012], 'ddd6ca', FUR, 7); ell(s, 0, HY - .08, -.14, .04, .02, .02, INK); cravat(s); [s.loft([(q * .07, 1.5, .07), (q * .08, 1.35, .146), (q * .03, 1.05, .135)], [(.02, .01)] * 3, '6a4f36', PLAIN, 5, fine=2) for q in (-1, 1)]; book(s, .1, 1.22, .3, '2f5a4a', .22, .27); [s.lathe(-.23, 1.35 + i * .012, .33, [(.034, 0), (.034, .009)], G, METAL, 12) for i in range(4)]
s = person("Katsushika Hokusai", 'dcae84', '3f5f86', robe=.88, hair='cfcac0', line=1.25, side=-.2, thick=.006, right=(-.02, -.06, .3), left=HOLDL, belt='2a2f3a', old=True, eye='1f140e', brow='b8b2a8'); [s.loft([(q * .07, 1.545, .03), (q * .03, 1.4, .14), (q * -.05, 1.05, .135)], [(.018, .016)] * 3, WHITE, PLAIN, 5, fine=2) for q in (-1, 1)]; ell(s, 0, HY + .13, -.06, .025, .02, .035, 'cfcac0', FUR); s.rod((-.22, 1.25, .33), (-.23, 1.52, .32), .009, 'c2a468'); s.loft([(-.22, 1.25, .33), (-.22, 1.2, .33)], [.012, .002], INK, FUR, 6); s.box(.1, 1.1, .3, .27, .2, .01, 'e8dcc0'); s.loft([(-.02, 1.14, .308), (.05, 1.24, .31), (.12, 1.26, .31), (.15, 1.2, .31)], [(.004, .012), (.004, .022), (.004, .018), (.003, .004)], '2f5f94', PLAIN, 6, fine=3); s.add([(.13, 1.12, .309), (.22, 1.12, .309), (.175, 1.18, .309)], [(0, 1, 2)], '5a7a94', sheet=True)
s = person("Ludwig van Beethoven", 'e4b490', '2f2a30', robe=.4, legs='8a8278', hair='6a625a', line=.8, thick=.045, curl=.028, side=-.55, right=(-.0, .02, .3), left=HOLDL, belt=None, brow='3a322c', old=True); lapels(s, WHITE, None, '2f2a30'); s.lathe(0, 1.49, 0, [(.09, 0), (.084, .07)], WHITE, PLAIN, 14); [s.loft([(0, 1.53, .1), (q * .05, 1.49, .12), (q * .07, 1.45, .13)], [.014, .022, .008], 'b5302a', PLAIN, 6) for q in (-1, 1)]; ell(s, 0, 1.53, .098, .022, .02, .014, 'b5302a'); s.rod((-.22, 1.42, .32), (-.3, 1.68, .42), .005, WHITE); s.box(.1, 1.1, .3, .22, .26, .01, 'f4ecd6'); [s.box(.1, 1.14 + j * .06 + i * .008, .307, .18, .002, .003, INK) for j in range(3) for i in range(4)]
s = person("Ada Lovelace", 'f0cdb0', '5a2a6a', robe=.9, lady=True, hair='2a1a14', line=.8, thick=.014, bun=(.1, -.1, .06), right=(-.0, -.12, .3), left=HOLDL, belt='3a1a4a', eye='4a5a6a'); [ell(s, q * .1, HY - .03 - i * .032, .02, .024, .02, .028, '2a1a14', FUR, 8, 5, .05) for q in (-1, 1) for i in range(4)]; s.lathe(0, 1.4, 0, [(.225, 0), (.2, .06), (.13, .1)], 'e8e0ea', PLAIN, 20, sz=.75); s.lathe(0, HY + .1, -.04, [(.1, 0), (.1, .015)], G, METAL, 16); beads(s, [WHITE], .06, 1.52, 9, .009, .05); s.lathe(0, .1, 0, [(.42, 0), (.38, .3), (.2, .78)], '5a2a6a', PLAIN, 16); s.box(.1, 1.12, .3, .22, .22, .012, 'ead8a8'); [s.box(.02 + i % 6 * .032, 1.15 + i // 6 * .045, .307, .012, .02, .003, '3a2a20') for i in range(24) if i * 7 % 5 != 1]; quill(s, -.22, 1.28, .32)
s = person("Florence Nightingale", 'f0ceb2', '2f3440', robe=.9, lady=True, hair='6a4428', line=.8, thick=.012, bun=(-.02, -.12, .055), right=(-.03, -.02, .3), left=(-.05, -.35, .18), belt=None, eye='5a6a7a'); cap(s, .07, .112, .08, 'f6f2ea'); ring(s, .06, .122, .03, WHITE); s.lathe(0, 1.5, 0, [(.085, 0), (.066, .05)], WHITE, PLAIN, 14); s.loft([(0, 1.33, .152), (0, 1.0, .15), (0, .3, .32)], [(.09, .008), (.12, .01), (.22, .01)], 'f4f0e6', PLAIN, 6); s.lathe(-.22, 1.33, .34, [(.045, 0), (.045, .02), (.04, .02), (.04, .13), (.05, .14), (.02, .18)], 'c9a24a', METAL, 10); s.lathe(-.22, 1.36, .34, [(.043, 0), (.043, .09)], 'ffd27a', GLOW, 10); s.loft([(-.27, 1.5, .34), (-.22, 1.57, .34), (-.17, 1.5, .34)], [.004] * 3, 'c9a24a', METAL, 4, fine=3)
s = person("Vincent van Gogh", 'e8b896', '2f5a7a', legs='4a4436', hair='b5561f', line=.85, thick=.016, curl=.008, beard='c2601f', blen=.03, right=(-.0, -.04, .3), left=(-.08, -.18, .28), belt=None, eye='4a8a7a', robe=.18); s.lathe(0, HY + .075, 0, [(.125, .005), (.215, 0), (.22, .012), (.125, .02)], 'e0c068', THATCH, 20, sz=1.05); cap(s, .08, .125, .09, 'e0c068', THATCH); ring(s, .085, .128, .02, '3a5a4a'); s.lathe(0, 1.49, 0, [(.095, 0), (.075, .05)], '4a7a94', PLAIN, 12); buttons(s, 'd8cfb8', 5); s.lathe(.12, 1.24, .33, [(.11, 0), (.11, .012)], 'a87a48', WOOD, 16, sz=.75); [ell(s, .06 + i * .03, 1.257, .3 + (i % 2) * .06, .014, .008, .014, c) for i, c in enumerate(['e8c030', '2f5fa8', 'f0ead8', 'b5302a', '3a8a5a'])]; s.rod((-.22, 1.3, .32), (-.25, 1.52, .36), .006, OAK); ell(s, -.255, 1.54, .365, .01, .022, .01, 'e8c030')
s = person("Nikola Tesla", 'e6bc9c', '23242b', legs='23242b', robe=.2, hair='15110f', line=.8, thick=.014, side=-.25, mous='15110f', right=(-.02, .0, .3), left=(.03, -.44, .1), belt=None, eye='5a7a94'); lapels(s, WHITE, '3a3a44'); [ell(s, q * .035, HY + .125, .05, .045, .02, .06, '15110f', FUR) for q in (-1, 1)]; s.lathe(-.23, 1.43, .33, [(.014, 0), (.014, .03), (.045, .07), (.045, .1), (.001, .14)], 'ffe9a0', GLOW, 10); [s.loft([(-.23, 1.54, .33), (-.23 + sin(a) * .06, 1.6 + cos(a) * .02, .33), (-.23 + sin(a) * .1, 1.62 + cos(a) * .08, .34)], [.004, .003, .001], '9fd8ff', GLOW, 4) for a in (-1.2, -.3, .5, 1.3)]
s = person("Marie Curie", 'ecc8ac', '26252c', robe=.9, lady=True, hair='8a7f74', line=.78, thick=.034, curl=.012, bun=(.12, -.07, .055), right=(-.02, -.02, .3), left=(-.08, -.2, .28), belt=None, eye='6a7a8a', old=True); s.lathe(0, 1.5, 0, [(.09, 0), (.062, .075)], '34323c', PLAIN, 14); buttons(s, '4a4854', 5); s.lathe(-.22, 1.38, .33, [(.03, 0), (.045, .02), (.045, .06), (.015, .1), (.015, .15)], '8affc0', GLOW, 10); s.rod((.12, 1.18, .33), (.12, 1.42, .33), .017, 'b8e0ea', GLASS, n=8); s.rod((.12, 1.18, .33), (.12, 1.29, .33), .0175, '6ae0ff', GLOW, n=8)
s = person("Scott Joplin", '7a4c30', '3a3540', legs='2a2730', robe=.16, hair='120d0b', line=.76, side=-.15, thick=.01, right=(-.0, -.14, .3), left=HOLDL, belt=None); lapels(s, WHITE, None, '3a3540', '8a2a34'); s.loft([(0, 1.28, .15), (0, 1.08, .135)], [(.06, .008), (.08, .008)], '8a6a3a', PLAIN, 6); s.box(.08, 1.1, .3, .25, .28, .01, 'e8d49a'); s.box(.08, 1.31, .307, .2, .04, .004, '8a2a34'); [s.box(-.02 + i * .025, 1.13, .308, .021, .12, .006, WHITE) for i in range(9)]; [s.box(-.008 + i * .025, 1.18, .313, .012, .07, .006, INK) for i in (0, 1, 3, 4, 5, 7)]
s = person("Mahatma Gandhi", 'a06c44', 'f6f3ea', bare=True, sleeve='a06c44', robe=.5, gown='f6f3ea', legs='a06c44', boot='8a5a38', hair=None, brow='b8b2a8', mous='cfcac0', right=HOLD, left=(.02, -.42, .16), belt=None, old=True); drape(s, 'f6f3ea'); s.loft([(-.2, 1.48, -.05), (-.17, 1.5, .04), (-.13, 1.25, .14), (-.12, 1.0, .13)], [(.03, .06), (.03, .06), (.02, .06), (.015, .05)], 'f0ecdf', PLAIN, 8, fine=2); glasses(s, 'b0a070', .024); staff(s, -.29, .27, 1.85, '9a7040'); s.lathe(.1, .96, .13, [(.028, 0), (.028, .012)], G, METAL, 10)
s = person("Frida Kahlo", 'cf9a70', 'b5304a', robe=.9, gown='2f6a5a', lady=True, hair='120d0c', line=.85, thick=.016, bun=(.12, -.04, .06), right=(-.0, -.06, .3), left=(-.08, -.2, .28), belt=G, eye='241510', brow='120d0c'); s.loft([(-.018, HY + .041, .127), (0, HY + .037, .129), (.018, HY + .041, .127)], [.004] * 3, '120d0c', FUR, 5); [ell(s, sin(a) * .1, HY + .115 + cos(a) * .035, .05 + cos(a * .7) * .02, .034, .032, .028, c, PLAIN, 8, 5, .1) for a, c in ((-1.4, 'e0a030'), (-.75, 'd83a4a'), (0, 'f06a7a'), (.75, 'd83a4a'), (1.4, 'e0a030'))]; [ell(s, sin(a) * .1, HY + .115 + cos(a) * .035, .078 + cos(a * .7) * .02, .012, .012, .008, 'f8e08a') for a in (-1.4, -.75, 0, .75, 1.4)]; beads(s, ['2f9a7a', '2f9a7a', G], .11, 1.47, 13, .018, .08); [s.loft([(q * .106, HY - .035, .01), (q * .108, HY - .085, .012)], [.006, .012], G, METAL, 6) for q in (-1, 1)]; s.loft([(-.21, 1.47, -.02), (-.19, 1.4, .09), (-.12, 1.1, .15)], [(.03, .05)] * 3, 'e0a030', PLAIN, 6, fine=2); s.loft([(.21, 1.47, -.02), (.19, 1.4, .09), (.12, 1.1, .15)], [(.03, .05)] * 3, 'e0a030', PLAIN, 6, fine=2); s.rod((-.22, 1.3, .32), (-.24, 1.52, .35), .006, OAK); ell(s, -.243, 1.54, .352, .01, .02, .01, 'd83a4a')
s = person("Katherine Johnson", 'a87450', '3a7a8a', robe=.6, legs='a87450', lady=True, hair='1a1210', line=.76, thick=.035, curl=.01, side=-.35, right=(-.0, -.1, .3), left=HOLDL, belt=INK, eye='2a1a12'); glasses(s, '2a1c18', .027, True); s.lathe(0, 1.48, 0, [(.115, 0), (.07, .055)], WHITE, PLAIN, 14); beads(s, ['f4f0e8'], .075, 1.51, 11, .011, .05); s.box(.09, 1.1, .3, .23, .28, .012, 'f0f0ea'); s.loft([(0, 1.16, .309), (.08, 1.32, .309), (.18, 1.17, .309)], [.004] * 3, 'c23a2a', PLAIN, 4, fine=4); s.rod((-.0, 1.14, .309), (.19, 1.14, .309), .002, INK); s.rod((-.0, 1.14, .309), (-.0, 1.35, .309), .002, INK); s.rod((-.22, 1.27, .33), (-.17, 1.43, .34), .006, 'e8b030')
def cosmo(name, skin, suit, trim, **k):
    s = person(name, skin, suit, suit, robe=0, boot='e8e8e4', glove='e8e4da', belt='4a4e54', **k)
    s.lathe(0, 1.47, 0, [(.13, 0), (.14, .02), (.14, .05), (.12, .06)], 'c8d0d6', METAL, 18); ring(s, -.17, .125, .03, 'e8ecee', METAL)
    def visor(az, el):
        a = abs(az); m = step(.75, 1.15, a + max(0, el - .5) * 1.3 + max(0, -el - .75) * 1.2); x, y, z = head(az, el, -.016 + .072 * m); return (x * 1.08, y, z)
    with s.push(0, HY, 0): shell(s, visor, 'f4f4f0', 30, 18, -1.25, 1.5)
    for q in (-1, 1): s.loft([(q * .1, 1.3, .15), (q * .13, 1.1, .16), (q * .05, 1.0, .15)], [.014] * 3, trim, PLAIN, 6, fine=3); s.lathe(q * .225, 1.33, 0, [(.085, 0), (.085, .03)], trim, PLAIN, 10)
    s.box(0, 1.12, .135, .13, .1, .05, 'd8dcde', METAL); [ell(s, -.035 + i * .035, 1.17, .187, .01, .01, .006, c, GLOW) for i, c in enumerate(['ff5a4a', '7aff9a', 'ffd24a'])]; return s
s = cosmo("Yuri Gagarin", 'eac0a0', 'e8752a', '3a6aa8', hair='6a4a30', eye='5a7a94', right=(-.12, .22, .16), left=(.05, -.42, .14))
with s.push(0, HY, .0): [s.box(-.045 + i * .03, .135, .178 - abs(i - 1.5) * .006, .021, .03, .008, 'c22a2a') for i in range(4)]
s = cosmo("Valentina Tereshkova", 'ecc6aa', 'e06a24', 'e8e4da', hair='4a3020', lady=True, eye='4a5a5a', right=(-.05, -.36, .2), left=(-.04, -.12, .28)); fringe(s, '4a3020', .05); s.blob(.16, 1.37, .33, .05, 'e8ecee', METAL, 1, 9); [s.rod((.16, 1.37, .33), (.16 + x, 1.3 + y, .27), .004, STEEL, METAL) for x, y in ((-.1, .0), (.1, .0), (-.08, .16), (.08, .16))]; ell(s, -.1, 1.4, .148, .025, .02, .006, 'f6f4ec')

if __name__ == "__main__":
    K = .029
    for s in P:
        # Heads a little larger than life read better on the map and in the frame.
        for i, p in enumerate(s.v):
            if p[1] > 1.55 and abs(p[0]) < .25 and p[2] < .22:
                k = 1 + .2 * step(1.55, 1.66, p[1]); s.v[i] = np.array([p[0] * k, 1.55 + (p[1] - 1.55) * k - .045 * step(1.55, 1.66, p[1]), p[2] * k])
        v = np.array(s.v); top = 1.95
        for i in range(len(v)): s.c[i] = s.c[i] * (.78 + .24 * min(1, max(0, v[i, 1]) / top))
        s.v = [p * K for p in v]; s.u2 = [(a * K, b) for a, b in s.u2]
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/people.glb"), P); print(len(P), 'people', sum(s.tris() for s in P))
