extends RefCounted
## Where roads run. A road leaves the middle of its tile, finds the gentlest way between the buildings and over the
## stream, and meets the road of the next tile at one point of the shared border that both sides work out alike.
## Its height is smoothed along its length, the ground is cut or filled to it, and a bridge carries it over water.

const STEP = 0.062
const CELLS = 10
## Steepest a road runs before it starts to wind.
const EASY = 0.2
## Steeper than this the ground is cut and filled for it.
const STEEP = 0.3

var s
var g
var gates = {}
var hubs = {}
## tile -> {neighbour: [points in tile widths, heights, [from, to] of every bridge]}
var course = {}
## tile -> [[a, b, height, half width]] : decks that carry people over a stream.
var decks = {}

func _init(scape):
 s = scape
 g = scape.g

func clear():
 gates.clear()
 hubs.clear()
 course.clear()
 decks.clear()

func forget(id):
 hubs.erase(id)
 course.erase(id)
 decks.erase(id)
 for j in g.w.tiles[id].adj:
  gates.erase(Vector2i(mini(id, j), maxi(id, j)))
  course.erase(j)

## The point on the border where the road crosses.
func gate(i, j) -> Vector3:
 var a = mini(i, j)
 var b = maxi(i, j)
 var key = Vector2i(a, b)
 if gates.has(key): return gates[key]
 var w = g.w
 var A = w.tiles[a]
 var B = w.tiles[b]
 var ends = []
 for c in A.corners: for d in B.corners: if c.distance_squared_to(d) < 1e-8 and ends.size() < 2: ends.append(c)
 var out: Vector3 = (A.p + B.p).normalized()
 if ends.size() == 2:
  var over: Vector3 = (B.p - A.p).normalized() * 0.07 * w.spacing
  var best = INF
  var wet = s.stream(a) + s.stream(b)
  for k in 9:
   var f = 0.22 + 0.07 * k
   var v: Vector3 = ends[0].lerp(ends[1], f).normalized()
   var h: float = w.landscape(v, a)[0]
   if h < 0.012 * w.lay: continue
   var score = absf(f - 0.5) * 0.5 + 1.6 * (absf(w.landscape((v - over).normalized(), a)[0] - h) + absf(w.landscape((v + over).normalized(), b)[0] - h)) / (0.07 * s.width())
   for p in wet: if v.distance_to(p[0]) / w.spacing < p[1] + 0.035:
    score += 2.0
    break
   if score < best:
    best = score
    out = v
 gates[key] = out
 return out

## The middle of a tile as its roads see it: the green of a town, or the nearest open, level, dry ground.
func hub(id, blocks) -> Vector2:
 if hubs.has(id): return hubs[id]
 var G = s.grading
 var best = INF
 var out = Vector2.ZERO
 if s.towns.has(id) and s.is_core(id): out = G.local(s.green(id), id)
 else:
  for k in 17:
   var q = Vector2.ZERO if k == 0 else Vector2.from_angle(k * TAU / 8.0) * (0.09 if k < 9 else 0.18)
   var h = G.rest(q.x, q.y, id)
   var score = q.length() + 0.7 * (absf(G.rest(q.x + 0.04, q.y, id) - h) + absf(G.rest(q.x, q.y + 0.04, id) - h)) / (0.04 * s.width())
   if not s.dry(G.point(id, q.x, q.y), id, 0.035): score += 3.0
   if inside(q, blocks, 0.02): score += 2.0
   if score < best:
    best = score
    out = q
 hubs[id] = out
 return out

func inside(q, blocks, room) -> bool:
 for b in blocks:
  var d = q - Vector2(b[0], b[1])
  if absf(d.x * b[2] + d.y * b[3]) < b[4] + room and absf(d.y * b[2] - d.x * b[3]) < b[5] + room: return true
 return false

