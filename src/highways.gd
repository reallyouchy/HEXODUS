extends RefCounted
## Roads, railways, power lines and water mains run from one city to another. The player picks the city at the far end, the crew follows the
## easiest ground there, and every tile costs its own share of industry and materials. Tiles are laid one after
## another, starting at the city that pays. Roads are raised like walls: a path worn by merchants or laid by a crew becomes a
## stone road, a paved road and at last a highway, each for less than it would cost over new ground.
const Works = preload("res://src/works.gd")
const Dykes = preload("res://src/dykes.gd")
static var plans = {}

static func link(k): return Works.INFRA.get(k, {}).get("link", false)
## Lines and pipes share a tile with a road, so each keeps its own mark on the ground.
static func slot(k): return {"Power lines": "cable", "Water main": "pipe", "Levee": "levee", "Floodwall": "floodwall"}.get(k, "road")
const GRADES = ["Path", "Stone road", "Road", "Highway"]
## Freight over a tile, as a share of open ground.
const EASE = {"Path": 0.75, "Stone road": 0.6, "Road": 0.5, "Highway": 0.4, "Railroad": 0.34}
static func ranked(t, k = "Road"):
 if k in Dykes.KINDS: return Dykes.rank(t)
 if slot(k) != "road": return int(t.get(slot(k), false) or t.improvement == k)
 var has = t.get("road", "")
 # A railway stands beside whatever road it was laid along, and serves for all of them.
 if k == "Railroad": return 2 if has == "Railroad" else int(has in GRADES)
 return GRADES.size() if has == "Railroad" else GRADES.find(has) + 1
static func grade(k): return 2 if k in ["Railroad", "Floodwall"] else maxi(1, GRADES.find(k) + 1)
static func swift(t): return t.get("road", "") in ["Highway", "Railroad"]

## The best road a people can lay, or "".
static func best(sim, f):
 for n in range(GRADES.size() - 1, -1, -1): if sim.has(Works.INFRA[GRADES[n]].tech, f): return GRADES[n]
 return ""

## Sets of a people's cities joined by one kind of line, each with whether it holds more than one.
static func nets(sim, f, k):
 var out = []
 var seen = {}
 for c in sim.towns(f.id):
  if seen.has(c.at): continue
  var net = [c]
  var todo = [c.at]
  seen[c.at] = true
  while todo:
   var at = todo.pop_back()
   for j in sim.world.tiles[at].adj:
    if seen.has(j): continue
    var o = sim.city_at(j)
    if ranked(sim.world.tiles[j], k) == 0 and not (o and o.owner == f.id): continue
    seen[j] = true
    todo.append(j)
    if o and o.owner == f.id and o.at == j: net.append(o)
  out.append(net)
 return out

## Fresh water runs along the mains from any city that has it to every city on them.
static func pour(sim, f):
 for net in nets(sim, f, "Water main"):
  var wet = net.any(func(c): return preload("res://src/livelihood.gd").spring(sim, c))
  for c in net: c.piped = wet and net.size() > 1

## Industry for one tile.
static func rate(sim, c, k, id):
 var full = sim.item_cost(k, sim.players[c.owner])
 # A wall on a levee already has its footing.
 if k in Dykes.KINDS: return maxi(1, roundi(full * (0.5 if ranked(sim.world.tiles[id], k) > 0 else 1.0)))
 return maxi(1, roundi(full * (0.7 if slot(k) == "road" and ranked(sim.world.tiles[id], k) > 0 else 1.0)))

static func open(sim, f, id, k):
 var t = sim.world.tiles[id]
 if t.water or t.kind not in Works.INFRA[k].kinds and ranked(t, k) == 0 and sim.city_at(id) == null: return false
 if t.has("natural_id") or t.get("wonder", "") or t.bio == "Sea ice": return false
 if t.get("navigable", false) and not sim.has("Engineering", f): return false
 return t.owner < 0 or t.owner == f.id or t.owner >= sim.players.size() or t.owner not in f.war

## How many tiles long a road, a railway or a line may be: as far as a merchant can travel.
static func reach(sim, f): return load("res://src/trade.gd").reach(sim, f)

## Every tile a crew from this city can reach, each with the tile before it. Old roads are followed where that helps, and
## a second, straighter search finds the towns that the easy way round would put out of reach.
static func flood(sim, c, k):
 var key = [sim.get_instance_id(), sim.turn, c.at, k, sim.active]
 if plans.get("key") == key: return plans.from
 plans = {"key": key, "from": [spread(sim, c, k, true), spread(sim, c, k, false)]}
 return plans.from

