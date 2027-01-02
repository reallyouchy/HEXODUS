extends RefCounted
## Merchants on the road. A route is a journey between two settlements that a caravan or ship walks turn by turn.
## It trades when it arrives and pays its home city when it comes back, then sets out again until something stops it.
## Between towns of one people it evens out the stores: what the far end is short of first, then whatever one has more of.
## With anyone else it barters: the far end gives of what it can spare, one piece for each piece brought, so an empty cart
## comes home empty. Coinage adds gold on top. Ideas, customs and faith travel with it.

static func running(sim, f): return sim.troops(f.id).filter(func(u): return u.has("trade"))

## One route for every two settlements, and more with roads, banks, railways and trading halls. One merchant now does the
## rounds of several cities, see tour.
static func capacity(sim, f):
 var n = sim.towns(f.id).size() + sim.Boons.rule(sim, f, "routes")
 for k in ["Engineering", "Banking", "Steam Engine"]: n += int(sim.has(k, f))
 n += 2 * int(sim.Clans.granted(sim, f, "Ragusan charter"))
 for c in sim.towns(f.id): n += c.built.filter(func(b): return b in ["Caravanserai", "Feitoria", "Cothon", "Colossus", "Stock exchange"]).size()
 return maxi(1, ceili(n / 2.0)) if n > 0 else 0

## Traders a people has, or has ordered in any of its cities. Each needs a route of its own.
static func traders(sim, f):
 var n = sim.troops(f.id).filter(func(u): return u.kind == "Merchant").size()
 for c in sim.towns(f.id): n += ([c.job] + c.get("queue", [])).count("Merchant")
 return n
static func full(sim, f): return traders(sim, f) >= capacity(sim, f)
const FULL = "Trade route limit reached"

## A tile of open water counts as half a tile toward the range of a route, so ships reach twice as far as carts.
## Sailing opens the coasts; the compass leads ships across open ocean.
const SEA_COST = 0.5
static func span(sim, path):
 var n = 0.0
 for i in path.slice(1): n += SEA_COST if sim.world.tiles[i].water else 1.0
 return ceili(n)

## Movement one tile of water takes from a merchant's turn. A paved road takes 0.5, bare ground 1.
static func swell(sim, f): return 0.2 if sim.has("Steam Engine", f) else (0.3 if sim.has("Compass", f) else 0.4)

## What one step takes from a merchant's turn: the road or the ground it goes over, a river without a bridge, and lading.
static func toil(sim, f, a, b):
 return sim.lane_step(a, b, roundi(swell(sim, f) * 20.0), int(sim.has("Seafaring", f)) + int(sim.has("Sailing", f) and sim.deep_sea(f))) / 20.0
static func effort(sim, f, path):
 var n = 0.0
 for k in range(1, path.size()): n += toil(sim, f, path[k - 1], path[k])
 return n

## Camels carry a city's trade over the desert and llamas over the hills: gold on each of its routes for the country of that
## kind it holds, once it works the herd.
const PACK = {"Camels": "Desert", "Llamas": "Hills"}
const PACK_MOST = 12
static func pack(sim, c):
 var out = {}
 var fine = sim.luxuries(c)
 for k in PACK:
  if k not in fine: continue
  var n = sim.territory(c).filter(func(i): return not sim.world.tiles[i].water and PACK[k] in [sim.world.tiles[i].bio, sim.world.tiles[i].kind]).size()
  if n > 0: out[k] = mini(PACK_MOST, n)
 return out

## Cities on the way buy a little too: for each one a merchant passes through, an eighth of the route's price, and a few coins
## to whoever lives there. The far market still pays best, so the long road stays worth its while.
const CALL = 0.125
## On a round of several cities the stops that were chosen buy more than those that merely lie on the road.
const ROUND = 0.3

## One merchant does the rounds: on the way to the far market it calls at other cities that lie not too far off the road, trades
## a little in each and links them all. How many depends on how well a people knows the roads. The way back is the same.
static func stops(sim, f): return 1 + int(sim.has("Wheel", f)) + int(sim.has("Currency", f)) + int(sim.has("Compass", f)) + int(sim.has("Steam Engine", f))
const DETOUR = 1.45
static func tour(sim, f, from, d, plain, far):
 if plain.size() < 3: return plain
 var W = sim.world
 var straight = W.near(from.at, d.at)
 var near_ = []
 for at in sim.cities.map(func(c): return c.at) + sim.posts.filter(func(q): return q.at >= 0 and q.type in ["Envoy", "Free"]).map(func(q): return q.at):
  if at in [from.at, d.at] or not at in f.seen: continue
  if W.near(from.at, at) + W.near(at, d.at) > straight * DETOUR + 1.0: continue
  var e = stop(sim, at)
  if e == null or closed(sim, f.id, e.owner) or barred(sim, f, from, e.owner, e.city): continue
  near_.append([W.near(from.at, at), e])
 near_.sort_custom(func(a, b): return a[0] < b[0])
 var path = plain
 var on = [from, d]
 for e in near_:
  if on.size() - 2 >= stops(sim, f): break
  if e[1].at in path:
   if e[1].at in plain: on.insert(on.size() - 1, e[1])
   continue
  # The new stop goes between the last one and the far market.
  var tries = on.slice(0, -1) + [e[1], d]
  var way = [from.at]
  for k in tries.size() - 1:
   var leg = sim.lane_path(tries[k], tries[k + 1], far)
   if leg.size() < 2:
    way = []
    break
   way += leg.slice(1)
  if way.is_empty() or way.size() > plain.size() * 1.6 + 2 or span(sim, way) > far * 1.5: continue
  # Nobody walks the same road twice on one journey.
  var once = {}
  for i in way: once[i] = true
  if once.size() < way.size(): continue
  path = way
  on = tries
 return path
