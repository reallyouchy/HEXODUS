"""The people, horses and hand weapons that every company shares: built from joints, so that art/works.gdshader can bend them.

A figure is modelled in metres in the pose it holds at rest. Every vertex remembers which limb it is on, how far down
that limb it lies and where the hand is; the shader walks, breathes, strikes and falls from those numbers alone.
UV.y  the part (below)            UV2  how the figure fights, how far it lowers its arms at rest
CUSTOM0  hand or joint, and how far along the limb (0 shoulder, 1 hand, 2 what the hand holds)
CUSTOM1  where the figure's hips are, and 0 on foot, 1 in the saddle, 2 standing on something
"""
import math, zlib
from shapes import *
Shape.carry = True
MAIL, SCALE, CLOTH, FLESH, HIDE_ = 16, 17, 18, 19, 20
TORSO, HEADP, ARM_R, ARM_L, LEG_R, LEG_L, SKIRT, CAPE, ARMS, PELVIS = range(20, 30)
STEED, NECK, HOOF, TAILP, STRING, WHEEL, LEVER, RECOIL, OAR, SAIL, FLAG, SHIP, ROTOR, TURRET = range(30, 44)
FREE, CUT, THRUST, BOW, GUN, STAFF, THROW, POLE, LAUNCH = range(9)
SKIN = ['8c5f42', 'a9754f', '6d4732', 'c08c66']
TONE = ['bd8a66', 'b8835a', '7c5036', 'd9a684']
STEEL, BRONZE, IRON, WOODC, LEATHER = 'aab2b8', 'b98a45', '6f767c', '6b4a2e', '5d4029'

# Where the hands are on a bow that is up and ready, and nowhere near drawn.
BOWMAN = dict(left=(-.05, -.04, .55), right=(.34, -.04, .36))
def lum(c): c = hexcol(c); return float(c @ (.3, .59, .11))
def ss(a, b, x): t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def gs(d, s): return math.exp(-(d / s) ** 2)
def warm(c): c = hexcol(c); return c[0] > c[2] * 1.25

def mark(s, start, part, u2=(0, 0), hand=(0, 0, 0), w=0., root=(0, 0, 0), flag=0):
    """Tie everything made since `start` to a part. w is a number or a function of the vertex."""
    for i in range(start, len(s.v)):
        s.u[i] = (s.u[i][0], part); s.u2[i] = tuple(u2)
        s.bone[i] = (*hand, w(s.v[i]) if callable(w) else w, *root, flag)
def start(s):
    if not hasattr(s, 'bone'): s.bone = {}; s.men = []; s.pieces = []; s.solo = False
    return len(s.v)

def along(path):
    """How far down a chain of points a vertex lies: 0 at the first, 1 at the second and so on."""
    p = [np.array(q, float) for q in path]
    def f(v):
        best = (9e9, 0)
        for i in range(len(p) - 1):
            d = p[i + 1] - p[i]; t = float(np.clip((v - p[i]) @ d / max(1e-9, d @ d), 0, 1)); q = float(np.linalg.norm(p[i] + d * t - v))
            if q < best[0] - 1e-6: best = (q, i + t)
        return best[1]
    return f

def ell(s, x, y, z, rx, ry, rz, col, code=PLAIN, n=8, m=5, jitter=0):
    v = [(x + rx * cos(e) * sin(a), y + ry * sin(e), z + rz * cos(e) * cos(a)) for e in [pi * (j / m - .5) * .97 for j in range(m + 1)] for a in [tau * i / n for i in range(n)]]
    f = [(j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i) for j in range(m) for i in range(n)]
    s.add(v, f + [tuple(range(n))[::-1], tuple(range(m * n, m * n + n))], col, code, True, jitter=jitter)

def drape(s, x, z, rows, col, code=CLOTH, n=20, folds=7, deep=.07, sz=.86, seed=0, hem=None, open_=0):
    """Hanging cloth: rows of (radius, height), falling into folds that deepen toward the hem."""
    v = []; f = []; cc = []; m = len(rows) - 1; base = hexcol(col); h = hexcol(hem) if hem is not None else base
    for j, (r, y) in enumerate(rows):
        d = deep * ((m - j) / m) ** 1.1
        for i in range(n):
            a = tau * i / n; w = sin(a * folds + seed + .5 * sin(a * 3 + seed)); k = 1 + d * w + d * .5 * sin(a * 3 + seed * 2)
            split = 1 + open_ * gs(abs(a if a < pi else a - tau), .25) * (m - j) / m
            v.append((x + r * k * split * sin(a), y - (.012 * w if j == 0 else 0), z + r * k * cos(a) * sz)); cc.append((h if j == 0 else base) * (1 + .16 * w * min(1, d * 16)))
    for j in range(m):
        for i in range(n): k = (i + 1) % n; f.append((j * n + i, j * n + k, j * n + n + k, j * n + n + i))
    f.append(tuple(range(n))[::-1]); s.add(v, f, col, code, True, jitter=.02, cols=np.array(cc))

def strips(s, x, y, z, r, L, n, col, code=HIDE_, sz=.86, tip=None):
    for i in range(n):
        a = tau * (i + .5) / n; p, q = sin(a), cos(a) * sz
        s.loft([(x + p * r, y, z + q * r), (x + p * r * 1.13, y - L * .55, z + q * r * 1.13), (x + p * r * 1.2, y - L, z + q * r * 1.2)], [(r * 2.6 / n, .012), (r * 2.7 / n, .012), (r * 2.2 / n, .01)], col, code, 4, up=(p, 0, q))

# ---- Heads ----
def head(s, x, y, z, skin, hair, lady=False, beard=None, mous=None, old=False, brow=None, fine=1):
    """A face turned to +z, its middle at y. Half width .088, half height .125."""
    A, B, C = (.083, .121, .102) if lady else (.089, .125, .106); sk = hexcol(skin); red = mix(skin, 'a8483a', .5); dark = mix(skin, '2a140c', .42); tone_ = skin; na, ne = 16, 11
    v = []; f = []; cc = []
    for j in range(ne + 1):
        el = -1.45 + 2.95 * j / ne
        for i in range(na):
            t = tau * i / na; az = t - .4 * sin(t); az = az if az <= pi else az - tau
            px, py, pz = sin(az) * cos(el), sin(el), cos(az) * cos(el); low = max(0, -py); front = max(0, pz)
            w = 1 - .3 * low ** 1.7 + .05 * max(0, py) * (1 - py); d = 1 - .08 * low * front - (.3 * low if pz < 0 else 0) + (.08 if pz < 0 else 0) * max(0, py + .2)
            q = [px * A * w, py * B, pz * C * d]; X = abs(q[0])
            q[2] += .010 * gs(X - .055, .025) * gs(q[1] + .028, .032) * front - .017 * gs(X - .036, .021) * gs(q[1] - .012, .018) * front + .010 * gs(q[1] - .041, .013) * front * gs(X - .03, .042) - .006 * gs(X - .06, .02) * gs(q[1] + .075, .03) * front + .012 * gs(X, .035) * gs(q[1] + .108, .024) * front
            c = sk * 1.; c = c * (1 - .46 * gs(X - .034, .026) * gs(q[1] - .016, .019) * front) * (1 - .2 * gs(X - .062, .02) * gs(q[1] + .07, .035) * front) * (1 + .1 * gs(X, .05) * gs(q[1] - .075, .03) * front) + (red - c) * .3 * gs(X - .056, .026) * gs(q[1] + .035, .025) * front + (red - c) * .6 * gs(X, .026) * gs(q[1] + .068, .009) * front
            c = c * (1 - .25 * gs(q[1] + .13, .03)); v.append((x + q[0], y + q[1], z + q[2])); cc.append(c)
    for j in range(ne):
        for i in range(na): k = (i + 1) % na; f.append((j * na + i, j * na + k, j * na + na + k, j * na + na + i))
    f += [tuple(range(na))[::-1], tuple(range(ne * na, ne * na + na))]; s.add(v, f, skin, FLESH, True, jitter=0, cols=np.array(cc))
    s.loft([(x, y + .03, z + .093), (x, y - .012, z + .114), (x, y - .034, z + .127), (x, y - .044, z + .108)], [(.0085, .011), (.0115, .015), (.0185, .0135), (.016, .006)], mix(skin, 'b8573a', .13), FLESH, 6, jitter=0)
    for q in (-1, 1):
        ell(s, x + q * .036, y + .008, z + .0865, .0145, .0062, .0088, 'b9ab9a', PLAIN, 7, 4); ell(s, x + q * .0355, y + .0085, z + .0925, .0076, .0064, .0045, '20140e', PLAIN, 6, 3)
        s.loft([(x + q * .018, y + .012, z + .0935), (x + q * .036, y + .0185, z + .0965), (x + q * .055, y + .0115, z + .085)], [(.0022, .003), (.0042, .0052), (.002, .003)], mix(skin, '3a1c10', .42), FLESH, 5, jitter=0)
        s.loft([(x + q * .014, y + .036, z + .1035), (x + q * .037, y + .043, z + .1015), (x + q * .064, y + .032, z + .081)], [(.0045, .0058), (.005, .0062), (.0025, .003)], brow or mix(hair, tone_, .12), FUR, 4, jitter=0)
        ell(s, x + q * (A + .004), y - .003, z - .006, .011, .029, .018, skin, FLESH, 6, 4)
    s.loft([(x - .026, y - .068, z + .0935), (x, y - .067, z + .1035), (x + .026, y - .068, z + .0935)], [(.0032, .003), (.0055, .0055), (.0032, .003)], mix(dark, 'a83a3a', .5 if lady else .3), PLAIN, 5, jitter=0)
    if beard:
        n = 4; L = beard if isinstance(beard, float) else .05; pts = []
        s.loft([(x - .082, y + .0, z + .012), (x - .078, y - .06, z + .045), (x - .04, y - .105 - L * .3, z + .082), (x, y - .115 - L * .4, z + .092), (x + .04, y - .105 - L * .3, z + .082), (x + .078, y - .06, z + .045), (x + .082, y, z + .012)], [(.008, .016), (.016, .026), (.02, .03), (.022, .032), (.02, .03), (.016, .026), (.008, .016)], hair, FUR, 6, fine=1)
        s.loft([(x, y - .09, z + .088), (x, y - .12 - L * .5, z + .09), (x, y - .14 - L, z + .078)], [(.05, .022), (.042 + L * .1, .024), (.008, .008)], hair, FUR, 7)
    if mous or beard:
        for q in (-1, 1): s.loft([(x, y - .053, z + .108), (x + q * .023, y - .056, z + .103), (x + q * .045, y - .073, z + .084)], [(.005, .006), (.007, .008), (.002, .003)], hair, FUR, 5)

def cap_hair(s, x, y, z, c, line=.62, side=-.45, thick=.016, long=0, na=16, ne=8):
    """Hair lying over the skull, with a line across the brow and round the ears."""
    v = []; f = []; A, B, C = .089, .125, .106
    for j in range(ne + 1):
        el = -1.0 + 2.5 * j / ne
        for i in range(na):
            t = tau * i / na; az = t if t <= pi else t - tau; a = abs(az); top = line + (side - line) * ss(.8, 1.4, a); m = ss(top - .12, top + .1, el)
            k = 1 + (-.014 + (.014 + thick) * m + .006 * sin(az * 11 + el * 6) * m) / .1; low = max(0, -sin(el)); w = 1 - .3 * low ** 1.7
            v.append((x + sin(az) * cos(el) * A * w * k, y + sin(el) * B * k, z + cos(az) * cos(el) * C * k * (1.08 if cos(az) < 0 else 1)))
    for j in range(ne):
        for i in range(na): k = (i + 1) % na; f.append((j * na + i, j * na + k, j * na + na + k, j * na + na + i))
    f += [tuple(range(na))[::-1], tuple(range(ne * na, ne * na + na))]; s.add(v, f, c, FUR, True, jitter=.06)
    if long: s.loft([(x, y + .04, z - .085), (x, y - .1, z - .1), (x, y - .14 - long * .6, z - .125), (x, y - .14 - long, z - .13)], [(.085, .03), (.1, .035), (.085, .03), (.03, .012)], c, FUR, 9)

