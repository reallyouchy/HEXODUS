extends RefCounted
## Rivers in flood, and what people raise against them. Levees are banks of earth along both sides of a river, and floodwalls
## are the same line in concrete. One order takes in every tile of that river inside the city's land.
const KINDS = ["Levee", "Floodwall"]
## How many tiles of its course a river fills, for each grade of flood.
const RUN = [2, 4, 7]
## The share of a flood's harm that gets past nothing, a levee and a floodwall, for each grade of flood.
const LEAK = [[1.0, 1.0, 1.0], [0.5, 0.75, 1.0], [0.0, 0.5, 0.75]]

static func slot(k): return k.to_lower()
## A dam holds its river by itself, so neither bank nor wall stands on its tile.
static func dammed(t): return t.improvement == "Hydro dam" or t.get("broken", "") == "Hydro dam" or t.get("wonder", "") == "Hoover Dam"
static func rank(t): return 0 if dammed(t) else 2 if t.get("floodwall", false) else int(t.get("levee", false))
static func raise(t, k):
 if dammed(t): return
 t[slot(k)] = true
 if k == "Floodwall": t.erase("levee")

static func named(t): return ["", "Levee", "Floodwall"][rank(t)]

# ---- the course of a river

## The largest stream that runs into a tile, or -1.
static func above(w, i):
 var best = -1
 for a in w.tiles[i].adj:
  if w.tiles[a].river != i or w.tiles[a].water: continue
  if best < 0 or w.tiles[a].get("flow", 0.0) > w.tiles[best].get("flow", 0.0): best = a
 return best

static func below(w, i):
 var j = w.tiles[i].river
 return -1 if j < 0 or w.tiles[j].water or w.tiles[j].river < 0 else j

static func on_river(t): return t.river >= 0 and not t.water

## The tiles of one river from its spring to its mouth, through any tile of it.
static func course(w, i):
 if not on_river(w.tiles[i]): return []
 var out = [i]
 while out.size() < 200:
  var up = above(w, out[0])
  if up < 0 or up in out: break
  out.push_front(up)
 while out.size() < 400:
  var down = below(w, out[-1])
  if down < 0 or down in out: break
  out.append(down)
 return out

# ---- building

## Tiles of the river through `id` that this city holds and that still lack this work.
static func missing(sim, c, k, id):
 var want = KINDS.find(k) + 1
 var own = {}
 for i in sim.territory(c): own[i] = true
 return course(sim.world, id).filter(func(i): return own.has(i) and rank(sim.world.tiles[i]) < want and not dammed(sim.world.tiles[i]) and not sim.world.hallowed(i))

static func check(sim, c, k, id):
 if id not in sim.territory(c): return "Outside this city's land"
 if not on_river(sim.world.tiles[id]): return "Choose a river"
 return "" if missing(sim, c, k, id) else "This river has its %s" % ("floodwalls" if rank(sim.world.tiles[id]) == 2 else "levees")

## River tiles a city could choose, those of the longest unguarded river first.
static func ends(sim, c, k):
 var far = {}
 var out = []
 for i in sim.territory(c):
  if far.has(i) or not on_river(sim.world.tiles[i]): continue
  var left = missing(sim, c, k, i)
  for j in left:
   far[j] = maxi(far.get(j, 0), left.size())
   if j not in out: out.append(j)
 out.sort_custom(func(a, b): return far[a] > far[b])
 return out

## For a computer people: the river tile to begin at, where fields or homes stand on its banks, or "".
static func wish(sim, c):
 for k in ["Floodwall", "Levee"]:
  if not sim.has(sim.Works.INFRA[k].tech) or sim.lacking(c, k): continue
  for id in ends(sim, c, k).slice(0, 1):
   var left = missing(sim, c, k, id)
   var worth = left.filter(func(i): return sim.world.tiles[i].improvement != "" or sim.city_at(i) or sim.world.tiles[i].get("building", "")).size()
   if worth > 0 and sim.city_cost(c, "%s@%d" % [k, id]) < 25 * maxi(4, sim.income(c)[1]): return "%s@%d" % [k, id]
  return ""
 return ""

# ---- water

## The best bank between a tile and its river: its own, or on level ground by a great river the one that river has.
static func guard(w, i):
 var t = w.tiles[i]
 if t.river >= 0: return rank(t)
 var best = 0
 for a in t.adj: if w.tiles[a].get("navigable", false) and not w.tiles[a].water: best = maxi(best, rank(w.tiles[a]))
 return best

