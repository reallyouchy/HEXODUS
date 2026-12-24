"""Clay for the museum pieces: solids that blend, cut and carry relief, turned into a mesh with its own colours.
Needs numpy, scipy, scikit-image, pillow and fast-simplification. Units: a piece is about two high, y up, facing +z."""
import json, struct, contextlib, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage
MAT = {'': .0, 'satin': .25, 'gloss': .45, 'metal': .75, 'gold': 1.0}
def tint(c):
    """'c9a24b gold' -> r, g, b and how it shines."""
    if not isinstance(c, str): return np.array(c, np.float32)
    h, _, m = c.partition(' '); return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)] + [MAT[m]], np.float32)
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
_grain = {}
def noise(x, y, z, f, seed=0, octaves=1):
    out = 0
    for o in range(octaves):
        k = seed + o
        if k not in _grain: _grain[k] = np.random.default_rng(k).random((32, 32, 32)).astype(np.float32)
        q = f * 2 ** o; out = out + (ndimage.map_coordinates(_grain[k], [np.ravel(v) * q for v in (x, y, z)], order=1, mode='grid-wrap').reshape(np.shape(x)) - .5) / 2 ** o
    return out
def rot(rx=0, ry=0, rz=0):
    """Degrees, applied x then y then z."""
    a, b, c = np.radians([rx, ry, rz]); X = np.array([[1, 0, 0], [0, np.cos(a), -np.sin(a)], [0, np.sin(a), np.cos(a)]])
    Y = np.array([[np.cos(b), 0, np.sin(b)], [0, 1, 0], [-np.sin(b), 0, np.cos(b)]]); Z = np.array([[np.cos(c), -np.sin(c), 0], [np.sin(c), np.cos(c), 0], [0, 0, 1]]); return Z @ Y @ X
def curve(pts, n=8):
    """A smooth line through the points; works for radii too."""
    p = np.array(pts, float); q = p[:, None] if p.ndim == 1 else p; out = []
    for i in range(len(q) - 1):
        a, b, c, e = q[max(0, i - 1)], q[i], q[i + 1], q[min(len(q) - 1, i + 2)]
        for t in np.linspace(0, 1, n, endpoint=False): out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3))
    out = np.array(out + [q[-1]]); return out[:, 0] if p.ndim == 1 else out

class Sheet:
    """A drawing on a plane, in the same units as the piece."""
    def __init__(s, x0, y0, x1, y1, px=300, base=0):
        s.box = (x0, y0, x1, y1); s.px = px; s.im = Image.new('L', (int((x1 - x0) * px) + 1, int((y1 - y0) * px) + 1), base); s.d = ImageDraw.Draw(s.im)
    def q(s, p): return ((p[0] - s.box[0]) * s.px, (s.box[3] - p[1]) * s.px)
    def poly(s, pts, v=255): s.d.polygon([s.q(p) for p in pts], fill=v); return s
    def blob(s, pts, v=255): return s.poly(curve(list(pts) + [pts[0]], 10), v)
    def line(s, pts, w=.01, v=255):
        s.d.line([s.q(p) for p in pts], fill=v, width=max(1, int(w * s.px)), joint='curve')
        for p in (pts[0], pts[-1]): s.dot(p, w / 2, v)
        return s
    def bend(s, pts, w=.01, v=255): return s.line([tuple(p) for p in curve(pts, 10)], w, v)
    def dot(s, p, r, v=255, ry=None):
        x, y = s.q(p); a, b = r * s.px, (ry or r) * s.px; s.d.ellipse([x - a, y - b, x + a, y + b], fill=v); return s
    def hoop(s, p, r, w=.01, v=255):
        x, y = s.q(p); a = r * s.px; s.d.ellipse([x - a, y - a, x + a, y + a], outline=v, width=max(1, int(w * s.px))); return s
    def rect(s, x0, y0, x1, y1, v=255): return s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], v)
    def text(s, p, t, size, v=255, font='/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf', anchor='mm'):
        s.d.text(s.q(p), t, font=ImageFont.truetype(font, max(4, int(size * s.px))), fill=v, anchor=anchor); return s
    def blur(s, r): s.im = Image.fromarray(ndimage.gaussian_filter(np.asarray(s.im, np.float32), r * s.px).astype(np.uint8)); s.d = ImageDraw.Draw(s.im); return s
    def grid(s):
        if not hasattr(s, 'g'): s.g = np.asarray(s.im, np.float32) / 255
        return s.g
    def read(s, g, x, y, out=0.):
        return ndimage.map_coordinates(g, [np.ravel((s.box[3] - y) * s.px), np.ravel((x - s.box[0]) * s.px)], order=1, cval=out).reshape(np.shape(x))
    def at(s, x, y): return s.read(s.grid(), x, y)
    def edge(s, x, y):
        """Distance to the outline of what is drawn, negative inside."""
        if not hasattr(s, 'e'):
            m = s.grid() > .5; s.e = ((ndimage.distance_transform_edt(~m) - ndimage.distance_transform_edt(m)) / s.px).astype(np.float32)
        return s.read(s.e, x, y, 9.)

