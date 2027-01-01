extends RefCounted
## Cities that run themselves. The player hands a city to a governor, who never takes one unasked: the city they sit in and,
## one more with every level, other cities joined to it by road, rail or a trade route. A colony runs itself for as long as it stays a colony. All of them belong to
## their people as before and send home everything they make. They choose their own work and lead their own troops, spread their
## centre, buy land and raise wonders, and they never send out settlers, colonists or hunter-gatherers unless the player orders
## it: the player can add to the work of any of them or buy there at any time. The governor of the home world runs every city on
## it that nobody else runs, and one posted to a station, a star or a galaxy runs all there is at that place and below it. Computer peoples rule every city themselves.

## What a governor can be told to aim for: [icon, how the land is worked, what is raised first, in plain words].
const FOCI = {
"Balanced": ["Government", "Balanced", [], "A little of everything, as the city needs it"],
"Growth": ["Food", "Food", ["Granary", "Watermill", "Aqueduct", "Garden", "Harbor", "Hospital"], "Farms, water and health, for more people"],
"Industry": ["Mine", "Production", ["Workshop", "Smelter", "Watermill", "Sawmill", "Stable", "Foundry", "Factory", "Refinery"], "Mines, workshops and factories"],
"Gold": ["Gold", "Gold", ["Market", "Harbor", "Bank", "Manor", "Stock exchange"], "Markets, banks and trade routes"],
"Science": ["Knowledge", "Science", ["Library", "School", "Observatory", "University", "Laboratory", "Research lab"], "Libraries, schools and laboratories"],
"Culture": ["Culture", "Culture", ["Monument", "Temple", "Amphitheater", "Theater", "Museum", "Garden", "Broadcast tower"], "Monuments, temples and theaters"],
"Military": ["Military", "Production", ["Barracks", "City walls", "Upgrade walls", "Stable", "Workshop", "Foundry", "Factory"], "Walls, barracks and a strong garrison"]}
## What every city wants sooner or later, whatever it aims for.
const COMMON = ["Monument", "Granary", "Library", "Workshop", "City walls", "Market", "Temple", "Aqueduct", "Garden", "Smelter", "Barracks", "Harbor", "School", "Watermill", "Theater", "Amphitheater", "Courthouse", "Bank", "University", "Upgrade walls", "Hospital", "Museum", "Factory", "Stock exchange", "Laboratory", "Broadcast tower", "Research lab"]
const LEAVERS = ["Settler", "Colonist", "Hunter-gatherer"]
const STEADY = {"Science": "Fund research", "Culture": "Patronage"}
## A governor spends no more than this share of the treasury on one purchase, and leaves the last coins alone.
const PURSE = 10
const SPARE = 60

## Set while governors give the orders, so that an order of the player can be told from theirs.
static var acting = false

## ---- who runs what
static func colony(sim, c): return sim.Colonies.young(c) or c.has("charter") and sim.Colonies.overseas(c)
## Who runs this city: the name of its governor, "Colony", or nobody.
static func run(c):
 var r = c.get("run", [])
 return r[1] if r and r[0] == c.owner else ""
static func chief(sim, c):
 for g in sim.players[c.owner].get("governors", []): if g.name == run(c): return g
 return null
## "Governor Ada" or "The colonists".
static func title(sim, c): return "The colonists" if run(c) == "Colony" else ("Governor " + run(c) if run(c) else "")

static func focus(sim, c):
 var g = chief(sim, c)
 var k = g.get("focus", "Balanced") if g else c.get("aim", "Balanced")
 return k if FOCI.has(k) else "Balanced"
static func set_focus(sim, c, k):
 var g = chief(sim, c)
 if g: g.focus = k
 else: c.aim = k
 for o in sim.towns(c.owner): if run(o): land(sim, o)

## How many cities a governor can hold: their seat, and one more with every level.
static func reach(sim, g): return 999 if worldly(sim, g) else sim.Governors.level(g)
static func worldly(sim, g): return g.get("place", "") == sim.Governors.world(sim)

static func fit(sim, c): return not sim.Siege.puppet(c) and not c.has("razing") and not c.has("fell") and sim.stage(c) > 0

