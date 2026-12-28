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
const REACH = {1: 1.0, 2: 0.6, 3: 1.0, 5: 0.8, 8: 1.0, 9: 1.0, 10: 1.6, 11: 0.75, 12: 0.62, 13: 0.8, 14: 0.95, 15: 0.6, 16: 1.0, 17: 1.0, 18: 0.95, 19: 0.9, 20: 0.95, 21: 1.0, 22: 0.95, 23: 0.9, 24: 1.0, 25: 1.0, 26: 1.0, 27: 1.0, 28: 0.95, 29: 1.0, 30: 0.72, 31: 1.0, 32: 0.8, 33: 0.98, 34: 1.0, 35: 1.0, 36: 0.98, 37: 0.9, 38: 0.86, 41: 0.8, 39: 1.0, 40: 1.0, 43: 0.95, 44: 1.0, 45: 1.0, 46: 1.0, 47: 1.0, 48: 1.0, 49: 0.95, 50: 1.0, 51: 1.0, 52: 0.9, 53: 1.0, 54: 1.0, 55: 1.0, 56: 0.8, 57: 0.95, 58: 1.0}
## Great mountains that stand alone keep their shape and proportions but are drawn this many times larger, so that their
## long slopes run out over the tiles beside them.
const GROWN = {4: 1.45, 9: 1.5, 36: 1.5, 39: 1.4, 48: 1.2, 49: 1.35}
static func reach(k): return (1.12 if k == 4 else REACH.get(k, 0.0)) * GROWN.get(k, 1.0)
## Wonders of several tiles that are shaped as one. Their distances are measured from the whole of them.
const WHOLE = [1, 3, 16, 24, 25, 26, 27, 29, 31, 35, 37, 40, 44, 45, 46, 47, 50, 51, 53, 54, 55, 58]
## Peaks worked out here and not by the ranges around them.
const PEAKS = [3, 4, 9, 16, 26, 28, 29, 31, 33, 35, 36, 39, 40, 41, 43, 44, 45, 46, 47, 48, 49, 50, 53, 54, 58]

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
  44:
   # Along the chain of islands, always toward the north and east.
   for a in table(w, t.wonder_center): if a != t.wonder_center: out = w.tiles[a].p - w.tiles[t.wonder_center].p
   var up = Vector3.UP.slide(t.p).normalized()
   if out.dot(up + 0.4 * Vector3.UP.cross(t.p).normalized()) < 0.0: out = -out
  54:
   # Ahead is west, so that north is always on the same hand.
   for a in table(w, t.wonder_center): if a != t.wonder_center: out = w.tiles[a].p - w.tiles[t.wonder_center].p
   if out.dot(Vector3.UP.cross(t.p)) > 0.0: out = -out
  45, 55: for b in table(w, t.wonder_center): for a in w.tiles[b].adj: if w.tiles[a].water and w.tiles[a].kind != "Lake": out += w.tiles[a].p - w.tiles[b].p
  40:
   # From the middle of the two tiles the table covers, out along the cape.
   for a in table(w, t.wonder_center): out += w.tiles[a].p * (2.0 if w.tiles[a].has("cape") else -1.0)
  26, 29, 31, 35, 37, 46, 47, 51, 53:
   # Down the valley between the outer two tiles, or toward the lake.
   for a in table(w, t.wonder_center): if a != t.wonder_center: out += w.tiles[a].p - w.tiles[t.wonder_center].p
  27, 38, 41, 43, 49: out = Vector3.UP
  58:
   # Its eastern cape lies in whichever of the three tiles is farthest east.
   var ids = table(w, t.wonder_center)
   var mid = Vector3.ZERO
   for a in ids: mid += w.tiles[a].p
   mid = mid.normalized()
   for a in ids: if out == Vector3.ZERO or absf(bearing(w, ids, a)) < absf(bearing(w, ids, id)): 
    out = w.tiles[a].p - mid
    id = a
  # The pass opens to the south, where the sun and the traveller come from.
  50: out = Vector3.DOWN if t.p.y > 0.0 else Vector3.UP
  17, 21, 34, 39: for a in t.adj: if w.tiles[a].water and w.tiles[a].kind != "Lake": out += w.tiles[a].p - t.p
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

