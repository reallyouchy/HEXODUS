## Water that people have led, held or bent to their work: the reach before a quay, a dredge pond, the ditches of a garden,
## a mill's weir, the race below a dam. Each is a line of stations like a river's own (see river_lines in globe.gd), so the
## river sheet melts them together with the stream they come from, and the ground is cut to hold them.
##
## Lengths are in tile widths unless a name says otherwise.

## The station of the river nearest a spot: every value a line needs, and how far off it lies.
static func nearest(s, i, v):
 var best = null
 var gap = INF
 for q in s.g.river_segs(i, false):
  var u = clampf((v - q[0]).dot(q[1]) * q[4], 0.0, 1.0)
  var d = v.distance_to(q[0] + q[1] * u)
  if d >= gap or minf(q[2][3], q[3][3]) < 0.15: continue
  gap = d
  best = [q, u]
 if best == null: return null
 var a = best[0][2]
 var b = best[0][3]
 var out = []
 for k in a.size(): out.append(a[k].lerp(b[k], best[1]) if a[k] is Vector3 else lerpf(a[k], b[k], best[1]))
 out[0] = out[0].normalized()
 return out

## How high the river stands, near a spot.
static func level(s, i, v) -> float:
 var q = nearest(s, i, v)
 return q[2] if q else s.g.w.landscape(v, i)[0]

## A line through some points, rounded. Each: [where, half width in tiles, level, white water].
static func line(s, i, pts, deep = 0.35):
 var w = s.g.w
 var like = nearest(s, i, pts[0][0])
 var out = []
 for k in pts.size() - 1:
  var p = [pts[maxi(0, k - 1)], pts[k], pts[k + 1], pts[mini(pts.size() - 1, k + 2)]]
  for n in 4 + int(k == pts.size() - 2):
   var f = n / 4.0
   var v = p[1][0].cubic_interpolate(p[2][0], p[0][0], p[3][0], f).normalized()
   out.append([v, lerpf(p[1][1], p[2][1], f) * w.spacing, lerpf(p[1][2], p[2][2], f), 1.0, Vector3.ZERO, w.tiles[i].heat, deep, lerpf(p[1][3], p[2][3], f), like[8] if like else 0.2, 0.0])
 for k in out.size(): out[k][4] = (out[mini(k + 1, out.size() - 1)][0] - out[maxi(0, k - 1)][0]).normalized()
 return out

static func at(e, w, x, z): return (e.at + (e.ex * x + e.ez * z) * w.spacing).normalized()

## The river drawn in along the foot of a flight of steps: [the line, the level of the water there].
static func quay(s, i, e, q):
 var w = s.g.w
 var hx = e.foot[2] * e.k
 var front = (e.foot[1] + e.foot[3]) * e.k
 var wide = q[0]
 # Out of the river above one end, past the steps, and back into it below the other.
 var a = nearest(s, i, at(e, w, -hx * 1.25, front + wide * 2.0))
 var b = nearest(s, i, at(e, w, hx * 1.25, front + wide * 2.0))
 var flip = a[4].dot(e.ex) + b[4].dot(e.ex) < 0.0
 var low = minf(a[2], b[2])
 var pts = [[a[0], a[1] / w.spacing, a[2], a[7]]]
 for x in [-0.95, -0.4, 0.4, 0.95]: pts.append([at(e, w, x * hx, front + wide * 0.75), wide, low, 0.0])
 pts.append([b[0], b[1] / w.spacing, b[2], b[7]])
 if flip: pts.reverse()
 return [line(s, i, pts, 0.7), low]

## A pool dug out of the gravel beside the river, for a dredge to float in.
static func pond(s, i, e):
 var w = s.g.w
 var mid = nearest(s, i, w.tiles[i].p)
 if mid == null: return null
 var best = -9.0
 for j in 12:
  var a = j * TAU / 12.0
  var v = (mid[0] + s.g.pose(mid[0]) * Vector3(sin(a), 0, cos(a)) * 0.13 * w.spacing).normalized()
  var room = minf(s.depth(v, i), 0.6) - 3.0 * absf(w.landscape(v, i)[0] - mid[2]) / e.width
  if room > best:
   best = room
   e.at = v
 var frame = s.g.pose(e.at) * Basis(Vector3.UP, s.yaw_to(e.at, mid[0]))
 e.merge({"ex": frame.x, "ez": frame.z, "yaw": s.yaw_to(e.at, mid[0]) + PI * 0.5, "base": mid[2], "d": {}, "k": 1.0, "mid": 1.0, "land": 1.0, "lots": []}, true)
 var y = mid[2]
 e.runs = [line(s, i, [[mid[0], 0.05, y, 0.0], [at(e, w, 0, 0.05), 0.085, y, 0.0], [at(e, w, -0.02, -0.01), 0.105, y, 0.0], [at(e, w, 0.02, -0.05), 0.08, y, 0.0]], 0.5)]
 return e

