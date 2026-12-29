"""Living animals. Run: python3.11 tools/beasts.py. Writes art/beasts.glb.

Each animal is one mesh in metres, built from its true outline: withers, back and croup above, chest and flank below.
Legs, head, tail and trunk carry their pivots in UV2, and the part behind the point of UV.y says how far a piece goes along
with its joint, so that art/works.gdshader can bend knees and lower a neck to the grass without a seam.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
import body, engines
from body import ell, along, two_sided, CLOTH, HIDE_
S = []
BULK = 10
def beast(name, seed=1): s = Shape(name, seed); S.append(s); return s
def smooth(a, b, x): t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def curve(rows, x):
    """The value at x of a line through (x, value) rows, eased between them."""
    for (a, p), (b, q) in zip(rows, rows[1:]):
        if x <= b: t = max(0, (x - a) / (b - a)); return p + (q - p) * t
    return rows[-1][1]
def tie(s, a, kind, p=0, q=0, w=1.):
    """Hang everything made since `a` on a joint. w, a number or a function of the vertex, says how much of the turn it takes."""
    for i in range(a, len(s.v)): k = w(s.v[i]) if callable(w) else w; s.u[i] = (s.u[i][0], kind + .02 + .4 * min(1, max(0, k)) if kind != BULK else kind); s.u2[i] = (p, q)
def tone(s, a, f):
    for i in range(a, len(s.v)): s.c[i] = np.clip(f(s.v[i], s.n[i], s.c[i]), 0, 1)

def hull(s, rows, col, n=14, fine=2, code=FUR, bump=None):
    """A body from rows of (z, top, bottom, half width), widest a little below the middle."""
    r = np.array(rows, float); t = np.linspace(0, len(r) - 1, (len(r) - 1) * fine + 1); i = np.minimum(t.astype(int), len(r) - 2); u = (t - i)[:, None]
    g = lambda k: r[np.clip(i + k, 0, len(r) - 1)]
    r = .5 * (2 * g(0) + (g(1) - g(-1)) * u + (2 * g(-1) - 5 * g(0) + 4 * g(1) - g(2)) * u * u + (3 * g(0) - g(-1) - 3 * g(1) + g(2)) * u ** 3); r[:, 3] = np.maximum(r[:, 3], .004)
    v = []; f = []; m = len(r)
    for z, top, low, w in r:
        for k in range(n):
            a = tau * (k + .5) / n; c, d = cos(a), sin(a); b = 1 + (bump(z, a) if bump else 0); v.append((w * c * abs(c) ** -.12 * (1 - .1 * d) * b, (top + low) / 2 + (top - low) / 2 * d * b, z))
    for q in range(m - 1):
        for k in range(n): j = (k + 1) % n; f.append((q * n + k, q * n + j, q * n + n + j, q * n + n + k))
    s.add(v, f + [tuple(range(n))[::-1], tuple(range(m * n - n, m * n))], col, code, True, jitter=.03)

def fringe(s, pts, fall, col, out=.03, seed=0, m=4, tip=.0):
    """Long hair let down from a line of points: one sheet with a ragged hem. Each point is (x, y, z)."""
    n = len(pts); v = []; f = []; cc = []; col = hexcol(col)
    for i, p in enumerate(pts):
        l = fall * (1 + .3 * sin(i * 2.6 + seed) + .16 * sin(i * 5.1 + seed * 2)); q = 1 if p[0] >= 0 else -1; q = 0 if abs(p[0]) < 1e-4 else q
        for j in range(m): h = j / (m - 1); v.append((p[0] + q * (out * sin(h * 2.2) + .012 * sin(i * 3 + h * 4 + seed)), p[1] - l * h, p[2] + .03 * l * sin(i * 2.1 + seed) * h)); cc.append(col * (1.06 - .3 * h + .14 * sin(i * 2.3 + seed)))
    for i in range(n - 1):
        for j in range(m - 1): f.append((i * m + j, i * m + j + 1, i * m + m + j + 1, i * m + m + j))
    two_sided(s, v, f, col, FUR, np.array(cc), .012)

def quad(s, H, L, coat, belly=None, leg=None, dark=None, chest=.44, flank=.34, wide=.19, hips=None, back=.97, croup=.98, legs=.04, neck=(.42, 48, .14, .085), head=(.3, 42, .062, .072, 'hoof'), kind='hoof',
         ear=(.11, .5, 1.), tail=(.2, .03), muzzle=None, hoof='2a2320', n=14, fine=2, bump=None, hump=0, thigh=1., stance=1., face=None, low=.9, soft=.0):
    """H height at the withers, L length from chest to rump, the rest as parts of H unless it names a colour.
    neck: length, rise in degrees, radius at the shoulder and at the head. head: length, slope down in degrees, half width, half depth, build."""
    belly = mix(coat, 'ead9bc', .45) if belly is None else hexcol(belly); leg = mix(coat, '1d1712', .3) if leg is None else hexcol(leg); dark = mix(coat, '1a120d', .45) if dark is None else hexcol(dark); coat = hexcol(coat); C = coat
    hips = hips or wide * .94; h = lambda k: k * H; cd, fd = chest, flank; w = wide; t0 = len(s.v)
    rows = [(-.5, croup * .9, croup * .74, hips * .3), (-.465, croup * .965, 1 - cd * .84, hips * .72), (-.36, croup, 1 - fd * 1.12, hips), (-.18, (croup + back) / 2, 1 - fd * 1.05, w * (.97 if fd > .4 else .82)), (.0, back, 1 - (fd + cd) / 2, w * .98),
            (.17, back + (1 - back) * .6 + hump * .5, 1 - cd * .98, w * 1.02), (.3, 1. + hump, 1 - cd, w * .98), (.4, .95 + hump * .72, 1 - cd * .92, w * .84), (.47, .87 + hump * .25, 1 - cd * .72, w * .54), (.505, .78, 1 - cd * .5, w * .2)]
    hull(s, [(z * L, h(a), h(b), h(c)) for z, a, b, c in rows], C, n, fine, bump=bump)
    zh, zf = -.355 * L, .285 * L; xh, xf = h(hips * .62) * stance, h(w * .58) * stance; g = h(legs)
    for q in (-1, 1):
        ell(s, q * h(hips * .46), h(croup - .21), zh + L * .015, h(hips * .58), h(.155), L * .125 * thigh, C, FUR, 10, 6); ell(s, q * h(w * .46), h(1 - cd * .6), zf, h(w * .54), h(cd * .44), L * .1, C, FUR, 10, 6)
    # Neck: from well inside the shoulders to the poll.
    nl, na, r0, r1 = neck; na = math.radians(na); d = np.array((0, sin(na), cos(na))); b = np.array((0, h(.8 + hump * .4), L * .37)); p = b + d * h(nl); a = len(s.v)
    # It leaves the shoulders at their full depth and only then draws in, so that no collar shows.
    mid = b + d * h(nl * .5) + np.array((0, -h(nl) * .05, 0)); s.loft([(0, h(1 - cd * .5 + hump * .3), L * .12), (0, h(1 - cd * .46 + hump * .4), L * .3), tuple(b + d * h(nl * .12) - np.array((0, h(.02), 0))), mid, p - d * h(nl * .15), p + d * h(.015)], [(h(w * .84), h(cd * .43 + hump * .25)), (h(w * .84), h(cd * .43 + hump * .3)), (h(max(r0 * .84, w * .55)), h(r0 * 1.32)), (h((r0 + r1) * .43), h((r0 + r1) * .62)), (h(r1 * .9), h(r1 * 1.1)), (h(r1 * .78), h(r1 * .86))], C, FUR, 11, fine=2, jitter=.03)
    # Over the shoulders body and neck are lit as one, so that no line shows where they meet.
    for i in range(t0, len(s.v)):
        v = s.v[i]; k = smooth(.0, .2, v[2] / L) * smooth(.52, .36, v[2] / L)
        if k > 0 and v[1] > h(1 - cd * .8): yc = h(1 - cd * .5 + hump * .3); q = np.array((v[0] / h(w) ** 2, (v[1] - yc) / h(cd * .5 + hump * .3) ** 2, 0)); q = q / max(1e-6, np.linalg.norm(q)); q = s.n[i] * (1 - k) + q * k; s.n[i] = q / max(1e-6, np.linalg.norm(q))
    # Head
    hl, ha, hw, hd, build = head; ha = math.radians(ha); e = np.array((0, -sin(ha), cos(ha))); up = np.array((0, cos(ha), sin(ha))); hl, hw, hd = h(hl), h(hw), h(hd); o = p + up * hd * .1
    at = lambda t, y=0, x=0: tuple(o + e * hl * t + up * hd * y + np.array((x * hw, 0, 0)))
    form = {'hoof': [(-.12, .1, .5, .55), (.04, .12, .9, .95), (.24, .0, 1., 1.02), (.46, -.1, .78, .82), (.7, -.2, .6, .62), (.88, -.26, .6, .56), (.98, -.3, .48, .42), (1.03, -.32, .2, .18)],
            'ox': [(-.1, .1, .6, .6), (.04, .14, 1.02, .94), (.24, .04, 1.04, 1.), (.48, -.08, .82, .84), (.72, -.16, .72, .7), (.88, -.2, .76, .64), (.98, -.24, .62, .48), (1.03, -.26, .3, .2)],
            'dog': [(-.14, .1, .6, .6), (.06, .2, 1., .95), (.28, .1, .98, .9), (.44, -.16, .66, .64), (.62, -.24, .46, .46), (.84, -.28, .4, .38), (.97, -.28, .32, .3), (1.02, -.26, .14, .14)],
            'cat': [(-.14, .1, .62, .62), (.1, .18, 1., .98), (.36, .1, 1., .94), (.56, -.1, .76, .72), (.76, -.2, .62, .6), (.92, -.24, .54, .5), (1., -.26, .3, .28)],
            'boar': [(-.12, .1, .7, .7), (.08, .14, 1., 1.), (.3, .02, .9, .92), (.52, -.12, .64, .68), (.76, -.2, .48, .5), (.93, -.22, .44, .44), (1., -.22, .46, .46), (1.015, -.22, .4, .4)]}[build]
    s.loft([at(t, y) for t, y, _, _ in form], [(x * hw, y * hd) for _, _, x, y in form], C, FUR, 12, fine=2, jitter=.03, up=tuple(up)); a1 = len(s.v)
    nose = hexcol(muzzle) if muzzle is not None else mix(C, '14100e', .72); fc = hexcol(face) if face is not None else C
    def headed(v, nn, c):
        q = (np.array(v) - o) @ e / hl; y = (np.array(v) - o) @ up / hd; jaw = smooth(.1, -.7, y) * smooth(-.1, .3, q); c = c * (1 - .0) if q < 0 else c; c = c + (fc - C) * smooth(.1, .4, q)
        return (c * (1 - jaw * .55) + belly * jaw * .55) * (1 - smooth(.74, .97, q)) + nose * smooth(.74, .97, q)
    tone(s, a, headed)
    for q in (-1, 1):
        ex = {'dog': .3, 'cat': .42, 'boar': .32}.get(build, .3); ey = {'dog': .42, 'cat': .42}.get(build, .34); wx = curve([(t, x) for t, _, x, _ in form], ex); side = wx * (.86 if build in ('hoof', 'ox', 'boar') else .74)
        if build in ('hoof', 'ox'): ell(s, *at(.2, -.38, q * .62), hw * .4, hd * .62, hl * .15, C, FUR, 8, 5)
        ell(s, *at(ex - .02, ey + .16, q * side * .97), hw * .2, hd * .13, hl * .065, mix(C, '1a120d', .25), FUR, 7, 4); ell(s, *at(ex, ey, q * side), hw * .13, hd * .135, hl * .04, 'b98a3a' if build in ('dog', 'cat') else '1b110b', PLAIN, 7, 4)
        if build in ('dog', 'cat'): ell(s, *at(ex + .008, ey, q * (side + .055)), hw * .09, hd * .08, hl * .022, '0c0806', PLAIN, 6, 4)
        else: s.dot(*at(ex + .012, ey + .06, q * (side + .11)), hw * .035, 'e8e4da')
        if build == 'cat': ell(s, *at(.9, -.34, q * .24), hw * .3, hd * .24, hl * .1, belly, FUR, 7, 4)
        s.dot(*at(.965 if build != 'boar' else 1.012, -.16, q * (.2 if build != 'hoof' else .3)), hw * .08, '120b09')
    if build in ('dog', 'cat'): ell(s, *at(1., -.1), hw * (.2 if build == 'dog' else .24), hd * .17, hl * .035, '17100e' if build == 'dog' else 'a8655a', PLAIN, 7, 4)
    k, out, rise = ear; k = h(k)
    for q in (-1, 1):
        bx = np.array(at(.02 if build not in ('dog', 'cat') else .06, .78, q * .62)); tipv = np.array((q * out, rise, -.18)); tipv = tipv / np.linalg.norm(tipv) * k; fat = {'dog': .3, 'cat': .42}.get(build, .25)
        s.loft([tuple(bx - tipv * .1), tuple(bx + tipv * .35), tuple(bx + tipv * .72), tuple(bx + tipv)], [(k * fat * .7, k * .1), (k * fat, k * .1), (k * fat * .72, k * .06), (k * .03, k * .02)], C, FUR, 7, up=(0, 0, 1)); ff = np.array((0, 0, k * .07)); s.loft([tuple(bx + tipv * .12 + ff), tuple(bx + tipv * .4 + ff * 1.1), tuple(bx + tipv * .78 + ff * .8)], [(k * fat * .3, k * .03), (k * fat * .6, k * .04), (k * fat * .2, k * .02)], mix(C, 'd9b3a0', .5), FUR, 6, up=(0, 0, 1))
    s.at = dict(H=H, L=L, o=o, e=e, up=up, hl=hl, hw=hw, hd=hd, at=at, base=b, poll=p, a=a, C=C, belly=belly, leg=leg, g=g, w=h(w), t0=t0, zh=zh, zf=zf, build=build)
    # A grazer's mouth comes down to the grass, a hunter only sniffs at it.
    m = np.array(at(1., -.3)); r = m - b; rr = np.hypot(r[1], r[2]); need = math.atan2(r[1], r[2]) + math.asin(min(.98, max(0, b[1] - .05 * H) / rr)) if rr > b[1] * .9 else 1.25; s.at['bow'] = min(1., need / 1.3) * low * (1 if build in ('hoof', 'ox', 'boar') else .42)
    # Legs, set down one after another.
    for q, front, ph in ((1, 0, 0), (1, 1, pi * .5), (-1, 0, pi), (-1, 1, pi * 1.5)):
        al = len(s.v); x = q * (xf if front else xh); z = zf if front else zh; paw = kind == 'paw'
        if front:
            kn, wr = (.33, .1) if not paw else (.3, .1)
            P = [(x * .92, h(.74), z - g * .3), (x, h(.56), z), (x, h(.44), z + g * .1), (x, h(kn), z + g * .28), (x, h(kn - .07), z + g * .1), (x, h((kn + wr) / 2 - .02), z), (x, h(wr), z + g * .02), (x, h(.045), z + g * .5)]
            R = [(g * 1.2, g * 2.1), (g * 1.3, g * 1.85), (g * 1.02, g * 1.25), (g * .82, g * .9), (g * .68, g * .76), (g * .56, g * .66), (g * .7, g * .78), (g * .6, g * .66)] if not paw else [(g * 1.3, g * 2.2), (g * 1.35, g * 1.9), (g * 1.15, g * 1.35), (g * .98, g * 1.05), (g * .9, g * .95), (g * .84, g * .86), (g * .9, g * .92), (g * .9, g * 1.)]
        else:
            P = [(x * .9, h(.8), z + g * .3), (x, h(.62), z + g * .5), (x, h(.5), z), (x, h(.38), z - g * 1.5), (x, h(.31), z - g * 1.75), (x, h(.2), z - g * 1.15), (x, h(.1), z - g * .75), (x, h(.045), z - g * .2)]
            R = [(g * 1.5, g * 3.1), (g * 1.55, g * 2.8), (g * 1.2, g * 1.9), (g * .8, g * 1.2), (g * .64, g * .95), (g * .56, g * .7), (g * .7, g * .82), (g * .6, g * .66)] if not paw else [(g * 1.6, g * 3.1), (g * 1.7, g * 2.9), (g * 1.35, g * 2.1), (g * .95, g * 1.35), (g * .82, g * 1.1), (g * .76, g * .82), (g * .84, g * .92), (g * .9, g * 1.)]
        if not front: R = [(max(a, h(hips * k)), b) for (a, b), k in zip(R, (.44, .42, .3, 0, 0, 0, 0, 0))]
        s.loft(P, R, C, FUR, 9, jitter=.02); fx, fz = P[-1][0], P[-1][2]
        # Below the knee the leg has the colour of the shanks.
        tone(s, al, lambda v, nn, c: c + (leg - C) * smooth(h(.56), h(.3), v[1]))
        if kind == 'hoof':
            for t in (-1, 1): s.lathe(fx + t * g * .36, 0, fz + g * .16, [(g * .5, 0), (g * .47, h(.02)), (g * .34, h(.055))], hoof, HIDE_, 8, sz=1.6)
        elif kind == 'solid': s.lathe(fx, 0, fz + g * .12, [(g * .95, 0), (g * .88, h(.02)), (g * .66, h(.06))], hoof, HIDE_, 10, sz=1.15)
        else:
            ell(s, fx, h(.034), fz + g * .5, g * 1.12, h(.036), g * 1.5, leg, FUR, 9, 5)
            for t in (-1, 0, 1): ell(s, fx + t * g * .62, h(.026), fz + g * (1.62 - .22 * abs(t)), g * .36, h(.027), g * .56, leg, FUR, 6, 4); s.dot(fx + t * g * .62, h(.02), fz + g * (2.1 - .22 * abs(t)), g * .13, hoof)
        tie(s, al, LEG, h(.74), ph)
    # Countershade: paler below, a shadow along the spine, soft mottling between.
    def shade(v, nn, c, leg_):
        y = v[1] / H; under = smooth(1 - fd * .72, 1 - cd * 1.02, y) * smooth(.45, -.35, nn[1]) * (1 if y > .4 else 0); spine = smooth(.62, 1., nn[1]) * smooth(.8, .97, y); k = 1 + .07 * sin(v[0] * 23 / H + v[2] * 9 / H) * sin(v[1] * 17 / H + v[2] * 14 / H)
        under *= not leg_; c = c * (1 - .85 * under) + belly * .85 * under; return (c * (1 - .68 * spine) + dark * .68 * spine) * k
    for i in range(t0, len(s.v)):
        if s.v[i][1] > .3 * H: s.c[i] = np.clip(shade(s.v[i], s.n[i], s.c[i], int(s.u[i][1]) == LEG), 0, 1)
    if tail:
        ta = len(s.v); tl, tr = tail[:2]; tc = hexcol(tail[2]) if len(tail) > 2 else C; lift = tail[3] if len(tail) > 3 else 0; y0 = h(croup * .9); z0 = -.495 * L; tl, tr = h(tl), h(tr)
        s.loft([(0, y0, z0 + tr), (0, y0 - tl * (.12 - lift), z0 - tl * (.14 + lift * .5)), (0, y0 - tl * (.52 - lift), z0 - tl * (.2 + lift)), (0, y0 - tl * (.86 - lift * .9), z0 - tl * (.18 + lift * 1.3)), (0, y0 - tl * (1. - lift), z0 - tl * (.16 + lift * 1.5))], [tr * .9, tr * .85, tr * (tail[4] if len(tail) > 4 else .8), tr * (tail[5] if len(tail) > 5 else .8), tr * .12], C, FUR, 7, fine=2, cols=[C, C, C, tc, tc]); tie(s, ta, TAIL, y0, 0)
    return s
def done(s, spare=()):
    """Tie what has no joint yet: whatever was made from the neck on goes with the head, the rest is the body."""
    A = s.at; nk = along([tuple(A['base'] - (A['poll'] - A['base']) * .1), tuple(A['poll'])]); lim = A['bow']
    for i in range(len(s.v)):
        if s.u[i][1]: continue
        if i in A['heads']: s.u[i] = (s.u[i][0], HEAD + .02 + .4 * lim * smooth(.06, .8, A['way'](s.v[i]))); s.u2[i] = tuple(A['base'][1:])
        else: s.u[i] = (s.u[i][0], BULK); s.u2[i] = (A['H'], 0)
    return s
def heads(s, a, b=None):
    """The points made from a to b belong to the head."""
    A = s.at; A.setdefault('heads', set()).update(range(a, len(s.v) if b is None else b)); A['way'] = along([tuple(A['base'] - (A['poll'] - A['base']) * .1), tuple(A['poll']), tuple(A['poll'] + (A['poll'] - A['base']) * 3)])
_quad = quad
def quad(s, *p, **k):
    # Seen from over their backs, beasts want heads and ears a little larger than life, and no long barrels.
    h = k.get('head', (.3, 42, .062, .072, 'hoof')); big = {'cat': 1.3, 'dog': 1.2}.get(h[4], 1.16); k['head'] = (h[0] * big, h[1], h[2] * big, h[3] * big, h[4]); e = k.get('ear', (.11, .5, 1.)); k['ear'] = (e[0] * (1.45 if h[4] == 'cat' else 1.2), *e[1:])
    _quad(s, *p, **k); A = s.at; r = A['L'] / A['H']; s.squash = min(1, (1 + (r - 1) * .42) / r) if r > 1 else 1; i = A['a']
    while i < len(s.v) and s.u[i][1] == 0: i += 1
    heads(s, A['a'], i); return s

# Horns, antlers and hair ------------------------------------------------------------------------
def horns(s, pts, r, col, t=.05, y=.72, x=.45, tip=.12, n=8, rings=0):
    """A pair along pts, given for the right side in heads' lengths from the root: out, up along the head, forward along it."""
    A = s.at; a = len(s.v); l = A['hl']; k = r * l
    for q in (-1, 1):
        o = np.array(A['at'](t, y, q * x)); p = [tuple(o + np.array((q * b[0], b[1], b[2])) * l) for b in pts]; m = len(p); s.loft(p, [k * (1 - (1 - tip) * (i / (m - 1)) ** 1.2) for i in range(m)], col, HIDE_ if rings else PLAIN, n, fine=3, cols=[mix(col, '3a2e22', .35 * (1 - i / (m - 1))) for i in range(m)])
    heads(s, a)
