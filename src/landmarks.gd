extends RefCounted
## The ground of the named natural wonders. Each shape is written into the planet's own height field and
## fades out within one tile width of the wonder's centre, so its own tile and every tile beside it work
## out the same land and nothing stops at a border.
##
## Distances are in tile widths, heights in world units as they are finally drawn. `dye` collects what
## the ground is made of: how far it is ice, chalk (0.5 shows on steep faces only, 1 everywhere), red
## rock or dark lava, and how strongly each covers the country's own soil.
enum {ICE, CHALK, OCHRE, LAVA}
## Wonders whose ground is shaped here, and how far each reaches.
const REACH = {1: 1.0, 2: 0.6, 3: 1.0, 5: 0.8, 8: 1.0, 9: 1.0, 10: 1.6, 11: 0.75, 12: 0.62, 13: 0.8, 14: 0.95, 15: 0.6, 16: 1.0, 17: 1.0, 18: 0.95, 19: 0.8, 20: 0.95, 21: 1.0, 22: 0.9, 23: 0.9}
## Peaks worked out here and not by the ranges around them.
const PEAKS = [3, 4, 9, 16]

## The number the terrain shader knows a wonder's ground by. 20 to 29 belong to people's own earthworks.
static func mark(k): return k + 1 if k < 19 else k + 11

static func lift_of(w, t): return w.get_script().lift(w.channel_floor(t))
static func axes(p):
 var x = Vector3.UP.cross(p)
 x = Vector3.RIGHT if x.length_squared() < 0.0001 else x.normalized()
 return [x, x.cross(p)]

## Which way a wonder faces: toward the sea, down the slope, or anywhere at all.
static func facing(w, id, k):
 var t = w.tiles[id]
 var out = Vector3.ZERO
 match k:
  1:
   if t.river >= 0: out = w.river_at(id, 0.4)[0] - w.river_at(id, 0.23)[0]
  10: for a in t.adj: if w.tiles[a].water and w.tiles[a].get("natural_id", -1) == 10: out = w.tiles[a].p - t.p
  17, 21: for a in t.adj: if w.tiles[a].water: out += w.tiles[a].p - t.p
  18, 16:
   for a in t.adj:
    var o = w.tiles[a]
    out -= (o.p - t.p) * ({"Mountains": 1.0, "Volcano": 1.0, "Hills": 0.6}.get(o.kind, 0.0) + o.base * 2.0 + 9.0 * float(o.get("natural_id", -1) == k))
 out = out.slide(t.p)
 if out.length() < 0.05 * w.spacing:
  var ax = axes(t.p)
  var a = fmod(id * 2.399963, TAU)
  out = ax[0] * cos(a) + ax[1] * sin(a)
 return out.normalized()