def hat_on(s, x, t, z, hat, c, sk, hair):
    """t is the middle of the head."""
    if hat in (None, 'hair'): 
        if hat == 'hair': cap_hair(s, x, t, z, c, long=.07 if lum(c) < .12 else 0)
        return
    if hat == 'helm':
        s.lathe(x, t + .015, z - .004, [(.118, -.045), (.121, 0), (.119, .05), (.098, .105), (.055, .14), (.001, .165)], c, METAL, 16, sz=1.12); s.lathe(x, t + .012, z - .004, [(.12, 0), (.131, .008), (.131, .022), (.12, .03)], mix(c, '000000', .18), METAL, 16, sz=1.12)
        s.loft([(x, t + .04, z + .13), (x, t + .0, z + .14), (x, t - .035, z + .138)], [(.012, .006), (.011, .006), (.015, .005)], mix(c, '000000', .15), METAL, 5)
        for q in (-1, 1): s.loft([(x + q * .1, t + .02, z + .045), (x + q * .094, t - .05, z + .055), (x + q * .068, t - .1, z + .072)], [(.03, .008), (.028, .008), (.014, .006)], mix(c, '000000', .1), METAL, 5, up=(q, 0, 0))
        s.loft([(x, t - .0, z - .115), (x, t - .08, z - .13), (x, t - .13, z - .15)], [(.09, .012), (.11, .012), (.12, .01)], mix(c, '000000', .2), MAIL, 9)
    elif hat == 'crest':
        s.lathe(x, t + .015, z - .004, [(.12, -.05), (.122, 0), (.118, .06), (.09, .115), (.045, .145), (.001, .155)], c, METAL, 16, sz=1.12); s.lathe(x, t + .02, z, [(.12, 0), (.132, .01), (.12, .024)], mix(c, '000000', .15), METAL, 16, sz=1.12)
        for q in (-1, 1): s.loft([(x + q * .104, t + .02, z + .035), (x + q * .096, t - .055, z + .06), (x + q * .06, t - .115, z + .085)], [(.035, .008), (.034, .008), (.014, .006)], c, METAL, 5, up=(q, 0, 0))
        s.loft([(x, t + .0, z - .118), (x, t - .06, z - .145), (x, t - .075, z - .185)], [(.085, .012), (.1, .012), (.11, .008)], mix(c, '000000', .1), METAL, 9)
        P = [(x, t + .155 + .075 * sin(a) - .13 * (1 - sin(a)), z + .165 * cos(a)) for a in [.35 + 2.75 * i / 8 for i in range(9)]]
        s.loft(P, [(.018, .02)] + [(.02, .05)] * 7 + [(.016, .02)], 'a5302a', FUR, 6, jitter=.12); s.loft([(p[0], p[1] - .045, p[2] * .93 + z * .07) for p in P], [(.009, .012)] * 9, mix(c, '000000', .25), METAL, 5)
    elif hat == 'great':
        s.lathe(x, t - .125, z, [(.118, 0), (.13, .02), (.132, .14), (.126, .24), (.09, .29), (.001, .305)], c, METAL, 14, sz=1.1); s.box(x, t + .018, z + .142, .19, .014, .012, '0c0a09'); s.box(x, t - .1, z + .14, .018, .27, .014, BRONZE, METAL); s.box(x, t + .012, z + .143, .2, .006, .012, BRONZE, METAL)
        for q in (-1, 1): [s.dot(x + q * (.035 + .03 * (i % 2)), t - .045 - .025 * (i // 2), z + .14, .006, '14110f') for i in range(6)]
    elif hat == 'cone':
        if warm(c) and lum(c) > .5 and hexcol(c)[1] > .6: s.lathe(x, t + .06, z, [(.265, -.02), (.27, -.008), (.17, .06), (.07, .125), (.001, .165)], c, THATCH, 20); s.lathe(x, t + .03, z, [(.118, -.02), (.12, .05)], mix(c, '000000', .3), CLOTH, 14, sz=1.1)
        else:
            s.lathe(x, t + .012, z - .004, [(.119, -.04), (.122, 0), (.115, .06), (.075, .14), (.03, .205), (.001, .25)], c, METAL, 16, sz=1.12); s.lathe(x, t + .01, z, [(.12, 0), (.13, .01), (.12, .026)], mix(c, '000000', .2), METAL, 16, sz=1.12)
            s.loft([(x, t + .04, z + .13), (x, t - .038, z + .14)], [(.011, .006), (.016, .005)], c, METAL, 5); s.lathe(x, t - .16, z - .01, [(.17, 0), (.135, .06), (.118, .15)], mix(c, '000000', .25), MAIL, 14, sz=.95)
            # The mail leaves the face open.
            for _ in (0,): pass
    elif hat == 'hood':
        v = []; f = []; na, ne = 18, 9
        for j in range(ne + 1):
            el = -1.25 + 2.8 * j / ne
            for i in range(na):
                a = tau * i / na; az = a if a <= pi else a - tau; m = ss(.52, .95, abs(az) + max(0, el - .5) * 2.4 + max(0, -el - .75) * 2); k = .88 + .34 * m + .015 * sin(az * 6 + el * 4); low = max(0, -sin(el)); back = max(0, -cos(az))
                v.append((x + sin(az) * cos(el) * .089 * k * (1 + low * .35), t + sin(el) * .125 * (.92 + .22 * m) + back * .012, z + cos(az) * cos(el) * .108 * k * (1 + back * .16)))
        for j in range(ne):
            for i in range(na): k = (i + 1) % na; f.append((j * na + i, j * na + k, j * na + na + k, j * na + na + i))
        f += [tuple(range(na))[::-1], tuple(range(ne * na, ne * na + na))]; s.add(v, f, c, CLOTH, True, jitter=.03)
        drape(s, x, z - .005, [(.215, t - .235), (.19, t - .19), (.12, t - .125), (.1, t - .1)], c, folds=6, deep=.06, n=18, sz=.82)
    elif hat == 'tricorn':
        cap_hair(s, x, t, z, '4a3626' if lum(c) < .2 else hair, long=.06); s.lathe(x, t + .055, z, [(.108, 0), (.112, .05), (.09, .092), (.001, .1)], c, CLOTH, 14, sz=1.1)
        v = []; f = []; n = 24
        for i in range(n):
            a = tau * i / n; k = .5 + .5 * cos(3 * a); r = .118 + .115 * k; up = .085 * (1 - k)
            v += [(x + .106 * sin(a), t + .066, z + .112 * cos(a)), (x + r * sin(a), t + .062 + up, z + r * cos(a) * 1.05), (x + (r + .006) * sin(a), t + .052 + up, z + (r + .006) * cos(a) * 1.05), (x + .108 * sin(a), t + .05, z + .114 * cos(a))]
        for i in range(n):
            j = (i + 1) % n
            for q in range(4): f.append((i * 4 + q, i * 4 + (q + 1) % 4, j * 4 + (q + 1) % 4, j * 4 + q))
        s.add(v, f, c, CLOTH, True, jitter=.02); s.dot(x + .07, t + .11, z + .095, .02, 'e8e2d2')
    elif hat == 'shako':
        cap_hair(s, x, t, z, hair, thick=.01); s.lathe(x, t + .05, z, [(.112, 0), (.112, .025), (.118, .13), (.128, .215), (.12, .226), (.001, .228)], c, CLOTH, 16, sz=1.08); s.lathe(x, t + .05, z, [(.115, 0), (.115, .022)], mix(c, 'c9a24a', .5), METAL, 16, sz=1.08); s.lathe(x, t + .255, z, [(.129, 0), (.129, .014)], 'c9a24a', CLOTH, 16, sz=1.08)
        s.loft([(x - .085, t + .052, z + .085), (x, t + .042, z + .165), (x + .085, t + .052, z + .085)], [(.012, .03)] * 3, '15120f', METAL, 6, fine=2, up=(0, 0, 1)); s.loft([(x, t + .13, z + .128), (x, t + .175, z + .136)], [(.03, .008), (.022, .008)], 'd0a848', METAL, 6); s.loft([(x, t + .25, z + .115), (x, t + .33, z + .11), (x, t + .37, z + .1)], [.018, .026, .006], 'e8e2d2', FUR, 7)
        for q in (-1, 1): s.loft([(x + q * .112, t + .05, z + .03), (x + q * .092, t - .06, z + .055), (x, t - .127, z + .085)], [(.006, .004)] * 3, 'c9a24a', METAL, 4)
    elif hat == 'bowl':
        metal = not warm(c) or lum(c) > .75
        if c in (BRONZE, 'b8703a'): return s.lathe(x, t + .015, z - .004, [(.119, -.05), (.123, -.04), (.121, .02), (.112, .06), (.084, .105), (.04, .135), (.001, .145)], c, METAL, 16, sz=1.12)
        if metal and lum(c) > .36 or c in (STEEL, IRON):
            s.lathe(x, t + .03, z, [(.118, -.012), (.19, -.03), (.194, -.022), (.12, .012), (.116, .06), (.088, .115), (.001, .15)], c, METAL, 18, sz=1.1); s.loft([(x, t + .175, z - .09), (x, t + .19, z), (x, t + .172, z + .1)], [(.006, .008)] * 3, c, METAL, 5)
            for q in (-1, 1): s.loft([(x + q * .11, t + .02, z + .02), (x + q * .088, t - .07, z + .05), (x, t - .128, z + .082)], [(.007, .004)] * 3, LEATHER, HIDE_, 4)
        elif lum(c) < .36:
            # A steel helmet under cloth, with its strap and a band.
            s.lathe(x, t + .025, z, [(.115, -.03), (.14, -.04), (.142, -.03), (.127, .02), (.112, .075), (.075, .118), (.001, .135)], c, CLOTH, 18, sz=1.14); s.lathe(x, t + .035, z, [(.1285, 0), (.1275, .02)], mix(c, '000000', .3), CLOTH, 18, sz=1.14)
            for q in (-1, 1): s.loft([(x + q * .11, t + .0, z + .02), (x + q * .088, t - .07, z + .05), (x, t - .128, z + .085)], [(.007, .004)] * 3, '1d1a16', HIDE_, 4)
        else: cap_hair(s, x, t, z, hair, thick=.012); s.lathe(x, t + .05, z, [(.112, -.01), (.122, .0), (.122, .03), (.108, .075), (.06, .11), (.001, .12)], c, CLOTH, 16, sz=1.1); s.lathe(x, t + .045, z, [(.121, 0), (.128, .012), (.121, .028)], mix(c, '5a2f1c', .35), CLOTH, 16, sz=1.1)
    elif hat == 'turban':
        s.lathe(x, t + .04, z, [(.11, 0), (.1, .08), (.05, .13), (.001, .15)], mix(c, '9a3a2a', .4), CLOTH, 14)
        for i in range(4):
            with s.push(x, t + .055 + i * .028, z - .004, i * 1.2, 1, .12 - i * .07, .13 * (-1) ** i): s.lathe(0, 0, 0, [(.1 - i * .012, -.03), (.135 - i * .013, -.018), (.142 - i * .014, 0), (.132 - i * .013, .02), (.1 - i * .012, .03)], c, CLOTH, 16, sz=1.1, jitter=.05)
    elif hat == 'feather':
        cap_hair(s, x, t, z, hair); s.lathe(x, t + .045, z, [(.108, 0), (.116, .006), (.116, .034), (.108, .04)], c, CLOTH, 16, sz=1.12)
        for i in range(7):
            a = (i - 3) * .3; L = .3 - .03 * abs(i - 3); d = (sin(a), cos(a)); p = [(x + d[0] * (.05 + L * q), t + .075 + d[1] * L * q, z - .07 - .06 * q) for q in (0, .35, .75, 1)]
            s.loft(p, [(.012, .004), (.026, .005), (.022, .005), (.003, .002)], ['c23b2a', '2f7f6a', 'd9a632', 'e8e0d0'][i % 4], FUR, 5); s.loft([p[0], p[2]], [.003, .002], 'e8e0cc', PLAIN, 4)

    elif hat in MORE: MORE[hat](s, x, t, z, c, sk, hair)

# ---- Headgear of single peoples. t is the middle of the head, its crown .125 above, its brow .105 before z. ----
def bork(s, x, t, z, c, sk, hair):
    """The janissary's felt: a tall sleeve that stands up and folds down behind."""
    cap_hair(s, x, t, z, hair, thick=.008)
    s.loft([(x, t + .05, z), (x, t + .14, z - .002), (x, t + .25, z - .012), (x, t + .315, z - .055), (x, t + .305, z - .125), (x, t + .2, z - .172), (x, t + .02, z - .178), (x, t - .17, z - .19)], [(.113, .122), (.114, .118), (.112, .1), (.112, .062), (.114, .042), (.118, .026), (.124, .02), (.128, .012)], c, CLOTH, 14, fine=2, up=(0, 0, 1))
    s.lathe(x, t + .045, z, [(.114, 0), (.121, .006), (.121, .044), (.114, .05)], 'd9b04a', METAL, 18, sz=1.08); s.loft([(x, t + .07, z + .13), (x, t + .17, z + .128), (x, t + .27, z + .11)], [(.022, .008), (.017, .012), (.012, .006)], 'd9b04a', METAL, 7); s.loft([(x, t + .25, z + .115), (x + .015, t + .36, z + .1), (x + .03, t + .42, z + .06)], [(.006, .006), (.022, .012), (.004, .004)], 'e9e2d0', FUR, 6, fine=2)
def eagle(s, x, t, z, c, sk, hair):
    """The eagle knight looks out between the halves of the beak."""
    d = mix(c, '1a0f08', .45); pale = 'e9dfc6'
    v = []; f = []; na, ne = 18, 8
    for j in range(ne + 1):
        el = -.95 + 2.5 * j / ne
        for i in range(na):
            a = tau * i / na; az = a if a <= pi else a - tau; m = ss(.62, .95, abs(az) + max(0, el - .35) * 2.6); k = .9 + .42 * m
            v.append((x + sin(az) * cos(el) * .089 * k, t + .012 + sin(el) * .128 * (.9 + .26 * m), z - .004 + cos(az) * cos(el) * .108 * k))
    for j in range(ne):
        for i in range(na): k = (i + 1) % na; f.append((j * na + i, j * na + k, j * na + na + k, j * na + na + i))
    f += [tuple(range(na))[::-1], tuple(range(ne * na, ne * na + na))]; s.add(v, f, c, FUR, True, jitter=.1)
    s.loft([(x, t + .125, z + .05), (x, t + .13, z + .13), (x, t + .105, z + .205), (x, t + .045, z + .245), (x, t + .01, z + .238)], [(.075, .045), (.055, .04), (.034, .034), (.016, .022), (.003, .006)], 'e2a92c', HIDE_, 9, fine=2)
    s.loft([(x - .078, t - .06, z + .06), (x, t - .135, z + .135), (x + .078, t - .06, z + .06)], [(.012, .02), (.02, .032), (.012, .02)], 'c98f22', HIDE_, 7, fine=2)
    for q in (-1, 1):
        ell(s, x + q * .068, t + .125, z + .085, .021, .021, .019, 'f3ecd6', PLAIN, 8, 5); ell(s, x + q * .079, t + .127, z + .097, .012, .012, .01, '15100c', PLAIN, 6, 4)
        s.loft([(x + q * .03, t + .16, z + .13), (x + q * .085, t + .155, z + .07), (x + q * .1, t + .14, z + .0)], [(.012, .01), (.014, .012), (.004, .004)], d, FUR, 5)
        for i in range(5): s.loft([(x + q * .105, t + .08 - i * .05, z - .01 - i * .012), (x + q * (.145 - i * .004), t + .01 - i * .055, z - .055 - i * .012), (x + q * (.13 - i * .006), t - .07 - i * .055, z - .085 - i * .012)], [(.012, .03), (.012, .036), (.003, .006)], [c, d, pale][i % 3], FUR, 5)
    for i in range(9):
        a = (i - 4) * .27; L = .26 - .018 * abs(i - 4); s.loft([(x + sin(a) * .06, t + .12 + cos(a) * .02, z - .05), (x + sin(a) * (.06 + L * .6), t + .12 + cos(a) * L * .6, z - .12), (x + sin(a) * (.06 + L), t + .12 + cos(a) * L, z - .2)], [(.01, .005), (.027, .006), (.004, .003)], [c, pale, '2f8a6a'][i % 3], FUR, 5, fine=2)
def roach(s, x, t, z, c, sk, hair):
    """A shaven head with a standing crest from brow to nape, and one eagle feather."""
    P = [(x, t + .015 + .118 * sin(a), z - .004 + .112 * cos(a)) for a in [.62 + 2.35 * i / 8 for i in range(9)]]
    s.loft([(p[0], p[1] + .022, p[2]) for p in P], [(.014, .012)] + [(.02, .042)] * 7 + [(.012, .012)], '17100d', FUR, 6, jitter=.12, up=(1, 0, 0)) if 0 else None
    for i in range(22):
        a = .62 + 2.4 * i / 21; d = (sin(a), cos(a)); h = .055 + .03 * sin((a - .5) * 1.2); s.loft([(x, t + .118 * d[0], z - .004 + .108 * d[1]), (x + .006 * (-1) ** i, t + (.125 + h) * d[0], z - .004 + (.115 + h) * d[1])], [(.02, .014), (.009, .012)], ['17100d', '2a1712', 'a5302a'][i % 3 if i % 6 == 2 else i % 2], FUR, 5)
    s.loft([(x + .03, t + .12, z - .08), (x + .07, t + .24, z - .14), (x + .1, t + .37, z - .2)], [(.005, .005), (.018, .005), (.003, .003)], 'f0ece0', FUR, 5, fine=2); s.loft([(x + .085, t + .3, z - .17), (x + .1, t + .37, z - .2)], [(.017, .006), (.004, .003)], '1d1612', FUR, 5)
    for q in (-1, 1): s.loft([(x + q * .045, t - .035, z + .103), (x + q * .083, t - .045, z + .06)], [(.004, .008)] * 2, 'a5302a', PLAIN, 4)
def topknot(s, x, t, z, c, sk, hair):
    """Hair drawn up and knotted a little to the right, as the clay soldiers of Xi'an wear it."""
    cap_hair(s, x, t, z, hair, line=.7, thick=.013); s.loft([(x - .02, t + .11, z - .03), (x - .026, t + .16, z - .036), (x - .03, t + .2, z - .036), (x - .03, t + .225, z - .034)], [.03, .036, .03, .008], hair, FUR, 9, fine=2); s.lathe(x - .023, t + .128, z - .033, [(.036, 0), (.039, .007), (.036, .015)], '8a3a2a', CLOTH, 10)
    for q in (-1, 1): s.loft([(x + q * .09, t + .03, z - .01), (x + q * .05, t - .0, z - .1), (x, t + .05, z - .118)], [(.007, .007)] * 3, hair, FUR, 5, fine=2)
def bearskin(s, x, t, z, c, sk, hair):
    cap_hair(s, x, t, z, hair, thick=.008); s.loft([(x, t + .045, z), (x, t + .1, z + .004), (x, t + .2, z + .004), (x, t + .3, z - .004), (x, t + .365, z - .014), (x, t + .395, z - .02)], [(.116, .13), (.13, .146), (.14, .15), (.136, .142), (.1, .105), (.02, .02)], c, FUR, 16, fine=2, up=(0, 0, 1), jitter=.14)
    s.loft([(x, t + .075, z + .143), (x, t + .15, z + .152), (x, t + .2, z + .15)], [(.075, .008), (.062, .01), (.02, .008)], 'c9973a', METAL, 9); s.loft([(x + .13, t + .12, z + .02), (x + .15, t + .27, z + .015), (x + .145, t + .43, z + .0), (x + .14, t + .48, z - .005)], [.013, .024, .026, .006], 'c23a34', FUR, 7, fine=2)
    for q in (-1, 1): s.loft([(x + q * .112, t + .05, z + .03), (x + q * .092, t - .06, z + .055), (x, t - .127, z + .085)], [(.007, .005)] * 3, 'c9a24a', METAL, 4)
def mitre(s, x, t, z, c, sk, hair):
    """A grenadier's cap: a tall brass plate before a cloth bag."""
    cap_hair(s, x, t, z, hair, thick=.008); s.loft([(x, t + .045, z), (x, t + .13, z - .005), (x, t + .28, z + .012), (x, t + .4, z + .03)], [(.114, .124), (.11, .115), (.06, .055), (.008, .008)], c, CLOTH, 14, fine=2, up=(0, 0, 1)); s.lathe(x, t + .042, z, [(.115, 0), (.121, .006), (.121, .05), (.114, .056)], mix(c, '1f3f73', .8), CLOTH, 18, sz=1.08)
    s.loft([(x, t + .055, z + .128), (x, t + .15, z + .122), (x, t + .28, z + .094), (x, t + .41, z + .05)], [(.088, .008), (.094, .009), (.056, .008), (.008, .006)], 'd9b04a', METAL, 10, fine=2); s.loft([(x, t + .11, z + .137), (x, t + .19, z + .126)], [(.03, .008), (.02, .008)], 'a97e2c', METAL, 7); s.blob(x, t + .42, z + .045, .022, 'f0ece0', FUR, 1, 7)
def mane(s, x, t, z, c, sk, hair):
    """A band of lion's mane, worn by the picked men of Aksum."""
    cap_hair(s, x, t, z, hair, thick=.01)
    for j in range(3):
        n = 17 - j * 3
        for i in range(n):
            a = tau * (i + .5 * j) / n; el = .32 + j * .42; r = .1 * cos(el * .7); L = .1 + .02 * ((i * 7) % 3); s.loft([(x + sin(a) * r, t + .05 + j * .034, z + cos(a) * r * 1.12), (x + sin(a) * (r + L * .7 * cos(el)), t + .06 + j * .034 + L * sin(el), z + cos(a) * (r * 1.12 + L * .7 * cos(el)))], [(.018, .013), (.003, .003)], [c, mix(c, 'a8743a', .45), mix(c, '000000', .25)][(i + j) % 3], FUR, 5)
    s.lathe(x, t + .045, z, [(.108, 0), (.116, .005), (.116, .026), (.108, .032)], 'c23a2e', CLOTH, 16, sz=1.12); s.blob(x, t + .1, z, .1, mix(c, '000000', .2), FUR, .7, 10)
def slouch(s, x, t, z, c, sk, hair):
    """A black felt hat, brim pinned up on the left, with a cord and a feather."""
    cap_hair(s, x, t, z, hair, thick=.01); s.lathe(x, t + .055, z, [(.112, 0), (.114, .06), (.108, .13), (.09, .15), (.001, .145)], c, CLOTH, 16, sz=1.1); s.lathe(x, t + .058, z, [(.1155, 0), (.1165, .018)], '6f8fc0', CLOTH, 16, sz=1.1)
    v = []; f = []; n = 20
    for i in range(n):
        a = tau * i / n; up = .085 * max(0, sin(a)) ** 2.5 - .018 * abs(cos(a)); r = .198 - .05 * max(0, sin(a)) ** 2.5; v += [(x + .109 * sin(a), t + .064, z + .12 * cos(a)), (x + r * sin(a), t + .062 + up, z + r * 1.08 * cos(a)), (x + r * sin(a), t + .052 + up, z + r * 1.08 * cos(a)), (x + .109 * sin(a), t + .05, z + .12 * cos(a))]
    for i in range(n):
        k = (i + 1) % n
        for q in range(4): f.append((i * 4 + q, i * 4 + (q + 1) % 4, k * 4 + (q + 1) % 4, k * 4 + q))
    s.add(v, f, c, CLOTH, True, jitter=.02); s.dot(x + .02, t + .11, z + .122, .02, 'd9b04a', METAL); s.loft([(x - .1, t + .09, z + .04), (x - .13, t + .2, z - .03), (x - .11, t + .25, z - .13)], [(.006, .01), (.018, .03), (.004, .006)], '1c1c20', FUR, 6, fine=2)
def straw(s, x, t, z, c, sk, hair):
    cap_hair(s, x, t, z, hair, thick=.01); s.lathe(x, t + .05, z, [(.118, -.004), (.3, -.022), (.305, -.012), (.285, -.002), (.12, .014), (.112, .09), (.09, .12), (.001, .115)], c, THATCH, 22, sz=1.06); s.lathe(x, t + .062, z, [(.12, 0), (.119, .022)], '7a2a24', CLOTH, 18, sz=1.06)
def papakha(s, x, t, z, c, sk, hair):
    cap_hair(s, x, t, z, hair, thick=.01); s.lathe(x, t + .035, z, [(.112, 0), (.134, .01), (.146, .07), (.142, .13), (.115, .155), (.001, .15)], c, FUR, 18, sz=1.08, jitter=.14); s.lathe(x, t + .186, z, [(.1, -.006), (.06, .008), (.001, .014)], 'a8302a', CLOTH, 14)
def brim(s, x, t, z, c, sk, hair):
    """A wide felt hat of the Thirty Years War."""
    cap_hair(s, x, t, z, hair, long=.09); s.lathe(x, t + .052, z, [(.112, -.004), (.225, -.012), (.23, -.004), (.118, .012), (.112, .1), (.096, .125), (.001, .125)], c, CLOTH, 20, sz=1.06); s.lathe(x, t + .064, z, [(.119, 0), (.118, .022)], 'c9a24a', CLOTH, 18, sz=1.06); s.loft([(x + .09, t + .09, z), (x + .19, t + .17, z - .1), (x + .2, t + .1, z - .24)], [(.012, .016), (.03, .045), (.006, .01)], 'f0d048', FUR, 6, fine=3)
MORE = dict(bork=bork, eagle=eagle, roach=roach, topknot=topknot, bear=bearskin, mitre=mitre, mane=mane, slouch=slouch, straw=straw, papakha=papakha, brim=brim)
def wear(s, a, part):
    """What was made since `a` goes with this part of the last figure."""
    m = s.men[-1]
    for i in range(a, len(s.v)): s.u[i] = (s.u[i][0], part); s.u2[i] = (m['style'], m['carry']); s.bone[i] = (0, 0, 0, 0., *m['root'], m['flag'])
def fan(s, x, y, z, q, cols, n=7, L=.62, spread=1.25, first=.2):
    """A wing's worth of long feathers from one shoulder."""
    for i in range(n):
        a = first + spread * i / (n - 1); l = L * (1 - .3 * abs(i / (n - 1) - .35)); d = (q * sin(a), -cos(a) if a < 0 else cos(a)); p = lambda k, b=0: (x + d[0] * l * k, y + d[1] * l * k - .1 * k * k, z - .06 * k - .012 * i)
        s.loft([p(0), p(.35), p(.8), p(1)], [(.018, .006), (.042, .007), (.036, .006), (.006, .003)], cols[i % len(cols)], FUR, 6, up=(0, 0, 1)); s.loft([p(.8), p(1.01)], [(.037, .0065), (.006, .004)], '221812', FUR, 5, up=(0, 0, 1))

# ---- Bodies ----
SUITS = {'Legionary': 'bands', 'Legio X Equestris': 'bands', 'Praetorian': 'muscle', 'Hoplite': 'muscle', 'Spartiate': 'muscle', 'Sacred Band': 'muscle', 'Companion': 'muscle', 'Gibborim': 'scale', 'Argive hoplite': 'muscle',
         'Samurai': 'lames', 'Knight': 'plate', 'Conquistador': 'plate', 'Winged hussar': 'plate', 'Pikeman': 'plate', 'Halberdier': 'plate', 'Handgunner': 'plate', 'Hakkapeliitta': 'plate', 'Eagle knight': 'quilt', 'Maya holkan': 'quilt',
         'Kasir guard': 'scale', 'Bucellarii': 'scale', 'Loricatus': 'scale', 'Ashvapati': 'scale', 'Mansabdar': 'scale', 'Qauchin': 'lames', 'Keshig': 'lames', 'Terracotta guard': 'scale', 'Dagger-axeman': 'scale', 'Holy guard': 'scale', 'Marine': 'vest', 'Trooper': 'vest', 'Missileer': 'vest'}
LADIES = ('Huntress', 'Settler woman'); BARE = ('Settler', 'Merchant', 'Priest', 'Noble', 'Worker', 'Scout', 'Hunter')
BEARDS = {'Swordsman': .05, 'Shieldman': .07, 'Huscarl': .13, 'Hoplite': .05, 'Spartiate': .08, 'Merchant': .07, 'Priest': .12, 'Hunter': .04, 'Nim warrior': .14, 'Kasir guard': .14, 'Redum': .1, 'Gibborim': .1, 'Immortal': .09, 'Sparabara': .09, 'Khevsur': .06, 'Horseman': .05, 'Mamluk': .06, 'Ghulam': .06, 'Mansabdar': .05, 'Janissary': 0, 'Cossack': 0, 'Settler': .04, 'Axeman of copper': .06, 'Conquistador': .05, 'Paladin': .05, 'Digger': .04}
MOUS = ('Janissary', 'Cossack', 'Hussar', 'Old Guard', 'Grenadier', 'Winged hussar', 'Keshig', 'Rifleman', 'Samurai', 'Dragoon', 'Grenzer', 'Iron Brigade', 'Pikeman', 'Hakkapeliitta', 'Saadi arquebusier', 'Handgunner')

def man(s, coat, legs='4a3b2e', x=0, z=0, y=0, seat=False, skin=0, sleeve=None, skirt=0, hat=None, hatc=None, right=None, left=None, boot='4a3323', armor=None, cape=None, pack=None, suit=None, beard=None, lady=None, spread=1.):
    """right and left are where the hands go, relative to the shoulders."""
    if s.name in CREWED: return crewman(s, coat, legs, x, z, y, seat, skin, sleeve, skirt, hat, hatc, right, left, boot, armor)
    t0 = start(s); k = zlib.crc32(('%s%d' % (s.name, len(s.men))).encode()); tone = mix(TONE[skin % 4], ['f0c8a0', '5a3420', 'c87a50'][k % 3], .06 + .08 * (k // 7 % 3) / 2); sleeve = sleeve or coat; naked = legs in SKIN; legs = tone if naked else legs; bare = sleeve in SKIN; sl = tone if bare else sleeve
    lady = s.name in LADIES if lady is None else lady; hair = ['2a1c14', '1a1310', '4a3020', '3a261a'][k % 4]; hip = y + (0 if seat else .92); hy = hip + .77; sh = hip + .52; flag = 1 if seat and y > 1.2 else (2 if seat or y > .1 else 0); root = (x, hip, z)
    if armor and not suit: suit = SUITS.get(s.name) or ('vest' if lum(armor) < .4 and not warm(armor) and hat == 'bowl' else 'hide' if warm(armor) and lum(armor) < .5 else 'muscle' if warm(armor) else 'plate' if hat == 'great' else 'mail')
    metal = suit in ('mail', 'plate', 'muscle', 'bands', 'scale', 'lames'); b = beard if beard is not None else BEARDS.get(s.name); w = .93 if lady else 1.
    man_ = {'root': root, 'flag': flag, 'hip': hip, 'x': x, 'z': z, 'hy': hy, 'style': FREE, 'carry': 0., 'arms': [], 'from': t0}; s.men.append(man_)
    def tie(a, part, **q): mark(s, a, part, root=root, flag=flag, **q)
    bootleg = not naked
    for q in (-1, 1):
        a = len(s.v)
        if seat:
            g = .19 * spread; kn = (x + q * (.1 + g), hip - .06, z + .32); an = (x + q * (.12 + g), hip - .46, z + .2)
            s.loft([(x + q * .08, hip + .05, z - .02), (x + q * (.1 + g * .6), hip + .02, z + .16), kn, (x + q * (.115 + g), hip - .2, z + .27), an], [(.1, .105), (.095, .1), (.066, .072), (.062, .07), (.044, .05)], legs, FLESH if naked else CLOTH, 9, fine=2, cols=[legs, legs, legs, boot if bootleg else legs, boot])
            shoe(s, an[0], hip - .53, z + .2, boot, .2); tie(a, PELVIS)
        else:
            f = hip - .92; c = [legs, legs, legs, legs, boot if bootleg else legs, boot if bootleg else legs, boot]; j = x + q * .1; slim = .9 if naked else 1.
            s.loft([(x + q * .075, hip + .05, z), (j - q * .006, f + .82, z + .008), (j + q * .008, f + .64, z + .016), (j + q * .012, f + .47, z + .024), (j + q * .015, f + .34, z - .004), (j + q * .014, f + .2, z - .006), (j + q * .012, f + .09, z)], [(.082, .1), (.086 * slim, .1 * slim), (.078 * slim, .088 * slim), (.058, .062), (.06 * slim, .068 * slim), (.044, .05), (.04, .048)], legs, FLESH if naked else CLOTH, 9, cols=c)
            if bootleg: s.lathe(j + q * .014, f + .29, z - .004, [(.064, 0), (.074, .012), (.076, .05), (.066, .06)], mix(boot, legs, .25), HIDE_, 10, sz=1.12)
            shoe(s, j + q * .012, f, z, boot, q * .12, sandal=naked)
            if suit in ('muscle',) or suit == 'plate' and hat != 'bowl':
                s.loft([(j + q * .012, f + .5, z + .032), (j + q * .015, f + .34, z + .012), (j + q * .013, f + .12, z + .012)], [(.062, .064), (.066, .068), (.047, .052)], armor, METAL, 9)
            path = [(j, hip, z), (j + q * .012, f + .47, z + .024), (j + q * .012, f + .085, z), (j + q * .012, f + .02, z + .1)]; al = along(path)
            tie(a, LEG_R if q < 0 else LEG_L, w=lambda v, al=al, f=f: 3. if v[1] - f < .07 else min(2., al(v)))
    # Skirts and robes
    a = len(s.v); body = armor if metal and suit in ('mail', 'scale') else coat
    if skirt:
        rows = [(.16 * w, hip + .1), (.198 * w, hip - .02), (.208 + skirt * .07, hip - skirt * .45), (.218 + skirt * .13, hip - skirt * .8), (.225 + skirt * .15, hip - skirt)][::-1]
        drape(s, x, z, rows, coat, folds=9 if skirt < .5 else 7, deep=.06 if skirt < .5 else .085, seed=k % 7, hem=mix(coat, 'f0e6d0' if lum(coat) < .5 else '6a3a2a', .35), n=24 if skirt > .5 else 20)
        if suit in ('mail', 'scale'): drape(s, x, z, [(.235, hip - min(.22, skirt * .7)), (.205, hip - .05), (.172, hip + .1)], armor, MAIL if suit == 'mail' else SCALE, 18, 6, .035, seed=k % 5)
    if suit in ('muscle', 'bands'): strips(s, x, hip + .06, z, .175, .21, 14, 'e8dcc0' if suit == 'muscle' else '7a5636')
    if suit == 'lames':
        for i in range(8):
            aa = tau * (i + .5) / 8; p, q = sin(aa), cos(aa) * .86
            for r in range(3): s.loft([(x + p * (.178 + .022 * r), hip + .07 - r * .085, z + q * (.178 + .022 * r)), (x + p * (.2 + .022 * r), hip - .025 - r * .085, z + q * (.2 + .022 * r))], [(.062 + .004 * r, .012)] * 2, mix(armor, '14100e', .02 if r % 2 else .4), SCALE, 4, up=(p, 0, q))
    if len(s.v) > a: tie(a, SKIRT)
    # Trunk
    a = len(s.v); chest = coat if suit != 'mail' and suit != 'scale' else armor; cc = MAIL if suit == 'mail' else SCALE if suit == 'scale' else FLESH if coat in SKIN else CLOTH; chest = tone if coat in SKIN else chest
    s.loft([(x, hip - .03, z), (x, hip + .1, z), (x, hip + .22, z + .004), (x, hip + .38, z + .014), (x, hip + .48, z + .006), (x, hip + .555, z - .004), (x, hip + .605, z - .008)], [(.158, .125), (.148 * w, .116), (.15 * w, .118), (.188 * w, .14), (.195 * w, .128), (.125, .088), (.062, .062)], chest, cc, 14, jitter=.02)
    if lady: [ell(s, x + q * .07, hip + .37, z + .098, .064, .06, .05, chest, cc) for q in (-1, 1)]
    s.loft([(x, hip + .54, z - .01), (x, hip + .63, z), (x, hy - .07, z + .008)], [(.066, .064), (.052, .054), (.05, .056)], tone, FLESH, 8, jitter=0)
    if coat not in SKIN and not armor: s.lathe(x, hip + .545, z - .006, [(.1, 0), (.078, .035), (.068, .045)], mix(coat, '20140e', .25), CLOTH, 12, sz=.86)
    s.lathe(x, hip + .06, z, [(.166 * w, 0), (.17 * w, .012), (.168 * w, .055), (.162 * w, .062)], LEATHER, HIDE_, 14, sz=.82); s.box(x, hip + .066, z + .134, .05, .05, .02, BRONZE, METAL)
    if suit == 'muscle':
        s.loft([(x, hip + .08, z), (x, hip + .22, z + .004), (x, hip + .38, z + .016), (x, hip + .49, z + .006), (x, hip + .55, z)], [(.168, .13), (.162, .13), (.202, .156), (.198, .138), (.13, .1)], armor, METAL, 16)
        for q in (-1, 1): ell(s, x + q * .075, hip + .395, z + .12, .075, .055, .045, armor, METAL, 9, 5); [ell(s, x + q * .035, hip + .285 - i * .058, z + .117 - i * .003, .034, .028, .018, armor, METAL, 7, 4) for i in range(3)]
        s.lathe(x, hip + .08, z, [(.17, 0), (.178, .01), (.17, .024)], mix(armor, '000000', .3), METAL, 16, sz=.8)
    elif suit == 'bands':
        s.loft([(x, hip + .37, z + .014), (x, hip + .45, z + .012), (x, hip + .52, z + .002), (x, hip + .56, z)], [(.2, .15), (.2, .148), (.16, .115), (.1, .08)], armor, METAL, 14)
        for i in range(5): s.lathe(x, hip + .07 + i * .068, z + .004, [(.158 + .007 * i, 0), (.171 + .007 * i, .006), (.169 + .008 * i, .06), (.155 + .008 * i, .072)], armor, METAL, 16, sz=.8 if i else .82)
        for q in (-1, 1):
            for i in range(3): s.loft([(x + q * (.08 + .035 * i), hip + .4, z + .13 - .012 * i), (x + q * (.09 + .04 * i), hip + .56 - .025 * i, z), (x + q * (.08 + .035 * i), hip + .4, z - .125 + .01 * i)], [(.022, .009)] * 3, armor, METAL, 5, fine=2)
        s.loft([(x, hip + .43, z + .145), (x, hip + .1, z + .148)], [(.012, .006)] * 2, BRONZE, METAL, 4)
    elif suit == 'plate':
        s.loft([(x, hip + .06, z), (x, hip + .12, z), (x, hip + .24, z + .012), (x, hip + .38, z + .024), (x, hip + .49, z + .008), (x, hip + .555, z)], [(.172, .134), (.16, .126), (.17, .142), (.204, .164), (.198, .14), (.13, .1)], armor, METAL, 16)
        for i in range(3): s.lathe(x, hip + .06 - i * .045, z, [(.19 + .012 * i, -.05), (.17 + .012 * i, .0)], armor, METAL, 16, sz=.82)
        s.lathe(x, hip + .54, z, [(.105, 0), (.088, .05), (.098, .062)], mix(armor, 'ffffff', .1), METAL, 14, sz=.9)
    elif suit == 'lames':
        s.loft([(x, hip + .3, z + .01), (x, hip + .42, z + .016), (x, hip + .5, z + .004), (x, hip + .55, z)], [(.19, .15), (.2, .154), (.17, .13), (.11, .09)], mix(armor, '14100e', .25), SCALE, 14)
        for i in range(5): s.lathe(x, hip + .08 + i * .066, z + .004, [(.175 + .006 * i - .02 * (i > 4), 0), (.163 + .007 * i - .022 * (i > 4), .066)], mix(armor, '14100e', .02 if i % 2 else .38), SCALE, 16, sz=.82)
    elif suit in ('mail', 'scale'): s.lathe(x, hip + .5, z - .006, [(.135, 0), (.1, .05), (.075, .062)], mix(armor, '000000', .2), cc, 12, sz=.8)
    elif suit in ('hide', 'quilt'):
        q_ = CLOTH if suit == 'quilt' else HIDE_; s.loft([(x, hip + .02, z), (x, hip + .2, z + .004), (x, hip + .38, z + .014), (x, hip + .49, z + .004), (x, hip + .545, z)], [(.172, .138), (.162, .13), (.198, .15), (.196, .134), (.13, .098)], armor, q_, 14)
        [s.loft([(x + dx, hip + .5 - abs(dx) * .3, z + .135 - abs(dx) * .15), (x + dx, hip + .04, z + .138 - abs(dx) * .15)], [(.006, .005)] * 2, mix(armor, '000000', .35), q_, 4) for dx in (-.09, -.03, .03, .09)]
    elif suit == 'vest':
        s.loft([(x, hip + .11, z), (x, hip + .24, z + .006), (x, hip + .42, z + .016), (x, hip + .51, z + .004)], [(.17, .145), (.172, .15), (.194, .162), (.16, .12)], armor, CLOTH, 12); [s.box(x + dx, hip + .13, z + .16, .075, .12, .05, mix(armor, '000000', .22), CLOTH, top=.95) for dx in (-.09, 0, .09)]; s.box(x + .1, hip + .36, z + .155, .06, .1, .035, mix(armor, '000000', .3), CLOTH)
    if not armor and coat not in SKIN and s.name not in BARE and hat not in ('tricorn', 'shako', 'bowl'): s.loft([(x - .12, hip + .47, z + .08), (x + .02, hip + .3, z + .138), (x + .13, hip + .1, z + .08)], [(.012, .02)] * 3, LEATHER, HIDE_, 5, fine=2)
    if pack:
        s.box(x, hip + .12, z - .25, .3, .36, .17, pack, CLOTH, top=.94); s.lathe(x - .16, hip + .5, z - .25, [(.062, 0), (.066, .02), (.066, .3), (.062, .32)], mix(pack, 'd8c9a2', .4), CLOTH, 9) if 0 else s.loft([(x - .17, hip + .53, z - .25), (x + .17, hip + .53, z - .25)], [.066, .066], mix(pack, 'c8b890', .35), CLOTH, 9)
        for q in (-1, 1): s.loft([(x + q * .11, hip + .5, z - .17), (x + q * .115, hip + .575, z - .02), (x + q * .115, hip + .44, z + .14), (x + q * .13, hip + .2, z + .1)], [(.014, .008)] * 4, mix(pack, '000000', .3), HIDE_, 5, fine=2); s.box(x + q * .08, hip + .16, z - .345, .07, .1, .03, mix(pack, '000000', .2), CLOTH)
    tie(a, TORSO)
    # Arms
    for q, h in ((-1, right or (-.03, -.5, .06)), (1, left or (.03, -.5, .06))):
        a = len(s.v); p = (x + q * .195, sh, z); P = (x + q * .21, sh, z); e = (P[0] + h[0], P[1] + h[1], P[2] + h[2]); m = elbow(P, e, q); r = tuple(m[i] + (e[i] - m[i]) * .86 for i in range(3)); u = .9 if lady else 1
        sc = FLESH if bare else CLOTH; mid = tuple((p[i] + m[i]) / 2 for i in range(3)); fa = tuple(m[i] + (e[i] - m[i]) * .35 for i in range(3))
        full = 1. if bare else 1.12
        s.loft([(p[0] - q * .055, sh + .03, z), p, mid, m, fa, r], [.045, .07 * u, .056 * u * full, .046 * u * full, .047 * u * full, .031 * u * (1.25 if not bare else 1)], sl, sc, 9)
        if not bare: s.loft([tuple(r[i] + (m[i] - r[i]) * .12 for i in range(3)), r], [.045 * u, .046 * u], mix(sl, 'f0e6d0' if lum(sl) < .4 else '000000', .3), CLOTH, 8)
        if metal or suit in ('quilt', 'hide'):
            code = {'mail': MAIL, 'scale': SCALE, 'lames': SCALE, 'quilt': CLOTH, 'hide': HIDE_}.get(suit, METAL)
            if suit in ('mail', 'scale', 'quilt', 'hide'): s.loft([(p[0] - q * .04, sh + .045, z), p, mid, tuple(mid[i] * .4 + m[i] * .6 for i in range(3))], [.055, .085, .074, .07], armor, code, 9)
            elif suit == 'plate': s.loft([p, mid, m, fa, r], [.075, .063, .058, .056, .042], armor, METAL, 9); ell(s, *p, .092, .085, .092, armor, METAL, 10, 6); ell(s, *m, .06, .06, .06, mix(armor, '000000', .1), METAL, 8, 5)
            elif suit == 'lames':
                for i in range(4): s.box(x + q * (.235 + .012 * i), sh - .02 - i * .062, z, .02, .066, .17, mix(armor, '14100e', .02 if i % 2 else .38), SCALE)
            elif suit == 'bands': [s.loft([(p[0] + q * .012 * i, sh + .055 - i * .045, z - .07), (p[0] + q * (.05 + .014 * i), sh + .06 - i * .045, z), (p[0] + q * .012 * i, sh + .055 - i * .045, z + .07)], [(.012, .032)] * 3, armor, METAL, 5, fine=2) for i in range(3)]
            else: strips(s, p[0] + q * .01, sh + .03, z, .075, .13, 7, 'e8dcc0', sz=1.)
        hand(s, r, e, q, armor if suit == 'plate' else tone, METAL if suit == 'plate' else FLESH)
        al = along([P, m, e]); man_['arms'].append((e, h)); tie(a, ARM_R if q < 0 else ARM_L, hand=tuple(e[i] - root[i] for i in range(3)), w=lambda v, al=al: al(v) * .5)
    # Head and hat
    a = len(s.v); hc = hatc or ('3a2a1e' if hat != 'hair' else hair); head(s, x, hy, z + .012, tone, hc if hat == 'hair' and lum(hc) < .4 else hair, lady, b, s.name in MOUS)
    if hat is None and hatc is None: cap_hair(s, x, hy, z + .012, hair, thick=.01)
    hat_on(s, x, hy, z + .008, hat, hc, tone, hair)
    tie(a, HEADP)
    if cape:
        a = len(s.v); v = []; f = []; n = 13; rows = 9; L = .74 if seat else 1.02; cc_ = []; base = hexcol(cape)
        for j in range(rows + 1):
            t = j / rows; W = (.17 + .15 * ss(0, .5, t) + .06 * t)
            for i in range(n):
                u = i / (n - 1) * 2 - 1; w_ = cos(u * 9 + k % 5) * .022 * t ** .6; wrap = (1 - u * u); v.append((x + u * W, hip + .565 - .045 * abs(u) * (1 - t) - t * L, z - .07 - .055 * wrap * ss(0, .15, t) - .1 * t - w_ + (.07 * u * u * (1 - t * .6)))); cc_.append(base * (1 + 6 * w_ * .8) * (.92 + .1 * (1 - t)))
        for j in range(rows):
            for i in range(n - 1): q = j * n + i; f.append((q, q + 1, q + n + 1, q + n))
        cc_ = np.array(cc_); s.sheet_two(v, f, cape, CLOTH, cc_) if hasattr(s, 'sheet_two') else two_sided(s, v, f, cape, CLOTH, cc_)
        tie(a, CAPE, w=lambda v: max(0., min(1., (hip + .56 - v[1]) / L)))
        a = len(s.v); [s.dot(x + q * .13, hip + .5, z + .1, .024, BRONZE, METAL) for q in (-1, 1)]; s.loft([(x - .14, hip + .53, z + .05), (x, hip + .5, z + .125), (x + .14, hip + .53, z + .05)], [(.02, .03)] * 3, cape, CLOTH, 6, fine=2); tie(a, TORSO)
    man_['to'] = len(s.v); return hip, sh

CREWED = ['Canoe', 'War canoe', 'Boarding galley', 'Landing craft', 'Chang suek', 'War elephant', 'Ballista elephant']
def crewman(s, coat, legs, x, z, y, seat, skin, sleeve, skirt, hat, hatc, right, left, boot, armor):
    """One of many aboard: the same joints, far fewer faces."""
    t0 = start(s); k = zlib.crc32(('%s%d' % (s.name, len(s.men))).encode()); tone = TONE[skin % 4]; sleeve = sleeve or coat; sl = tone if sleeve in SKIN else sleeve; coat = tone if coat in SKIN else coat; legs = tone if legs in SKIN else legs
    hip = y + (0 if seat else .92); hy = hip + .77; sh = hip + .52; root = (x, hip, z); m_ = {'root': root, 'flag': 2, 'hip': hip, 'x': x, 'z': z, 'hy': hy, 'style': FREE, 'carry': 0., 'arms': [], 'from': t0}; s.men.append(m_)
    def tie(a, part, **q): mark(s, a, part, root=root, flag=2, **q)
    for q in (-1, 1):
        if seat: s.loft([(x + q * .08, hip + .04, z), (x + q * .2, hip - .02, z + .3), (x + q * .2, hip - .42, z + .24)], [.1, .075, .05], legs, CLOTH, 6)
        else: s.loft([(x + q * .08, hip + .04, z), (x + q * .11, hip - .45, z + .02), (x + q * .11, hip - .9, z)], [(.09, .11), .06, .05], legs, CLOTH, 6); s.box(x + q * .11, hip - .92, z + .05, .09, .08, .24, boot, HIDE_)
    if skirt: s.lathe(x, hip - skirt, z, [(.23, 0), (.19, skirt * .7), (.16, skirt + .1)], coat, CLOTH, 9, sz=.86)
    tie(t0, PELVIS); a = len(s.v)
    s.loft([(x, hip - .02, z), (x, hip + .22, z), (x, hip + .42, z + .012), (x, hip + .54, z), (x, hip + .64, z)], [(.155, .12), (.15, .118), (.195, .14), (.12, .09), (.05, .055)], armor or coat, METAL if armor else CLOTH, 9); s.lathe(x, hip + .05, z, [(.166, 0), (.166, .05)], LEATHER, HIDE_, 9, sz=.82); tie(a, TORSO)
    for q, h in ((-1, right or (-.03, -.5, .06)), (1, left or (.03, -.5, .06))):
        a = len(s.v); P = (x + q * .21, sh, z); e = tuple(i + j for i, j in zip(P, h)); m = elbow(P, e, q); s.loft([(x + q * .14, sh + .03, z), (x + q * .195, sh, z), m, e], [.045, .066, .05, .034], sl, CLOTH, 6, cols=[sl, sl, sl, tone]); s.dot(*e, .045, tone, FLESH); al = along([P, m, e]); m_['arms'].append((e, h)); tie(a, ARM_R if q < 0 else ARM_L, hand=tuple(e[i] - root[i] for i in range(3)), w=lambda v, al=al: al(v) * .5)
    a = len(s.v); ell(s, x, hy, z + .01, .088, .122, .104, tone, FLESH, 9, 6); s.dot(x, hy - .02, z + .115, .018, tone, FLESH); c = hatc or '3a2a1e'
    if hat in (None, 'hair'): ell(s, x, hy + .03, z - .012, .097, .11, .108, c, FUR, 9, 5)
    elif hat == 'cone': s.lathe(x, hy + .03, z, [(.125, 0), (.11, .08), (.001, .2)], c, METAL, 10)
    else: s.lathe(x, hy + .02, z, [(.128, -.02), (.125, .04), (.085, .11), (.001, .14)], c, METAL if hat != 'hood' else CLOTH, 10, sz=1.1)
    tie(a, HEADP); m_['to'] = len(s.v); return hip, sh

def two_sided(s, v, f, col, code, cols=None, thick=.012):
    """A sheet with a face each way, smooth-shaded."""
    v = np.array(v, float); nn = np.zeros_like(v)
    for q in f:
        g = np.cross(v[q[1]] - v[q[0]], v[q[2]] - v[q[0]])
        for i in q: nn[i] += g
    nn /= np.maximum(1e-9, np.linalg.norm(nn, axis=1))[:, None]
    for sign in (1, -1):
        base = len(s.v); m = s.stack[-1]; w = (v + nn * thick * .5 * sign) @ m[:3, :3].T + m[:3, 3]; N = nn @ m[:3, :3].T * sign
        for i in range(len(v)): s.put(w[i], N[i] / max(1e-9, np.linalg.norm(N[i])), (cols[i] if cols is not None else hexcol(col)) * (1 if sign > 0 else .8), code)
        for q in f:
            for k in range(1, len(q) - 1): s.f.append((base + q[0], base + q[k], base + q[k + 1]) if sign > 0 else (base + q[0], base + q[k + 1], base + q[k]))

def elbow(p, e, q):
    d = sum((i - j) ** 2 for i, j in zip(p, e)) ** .5
    return ((p[0] + e[0]) / 2 + q * .075 * max(.15, 1 - d / .6), (p[1] + e[1]) / 2 - .16 * max(.1, 1 - d / .6), (p[2] + e[2]) / 2 - .06)
def shoe(s, x, y, z, c, turn=0, sandal=False):
    with s.push(x, y, z, turn):
        s.loft([(0, .05, -.068), (0, .055, -.03), (0, .06, .03), (0, .043, .09), (0, .032, .145), (0, .028, .168)], [(.03, .042), (.04, .052), (.043, .055), (.046, .038), (.038, .026), (.014, .014)], c, HIDE_, 9); s.loft([(0, .012, -.075), (0, .012, .04), (0, .012, .165)], [(.033, .012), (.041, .012), (.028, .011)], mix(c, '000000', .3), HIDE_, 6)
def hand(s, r, e, q, c, code=FLESH):
    s.loft([r, tuple(r[i] + (e[i] - r[i]) * .5 for i in range(3)), e], [.03, .03, .036], c, code, 7, jitter=0); ell(s, *e, .036, .042, .038, c, code, 7, 4); ell(s, e[0] + q * -.024, e[1] + .02, e[2] + .024, .013, .026, .015, c, code, 5, 3)
    s.loft([(e[0] + q * .004, e[1] + .034, e[2] + .032), (e[0] + q * .004, e[1], e[2] + .037), (e[0] + q * .004, e[1] - .034, e[2] + .03)], [(.026, .012), (.028, .015), (.022, .01)], c, code, 6)

# ---- Arms ----
def held(s, a, side, style=None, carry=None):
    """Whatever was made since `a` is in the last figure's hand: 'R', 'L' or 'B' for both."""
    m = s.men[-1]
    if style is not None: m['style'] = style
    if carry is not None: m['carry'] = carry
    s.pieces.append((a, len(s.v), side, len(s.men) - 1))
def near(s, p, r=.3):
    """The last figure, if one of its hands is by this point."""
    if not getattr(s, 'men', None): return None
    m = s.men[-1]; d = [math.dist(p, e) for e, _ in m['arms']]
    return None if min(d) > r else ('R' if d[0] <= d[1] else 'L')
def spear(s, x, y, z, L=2.3, tip=STEEL, lean=0):
    a = start(s); p, q = np.array((x, y, z - lean * .5)), np.array((x, y + L, z + lean)); d = (q - p) / np.linalg.norm(q - p); at = lambda t: tuple(p + d * t); L2 = float(np.linalg.norm(q - p))
    s.rod(at(0), at(L2), .0165, WOODC, WOOD, .013, n=7); s.loft([at(-.09), at(.0), at(.03)], [.003, .015, .018], tip, METAL, 6); s.loft([at(L2 - .05), at(L2 + .03), at(L2 + .06)], [.018, .015, .012], tip, METAL, 7); s.loft([at(L2 + .05), at(L2 + .12), at(L2 + .2), at(L2 + .34)], [(.012, .009), (.042, .009), (.036, .008), (.002, .002)], tip, METAL, 6)
    if s.men and s.men[-1]['root'][1] - .3 < y + L:
        m = s.men[-1]; e = m['arms'][0][0]; both = m['arms'][1][0][0] < m['x'] - .02 and L > 2
        if abs(e[0] - x) < .15: held(s, a, 'R', POLE if both else THRUST)
def sword(s, a, b, c=STEEL, grip=None):
    t = start(s); a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); d /= L; side = np.cross(d, (1, 0, 0)); side /= max(1e-6, np.linalg.norm(side)); at = lambda k: tuple(a + d * k); g = grip or min(.17, L * .24)
    s.loft([at(-.02), at(g)], [.0135, .0125], '3a2618', HIDE_, 6); s.dot(*at(-.03), .024, BRONZE, METAL); s.loft([tuple(np.array(at(g)) - side * .085), at(g), tuple(np.array(at(g)) + side * .085)], [(.011, .009), (.015, .014), (.011, .009)], BRONZE, METAL, 6)
    s.loft([at(g), at(g + .04), at(L * .8), at(L * .93), at(L)], [(.007, .03), (.0065, .03), (.005, .024), (.004, .015), (.001, .001)], c, METAL, 6, up=tuple(np.cross(side, d)), jitter=0)
    if near(s, tuple(a + d * g * .5)): m = s.men[-1]; two = math.dist(m['arms'][0][0], m['arms'][1][0]) < .3; held(s, t, 'B' if two else 'R', CUT)
def round_shield(s, x, y, z, r, c, rim=BRONZE):
    a = start(s); n = 24; light = mix(c, 'f2e6cc' if lum(c) < .45 else '5a2018', .7); kind = zlib.crc32(s.name.encode()) % 4; k = r / .36
    H = lambda q: .1 * k * (1 - q ** 2.2)
    with s.push(x, y, z, 0, 1, pi / 2):
        def ring_(q0, q1, col, a0=0, a1=n):
            v = []; f = []; m = 3; w = a1 - a0 + 1
            for j in range(m):
                q = q0 + (q1 - q0) * j / (m - 1)
                for i in range(a0, a1 + 1): t = tau * i / n; v.append((r * q * sin(t), H(q), r * q * cos(t)))
            for j in range(m - 1):
                for i in range(w - 1): f.append((j * w + i, j * w + i + 1, j * w + w + i + 1, j * w + w + i))
            s.sheet(v, f, col, HIDE_, (0, 1, 0), smooth=True, jitter=.02)
        if kind == 0: ring_(1, .82, c); ring_(.82, .66, light); ring_(.66, .02, c)
        elif kind == 1: [ring_(1, .02, light if i % 2 else c, i * 4, i * 4 + 4) for i in range(6)]
        elif kind == 2: ring_(1, .5, c); ring_(.5, .02, light)
        else: [ring_(1, .02, light if i % 2 else c, i * 6, i * 6 + 6) for i in range(4)]
        s.lathe(0, -.014, 0, [(r, 0), (r * .98, .004), (.001, .012)][::-1], mix(WOODC, '000000', .2), WOOD, n); s.lathe(0, -.014, 0, [(r * .985, 0), (r * 1.035, .008), (r * 1.035, .03), (r * .96, .04)], rim, METAL if rim != WOODC else WOOD, n); s.lathe(0, .085 * k, 0, [(r * .23, 0), (r * .2, .012), (r * .16, .035), (r * .07, .06), (.001, .066)], rim if rim != WOODC else BRONZE, METAL, 12)
    if near(s, (x, y, z), .35) == 'L': held(s, a, 'L')
def tall_shield(s, x, y, z, w, h, c, rim=WOODC, code=HIDE_, bulge=.07):
    """A curved board carried upright before the body, with a rim and a boss."""
    a = start(s); s.loft([(x - w / 2, y, z - bulge), (x - w * .25, y, z), (x + w * .25, y, z), (x + w / 2, y, z - bulge)], [(h / 2, .02)] * 4, c, code, 10, up=(0, 0, 1), fine=2)
    for q in (-1, 1): s.loft([(x - w * .5, y + q * h * .49, z - bulge), (x, y + q * h * .49, z + .015), (x + w * .5, y + q * h * .49, z - bulge)], [.02] * 3, rim, WOOD, 6, fine=2)
    s.blob(x, y, z + .03, .07, rim, METAL if rim in (STEEL, IRON, BRONZE) else WOOD, .9, 9)
    if near(s, (x, y, z), .6) == 'L': held(s, a, 'L')
def axe(s, a, b, head, blade=.2):
    t = start(s); a, b = np.array(a, float), np.array(b, float); d = (b - a) / np.linalg.norm(b - a); L = np.linalg.norm(b - a); f = np.array((0, -d[2], d[1])); f /= np.linalg.norm(f); f = f if f[2] > 0 else -f; at = lambda u, v=0: tuple(a + d * u + f * v)
    s.rod(at(-.06), at(L + .03), .019, WOODC, WOOD, .016, n=7); m = L * .9
    s.loft([at(m, -.045), at(m, .0), at(m, .05), at(m + .005, blade * .7), at(m + .01, blade)], [(.03, .016), (.036, .024), (.034, .014), (.075, .008), (.115, .002)], head, METAL, 8, up=(1, 0, 0)); s.loft([at(m - .05), at(m + .05)], [.026, .024], mix(head, '000000', .25), METAL, 7)
    if near(s, tuple(a), .45): e = s.men[-1]['arms']; held(s, t, 'B' if math.dist(e[0][0], e[1][0]) < .36 else 'R', CUT)
def scutum(s, x, y, z, w, h, c, trim=BRONZE, mark_='d9b04a', bend=.1):
    """The curved board of the legions: rimmed, bossed and painted with wings and bolts."""
    a = start(s); n = 11; P = lambda u, v, d=0: (x + w / 2 * u, y + h / 2 * v, z - bend * u * u + d)
    for d, side in ((.0, 1), (-.022, -1)):
        v = [P(i / (n - 1) * 2 - 1, j / 5 * 2 - 1, d) for j in range(6) for i in range(n)]; f = [(j * n + i, j * n + i + 1, j * n + n + i + 1, j * n + n + i) for j in range(5) for i in range(n - 1)]; s.sheet(v, f, c if side > 0 else WOODC, HIDE_ if side > 0 else WOOD, (0, 0, side), smooth=True, jitter=.02)
    for v in (-1, 1): s.loft([P(u, v, -.01) for u in (-1, -.5, 0, .5, 1)], [.017] * 5, trim, METAL, 6)
    for u in (-1, 1): s.loft([P(u, -1, -.01), P(u, 1, -.01)], [.017] * 2, trim, METAL, 6)
    s.loft([P(0, -.9, .008), P(0, 0, .016), P(0, .9, .008)], [(.012, .008), (.02, .012), (.012, .008)], trim, METAL, 5); s.blob(*P(0, 0, .015), .085, trim, METAL, .9, 10)
    for q in (-1, 1):
        for e in (-1, 1): s.loft([P(q * .2, e * .22, .006), P(q * .55, e * .42, .006), P(q * .82, e * .8, .006)], [(.016, .006), (.045, .006), (.006, .004)], mark_, PLAIN, 5); s.loft([P(q * .18, e * .1, .006), P(q * .6, e * .16, .006), P(q * .86, e * .34, .006)], [(.012, .006), (.03, .006), (.005, .004)], mark_, PLAIN, 5)
    held(s, a, 'L')
def gun(s, x, y, z, L=1.3, c='2b2f33', wood=WOODC, tilt=.35):
    """A musket or a rifle; a dark stock makes it a modern arm."""
    a = start(s); modern = lum(wood) < .15; up = lambda k: y + L * k * tilt; Z = lambda k: z + L * k
    if modern:
        s.loft([(x, up(-.3) - .03, Z(-.3)), (x, up(-.28) - .02, Z(-.28)), (x, y - .01, Z(-.05)), (x, y, Z(0))], [(.014, .05), (.018, .05), (.014, .026), (.02, .032)], wood, METAL, 6); s.box(x, y - .02, Z(.06), .044, .075, L * .28, mix(wood, 'ffffff', .06), METAL); s.loft([(x, y - .02, Z(.0)), (x, y - .13, Z(-.05))], [(.015, .024), (.014, .02)], wood, METAL, 6)
        s.loft([(x, y - .01, Z(.12)), (x, y - .12, Z(.14)), (x, y - .19, Z(.18))], [(.013, .028), (.013, .028), (.012, .026)], wood, METAL, 6); s.loft([(x, up(.17) + .01, Z(.17)), (x, up(.42) + .01, Z(.42))], [(.024, .03), (.02, .026)], mix(wood, 'ffffff', .1), METAL, 7); s.rod((x, up(.4) + .012, Z(.4)), (x, up(.68) + .012, Z(.68)), .011, c, METAL, n=7); s.rod((x, up(.66) + .012, Z(.66)), (x, up(.72) + .012, Z(.72)), .017, c, METAL, n=7)
        s.box(x, y + .055, Z(.08), .03, .02, L * .16, c, METAL); s.box(x, y + .073, Z(.1), .032, .034, .07, '14181a', METAL); s.box(x, up(.45) + .025, Z(.45), .012, .035, .012, c, METAL)
    else:
        s.loft([(x, up(-.3) - .055, Z(-.3)), (x, up(-.27) - .05, Z(-.26)), (x, up(-.12) - .022, Z(-.12)), (x, up(-.02), Z(-.02)), (x, up(.1) + .002, Z(.1)), (x, up(.5), Z(.5)), (x, up(.6), Z(.6))], [(.017, .055), (.022, .062), (.016, .032), (.02, .03), (.02, .027), (.015, .018), (.012, .014)], wood, WOOD, 7); s.rod((x, up(0) + .024, Z(0)), (x, up(.7) + .022, Z(.7)), .0125, c, METAL, .0105, 7)
        [s.loft([(x, up(k) + .008, Z(k) - .012), (x, up(k) + .008, Z(k) + .012)], [(.02, .026)] * 2, 'c9a24a', METAL, 6) for k in (.25, .42, .57)]; s.box(x + .02, y + .012, Z(.02), .014, .03, .1, 'aab2b8', METAL); s.loft([(x + .02, y + .04, Z(-.01)), (x + .02, y + .085, Z(-.025)), (x + .02, y + .08, Z(.02))], [(.006, .01), (.006, .012), (.004, .005)], '8a9096', METAL, 4); s.loft([(x, y - .02, Z(-.03)), (x, y - .055, Z(0)), (x, y - .02, Z(.04))], [.005] * 3, 'c9a24a', METAL, 4, fine=2)
        s.loft([(x + .014, up(.68) + .022, Z(.68)), (x + .02, up(.72) + .022, Z(.72)), (x + .016, up(.8) + .02, Z(.8)), (x + .012, up(.98) + .02, Z(.98))], [(.006, .006), (.01, .01), (.007, .012), (.001, .001)], 'c0c8cc', METAL, 5); s.loft([(x + .02, y - .03, Z(-.15)), (x + .05, y - .05, Z(.1)), (x + .01, up(.42) - .03, Z(.42))], [(.004, .012)] * 3, 'e0d6bc' if lum(wood) > .15 else '3a3a34', HIDE_, 4)
    if near(s, (x, y, z), .45): held(s, a, 'B', GUN, -.42 if modern else .62)
def bow(s, x=.31, y=1.42, z=.42, h=.67, c=WOODC):
    a = start(s); s.loft([(x, y - h, z + .03), (x, y - h * .92, z - .02), (x, y - h * .5, z + .13), (x, y - h * .12, z + .15), (x, y + h * .12, z + .15), (x, y + h * .5, z + .13), (x, y + h * .92, z - .02), (x, y + h, z + .03)], [.005, .009, .015, .017, .017, .015, .009, .005], c, WOOD, 6, fine=2); s.loft([(x, y - .05, z + .15), (x, y + .05, z + .15)], [.022, .022], LEATHER, HIDE_, 7)
    if near(s, (x, y, z + .1), .4): held(s, a, 'L', BOW, -.75)
    if s.men: string(s, (x, y - h * .94, z - .015), (x, y + h * .94, z - .015))
def string(s, lo, hi):
    """The cord, and an arrow on it. Both follow the drawing hand."""
    m = s.men[-1]; a = start(s); e = m['arms'][0][0]; mid = ((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2); s.loft([lo, mid, hi], [.0045] * 3, 'e8e0cc', PLAIN, 4)
    s.pieces.append((a, len(s.v), 'S', len(s.men) - 1)); m['style'] = BOW; m['carry'] = -.75; m['cord'] = (lo, hi)
    a = len(s.v); s.loft([mid, (mid[0], mid[1] + .01, mid[2] + .72)], [.005, .005], 'd0b888', WOOD, 5); s.loft([(mid[0], mid[1] + .01, mid[2] + .7), (mid[0], mid[1] + .01, mid[2] + .8)], [(.014, .004), .001], STEEL, METAL, 4); [s.box(mid[0], mid[1] - .012, mid[2] + .06, w, h, .09, 'e0d8c8', FUR) for w, h in ((.03, .003), (.003, .03))]; s.pieces.append((a, len(s.v), 'A', len(s.men) - 1))

def quiver(s, c='7a4a2a', y=1.1):
    s.loft([(-.1, y, -.19), (.06, y + .42, -.21)], [.052, .062], c, HIDE_, 9); s.loft([(.05, y + .39, -.21), (.065, y + .43, -.21)], [.067, .067], mix(c, 'e0c890', .5), HIDE_, 9)
    for i in range(6): a = i * 1.05; p = (.066 + .03 * sin(a), y + .4, -.21 + .03 * cos(a)); s.loft([p, (p[0] + .05, p[1] + .16, p[2] - .01)], [.004, .004], 'd8c9a2', WOOD, 4); s.loft([(p[0] + .033, p[1] + .1, p[2] - .006), (p[0] + .052, p[1] + .17, p[2] - .01)], [(.013, .013), (.011, .011)], ['e8e2d2', 'c23b2a', 'e8e2d2'][i % 3], FUR, 4)

# ---- Horses ----
def horse(s, coat, x=0, z=0, mane='2a1f18', barding=None, tack=True):
    coat = mix(coat, 'c89a68', .16)
    t0 = start(s); root = (x, 1.15, z); k = zlib.crc32(('%s%.1f' % (s.name, x)).encode()); C = coat; dark = mix(coat, '1c120c', .5); belly = mix(coat, 'e0c8a8', .16)
    # A dark horse in a dark mane keeps some light on it.
    path = [(x, 1.18, z - .86), (x, 1.21, z - .74), (x, 1.19, z - .52), (x, 1.13, z - .22), (x, 1.11, z + .1), (x, 1.14, z + .38), (x, 1.2, z + .6), (x, 1.24, z + .72)]
    s.loft(path, [(.05, .08), (.2, .235), (.255, .285), (.245, .27), (.25, .285), (.225, .29), (.175, .24), (.09, .14)], C, FUR, 14, fine=2)
    for q in (-1, 1): ell(s, x + q * .118, 1.13, z - .6, .138, .28, .245, C, FUR, 11, 8); ell(s, x + q * .112, 1.12, z + .42, .115, .27, .19, C, FUR, 11, 8)
    ell(s, x, 1.06, z + .585, .135, .17, .13, C, FUR, 10, 7); mark(s, t0, STEED, root=root, flag=1)
    # Neck and head
    a = len(s.v); s.loft([(x, 1.2, z + .5), (x, 1.36, z + .7), (x, 1.58, z + .85), (x, 1.78, z + .96), (x, 1.88, z + 1.02)], [(.15, .25), (.125, .2), (.095, .155), (.078, .115), (.07, .09)], C, FUR, 11, fine=2)
    s.loft([(x, 1.9, z + .97), (x, 1.87, z + 1.08), (x, 1.78, z + 1.2), (x, 1.68, z + 1.32), (x, 1.59, z + 1.42), (x, 1.555, z + 1.455)], [(.062, .075), (.082, .11), (.066, .09), (.05, .064), (.05, .058), (.03, .032)], C, FUR, 11, fine=2, cols=[C, C, C, C, mix(C, '1a1210', .55), mix(C, '1a1210', .7)])
    for q in (-1, 1):
        ell(s, x + q * .055, 1.82, z + 1.1, .035, .06, .07, C, FUR, 7, 5); s.loft([(x + q * .045, 1.95, z + 1.0), (x + q * .06, 2.02, z + .99), (x + q * .055, 2.09, z + 1.01)], [(.024, .016), (.026, .014), .003], C, FUR, 6); ell(s, x + q * .068, 1.85, z + 1.13, .013, .02, .02, '120c09', PLAIN, 7, 4); ell(s, x + q * .037, 1.6, z + 1.43, .009, .014, .011, '120c09', PLAIN, 6, 3)
    # The mane falls to one side in one thick sheet, ragged along its lower edge.
    n = 13; q = 1 if k % 2 else -1; v = []; f = []; cc = []; m = 5
    for i in range(n):
        t = i / (n - 1); p = (1.975 - .6 * t, z + .985 - .45 * t ** .9); fall = (.1 + .17 * sin(pi * min(1, t + .12))) * (1 + .22 * sin(i * 2.7))
        for j in range(m): h = j / (m - 1); v.append((x + q * (.012 + (.075 + .05 * t) * sin(h * 1.5) + .008 * sin(i * 3.3 + h)), p[0] + .02 - fall * h ** 1.3 - .012 * (j == 0), p[1] + .012 * h + .012 * sin(i * 2.1) * h)); cc.append(hexcol(mane) * (1.25 + .3 * sin(i * 2.3)) + .012)
    for i in range(n - 1):
        for j in range(m - 1): f.append((i * m + j, i * m + j + 1, i * m + m + j + 1, i * m + m + j))
    two_sided(s, v, f, mane, FUR, np.array(cc), .02); s.loft([(x, 1.985 - .6 * i / 6, z + .985 - .45 * (i / 6) ** .9) for i in range(7)], [(.02, .025)] * 7, mane, FUR, 6)
    s.loft([(x, 1.97, z + 1.04), (x, 1.9, z + 1.15), (x, 1.83, z + 1.2)], [(.022, .02), (.024, .012), .004], mane, FUR, 5)
    if tack:
        for zz, r in ((.0, .076), (.0, 0)):
            if r: s.loft([(x, 1.745, z + 1.235), (x, 1.725, z + 1.255)], [(.066, .088)] * 2, LEATHER, HIDE_, 10); s.loft([(x, 1.905, z + 1.02), (x, 1.89, z + 1.045)], [(.083, .108)] * 2, LEATHER, HIDE_, 10)
        for q in (-1, 1): s.loft([(x + q * .08, 1.86, z + 1.07), (x + q * .062, 1.68, z + 1.32)], [(.004, .01)] * 2, LEATHER, HIDE_, 4); s.dot(x + q * .06, 1.63, z + 1.37, .017, BRONZE, METAL); s.loft([(x + q * .062, 1.63, z + 1.37), (x + q * .12, 1.5, z + .95), (x + q * .06, 1.5, z + .42)], [(.004, .008)] * 3, LEATHER, HIDE_, 4, fine=2)
    if barding: s.loft([(x, 1.22, z + .52), (x, 1.37, z + .7), (x, 1.58, z + .845), (x, 1.74, z + .94)], [(.17, .27), (.145, .22), (.112, .172), (.092, .13)], barding, CLOTH, 12, fine=2); s.loft([(x, 1.93, z + 1.03), (x, 1.88, z + 1.14), (x, 1.75, z + 1.27)], [(.05, .035), (.055, .06), (.04, .05)], mix(barding, 'ffffff', .12), METAL, 7)
    nk = along([(x, 1.2, z + .55), (x, 1.84, z + 1.0), (x, 1.55, z + 1.45)]); mark(s, a, NECK, hand=(x, 1.24, z + .58), w=lambda v: min(2., nk(v)), root=root, flag=1)
    # Tail
    a = len(s.v)
    s.loft([(x, 1.33, z - .82), (x, 1.32, z - .93), (x, 1.1, z - 1.02), (x, .8, z - 1.03), (x, .52, z - .99)], [.035, (.05, .045), (.065, .055), (.06, .045), .008], mane, FUR, 8, fine=2)
    for q in (-1, 1): s.loft([(x + q * .02, 1.2, z - .98), (x + q * .06, .85, z - 1.06), (x + q * .07, .6, z - 1.02)], [.03, .03, .004], mane, FUR, 5)
    mark(s, a, TAILP, hand=(x, 1.33, z - .84), w=lambda v: max(0., min(1., (1.33 - v[1]) / .8)), root=root, flag=1)
    # Legs: hind left, fore left, hind right, fore right, in the order a walk sets them down
    socks = k % 5 == 0
    for q, front, no in ((1, 0, 0), (1, 1, 1), (-1, 0, 2), (-1, 1, 3)):
        a = len(s.v); xx = x + q * .145; zz = z + (.48 if front else -.62); lo = 'd8cbb8' if socks else dark
        if front: J = [(xx, 1.1, zz), (xx, .64, zz + .015), (xx, .13, zz + .005)]; s.loft([(xx - q * .02, 1.14, zz - .02), (xx, .92, zz - .01), (xx, .74, zz + .01), (xx, .64, zz + .018), (xx, .56, zz + .008), (xx, .3, zz), (xx, .17, zz + .002), (xx, .1, zz + .03)], [(.085, .15), (.075, .1), (.056, .066), (.056, .066), (.043, .05), (.035, .042), (.045, .052), (.04, .046)], C, FUR, 9, cols=[C, C, C, mix(C, dark, .35), dark, dark, lo, lo])
        else: J = [(xx, 1.1, zz), (xx, .6, zz - .1), (xx, .13, zz - .045)]; s.loft([(xx - q * .02, 1.16, zz + .04), (xx, .95, zz + .04), (xx, .78, zz - .02), (xx, .64, zz - .1), (xx, .55, zz - .108), (xx, .32, zz - .07), (xx, .17, zz - .055), (xx, .1, zz - .025)], [(.09, .19), (.1, .16), (.078, .108), (.058, .088), (.046, .064), (.036, .045), (.046, .054), (.04, .046)], C, FUR, 9, cols=[C, C, C, mix(C, dark, .35), dark, dark, lo, lo])
        f = J[2]; s.lathe(f[0], 0, f[2] + .03, [(.068, 0), (.064, .02), (.05, .085), (.04, .1)], '241c17', HIDE_, 10, sz=1.15); al = along(J); mark(s, a, HOOF, (no, 0), hand=J[1], w=lambda v, al=al: al(v), root=J[0], flag=front)
    a = len(s.v)
    if barding:
        rows = [(0, 1.45), (.15, 1.45), (.272, 1.32), (.292, 1.1), (.312, .86), (.325, .66)]; v = []; f = []; cc = []; n = 17; trim = mix(barding, 'e8c860', .7); sect = [(-.95, .78), (-.8, .96), (-.55, 1.), (-.2, .96), (.12, .98), (.4, .96), (.62, .8), (.74, .55)]
        for q in (-1, 1):
            v = []; f = []; cc = []
            for i, (zz, wd) in enumerate(sect):
                for j, (r, yy) in enumerate(rows): v.append((x + q * r * wd * (1 + .035 * sin(i * 2.4 + j)), yy + (.06 if abs(zz + .1) > .6 and j == 0 else 0), z + zz)); cc.append(hexcol(trim if j == len(rows) - 1 else barding) * (1 + .1 * sin(i * 2.4)))
            m = len(rows)
            for i in range(len(sect) - 1):
                for j in range(m - 1): f.append((i * m + j, i * m + j + 1, i * m + m + j + 1, i * m + m + j))
            two_sided(s, v, f, barding, CLOTH, np.array(cc), .02)
    if tack:
        rug = barding or mix(['8e2f28', '2f4f7a', '5a6a3a', 'b8894a'][k % 4], coat, .25); s.loft([(x, 1.145, z - .42), (x, 1.14, z - .15), (x, 1.13, z + .12)], [(.262, .29), (.262, .288), (.262, .296)], rug, CLOTH, 14); s.loft([(x, 1.14, z + .1), (x, 1.13, z + .125)], [(.268, .302)] * 2, mix(rug, 'f0e0b8', .6), CLOTH, 14); s.loft([(x, 1.145, z - .43), (x, 1.145, z - .405)], [(.268, .296)] * 2, mix(rug, 'f0e0b8', .6), CLOTH, 14)
        s.loft([(x, 1.5, z - .36), (x, 1.44, z - .28), (x, 1.415, z - .12), (x, 1.44, z + .02), (x, 1.5, z + .07)], [(.12, .02), (.15, .035), (.13, .035), (.11, .035), (.04, .03)], '4a2e1c', HIDE_, 9, fine=2); s.loft([(x, 1.13, z + .02), (x, 1.13, z + .05)], [(.268, .3)] * 2, LEATHER, HIDE_, 14)
        s.loft([(x - .2, 1.2, z + .5), (x, 1.12, z + .8), (x + .2, 1.2, z + .5)], [(.008, .02)] * 3, LEATHER, HIDE_, 5, fine=3)
        for q in (-1, 1): s.rod((x + q * .27, 1.3, z - .03), (x + q * .31, .96, z + .13), .007, LEATHER, HIDE_, n=4); s.loft([(x + q * .31, .96, z + .09), (x + q * .31, .9, z + .14), (x + q * .31, .96, z + .19)], [.008] * 3, STEEL, METAL, 4)
    if len(s.v) > a: mark(s, a, STEED, root=root, flag=1)

def rider(s, coat, mount, **k): start(s); horse(s, mount, barding=k.pop('barding', None)); s.solo = True; return man(s, coat, y=1.45, z=-.05, seat=True, **k)

# ---- Binding everything else ----
def settle(s):
    """Give every loose piece of a lone figure to the limb it belongs to, then write each figure's way of fighting."""
    if not getattr(s, 'men', None): 
        s.bone = getattr(s, 'bone', {}); return s
    loose = [i for i in range(len(s.v)) if i not in s.bone]; group = {}
    # Pieces are what was added in one go: faces join them.
    P = list(range(len(s.v)))
    def find(i):
        while P[i] != i: P[i] = P[P[i]]; i = P[i]
        return i
    spot = {}
    for i in loose:
        k = tuple(np.round(s.v[i], 4)); 
        if k in spot: P[find(i)] = find(spot[k])
        else: spot[k] = i
    for f in s.f:
        if f[0] in s.bone: continue
        P[find(f[1])] = find(f[0]); P[find(f[2])] = find(f[0])
    for i in loose: group.setdefault(find(i), []).append(i)
    V = np.array(s.v); known = {}
    for a, b, side, m in s.pieces:
        for i in range(a, b): known[i] = (side, m)
    def tie(ids, part, m, w=0., hand=(0, 0, 0)):
        for i in ids: s.u[i] = (s.u[i][0], part); s.bone[i] = (*hand, w, *m['root'], m['flag'])
    def grip(ids, side, m):
        r = m['root']; h = [tuple(e[i] - r[i] for i in range(3)) for e, _ in m['arms']]
        if side == 'S':
            lo, hi = m['cord']; mid = (lo[1] + hi[1]) / 2; half = (hi[1] - lo[1]) / 2
            for i in ids: tie([i], STRING, m, 1 - min(1, abs(V[i][1] - mid) / half), h[1])
        elif side == 'A': tie(ids, STRING, m, 1.5, h[1])
        elif side == 'B': tie(ids, ARMS, m, 2., h[0])
        else: tie(ids, ARM_R if side == 'R' else ARM_L, m, 2., h[0 if side == 'R' else 1])
    edges = {}
    for f in s.f:
        if f[0] in s.bone: continue
        edges.setdefault(find(f[0]), []).extend(((f[0], f[1]), (f[1], f[2]), (f[2], f[0])))
    left = []
    def samples(g):
        E = np.array(edges.get(g, [(i, i) for i in group[g]])); a, b = V[E[:, 0]], V[E[:, 1]]; return np.concatenate([a + (b - a) * t for t in (0, .25, .5, .75, 1)])
    hold = {'R': [], 'L': [], 'B': []}
    for g, ids in group.items():
        if ids[0] in known: side, m = known[ids[0]]; grip(ids, side, s.men[m]); hold.setdefault(side, []).append(samples(g)); continue
        if not s.solo: continue
        m = s.men[0]; Q = samples(g); r = np.array(m['root']); q = Q - r; hc = np.array((m['x'], m['hy'] + .05, m['z'])); e = [np.array(a[0]) for a in m['arms']]; d = [np.linalg.norm(Q - a, axis=1).min() for a in e]; c = q.mean(0); far = np.linalg.norm(Q - hc, axis=1).max()
        if far < .75 and c[1] > .6 and min(d) > .11 and abs(c[0]) < .3:
            tie(ids, HEADP, m); own = [i for i in range(m['from'], m['to']) if s.u[i][1] == HEADP]; H = np.array([s.v[i] for i in own]); foot_ = V[ids][V[ids][:, 1] < V[ids][:, 1].min() + .02].mean(0)
            under = H[np.hypot(H[:, 0] - foot_[0], H[:, 2] - foot_[2]) < .07]; gap = V[ids][:, 1].min() - (under[:, 1].max() if len(under) else -9)
            if .0 < gap < .5:
                for i in ids: s.v[i] = np.array(s.v[i]) - (0, gap + .012, 0)
            continue
        if m['flag'] == 1 and (Q[:, 1].max() < 1.46 or c[1] < .02 and min(d) > .2):
            if c[2] > .62: tie(ids, NECK, m, .5, (0, 1.24, .58))
            else: tie(ids, STEED, m)
            for i in ids: s.bone[i] = (*s.bone[i][:4], 0, 1.15, 0, 1)
            continue
        if min(d) > .13 and abs(c[0]) < .3 and np.abs(q[:, 0]).max() < .42 and q[:, 2].max() < .27 and c[1] > -.05: tie(ids, TORSO, m); continue
        if c[1] < 0 and min(d) > .13 and np.abs(q[:, 0]).max() < .42 and q[:, 2].max() < .3 and m['flag'] != 1: tie(ids, SKIRT, m); continue
        if d[0] < .12 and d[1] < .12: side = 'B'
        elif min(d) < .17: side = 'R' if d[0] < d[1] else 'L'
        else: left.append((g, ids, Q, m)); continue
        grip(ids, side, m); hold[side].append(Q)
    for _ in range(4):
        rest = []
        for g, ids, Q, m in left:
            best = (.09, None)
            for side, sets in hold.items():
                if side in ('S', 'A'): continue
                for W in sets:
                    x = min(np.linalg.norm(W - p, axis=1).min() for p in Q[:: max(1, len(Q) // 24)])
                    if x < best[0]: best = (x, side)
            if best[1]: grip(ids, best[1], m); hold[best[1]].append(Q)
            else: rest.append((g, ids, Q, m))
        if len(rest) == len(left): break
        left = rest
    for g, ids, Q, m in left:
        c = Q.mean(0) - np.array(m['root'])
        if abs(c[0]) > .2 and c[2] > .1: grip(ids, 'L' if c[0] > 0 else 'R', m)
        else: tie(ids, TORSO, m)
    # A weapon nobody named: long and upright is a pole, held high behind is thrown, anything else cuts.
    for n, m in enumerate(s.men):
        h = m['arms'][0][1]
        if m['style'] == FREE and s.solo and n == 0:
            W = np.concatenate(hold['R'] + hold['B']) if hold['R'] or hold['B'] else None
            if hold['B'] and not hold['R']: m['style'] = GUN if np.ptp(W[:, 2]) > .5 else CUT; m['carry'] = -.3 if m['style'] == GUN else 0
            elif h[1] > .3 and h[2] < .16: m['style'] = THROW
            elif W is not None:
                t = np.ptp(W, axis=0)
                m['style'] = (POLE if m['arms'][1][0][0] < m['x'] - .02 else STAFF if s.name in BARE else THRUST) if t[1] > 1.5 and W[:, 1].min() < m['root'][1] else LAUNCH if t[2] > 1.2 and W[:, 1].mean() > m['root'][1] + .5 else CUT
                if t[2] > 1.2 and t[1] < .5 and m['style'] == CUT: m['style'] = GUN; m['carry'] = -.1
        two = m['style'] in (GUN, LAUNCH) or hold['B'] and n == 0 and s.solo; r = m['root']; pole = 0.
        if m['style'] == POLE: pole = m['arms'][1][0][1] - m['arms'][0][0][1]
        for i, b in list(s.bone.items()):
            if s.u[i][1] not in range(20, 30) and s.u[i][1] != STRING or b[4:7] != r: continue
            if two and s.u[i][1] in (ARM_R, ARM_L): s.u[i] = (s.u[i][0], ARMS)
            s.u2[i] = (m['style'], pole if m['style'] == POLE and s.u[i][1] == ARM_L else m['carry'])
    return s

def finish(shapes, K=.029, ao=.34, rays=12, low=.9, high=.2):
    """Shade, bind and shrink a pack, ready to write."""
    for s in shapes:
        if hasattr(s, 'men'): settle(s)
        if hasattr(s, 'ride'): import engines; engines.rideout(s)
    raw = [np.array(s.c) for s in shapes]
    if ao: bake(shapes, rays, reach=.13, deep=ao)
    # Skin takes little of the baked shade, so that faces under a brim match the hands.
    for s, r in zip(shapes, raw):
        for i in range(len(s.v)):
            if s.u[i][0] == FLESH: s.c[i] = s.c[i] * .35 + r[i] * .65 if s.u[i][1] == HEADP else (s.c[i] * .7 + r[i] * .3) * .94
    for s in shapes:
        v = np.array(s.v); lo = min(0, v[:, 1].min()); top = v[:, 1].max(); rig = getattr(s, 'bone', None)
        for i in range(len(v)): s.c[i] = s.c[i] * (low + high * min(1, max(0, v[i, 1] - lo) / (min(top, 2.4) - lo)))
        s.v = [p * K for p in v]; s.u2 = [q if rig and i in rig else (q[0] * K, q[1]) for i, q in enumerate(s.u2)]
        if rig: s.bones = np.array([[a * K if j not in (3, 7) else a for j, a in enumerate(rig.get(i, (0,) * 8))] for i in range(len(v))])
    return shapes