def rack(s, k, col='c2a67c', palm=0, tines=4):
    """Antlers of a stag: a beam that sweeps back and up, with tines to the front."""
    A = s.at; a = len(s.v); H = A['H']
    for q in (-1, 1):
        o = np.array(A['at'](.02, .8, q * .4)); B = [np.array(b, float) * k for b in ((0, 0, 0), (.1, .16, -.1), (.24, .4, -.2), (.33, .66, -.16), (.3, .92, .0))]; P = [tuple(o + b * (q, 1, 1)) for b in B]; r = .026 * k
        s.loft(P, [r * 1.15, r, r * .9, r * .75, r * .2], col, HIDE_, 7, fine=3, cols=[mix(col, '4a3826', .5), mix(col, '4a3826', .2), col, col, mix(col, 'fff4dc', .5)])
        for j in range(tines): u = [.12, .34, .62, .84][j]; i = int(u * 4); w = u * 4 - i; c = B[i] * (1 - w) + B[i + 1] * w; l = [.3, .22, .26, .24][j] * k; d = [np.array((.1, .25, .96)), np.array((.3, .4, .8)), np.array((.3, .75, .5)), np.array((-.35, .85, .1))][j]; e = [c, c + d * l * .55 + np.array((0, -.02, 0)) * k, c + d * l + np.array((0, .1 * l, 0))]; s.loft([tuple(o + b * (q, 1, 1)) for b in e], [r * .75, r * .55, r * .12], col, HIDE_, 6, fine=2, cols=[col, col, mix(col, 'fff4dc', .5)])
        if palm:
            c = [(.24, .4, -.2), (.42, .5, -.16), (.66, .7, -.1), (.86, .98, -.04), (.92, 1.22, .02)]; s.loft([tuple(o + np.array(b) * k * (q, 1, 1)) for b in c], [(r * 1., r * .9), (r * 2.6, r * .7), (r * 6.2 * palm, r * .55), (r * 5.6 * palm, r * .45), (r * 1.2, r * .2)], col, HIDE_, 9, fine=3, up=(q * -.5, .3, .9))
            for j in range(6): u = j / 5; b = np.array((.5 + .42 * u, .52 + .62 * u, .0 + .06 * u)); d = np.array((.3 + .2 * u, .4 + .6 * u, .9 - .7 * u)); s.loft([tuple(o + w * k * (q, 1, 1)) for w in (b, b + d * .13, b + d * .24 + np.array((0, .05, 0)))], [r * .9, r * .6, r * .1], col, HIDE_, 6, fine=2)
    heads(s, a)
