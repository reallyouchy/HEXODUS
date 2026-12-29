"""Small modelling kit shared by the world-model tools. Builds coloured meshes in Python and writes GLB directly.

Every vertex carries a surface code in UV.x that art/works.gdshader turns into masonry, tiles, windows, fur and so on.
UV.y picks a motion (sails, legs, heads); UV2 holds that motion's pivot height and phase.
Y is up, +Z is forward, and one unit is the width of a map tile.
"""
import json, struct, math, random
import numpy as np
from math import sin, cos, pi, tau
PLAIN, STONE, TILE, WOOD, FACADE, GLASS, METAL, LEAF, WATER, GLOW, CROP, FUR, THATCH, ROCK, EARTH, PLASTER = range(16)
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
    def tris(s): return len(s.f)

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
        tree = BVHTree.FromPolygons([tuple(p) for p in s.v], [tuple(int(i) for i in f) for f in s.f])
        v = np.array(s.v); size = max(np.ptp(v, axis=0)); span = size * reach; memo = {}
        for i, (p, n) in enumerate(zip(s.v, s.n)):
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
