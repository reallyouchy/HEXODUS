extends RefCounted
## Bands of founders: how many people travel with them, what they gather for a city, and how a people ends when its last
## hearth and its last band are gone. Also what the hover box tells of a unit.
const FOUNDERS = ["Hunter-gatherer", "Settler", "Colonist"]

static func founder(u): return u.kind in FOUNDERS

## Everyone a people counts: its residents, and one for each band of hunter-gatherers, settlers or colonists on the way.
static func people(sim, id):
 var n = sim.troops(id).filter(founder).size()
 for c in sim.towns(id): n += c.pop
 return n

## Where the people of a camp go when it ends. Half of them, to the last share of a household, find their way to the other
## settlements, the nearest first and each its part. The others are lost to the wild: some die on the road, some walk off for good.
## From a people's last settlement one band sets out first, and half of whoever is left goes to live among other peoples.
## Call it once the camp is off the map. Returns what became of them, in words.
const ARRIVE = 0.5
static func part(sim, c):
 var f = sim.players[c.owner]
 var folk = maxf(0.0, sim.Life.folk(c))
 var said = []
 var homes = sim.towns(f.id).filter(func(o): return o != c)
 if homes.is_empty():
  sim.spawn(f.id, "Hunter-gatherer", sim.Siege.berth(sim, f.id, "Hunter-gatherer", c.at))
  folk = maxf(0.0, folk - 1.0)
  said.append("a band of hunter-gatherers sets out")
  homes = sim.cities.filter(func(o): return o != c and o.owner != f.id and o.owner < sim.players.size() and not o.get("planetary", false) and o.owner not in f.war)
 var got = {}
 var going = folk * ARRIVE
 while going > 0.05 and homes:
  var n = minf(1.0, going)
  var to = null
  var best = INF
  for o in homes:
   var way = sim.world.near(o.at, c.at) + 4.0 * got.get(o.at, 0.0)
   if way < best:
    best = way
    to = o
  got[to.at] = got.get(to.at, 0.0) + n
  going -= n
  var was = to.pop
  sim.Life.count(to, sim.Life.folk(to) + n)
  if to.pop > was: sim.society.arrive(sim, c, to, false)
 for at in got:
  var o = sim.city_at(at)
  var strange = o.owner != f.id and not f.seen.has(at)
  said.append("%s moved to %s" % [amount(got[at]), "a people far away" if strange else o.name + ("" if o.owner == f.id else " of " + sim.label(o.owner))])
  if o.owner != f.id: sim.log_event(o.owner, "Newcomers from %s   ·   their camp is no more" % sim.label(f.id), at)
 var lost = folk - got.values().reduce(func(a, b): return a + b, 0.0)
 if lost > 0.05: said.append("%s did not make it" % amount(lost) if got else "the others scattered")
 sim.work_cache.clear()
 sim.shifts.clear()
 return ", ".join(said)
static func amount(n): return ("%d" % roundi(n)) if absf(n - roundf(n)) < 0.05 else "%.1f" % n

## Whether a people can still go on: a settlement, here or on another world, or somebody who can found one.
static func alive(sim, f):
 if sim.towns(f.id) or sim.founders(f.id): return true
 if f.has("realm") and f.realm.get("fleet", []).any(func(s): return sim.Realms.settler(s)): return true
 for name in f.get("space", {}).get("worlds", {}): if sim.outposts(f, name): return true
 return sim.Heavens.away(sim, f) and not sim.Heavens.places(sim, f).is_empty()

## Peoples led by the computer that have lost their last hearth and their last band scatter, whatever troops they had left.
static func bury(sim):
 for f in sim.players:
  if f.id < sim.humans or f.has("gone") or not sim.eliminated(f): continue
  f.gone = sim.turn
  for u in sim.troops(f.id): sim.units.erase(u)
  for o in sim.players:
   o.war.erase(f.id)
   o.allies.erase(f.id)
   if o.id != f.id and sim.met(o, f): sim.log_event(o.id, "%s has passed into history" % sim.label(f.id))
  f.war.clear()
  f.allies.clear()