## Ditches that carry the river between beds of a garden.
static func garden(s, i, e):
 var w = s.g.w
 var spot = preload("res://src/estates.gd").beside(s, i, [0.0, 0.0, 0.25, 0.23], s.stream(i), 1.05, 0.0, Vector2.ZERO, true)
 e.at = spot[0]
 var frame = s.g.pose(e.at) * Basis(Vector3.UP, spot[1])
 var k = spot[2]
 e.merge({"ex": frame.x, "ez": frame.z, "yaw": spot[1], "d": {}, "k": k, "mid": 1.0, "land": 1.0, "lots": [], "fine": 2}, true)
 var from = nearest(s, i, at(e, w, 0, 0.25 * k))
 if from == null: return null
 var y = from[2]
 e.base = y + 0.012 * e.width
 var thin = 0.0125 * k
 e.runs = [line(s, i, [[from[0], 0.02, y, 0.0], [at(e, w, 0, 0.25 * k), 0.018, y, 0.0], [at(e, w, 0, 0.0), 0.016 * k, y, 0.0], [at(e, w, 0, -0.2 * k), thin, y, 0.0]]), line(s, i, [[at(e, w, -0.168 * k, 0), thin, y, 0.0], [at(e, w, 0, 0), thin, y, 0.0], [at(e, w, 0.168 * k, 0), thin, y, 0.0]])]
 for x in [-0.168, -0.084, 0.084, 0.168]: e.runs.append(line(s, i, [[at(e, w, x * k, 0.2 * k), thin, y, 0.0], [at(e, w, x * k, -0.2 * k), thin, y, 0.0]]))
 return e

## The level a canyon's river can fall to at the foot of its dam: that of the reach where it leaves the tile.
static func gorge(s, i, e, yaw) -> float:
 var w = s.g.w
 var way = (s.g.pose(e.at) * Basis(Vector3.UP, yaw)).z
 var here = level(s, i, e.at)
 var low = here
 for p in e.line: if (p - e.at).dot(way) > 0.0 and s.depth(p, i) > 0.02: low = minf(low, level(s, i, p))
 return maxf(low, here - 0.3 * s.width())

## Water below a canyon dam lies at the foot of the gorge, not at the height the land once held it.
static func sunk(w, i, v, h) -> float:
 var e = w.carve.get(i)
 if e == null:
  for j in w.carve: if w.carve[j].kind == "Hoover Dam" and w.tiles[i].river == j or i == j: e = w.carve[j]
 if e == null or e.kind != "Hoover Dam": return h
 var z = (v - e.at).dot(e.ez) / w.spacing
 return minf(h, e.base) if z > -0.04 and v.distance_to(e.at) < 0.62 * w.spacing else h

## White water below a dam, quietening as it goes.
static func tail(s, i, e, yaw):
 var frame = s.g.pose(e.at) * Basis(Vector3.UP, yaw)
 var pts = []
 for p in e.line:
  var z = (p - e.at).dot(frame.z) / s.g.w.spacing
  if z < 0.03 or z > 0.3: continue
  pts.append([p, e.floor * lerpf(0.62, 0.5, z / 0.3), minf(level(s, i, p), e.base) if e.kind == "Hoover Dam" else level(s, i, p), 1.5 * (1.0 - smoothstep(0.05, 0.22, z))])
 if pts.size() < 2: pts = [[e.at, e.floor * 0.6, e.base, 1.4], [(e.at + frame.z * 0.12 * s.g.w.spacing).normalized(), e.floor * 0.5, e.base, 0.0]]
 return line(s, i, pts, 0.6)

## A low sill across the river above a mill wheel: [where the stones lie, the water it changes].
static func weir(s, i, mill):
 var w = s.g.w
 var q = nearest(s, i, mill)
 var ahead = q[4]
 var sill = nearest(s, i, (q[0] - ahead * 0.045 * w.spacing).normalized())
 var pts = []
 for n in 9:
  var x = (n - 3) * 0.03
  var p = nearest(s, i, (sill[0] + ahead * x * w.spacing).normalized())
  if pts and pts[-1][0].distance_to(p[0]) < 0.005 * w.spacing: continue
  # Slack and a little higher above the sill, white below it and round the wheel.
  pts.append([p[0], p[1] / w.spacing, p[2] + 0.008 * s.width() * float(x < 0.0), 0.0 if x < 0.0 else 1.9 * (1.0 - smoothstep(0.03, 0.15, x))])
 var yaw = s.yaw_to(sill[0], (sill[0] + sill[4] * 0.1 * w.spacing).normalized())
 var b = s.g.pose(sill[0]) * Basis(Vector3.UP, yaw)
 return [Transform3D(b.scaled_local(Vector3(2.3 * sill[1] / w.spacing, 1, 1) * s.width()), sill[0] * (s.g.R + sill[2] + 0.012 * s.width())), [line(s, i, pts)] if pts.size() > 1 else []]

## Cut the ground to hold the water, and lay a bank to it.
static func wade(w, g, v, s, deep):
 var hold = smoothstep(0.0, 0.1, deep)
 if hold <= 0.0: return s
 var m = 9.0
 var lvl = 0.0
 for run in g.runs:
  for k in run.size() - 1:
   var a = run[k]
   var ab = run[k + 1][0] - a[0]
   var u = clampf((v - a[0]).dot(ab) / maxf(1e-12, ab.length_squared()), 0.0, 1.0)
   var d = (v.distance_to(a[0] + ab * u) - lerpf(a[1], run[k + 1][1], u)) / w.spacing
   if d < m:
    m = d
    lvl = lerpf(a[2], run[k + 1][2], u)
 if m > 0.16: return s
 var W = g.width
 var h = s[0]
 var y = h
 if m < 0.0: y = minf(h, lvl - W * (0.004 + 0.03 * smoothstep(0.0, 0.05, -m)))
 else:
  var low = lvl + minf(m, 0.02) * 0.4 * W if s[2] < 0.05 else h
  y = lerpf(clampf(h, minf(low, h) if s[2] >= 0.05 else low, lvl + (0.004 + 0.8 * m) * W), h, smoothstep(0.06, 0.16, m))
 s[0] = lerpf(h, y, hold)
 return s
