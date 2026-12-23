extends RefCounted
## The ground of the named natural wonders. Each shape is written into the planet's own height field and
## fades out within one tile width of the wonder's centre, so its own tile and every tile beside it work
## out the same land and nothing stops at a border.
##
## Distances are in tile widths, heights in world units as they are finally drawn. `dye` collects what
## the ground is made of: how far it is ice, chalk (0.5 shows on steep faces only, 1 everywhere), red
## rock or dark lava, and how strongly each covers the country's own soil.
enum {ICE, CHALK, OCHRE, LAVA, FIRM, SUNK}
## Wonders whose ground is shaped here, and how far each reaches.
const REACH = {1: 1.0, 2: 0.6, 3: 1.0, 5: 0.8, 8: 1.0, 9: 1.0, 10: 1.6, 11: 0.75, 12: 0.62, 13: 0.8, 14: 0.95, 15: 0.6, 16: 1.0, 17: 1.0, 18: 0.95, 19: 0.9, 20: 0.95, 21: 1.0, 22: 0.95, 23: 0.9, 24: 1.0, 25: 1.0, 26: 1.0, 27: 1.0, 28: 0.95, 29: 1.0, 30: 0.72, 31: 1.0, 32: 0.8, 33: 0.98}
## Wonders of several tiles that are shaped as one. Their distances are measured from the whole of them.
const WHOLE = [1, 24, 25, 26, 27, 29, 31]
## Peaks worked out here and not by the ranges around them.
const PEAKS = [3, 4, 9, 16, 26, 28, 29, 31, 33]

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
  1, 24, 25:
   if t.river >= 0: out = w.river_at(id, 0.4)[0] - w.river_at(id, 0.23)[0]
  10: for a in t.adj: if w.tiles[a].water and w.tiles[a].get("natural_id", -1) == 10: out = w.tiles[a].p - t.p
  26, 29, 31:
   # Down the valley between the outer two tiles, or toward the lake.
   for a in table(w, t.wonder_center): if a != t.wonder_center: out += w.tiles[a].p - w.tiles[t.wonder_center].p
  27: out = Vector3.UP
  17, 21: for a in t.adj: if w.tiles[a].water and w.tiles[a].kind != "Lake": out += w.tiles[a].p - t.p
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
 var big = 1.0
 var y = P.lift(h)
 var low = P.lift(maxf(0.03, plain))
 var ax = w.facet(id, k)
 var off = (v - t.p) / w.spacing
 var f = off.dot(ax[0])
 var s = off.dot(ax[1])
 var turn = atan2(s, f)
 match k:
  1, 24, 25:
   # The river spreads over a level plain, then the whole width of it drops into a gorge with sheer walls,
   # which runs on through the next tile with the same plain standing high on either side.
   if t.river < 0: return h
   off = (v - ax[2]) / w.spacing
   f = off.dot(ax[0])
   s = off.dot(ax[1])
   var env = 1.0 - smoothstep(0.58, 0.95, d + 0.05 * n1)
   var high = P.lift(w.channel_floor(t)) + 0.018
   var foot = P.lift(maxf(0.012, w.channel_floor(w.tiles[t.river])))
   var g = gorge_at(w, id, k, v)
   var u = g.z
   var half = gorge_half(k, u)
   var pour = pours(k, u)
   y = lerpf(y, high + 0.012 + 0.016 * n1 + 0.004 * n2, env)
   var up = feed_at(w, id, k, v)
   var fan = 1.0 - smoothstep(fan_half(up.y, k) - 0.01, fan_half(up.y, k) + 0.04, up.x)
   if k == 1: fan = (1.0 - smoothstep(fan_half(-f, k) - 0.01, fan_half(-f, k) + 0.04, absf(s))) * smoothstep(-0.6, -0.5, f) * smoothstep(0.03, 0.0, f - falls_lip(s))
   else: fan = maxf(fan * smoothstep(0.04, 0.0, f), (1.0 - smoothstep(half + gorge_pan(k, u) - 0.02, half + gorge_pan(k, u) + 0.02, g.x)) * smoothstep(0.0, 0.01, gorge_pan(k, u)))
   # A bank stands all round the wide water, however low the country behind it lies.
   var bank = (1.0 - smoothstep(0.09, 0.17, up.x - fan_half(up.y, k))) * (1.0 - smoothstep(0.5, 0.64, up.y)) * smoothstep(0.02, -0.02, f) if k != 1 else 0.0
   if k != 1: bank = maxf(bank, (1.0 - smoothstep(0.09, 0.17, g.x - half - gorge_pan(k, u))) * smoothstep(0.0, 0.01, gorge_pan(k, u)))
   y = maxf(y, lerpf(y, high + 0.01 + 0.006 * absf(n1), bank))
   y = lerpf(y, high - 0.022, fan * maxf(env, bank))
   # The gorge itself: bare walls, a little fallen rock at their feet, and water from side to side under the falls.
   var rough = (0.012 * n2 + 0.02 * n1) * (1.0 - pour)
   # Where no water comes over, the wall leans back and its brim is worn round.
   var lean = (1.0 - pour) * {1: 0.05, 24: 0.035, 25: 0.085}[k]
   # The walls beside a falls line up with it, and lean back only farther on.
   if k == 25: lean *= smoothstep(0.64, 0.82, u) if u > 0.0 else smoothstep(-0.22, -0.4, u)
   var open = 1.0 - smoothstep(half - 0.004 - (0.3 * lean if k == 1 else 0.0), half + 0.012 + lean, g.x + rough)
   var bench = 0.0
   if k == 1:
    # One long cleft lies straight across the river; the gorge leaves it by a gap in the far wall.
    var lip = falls_lip(s)
    var slot = smoothstep(lip - 0.004, lip + 0.008, f) * (1.0 - smoothstep(0.08, 0.125, f - lip + 0.012 * n1)) * (1.0 - smoothstep(FACE[1], FACE[1] + 0.045, absf(s) + 0.015 * n2))
    open = maxf(open, slot)
    pour = maxf(pour, slot)
   var scree = 0.045 * (1.0 - pour) * smoothstep(half * 0.72, half, g.x)
   y = lerpf(y, minf(y, foot - 0.014 + scree), open * smoothstep(0.0, 0.25, env))
   # Half the water of Iguazu falls in two leaps, by way of a ledge full of trees.
   if k == 24: y = maxf(y, lerpf(y, lerpf(foot, high, 0.46) + 0.01 * n2, env * iguazu_ledge(u) * smoothstep(half - LEDGE - 0.006, half - LEDGE + 0.004, g.x) * open))
   if k == 25:
    # Goat Island stands between the two falls and runs a little way upstream.
    y = maxf(y, lerpf(y, high + 0.026, env * (1.0 - open) * (1.0 - smoothstep(0.066, 0.082, absf(u - GOAT) + 0.008 * n2)) * (1.0 - smoothstep(half + 0.078, half + 0.1, g.x + 0.01 * n2))))
   # Wooded islets part the water along the brink.
   for a in PARTS[k]:
    var isle = Vector2((f - falls_lip(s) + 0.03) * 0.6, s - a).length() if k == 1 else Vector2((g.x - half - 0.03) * 0.6, u - a).length()
    y = maxf(y, lerpf(y, high + 0.022, (1.0 - smoothstep(0.012, 0.028, isle)) * env * (1.0 - open)))
   # Upstream the river keeps the bed it cut for itself.
   stain(dye, FIRM, maxf(smoothstep(0.0, 0.3, env), bank) * (1.0 - smoothstep(0.42, 0.55, up.y) * float(up.x < g.x)))
   # A lake beside the gorge does not fill it.
   stain(dye, SUNK, open * smoothstep(0.1, 0.4, env))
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
   # Level with the country round it: only a skin of sinter and a brimming pool.
   y += 0.008 * (1.0 - smoothstep(0.2, 0.46, r)) - 0.016 * (1.0 - smoothstep(0.12, 0.2, r))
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
   var own = 1.0 - smoothstep(0.62, 0.98, d)
   var downs = low + big * (0.1 + 0.03 * n1 + 0.008 * sin(f * 9.0 + 3.0 * n1))
   # The turf runs level right up to the brink, and the wall drops from there in one clean face.
   y = lerpf(y, downs, own * lerpf(1.0, smoothstep(0.35, 0.8, y / maxf(low + 0.1, 0.01)), smoothstep(0.0, 0.12, sea)))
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
   y = lerpf(y, low, 1.0 - smoothstep(0.4, 0.86, d))
   y += 0.11 * big * pow(1.0 - smoothstep(0.16, 0.68, r), 1.5) + 0.012 * n2 * (1.0 - smoothstep(0.24, 0.5, d)) * smoothstep(0.2, 0.25, d)
   var q = Vector2(f * 0.92, s * 1.08).length() * (1.0 + 0.055 * absf(sin(turn * 10.0)) + 0.03 * sin(turn * 2.0 + 1.0))
   var up = 1.0 - smoothstep(0.148, 0.18, q)
   var flare = pow(1.0 - smoothstep(0.17, 0.31, q), 2.2)
   y += big * maxf(0.41 * up + 0.007 * n2 * up, 0.2 * flare)
   stain(dye, LAVA, 0.42 * (1.0 - smoothstep(0.25, 0.33, r)))
   stain(dye, OCHRE, 0.45 * smoothstep(0.28, 0.4, r) * (1.0 - smoothstep(0.44, 0.62, r + 0.1 * n2)))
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
   # A river of ice. It gathers high between the mountains, winds down a valley that it fills from side to side,
   # and spreads out over the water, where it breaks off in a blue wall.
   # Beside Torres del Paine it rises at the foot of that range instead of running over it.
   var head = 0.3 if w.tiles[id].adj.any(func(a): return w.tiles[a].get("natural_id", -1) == 29) else 0.0
   var way = s - 0.12 * sin(f * 4.2 + 0.5) * (1.0 - smoothstep(0.2, 0.7, f))
   var side = lerpf(0.13, 0.24, smoothstep(-0.9, 0.0, f)) + 0.025 * n1 + 0.27 * pow(smoothstep(0.3, 0.88, f), 1.3)
   var front = 0.84 - 0.75 * way * way + 0.02 * sin(way * 23.0) + 0.04 * n1
   var ice = (1.0 - smoothstep(side - 0.04, side, absf(way))) * (1.0 - smoothstep(front - 0.012, front + 0.012, f)) * smoothstep(-1.0 + head, -0.78 + head, f)
   var crev = (1.0 - smoothstep(0.0, 0.26, absf(sin(f * 30.0 + 3.0 * n1 + way * way * 26.0)))) * smoothstep(0.1, 0.6, f)
   var fall = smoothstep(0.35, -1.0, f)
   var top = maxf(0.0, minf(low, 0.03)) + big * (0.055 + 0.19 * fall - 0.03 * way * way / (side * side) + 0.004 * n2 + 0.006 * cos(way * 42.0 + 2.0 * n1) - 0.013 * crev)
   # The valley: slopes that climb away from the ice, highest at the back and low where they reach the bay.
   var out_ = absf(way) - side
   if out_ > -0.03:
    var rise = maxf(0.0, out_)
    var crest = 0.5 + 0.5 * sin(f * 9.0 + signf(way) * 1.7 + 4.0 * n1)
    var spine = 1.0 - absf(w.ridges.get_noise_3dv(v * 3.1))
    var on = (1.0 - smoothstep(0.62, 0.98, d)) * (1.0 - smoothstep(0.12, 0.42, sea)) * (1.0 - smoothstep(0.25, 0.55, f))
    var peak = (0.16 + 0.12 * crest + 0.11 * spine * spine + 0.03 * absf(n2)) * lerpf(1.25, 0.7, smoothstep(-0.5, 0.35, f))
    # Whatever stood here before leans back from the ice in an even slope.
    y = lerpf(y, minf(y, smin(y, top + 0.02 + 0.09 * smoothstep(0.0, 0.09, rise) + 0.7 * rise, 0.03)), 1.0 - smoothstep(0.62, 0.95, d))
    y = lerpf(y, maxf(y, top + 0.015 + big * (0.085 * smoothstep(0.0, 0.1, rise) + peak * smoothstep(0.03, 0.42, rise))), on)
    stain(dye, ICE, 0.95 * on * smoothstep(0.26, 0.36, (y - low) / big + 0.1 * n1 + 0.04 * n2))
   y = lerpf(y, maxf(top, y * float(sea < 0.02) * 0.6), ice)
   # Rubble along both edges, and a dark band down the middle where two streams of ice have met.
   y += 0.014 * big * exp(-pow((absf(way) - side - 0.015) / 0.022, 2.0)) * (1.0 - smoothstep(0.25, 0.5, f)) * smoothstep(-0.9 + head, -0.6 + head, f) * (1.0 - smoothstep(0.1, 0.5, sea))
   # More than whole: the shader draws this as solid glacier, not as snowy ground.
   stain(dye, ICE, 1.6 * ice)
   stain(dye, ICE, 1.6 * (1.0 - smoothstep(side - 0.03, side, absf(way))) * smoothstep(0.4, 0.5, f) * (1.0 - smoothstep(front + 0.07, front + 0.1, f)))
   stain(dye, LAVA, 0.8 * exp(-pow((absf(way) - side + 0.01) / 0.022, 2.0)) * smoothstep(-0.98 + head, -0.7 + head, f) * (1.0 - smoothstep(0.3, 0.55, f)))
   stain(dye, LAVA, 0.6 * exp(-pow((way - 0.035 - 0.02 * n1) / 0.011, 2.0)) * smoothstep(-0.98 + head, -0.7 + head, f) * (1.0 - smoothstep(0.3, 0.7, f)))
  22:
   # Broad and shallow, with walls of the desert's own sand and stone.
   y = lerpf(crater(y, low, d, 0.41, big * 0.8, n1, n2), y, smoothstep(0.7, 0.93, d))
   stain(dye, OCHRE, 1.0 - smoothstep(0.4, 0.6, d + 0.1 * n1))
  23:
   y = lerpf(y, low, 1.0 - smoothstep(0.45, 0.85, d))
   var lane = absf(s + avenue_bend(f)) + 0.008 * n2
   var on = 1.0 - smoothstep(0.62, 0.86, absf(f))
   stain(dye, OCHRE, on * (1.0 - smoothstep(0.03, 0.06, lane)))
   stain(dye, OCHRE, 0.4 * (1.0 - smoothstep(0.3, 0.8, d + 0.3 * n1)))
  26:
   # A trough planed out by ice through a high tableland of granite, down the middle of three tiles. Its floor is
   # level meadow, its walls are sheer.
   var env = 1.0 - smoothstep(0.5, 0.95, d)
   # The high country has been ground smooth: broad swells and bald domes, with woods between them.
   var swell = w.detail.get_noise_3dv(v * 2.4)
   var knob = smoothstep(0.05, 0.45, w.detail.get_noise_3dv(v * 4.1 + Vector3(3.3, 1.2, 7.7)))
   var side = signf(s - yosemite_bend(f))
   var out = absf(s - yosemite_bend(f))
   # El Capitan's nose stands out into the valley; its back runs level into the plateau.
   var cap = exp(-pow((f - 0.86) / 0.15, 2.0)) * float(side < 0.0)
   var half = yosemite_half(f) - 0.05 * cap
   var rim = low + big * ((0.21 + 0.05 * swell + 0.05 * knob) * (1.0 - 0.5 * smoothstep(0.95, 1.4, f)) * (1.0 - 0.62 * smoothstep(0.12, 0.85, d)) + 0.11 * cap * (1.0 - smoothstep(0.06, 0.36, out - half)))
   # Cathedral Rocks stand across from it, three blunt spires in a row.
   for e in [0.72, 0.83, 0.95]:
    var q = Vector2(f - e, (s - yosemite_bend(e) - yosemite_half(e) - 0.085) * 0.7).length() / 0.1
    rim = maxf(rim, low + big * (0.39 - 0.14 * e) * pow(maxf(0.0, 1.0 - q * q * 0.8), 0.8))
   # Walls a mile high, broken by buttresses and recesses.
   var wall = smoothstep(half, half + 0.06, out + 0.016 * sin(f * 38.0 + 4.0 * n1) + 0.02 * n1)
   wall = maxf(wall, smoothstep(-0.2, -0.28, f + 0.04 * n1))
   var bed = low + 0.012 * smoothstep(0.3, 1.0, out / half)
   # Fallen rock lies along the foot of the walls.
   var talus = 0.05 * big * smoothstep(half * 0.72, half, out) * (1.0 - wall)
   var form = lerpf(bed + talus, rim, wall)
   # Half Dome: a round back, and a face split clean away, over the head of the valley.
   var hd = Vector2(f - 0.12, s - yosemite_bend(0.12) - 0.3)
   var dome = pow(maxf(0.0, 1.0 - pow(hd.length() / 0.21, 2.2)), 0.6) * smoothstep(-0.09, -0.055, hd.y + 0.22 * hd.x)
   form = smax(form, low + big * (0.08 + 0.38 * dome), 0.03) if hd.length() < 0.26 and wall > 0.5 else form
   y = lerpf(y, form, env)
  27:
   # The archipelago as it lies: the seahorse of Isabela with its five volcanoes, Fernandina in its crook, and the
   # lesser islands strung out to the east. Low shields, black at the shore, with a sunken crater on top.
   y = lerpf(y, minf(y, -0.045), 1.0 - smoothstep(0.55, 0.95, d))
   var land = -0.08
   var black = 0.0
   for e in ISLES_OF_TORTOISES:
    var q = Vector2(s - e[0] * DEGREE, f - e[1] * DEGREE).rotated(e[4])
    q.y *= e[5]
    var gap = q.length() / (e[2] * DEGREE)
    if gap > 1.9: continue
    gap += 0.16 * n1 + 0.06 * n2
    var hill = 0.022 + e[3] * big * pow(clampf(1.0 - gap, 0.0, 1.0), 0.9) if gap < 1.0 else 0.022 - 0.16 * (gap - 1.0)
    var pit = 1.0 - smoothstep(0.16, 0.25, gap)
    if e[3] > 0.06: hill -= e[3] * 0.42 * pit
    land = smax(land, hill, 0.012)
    if gap < 1.3: black = maxf(black, maxf(smoothstep(0.7, 0.95, gap + 0.3 * n1), pit * float(e[3] > 0.06)) if hill > land - 0.02 else 0.0)
   y = maxf(y, land)
   stain(dye, LAVA, 0.95 * black * smoothstep(-0.03, 0.0, land))
  28:
   # Four faces, four ridges and a bent tip. It stands alone above its glaciers and meadows.
   var lean = off - ax[0] * 0.05 * smoothstep(0.3, 0.0, d)
   var a = atan2(lean.dot(ax[1]), lean.dot(ax[0]))
   var r0 = lean.length()
   var ridge = pow(absf(cos(a * 2.0)), 3.0)
   var r = r0 * (1.2 - 0.42 * ridge) + 0.012 * n1
   var spire = pow(clampf(1.0 - r / 0.42, 0.0, 1.0), 1.22 - 0.2 * ridge)
   # The shoulder on the Hörnli ridge, and the flat snowfields its feet stand in.
   var notch = 0.03 * exp(-pow((r0 - 0.13) / 0.02, 2.0)) * ridge
   var skirt = 0.17 * big * pow(clampf(1.0 - (d + 0.05 * n1) / 0.9, 0.0, 1.0), 1.3)
   var env = 1.0 - smoothstep(0.55, 0.92, d)
   y = lerpf(y, minf(y, low + 0.12) , env)
   y = maxf(y, lerpf(y, low + skirt + big * (0.66 * spire + notch) + 0.012 * n2 * smoothstep(0.03, 0.12, r0), env))
  29:
   # One long massif over both tiles, rising out of the steppe in spurs and scree: three blunt towers of granite close
   # together at one end, the horns with their dark caps in the middle, snowy Paine Grande at the other, and a lake
   # at the foot of it all.
   var env = 1.0 - smoothstep(0.55, 0.95, d)
   y = lerpf(y, low + 0.02 + 0.03 * n1, env)
   var over = s - PAINE
   var past = maxf(0.0, maxf(-f - 0.05, f - 1.08))
   var spur = 0.5 + 0.5 * sin(f * 21.0 + 5.0 * n1 + 2.0 * over)
   var back = Vector2(past, over).length() * (1.28 - 0.42 * spur * smoothstep(0.04, 0.2, absf(over))) + 0.03 * n1
   y += env * big * (0.27 * pow(clampf(1.0 - back / 0.5, 0.0, 1.0), 1.25) + 0.012 * n2 * smoothstep(0.4, 0.2, back))
   # Paine Grande: a broad white mountain with lesser summits on its shoulders.
   for e in [[1.02, 0.0, 0.57, 0.48], [0.85, -0.05, 0.4, 0.36], [1.21, -0.03, 0.42, 0.37], [1.03, -0.2, 0.36, 0.35]]:
    var q = Vector2(f - e[0], over - e[1])
    if q.length() > e[3]: continue
    var rib = pow(absf(cos(atan2(q.y, q.x) * 2.5 + e[0] * 5.0)), 2.0)
    y = smax(y, low + big * e[2] * pow(clampf(1.0 - q.length() * (1.25 - 0.3 * rib) / e[3], 0.0, 1.0), 1.2), 0.012)
    stain(dye, ICE, 0.95 * smoothstep(0.15, 0.22, (y - low) / big + 0.1 * n1 + 0.04 * n2) * smoothstep(e[3], e[3] * 0.8, q.length()))
   # The horns: long slopes that sweep up to a point and fall off short on the other side.
   for e in HORNS:
    var q = Vector2((f - e[0]) * e[4], over - e[1])
    var g = Vector2(q.x / (e[2] * (1.7 if q.x < 0.0 else 0.62)), q.y / e[2]).length() + 0.06 * n1 + 0.05 * absf(sin(atan2(q.y, q.x) * 4.0))
    if g > 1.0: continue
    y = smax(y, low + big * e[3] * (0.36 + 0.64 * pow(1.0 - g, 1.35 if q.x < 0.0 else 0.85)) * smoothstep(1.0, 0.72, g), 0.012)
    # Black slate on top of pale granite, parted by a line as if drawn with a ruler.
    stain(dye, LAVA, 0.95 * smoothstep(0.0, 0.02, (y - low) / big - e[3] * 0.62 + 0.05 * q.x) * (1.0 - smoothstep(0.55, 0.75, g)))
   # The towers: square shafts of clean rock, blunt on top, standing on their own rubble.
   for e in TOWERS:
    var q = Vector2(f - e[0], over - e[1]).rotated(e[4])
    var g = pow(pow(absf(q.x), 2.6) + pow(absf(q.y * 1.12), 2.6), 1.0 / 2.6) / e[2] + 0.1 * n1
    if g > 2.6: continue
    # Cracks run the whole height of the walls, and the tops are broken, not rounded.
    g += 0.09 * absf(sin(atan2(q.y, q.x) * 5.0 + e[4])) * smoothstep(0.25, 0.8, g) + 0.05 * n2
    var shaft = 1.0 - smoothstep(0.5, 1.2, g)
    var crown = 1.0 - 0.1 * g - 0.2 * q.x / e[2] - 0.12 * floor(1.5 + 1.5 * sin(q.y / e[2] * 3.0 + e[4])) / 3.0 + 0.08 * n2
    y = smax(y, low + big * e[3] * maxf(shaft * crown, 0.6 * pow(1.0 - smoothstep(0.6, 2.6, g), 1.2)), 0.01)
   var pool = Vector2((f - LAKE_PAINE[0]) / LAKE_PAINE[2], (s - LAKE_PAINE[1]) / LAKE_PAINE[3]).length() + 0.22 * n1 + 0.08 * sin(f * 17.0)
   var shore = tarn(w, id, k)
   # A low bank all round holds the water in.
   y = lerpf(clampf(y, shore + 0.004, shore + 0.02) + 0.03 * maxf(0.0, pool - 1.0), y, smoothstep(1.15, 2.3, pool))
   if pool < 1.05: y = shore - 0.04 * smoothstep(1.0, 0.7, pool) + 0.004 * smoothstep(0.95, 1.05, pool)
  30:
   # Limestone hills as steep and round as loaves, standing in ranks on both banks of a slow green river.
   y = lerpf(y, smin(y, low + 0.03, 0.02), 1.0 - smoothstep(0.4, 0.7, d))
   for e in posts(w, id, k):
    var q = off - ax[0] * e[0] - ax[1] * e[1]
    if q.length() > e[2] * 1.9: continue
    q = Vector2(q.dot(ax[0]) * cos(e[4]) + q.dot(ax[1]) * sin(e[4]), (q.dot(ax[1]) * cos(e[4]) - q.dot(ax[0]) * sin(e[4])) * e[5])
    var gap = q.length() / e[2] + 0.16 * n1 + 0.05 * n2
    if gap > 1.25: continue
    var hill = pow(maxf(0.0, 1.0 - pow(clampf(gap, 0.0, 1.0), 1.9)), 0.85)
    y = maxf(y, low + big * e[3] * hill * (1.0 + 0.3 * n1))
    stain(dye, FIRM, 1.0 - smoothstep(1.0, 1.2, gap))
  31:
   # A tableland of bare gneiss over three tiles, split to below the sea by a cut that ice made. It comes in between
   # two of them and ends in the third. The Pulpit hangs over the water.
   var land = 1.0 - smoothstep(0.35, 0.75, sea)
   var env = (1.0 - smoothstep(0.5, 0.95, d)) * land
   # The top is a bare, rolling fell, scraped smooth and stepped along its joints.
   var swell = w.detail.get_noise_3dv(v * 2.3)
   var step_ = (swell + 0.5) * 7.0
   var bench = (floorf(step_) + smoothstep(0.55, 0.95, step_ - floorf(step_))) / 7.0 - 0.5
   var table_ = low + big * (0.185 + 0.08 * swell + 0.06 * bench + 0.02 * n1 + 0.004 * n2) * (1.0 - 0.6 * smoothstep(0.1, 0.8, d))
   y = lerpf(y, table_, env)
   var out = s - fjord_bend(f)
   var half = fjord_half(f)
   var cut = (1.0 - smoothstep(half, half + 0.055, absf(out) + 0.014 * sin(f * 31.0 + 5.0 * n1) + 0.012 * n1)) * smoothstep(-0.3, -0.22, f + 0.02 * n1) * (1.0 - smoothstep(0.85, 1.05, d))
   # A square block, dead level on top, with nothing on three sides.
   var pulpit = smoothstep(0.045, 0.038, absf(f - 0.62)) * smoothstep(-half + 0.052, -half + 0.045, out) * float(out < 0.0)
   y = lerpf(y, -0.07, cut * (1.0 - pulpit))
   if pulpit > 0.0: y = lerpf(y, low + big * 0.215, pulpit * env * smoothstep(-half - 0.08, -half - 0.05, out))
   stain(dye, SUNK, cut * (1.0 - pulpit))
  32:
   y = lerpf(y, low + 0.02 * n1, 0.8 * (1.0 - smoothstep(0.4, 0.75, d)))
   var lane = absf(s - grove_path(f)) + 0.004 * n2
   y -= 0.004 * (1.0 - smoothstep(0.026, 0.04, lane)) * (1.0 - smoothstep(0.42, 0.55, absf(f)))
   stain(dye, CHALK, 0.7 * (1.0 - smoothstep(0.026, 0.036, lane)) * (1.0 - smoothstep(0.42, 0.55, absf(f))))
  33:
   # A mountain that fell in on itself. Rain and snow have filled the hole with the bluest water there is.
   var env = 1.0 - smoothstep(0.6, 0.97, d)
   var r = d + 0.03 * n1 + 0.008 * n2 + 0.012 * sin(turn * 5.0 + 1.0)
   var rim = low + big * (0.125 + 0.03 * n1 + 0.018 * sin(turn * 3.0) + 0.012 * n2)
   var flank = lerpf(low, rim, pow(clampf(1.0 - (r - 0.35) / 0.6, 0.0, 1.0), 1.5)) - 0.014 * absf(sin(turn * 9.0 + 2.0 * n1)) * smoothstep(0.37, 0.47, r)
   var lake = tarn(w, id, k)
   var hole = lerpf(lake - 0.09, rim, smoothstep(0.265, 0.355, r))
   y = lerpf(y, hole if r < 0.355 else flank, env if r > 0.355 else 1.0)
   # Wizard Island, a cinder cone with a dimple of its own.
   var wiz = (off - ax[0] * 0.13 - ax[1] * 0.11).length() + 0.006 * n1
   y = maxf(y, lake + big * (0.085 * (1.0 - wiz / 0.062) - 0.02 * (1.0 - smoothstep(0.006, 0.014, wiz))) if wiz < 0.1 else y)
   stain(dye, CHALK, 0.35 * smoothstep(0.27, 0.3, r) * (1.0 - smoothstep(0.335, 0.36, r)))
   stain(dye, LAVA, 0.5 * (1.0 - smoothstep(0.05, 0.08, wiz)))
 return P.unlift(y)

