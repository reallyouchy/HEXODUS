"""Rounds figures to a tenth of a millimetre so that they pack smaller: python3 tools/trim.py art/court/*.glb

Nothing moves by more than the eye can see, but the spare digits are what kept the files from compressing.
"""
import sys, json, struct
import numpy as np
def trim(path):
    b = bytearray(open(path, 'rb').read()); n = struct.unpack_from('<I', b, 12)[0]; j = json.loads(b[20:20 + n]); o = 28 + n; done = set()
    def snap(a, step, width):
        a = j['accessors'][a]; v = j['bufferViews'][a['bufferView']]
        at = o + v.get('byteOffset', 0) + a.get('byteOffset', 0)
        if at in done or a['componentType'] != 5126 or v.get('byteStride', width * 4) != width * 4: return
        done.add(at); x = np.frombuffer(b, '<f4', a['count'] * width, at); x[:] = np.round(x / step) * step + 0.
        if 'min' in a: q = x.reshape(-1, width); a['min'] = [float(t) for t in q.min(0)]; a['max'] = [float(t) for t in q.max(0)]
    for m in j['meshes']:
        for p in m['primitives']:
            for k, i in p['attributes'].items():
                if k == 'POSITION': snap(i, 2 ** -13, 3)
                elif k == 'NORMAL': snap(i, 2 ** -8, 3)
                elif k.startswith('TEXCOORD'): snap(i, 2 ** -13, 2)
    for a in j.get('animations', []):
        for s in a['samplers']:
            w = {'VEC4': 4, 'VEC3': 3}.get(j['accessors'][s['output']]['type'])
            if w: snap(s['output'], 2 ** -14, w)
    t = json.dumps(j, separators=(',', ':')).encode(); t += b' ' * (-len(t) % 4); rest = bytes(b[20 + n:])
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 20 + len(t) + len(rest)) + struct.pack('<I4s', len(t), b'JSON') + t + rest)
if __name__ == '__main__':
    for f in sys.argv[1:]: trim(f)