## The way from the middle of a wonder to one of its tiles, counted from east toward north.
static func bearing(w, ids, id):
 var mid = Vector3.ZERO
 for a in ids: mid += w.tiles[a].p
 mid = mid.normalized()
 var east = Vector3.UP.cross(mid).normalized()
 var o = w.tiles[id].p - mid
 return atan2(o.dot(mid.cross(east)), o.dot(east))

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
 # A grown mountain is measured in its own, longer units, and stands as much higher.
 var big = GROWN.get(k, 1.0)
 d /= big
 var y = P.lift(h)
 var low = P.lift(maxf(0.03, plain))
 var ax = w.facet(id, k)
 var off = (v - t.p) / (w.spacing * big)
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
   # The roof of the world, over three tiles: a three-sided pyramid where they meet, and its great neighbours on
   # knife ridges round about it. Between them lie the hanging valleys and the long white Western Cwm.
   off = (v - ax[2]) / w.spacing
   f = off.dot(ax[0])
   s = off.dot(ax[1])
   var env = 1.0 - smoothstep(0.45, 0.95, d)
   var fold = 1.0 - absf(w.ridges.get_noise_3dv(v * 2.2))
   var peak = 0.16 + 0.2 * fold * fold + 0.03 * n1 + 0.012 * n2
   for e in GIANTS:
    var q = Vector2(f - e[0], s - e[1])
    var gap = q.length()
    if gap > e[3]: continue
    var a = atan2(q.y, q.x) + e[4]
    var ridge = pow(absf(cos(a * 1.5)), 5.0)
    var r = gap * (1.2 - 0.52 * ridge) + 0.02 * n1 * smoothstep(0.0, 0.1, gap)
    var face = pow(clampf(1.0 - r / (e[3] * 0.86), 0.0, 1.0), 1.22 - 0.16 * ridge)
    var flute = absf(sin(a * 9.0 + 2.5 * n1)) * smoothstep(0.03, 0.16, gap) * (1.0 - smoothstep(0.35, 0.6, gap)) * (1.0 - ridge)
    peak = smax(peak, 0.14 + e[2] * face - 0.035 * flute + 0.014 * n2 * smoothstep(0.02, 0.1, gap), 0.035)
   # Arêtes tie the summits together.
   for n in range(1, GIANTS.size()):
    var a = Vector2(GIANTS[n][0], GIANTS[n][1])
    var u = clampf(Vector2(f, s).dot(a) / a.length_squared(), 0.0, 1.0)
    var gap = Vector2(f, s).distance_to(a * u) + 0.015 * n1
    var crest = lerpf(GIANTS[0][2], GIANTS[n][2], u) * (0.94 - 1.05 * u * (1.0 - u)) + 0.1
    peak = smax(peak, crest - 1.5 * gap + 0.014 * n2, 0.03)
   y = lerpf(y, smax(y, peak * lerpf(0.62, 1.0, env), 0.05), env)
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
   # Fuji after its photograph: a small level rim, the steepest ground just below it, and one long curve easing out to
   # nothing. It is a good deal wider than it is tall.
   # Where the sea is near, its foot runs out and makes a shore of its own.
   var land = maxf(1.0 - smoothstep(0.0, 0.45, sea), 1.0 - smoothstep(0.3, 0.62, d + 0.05 * n1))
   var r = d + 0.006 * n1
   var own = 1.0 - smoothstep(0.42, 0.95, d)
   y = lerpf(y, low, own * land)
   var t_ = clampf((r - 0.045) / 0.72, 0.0, 1.0)
   var rib = absf(sin(turn * 8.0 + 3.0 * n1)) * smoothstep(0.06, 0.16, d) * (1.0 - smoothstep(0.3, 0.6, d))
   y += land * big * (0.215 * pow(1.0 - t_, 1.95) - 0.009 * (1.0 - smoothstep(0.012, 0.04, d)) - 0.0045 * rib)
   stain(dye, LAVA, 0.4 * land * (1.0 - smoothstep(0.24, 0.5, d + 0.12 * n1)))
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
   var half = lerpf(0.34, 0.15, smoothstep(0.05, 1.4, e.x)) + 0.09 * lump
   # Ground behind the columns shelves up into a low headland.
   y = lerpf(y, smin(y, low + 0.05, 0.03), 1.0 - smoothstep(0.35, 0.8, d))
   if e.x < 0.06 + 0.12 * lump or e.x > 1.47 or absf(e.y) > half: return P.unlift(y)
   var pave = (lerpf(0.085, 0.016, clampf((e.x - 0.1) / 1.2, 0.0, 1.0)) - 0.055 * smoothstep(1.3, 1.5, e.x + 0.1 * lump)) * (0.6 + 0.4 * big) + 0.03 * lump * smoothstep(1.5, 0.7, e.x) + (0.024 * chance - 0.01) * smoothstep(0.0, 0.05, seam)
   # Toward the edges the pavement breaks down in steps.
   pave -= 0.05 * smoothstep(half * 0.55, half, absf(e.y)) * (0.5 + chance)
   y = lerpf(y, pave, smoothstep(0.0, 0.16, e.x)) if e.x < 0.16 else pave
   stain(dye, LAVA, 1.0)
  11:
   y = lerpf(y, low, 1.0 - smoothstep(0.38, 0.72, d))
   var r = d + 0.02 * n1
   # Level with the country round it: only a skin of sinter and a brimming pool.
   y += 0.008 * (1.0 - smoothstep(0.2, 0.46, r)) - 0.016 * (1.0 - smoothstep(0.12, 0.2, r))
   # Two lesser springs lie beside it. The terrain shader paints them at the same places.
   var east = Vector3.UP.cross(t.p).normalized()
   var south = east.cross(t.p)
   for e in SPRINGS: y -= 0.01 * (1.0 - smoothstep(0.1, 0.2, Vector2(off.dot(east) - e[0], off.dot(south) - e[1]).length() / e[2]))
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
   y = lerpf(y, -0.03 + 0.03 * exp(-pow((r - 0.355) / 0.05, 2.0)) - 0.5 * (1.0 - smoothstep(0.265, 0.325, r)), 1.0 - smoothstep(0.46, 0.6, d))
  16:
   # Auyan-tepui: one mesa of sandstone as large as a small country. Its rim wanders in deep bays and long noses, broken
   # into blocks and loose towers; Devil's Canyon has cut it nearly in two; and below sheer walls in two tiers lie
   # forested aprons of fallen rock that ease out into the jungle.
   var fall = 1.0 - smoothstep(0.05, 0.16, absf(s)) * 1.0
   fall *= smoothstep(0.0, 0.2, f)
   var bays = 0.17 * w.detail.get_noise_3dv(v * 2.1 + Vector3(4.0, 1.0, 9.0)) + 0.1 * n1
   var r = d + bays * (1.0 - 0.6 * fall) + 0.022 * n2 + 0.05 * absf(w.ridges.get_noise_3dv(v * 5.5))
   # Side canyons follow old cracks in from the edge and pinch out on the summit.
   var crack = absf(w.ridges.get_noise_3dv(v * 1.5 + Vector3(2.0, 7.0, 3.0)))
   var canyon = (1.0 - smoothstep(0.012, 0.075 + 0.1 * smoothstep(0.1, 0.45, d), crack + 0.02 * n1)) * (1.0 - fall)
   y = lerpf(y, minf(y, low + 0.04), 1.0 - smoothstep(0.55, 0.98, d))
   var rim_ = 0.33
   var apron = 0.17 * big * pow(1.0 - smoothstep(rim_ - 0.06, 0.86, r), 2.1) * (1.0 + 0.35 * n1 + 0.12 * n2)
   var notch = 0.035 * (1.0 - smoothstep(0.012, 0.05, absf(s))) * smoothstep(-0.05, 0.12, f)
   # The top is no table: it tilts, swells into domes and is scored by a maze of clefts.
   var cleft = 1.0 - smoothstep(0.0, 0.05, absf(w.ridges.get_noise_3dv(v * 8.0)))
   var top = 0.47 + 0.045 * f + 0.05 * w.detail.get_noise_3dv(v * 3.2) + 0.02 * n1 + 0.012 * n2 - 0.028 * cleft * (1.0 - fall)
   # Toward the rim it comes apart into blocks and pillars.
   var edge_ = smoothstep(rim_ - 0.11, rim_, r)
   top -= edge_ * (1.0 - fall) * 0.15 * smoothstep(-0.12, 0.22, w.detail.get_noise_3dv(v * 13.0))
   top -= notch
   var wall = 1.0 - smoothstep(0.0, 0.03, r - rim_)
   var tier = 1.0 - smoothstep(0.0, 0.03, r - rim_ - 0.045 - 0.05 * smoothstep(0.0, 0.3, n1))
   var form = lerpf(apron, 0.27 + 0.03 * n1, tier * (1.0 - fall))
   form = lerpf(form, top, wall)
   form = lerpf(form, maxf(minf(form, 0.13), apron * 0.8), canyon * smoothstep(0.1, 0.3, d + 0.1))
   y = lerpf(y, maxf(y, low + big * form), 1.0 - smoothstep(0.8, 0.98, d))
   stain(dye, OCHRE, 0.4 * smoothstep(rim_ - 0.05, rim_ + 0.01, r) * (1.0 - smoothstep(rim_ + 0.05, rim_ + 0.12, r)))
  17:
   # Low rolling downs that end in one long wall of chalk. The cliff itself is cut by the shoreline.
   var own = 1.0 - smoothstep(0.62, 0.98, d)
   var downs = low + big * (0.1 + 0.03 * n1 + 0.008 * sin(f * 9.0 + 3.0 * n1))
   # The turf runs level right up to the brink, and the wall drops from there in one clean face.
   var brink = w.shore_line(v, sea, 1.0 - smoothstep(0.72, 0.98, d)) if sea > 0.0 else 1.0
   y = lerpf(y, downs, own * smoothstep(-0.12, -0.03, brink))
   stain(dye, CHALK, 0.62 * (1.0 - smoothstep(0.78, 0.98, d)))
  18:
   # Travertine: hot water spills from the brow of a hill and has laid down scalloped basins, one under another, all the
   # way to its foot. The hill itself is grass, and rises and falls with the country round it.
   var hill = pow(1.0 - smoothstep(0.05, 0.8, Vector2(f * 0.85 + 0.16, s * 0.8).length() + 0.05 * n1), 1.25)
   y = lerpf(y, low, 1.0 - smoothstep(0.45, 0.92, d))
   var brow = 0.105 * big * hill
   var spread = 0.16 + 0.2 * smoothstep(-0.25, 0.4, f)
   var env = (1.0 - smoothstep(spread - 0.05, spread + 0.24, absf(s) + 0.2 * n1 + 0.06 * n2)) * smoothstep(-0.46, -0.16, f + 0.16 * n1 + 0.05 * n2) * (1.0 - smoothstep(0.34, 0.66, f + 0.16 * n1 + 0.05 * n2))
   # Each step is a flat pool with a low lip, and its edge swells out in lobes.
   var lobe = 0.5 * absf(sin(s * 19.0 + 5.0 * n1)) + 0.9 * w.detail.get_noise_3dv(v * 9.0)
   var q = brow / 0.0105 + 0.55 * lobe
   var part = fposmod(q, 1.0)
   var stair = floorf(q) + smoothstep(0.62, 0.94, part) + 0.1 * smoothstep(0.44, 0.56, part) * (1.0 - smoothstep(0.58, 0.68, part))
   y += lerpf(brow, (stair - 0.33 * lobe) * 0.0105, 0.85 * smoothstep(0.3, 0.8, env) * smoothstep(0.01, 0.03, brow))
   stain(dye, CHALK, env)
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
   # The Richat Structure: a dome worn flat, whose hard beds stand up as broken ridges round one another. They are
   # oval, lean outward, change in height all the way round, and dry washes have cut through them.
   var slow = w.detail.get_noise_3dv(v * 2.1)
   var q = Vector2(f * 0.93 + 0.02, s * 1.07 - 0.015)
   var r = q.length() * (1.0 + 0.035 * sin(turn * 2.0 + 0.7) + 0.022 * sin(turn * 3.0 + 2.0)) + 0.13 * slow + 0.028 * n1
   var env = 1.0 - smoothstep(0.52, 0.84, r + 0.05 * n1)
   y = lerpf(y, low, 1.0 - smoothstep(0.45, 0.9, d))
   var wash = smoothstep(0.02, 0.09, absf(w.ridges.get_noise_3dv(v * 1.7 + Vector3(5.1, 2.2, 0.4))))
   var stand = 0.0
   var pale = 0.0
   for e in BEDS:
    var x = r - e[0] - 0.02 * w.detail.get_noise_3dv(v * 7.0 + Vector3(e[0] * 40.0, 0.0, 0.0))
    # Steep toward the middle, a long slope away from it.
    var bed = smoothstep(-0.4 * e[1], 0.0, x) * (1.0 - smoothstep(0.0, e[1], x))
    var whole = smoothstep(-0.34, 0.12, w.detail.get_noise_3dv(v * 2.6 + Vector3(0.0, e[0] * 31.0, 0.0)) + e[3])
    stand = maxf(stand, bed * e[2] * (0.25 + 0.75 * whole) * (0.35 + 0.65 * wash))
    pale = maxf(pale, bed * (0.35 + 0.65 * whole) * e[4])
   y += env * big * (0.006 + stand + 0.006 * n2 + 0.02 * (1.0 - smoothstep(0.0, 0.3, r)) + 0.008 * slow)
   stain(dye, CHALK, 0.9 * env * smoothstep(0.35, 0.85, pale + 0.25 * n2))
   stain(dye, LAVA, 0.62 * env * (1.0 - smoothstep(0.15, 0.55, pale)) * smoothstep(0.05, 0.16, r) * (0.6 + 0.8 * maxf(0.0, slow + 0.3)))
   stain(dye, OCHRE, 0.7 * env * (1.0 - 0.5 * smoothstep(0.1, 0.4, n1 + 0.2)))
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
   # The archipelago as it lies: the seahorse of Isabela with its five volcanoes, Fernandina in its crook, and the lesser
   # islands strung out to the east. Each is a broad shield, dry and stony below and green in the mist, whose lava has run
   # down to the sea in long tongues, so that no shore is round. Between them the water is shoal and clear.
   var near_isle = INF
   var rag = Vector2(w.ridges.get_noise_3dv(v * 6.0), w.ridges.get_noise_3dv(v * 6.0 + Vector3(3.1, 7.7, 1.3))) * 0.075 + Vector2(n1, w.detail.get_noise_3dv(v * 6.0 + Vector3(9, 4, 2))) * 0.03
   var land = -0.6
   var black = 0.0
   for e in ISLES_OF_TORTOISES:
    var q = (Vector2(s - e[0] * DEGREE, f - e[1] * DEGREE) + rag * minf(1.0, e[2] * 5.0)).rotated(e[4])
    q.y *= e[5]
    var far = q.length()
    var gap = far / (e[2] * DEGREE * 1.14)
    near_isle = minf(near_isle, far - e[2] * DEGREE)
    if gap > 2.4: continue
    var a = q.angle()
    # Tongues of lava lengthen the shore, and the sea eats bays between them.
    gap += 0.11 * sin(a * 3.0 + e[0] * 20.0) + 0.07 * sin(a * 7.0 + e[1] * 30.0) + 0.1 * n1 + 0.05 * n2
    var up = clampf(1.0 - gap, 0.0, 1.0)
    var high = e[3] * 0.72
    # Low, level country almost to the middle, and there one worn cone with a bowl in its top.
    var cone = pow(clampf(1.0 - gap / 0.46, 0.0, 1.0), 1.35)
    var hill = 0.026 * smoothstep(0.0, 0.16, up) + 0.016 * up * (1.0 + 0.8 * n1) + 0.003 * n2 * up + big * high * cone * (1.0 + 0.1 * n1) if gap < 1.0 else -0.09 * (gap - 1.0) - 0.28 * (gap - 1.0) * (gap - 1.0)
    if gap < 0.13:
     hill = minf(hill, 0.04 + big * high * (0.5 + 0.8 * maxf(0.0, gap - 0.05)))
     black = maxf(black, 0.7 * smoothstep(0.12, 0.08, gap))
    # Fresh flows: narrow at the rim, broad at the coast.
    if gap < 1.25 and e[3] > 0.05: black = maxf(black, smoothstep(0.55, 0.9, sin(a * 4.0 + e[0] * 17.0 + 2.2 * n1)) * smoothstep(0.08, 0.3, gap) * (0.6 + 0.4 * float(e[0] < -0.5)))
    land = smax(land, hill, 0.016)
   # They stand together on one drowned platform, whose edge follows their shores and then falls away to the deep.
   var fall_ = near_isle + 0.09 * n1 + 0.05 * rag.x
   var shelf = -0.035 - 0.05 * smoothstep(0.02, 0.22, fall_) - 0.2 * smoothstep(0.2, 0.62, fall_)
   y = maxf(lerpf(y, shelf, 1.0 - smoothstep(0.4, 0.88, d + 0.1 * n1)), land)
   stain(dye, LAVA, black * smoothstep(-0.02, 0.004, land))
   stain(dye, CHALK, smoothstep(0.016, 0.004, land) * smoothstep(-0.03, -0.004, land) * smoothstep(-0.05, 0.12, n1) * (1.0 - black))
  28:
   # Four faces, four ridges and a bent tip. It stands alone above its glaciers and meadows.
   var lean = off - ax[0] * 0.075 * smoothstep(0.36, 0.0, d)
   var a = atan2(lean.dot(ax[1]), lean.dot(ax[0]))
   var r0 = lean.length()
   # Flat faces between four straight ridges: the plan of the peak is a square stood on its corner.
   var plan = r0 * (absf(cos(a)) + absf(sin(a)))
   var r = lerpf(plan, r0, 0.18) * (1.0 + 0.05 * sin(a * 2.0 + 0.6)) + 0.01 * n1 * smoothstep(0.02, 0.15, r0)
   var spire = 0.72 * clampf(1.0 - r / 0.8, 0.0, 1.0) + 0.28 * pow(clampf(1.0 - r / 0.4, 0.0, 1.0), 1.6)
   # The shoulder on the Hörnli ridge, and the snowfields and spurs its feet stand in.
   var ridge = pow(absf(cos(a * 2.0)), 3.0)
   var notch = 0.022 * exp(-pow((r0 - 0.15) / 0.03, 2.0)) * ridge
   var spur = 1.0 - absf(w.ridges.get_noise_3dv(v * 3.2))
   var skirt = big * (0.13 + 0.09 * spur * spur) * pow(clampf(1.0 - (d + 0.05 * n1) / 0.95, 0.0, 1.0), 1.15)
   var env = 1.0 - smoothstep(0.6, 0.96, d)
   y = lerpf(y, minf(y, low + 0.12) , env)
   y = maxf(y, lerpf(y, low + skirt + big * (0.42 * spire + notch) + 0.007 * n2 * smoothstep(0.03, 0.12, r0), env))
  29:
   # One long massif over both tiles, rising out of the steppe in spurs and scree: three blunt towers of granite close
   # together at one end, the horns with their dark caps in the middle, and snowy Paine Grande at the other.
   # Its foot follows the lie of the land: no level apron, and the coast stays where it was.
   var stray = 0.38 * w.detail.get_noise_3dv(v * 2.1) + 0.14 * n1
   var env = 1.0 - smoothstep(0.32, 0.95, d + absf(stray))
   var moor = 0.13 * absf(w.ridges.get_noise_3dv(v * 2.7)) + 0.035 * n1 + 0.012 * n2
   y = lerpf(y, maxf(y * 0.5, low) + moor, env * (1.0 - smoothstep(0.02, 0.22, sea)))
   var over = s - PAINE
   var past = maxf(0.0, maxf(-f - 0.05, f - 1.08))
   var spur = 0.5 + 0.5 * sin(f * 21.0 + 5.0 * n1 + 2.0 * over)
   var back = Vector2(past, over).length() * (1.28 - 0.42 * spur * smoothstep(0.04, 0.2, absf(over))) + 0.03 * n1
   y += env * big * (0.27 * pow(clampf(1.0 - back / 0.5, 0.0, 1.0), 1.25) + 0.012 * n2 * smoothstep(0.4, 0.2, back))
   # Paine Grande: a broad white mountain with lesser summits on its shoulders.
   for e in [[1.02, 0.0, 0.66, 0.52], [0.85, -0.05, 0.45, 0.38], [1.21, -0.03, 0.48, 0.4], [1.03, -0.2, 0.42, 0.38]]:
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
  34:
   # A shelf of dark latite, level on top and sheer to the sea. Waves have driven a tunnel under it to a shaft that
   # opens on the headland, and there each swell comes up as a tower of spray.
   var own = 1.0 - smoothstep(0.62, 0.98, d)
   var shelf = low + big * (0.135 + 0.03 * n1 + 0.005 * n2 + 0.05 * smoothstep(0.42, 0.2, absf(s)) * smoothstep(-0.2, 0.1, f) - 0.05 * smoothstep(0.24, 0.5, f))
   # The rock breaks off in blocks and steps.
   var block = comb(f, s, 0.05)
   shelf += 0.026 * (fposmod(sin(block.x * 91.7 + block.y * 47.3) * 4375.85, 1.0) - 0.5) * smoothstep(0.0, 0.25, f)
   y = lerpf(y, shelf, own * (smoothstep(-0.12, -0.03, w.shore_line(v, sea, 1.0 - smoothstep(0.72, 0.98, d))) if sea > 0.0 else 1.0))
   var hole = Vector2((f - BLOW) * 1.0, s * 0.8).length() + 0.02 * n1 + 0.008 * n2
   var open = 1.0 - smoothstep(0.088, 0.106, hole)
   # A cleft runs on from it to the edge of the cliff.
   var cleft = (1.0 - smoothstep(0.022 + 0.05 * smoothstep(0.3, 0.55, f), 0.042 + 0.06 * smoothstep(0.3, 0.55, f), absf(s + 0.03 * sin(f * 19.0)) + 0.01 * n2)) * smoothstep(BLOW, BLOW + 0.05, f)
   y -= 0.05 * (1.0 - smoothstep(0.1, 0.24, hole)) * own
   y = lerpf(y, -0.03, open)
   y = lerpf(y, minf(y, -0.02), cleft * own)
   stain(dye, LAVA, own * smoothstep(-0.22, 0.12, f + 0.25 * n1))
   stain(dye, SUNK, maxf(open, cleft * own))
  35:
   # A drowned valley behind a narrow mouth, with bald domes of granite on either hand and the Organ Pipes behind.
   var land = 1.0 - smoothstep(0.35, 0.75, sea)
   var env = (1.0 - smoothstep(0.4, 0.92, d)) * land
   var swell = w.detail.get_noise_3dv(v * 2.6)
   y = lerpf(y, low + 0.012 + big * (0.035 * maxf(0.0, swell + 0.1) + 0.012 * n1), env)
   for e in RIO:
    var q = Vector2(f - e[0], s - e[1])
    if q.length() > e[2] * 1.7: continue
    q.x *= e[4]
    var gap = q.length() / e[2] + 0.07 * n1 + 0.02 * n2
    # A loaf stood on end: nearly upright below, round on top, on a skirt of forest.
    var dome = pow(maxf(0.0, 1.0 - pow(clampf(gap, 0.0, 1.0), 2.6)), 0.75)
    var skirt = 0.3 * pow(1.0 - smoothstep(0.7, 1.7, gap), 1.5)
    y = maxf(y, low + big * e[3] * maxf(dome, skirt) * land)
    stain(dye, FIRM, 1.0 - smoothstep(1.0, 1.3, gap))
   var shore = Vector2((f - 0.36) / 0.43, (s + 0.02) / 0.4).length() + 0.36 * w.detail.get_noise_3dv(v * 3.3) + 0.12 * n1
   var bay = 1.0 - smoothstep(0.86, 0.96, shore)
   var neck = (1.0 - smoothstep(0.085 + 0.1 * smoothstep(1.02, 1.3, f), 0.125 + 0.1 * smoothstep(1.02, 1.3, f), absf(s - 0.02) + 0.02 * n1)) * smoothstep(0.55, 0.62, f)
   var cut = maxf(bay, neck) * (1.0 - smoothstep(0.85, 1.05, d))
   for e in [[0.3, 0.1, 0.09], [0.47, -0.17, 0.05], [0.2, -0.16, 0.035], [0.56, 0.14, 0.03]]:
    # Governador, Paquetá and the smaller islands of the bay.
    cut *= smoothstep(e[2] * 0.75, e[2], Vector2(f - e[0], (s - e[1]) * 0.8).length() + 0.02 * n1)
   # Beaches slope into the water; only the domes meet it in a wall.
   y = lerpf(y, minf(y, low + 0.006), (1.0 - smoothstep(0.96, 1.12, shore)) * (1.0 - smoothstep(0.0, 0.2, y - low - 0.05)))
   y = lerpf(y, -0.05, cut)
   stain(dye, SUNK, cut)
  36:
   # A cone of black ash that rose out of a cornfield, and the lava that crept from its foot over the farms.
   var env = 1.0 - smoothstep(0.55, 0.95, d)
   y = lerpf(y, low + 0.02 * n1, env)
   var tongue = d + 0.16 * sin(turn * 3.0 + 1.1) * smoothstep(0.2, 0.5, d) + 0.17 * w.detail.get_noise_3dv(v * 3.1) + 0.03 * n1
   var flow = (1.0 - smoothstep(0.3, 0.66, tongue)) * (1.0 - smoothstep(0.0, 0.2, sea))
   var crust = absf(w.ridges.get_noise_3dv(v * 7.0))
   y += flow * big * (0.008 + 0.014 * crust + 0.006 * n2)
   var r = d + 0.01 * n1
   var cone = 0.215 * pow(clampf(1.0 - r / 0.47, 0.0, 1.0), 1.2) - 0.005 * absf(sin(turn * 13.0 + 2.0 * n1)) * smoothstep(0.08, 0.2, d) * (1.0 - smoothstep(0.25, 0.38, d))
   # The rim stands higher on one side, and the bowl inside it is wide and deep.
   var rim = 0.158 + 0.01 * sin(turn + 0.6) + 0.005 * n1
   if r < 0.12: cone = minf(cone, lerpf(rim - 0.055, rim, smoothstep(0.02, 0.105, r)))
   # Sapichu, the little cone that burst out of its side.
   var child = (off - ax[0] * 0.27 - ax[1] * 0.14).length()
   cone = smax(cone, 0.06 * clampf(1.0 - child / 0.14, 0.0, 1.0) - 0.025 * (1.0 - smoothstep(0.01, 0.035, child)), 0.015)
   y += big * maxf(0.0, cone)
   stain(dye, LAVA, maxf(flow, 1.0 - smoothstep(0.34, 0.5, r + 0.08 * n1)))
  37:
   # More than a thousand hills, all of one shape and nearly one size, standing in rows over level green country.
   off = (v - ax[2]) / w.spacing
   f = off.dot(ax[0])
   s = off.dot(ax[1])
   var dry = 1.0 - smoothstep(0.02, 0.3, sea)
   var env = (1.0 - smoothstep(0.35, 0.62, d + 0.05 * n1)) * dry
   y = lerpf(y, low + 0.008 * n1, (1.0 - smoothstep(0.45, 0.85, d)) * dry)
   var heap = 0.0
   for n in 2:
    var e = comb(f + 0.35 * n, s + 0.21 * n, 0.33)
    var pick = fposmod(sin(e.x * 91.7 + e.y * 47.3 + n * 5.0) * 4375.85, 1.0)
    if n == 1 and pick < 0.6: continue
    var other = fposmod(pick * 17.31, 1.0)
    var q = Vector2(f + 0.35 * n - e.x - 0.07 * (pick - 0.5), s + 0.21 * n - e.y - 0.07 * (other - 0.5))
    # A haycock: round on top, sweeping out softly at the foot.
    var gap = clampf(q.length() / (0.15 + 0.03 * other), 0.0, 1.0)
    heap = smax(heap, (0.07 + 0.035 * pick) * (0.7 if n else 1.0) * pow(1.0 - gap * gap, 1.6), 0.018)
   y += big * heap * env
   stain(dye, OCHRE, 0.3 * env * smoothstep(0.01, 0.045, heap))
  38:
   # An island like no other: a tableland of pale limestone with a wall round it, granite needles in the middle,
   # white dunes along the south shore and a long finger pointing east.
   y = lerpf(y, minf(y, -0.045), 1.0 - smoothstep(0.45, 0.7, d))
   # Its true outline, in degrees east and north of the middle: Ras Shu'ab in the west, Qalansiyah, Hadibo and Ras
   # Hawlaf on the north shore, Ras Erissel in the far east, and the long even bow of the Nowgad coast.
   var east = Vector3.UP.cross(ax[2]).normalized()
   var north = ax[2].cross(east)
   off = (v - ax[2]) / w.spacing
   var at = Vector2(off.dot(east) / 1.25, off.dot(north) / 1.42)
   var gap = inside(at, SOCOTRA) + 0.012 * n1 + 0.004 * n2
   y = lerpf(y, minf(y, -0.045), 1.0 - smoothstep(0.05, 0.22, gap))
   var rise = 0.022 * smoothstep(0.012, -0.012, gap) if gap < 0.012 else -0.35 * (gap - 0.012)
   var nowgad = smoothstep(-0.1, -0.045, at.y + 0.1 * absf(at.x) + 0.02 * n1)
   var mesa = smoothstep(-0.028, -0.052, gap) * nowgad
   var gully = smoothstep(0.0, 0.07, absf(w.ridges.get_noise_3dv(v * 6.0)))
   var ground = rise + big * mesa * (0.05 + 0.014 * n1) * (0.5 + 0.5 * gully) + 0.003 * n2 * mesa
   var core = Vector2((at.x - 0.11) / 0.17, (at.y - 0.04) / 0.085).length() + 0.12 * n1
   var spire = pow(absf(w.ridges.get_noise_3dv(v * 11.0)) * 2.2, 0.8)
   ground += big * (1.0 - smoothstep(0.2, 1.05, core)) * (0.07 + 0.13 * spire) * smoothstep(0.0, -0.03, gap)
   # The dunes lie heaped along the southern plain.
   var dune = (1.0 - nowgad) * smoothstep(0.004, -0.02, gap) * smoothstep(0.42, 0.3, absf(at.x))
   ground += 0.012 * dune * (1.0 + 0.5 * sin(at.x * 70.0 + 6.0 * n1))
   y = maxf(y, ground)
   stain(dye, CHALK, maxf(0.95 * dune, 0.4 * mesa * smoothstep(0.8, 1.1, core)))
   stain(dye, LAVA, 0.4 * (1.0 - smoothstep(0.7, 1.0, core)) * smoothstep(0.0, -0.03, gap))
  41:
   # Jeju: lava fields and stone-walled farms climbing by uneven shoulders to Hallasan, whose crater holds a lake; crags on
   # its western face, a handful of old cones, the dome of Sanbangsan, the tuff crown of Seongsan standing in the surf,
   # and along the south shore a wall of black basalt columns that breaks down into the sea.
   var at = jeju(ax, v, w.spacing)
   var rag = Vector2(w.ridges.get_noise_3dv(v * 5.0), w.ridges.get_noise_3dv(v * 5.0 + Vector3(3.1, 7.7, 1.3))) * 0.055
   var gap = inside(at + rag, JEJU) + 0.014 * n1 + 0.007 * n2
   y = lerpf(y, minf(y, -0.045), 1.0 - smoothstep(0.05, 0.22, gap))
   var south = smoothstep(0.02, -0.08, at.y) * smoothstep(0.46, 0.3, absf(at.x + 0.02))
   var rise = 0.014 * smoothstep(0.016, -0.03, gap) if gap < 0.016 else -0.34 * (gap - 0.016)
   var from = at - HALLA
   var far = from.length()
   var swing = atan2(from.y, from.x)
   var up = clampf(-gap / 0.27, 0.0, 1.0)
   var gully = absf(w.ridges.get_noise_3dv(v * 7.5))
   # Broad shoulders, longer to east and west, cut by ravines that open downhill.
   var flank = pow(clampf(1.0 - Vector2(from.x / 0.52, from.y / 0.3).length() + 0.1 * n1, 0.0, 1.0), 1.55)
   var ground = rise + 0.012 * up + big * (0.15 * flank - 0.05 * flank * (1.0 - flank) * smoothstep(0.3, 0.02, gully)) + 0.006 * n1 * up + 0.0025 * n2 * up
   var lip = 0.068 + 0.012 * sin(swing * 2.0 + 0.8) + 0.007 * sin(swing * 5.0 + 1.0)
   var rim = 0.055 + 0.022 * sin(swing + 2.6) + 0.02 * absf(n2)
   if far < 0.24: ground += big * rim * (pow(clampf(1.0 - (far - lip) / (0.17 - 0.05 * smoothstep(0.2, 0.9, -cos(swing))), 0.0, 1.0), 1.7) if far > lip else 1.0 - 1.25 * smoothstep(lip, lip * 0.42, far))
   # The crags of Yeongsil stand out of the woods on the south-west side.
   var spur = pow(maxf(0.0, 1.0 - 3.2 * absf(w.ridges.get_noise_3dv(v * 17.0))), 2.0)
   var crag = smoothstep(0.09, 0.13, far) * smoothstep(0.24, 0.17, far) * smoothstep(-0.1, 0.5, -from.dot(Vector2(0.85, 0.52)) / maxf(far, 0.01))
   ground += big * 0.05 * spur * crag
   for e in OREUM:
    var q = at - Vector2(e[0], e[1])
    var r = Vector2(q.x, q.y * (1.0 + 0.35 * sin(e[0] * 40.0))).length() / e[2] + 0.16 * n1 + 0.06 * n2
    if r < 1.0: ground += big * e[3] * (pow(1.0 - r, 0.8) - 0.75 * maxf(0.0, 0.42 - r - 0.2 * q.x / e[2]))
   # Sanbangsan, a plug of bare rock with trees on its head.
   var plug = (at - Vector2(-0.33, -0.14)).length() + 0.007 * n1 + 0.005 * w.ridges.get_noise_3dv(v * 19.0)
   if plug < 0.095: ground = maxf(ground, 0.02 + big * (0.03 * smoothstep(0.095, 0.05, plug) + 0.085 * smoothstep(0.058, 0.034, plug) * (1.0 - 0.3 * plug / 0.05)))
   var crown = (at - Vector2(0.565, 0.13)).length() + 0.01 * n1 + 0.004 * n2
   if crown < 0.085: ground = maxf(ground, 0.012 + big * (0.075 * (1.0 - smoothstep(0.045, 0.068, crown)) * (0.8 + 0.2 * sin(swing * 9.0)) - 0.04 * (1.0 - smoothstep(0.01, 0.04, crown))))
   # The columns: every six-sided cell keeps one height, tall at the cliff and lower step by step out to sea.
   if south > 0.0 and gap > -0.075 and gap < 0.075:
    var cell = comb(at.x, at.y, 0.021)
    var own = fposmod(sin(cell.x * 191.7 + cell.y * 347.3) * 4375.85, 1.0)
    var out = inside(Vector2(cell.x, cell.y) + rag, JEJU) + 0.014 * n1
    var post = lerpf(0.05, 0.036, own) if out < -0.012 else lerpf(0.03, -0.012, clampf((out + 0.012) / 0.06 + 0.5 * (own - 0.5), 0.0, 1.0))
    if out < 0.055: ground = lerpf(ground, maxf(ground, post) if out < -0.012 else post, south * smoothstep(-0.075, -0.05, gap))
   y = maxf(y, ground)
   stain(dye, LAVA, clampf(0.9 * south * smoothstep(-0.05, -0.02, gap) + 0.5 * smoothstep(-0.016, 0.006, gap) * smoothstep(-0.1, 0.12, n1), 0.0, 1.0))
  43:
   # Komodo: bare, sharp-backed hills the colour of a lion, deep bays between them, and beaches that are truly pink.
   var east = Vector3.UP.cross(ax[2]).normalized()
   var north = ax[2].cross(east)
   off = (v - ax[2]) / w.spacing
   var at = Vector2(off.dot(east) / 1.12, off.dot(north) / 1.04)
   # Open water all round it, whatever lies in the next hex.
   var gap = minf(inside(at, KOMODO), minf(minf(at.distance_to(Vector2(0.43, -0.3)) - 0.075, at.distance_to(Vector2(0.38, 0.33)) - 0.05), at.distance_to(Vector2(-0.4, -0.3)) - 0.045)) + 0.012 * n1 + 0.004 * n2
   y = lerpf(y, minf(y, -0.045), 1.0 - smoothstep(0.03, 0.1, gap))
   var rise = 0.02 * smoothstep(0.014, -0.014, gap) if gap < 0.014 else -0.3 * (gap - 0.014)
   var crest = 1.0 - smoothstep(0.0, 0.42, absf(w.ridges.get_noise_3dv(v * 2.7)))
   var back = smoothstep(-0.02, -0.17, gap)
   y = maxf(y, rise + big * back * (0.016 + 0.05 * smoothstep(0.35, 0.95, crest) * smoothstep(-0.03, 0.14, w.ridges.get_noise_3dv(v * 2.0 + Vector3(5, 1, 3))) + 0.006 * n1 + 0.0015 * n2))
   stain(dye, CHALK, 0.9 * smoothstep(-0.04, -0.012, gap) * smoothstep(0.03, 0.0, gap) * smoothstep(-0.05, 0.12, n1))
  44:
   # Palawan, long and thin from Bugsuk to El Nido. Where its limestone meets the western sea a river comes out of
   # the mountain, eight kilometres after going in.
   off = (v - ax[2]) / w.spacing
   var at = Vector2(off.dot(ax[0]), off.dot(ax[1]) + 0.03 * sin(off.dot(ax[0]) * 3.0))
   var gap = inside(at, PALAWAN)
   for e in [[0.57, 0.22, 0.05], [-1.02, 0.1, 0.035], [0.74, 0.17, 0.03], [0.93, -0.2, 0.03], [0.82, -0.21, 0.022], [0.4, -0.2, 0.024]]: gap = minf(gap, at.distance_to(Vector2(e[0], e[1])) - e[2])
   gap += 0.012 * n1 + 0.004 * n2
   y = lerpf(y, minf(y, -0.045), 1.0 - smoothstep(0.05, 0.2, gap))
   var rise = 0.02 * smoothstep(0.012, -0.012, gap) if gap < 0.012 else -0.3 * (gap - 0.012)
   var crest = 1.0 - minf(1.0, absf(w.ridges.get_noise_3dv(v * 5.0)) * 2.4)
   var ground = rise + big * smoothstep(-0.01, -0.1, gap) * (0.05 + 0.085 * crest + 0.07 * exp(-pow((at.x + 0.6) / 0.17, 2.0)) + 0.05 * exp(-pow((at.x - 0.02) / 0.1, 2.0)))
   # Karst: towers of grey limestone round the river's mouth, and again behind El Nido.
   var karst = maxf(1.0 - smoothstep(0.06, 0.16, at.distance_to(Vector2(CAVE.x, CAVE.y + 0.05))), 0.9 * smoothstep(0.74, 0.84, at.x))
   var tower = comb(at.x, at.y, 0.062)
   var pick = fposmod(sin(tower.x * 91.7 + tower.y * 47.3) * 4375.85, 1.0)
   ground += big * karst * smoothstep(0.004, -0.02, gap) * (0.03 + 0.1 * pick) * (1.0 - smoothstep(0.014, 0.03, at.distance_to(tower) + 0.006 * n2))
   y = maxf(y, ground)
   # The lagoon before the cave, clear and green.
   var lagoon = 1.0 - smoothstep(0.7, 1.05, Vector2((at.x - CAVE.x) / 0.04, (at.y - CAVE.y + 0.02) / 0.075).length() + 0.1 * n1)
   y = lerpf(y, minf(y, -0.022), lagoon)
   stain(dye, SUNK, lagoon)
   stain(dye, LAVA, 0.6 * karst * smoothstep(0.0, -0.02, gap))
   stain(dye, CHALK, 0.9 * smoothstep(-0.03, -0.01, gap) * smoothstep(0.03, 0.0, gap) * (1.0 - karst))
  45:
   # Eight kilometres of flagstone and shale, laid flat as pages, cut off square by the Atlantic wherever the shore runs.
   off = (v - ax[2]) / w.spacing
   f = off.dot(ax[0])
   s = off.dot(ax[1])
   var env = 1.0 - smoothstep(0.72, 1.0, d)
   var bay = 0.14 * sin(s * 11.0 + 0.6) + 0.07 * sin(s * 25.0 + 2.0)
   # Measured against the height of the tile itself, which does not sink toward the sea as open country does.
   var flat = P.lift(t.base)
   var rim = smoothstep(0.1, 0.24, y / flat + bay * smoothstep(0.02, 0.2, sea))
   # From far inland the fields climb without a break toward the sea, and the highest ground of all is the brink.
   var climb = smoothstep(-1.15, 0.3, f + 0.1 * n1) * (1.0 - smoothstep(0.25, 1.0, d))
   var top = flat * 0.92 + big * (0.24 * pow(climb, 1.35) + 0.02 * sin(s * 5.0 + 1.0) * climb) + 0.006 * n1 + 0.0015 * n2
   # The face goes down in ledges, no two of one height, that come and go along it.
   var beds = rim * 4.5 + 1.1 * n1 + 0.35 * n2
   var tread = clampf(lerpf(rim, (floorf(beds) + smoothstep(0.0, 0.6, beds - floorf(beds)) - 1.1 * n1 - 0.35 * n2) / 4.5, 0.55), 0.0, 1.0)
   tread = lerpf(tread, 1.0, smoothstep(0.9, 1.0, rim))
   var coast = smoothstep(0.0, 0.1, sea)
   y = lerpf(y, top, env * lerpf(1.0, tread, coast))
   if rim <= 0.0: y = lerpf(y, minf(y, -0.03), env * coast)
   stain(dye, LAVA, env * coast * smoothstep(1.0, 0.86, rim))
   stain(dye, SUNK, env * coast * smoothstep(0.02, 0.0, rim))
  46:
   # Piopiotahi: an ice-cut arm of the sea between walls that go straight up out of the water, wooded wherever a tree
   # can hold, and Mitre Peak standing over it.
   var land = 1.0 - smoothstep(0.35, 0.75, sea)
   var env = (1.0 - smoothstep(0.5, 0.95, d)) * land
   var crest = 1.0 - minf(1.0, absf(w.ridges.get_noise_3dv(v * 3.6)) * 2.3)
   var spur = 1.0 - minf(1.0, absf(w.ridges.get_noise_3dv(v * 9.0)) * 2.2)
   var out = s - fjord_bend(f) * 1.3
   var half = 0.105 + 0.014 * sin(f * 9.0 + 1.0) + 0.09 * smoothstep(0.8, 1.3, f) - 0.03 * smoothstep(0.3, -0.2, f)
   var bank = absf(out) - half + 0.014 * n1 + 0.012 * sin(f * 21.0 + 3.0 * n1)
   var high = low + big * (0.11 + 0.14 * crest + 0.04 * spur) * (1.0 - 0.62 * smoothstep(0.1, 0.85, d))
   # Mitre Peak: four ridges to a leaning point, right at the water's edge.
   var q = Vector2(f - 0.46, out + half + 0.15)
   var a = atan2(q.y, q.x)
   var girth = q.length() * (1.0 + 0.16 * cos(a * 4.0 + 0.7)) / 0.23
   high = smax(high, low + big * (0.37 * pow(clampf(1.0 - girth, 0.0, 1.0), 0.95) + 0.03 * spur * clampf(1.0 - girth, 0.0, 1.0)), 0.02)
   # The Lion lies across from it.
   var lion = Vector2((f - 0.6) / 0.2, (out - half - 0.13) / 0.12).length()
   high = smax(high, low + big * 0.24 * sqrt(clampf(1.0 - lion, 0.0, 1.0)), 0.02)
   y = lerpf(y, high, env)
   var cut = (1.0 - smoothstep(0.0, 0.07, bank)) * smoothstep(-0.32, -0.22, f + 0.02 * n1) * (1.0 - smoothstep(0.85, 1.05, d))
   y = lerpf(y, -0.07, cut)
   stain(dye, SUNK, cut)
   stain(dye, ICE, env * smoothstep(0.24, 0.31, y - low + 0.03 * n1) * 0.9)
   stain(dye, LAVA, env * 0.5 * smoothstep(0.0, 0.03, bank))
  47:
   # The Baja ends in a spine of old granite that walks out into two seas: high broken summits, a saddle of sand where
   # the lovers' beach lies open to both waters, one last crag with the arch at its foot, and the stacks beyond.
   var own = 1.0 - smoothstep(0.62, 0.97, d)
   var spine = s - 0.06 * sin(f * 4.2 + 0.4) - 0.03 * n1
   var out = smoothstep(-0.68, -0.4, f)
   # Cut away on both flanks well past the edge of the hex, so the land narrows in one long line to the last rock.
   var flank = 1.0 - smoothstep(0.9, 1.0, d)
   y = lerpf(y, lerpf(low + 0.012 + 0.012 * n1, minf(y, low), out), own * 0.85)
   # One even taper from the breadth of the mainland to nothing.
   var shore = 0.03 + 0.62 * pow(clampf((1.25 - f) / 1.85, 0.0, 1.0), 2.1) + 0.016 * n1 + 0.035 * exp(-pow((f - 0.66) / 0.08, 2.0))
   # Round the feet of both crags the land is bare rock that drops straight into the sea. Sand lies only between them.
   var rocky = smoothstep(-0.1, 0.06, f) * (1.0 - smoothstep(0.54, 0.6, f) * (1.0 - smoothstep(0.73, 0.78, f)))
   shore *= lerpf(1.0, 0.86, rocky * (1.0 - smoothstep(0.6, 0.8, f)))
   y = lerpf(y, minf(y, -0.05 - 0.08 * smoothstep(0.05, 0.22, absf(spine) - shore)), flank * out * smoothstep(shore - 0.02, shore + 0.17, absf(spine)))
   # Sand from side to side as far as the last crag.
   var sand = (1.0 - smoothstep(shore * 0.75, shore + 0.05, absf(spine))) * (1.0 - smoothstep(1.04, 1.12, f)) * out
   y = lerpf(y, maxf(y, 0.016 + 0.004 * n1), smoothstep(0.35, 0.95, sand) * (1.0 - smoothstep(0.9, 1.0, d)))
   # The beach slopes down to the water on both sides: no bank, no step.
   y = lerpf(y, minf(y, 0.002 + 0.09 * maxf(0.0, shore + 0.01 - absf(spine))), out * (1.0 - smoothstep(0.86, 1.0, d)))
   var ledge = rocky * (1.0 - smoothstep(1.06, 1.12, f)) * (1.0 - smoothstep(shore - 0.025, shore + 0.012, absf(spine) + 0.03 * n2 + 0.02 * n1))
   y = lerpf(y, maxf(y, big * (0.058 - 0.014 * smoothstep(0.6, 1.0, f)) + 0.012 * n1), ledge)
   var form = 0.0
   for e in CAPE:
    var q = Vector2((f - e[0]) / e[2], (spine - e[1]) / e[3])
    var r = q.length() * (1.0 + 0.12 * cos(atan2(q.y, q.x) * 4.0 + e[0] * 11.0)) + 0.16 * n1 + 0.06 * n2
    if r < 1.0: form = smax(form, big * e[4] * pow(1.0 - r * r, 1.25) * lerpf(1.0, 1.0 - r, 0.35), 0.016)
   # Old joints split the rock into blocks and buttresses.
   var seam = absf(w.ridges.get_noise_3dv(v * 9.0))
   form *= 0.86 + 0.18 * smoothstep(0.0, 0.16, seam)
   y = maxf(y, lerpf(y, maxf(y, 0.0) + form * own * lerpf(1.0, 0.82, rocky), smoothstep(0.0, 0.012, form)))
   for e in [[1.36, 0.0, 0.042, 0.08], [1.43, 0.012, 0.028, 0.046], [1.48, 0.0, 0.018, 0.026]]:
    var r = Vector2(f - e[0], s - e[1]).length() + 0.012 * n2
    if r < e[2] * 1.5: y = maxf(y, lerpf(-0.05, big * e[3], 1.0 - smoothstep(e[2] * 0.5, e[2] * 1.35, r)))
   stain(dye, SUNK, flank * out)
   stain(dye, OCHRE, maxf(own * smoothstep(0.012, 0.035, form), rocky * out * (1.0 - smoothstep(0.93, 1.0, d))))
   stain(dye, CHALK, own * (1.0 - rocky) * (1.0 - smoothstep(0.01, 0.03, form)) * smoothstep(-0.1, 0.35, f) * smoothstep(shore + 0.05, shore - 0.05, absf(spine)))
  48:
   # A sea of grey sand that runs out level into the country round it. Bromo smokes in the middle with its wide low crater, Batok
   # stands beside it ribbed like a pudding mould, and Semeru looks over the southern wall.
   # Where the sea comes close the wall is down, and the ash runs out to a black shore.
   var own = (1.0 - smoothstep(0.5, 0.92, d + 0.1 * n1)) * (1.0 - smoothstep(0.05, 0.2, sea) * smoothstep(0.36, 0.5, d))
   var floor_ = low + 0.012
   # No old rim stands up round it, not even as a lip along the shore.
   y = lerpf(y, minf(y, floor_ + 0.004 * n1), 1.0 - smoothstep(0.88, 1.0, d))
   y = lerpf(y, floor_ + 0.004 * n1 + 0.0015 * n2, own)
   # Bromo: ash fluted by rain, and a mouth nearly as wide as the mountain.
   var a = Vector2(f - 0.1, s + 0.13)
   var ar = a.length() + 0.008 * n1
   var at = atan2(a.y, a.x)
   if ar < 0.27:
    var cone = 0.082 * pow(1.0 - ar / 0.27, 0.95) * 1.35 - 0.005 * absf(sin(at * 11.0 + 3.0 * n1)) * smoothstep(0.09, 0.14, ar) * smoothstep(0.26, 0.18, ar)
    if ar < 0.095: cone = lerpf(0.018, 0.071 + 0.006 * sin(at * 2.0), smoothstep(0.018, 0.09, ar))
    y = maxf(y, floor_ + big * cone * own)
   # Batok: steep, even and deeply ribbed, green in its gullies.
   var b = Vector2(f - 0.16, s - 0.17)
   var br = b.length() + 0.004 * n1
   if br < 0.18:
    var rib = absf(sin(atan2(b.y, b.x) * 6.5 + 0.8 * n1))
    y = maxf(y, floor_ + big * (0.128 * minf(1.0, pow(1.0 - br / 0.18, 0.85) * 1.12) - 0.017 * (1.0 - rib) * smoothstep(0.03, 0.08, br) * smoothstep(0.18, 0.13, br)))
   # Semeru.
   var c = Vector2(f + 0.3, s - 0.02)
   var cr = c.length() + 0.012 * n1
   if cr < 0.32: y = maxf(y, floor_ + big * (0.25 * pow(1.0 - cr / 0.32, 1.35) - 0.006 * absf(sin(atan2(c.y, c.x) * 9.0))) * own)
   # Low grassy banks, broken and uneven, are all that is left of the old crater. They run on into the country round it.
   var swing = turn * 2.0 + 1.3 + 2.0 * n1
   y += big * 0.034 * (0.55 + 0.45 * sin(swing)) * (1.0 + 0.7 * n1) * exp(-pow((d - 0.70 - 0.07 * sin(turn * 3.0 + 0.6)) / 0.13, 2.0)) * (1.0 - smoothstep(0.05, 0.3, sea))
   stain(dye, LAVA, own * smoothstep(0.52, 0.32, d + 0.12 * n1))
  49:
   # What the night of August 1883 left: a drowned caldera, and round it the worn edges of the old island. Rakata is
   # the half of a great cone that did not fall, open toward the middle in one curved cliff. Sertung and Panjang lie low and
   # long to either side, and in the middle of the deep water the child, Anak Krakatau, builds itself up again.
   var env = 1.0 - smoothstep(0.62, 0.92, d)
   var east = Vector3.UP.cross(ax[2]).normalized()
   off = (v - ax[2]) / (w.spacing * big)
   var n3 = w.detail.get_noise_3dv(v * 42.0)
   var ridge = 1.0 - absf(w.ridges.get_noise_3dv(v * 9.0))
   var at = Vector2(off.dot(east), -off.dot(ax[2].cross(east))) / 0.92
   # Every shore wanders in and out, as surf leaves it.
   at += Vector2(n1, w.detail.get_noise_3dv(v * 6.0 + Vector3(9, 4, 2))) * 0.045 + Vector2(n2, n3) * 0.01
   # The sea floor falls gently from the shoals into the caldera.
   var pit = 1.0 - smoothstep(0.1, 0.36, at.length())
   y = lerpf(y, minf(y, lerpf(-0.035, -0.13, pit)), env)
   var form = -0.05
   # Rakata. The slope steepens toward the summit and runs out in a broad apron cut by ravines.
   var q = at - Vector2(0.08, -0.27)
   var r = q.length() / 0.36
   var way = atan2(q.y, q.x)
   var ravine = pow(absf(sin(way * 7.0 + 2.6 * n1 + 1.2 * r)), 0.7)
   var cone = 0.0
   if r < 1.2:
    cone = 0.035 * (1.0 - smoothstep(0.55, 1.04, r)) + 0.215 * pow(clampf(1.0 - r / 0.94, 0.0, 1.0), 1.6) - 0.018 * (1.0 - ravine) * smoothstep(0.1, 0.35, r) * smoothstep(0.95, 0.6, r)
    cone += 0.012 * (ridge - 0.7) * smoothstep(1.0, 0.7, r) + 0.004 * n2 - 0.03 * smoothstep(0.94, 1.18, r)
   # The caldera's edge bites into it as an arc, with fallen rock at the foot.
   var bite = at.distance_to(Vector2(0.03, 0.09)) - 0.35 - 0.035 * n1 - 0.012 * n2
   var stand = smoothstep(-0.03, 0.045, bite)
   if r < 1.2: form = maxf(form, lerpf(-0.05 + 0.05 * smoothstep(-0.09, -0.02, bite) + 0.012 * n2, cone, stand))
   # Sertung, Panjang and little Polish Hat: humped backs with beaches outside and broken bluffs within.
   var bluff = 0.0
   for e in [[-0.43, 0.13, 0.1, 0.27, 0.34, 0.085], [0.42, 0.17, 0.075, 0.2, -0.38, 0.06], [-0.24, -0.12, 0.035, 0.05, 0.2, 0.022]]:
    var u = (at - Vector2(e[0], e[1])).rotated(e[4])
    u.x += 0.5 * u.y * u.y * signf(-e[0]) * 3.0
    var g = Vector2(u.x / e[2], u.y / e[3]).length()
    if g > 1.4: continue
    var side = u.x * signf(-e[0]) / e[2]
    var hump = 0.016 * (1.0 - smoothstep(0.7, 1.05, g)) + e[5] * pow(clampf(1.0 - g * g, 0.0, 1.0), 1.1) * (0.72 + 0.5 * n1 + 0.35 * (ridge - 0.6)) * (1.0 + 0.45 * smoothstep(-0.2, 0.6, side)) - 0.05 * smoothstep(0.98, 1.35, g)
    form = maxf(form, big * hump)
    bluff = maxf(bluff, smoothstep(0.35, 0.65, side) * float(g < 1.05))
   # The child: a low black apron of lava with lobes in the surf, a grey cone off its middle, a horseshoe crater inside.
   var c = at - Vector2(0.0, 0.07)
   var turn_ = atan2(c.y, c.x)
   var cr = c.length() + 0.014 * sin(turn_ * 3.0 + 1.0) + 0.009 * sin(turn_ * 7.0) + 0.02 * n1
   if cr < 0.24:
    var k_ = c - Vector2(0.012, -0.012)
    var kr = k_.length() + 0.006 * n1
    var child = 0.02 * (1.0 - smoothstep(0.13, 0.185, cr)) + 0.005 * n2 + 0.003 * n3 - 0.05 * smoothstep(0.17, 0.24, cr)
    child += 0.088 * pow(clampf(1.0 - kr / 0.12, 0.0, 1.0), 1.15) - 0.003 * absf(sin(atan2(k_.y, k_.x) * 9.0 + n1)) * smoothstep(0.03, 0.06, kr)
    if kr < 0.034: child = lerpf(0.05, minf(child, 0.084), smoothstep(0.006, 0.032, kr))
    form = maxf(form, big * child)
    stain(dye, LAVA, smoothstep(0.21, 0.18, cr))
   y = lerpf(y, maxf(y, form), env)
   stain(dye, OCHRE, env * maxf(smoothstep(0.75, 0.3, stand) * float(r < 1.1), 0.7 * bluff) * smoothstep(0.004, 0.02, form))
  50:
   # Akshayuk Pass on Baffin. Everything gives way to Thor: a single dark prow of granite that leans over the valley, a
   # vertical mile on one side and one long ridge down the other. The pass at its foot was planed by ice, so its walls
   # lean back, fans of fallen rock lie against them, and old moraines cross its floor.
   off = (v - ax[2]) / w.spacing
   f = off.dot(ax[0])
   s = off.dot(ax[1])
   var env = 1.0 - smoothstep(0.5, 0.95, d)
   var swell = w.detail.get_noise_3dv(v * 2.4)
   var rough = w.ridges.get_noise_3dv(v * 7.0)
   var fine = w.ridges.get_noise_3dv(v * 17.0)
   var bend = thor_bend(w, f, v)
   var out = absf(s - bend)
   var half = 0.17 + 0.05 * sin(f * 2.3 + 1.0) + 0.06 * n1
   # The valley sides: a U, steep in the middle and easing out above, notched by side streams.
   var climb = clampf((out - half) / (0.26 + 0.1 * swell), 0.0, 1.0)
   var rim = big * (0.17 + 0.06 * swell + 0.035 * rough) * (1.0 - 0.62 * smoothstep(0.12, 0.85, d))
   var form = rim * smoothstep(0.0, 1.0, climb) * (1.0 - 0.3 * pow(maxf(0.0, 1.0 - 3.0 * absf(rough)), 2.0) * (1.0 - climb))
   var cones = maxf(0.0, w.detail.get_noise_3dv(v * 9.0 + Vector3(4, 1, 6)))
   form += big * 0.07 * cones * smoothstep(half * 0.35, half, out) * (1.0 - climb)
   form += 0.012 * smoothstep(0.1, 0.4, w.detail.get_noise_3dv(v * 13.0)) * (1.0 - climb)
   # Thor. How far behind the brink, and how far along the pass from the summit.
   var prow_ = prow(w, ax, v, bend, n1)
   var past = prow_.x
   var beside = prow_.y
   if past > FOOT:
    # The skyline: a hooked summit, a high shoulder on one hand and a broken stair on the other.
    var sky = 0.57 * exp(-pow(absf(beside) / 0.34, 2.2)) + 0.17 * exp(-pow((beside - 0.42) / 0.17, 2.0)) + 0.13 * exp(-pow((beside + 0.46) / 0.18, 2.0))
    # An apron of scree steepens into buttresses, and from the middle up there is nothing but wall.
    var t_ = clampf((past - FOOT) / (BRINK - FOOT), 0.0, 1.0)
    var wall = 0.42 * pow(t_ * 2.0, 1.7) if t_ < 0.5 else 0.42 + 0.58 * sin((t_ - 0.5) * PI)
    # The long back: a gentle shoulder below the summit, steeper through the middle, and a foot that eases out to the shore.
    var down = clampf((past - 0.1) / 0.76, 0.0, 1.0)
    var back = 1.0 - lerpf(down, down * down * (3.0 - 2.0 * down), 0.3 + 0.7 * smoothstep(0.45, 1.0, down))
    back *= 1.0 - 0.45 * smoothstep(0.05, 0.4, sea) * smoothstep(0.35, 0.6, past)
    form *= 1.0 - 0.8 * smoothstep(0.2, 0.55, past) * exp(-pow(absf(beside) / 0.42, 4.0))
    var thor = big * sky * wall * back * (1.0 + 0.07 * rough * smoothstep(0.1, 0.3, past) + (0.03 + 0.09 * wall * (1.0 - wall)) * fine)
    form = smax(form, thor, 0.001 + 0.04 * wall)
   # Across the pass, lower and farther off, stand two blunt towers of Asgard.
   for e in [[0.24, 0.34, 0.2, 0.3], [-0.16, 0.42, 0.19, 0.25]]:
    var q = Vector2(f - e[0], s - bend - half - e[1]).length() + 0.05 * n1 + 0.02 * fine
    var drum = 1.0 - smoothstep(e[2] * 0.4, e[2] * 1.35, q)
    form = smax(form, big * e[3] * drum * (1.0 + 0.15 * n1), 0.001 + 0.05 * drum)
   # Toward the sea it breaks off as every coast about it does, in ribs and gullies down to banded cliffs.
   form += big * (0.05 * rough + 0.02 * fine) * smoothstep(0.35, 0.6, past) * smoothstep(0.25, 0.5, absf(beside))
   y = lerpf(y, maxf(low + form, y * smoothstep(0.0, 0.3, sea)), env * (1.0 - smoothstep(0.16, 0.42, sea + 0.12 * n1)))
   # Only the pass itself comes down to the water, over a delta of gravel and a beach.
   var mouth = (1.0 - smoothstep(half * 0.75, half + 0.16, out)) * smoothstep(0.01, 0.12, sea) * (1.0 - smoothstep(0.75, 1.0, d))
   y = lerpf(y, lerpf(low + minf(form, 0.02), -0.03, smoothstep(0.03, 0.72, sea + 0.06 * n1)), mouth)
  51:
   # Level as a table: the river drops its sand and spreads. Low islands stand where termites and trees have built them.
   var env = 1.0 - smoothstep(0.6, 0.98, d)
   var fan = delta(w, id, v)
   y += env * 0.007 * smoothstep(0.12, 0.4, n1) * (1.0 - fan.x)
   stain(dye, CHALK, env * smoothstep(0.3, 0.46, n1) * (1.0 - smoothstep(0.0, 0.3, fan.x)) * 0.5)
  52:
   # A geyser and nothing else: its worn cone on a broad shield of pale sinter, laid down in low steps that fray out
   # into the meadow, with shallow threads where the water of each eruption runs away.
   y = lerpf(y, low, 1.0 - smoothstep(0.5, 0.85, d))
   var r = d + 0.05 * n1 + 0.012 * n2
   var apron = 1.0 - smoothstep(0.2, 0.6, d + 0.26 * n1 + 0.08 * n2)
   # A broad low shield, so gentle that only its steps show it.
   var step_ = clampf(1.0 - (d + 0.05 * n1 + 0.008 * n2) / 0.44, 0.0, 1.0) * 5.0
   y += 0.0035 * (floorf(step_) + smoothstep(0.72, 1.0, step_ - floorf(step_)))
   y += 0.03 * pow(clampf(1.0 - (d + 0.012 * n1) / 0.085, 0.0, 1.0), 0.75) * (1.0 + 0.3 * n2)
   if d < 0.024: y -= 0.03 * (1.0 - smoothstep(0.008, 0.024, d))
   var run = INF
   for e in [0.5, 1.7, 2.6, 3.6, 4.7, 5.6]: run = minf(run, absf(wrapf(turn - e - (0.9 * n1 + 1.1 * sin(d * 7.0 + e)) * d, -PI, PI)) * d)
   var flow_ = smoothstep(0.022, 0.004, run + 0.01 * n2) * smoothstep(0.07, 0.15, d) * smoothstep(0.52, 0.3, d + 0.2 * n1)
   y -= 0.004 * flow_
   stain(dye, CHALK, apron)
   stain(dye, OCHRE, 0.6 * flow_)
  53:
   # The lowest shore on Earth: a long bright lake lying open in the desert, wide in the north, pinched by the Lisan and
   # shallow in the south, with the level desert running up to it on every side.
   off = (v - ax[2]) / w.spacing
   f = off.dot(ax[0])
   s = off.dot(ax[1]) + 0.07 * sin(f * 2.6 + 0.5)
   var env = 1.0 - smoothstep(0.55, 0.97, d)
   var lake = tarn(w, id, k)
   var half = 0.225 * pow(maxf(0.0, 1.0 - pow(absf(f) / 0.8, 2.2)), 0.6) * (1.0 - 0.3 * smoothstep(0.1, 0.5, f))
   var gap = absf(s) - half if absf(f) < 0.8 else Vector2(absf(f) - 0.8, s).length()
   gap = maxf(gap, 0.1 - Vector2((f - 0.26) * 0.7, s - 0.2).length())
   gap += 0.045 * n1 + 0.014 * n2
   # The country goes down to it by long easy slopes, for its shore lies far below the sea. Nothing stands up round it.
   var country = lerpf(minf(y, P.lift(0.09)), P.lift(0.075), env)
   var shore = lerpf(lake + 0.024 * smoothstep(0.0, 0.03, gap), country, smoothstep(0.03, 0.42, gap + 0.03 * n1))
   var bed = lake - 0.003 - 0.05 * smoothstep(0.02, 0.17, -gap) * (1.0 - 0.7 * smoothstep(0.3, 0.5, f))
   y = lerpf(y, bed if gap < 0.0 else shore, env)
   stain(dye, SUNK, 0.4 * env * smoothstep(0.42, 0.3, gap))
   # Salt lies as a thin lace on the waterline, in reefs under the shallows and over the southern flats.
   var lace = smoothstep(-0.004, 0.006, gap) * smoothstep(0.095, 0.035, gap + 0.05 * n1 + 0.03 * n2)
   var reef = smoothstep(0.34, 0.44, w.detail.get_noise_3dv(v * 26.0)) * smoothstep(-0.075, -0.03, gap) * smoothstep(0.0, -0.01, gap)
   var flats = smoothstep(0.42, 0.62, f) * smoothstep(0.12, 0.0, gap) * smoothstep(-0.05, 0.12, w.detail.get_noise_3dv(v * 12.0) + 0.1)
   if gap < 0.0: y = maxf(y, lerpf(y, lake + 0.002, 0.95 * reef * env))
   stain(dye, CHALK, env * maxf(maxf(lace, reef), 0.85 * flats))
   stain(dye, OCHRE, env * smoothstep(0.004, -0.1, gap) * (1.0 - reef))
  54:
   # Iceland in a few great forms: one ice cap that fills the south-east, a snow-headed volcano beside it, flat-topped
   # fjord country in the west and north, green lowland round the rim and a black shore below the southern cliffs.
   var at = iceland(ax, v, w.spacing)
   var rag = w.ridges.get_noise_3dv(v * 4.0)
   var gap = inside(at, ICELAND) + 0.03 * rag + 0.014 * n1 + 0.005 * n2
   y = lerpf(y, minf(y, -0.045), 1.0 - smoothstep(0.05, 0.16, gap))
   var rise = 0.012 * smoothstep(0.012, -0.015, gap) + 0.022 * smoothstep(0.0, -0.15, gap) if gap < 0.012 else -0.3 * (gap - 0.012)
   # Most of the coast breaks off in dark ribbed cliffs, with a beach or a fjord head here and there between them.
   var bold = smoothstep(-0.2, 0.02, w.detail.get_noise_3dv(v * 3.1 + Vector3(2.0, 6.0, 1.0)))
   # Round the foot of Hekla the land is green. On the south it runs down easily to beaches of black sand; the north is cliffs.
   var lawn = 1.0 - smoothstep(0.34, 0.5, at.distance_to(Vector2(-0.2, -0.16)) + 0.05 * n1)
   var lee = lawn * smoothstep(0.02, -0.1, at.y)
   bold = maxf(bold * (1.0 - lee), lawn - lee)
   var brink = gap + 0.018 * absf(w.ridges.get_noise_3dv(v * 15.0)) + 0.01 * n2
   if gap < 0.012: rise = lerpf(rise, (0.074 + 0.03 * rag + 0.012 * n1) * smoothstep(0.012, -0.022, brink) + 0.012 * smoothstep(-0.02, -0.2, gap), bold)
   var up = clampf(-gap / 0.22, 0.0, 1.0)
   var ground = rise + 0.03 * up + 0.014 * up * n1 + 0.004 * n2 * up
   # Old basalt lies in level sheets: tablelands with stepped sides stand above the fjords.
   var west = smoothstep(-0.42, -0.6, at.x) * smoothstep(0.02, 0.12, at.y)
   var east = smoothstep(0.5, 0.7, at.x) * smoothstep(-0.12, 0.05, at.y)
   var mid = smoothstep(0.1, 0.2, at.y) * smoothstep(0.1, 0.22, absf(at.x - 0.05)) * smoothstep(0.5, 0.35, absf(at.x))
   var table_ = maxf(maxf(west, east), mid) * smoothstep(-0.03, -0.16, gap) * smoothstep(-0.32, -0.08, n1 + 0.3)
   table_ *= 0.75 + 0.5 * absf(rag)
   ground += big * 0.045 * table_
   # The southern sea cliffs, and the black beach before them.
   var south = smoothstep(-0.2, -0.3, at.y) * smoothstep(0.42, 0.3, absf(at.x - 0.03))
   if gap < 0.0: ground = lerpf(ground, 0.012 if gap > -0.045 else ground, 0.7 * south * (1.0 - lee))
   # Hekla, broad at the foot and open at the top.
   var q = at - Vector2(-0.22, -0.13)
   var r = q.length() / 0.24 * (1.0 + 0.12 * n1)
   var gully = absf(sin(q.angle() * 8.0 + 3.0 * n1))
   var snow = 0.0
   if r < 1.0:
    ground += big * (0.2 * pow(1.0 - r, 1.5) - 0.012 * (1.0 - gully) * smoothstep(0.12, 0.4, r) * (1.0 - r)) if r > 0.13 else big * (0.2 * pow(0.87, 1.5) - 0.3 * (0.13 - r))
    snow = smoothstep(0.42, 0.3, r + 0.1 * gully + 0.08 * n2)
   # Snaefellsjokull at the end of its cape.
   var s_ = at.distance_to(Vector2(-0.82, -0.04)) / 0.13 + 0.12 * n1
   if s_ < 1.0:
    ground += big * 0.09 * pow(1.0 - s_, 1.4)
    snow = maxf(snow, smoothstep(0.42, 0.3, s_ + 0.06 * n2))
   # Vatnajokull: a low wide dome with a few long tongues.
   var g = at - Vector2(0.36, -0.06)
   var cap = Vector2(g.x / 0.36, g.y / 0.23).length() + 0.09 * sin(g.angle() * 5.0 + 1.0) + 0.12 * n1
   if cap < 1.0: ground = lerpf(ground, 0.075, 0.6 * smoothstep(1.0, 0.8, cap)) + big * 0.08 * pow(1.0 - cap * cap, 0.9)
   var ice = smoothstep(1.0, 0.95, cap)
   y = maxf(y, ground)
   # Below the ice the ground is tundra, green, scarlet or white by the season.
   stain(dye, ICE, maxf(0.58 * smoothstep(0.0, -0.02, gap) * (1.0 - lawn), 1.3 * maxf(ice, snow)))
   stain(dye, LAVA, maxf(maxf(0.5 * south, lee) * smoothstep(0.03, 0.01, gap) * smoothstep(-0.075, -0.045, gap + 0.02 * n1), 0.7 * float(r < 1.15) * smoothstep(0.75, 0.35, r + 0.35 * n1) * (1.0 - snow)) * (1.0 - ice))
  58:
   # Hawaii: five shield volcanoes grown into one island that leans down from their tops to the shore and on under water.
   var at = hawaii(ax, v, w.spacing)
   var gap = 1.38 * inside(at, HAWAII) + 0.016 * w.ridges.get_noise_3dv(v * 7.0) + 0.012 * n1 + 0.005 * n2
   # Under water: an easy slope through the shallows.
   var bed = -0.004 - 0.056 * (1.0 - exp(-maxf(gap, 0.0) / 0.16)) + 0.006 * n1 * smoothstep(0.04, 0.2, gap)
   var hold = (1.0 - smoothstep(0.7, 1.0, d)) * (1.0 - smoothstep(-0.08, -0.02, h) * smoothstep(0.1, 0.2, gap))
   y = lerpf(y, lerpf(P.lift(bed), minf(y, P.lift(bed)), smoothstep(0.05, 0.3, gap)), hold)
   if gap < 0.02:
    # A low lip of dark rock all round, higher under Kohala and along Hamakua, where the sea has cut it back.
    var wind = smoothstep(-0.1, 0.35, at.y + 0.35 * at.x)
    # Like every other coast it is cliff in some places and beach in others.
    var bold = maxf(0.7 * wind, smoothstep(-0.12, 0.08, w.detail.get_noise_3dv(v * 3.0 + Vector3(4.0, 1.0, 7.0))))
    var ground = (0.012 + (0.055 + 0.02 * n1) * bold) * smoothstep(0.012, -0.02, gap + 0.018 * bold * absf(w.ridges.get_noise_3dv(v * 15.0))) + 0.03 * smoothstep(0.0, -0.3, gap)
    # Mauna Loa, the largest mountain on the planet: long, low and smooth, highest along its rift.
    var a_ = at.distance_to(Geometry2D.get_closest_point_to_segment(at, LOA[0], LOA[1]))
    var b_ = at.distance_to(Geometry2D.get_closest_point_to_segment(at, LOA[1], LOA[2]))
    var rift = minf(a_, b_)
    var out_ = at.distance_to(LOA[1])
    var loa = 0.2 * pow(maxf(0.0, 1.0 - (0.55 * rift + 0.45 * out_) / 0.46), 1.35)
    # Mauna Kea: steeper, its top knobbed with old cinder cones.
    var kd = at.distance_to(Vector2(0.06, 0.29))
    var kea = 0.225 * pow(maxf(0.0, 1.0 - kd / 0.4), 1.6) + 0.012 * smoothstep(0.14, 0.05, kd) * maxf(0.0, n2)
    var hua = 0.1 * pow(maxf(0.0, 1.0 - at.distance_to(Vector2(-0.46, 0.09)) / 0.22), 1.4)
    var koh = 0.09 * pow(maxf(0.0, 1.0 - at.distance_to(Vector2(-0.36, 0.42)) / 0.26), 1.2)
    var kid = at.distance_to(Vector2(0.27, -0.09))
    var kil = 0.05 * pow(maxf(0.0, 1.0 - kid / 0.3), 1.1)
    var rise = smax(smax(loa, kea, 0.035), smax(smax(hua, koh, 0.02), kil, 0.02), 0.03) * 1.3 * smoothstep(0.0, -0.13, gap)
    # Streams have cut the rainy side into valleys; the dry side is whole.
    var cut = pow(maxf(0.0, 1.0 - 3.0 * absf(w.ridges.get_noise_3dv(v * 8.0))), 2.0)
    ground += rise - 0.014 * cut * wind * smoothstep(0.0, -0.05, gap) * smoothstep(0.17, 0.08, rise)
    # The two calderas, wide and shallow with a level floor.
    ground -= 0.022 * smoothstep(0.06, 0.042, out_ + 0.006 * n2) + 0.018 * smoothstep(0.055, 0.04, kid + 0.006 * n2)
    y = lerpf(y, P.lift(maxf(ground, 0.004)), smoothstep(0.02, 0.0, gap))
    # Lava runs down from the rift and from Kilauea in long fingers, more and more broken as they go.
    var way = (at - LOA[1]).angle()
    var finger = 0.5 + 0.3 * sin(way * 11.0 + 5.0 * n1) + 0.25 * sin(way * 23.0 + 1.7)
    var flow = smoothstep(0.32, 0.6, finger + 0.75 * (1.0 - rift / 0.22) - 0.25)
    flow *= smoothstep(0.34, 0.14, rift + 0.06 * n1)
    var east = smoothstep(0.1, 0.02, absf((at - Vector2(0.27, -0.09)).dot(Vector2(0.86, 0.5)) + 0.05 * n1)) * float(at.y < -0.05) * smoothstep(0.32, 0.22, kid)
    stain(dye, LAVA, maxf(maxf(flow, east), smoothstep(0.1, 0.05, kid)) * smoothstep(0.02, -0.01, gap))
    # Bare brown uplands above the forest, reaching the coast only on the dry side.
    var dry = maxf(smoothstep(0.11, 0.18, rise + 0.02 * n1), smoothstep(0.05, 0.4, at.y - 0.55 * at.x - 0.02) * smoothstep(0.12, -0.12, at.x) * 0.8)
    stain(dye, OCHRE, dry * smoothstep(0.01, -0.04, gap))
    stain(dye, CHALK, smoothstep(0.13, 0.05, kd + 0.03 * n2))
  55:
   # Acadia: domes of pink granite that the ice rounded on one side and broke on the other, a long pond lying between them,
   # and a shore of ledges, clefts and boulders where the Atlantic goes off like thunder.
   # Two tiles of it, the second inland, and no hard edge to either.
   var env = 1.0 - smoothstep(0.42, 0.98, d + 0.12 * n1)
   var flat = P.lift(t.base)
   var cleft = pow(maxf(0.0, 1.0 - 3.2 * absf(w.ridges.get_noise_3dv(v * 9.0))), 2.0)
   var rim = smoothstep(0.08, 0.26, y / flat - (0.34 * cleft + 0.2 * n1 + 0.1 * n2) * smoothstep(0.02, 0.16, sea))
   var domes = 0.0
   # Aside, how high, how broad, and how far it runs toward the sea.
   for e in [[-0.33, 0.105, 0.12, 0.05], [0.04, 0.17, 0.15, 0.16], [0.36, 0.085, 0.1, 0.0], [-0.68, 0.06, 0.13, -0.3], [0.7, 0.07, 0.14, -0.25]]:
    var x = (s - e[0] - 0.05 * sin(f * 5.0 + e[0] * 9.0) - 0.05 * n1) / e[2]
    domes = maxf(domes, e[1] * exp(-x * x) * (0.8 + 0.2 * sin(f * 4.5 + e[0] * 8.0)) * smoothstep(-1.45, -0.5, f) * (1.0 - smoothstep(e[3] - 0.05, e[3] + 0.15, f + 0.05 * n1)))
   domes += 0.012 * absf(n2) * smoothstep(0.03, 0.1, domes)
   var top = flat * 0.92 + 0.02 * smoothstep(0.0, 0.3, sea) + 0.006 * n1 + big * domes
   # Granite splits into great square steps along its joints.
   var tread = (floorf(rim * 4.0) + smoothstep(0.1, 0.6, rim * 4.0 - floorf(rim * 4.0))) / 4.0
   var coast = smoothstep(0.0, 0.1, sea)
   y = lerpf(y, top, env * lerpf(1.0, tread, coast))
   var pond = Vector2((f + 0.2) / 0.19, (s + 0.15 + 0.02 * n1) / 0.055).length() + 0.15 * n1
   if pond < 1.6: y = lerpf(minf(y, tarn(w, id, k) - 0.02 * (1.0 - pond)), y, smoothstep(0.95, 1.3, pond))
   if rim <= 0.0:
    var skerry = smoothstep(0.2, 0.32, w.detail.get_noise_3dv(v * 15.0)) * smoothstep(0.5, 0.3, d)
    y = lerpf(y, lerpf(minf(y, -0.03), 0.014 + 0.01 * n2, skerry), env * coast)
   stain(dye, LAVA, env * coast * smoothstep(1.0, 0.9, rim))
   stain(dye, SUNK, env * coast * smoothstep(0.02, 0.0, rim))
  57:
   # Yoshino: soft wooded folds, one behind another.
   var env = 1.0 - smoothstep(0.55, 0.95, d)
   y = lerpf(y, minf(y, low + 0.03), 1.0 - smoothstep(0.7, 0.98, d))
   var fold = 0.5 + 0.5 * sin(f * 7.5 + 2.2 * sin(s * 2.6) + 2.0 * n1)
   y += env * big * (0.05 * fold + 0.055 * exp(-Vector2(f - 0.16, s * 0.7).length_squared() / 0.09)) + env * 0.004 * n1
  56:
   # A cenote: the forest floor is level, and then it is not there. The roof of a cave has fallen in, and far down between
   # fluted walls of limestone lies water as clear as air.
   y = lerpf(y, low, 1.0 - smoothstep(0.45, 0.8, d))
   var r = d + 0.055 * n1 + 0.028 * n2 + 0.05 * absf(w.ridges.get_noise_3dv(v * 16.0)) + 0.008 * absf(sin(turn * 17.0 + 3.0 * n1)) + 0.035
   var lake = tarn(w, id, k)
   var sill = low + 0.004 * n2 - 0.006 * smoothstep(0.34, 0.27, r)
   if r < 0.4: y = lerpf(y, sill, smoothstep(0.4, 0.3, r))
   var bed = lake - 0.012 - 0.05 * smoothstep(0.24, 0.1, r)
   # One ledge half-way down, broken in places, where people have always climbed to the water.
   var shelf = lerpf(lake + 0.13, lake + 0.07, 0.5 + 0.5 * sin(turn)) * float(absf(n1) > 0.03)
   if r < 0.27: y = lerpf(maxf(bed, shelf if r > 0.232 and r < 0.252 else -1.0), sill, smoothstep(0.25, 0.268, r))
   stain(dye, LAVA, smoothstep(0.285, 0.262, r))
   stain(dye, SUNK, 0.8 * smoothstep(0.29, 0.27, r))
  39:
   # The Gran Cono stands inside the broken wall of an older, greater mountain, which opens toward the bay.
   var land = maxf(1.0 - smoothstep(0.05, 0.5, sea), 1.0 - smoothstep(0.34, 0.68, d + 0.05 * n1))
   var own = 1.0 - smoothstep(0.42, 0.95, d)
   var r = d + 0.014 * n1
   y = lerpf(y, low, own * land)
   var skirt = 0.16 * pow(clampf(1.0 - r / 0.97, 0.0, 1.0), 1.5)
   var cone = 0.18 * pow(clampf(1.0 - r / 0.42, 0.0, 1.0), 1.25)
   var gutter = 0.006 * absf(sin(turn * 10.0 + 2.2 * n1)) * smoothstep(0.07, 0.18, d) * (1.0 - smoothstep(0.35, 0.75, d))
   var form = skirt + cone - gutter
   if r < 0.085: form = minf(form, lerpf(0.215, 0.278 + 0.006 * sin(turn * 2.0), smoothstep(0.012, 0.07, r)))
   # Monte Somma: steep within, long slopes without.
   var back = smoothstep(0.35, -0.35, cos(turn) + 0.12 * sin(turn * 3.0))
   var wall = r - 0.36 - 0.02 * n1
   form = smax(form, skirt + back * 0.085 * (smoothstep(-0.035, 0.0, wall) if wall < 0.0 else pow(clampf(1.0 - wall / 0.3, 0.0, 1.0), 1.6)) * (1.0 + 0.3 * n1), 0.012)
   y += land * big * form
   stain(dye, LAVA, 0.75 * land * (1.0 - smoothstep(0.2, 0.36, r + 0.09 * n1)))
  40:
   # The head of the Cape Peninsula. Across two tiles stands the tableland, level as a wall-top and sheer in front, between
   # Devil's Peak and Lion's Head; behind it the Twelve Apostles walk out to sea in buttresses, lower and lower, past a
   # low sandy neck to the crag of Cape Point.
   off = (v - ax[2]) / w.spacing
   f = off.dot(ax[0])
   s = off.dot(ax[1])
   var own = 1.0 - smoothstep(0.62, 0.97, d)
   var out = smoothstep(0.14, 0.44, f)
   var line = s - 0.07 * sin((f - 0.2) * 3.4) * smoothstep(0.15, 0.5, f) - 0.02 * n1
   var land = lerpf(1.0 - smoothstep(0.1, 0.55, sea), 1.0, out)
   y = lerpf(y, lerpf(low + 0.01 + 0.014 * n1, minf(y, low), out), own * lerpf(land, 0.85, out))
   # The shore draws in to a long arm of land with bays bitten out of it, and tapers to the point.
   var neck = exp(-pow((f - 0.68) / 0.07, 2.0))
   var shore = lerpf(lerpf(1.15, 0.24, smoothstep(0.1, 0.55, f)), 0.06, smoothstep(0.72, 1.3, f)) + 0.045 * n1 + 0.014 * n2
   shore -= 0.06 * exp(-pow((f - 0.62) / 0.055, 2.0)) * float(line > 0.0) + 0.05 * neck + 0.3 * smoothstep(1.29, 1.4, f)
   y = lerpf(y, minf(y, -0.05 - 0.07 * smoothstep(0.06, 0.25, absf(line) - shore)), (1.0 - smoothstep(0.9, 1.0, d)) * out * smoothstep(shore, shore + 0.1, absf(line)))
   var dry = 1.0 - smoothstep(shore, shore + 0.045, absf(line))
   y = lerpf(y, maxf(y, 0.014 + 0.03 * smoothstep(0.0, 0.1, shore - absf(line))), dry * out * own)
   # The table, longer from side to side than from front to back.
   var box = Vector2(absf(s - 0.03) - 0.66, absf(f + 0.06) - 0.19)
   var gap = Vector2(maxf(box.x, 0.0), maxf(box.y, 0.0)).length() + minf(maxf(box.x, box.y), 0.0)
   gap += 0.012 * sin(s * 23.0 + 4.0 * n1) + 0.03 * n1 + 0.006 * n2 + 0.028 * (0.3 - absf(w.ridges.get_noise_3dv(v * 11.0)))
   # Platteklip Gorge splits the face from top to bottom.
   var inn = f + 0.25
   if f < -0.05: gap = maxf(gap, 0.032 - absf(s - 0.05 + 0.15 * inn) - 0.12 * smoothstep(0.02, 0.1, inn))
   # Long green slopes run from the foot of the cliffs down to the shore.
   var skirt = 0.15 * big * pow(1.0 - smoothstep(-0.02, 0.5, gap), 2.2)
   # Two tiers of cliff, the upper one sheer, with a ledge between.
   var wall = 0.64 * (1.0 - smoothstep(-0.026, 0.0, gap)) + 0.36 * (1.0 - smoothstep(0.018, 0.038, gap))
   var top = big * (0.29 + 0.003 * n1)
   var form = maxf(skirt, lerpf(skirt, top, wall))
   # Devil's Peak, Lion's Head, Signal Hill below it, and the last crag.
   for e in [[-0.06, -0.87, 0.3, 0.26, 1.15], [-0.12, 0.93, 0.2, 0.19, 0.95], [1.22, 0.0, 0.12, 0.075, 0.8]]:
    var q = Vector2(f - e[0], (line if e[0] > 1.0 else s) - e[1])
    var r = q.length() / e[2] * (1.0 + 0.1 * cos(atan2(q.y, q.x) * 3.0 + e[1] * 9.0)) + 0.1 * n1
    form = smax(form, big * e[3] * pow(clampf(1.0 - r, 0.0, 1.0), e[4]), 0.015)
   # Low green downs behind, so that nothing stands up against the table.
   if f > 0.0: form = maxf(form, big * 0.04 * (1.0 + 0.5 * n1) * smoothstep(0.02, 0.2, f) * (1.0 - smoothstep(1.1, 1.3, f)) * (1.0 - 0.8 * neck) * smoothstep(0.0, 0.8, 1.0 - absf(line) / maxf(0.05, shore)))
   form *= lerpf(1.0, smoothstep(shore + 0.02, shore - 0.05, absf(line)), out)
   y = lerpf(y, maxf(y, lerpf(low, minf(low, 0.03), out) * smoothstep(0.0, 0.03, form) + form), own * land * smoothstep(0.003, 0.014, form))
   stain(dye, SUNK, (1.0 - smoothstep(0.9, 1.0, d)) * out * smoothstep(shore + 0.01, shore + 0.05, absf(line)))
 return P.unlift(y)

