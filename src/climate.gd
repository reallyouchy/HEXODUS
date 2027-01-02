extends RefCounted
## A warming world. Each people's industry leaves a carbon footprint; together they warm the planet. Warmth feeds
## storms and lifts the sea over low coasts, tile by tile, until sea walls hold it or the world is cooled again.
## Late discoveries let a people draw the heat back out of the sky and calm its own weather.
const Epochs = preload("res://src/epochs.gd")
const MOST = 6.0  # degrees at which the meter is full
const BASE = 14.0  # average temperature of an unspoilt world
const START = 0.6  # degrees before the first tile can flood
const WALL = "Sea wall"
## Hazards that feed on heat. The rest come from the rock below, or from the sky.
const FED = ["Flood", "Hurricane", "Drought", "Wildfire", "Tornado", "Sandstorm", "Locusts", "Blizzard"]
## key: [name, which is also a city project, discovery, gold each turn for those who rent it, what it does]
const WORKS = {
"cooling": ["Atmospheric cooling", "Climate Control", 12, "Puts the climate in your hands: the world moves 0.03° a turn toward the warmth you choose in the Environment menu, twice that with Planetary Engineering"],
"shield": ["Weather control", "Climate Control", 10, "Choose the weather over your land in the Environment menu: calm skies, or rain on time"]}

static func meter(sim): return clampf(sim.society.warming / MOST, 0.0, 1.0)
## How hard the sea presses on low coasts, in degrees: the warmth itself, and the water of the melted caps.
static func tide(sim): return heat(sim) + Epochs.PUSH * Epochs.melted(sim)
static func sea_level(sim): return heat(sim) * 0.4 + Epochs.HELD * Epochs.melted(sim) + minf(0.0, Epochs.book(sim).nature) * Epochs.LOW
static func fury(sim): return 1.0 + 0.35 * sim.society.warming
## A people that has finished the project of that name has it for good. The other rulers rent theirs by the turn.
static func running(sim, f, k): return f != null and (WORKS[k][0] in f.projects or f.get("climate", {}).get(k, false) and sim.has(WORKS[k][1], f))

static func cool(sim, f):
 var pull = 0.06 if sim.has("Planetary Engineering", f) else 0.03
 if Epochs.commands(sim, f): Epochs.steer(sim, f, pull)
 else: sim.society.warming = maxf(0.0, sim.society.warming - pull)
## The warmth the sea answers to: what industry added, and what the keepers of the climate have set.
static func heat(sim): return sim.society.warming + Epochs.tuned(sim)