## All the roads of a tile. Blocks are the plots already standing on it. One road runs through; every other one takes
## the easiest way to a road that is already there and joins it, so no two ever run side by side.
func lay(id, mates, blocks, lone = false):
 if course.has(id): return course[id]
 var out = {}
 course[id] = out
 decks[id] = []
 var G = s.grading
 var ends = {}
 for j in mates: ends[j] = G.local(gate(id, j), id)
 var in_ = func(j): return ends[j] - G.local(g.w.tiles[j].p, id).normalized() * 0.055
 var left = mates.duplicate()
 var net = []
 if (s.towns.has(id) and s.is_core(id)) or mates.size() == 1:
  net = [[hub(id, blocks), NAN]]
 else:
  # The two most nearly opposite each other make the through road.
  var pair = [mates[0], mates[1]]
  var most = -1.0
  for a in mates: for b in mates:
   if ends[a].distance_to(ends[b]) > most + 1e-5:
    most = ends[a].distance_to(ends[b])
    pair = [a, b]
  var way = route(id, in_.call(pair[0]), [[in_.call(pair[1]), 0.0]], blocks)[0]
  way.push_front(ends[pair[0]])
  way.append(ends[pair[1]])
  for n in 2: way = rounded(way)
  var c = profile(id, way)
  halve(out, c, pair)
  for j in pair: left.erase(j)
  for k in c[0].size(): net.append([c[0][k], c[1][k]])
 # The nearest come first, so that the longer ways can lean on them.
 left.sort_custom(func(a, b): return far(ends[a], net) < far(ends[b], net))
 for j in left:
  var spots = joints(id, net, out)
  var found = route(id, in_.call(j), spots, blocks)
  var way = found[0]
  way.push_front(ends[j])
  for n in 2: way = rounded(way)
  # It turns in as soon as it comes alongside.
  var at = found[1]
  for k in range(1, way.size() - 1):
   var close = -1
   for m in spots.size(): if is_finite(spots[m][1]) and way[k].distance_to(spots[m][0]) < (0.045 if net.size() > 1 else 0.02) and (close < 0 or way[k].distance_to(spots[m][0]) < way[k].distance_to(spots[close][0])): close = m
   if close < 0: continue
   at = close
   way = way.slice(0, maxi(1, k))
   way.append(spots[close][0])
   break
  way.reverse()
  var c = profile(id, way, net[at][1] if is_finite(net[at][1]) else NAN)
  if lone:
   var k = int(c[0].size() * 0.6)
   c = [c[0].slice(0, k), c[1].slice(0, k), c[2].filter(func(q): return q[1] < k)]
  out[j] = c
  if is_nan(net[0][1]): net[0][1] = c[1][0]
  for k in c[0].size(): net.append([c[0][k], c[1][k]])
 # The last stretch leads to the door of whatever the tile is for.
 var door = threshold(id, blocks)
 if door != null and not lone:
  var spots = joints(id, net, out)
  var near_ = far(door, net)
  if near_ > 0.05:
   var found = route(id, door, spots, blocks)
   var way = found[0]
   for n in 2: way = rounded(way)
   way.reverse()
   var at = net[found[1]]
   if is_finite(spots[found[1]][1]): out[-1] = profile(id, way, at[1] if is_finite(at[1]) else NAN)
 return out

## The ground before the entrance of the largest building, or before the front of a wonder.
func threshold(id, blocks):
 var G = s.grading
 var e = g.w.carve.get(id)
 var at = null
 if g.w.tiles[id].get("wonder", "") and e and e.d.has("c"):
  var mid: Vector2 = G.local(e.at, id)
  var b: Basis = g.pose(g.w.tiles[id].p)
  var f: Vector3 = g.pose(e.at) * Basis(Vector3.UP, e.yaw) * Vector3.BACK
  at = mid + Vector2(f.dot(b.x), f.dot(b.z)).normalized() * (e.k * (e.d.z[3][0][1] if e.d.has("z") else e.d.c[1]) + 0.03)
 else:
  var most = 0.0
  for q in blocks:
   if q[4] * q[5] <= most: continue
   most = q[4] * q[5]
   at = Vector2(q[0], q[1]) + Vector2(-q[3], q[2]) * (q[5] + 0.03)
 if at == null or s.depth(G.point(id, at.x, at.y), id) < 0.08 or not s.dry(G.point(id, at.x, at.y), id, 0.02): return null
 return at

func far(p, net) -> float:
 var d = INF
 for q in net: d = minf(d, q[0].distance_to(p))
 return d

## Where a new road may join: anywhere but on a bridge or right at the border.
func joints(id, net, out):
 return net.map(func(q):
  if q[0].length() > 0.36 and s.depth(s.grading.point(id, q[0].x, q[0].y), id) < 0.12: return [q[0], INF]
  for j in out: for b in out[j][2]: for k in range(b[0], b[1] + 1): if out[j][0][k].distance_to(q[0]) < 0.03: return [q[0], INF]
  return [q[0], 0.0])