static func smax(a, b, k): return -smin(-a, -b, k)
static func smin(a, b, k):
 var x = clampf(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
 return lerpf(b, a, x) - k * x * (1.0 - x)

static func stain(dye, what, much): dye[what] = maxf(dye[what], much)

## A bowl punched into the land, its raised rim and the blanket of broken rock thrown out around it.
static func crater(y, low, d, r, big, n1, n2):
 var q = d + 0.045 * r / 0.27 * n1
 var lip = 0.2 * r * big
 var bowl = low - 0.42 * r * big + (0.42 * r * big + lip) * pow(minf(1.0, q / r), 2.6)
 var skirt = lip * pow(r / maxf(q, 0.001), 3.2) * (1.0 + 0.7 * n2)
 if q < r: return maxf(low - 0.36 * r * big, bowl)
 return lerpf(y, low, 1.0 - smoothstep(r, r * 2.2, q)) + skirt * (1.0 - smoothstep(r * 1.8, r * 3.0, q))

static func shape(w, k, id, v, d, h, plain, sea, dye):
 var P = w.get_script()
 var t = w.tiles[id]
 var n1 = w.detail.get_noise_3dv(v * 6.0)
 var n2 = w.detail.get_noise_3dv(v * 19.0)
 var big = clampf(w.spacing / 0.0697, 0.55, 1.15)
 var y = P.lift(h)
 var low = P.lift(maxf(0.03, plain))
 var ax = w.facet(id, k)
 var off = (v - t.p) / w.spacing
 var f = off.dot(ax[0])
 var s = off.dot(ax[1])
 var turn = atan2(s, f)
 match k:
  1:
   # The river spreads over a level plain, then the whole width of it drops into a cleft across its path.
   if id != t.get("wonder_center", id) or t.river < 0: return h
   off = (v - ax[2]) / w.spacing
   f = off.dot(ax[0])
   s = off.dot(ax[1])
   var env = 1.0 - smoothstep(0.62, 0.98, d)
   var high = P.lift(w.channel_floor(t)) + 0.018
   var foot = P.lift(maxf(0.012, w.channel_floor(w.tiles[t.river])))
   var brink = falls_lip(s)
   y = lerpf(y, high + 0.014 * n1 + 0.01 * smoothstep(0.02, 0.2, absf(s)), env)
   var pan = (1.0 - smoothstep(fan_half(f) - 0.01, fan_half(f) + 0.04, absf(s))) * smoothstep(-0.5, -0.4, f)
   y -= 0.026 * pan * env
   var cleft = smoothstep(brink - 0.004, brink + 0.008, f) * (1.0 - smoothstep(0.105, 0.135, f - brink + 0.035 * n1)) * (1.0 - smoothstep(0.35, 0.385, absf(s) + 0.02 * n2))
   y = lerpf(y, minf(y, foot - 0.012), cleft * env)
   # Wooded islets part the water along the brink.
   for a in ISLES: y = maxf(y, lerpf(y, high + 0.024, (1.0 - smoothstep(0.012, 0.03, Vector2((f - brink + 0.03) * 0.6, s - a).length())) * env * smoothstep(0.006, -0.002, f - brink)))
   stain(dye, LAVA, 0.4 * cleft)
  2:
   # Coral ribbons break the surface around turquoise lagoons.
   var maze = absf(w.ridges.get_noise_3dv(v * 3.4))
   y = lerpf(y, -0.05 + 0.046 * (1.0 - smoothstep(0.02, 0.13, maze)), 1.0 - smoothstep(0.4, 0.58, d))
  3:
   # A three-sided pyramid. Knife ridges run out into the range, with hollowed, fluted faces between.
   var ridge = pow(absf(cos(turn * 1.5 + 0.6)), 5.0)
   var r = d * (1.2 - 0.5 * ridge) + 0.014 * n1
   var face = pow(clampf(1.0 - r / 0.78, 0.0, 1.0), 1.12 - 0.12 * ridge)
   var flute = absf(sin(turn * 11.0 + 2.5 * n1)) * smoothstep(0.03, 0.16, d) * (1.0 - smoothstep(0.35, 0.6, d)) * (1.0 - ridge)
   var peak = 0.12 + 0.86 * big * face - 0.03 * flute + 0.012 * n2 * smoothstep(0.02, 0.1, d)
   # Lhotse and Nuptse stand off to one side on the same ridge.
   var second = (off - ax[0] * 0.36 - ax[1] * 0.1).length()
   peak = smax(peak, 0.1 + 0.46 * big * pow(clampf(1.0 - second / 0.42, 0.0, 1.0), 1.1) + 0.02 * n2, 0.03)
   y = lerpf(y, smax(y, peak, 0.05), 1.0 - smoothstep(0.72, 0.98, d))
  5:
   # The pan is dead level and frays out into the sand in bays and fingers.
   var r = pan_gap(w, id, v) + 0.17 * n1 + 0.05 * n2
   d = minf(d, pan_gap(w, id, v) + 0.06)
   y = lerpf(y, maxf(0.022, minf(low, P.lift(t.base))), 1.0 - smoothstep(0.42, 0.68, d))
   stain(dye, CHALK, 1.0 - smoothstep(0.34, 0.6, r))
  8:
   # One long red dome with sheer, fluted sides, rising straight out of the plain.
   y = lerpf(y, low, 1.0 - smoothstep(0.4, 0.85, d))
   var a = atan2(s / 0.24, f / 0.41)
   var q = Vector2(f / 0.41, s / 0.24).length() * (1.0 + 0.05 * sin(a * 3.0 + 1.0) + 0.04 * sin(a * 5.0)) + 0.05 * n1
   var groove = 0.5 + 0.5 * cos(a * 26.0 + 3.0 * n1)
   var rock = 1.0 - smoothstep(0.78, 1.0, q + 0.07 * groove * smoothstep(0.45, 0.95, q))
   y += 0.012 * big * exp(-pow((q - 1.05) / 0.2, 2.0)) * (1.0 + n2)
   y += big * rock * (0.13 + 0.06 * (1.0 - q * q) + 0.02 * n1 - 0.008 * (0.5 + 0.5 * sin(s * 80.0 + 9.0 * n1)) * smoothstep(0.95, 0.5, q))
   stain(dye, OCHRE, maxf(rock, 0.72 * (1.0 - smoothstep(0.3, 0.95, d + 0.34 * n1 + 0.08 * n2))))
  9:
   # The long concave sweep of a young cone, all the way out into the woods.
   var land = 1.0 - smoothstep(0.0, 0.45, sea)
   var r = d + 0.012 * n1
   var own = 1.0 - smoothstep(0.42, 0.95, d)
   y = lerpf(y, low, own * land)
   y += land * big * (0.58 * pow(clampf(1.0 - r / 0.99, 0.0, 1.0), 1.72) - 0.05 * (1.0 - smoothstep(0.015, 0.055, d)) - 0.012 * absf(sin(turn * 8.0 + 2.0 * n1)) * smoothstep(0.06, 0.2, d) * (1.0 - smoothstep(0.35, 0.7, d)))
   stain(dye, LAVA, 0.5 * land * (1.0 - smoothstep(0.24, 0.5, d + 0.12 * n1)))
  10:
   # Forty thousand columns: a pavement that leaves the land, steps down and runs out under the sea.
   var other = -1
   for a in t.adj: if w.tiles[a].water and w.tiles[a].get("natural_id", -1) == 10: other = a
   if other < 0 or id != t.wonder_center: return h
   var far = w.tiles[other].p
   var seam = absf(v.distance_squared_to(far) - v.distance_squared_to(t.p)) / (2.0 * far.distance_to(t.p) * w.spacing)
   var e = comb(f, s, 0.06)
   var chance = fposmod(sin(e.x * 91.7 + e.y * 47.3) * 4375.85, 1.0)
   var lump = w.detail.get_noise_3dv(t.p * 3.0 + Vector3(e.x, e.y, 0.0) * 2.2)
   var half = lerpf(0.34, 0.13, smoothstep(0.05, 1.2, e.x)) + 0.09 * lump
   # Ground behind the columns shelves up into a low headland.
   y = lerpf(y, smin(y, low + 0.05, 0.03), 1.0 - smoothstep(0.35, 0.8, d))
   if e.x < 0.06 + 0.12 * lump or e.x > 1.24 + 0.1 * lump or absf(e.y) > half: return P.unlift(y)
   var pave = lerpf(0.085, -0.012, smoothstep(0.1, 1.15, e.x)) * (0.6 + 0.4 * big) + 0.03 * lump * smoothstep(1.4, 0.6, e.x) + (0.024 * chance - 0.01) * smoothstep(0.0, 0.05, seam)
   # Toward the edges the pavement breaks down in steps.
   pave -= 0.05 * smoothstep(half * 0.55, half, absf(e.y)) * (0.5 + chance)
   y = lerpf(y, pave, smoothstep(0.0, 0.16, e.x)) if e.x < 0.16 else pave
   stain(dye, LAVA, 1.0)
  11:
   y = lerpf(y, low, 1.0 - smoothstep(0.38, 0.72, d))
   var r = d + 0.02 * n1
   # A low mound of its own making, with a brimming pool sunk in the top.
   y += 0.016 * (1.0 - smoothstep(0.2, 0.46, r)) - 0.024 * (1.0 - smoothstep(0.12, 0.2, r))
   stain(dye, CHALK, 0.8 * (1.0 - smoothstep(0.24, 0.62, d + 0.3 * n1 + 0.1 * n2)))
  12:
   # Drowned limestone hills: steep islands standing straight out of green water.
   y = lerpf(y, minf(y, -0.045), 1.0 - smoothstep(0.35, 0.62, d))
   for e in posts(w, id, k):
    var q = off - ax[0] * e[0] - ax[1] * e[1]
    var gap = q.length() / e[2]
    if gap > 1.8: continue
    q = Vector2(q.dot(ax[0]) * cos(e[4]) + q.dot(ax[1]) * sin(e[4]), (q.dot(ax[1]) * cos(e[4]) - q.dot(ax[0]) * sin(e[4])) * e[5])
    gap = q.length() / e[2] + 0.22 * n1 + 0.1 * n2
    var wall = 1.0 - smoothstep(0.8, 1.02, gap)
    y = maxf(y, lerpf(y, e[3] * big * (1.0 - 0.55 * gap * gap + 0.45 * n1 + 0.12 * n2), wall))
    stain(dye, CHALK, 0.24 * wall)
  13:
   # Quartz sandstone cut into a crowd of pillars, with forest between their feet and on their heads.
   var dell = 1.0 - smoothstep(0.38, 0.75, d)
   y = lerpf(y, low + 0.03 * big * absf(w.ridges.get_noise_3dv(v * 6.0)), dell)
   for e in posts(w, id, k):
    var q = Vector2(f - e[0], s - e[1])
    if q.length() > e[2] * 1.7: continue
    var a = atan2(q.y, q.x)
    # Square-shouldered towers, jointed straight up and down.
    var gap = q.length() / e[2] * (1.0 + 0.1 * cos(a * 4.0 + e[4]) + 0.06 * sin(a * 9.0 + e[4] * 3.0)) + 0.1 * n1
    var wall = 1.0 - smoothstep(0.86, 1.03, gap)
    var ledge = 0.16 * (1.0 - smoothstep(1.0, 1.4, gap + 0.3 * n2))
    y = maxf(y, low + big * e[3] * maxf(ledge, wall * (1.0 - 0.1 * gap * gap + 0.12 * n2)))
    stain(dye, CHALK, 0.2 * (1.0 - smoothstep(1.1, 1.5, gap)))
    stain(dye, OCHRE, 0.52 * smoothstep(0.7, 0.85, gap) * (1.0 - smoothstep(1.15, 1.4, gap)))
  14:
   # Slickrock: a broad swell of bare sandstone with a bowl on one side and a row of fins behind.
   y = lerpf(y, low, 1.0 - smoothstep(0.35, 0.8, d))
   var swell = 1.0 - smoothstep(0.1, 0.62, d + 0.08 * n1)
   y += 0.075 * big * swell
   y -= 0.055 * big * (1.0 - smoothstep(0.02, 0.2, Vector2(f - 0.2, s).length()))
   var fin = smoothstep(0.35, 0.9, sin(s * 44.0 + 5.0 * n1)) * smoothstep(-0.2, -0.27, f) * smoothstep(-0.56, -0.44, f) * (1.0 - smoothstep(0.3, 0.46, absf(s)))
   y += 0.11 * big * fin * (1.0 + 0.8 * n1)
   stain(dye, OCHRE, 1.0 - smoothstep(0.45, 0.92, d + 0.2 * n1))
  15:
   var r = d + 0.018 * w.detail.get_noise_3dv(v * 5.0)
   y = lerpf(y, -0.03 + 0.03 * exp(-pow((r - 0.24) / 0.045, 2.0)) - 0.5 * (1.0 - smoothstep(0.17, 0.215, r)), 1.0 - smoothstep(0.42, 0.58, d))
  16:
   # Auyan-tepui: one great table of sandstone across several tiles. Sheer walls stand on a wooded skirt
   # of fallen rock, and the level top is cut by gullies.
   var best = INF
   for a in table(w, id): 
    var gap = w.tiles[a].p.distance_to(v)
    if gap < best:
     best = gap
     if a != id and w.tiles[a].p.distance_to(v) < v.distance_to(t.p): return h
   var r = INF
   for a in table(w, id): r = minf(r, pan_gap(w, a, v))
   r += 0.085 * n1 + 0.018 * n2 + 0.05 * w.ridges.get_noise_3dv(v * 2.6)
   y = lerpf(y, minf(y, low + 0.05), 1.0 - smoothstep(0.5, 0.95, r))
   var skirt = 0.11 * big * pow(1.0 - smoothstep(0.3, 0.72, r), 1.4)
   var gully = 0.03 * (1.0 - smoothstep(0.0, 0.06, absf(w.ridges.get_noise_3dv(v * 5.0))))
   # The rim is notched where the river leaves the summit.
   var here = id == t.wonder_center
   var notch = 0.035 * (1.0 - smoothstep(0.012, 0.05, absf(s))) * smoothstep(-0.05, 0.12, f) if here else 0.0
   var top = 0.44 * big + 0.02 * n1 + 0.01 * n2 - gully - notch * big
   # A bench part of the way down breaks the wall here and there.
   var wall = 1.0 - smoothstep(0.0, 0.035, r - 0.32)
   var bench = 0.55 * (1.0 - smoothstep(0.0, 0.03, r - 0.36)) * smoothstep(-0.1, 0.15, n1 + 0.1) * float(not here)
   y = maxf(y + skirt, lerpf(y + skirt, low + top, maxf(wall, bench)))
   stain(dye, OCHRE, 0.45 * smoothstep(0.27, 0.33, r) * (1.0 - smoothstep(0.36, 0.46, r)))
  17:
   # Low rolling downs that end in one long wall of chalk. The cliff itself is cut by the shoreline.
   var own = 1.0 - smoothstep(0.42, 0.98, d)
   var downs = low + big * (0.1 + 0.03 * n1 + 0.012 * sin(f * 14.0 + 3.0 * n1))
   y = lerpf(y, downs, own * (1.0 - smoothstep(0.3, 0.9, sea)))
   stain(dye, CHALK, 0.62 * (1.0 - smoothstep(0.78, 0.98, d)))
  18:
   # Travertine: hot water has laid down scalloped basins, one under another, over a whole hillside.
   var env = (1.0 - smoothstep(0.26, 0.5, absf(s) + 0.1 * n1)) * (1.0 - smoothstep(0.3, 0.52, -f + 0.1 * n1)) * (1.0 - smoothstep(0.4, 0.5, f)) * (1.0 - smoothstep(0.41, 0.54, d + 0.08 * n1))
   var run = clampf((0.42 - f - 0.35 * s * s + 0.05 * n1) / 0.72, 0.0, 1.0)
   var q = run * 7.0 + 0.5 * sin(s * 34.0 + 9.0 * floorf(run * 7.0)) + 1.6 * n1
   var part = fposmod(q, 1.0)
   var stair = clampf((floorf(q) + smoothstep(0.7, 0.92, part) + 0.14 * smoothstep(0.55, 0.68, part) * (1.0 - smoothstep(0.7, 0.8, part))) / 7.0, 0.0, 1.1)
   y = lerpf(y, low, 1.0 - smoothstep(0.4, 0.85, d))
   y += 0.18 * big * lerpf(run, stair, 0.94 * env) * env
   stain(dye, CHALK, smoothstep(0.12, 0.5, env) * smoothstep(-0.5, -0.3, f))
  19:
   # A bundle of columns as tall as a town, flaring at the foot into a cone of its own fallen rock.
   var r = d + 0.03 * n1
   y = lerpf(y, low, 1.0 - smoothstep(0.35, 0.75, d))
   y += 0.1 * big * pow(1.0 - smoothstep(0.1, 0.56, r), 1.5) + 0.012 * n2 * (1.0 - smoothstep(0.16, 0.4, d)) * smoothstep(0.14, 0.18, d)
   var q = Vector2(f * 0.92, s * 1.08).length() * (1.0 + 0.055 * absf(sin(turn * 10.0)) + 0.03 * sin(turn * 2.0 + 1.0))
   var up = 1.0 - smoothstep(0.088, 0.112, q)
   var flare = pow(1.0 - smoothstep(0.1, 0.2, q), 2.2)
   y += big * maxf(0.34 * up + 0.02 * n2 * up, 0.2 * flare)
   stain(dye, LAVA, 0.42 * (1.0 - smoothstep(0.16, 0.23, r)))
   stain(dye, OCHRE, 0.45 * smoothstep(0.2, 0.3, r) * (1.0 - smoothstep(0.34, 0.5, r + 0.1 * n2)))
  20:
   # The Richat Structure: a worn-down dome whose hard beds stand up as rings, one inside another.
   var r = d + 0.022 * n1
   var env = 1.0 - smoothstep(0.56, 0.86, r)
   var ring = 0.5 + 0.5 * cos(maxf(0.0, r - 0.03) * TAU / 0.145)
   y = lerpf(y, low, 1.0 - smoothstep(0.45, 0.9, d))
   y += env * big * (0.012 + 0.034 * ring * smoothstep(0.05, 0.12, r) * (1.0 + 0.35 * n2 + 0.8 * n1))
   stain(dye, CHALK, 0.92 * env * smoothstep(0.62, 0.9, ring))
   stain(dye, LAVA, 0.5 * env * (1.0 - smoothstep(0.12, 0.42, ring)))
   stain(dye, OCHRE, 0.75 * env)
  21:
   # A river of ice comes down between the hills and breaks off in a blue wall over the water.
   var side = 0.24 + 0.05 * n1 + 0.2 * maxf(0.0, -f)
   var front = 0.4 + 0.035 * sin(s * 23.0) + 0.06 * n1
   var ice = (1.0 - smoothstep(side - 0.05, side, absf(s))) * (1.0 - smoothstep(front - 0.012, front + 0.012, f)) * smoothstep(-0.98, -0.72, f)
   var crev = (1.0 - smoothstep(0.0, 0.3, absf(sin(f * 46.0 + 7.0 * n1 + s * s * 30.0)))) * smoothstep(-0.5, 0.1, f)
   var top = maxf(0.0, minf(low, 0.05)) + big * (0.12 + 0.13 * smoothstep(0.2, -0.9, f) - 0.05 * s * s / (side * side) + 0.022 * absf(n2) - 0.035 * crev)
   y = lerpf(y, maxf(top, y * float(sea < 0.02) * 0.8), ice)
   # Banks of rubble pushed up along both sides.
   y += 0.035 * big * exp(-pow((absf(s) - side - 0.02) / 0.03, 2.0)) * (1.0 - smoothstep(0.1, 0.3, f)) * smoothstep(-0.9, -0.6, f) * (1.0 - smoothstep(0.1, 0.5, sea))
   stain(dye, ICE, ice)
   stain(dye, LAVA, 0.9 * exp(-pow((absf(s) - side) / 0.035, 2.0)) * smoothstep(-0.98, -0.7, f) * (1.0 - smoothstep(front, front + 0.1, f)))
  22:
   y = crater(y, low, d, 0.27, big, n1, n2)
   stain(dye, OCHRE, 0.8 * (1.0 - smoothstep(0.24, 0.62, d + 0.2 * n2)))
   stain(dye, CHALK, 0.45 * (1.0 - smoothstep(0.3, 0.7, d + 0.25 * n1)))
  23:
   y = lerpf(y, low, 1.0 - smoothstep(0.45, 0.85, d))
   var lane = absf(s + avenue_bend(f)) + 0.008 * n2
   var on = 1.0 - smoothstep(0.62, 0.86, absf(f))
   stain(dye, OCHRE, on * (1.0 - smoothstep(0.03, 0.06, lane)))
   stain(dye, OCHRE, 0.4 * (1.0 - smoothstep(0.3, 0.8, d + 0.3 * n1)))
 return P.unlift(y)

const ISLES = [-0.235, -0.07, 0.05, 0.19]
## The centre of the six-sided cell a point falls in.
static func comb(f, s, size):
 var row = roundf(s / (size * 0.866))
 var best = Vector2.ZERO
 var gap = INF
 for r in [row - 1.0, row, row + 1.0]:
  var shift = 0.5 * fposmod(r, 2.0)
  var at = Vector2((roundf(f / size - shift) + shift) * size, r * size * 0.866)
  var q = at.distance_squared_to(Vector2(f, s))
  if q < gap:
   gap = q
   best = at
 return best

## The tiles one wonder covers.
static func table(w, id):
 var t = w.tiles[id]
 var key = [t.wonder_center, "table"]
 if not w._facets.has(key):
  var out = [t.wonder_center]
  var k = 0
  while k < out.size():
   for a in w.tiles[out[k]].adj: if w.tiles[a].get("natural_id", -1) == t.natural_id and w.tiles[a].wonder_center == t.wonder_center and a not in out: out.append(a)
   k += 1
  w._facets[key] = out
 return w._facets[key]

## Where the pillars or islands of one tile stand: place, radius, height, turn and stretch. None reaches the
## border of its tile, so the ground between tiles is always open.
static func posts(w, id, k):
 var key = [id, "posts"]
 if w._facets.has(key): return w._facets[key]
 var t = w.tiles[id]
 var ax = w.facet(id, k)
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([w.world_seed, id, "posts"])
 var out = []
 for n in 260:
  if out.size() >= (15 if k == 13 else 13): break
  var a = rng.randf() * TAU
  var r = 0.5 * sqrt(rng.randf())
  var at = Vector2(cos(a), sin(a)) * r
  var wide = lerpf(0.075, 0.036, minf(1.0, n / 60.0)) * rng.randf_range(0.8, 1.25) * (1.0 if k == 13 else 1.55)
  var v = t.p + (ax[0] * at.x + ax[1] * at.y) * w.spacing
  var room = INF
  for b in t.adj: room = minf(room, (v.distance_squared_to(w.tiles[b].p) - v.distance_squared_to(t.p)) / (2.0 * t.p.distance_to(w.tiles[b].p) * w.spacing))
  if room < wide + 0.03: continue
  if out.any(func(e): return at.distance_to(Vector2(e[0], e[1])) < (wide + e[2]) * (1.14 if k == 13 else 1.35)): continue
  var tall = rng.randf_range(0.2, 0.46) * (1.0 - 0.3 * r) if k == 13 else wide * rng.randf_range(0.9, 2.0)
  out.append([at.x, at.y, wide, tall, rng.randf() * TAU, 1.0 if k == 13 else rng.randf_range(1.0, 1.6)])
 w._facets[key] = out
 return out

## How far a point lies from the line that joins the tiles of one salt pan.
static func pan_gap(w, id, v):
 var t = w.tiles[id]
 var best = v.distance_to(t.p)
 for a in t.adj:
  if w.tiles[a].get("natural_id", -1) != t.natural_id: continue
  var ab = w.tiles[a].p - t.p
  best = minf(best, v.distance_to(t.p + ab * clampf((v - t.p).dot(ab) / ab.length_squared(), 0.0, 1.0)))
 return best / w.spacing
## Where the lip of the great falls runs, and how far the river spreads before it. tools/naturals.py uses the same lines.
static func falls_lip(s): return 0.024 * sin(s * 15.0) + 0.012 * sin(s * 37.0 + 1.0)
static func fan_half(f): return lerpf(0.09, 0.33, smoothstep(-0.42, -0.02, f))
static func avenue_bend(f): return 0.07 * sin(f * 4.6)