## The cities that can be ruled from this one: joined to it by roads of any kind, by a merchant on the way between them, or
## from harbor to harbor.
static func joined(sim, f, seat):
 var mine = sim.towns(f.id)
 var links = {}
 for net in sim.Highways.nets(sim, f, "Path"):
  for a in net: links[a.at] = net.map(func(b): return b.at)
 for u in sim.troops(f.id):
  if not u.has("trade") or not links.has(u.trade.from) or not links.has(u.trade.to): continue
  links[u.trade.from].append(u.trade.to)
  links[u.trade.to].append(u.trade.from)
 var ports = mine.filter(func(c): return "Harbor" in c.built).map(func(c): return c.at)
 for at in ports: links[at].append_array(ports)
 var seen = {seat.at: true}
 var todo = [seat.at]
 while todo:
  for at in links.get(todo.pop_front(), []):
   if seen.has(at): continue
   seen[at] = true
   todo.append(at)
 return mine.filter(func(c): return seen.has(c.at))

## Settles who runs what. Called when a turn ends and whenever something about it changes.
static func settle(sim, f):
 var before = {}
 var mine = sim.towns(f.id)
 for c in mine:
  before[c.at] = run(c)
  c.erase("run")
  # The court rules its own city unless a governor sits right there, and what stopped being a colony is a town.
  if c.has("charter") and (not sim.Colonies.overseas(c) or sim.is_capital(c)): c.erase("charter")
 if f.id >= sim.humans: return
 for c in mine: if colony(sim, c) and fit(sim, c): c.run = [f.id, "Colony"]
 var seats = f.get("governors", []).filter(func(g): return g.city >= 0 and sim.Governors.seated(sim, g) and sim.city_at(g.city) != null and sim.city_at(g.city).owner == f.id)
 var held = {}
 for g in seats:
  var c = sim.city_at(g.city)
  held[c.at] = true
  if fit(sim, c) and c.has("given"): c.run = [f.id, g.name]
 for g in seats:
  var n = reach(sim, g) - 1
  if n <= 0: continue
  var seat = sim.city_at(g.city)
  var near = joined(sim, f, seat).filter(func(c): return not held.has(c.at) and not run(c) and c.has("given") and not sim.is_capital(c) and fit(sim, c))
  # Whoever they already ran stays with them, then the nearest.
  near.sort_custom(func(a, b): return [int(before[a.at] != g.name), sim.world.near(a.at, seat.at), a.at] < [int(before[b.at] != g.name), sim.world.near(b.at, seat.at), b.at])
  for c in near.slice(0, n): c.run = [f.id, g.name]
 # The governor of the whole world takes every city left over, unless the player has taken it back.
 var top = sim.Governors.warden(sim, f)
 var taken = 0
 if top != null: for c in mine: if not run(c) and fit(sim, c) and not c.has("kept"):
  c.run = [f.id, top.name]
  taken += int(before[c.at] != top.name)
 if taken > 2: sim.log_event(f.id, "Governor %s runs %d more cities now   ·   they still belong to you with all they make" % [top.name, taken])
 for c in mine:
  if run(c) == before[c.at]: continue
  if run(c): land(sim, c)
  if taken > 2 and run(c) == top.name: continue
  sim.log_event(f.id, "%s runs %s now   ·   it still belongs to you with all it makes" % [title(sim, c), c.name] if run(c) else "%s takes its orders from you again" % c.name, c.at)
 for u in sim.troops(f.id): if u.has("steward") and sim.city_at(u.steward) == null or u.has("steward") and not run(sim.city_at(u.steward)): u.erase("steward")

## The cities a governor runs now, their seat first.
static func cities(sim, f, g):
 var out = sim.towns(f.id).filter(func(c): return run(c) == g.name)
 out.sort_custom(func(a, b): return int(a.at != g.city) < int(b.at != g.city))
 return out

## The player takes a city back into their own hands, or leaves it to its governor again.
static func recall(sim, c):
 c.erase("given")
 c.kept = true
 settle(sim, sim.players[c.owner])
static func hand_over(sim, c):
 c.given = true
 c.erase("kept")
 settle(sim, sim.players[c.owner])
## The governor who would run this city if the player handed it over, or "".
static func taker(sim, c):
 if not fit(sim, c) or run(c): return ""
 var f = sim.players[c.owner]
 for g in f.get("governors", []):
  if g.city < 0 or not sim.Governors.seated(sim, g) or sim.city_at(g.city) == null or sim.city_at(g.city).owner != f.id: continue
  if g.city == c.at: return g.name
  if sim.is_capital(c) or f.governors.any(func(o): return o.city == c.at): continue
  if cities(sim, f, g).filter(func(o): return o.at != g.city).size() < reach(sim, g) - 1 and joined(sim, f, sim.city_at(g.city)).has(c): return g.name
 var top = sim.Governors.warden(sim, f)
 return top.name if top != null else ""
## A colony that stands on its own feet can become an ordinary city, and a city far away can go back to being a colony.
static func charter_bar(sim, c):
 var want = sim.Colonies.lacks(sim, c) if sim.Colonies.young(c) else []
 return "It still needs %s" % " and ".join(want) if want else ""