def crest(s, col, tall=.06, fall=.12, side=0, back=0):
    """Hair along the top of the neck: bristles upright when side is 0, else a mane that falls to that side."""
    A = s.at; a = len(s.v); H = A['H']; n = 11; v = []; f = []; cc = []; b, p = A['base'], A['poll']; d = p - b; u = np.array((0, d[2], -d[1])) / np.hypot(d[1], d[2]); u = u if u[1] > 0 else -u; r0 = H * .17; col = hexcol(col)
    if back: d = d * (1 + back); b = b - (p - b) * back
    for i in range(n):
        t = i / (n - 1); c = b + d * t * 1.02 + u * (r0 * (1 - t) + A['hd'] * .8 * t); k = H * tall * (.7 + .3 * sin(pi * t)) * (1 + .3 * sin(i * 2.7))
        for j in range(4): h = j / 3; v.append(tuple(c + u * k * h * (1 if not side else (.5 - h)) + np.array((side * (.012 + fall * sin(h * 1.4)) * H * .8, -abs(side) * fall * H * h * (1 + .3 * sin(i * 2.1)), -.03 * H * h)))); cc.append(col * (.9 + .25 * h + .12 * sin(i * 2.3)))
    for i in range(n - 1):
        for j in range(3): f.append((i * 4 + j, i * 4 + j + 1, i * 4 + 5 + j, i * 4 + 4 + j))
    two_sided(s, v, f, col, FUR, np.array(cc), .03 * H * (1 if not side else .4)); heads(s, a)
