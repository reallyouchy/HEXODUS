"""Anatomical figures for the leader audiences.

The body, faces, hair and skins come from the MakeHuman assets, released CC0 by Data Collection AB, Joel Palmius and
Jonas Hauquier (packaged as the npm module ara3d-data). Point HUMAN_DATA at that package's assets folder.
Costumes are cut here: shells grown off the body, lofted skirts and sleeves, ribbons laid over the torso, and regalia.
Blender axes: Z up, the figure faces -Y, metres. Bones, stances and actions are shared with court.py.
"""
import gzip, json, os, struct, random
from math import *
import numpy as np
from mathutils import Vector, Quaternion, Matrix
from mathutils.bvhtree import BVHTree
A = os.environ.get('HUMAN_DATA', '')
KIND = dict(Uint32Array='<u4', Uint16Array='<u2', Uint8Array='u1', Float32Array='<f4', Int16Array='<i2', Int8Array='i1', Int32Array='<i4')

def pack(f):
    b = gzip.decompress(open(os.path.join(A, f), 'rb').read()); n = struct.unpack_from('<I', b, 4)[0]; j = json.loads(b[8:8 + n]); o = 8 + n
    return j['meta'], {a['name']: np.frombuffer(b, KIND[a['type']], a['length'], o + a['offset']) for a in j['arrays']}

def lin(h):
    if not isinstance(h, str): return tuple(h)
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(c)
def mixc(a, b, t): a, b = lin(a), lin(b); return tuple(x + (y - x) * t for x, y in zip(a, b))

# Woven figures (damask, rosettes) are too fine for vertex paint. A colour function that calls woven() is asked twice,
# for ground and for figure; the cloth then carries both in its material name and art/figure.gdshader weaves it.
LOOM = dict(ask=None, seen=[])
def woven(kind, k, hit, bg, fg):
    if LOOM['ask'] is None: return fg if hit else bg
    LOOM['seen'].append((kind, k)); return fg if LOOM['ask'] else bg