class Piece:
    def __init__(s, lo, hi, h=.012):
        s.lo = np.array(lo, np.float32); s.h = h; n = np.ceil((np.array(hi) - s.lo) / h).astype(int) + 1
        s.d = np.full(n, 9., np.float32); s.c = np.zeros((*n, 4), np.float32); s.M = np.eye(3); s.T = np.zeros(3); s.Z = 1.; s.coats = []; s.picture = None; s.both = False; s.fine = False
    @contextlib.contextmanager
    def at(s, p=(0, 0, 0), r=(0, 0, 0), z=1.):
        """Work in a frame moved, turned and scaled within the present one."""
        old = s.M, s.T, s.Z; s.T = s.T + s.M @ np.array(p, float) * s.Z; s.M = s.M @ rot(*r); s.Z = s.Z * z
        yield s
        s.M, s.T, s.Z = old
    def slab(s, lo, hi, pad):
        c = np.array([[(lo, hi)[i >> k & 1][k] for k in range(3)] for i in range(8)], float); w = c @ s.M.T * s.Z + s.T
        a = np.clip(np.floor((w.min(0) - pad - s.lo) / s.h).astype(int), 0, np.array(s.d.shape)); b = np.clip(np.ceil((w.max(0) + pad - s.lo) / s.h).astype(int) + 1, 0, np.array(s.d.shape))
        if (b <= a).any(): return None, None
        g = np.meshgrid(*[s.lo[i] + np.arange(a[i], b[i], dtype=np.float32) * s.h - np.float32(s.T[i]) for i in range(3)], indexing='ij'); m = (s.M / s.Z).astype(np.float32)
        return tuple(slice(a[i], b[i]) for i in range(3)), [sum(g[j] * m[j, i] for j in range(3)) for i in range(3)]
    def put(s, f, lo, hi, col, k=0., cut=False):
        w, P = s.slab(lo, hi, k + s.h * 3)
        if w is None: return s
        e = np.asarray(f(*P), np.float32) * s.Z; d, c = s.d[w], s.c[w]; t = None if col is None else tint(col)
        if cut:
            s.d[w] = np.maximum(d, -e) if not k else -s.blend(-d, e, k)[0]
            if t is not None: c[e < s.h * 1.6] = t
            return s
        n, h = s.blend(d, e, k) if k else (np.minimum(d, e), (e < d).astype(np.float32))
        s.d[w] = n; s.c[w] = c + (t - c) * h[..., None]; return s
    def blend(s, d, e, k): h = np.clip(.5 + .5 * (d - e) / k, 0, 1); return d + (e - d) * h - k * h * (1 - h), h
    # ---- solids
    def ball(s, p, r, col, k=0., cut=False, turn=(0, 0, 0)):
        r = np.array([r] * 3 if np.isscalar(r) else r, float)
        def f(x, y, z):
            a = np.sqrt((x / r[0]) ** 2 + (y / r[1]) ** 2 + (z / r[2]) ** 2); b = np.sqrt((x / r[0] ** 2) ** 2 + (y / r[1] ** 2) ** 2 + (z / r[2] ** 2) ** 2) + 1e-6; return a * (a - 1) / b
        with s.at(p, turn): return s.put(f, -r, r, col, k, cut)
    def tube(s, pts, r, col, k=0., cut=False, flat=1.):
        """A line of round rods; r may change along it."""
        P = np.array(pts, float); R = np.full(len(P), r) if np.isscalar(r) else np.interp(np.linspace(0, 1, len(P)), np.linspace(0, 1, len(r)), r)
        def f(x, y, z):
            out = None
            for a, b, ra, rb in zip(P[:-1], P[1:], R[:-1], R[1:]):
                v = b - a; l = max(1e-9, v @ v); t = np.clip(((x - a[0]) * v[0] + (y - a[1]) * v[1] + (z - a[2]) * v[2]) / l, 0, 1)
                e = np.sqrt((x - a[0] - v[0] * t) ** 2 + (y - a[1] - v[1] * t) ** 2 + ((z - a[2] - v[2] * t) / flat) ** 2) - (ra + (rb - ra) * t); out = e if out is None else np.minimum(out, e)
            return out * min(1., flat)
        m = R.max() * max(1, flat); return s.put(f, P.min(0) - m, P.max(0) + m, col, k, cut)
    def rod(s, a, b, r, col, k=0., rb=None, cut=False): return s.tube([a, b], [r, r if rb is None else rb], col, k, cut)
    def box(s, p, half, col, k=0., r=.0, cut=False, turn=(0, 0, 0)):
        b = np.array(half, float)
        def f(x, y, z):
            q = [np.abs(v) - w + r for v, w in zip((x, y, z), b)]; return np.sqrt(sum(np.maximum(v, 0) ** 2 for v in q)) + np.minimum(np.maximum(np.maximum(q[0], q[1]), q[2]), 0) - r
        with s.at(p, turn): return s.put(f, -b, b, col, k, cut)
    def lathe(s, prof, col, k=0., p=(0, 0, 0), wall=0., cut=False, turn=(0, 0, 0), wave=None):
        """Turned on a wheel: prof is (radius, height) from foot to rim. wall leaves it hollow and open."""
        q = np.array(prof, float); R, Y = q[:, 0], q[:, 1]; top = R.max() + .05; steep = 1 / np.sqrt(1 + np.max(np.minimum(3., np.abs(np.diff(R) / np.maximum(1e-3, np.diff(Y))))) ** 2 * .3)
        def f(x, y, z):
            a = np.sqrt(x * x + z * z); e = (a - np.interp(y, Y, R) - (wave(np.arctan2(z, x), y) if wave else 0)) * steep; e = np.maximum(np.maximum(e, Y[0] - y), y - Y[-1])
            if wall: e = np.maximum(e, -np.maximum((a - np.interp(y, Y, R) + wall) * steep, Y[0] + wall - y))
            return e
        with s.at(p, turn): return s.put(f, (-top, Y[0], -top), (top, Y[-1], top), col, k, cut)
    def disc(s, p, r, half, col, k=0., soft=.0, turn=(0, 0, 0), cut=False, hole=0.):
        """A round plate lying in the xy plane, facing z."""
        def f(x, y, z):
            a = np.sqrt(x * x + y * y); u = np.maximum(a - r, hole - a) + soft; v = np.abs(z) - half + soft; return np.minimum(np.maximum(u, v), 0) + np.sqrt(np.maximum(u, 0) ** 2 + np.maximum(v, 0) ** 2) - soft
        with s.at(p, turn): return s.put(f, (-r, -r, -half), (r, r, half), col, k, cut)
    def ring(s, p, R, r, col, k=0., turn=(0, 0, 0), cut=False, tall=1., sq=(1., 1.)):
        """A hoop in the xy plane."""
        def f(x, y, z):
            a = np.sqrt((x / sq[0]) ** 2 + (y / sq[1]) ** 2) - R; return (np.sqrt((a / 1.) ** 2 + (z / tall) ** 2) - r) * min(1, tall, *sq)
        with s.at(p, turn): return s.put(f, (-(R + r) * sq[0], -(R + r) * sq[1], -r * tall), ((R + r) * sq[0], (R + r) * sq[1], r * tall), col, k, cut)
    def plate(s, sheet, z, half, col, k=0., puff=0., soft=.0, cut=False):
        """Whatever is drawn on the sheet, cut from a plate; puff swells its middle."""
        x0, y0, x1, y1 = sheet.box
        def f(x, y, zz):
            e = sheet.edge(x, y); t = half + (puff * (1 - np.exp(np.minimum(e, 0) / max(.02, puff * 1.2))) if puff else 0); u, v = e + soft, np.abs(zz - z) - t + soft
            return (np.minimum(np.maximum(u, v), 0) + np.sqrt(np.maximum(u, 0) ** 2 + np.maximum(v, 0) ** 2) - soft) * (.7 if puff else 1)
        return s.put(f, (x0, y0, z - half - puff), (x1, y1, z + half + puff), col, k, cut)
    # ---- surface
    def press(s, sheet, depth, col=None, zmin=0., zmax=9., wrap=None):
        """Push a drawing into the face that looks toward z (or raise it, with a negative depth). wrap(x, y, z) gives the place on the sheet."""
        x0, y0, x1, y1 = sheet.box; w, P = s.slab((x0, y0, zmin), (x1, y1, min(zmax, 3.)), 0) if wrap is None else ((slice(None),) * 3, None)
        if P is None: _, P = s.slab(s.lo, s.lo + np.array(s.d.shape) * s.h, 0); w = tuple(slice(0, n) for n in P[0].shape)
        u, v = (P[0], P[1]) if wrap is None else wrap(*P)[:2]; m = sheet.at(u, v) * (P[2] > zmin) * (P[2] < zmax) * (np.abs(s.d[w]) < abs(depth) * 3 + s.h * 4); s.d[w] += (m * depth * s.Z).astype(np.float32)
        if col is not None: s.c[w] += (tint(col) - s.c[w]) * np.clip(m * 1.4, 0, 1)[..., None]
        return s
    def rough(s, amp, f, seed=0, octaves=2, where=None):
        g = np.indices(s.d.shape, np.float32) * s.h; m = np.abs(s.d) < amp * 3 + s.h * 3; x, y, z = [g[i][m] + s.lo[i] for i in range(3)]; a = amp if where is None else amp * where(x, y, z)
        s.d[m] += (noise(x, y, z, f, seed, octaves) * 2 * a).astype(np.float32); return s
    def coat(s, f): s.coats.append(f); return s
    def patina(s, amt=.25, f=5, seed=3, dirt='3a2a1c', deep=.8):
        """Uneven colour, and dark in the hollows."""
        t = tint(dirt)[:3]
        def g(x, y, z, n, c, ao): v = noise(x, y, z, f, seed, 4); c[:, :3] *= (1 + amt * 1.6 * v)[:, None]; m = np.clip((1 - ao) * deep + np.maximum(0, v) * amt, 0, 1)[:, None]; c[:, :3] += (t - c[:, :3]) * m; return c
        return s.coat(g)
    # ---- to a mesh
    def look(s, f, v): return ndimage.map_coordinates(f, ((v - s.lo) / s.h).T, order=1, mode='nearest')
    def mesh(s, tris):
        from skimage.measure import marching_cubes
        import fast_simplification
        d = s.d.copy(); d[[0, -1]] = np.maximum(d[[0, -1]], s.h); d[:, [0, -1]] = np.maximum(d[:, [0, -1]], s.h); d[:, :, [0, -1]] = np.maximum(d[:, :, [0, -1]], s.h)
        v, t, _, _ = marching_cubes(np.clip(d, -1, 1), 0, spacing=(s.h,) * 3); v = v + s.lo
        # Crumbs that float free of the piece are swept away.
        from scipy.sparse import coo_matrix
        from scipy.sparse.csgraph import connected_components
        _, lab = connected_components(coo_matrix((np.ones(len(t) * 2), (np.r_[t[:, 0], t[:, 1]], np.r_[t[:, 1], t[:, 2]])), shape=(len(v),) * 2), directed=False); size = np.bincount(lab); t = t[size[lab[t[:, 0]]] > 40]
        full = len(t)
        if len(t) > tris: v, t = fast_simplification.simplify(v.astype(np.float32), t.astype(np.int32), 1 - tris / len(t), agg=4)
        used, inv = np.unique(t, return_inverse=True); v = v[used]; t = inv.reshape(-1, 3)
        e = s.h; g = np.stack([s.look(d, v + e * np.eye(3)[i]) - s.look(d, v - e * np.eye(3)[i]) for i in range(3)], 1); n = g / (np.linalg.norm(g, axis=1, keepdims=True) + 1e-9)
        face = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
        if (face * n[t[:, 0]]).sum() < 0: t = t[:, ::-1]
        return v, n, s.shade(v, n, d), t, full
    def skin(s, px=900):
        """The colours of the front, painted finer than the mesh could hold them."""
        d = s.d; nx, ny, nz = d.shape; inside = d < 0; top = nz - 1 - np.argmax(inside[:, :, ::-1], 2); hit = inside.any(2); i, j = np.indices((nx, ny)); up = np.minimum(top + 1, nz - 1); a, b = d[i, j, top], d[i, j, up]; H = s.lo[2] + (top + np.clip(-a / (b - a + 1e-6), 0, 1)) * s.h
        near = ndimage.distance_transform_edt(~hit, return_distances=False, return_indices=True); H = H[tuple(near)]
        w, h = nx * s.h, ny * s.h; q = px / max(w, h); W, V = int(w * q), int(h * q); gy, gx = np.mgrid[0:V, 0:W]; x = s.lo[0] + (gx + .5) / q; y = s.lo[1] + h - (gy + .5) / q
        z = ndimage.map_coordinates(H, [((x - s.lo[0]) / s.h).ravel(), ((y - s.lo[1]) / s.h).ravel()], order=1, mode='nearest'); v = np.stack([x.ravel(), y.ravel(), z], 1).astype(np.float32)
        e = s.h; n = np.stack([s.look(d, v + e * np.eye(3)[k]) - s.look(d, v - e * np.eye(3)[k]) for k in range(3)], 1); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
        c = s.shade(v, n, d); c[:, 3] = .3 + .7 * c[:, 3]; return (s.lo[0], s.lo[1], s.lo[0] + w, s.lo[1] + h), Image.fromarray((c * 255).astype('u1').reshape(V, W, 4))
    def shade(s, v, n, d):
        ao = np.ones(len(v))
        for r, w in ((.03, .3), (.08, .35), (.18, .35)): ao -= w * np.clip(1 - s.look(d, v + n * r) / r, 0, 1)
        c = np.stack([s.look(s.c[..., i], v - n * s.h * .6) for i in range(4)], 1)
        for f in s.coats: c = f(v[:, 0], v[:, 1], v[:, 2], n, c, ao)
        c[:, :3] *= (.45 + .55 * ao)[:, None]; return np.clip(c, 0, 1)
    def save(s, name, tris=14000):
        v, n, c, t, full = s.mesh(tris)
        if name.startswith('stand_'): glb('art/works/models/%s.glb' % name, v, n, c, t); print(name, full, len(t)); return
        mid = (v.max(0) + v.min(0)) / 2; mid[1] = v[:, 1].min(); size = v.max(0) - v.min(0); z = 2. / max(size[1], np.hypot(size[0], size[2]) * .8)
        uv = None
        if s.fine: s.picture = s.skin()
        if s.picture is not None:
            sh, im = s.picture; x0, y0, x1, y1 = sh; uv = np.stack([(v[:, 0] - x0) / (x1 - x0), (y1 - v[:, 1]) / (y1 - y0)], 1); im.save('art/works/models/%s_%s.webp' % (name, 'skin' if s.fine else 'back' if s.both else 'face'), quality=86)
        os.makedirs('art/works/models', exist_ok=True); glb('art/works/models/%s.glb' % name, (v - mid) * z, n, c, t, uv); print('%-34s %7d -> %6d triangles  %s' % (name, full, len(t), np.round(size, 2)), flush=True)