## Everest where three tiles meet, then Lhotse, Nuptse, Changtse, Makalu and Cho Oyu: ahead, aside, height, reach, turn.
const GIANTS = [[0.0, 0.0, 1.12, 0.92, 0.5], [0.3, 0.16, 0.86, 0.6, 1.4], [0.24, -0.26, 0.7, 0.52, 2.5], [-0.33, 0.02, 0.68, 0.5, 0.2], [0.06, 0.56, 0.74, 0.5, 1.9], [-0.3, -0.5, 0.62, 0.48, 3.0]]
## The hard beds of the Richat Structure: how far out, how wide, how high, how whole and how pale.
const BEDS = [[0.07, 0.06, 0.007, 0.05, 0.7], [0.165, 0.05, 0.015, 0.1, 1.0], [0.225, 0.04, 0.008, -0.12, 0.75], [0.3, 0.08, 0.021, 0.08, 1.0], [0.405, 0.045, 0.009, -0.18, 0.7], [0.46, 0.1, 0.024, 0.0, 0.95], [0.6, 0.07, 0.011, -0.16, 0.65]]
## Bromo itself on the floor of its caldera: ahead and aside.
const BROMO = Vector2(0.1, -0.13)
## Where the shaft of the blowhole opens, ahead of the middle of its tile.
const BLOW = 0.17
const SOCOTRA = [Vector2(-0.6, 0.02), Vector2(-0.55, 0.07), Vector2(-0.47, 0.1), Vector2(-0.42, 0.185), Vector2(-0.36, 0.17), Vector2(-0.27, 0.145), Vector2(-0.19, 0.18), Vector2(-0.08, 0.13), Vector2(0.03, 0.15), Vector2(0.1, 0.16), Vector2(0.17, 0.185), Vector2(0.25, 0.14), Vector2(0.38, 0.11), Vector2(0.5, 0.085), Vector2(0.62, 0.03), Vector2(0.52, -0.01), Vector2(0.4, -0.05), Vector2(0.27, -0.11), Vector2(0.12, -0.17), Vector2(-0.06, -0.2), Vector2(-0.22, -0.2), Vector2(-0.33, -0.15), Vector2(-0.42, -0.085), Vector2(-0.52, -0.04)]
## Jeju's shore, east and north of the middle of its tile: Udo's strait and Seongsan at one end, Songaksan at the other.
const JEJU = [Vector2(-0.58, -0.06), Vector2(-0.55, 0.03), Vector2(-0.46, 0.07), Vector2(-0.4, 0.14), Vector2(-0.29, 0.17), Vector2(-0.2, 0.235), Vector2(-0.09, 0.235), Vector2(-0.03, 0.285), Vector2(0.08, 0.27), Vector2(0.17, 0.315), Vector2(0.28, 0.285), Vector2(0.37, 0.3), Vector2(0.47, 0.235), Vector2(0.55, 0.2), Vector2(0.53, 0.12), Vector2(0.46, 0.07), Vector2(0.43, 0.0), Vector2(0.33, -0.05), Vector2(0.24, -0.06), Vector2(0.16, -0.125), Vector2(0.06, -0.135), Vector2(-0.03, -0.185), Vector2(-0.13, -0.165), Vector2(-0.21, -0.215), Vector2(-0.3, -0.21), Vector2(-0.36, -0.275), Vector2(-0.41, -0.22), Vector2(-0.51, -0.17)]
const HALLA = Vector2(-0.04, 0.06)
## The old cones that stand about it: east, north, reach, height.
const OREUM = [[0.24, 0.17, 0.062, 0.05], [0.33, 0.1, 0.045, 0.034], [0.4, 0.2, 0.05, 0.042], [0.19, 0.03, 0.036, 0.026], [-0.3, 0.06, 0.055, 0.04], [-0.42, -0.04, 0.042, 0.03], [-0.2, 0.15, 0.038, 0.026], [0.12, 0.22, 0.034, 0.024], [-0.21, -0.1, 0.034, 0.024]]
static func jeju(ax, v, spacing):
 var east = Vector3.UP.cross(ax[2]).normalized()
 var off = (v - ax[2]) / spacing
 return Vector2(off.dot(east), off.dot(ax[2].cross(east)))