static func ripen(sim, c):
 if charter_bar(sim, c): return charter_bar(sim, c)
 c.erase("colony")
 c.erase("charter")
 settle(sim, sim.players[c.owner])
 return ""
static func charter(sim, c):
 if not sim.Colonies.overseas(c) or sim.is_capital(c): return "Only a city that began as your colony can become one again"
 c.charter = true
 settle(sim, sim.players[c.owner])
 return ""

## ---- the work of a city
## People work the land for what the city aims at.
static func land(sim, c):
 var k = FOCI[focus(sim, c)][1]
 if sim.at_hand(c, "Wood") + sim.at_hand(c, "Stone") < 4 and c.pop > 1 and k == "Balanced": k = "Production"
 if c.get("focus", "") == k: return
 c.focus = k
 sim.work_cache.clear()
 sim.shifts.clear()

## One turn of a city that runs itself, before its industry is spent.
static func tend(sim, c):
 acting = true
 work(sim, c)
 widen(sim, c)
 acting = false

## Land with something on it worth having is bought from a full purse, before the borders reach it by themselves.
static func widen(sim, c):
 var f = sim.players[c.owner]
 if f.get("thrift", false) or f.get("shopped", -1) == sim.turn or c.owner != sim.active or not sim.has("Currency", f): return
 for i in sim.border_choices(c):
  if sim.shown_res(sim.world.tiles[i]) == "" and not sim.world.tiles[i].has("natural_id"): continue
  var cost = sim.land_price(c, i)
  if f.stock.Gold - cost < SPARE or cost * PURSE > f.stock.Gold: continue
  if sim.buy_land(c, i):
   f.shopped = sim.turn
   sim.log_event(f.id, "%s bought land for %s   ·   %d gold" % [title(sim, c), c.name, cost], i)
  return

static func work(sim, c):
 land(sim, c)
 # Steady work goes on only while there is nothing better to do.
 var idle = c.job in sim.Projects.STEADY
 if c.job and not idle: return shop(sim, c)
 var k = choose(sim, c)
 if k:
  if idle: c.job = ""
  # A site is chosen before the order is written down, as a player would.
  if k in sim.Works.PAIRS and k not in sim.Instead.broken(c):
   var spots = sim.Works.building_sites(sim, c, k)
   if spots: sim.set_site(c, k, spots[0])
  if not sim.enqueue(k, c) and idle: c.job = ""
 # With nothing left to build, a project of the newest kind is worth more than steady work.
 if not c.job:
  var big = sim.Projects.pick(sim, c, focus(sim, c))
  if big and sim.enqueue(big, c): return shop(sim, c)
  var steady = STEADY.get(focus(sim, c), "Coin wealth")
  for j in [steady, "Coin wealth", "Fund research", "Patronage"]:
   if sim.allowed(j, c) and sim.enqueue(j, c): return
  return
 shop(sim, c)

## A governor may pay for work that would take long, within reason.
static func shop(sim, c):
 var f = sim.players[c.owner]
 if f.get("thrift", false) or not c.job or c.job in sim.Projects.STEADY or run(c) == "Colony" and not c.has("charter"): return
 var cost = sim.gold_cost(c.job, c)
 if f.stock.Gold - cost < SPARE or cost * PURSE > f.stock.Gold or f.get("shopped", -1) == sim.turn: return
 if sim.city_cost(c, c.job) - sim.progress(c) < 3 * maxi(1, sim.income(c)[1]): return
 var k = c.job
 if sim.buy_check(c, k) == "" and sim.buy(c, k):
  f.shopped = sim.turn
  sim.log_event(f.id, "%s bought %s for %s   ·   %d gold" % [title(sim, c), sim.title(sim.order_name(k)).to_lower(), c.name, cost], c.at)

static func open(sim, c, k): return (k in sim.BUILD or k in sim.UNITS or "@" in k) and k not in sim.WONDERS and k not in LEAVERS and sim.can_queue(k, c)

## A wonder that this city could finish in good time and that no city of its people has begun.
static func wonder(sim, c):
 if c.has("colony") or c.built.size() < 5: return ""
 var under = sim.towns(c.owner).map(func(o): return o.job)
 var best = ""
 var least = 24.0 * maxi(1, sim.income(c)[1])
 for k in sim.WONDERS:
  if k in under or sim.wonders.has(k) or not sim.can_queue(k, c) or sim.Scenario.reserved(sim, k): continue
  var cost = float(sim.city_cost(c, k))
  if cost < least and sim.place_choice(c, k) >= 0:
   least = cost
   best = k
 return best

