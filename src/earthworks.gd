## Ground that people have cut, stepped or built up: quarries, mines, hillside terraces and the
## crags, cliffs and canyons that great works stand in. Every shape is written into the terrain's own
## height field inside one tile and eases back to the natural land at the rim.
##
## Lengths are in tile widths. facies.w carries how far people reshaped a spot: 0 wild, 1 fully worked.
const MARK = {"Quarry": 20, "Mine": 20, "Terrace": 21, "Paddy": 22, "Petra": 23, "Machu Picchu": 24, "Hoover Dam": 25, "Parthenon": 26, "Neuschwanstein": 27, "Potala Palace": 28}
## Crags: half width, half depth, height above the land, steepness of the sides.
const CRAGS = {"Parthenon": [0.3, 0.225, 0.13, 2.6], "Neuschwanstein": [0.17, 0.095, 0.27, 2.0], "Potala Palace": [0.27, 0.1, 0.2, 1.15]}

## 1 at a tile's centre, 0 on its rim.
static func depth(t, v):
 var d = v / maxf(0.2, v.dot(t.p)) - t.p
 var out = 0.0
 for k in t.corners.size():
  var a = t.corners[k] / t.corners[k].dot(t.p) - t.p
  var b = t.corners[k - 1] / t.corners[k - 1].dot(t.p) - t.p
  var n = (b - a).cross(t.p)
  var span = n.dot(a)
  if absf(span) > 1e-9: out = maxf(out, n.dot(d) / span)
 return 1.0 - out

## The broad lie of a hill with its small bumps ironed out, which is what terraces follow.
static func swell(g, x, z):
 var sum = 0.0
 var share = 0.0
 for q in g.grid:
  var k = exp(-((x - q.x) * (x - q.x) + (z - q.y) * (z - q.y)) * 38.0)
  sum += q.z * k
  share += k
 return sum / maxf(1e-9, share) + 0.07 * g.width * (1.0 - smoothstep(0.0, 0.45, sqrt(x * x + z * z)))