## One road through a tile, told as two halves that start from the same point in its middle.
func halve(out, c, pair):
 var n = c[0].size() - 1
 var m = n / 2
 # Never part a bridge in two.
 for b in c[2]: if m > b[0] and m < b[1]: m = b[1] if b[1] < n - 1 else b[0]
 var a = [PackedVector2Array(), PackedFloat32Array(), []]
 for k in range(m, -1, -1):
  a[0].append(c[0][k])
  a[1].append(c[1][k])
 var z = [c[0].slice(m), c[1].slice(m), []]
 for b in c[2]:
  if b[1] <= m: a[2].append([m - b[1], m - b[0], b[2]])
  else: z[2].append([b[0] - m, b[1] - m, b[2]])
 out[pair[0]] = a
 out[pair[1]] = z

## The easiest way from a point to any of a list of places [point, extra cost]. Answers with the way and the place reached.
func route(id, a: Vector2, goals, blocks) -> Array:
 var G = s.grading
 var W: float = s.width()
 var pick = 0
 for k in goals.size(): if goals[k][0].distance_to(a) + goals[k][1] < goals[pick][0].distance_to(a) + goals[pick][1]: pick = k
 var b: Vector2 = goals[pick][0]
 # On easy, open ground a road simply goes there.
 var rough = false
 var last: float = G.rest(a.x, a.y, id)
 var n = maxi(3, int(a.distance_to(b) / 0.05))
 var wet = s.stream(id)
 for k in range(1, n + 1):
  var q = a.lerp(b, float(k) / n)
  var h: float = G.rest(q.x, q.y, id)
  if absf(h - last) / W / maxf(1e-4, a.distance_to(b) / n) > EASY or inside(q, blocks, 0.026): rough = true
  last = h
 if not rough:
  for p in wet:
   var q = G.local(p[0], id)
   if Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q) < p[1] + 0.015: rough = true
 if not rough:
  var side = (b - a).orthogonal() * 0.06 * sin(id * 2.7)
  return [[a, a.lerp(b, 0.33) + side, a.lerp(b, 0.67) + side, b], pick]
 var ends = {}
 for k in goals.size():
  var cell = Vector2i((goals[k][0] / STEP).round())
  if is_finite(goals[k][1]) and (not ends.has(cell) or goals[k][0].distance_to(Vector2(cell) * STEP) < goals[ends[cell]][0].distance_to(Vector2(cell) * STEP)): ends[cell] = k
 var span = CELLS * 2 + 1
 var water = {}
 for p in wet:
  var q = G.local(p[0], id)
  var r = int(ceil((p[1] + 0.02) / STEP))
  var c = Vector2i((q / STEP).round())
  for x in range(-r, r + 1): for y in range(-r, r + 1):
   var cell = c + Vector2i(x, y)
   if Vector2(cell * STEP).distance_to(q) < p[1] + 0.03: water[cell] = true
 var start = Vector2i((a / STEP).round())
 var goal = null
 var cost = {start: 0.0}
 var prev = {}
 var open = [[0.0, start]]
 var shut = {}
 var moves = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(-2, 1), Vector2i(-1, 2), Vector2i(2, -1), Vector2i(1, -2), Vector2i(-2, -1), Vector2i(-1, -2)]
 while open:
  var at = 0
  for k in range(1, open.size()): if open[k][0] < open[at][0]: at = k
  var here: Vector2i = open[at][1]
  open.remove_at(at)
  if shut.has(here): continue
  shut[here] = true
  if ends.has(here):
   goal = here
   break
  var q = Vector2(here) * STEP
  var h: float = G.rest(q.x, q.y, id)
  for m in moves:
   var next: Vector2i = here + m
   if shut.has(next) or maxi(absi(next.x), absi(next.y)) > CELLS: continue
   var u = Vector2(next) * STEP
   if not ends.has(next) and s.depth(G.point(id, u.x, u.y), id) < 0.09: continue
   var run: float = u.distance_to(q)
   var there: float = G.rest(u.x, u.y, id)
   if there < 0.008: continue
   var grade: float = absf(there - h) / W / run
   var c: float = cost[here] + run * (1.0 + 55.0 * grade * grade)
   if water.has(next): c += 0.13 + (0.1 if water.has(here) else 0.0)
   if inside(u, blocks, 0.03) and not ends.has(next): c += 0.6
   if c < cost.get(next, INF):
    cost[next] = c
    prev[next] = here
    open.append([c, next])
 if goal == null: return [[a, b], pick]
 pick = ends[goal]
 b = goals[pick][0]
 if goal == start: return [[a, b], pick]
 var out = [b]
 var step_ = prev[goal]
 while step_ != start:
  out.push_front(Vector2(step_) * STEP)
  step_ = prev[step_]
 out.push_front(a)
 return [out, pick]

