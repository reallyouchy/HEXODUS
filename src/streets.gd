extends RefCounted
## The streets of one town and the lots along them. Roads that come in from the country run on to the green, quays follow the
## river and the shore, and side streets branch off block by block until they meet another street. Every house then stands
## in a row with its door to a street, the lots nearest the heart and along the roads and the water filling first.
##
## It is worked out from the place alone, the same way every time, so a town keeps its streets as it grows. Places are flat
## points round the first tile of the town, in tile widths.

const CELL = 0.1
const STEP = 0.034
## Width of one house on its street, and how far apart side streets leave a longer one.
const SLOT = 0.048
const BLOCK = 0.142
## Half the width of a road from the country, a main street or quay, and a side street.
const WIDE = [0.014, 0.0135, 0.011]
const PLAZA = 0.098

var s
var g
var at = -1
var free: Callable
var cells = {}
## [points, rank, length used by houses, lots on the left, lots on the right]
var streets = []
## [score, front, way out of the street, slots wide, number, street, distance along it]
var lots = []
var middle = Vector2.ZERO
var wild = 0.0

func _init(scape, home, free_):
 s = scape
 g = scape.g
 at = home
 free = free_

func flat(v: Vector3) -> Vector2: return s.grading.local(v, at)
func round_(p: Vector2) -> Vector3: return s.grading.point(at, p.x, p.y)

func rest():
 if s.slicing and Time.get_ticks_usec() > s.until: await s.rest()

## Whether a street may run here.
func open(p: Vector2) -> bool:
 var v = round_(p)
 return free.call(v, g.w.locate(v, at))

func add(points, rank, left = true, right = true):
 if points.size() < 2: return -1
 var id = streets.size()
 streets.append([PackedVector2Array(points), rank, 0.0, left, right])
 for k in points.size() - 1:
  var n = maxi(1, int(ceil(points[k].distance_to(points[k + 1]) / 0.05)))
  for m in n:
   var a: Vector2 = points[k].lerp(points[k + 1], float(m) / n)
   var b: Vector2 = points[k].lerp(points[k + 1], float(m + 1) / n)
   var cell = Vector2i(((a + b) * 0.5 / CELL).floor())
   if not cells.has(cell): cells[cell] = []
   cells[cell].append([a, b, id])
 return id

## The nearest street to a place within a block: [how far, which, its direction, the point on it].
func nearest(p: Vector2, skip = -1) -> Array:
 var best = [INF, -1, Vector2.ZERO, Vector2.ZERO]
 var cell = Vector2i((p / CELL).floor())
 for x in [-1, 0, 1]: for y in [-1, 0, 1]:
  for q in cells.get(cell + Vector2i(x, y), []):
   if q[2] == skip: continue
   var c = Geometry2D.get_closest_point_to_segment(p, q[0], q[1])
   var d = c.distance_to(p)
   if d < best[0]: best = [d, q[2], (q[1] - q[0]).normalized(), c]
 return best

