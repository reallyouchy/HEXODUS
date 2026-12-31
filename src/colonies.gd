extends RefCounted
## Colonies: settlements beyond the reach of home. An ordinary settlement out there drifts away from its capital faster than
## anyone can hold it. Colonists found a colony instead, which has ten turns to become a town: it needs a trade route
## to one of its own people's settlements, and the loyalty of those who live there. If it falls short it is left.
const LIFE = 10
const TRUST = 60.0
const START = 40.0
## Residents that move from home by ship each turn while the colony is young and a route is open.
const ARRIVALS = 0.12

## How far from the capital an ordinary settlement still feels at home, in tiles. It grows with every age.
static func reach(f): return 7 + f.age
## Tiles a place lies beyond that reach. Zero and below is home ground, and so is everywhere before there is a capital.
static func beyond(sim, f, at):
 var seat = sim.capital(f.id)
 return sim.world.near(seat.at, at) - reach(f) if seat and seat.at != at else 0.0

## What distance takes from loyalty each turn at a place. Settlements a people founded in the ordinary way feel the full
## weight. What began as a colony feels a quarter of it, then and later, as long as its founders hold it.
const SHARE = 0.25
static func cost(sim, f, at, colony = false):
 var seat = sim.capital(f.id)
 if seat == null or seat.at == at: return 0.0
 return (mild(sim, f, seat.at, at) + clampf(0.9 * beyond(sim, f, at), 0.0, 6.0)) * (SHARE if colony else 1.0)
static func mild(sim, f, seat, at): return minf(2.0, sim.world.near(seat, at) / (10.0 + 2.0 * f.age))

static func drift(sim, c):
 var f = sim.players[c.owner]
 if overseas(c): return cost(sim, f, c.at, true)
 if c.get("bound", -1) == c.owner: return cost(sim, f, c.at)
 var seat = sim.capital(c.owner)
 return mild(sim, f, seat.at, c.at) if seat and seat.at != c.at else 0.0

static func young(c): return c.has("colony")
## Whether a settlement began as a colony of those who still hold it, and how many such a people has.
static func overseas(c): return c.get("overseas", -1) == c.owner
static func held(sim, f): return sim.towns(f.id).filter(overseas)
static func left(sim, c): return maxi(0, LIFE - (sim.turn - c.colony)) if young(c) else -1

## Whether a merchant is keeping the way open between this colony and another settlement of its people.
static func supplied(sim, c):
 return sim.units.any(func(u): return u.owner == c.owner and u.has("trade") and u.trade.owner == c.owner and not u.trade.held and c.at in [u.trade.from, u.trade.to] + u.trade.get("calls", []))

## Where the ships fill up: the largest settlement on the colony's own routes, or the largest of its people when that one has
## nobody to spare. Null when no route is open or only a last resident is left everywhere.
static func homeland(sim, c):
 if not supplied(sim, c): return null
 var spare = sim.towns(c.owner).filter(func(x): return x != c and x.pop > 1 and not young(x) and not x.get("planetary", false))
 var ends = []
 for u in sim.units: if u.owner == c.owner and u.has("trade") and not u.trade.held and c.at in [u.trade.from, u.trade.to]: ends += [u.trade.from, u.trade.to]
 var near = spare.filter(func(x): return x.at in ends)
 return (near if near else spare).reduce(func(a, b): return b if a == null or b.pop > a.pop else a, null)

## The two things a colony needs: [what, how it stands, whether it is met]
static func needs(sim, c):
 var l = c.get("loyalty", START)
 return [["A trade route home", "Open" if supplied(sim, c) else "None", supplied(sim, c)], ["Loyalty of %d" % TRUST, "%d of %d" % [l, TRUST], l >= TRUST]]
static func lacks(sim, c): return needs(sim, c).filter(func(r): return not r[2]).map(func(r): return r[0].to_lower())

## Why colonists cannot settle on a tile that is open to others.
static func check(sim, f, at):
 if sim.towns(f.id).is_empty(): return "A colony needs a homeland. Found a village first"
 return "" if beyond(sim, f, at) > 0.0 else "Too close to home for a colony   ·   go more than %d tiles from the capital" % reach(f)

static func start(sim, c):
 c.colony = sim.turn
 c.overseas = c.owner
 c.loyalty = START
 var f = sim.players[c.owner]
 c.culture[f.id] = c.pop
 if f.faith: c.faith[f.id] = c.pop
 sim.log_event(c.owner, "%s has %d turns to become a town   ·   it needs a trade route home and %d loyalty" % [c.name, LIFE, TRUST], c.at)