def loom(col, V):
    def pick(which):
        LOOM['ask'] = which; out = []
        for v in V: LOOM['seen'] = []; c = lin(col(v)); out.append((c, LOOM['seen'][0] if LOOM['seen'] else None))
        LOOM['ask'] = None; return out
    a = pick(False); hit = [i for i, q in enumerate(a) if q[1]]
    if not hit: return None
    b = pick(True); i = hit[len(hit) // 2]; hx = lambda c: ''.join('%02x' % int(round(255 * min(1, max(0, x)))) for x in c)
    if b[i][0] == a[i][0]: return None
    return 'cloth~%s~%.2f~%s~%s' % (*a[i][1], hx(a[i][0]), hx(b[i][0])), [(*c, 0. if m else 1.) for c, m in a]

GROUP = {'root': 'hips', 'pelvis': 'hips', 'spine05': 'hips', 'spine04': 'spine', 'spine03': 'spine', 'spine02': 'chest', 'spine01': 'chest', 'breast': 'chest', 'clavicle': 'clav',
         'shoulder01': 'clav', 'upperarm01': 'upperarm', 'upperarm02': 'upperarm', 'lowerarm01': 'forearm', 'lowerarm02': 'forearm', 'wrist': 'hand', 'neck01': 'neck', 'neck02': 'neck', 'neck03': 'neck',
         'upperleg01': 'thigh', 'upperleg02': 'thigh', 'lowerleg01': 'shin', 'lowerleg02': 'shin', 'foot': 'shin', 'eye': 'eye', 'orbicularis03': 'lid', 'orbicularis04': 'low', 'oculi01': 'brow', 'oculi02': 'brow',
         'jaw': 'jaw', 'special04': 'jaw', 'oris01': 'jaw', 'oris02': 'jaw', 'oris06': 'jaw', 'oris07': 'jaw', 'risorius03': 'smile', 'oris04': 'head', 'tongue': 'jaw'}

class Human:
    def __init__(s, sex, race, age=.0, muscle=.5, weight=.5, tall=0., shape={}, height=1.71):
        meta, a = pack('base.pack'); s.meta = meta; p = a['positions'].reshape(-1, 3).astype(float).copy()
        s.sex = sex; T = 'web/targets/'
        mm = 'male' if sex == 'm' else 'female'
        def add(name, w):
            if abs(w) < 1e-4: return
            f = T + name.replace('/', '_', 1) + '.pack'
            _, d = pack(f); i = np.cumsum(d['idx'].astype(int)); q = np.stack([(d[c + 'lo'].astype(int) | d[c + 'hi'].astype(int) << 8) for c in 'xyz'], 1); q = np.cumsum(q, 0) & 65535; q[q > 32767] -= 65536; p[i] += q * .001 * w
        ages = (('young', 1 - age), ('old', age)); mus = (('averagemuscle', 1 - abs(2 * muscle - 1)), ('maxmuscle', max(0, 2 * muscle - 1)), ('minmuscle', max(0, 1 - 2 * muscle)))
        wei = (('averageweight', 1 - abs(2 * weight - 1)), ('maxweight', max(0, 2 * weight - 1)), ('minweight', max(0, 1 - 2 * weight)))
        for ag, wa in ages:
            for r, wr in race.items(): add(f'macrodetails/{r}-{mm}-{ag}', wa * wr)
            for m, wm in mus:
                for q, ww in wei:
                    add(f'macrodetails/universal-{mm}-{ag}-{m}-{q}', wa * wm * ww)
                    add(f'macrodetails/proportions/{mm}-{ag}-{m}-{q}-idealproportions'.replace('proportions/', 'proportions_', 1), wa * wm * ww * .8)
                    if tall: add(f'macrodetails/height_{mm}-{ag}-{m}-{q}-{"max" if tall > 0 else "min"}height', wa * wm * ww * abs(tall))
        units, d = pack('web/targets/expression-units.pack'); kin = s.kin = {'caucasian': 'caucasian', 'african': 'african', 'asian': 'asian'}[max(race, key=race.get)]
        for k, w in shape.items():
            if k.startswith('unit:'):  # the set of the features at rest: a knit brow, a pressed lip
                name = k[5:]; sides = [name.replace('~', x) for x in ('left', 'right')] if '~' in name else [name]
                for x in sides:
                    o, c, q0 = units['targets'][f'expression/units/{kin}/{x}']; i = np.cumsum(d['idx'][o:o + c].astype(int)); q = np.stack([(d[z + 'lo'][o:o + c].astype(int) | d[z + 'hi'][o:o + c].astype(int) << 8) for z in 'xyz'], 1); q = np.cumsum(q, 0) & 65535; q[q > 32767] -= 65536; p[i] += q * q0 * w
                continue
            pre = k.split('/')[0]
            if '~' in k: [add(k.replace('~', q), w) for q in 'lr']
            else: add(k, w)
        s.raw = p
        bones = {b['name']: b for b in meta['bones']}; J = {k: p[v].mean(0) for k, v in meta['joints'].items()}
        s.J = {b: (J[bones[b]['head']], J[bones[b]['tail']]) for b in bones}; s.par = {b: bones[b]['parent'] for b in bones}
        s.names = [b['name'] for b in meta['bones']]; s.woff, s.wb, s.wv = a['wOff'], a['wBone'], a['wVal']
        fv = a['faceVerts'].reshape(-1, 4); s.faces = fv; s.fuv = a['faceUVs'].reshape(-1, 4); s.uv = a['uvs'].reshape(-1, 2)
        s.scale_to = height

    ACTS = {  # what a face can do beyond its bones; each is a set of muscles that work together. ':L'/':R' keep to one side
        'frown': {'eyebrows-~-down': 1., 'nose-compression': .45, 'eye-~-slit': .15}, 'archL': {'eyebrows-left-extern-up': 1., 'eyebrows-left-up': .45}, 'archR': {'eyebrows-right-extern-up': 1., 'eyebrows-right-up': .45},
        'grief': {'eyebrows-~-inner-up': 1.}, 'squint': {'eye-~-slit': .42, 'eyebrows-~-down': .12}, 'wide': {'eye-~-opened-up': .8}, 'smile': {'mouth-corner-puller': 1.}, 'smirk:L': {'mouth-corner-puller': 1.1, 'eye-left-slit': .2}, 'press': {'mouth-compression': 1.}, 'scorn': {'mouth-elevation': .8, 'nose-right-elevation': .8, 'mouth-depression': .3},
        'down': {'mouth-depression': 1.}, 'snarl': {'mouth-upward-retraction': .8, 'nose-~-elevation': .8, 'nose-~-dilatation': .8}, 'flare': {'nose-~-dilatation': 1.}, 'ooh': {'mouth-protusion': .6, 'mouth-pursing': .4}, 'ee': {'mouth-retraction': .8}}
    def acts(s):
        """How far every point of the body moves for each act, in the standing figure's metres (x left, y up, z to the viewer)."""
        units, d = pack('web/targets/expression-units.pack'); out = {}
        for act, parts in s.ACTS.items():
            D = np.zeros_like(s.raw); name, _, only = act.partition(':')
            for u, w in parts.items():
                for x in ([u.replace('~', q) for q in ('left', 'right')] if '~' in u else [u]):
                    o, c, q0 = units['targets'][f'expression/units/{s.kin}/{x}']; i = np.cumsum(d['idx'][o:o + c].astype(int)); q = np.stack([(d[z + 'lo'][o:o + c].astype(int) | d[z + 'hi'][o:o + c].astype(int) << 8) for z in 'xyz'], 1); q = np.cumsum(q, 0) & 65535; q[q > 32767] -= 65536; D[i] += q * q0 * w
            if only: t = np.clip((s.raw[:, 0] * s.k) / .012 * .5 + .5, 0, 1); D *= (t * t * (3 - 2 * t))[:, None]
            out[name] = D[:13380] * s.k
        return out

    def rows(s, i): return [(s.names[s.wb[k]], float(s.wv[k])) for k in range(s.woff[i], s.woff[i + 1])]

    def pose(s, grip=('R',), curl=.45):
        """Swing the arms down from the modelling pose, curl the fingers, then move to metres with Z up."""
        kids = {}
        for b, q in s.par.items(): kids.setdefault(q, []).append(b)
        M = {b: np.eye(4) for b in s.names}
        def turn(b, R):
            H = np.eye(4); H[:3, :3] = R; c = (M[b] @ np.append(s.J[b][0], 1))[:3]; X = np.eye(4); X[:3, 3] = c; Y = np.eye(4); Y[:3, 3] = -c; K = X @ H @ Y
            def go(q): M[q] = K @ M[q]; [go(z) for z in kids.get(q, [])]
            go(b)
        def at(b, k): return (M[b] @ np.append(s.J[b][k], 1))[:3]
        def align(b, v, goal, k=1.):
            v = Vector(v).normalized(); g = Vector(goal).normalized(); q = Quaternion().slerp(v.rotation_difference(g), k); turn(b, np.array(q.to_matrix()))
        for n, q in (('L', 1), ('R', -1)):
            align('clavicle.' + n, (q, 0, 0), (q, -.16, 0))
            align('upperarm01.' + n, at('lowerarm01.' + n, 0) - at('upperarm01.' + n, 0), (q * .27, -1, -.06))
            align('lowerarm01.' + n, at('wrist.' + n, 0) - at('lowerarm01.' + n, 0), (q * .1, -1, .2))
            align('wrist.' + n, at('finger3-1.' + n, 0) - at('wrist.' + n, 0), (q * .02, -1, .14))
            # Curl about the knuckle line.
            ax = Vector(at('finger2-1.' + n, 0) - at('finger5-1.' + n, 0)).normalized()
            hold = n in grip
            for f in (2, 3, 4, 5):
                for j, g in ((1, 1.12), (2, 1.42), (3, .95)) if hold else ((1, curl * (.55 + .22 * (f - 2))), (2, curl * (.95 + .16 * (f - 2))), (3, curl * .7)):
                    turn(f'finger{f}-{j}.{n}', np.array(Quaternion(ax, -q * g * (1 + .03 * (f - 3))).to_matrix()))
            # The thumb closes over the first two fingers, or lies easily beside them.
            for j, k in ((1, .3), (2, .75), (3, .85)) if hold else ((1, .16), (2, .3), (3, .3)):
                b = f'finger1-{j}.{n}'; goal = (at('finger2-2.' + n, 1) + at('finger3-2.' + n, 1)) / 2 if hold else at('finger2-1.' + n, 1); align(b, at(b, 1) - at(b, 0), goal - at(b, 0), k)
        s.M = M; B = np.stack([M[b] for b in s.names]); n = len(s.raw)
        own = np.repeat(np.arange(n), np.diff(s.woff)); h = np.concatenate([s.raw, np.ones((n, 1))], 1)
        out = np.zeros((n, 3)); tot = np.zeros(n); np.add.at(tot, own, s.wv); np.add.at(out, own, np.einsum('nij,nj->ni', B[s.wb][:, :3, :], h[own]) * s.wv[:, None]); ok = tot > 0; out[ok] /= tot[ok, None]; out[~ok] = s.raw[~ok]
        for i in np.where(~ok)[0]: out[i] = s.raw[i]
        head = .5 * (at('head', 0) + at('head', 1)); floor = out[:13380, 1].min(); s.k = s.scale_to / (head[1] - floor)
        def world(p): p = np.atleast_2d(p); return np.stack([p[:, 0], -p[:, 2], p[:, 1] - floor], 1) * s.k
        s.V = world(out); s.joint = lambda b, k=0: Vector(world(at(b, k))[0]); s.B = B; s.world = world
        s.W = []
        for i in range(n):
            w = {}
            for b, x in s.rows(i): g = s.group(b); w[g] = w.get(g, 0) + x
            s.W.append(w)
        return s

    def palm(s, n):
        """Where a haft sits in a closed hand."""
        J = s.joint; return (J('finger3-1.' + n) + J('finger3-2.' + n) + J('finger3-3.' + n) + J('finger3-3.' + n, 1) + J('finger4-1.' + n) + J('finger4-2.' + n) + J('finger4-3.' + n) + J('finger4-3.' + n, 1)) / 8

    def group(s, b):
        base, _, side = b.partition('.'); g = GROUP.get(base)
        if g is None: g = 'hand' if base.startswith(('finger', 'metacarpal')) else 'shin' if base.startswith('toe') else 'jaw' if base.startswith('tongue') else 'head'
        return g + '.' + side if g in ('clav', 'upperarm', 'forearm', 'hand', 'thigh', 'shin', 'eye', 'lid', 'low', 'brow', 'smile') else g

    def proxy(s, name):
        """Garment, hair or eye mesh fitted to this body and carried through the same pose."""
        meta, a = pack(f'proxies/{name}.pack'); n = meta['vertexCount']; r = a['refs'].reshape(n, 3); w = a['weights'].reshape(n, 3); o = a['offsets'].reshape(n, 3)
        sc = np.array([abs(s.raw[i][c] - s.raw[j][c]) / d for c, (i, j, d) in enumerate(meta['scale'])]) if meta.get('scale') else np.ones(3)
        p = (s.raw[r] * w[:, :, None]).sum(1) + o * sc
        out = np.zeros_like(p); W = []
        for i in range(n):
            acc = {}; tot = 0
            for q in range(3):
                for b, x in s.rows(r[i, q]): acc[b] = acc.get(b, 0) + x * max(0, w[i, q])
            tot = sum(acc.values()) or 1; m = sum(s.M[b] * x for b, x in acc.items()) / tot if acc else np.eye(4); out[i] = (m @ np.append(p[i], 1))[:3]
            g = {}
            for b, x in acc.items(): z = s.group(b); g[z] = g.get(z, 0) + x / tot
            W.append(g or {'head': 1.})
        F = []; U = []; k = 0
        for c in a['faceSizes'].tolist(): F.append(a['faceVerts'][k:k + c].tolist()); U.append(a['faceUVs'][k:k + c].tolist()); k += c
        return s.world(out), F, a['uvs'].reshape(-1, 2), U, W, meta

import groom as _groom
class Tailor(_groom.Groom):
    def __init__(s, h):
        s.h = h; s.parts = []; s.hide = set(); s.r = random.Random(7); s.V = h.V[:13380]; s.F = [f for f in h.faces if max(f) < 13380]
        s.N = s.normals(s.V, s.F); s.body = BVHTree.FromPolygons([Vector(v) for v in s.V], [tuple(map(int, f)) for f in s.F]); s.trees = [s.body]
        s.main = [max(w, key=w.get) if w else 'head' for w in h.W[:13380]]; s.trunk = BVHTree.FromPolygons([Vector(v) for v in s.V], [tuple(map(int, f)) for f in s.F if not any(s.main[i].startswith(('upperarm', 'forearm', 'hand')) for i in f)])
        s.head = h.joint('head', 0); s.top = Vector((0, s.V[:, 1][s.V[:, 2] > s.V[:, 2].max() - .02].mean(), s.V[:, 2].max()))
        s.main = [max(w, key=w.get) if w else 'head' for w in h.W[:13380]]
    def normals(s, V, F):
        N = np.zeros_like(V); 
        for f in F: a, b, c = V[f[0]], V[f[1]], V[f[2]]; n = np.cross(b - a, c - a); N[list(f)] += n
        return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    def add(s, V, F, col, mat, W, uv=None, fuv=None, solid=True):
        """col: hex, function of the point, or per-vertex list. W: bone name or per-vertex weights."""
        if mat == 'hairball': base = col; col = (lambda p: _groom.dye(base(p))) if callable(base) else [_groom.dye(q) for q in base] if isinstance(base, list) else _groom.dye(base)
        V = [Vector(v) for v in V]; art = loom(col, V) if callable(col) and mat == 'cloth' else None
        if callable(col) and not art and uv is None and mat not in ('fur', 'hair', 'hairball') and len(F) < 5200:
            # A border or a stripe needs more points than the cut has, or it smears from one to the next.
            F = [tuple(int(i) for i in f) for f in F]; seen = [lin(col(v)) for v in V]; step = sum(1 for f in F for a, b in zip(f, f[1:] + f[:1]) if sum(abs(x - y) for x, y in zip(seen[a], seen[b])) > .12)
            W = [{W: 1.}] * len(V) if isinstance(W, str) else W
            for _ in range(0 if step < 40 else 3 if len(F) < 260 else 2 if len(F) < 1100 else 1): V, F, W = s.split(V, F, W)
        if art: mat, col = art[0], None
        C = art[1] if art else [lin(col(v)) for v in V] if callable(col) else ([lin(c) for c in col] if isinstance(col, list) and len(col) == len(V) else [lin(col)] * len(V))
        W = [{W: 1.}] * len(V) if isinstance(W, str) else W; F = [tuple(int(i) for i in f) for f in F]
        s.parts.append((V, F, C, mat, W, uv, fuv))
        if solid and mat not in ('hair', 'hairball'): s.trees.append(BVHTree.FromPolygons(V, F))
        return len(s.parts) - 1
    # ---- tailoring
    def shell(s, sel, d, col, mat='cloth', smooth=2, fold=0., hide=True, thick=True, n=None, grow=None, fine=None, relief=None):
        """Cloth grown off the body wherever sel(point, main bone) holds."""
        ok = [bool(sel(Vector(s.V[i]), s.main[i])) for i in range(13380)]; F = [f for f in s.F if all(ok[i] for i in f)]
        if not F: return
        ids = sorted({int(i) for f in F for i in f}); m = {v: k for k, v in enumerate(ids)}; V = s.V[ids].copy(); N = s.N[ids].copy(); G = [[m[int(i)] for i in f] for f in F]
        nb = [set() for _ in ids]; cnt = {}
        for f in G:
            for a, b in zip(f, f[1:] + f[:1]): nb[a].add(b); nb[b].add(a); e = (min(a, b), max(a, b)); cnt[e] = cnt.get(e, 0) + 1
        edge = [e for e, c in cnt.items() if c == 1]; rim = {i for e in edge for i in e}
        V += N * d
        for _ in range(smooth):
            Q = V.copy()
            for i, q in enumerate(nb):
                if i in rim: q = [x for x in q if x in rim] or q
                a = V[list(q)].mean(0); Q[i] = V[i] * .4 + a * .6
            V = Q
        for _ in range(11):  # draw the hem into a clean line
            Q = V.copy()
            for i in rim:
                q = [x for x in nb[i] if x in rim and cnt.get((min(i, x), max(i, x))) == 1]
                if len(q) == 2: Q[i] = V[i] * .5 + (V[q[0]] + V[q[1]]) * .25
            V = Q
        base = s.V[ids]; gap = ((V - base) * N).sum(1); V += N * np.maximum(0, d * .75 - gap)[:, None]
        if grow: V = np.array([Vector(v) + Vector(nn) * grow(Vector(v)) for v, nn in zip(V, N)])
        if fold:
            for i, v in enumerate(V): a = atan2(v[0], -v[1]); V[i] += N[i] * fold * (sin(v[2] * 46 + 5 * sin(a * 3)) * .5 + sin(v[2] * 23 + a * 9) * .5)
        W = [s.h.W[i] for i in ids]; P = [Vector(v) for v in V]
        if thick:  # turn the hem in
            k = len(P); back = {}
            for i in rim: back[i] = len(P); P.append(Vector(base[i]) + Vector(N[i]) * .001); W.append(W[i])
            G2 = []
            for f in G:
                for a, b in zip(f, f[1:] + f[:1]):
                    if cnt[(min(a, b), max(a, b))] == 1: G2.append((b, a, back[a], back[b]))
            G = G + G2
        if hide: s.hide |= {tuple(map(int, f)) for f in F}
        for _ in range(fine or 0): P, G, W = s.split(P, G, W)
        if relief:
            N2 = s.normals(np.array(P), G); P = [p + Vector(n) * relief(p) for p, n in zip(P, N2)]
        return s.add(P, G, col, mat, W)
    def split(s, P, G, W):
        """Each face into four, the new points eased onto the curve of the cloth."""
        nn = s.normals(np.array(P), G); P = list(P); W = list(W); mid = {}; out = []
        def half(a, b):
            k = (min(a, b), max(a, b))
            if k not in mid:
                d = P[b] - P[a]; na, nb = Vector(nn[a]), Vector(nn[b]); lift = (na * -(d.dot(na)) + nb * d.dot(nb)) * -.125 if na.dot(nb) > .5 else Vector(); w = {}
                for q in (W[a], W[b]):
                    for g, x in q.items(): w[g] = w.get(g, 0) + x * .5
                mid[k] = len(P); P.append((P[a] + P[b]) / 2 + lift); W.append(w)
            return mid[k]
        for f in G:
            if len(f) != 4 or len(set(f)) < 4: out.append(f); continue
            a, b, c, d = f; e = [half(a, b), half(b, c), half(c, d), half(d, a)]; w = {}
            for i in e:
                for g, x in W[i].items(): w[g] = w.get(g, 0) + x * .25
            m = len(P); P.append(sum((P[i] for i in e), Vector()) / 4); W.append(w); out += [(a, e[0], m, e[3]), (e[0], b, e[1], m), (m, e[1], c, e[2]), (e[3], m, e[2], d)]
        return P, out, W
    def radius(s, a, z, cy=0., cx=0., first=0.):
        """Outer surface distance from the vertical axis at an angle (0 = front)."""
        d = Vector((sin(a), -cos(a), 0)); o = Vector((cx, cy, z)); best = first
        for t in s.trees:
            p = o + d * 1.2; hit = t.ray_cast(p, -d, 1.2)
            if hit[0]: best = max(best, (hit[0] - o).length)
        return best
    def torso(s, a, z, cy=0.):
        """As radius, but blind to the arms."""
        d = Vector((sin(a), -cos(a), 0)); o = Vector((0, cy, z)); r = 0; p = o + d * .001; e = 0
        lim = .24
        while True:
            hit = s.trunk.ray_cast(p, d, lim - e)
            if not hit[0]: break
            r = (hit[0] - o).length; e = r + .002; p = o + d * e
            if e > lim: break
            if r > .08: break
        return max(r, .07)
    def loop(s, z, d, n=48, cy=0., fn=None): return [((fn or s.torso)(tau * i / n, z, cy) + d) for i in range(n)]
    def rings(s, R, col, mat='cloth', W='hips', cy=0., cx=0., close=True, cap=False, thick=.0):
        """R: list of (z, [radius per angle], cx, cy) from top to bottom."""
        n = len(R[0][1]); V = []; F = []; X = []
        for q in R:
            z, r = q[0], q[1]; ox = q[2] if len(q) > 2 else cx; oy = q[3] if len(q) > 3 else cy
            for i in range(n): a = tau * i / n; V.append(Vector((ox + sin(a) * r[i], oy - cos(a) * r[i], z + (q[4](a) if len(q) > 4 and q[4] else 0))))
        for j in range(len(R) - 1):
            for i in range(n):
                if not close and i == n - 1: continue
                k = (i + 1) % n; F.append((j * n + i, (j + 1) * n + i, (j + 1) * n + k, j * n + k))
        if cap: V.append(Vector((R[0][2] if len(R[0]) > 2 else cx, R[0][3] if len(R[0]) > 3 else cy, R[0][0]))); F += [(len(V) - 1, i, (i + 1) % n) for i in range(n)]
        if thick: F += [tuple(reversed(f)) for f in F]
        w = W if isinstance(W, str) or isinstance(W, list) else [W(v) for v in V]
        return s.add(V, F, col, mat, w)
    def cuts(s, col, z0, z1, steps, r=.2):
        """Heights for the rows of a hanging, with a close pair wherever the colour changes so that trims have clean edges."""
        T = [j / steps for j in range(steps + 1)]
        if not callable(col): return T
        LOOM['ask'] = False; near = set()
        for a in (.35, 2.2):
            q = [lin(col(Vector((sin(a) * r, -cos(a) * r, z0 + (z1 - z0) * i / 400)))) for i in range(401)]; e = [i for i in range(400) if sum(abs(x - y) for x, y in zip(q[i], q[i + 1])) > .12]
            if len(e) <= 6: near |= set(e)
        LOOM['ask'] = None
        for i in sorted(near): t = (i + .5) / 400; T = [x for x in T if abs(x - t) > .006 or x in (0., 1.)] + [max(0., t - .0022), min(1., t + .0022)]
        return sorted(set(T))
    def skirt(s, z0, z1, flare, col, folds=14, amp=.018, d=.012, mat='cloth', steps=22, open=0., cy=.0, W=None, square=0., pinch=0.):
        """A hanging skirt or gown from the waist to the hem, falling clear of the legs."""
        n = 128; R = []; keep = [0] * n; r0 = s.r.random() * 9
        rows = s.cuts(col, z0, z1, steps + 4); steps = len(rows) - 1
        for t in rows:
            z = z0 + (z1 - z0) * t; row = []
            raw = [s.torso(tau * i / n, z, cy) if z > s.h.joint('upperleg01.L').z - .02 else s.leg(tau * i / n, z, cy) for i in range(n)]
            for i in range(n): keep[i] = max(keep[i] * .999, raw[i])
            sm = [max(keep[i], (keep[i - 3] + keep[(i + 3) % n] + keep[i - 7] + keep[(i + 7) % n] + keep[i - 12] + keep[(i + 12) % n]) / 6) for i in range(n)]
            for i in range(n):
                a = tau * i / n; f = sin(a * folds + r0 + 1.3 * sin(a * 3 + t * 1.5)); f = f * .6 + .4 * sin(a * folds * 1.7 + 3 * r0); row.append(sm[i] + d + flare * t ** (1 + pinch) * (1 + square * abs(sin(a)) ** 1.5) + amp * (.25 + t) * f)
            R.append((z, row, 0, cy))
        w = W or (lambda v: {'hips': 1.} if v.z < z0 - .1 else {'hips': .5 + .5 * min(1, (z0 - v.z) / .1), 'spine': .5 - .5 * min(1, (z0 - v.z) / .1)})
        if open:
            V = []; F = []; m = 100
            for z, row, ox, oy in R:
                for i in range(m + 1): a = open / 2 + (tau - open) * i / m; q = a / tau * n; k = int(q) % n; f = q % 1; r = row[k] * (1 - f) + row[(k + 1) % n] * f; V.append(Vector((sin(a) * r, oy - cos(a) * r, z)))
            for j in range(steps):
                for i in range(m): b = j * (m + 1) + i; F.append((b, b + m + 1, b + m + 2, b + 1))
            F += [tuple(reversed(f)) for f in F]; return s.add(V, F, col, mat, [w(v) for v in V])
        return s.rings(R, col, mat, w)
    def leg(s, a, z, cy):
        d = Vector((sin(a), -cos(a), 0)); o = Vector((0, cy, z)); hit = s.trunk.ray_cast(o + d * .33, -d, .33); return (hit[0] - o).length if hit[0] else .05
    def sleeve(s, side, r0, r1, t0, t1, col, mat='cloth', drop=0., folds=7, amp=.006, lining=None, steps=16):
        """A sleeve along the arm. t runs 0 shoulder, 1 elbow, 2 wrist. drop hangs the lower edge down."""
        # Cut close: a sleeve opens a little toward the hand and is faced shut round the wrist, so it never gapes or swings through the body.
        loose = r1 > .1; r1 = min(r1, r0 * .55 + .04 if t1 > 1.4 else r0 + .012); drop = min(drop, .022); t1 = max(t1, 1.74) if loose and t1 > 1.15 and mat == 'cloth' else t1
        S = s.h.joint('upperarm01.' + side); E = s.h.joint('lowerarm01.' + side); Q = s.h.joint('wrist.' + side); n = 28; V = []; F = []; W = []; uv = []; U = []; L = (E - S).length + (Q - E).length; flat = 1 - .5 * min(1, drop / .3)
        t0 = max(t0, -.1)
        for j in range(steps + 1):
            t = t0 + (t1 - t0) * j / steps; c = S.lerp(E, t) if t < 1 else E.lerp(Q, t - 1); ax = ((E - S).normalized().lerp((Q - E).normalized(), min(1, max(0, (t - .8) / .4)))).normalized(); u = Vector((0, -1, 0)); u = (u - ax * u.dot(ax)).normalized(); v = ax.cross(u); r = r0 + (r1 - r0) * (j / steps) ** 1.3; r *= 1 if j > 2 or t0 > .02 else (.55, .84, .96)[j]; k = min(1, max(0, (t - .82) / .36))
            for i in range(n):
                a = tau * i / n; uv.append((a * .5 * (r0 + r1), t * .5 * L)); g = r * (1 + amp / max(r, .01) * sin(folds * a + t * 5)); back = max(0, -cos(a)); V.append(c + u * cos(a) * g + v * sin(a) * g * (1 - (1 - flat) * (j / steps) ** .8) - u * back * drop * (j / steps) ** 1.5 + ax * back * drop * .35 * (j / steps) ** 2)
                w = {'upperarm.' + side: 1 - k, 'forearm.' + side: k}
                if t < .15: w = {'clav.' + side: .5 - 3 * t, 'upperarm.' + side: .5 + 3 * t} if t > 0 else {'clav.' + side: .5, 'upperarm.' + side: .5}
                W.append({a: b for a, b in w.items() if b > 0})
        for j in range(steps):
            for i in range(n): k = (i + 1) % n; F.append((j * n + i, j * n + k, (j + 1) * n + k, (j + 1) * n + i)); e = 0 if k else n; U.append((j * n + i, ~(j * n) if e else j * n + k, ~((j + 1) * n) if e else (j + 1) * n + k, (j + 1) * n + i))
        # The seam closes on a second set of coordinates one turn further round.
        c = len(uv); uv += [(x + tau * .5 * (r0 + r1), y) for x, y in uv]; U = [tuple(i if i >= 0 else c + ~i for i in f) for f in U]
        s.add(V, F, col, mat, W, uv, U); s.add([v for v in V], [tuple(reversed(f)) for f in F], lining or col, mat, W, uv, [tuple(reversed(f)) for f in U], solid=False)
        ring = V[-n:]; c = sum(ring, Vector()) / n; hem = [c + (v - c) * k + ax * o for k, o in ((1.015, .004), (1.04, -.012), (1.03, -.03), (.9, -.016), (.45, -.03)) for v in ring]; k = max(0, min(1, (t1 - .82) / .36))
        s.add(hem, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(4) for i in range(n)] + [((j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n, j * n + i) for j in range(4) for i in range(n)], lining or col, mat, [W[-1]] * len(hem), solid=False)
    def cloak(s, z0, z1, spread, col, mat='cloth', arc=2.2, folds=15, amp=.022, d=.03, lining=None, top=None):
        """Falls from the shoulders and down the back; arc is the half angle it wraps round from behind."""
        n = 96; rows = s.cuts(col, z0, z1, 26); m = len(rows) - 1; V = []; F = []; W = []; keep = [0] * (n + 1); uv = []
        for t in rows:
            z = z0 + (z1 - z0) * t
            for i in range(n + 1):
                u = i / n * 2 - 1; a = pi + u * arc; ca = z + (0 if t > 0 else 0)
                r = s.radius(a, max(z, .5), .0) if z > .75 else 0; keep[i] = max(keep[i], min(r, .34)); 
            sm = [sum(keep[max(0, min(n, i + q))] for q in range(-6, 7)) / 13 for i in range(n + 1)]
            for i in range(n + 1):
                u = i / n * 2 - 1; a = pi + u * arc * (1 - .16 * t); f = sin(u * folds * 1.6 + 1.1 * sin(t * 2.2 + u * 3)); r = max(sm[i], keep[i] * .97) + d + spread * t + amp * (.15 + t) * f
                V.append(Vector((sin(a) * r, -cos(a) * r, z))); uv.append((u * arc * .3, z)); k = min(1, max(0, (z0 - z) / .3)); W.append({'chest': 1 - .6 * k, 'hips': .6 * k} if k > 0 else {'chest': 1.})
        for j in range(m):
            for i in range(n): b = j * (n + 1) + i; F.append((b, b + 1, b + n + 2, b + n + 1))
        s.add(V, [tuple(reversed(f)) for f in F], col, mat, W, uv, [tuple(reversed(f)) for f in F]); s.add([v + Vector((v.x, v.y, 0)).normalized() * -.004 for v in V], F, lining or col, mat, W, uv, F, solid=False)
    def ribbon(s, path, w, col, mat='cloth', d=.008, thick=.004, bone=None, n=40, folds=0, cy=0.):
        """Lay a band over everything already worn. path: (angle, z, optional width factor)."""
        P = [(p + (1,))[:3] for p in path]; V = []; F = []; W = []; m = 10
        def cr(t):
            x = t * (len(P) - 1); i = min(int(x), len(P) - 2); f = x - i; q = [P[max(0, i - 1)], P[i], P[i + 1], P[min(len(P) - 1, i + 2)]]
            return [.5 * (2 * q[1][k] + (q[2][k] - q[0][k]) * f + (2 * q[0][k] - 5 * q[1][k] + 4 * q[2][k] - q[3][k]) * f * f + (3 * q[1][k] - q[0][k] - 3 * q[2][k] + q[3][k]) * f ** 3) for k in range(3)]
        def at(a, z, e): r = max(.03, s.radius(a, z, cy)); return Vector((sin(a) * (r + e), cy - cos(a) * (r + e), z)), r
        for j in range(n + 1):
            t = j / n; a, z, k = cr(t); a2, z2, _ = cr(min(1, t + .01)); a1, z1, _ = cr(max(0, t - .01)); p, r = at(a, z, 0); ta, tz = (a2 - a1) * r, z2 - z1; l = hypot(ta, tz) or 1; na, nz = -tz / l, ta / l
            for i in range(m + 1):
                e = (i / m - .5) * w * k; q, _ = at(a + na * e / r, z + nz * e, d + thick * (1 - (2 * i / m - 1) ** 6) + (.007 * sin(i / m * folds * pi * 2 + t * 3) if folds else 0)); V.append(q)
                if bone: W.append({bone: 1.})
                else: h = s.h.joint('spine03').z; g = min(1, max(0, (q.z - h + .1) / .2)); W.append({x: y for x, y in (('chest', g), ('hips', 1 - g)) if y > 0})
        for j in range(n):
            for i in range(m): b = j * (m + 1) + i; F += [(b, b + 1, b + m + 2, b + m + 1), (b, b + m + 1, b + m + 2, b + 1)]
        return s.add(V, F, col, mat, W)
    # ---- regalia
    def headloop(s, z, d=0., n=40):
        """Outline of the skull at a height, so crowns sit on the head."""
        c = s.top.y; return [max(.03, s.skull(tau * i / n, z, c)) + d for i in range(n)], c
    def skull(s, a, z, cy):
        d = Vector((sin(a), -cos(a), 0)); o = Vector((0, cy, z)); hit = s.body.ray_cast(o + d * .2, -d, .2); r = (hit[0] - o).length if hit[0] else .03
        r = min(r, .090 if abs(sin(a)) > .75 else .125)
        # Headgear closes on the hair where there is any, and on the brow where there is none.
        k = len(s.parts)
        if s.__dict__.get('wig', (None,))[0] != k:
            L = [q for q in s.parts if q[3].startswith('Hair')]; V = []; F = []
            for q in L: b = len(V); V += q[0]; F += [tuple(b + i for i in f) for f in q[1]]
            s.wig = (k, BVHTree.FromPolygons(V, F) if F else None)
        if s.wig[1]:
            h2 = s.wig[1].ray_cast(o + d * .16, -d, .13)
            if h2[0]: r = max(r, min(r + .009, (h2[0] - o).length))
        return r - .0115  # every pattern adds its own ease on top of this; together they come to a few millimetres
    def crown(s, rows, col, mat='metal', cap=False, n=40, lift=None, cy=0., bone='head'):
        """rows: (height above the brow line, growth, optional scale). Follows the skull at the brow."""
        z = s.brow; base, c = s.headloop(z, 0, n); R = []
        base = [(base[i - 1] + base[i] + base[(i + 1) % n]) / 3 for i in range(n)]
        for q in rows: k = q[2] if len(q) > 2 else 1; R.append((z + q[0], [b * k + max(q[1], (.0145 if k > .9 and q[0] < .05 else q[1])) for b in base], 0, c + cy + (q[3] if len(q) > 3 else 0), lift))
        R.sort(key=lambda q: -q[0]) if not any(len(q) > 4 for q in rows) else None
        return s.rings(R, col, mat, bone, cap=cap, thick=1)
    def neckband(s, z0, z1, ease, col, mat='cloth', flare=.0, dip=.012, n=48, split=0.):
        """A band that stands round the neck as it is, lower under the chin. split opens it at the front, in radians."""
        R = []; rows = 5; ch = s.h.joint('jaw', 1).z if 0 else s.mouth.z - .052
        for j in range(rows):
            t = j / (rows - 1); z = z1 + (z0 - z1) * t; f = s.trunk.ray_cast(Vector((0, -.4, min(z, ch - .012))), Vector((0, 1, 0)))[0]; b = s.trunk.ray_cast(Vector((0, .4, z)), Vector((0, -1, 0)))[0]; cy = ((f.y if f else -.08) + (b.y if b else .05)) / 2; L = []
            for i in range(n):
                a = tau * i / n; d = Vector((sin(a), -cos(a), 0)); h = s.trunk.ray_cast(Vector((0, cy, z)) + d * .3, -d, .3)[0]; L.append(min(.092, (h - Vector((0, cy, z))).length if h else .062))
            for _ in range(3): L = [(L[i - 1] + L[i] + L[(i + 1) % n]) / 3 for i in range(n)]
            R.append((z, [q + ease + flare * (1 - t) for q in L], 0, cy, lambda a, t=t: -dip * (1 - t) * max(0, cos(a)) ** 2))
        for i in range(1, rows): R[i] = (R[i][0], [max(x, y - .012) for x, y in zip(R[i][1], R[i - 1][1])], *R[i][2:])
        k = s.rings(R, col, mat, 'neck', thick=1)
        if split:
            V, F, *rest = s.parts[k]; keep = [f for f in F if any(abs(atan2(V[i].x, -(V[i].y - R[0][3]))) > split for i in f)]; s.parts[k] = (V, keep, *rest)
        return k
    @property
    def brow(s): return s.h.joint('eye.L').z + .042
    def tube(s, pts, rad, col, mat='metal', bone='head', n=8, fine=4, flat=1., W=None):
        P = [Vector(p) for p in pts]; R = [rad] * len(P) if isinstance(rad, (int, float)) else list(rad)
        if mat == 'hairball' and len(P) > 1 and n >= 8 and W is None and sum((b - a).length for a, b in zip(P, P[1:])) > 9 * max(R): return s.braid(P, R, col, bone)
        if len(P) > 2:
            Q = []; T = []
            for i in range(len(P) - 1):
                a, b, c, e = P[max(0, i - 1)], P[i], P[i + 1], P[min(len(P) - 1, i + 2)]
                for k in range(fine): f = k / fine; Q.append(.5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - e) * f * f + (3 * b - a - 3 * c + e) * f ** 3)); T.append(R[i] + (R[i + 1] - R[i]) * f)
            P, R = Q + [P[-1]], T + [R[-1]]
        V = []; F = []; u = None
        for i, p in enumerate(P):
            t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
            if u is None and flat < 1: u = t.cross(Vector((p.x, p.y - .01, .001)))  # flat pieces lie against the body
            u = (u - t * u.dot(t)).normalized() if u is not None else t.orthogonal().normalized(); v = t.cross(u)
            for k in range(n): a = tau * k / n; V.append(p + u * cos(a) * R[i] + v * sin(a) * R[i] * flat)
        for i in range(len(P) - 1):
            for k in range(n): j = (k + 1) % n; F.append((i * n + k, i * n + j, (i + 1) * n + j, (i + 1) * n + k))
        F += [tuple(range(n))[::-1], tuple((len(P) - 1) * n + k for k in range(n))]
        return s.add(V, F, col, mat, [W(v) for v in V] if W else bone, solid=False)
    def braid(s, P, R, col, bone):
        """A plait: three strands that cross over one another down the path, and a loose tuft at the end."""
        Q = []; T = []
        for i in range(len(P) - 1):
            a, b, c, e = P[max(0, i - 1)], P[i], P[i + 1], P[min(len(P) - 1, i + 2)]; m = max(3, int((c - b).length / .012))
            for k in range(m): f = k / m; Q.append(.5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - e) * f * f + (3 * b - a - 3 * c + e) * f ** 3)); T.append(R[i] + (R[i + 1] - R[i]) * f)
        Q.append(P[-1]); T.append(R[-1]); run = 0.; paths = [[], [], []]
        for i, p in enumerate(Q):
            t = (Q[min(i + 1, len(Q) - 1)] - Q[max(i - 1, 0)]).normalized(); u = t.cross(Vector((0, -1, .02))).normalized(); v = t.cross(u); r = max(T[i], .003); run += (p - Q[i - 1]).length / r if i else 0
            for k in range(3): a = run * .62 + tau * k / 3; paths[k].append((p + u * sin(a) * r * .62 + v * sin(2 * a) * r * .34, r * .62))
        for k, q in enumerate(paths): c = lin(col); s.tube([x[0] for x in q], [x[1] for x in q], tuple(x * (.9 + .1 * k) for x in c), 'hairball', bone, 7, 1, W=lambda p: {bone: 1.})
        return len(s.parts) - 1
    def ball(s, c, r, col, mat='metal', bone='head', n=12, m=8, rot=None):
        r = (r, r, r) if isinstance(r, (int, float)) else r; V = []; F = []; c = Vector(c)
        for j in range(m + 1):
            for i in range(n): a = tau * i / n; b = pi * j / m; q = Vector((sin(b) * cos(a) * r[0], sin(b) * sin(a) * r[1], cos(b) * r[2])); V.append(c + (rot @ q if rot else q))
        for j in range(m):
            for i in range(n): k = (i + 1) % n; F.append((j * n + i, (j + 1) * n + i, (j + 1) * n + k, j * n + k))
        return s.add(V, F, col, mat, bone, solid=False)
    def plate(s, outline, col, mat, bone, depth, place):
        """A cut-out shape, thickened. place maps (x, y, layer) to space."""
        n = len(outline); V = [place(x, y, 0) for x, y in outline] + [place(x, y, depth) for x, y in outline]; F = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
        F += [tuple(reversed(f)) for f in F]; return s.add(V, F, col, mat, bone, solid=False)
    def tuft(s, roots, col, mat='hair', bone='head', length=.05, wide=.006, fall=.6, curl=.0, seg=3, W=None):
        """Locks of hair, fur or feathers: roots are (point, direction). Neighbours bend together, as combed hair does."""
        if mat == 'hair' and wide >= .0055 and bone == 'head': return s.lay_locks(roots, col, length, wide, fall, curl, bone, W)
        if mat == 'hair': base = col; col = (lambda p: _groom.dye(base(p))) if callable(base) else _groom.dye(base)
        V = []; F = []; C = []; X = []; fine = mat == 'hair' and wide > .002
        if fine:
            seg = 4; curl = min(curl, .5) * .5; roots = list(roots)
            if len(roots) > 3200: wide *= (len(roots) / 3200) ** .5; roots = s.r.sample(roots, 3200)  # past this only the file grows
        hub = Vector((0, s.top.y, s.top.z - .1))
        for p, d in roots:
            p = Vector(p); d = Vector(d).normalized()
            if fine and bone == 'head' and W is None and p.z > hub.z:
                o = (p - hub).normalized(); d = d - o * (d.dot(o) * .72) + Vector((0, -.3, -.12)) + Vector((o.y, -o.x, 0)) * .25 * sin(p.x * 38 + p.y * 24); d.normalize()
            k = s.r.uniform(.88, 1.12) if fine else s.r.uniform(.75, 1.25); side = d.cross(Vector((0, 0, 1))); side = side.normalized() if side.length > .1 else Vector((1, 0, 0)); side = Quaternion(d, s.r.uniform(-.35, .35) if fine else s.r.uniform(-.7, .7)) @ side; c = lin(col(p) if callable(col) else col)
            shade = 1 + .1 * sin(p.x * 210 + p.z * 60) + s.r.uniform(-.06, .06) if fine else s.r.uniform(.78, 1.2); c = tuple(min(1, x * shade) for x in c); b = len(V); q = p.copy(); e = d.copy(); L = length(p) if callable(length) else length
            for j in range(seg + 1):
                t = j / seg; w = wide * (1 - t ** (2.4 if fine else 1.6) * .92) * (.7 + .5 * sin(pi * min(1, t + .2))); up = e.cross(side).normalized(); V += [q - side * w, q + side * w, q + up * w * (.45 if fine else .7)]; C += [tuple(x * ((.78 + .3 * t) if fine else (.7 + .45 * t)) for x in c)] * 3; X += [W(p) if W else {bone: 1.}] * 3
                if fine: g = Vector((sin(p.z * 95 + p.x * 41 + t * 3.4), sin(p.x * 83 + p.z * 37 + t * 2.7 + 1), 0)) * curl + Vector((s.r.uniform(-1, 1), s.r.uniform(-1, 1), 0)) * curl * .18
                else: g = Vector((s.r.uniform(-1, 1) * curl, s.r.uniform(-1, 1) * curl, 0))
                e = (e + g * (3 / seg) + Vector((0, 0, -fall / seg))).normalized(); q = q + e * L * k / seg
            for j in range(seg):
                for i in range(3): i2 = (i + 1) % 3; F.append((b + j * 3 + i, b + j * 3 + i2, b + j * 3 + 3 + i2, b + j * 3 + 3 + i))
        s.parts.append(([Vector(v) for v in V], F + ([] if getattr(s, 'single', False) else [tuple(reversed(f)) for f in F]), C, mat, X, None, None))
    def scatter(s, sel, n, jitter=1.):
        """Random points with normals on the bare body."""
        F = [f for f in s.F if all(sel(Vector(s.V[i])) for i in f)]; out = []
        if not F: return out
        ar = np.array([np.linalg.norm(np.cross(s.V[f[1]] - s.V[f[0]], s.V[f[2]] - s.V[f[0]])) for f in F]); ar /= ar.sum(); c = np.cumsum(ar)
        for _ in range(n): f = F[min(len(F) - 1, int(np.searchsorted(c, s.r.random())))]; w = [s.r.random() for _ in range(4)]; t = sum(w); out.append((Vector(sum(s.V[i] * x for i, x in zip(f, w)) / t), Vector(s.N[list(f)].mean(0))))
        return out
    def beard(s, col, length=.04, n=1500, low=0., full=True, moustache=True):
        """Locks rooted over the jaw, chin and lip."""
        e = s.h.joint('eye.L'); mo = s.mouth; ear = s.V[:, 0][s.V[:, 2] > e.z].max()
        def on(p):
            if p.y > s.top.y + .005: return False
            if p.z > mo.z + .017: return full and abs(p.x) > .05 and p.z < e.z - .012 and p.y > mo.y + .052 + max(0, .03 - (p.z - mo.z - .017)) * .4
            if p.z < mo.z - .085 - low: return False
            if abs(p.x) < .034 and abs(p.z - mo.z) < .0125: return False
            if abs(p.x) < .034 and p.z > mo.z: return moustache
            if p.z > mo.z - .012 and abs(p.x) < .04 and not moustache: return False
            return full and p.z < mo.z + .02 - max(0, .055 - abs(p.x)) * .9 or (not full and abs(p.x) < .024 and p.z < mo.z - .02)
        R = [(p, (n0 * (.55 if p.z < mo.z + .012 else .22) + Vector((p.x * (2 if p.z < mo.z + .012 else .3), -.12 if p.z < mo.z + .012 else .1, -.95))).normalized()) for p, n0 in s.scatter(on, int(n * 1.9))]
        # Toward its border a beard thins, shortens and shows skin, instead of stopping at a line.
        ways = [Vector((cos(a) * .011, 0, sin(a) * .011)) for a in (0, .8, 1.57, 2.36, 3.14, 3.93, 4.71, 5.5)]; deep = lambda p: sum(bool(on(p + w)) for w in ways) / 8
        for_ = {}; keep = []
        for p, d in R:
            k = deep(p)
            if s.r.random() < .12 + .95 * k * k: for_[(p.x, p.y, p.z)] = .4 + .6 * k; keep.append((p, d))
        R = keep; s.shade = (on, col, deep)  # the skin beneath takes the colour, so no gap shows
        lay = s.lay_locks if length > .024 else s.tuft
        if lay == s.lay_locks: R = s.r.sample(R, min(len(R), 1000))
        lay(R, col, length=lambda p: length * (.35 + .65 * min(1, max(0, (mo.z + .01 - p.z) / .05))) * (1 if p.z < mo.z else .38) * for_.get((p.x, p.y, p.z), 1), wide=.0034, fall=.5, curl=.1, W=lambda p: {'jaw': 1.} if p.z < mo.z else {'head': 1.})
        if moustache: s.moustache(col, max(.016, min(.032, .012 + length * .28)))
    def moustache(s, col, length=.022, n=520):
        """Hair of the whole upper lip, parted under the nose and combed out and down over the corners of the mouth."""
        mo = s.mouth; half = .036
        def lip(p): x = abs(p.x); return .0012 < x < half and mo.z + .0035 - .30 * max(0, x - .018) < p.z < mo.z + .0195 - .34 * max(0, x - .012) and p.y < s.top.y - .03
        R = [(p, (n0 * .32 + Vector(((1 if p.x > 0 else -1) * (.75 + 9 * abs(p.x)), -.05, -.62 - 8 * abs(p.x)))).normalized()) for p, n0 in s.scatter(lip, n)]
        s.tuft(R, col, length=lambda p: length * (.45 + .75 * min(1, abs(p.x) / .028)), wide=.0036, fall=.55, curl=.06)
    @property
    def mouth(s):
        """The parting of the lips: the hollow between the two fullest points under the nose."""
        if 'lips' not in s.__dict__:
            e = s.h.joint('eye.L'); c = e.z - .064 * (1 if s.h.sex == 'm' else .95); d = Vector((0, 1, 0)); best = None; cast = lambda z: s.body.ray_cast(Vector((.004, -.4, z)), d)[0]
            zs = [c + (i - 20) * .0008 for i in range(41)]; Y = [(cast(z) or Vector((0, 0, z))).y for z in zs]
            for i in range(5, 36):
                dip = min(Y[i] - min(Y[max(0, i - 12):i]), Y[i] - min(Y[i + 1:i + 13])) - .05 * abs(zs[i] - c)
                if Y[i] < 0 and (best is None or dip > best[0]): best = (dip, zs[i])
            z = best[1] if best and best[0] > .0006 else c; s.lips = Vector((0, min(Y[max(0, zs.index(z) - 8):zs.index(z) + 8]) if z in zs else -.1, z))
        return s.lips
    def stubble(s): pass
    def face(s, name, dye=None, mat='hair', lift=0.):
        V, F, uv, U, W, meta = s.h.proxy(name); tex = meta.get('material', {}); 
        if name.startswith('eyelashes'):  # the lower lashes are left to the paint: drawn, they scratch
            e = s.h.joint('eye.L').z; keep = [i for i, f in enumerate(F) if sum(V[k][2] for k in f) / len(f) > e - .0015]; F = [F[i] for i in keep]; U = [U[i] for i in keep]
        if lift: V = V + np.array([0, 0, lift])
        if name.startswith('hair_') and 'bangs' not in name:  # keep locks clear of the eyes
            e = s.h.joint('eye.L'); ok = lambda f: not any(V[i][1] < s.top.y - .062 and V[i][2] < e.z + .036 and abs(V[i][0]) < .072 for i in f)
            keep = [i for i, f in enumerate(F) if ok(f)]; F = [F[i] for i in keep]; U = [U[i] for i in keep]
        s.parts.append(([Vector(v) for v in V], [tuple(f) for f in F], [_groom.dye(dye) if dye and name.startswith('eyebrow') else lin(dye or 'ffffff')] * len(V), mat, W, uv, U))
    def bristle(s, name, col, n=130, length=.0105):
        """Hairs along the brow, sweeping up from the nose and out to the temple."""
        V, F, uv, U, W, meta = s.h.proxy(name); V = np.array(V); R = []; E = {}
        ar = np.array([np.linalg.norm(np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]])) for f in F]); c = np.cumsum(ar / ar.sum()); xs = np.abs(V[:, 0]); lo, hi = xs.min(), xs.max()
        for _ in range(n * 2):
            f = F[min(len(F) - 1, int(np.searchsorted(c, s.r.random())))]; w = np.array([s.r.random() for _ in f]) + .05; w /= w.sum(); p = (V[list(f)] * w[:, None]).sum(0); u = (abs(p[0]) - lo) / (hi - lo)
            z = V[np.abs(np.abs(V[:, 0]) - abs(p[0])) < .004][:, 2]; mid = (z.min() + z.max()) / 2 if len(z) else p[2]; p[2] = mid + (p[2] - mid) * .62  # the texture's margin is bare
            q = 1 if p[0] > 0 else -1; p = Vector(p) + Vector((0, -.0012, 0)); E[tuple(p)] = 'brow.' + ('L' if q > 0 else 'R'); R.append((p, Vector((q * (.8 + .5 * u), -.02 + .3 * u, .55 - .75 * u))))
        s.tuft(R, col, length=length, wide=.0008, fall=.1, curl=.03, seg=2, W=lambda p: {'brow.' + ('L' if p.x > 0 else 'R'): 1.})
    def garment(s, name, col, mat='cloth', keep=lambda p: True, grow=0.):
        V, F, uv, U, W, meta = s.h.proxy(name); F2 = [f for f in F if all(keep(Vector(V[i])) for i in f)]
        if grow: N = s.normals(np.array(V), [f[:4] for f in F]); V = V + N * grow
        s.add(V, [tuple(f) for f in F2], col, mat, W); _, a = pack(f'proxies/{name}.pack'); return V