## Iceland's shore in a few bold strokes, east and north of its middle.
## The Big Island as it looks from orbit, east and north of its middle.
const HAWAII = [Vector2(-0.500, 0.524), Vector2(-0.531, 0.464), Vector2(-0.512, 0.393), Vector2(-0.440, 0.345), Vector2(-0.438, 0.295), Vector2(-0.500, 0.252), Vector2(-0.552, 0.186), Vector2(-0.614, 0.138), Vector2(-0.638, 0.048), Vector2(-0.624, -0.048), Vector2(-0.576, -0.124), Vector2(-0.536, -0.214), Vector2(-0.495, -0.310), Vector2(-0.524, -0.452), Vector2(-0.524, -0.552), Vector2(-0.448, -0.607), Vector2(-0.310, -0.619), Vector2(-0.179, -0.636), Vector2(-0.100, -0.624), Vector2(-0.043, -0.543), Vector2(0.012, -0.417), Vector2(0.143, -0.310), Vector2(0.267, -0.214), Vector2(0.405, -0.138), Vector2(0.548, -0.083), Vector2(0.648, -0.014), Vector2(0.762, 0.060), Vector2(0.867, 0.131), Vector2(0.862, 0.202), Vector2(0.781, 0.243), Vector2(0.681, 0.276), Vector2(0.600, 0.343), Vector2(0.540, 0.417), Vector2(0.471, 0.486), Vector2(0.357, 0.512), Vector2(0.190, 0.529), Vector2(-0.048, 0.521), Vector2(-0.148, 0.510), Vector2(-0.333, 0.526), Vector2(-0.429, 0.536)]
## The rift along which Mauna Loa opens, from the south-west by way of the summit caldera to the north-east.
const LOA = [Vector2(-0.27, -0.3), Vector2(-0.11, 0.0), Vector2(0.18, 0.12)]
static func arid(w, id, v):
 var ax = w.facet(w.tiles[id].wonder_center, 58)
 var at = hawaii(ax, v, w.spacing)
 return at.y - 0.55 * at.x > 0.2 and at.x < 0.05 or at.distance_to(LOA[1]) < 0.2