static func guards(sim, c): return sim.troops(c.owner).filter(func(u): return u.get("steward", -1) == c.at and sim.Muster.fighter(sim, u.kind))
static func want_guards(sim, c):
 var f = sim.players[c.owner]
 return 1 + (2 if focus(sim, c) == "Military" else 0) + int(not f.war.is_empty()) + int(near_foe(sim, c) != null)

## The next piece of work, or nothing when only steady work is left.
static func choose(sim, c):
 var f = sim.players[c.owner]
 var aim = focus(sim, c)
 if sim.nomadic(c):
  var fields = sim.improve_sites(c, "Farm") if sim.has("Agriculture") else []
  if fields and open(sim, c, "Farm@%d" % fields[0]): return "Farm@%d" % fields[0]
 # A young colony lives by its route home.
 if sim.Colonies.young(c) and not sim.Colonies.supplied(sim, c) and open(sim, c, "Merchant") and not sim.troops(f.id).any(func(u): return u.kind == "Merchant" and not u.has("trade")): return "Merchant"
 for k in sim.Instead.broken(c): if open(sim, c, k): return k
 for i in sim.territory(c):
  var k = "%s@%d" % [sim.world.tiles[i].get("broken", ""), i]
  if k[0] != "@" and open(sim, c, k): return k
 var army = guards(sim, c)
 if army.size() < want_guards(sim, c) and (c.built.size() > 1 or near_foe(sim, c) != null):
  var best = sim.Muster.pick(sim, f, c, army, ["Land", "Siege"])
  if best and open(sim, c, best): return best
 if c.pop >= 2 and (sim.turn + c.at) % 2 == 0:
  var way = sim.ai_improvement(c)
  if way and open(sim, c, way): return way
 for k in FOCI[aim][2]: if open(sim, c, k): return k
 if aim == "Gold" and open(sim, c, "Merchant") and sim.Trade.running(sim, f).size() < sim.Trade.capacity(sim, f) and not sim.troops(f.id).any(func(u): return u.kind == "Merchant" and not u.has("trade")): return "Merchant"
 # Every city keeps a merchant of its own on the road while there is room for one more route.
 if c.built.size() > 3 and not hauls(sim, c) and open(sim, c, "Merchant") and sim.Trade.running(sim, f).size() < sim.Trade.capacity(sim, f) and not sim.troops(f.id).any(func(u): return u.kind == "Merchant" and not u.has("trade")): return "Merchant"
 for k in COMMON: if open(sim, c, k): return k
 var great = wonder(sim, c)
 if great: return great
 var rest = sim.ai_improvement(c)
 return rest if rest and open(sim, c, rest) else ""

## ---- its troops
## Whether this unit serves a city that runs itself, and an order of the player that takes it back.
static func serves(u): return u.has("steward")
static func touch(u):
 if not acting: for k in ["beat", "roam"]: u.erase(k)
 if acting or not u.has("steward"): return
 u.erase("steward")
 u.own_hand = true
static func enlist(sim, u, c):
 u.steward = c.at
 u.erase("own_hand")
 u.erase("path")
## Where a unit of the player's could be handed over: the self-run city it stands in, or whose land it stands on.
static func lord(sim, u):
 for c in sim.towns(u.owner): if run(c) and (c.at == u.at or u.at in sim.territory(c)): return c
 return null
static func can_enlist(sim, u): return sim.Muster.fighter(sim, u.kind) and sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege", "Sea"] and lord(sim, u) != null

## The nearest danger to a city: beasts and barbarians by its land, or troops of a people it is at war with.
static func near_foe(sim, c):
 var f = sim.players[c.owner]
 var best = null
 var top = 4.6
 for b in sim.beasts:
  if not f.vision.has(b.at) or not sim.Hordes.ours(b) and (sim.Wildlife.KINDS[b.kind][5] == "flee" or sim.world.near(c.at, b.at) > 2.5): continue
  if sim.world.near(c.at, b.at) < top:
   top = sim.world.near(c.at, b.at)
   best = b
 for v in sim.units:
  if v.owner in f.war and f.vision.has(v.at) and sim.world.near(c.at, v.at) < top:
   top = sim.world.near(c.at, v.at)
   best = v
 return best

