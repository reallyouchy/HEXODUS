## Ground that people have cut, stepped or built up: quarries, mines, hillside terraces and the
## crags, cliffs and canyons that great works stand in. Every shape is written into the terrain's own
## height field inside one tile and eases back to the natural land at the rim.
##
## Lengths are in tile widths. facies.w carries how far people reshaped a spot: 0 wild, 1 fully worked.
const MARK = {"Quarry": 20, "Mine": 20, "Terrace": 21, "Paddy": 22, "Petra": 23, "Machu Picchu": 24, "Hoover Dam": 25, "Earth mound": 0, "Hydro dam": 103, "Gold dredge": 0, "Canal garden": 0}
const Estates = preload("res://src/estates.gd")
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

## Where a mound is heaped: the middle of the tile, or the nearest dry ground beside a river, a pool or a shore. Where there is
## little room it is a small one.
const MOUND = 0.22
static func dry_seat(s, i, e):
 var best = -INF
 for ring in 7: for k in (1 if ring == 0 else 12):
  var a = k * TAU / 12.0
  var v = s.offset(i, sin(a) * ring * 0.05, cos(a) * ring * 0.05)
  var room = MOUND
  for p in s.stream(i): room = minf(room, v.distance_to(p[0]) / s.g.w.spacing - p[1] * 1.15)
  if s.g.w.tiles[i].get("oasis", false): room = minf(room, ring * 0.05 - 0.19)
  if room > 0.0: for j in 6: if s.level(s.offset(i, sin(a) * ring * 0.05 + sin(j * TAU / 6.0) * room * 0.8, cos(a) * ring * 0.05 + cos(j * TAU / 6.0) * room * 0.8), i) < 0.012: room -= 0.06
  if room - 0.12 * ring * 0.05 > best:
   best = room - 0.12 * ring * 0.05
   e.at = v
   e.fit = clampf(room / MOUND, 0.3, 1.0)
  if best >= MOUND: return

static func shape(w, g, v, c, s):
 s = work(w, g, v, c, s)
 return preload("res://src/waters.gd").wade(w, g, v, s, depth(w.tiles[c], v)) if g.has("runs") else s

