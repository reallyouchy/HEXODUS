## The ground under a settlement, worn a little smoother than the wild: a town fills its hollows and takes the tops off its
## knolls as it grows, and keeps the broad shape of its hill. River banks, shores, mountains and natural wonders are left
## alone, and nothing changes beyond the last gardens.
##
## The broad shape is measured once, on a net of points laid flat over the town, and blended in wherever the terrain is asked
## for its height. Lengths are in tile widths.
const STEP = 0.1
## How much of the small relief goes, from a camp to a great city. More than this and the hill begins to look levelled.
const LEAST = 0.28
const MOST = 0.48

## The shape of a town's ground. `cores` are the tiles it is built on, `r` how far it is built from their centres.
static func field(w, cores, r, stage):
 var at = cores[0]
 var p = w.tiles[at].p
 var side = p.cross(Vector3.UP if absf(p.y) < 0.95 else Vector3.RIGHT).normalized()
 var ahead = side.cross(p).normalized()
 var hubs = cores.map(func(c):
  var d = (w.tiles[c].p / w.tiles[c].p.dot(p) - p) / w.spacing
  return Vector2(d.dot(side), d.dot(ahead)))
 var outer = minf(r, 0.5) + 0.32
 var span = outer
 for q in hubs: span = maxf(span, q.length() + outer)
 var n = int(ceil(span / STEP)) + 2
 var m = n * 2 + 1
 var raw = PackedFloat32Array()
 var keep = PackedFloat32Array()
 var wet = []
 var tiles = {}
 for j in m * m:
  var x = (j % m - n) * STEP
  var z = (j / m - n) * STEP
  var v = (p + (side * x + ahead * z) * w.spacing).normalized()
  var c = w.locate(v, at)
  tiles[c] = true
  var s = w.sample(v, c, true)
  raw.append(s[0])
  var t = w.tiles[c]
  var off = 9.0
  for q in hubs: off = minf(off, q.distance_to(Vector2(x, z)))
  var k = 1.0 - smoothstep(outer - 0.32, outer, off)
  if t.water or t.kind in ["Mountains", "Volcano"] or t.get("natural_id", 0) > 0 or t.get("falls", false): k = 0.0
  keep.append(k)
 var points = []
 for c in tiles:
  var t = w.tiles[c]
  if t.river < 0: continue
  for f in 13: points.append([w.river_at(c, f / 12.0)[0], w.Geology.channel_width(t, w.tiles[t.river], f / 12.0)])
 var near = keep.duplicate()
 var soft = PackedFloat32Array()
 for j in m * m:
  var cx = j % m
  var cz = j / m
  var sum = 0.0
  var share = 0.0
  for a in range(-2, 3):
   for b in range(-2, 3):
    var x = clampi(cx + a, 0, m - 1)
    var z = clampi(cz + b, 0, m - 1)
    var g = exp(-0.34 * (a * a + b * b))
    sum += g * raw[z * m + x]
    share += g
    # A shore or a mountain is felt one step before it is reached.
    if absi(a) + absi(b) == 1 and (raw[z * m + x] < 0.02 * w.lay or keep[z * m + x] == 0.0 and keep[j] > 0.5): near[j] = 0.0
  soft.append(sum / share)
  if near[j] <= 0.0: continue
  var v = (p + (side * (cx - n) + ahead * (cz - n)) * STEP * w.spacing).normalized()
  for q in points: near[j] = minf(near[j], smoothstep(0.05, 0.2, v.distance_to(q[0]) / w.spacing - q[1]))
 return {"p": p, "x": side, "z": ahead, "n": n, "m": m, "soft": soft, "keep": near, "much": lerpf(LEAST, MOST, clampf(stage / 5.0, 0.0, 1.0)), "tiles": tiles.keys()}

static func ease_(w, f, v, h) -> float:
 var d: Vector3 = (v / maxf(0.2, v.dot(f.p)) - f.p) / (w.spacing * STEP)
 var x: float = d.dot(f.x) + f.n
 var z: float = d.dot(f.z) + f.n
 var m: int = f.m
 if x < 0.0 or z < 0.0 or x >= m - 1 or z >= m - 1: return h
 var i: int = int(z) * m + int(x)
 var fx: float = x - int(x)
 var fz: float = z - int(z)
 var k: float = lerpf(lerpf(f.keep[i], f.keep[i + 1], fx), lerpf(f.keep[i + m], f.keep[i + m + 1], fx), fz)
 if k <= 0.0: return h
 return lerpf(h, lerpf(lerpf(f.soft[i], f.soft[i + 1], fx), lerpf(f.soft[i + m], f.soft[i + m + 1], fx), fz), k * f.much)
