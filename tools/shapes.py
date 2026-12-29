"""Small modelling kit shared by the world-model tools. Builds coloured meshes in Python and writes GLB directly.

Every vertex carries a surface code in UV.x that art/works.gdshader turns into masonry, tiles, windows, fur and so on.
UV.y picks a motion (sails, legs, heads); UV2 holds that motion's pivot height and phase.
Y is up, +Z is forward, and one unit is the width of a map tile.
"""
import json, struct, math, random
import numpy as np
from math import sin, cos, pi, tau
PLAIN, STONE, TILE, WOOD, FACADE, GLASS, METAL, LEAF, WATER, GLOW, CROP, FUR, THATCH, ROCK, EARTH, PLASTER = range(16)
SPRAY, BARK = 21, 22
# Cells of art/foliage.png, drawn by tools/foliage.py.
BROAD, BOUGH, STRANDS, FROND, GRASS, FINE, LANCE, PALM, FAN = range(9)
TURN, LEG, HEAD, TAIL, BOB = 1, 2, 3, 4, 5

def hexcol(c):
    if isinstance(c, str): c = [int(c[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return np.array(c, float)
def linear(c): return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
def mix(a, b, f): return hexcol(a) * (1 - f) + hexcol(b) * f

class Shape:
    carry = False
    def __init__(s, name, seed=1):
        s.name = name; s.v = []; s.n = []; s.c = []; s.u = []; s.u2 = []; s.f = []
        s.rng = random.Random(seed); s.stack = [np.eye(4)]; s.motion = (0, 0, 0); s.ao = True
    # Transforms
    def push(s, x=0, y=0, z=0, yaw=0, k=1, pitch=0, roll=0):
        cy, sy = cos(yaw), sin(yaw); cp, sp = cos(pitch), sin(pitch); cr, sr = cos(roll), sin(roll)
        m = np.eye(4)
        r = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]]) @ np.array([[cr, -sr, 0], [sr, cr, 0], [0, 0, 1]])
        m[:3, :3] = r * k; m[:3, 3] = (x, y, z)
        s.stack.append(s.stack[-1] @ m); return s
    def __enter__(s): return s
    def __exit__(s, *a): s.stack.pop()
    # Raw geometry: winding is corrected from the part's signed volume.
    def add(s, v, faces, col, code=PLAIN, smooth=False, jitter=.05, cols=None, sheet=False):
        v = np.array(v, float); m = s.stack[-1]
        w = v @ m[:3, :3].T + m[:3, 3]
        tris = []
        for f in faces:
            for k in range(1, len(f) - 1): tris.append((f[0], f[k], f[k + 1], f))
        t = np.array([x[:3] for x in tris]); a, b, c = w[t[:, 0]], w[t[:, 1]], w[t[:, 2]]
        mid = w.mean(0)
        if not sheet and np.einsum('ij,ij->i', a - mid, np.cross(b - mid, c - mid)).sum() < 0: t = t[:, [0, 2, 1]]
        col = hexcol(col) if cols is None else None
        base = len(s.v)
        a, b, c = w[t[:, 0]], w[t[:, 1]], w[t[:, 2]]
        fn = np.cross(b - a, c - a)
        if smooth:
            vn = np.zeros_like(w)
            for k in range(3): np.add.at(vn, t[:, k], fn)
            key = {}
            for i, p in enumerate(np.round(w, 6)):
                key.setdefault(tuple(p), []).append(i)
            for g in key.values():
                if len(g) > 1: vn[g] = vn[g].sum(0)
            vn /= np.maximum(np.linalg.norm(vn, axis=1), 1e-12)[:, None]
            for i in range(len(w)):
                cc = (cols[i] if cols is not None else col) * s.rng.uniform(1 - jitter, 1 + jitter)
                s.put(w[i], vn[i], cc, code)
            s.f += [tuple(x + base) for x in t]
        else:
            tint = {}
            for i, x in enumerate(t):
                l = np.linalg.norm(fn[i])
                if l < 1e-12: continue
                g = id(tris[i][3])
                if g not in tint: tint[g] = s.rng.uniform(1 - jitter, 1 + jitter)
                k0 = len(s.v)
                for j in x: s.put(w[j], fn[i] / l, (cols[j] if cols is not None else col) * tint[g], code)
                s.f.append((k0, k0 + 1, k0 + 2))
        return s
    def put(s, p, n, c, code):
        s.v.append(p); s.n.append(n); s.c.append(np.clip(c, 0, 1)); s.u.append((code, s.motion[0])); s.u2.append(s.motion[1:])
    # Primitives. Each stands on y unless noted.
    def box(s, x, y, z, w, h, d, col, code=PLAIN, yaw=0, top=1, **k):
        v = [(sx * w / 2 * q, yy, sz * d / 2 * q) for yy, q in ((0, 1), (h, top)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        with s.push(x, y, z, yaw): s.add(v, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], col, code, **k)
        return s
    def lathe(s, x, y, z, prof, col, code=PLAIN, n=12, smooth=True, sx=1, sz=1, yaw=0, **k):
        v = []; f = []
        for r, h in prof:
            for i in range(n): a = tau * (i + .5) / n; v.append((r * sin(a) * sx, h, r * cos(a) * sz))
        for q in range(len(prof) - 1):
            for i in range(n):
                j = (i + 1) % n; f.append((q * n + i, q * n + j, q * n + n + j, q * n + n + i))
        if prof[0][0] > 1e-4: f.append(tuple(range(n))[::-1])
        if prof[-1][0] > 1e-4: f.append(tuple(range(len(v) - n, len(v))))
        with s.push(x, y, z, yaw): s.add(v, f, col, code, smooth, **k)
        return s
    def cyl(s, x, y, z, r, h, col, code=PLAIN, n=10, top=None, smooth=True, **k):
        return s.lathe(x, y, z, [(r, 0), (r, 0), (r if top is None else top, h), (r if top is None else top, h)] if not smooth else [(r, 0), (r if top is None else top, h)], col, code, n, smooth, **k)
    def dome(s, x, y, z, r, h, col, code=PLAIN, n=16, rows=6, tip=0, bulge=0, **k):
        p = [(r * (cos(a) + bulge * sin(2 * a)), h * sin(a)) for a in [pi / 2 * i / rows for i in range(rows)]] + [(tip, h)]
        return s.lathe(x, y, z, p, col, code, n, **k)
    def rod(s, a, b, r, col, code=PLAIN, r2=None, n=5, **k):
        return s.loft([a, b], [r, r if r2 is None else r2], col, code, n, **k)
    def loft(s, path, radii, col, code=PLAIN, n=8, smooth=True, cols=None, up=(0, 1, 0), fine=0, **k):
        """Sweep ellipses along a path. radii entries are r or (side, vertical)."""
        p = np.array(path, float); r = np.array([(q, q) if np.isscalar(q) else q for q in radii], float)
        cc = None if cols is None else np.array([hexcol(q) for q in cols])
        if fine and len(p) > 2:
            t = np.linspace(0, len(p) - 1, (len(p) - 1) * fine + 1); i = np.minimum(t.astype(int), len(p) - 2); u = (t - i)[:, None]
            def cr(a):
                a0, a1, a2, a3 = a[np.maximum(i - 1, 0)], a[i], a[i + 1], a[np.minimum(i + 2, len(a) - 1)]
                return .5 * (2 * a1 + (a2 - a0) * u + (2 * a0 - 5 * a1 + 4 * a2 - a3) * u * u + (3 * a1 - a0 - 3 * a2 + a3) * u ** 3)
            if cc is not None: cc = np.clip(cr(cc), 0, 1)
            p, r = cr(p), np.maximum(cr(r), .0002)
        v = []; f = []; vc = []
        for q in range(len(p)):
            d = p[min(q + 1, len(p) - 1)] - p[max(q - 1, 0)]; d = d / max(1e-9, np.linalg.norm(d))
            ref = np.array(up, float)
            if abs(d @ ref) > .96: ref = np.array((0, 0, 1.)) if abs(d[2]) < .9 else np.array((1., 0, 0))
            near = side - d * (side @ d) if s.carry and q else None
            # Limbs carry their first ring along, so that a bend never wrings them.
            side = near if near is not None and np.linalg.norm(near) > .3 else np.cross(ref, d)
            side /= np.linalg.norm(side); top = np.cross(d, side)
            for i in range(n):
                a = tau * i / n; v.append(p[q] + side * cos(a) * r[q][0] + top * sin(a) * r[q][1])
                if cc is not None: vc.append(cc[q])
        for q in range(len(p) - 1):
            for i in range(n): j = (i + 1) % n; f.append((q * n + i, q * n + j, q * n + n + j, q * n + n + i))
        f += [tuple(range(n))[::-1], tuple(range(len(v) - n, len(v)))]
        return s.add(v, f, col, code, smooth, cols=vc if cc is not None else None, **k)
    def gable(s, x, y, z, w, h, d, col, code=TILE, yaw=0, over=.12, **k):
        """Pitched roof with its ridge along z."""
        a, b = w / 2 * (1 + over), d / 2 * (1 + over * .7); t = h * .16
        v = [(-a, -t, -b), (a, -t, -b), (a, -t, b), (-a, -t, b), (0, h, -b), (0, h, b)]
        with s.push(x, y, z, yaw): s.add(v, [(0, 1, 2, 3), (0, 4, 1), (2, 5, 3), (0, 3, 5, 4), (1, 4, 5, 2)], col, code, **k)
        return s
    def hip(s, x, y, z, w, h, d, col, code=TILE, yaw=0, over=.14, ridge=.4, sweep=0, **k):
        a, b = w / 2 * (1 + over), d / 2 * (1 + over); e = max(0, b - a) + min(a, b) * ridge * (b >= a); g = max(0, a - b) + min(a, b) * ridge * (a > b)
        with s.push(x, y, z, yaw):
            if sweep:
                rows = [(1, sweep * h * .5), (.7, h * .1), (.36, h * .48), (0, h)]
                v = []; f = []
                for q, yy in rows:
                    px = g + (a - g) * q; pz = e + (b - e) * q
                    lift = [0, sweep * h * .5 if q == 1 else 0]
                    for sx, sz in ((-1, -1), (0, -1), (1, -1), (1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0)): v.append((sx * px, yy - (sweep * h * .5 if q == 1 and 0 in (sx, sz) else 0), sz * pz))
                for q in range(3):
                    for i in range(8): j = (i + 1) % 8; f.append((q * 8 + i, q * 8 + j, q * 8 + 8 + j, q * 8 + 8 + i))
                f.append(tuple(range(24, 32))); f.append(tuple(range(8))[::-1])
                s.add(v, f, col, code, **k)
            else:
                v = [(-a, 0, -b), (a, 0, -b), (a, 0, b), (-a, 0, b), (-g, h, -e), (g, h, -e), (g, h, e), (-g, h, e)]
                s.add(v, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], col, code, **k)
        return s
    def rock(s, x, y, z, w, h, d, col, code=ROCK, n=7, rough=.2, yaw=0, smooth=False, rows=4, cols=None, **k):
        r = s.rng; v = []; f = []
        for q in range(rows + 1):
            a = q / rows; rad = cos(a * pi / 2 * .86) ** .7
            for i in range(n):
                t = tau * i / n; g = rad * r.uniform(1 - rough, 1 + rough); v.append((w / 2 * sin(t) * g, h * sin(a * pi / 2) * r.uniform(1 - rough * .5, 1 + rough * .2) if q else 0, d / 2 * cos(t) * g))
        for q in range(rows):
            for i in range(n): j = (i + 1) % n; f.append((q * n + i, q * n + j, q * n + n + j, q * n + n + i))
        f += [tuple(range(n))[::-1], tuple(range(rows * n, rows * n + n))]
        with s.push(x, y, z, yaw): s.add(v, f, col, code, smooth, **k)
        return s
    def plate(s, x, y, z, w, d, col, code=PLAIN, yaw=0, **k):
        with s.push(x, y, z, yaw): s.add([(-w / 2, 0, -d / 2), (-w / 2, 0, d / 2), (w / 2, 0, d / 2), (w / 2, 0, -d / 2)], [(0, 1, 2, 3)], col, code, sheet=True, **k)
        return s
    def arch(s, x, y, z, w, h, d, col, code=STONE, yaw=0, hole=.62, rise=.72, n=5, **k):
        """A wall segment pierced by a round-headed opening, facing z."""
        r = w * hole / 2; top = h * rise; spring = max(0, top - r)
        pts = [(-r, 0), (-r, spring)] + [(-r * cos(pi * i / n), spring + (top - spring) * sin(pi * i / n)) for i in range(1, n)] + [(r, spring), (r, 0)]
        with s.push(x, y, z, yaw):
            for zz, flip in ((d / 2, False), (-d / 2, True)):
                v = []; f = []
                for i in range(len(pts) - 1):
                    a, b = pts[i], pts[i + 1]
                    if i == 0: quad = [(-w / 2, 0), a, b, (-w / 2, spring)]
                    elif i == len(pts) - 2: quad = [a, b, (w / 2, 0), (w / 2, spring)]; quad = [b, (w / 2, 0), (w / 2, spring), a]
                    else:
                        fa = (i - 1) / n; fb = i / n
                        def outer(q): 
                            if q <= .25: return (-w / 2, spring + (h - spring) * q / .25)
                            if q >= .75: return (w / 2, spring + (h - spring) * (1 - q) / .25)
                            return (-w / 2 + w * (q - .25) / .5, h)
                        quad = [a, b, outer(fb), outer(fa)]
                    m = len(v); v += [(p[0], p[1], zz) for p in quad]; f.append((m, m + 1, m + 2, m + 3) if not flip else (m + 3, m + 2, m + 1, m))
                s.sheet(v, f, col, code, (0, 0, 1 if zz > 0 else -1), **k)
            v = []; f = []
            for p in pts: v += [(p[0], p[1], -d / 2), (p[0], p[1], d / 2)]
            for i in range(len(pts) - 1): f.append((2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2))
            s.add(v, f, mix(col, '201a18', .3), code, sheet=True, **k)
            o = [(-w / 2, 0), (-w / 2, h), (w / 2, h), (w / 2, 0)]; v = []; f = []
            for p in o: v += [(p[0], p[1], -d / 2), (p[0], p[1], d / 2)]
            for i, nn in enumerate([(-1, 0, 0), (0, 1, 0), (1, 0, 0)]): s.sheet([v[2 * i], v[2 * i + 1], v[2 * i + 3], v[2 * i + 2]], [(0, 1, 2, 3)], col, code, nn, **k)
        return s
    def sheet(s, v, f, col, code, normal, **k):
        """Flat faces wound to agree with a chosen normal."""
        v = np.array(v, float); out = []
        for q in f:
            g = np.cross(v[q[1]] - v[q[0]], v[q[2]] - v[q[0]])
            if np.linalg.norm(g) < 1e-12: g = np.cross(v[q[2]] - v[q[0]], v[q[-1]] - v[q[0]])
            out.append(q if g @ np.array(normal, float) >= 0 else tuple(reversed(q)))
        return s.add(v, out, col, code, sheet=True, **k)
    def moving(s, kind, a=0, b=0): s.motion = (kind, a, b); return s
    def still(s): s.motion = (0, 0, 0); return s
    # Compound details
    def column(s, x, y, z, r, h, col, n=8, code=STONE):
        s.cyl(x, y, z, r * 1.35, h * .05, col, code, n); s.cyl(x, y + h * .05, z, r, h * .87, col, code, n, r * .84); s.box(x, y + h * .92, z, r * 2.7, h * .08, r * 2.7, col, code)
    def colonnade(s, x, y, z, w, d, h, r, nx, nz, col, n=7):
        for i in range(nx):
            for zz in (-d / 2, d / 2): s.column(x - w / 2 + w * i / (nx - 1), y, z + zz, r, h, col, n)
        for i in range(1, nz - 1):
            for xx in (-w / 2, w / 2): s.column(x + xx, y, z - d / 2 + d * i / (nz - 1), r, h, col, n)
    def stairs(s, x, y, z, w, d, h, n, col, code=STONE, shrink=1):
        for i in range(n): k = 1 - i / n * shrink; s.box(x, y + h * i / n, z, w - (1 - k) * .5 * min(w, d), h / n, d - (1 - k) * .5 * min(w, d), col, code)
    def temple(s, x, y, z, w, d, h, col, roof, nx=6, nz=10, base=3, yaw=0, cella=None):
        with s.push(x, y, z, yaw):
            b = h * .16
            for i in range(base): e = (base - i) * w * .035; s.box(0, b * i / base - (.05 if i == 0 else 0), 0, w + e * 2, b / base + (.05 if i == 0 else 0), d + e * 2, col, STONE)
            r = w / nx * .2; s.colonnade(0, b, 0, w * .92, d * .95, h * .62, r, nx, nz, col)
            s.box(0, b, 0, w * .62, h * .62, d * .74, cella or col, STONE); s.box(0, b, d * .372, w * .16, h * .42, .004, '2c211c')
            s.box(0, b + h * .62, 0, w, h * .11, d, col, STONE); s.gable(0, b + h * .75, 0, w, h * .24, d, roof, TILE, over=.05)
            s.sheet([(-w * .43, b + h * .74, d * .53), (w * .43, b + h * .74, d * .53), (0, b + h * .95, d * .53)], [(0, 1, 2)], mix(col, 'b0603c', .22), STONE, (0, 0, 1))
    def tree(s, x, y, z, h, kind='round', col=None):
        r = s.rng; h *= r.uniform(.85, 1.15)
        if kind == 'cypress': s.cyl(x, y, z, h * .03, h * .2, '4a3626', WOOD, 5); s.lathe(x, y + h * .1, z, [(h * .06, 0), (h * .13, h * .2), (h * .12, h * .5), (.0004, h * .92)], col or '2f4a2b', LEAF, 7)
        elif kind == 'palm':
            top = (x + h * .1, y + h, z); s.loft([(x, y, z), (x + h * .03, y + h * .5, z), top], [h * .045, h * .032, h * .028], '7d6342', WOOD, 5)
            for i in range(9):
                a = tau * i / 9 + r.random() * .3; dx, dz = cos(a) * h * .42, sin(a) * h * .42; px, pz = -sin(a) * h * .07, cos(a) * h * .07
                m = (top[0] + dx * .55, top[1] + h * .1, z + dz * .55); e = (top[0] + dx, top[1] - h * .13, z + dz)
                s.add([top, (m[0] + px, m[1] - h * .03, m[2] + pz), m, (m[0] - px, m[1] - h * .03, m[2] - pz), e], [(0, 1, 2), (0, 2, 3), (2, 1, 4), (2, 4, 3)], col or '52702f', LEAF, sheet=True)
        else:
            s.cyl(x, y, z, h * .045, h * .4, '5a4430', WOOD, 5)
            for i in range(4): a = tau * i / 4 + r.random(); q = h * (.16 if i else 0); s.blob(x + q * cos(a), y + h * r.uniform(.52, .72), z + q * sin(a), h * r.uniform(.22, .3), col or '48692f')
    def blob(s, x, y, z, r, col, code=LEAF, sy=.85, n=7):
        # A blob asked for in many sides is a true ball, such as a moon; the rest are quick clumps.
        ball = n >= 16; p = [(.001, -r * sy)] + [(r * cos(a), r * sy * sin(a)) for a in (np.linspace(-1.4, 1.4, n // 2) if ball else (-.9, -.2, .55, 1.1))] + [(.001, r * sy)]
        s.lathe(x, y, z, p, col, code, n * 2 if ball else n, True, yaw=s.rng.random() * 6, jitter=0 if ball else .12)
    def dot(s, x, y, z, r, col, code=PLAIN):
        s.add([(x + r, y, z), (x, y, z + r), (x - r, y, z), (x, y, z - r), (x, y + r, z), (x, y - r, z)], [(0, 4, 1), (1, 4, 2), (2, 4, 3), (3, 4, 0), (1, 5, 0), (2, 5, 1), (3, 5, 2), (0, 5, 3)], col, code)
    def person(s, x, y, z, h, col, yaw=0):
        with s.push(x, y, z, yaw): s.lathe(0, 0, 0, [(h * .16, 0), (h * .12, h * .45), (h * .15, h * .78), (h * .05, h * .84)], col, PLAIN, 6); s.blob(0, h * .92, 0, h * .085, '8c5f42', PLAIN, 1.1, 6)
    # Leaves cut out of a picture: flat cards, and boughs that bend along their middle and droop to the tip.
    def leaf(s, p, n, c, cell, u, v):
        m = s.stack[-1]; p = m[:3, :3] @ np.array(p, float) + m[:3, 3]; n = m[:3, :3] @ np.array(n, float); n = n / max(1e-9, np.linalg.norm(n))
        s.v.append(p); s.n.append(n); s.c.append(np.clip(c, 0, 1)); s.u.append((SPRAY, 0)); s.u2.append(((cell % 3 + .012 + .976 * u) / 3, (cell // 3 + .012 + .976 * v) / 4))
    def card(s, at, side, up, cell, n, low, high):
        at, side, up = (np.array(q, float) for q in (at, side, up)); low, high = hexcol(low), hexcol(high)
        for flip in (0, 1):
            k = len(s.v)
            for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)): s.leaf(at + side * a + up * b, n, (high if b > 0 else low) * (.8 if flip else 1), cell, .5 + .5 * a, .5 - .5 * b)
            s.f += [(k, k + 2, k + 1), (k, k + 3, k + 2)] if flip else [(k, k + 1, k + 2), (k, k + 2, k + 3)]
    def bough(s, path, wide, cell, low, high, fold=.35, out=None, lift=.8):
        path = [np.array(p, float) for p in path]; low, high = hexcol(low), hexcol(high); m = len(path); rows = []
        for j, p in enumerate(path):
            d = path[min(j + 1, m - 1)] - path[max(j - 1, 0)]; d = d / max(1e-9, np.linalg.norm(d)); e = np.cross(d, (0, 1, 0)); k = np.linalg.norm(e); e = e / k if k > 1e-6 else np.array((1., 0, 0)); o = np.cross(e, d); t = j / (m - 1)
            g = np.array(out, float) if out is not None else np.array((0, .4, 0)) + d * .3
            rows.append([(p + e * q * wide - o * abs(q) * wide * fold, o * lift + e * q * fold * .6 + g, low + (high - low) * t, .5 + .5 * q, 1 - t) for q in (-1, 0, 1)])
        for flip in (0, 1):
            k = len(s.v)
            for r in rows:
                for p, n, c, u, v in r: s.leaf(p, n, c * (.72 if flip else 1), cell, u, v)
            for j in range(m - 1):
                for i in (0, 1): a = k + j * 3 + i; s.f += [(a, a + 3, a + 1), (a + 1, a + 3, a + 4)] if flip else [(a, a + 1, a + 3), (a + 1, a + 4, a + 3)]
    def stem(s, path, radii, low, high, n=14, flute=.06, lobes=7, flare=0., roots=5, code=BARK, fine=3, twist=.6, seed=0, reach=.12, tip=None):
        """A living trunk: fluted, uneven, and spread into roots at its foot. `reach` is how far up, of its length, the roots run."""
        p = np.array(path, float); r = np.array(radii, float); m = (len(p) - 1) * fine + 1; t = np.linspace(0, len(p) - 1, m); i = np.minimum(t.astype(int), len(p) - 2); u = (t - i)[:, None]
        g = lambda a, k: a[np.clip(i + k, 0, len(a) - 1)]
        p = .5 * (2 * g(p, 0) + (g(p, 1) - g(p, -1)) * u + (2 * g(p, -1) - 5 * g(p, 0) + 4 * g(p, 1) - g(p, 2)) * u * u + (3 * g(p, 0) - g(p, -1) - 3 * g(p, 1) + g(p, 2)) * u ** 3); r = np.interp(t, range(len(r)), r)
        v = []; f = []; cc = []; low, high = hexcol(low), hexcol(high); e = np.array((1., 0, 0))
        for q in range(m):
            d = p[min(q + 1, m - 1)] - p[max(q - 1, 0)]; d = d / max(1e-9, np.linalg.norm(d)); e = e - d * (e @ d); e = e / max(1e-9, np.linalg.norm(e)); o = np.cross(d, e); h = q / (m - 1)
            for k in range(n):
                a = tau * k / n; w = cos(lobes * a + twist * h * 6 + seed); z = flare * math.exp(-h / reach) * (.45 + .55 * max(0, cos(roots * a + seed)) ** 1.5); b = r[q] * (1 + flute * w + .04 * sin(a * 3 + h * 9 + seed) + z)
                v.append(p[q] + e * cos(a) * b + o * sin(a) * b); c = low + (high - low) * (.5 + .4 * w * (flute > 0) + .1 * sin(h * 23 + a * 2)); cc.append(c if tip is None else c + (hexcol(tip) - c) * h ** 2)
        for q in range(m - 1):
            for k in range(n): j = (k + 1) % n; f.append((q * n + k, q * n + j, q * n + n + j, q * n + n + k))
        s.add(v, f + [tuple(range(n))[::-1], tuple(range(len(v) - n, len(v)))], low, code, True, cols=np.array(cc), jitter=.03); return s
    def crown(s, at, r, sy, cell, low, high, count, size, core=.72, dusk=None, face=.35):
        """A rounded mass of leaves: cards that look every way over a dark heart. Lit from above, dim beneath."""
        at = np.array(at, float); low, high = hexcol(low), hexcol(high)
        if core: s.lathe(*at, [(r * core * sin(a), -r * sy * core * cos(a)) for a in (.02, .8, 1.5, 2.3, 3.12)], low * .55 if dusk is None else dusk, LEAF, 7, jitter=.1)
        for k in range(count):
            y = 1 - 1.75 * (k + .5) / count; a = k * 2.39996 + s.rng.uniform(-.2, .2); q = math.sqrt(max(0, 1 - y * y)); o = np.array((cos(a) * q, y, sin(a) * q)); c = at + o * (r, r * sy, r) * s.rng.uniform(.78, .98)
            # A card stands across the way out, tipped at random, so that the edge of the crown stays ragged.
            n = o + np.array((s.rng.uniform(-face, face), .25, s.rng.uniform(-face, face))); n = n / np.linalg.norm(n); e = np.cross((0, 1, 0), n); e = e / max(1e-6, np.linalg.norm(e)); z = np.cross(n, e); b = s.rng.uniform(-.6, .6); e, z = e * cos(b) + z * sin(b), z * cos(b) - e * sin(b)
            l = r * size * s.rng.uniform(.8, 1.2); t = .5 + .5 * y; t = min(1, max(0, t * .85 + s.rng.uniform(-.12, .2))); m = low + (high - low) * t
            s.card(c, e * l, z * l, cell, o * .8 + np.array((0, .5, 0)), m * .82, m * 1.08)
    def tris(s): return len(s.f)

# Finer versions of the simple parts above: worn stone, roofs with ridges and boards, shrubs with leaves -------------------
_balls = {}
def ball(n):
    """A ball of even triangles, split n times."""
    if n in _balls: return _balls[n]
    if n == 0:
        t = (1 + math.sqrt(5)) / 2; v = [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]; v = [np.array(p, float) / np.linalg.norm(p) for p in v]
        f = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    else:
        v, f0 = ball(n - 1); v = list(v); f = []; mid = {}
        for tri in f0:
            m = []
            for k in range(3):
                e = tuple(sorted((tri[k], tri[(k + 1) % 3])))
                if e not in mid: mid[e] = len(v); q = v[e[0]] + v[e[1]]; v.append(q / np.linalg.norm(q))
                m.append(mid[e])
            f += [(tri[0], m[0], m[2]), (tri[1], m[1], m[0]), (tri[2], m[2], m[1]), tuple(m)]
    _balls[n] = (v, f); return _balls[n]

def skin(s, v, f, cols, code, soft=.5):
    """Faces lit partly as one rounded body and partly each for itself."""
    v = np.array(v, float); t = np.array(f); n = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]); vn = np.zeros_like(v)
    for k in range(3): np.add.at(vn, t[:, k], n)
    unit = lambda a: a / np.maximum(np.linalg.norm(a, axis=1), 1e-12)[:, None]; vn, n = unit(vn), unit(n); m = s.stack[-1]; w = v @ m[:3, :3].T + m[:3, 3]; R = m[:3, :3] / max(1e-9, np.linalg.norm(m[:3, 0]))
    for q, fn in zip(f, n):
        k = len(s.v)
        for i in q: g = R @ (fn * (1 - soft) + vn[i] * soft); s.put(w[i], g / max(1e-9, np.linalg.norm(g)), cols[i], code)
        s.f.append((k, k + 1, k + 2))

def _rock(s, x, y, z, w, h, d, col, code=ROCK, n=7, rough=.2, yaw=0, smooth=False, rows=4, cols=None, detail=None, **k):
    """A boulder cut by flat breaks, its edges worn. It stands on y and is buried a little below it."""
    r = s.rng; big = w * np.linalg.norm(s.stack[-1][:3, 0]); lvl = detail if detail is not None else (2 if big > .024 else 1 if big > .006 else 0); V, F = ball(lvl); cuts = [(np.array((r.uniform(-1, 1), r.uniform(-.1, 1), r.uniform(-1, 1))), r.uniform(.98 - rough * 2.1, 1.0)) for _ in range(8)]; cuts = [(c / np.linalg.norm(c), m) for c, m in cuts]; ph = [r.random() * 6.28 for _ in range(4)]
    v = []; col = hexcol(col); cc = []
    for p in V:
        g = 1 + rough * (.45 * sin(p[0] * 3.1 + ph[0]) * sin(p[2] * 2.7 + ph[1]) + .25 * sin(p[1] * 6 + ph[2] + p[0] * 4))
        for c, m in cuts:
            q = c @ p
            if q > .05: g = min(g, max(.55, m) / q)
        # Broad below, so that it sits in the ground and does not balance on it.
        e = 1 + .22 * max(0, .5 - p[1]); u = p * g; v.append((u[0] * w / 2 * e, max(-.12, u[1]) * h, u[2] * d / 2 * e)); a = .5 + .5 * p[1]; cc.append(np.clip(col * (.72 + .42 * a + .1 * sin(p[0] * 5 + ph[3]) * sin(p[2] * 6 + p[1] * 4)), 0, 1))
    f = [q for q in F if max(v[i][1] for i in q) > -.1 * h]
    with s.push(x, y, z, yaw): skin(s, v, f, cc, code, .92 if smooth else .42)
    return s

def roll(s, a, b, r, col, code, n=5): return s.loft([a, tuple((np.array(a) + b) / 2), b], [r, r * 1.04, r], col, code, n)
def _gable(s, x, y, z, w, h, d, col, code=TILE, yaw=0, over=.12, **k):
    """A pitched roof with its ridge along z: two thick slopes, a ridge, boards along the gables and rafters at the eaves."""
    a, b = w / 2 * (1 + over), d / 2 * (1 + over * .7); t = h * .16; straw = code == THATCH; q = math.hypot(a, h + t); th = min(q * (.17 if straw else .075), h * .4); c = hexcol(col); trim = c * .62 if straw or code == WOOD else mix(c * .6, '4a3626', .6); nx, ny = (h + t) / q, a / q
    with s.push(x, y, z, yaw):
        # Under the slopes stands the gable wall.
        g = b * (.96 if over > .02 else .995); lo = -t + th * .3; s.add([(-a * .97, lo, -g), (a * .97, lo, -g), (a * .97, lo, g), (-a * .97, lo, g), (0, h - th * .5, -g), (0, h - th * .5, g)], [(0, 1, 2, 3), (0, 4, 1), (2, 5, 3)], c * .8, code, **k)
        m = max(1, min(6, int(round(2 * b / max(w * .35, 1e-6))))) if straw else 1
        for e in (-1, 1):
            v = []; f = []
            for i in range(m + 1):
                zz = -b + 2 * b * i / m; j = th * .35 * sin(i * 2.7 + e) if straw and 0 < i < m else 0
                # Straw bellies a little; tiles lie flat.
                v += [(0, h, zz), (e * a * .5, (h - t) / 2 + (th * .35 if straw else 0), zz), (e * a, -t - j, zz), (e * (a - nx * th), -t - ny * th * .9 - j, zz), (0, h - th, zz)]
            for i in range(m):
                p = i * 5
                for u in range(4): f.append((p + u, p + u + 1, p + u + 6, p + u + 5))
            f += [(0, 1, 2, 3, 4), tuple(m * 5 + u for u in range(5))[::-1]]; s.add(v, f, c, code, **k)
        r = th * (.8 if straw else .62); roll(s, (0, h + r * .2, -b * 1.01), (0, h + r * .2, b * 1.01), r, c * (.82 if not straw else .9), code if code != GLASS else METAL)
        if w > .012 and not straw and code in (TILE, WOOD):
            for zz in (-1, 1):
                for e in (-1, 1): p = np.array((0, h + th * .1, zz * b * 1.005)); u = np.array((e * a, -t + th * .1, zz * b * 1.005)); o = np.array((e * nx, ny, 0)) * th * .8; i = np.array((0, 0, zz * th * .55)); s.add([p - o, u - o, u + o * .3, p + o * .3, p - o + i, u - o + i, u + o * .3 + i, p + o * .3 + i], [(4, 5, 6, 7), (0, 1, 5, 4), (3, 2, 6, 7), (1, 2, 6, 5)], trim, WOOD)
    return s

def _hip(s, x, y, z, w, h, d, col, code=TILE, yaw=0, over=.14, ridge=.4, sweep=0, **k):
    _hip0(s, x, y, z, w, h, d, col, code, yaw, over, ridge, sweep, **k)
    a, b = w / 2 * (1 + over), d / 2 * (1 + over); e = max(0, b - a) + min(a, b) * ridge * (b >= a); g = max(0, a - b) + min(a, b) * ridge * (a > b); c = hexcol(col); r = min(a, b) * .045 * (2 if code == THATCH else 1)
    if code == GLASS: return s
    with s.push(x, y, z, yaw):
        if g > 1e-4 or e > 1e-4: roll(s, (-g, h, -e), (g, h, e), r * 1.25, c * .8, code)
        else: s.lathe(0, h - r, 0, [(r * 1.6, 0), (r * 1.3, r * 1.6), (r * .4, r * 3.4)], c * .8, code, 7)
        for p in (-1, 1):
            for q in (-1, 1):
                if sweep: s.loft([(p * a, sweep * h * .5 + r * .5, q * b), (p * (g + (a - g) * .7), h * .1 + r * .4, q * (e + (b - e) * .7)), (p * (g + (a - g) * .36), h * .48 + r * .3, q * (e + (b - e) * .36)), (p * g, h, q * e)], [r * .8, r, r, r], c * .8, code, 5)
                else: s.loft([(p * a, r * .3, q * b), (p * g, h, q * e)], [r * .9, r], c * .8, code, 5)
        # The edge of the eaves, thick enough to throw a shadow.
        if not sweep:
            t = r * 1.6; v = [(p * a, yy, q * b) for yy in (.0, -t) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; s.add(v, [(i, (i + 1) % 4, 4 + (i + 1) % 4, 4 + i) for i in range(4)] + [(4, 5, 6, 7)], c * .7, code)
    return s

def _blob(s, x, y, z, r, col, code=LEAF, sy=.85, n=7):
    c = hexcol(col); w = r * np.linalg.norm(s.stack[-1][:3, 0])
    if code != LEAF or n >= 16 or w < .0022 or s.motion[0]: return _blob0(s, x, y, z, r, col, code, sy, n)
    # Flowers and fruit stay as they are; what is green, or turning, gets leaves.
    if c[2] > max(c[0], c[1]) or min(c) > .75: return _blob0(s, x, y, z, r, col, code, sy, n)
    s.crown((x, y, z), r * 1.02, sy, BROAD if w > .008 else FINE, c * .62, np.clip(c * 1.22, 0, 1), 11 if w > .008 else 7, .62, .8, c * .5)

def _tree(s, x, y, z, h, kind='round', col=None):
    r = s.rng; h *= r.uniform(.85, 1.15); low, high = '5a4a3a', 'a08a6e'
    if kind == 'cypress':
        c = hexcol(col or '3c5634'); s.stem([(x, y - h * .02, z), (x, y + h * .2, z)], [h * .03, h * .024], low, high, 6, .05, 3, .4, 4, fine=1); s.lathe(x, y + h * .1, z, [(h * .04, 0), (h * .085, h * .2), (h * .075, h * .5), (.0004, h * .84)], c * .5, LEAF, 7)
        for i in range(20):
            t = i / 19; a = i * 2.4; w = h * (.105 * sin(pi * min(1, t * .8 + .22)) ** .7); o = np.array((cos(a), .15, sin(a))); s.card(np.array((x, y + h * (.14 + .8 * t), z)) + o * w * .72, np.array((-sin(a), 0, cos(a))) * h * .06, np.array((cos(a) * -.22, 1, sin(a) * -.22)) * h * .1, BOUGH, o + (0, .4, 0), c * (.6 + .2 * t), c * (1.05 + .3 * t))
    elif kind == 'palm':
        top = np.array((x + h * .1, y + h, z)); s.stem([(x, y - h * .02, z), (x + h * .02, y + h * .35, z), (x + h * .055, y + h * .7, z), tuple(top)], [h * .04, h * .03, h * .026, h * .022], low, 'b09a78', 7, .04, 3, .5, 4, fine=2); c = hexcol(col or '66803e')
        for i in range(15):
            a = i * 2.39996 + r.random() * .3; t = i / 14; u = np.array((cos(a), 0, sin(a))); l = h * r.uniform(.42, .52); e = 1.1 - 1.5 * t; s.bough([top, top + (u * .36 + (0, .3 * e + .08, 0)) * l, top + (u * .74 + (0, .32 * e - .06, 0)) * l, top + (u + (0, .14 * e - .36, 0)) * l], l * .2, PALM, c * .62, np.clip(c * 1.35, 0, 1), .6, u * .4 + (0, .7, 0))
    else:
        c = hexcol(col or '5a7038'); s.stem([(x, y - h * .03, z), (x + h * .01, y + h * .25, z), (x, y + h * .55, z)], [h * .05, h * .034, h * .018], low, high, 7, .06, 3, .5, 4, fine=2)
        for i in range(4):
            a = tau * i / 4 + r.random(); q = h * (.19 if i else 0); p = np.array((x + q * cos(a), y + h * (r.uniform(.54, .66) if i else .76), z + q * sin(a))); g = r.uniform(.9, 1.1)
            if i: s.rod((x, y + h * .38, z), tuple(p), h * .016, low, BARK, h * .008, 4)
            s.crown(p, h * r.uniform(.22, .27), .82, BROAD, c * .6 * g, np.clip(c * 1.28 * g, 0, 1), 12, .62, .78, c * .45)
    return s

def finer(old, new):
    """Draw the old part, to keep the run of chance as it was, then put the finer one in its place."""
    def draw(s, *a, **k):
        n, m = len(s.v), len(s.f); old(s, *a, **{q: e for q, e in k.items() if q != 'detail'}); keep = s.rng
        for l in (s.v, s.n, s.c, s.u, s.u2): del l[n:]
        del s.f[m:]; s.rng = random.Random(n * 31 + m); new(s, *a, **k); s.rng = keep
    return draw
_box0 = Shape.box
def _box(s, x, y, z, w, h, d, col, code=PLAIN, yaw=0, top=1, **k):
    """House walls stand on a footing and end in a cornice; every other box is a plain box."""
    _box0(s, x, y, z, w, h, d, col, code, yaw, top, **k); g = np.linalg.norm(s.stack[-1][:3, 0])
    if code not in (FACADE, PLASTER) or top != 1 or min(w, d) * g < .0125 or h * g < .012 or max(w, d) * g > .13 or k: return s
    e = min(w, d) * .07; c = hexcol(col); t = min(h * .07, .0024 / g); light = np.clip(c * 1.08, 0, 1)
    with s.push(x, y, z, yaw):
        _box0(s, 0, h - t, 0, w + e, t, d + e, light, STONE); _box0(s, 0, h - t * 2.1, 0, w + e * .45, t * 1.1, d + e * .45, c * .9, STONE)
        if y > -.03 / g: _box0(s, 0, max(0, -y - .002 / g), 0, w + e * .6, min(h * .2, .0045 / g), d + e * .6, c * .72, STONE)
    return s
_blob0, _hip0 = Shape.blob, Shape.hip
for part, new in (('box', _box), ('rock', _rock), ('gable', _gable), ('hip', _hip), ('blob', _blob), ('tree', _tree)): setattr(Shape, part, finer(getattr(Shape, part), new))
def silent(f):
    """A part that answers nothing, so that "this or that" in a list draws both."""
    def draw(*a, **k): f(*a, **k)
    return draw
for part in ('lathe', 'cyl', 'dome', 'rod', 'loft', 'plate', 'arch', 'sheet'): setattr(Shape, part, silent(getattr(Shape, part)))

def bake(shapes, rays=20, ground=0., reach=.3, deep=.62):
    """Ambient occlusion from Blender's ray caster, multiplied into the vertex colours."""
    try: from mathutils.bvhtree import BVHTree
    except ImportError:
        try: import bpy; from mathutils.bvhtree import BVHTree
        except ImportError: return bake_plain(shapes, rays, reach, deep)
    from mathutils import Vector
    g = np.random.default_rng(5).normal(size=(rays, 3)); g /= np.linalg.norm(g, axis=1)[:, None]
    for s in shapes:
        if not s.ao or not s.f: continue
        # Leaf cards let light through, so they neither cast this shade nor take it.
        solid = [f for f in s.f if s.u[f[0]][0] != SPRAY]
        if not solid: continue
        tree = BVHTree.FromPolygons([tuple(p) for p in s.v], [tuple(int(i) for i in f) for f in solid])
        v = np.array(s.v); size = max(np.ptp(v, axis=0)); span = size * reach; memo = {}
        for i, (p, n) in enumerate(zip(s.v, s.n)):
            if s.u[i][0] == SPRAY: continue
            key = tuple(np.round(np.append(p, n), 4)); 
            if key not in memo:
                hit = 0.; d = g * np.sign(g @ n)[:, None] + n * .35; o = Vector(p + n * size * .002)
                for q in d:
                    q = q / max(1e-9, np.linalg.norm(q)); h = tree.ray_cast(o, Vector(q), span)
                    if h[0] is not None: hit += 1 - .6 * h[3] / span
                    elif q[1] < -.05 and p[1] >= 0 and -p[1] / q[1] < span * .5: hit += .45
                memo[key] = 1 - deep * hit / rays
            s.c[i] = s.c[i] * memo[key]

def bake_plain(shapes, rays, near=.3, deep=.62):
    """The same shading worked out with numpy alone, for machines without Blender. Slower, so only for small sets."""
    g = np.random.default_rng(5).normal(size=(rays, 3)); g /= np.linalg.norm(g, axis=1)[:, None]
    for s in shapes:
        if not s.ao or not s.f: continue
        v = np.array(s.v); n = np.array(s.n); f = np.array(s.f, int); size = max(np.ptp(v, axis=0)); reach = size * near
        key, at = np.unique(np.round(np.hstack([v, n]), 4), axis=0, return_inverse=True); at = at.reshape(-1)
        a, e1, e2 = v[f[:, 0]], v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]
        shade = np.ones(len(key))
        for i, q in enumerate(key):
            p, m = q[:3], q[3:]; d = g * np.sign(g @ m)[:, None] + m * .35; d /= np.maximum(1e-9, np.linalg.norm(d, axis=1))[:, None]
            t = p + m * size * .002 - a; k = np.cross(t, e1); w2 = (e2 * k).sum(1)
            h = np.cross(d[:, None], e2[None]); det = (h * e1[None]).sum(2); inv = np.where(np.abs(det) < 1e-14, 0, 1 / np.where(det == 0, 1, det))
            u = (h * t[None]).sum(2) * inv; w = (d @ k.T) * inv; far = w2[None] * inv
            far = np.where((u >= 0) & (w >= 0) & (u + w <= 1) & (far > 0) & (far < reach) & (inv != 0), far, np.inf).min(1)
            got = np.isfinite(far); down = (d[:, 1] < -.05) & (p[1] >= 0) & ~got
            hit = (1 - .6 * far[got] / reach).sum() + .45 * (-p[1] / np.where(down, d[:, 1], -1) < reach * .5)[down].sum()
            shade[i] = 1 - deep * hit / rays
        s.c = [c * shade[j] for c, j in zip(s.c, at)]

def write(path, shapes):
    blob = bytearray(); views = []; acc = []; meshes = []; nodes = []
    def put(a, kind, comp, target, lim=False):
        while len(blob) % 4: blob.append(0)
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": a.nbytes, "target": target}); blob.extend(a.tobytes())
        e = {"bufferView": len(views) - 1, "componentType": comp, "count": len(a), "type": kind}
        if lim: e["min"] = a.min(0).tolist(); e["max"] = a.max(0).tolist()
        acc.append(e); return len(acc) - 1
    for s in shapes:
        rows = np.hstack([np.array(s.v), np.array(s.n), linear(np.array(s.c)), np.array(s.u), np.array(s.u2)] + ([s.bones] if hasattr(s, 'bones') else [])).astype(np.float32)
        uniq, inv = np.unique(np.round(rows, 5), axis=0, return_inverse=True); idx = inv.reshape(-1)[np.array(s.f).reshape(-1)]
        t = idx.reshape(-1, 3); t = t[(t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2])]
        uniq = uniq.astype(np.float32); at = {}
        at["POSITION"] = put(uniq[:, :3], "VEC3", 5126, 34962, True)
        n = uniq[:, 3:6]; at["NORMAL"] = put((n / np.maximum(1e-9, np.linalg.norm(n, axis=1))[:, None]).astype(np.float32), "VEC3", 5126, 34962)
        at["COLOR_0"] = put((np.hstack([np.clip(uniq[:, 6:9], 0, 1), np.ones((len(uniq), 1))]) * 65535 + .5).astype(np.uint16), "VEC4", 5123, 34962); acc[-1]["normalized"] = True
        at["TEXCOORD_0"] = put(uniq[:, 9:11].copy(), "VEC2", 5126, 34962); at["TEXCOORD_1"] = put(uniq[:, 11:13].copy(), "VEC2", 5126, 34962)
        # Joints of the figures in tools/body.py. Godot hands texture coordinates 2 to 5 to the shader as CUSTOM0 and CUSTOM1.
        if hasattr(s, 'bones'):
            for k in range(4): at["TEXCOORD_%d" % (k + 2)] = put(uniq[:, 13 + k * 2:15 + k * 2].copy(), "VEC2", 5126, 34962)
        ind = put(t.reshape(-1).astype(np.uint16), "SCALAR", 5123, 34963) if len(uniq) < 65535 else put(t.reshape(-1).astype(np.uint32), "SCALAR", 5125, 34963)
        meshes.append({"name": s.name, "primitives": [{"attributes": at, "indices": ind, "material": 0}]}); nodes.append({"name": s.name, "mesh": len(meshes) - 1})
    j = {"asset": {"version": "2.0", "generator": "HEXODUS tools/shapes.py"}, "scene": 0, "scenes": [{"nodes": list(range(len(nodes)))}], "nodes": nodes, "meshes": meshes, "materials": [{"name": "Works", "pbrMetallicRoughness": {"metallicFactor": 0}}], "accessors": acc, "bufferViews": views, "buffers": [{"byteLength": len(blob)}]}
    text = json.dumps(j, separators=(',', ':')).encode(); text += b' ' * (-len(text) % 4); blob += b'\0' * (-len(blob) % 4)
    with open(path, 'wb') as f: f.write(struct.pack('<III', 0x46546C67, 2, 28 + len(text) + len(blob)) + struct.pack('<II', len(text), 0x4E4F534A) + text + struct.pack('<II', len(blob), 0x004E4942) + bytes(blob))
