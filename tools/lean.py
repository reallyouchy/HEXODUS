"""Makes finished figures and halls light to ship, without changing how they look.
Only the points of a face that ever move stay in the mesh that carries the expressions: Godot keeps a whole copy of
that mesh for each of the fifteen shapes. Coordinates are rounded to an eighth of a millimetre, which packs far better.
Run: python3 tools/lean.py [files]   (no files means every figure and hall; doing it twice changes nothing)"""
import json, struct, sys, glob, re, os
import numpy as np
KIND = {5120: 'i1', 5121: 'u1', 5122: '<i2', 5123: '<u2', 5125: '<u4', 5126: '<f4'}
WIDE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}

def close(path): return os.path.basename(os.path.dirname(os.path.abspath(path))) == 'court'

def lean(path):
    # One figure is on screen at a time and always close, so the coarser copies Godot makes would never be drawn.
    note = path + '.import'
    if close(path) and os.path.exists(note):
        s = open(note).read(); open(note, 'w').write(s.replace('meshes/generate_lods=true', 'meshes/generate_lods=false'))
    b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); blob = b[28 + n:]; acc = j['accessors']; bv = j['bufferViews']
    if j['asset'].get('extras', {}).get('lean'): return 0
    def raw(v, off, kind, count, w):
        v = bv[v]; size = np.dtype(kind).itemsize * w; step = v.get('byteStride', size); at = v.get('byteOffset', 0) + off
        if step == size: return np.frombuffer(blob, kind, count * w, at).reshape(-1, w).copy()
        return np.stack([np.ndarray((count,), kind, blob, at + k * np.dtype(kind).itemsize, (step,)) for k in range(w)], 1).copy()
    def read(a):
        w = WIDE[a['type']]; k = KIND[a['componentType']]
        d = raw(a['bufferView'], a.get('byteOffset', 0), k, a['count'], w) if 'bufferView' in a else np.zeros((a['count'], w), k)
        if 'sparse' in a:
            s = a['sparse']; i = raw(s['indices']['bufferView'], s['indices'].get('byteOffset', 0), KIND[s['indices']['componentType']], s['count'], 1)[:, 0]
            d[i] = raw(s['values']['bufferView'], s['values'].get('byteOffset', 0), k, s['count'], w)
        return d
    data = [read(a) for a in acc]; role = {}; fresh = []; new = []
    def add(like, d, r):
        a = {k: v for k, v in acc[like].items() if k in ('componentType', 'type', 'normalized')}; new.append((a, d, r)); return len(new) - 1
    keep = {}
    def other(i):
        if i not in keep: keep[i] = add(i, data[i], 'free')
        return keep[i]
    grid = 8192. if close(path) else 2048.
    def write(q, tris, morphs):
        used, idx = np.unique(tris, return_inverse=True); p = {'material': q['material'], 'attributes': {}}
        if 'mode' in q: p['mode'] = q['mode']
        for k, i in q['attributes'].items():
            d = data[i][used]
            if k == 'POSITION' or k.startswith('TEXCOORD'): d = (np.round(d * (grid if k == 'POSITION' else 8192.)) / (grid if k == 'POSITION' else 8192.)).astype('<f4')
            p['attributes'][k] = add(i, d, k)
        p['indices'] = len(new); short = len(used) < 65535
        new.append(({'componentType': 5123 if short else 5125, 'type': 'SCALAR'}, idx.reshape(-1, 1).astype('<u2' if short else '<u4'), 'index'))
        if morphs: p['targets'] = [{k: add(i, data[i][used], 'morph') for k, i in t.items()} for t in q['targets']]
        return p
    for m in j['meshes']:
        done = []
        for q in m['primitives']:
            tris = data[q['indices']].reshape(-1, 3)
            if q.get('targets'):
                moves = np.zeros(len(data[q['attributes']['POSITION']]), bool)
                for t in q['targets']:
                    for i in t.values(): moves |= np.abs(data[i]).max(1) > 0
                # The very first point is a placeholder where a shape does not touch this part.
                live = moves[tris].any(1)
                if not live.any(): live[0] = True
                if (~live).any(): fresh.append(write(q, tris[~live], False))
                done.append(write(q, tris[live], True))
            else: done.append(write(q, tris, False))
        m['primitives'] = done
    if fresh: j['meshes'][0]['primitives'] += fresh
    for s in j.get('skins', []):
        if 'inverseBindMatrices' in s: s['inverseBindMatrices'] = other(s['inverseBindMatrices'])
    for a in j.get('animations', []):
        for s in a['samplers']: s['input'] = other(s['input']); s['output'] = other(s['output'])
    out = bytearray(); views = []; table = []
    def put(d, **more):
        while len(out) % 4: out.append(0)
        views.append({'buffer': 0, 'byteOffset': len(out), 'byteLength': d.nbytes, **more}); out.extend(np.ascontiguousarray(d).tobytes()); return len(views) - 1
    for a, d, r in new:
        a['count'] = len(d)
        if r == 'morph':
            ix = np.where(np.abs(d).max(1) > 0)[0]; ix = ix if len(ix) else np.array([0]); a['sparse'] = {'count': len(ix), 'indices': {'bufferView': put(ix.astype('<u2')), 'componentType': 5123}, 'values': {'bufferView': put(d[ix])}}
            a['min'] = d.min(0).tolist(); a['max'] = d.max(0).tolist()
        elif r == 'index': a['bufferView'] = put(d, target=34963)
        elif r == 'free':
            a['bufferView'] = put(d)
            if a['type'] == 'SCALAR': a['min'] = d.min(0).tolist(); a['max'] = d.max(0).tolist()
        else:
            if r == 'NORMAL' and d.dtype == np.int8: d = np.hstack([d, np.zeros((len(d), 1), 'i1')]); a['bufferView'] = put(d, target=34962, byteStride=4)
            else: a['bufferView'] = put(d, target=34962)
            if r == 'POSITION': a['min'] = d.min(0).tolist(); a['max'] = d.max(0).tolist()
        table.append(a)
    while len(out) % 4: out.append(0)
    j['accessors'] = table; j['bufferViews'] = views; j['buffers'] = [{'byteLength': len(out)}]; j['asset'].setdefault('extras', {})['lean'] = 1
    t = json.dumps(j, separators=(',', ':')).encode(); t += b' ' * (-len(t) % 4)
    with open(path, 'wb') as f: f.write(struct.pack('<III', 0x46546C67, 2, 28 + len(t) + len(out)) + struct.pack('<II', len(t), 0x4E4F534A) + t + struct.pack('<II', len(out), 0x004E4942) + bytes(out))
    return len(b) - 28 - len(t) - len(out)

if __name__ == '__main__':
    files = sys.argv[1:] or sorted(glob.glob('art/court/*.glb') + glob.glob('art/stages/*.glb')); saved = sum(lean(f) for f in files)
    print(len(files), 'files,', saved // 1000000, 'MB lighter')