## The line the Paine massif stands on, then its towers (along, across, half width, height, turn) and its horns (the
## last number says which way they lean).
const PAINE = -0.2
const TOWERS = [[-0.13, 0.02, 0.125, 0.45, 0.3], [0.05, -0.04, 0.15, 0.54, 0.9], [0.23, 0.02, 0.12, 0.41, 1.4]]
const HORNS = [[0.46, 0.03, 0.185, 0.48, 1.0], [0.67, 0.0, 0.2, 0.55, 1.0]]
## The lake: ahead, aside, half its length and half its breadth.
const LAKE_PAINE = [0.5, 0.33, 0.42, 0.085]
static func yosemite_bend(f): return 0.05 * sin(f * 4.4 + 0.4)
static func yosemite_half(f): return 0.125 + 0.018 * sin(f * 11.0 + 1.0) + 0.1 * smoothstep(0.9, 1.5, f)
static func fjord_bend(f): return 0.07 * sin(f * 5.2 + 0.4) * (1.0 - smoothstep(0.8, 1.2, f))
static func fjord_half(f): return 0.085 + 0.012 * sin(f * 13.0) + 0.09 * smoothstep(0.75, 1.3, f) - 0.035 * smoothstep(0.3, -0.25, f)
## The islands of the Galápagos in degrees east and north of their middle: breadth, height, turn and how slender.
## The first five are the volcanoes of Isabela.
const DEGREE = 0.55
const ISLES_OF_TORTOISES = [[-0.8, 0.42, 0.21, 0.15, 0.0, 1.0], [-0.73, 0.21, 0.2, 0.11, 0.0, 1.0], [-0.57, -0.04, 0.22, 0.1, 0.0, 1.0], [-0.62, -0.43, 0.32, 0.12, 0.2, 1.15], [-0.88, -0.54, 0.21, 0.15, 0.0, 1.0],
 [-1.02, 0.03, 0.2, 0.15, 0.0, 1.0], [-0.17, 0.15, 0.24, 0.1, -0.2, 1.4], [0.22, -0.24, 0.26, 0.1, 0.0, 1.15], [1.03, -0.5, 0.15, 0.08, -0.7, 1.4], [1.2, -0.34, 0.14, 0.04, -0.7, 1.5], [0.12, -0.9, 0.13, 0.07, 0.0, 1.0], [0.88, -0.96, 0.12, 0.03, 0.2, 1.7],
 [-0.2, 0.9, 0.12, 0.08, 0.5, 1.3], [0.08, 0.7, 0.12, 0.05, 0.0, 1.2], [0.6, 0.72, 0.09, 0.03, 0.0, 1.0], [0.49, -0.42, 0.08, 0.03, 0.0, 1.3], [-0.12, -0.21, 0.07, 0.04, 0.0, 1.2], [-0.16, -0.01, 0.055, 0.035, 0.0, 1.0]]