static func hawaii(ax, v, spacing):
 var off = (v - ax[2]) / spacing
 var at = Vector2(off.dot(ax[0]), -off.dot(ax[1]))
 # Largest toward its three capes, which reach across the three tiles; less between them, where ships pass.
 return at.rotated(0.12) / (1.375 + 0.125 * cos(3.0 * at.angle()) - 0.17 * pow(maxf(0.0, cos(at.angle())), 6.0))
const ICELAND = [Vector2(-0.68, -0.33), Vector2(-0.52, -0.16), Vector2(-0.6, -0.08), Vector2(-0.93, -0.1), Vector2(-0.93, 0.02), Vector2(-0.62, 0.08), Vector2(-0.94, 0.17), Vector2(-0.92, 0.33), Vector2(-0.72, 0.42), Vector2(-0.52, 0.38), Vector2(-0.42, 0.16), Vector2(-0.32, 0.2), Vector2(-0.26, 0.38), Vector2(-0.08, 0.39), Vector2(0.03, 0.2), Vector2(0.12, 0.24), Vector2(0.2, 0.42), Vector2(0.45, 0.46), Vector2(0.7, 0.42), Vector2(0.88, 0.24), Vector2(0.93, 0.04), Vector2(0.84, -0.13), Vector2(0.62, -0.27), Vector2(0.35, -0.38), Vector2(0.02, -0.46), Vector2(-0.24, -0.43), Vector2(-0.45, -0.33)]
static func iceland(ax, v, spacing):
 var off = (v - ax[2]) / spacing
 return Vector2(-off.dot(ax[0]), off.dot(ax[2].cross(-ax[0])))