## Once a turn for the people whose turn is ending. Returns whether a colony was lost.
static func advance(sim, f):
 var lost = false
 for c in sim.towns(f.id):
  if not young(c): continue
  # Whoever takes a colony by force, or moves the court there, holds an ordinary town.
  if c.get("taken", -1) >= c.colony or sim.is_capital(c):
   c.erase("colony")
   continue
  var want = lacks(sim, c)
  if want.is_empty():
   c.erase("colony")
   sim.act("colony")
   sim.honor(f, 10)
   # It goes on running itself until its people say otherwise.
   if f.id < sim.humans: c.charter = true
   sim.log_event(f.id, "The colony of %s stands for good now   ·   +10 culture%s" % [c.name, "   ·   it runs itself until you make it a full city" if f.id < sim.humans else ""], c.at)
   continue
  var n = left(sim, c)
  if n <= 0:
   abandon(sim, f, c, want)
   lost = true
  elif n in [5, 2]: sim.log_event(f.id, "The colony of %s fails in %d turns   ·   it still needs %s" % [c.name, n, " and ".join(want)], c.at)
 return lost

static func abandon(sim, f, c, want):
 for u in sim.units:
  if u.supply == c.at: u.supply = -1
  if u.has("trade") and c.at in [u.trade.from, u.trade.to]: sim.Trade.cancel(sim, u, "the colony was abandoned")
 for g in f.get("governors", []): if g.city == c.at: g.city = -1
 for i in c.get("urban", []): sim.world.tiles[i].erase("urban")
 var gang = sim.Loyalty.rebels(sim, c)
 if gang: sim.Loyalty.end(sim, gang)
 sim.carry_off(c)
 for k in c.built.duplicate(): sim.Standing.orphan(sim, c, k)
 f.works.append_array(c.works)
 sim.Strata.town_fell(sim, c, "abandoned when the colony failed")
 sim.cities.erase(c)
 sim.work_cache.clear()
 sim.log_event(f.id, "The colony of %s failed and was abandoned   ·   it lacked %s" % [c.name, " and ".join(want)], c.at)

# ---- how a rival colonizes
## Whether it is worth sending colonists: one venture at a time, and only with ground in mind.
static func ai_wants(sim, f):
 # Nobody plants a colony in the middle of a war or a turmoil.
 if f.war or sim.turmoil(f): return false
 if sim.towns(f.id).any(young) or sim.troops(f.id).any(func(u): return u.kind == "Colonist"): return false
 return ai_site(sim, f) >= 0

## The place of a rival's colony that has no route home yet, or where its colonists are bound, or -1.
static func in_need(sim, f):
 for c in sim.towns(f.id): if young(c) and not supplied(sim, c): return c.at
 for u in sim.troops(f.id): if u.kind == "Colonist": return u.get("goal", -1)
 return -1
static func port(sim, f, at):
 var best = null
 for c in sim.towns(f.id): if c.at != at and not young(c) and (best == null or sim.world.near(c.at, at) < sim.world.near(best.at, at)): best = c
 return best

static func ai_site(sim, f):
 var from = sim.towns(f.id)
 if from.is_empty(): return -1
 var far = sim.Trade.reach(sim, f)
 var found = []
 var seat = sim.capital(f.id)
 # Like the settlers of a rival, its colonists sail on word of land that nobody has charted yet.
 for i in sim.world.patch(seat.at, reach(f) + 7) if seat else []:
  var t = sim.world.tiles[i]
  if t.water or t.owner >= 0: continue
  var out = beyond(sim, f, i)
  if out <= 0.0 or out > 7.0 or not from.any(func(c): return sim.world.near(c.at, i) < far - 1) or sim.settle_why(i, f.id): continue
  var score = 7.0 * int(t.river >= 0) + 3.0 * int(t.form == "Coast") - out * 0.8
  for j in [i] + t.adj: score += sim.world.tile_food(sim.world.tiles[j]) + (2.0 if sim.world.tiles[j].res else 0.0)
  if score > 6.0: found.append([score, i])
 found.sort()
 found.reverse()
 # The best of them that merchants can really reach from the nearest town.
 for e in found.slice(0, 8):
  var home = port(sim, f, e[1])
  var way = sim.lane_path(home, {"at": e[1]}) if home else []
  if way.size() > 1 and sim.Trade.span(sim, way) <= far: return e[1]
 return -1

## One turn of a rival's colonists on their way.
static func ai_move(sim, f, u):
 var goal = u.get("goal", -1)
 if goal < 0 or sim.settle_why(goal, f.id):
  goal = ai_site(sim, f)
  u.goal = goal
 if goal < 0: return
 if u.at != goal:
  var hop = sim.approach(u, goal)
  if hop < 0: return
  sim.step(u, hop)
 if u.at == goal: sim.found(u)