## How far a point lies outside the ground of a wonder of several tiles: nothing between their centres.
static func whole_gap(w, id, v):
 var ids = table(w, id)
 var P = w.tiles
 if ids.size() < 2: return v.distance_to(P[id].p) / w.spacing
 var best = INF
 var inside = ids.size() == 3
 var sense = 0.0
 for k in ids.size():
  var a = P[ids[k]].p
  var ab = P[ids[(k + 1) % ids.size()]].p - a
  best = minf(best, v.distance_to(a + ab * clampf((v - a).dot(ab) / ab.length_squared(), 0.0, 1.0)))
  var side = signf(ab.cross(v - a).dot(v))
  if sense == 0.0: sense = side
  elif side != sense: inside = false
 return 0.0 if inside else best / w.spacing

## The line down the middle of the gorge below a great falls: the river's own course, from the brink on.
const GORGE = {1: 0.062, 24: 0.17, 25: 0.125}
static func gorge(w, id, k):
 var key = [id, "gorge"]
 if not w._facets.has(key):
  var ax = w.facet(id, k)
  var skip = 0.06 if k == 1 else GORGE[k]
  var pts = PackedVector3Array([(ax[2] + ax[0] * skip * w.spacing).normalized()])
  var j = id
  for n in 2:
   if w.tiles[j].river < 0 or w.tiles[j].water: break
   for f in range(12 if n == 0 else 1, 33, 2):
    var p = w.river_at(j, f / 32.0)[0]
    if n == 0 and (p - ax[2]).dot(ax[0]) < (skip + 0.07) * w.spacing: continue
    pts.append(p)
   j = w.tiles[j].river
  var miles = PackedFloat32Array([0.0])
  for n in range(1, pts.size()): miles.append(miles[n - 1] + pts[n].distance_to(pts[n - 1]) / w.spacing)
  w._facets[key] = [pts, miles]
 return w._facets[key]