## Where the water of a flood of this grade goes: down and up the river from where it breaks out, over its own tiles, and by a
## navigable river over the level ground beside it as well. The tile it breaks out on comes first.
static func spread(w, center, grade):
 var at = center
 if not on_river(w.tiles[at]):
  var near = w.tiles[at].adj.filter(func(a): return on_river(w.tiles[a]))
  if near.is_empty(): return []
  near.sort_custom(func(a, b): return int(w.tiles[a].get("navigable", false)) > int(w.tiles[b].get("navigable", false)))
  at = near[0]
 var line = course(w, at)
 var k = line.find(at)
 var run = [at]
 var n = 1
 while run.size() < RUN[clampi(grade, 0, 2)] and n < line.size():
  for j in [k + n, k - n]: if j >= 0 and j < line.size() and run.size() < RUN[clampi(grade, 0, 2)]: run.append(line[j])
  n += 1
 var out = {}
 for i in run:
  if w.tiles[i].kind == "Plains": out[i] = true
  if w.tiles[i].get("navigable", false):
   for a in w.tiles[i].adj: if w.tiles[a].kind == "Plains" and not w.tiles[a].water and w.tiles[a].river < 0: out[a] = true
 var all = out.keys()
 if center in all:
  all.erase(center)
  all.push_front(center)
 return all

## Tiles where the water does harm. Only a floodwall in the least of floods lets none through.
static func breached(w, ground, grade): return ground.filter(func(i): return LEAK[guard(w, i)][clampi(grade, 0, 2)] > 0.0)

## How much of a flood's harm reaches each tile it covers.
static func leak(w, ground, grade):
 var out = {}
 for i in ground: out[i] = LEAK[guard(w, i)][clampi(grade, 0, 2)]
 return out

# ---- the sea

## Every low shore within reach of a wave, and the level ground behind it: a tile deep, or two for the greater waves.
static func shore(w, center, sev):
 var near = w.patch(center, 1 + sev)
 var low = func(i): return not w.tiles[i].water and w.tiles[i].kind == "Plains" and not w.tiles[i].has("natural_id")
 var salt = func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake"
 var edge = near.filter(func(i): return low.call(i) and w.tiles[i].adj.any(salt))
 var out = {}
 for i in edge: out[i] = true
 if sev > 1: for i in edge: for a in w.tiles[i].adj:
  if a in near and low.call(a) and w.tiles[a].height < w.tiles[i].height + 0.05: out[a] = true
 var all = out.keys()
 all.sort_custom(func(a, b): return w.near(a, center) < w.near(b, center))
 return all

# ---- on the map

## Lines of points along both banks of a tile's river, broken where a road crosses and where another stream comes in.
static func banks(scape, i, off):
 var w = scape.g.w
 var G = scape.Geology
 var out = []
 var spans = [[i, 0.0, 0.52]]
 for a in w.tiles[i].adj: if w.tiles[a].river == i and not w.tiles[a].water: spans.append([a, 0.48, 1.0])
 var gates = []
 for r in scape.ways.course.get(i, {}).values(): for p in r[0]: gates.append(scape.grading.point(i, p.x, p.y))
 for s in spans:
  var t = w.tiles[s[0]]
  var q = w.tiles[t.river]
  var end = minf(s[2], 0.42) if q.water else s[2]
  for side in [-1.0, 1.0]:
   var line = []
   for n in 13:
    var f = lerpf(s[1], end, n / 12.0)
    var at = w.river_at(s[0], f)
    var v = (at[0] + at[1] * side * w.spacing * (G.channel_width(t, q, f) + off)).normalized()
    var j = w.locate(v, i)
    var clear = not w.tiles[j].water and scape.level(v, j) > 0.006 and scape.dry(v, i, off * 0.8)
    for p in gates: if p.distance_to(v) < 0.05 * w.spacing: clear = false
    if clear: line.append(v)
    if line.size() > 1 and (not clear or n == 12): out.append(line)
    if not clear: line = []
 return out

static func mark(i): return "dyke %d" % i

## A levee is the ground itself, heaped into a low bank. A floodwall stands on the ground. Returns what stands there.
static func draw(scape, i):
 var t = scape.g.w.tiles[i]
 var out = []
 if rank(t) == 0 or t.water or t.river < 0: return out
 if rank(t) == 2:
  for line in banks(scape, i, 0.045): scape.chain("Floodwall", scape.joints(line, i, false), i, out, 0, 1.0)
  return out
 var G = scape.grading
 var tall = 0.034 * scape.width()
 for line in banks(scape, i, 0.068):
  for n in line.size() - 1:
   var a = G.local(line[n], i)
   var b = G.local(line[n + 1], i)
   var run = a.distance_to(b)
   if run < 0.002: continue
   var ax = (b - a) / run
   var mid = (a + b) * 0.5
   var ha = G.rest(a.x, a.y, i) + tall
   var hb = G.rest(b.x, b.y, i) + tall
   G.add(mark(i), i, [mid.x, mid.y, ax.x, ax.y, run * 0.5, 0.008, (ha + hb) * 0.5, 0.052, 0.004, "lane", 0.0, (hb - ha) / run])
 return out