static func called(tr): return tr.get("calls", [])
static func set_path(sim, f, u, path):
 u.trade.path = path
 u.trade.calls = calls_at(sim, f, path).map(func(e): return e.at)

## A few goods change hands at a stop: whatever the place is short of, for as much of what the next market can use.
static func swap(sim, u, d, goal):
 if d.city == null or d.city.owner >= sim.players.size() or goal == null: return
 var n = 0
 for k in u.trade.cargo.keys():
  if n >= 2: break
  if k == "Food" or u.trade.cargo[k] < 1 or sim.at_hand(d.city, k) >= 4: continue
  u.trade.cargo[k] -= 1
  sim.gain(sim.players[d.city.owner], k, 1, d.city)
  n += 1
 for k in u.trade.cargo.keys(): if u.trade.cargo[k] < 1: u.trade.cargo.erase(k)
 if n < 1: return
 var load = sim.Market.load(sim, d.city, goal.city, n)
 for k in load:
  sim.spend(sim.players[d.city.owner], k, load[k], d.city)
  u.trade.cargo[k] = u.trade.cargo.get(k, 0) + load[k]
static func calls_at(sim, f, path):
 var out = []
 for i in path.slice(1, -1):
  var d = stop(sim, i)
  if d and not closed(sim, f.id, d.owner): out.append(d)
 return out
static func call_in(sim, f, u, d):
 var tr = u.trade
 var from = sim.city_at(tr.from)
 var goal = stop(sim, tr.to)
 if d.owner != f.id and d.owner < sim.players.size():
  f.opinion[d.owner] += 1
  sim.players[d.owner].opinion[f.id] += 1
 swap(sim, u, d, goal if tr.out else stop(sim, tr.from))
 if d.city and sim.has("Language", f): sim.spread(d.city, "culture", f.id, 1)
 if not sim.has("Currency", f) or from == null or goal == null: return
 var got = maxi(1, roundi(value(sim, f, from, goal, tr.path) * (ROUND if d.at in called(tr) else CALL)))
 tr.purse += got
 if d.owner < sim.players.size() and sim.has("Currency", sim.players[d.owner]) and d.owner != f.id: sim.players[d.owner].stock.Gold += maxi(1, int(got / 3.0))

# ---- escorts

## Set while a merchant leads its guard, so that the guard's own steps do not end the task.
static var leading = false
static func escorts(sim, u): return sim.units.filter(func(v): return v.get("escort", -1) == u.uid and v.owner == u.owner)
## The merchant this unit guards, or null.
static func ward(sim, u):
 if not u.has("escort"): return null
 for v in sim.units: if v.uid == u.escort and v.owner == u.owner and v.has("trade"): return v
 u.erase("escort")
 return null
## A merchant of one's own on this tile or the next that has no guard yet, or null.
static func unguarded(sim, u):
 if sim.civilian(u) or sim.UNITS[u.kind][7] not in ["Land", "Armor", "Siege", "Sea"]: return null
 var near = [u.at] + sim.world.tiles[u.at].adj
 for v in sim.units: if v.owner == u.owner and v.has("trade") and v.at in near and escorts(sim, v).is_empty(): return v
 return null
static func escort(sim, u):
 if ward(sim, u):
  u.erase("escort")
  return ""
 var v = unguarded(sim, u)
 if v == null: return "Bring the unit beside a merchant on a trade route"
 u.escort = v.uid
 for k in ["path", "fortified", "guard"]: u.erase(k)
 return ""
## Foreign country is closed to a guard, whatever treaties say. It waits at the border and joins the merchant on the way back.
static func may_guard(sim, u, i):
 var o = sim.world.tiles[i].owner
 return (o < 0 or o == u.owner) and sim.passable(u, i)
static func lead(sim, guards, to):
 for v in guards:
  if to not in sim.world.tiles[v.at].adj or not may_guard(sim, v, to) or sim.Siege.mate(sim, v, to) != null: continue
  v.at = to
  v.mp = 0
  for k in ["path", "fortified", "guard"]: v.erase(k)
  sim.see_unit(sim.players[v.owner], v)