## Called as the turn of a people ends, while its troops still have their moves.
static func act(sim, f):
 if f.id >= sim.humans: return
 settle(sim, f)
 acting = true
 for c in sim.towns(f.id):
  if not run(c): continue
  # Whoever was left to hold such a city goes on holding it under its governor.
  for u in sim.troops(f.id): if u.at == c.at and u.get("fortified", false) and not u.has("steward") and not u.has("own_hand") and can_enlist(sim, u): enlist(sim, u, c)
  var marks = sim.bombard_targets(c)
  if marks: sim.bombard(c, marks[0])
  var foe = near_foe(sim, c)
  var men = guards(sim, c)
  # Old arms are changed for new ones when the purse is full, one unit a turn.
  if not f.get("thrift", false) and f.get("shopped", -1) != sim.turn: for u in men:
   var due = sim.upgrade_price(u)
   if due <= 0 or due * PURSE > f.stock.get("Gold", 0) or sim.upgrade_check(u): continue
   sim.upgrade(u)
   f.shopped = sim.turn
   break
  # One always stays within the walls. The best hurt takes that place.
  men.sort_custom(func(a, b): return [int(a.at != c.at), a.hp, a.uid] < [int(b.at != c.at), b.hp, b.uid])
  for j in men.size():
   if men[j] in sim.units and men[j].mp > 0: command(sim, f, c, men[j], foe if foe != null and (foe in sim.units or foe in sim.beasts) else null, j == 0)
 trade(sim, f)
 for u in sim.troops(f.id):
  if u not in sim.units: continue
  if u.has("beat"): patrol(sim, f, u)
  elif u.has("roam"): explore(sim, f, u)
 oversee(sim, f)
 acting = false

## ---- worlds, stations, stars and galaxies
## What each aim means for people who live beyond the home world, and the yields its works are chosen for.
const FAR = {"Balanced": "Balanced", "Growth": "Food", "Industry": "Production", "Gold": "Gold", "Science": "Science", "Culture": "Balanced", "Military": "Production"}
const WANTS = {"Balanced": ["food", "prod", "sch", "Gold", "Components"], "Growth": ["food"], "Industry": ["prod", "Components", "Steel", "Aluminium", "Iron", "Copper"], "Gold": ["Gold"], "Science": ["sch"], "Culture": ["culture"], "Military": ["Components"]}
const ARMS = ["Orbital shipyard", "Stellar shipyard", "Galactic shipyard", "Fleet academy", "War college", "Orbital battery", "Bastion", "Void bastion", "Deflector array"]

## Whether the player leaves a place beyond the home world to its governor, and who that is.
static func far_chief(sim, f, place):
 if not f.has("realm") or f.realm.get("kept", {}).has(place) or sim.Realms.home(sim, place): return null
 var g = sim.Governors.over(sim, f, place)
 return g if g != null and sim.Governors.seated(sim, g) else null
static func far_keep(sim, f, place, on):
 if not f.realm.has("kept"): f.realm.kept = {}
 if on: f.realm.kept[place] = true
 else: f.realm.kept.erase(place)

## A colony beyond the home world runs itself from its first day, as one across the sea does. The player can take it into
## their own hands once there is a government to rule it and a way for orders to reach it.
static func far_self(sim, f, place): return f.has("realm") and f.realm.get("selfrun", {}).has(place) and not sim.Realms.home(sim, place) and far_chief(sim, f, place) == null and not f.realm.get("kept", {}).has(place)
static func far_new(f, place):
 if not f.realm.has("selfrun"): f.realm.selfrun = {}
 f.realm.selfrun[place] = {"focus": "Balanced"}
static func far_joined(sim, f, place):
 var R = sim.Realms
 if R.state(f).fleet.any(func(s): return s.has("route") and place in [s.route.a, s.route.b]): return true
 return R.stands(f, place).any(func(k): return "gate" in k.to_lower() or "relay" in k.to_lower() or k == "Regional capital")
static func hold_bar(sim, f, place): return "Needs a government first" if not f.gov else ("" if far_joined(sim, f, place) else "Needs a trade route, a gate or a relay that joins it to the rest of your realm")
static func far_hold(sim, f, place, mine):
 if mine and hold_bar(sim, f, place): return hold_bar(sim, f, place)
 if not mine and not f.realm.get("selfrun", {}).has(place): far_new(f, place)
 far_keep(sim, f, place, mine)
 return ""