func rounded(pts) -> Array:
 # No road doubles back on itself.
 var k_ = 1
 while k_ < pts.size() - 1:
  if pts[k_].distance_to(pts[k_ - 1]) < 1e-4 or (pts[k_] - pts[k_ - 1]).normalized().dot((pts[k_ + 1] - pts[k_]).normalized()) < -0.1:
   pts.remove_at(k_)
   k_ = maxi(1, k_ - 1)
  else: k_ += 1
 var out = [pts[0]]
 for k in pts.size() - 1:
  if k > 0: out.append(pts[k].lerp(pts[k + 1], 0.25))
  if k < pts.size() - 2: out.append(pts[k].lerp(pts[k + 1], 0.75))
 out.append(pts[-1])
 return out

## Even steps along the way, with the height of the road at each and the stretches carried by a bridge.
func profile(id, pts, start = NAN):
 var G = s.grading
 var W: float = s.width()
 var total = 0.0
 for k in pts.size() - 1: total += pts[k].distance_to(pts[k + 1])
 var n = maxi(4, int(ceil(total / 0.026)))
 var way = PackedVector2Array()
 var seg = 0
 var gone = 0.0
 for k in n + 1:
  var want = total * k / n
  while seg < pts.size() - 2 and gone + pts[seg].distance_to(pts[seg + 1]) < want:
   gone += pts[seg].distance_to(pts[seg + 1])
   seg += 1
  way.append(pts[seg].lerp(pts[seg + 1], clampf((want - gone) / maxf(1e-6, pts[seg].distance_to(pts[seg + 1])), 0.0, 1.0)))
 # A bridge is straight, so the road runs straight at it and over it.
 var wetted = s.stream(id).map(func(p): return [G.local(p[0], id), p[1]])
 var k_ = 1
 while k_ < n:
  if not wetted.any(func(p): return way[k_].distance_to(p[0]) < p[1] + 0.016):
   k_ += 1
   continue
  var from = maxi(0, k_ - 1)
  while k_ < n and wetted.any(func(p): return way[k_].distance_to(p[0]) < p[1] + 0.016): k_ += 1
  for m in range(from + 1, k_): way[m] = way[from].lerp(way[k_], float(m - from) / (k_ - from))
  k_ += 1
 var raw = PackedFloat32Array()
 var wet = PackedByteArray()
 var stream = s.stream(id).map(func(p): return [G.local(p[0], id), p[1]])
 for k in n + 1:
  raw.append(maxf(G.rest(way[k].x, way[k].y, id), 0.012 * g.w.lay))
  var over = 0
  for p in stream: if way[k].distance_to(p[0]) < p[1] + 0.016: over = 1
  wet.append(over)
 if not is_nan(start): raw[0] = start
 # The two ends are fixed by the neighbours and the middle of the tile.
 var h = raw.duplicate()
 var ease = STEEP * total / n * W
 # The gentlest line that stays as near as it can to the land: halfway between cutting every rise and filling every dip.
 var cut = raw.duplicate()
 var fill = raw.duplicate()
 for m in range(1, n + 1):
  cut[m] = minf(cut[m], cut[m - 1] + ease)
  fill[m] = maxf(fill[m], fill[m - 1] - ease)
 for m in range(n - 1, -1, -1):
  cut[m] = minf(cut[m], cut[m + 1] + ease)
  fill[m] = maxf(fill[m], fill[m + 1] - ease)
 var must = maxf(ease, absf(raw[n] - raw[0]) / n)
 for m in n + 1: h[m] = clampf((cut[m] + fill[m]) * 0.5, maxf(raw[0] - must * m, raw[n] - must * (n - m)), minf(raw[0] + must * m, raw[n] + must * (n - m)))
 for turn in 3:
  var was = h.duplicate()
  for k in range(1, n): h[k] = 0.25 * was[k - 1] + 0.5 * was[k] + 0.25 * was[k + 1]
 var spans = []
 var k = 0
 while k <= n:
  if not wet[k]:
   k += 1
   continue
  var a = k
  while k <= n and wet[k]: k += 1
  var b = k - 1
  var lo = maxi(0, a - 1)
  var hi = mini(n, b + 1)
  if lo == 0 and hi == n: continue
  # The deck clears the water and rests on the higher bank.
  var low = INF
  for m in range(a, b + 1): low = minf(low, raw[m])
  var deck: float = maxf(maxf(raw[lo], raw[hi]) + 0.004 * W, low + 0.03 * W)
  spans.append([lo, hi, deck])
  for m in range(lo, hi + 1): h[m] = deck
  var run = total / n
  for m in range(lo - 1, 0, -1): h[m] = maxf(h[m], deck - 0.32 * run * (lo - m) * W)
  for m in range(hi + 1, n): h[m] = maxf(h[m], deck - 0.32 * run * (m - hi) * W)
 return [way, h, spans]