## Whoever fell behind walks after the merchant, as long as it is on ground that a guard may enter.
static func catch_up(sim, guards, to):
 leading = true
 for v in guards:
  if sim.world.near(v.at, to) < 1.5 or v.mp <= 0: continue
  var goal = to if may_guard(sim, v, to) else -1
  if goal < 0: continue
  var way = sim.find_path(v, goal)
  if way.is_empty() or way.any(func(i): return not may_guard(sim, v, i)): continue
  v.path = way
  sim.follow(v)
  v.erase("path")
 leading = false

static func reach(sim, f):
 var n = 9
 for row in [["Wheel", 3], ["Sailing", 3], ["Compass", 5], ["Steam Engine", 12], ["Aviation", 40]]: n += row[1] * int(sim.has(row[0], f))
 return n

## A stopping place: a city or a free people's camp.
static func stop(sim, at):
 var c = sim.city_at(at)
 if c: return {"at": at, "name": c.name, "owner": c.owner, "pop": c.pop, "city": c}
 var q = sim.post_at(at)
 if q: return {"at": at, "name": q.label, "owner": q.id, "pop": q.city.pop if q.has("city") and q.type == "Envoy" else 2, "city": null}
 return null

## The city a merchant sets out from: the one of its own people it stands in. Elsewhere it can open no route.
static func home_of(sim, u):
 var c = sim.city_at(u.at)
 return c if c and c.owner == u.owner else null

## What a route would bring, before anyone sets out: {from, to, tiles, turns, gold, theirs, send, fetch, ideas, notes}
static func preview(sim, u, d):
 var f = sim.players[u.owner]
 var from = home_of(sim, u)
 var one = maxi(1, ceili(effort(sim, f, d.path) / maxf(1.0, sim.pace(u))))
 var gold = d.value if sim.has("Currency", f) else 0
 var out = {"from": from.name, "to": d.name, "tiles": d.path.size() - 1, "turns": one * 2, "gold": gold, "theirs": 0, "send": goods_guess(sim, f, from, d.city), "fetch": {}, "ideas": "", "notes": []}
 out.fetch = goods_guess(sim, f, d.city, from) if d.owner == f.id else offer(sim, f, d, from, out.send)
 var packs = pack(sim, from) if gold else {}
 for k in packs: out.notes.append("%s of %s add %d gold for its %s" % [k, from.name, packs[k], "desert" if k == "Camels" else "hills"])
 var midway = calls_at(sim, f, d.path)
 if midway: out.notes.append("One round trip also trades in %s" % ", ".join(midway.map(func(e): return e.name)))
 if d.owner != f.id and not out.fetch: out.notes.append("You have nothing to barter, so no goods come back" if not out.send else "They have nothing to spare for you")
 if d.owner == f.id: out.notes.append("Between your own cities: food and stores even out, %s. Families move along it more easily" % ("three times the gold from a colony" if CLOSED_SEA in f.policies and (sim.Colonies.overseas(from) or d.city and sim.Colonies.overseas(d.city)) else "half the gold"))
 elif d.owner < sim.players.size():
  var other = sim.players[d.owner]
  if gold and sim.has("Currency", other):
   var worth = value(sim, f, from, d, d.path)
   out.theirs = hosts(sim, f, d, worth)
   var toll = sim.Taxes.toll_rate(sim, other, f.id, d.city)
   if toll > 0.0: out.notes.append("They take %d%% of it as foreign tax" % roundi(toll * 100.0))
  for k in sim.lore.order:
   if k in f.tech or k not in other.tech or not sim.lore.nodes[k].needs.all(func(x): return x in f.tech): continue
   out.ideas = k
   break
  out.notes.append("%+d relations and some of your culture there with every visit" % sim.Taxes.welcome_at(sim.Taxes.toll_rate(sim, other, f.id, d.city)))
  if d.city:
   var new = sim.luxuries(d.city).filter(func(k): return k not in fineries(sim, from))
   if new: out.notes.append("Shares " + ", ".join(new).to_lower())
  if f.faith and sim.faithful(from): out.notes.append("Spreads " + f.faith)
 else: out.notes.append("+2 relations with every visit")
 return out

static func pieces(load): return load.values().reduce(func(a, b): return a + b, 0)

## What another people's town, or a free people's camp, gives for the goods brought to it: one piece for each piece, of what
## it can spare. Nothing brought, nothing given.
static func offer(sim, f, d, from, brought):
 var room = mini(hold(sim, f), pieces(brought))
 var out = {}
 if room < 1: return out
 var all = sim.Market.load(sim, d.city, from, hold(sim, f), brought) if d.city else sim.Market.wild_load(sim, f, from, ceili(hold(sim, f) / 2.0), d.at, brought)
 for k in all:
  if room < 1: break
  out[k] = mini(room, all[k])
  room -= out[k]
 return out

