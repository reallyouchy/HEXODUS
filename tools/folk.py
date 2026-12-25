"""The bystanders' body: python tools/folk.py. Needs bpy and HUMAN_DATA. Writes tools/folk.npz.

A real human figure cut down to a few hundred faces, with its joints and weights kept, so that tools/stages.py can
stand, seat, march or bend people into any scene without needing Blender or the human data at build time.
"""
import bpy, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from figures import *
PARTS = ['hips', 'spine', 'chest', 'neck', 'head'] + [b + '.' + n for n in 'LR' for b in ('clav', 'upperarm', 'forearm', 'hand', 'thigh', 'shin')]
def cut(name, sex, ratio):
    h = Human(sex, {'caucasian': .5, 'african': .25, 'asian': .25}, .15, .32, .56, height=1.75); h.pose(grip=(), curl=.35); V = np.array(h.V[:13380]); F = [tuple(map(int, f)) for f in h.faces if max(f) < 13380]
    bpy.ops.wm.read_factory_settings(use_empty=True); me = bpy.data.meshes.new('m'); me.from_pydata([tuple(v) for v in V], [], F); ob = bpy.data.objects.new('m', me); bpy.context.collection.objects.link(ob); gs = {p: ob.vertex_groups.new(name=p) for p in PARTS}
    for i, w in enumerate(h.W[:13380]):
        for b, x in w.items(): gs[b if b in gs else 'head'].add([i], x, 'ADD')
    keep = ob.vertex_groups.new(name='keep')  # hands and face give way last
    for i, w in enumerate(h.W[:13380]):
        b = max(w, key=w.get) if w else 'head'; keep.add([i], .45 if b.startswith('hand') else .3 if V[i][1] < -.02 and V[i][2] > 1.5 else 1., 'REPLACE')
    m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = ratio; m.vertex_group = 'keep'; m.vertex_group_factor = .6; m.use_collapse_triangulate = True
    e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()); q = e.to_mesh(); vs = np.array([v.co for v in q.vertices]); fs = np.array([tuple(p.vertices) for p in q.polygons]); W = np.zeros((len(vs), len(PARTS)))
    for v in q.vertices:
        for g in v.groups:
            if g.group < len(PARTS): W[v.index, g.group] += g.weight
    W /= np.maximum(W.sum(1, keepdims=True), 1e-6); J = h.joint; j = {'hips': J('spine05'), 'spine': J('spine04'), 'chest': J('spine02'), 'neck': J('neck01'), 'head': J('head')}
    for n in 'LR': j.update({'clav.' + n: J('clavicle.' + n), 'upperarm.' + n: J('upperarm01.' + n), 'forearm.' + n: J('lowerarm01.' + n), 'hand.' + n: J('wrist.' + n), 'thigh.' + n: J('upperleg01.' + n), 'shin.' + n: J('lowerleg01.' + n), 'foot.' + n: J('foot.' + n)})
    swap = lambda a: np.stack([a[:, 0], a[:, 2], -a[:, 1]], 1)  # to y up, facing +z
    eye = J('eye.L'); print(name, len(vs), len(fs)); return {name + '_V': swap(vs).astype('f4'), name + '_F': fs.astype('i2'), name + '_W': W.astype('f4'), name + '_J': swap(np.array([j[k] for k in PARTS + ['foot.L', 'foot.R']])).astype('f4'), name + '_E': np.array([eye.x, eye.z, -eye.y], 'f4')}
if __name__ == '__main__':
    out = {}
    for n, s, r in (('m', 'm', .085), ('f', 'f', .085), ('mfar', 'm', .02), ('ffar', 'f', .02)): out.update(cut(n, s, r))
    np.savez_compressed(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'folk.npz'), parts=np.array(PARTS), **out)