## Lay the net. `far` is how far from the middle it reaches, `turn` the way the first grid lies, `wild_` how much streets wander.
func lay(cores, far, turn, wild_, grown):
 wild = wild_
 middle = flat(s.green(at))
 var hubs = cores.map(func(i): return flat(g.w.tiles[i].p) if i != at else middle)
 var inside = func(p): return hubs.any(func(q): return p.distance_to(q) < far)
 # The square, with houses all round it.
 var ring = []
 for k in 17: ring.append(middle + Vector2.from_angle(turn + TAU * k / 16.0) * PLAZA)
 add(ring, 1, true, false)
 var mains = []
 var angles = []
 for core in cores:
  var here = s.ways.course.get(core, {})
  for j in here:
   if j < 0: continue
   var line = []
   for p in here[j][0]: line.append(flat(s.grading.point(core, p.x, p.y)))
   # On past the border, as far as the town may reach.
   if j not in cores and s.ways.course.get(j, {}).has(core):
    var on = s.ways.course[j][core][0]
    for k in range(on.size() - 1, -1, -1): line.append(flat(s.grading.point(j, on[k].x, on[k].y)))
   var n = 0
   while n < line.size() and inside.call(line[n]): n += 1
   line = line.slice(0, n)
   if line.size() < 3: continue
   var id = add(line, 0)
   mains.append(id)
   if core == at:
    for p in line: if p.distance_to(middle) > 0.2:
     angles.append((p - middle).angle())
     break
 await rest()
 # Quays along running water, and a street behind the shore.
 if grown > 0:
  for line in quays(cores, inside): mains.append(add(line, 1))
  await rest()
  for line in shores(inside): mains.append(add(line, 1))
  await rest()
 # Where no road leaves the square on one side, a main street of the town's own does.
 while angles.size() < 3 + int(grown > 2):
  angles.sort()
  var best = 0.0
  var way = turn
  for k in angles.size():
   var gap = fposmod(angles[(k + 1) % angles.size()] - angles[k], TAU) if angles.size() > 1 else TAU
   if gap > best:
    best = gap
    way = angles[k] + gap * 0.5
  if angles.size() > 0 and best < 1.7: break
  angles.append(way)
  var line = grow(middle + Vector2.from_angle(way) * PLAZA, Vector2.from_angle(way), 0, far * 1.2, inside, 0.4)
  if line.size() > 3: mains.append(add(line, 1))
 # Side streets, those nearest the square first.
 var seeds = []
 sow(seeds, 0)
 for id in mains: sow(seeds, id)
 var laid = 0
 while seeds and laid < 130:
  await rest()
  var pick = 0
  for k in range(1, seeds.size()): if seeds[k][0] < seeds[pick][0]: pick = k
  var e = seeds[pick]
  seeds[pick] = seeds[-1]
  seeds.pop_back()
  var line = grow(e[1], e[2], e[3], 0.62, inside, 1.0)
  if line.size() < 3: continue
  var run = 0.0
  for k in line.size() - 1: run += line[k].distance_to(line[k + 1])
  if run < 0.08: continue
  sow(seeds, add(line, 2))
  laid += 1

## Places along a street where side streets leave it.
func sow(seeds, id):
 var line: PackedVector2Array = streets[id][0]
 var gone = 0.0
 var due = BLOCK * (0.55 + 0.5 * s.rand(at + id * 7, 11)) if id > 0 else 0.0
 var n = 0
 for k in line.size() - 1:
  var run = line[k].distance_to(line[k + 1])
  if run < 1e-5: continue
  while gone + run >= due:
   var p = line[k].lerp(line[k + 1], (due - gone) / run)
   var out = (line[k + 1] - line[k]).normalized().orthogonal()
   for e in ([1.0, -1.0] if id > 0 else [1.0 if out.dot(p - middle) > 0.0 else -1.0]):
    var tilt = (s.rand(at + id * 31 + n, 13 + int(e)) - 0.5) * wild * 0.9
    seeds.append([p.distance_to(middle), p, (out * e).rotated(tilt), id])
   n += 1
   due += (BLOCK if id > 0 else PLAZA * TAU / 5.0) * (0.86 + 0.3 * s.rand(at + id * 5 + n, 17))
  gone += run

## One street from a place in a direction, until it meets another, leaves the town or finds bad ground.
func grow(from: Vector2, dir: Vector2, parent, most, inside, sway) -> Array:
 var out = [from]
 var p = from
 var gone = 0.0
 var first = nearest(from + dir * 0.06, parent)
 if first[0] < 0.045: return []
 var k = 0
 while gone < most:
  k += 1
  if wild > 0.05: dir = dir.rotated((s.rand(at + k * 17 + int(from.x * 700.0), 19 + int(from.y * 700.0)) - 0.5) * wild * 0.55 * sway)
  var q = p + dir * STEP
  if not inside.call(q) or not open(q): break
  gone += STEP
  var hit = nearest(q, parent if gone < 0.12 else -1)
  if hit[0] < 0.036 and gone > 0.03:
   # It ends in the street it meets.
   out.append(hit[3])
   return out
  # Never close beside another street: a block has room for two rows of houses back to back.
  if gone > 0.05:
   var beside = false
   for e in [1.0, -1.0]:
    var near = nearest(q + dir.orthogonal() * e * 0.055, parent if gone < 0.12 else -1)
    if near[0] < 0.045 and absf(near[2].dot(dir)) > 0.72: beside = true
   if beside: break
  out.append(q)
  p = q
 return out