static func goods_guess(sim, f, here, there):
 var u = {"uid": 0, "trade": {"cargo": {}, "trips": 0}}
 var purse = f.stock.duplicate()
 var shelf = here.get("stock", {}).duplicate() if here else {}
 var owner = sim.players[here.owner] if here and here.owner < sim.players.size() else f
 var kept = owner.stock.duplicate()
 load_cargo(sim, f, u, here, there)
 f.stock = purse
 owner.stock = kept if owner != f else purse
 if here and here.has("stock"): here.stock = shelf
 return u.trade.cargo

## Under Mercantilism a colony trades with its own people and nobody else. Why a route may not run, or "".
const CLOSED_SEA = "Mercantilism"
static func barred(sim, f, from, owner, there):
 if owner == f.id: return ""
 for e in [[f, from], [sim.players[owner] if owner < sim.players.size() else null, there]]:
  if e[0] and e[1] and sim.Colonies.overseas(e[1]) and CLOSED_SEA in e[0].policies: return "%s keeps the trade of %s for its homeland" % [CLOSED_SEA, e[1].name]
 return ""

static func closed(sim, a, b):
 if a == b: return ""
 var f = sim.players[a]
 if b in f.war: return "Their gates are closed in war"
 if sim.has_accord(a, b, "Sanctions"): return "Sanctions close this road"
 if sim.statecraft.active(sim, "Embargo") and sim.congress.get("target", -1) in [a, b]: return "The Congress embargo forbids this route"
 return ""

## Every settlement this merchant could call on: [{at, name, owner, path, why, value}], the richest first.
static func targets(sim, u):
 var f = sim.players[u.owner]
 var from = home_of(sim, u)
 var out = []
 if from == null: return out
 var far = reach(sim, f)
 for at in sim.cities.map(func(c): return c.at) + sim.posts.filter(func(q): return q.at >= 0).map(func(q): return q.at):
  if at == from.at or not at in f.seen or sim.world.near(from.at, at) > far * (2 if sim.has("Sailing", f) else 1): continue
  var d = stop(sim, at)
  if d.owner != f.id and (closed(sim, f.id, d.owner) or barred(sim, f, from, d.owner, d.city)): continue
  var path = sim.lane_path(from, d, far)
  if path.size() < 2 or span(sim, path) > far: continue
  d.path = tour(sim, f, from, d, path, far) if f.id < sim.humans else path
  d.value = net(sim, f, d, value(sim, f, from, d, path))
  out.append(d)
 out.sort_custom(func(a, b): return a.value > b.value)
 return out

## Gold a full round trip earns. Longer roads pay more in all, and better roads bring the money home sooner.
static func value(sim, f, from, d, path):
 var near_goods = sim.goods_near(from)
 var theirs = sim.goods_near(d.city) if d.city else {"Furs": true}
 var lacking = theirs.keys().filter(func(k): return not near_goods.has(k)).size()
 var halls = ["Market", "Caravanserai", "Feitoria", "Bank", "National bank", "Stock exchange", "Harbor"]
 var per = 2 + 2 * (sim.MARKETS.find(money(sim, f)) + 1) + int(d.pop / 4.0) + mini(3, lacking) + 2 * from.built.filter(func(b): return b in halls).size()
 if sim.statecraft.active(sim, "Trade standards"): per += 2
 if sim.Creeds.has(sim, f, "cape"): per += int(path.size() / 4.0)
 # Members of the council keep their best terms for one another.
 var out = sim.congress.get("out", {})
 if d.owner != f.id and d.owner < sim.players.size() and out.has(f.id) != out.has(d.owner): per = int(per * (0.5 if "Expelled" in [out.get(f.id, {}).get("why", ""), out.get(d.owner, {}).get("why", "")] else 0.75))
 # Fine things fill the purse: every different luxury the two cities work adds an eighth.
 var ours = sim.luxuries(from)
 var fine = sim.luxuries(d.city) if d.city else []
 var kinds = ours.duplicate()
 for k in fine: if k not in kinds: kinds.append(k)
 per = ceili(per * (1.0 + 0.12 * kinds.size()))
 if d.owner == f.id:
  # Between sister towns a route earns half, unless the law sends all of a colony's wealth home.
  var home = CLOSED_SEA in f.policies and (sim.Colonies.overseas(from) or d.city and sim.Colonies.overseas(d.city))
  per = maxi(1, int(per * (1.5 if home else 0.5) * (1.0 + 0.01 * sim.Boons.rule(sim, f, "lane%"))))
 else:
  if sim.has_accord(f.id, d.owner, "Trade pact"): per = int(per * 1.5)
  if d.owner < sim.players.size(): per = int(per * clampf(sim.Money.cross(f, sim.players[d.owner]), 0.7, 1.5))
 if sim.Money.boon(f, "Trade coin"): per = ceili(per * 1.2)
 if d.owner < sim.players.size() and sim.Ledger.member(sim, f) and sim.Ledger.member(sim, sim.players[d.owner]): per = ceili(per * 1.1)
 return maxi(2, roundi(per * (path.size() - 1) * 0.42)) + pack(sim, from).values().reduce(func(a, b): return a + b, 0)