## Where a point lies about the gorge: how far from its middle, how far down it, and the place on its rim, counted
## from the head of the gorge along either wall.
static func gorge_at(w, id, k, v: Vector3):
 var g = gorge(w, id, k)
 var pts: PackedVector3Array = g[0]
 var best: float = INF
 var at: int = 0
 var x: float = 0.0
 for n: int in pts.size() - 1:
  var from: Vector3 = pts[n]
  var ab: Vector3 = pts[n + 1] - from
  var u: float = clampf((v - from).dot(ab) / ab.length_squared(), 0.0, 1.0)
  var gap: float = v.distance_squared_to(from + ab * u)
  if gap < best:
   best = gap
   at = n
   x = u
 var down = lerpf(g[1][at], g[1][at + 1], x)
 var side = (v - pts[at]).dot((pts[at + 1] - pts[at]).cross(v))
 var turn = GORGE[k] * PI * 0.5
 var u = signf(side) * (turn + down)
 if at == 0 and x <= 0.0:
  var ax = w.facet(id, k)
  var o = v - pts[0]
  u = atan2(o.dot(ax[1]), maxf(0.0, -o.dot(ax[0]))) * GORGE[k]
 return Vector3(sqrt(best) / w.spacing, down, u)

## The point of the rim that lies so far round, `out` beyond it, and the way that looks into the gorge from there.
static func gorge_rim(w, id, k, u, out = 0.0):
 var g = gorge(w, id, k)
 var pts = g[0]
 var turn = GORGE[k] * PI * 0.5
 var r = (gorge_half(k, u) + out) * w.spacing
 if absf(u) <= turn:
  var ax = w.facet(id, k)
  var a = u / GORGE[k]
  var way = ax[1] * sin(a) - ax[0] * cos(a)
  return [(pts[0] + way * r).normalized(), -way]
 var x = absf(u) - turn
 var n = 0
 while n < pts.size() - 2 and g[1][n + 1] < x: n += 1
 var p = pts[n].lerp(pts[n + 1], clampf((x - g[1][n]) / (g[1][n + 1] - g[1][n]), 0.0, 1.0))
 # Headings are blended, so the rim does not jump from one stretch to the next.
 var here = (pts[n + 1] - pts[n]).normalized()
 var next = (pts[mini(n + 2, pts.size() - 1)] - pts[mini(n + 1, pts.size() - 2)]).normalized()
 var way = here.lerp(next, clampf((x - g[1][n]) / (g[1][n + 1] - g[1][n]) - 0.5, 0.0, 0.5)).cross(p).normalized() * signf(u)
 return [(p + way * r).normalized(), -way]

