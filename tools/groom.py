"""Hair, combed rather than borrowed: ribbons of strands rooted along a hairline and led over the skull by a flow field.

Each style names a parting, a direction of combing, a length and a volume. Ribbons follow the bare skull a few
millimetres off it, fall free below the ear, and slide over whatever the shoulders wear. art/court/tex/strands.png
holds eight bundles of strands side by side, the last of them solid for the layer beneath.
"""
import colorsys, os, random
from math import *
import numpy as np
from mathutils import Vector, Quaternion
from mathutils.bvhtree import BVHTree

def lin(h): return tuple(h) if not isinstance(h, str) else tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))

BUNDLES = 8
STYLE = {  # part (x of the parting, None = none), comb (across, back, down) on top, length, volume, wave, count, width
    'side':   dict(part=.026, comb=(1., .55, -.1), length=.085, vol=.011, wave=.10, n=950, w=.013),
    'back':   dict(part=None, comb=(.12, 1., .0), length=.115, vol=.012, wave=.10, n=950, w=.013),
    'thin':   dict(part=None, comb=(.25, 1., -.1), length=.085, vol=.007, wave=.10, n=800, w=.012, recede=.016),
    'mid':    dict(part=None, comb=(.3, 1., -.05), length=.23, vol=.013, wave=.22, n=900, w=.015),
    'long':   dict(part=0., comb=(1., .55, -.3), length=.46, vol=.012, wave=.24, n=900, w=.017),
    'loose':  dict(part=.018, comb=(1., .8, -.2), length=.50, vol=.016, wave=.42, n=1000, w=.018),
    'bob':    dict(part=0., comb=(1., .35, -.3), length=.21, vol=.014, wave=.10, n=900, w=.016),
    'bangs':  dict(part=0., comb=(1., .0, -.3), length=.21, vol=.013, wave=.03, n=1000, w=.016, bangs=1),
    'bun':    dict(part=None, to=(0, .088, .055), length=.20, vol=.006, wave=.06, n=900, w=.013),
    'nape':   dict(part=0., to=(0, .088, -.055), length=.20, vol=.007, wave=.06, n=900, w=.013),
    'crop':   dict(part=None, whorl=1, length=.021, vol=.003, wave=.12, n=1300, w=.010),
}
OLD = dict(short02='side', short03='back', short04='thin', bob01='mid', bob02='bob', long01='long', culturalibre_hair_02='loose', toigo_curled_under_bob='bob', toigo_blunt_bob_with_bangs='bangs',
           elvs_double_mh_braid='nape', elvs_reverse_french_braid_bun='nape', rehmanpolanski_hair_bun_brown='bun')

def dye(c, k=0.):
    """Hair as it grows: no pure yellow, no scarlet, and white that still holds its strands."""
    h, s, v = colorsys.rgb_to_hsv(*lin(c)[:3]); red = h < .055 or h > .95
    s = min(s, 0.64 if red else .62 - .22 * max(0, v - .45)); v = min(v, .80 if s < .2 else .66); v = max(v, .06)
    if red and v > .3: h = .045 if h > .5 else max(h, .038)
    return colorsys.hsv_to_rgb(h, s, v)