static func money(sim, f):
 var k = "Barter"
 if sim.has("Currency", f):
  for m in sim.MARKETS: if sim.has(m, f): k = m
 return k

static func establish(sim, u, at):
 var f = sim.players[u.owner]
 if u.kind != "Merchant": return "A merchant is needed"
 var pal = sim.Siege.partner(sim, u)
 var from = home_of(sim, u)
 if from == null: return "Bring the merchant into one of your settlements first"
 if not u.has("trade") and running(sim, f).size() >= capacity(sim, f): return "You can keep %d trade routes, one for every two settlements. Banks and roads allow more" % capacity(sim, f)
 var goal = stop(sim, at)
 if goal and barred(sim, f, from, goal.owner, goal.city): return barred(sim, f, from, goal.owner, goal.city)
 var found = targets(sim, u).filter(func(d): return d.at == at)
 if not found: return "No open way to there within %d tiles by land or %d by sea" % [reach(sim, f), reach(sim, f) * 2 if sim.has("Sailing", f) else 0]
 var d = found[0]
 u.trade = {"from": from.at, "to": at, "owner": d.owner, "a": from.name, "b": d.name, "path": d.path, "leg": d.path.duplicate(), "step": 0, "out": true, "cargo": {}, "purse": 0, "trips": 0, "held": false}
 if f.id >= sim.humans: d.path = tour(sim, f, from, d, d.path, reach(sim, f))
 set_path(sim, f, u, d.path)
 u.trade.leg = d.path.duplicate()
 u.erase("path")
 # Whoever travelled with it before goes along as its guard.
 if pal:
  for v in [u, pal]: v.erase("link")
  pal.escort = u.uid
 load_cargo(sim, f, u, from, d.city)
 u.trade.sent = u.trade.cargo.duplicate()
 sim.log_event(f.id, "A merchant leaves %s for %s   ·   %d tiles" % [from.name, d.name, d.path.size() - 1])
 sync(sim, f.id)
 # Only the first journey to a place opens a road; sending carts back and forth earns nothing more.
 if not f.has("roads_open"): f.roads_open = {}
 if not f.roads_open.has(d.at):
  f.roads_open[d.at] = sim.turn
  sim.act("route")
 sim.Gifts.event(sim, f, "route", from)
 # A camp at either end of the road becomes a village.
 for c in [from, d.city]: if c: sim.take_root(c)
 return ""

static func cancel(sim, u, why = ""):
 if not u.has("trade"): return
 var from = sim.city_at(u.trade.from)
 for k in u.trade.cargo: sim.gain(sim.players[u.owner], k, u.trade.cargo[k], from if from and from.owner == u.owner else null)
 if why: sim.log_event(u.owner, "The route from %s to %s ended   ·   %s" % [u.trade.a, u.trade.b, why])
 u.erase("trade")
 sync(sim, u.owner)

## Halt every route between two peoples until the way is open again; with b below zero, every foreign route of a and to a.
static func sever(sim, a, b):
 for u in sim.units:
  if not u.has("trade") or u.trade.owner == u.owner: continue
  var pair = [u.owner, u.trade.owner]
  if a in pair and (b < 0 or b in pair): u.trade.held = true
 sync(sim)

## How many goods a merchant can carry each way, of as many kinds as the far end is short of.
static func hold(sim, f): return 4 + sim.Boons.rule(sim, f, "carry") + f.age + 2 * int(sim.has("Steam Engine", f))

## Take aboard whatever this end can spare that the other is short of, shortest first. The mix is worked out again for
## every leg, from the stores as they stand. Between sister cities food goes along too.
static func load_cargo(sim, f, u, here, there):
 u.trade.cargo = {}
 var room = hold(sim, f)
 if here == null: return
 if here.owner >= sim.players.size(): return
 if there and here.owner == there.owner and here.food > 1 and here.food > there.food: u.trade.cargo["Food"] = mini(room, ceili(here.food))
 var load = sim.Market.load(sim, here, there, room)
 for k in load:
  sim.spend(sim.players[here.owner], k, load[k], here)
  u.trade.cargo[k] = load[k]

## What is left of a trip's gold once the host has taken its foreign tax.
static func net(sim, f, d, worth):
 return maxi(1, worth - sim.Taxes.toll(sim, sim.players[d.owner], f.id, worth, d.city)) if d.owner != f.id and d.owner < sim.players.size() and worth > 0 else worth