## Lines a little back from both banks of every stream in and about the town.
func quays(cores, inside) -> Array:
 var out = []
 var near = {}
 for core in cores:
  near[core] = true
  for j in g.w.tiles[core].adj: if not g.w.tiles[j].water: near[j] = true
 for core in near:
  var t = g.w.tiles[core]
  if t.river < 0: continue
  var q = g.w.tiles[t.river]
  var mids = []
  for k in 21:
   var f = k / 20.0
   mids.append([flat(g.w.river_at(core, f)[0]), s.Geology.channel_width(t, q, f)])
  for e in [1.0, -1.0]:
   var line = []
   for k in mids.size():
    var a: Vector2 = mids[maxi(0, k - 1)][0]
    var b: Vector2 = mids[mini(mids.size() - 1, k + 1)][0]
    var p: Vector2 = mids[k][0] + (b - a).normalized().orthogonal() * e * (mids[k][1] + 0.034)
    if inside.call(p) and open(p) and nearest(p)[0] > 0.05 and (line.is_empty() or line[-1].distance_to(p) > 0.02): line.append(p)
    elif not (inside.call(p) and open(p) and nearest(p)[0] > 0.05):
     if line.size() > 3: out.append(line)
     line = []
   if line.size() > 3: out.append(line)
 return out

func shores(inside) -> Array:
 var out = []
 var line = []
 if not g.w.tiles[at].adj.any(func(j): return g.w.tiles[j].water): return out
 for k in 73:
  var way = Vector2.from_angle(TAU * k / 72.0)
  var found = null
  for m in range(5, 24):
   var p = way * m * 0.03
   var v = round_(p)
   var id = g.w.locate(v, at)
   if g.w.tiles[id].water or s.level(v, id) < 0.012:
    found = p - way * 0.06
    break
  var good = found != null and inside.call(found) and open(found) and nearest(found)[0] > 0.05 and (line.is_empty() or line[-1].distance_to(found) < 0.09)
  if good: line.append(found)
  else:
   if line.size() > 3: out.append(line)
   line = []
 if line.size() > 3: out.append(line)
 return out

## Lots on both sides of every street, best first. They come in pairs, for a wide house or two narrow ones.
func parcel():
 for id in streets.size():
  var line: PackedVector2Array = streets[id][0]
  var rank = streets[id][1]
  var total = 0.0
  for k in line.size() - 1: total += line[k].distance_to(line[k + 1])
  var bonus = [0.12, 0.07, 0.0][rank]
  for side in 2:
   if not streets[id][3 + side]: continue
   var e = 1.0 if side == 0 else -1.0
   var k = 0
   var gone = 0.0
   var pairs = int(total / (SLOT * 2.0))
   for n in pairs:
    var along = (n + 0.5) * SLOT * 2.0 + 0.5 * (total - pairs * SLOT * 2.0)
    while k < line.size() - 2 and gone + line[k].distance_to(line[k + 1]) < along:
     gone += line[k].distance_to(line[k + 1])
     k += 1
    var run = maxf(1e-5, line[k].distance_to(line[k + 1]))
    var dir = (line[k + 1] - line[k]) / run
    var p = line[k].lerp(line[k + 1], clampf((along - gone) / run, 0.0, 1.0))
    var out = dir.orthogonal() * e
    var no = absi(id * 211 + n * 17 + side * 7 + at) % 9973
    var d = p.distance_to(middle)
    var score = d + 0.05 * s.rand(no, 31) + 0.045 * sin((p - middle).angle() * 3.0 + at) - bonus * clampf(d * 4.0, 0.0, 1.0)
    lots.append([score, p, out, dir, no, id, along])
 lots.sort()