def ruff(s, col, k=1., dark=None, n=16):
    """Thick hair round the neck and cheeks, in overlapping locks."""
    A = s.at; a = len(s.v); H = A['H']; b, p = A['base'], A['poll']; d = p - b; dn = d / np.linalg.norm(d); u = np.cross((1, 0, 0), dn); u = u if u[1] > 0 else -u; col = hexcol(col); dark = mix(col, '1a100a', .45) if dark is None else hexcol(dark)
    for row, (t, r, l) in enumerate(((.02, .21, .2), (.36, .2, .19), (.7, .175, .17), (.98, .135, .13))):
        for i in range(n):
            g = tau * (i + .5 * (row % 2)) / n; o = np.array((cos(g), 0, 0)) + u * sin(g); c = b + d * t + o * H * r * k * np.array((.86, 1, 1)) * .72; e = o * .75 - dn * .85; l2 = l * H * k * (1.05 + .25 * sin(i * 2.6 + row)) * (1.15 if sin(g) < 0 else 1)
            m = mix(col, dark, (.45 if row < 2 else .15) + .2 * sin(i * 1.7 + row * 2.2)); s.loft([tuple(c), tuple(c + o * l2 * .42 - dn * l2 * .1), tuple(c + e * l2 * .8), tuple(c + e * l2 + np.array((0, -.2 * l2, 0)))], [(H * .03 * k, H * .02), (H * .045 * k, H * .026), (H * .032 * k, H * .018), H * .003], m, FUR, 5, up=tuple(o))
    heads(s, a)
def coatline(s, x, y0, z0, z1, fall, col, rows=2, step=.12, n=13, out=.05):
    # Each row lies under the one above it.
    for row in range(rows):
        for q in (-1, 1): fringe(s, [(q * (x + .02 * row) * (1 - .35 * abs(2 * i / (n - 1) - 1) ** 3), y0 - row * step + .05 * sin(i * .9), z0 + (z1 - z0) * i / (n - 1)) for i in range(n)], fall, mix(col, '1a100a', .16 * row), out, seed=row * 2 + q)

def plain(s, H, graze=1.):
    """An animal of tools/body.py or tools/engines.py, put on the simple joints of a herd."""
    for i in range(len(s.v)):
        part = s.u[i][1]; b = s.bone.get(i); code = s.u[i][0]
        if b is None or part in (body.STEED, engines.BODY, 0): s.u[i] = (code, BULK); s.u2[i] = (H, 0); continue
        ph = s.u2[i][0]
        if part == body.NECK: k, w, r = HEAD, graze * smooth(0, 1., b[3]), (b[1], b[2])
        elif part == body.HOOF: k, w, r = LEG, 1, (b[5], pi * .5 * ph)
        elif part == engines.STEP: k, w, r = LEG, .55, (b[5], ph)
        elif part == body.TAILP: k, w, r = TAIL, 1, (b[1], 0)
        elif part == body.FLAG: k, w, r = TAIL, 1, (2.05, 0)
        else: k, w, r = HEAD, graze * (.16 + .1 * (b[3] if part == engines.TRUNK else 0)), (b[5], b[6])
        s.u[i] = (code, k + .02 + .4 * w); s.u2[i] = r
    s.bone = {}; del s.bone; del s.men; s.__dict__.pop('ride', None); return s