## Fleets sent hunting look for the enemy by themselves, fight where the odds are good, and draw back to mend.
static func hunt(sim, f):
 if not f.has("realm"): return
 var A = sim.Armada
 for s in f.realm.fleet.duplicate():
  if not s.get("hunt", false) or s not in f.realm.fleet or s.to or s.get("spent", -1) == sim.turn or not A.warship(sim, s): continue
  var here = A.hostile(sim, f, s)
  if s.unit.hp < 45:
   var yards = A.places(sim, s.scale, s.at).filter(func(k): return k != s.at and A.YARD[s.scale] in sim.Realms.stands(f, k))
   if A.YARD[s.scale] not in sim.Realms.stands(f, s.at) and yards and A.send_check(sim, f, s, yards[0]) == "": A.send(sim, f, s, yards[0])
   continue
  var close = here.filter(func(k): return A.strike_check(sim, f, s, k) == "")
  if close:
   A.strike(sim, f, s, close[0])
   continue
  here.sort_custom(func(a, b): return A.where(sim, s.scale, a).distance_to(A.where(sim, s.scale, s.at)) < A.where(sim, s.scale, b).distance_to(A.where(sim, s.scale, s.at)))
  for k in here.slice(0, 4): if A.send_check(sim, f, s, k) == "":
   A.send(sim, f, s, k, true)
   break

static func oversee(sim, f):
 hunt(sim, f)
 if f.id < sim.humans and f.has("realm") and f.has("space"): for place in f.realm.get("selfrun", {}).keys():
  if far_self(sim, f, place) and sim.Realms.footing(sim, f, sim.Heavens.scale_of(sim, place), place) == "": govern(sim, f, f.realm.selfrun[place], place)
 if not f.has("realm") or not f.has("space") or not f.get("governors", []).any(func(g): return g.has("place") and not worldly(sim, g)): return
 var all = sim.Realms.stations(f).keys()
 for k in sim.Heavens.places(sim, f): if k not in all: all.append(k)
 for place in all:
  var g = far_chief(sim, f, place)
  if g: govern(sim, f, g, place)

static func govern(sim, f, g, place):
 var R = sim.Realms
 var scale = sim.Heavens.scale_of(sim, place)
 var aim = g.get("focus", "Balanced")
 if not FOCI.has(aim): aim = "Balanced"
 # A change of aim is passed on once. What the player sets there afterwards stands.
 if sim.Townships.lived(sim, f, scale, place):
  if not g.has("told"): g.told = {}
  if g.told.get(place, "") != aim:
   g.told[place] = aim
   sim.Townships.set_focus(sim, f, scale, place, FAR[aim])
 # Merchants who wait here are sent where they earn most.
 for s in R.state(f).fleet:
  if s.at != place or s.to or not R.trader(s) or s.has("route") or s.scale != scale: continue
  var best = ""
  var most = 0
  for k in R.markets(sim, f, s):
   if R.route_check(sim, f, s, k): continue
   var n = 0
   for e in [R.cargo(sim, f, s.at, k), R.cargo(sim, f, k, s.at)]: for m in e: n += e[m]
   if n > most:
    most = n
    best = k
  if best: R.open_route(sim, f, s, best)
 # Whatever the player has ordered here comes first.
 for ground in [false, true]:
  if R.lane(f, place, ground): continue
  var k = far_choice(sim, f, scale, place, aim, ground)
  if k == "": continue
  if R.STRUCTURES.has(k): R.build(sim, f, k, place)
  elif R.PROJECTS.has(k): R.begin(sim, f, k, place)
  else: R.ship(sim, f, k, place, scale)

static func far_choice(sim, f, scale, place, aim, ground):
 var R = sim.Realms
 var spare = {}
 for m in R.CHARGE:
  var pw = R.lines(sim, f, m)
  spare[m] = pw[0] - pw[1]
 var best = ""
 var top = -INF
 for k in R.STRUCTURES:
  var row = R.STRUCTURES[k]
  if row[0] != scale or sim.Groundworks.on(sim, k, place) != ground: continue
  if R.build_check(sim, f, k, place) != "": continue
  var drawn = R.draw(k)
  if drawn > 0 and spare.get(R.money(scale), 0) < drawn: continue
  var n = -0.6 * row[2]
  for m in row[5]: n += row[5][m] * (1.0 if m in WANTS[aim] else 0.3)
  if aim == "Military" and k in ARMS: n += 12.0
  if aim == "Culture" and "influence" in row[6]: n += 12.0
  if n > top:
   top = n
   best = k
 if best or ground: return best
 # With nothing left to raise: ships to guard the place, a merchant of its own, then work that can be done again.
 var fleet = R.state(f).fleet.filter(func(s): return s.at == place)
 if sim.Armada.YARD[scale] in R.stands(f, place) and fleet.filter(func(s): return sim.Armada.warship(sim, s)).size() < (3 if aim == "Military" else 1):
  var kinds = R.ships(sim, f, scale).filter(func(k): return sim.Armada.spec(sim, k)[2] > 0 and not sim.Armada.HIRE.has(k) and R.ship_check(sim, f, k, place, scale) == "" and R.dues(sim, f, k, place) == "")
  if kinds: return kinds.back()
 var hauler = sim.Armada.newest(sim, f, "Merchant", scale)
 if hauler == "": hauler = sim.Armada.TRADERS[scale]
 if not R.state(f).fleet.any(func(s): return R.trader(s) and (s.at == place or s.has("route") and place in [s.route.a, s.route.b])) and R.ship_check(sim, f, hauler, place, scale) == "" and R.dues(sim, f, hauler, place) == "": return hauler
 for k in R.PROJECTS: if R.PROJECTS[k][0] == scale and R.PROJECTS[k][8] and R.PROJECTS[k][6].keys().any(func(m): return m not in ["ignite", "forge", "birth", "dispel"]) and R.project_check(sim, f, k, place) == "": return k
 return ""