static func spread(sim, c, k, easy):
 var f = sim.players[c.owner]
 var far = reach(sim, f)
 var from = {c.at: -1}
 var cost = {c.at: 0.0}
 var long_ = {c.at: 0}
 var rows = {0: [c.at]}
 var level = 0
 while level <= far * 8:
  var row = rows.get(level, [])
  var i = 0
  while i < row.size():
   var at = row[i]
   i += 1
   if cost[at] * 4.0 < level - 0.01 or long_[at] >= far: continue
   for j in sim.world.tiles[at].adj:
    if not open(sim, f, j, k): continue
    var t = sim.world.tiles[j]
    var step = 1.0 if not easy else (0.25 if ranked(t, k) >= grade(k) else (1.0 + 0.5 * int(t.kind == "Hills") + 0.5 * int(t.get("navigable", false))))
    var sum = cost[at] + step
    if cost.get(j, INF) <= sum: continue
    cost[j] = sum
    long_[j] = long_[at] + 1
    from[j] = at
    var slot = roundi(sum * 4.0)
    if not rows.has(slot): rows[slot] = []
    rows[slot].append(j)
  rows.erase(level)
  level += 1
 return from

static func path(sim, c, k, id):
 for from in flood(sim, c, k):
  if not from.has(id): continue
  var out = []
  var at = id
  while at >= 0:
   out.push_front(at)
   at = from[at]
  if out.size() - 1 <= reach(sim, sim.players[c.owner]): return out
 return []

static func missing(sim, c, k, id):
 if k in Dykes.KINDS: return Dykes.missing(sim, c, k, id)
 return path(sim, c, k, id).filter(func(i): return ranked(sim.world.tiles[i], k) < grade(k) and sim.city_at(i) == null)

static func cost(sim, c, k, id):
 var n = 0
 for i in missing(sim, c, k, id): n += rate(sim, c, k, i)
 return maxi(1, n)

static func check(sim, c, k, id):
 if k in Dykes.KINDS: return Dykes.check(sim, c, k, id)
 var other = sim.city_at(id)
 if other == null: return "Choose a city to reach"
 if other.at == c.at: return "Choose another city"
 var f = sim.players[c.owner]
 if other.owner in f.war: return "You are at war with them"
 if id not in f.seen: return "Nobody knows the way there"
 if slot(k) != "road" and other.owner != c.owner: return "Only your own cities can be joined"
 if k == "Water main" and not preload("res://src/livelihood.gd").fresh(sim, c) and not preload("res://src/livelihood.gd").fresh(sim, other): return "One end needs fresh water"
 var way = path(sim, c, k, id)
 if way.is_empty(): return "No open ground leads there within %d tiles, the reach of your merchants" % reach(sim, f)
 return "" if missing(sim, c, k, id) else "%s already joins them" % {"Railroad": "A railway", "Power lines": "A power line", "Water main": "A water main", "Highway": "A highway", "Path": "A path", "Stone road": "A stone road"}.get(k, "A road")

## Cities a road could reach, the nearest first.
static func ends(sim, c, k):
 if k in Dykes.KINDS: return Dykes.ends(sim, c, k)
 var out = sim.cities.filter(func(o): return check(sim, c, k, o.at) == "").map(func(o): return o.at)
 var far = {}
 for id in out: far[id] = missing(sim, c, k, id).size()
 out.sort_custom(func(a, b): return far[a] < far[b])
 return out

## Spends the industry gathered so far, one tile at a time. True once the way is open from end to end.
static func lay(sim, c, k, id):
 var left = missing(sim, c, k, id)
 var f = sim.players[c.owner]
 var bill = sim.bill(k)
 while left:
  var i = left[0]
  var price = rate(sim, c, k, i)
  if c.prod < price: return false
  if c.get("laid", 0) > 0:
   # The order paid for the first tile. Every later one brings its own materials.
   var short = bill.keys().filter(func(m): return sim.at_hand(c, m) < bill[m])
   if short:
    c.prod = mini(c.prod, price)
    if c.get("waiting", 0) == 0: sim.log_event(f.id, "%s from %s waits for %s" % [k, c.name, ", ".join(short).to_lower()])
    c.waiting = c.get("waiting", 0) + 1
    return false
   for m in bill: sim.spend(f, m, bill[m], c)
  c.waiting = 0
  c.prod -= price
  if slot(k) == "road": sim.world.tiles[i].road = k
  elif k in Dykes.KINDS: Dykes.raise(sim.world.tiles[i], k)
  else: sim.world.tiles[i][slot(k)] = true
  c.laid = c.get("laid", 0) + 1
  left.pop_front()
 c.erase("laid")
 if k == "Water main": pour(sim, f)
 if k == "Power lines": Works.grid(sim, f, false)
 return true