def herds():
    s = quad(beast("Deer"), 1.12, 1.3, '9a6238', 'e6d3b4', leg='7d5233', chest=.43, flank=.33, wide=.155, legs=.031, neck=(.46, 54, .125, .068), head=(.28, 38, .054, .062, 'hoof'), ear=(.15, 1., .75), tail=(.13, .032, 'efe6d6')); rack(s, .95); fringe(s, [(x, .78, .52) for x in (-.05, -.025, .0, .025, .05)], .1, '6d4428', .0); done(s)
    s = quad(beast("Hind"), 1.02, 1.18, 'a86f42', 'ead8ba', leg='8a5c3a', chest=.41, flank=.31, wide=.15, legs=.029, neck=(.44, 56, .11, .06), head=(.27, 38, .05, .058, 'hoof'), ear=(.16, 1., .75), tail=(.13, .032, 'efe6d6')); done(s)
    s = quad(beast("Reindeer"), 1.14, 1.5, '7a6552', 'cfc3ae', leg='4a3a2e', chest=.48, flank=.4, wide=.18, legs=.037, neck=(.36, 28, .15, .09), head=(.31, 34, .062, .07, 'hoof'), ear=(.1, 1., .4), tail=(.12, .04, 'efe9df'), muzzle='5a4a3e'); A = s.at
    def pale(v, n, c): k = smooth(.3, .62, v[2]) * smooth(1.35, 1.0, v[1]) * smooth(.55, .7, v[1]); return c * (1 - .8 * k) + hexcol('ddd3c2') * .8 * k
    tone(s, 0, pale); a = len(s.v); fringe(s, [(0.001 * i, A['base'][1] - .16 + .035 * i, A['base'][2] + .1 + .05 * i) for i in range(7)], .2, 'e4dccd', .0); heads(s, a); rack(s, .86, 'a88d68'); done(s)
    s = quad(beast("Gazelle"), .72, .86, 'c08a4e', 'f4ecdc', leg='c9975e', chest=.4, flank=.3, wide=.145, legs=.026, neck=(.46, 58, .1, .056), head=(.28, 40, .052, .062, 'hoof'), ear=(.2, .9, .9), tail=(.16, .022, '2a2018'), muzzle='4a3226')
    def band(v, n, c): y = v[1] / .72; k = smooth(.57, .6, y) * smooth(.69, .66, y) * smooth(.26, .22, v[2]) * smooth(-.36, -.3, v[2]) * smooth(.03, .06, abs(v[0])); return c * (1 - .88 * k) + hexcol('3a2418') * .88 * k
    tone(s, 0, lambda v, n, c: band(v, n, c)); horns(s, [(0, 0, 0), (.12, .5, -.22), (.26, 1.05, -.3), (.24, 1.45, -.05)], .085, '4a3f34', rings=1); done(s)
    for nm, c, m in (("Wild horses", 'b08a56', '2e2119'), ("Horse", '7d4a2f', '241a15')):
        s = beast(nm); body.horse(s, c, mane=m, tack=False)
        if nm == "Wild horses": tone(s, 0, lambda v, n, c: c * (1 - .5 * smooth(1.08, .82, v[1]) * smooth(.3, .5, v[1]) * (abs(v[0]) < .17)) + hexcol('e2cfa6') * .5 * smooth(1.08, .82, v[1]) * smooth(.3, .5, v[1]) * (abs(v[0]) < .17) if v[1] > .72 else c)
        plain(s, 1.5)
    s = quad(beast("Mouflon"), .86, 1.1, '7a4c30', 'e6dac6', leg='e0d3bd', dark='3a241a', chest=.46, flank=.36, wide=.165, legs=.036, neck=(.36, 50, .14, .08), head=(.31, 46, .062, .076, 'hoof'), ear=(.1, 1., .3), tail=(.1, .03), muzzle='e6dac6')
    def saddle(v, n, c): k = smooth(.2, .05, abs(v[2] + .05)) * smooth(.6, .75, v[1]) * .6; return c * (1 - k) + hexcol('cbb89a') * k
    tone(s, 0, saddle); horns(s, [(0, 0, 0), (.3, .28, -.42), (.66, .02, -.62), (.86, -.42, -.3), (.8, -.6, .16), (.72, -.42, .42)], .2, 'a48a62', rings=1, x=.35, n=9); a = len(s.v); fringe(s, [(0, .62 - .02 * i, .5 + .02 * i) for i in range(5)], .16, '3a241a', 0); done(s)
    s = quad(beast("Sheep"), .74, .98, 'e4dac6', 'd8ccb4', leg='4a4038', chest=.56, flank=.52, wide=.27, hips=.27, legs=.036, neck=(.2, 36, .2, .13), head=(.33, 46, .068, .08, 'hoof'), ear=(.15, 1.4, .0), tail=(.22, .06), muzzle='2c2420', face='3e342d', n=20, fine=3, back=1., croup=1.,
             bump=lambda z, a: .075 * abs(sin(a * 5 + z * 9)) * abs(sin(z * 27 + a * 2)) + .03 * sin(a * 9 + z * 40)); A = s.at
    tone(s, 0, lambda v, n, c: c * (.93 + .14 * sin(v[2] * 31 + v[0] * 26) * sin(v[1] * 34 + v[2] * 12)) if v[1] > .34 else c); a = len(s.v); ell(s, *A['at'](.02, .7), A['hw'] * .95, A['hd'] * .6, A['hl'] * .2, 'e4dac6', FUR, 9, 5); heads(s, a); done(s)
    s = quad(beast("Aurochs"), 1.72, 2.2, '3a261c', '5c4433', leg='2a1c15', chest=.5, flank=.4, wide=.2, legs=.041, neck=(.36, 14, .2, .125), head=(.36, 40, .076, .092, 'ox'), ear=(.12, 1.2, .1), tail=(.66, .024, '1c120e', 0, .6, 1.5), muzzle='c9b8a0', hump=.05)
    tone(s, 0, lambda v, n, c: c + (hexcol('8a6a48') - c) * .5 * smooth(1.45, 1.75, v[1]) * smooth(.5, 1., n[1])); horns(s, [(0, 0, 0), (.5, .1, .04), (.86, .3, .3), (.86, .62, .62), (.66, .86, .74)], .12, 'e2d6ba', t=.0, y=.75, x=.6); a = len(s.v); A = s.at; ell(s, *A['at'](.02, .85), A['hw'] * .7, A['hd'] * .3, A['hl'] * .12, '5a3a26', FUR, 8, 5); heads(s, a); done(s)
    s = quad(beast("Cow"), 1.36, 1.85, '8a4e36', 'e9dcc6', leg='c9a78c', chest=.52, flank=.44, wide=.215, hips=.215, legs=.039, neck=(.34, 22, .165, .105), head=(.36, 42, .072, .084, 'ox'), ear=(.15, 1.3, .05), tail=(.62, .022, 'e8dcc6', 0, .6, 1.7), muzzle='d9a898', face='eee4d2', n=24, fine=6)
    # White in splashes with ragged edges, never twice the same on both sides.
    splash = [(-.62, 1.1, .1, .33), (-.1, 1.32, -.12, .3), (.05, .8, .24, .26), (-.42, .9, -.26, .24), (.42, 1.2, .2, .27), (.55, .75, -.2, .25), (-.85, 1.0, .0, .2)]
    def pied(v, n, c):
        x, y, z = v; e = .09 * sin(z * 13 + y * 9) + .07 * sin(y * 17 - z * 7 + x * 11) + .05 * sin(z * 29 + x * 23); k = max(smooth(.05, -.02, math.dist((z, y, x), (p, q, r)) - g + e * .9) for p, q, r, g in splash) * (y > .42) * (z < .92); return c * (1 - k) + hexcol('eadfcd') * (.96 + .04 * sin(z * 20)) * k
    tone(s, 0, pied); horns(s, [(0, 0, 0), (.28, .04, .02), (.42, .22, .12)], .075, 'e6dcc2', t=.0, y=.75, x=.7); ell(s, 0, .62, -.42, .15, .13, .17, 'dba392', PLAIN, 10, 6); [ell(s, x, .5, z, .018, .045, .018, 'd08f80', PLAIN, 6, 4) for x in (-.06, .06) for z in (-.48, -.36)]; done(s)
    s = quad(beast("Bison"), 1.7, 2.15, '6e4c33', '4a3324', leg='2c1d15', chest=.54, flank=.34, wide=.2, hips=.165, legs=.036, back=.93, croup=.84, hump=.1, neck=(.24, -12, .24, .17), head=(.36, 56, .095, .115, 'ox'), ear=(.07, 1., .2), tail=(.4, .02, '1c120e', 0, .6, 1.8), muzzle='1c1310', face='2c1c14', low=.6); A = s.at
    # The woolly forequarters: a cape of dark hair over the hump, a bonnet and a beard.
    a = len(s.v); hull(s, [(.02, 1.62, 1.02, .2), (.16, 1.76, .84, .345), (.42, 1.89, .68, .4), (.66, 1.88, .62, .385), (.86, 1.74, .68, .33), (1.0, 1.55, .84, .22), (1.06, 1.4, 1.02, .1)], '35231a', 16, 2, bump=lambda z, g: .05 * abs(sin(g * 6 + z * 13)) * abs(sin(z * 11 + g))); tone(s, a, lambda v, n, c: c + (hexcol('6e4c33') - c) * .75 * smooth(.42, .04, v[2]))
    tone(s, 0, lambda v, n, c: c + (hexcol('35231a') - c) * smooth(.8, .95, v[2]) * (sum(c) > .45)); coatline(s, .36, .86, .2, .92, .3, '2c1c14', 2, .1, 9, .02); a = len(s.v); ell(s, *A['at'](.08, .55), A['hw'] * 1.02, A['hd'] * .7, A['hl'] * .26, '2a1a12', FUR, 10, 6)
    for r in range(2): fringe(s, [tuple(np.array(A['at'](.34 + .07 * i, -.62 + .12 * r, .24 * (r * 2 - 1)))) for i in range(6)], .28, '22150f', .02, seed=r)
    heads(s, a); horns(s, [(0, 0, 0), (.3, .04, 0), (.44, .24, .04), (.36, .42, .06)], .1, '2b2420', t=.08, y=.55, x=.85); done(s)
    s = quad(beast("Boar"), .9, 1.35, '463930', '5f5042', leg='2a211b', chest=.54, flank=.42, wide=.175, hips=.15, legs=.032, back=.98, croup=.88, neck=(.2, 0, .2, .15), head=(.52, 26, .115, .145, 'boar'), ear=(.13, .5, 1.), tail=(.28, .016, '1c140f', 0, .7, 1.8), muzzle='6a5048', hump=.05); crest(s, '1f1712', .06, back=1.2)
    a = len(s.v); A = s.at
    for q in (-1, 1): s.loft([A['at'](.7, -.5, q * .42), A['at'](.76, -.3, q * .72), A['at'](.74, .1, q * .74)], [A['hw'] * .12, A['hw'] * .1, A['hw'] * .02], 'efe6d0', PLAIN, 6, fine=2)
    heads(s, a); done(s)