## The summits of Land's End: ahead, aside, half length, half breadth, height.
const CAPE = [[-0.08, 0.02, 0.2, 0.17, 0.09], [0.08, -0.01, 0.17, 0.15, 0.17], [0.24, 0.02, 0.15, 0.13, 0.205], [0.38, -0.01, 0.13, 0.105, 0.16], [0.5, 0.012, 0.11, 0.08, 0.11],
 [0.84, 0.0, 0.11, 0.07, 0.115], [0.95, 0.006, 0.1, 0.058, 0.135], [1.05, 0.004, 0.075, 0.046, 0.1]]
const KOMODO = [Vector2(-0.10, 0.52), Vector2(-0.02, 0.45), Vector2(0.06, 0.50), Vector2(0.12, 0.40), Vector2(0.10, 0.30), Vector2(0.20, 0.27), Vector2(0.27, 0.18), Vector2(0.17, 0.10), Vector2(0.13, 0.02), Vector2(0.24, -0.02), Vector2(0.28, -0.12), Vector2(0.19, -0.18), Vector2(0.22, -0.30), Vector2(0.13, -0.36), Vector2(0.10, -0.27), Vector2(0.03, -0.30), Vector2(0.04, -0.46), Vector2(-0.06, -0.50), Vector2(-0.10, -0.38), Vector2(-0.17, -0.36), Vector2(-0.16, -0.24), Vector2(-0.25, -0.20), Vector2(-0.22, -0.06), Vector2(-0.30, 0.02), Vector2(-0.24, 0.12), Vector2(-0.27, 0.24), Vector2(-0.17, 0.28), Vector2(-0.18, 0.40)]
## Palawan along its length and across it, the western shore first.
const PALAWAN = [Vector2(-0.95, -0.02), Vector2(-0.85, -0.09), Vector2(-0.7, -0.12), Vector2(-0.55, -0.11), Vector2(-0.42, -0.13), Vector2(-0.3, -0.1), Vector2(-0.2, -0.12), Vector2(-0.1, -0.095), Vector2(-0.02, -0.04), Vector2(0.05, -0.11), Vector2(0.17, -0.12), Vector2(0.27, -0.09), Vector2(0.36, -0.11), Vector2(0.45, -0.05), Vector2(0.52, 0.0), Vector2(0.56, -0.08), Vector2(0.66, -0.12), Vector2(0.76, -0.11), Vector2(0.87, -0.14), Vector2(0.95, -0.09), Vector2(0.9, -0.03), Vector2(0.8, -0.01), Vector2(0.74, 0.05), Vector2(0.63, 0.065), Vector2(0.56, 0.11), Vector2(0.46, 0.1), Vector2(0.36, 0.13), Vector2(0.24, 0.1), Vector2(0.14, 0.11), Vector2(0.04, 0.03), Vector2(-0.06, 0.075), Vector2(-0.18, 0.11), Vector2(-0.3, 0.14), Vector2(-0.45, 0.12), Vector2(-0.6, 0.15), Vector2(-0.75, 0.14), Vector2(-0.88, 0.1), Vector2(-0.96, 0.04)]
## Where the underground river comes out.
const CAVE = Vector2(0.17, -0.085)
## How far a point lies outside a coast, less than nothing within it.
static func inside(p, shape):
 var best = 9.0
 var in_ = false
 for i in shape.size():
  var a = shape[i]
  var b = shape[i - 1]
  best = minf(best, p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p, a, b)))
  if (a.y > p.y) != (b.y > p.y) and p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x: in_ = not in_
 return -sqrt(best) if in_ else sqrt(best)