static func work(w, g, v, c, s):
 var t = w.tiles[c]
 if g.has("d") and g.d.has("c"):
  var deep = depth(t, v)
  if deep <= 0.0:
   s[4].w = 0.0
   return s
  var made = Estates.shape(w, g, v, deep, s[0], s[2], w.detail.get_noise_3dv(v * 6.0), w.detail.get_noise_3dv(v * 19.0))
  # What rises from the shallows is land like the shore beside it.
  if g.has("tone"):
   var land = smoothstep(0.0, 0.012, made[0])
   s[1] = s[1].lerp(g.tone, land)
   s[4] = s[4] * (1.0 - land)
   s[2] *= 1.0 - land
  s[0] = made[0]
  s[4].w = made[1]
  return s
 var hold = smoothstep(0.0, 0.26, depth(t, v))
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
  "Earth mound":
   # The land itself, heaped up: a round hill in the colours of its country that rises out of the ground without an edge.
   var r = sqrt(x * x + z * z) / g.get("fit", 1.0) * (1.0 + 0.06 * n1)
   s[0] = h + W * g.get("fit", 1.0) * 0.07 * (1.0 - smoothstep(0.0, 0.24, r)) * hold
   return s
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
   # A canyon in a sandstone plateau. Sheer walls close round a sunken court; the back one is dressed flat to take
   # the temple front, and the only way in is the siq, a winding crack through the wall before it.
   var side = smoothstep(0.12, 0.17, absf(x))
   var bay = 0.17 + 0.05 * n1 + 0.018 * sin(z * 34.0 + g.seed) + 0.012 * n2
   var back = -0.07 + side * (0.03 + 0.06 * n1)
   var siq = 0.045 * sin(z * 23.0 + 1.1)
   var crack = absf(x - siq) - 0.02 - 0.006 * n2
   var court = maxf(maxf(absf(x) - bay, back - z), z - 0.185 - 0.03 * n1)
   # Out past the siq the country opens again.
   var inside = minf(court, crack if z > 0.1 else 9.0)
   var wall = smoothstep(0.0, 0.018 + 0.04 * side, inside)
   var rim = 1.0 - smoothstep(0.27, 0.44, sqrt(x * x + z * z) + 0.09 * n1 + 0.03 * n2)
   var top = lerpf(0.34, 0.15, smoothstep(-0.02, 0.24, z)) + 0.06 * n1 + 0.03 * absf(n2)
   # Domes and gullies break the plateau's top.
   top -= 0.09 * absf(w.ridges.get_noise_3dv(v * 7.0)) * smoothstep(0.02, 0.09, inside)
   # The cliff behind always stands clear of the front cut into it.
   if z < 0.03: top = maxf(top, (0.36 + 0.02 * n2) * (1.0 - smoothstep(0.19, 0.3, absf(x))) * (1.0 - smoothstep(0.16, 0.26, -z)))
   var ledge = lerpf(wall, (floorf(wall * 5.0) + smoothstep(0.5, 0.95, fposmod(wall * 5.0, 1.0))) / 5.0, side)
   var low = lerpf(h, minf(h, g.base) + 0.004 * W * n2, maxf(rim, 1.0 - smoothstep(0.0, 0.04, inside)))
   y = lerpf(low, maxf(h, g.base + top * W), ledge * rim)
   cut = (1.0 - side) * smoothstep(0.02, 0.05, z - back + 0.03) * (1.0 - smoothstep(0.0, 0.03, z + 0.05)) + 0.5 * (1.0 - smoothstep(-0.02, 0.01, court))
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
  "Canal garden":
   # Fields made level just above the water in the ditches.
   var out = maxf(absf(x) - 0.25 * g.k, absf(z) - 0.22 * g.k)
   y = lerpf(g.base + 0.004 * W * n2, h, smoothstep(0.0, 0.13, out + 0.03 * n1))
  "Hoover Dam", "Hydro dam":
   # The river's own valley, deepened between sheer desert walls that grip the dam.
   var gap = 9.0
   for k in g.line.size() - 1:
    var ab = g.line[k + 1] - g.line[k]
    gap = minf(gap, v.distance_to(g.line[k] + ab * clampf((v - g.line[k]).dot(ab) / maxf(1e-12, ab.length_squared()), 0.0, 1.0)) / w.spacing)
   var far = smoothstep(0.1, 0.3, absf(z))
   gap += (0.04 * n1 + 0.02 * n2) * far
   # Above the dam the canyon opens out, and the lake fills it.
   gap -= 0.07 * smoothstep(-0.08, -0.2, z) * (1.0 - smoothstep(0.3, 0.5, -z))
   var q = clampf((gap - g.floor) / 0.105, 0.0, 1.0)
   var bench = (floorf(q * 4.0) + smoothstep(0.35, 0.9, fposmod(q * 4.0, 1.0))) / 4.0
   # The canyon is cut down through a broad tableland that runs out into the country on every side: no peaks stand
   # over the crest, and the floor lies as deep as the river has room to fall.
   var out = sqrt(x * x + z * z) + 0.07 * n1 + 0.025 * n2
   var table = 1.0 - smoothstep(0.3, 0.55, out)
   var rim = maxf(h, lerpf(h, g.rim + W * (0.022 * n1 + 0.006 * n2 - 0.02 * absf(w.ridges.get_noise_3dv(v * 6.0))), table))
   var bed = minf(h, preload("res://src/waters.gd").sunk(w, c, v, h + 0.012) - 0.012)
   # Desert walls stand in ledges; elsewhere the valley sides are smooth and green.
   y = lerpf(bed, rim, lerpf(q, bench, 0.75) if g.kind == "Hoover Dam" else smoothstep(0.0, 1.0, q))
   if g.kind == "Hydro dam":
    y = lerpf(y, h, smoothstep(0.1, 0.4, z + 0.1 * n1) * q)
    # Both ends of the crest are bedded in the hillside, whatever the country, and the power house stands on a shelf of its own.
    var shelf = maxf(absf(x - 0.15) - 0.055, z - 0.105)
    y = lerpf(minf(y, g.base + 0.012 * W), y, maxf(smoothstep(0.0, 0.06, shelf), 1.0 - smoothstep(0.03, 0.045, z)))
    var grip = smoothstep(0.165, 0.215, absf(x) + 0.012 * n2) * (1.0 - smoothstep(0.3, 0.46, absf(x) + 0.05 * n1)) * (1.0 - smoothstep(0.045, 0.18, absf(z + 0.01) + 0.03 * n1))
    y = lerpf(y, maxf(y, g.base + W * (0.124 + 0.008 * n1)), grip)
   cut = maxf((1.0 - smoothstep(0.05, 0.1, absf(z))) * 0.5, 0.25 * (1.0 - q)) * float(q > 0.0) * (1.0 if g.kind == "Hoover Dam" else 0.3)
   hold = smoothstep(0.0, 0.14, depth(t, v))
 s[0] = lerpf(h, y, hold)
 s[4].w = cut * hold
 if g.kind == "Paddy": s[2] *= 0.3
 return s