## How warm the world must be before the sea can take a tile, or INF for one that is safe.
static func need(sim, i):
 var w = sim.world
 var t = w.tiles[i]
 if t.water or t.kind != "Plains" or t.has("shelf") or t.has("natural_id") or t.get("navigable", false): return INF
 if not t.adj.any(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake" and w.tiles[a].bio != "Sea ice"): return INF
 var v = START + 4.6 * smoothstep(0.02, 0.1, t.height) + 0.4 * float(absi(hash([w.world_seed, i, "sea"])) % 100) / 100.0
 if t.form in ["Delta", "Valley"] or t.bio in ["Marsh", "Swamp", "Wetland", "Bog"]: v -= 0.6
 # Land behind a drowned shore stands a little higher.
 if t.adj.any(func(a): return w.tiles[a].has("dry")): v += 1.3
 return maxf(START, v)

static func walled(sim, i):
 var w = sim.world
 return w.tiles[i].improvement == WALL or w.tiles[i].adj.any(func(a): return w.tiles[a].improvement == WALL)

static func at_risk(sim, i, more = 0.0): return not sim.world.tiles[i].get("domed", false) and not walled(sim, i) and need(sim, i) <= tide(sim) + more

static func play_round(sim):
 var w = sim.world
 sim.Terraform.mark(sim)
 Epochs.play_round(sim)
 var air = sim.society
 for f in sim.players:
  for k in WORKS:
   if f.id >= sim.humans and sim.has(WORKS[k][1], f):
    if not f.has("climate"): f.climate = {}
    f.climate[k] = air.warming > (2.6 if k == "cooling" else 1.5) and f.stock.Gold > 80
   # Someone who rented it in an older save keeps it.
   elif f.id < sim.humans and f.get("climate", {}).get(k, false):
    f.climate.erase(k)
    if WORKS[k][0] not in f.projects: f.projects.append(WORKS[k][0])
   if not running(sim, f, k): continue
   if WORKS[k][0] in f.projects:
    if k == "cooling": cool(sim, f)
    continue
   if f.stock.Gold < WORKS[k][2]:
    f.climate[k] = false
    sim.log_event(f.id, WORKS[k][0] + " has stopped   ·   the treasury is empty")
    continue
   f.stock.Gold -= WORKS[k][2]
   if k == "cooling": cool(sim, f)
 if sim.turn % 3 == 0:
  var log_ = sim.options.get("heat_log", [])
  log_.append(snappedf(air.warming, 0.001))
  if log_.size() > 160: log_ = range(0, log_.size(), 2).map(func(k): return log_[k])
  sim.options.heat_log = log_
 # Dry land comes back when the sea falls, two tiles a turn at most.
 var back = 0
 var changed = false
 var due = []
 var fresh = []
 for i in w.tiles.size():
  var t = w.tiles[i]
  if t.has("dry"):
   if back < 2 and tide(sim) < t.dry.need - 0.25 and sim.unit_at(i) == null:
    surface(sim, i)
    back += 1
    changed = true
   continue
  if t.water or t.kind != "Plains": continue
  if t.has("sinking"):
   if not at_risk(sim, i): t.erase("sinking")
   elif sim.turn >= t.sinking: due.append(i)
  elif heat(sim) >= START and at_risk(sim, i) and sim.post_at(i) == null: fresh.append(i)
 # The sea warns before it comes: a few tiles at a time, and longer for a city.
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([w.world_seed, sim.turn, "rising"])
 var warned = {}
 for n in mini(fresh.size(), maxi(1, ceili(air.warming * 2.5 * w.tiles.size() / 2562.0))):
  var i = fresh.pop_at(rng.randi() % fresh.size())
  var c = sim.city_at(i)
  w.tiles[i].sinking = sim.turn + (12 if c else 6)
  if c and c.owner < sim.players.size(): sim.log_event(c.owner, "%s will be lost to the sea in 12 turns   ·   build a sea wall beside it" % c.name, i)
  elif w.tiles[i].owner >= 0 and w.tiles[i].owner < sim.players.size(): warned[w.tiles[i].owner] = warned.get(w.tiles[i].owner, []) + [i]
 for id in warned: sim.log_event(id, "Rising seas will flood %d of your tiles in 6 turns   ·   build sea walls" % warned[id].size(), warned[id][0])
 for i in due:
  drown(sim, i)
  changed = true
 if changed: settle(sim)

const GONE = ["heritage", "crater", "burnt", "ashfall", "urban", "building", "road", "flooded", "oasis", "cliff", "haven", "sinking", "ill", "burning", "parched", "levee", "floodwall", "stripped", "reserve", "struck"]
## Takes away everything that stands on a tile, before the ground under it changes for good.
static func strip(sim, i, how = "drowned by the rising sea", word = "is under the sea"):
 var t = sim.world.tiles[i]
 var c = sim.city_at(i)
 for o in sim.cities:
  for k in o.get("sites", {}).keys(): if o.sites[k] == i: lose_work(sim, o, k, how)
  if o.has("urban"): o.urban.erase(i)
  if o.job.ends_with("@%d" % i): o.job = ""
  if o.has("queue"): o.queue = o.queue.filter(func(k): return not k.ends_with("@%d" % i))
 if c: lose_city(sim, c, how, word)
 for k in GONE: t.erase(k)
 if t.has("wonder"): t.wonder = ""
 sim.beasts = sim.beasts.filter(func(b): return b.at != i)
 for u in sim.units.duplicate():
  if u.at != i or sim.UNITS[u.kind][7] == "Sea": continue
  var to = refuge(sim, u.owner, i)
  if to >= 0: u.at = to
  else:
   sim.units.erase(u)
   sim.log_event(u.owner, sim.unit_name(u) + " was lost with the ground it stood on", i)

## The sea closes over a tile and everything on it.
static func drown(sim, i, how = "drowned by the rising sea", word = "is under the sea"):
 var w = sim.world
 var t = w.tiles[i]
 var c = sim.city_at(i)
 var had = t.improvement
 var owner = t.owner
 var floor_ = -0.05
 for a in t.adj: if w.tiles[a].kind == "Shallow ocean": floor_ = maxf(floor_, w.tiles[a].get("base", floor_))
 var keep = {"need": need(sim, i)}
 for k in ["kind", "bio", "res", "river", "height", "base", "form", "rug", "outlet", "wet"]: if t.has(k): keep[k] = t[k]
 strip(sim, i, how, word)
 t.merge({"kind": "Shallow ocean", "bio": "Shallow ocean", "res": "", "river": -1, "height": 0.0, "base": floor_, "form": "", "water": true, "improvement": "", "rug": 0.012, "outlet": ""}, true)
 t.dry = keep
 sim.society.changed.append(i)
 if c == null and owner >= 0 and owner < sim.players.size(): sim.log_event(owner, "The sea has taken %s" % ("your " + had.to_lower() if had else "a tile of your coast"), i)

## The nearest free dry land, on ground the sea will not reach if there is any.
static func refuge(sim, owner, i):
 var w = sim.world
 var any = -1
 for a in w.patch(i, 4):
  var t = w.tiles[a]
  if a == i or w.waterway(a) or t.kind in ["Mountains", "Volcano"] or w.barred(a) or sim.beast_at(a) or sim.post_at(a): continue
  var other = sim.unit_at(a)
  var town = sim.city_at(a)
  if other == null and (town == null or town.owner == owner):
   if not at_risk(sim, a, 1.0): return a
   if any < 0: any = a
 return any

static func lose_work(sim, c, k, how = "drowned by the rising sea"):
 c.built.erase(k)
 c.sites.erase(k)
 c.get("desks", {}).erase(k)
 if k in sim.WONDERS and sim.wonders.has(k):
  sim.wonders[k] = -2
  for f in sim.players: sim.log_event(f.id, "The %s is gone   ·   %s" % [k, how])

## A city goes under. Its people carry off what they can and find a home elsewhere.
static func lose_city(sim, c, how = "drowned by the rising sea", word = "is under the sea"):
 var f = sim.players[c.owner] if c.owner < sim.players.size() else null
 for k in c.built.duplicate(): if k in sim.WONDERS: lose_work(sim, c, k, how)
 if f: sim.carry_off(c)
 sim.Strata.town_fell(sim, c, how)
 for j in c.get("urban", []): sim.world.tiles[j].erase("urban")
 sim.cities.erase(c)
 for u in sim.units: if u.supply == c.at: u.supply = -1
 if f == null: return
 f.works.append_array(c.works)
 var homes = sim.towns(f.id)
 homes.sort_custom(func(a, b): return sim.world.near(a.at, c.at) < sim.world.near(b.at, c.at))
 if homes:
  var folk = maxi(1, int(c.pop / 2.0))
  for n in folk:
   var o = homes[n % mini(3, homes.size())]
   o.pop += 1
  sim.log_event(f.id, "%s %s   ·   %d residents fled to other cities" % [c.name, word, folk], c.at)
 else:
  var to = refuge(sim, f.id, c.at)
  if to >= 0:
   sim.spawn(f.id, "Settler", to)
   sim.log_event(f.id, "%s %s   ·   its survivors look for a new home" % [c.name, word], to)
 for o in sim.players: if o.id != f.id and c.at in o.seen: sim.log_event(o.id, "%s %s" % [c.name, word])

static func surface(sim, i):
 var t = sim.world.tiles[i]
 for k in t.dry: if k != "need": t[k] = t.dry[k]
 t.water = false
 t.improvement = ""
 t.erase("dry")
 for u in sim.units.duplicate(): if u.at == i and sim.UNITS[u.kind][7] == "Sea": sim.units.erase(u)
 sim.society.changed.append(i)
 if t.owner >= 0 and t.owner < sim.players.size(): sim.log_event(t.owner, "The sea has fallen back and a drowned tile is dry again", i)

## Everything worked out from the shape of the land has to be worked out again.
static func settle(sim):
 sim.world.restore()
 sim.work_cache.clear()
 sim.reset_routes()
 sim.claim_land()
 sim.update_lanes()
 for f in sim.players: sim.refresh_vision(f)

## The best tile for a sea wall in a city's land, for a computer people.
static func wall_site(sim, c):
 if not sim.has(sim.Works.INFRA[WALL].tech) or sim.society.warming < START * 0.8: return -1
 var w = sim.world
 var best = -1
 var most = 0
 var danger = {}
 for i in sim.territory(c): if at_risk(sim, i, 0.4): danger[i] = 5 if i == c.at else 1
 for i in sim.territory(c):
  if i == c.at or danger.is_empty(): continue
  var v = danger.get(i, 0)
  for a in w.tiles[i].adj: v += danger.get(a, 0)
  if v > maxi(1, most) and sim.improve_check(c, WALL, i) == "":
   most = v
   best = i
 return best