## The domes about the mouth of Guanabara: Sugarloaf, Urca, Corcovado, Dois Irmãos and Pedra da Gávea on one hand,
## the hills of Niterói on the other, and the Serra dos Órgãos behind. Ahead, aside, breadth, height, stretch.
const RIO = [[0.95, -0.2, 0.1, 0.225, 1.0], [0.82, -0.27, 0.095, 0.1, 0.8], [0.7, -0.47, 0.19, 0.25, 0.9], [0.98, -0.5, 0.13, 0.15, 1.0], [0.92, 0.25, 0.11, 0.12, 0.85], [0.76, 0.43, 0.15, 0.15, 1.0],
 [-0.3, -0.3, 0.17, 0.2, 0.9], [-0.35, -0.08, 0.13, 0.25, 1.0], [-0.33, 0.1, 0.12, 0.21, 0.9], [-0.27, 0.3, 0.18, 0.17, 0.85]]

## The line the Paine massif stands on, then its towers (along, across, half width, height, turn) and its horns (the
## last number says which way they lean).
const PAINE = -0.03
const TOWERS = [[-0.13, 0.02, 0.13, 0.55, 0.3], [0.05, -0.04, 0.155, 0.66, 0.9], [0.23, 0.02, 0.125, 0.5, 1.4]]
const HORNS = [[0.46, 0.03, 0.2, 0.55, 1.0], [0.67, 0.0, 0.215, 0.63, 1.0]]
static func yosemite_bend(f): return 0.05 * sin(f * 4.4 + 0.4)
static func yosemite_half(f): return 0.125 + 0.018 * sin(f * 11.0 + 1.0) + 0.1 * smoothstep(0.9, 1.5, f)
static func fjord_bend(f): return 0.07 * sin(f * 5.2 + 0.4) * (1.0 - smoothstep(0.8, 1.2, f))
static func fjord_half(f): return 0.085 + 0.012 * sin(f * 13.0) + 0.09 * smoothstep(0.75, 1.3, f) - 0.035 * smoothstep(0.3, -0.25, f)
## The islands of the Galápagos in degrees east and north of their middle: breadth, height, turn and how slender.
## The first five are the volcanoes of Isabela, joined by necks of lava.
const DEGREE = 0.55
## Thor's great face runs from its foot to its brink, as shares of a tile behind the line of the pass.
const FOOT = -0.17
const BRINK = 0.1
static func thor_bend(w, f, v): return 0.1 * sin(f * 3.4 + 0.5) - 0.12 * f + 0.08 * w.detail.get_noise_3dv(v * 2.4)
static func prow(w, ax, v, bend, n1):
 var off = (v - ax[2]) / w.spacing
 var f = off.dot(ax[0])
 var past = -(off.dot(ax[1]) - bend) - 0.2 + 0.03 * n1 + 0.012 * w.ridges.get_noise_3dv(v * 17.0)
 var beside = f - 0.03 - 0.16 * maxf(0.0, past)
 return Vector2(past + 0.012 * sin(beside * 44.0 + 4.0 * n1), beside)