def hunters():
    for nm, H, L, c, b, l, hx in (("Bear", 1.12, 1.8, '5a3a26', '4a3020', '3a251a', '8a6242'), ("Cave bear", 1.45, 2.25, '463022', '3a271b', '2c1d14', '6a4a32')):
        s = quad(beast(nm), H, L, c, b, leg=l, chest=.56, flank=.5, wide=.27, hips=.27, legs=.075, back=.97, croup=.95, neck=(.27, 12, .24, .18), head=(.36, 20, .125, .13, 'dog'), kind='paw', ear=(.09, .7, 1.), tail=(.08, .05), hoof='d6c7a6', hump=.08 if nm == "Bear" else .14, muzzle='241812', face=hx, thigh=1.2, low=1.2); crest(s, mix(c, 'c49a6a', .25), .05, back=1.); done(s)
    for nm, H, L, c, b, l, d in (("Wolves", .82, 1.08, '7a7266', 'd2c9b8', 'b3a68f', '3a352f'), ("Dire wolves", .98, 1.28, '4e463e', '94897a', '6a5c4c', '1f1b17')):
        s = quad(beast(nm), H, L, c, b, leg=l, dark=d, chest=.42, flank=.29, wide=.15, hips=.13, legs=.036, neck=(.32, 30, .15, .105), head=(.36, 14, .092, .098, 'dog'), kind='paw', ear=(.14, .25, 1.), tail=(.52, .05, d, .12, 1.35, 1.3), hoof='201a16', muzzle='1c1613', face=mix(c, 'd8cbb2', .3)); crest(s, d, .07, back=1.4); done(s)
    s = quad(beast("Fox"), .42, .7, 'c4682e', 'f1e8da', leg='2a1f1a', dark='8a4420', chest=.38, flank=.28, wide=.145, hips=.13, legs=.032, neck=(.34, 34, .13, .1), head=(.42, 14, .1, .1, 'dog'), kind='paw', ear=(.23, .3, 1.), tail=(.95, .075, 'f4ede0', .3, 1.9, 1.7), hoof='201a16', muzzle='f1e8da'); done(s)
    for nm, H, L, c, b, l in (("Lions", 1.12, 1.75, 'bd9254', 'e2cc9e', 'b98f55'), ("Lioness", 1.0, 1.58, 'c79f62', 'eadbb8', 'bd955a'), ("Cave lions", 1.22, 1.85, 'b7a07a', 'e2d6bc', 'a8936e')):
        s = quad(beast(nm), H, L, c, b, leg=l, chest=.44, flank=.32, wide=.165, hips=.155, legs=.05, back=.95, croup=.96, neck=(.3, 26, .15, .115), head=(.33, 16, .115, .122, 'cat'), kind='paw', ear=(.075, .7, .9), tail=(.78, .024, '3a2718', .1, .75, 1.7), hoof='e8dcc4', muzzle='dcc7a0')
        if nm == "Lions": ruff(s, '8a5a30', 1.05, '3a2316'); a = len(s.v); fringe(s, [(0, .66 - .006 * i, .12 + .06 * i) for i in range(8)], .1, '4a2e1c', 0)
        if nm == "Cave lions": ruff(s, 'a88f68', .72, '6a573c', 12)
        done(s)
    s = quad(beast("Tiger"), 1.08, 1.95, 'cc7a30', 'f6eddc', leg='d08a44', dark='a85a1e', chest=.44, flank=.34, wide=.165, hips=.155, legs=.052, back=.95, croup=.96, neck=(.28, 22, .155, .12), head=(.33, 16, .122, .125, 'cat'), kind='paw', ear=(.075, .7, .9), tail=(.8, .034, '2a1a10', .1, .9, .9), hoof='e8dcc4', muzzle='f2e8d6', n=26, fine=5)
    def stripes(v, n, c):
        x, y, z = v; w = z * 21 + 1.5 * sin(y * 7 + 2 * z) + .8 * sin(abs(x) * 16 + z * 5); k = smooth(.5, .86, sin(w)) * smooth(.1, .3, y) * (1 - .55 * smooth(.62, .52, y) * (y > .5)); return c * (1 - .93 * k) + hexcol('1c120c') * .93 * k
    tone(s, 0, stripes); done(s)
    s = quad(beast("Sabertooth"), 1.14, 1.68, 'a87a44', 'e4cfa4', leg='a2763f', dark='6a4a28', chest=.5, flank=.36, wide=.2, hips=.165, legs=.06, back=.93, croup=.85, neck=(.3, 26, .19, .14), head=(.34, 18, .108, .115, 'cat'), kind='paw', ear=(.075, .7, .9), tail=(.2, .035, '4a3323'), hoof='e8dcc4', muzzle='e4cfa4', n=22, fine=4, hump=.03)
    tone(s, 0, lambda v, n, c: c * (1 - .6 * smooth(.35, .62, sin(v[2] * 24 + 1.7 * sin(v[1] * 9)) * sin(v[1] * 27 + v[2] * 7 + abs(v[0]) * 9)) * smooth(.5, .7, v[1]))); a = len(s.v); A = s.at
    for q in (-1, 1): s.loft([A['at'](.84, -.5, q * .34), A['at'](.88, -1.2, q * .37), A['at'](.8, -2.1, q * .34)], [(A['hw'] * .1, A['hw'] * .17), (A['hw'] * .08, A['hw'] * .13), A['hw'] * .02], 'f3ead6', PLAIN, 7, fine=3)
    heads(s, a); done(s)
    s = beast("Crocodile"); c = hexcol('59603c'); d = mix(c, '1c1f12', .45)
    hull(s, [(-2.35, .2, .15, .02), (-2.0, .28, .08, .06), (-1.5, .34, .06, .11), (-1.0, .42, .07, .19), (-.6, .5, .08, .31), (0, .54, .07, .38), (.5, .5, .09, .3), (.8, .46, .13, .22), (.95, .48, .16, .21)], c, 18, 3, HIDE_); tone(s, 0, lambda v, n, q: q * (.85 + .25 * abs(sin(v[2] * 17)) * smooth(.2, .8, n[1])) if n[1] > -.2 else hexcol('b8ad84')); a = len(s.v)
    s.loft([(0, .32, .82), (0, .37, 1.02), (0, .33, 1.24), (0, .27, 1.5), (0, .26, 1.75), (0, .27, 1.88), (0, .26, 1.95)], [(.2, .13), (.2, .12), (.14, .085), (.095, .052), (.085, .045), (.09, .045), (.05, .02)], c, HIDE_, 13, fine=3); s.loft([(0, .24, .84), (0, .23, 1.2), (0, .2, 1.55), (0, .21, 1.88)], [(.18, .09), (.13, .05), (.08, .032), (.05, .016)], 'b8ad84', HIDE_, 9, fine=2)
    for q in (-1, 1):
        ell(s, q * .115, .485, 1.08, .045, .045, .07, d, HIDE_, 8, 5); ell(s, q * .14, .49, 1.1, .024, .028, .036, 'c9a83a', PLAIN, 7, 4); s.dot(q * .162, .49, 1.105, .013, '0a0805'); ell(s, q * .035, .3, 1.88, .022, .018, .026, d, HIDE_, 6, 4)
        for i in range(11): z = 1.16 + .07 * i; w = curve([(1.1, .165), (1.24, .13), (1.5, .09), (1.75, .083), (1.95, .05)], z); s.lathe(q * w * .96, .252 - .02 * (i % 2), z, [(.012, 0), (.001, -.042 if i % 2 else .036)], 'f0ead6', PLAIN, 5)
    tie(s, a, HEAD, .3, .82, .12); a = len(s.v)
    for i in range(30):
        z = -2.2 + i * .1
        for q in ((-.24, -.08, .08, .24) if z > -.75 else ((-.5, .5) if z > -1.5 else (0,))): h = curve([(-2.35, .2), (-2, .28), (-1.5, .34), (-1, .42), (-.6, .5), (0, .54), (.5, .5), (.95, .47)], z); w = curve([(-2.35, .02), (-1.5, .11), (-1, .19), (-.6, .31), (0, .38), (.95, .22)], z); y = h - .1 * abs(q) ** 2 * (h * .5 if abs(q) > .2 else 1) - (.025 if abs(q) > .2 else 0); s.loft([(q * w * 1.5, y - .02, z + .05), (q * w * 1.5, y + (.07 if z < -.7 else .035), z - .01), (q * w * 1.5, y - .02, z - .05)], [(.012, .01), (.012, .012), (.008, .006)], d, HIDE_, 4)
    for q in (-1, 1):
        for z, ph in ((.48, pi * .5), (-.6, 0)):
            a = len(s.v); s.loft([(q * .22, .3, z), (q * .42, .3, z - .05), (q * .56, .2, z - .06), (q * .56, .07, z + .02), (q * .58, .035, z + .12)], [.11, .1, .07, .052, .05], c, HIDE_, 8, fine=2)
            for t in (-1, 0, 1): s.loft([(q * .58, .03, z + .1), (q * .58 + t * .06, .02, z + .24)], [.03, .008], c, HIDE_, 5)
            tie(s, a, LEG, .3, ph + (pi if q > 0 else 0), .1)
    for i in range(len(s.v)):
        if s.u[i][1] == 0:
            z = s.v[i][2]; s.u[i] = (s.u[i][0], TAIL + .02 + .4 * smooth(-.7, -2.3, z) if z < -.7 else BULK); s.u2[i] = (.9, 0) if z < -.7 else (.2, 0)