static func shape(w, g, v, c, s):
 var t = w.tiles[c]
 var hold = smoothstep(0.02, 0.2, depth(t, v))
 if hold <= 0.0:
  s[4].w = 0.0
  return s
 var W = g.width
 var d = v - g.at
 var x = d.dot(g.ex) / w.spacing
 var z = d.dot(g.ez) / w.spacing
 var h = s[0]
 var y = h
 var cut = 0.0
 var n1 = w.detail.get_noise_3dv(v * 6.0)
 var n2 = w.detail.get_noise_3dv(v * 19.0)
 match g.kind:
  "Quarry", "Mine":
   # Benches wind round the pit as one continuous haul road, and bite deepest into the uphill side.
   var deep = g.kind == "Quarry"
   var run = 0.043 if deep else 0.036
   var rise = 0.043 if deep else 0.05
   var a = atan2(x, z)
   var r = sqrt(x * x + z * z) * (1.0 + 0.1 * sin(2.0 * a + g.seed) + 0.05 * sin(3.0 * a - g.seed)) + 0.014 * n1
   var q = maxf(0.0, (r - (0.075 if deep else 0.1)) / run)
   var u = a / TAU
   var f = fposmod(q + u, 1.0)
   var bench = floorf(q + u) + smoothstep(0.6, 0.92, f) - u
   y = g.base + W * (rise * maxf(0.0, bench) + 0.0015 * n2)
   cut = smoothstep(-0.004, 0.012, (h - y) / W)
   y = minf(h, y)
  "Terrace", "Paddy":
   # Level benches follow the contours, held up by dry-stone risers.
   var rise = 0.03
   var q = swell(g, x, z) / W / rise + 0.75 * n1
   var f = fposmod(q, 1.0)
   var lip = 0.16 * smoothstep(0.52, 0.6, f) * (1.0 - smoothstep(0.68, 0.76, f))
   y = (floorf(q) + smoothstep(0.72, 0.96, f) + lip - 0.75 * n1) * rise * W
   hold *= smoothstep(0.02, 0.03, h / w.lay) * (1.0 - smoothstep(0.03, 0.12, s[2]))
   cut = 0.55 + 0.45 * smoothstep(0.0, 0.1, f) * (1.0 - smoothstep(0.5, 0.58, f))
  "Petra":
   # A sandstone massif with a sunken court; its back wall is dressed flat to take the temple front.
   var side = smoothstep(0.125, 0.19, absf(x))
   var front = -0.07 + side * (0.2 + 0.09 * n1 + 0.035 * sin(x * 21.0 + g.seed))
   var wall = 1.0 - smoothstep(0.0, 0.02 + 0.05 * side, z - front)
   var top = 0.4 + 0.07 * n1 + 0.03 * absf(n2) - 0.1 * side * smoothstep(0.0, 0.25, z + 0.07)
   var ledge = lerpf(wall, (floorf(wall * 5.0) + smoothstep(0.5, 0.95, fposmod(wall * 5.0, 1.0))) / 5.0, side)
   y = lerpf(minf(h, g.base) + 0.004 * W * n2, maxf(h, g.base + top * W), ledge)
   cut = (1.0 - side) * (1.0 - smoothstep(0.02, 0.05, -0.07 - z))
  "Machu Picchu":
   # A levelled saddle between two peaks. Terraces step down the sunny side, cliffs fall on the flanks.
   var ragged = 0.05 * n1 + 0.02 * n2
   var dx = maxf(0.0, absf(x) - 0.165 + ragged - 0.25 * minf(0.2, maxf(0.0, z - 0.095)))
   var df = maxf(0.0, z - 0.095)
   var db = maxf(0.0, -z - 0.125)
   var fall = 0.66 * df
   var farm = (1.0 - smoothstep(0.17, 0.23, absf(x) + 0.12 * n1 - 0.25 * maxf(0.0, z - 0.095))) * smoothstep(0.0, 0.01, df)
   var q = fall / 0.03 + 0.12 * n1
   var stair = (floorf(q) + smoothstep(0.7, 0.96, fposmod(q, 1.0)) - 0.12 * n1) * 0.03
   fall = lerpf(fall, stair, farm)
   y = g.base - fall - (1.75 * dx + 1.4 * db) * (1.0 + 0.8 * n1 + 0.35 * n2)
   cut = maxf(farm * (0.55 + 0.45 * (1.0 - smoothstep(0.6, 0.72, fposmod(q, 1.0)))), 1.0 - smoothstep(0.0, 0.015, dx + df + db))
   var px = Vector2(x - 0.02, (z + 0.255) * 1.1).length() * (1.0 + 0.55 * n1 + 0.3 * n2)
   var horn = g.base + 0.23 * exp(-pow(px / 0.1, 2.0)) + 0.07 - 1.0 * px + 0.045 * n2 - 0.11 * absf(w.ridges.get_noise_3dv(v * 5.0)) * smoothstep(0.02, 0.08, px)
   var low = Vector2(x + 0.31, z - 0.04).length() * (1.0 + 0.3 * n1)
   horn = maxf(horn, g.base + 0.1 - 1.25 * low)
   if horn > y:
    y = horn
    cut *= 1.0 - smoothstep(0.0, 0.02, horn - g.base)
   y *= W
  "Hoover Dam":
   # The river's own valley, deepened between sheer desert walls that grip the dam.
   var gap = 9.0
   for k in g.line.size() - 1:
    var ab = g.line[k + 1] - g.line[k]
    gap = minf(gap, v.distance_to(g.line[k] + ab * clampf((v - g.line[k]).dot(ab) / maxf(1e-12, ab.length_squared()), 0.0, 1.0)) / w.spacing)
   var far = smoothstep(0.1, 0.3, absf(z))
   gap += (0.05 * n1 + 0.02 * n2) * far
   var q = clampf((gap - g.floor) / 0.15, 0.0, 1.0)
   var bench = (floorf(q * 4.0) + smoothstep(0.35, 0.9, fposmod(q * 4.0, 1.0))) / 4.0
   y = maxf(h, g.base + W * (0.3 + 0.05 * n1) * lerpf(q, bench, 0.75)) if q > 0.0 else h
   cut = (1.0 - smoothstep(0.05, 0.1, absf(z))) * float(q > 0.0) * 0.5
  _:
   var k = CRAGS[g.kind]
   var dx = maxf(0.0, absf(x) - k[0])
   var dz = maxf(0.0, absf(z) - k[1])
   var out = sqrt(dx * dx + dz * dz)
   var drop = k[3] * out * (1.0 + 0.6 * n1 + 0.25 * n2)
   var q = drop / 0.055
   drop = lerpf(drop, (floorf(q) + smoothstep(0.3, 0.9, fposmod(q, 1.0))) * 0.055, 0.6)
   y = lerpf(g.base, maxf(h, g.base - drop * W), smoothstep(0.0, 0.01, out))
   cut = 1.0 - smoothstep(0.0, 0.02, out)
 s[0] = lerpf(h, y, hold)
 s[4].w = cut * hold
 if g.kind == "Paddy": s[2] *= 0.3
 return s