def strands(path):
    """Draws the bundles: each strand its own width, wander, length and light."""
    from PIL import Image
    W, H = 1024, 512; cw = W // BUNDLES; r = random.Random(3); A = np.zeros((H, W)); L = np.zeros((H, W)); y = (np.arange(H) + .5) / H
    for b in range(BUNDLES):
        solid = b == BUNDLES - 1; x = np.arange(cw)[None, :] + .5
        a = np.zeros((H, cw)); l = np.full((H, cw), .5)
        for i in range(120 if solid else 40):
            u = r.random(); e = abs(u * 2 - 1); x0 = cw * (.5 + (u - .5) * (1 if solid else .84)); amp = r.uniform(.4, 2.2); ph = r.uniform(0, 6.3); fq = r.uniform(2, 6)
            end = 1.1 if solid else 1 - .45 * e * r.random() - .42 * r.random() ** 1.5; start = -.1 if solid else .15 * r.random() * (1 + e); wd = r.uniform(.45, 1.35) * (1.6 if solid else 1); lum = r.choice((.42, .55, .66, .8, 1.)) * r.uniform(.9, 1.1)
            lean = (0 if solid else (.5 - u) * cw * .34 * r.random()); cx = x0 + amp * np.sin(y * fq + ph) + lean * y ** 2; t = np.clip((y - start) / max(1e-6, end - start), 0, 1); w = wd * (1 - .8 * t ** 2) * ((y > start) & (y < end)); d = np.abs(x - cx[:, None]); k = np.clip(w[:, None] + .5 - d, 0, 1); hi = k > .02
            l = np.where(hi, l * (1 - k) + lum * k * (1 - .25 * np.clip(d / np.maximum(w[:, None], .1), 0, 1)), l); a = np.maximum(a, k)
        if solid: a[:] = 1
        A[:, b * cw:(b + 1) * cw] = a; L[:, b * cw:(b + 1) * cw] = l
    Image.fromarray((np.dstack([L, L, L, A]).clip(0, 1) * 255).astype('u1'), 'RGBA').save(path, optimize=True)