## ---- trade
## Whether a trade route sets out from this city.
static func hauls(sim, c): return sim.troops(c.owner).any(func(u): return u.has("trade") and u.trade.from == c.at)
## A governor sees to the merchants of their city: those whose route starts there and those who wait in it. When a route ends
## the merchant comes home and is sent out again to the best market.
static func trade(sim, f):
 for u in sim.troops(f.id):
  if u.kind != "Merchant" or u.has("own_hand"): continue
  if not u.has("steward"):
   var c = sim.city_at(u.trade.from if u.has("trade") else u.at)
   if c != null and c.owner == f.id and run(c): u.steward = c.at
  if not u.has("steward") or u.has("trade") or u.mp <= 0: continue
  if u.at != u.steward and sim.Trade.running(sim, f).size() < sim.Trade.capacity(sim, f):
   u.path = sim.find_path(u, u.steward)
   sim.follow(u)
  if u in sim.units and u.mp > 0: sim.Trade.ai_route(sim, u)

## ---- patrols and scouts, anywhere, with or without a governor
## Fighters can walk a beat. They keep to the unbroken stretch of their own land they stand on, roam it and fight whoever
## comes there or right up to it. Scouts can be sent out to find the rest of the world. Neither asks for orders again.
static func can_patrol(sim, u): return sim.Muster.fighter(sim, u.kind) and sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege", "Sea"] and sim.world.tiles[u.at].owner == u.owner and not scout(sim, u)
static func scout(sim, u): return u.kind != "Hunter-gatherer" and sim.Warfare.arm(u.kind) == "Scouts"
static func begin(sim, u, k):
 touch(u)
 u.erase("steward")
 for e in ["path", "fortified", "own_hand"]: u.erase(e)
 u[k] = u.at
 acting = true
 if k == "beat": patrol(sim, sim.players[u.owner], u)
 else: explore(sim, sim.players[u.owner], u)
 acting = false

## The unbroken land of one people round a tile.
static func ground(sim, at, owner):
 var out = {at: true}
 var todo = [at]
 while todo:
  for i in sim.world.tiles[todo.pop_back()].adj:
   if not out.has(i) and sim.world.tiles[i].owner == owner:
    out[i] = true
    todo.append(i)
 return out

## Whoever threatens that land, nearest to the unit first.
static func intruder(sim, f, u, land):
 var by = func(i): return land.has(i) or sim.world.tiles[i].adj.any(func(j): return land.has(j))
 var foes = sim.beasts.filter(func(b): return f.vision.has(b.at) and by.call(b.at) and (sim.Hordes.ours(b) or sim.Wildlife.KINDS[b.kind][5] != "flee" and sim.world.near(u.at, b.at) < 2.5))
 foes += sim.units.filter(func(v): return v.owner in f.war and f.vision.has(v.at) and by.call(v.at) and sim.city_at(v.at) == null)
 return foes.reduce(func(a, b): return b if a == null or sim.world.near(u.at, b.at) < sim.world.near(u.at, a.at) else a, null)