static func hosts(sim, f, d, worth): return maxi(1, int(worth * 0.25) + sim.Taxes.toll(sim, sim.players[d.owner], f.id, worth, d.city))

static func unload_cargo(sim, u, city):
 var said = []
 for k in u.trade.cargo:
  if city: sim.gain(sim.players[city.owner], k, u.trade.cargo[k], city)
  said.append("+%d %s" % [u.trade.cargo[k], k.to_lower()])
 u.trade.cargo = {}
 return said

## Goods for goods with another people. Before coins, whatever finds no return stays on the cart and comes home.
static func barter(sim, f, u, from, d):
 var brought = u.trade.cargo.duplicate()
 var got = offer(sim, f, d, from, brought)
 var back = {}
 if not sim.has("Currency", f):
  var left = pieces(brought) - pieces(got)
  for k in brought:
   var n = mini(left, brought[k])
   if n < 1: continue
   back[k] = n
   left -= n
   u.trade.cargo[k] -= n
   if u.trade.cargo[k] < 1: u.trade.cargo.erase(k)
 unload_cargo(sim, u, d.city)
 for k in got:
  if d.city: sim.spend(sim.players[d.owner], k, got[k], d.city)
  back[k] = back.get(k, 0) + got[k]
 u.trade.cargo = back

## Customs, faith and know-how pass between two peoples each time a merchant arrives.
static func mingle(sim, f, from, d):
 if d.owner == f.id or d.owner >= sim.players.size():
  if d.owner < sim.players.size(): return ""
  f.opinion[d.owner] += 2
  # A city state passes on what most of the world knows.
  var post = sim.post_at(d.at)
  if not post or post.type != "Envoy": return ""
  var host = {"id": post.id, "tech": sim.Sparks.common(sim)}
  var some = sim.Sparks.lessons(sim, f, host)
  if not some: return ""
  var what = sim.Sparks.pick(f, some)
  sim.Sparks.hear(sim, f, what, 1.0, host, "trade")
  return "word of " + what
 var other = sim.players[d.owner]
 var kind_ = sim.Taxes.welcome_at(sim.Taxes.toll_rate(sim, other, f.id, d.city))
 f.opinion[other.id] += kind_
 other.opinion[f.id] += maxi(0, kind_)
 var c = d.city
 for pair in [[f, from, other, c], [other, c, f, from]]:
  var a = pair[0]
  if sim.has("Language", a): sim.spread(pair[3], "culture", a.id, 1)
  if a.faith and sim.faithful(pair[1]): sim.spread(pair[3], "faith", a.id, 1)
 var note = ""
 for pair in [[f, other], [other, f]]:
  var open = sim.Sparks.lessons(sim, pair[0], pair[1])
  if not open: continue
  var k = sim.Sparks.pick(pair[0], open)
  sim.Sparks.hear(sim, pair[0], k, 1.5, pair[1], "trade")
  if pair[0] == f: note = "word of " + k
 return note

static func advance(sim, u):
 var f = sim.players[u.owner]
 var tr = u.trade
 var from = sim.city_at(tr.from)
 if from == null or from.owner != u.owner: return cancel(sim, u, "its home city is lost")
 var d = stop(sim, tr.to)
 if d == null: return cancel(sim, u, "the far market is gone")
 # A merchant keeps to the route until told otherwise: new rulers are new customers, and a closed border is waited out.
 if d.owner != tr.owner:
  tr.owner = d.owner
  sync(sim, u.owner)
 var bar = barred(sim, f, from, d.owner, d.city)
 if bar: return cancel(sim, u, bar.left(1).to_lower() + bar.substr(1) if not bar.begins_with(CLOSED_SEA) else bar)
 if closed(sim, u.owner, d.owner):
  if not tr.held: sim.log_event(f.id, "The merchant from %s waits for the way to %s to open" % [tr.a, tr.b])
  tr.held = true
  u.mp = 0
  return
 var left = float(sim.pace(u))
 tr.held = false
 var guards = escorts(sim, u)
 u.trail = [u.at]
 while left > 0.0 and u.has("trade"):
  if tr.step >= tr.leg.size() - 1:
   arrive(sim, f, u, from, d)
   break
  var next = tr.leg[tr.step + 1]
  var foe = sim.unit_at(next)
  var wild = sim.beast_at(next)
  var ring = sim.Intrigue.closed_by(sim, u, next)
  if ring:
   tr.held = true
   sim.log_event(f.id, "%s blockade the road from %s to %s" % [sim.label(ring.owner), tr.a, tr.b])
   break
  # Beasts keep away from an armed company.
  var guarded = guards.any(func(v): return sim.world.near(v.at, u.at) < 1.5)
  if foe and foe.owner in f.war or wild and not guarded and sim.Wildlife.KINDS[wild.kind][5] in ["hunt", "raid"]:
   tr.held = true
   sim.log_event(f.id, "%s bar the road from %s to %s" % ["Raiders" if foe else "Wild beasts", tr.a, tr.b])
   break
  left -= toil(sim, f, u.at, next)
  tr.step += 1
  u.at = next
  u.trail.append(next)
  lead(sim, guards, next)
  if tr.step < tr.leg.size() - 1:
   var by = stop(sim, next)
   if by and not closed(sim, u.owner, by.owner): call_in(sim, f, u, by)
  sim.see(f, next, 1)
 u.mp = 0
 catch_up(sim, guards, u.at)