class Groom:
    """Mixed into Tailor."""
    dye = staticmethod(dye)
    def scalp(s, recede=0.):
        """How far inside the hairline a point lies, in metres. Measured by its angle round the head."""
        e = s.h.joint('eye.L'); c = s.top.y; m = s.h.sex == 'm'
        A = [0, 18, 34, 48, 62, 74, 84, 96, 110, 128, 150, 180]
        Z = [.060, .061, .068 if m else .058, .056 if m else .047, .034, .004 if m else .012, .018, .030, .004, -.045, -.066, -.070]
        def depth(p):
            a = degrees(atan2(abs(p.x), -(p.y - c))); z = np.interp(a, A, Z) + recede * max(0, cos(radians(a * 1.1))) * (1 + .9 * exp(-((a - 34) / 14) ** 2))
            z += .0022 * sin(p.x * 210 + 1.3) + .0016 * sin(p.x * 90 + p.y * 130)
            return p.z - e.z - z
        return depth
    def groom(s, style, col, length=None, recede=None, seed=5, **more):
        """Lay a head of hair. Returns nothing; the ribbons join the parts under one name."""
        q = dict(STYLE[style]); q.update(more); q['length'] = length or q['length']; rec = q.get('recede', 0.) if recede is None else recede; r = random.Random(seed); c = s.top.y; e = s.h.joint('eye.L'); z0 = s.brow; hc = Vector((0, c + .012, e.z + .02)); deep = s.scalp(rec); base = dye(col)
        head = [f for f in s.F if all(s.main[i] in ('head', 'neck') or s.main[i].startswith('brow') for i in f)]
        if 'skullbvh' not in s.__dict__:
            keep = [f for f in head if not all(abs(s.V[i][0]) > .071 and s.V[i][2] < e.z + .034 and c - .03 < s.V[i][1] < c + .05 for i in f)]; s.skullbvh = BVHTree.FromPolygons([Vector(v) for v in s.V], [tuple(map(int, f)) for f in keep])
        bvh = s.skullbvh; F = [f for f in head if any(deep(Vector(s.V[i])) > -.004 for i in f)]
        # Skin beneath takes the colour, feathered at the line.
        s.__dict__.setdefault('roots', []).append((deep, base, .62 if style == 'crop' else .92))
        # A solid layer lies just off the skull, well inside the line.
        inner = {}; V = []; FF = []; U = []; N = s.N
        for f in head:
            if not all(deep(Vector(s.V[i])) > .005 for i in f): continue
            if any(abs(s.V[i][0]) > .076 and s.V[i][2] < e.z + .03 for i in f): continue
            g = []
            for i in f:
                if i not in inner: inner[i] = len(V); p = Vector(s.V[i]); V.append(p + Vector(N[i]).normalized() * min(.0022 if style == 'crop' else .0035, .15 * deep(p)))
                g.append(inner[i])
            FF.append(tuple(g)); U.append(tuple(g))
        uv = [((BUNDLES - .92) / BUNDLES + .84 / BUNDLES * (.5 + .5 * sin(p.x * 26 + p.y * 9)), .5 + .5 * sin(p.z * 17 + p.y * 13)) for p in V]; under = .46 + .4 * max(0., min(1., (max(base) - .25) / .4)); C = [tuple(x * under for x in base)] * len(V); W = [{'head': 1.}] * len(V)
        ar = np.array([np.linalg.norm(np.cross(s.V[f[1]] - s.V[f[0]], s.V[f[2]] - s.V[f[0]])) for f in F]); cs = np.cumsum(ar / ar.sum()); done = 0; tries = 0; part = q['part']; to = q.get('to'); goal = Vector((to[0], c + to[1], z0 + to[2])) if to else None; whorl = Vector((.008, c + .035, s.top.z + .02))
        neckz = s.h.joint('neck01').z; chest = lambda p: (lambda k: {'head': 1 - k, 'chest': k} if 0 < k < 1 else {'head': 1.} if k <= 0 else {'chest': 1.})(max(0, min(.9, (neckz + .055 - p.z) / .11)) if p.z < neckz + .055 else 0)
        cards = []
        many = int(q['n'] * s.__dict__.get('dense', .78)); broad = (q['n'] / many) ** .4
        while done < many and tries < many * 9:
            tries += 1; f = F[min(len(F) - 1, int(np.searchsorted(cs, r.random())))]; w = [r.random() + .02 for _ in f]; t = sum(w); p = Vector(sum(s.V[i] * x for i, x in zip(f, w)) / t); k = deep(p)
            if k < 0 or r.random() > .55 + k / .010: continue
            if part is not None and abs(p.x - part) < .003 and p.y < c + .05 and not q.get('bangs'): continue
            hit = bvh.find_nearest(p); n = hit[1] if hit[0] else (p - hc).normalized(); n = n if n.dot(p - hc) > 0 else -n
            if k < .006 and q['length'] > .05 and r.random() < .5: L = q['length'] * r.uniform(.3, .7)
            else: L = q['length'] * r.uniform(.72, 1.06)
            if q.get('bangs') and p.y < c - .035 and abs(p.x) < .062: L = max(.035, 1.05 * ((p.z - e.z - .020) + (p.y - c + .093)) * r.uniform(.92, 1.04))
            done += 1; edge = min(1, k / .02); cards.append((p, n, k, edge, L))
        for idx, (p, n, k, edge, L) in enumerate(cards):
            clump = sin(p.x * 61 + 2) + sin(p.y * 47 + p.z * 53); ph = clump * 2.1 + r.uniform(-.5, .5); lay = r.random(); seg = max(5 if q.get('bangs') else 3, min(11, int(L / .021) + 1)); h = L / seg; pos = p + n * .0008; d = None; P = []; D = []; S = []; side0 = 1 if part is None and p.x > 0 else -1 if part is None else (1 if p.x > part else -1); free = False
            for j in range(seg + 1):
                t = j / seg; near = bvh.find_nearest(pos, .06); on = near[0] is not None
                if on: nn = near[1]; nn = nn if nn.dot(near[0] - hc) > 0 else -nn
                else: nn = Vector((pos.x, pos.y - c, 0)).normalized()
                up = max(0, nn.z)
                if goal: g = goal - pos if pos.y > c + .01 else Vector((pos.x * .25, 1., .9 * max(0., nn.y * -1.) + .12))
                elif q.get('whorl'): g = pos - whorl; g = Vector((g.x * .8, g.y * 1.1, g.z * .7 - .02))
                elif q.get('bangs') and p.y < c - .035 and abs(p.x) < .062: g = Vector((p.x * 2., -1.2, -.25)) if nn.z > .55 else Vector((p.x * .6, 0, -1))
                else:
                    a, b, z = q['comb']; top = min(1, max(0, (nn.z - .25) / .45)); back = max(0, nn.y); lead = max(top, min(1, max(0, -nn.y - .15) * 2.2)); g = Vector((side0 * a, b, z)) * lead + Vector((0, (.75 if q['length'] < .15 else .45) * (1 - back), -1.)) * (1 - lead)
                g = g + Vector((r.uniform(-1, 1), r.uniform(-1, 1), r.uniform(-.6, .6))) * (.35 if style == 'crop' else .10) * (g.length or 1)
                if d is not None and not free and not goal and L > .15 and (not on or nn.z < .1 and pos.z < e.z + (.0 if q['length'] > .3 else -.012)): free = True
                if q.get('bangs') and pos.y < c - .035 and abs(pos.x) < .066 and pos.z < e.z + .024 + .006 * lay and j > 1: break
                if goal and (pos - goal).length < .022 and j > 1: break
                if d is None and free: d = nn
                if free:
                    d = (d * .45 + Vector((0, 0, -1)) * .7 + Vector((pos.x, (pos.y - c) * .5, 0)) * (.7 if q['length'] < .3 else .15)).normalized()
                    if q['length'] < .3 and style == 'bob' and t > .7: d = (d + Vector((-pos.x * 6, -(pos.y - c) * 4, 0))).normalized()
                else:
                    g = g - nn * g.dot(nn); g = g.normalized() if g.length > 1e-5 else (d or Vector((0, 0, -1))); d = g if d is None else (d * .45 + g * .55).normalized()
                face_ = nn if not free else Vector((pos.x, pos.y - c - .01, 0)).normalized(); sd = d.cross(face_); sd = sd.normalized() if sd.length > 1e-4 else Vector((1, 0, 0)); P.append(pos.copy()); D.append(d.copy()); S.append((sd, face_))
                wv = q['wave'] * cos(t * L * 62 + ph) * (.25 + t); pos = pos + (d + sd * wv).normalized() * h
                # No lock crosses the face or hangs down the middle of the throat.
                if j > 0 and not q.get('bangs') and pos.y < c - .03 and (abs(pos.x) < .062 and pos.z < e.z - .02 or abs(pos.x) < .055 and pos.z < z0 + .006): break
                if j > 0 and abs(pos.x) < .05 and pos.z < e.z - .09 and pos.y < s.h.joint('neck01').y + .012: break
                if goal and pos.z < goal.z - .03: break
                if free:
                    for tr in s.trees:
                        m = tr.find_nearest(pos, .05)
                        if m[0] is None: continue
                        o = m[1] if m[1].dot(Vector((pos.x, pos.y - .0, .02))) > 0 else -m[1]; gap = (pos - m[0]).dot(o); want = .005 + .009 * lay
                        if gap < want: pos = pos + o * (want - gap)
                    if e.z - .14 < pos.z < e.z - .06 and pos.y < .0 and abs(pos.x) < .068: pos.x = (.068 + .006 * lay) * (1 if pos.x > 0 else -1)
                    # Keep the face and the front of the throat clear.
                    if pos.y < c - .035 and abs(pos.x) < .078 and pos.z > neckz - .02: pos.x = .078 * (1 if pos.x > 0 else -1)
                else:
                    m = bvh.find_nearest(pos, .08)
                    if m[0] is not None:
                        o = m[1] if m[1].dot(m[0] - hc) > 0 else -m[1]; t2 = (j + 1) / seg; lift = .0012 + q['vol'] * (.15 + .85 * lay) * (sin(pi * min(1, t2 * 1.1 + .1)) ** .7 if q['length'] < .15 else min(1, t2 * 3.2)) * (.35 + .65 * edge) * (.55 + .45 * max(0, o.z) + (.25 if part is None and o.y < -.3 else 0)); pos = m[0] + o * lift
            if len(P) < 3: continue
            b = r.randrange(BUNDLES - 1); u0 = (b + .04) / BUNDLES; u1 = (b + .96) / BUNDLES; u0, u1 = (u0, u1) if r.random() < .5 else (u1, u0); wd = q['w'] * broad * r.uniform(.7, 1.15) * (.6 + .4 * edge); tone = r.uniform(.90, 1.08) * (1 + .05 * clump); v0 = len(V); roll = r.uniform(-.28, .28); m = len(P) - 1; warm = r.uniform(-.03, .03)
            for j, (a, dd, (sd, fc)) in enumerate(zip(P, D, S)):
                t = j / m; sd = (sd + fc * roll).normalized(); ww = wd * (.55 + .45 * min(1, t * 4)) * (1 - .35 * max(0, t - .6) / .4) / 2; cc = tuple(min(1, max(.004, x * tone * (.70 + .36 * t))) for x in (base[0] * (1 + warm), base[1], base[2] * (1 - warm)))
                for sg, u in ((-1, u0), (1, u1)): V.append(a + sd * ww * sg); uv.append((u, .985 - .97 * t)); C.append(cc); W.append(chest(a))
            for j in range(m): FF.append((v0 + 2 * j, v0 + 2 * j + 1, v0 + 2 * j + 3, v0 + 2 * j + 2)); U.append(FF[-1])
        s.parts.append((V, FF, C, 'Hair|strands', W, uv, U))
    def lay_locks(s, roots, col, length, wide, fall, curl, bone='head', W=None):
        """Loose locks from chosen roots: ribbons of strands instead of blades."""
        r = s.r; V = []; F = []; C = []; X = []; uv = []; roots = list(roots); c = s.top.y; neckz = s.h.joint('neck01').z; most = int(900 * s.__dict__.get('dense', .78))
        if len(roots) > most: wide *= (len(roots) / most) ** .5; roots = r.sample(roots, most)
        wide = max(wide * 2.1, .011)
        for p, d in roots:
            p = Vector(p); d = Vector(d).normalized(); L = (length(p) if callable(length) else length) * r.uniform(.78, 1.1); seg = max(3, min(10, int(L / .024) + 1)); h = L / seg; ph = p.x * 90 + p.z * 60 + r.uniform(-.6, .6); b = r.randrange(BUNDLES - 1); u = ((b + .04) / BUNDLES, (b + .96) / BUNDLES); cc = dye(col(p) if callable(col) else col); tone = r.uniform(.84, 1.14); v0 = len(V); lay = r.random()
            for j in range(seg + 1):
                t = j / seg; o = Vector((p.x, p.y - c, .25 * max(0, p.z - s.brow))); o = o.normalized() if o.length > 1e-5 else Vector((0, -1, 0)); sd = d.cross(o); sd = sd.normalized() if sd.length > 1e-4 else Vector((1, 0, 0)); ww = wide * (.6 + .4 * min(1, t * 4)) * (1 - .4 * max(0, t - .6) / .4) / 2; ct = tuple(min(1, x * tone * (.72 + .34 * t)) for x in cc); w = W(p) if W else {bone: 1.}
                if bone == 'head' and not W and p.z < neckz + .055: k = max(0, min(.9, (neckz + .055 - p.z) / .11)); w = {'head': 1 - k, 'chest': k}
                for sg, uu in ((-1, u[0]), (1, u[1])): V.append(p + sd * ww * sg); uv.append((uu, .985 - .97 * t)); C.append(ct); X.append(w)
                d = (d + Vector((0, 0, -fall / seg)) + sd * curl * .55 * cos(t * L * 70 + ph)).normalized(); p = p + d * h
                for tr in s.trees:
                    m = tr.find_nearest(p, .04)
                    if m[0] is None: continue
                    n = m[1] if m[1].dot(o) > 0 else -m[1]; gap = (p - m[0]).dot(n); want = .003 + .007 * lay
                    if gap < want: p = p + n * (want - gap)
            for j in range(seg): F.append((v0 + 2 * j, v0 + 2 * j + 1, v0 + 2 * j + 3, v0 + 2 * j + 2))
        s.parts.append((V, F, C, 'Hair|strands', X, uv, F))
    def ring_locks(s, sel, col, n, L, wide=.011):
        """Curls: each a ribbon wound on itself, lying against the head at its own slant."""
        n = int(min(n, 760) * s.__dict__.get('dense', .78)); wide *= 1.25; r = s.r; V = []; F = []; C = []; X = []; uv = []; c = s.top.y; col = col if callable(col) else (lambda p, k=col: k)
        for p, n0 in s.scatter(sel, n):
            n0 = n0.normalized(); g = Vector((r.uniform(-.8, .8), r.uniform(-.5, .5), -1)); g = (g - n0 * g.dot(n0)).normalized(); sd = g.cross(n0).normalized(); turns = r.uniform(.9, 1.5); R = L * r.uniform(.17, .27); cc = dye(col(p)); tone = r.uniform(.88, 1.1); v0 = len(V); b = r.randrange(BUNDLES - 1); u = ((b + .04) / BUNDLES, (b + .96) / BUNDLES); a0 = r.uniform(-.6, .4); hub = p + n0 * (R * .72 + r.random() * .005); seg = 8; ww = wide * r.uniform(.75, 1.2) / 2; q = r.choice((-1, 1))
            for j in range(seg + 1):
                t = j / seg; a = a0 + tau * turns * t; rr = R * (1 - .45 * t); at = hub + (-g * cos(a) + n0 * sin(a)) * rr + sd * q * t * .008
                for sg, uu in ((-1, u[0]), (1, u[1])): V.append(at + sd * ww * sg * (1 - .35 * t)); uv.append((uu, .985 - .97 * t)); C.append(tuple(min(1, x * tone * (.62 + .46 * max(0, sin(a)))) for x in cc)); X.append({'head': 1.} if p.z > s.h.joint('neck01').z + .04 else {'neck': 1.})
            for j in range(seg): F.append((v0 + 2 * j, v0 + 2 * j + 1, v0 + 2 * j + 3, v0 + 2 * j + 2))
        if V: s.parts.append((V, F, C, 'Hair|strands', X, uv, F))
    def trim(s):
        """Keep what is worn on the head in proportion: past the skull, height and breadth both count for less."""
        e = s.h.joint('eye.L'); hi = e.z + .138; out = .115; up = s.__dict__.get('crest', .54); c = s.top.y + .008; done = set()
        for v, f, col, mat, w, uv, fuv in s.parts:
            if mat.split('|')[0] in ('Hair', 'Skin', 'Lash', 'Eye', 'Teeth', 'hair') or id(v) in done: continue
            done.add(id(v))
            for i, p in enumerate(v):
                x = w[i]
                if not x or x.get('head', 0) < .5 or p.z < e.z + .012: continue
                q = Vector(p); r = hypot(q.x, q.y - c); lift = min(1, (p.z - e.z - .012) / .03)
                if r > out: k = 1 - lift * (1 - (out + (r - out) * .6) / r); q.x *= k; q.y = c + (q.y - c) * k
                if q.z > hi: q.z = hi + (q.z - hi) * up
                v[i] = q
    def press(s):
        """Hair lies flat under whatever is worn on it."""
        s.trim()
        VV = []; FF = []
        for v, f, c, mat, w, uv, fuv in s.parts:
            if mat.split('|')[0] in ('Hair', 'Skin', 'Lash', 'Eye', 'Teeth', 'hair', 'hairball', 'fur'): continue
            b = len(VV); VV += v; ok = [bool(x) and max(x, key=x.get) == 'head' and p.z > s.brow - .10 for x, p in zip(w, v)]; FF += [tuple(b + i for i in q) for q in f if all(ok[i] for i in q)]
        if not FF or 'skullbvh' not in s.__dict__: return
        t = BVHTree.FromPolygons(VV, FF); hub = Vector((0, s.top.y + .012, s.h.joint('eye.L').z + .02))
        for v, f, c, mat, w, uv, fuv in s.parts:
            if mat != 'Hair|strands': continue
            for i, p in enumerate(v):
                if p.z < s.brow - .09: continue
                d = p - hub; L = d.length; d = d / L; skin = s.skullbvh.ray_cast(hub, d, .3)
                if not skin[0]: continue
                a = (skin[0] - hub).length; hit = t.ray_cast(hub + d * (a - .004), d, .06)
                if hit[0]:
                    lid = (hit[0] - hub).length
                    if lid < L + .004 and lid - a < .035: v[i] = hub + d * min(L, max(a + .0006, lid - .0045))