## No height can hang over another, so the ground of the great face is moved sideways once it is cut: scree at the foot,
## a wall scooped inward above it, and the summit leaning out over the valley. The way each point moves, and how much.
static func overhang(w, id, v):
 var ax = w.facet(id, 50)
 var off = (v - ax[2]) / w.spacing
 if off.length() > 0.95: return Vector3.ZERO
 var f = off.dot(ax[0])
 var at = prow(w, ax, v, thor_bend(w, f, v), w.detail.get_noise_3dv(v * 6.0))
 var p = at.x
 if p < FOOT or p > 0.46: return Vector3.ZERO
 var much = exp(-pow(absf(at.y) / 0.42, 3.0)) * (1.0 - smoothstep(0.1, 0.27, whole_gap(w, w.tiles[id].wonder_center, v)))
 var q = clampf((p - FOOT) / (BRINK - FOOT) * 2.0 - 1.0, 0.0, 1.0)
 var stand = (FOOT + BRINK) * 0.5
 var to = stand + 0.034 * sin(PI * pow(q, 0.8)) - 0.024 * smoothstep(0.55, 1.0, q)
 var move = 0.0 if p < stand else (to - p if p < BRINK else (stand - 0.024 - BRINK) * (1.0 - smoothstep(BRINK, 0.46, p)))
 return -ax[1] * move * much * w.spacing

## The lesser springs beside Grand Prismatic: east, south, size.
const SPRINGS = [[0.33, -0.2, 0.5], [-0.25, 0.33, 0.4]]
const ISLES_OF_TORTOISES = [[-0.86, 0.66, 0.27, 0.1, 0.5, 1.15], [-0.77, 0.33, 0.25, 0.09, 0.0, 1.0], [-0.58, 0.0, 0.27, 0.11, 0.0, 1.0], [-0.55, -0.42, 0.4, 0.13, 0.15, 1.3], [-0.97, -0.56, 0.27, 0.13, -0.3, 1.2],
 [-1.22, 0.14, 0.27, 0.14, 0.0, 1.0], [0.0, 0.36, 0.31, 0.1, 0.25, 1.4], [0.3, -0.12, 0.35, 0.1, 0.0, 1.2], [0.71, -0.4, 0.24, 0.075, 0.6, 1.5], [0.22, -0.98, 0.24, 0.07, 0.0, 1.1], [0.28, 0.98, 0.22, 0.06, 0.4, 1.2]]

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

## Level of a lake that a wonder holds high above the sea, as it is drawn.
## The Okavango's fan at a point: how much open water, and how far inside the fan.
static func delta(w, id, v):
 var ax = w.facet(id, 51)
 var off = (v - ax[2]) / w.spacing
 var f = off.dot(ax[0]) + 0.03
 var s = off.dot(ax[1])
 var r = sqrt(f * f + s * s)
 var a = atan2(s, f)
 var n1 = w.detail.get_noise_3dv(v * 5.0)
 var n2 = w.detail.get_noise_3dv(v * 13.0)
 var inside_ = 1.0 - smoothstep(0.9, 1.1, whole_gap(w, id, v) + 0.45)
 if inside_ <= 0.0: return Vector2.ZERO
 a += (0.24 * n1 + 0.06 * n2) * smoothstep(0.05, 0.4, r)
 var near = INF
 for j in 9:
  var leaf = (j - 4) * 0.27
  var limb = signf(j - 4) * float(absi(j - 4) > 1) * 0.72
  var way = lerpf(limb * smoothstep(0.05, 0.75, r), leaf, smoothstep(0.55 + 0.08 * (j % 3), 1.15, r))
  near = minf(near, absf(a - way) * r - 0.05 * (1.0 - 0.5 * smoothstep(0.2, 1.5, r)))
 # The head of the fan is the river itself, as wide as it comes in.
 var up = w.feeder(id)
 if up >= 0:
  # It follows the bed of the river, and from the end of that runs on to the middle of the fan.
  for n in 10:
   var at = w.river_at(up, 0.55 + 0.05 * n)[0]
   near = minf(near, v.distance_to(at) / w.spacing - 0.055 - 0.005 * n)
  var tip = w.river_at(up, 1.0)[0]
  var on = ax[2] - tip
  var u = clampf((v - tip).dot(on) / maxf(1e-9, on.length_squared()), 0.0, 1.0)
  near = minf(near, v.distance_to(tip + on * u) / w.spacing - 0.105)
 var water = 1.0 - smoothstep(-0.004, 0.014, near)
 # Lagoons where a channel has been left behind.
 water = maxf(water, smoothstep(0.4, 0.46, w.detail.get_noise_3dv(v * 8.0 + Vector3(4, 7, 1))))
 return Vector2(water * inside_ * (1.0 - smoothstep(1.35, 1.65, r)), inside_)

static func tarn(w, id, k):
 var key = [id, "tarn"]
 if not w._facets.has(key):
  var P = w.get_script()
  if k == 41:
   # As deep as the crater allows.
   var c = w.tiles[id].p
   var east = Vector3.UP.cross(c).normalized()
   w._facets[key] = w.landscape((c + (east * HALLA.x + c.cross(east) * HALLA.y) * w.spacing).normalized(), id)[0] / w.lay + 0.012
  elif k == 56: w._facets[key] = -0.27
  elif k == 55: w._facets[key] = P.lift(w.tiles[id].base) - 0.012
  elif k == 53: w._facets[key] = P.lift(0.075) - 0.085
  else: w._facets[key] = P.lift(maxf(0.03, w.tiles[id].base)) + (0.045 if k == 33 else 0.02)
 return w._facets[key]

## How far to each side the face of each great falls reaches.
const FACE = {1: 0.4}
const PARTS = {1: ISLES, 24: [], 25: []}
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