## Cut and fill along every road of a tile, except where a bridge carries it.
func benches(id):
 var out = []
 var W: float = s.width()
 for j in course.get(id, {}):
  var c = course[id][j]
  var way: PackedVector2Array = c[0]
  for k in way.size() - 1:
   if c[2].any(func(b): return k >= b[0] and k < b[1]): continue
   var mid = (way[k] + way[k + 1]) * 0.5
   var run = way[k].distance_to(way[k + 1])
   if run < 1e-5: continue
   var ax = (way[k + 1] - way[k]) / run
   var off = absf(s.grading.rest(mid.x - ax.y * 0.03, mid.y + ax.x * 0.03, id) - s.grading.rest(mid.x + ax.y * 0.03, mid.y - ax.x * 0.03, id)) / W
   out.append([mid.x, mid.y, ax.x, ax.y, run * 0.5, 0.013, (c[1][k] + c[1][k + 1]) * 0.5, clampf(0.02 + off * 0.8 + absf((c[1][k] + c[1][k + 1]) * 0.5 - s.grading.rest(mid.x, mid.y, id)) / W, 0.022, 0.1), 0.006, "road", 0.0, (c[1][k + 1] - c[1][k]) / run])
 return out

const ERAS = [[4, "Timber bridge"], [8, "Stone bridge"], [10, "Iron bridge"], [99, "Modern bridge"]]
func bridges(id, age, out):
 var W: float = s.width()
 var kind = "Modern bridge"
 for e in ERAS: if age < e[0]:
  kind = e[1]
  break
 decks[id] = []
 var done = []
 for j in course.get(id, {}):
  var c = course[id][j]
  for b in c[2]:
   var p: Vector2 = c[0][b[0]]
   var q: Vector2 = c[0][b[1]]
   var mid = (p + q) * 0.5
   if done.any(func(e): return e.distance_to(mid) < 0.05): continue
   done.append(mid)
   var a = s.grading.point(id, p.x, p.y)
   var z = s.grading.point(id, q.x, q.y)
   var m = (a + z).normalized()
   var fwd = (z - a).slide(m).normalized()
   var long = a.distance_to(z) / g.w.spacing + 0.02
   out.append([kind, Transform3D(Basis(m.cross(fwd), m, fwd).scaled_local(Vector3(1.0, 1.0, long) * W), m * (g.R + b[2])), 0])
   decks[id].append([a, z, b[2] + 0.001 * W, 0.024])

## The way on foot from one tile to the next, or nothing where no road joins them.
func between(i, j) -> PackedVector3Array:
 var out = PackedVector3Array()
 if not course.has(i) or not course.has(j) or not course[i].has(j) or not course[j].has(i): return out
 for p in course[i][j][0]: out.append(s.grading.point(i, p.x, p.y))
 out[-1] = gate(i, j)
 var back = course[j][i][0]
 for k in range(back.size() - 2, -1, -1): out.append(s.grading.point(j, back[k].x, back[k].y))
 return out

## The height people walk at: the ground, or the deck above it.
func walk(v: Vector3, id: int, h: float) -> float:
 for d in decks.get(id, []):
  var f = clampf((v - d[0]).dot(d[1] - d[0]) / d[0].distance_squared_to(d[1]), -0.03, 1.03)
  if v.distance_to(d[0].lerp(d[1], f).normalized()) < d[3] * g.w.spacing: h = maxf(h, d[2])
 return h

func near(v: Vector3, id: int, room: float) -> bool:
 if not course.has(id): return false
 var p = s.grading.local(v, id)
 for j in course[id]:
  for q in course[id][j][0]: if absf(q.x - p.x) < room and absf(q.y - p.y) < room and q.distance_to(p) < room: return true
 return false