# ---- how the computer leads its bands
## How far the nearest predator or raider is that this people can see.
static func danger(sim, u, at):
 var d = 9.0
 for b in sim.beasts: if b.kind != sim.Hordes.CAMP and sim.Wildlife.KINDS[b.kind][5] in ["hunt", "raid"] and (b.at in sim.players[u.owner].vision or sim.world.near(b.at, u.at) < 2.5): d = minf(d, sim.world.near(b.at, at))
 return d

## Ground that another band of the same people is already on its way to.
static func claimed(sim, u, at): return sim.units.any(func(v): return v.owner == sim.p.id and v.uid != u.uid and founder(v) and sim.sites.has(v.uid) and sim.world.near(sim.sites[v.uid], at) < 2.5)

## A band goes on looking for the best ground for so many turns. After that any fair ground will do.
const SEARCH = 5
static func fair(sim, at): return ([at] + sim.world.tiles[at].adj).reduce(func(n, i): return n + sim.world.tile_food(sim.world.tiles[i]), 0.0) >= 5.0

## One turn of a band that the computer leads. It strikes at easy game, keeps away from what hunts it, and does not stay
## out in the open longer than it must: a camp is safer than any walk.
static func lead(sim, f, u):
 var W = sim.world
 var mine = sim.towns(f.id)
 var limit = sim.Rival.towns(sim, f)
 var enough = mine.size() >= (limit if sim.has("Agriculture") else mini(limit, 3 if f.age >= 1 else 2))
 var near = danger(sim, u, u.at)
 if enough: u.erase("set_out")
 elif sim.has("Fire"):
  if not u.has("set_out"): u.set_out = sim.turn
  if (sim.turn - u.set_out >= SEARCH or near < 2.6) and fair(sim, u.at) and sim.found(u) == "": return
 # A lone merchant, or a hurt company at war with us, is worth a blow.
 if u.hp > 80:
  for j in W.tiles[u.at].adj:
   var foe = sim.prey(u, j)
   if foe == null: continue
   var cast = sim.Warfare.forecast(sim, u, foe, false)
   if (sim.civilian(foe) or cast[0] >= cast[1] or cast[0] >= foe.hp) and sim.attack(u, foe, false) == "": return
 if near < 2.6 and (u.hp < 90 or not sim.has("Stone Tools")):
  retreat(sim, f, u)
  if u in sim.units and u.mp > 0 and u.hp < sim.full_hp(u): sim.harvest(u)
  return
 var game = W.tiles[u.at].adj.map(func(i): return sim.beast_at(i)).filter(func(b): return b != null and (sim.Wildlife.KINDS[b.kind][5] == "flee" or u.hp > 80))
 if game and u.hp > 55 and mine:
  sim.Wildlife.strike(sim, u, game[0])
  return
 if not sim.has("Fire") or u.hp < 60:
  sim.ai_forage(u)
  return
 if enough:
  var ways = W.tiles[u.at].adj.filter(func(i): return sim.can_move(u, i) and not sim.unit_at(i) and not sim.city_at(i) and not sim.beast_at(i) and W.near(i, f.home) < 4.5)
  if u.hp >= 80 and city_of(sim, u) and sim.harvest(u) == "": return
  # The next ground of their own that has not been picked bare.
  var fresh = ways.filter(func(i): return W.tiles[i].owner == f.id and not sim.gathered(i) and sim.food_yield(W.tiles[i]) > 0)
  if fresh: ways = fresh
  if ways: sim.step(u, ways[(u.uid * 7 + sim.turn) % ways.size()])
  return
 # Without a camp of its own it goes for better ground, and widens the search if it is crowded out.
 var site = sim.settle_site(u)
 if site < 0:
  f.home = u.at
  sim.ai_forage(u)
  return
 while u in sim.units and u.at != site and u.mp > 0:
  var hop = sim.approach(u, site)
  if hop < 0:
   f.home = u.at
   sim.sites.erase(u.uid)
   return
  var was = u.at
  sim.step(u, hop)
  if u.at == was: return
 if u in sim.units and u.at == site and u.mp > 0: sim.found(u)