static func gorge_half(k, u):
 var x = absf(u)
 match k:
  24: return GORGE[24] * (1.0 + 0.07 * sin(u * 34.0) + 0.05 * sin(u * 59.0 + 1.0)) * (1.0 - 0.3 * smoothstep(0.75, 1.15, x))
  25: return GORGE[25] * (1.0 + 0.03 * sin(u * 40.0)) * (1.0 - 0.22 * smoothstep(0.66, 1.0, x))
 return GORGE[1]

## Where water comes over the rim, and how far back from it the river lies spread out there.
static func pours(k, u):
 match k:
  24: return 1.0 - smoothstep(0.78, 0.84, absf(u))
  # The Horseshoe at the head of the gorge, and the American Falls on the wall beyond Goat Island.
  25: return maxf(1.0 - smoothstep(0.2, 0.22, absf(u)), smoothstep(0.36, 0.38, u) * (1.0 - smoothstep(0.6, 0.63, u)))
 return 0.0
static func gorge_pan(k, u):
 match k:
  24: return 0.085 * (1.0 - smoothstep(0.55, 0.86, absf(u)))
  25: return 0.1 * (1.0 - smoothstep(0.18, 0.24, absf(u))) + 0.165 * smoothstep(0.1, 0.24, u) * (1.0 - smoothstep(0.36, 0.44, u)) + 0.1 * smoothstep(0.32, 0.42, u) * (1.0 - smoothstep(0.57, 0.68, u))
 return 0.0
