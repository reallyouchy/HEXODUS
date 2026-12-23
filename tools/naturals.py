"""The few parts of natural wonders that are not ground or running water: giant trees, geyser cones, drifting ice.
Run: python tools/naturals.py. Writes art/naturals.glb. Everything else is the planet's own terrain, shaped in src/landmarks.gd.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from math import sqrt, hypot
S = []
def new(name): s = Shape(name, len(S) + 41); S.append(s); return s

def value(x, z, seed=0):
    """Smooth value noise on arrays."""
    xi, zi = np.floor(x), np.floor(z); fx, fz = x - xi, z - zi; fx = fx * fx * (3 - 2 * fx); fz = fz * fz * (3 - 2 * fz)
    h = lambda a, b: np.modf(np.abs(np.sin(a * 127.1 + b * 311.7 + seed * 74.7) * 43758.5453))[0]
    return (h(xi, zi) * (1 - fx) + h(xi + 1, zi) * fx) * (1 - fz) + (h(xi, zi + 1) * (1 - fx) + h(xi + 1, zi + 1) * fx) * fz
def fbm(x, z, seed=0, n=4): return sum(value(x * 2 ** k, z * 2 ** k, seed + k) * .5 ** k for k in range(n)) / sum(.5 ** k for k in range(n))
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

# Coast redwoods: cinnamon trunks far taller than any other tree.
for k, h in enumerate((.36, .44, .3)):
    s = new("Redwood_%d" % k); r = s.rng; b = h * .038
    s.loft([(0, -.03, 0), (0, .012, 0), (0, h * .3, 0), (.002, h * .7, 0), (0, h * .97, 0)], [(b * 1.7,) * 2, (b * 1.25,) * 2, (b,) * 2, (b * .62,) * 2, (b * .1,) * 2], '8a4a2e', WOOD, 9, cols=[mix('5f3322', 'a05a38', q) for q in (0, .5, 1, .8, .5)], up=(0, 0, 1))
    for i in range(26): t = i / 25; y = h * (.36 + .62 * t); a = i * 2.4; w = h * (.105 * (1 - t) ** .8 + .016) * r.uniform(.8, 1.2); s.blob(cos(a) * w * .75, y, sin(a) * w * .75, w * .8, ('2f5230', '3d6535', '4c753a')[i % 3], sy=.55, n=7)
# Geyser cone: chalky sinter terraces round a vent.
s = new("Geyser"); s.lathe(0, -.01, 0, [(.07, 0), (.055, .012), (.045, .014), (.032, .028), (.022, .031), (.014, .046), (.007, .047), (.005, .03)], 'dcd2c0', PLAIN, 16)
# Baobabs: bottle trunks as thick as a house, with a little flat crown of twigs on top.
for k, h in enumerate((.2, .225, .175)):
    s = new("Baobab_%d" % k); r = s.rng; b = h * .125
    s.loft([(0, -.02, 0), (0, .006, 0), (.001, h * .35, 0), (0, h * .66, .001), (0, h * .74, 0)], [(b * 1.35,) * 2, (b * 1.12,) * 2, (b * 1.05,) * 2, (b * .82,) * 2, (b * .6,) * 2], '9a7f6c', WOOD, 11, cols=[mix('7c6354', 'bfa08a', q) for q in (0, .4, .9, .7, .5)], up=(0, 0, 1))
    for i in range(9):
        a = i * 2.4 + k; d = h * r.uniform(.17, .34); y = h * r.uniform(.84, 1.0); e = (cos(a) * d, y, sin(a) * d); m = (cos(a) * d * .55, h * .8, sin(a) * d * .55)
        s.loft([(cos(a) * b * .3, h * .68, sin(a) * b * .3), m, e], [b * .3, b * .17, b * .07], '8d7363', WOOD, 5)
        s.blob(e[0], y + h * .015, e[2], h * r.uniform(.085, .13), ('5f7a3a', '71893f', '4f6b34')[i % 3], sy=.42, n=7)
# Ice broken from the glacier: tilted blue-white blocks low in the water.
for k in range(2):
    s = new("Berg_%d" % k); r = s.rng
    for x, z, w, h in (((0, 0, .11, .075), (.06, .03, .06, .035)), ((0, 0, .08, .05), (-.05, .02, .07, .062), (.03, -.05, .04, .02)))[k]: s.rock(x, -.03, z, w, h + .03, w * .8, 'dcecf5', PLAIN, n=7, rough=.24, rows=3, yaw=r.random() * 6); s.lathe(x, -.012, z, [(w * .53, 0), (w * .5, .014)], '8cc4dc', PLAIN, 9, sz=.8)
if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles", {s.name: s.tris() for s in S}); bake(S, 12)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/naturals.glb"), S)