static func arrive(sim, f, u, from, d):
 var tr = u.trade
 tr.step = 0
 if tr.out:
  # The far market: hand over the goods, take theirs, and pocket the price.
  if d.owner == f.id:
   unload_cargo(sim, u, d.city)
   load_cargo(sim, f, u, d.city, from)
  else: barter(sim, f, u, from, d)
  tr.got = tr.cargo.duplicate()
  if sim.has("Currency", f):
   var lane = sim.lane_path(from, d, reach(sim, f))
   var worth = value(sim, f, from, d, lane if lane else tr.path)
   tr.purse += net(sim, f, d, worth)
   if d.owner != f.id and d.owner < sim.players.size() and sim.has("Currency", sim.players[d.owner]):
    var host = sim.players[d.owner]
    host.stock.Gold += hosts(sim, f, d, worth)
    sim.Taxes.note(host, sim.Taxes.toll(sim, host, f.id, worth, d.city))
  tr.word = mingle(sim, f, from, d)
  tr.out = false
  tr.leg = tr.path.duplicate()
  tr.leg.reverse()
  sim.log_event(f.id, "A merchant from %s reached %s" % [tr.a, tr.b])
  if d.owner < sim.players.size() and d.owner != f.id: sim.log_event(d.owner, "Merchants of %s traded in %s" % [sim.label(f.id), d.name])
 else:
  var said = unload_cargo(sim, u, from)
  if tr.purse:
   f.stock.Gold += tr.purse
   sim.act("earn", int(tr.purse))
   said.push_front("+%d gold" % tr.purse)
  if tr.get("word", ""): said.append(tr.word)
  tr.purse = 0
  tr.trips += 1
  sim.act("trade")
  sim.log_event(f.id, "A merchant returned to %s from %s   ·   %s" % [tr.a, tr.b, ", ".join(said) if said else "contacts and goodwill"])
  tr.out = true
  var path = sim.lane_path(from, d, reach(sim, f))
  if path:
   set_path(sim, f, u, tour(sim, f, from, d, path, reach(sim, f)))
   tr.leg = tr.path.duplicate()
  else: tr.leg.reverse()
  load_cargo(sim, f, u, from, d.city)
  tr.sent = tr.cargo.duplicate()

## Every route that begins or ends in this city, its own first. With no city, every route of the people in play:
## [{unit, a, b, path, held, out, part, turns, sent, got, gold, share, guest}]
static func calls(sim, c = null):
 var out = []
 for u in sim.units:
  if not u.has("trade"): continue
  var tr = u.trade
  if c == null and u.owner != sim.active and stop(sim, tr.to) != null and stop(sim, tr.to).owner != sim.active: continue
  if c != null and tr.from != c.at and tr.to != c.at: continue
  var f = sim.players[u.owner]
  var from = sim.city_at(tr.from)
  var d = stop(sim, tr.to)
  if from == null or d == null: continue
  var gold = value(sim, f, from, d, tr.path) if sim.has("Currency", f) else 0
  var pays = gold > 0 and d.owner != f.id and d.owner < sim.players.size() and sim.has("Currency", sim.players[d.owner])
  var left = effort(sim, f, tr.leg.slice(tr.step))
  var part = tr.step / maxf(1.0, tr.leg.size() - 1.0) * 0.5 + (0.0 if tr.out else 0.5)
  out.append({"unit": u, "a": tr.a, "b": tr.b, "path": tr.path, "held": tr.held, "out": tr.out, "part": part, "turns": maxi(1, ceili(left / maxf(1.0, sim.pace(u)))), "sent": tr.get("sent", tr.cargo if tr.out else {}), "got": tr.get("got", {} if tr.out else tr.cargo), "gold": net(sim, f, d, gold), "share": hosts(sim, f, d, gold) if pays else 0, "guest": u.owner != (c.owner if c != null else sim.active), "here": c == null or c.at in [tr.from, tr.to]})
 out.sort_custom(func(a, b): return [int(not a.here), int(a.guest), a.unit.uid] < [int(not b.here), int(b.guest), b.unit.uid])
 return out