static func grove_path(f): return 0.075 * sin(f * 7.0)
const LEDGE = 0.05
## Sheer in the Devil's Throat, in two leaps everywhere else.
static func iguazu_ledge(u): return smoothstep(0.17, 0.2, absf(u)) * (1.0 - smoothstep(0.76, 0.82, absf(u)))

## Level of a lake that a wonder holds high above the sea, as it is drawn.
static func tarn(w, id, k):
 var key = [id, "tarn"]
 if not w._facets.has(key):
  var P = w.get_script()
  w._facets[key] = P.lift(maxf(0.03, w.tiles[id].base)) + (0.045 if k == 33 else 0.02)
 return w._facets[key]

## How far to each side the face of each great falls reaches.
const FACE = {1: 0.4}
const PARTS = {1: ISLES, 24: [-0.73, -0.55, -0.41, -0.24, 0.23, 0.37, 0.5, 0.69], 25: []}
const GOAT = 0.285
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
 if k == 30:
  w._facets[key] = loaves(w, id, k)
  return w._facets[key]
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

## The hills of the Li, which leave the river its room.
static func loaves(w, id, k):
 var t = w.tiles[id]
 var ax = w.facet(id, k)
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([w.world_seed, id, "loaves"])
 var out = []
 var water = PackedVector3Array()
 for j in [id] + t.adj:
  if w.tiles[j].river < 0 or j != id and w.tiles[j].river != id: continue
  for f in 13: water.append(w.river_at(j, f / 12.0)[0])
 for n in 420:
  if out.size() >= 19: break
  var a = rng.randf() * TAU
  var r = 0.56 * sqrt(rng.randf())
  var at = Vector2(cos(a), sin(a)) * r
  var wide = lerpf(0.125, 0.06, minf(1.0, n / 110.0)) * rng.randf_range(0.8, 1.15)
  var v = (t.p + (ax[0] * at.x + ax[1] * at.y) * w.spacing).normalized()
  var room = INF
  for b in t.adj: room = minf(room, (v.distance_squared_to(w.tiles[b].p) - v.distance_squared_to(t.p)) / (2.0 * t.p.distance_to(w.tiles[b].p) * w.spacing))
  if room < wide + 0.01: continue
  var clear = INF
  for q in water: clear = minf(clear, v.distance_to(q) / w.spacing)
  if clear < wide * 0.8 + 0.08: continue
  if out.any(func(e): return at.distance_to(Vector2(e[0], e[1])) < (wide + e[2]) * 0.86): continue
  var tall = wide * rng.randf_range(1.9, 3.0)
  out.append([at.x, at.y, wide, tall, rng.randf() * TAU, rng.randf_range(1.0, 1.3)])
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
## How far the river has spread to each side, so far above the brink.
static func fan_half(x, k = 1):
 if k == 24: return lerpf(0.12, 0.24, smoothstep(0.5, 0.1, x))
 if k == 25: return lerpf(0.12, 0.22, smoothstep(0.5, 0.1, x))
 return lerpf(0.09, 0.38, smoothstep(0.46, 0.02, x))