## Away from whatever hunts them, into their own camp if it is at hand.
static func retreat(sim, f, u):
 while u in sim.units and u.mp > 0:
  var worth = func(i):
   var c = sim.city_at(i)
   return 9.0 if c and c.owner == f.id else minf(4.0, danger(sim, u, i)) + 0.12 * sim.food_yield(sim.world.tiles[i])
  var here = worth.call(u.at)
  var best = -1
  for i in sim.world.tiles[u.at].adj:
   var c = sim.city_at(i)
   if sim.unit_at(i) or sim.beast_at(i) or c and c.owner != f.id or not sim.can_move(u, i): continue
   var v = worth.call(i)
   if v > here + 0.2:
    here = v
    best = i
  if best < 0: return
  var was = u.at
  sim.step(u, best)
  if u.at == was: return

# ---- hunting and gathering for a city
static func city_of(sim, u):
 if sim.world.tiles[u.at].owner != u.owner: return null
 for c in sim.towns(u.owner): if u.at in sim.territory(c): return c
 return null

## What a day on this tile brings home: {good: how much}. The same goods a resident would work it for.
static func spoils(sim, u):
 var t = sim.world.tiles[u.at]
 var f = sim.players[u.owner]
 var v = sim.Works.yields(sim, t, f)
 var out = {"Food": sim.food_yield(t) + v[0], "Industry": v[1], "Gold": v[2] if sim.has("Currency", f) else 0, "Culture": v[4]}
 var key = sim.shown_res(t, f)
 if key in sim.industry.RAW: out[key] = 1
 else: for k in sim.Planet.sources(t): out[k] = 1
 for k in out.keys(): if out[k] <= 0: out.erase(k)
 return out

static func words(out): return ", ".join(out.keys().map(func(k): return "+%d %s" % [out[k], k.to_lower()]))

## [what the order would do, whether it can be given, what it says about itself]
static func plan(sim, u):
 var t = sim.world.tiles[u.at]
 if sim.gathered(u.at): return ["Already gathered here", false, "This ground needs time to recover. Move on to fresh ground."]
 var heal = mini(sim.full_hp(u) - u.hp, sim.forage_heal(t))
 if heal > 0: return ["Hunt and gather to heal", true, "Heals %d HP from %d food on this tile. Takes the rest of the turn." % [heal, sim.food_yield(t)]]
 var c = city_of(sim, u)
 if c == null: return ["Hunt and gather", false, "The band is in full health. In your own territory it can gather for a city instead."] if u.hp >= sim.full_hp(u) else ["Nothing to gather here", false, "No food on this tile."]
 var got = spoils(sim, u)
 if got.is_empty(): return ["Nothing to gather here", false, "This ground yields nothing."]
 return ["Gather for " + c.name, true, "Brings %s to %s. Takes the rest of the turn." % [words(got), c.name]]

static func gather(sim, u):
 var c = city_of(sim, u)
 if c == null: return "The band is in full health" if u.hp >= sim.full_hp(u) else "Nothing to gather here"
 var got = spoils(sim, u)
 if got.is_empty(): return "Nothing to gather here"
 var f = sim.players[u.owner]
 var before = c.pop
 for k in got:
  match k:
   "Industry": c.prod += got[k]
   "Culture": sim.honor(f, got[k])
   _: sim.gain(f, k, got[k], c)
 u.mp = 0
 sim.world.tiles[u.at].gathered = sim.turn
 sim.act("gather")
 var tally = ""
 if got.has("Food"): tally = "   ·   %d%% of the way to the next resident" % roundi(100.0 * clampf(sim.Life.folk(c) + 0.5 - c.pop, 0.0, 1.0)) if c.pop == before else "   ·   a new resident arrives"
 sim.log_event(u.owner, "Hunted and gathered for %s   ·   %s%s" % [c.name, words(got), tally], u.at)
 return ""