## Soldiers who catch a merchant keep what it carried. The victim remembers.
static func pillage(sim, u, prey):
 var f = sim.players[u.owner]
 var loot = prey.trade.purse + 4 + 2 * f.age
 if sim.has("Currency", f): f.stock.Gold += loot
 for k in prey.trade.cargo: sim.gain(f, k, prey.trade.cargo[k], sim.nearest(f, u.at))
 var them = sim.players[prey.owner]
 sim.remember(them, f.id, 4.0, sim.label(f.id) + " pillaged our merchants")
 sim.log_event(f.id, "Pillaged a merchant of %s%s" % [sim.label(prey.owner), "   ·   +%d gold" % loot if sim.has("Currency", f) else ""])
 prey.erase("trade")

## Partners and lanes follow from the merchants now on the road.
## With `who` only the routes of that people are valued again. Everybody else does it on a turn of their own.
static func sync(sim, who = -1):
 sim.trade_web = {}
 var bands = {}
 for f in sim.players: f.routes = []
 for u in sim.units:
  if not u.has("trade"): continue
  if not bands.has(u.owner): bands[u.owner] = []
  bands[u.owner].append(u)
 for f in sim.players:
  if who < 0 or who == f.id or not f.has("lanes"): f.lanes = []
  for u in bands.get(f.id, []):
   var tr = u.trade
   if tr.owner != f.id and not closed(sim, f.id, tr.owner):
    if tr.owner not in f.routes: f.routes.append(tr.owner)
    if tr.owner < sim.players.size() and f.id not in sim.players[tr.owner].routes: sim.players[tr.owner].routes.append(f.id)
   # Everyone it calls on along the way is a partner too.
   for at in called(tr):
    var e = stop(sim, at)
    if e == null or e.owner == f.id or closed(sim, f.id, e.owner): continue
    if e.owner not in f.routes: f.routes.append(e.owner)
    if e.owner < sim.players.size() and f.id not in sim.players[e.owner].routes: sim.players[e.owner].routes.append(f.id)
   if who >= 0 and who != f.id: continue
   var from = sim.city_at(tr.from)
   var d = stop(sim, tr.to)
   var worth = net(sim, f, d, value(sim, f, from, d, tr.path)) if from and d and sim.has("Currency", f) else 0
   f.lanes.append({"a": tr.a, "b": tr.b, "partner": tr.owner, "path": tr.path, "sea": tr.path.any(func(i): return sim.world.tiles[i].water), "gold": worth, "raided": tr.held, "uid": u.uid, "out": tr.out, "trips": tr.trips})

## Every luxury the people of a city enjoy: what it works itself, and what comes along the routes from every city it is
## joined to, near or far.
static func fineries(sim, c):
 var key = [sim.turn, sim.cities.size()]
 if sim.trade_web.get("key") != key: sim.trade_web = {"key": key, "roads": {}, "at": {}}
 var web = sim.trade_web
 if web.roads.is_empty():
  web.roads[-1] = []
  for u in sim.units:
   if not u.has("trade") or u.trade.held or closed(sim, u.owner, u.trade.owner): continue
   var ends = []
   for at in called(u.trade): ends += [[u.trade.from, at], [at, u.trade.from]]
   for pair in [[u.trade.from, u.trade.to], [u.trade.to, u.trade.from]] + ends:
    if not web.roads.has(pair[0]): web.roads[pair[0]] = []
    web.roads[pair[0]].append(pair[1])
 var out = sim.luxuries(c)
 if not web.roads.has(c.at): return out
 if not web.at.has(c.at):
  var met = [c.at]
  var far = []
  var n = 0
  while n < met.size():
   for at in web.roads.get(met[n], []): if at not in met: met.append(at)
   n += 1
  for at in met.slice(1):
   var other = sim.city_at(at)
   if other: for k in sim.luxuries(other): if k not in far: far.append(k)
  web.at[c.at] = far
 for k in web.at[c.at]: if k not in out: out.append(k)
 return out

static func ai_route(sim, u):
 var f = sim.players[u.owner]
 # With every route taken there is no use in weighing up destinations.
 if not u.has("trade") and running(sim, f).size() >= capacity(sim, f): return false
 if home_of(sim, u) == null:
  # Routes start in a settlement, so a merchant whose route ended on the road walks home first.
  var home = sim.nearest(f, u.at)
  if home == null: return false
  u.path = sim.find_path(u, home.at)
  sim.follow(u)
  if home_of(sim, u) == null: return false
 var busy = running(sim, f).map(func(v): return v.trade.to)
 var open = targets(sim, u)
 # A young colony comes first: without a route home it fails. The merchant waits for colonists still on their way, and
 # sets out from the town that lies nearest to them.
 var need = sim.Colonies.in_need(sim, f)
 if need >= 0:
  for d in open: if d.at == need and establish(sim, u, d.at) == "": return true
  var port = sim.Colonies.port(sim, f, need)
  if port and port.at != u.at:
   u.path = sim.find_path(u, port.at)
   sim.follow(u)
  return false
 for d in open:
  if d.at not in busy and establish(sim, u, d.at) == "": return true
 return false