## The river above a falls, from the brink upward. For a point: how far from it, and how far above the brink.
static func feed_at(w, id, k, v: Vector3):
 var key = [id, "feed"]
 if not w._facets.has(key):
  var line = PackedVector3Array()
  for n in range(10, -1, -2): line.append(w.river_at(id, n / 32.0)[0])
  var up = w.river_stem(id)
  if up >= 0: for n in range(30, 14, -2): line.append(w.river_at(up, n / 32.0)[0])
  elif w.tiles[id].has("inlet"): line.append((line[line.size() - 1] * 0.7 + w.tiles[w.tiles[id].inlet].p * 0.3).normalized())
  var run = PackedFloat32Array([0.0])
  for n in range(1, line.size()): run.append(run[n - 1] + line[n].distance_to(line[n - 1]) / w.spacing)
  w._facets[key] = [line, run]
 var pts: PackedVector3Array = w._facets[key][0]
 var miles: PackedFloat32Array = w._facets[key][1]
 var best: float = INF
 var x: float = 0.0
 for n: int in pts.size() - 1:
  var from: Vector3 = pts[n]
  var ab: Vector3 = pts[n + 1] - from
  var u: float = clampf((v - from).dot(ab) / ab.length_squared(), 0.0, 1.0)
  var gap: float = v.distance_squared_to(from + ab * u)
  if gap < best:
   best = gap
   x = lerpf(miles[n], miles[n + 1], u)
 return Vector2(sqrt(best) / w.spacing, x)
static func avenue_bend(f): return 0.07 * sin(f * 4.6)