static func patrol(sim, f, u):
 if sim.world.tiles[u.beat].owner != f.id:
  if sim.world.tiles[u.at].owner != f.id:
   u.erase("beat")
   sim.log_event(f.id, "%s has lost the land it patrolled and waits for orders" % sim.unit_name(u), u.at)
   return
  u.beat = u.at
 var land = ground(sim, u.beat, f.id)
 var sea = sim.UNITS[u.kind][7] == "Sea"
 for n in 12:
  if u not in sim.units or u.mp <= 0: return
  var foe = intruder(sim, f, u, land)
  if sim.Warfare.ready(sim, u) and (foe == null or u.hp < 75):
   sim.Warfare.promote(sim, u, sim.Warfare.offers(sim, u)[0])
   continue
  # The badly hurt stay where they are, dig in and mend.
  if u.hp < 45:
   if not u.get("fortified", false): sim.fortify(u)
   return
  if foe != null and strike(sim, u, foe): continue
  var goal = foe.at if foe != null else u.get("leg", -1)
  if foe == null and (goal == u.at or not land.has(goal) or u.get("leg_due", 0) <= sim.turn):
   # The next corner of the land to look at: far from here, and another one each time.
   var spots = land.keys().filter(func(i): return i != u.at and sim.world.tiles[i].water == sea and sim.passable(u, i) and sim.city_at(i) == null and sim.unit_at(i) == null)
   if spots.is_empty(): return
   var luck = func(i): return minf(sim.world.near(u.at, i), 5.0) + absi(hash([u.uid, sim.turn, n, i])) % 50 * 0.1
   goal = spots.reduce(func(a, b): return b if luck.call(b) > luck.call(a) else a)
   u.leg = goal
   u.leg_due = sim.turn + 6
  var hop = sim.approach(u, goal)
  if hop < 0 or sim.beast_at(hop) != null or sim.unit_at(hop) != null:
   u.erase("leg")
   if foe != null: return
   continue
  var was = u.at
  sim.step(u, hop)
  if u in sim.units and u.at == was: return

static func explore(sim, f, u):
 if u.hp < 40:
  if not u.get("fortified", false): sim.fortify(u)
  return
 if sim.Warfare.ready(sim, u): sim.Warfare.promote(sim, u, sim.Warfare.offers(sim, u)[0])
 sim.Rival.explore(sim, f, u)
 if u not in sim.units or u.mp <= 0: return
 # Nothing new close by: the nearest edge of the known world that a road leads to.
 var w = sim.world
 var rim = f.seen.keys().filter(func(i): return i != u.at and w.tiles[i].water == w.tiles[u.at].water and w.tiles[i].kind != "Mountains" and w.tiles[i].adj.any(func(j): return not f.seen.has(j)))
 rim.sort_custom(func(a, b): return w.near(a, u.at) < w.near(b, u.at))
 for i in rim.slice(0, 8):
  var hop = sim.approach(u, i)
  if hop < 0 or sim.unit_at(hop) != null or sim.beast_at(hop) != null: continue
  u.trail = i
  u.trail_due = sim.turn + 14
  sim.step(u, hop)
  if u in sim.units and u.mp > 0: sim.Rival.explore(sim, f, u)
  return
 u.erase("roam")
 sim.log_event(f.id, "%s has seen all it can reach and waits for orders" % sim.unit_name(u), u.at)

static func strike(sim, u, foe):
 if foe in sim.beasts:
  if sim.world.near(u.at, foe.at) > sim.UNITS[u.kind][3] + 0.44: return false
  return sim.Wildlife.strike(sim, u, foe) == ""
 var mark = sim.prey(u, foe.at)
 return mark != null and not mark.has("pop") and not mark.has("label") and sim.attack(u, mark, false) == ""

static func command(sim, f, c, u, foe, keeper):
 if sim.Warfare.ready(sim, u) and (foe == null or u.hp < 75):
  sim.Warfare.promote(sim, u, sim.Warfare.offers(sim, u)[0])
  return
 var sea = sim.UNITS[u.kind][7] == "Sea"
 if foe != null and u.hp >= 50:
  if strike(sim, u, foe): return
  if not keeper and not sea:
   var hop = sim.approach(u, foe.at)
   if hop >= 0 and hop != foe.at and sim.beast_at(hop) == null and sim.unit_at(hop) == null:
    sim.step(u, hop)
    if u in sim.units and u.mp > 0 and (foe in sim.units or foe in sim.beasts): strike(sim, u, foe)
    return
 # The keeper, the hurt and whoever strayed go home. The others walk the borders.
 if keeper or u.hp < 70 or not sim.territory(c).has(u.at):
  if u.at != c.at:
   var hop = sim.approach(u, c.at) if not sea else -1
   if hop >= 0 and sim.beast_at(hop) == null and (sim.unit_at(hop) == null or hop == c.at and sim.unit_at(hop).owner != f.id): sim.step(u, hop)
   if u in sim.units and u.at != c.at and u.hp < 70 and u.mp > 0: sim.fortify(u)
  elif not u.get("fortified", false): sim.fortify(u)
  return
 var ways = sim.world.tiles[u.at].adj.filter(func(i): return sim.can_move(u, i) and sim.unit_at(i) == null and sim.city_at(i) == null and sim.beast_at(i) == null and sim.world.tiles[i].owner == f.id and sim.world.near(i, c.at) < 3.5)
 if ways: sim.step(u, ways[(u.uid * 7 + sim.turn) % ways.size()])