def giants():
    """Elephants, and the great beasts of the ice age, gone before the first cities."""
    s = beast("Elephant"); engines.elephant(s, '7d766f'); plain(s, 2.7)
    s = beast("Elephantry"); engines.elephant(s, '7d766f', 'a8322a'); plain(s, 2.7); top = 2.72
    s.box(0, top, -.15, .95, .12, 1.15, '6a4a30', WOOD); [s.rod((x, top + .1, z), (x, top + .62, z), .035, '6a4a30', WOOD, n=5) for x in (-.44, .44) for z in (-.67, .37)]; [s.box(x, top + .32, -.15, .04, .2, 1.1, 'c9983c', WOOD) for x in (-.45, .45)]
    for x, z, c in ((-.2, .05, 'd9c39a'), (.2, -.4, 'c86a3a')): s.person(x, top + .12, z, 1.15, c)
    s.rod((.32, top + .3, -.35), (.42, top + 2.3, .05), .025, '6a4a30', WOOD); s.lathe(.42, top + 2.25, .05, [(.05, 0), (.001, .25)], 'c5ccd0', METAL, 6)
    # A mammoth: high domed head, sloping back, great curved tusks and a coat of hair to the knees.
    s = beast("Mammoth"); c = '5e3b26'; engines.elephant(s, c, tusk='efe5cc', pale='5e3b26')
    for i in range(len(s.v)):
        p, b = s.u[i][1], s.bone.get(i); v = s.v[i]
        if p == engines.EAR and b: r = np.array(b[4:7]) * 0 + np.array((b[0], b[1], b[2])); s.v[i] = r + (np.array(v) - r) * .42
        elif s.u[i][0] == PLAIN and p == engines.TRUNK and v[2] > 1.9 and abs(v[0]) > .1: s.v[i] = np.array((9, 9, 9.))
        elif p in (engines.BODY, 0): s.v[i] = np.array((v[0] * .96, v[1] - .34 * smooth(.5, -1.5, v[2]) * smooth(1.2, 2.4, v[1]) + .3 * math.exp(-((v[2] - .62) / .5) ** 2) * smooth(1.9, 2.6, v[1]), v[2]))
    keep = [f for f in s.f if max(s.v[i][0] for i in f) < 8]; used = sorted({i for f in keep for i in f}); at = {o: k for k, o in enumerate(used)}; s.f = [tuple(at[i] for i in f) for f in keep]
    for k in ('v', 'n', 'c', 'u', 'u2'): setattr(s, k, [getattr(s, k)[i] for i in used])
    s.bone = {at[i]: b for i, b in s.bone.items() if i in at}; plain(s, 2.9)
    s.u = [(FUR if u[0] == HIDE_ else u[0], u[1]) for u in s.u]; tone(s, 0, lambda v, n, q: q * (.8 + .2 * smooth(.2, 1.6, v[1])))
    def hd(a, w=.16): tie(s, a, HEAD, 2.2, 1.15, w)
    a = len(s.v); ell(s, 0, 2.84, 1.44, .34, .26, .36, mix(c, '2a180f', .3), FUR, 12, 8); hd(a); a = len(s.v)
    for q in (-1, 1): s.loft([(q * .2, 2.06, 1.88), (q * .34, 1.62, 2.12), (q * .56, 1.2, 2.5), (q * .66, 1.12, 2.98), (q * .5, 1.42, 3.4), (q * .22, 1.86, 3.5)], [.1, .1, .092, .078, .052, .008], 'efe5cc', PLAIN, 11, fine=4)
    hd(a); a = len(s.v)
    for r in range(3): [fringe(s, [(q * (.71 - .02 * r) * (1 - .3 * abs(2 * i / 14 - 1) ** 3), 1.92 - .27 * r + .05 * sin(i), -1.45 + 2.45 * i / 14) for i in range(15)], .62, mix(c, '24140c', .12 + .16 * r), .05, seed=r * 2 + q, m=4) for q in (-1, 1)]
    tie(s, a, BULK, 2.7); a = len(s.v); [fringe(s, [(q * .36, 2.5 - .06 * i, 1.3 + .1 * i) for i in range(6)], .5, mix(c, '24140c', .25), .05, seed=q) for q in (-1, 1)]; fringe(s, [(x, 2.78, 1.86) for x in (-.24, -.12, 0, .12, .24)], .34, mix(c, '24140c', .2), 0, seed=4); hd(a)
    s = quad(beast("Woolly rhino"), 1.82, 2.9, '5f4330', '3e2b1f', leg='3a281d', chest=.6, flank=.52, wide=.29, hips=.27, legs=.072, back=.93, croup=.92, hump=.14, neck=(.24, -10, .25, .2), head=(.5, 34, .1, .13, 'ox'), ear=(.13, .5, 1.), tail=(.36, .025, '1c120e', 0, .7, 1.6), kind='paw', hoof='2a211b', muzzle='3a2c24', low=.7); A = s.at; a = len(s.v)
    for t, k, l in ((.86, .3, 2.2), (.5, .24, 1.1)): o = np.array(A['at'](t, .1)); u, e, hd_ = A['up'], A['e'], A['hd']; s.loft([tuple(o), tuple(o + u * hd_ * l * .4 + e * hd_ * .16), tuple(o + u * hd_ * l * .8 + e * hd_ * .1), tuple(o + u * hd_ * l * 1.15 - e * hd_ * .28)], [(k * .5 * hd_, k * 1.2 * hd_), (k * .38 * hd_, k * .9 * hd_), (k * .22 * hd_, k * .5 * hd_), .01], '3c322b', HIDE_, 9, fine=3)
    heads(s, a); coatline(s, .53, 1.42, -1.2, 1.12, .5, '4a3323', 3, .24, 21, .04); done(s)
    s = quad(beast("Giant elk"), 1.95, 2.25, '7a5638', 'cdb892', leg='6a4a32', chest=.45, flank=.35, wide=.155, legs=.033, neck=(.42, 50, .13, .078), head=(.27, 38, .052, .062, 'hoof'), ear=(.12, 1., .6), tail=(.1, .025, 'cdb892'), hump=.08); rack(s, 1.35, 'bfa57c', palm=1.25, tines=1); a = len(s.v); A = s.at; fringe(s, [(.001 * i, A['base'][1] - .16 + .09 * i, A['base'][2] + .16 + .09 * i) for i in range(6)], .26, '4e3422', 0); heads(s, a); done(s)
    s = quad(beast("Giant sloth"), 1.8, 2.5, '86694a', '6a5038', leg='5a432e', chest=.62, flank=.6, wide=.3, hips=.36, legs=.1, back=1.02, croup=1.0, neck=(.32, 28, .2, .14), head=(.3, 22, .085, .1, 'boar'), ear=(.05, 1., .5), tail=(.7, .1, '6a5038', .1, .8, .5), kind='paw', hoof='e0d2b0', muzzle='4a382a', thigh=1.5); coatline(s, .5, 1.62, -1.1, .95, .44, '7a5e42', 4, .23, 21, .06); a = len(s.v); A = s.at
    for q in (-1, 1): fringe(s, [tuple(A['base'] + (A['poll'] - A['base']) * i / 5 + np.array((q * .3 * (1 - i * .09), .05, 0))) for i in range(6)], .34, '7a5e42', .04, seed=q)
    heads(s, a); done(s)
    for q in (-1, 1):
        for z in (A['zf'] + .16, A['zh'] + .1):
            a = len(s.v)
            for t in (-1, 0, 1): s.loft([(q * .3 + t * .07, .1, z + .12), (q * .3 + t * .08, .1, z + .3), (q * .3 + t * .08, .01, z + .42)], [.035, .028, .004], 'e0d2b0', PLAIN, 5, fine=2)
            tie(s, a, LEG, 1.8 * .74, (0 if q > 0 else pi) + (pi * .5 if z > 0 else 0))

def ready(shapes, rays=10):
    """Shrink a herd to the map and shade it."""
    # One metre is 1/150 of a tile's width: larger than life beside a mountain, but in step with houses and trees.
    K = 1 / 92
    for s in shapes:
        q = getattr(s, 'squash', 1)
        s.v = [np.array(p) * (K, K, K * q) for p in s.v]; s.u2 = [(a * K, b if int(u[1]) in (LEG, TAIL) else b * K * q) for (a, b), u in zip(s.u2, s.u)]
    raw = [np.array(s.c) for s in shapes]; bake(shapes, rays, reach=.13, deep=.42)
    # Where one part grows out of another no dark ring is left.
    for s, r in zip(shapes, raw): s.c = [np.maximum(c, q * .66) for c, q in zip(s.c, r)]

if __name__ == "__main__":
    herds(); hunters(); giants(); ready(S); print({s.name: s.tris() for s in S}); write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/beasts.glb"), S)