# ---- what the hover box tells of a unit
static func state(sim, u):
 var out = []
 if u.has("trade"): out.append("On a trade route")
 if sim.Warfare.embarked(sim, u): out.append("Embarked")
 if u.get("fortified", false): out.append("On guard" if u.get("guard", false) else "Fortified")
 if u.get("defend", false) or u.get("patrol", -1) >= 0: out.append("Guards the sky")
 if u.owner == sim.active:
  if u.has("path"): out.append("On the way")
  if u.has("link"): out.append("Linked")
  if u.has("escort") and sim.Trade.ward(sim, u): out.append("Escorts a merchant")
  if not sim.supplied(u): out.append("On its stores" if sim.larder(u) else "Out of supply, 20% weaker")
  if u.get("skip", -1) == sim.turn: out.append("Waits this turn")
 return out if out else ["Ready" if u.owner != sim.active or u.mp > 0 else "Has moved"]

## The size that two units of a kind would reach together, for the hover box, or [] when they cannot join.
static func merger(sim, mover, u):
 if mover == null or mover not in sim.units or mover.has("link") or not sim.Siege.fits_with(sim, mover, u): return []
 return ["Combine", "Together they become %s  ·  strength %d%% of one unit" % [sim.Siege.grown(u), roundi(sim.Siege.WEIGHT[int(u.force)] * 100)], Color("e8c46a")]

static func card(sim, group, mover):
 var u = group[0]
 var mine = u.owner == sim.active
 var rows = []
 var title = sim.unit_name(u)
 if title != u.kind and not title.begins_with(u.kind): rows.append(["Unit", sim.title(u.kind), null])
 rows.append(["Owner", "Yours" if mine else sim.label(u.owner) + ("  ·  at war with you" if u.owner in sim.p.war else ""), sim.tone(u.owner).lightened(0.35)])
 rows.append(["Health", "%d of %d" % [u.hp, sim.full_hp(u)], null])
 if sim.UNITS[u.kind][2] > 0: rows.append(["Strength", str(roundi(sim.Warfare.strength(sim, u))) + ("  ·  range %d" % sim.Warfare.reach(sim, u) if sim.Warfare.reach(sim, u) > 1 else ""), null])
 if mine: rows.append(["Moves", "%d of %d" % [u.mp, sim.pace(u)], null])
 rows.append(["Status", "  ·  ".join(state(sim, u)), null])
 for v in group.slice(1, 5): rows.append(["Also here", "%s  ·  %d HP" % [sim.unit_name(v), v.hp], null])
 if group.size() > 5: rows.append(["", "and %d more" % (group.size() - 5), null])
 return {"title": title, "rows": rows}

# ---- ships in space
## Another ship of the same kind and size that lies at the same place.
static func consort(sim, f, s):
 if s.to or not sim.Armada.warship(sim, s): return null
 for x in f.realm.get("fleet", []):
  if x != s and not x.to and x.at == s.at and x.scale == s.scale and x.unit.kind == s.unit.kind and x.unit.get("force", 1) == s.unit.get("force", 1) and s.unit.get("force", 1) < 4: return x
 return null

static func convoy(sim, f, s):
 var x = consort(sim, f, s)
 if x == null: return "No ship of the same kind and size here"
 s.unit.force = int(s.unit.get("force", 1)) + 1
 s.unit.hp = ceili((s.unit.hp + x.unit.hp) / 2.0)
 s.unit.xp = maxi(s.unit.get("xp", 0), x.unit.get("xp", 0))
 s.unit.rank = maxi(s.unit.get("rank", 0), x.unit.get("rank", 0))
 if x.get("spent", -1) == sim.turn: s.spent = sim.turn
 if s.has("tank") or x.has("tank"): s.tank = mini(s.get("tank", 0), x.get("tank", 0))
 f.realm.fleet.erase(x)
 sim.log_event(f.id, "%s formed at %s" % [sim.unit_name(s.unit), s.at])
 return ""