def glb(path, v, n, c, t, uv=None):
    parts = [(v.astype('<f4'), 34962, 5126, 'VEC3', 'POSITION'), (n.astype('<f4'), 34962, 5126, 'VEC3', 'NORMAL'), ((c * 255).astype('u1'), 34962, 5121, 'VEC4', 'COLOR_0')]
    if uv is not None: parts.append((uv.astype('<f4'), 34962, 5126, 'VEC2', 'TEXCOORD_0'))
    parts.append((t.astype('<u4').ravel(), 34963, 5125, 'SCALAR', None)); buf = b''; views = []; acc = []; attr = {}
    for i, (a, target, kind, shape, key) in enumerate(parts):
        b = a.tobytes(); views.append(dict(buffer=0, byteOffset=len(buf), byteLength=len(b), target=target)); q = dict(bufferView=i, componentType=kind, count=len(a), type=shape)
        if key == 'POSITION': q.update(min=a.min(0).tolist(), max=a.max(0).tolist())
        if key == 'COLOR_0': q['normalized'] = True
        if key: attr[key] = i
        acc.append(q); buf += b + b'\0' * (-len(b) % 4)
    j = json.dumps(dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=[0])], nodes=[dict(mesh=0, name='Piece')], meshes=[dict(primitives=[dict(attributes=attr, indices=len(parts) - 1)])], bufferViews=views, accessors=acc, buffers=[dict(byteLength=len(buf))])).encode(); j += b' ' * (-len(j) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(buf)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(buf), b'BIN\0') + buf)

TAU = 2 * np.pi
ALL = {}
def piece(f): ALL[f.__name__] = f; return f
