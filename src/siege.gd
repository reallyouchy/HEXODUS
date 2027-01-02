extends RefCounted
## Who may stand where, who holds the ground around them, and what becomes of a city that falls.
##
## A tile holds one fighting unit and one civilian. The two can be linked and then travel together. A city can also base
## one group of aircraft and store any number of weapons. Two groups of the same kind and size join into the next size
## up: two units make a division, two divisions a corps and two corps an army. Ships, aircraft and spacecraft have names of
## their own for the same three sizes.
## Fighting units control their own tile and those beside it, soldiers on land and ships at sea.
## A city whose surroundings are all held by the enemy is besieged: it cannot mend, its fields are
## cut off and its people despair. A fallen city is annexed, made a puppet or razed.
const FAR = ["Missile", "Space"]
const REVOLT = 3

## ---------------------------------------------------------------- one soldier and one civilian to a tile
static func slot(sim, u):
 if u.has("trade") or u.get("aboard", -1) >= 0 or sim.UNITS[u.kind][7] in FAR: return ""
 if sim.UNITS[u.kind][7] == "Air": return "air"
 # Hunter-gatherers walk with a civilian or with soldiers, though never with both at once.
 return "band" if u.kind == "Hunter-gatherer" else ("civil" if sim.civilian(u) else "combat")

const SIZES = ["", "division", "corps", "army"]
## The same three steps at sea, in the air and between the worlds.
const NAMES = {"Sea": ["", "squadron", "flotilla", "fleet"], "Air": ["", "flight", "wing", "air group"], "Space": ["", "detachment", "task force", "armada"]}
const KINDS = preload("res://src/rules.gd").UNITS
static func sizes(kind): return NAMES.get(KINDS[kind][7] if KINDS.has(kind) else "Space", SIZES)
## What a group would be called with one more of its size: "a division", "an army".
static func grown(u):
 var word = sizes(u.kind)[clampi(int(u.get("force", 1)), 1, 3)]
 return ("an " if word[0] == "a" else "a ") + word
## What a group strikes with, against one unit of its kind.
const WEIGHT = [1.0, 1.7, 2.8, 4.5]
static func weight(u): return WEIGHT[clampi(int(u.get("force", 1)) - 1, 0, 3)]
static func size_word(u): return sizes(u.kind)[clampi(int(u.get("force", 1)) - 1, 0, 3)]
## The discovery that lets units of a kind go together as divisions, corps and armies.
const DRILL = "Hierarchy"
static func drilled(sim, u): return u.owner >= sim.players.size() or sim.has(DRILL, sim.players[u.owner])
static func fits_with(sim, u, v):
 return drilled(sim, u) and v != u and v.owner == u.owner and v.kind == u.kind and v.force == u.force and u.force < 4 and sim.UNITS[u.kind][2] > 0 and u.kind not in sim.CIVIL and slot(sim, u) in ["combat", "air"] and slot(sim, v) == slot(sim, u) and v.has("mercenary") == u.has("mercenary") and v.get("company", "") == u.get("company", "") and not v.has("name") and not u.has("name")

## Another group of the same kind and size on this tile or beside it, for u to join with.
static func twin(sim, u):
 var ring = [u.at] + sim.world.tiles[u.at].adj
 for v in sim.units: if v.at in ring and fits_with(sim, u, v): return v
 return null

## u takes in v. It keeps the better training of the two, and the health between them.
static func join(sim, u, v):
 u.force += 1
 u.hp = ceili((u.hp + v.hp) / 2.0)
 u.xp = maxi(u.xp, v.xp)
 u.rank = maxi(u.rank, v.rank)
 u.mp = mini(u.mp, v.mp)
 for x in v.get("skills", []): if u.has("skills") and x not in u.skills: u.skills.append(x)
 u.erase("fortified")
 var pal = partner(sim, v)
 if pal: pal.erase("link")
 sim.units.erase(v)
 if u.owner < sim.players.size(): sim.log_event(u.owner, "%s formed" % sim.unit_name(u), u.at)

## No two fighting units of a people may be left on one tile, whatever put them there: an older save, a rout or a
## gift. The same kind joins up, and any other goes to the nearest free ground.
static func sort_out(sim):
 var held = {}
 for u in sim.units.duplicate():
  if u not in sim.units: continue
  var s = slot(sim, u)
  if s == "" : continue
  var key = [u.at, u.owner, s]
  while held.has(key) and fits_with(sim, held[key], u):
   var was = held[key]
   join(sim, was, u)
   u = null
   break
  if u == null: continue
  if not held.has(key):
   held[key] = u
   continue
  var at = berth(sim, u.owner, u.kind, u.at)
  if at != u.at:
   u.at = at
   u.erase("path")
   u.erase("fortified")
   held[[at, u.owner, s]] = u

## Whoever of the same people already fills this unit's place on a tile.
static func mate(sim, u, id):
 var mine = slot(sim, u)
 if not mine: return null
 var there = sim.units.filter(func(v): return v.at == id and v != u and v.owner == u.owner and slot(sim, v) in ["civil", "band", "combat"])
 for v in sim.units: if v.at == id and v != u and v.owner == u.owner and slot(sim, v) == mine: return v
 if there.size() > 1 and mine != "air" and (mine == "band" or there.any(func(v): return slot(sim, v) == "band")): return there[0]
 return null

## The nearest tile where a new unit finds room, starting with the city itself.
static func berth(sim, owner, kind, at):
 var u = {"owner": owner, "kind": kind, "at": at, "uid": -1}
 if mate(sim, u, at) == null: return at
 var sea = sim.UNITS[kind][7] == "Sea"
 if sim.UNITS[kind][7] == "Air":
  var bases = sim.towns(owner).filter(func(c): return mate(sim, u, c.at) == null)
  bases.sort_custom(func(a, b): return sim.world.near(a.at, at) < sim.world.near(b.at, at))
  return bases[0].at if bases else at
 for r in [1, 2, 3, 5, 8]:
  for id in sim.world.patch(at, r):
   var t = sim.world.tiles[id]
   if t.kind in ["Mountains", "Volcano"] or t.bio == "Sea ice" or sim.world.barred(id) or sim.world.waterway(id) != sea: continue
   if sim.city_at(id) or sim.post_at(id) or sim.beast_at(id) or sim.unit_at(id) and sim.unit_at(id).owner != owner: continue
   if mate(sim, u, id) == null: return id
 return at

## ---------------------------------------------------------------- escorts
static func partner(sim, u):
 if not u.has("link"): return null
 for v in sim.units: if v.uid == u.link and v.at == u.at and v.owner == u.owner: return v
 u.erase("link")
 return null

static func companion(sim, u):
 if not slot(sim, u): return null
 for v in sim.units: if v != u and v.at == u.at and v.owner == u.owner and slot(sim, v) != "" and slot(sim, v) != slot(sim, u): return v
 return null

static func link(sim, u):
 var v = partner(sim, u)
 if v:
  u.erase("link")
  v.erase("link")
  return ""
 v = companion(sim, u)
 if v == null: return "Bring a civilian and a fighting unit onto one tile first"
 u.link = v.uid
 v.link = u.uid
 for x in [u, v]: x.erase("path")
 return ""

## ---------------------------------------------------------------- control of the ground
static func grips(sim, u): return sim.Warfare.fights(sim, u) and u.kind not in sim.CIVIL and sim.UNITS[u.kind][7] not in FAR and u.get("aboard", -1) < 0

## Whether enemies of a people control a tile. Its own soldiers standing there break that hold.
static func gripped(sim, f, id, foes = null):
 if foes == null: foes = sim.units.filter(func(v): return v.owner in f.war and grips(sim, v))
 var wet = sim.world.tiles[id].water
 if sim.units.any(func(v): return v.at == id and v.owner == f.id and grips(sim, v)): return false
 for v in foes:
  if wet and sim.UNITS[v.kind][7] != "Sea": continue
  if v.at == id or v.at in sim.world.tiles[id].adj and sim.world.tiles[v.at].water == wet: return true
 return false

static func besieged(sim, c):
 if c.owner >= sim.players.size(): return false
 var f = sim.players[c.owner]
 if f.war.is_empty(): return false
 var foes = sim.units.filter(func(v): return v.owner in f.war and grips(sim, v) and sim.world.near(v.at, c.at) < 2.6)
 if foes.is_empty(): return false
 var open = 0
 for id in sim.world.tiles[c.at].adj:
  var t = sim.world.tiles[id]
  if t.kind in ["Mountains", "Volcano", "Lake"] or t.bio == "Sea ice" or sim.world.barred(id): continue
  open += 1
  if not gripped(sim, f, id, foes): return false
 return open > 0

## ---------------------------------------------------------------- strength of a city
static func garrison(sim, c):
 for v in sim.units: if v.at == c.at and v.owner == c.owner and slot(sim, v) == "combat": return v
 return null

static func strength(sim, c, by = ""):
 var f = sim.players[c.owner] if c.owner < sim.players.size() else null
 # The people themselves are no soldiers. What defends a city is its walls, and whoever stands on them.
 var v = 5.0 + (2.4 * f.age if f else 5.0) + defence(sim, c, by)
 var g = garrison(sim, c)
 if g: v += 0.6 * sim.Warfare.strength(sim, g)
 return v

## Defence, and only while walls stand. Engines that shoot over them do not feel it.
static func defence(sim, c, by = ""):
 if sim.armor_of(c) <= 0 or by in OVER: return 0.0
 return 10.0 + 10.0 * sim.wall_era(c) + sim.Governors.sum(sim, c, "guard")

## Engines that break walls do twice the damage to them. Others throw over the walls and hit the city itself.
const BREAK = ["Battering ram", "Catapult", "Cannon", "Bombard", "Hwacha", "Artillery", "Rocket artillery", "Plasma artillery", "Antimatter mortar", "Worldbreaker"]
const OVER = ["Siege tower", "Trebuchet", "Bomber", "Stratospheric bomber", "Antimatter bomber", "Eclipse bomber", "Missile", "Cruise missile", "Kinetic lance", "Plasma torpedo", "Singularity missile"]
static func craft(kind): return "Double damage to walls" if kind in BREAK else ("Ignores walls, hits the city itself" if kind in OVER else "")

## A blow against a city: [to its walls, to its health]. Standing walls take three quarters of it.
static func batter(sim, c, damage, kind):
 var wall = sim.armor_of(c)
 if sim.UNITS.has(kind) and sim.UNITS[kind][7] == "Siege": damage = int(damage * 1.35)
 if wall <= 0 or kind in OVER or sim.UNITS.has(kind) and sim.UNITS[kind][7] == "Siege" and sim.Creeds.has(sim, sim.p, "bombards"): return [0, damage]
 var on_wall = ceili(damage * 0.75) * (2 if kind in BREAK else 1)
 var kept = mini(wall, on_wall)
 # What the walls could no longer hold goes on into the city.
 var rest = int((on_wall - kept) / (2.0 if kind in BREAK else 1.0))
 return [kept, damage - ceili(damage * 0.75) + rest]

## The walls take their share. When nothing is left of them they lie in ruins until the city repairs them.
static func breach(sim, c, n):
 if n <= 0: return
 c.armor = sim.armor_of(c) - n
 if c.armor > 0: return
 c.armor = 0
 if sim.Instead.damage(sim, c, "City walls"):
  for w in c.built.duplicate(): if sim.Instead.WORKS.get(w, "") == "City walls": sim.Instead.damage(sim, c, w)
  sim.log_event(c.owner, "The walls of %s have fallen   ·   it has no defence until they are repaired" % c.name, c.at)

## ---------------------------------------------------------------- a fallen city
static func puppet(c): return c.get("puppet", false)
static func revolting(sim, c): return c.get("revolt", 0) > sim.turn

static func seized(sim, c, loser):
 c.fell = loser
 for k in ["run", "given", "own_hand", "charter"]: c.erase(k)
 c.erase("puppet")
 c.erase("razing")
 c.erase("governor")
 for g in sim.players[loser].get("governors", []): if g.city == c.at: g.city = -1
 c.queue = []
 for v in sim.units.duplicate():
  if v.at == c.at and v.owner == loser and slot(sim, v) == "combat":
   sim.units.erase(v)
   sim.log_event(loser, "The garrison of %s was lost with the city" % c.name, c.at)

static func awaiting(sim, f): return sim.towns(f.id).filter(func(c): return c.has("fell"))

const FATE = {"annex": "Annex", "puppet": "Make a puppet", "raze": "Raze"}
static func revolt_turns(c): return REVOLT + int(c.pop / 3.0)

## Ruling a strange people takes more than winning the field: a puppet needs a government to answer to, a city taken into the realm
## needs laws. Until then a prize can only be razed. Their own settlement, won back, a holy city and a seat of rule are kept in any age.
const STATECRAFT = {"puppet": "Government", "annex": "Laws"}
static func lacks(sim, c, choice):
 var f = sim.players[c.owner]
 if not STATECRAFT.has(choice) or sim.has(STATECRAFT[choice], f): return ""
 return "" if choice == "annex" and (c.get("roots", -1) == f.id or unburnt(sim, c)) else STATECRAFT[choice]
static func unburnt(sim, c): return c.get("holy", -1) == c.owner or sim.is_capital(c)
## What becomes of a prize when its ruler says nothing.
static func usual(sim, c): return "annex" if lacks(sim, c, "annex") == "" else ("puppet" if lacks(sim, c, "puppet") == "" else "raze")

static func decide(sim, c, choice):
 var f = sim.players[c.owner]
 if lacks(sim, c, choice): return "Learn %s first. Until then a captured settlement can only be razed" % lacks(sim, c, choice)
 if choice == "raze" and c.get("holy", -1) == f.id: return "Your people will not burn their own holy city"
 if choice == "raze" and sim.is_capital(c): return "The capital cannot be razed"
 var loser = c.get("fell", -1)
 c.erase("fell")
 c.job = ""
 c.queue = []
 match choice:
  "annex":
   c.erase("puppet")
   c.erase("razing")
   c.revolt = sim.turn + revolt_turns(c)
   sim.log_event(f.id, "%s was annexed   ·   unrest until turn %d" % [c.name, c.revolt])
   ripple(sim, f, c, loser, 1.0, "annexed " + c.name)
  "puppet":
   c.puppet = true
   c.erase("razing")
   c.erase("revolt")
   sim.log_event(f.id, "%s is now a puppet state   ·   it governs itself, pays half its income and votes with you" % c.name)
   ripple(sim, f, c, loser, 0.5, "made a puppet of " + c.name)
  "raze":
   c.erase("puppet")
   c.razing = maxi(1, c.pop)
   sim.log_event(f.id, "%s is being razed" % c.name)
   ripple(sim, f, c, loser, 2.2, "put %s to the torch" % c.name)
 sim.work_cache.clear()
 return ""

static func stop_razing(sim, c):
 if not c.has("razing"): return ""
 if usual(sim, c) == "raze": return "Learn Government or Laws to keep a captured settlement"
 c.erase("razing")
 if usual(sim, c) == "puppet":
  c.puppet = true
  sim.work_cache.clear()
  sim.log_event(c.owner, "The fires in %s were put out   ·   it is a puppet state now" % c.name)
  return ""
 c.revolt = sim.turn + revolt_turns(c)
 sim.log_event(c.owner, "The fires in %s were put out" % c.name)
 return ""

## What conquest does to everyone else: weariness, distrust, refugees, crime and restless kin.
static func ripple(sim, f, c, loser, weight, deed):
 var top = sim.Life.DATA.exhaustion
 f.weariness = clampf(f.get("weariness", 0.0) + 3.0 * weight, 0.0, top)
 for other in sim.players:
  if other.id == f.id: continue
  var near = 1.5 if other.id == loser else 1.0
  other.opinion[f.id] -= int(4 * weight * near)
  sim.remember(other, f.id, 3.0 * weight * near, "%s %s" % [sim.label(f.id), deed])
  sim.log_event(other.id, "%s %s" % [sim.label(f.id), deed])
 if loser >= 0 and loser < sim.players.size():
  var l = sim.players[loser]
  l.weariness = clampf(l.get("weariness", 0.0) + 4.0, 0.0, top)
 # Kin of the conquered grow restless wherever the conqueror rules them.
 for x in sim.towns(f.id):
  if x == c or loser < 0 or x.culture.get(loser, 0) == 0: continue
  x.loyalty = maxf(5.0, x.get("loyalty", 100.0) - 8.0 * weight)
  x.uneasy = sim.turn + int(5 * weight)
 flee(sim, c, int(ceil(c.pop * 0.12 * weight)))

## Families leave a conquered city for the nearest free ones, and crowd them for a while.
static func flee(sim, c, n):
 var havens = sim.cities.filter(func(x): return x != c and x.owner != c.owner and x.owner < sim.players.size() and sim.world.near(x.at, c.at) < 12.0)
 havens.sort_custom(func(a, b): return sim.world.near(a.at, c.at) < sim.world.near(b.at, c.at))
 for j in mini(n, c.pop - 1):
  c.pop -= 1
  if havens.is_empty(): continue
  var to = havens[j % mini(3, havens.size())]
  sim.society.transfer(c, to, "culture")
  sim.society.transfer(c, to, "faith")
  to.pop += 1
  to.uneasy = sim.turn + 4
  if j == 0: sim.log_event(to.owner, "Refugees from %s reached %s" % [c.name, to.name])
 sim.Life.count(c, sim.Life.folk(c))

## One turn of a razing: people driven out, buildings pulled down for what they hold.
static func burn(sim, c):
 var f = sim.players[c.owner]
 var start = c.razing
 var rate = maxi(1, int(ceil(start / (2.0 + start / 5.0))))
 var turns = maxi(1, int(ceil(c.pop / float(rate))))
 var gold = 0
 for j in int(ceil(c.built.size() / float(turns))):
  if c.built.is_empty(): break
  var k = c.built.back()
  gold += strip(sim, f, c, k)
 if c.pop > rate:
  flee(sim, c, rate)
  sim.log_event(f.id, "%s burns   ·   %s%d residents left" % [c.name, "+%d gold, " % gold if sim.has("Currency", f) else "", c.pop])
  if sim.has("Currency", f): f.stock.Gold += gold
  return
 for k in c.built.duplicate(): gold += strip(sim, f, c, k)
 gold += 15 + 5 * f.age
 if sim.has("Currency", f): f.stock.Gold += gold
 for w in c.works:
  f.works.append(w)
  sim.legends[w] = f.id
 var haul = c.works.size()
 c.works = []
 raze(sim, c)
 sim.Treasures.house_all(sim, f)
 sim.log_event(f.id, "%s is no more%s%s" % [c.name, "   ·   +%d gold" % gold if sim.has("Currency", f) else "", "   ·   %d treasures carried home" % haul if haul else ""])

static func strip(sim, f, c, k):
 c.built.erase(k)
 var at = c.get("sites", {}).get(k, -1)
 # A wonder is no loot. It stands where it stands, for whoever comes to hold the land.
 if sim.Standing.orphan(sim, c, k): return 0
 if at >= 0:
  sim.Strata.blame(sim, at, "burned with the city")
  sim.world.tiles[at].erase("building")
  if sim.world.tiles[at].get("wonder", "") == k: sim.world.tiles[at].wonder = ""
 c.get("sites", {}).erase(k)
 c.get("desks", {}).erase(k)
 var need = sim.bill(k)
 for m in need: sim.gain(f, m, maxi(1, int(need[m] / 2.0)), sim.capital(f.id))
 if k in sim.WONDERS:
  # Lost for good: the name stays on the list of finished wonders, held by no one.
  sim.wonders[k] = -2
  for other in sim.players: sim.log_event(other.id, "The %s was destroyed in the razing of %s" % [k, c.name])
  return 120
 return 4 + int(sim.BUILD.get(k, ["", 8])[1] / 3.0)

static func raze(sim, c):
 for f in sim.players: if f.home == c.at and f.id != c.owner:
  var by = sim.players[c.owner]
  by.sacked = by.get("sacked", []) + [f.id]
 for i in c.get("urban", []): sim.world.tiles[i].erase("urban")
 sim.Strata.town_fell(sim, c, "burned to the ground by %s" % sim.label(c.owner))
 sim.cities.erase(c)
 for u in sim.units: if u.supply == c.at: u.supply = -1
 sim.work_cache.clear()
 sim.reset_routes()
 sim.claim_land()
 if c.owner < sim.players.size(): sim.Standing.adopt(sim, sim.players[c.owner])
 sim.update_lanes()

## Start of a city's turn under siege, occupation or fire. Returns whether it does anything else this turn.
static func suffer(sim, c):
 if c.has("fell") and c.owner >= sim.humans: decide(sim, c, taste(sim, c))
 elif c.has("fell"): decide(sim, c, usual(sim, c))
 if c.has("razing"):
  burn(sim, c)
  return true
 if revolting(sim, c):
  if (sim.turn + c.at) % 3 == 0:
   c.hp = maxi(20, c.hp - 12)
   flee(sim, c, 1)
   sim.log_event(c.owner, "Rebels fight in the streets of %s" % c.name)
 elif c.has("revolt"):
  c.erase("revolt")
  sim.log_event(c.owner, "Order returned to %s" % c.name)
 return false

## What a computer ruler does with a prize.
static func taste(sim, c):
 var f = sim.players[c.owner]
 var temper = sim.Temperament.warmth(sim, f)
 if temper <= -8 and c.pop <= 2 and c.works.is_empty() and not sim.is_capital(c): return "raze"
 if sim.towns(f.id).size() > 8 and lacks(sim, c, "puppet") == "": return "puppet"
 return usual(sim, c)

## A puppet council chooses its own work.
const PLANS = ["Granary", "Library", "Workshop", "Monument", "Garden", "City walls", "Market", "Temple", "Aqueduct", "Harbor", "School", "Theater", "Bank", "University", "Hospital", "Museum", "Factory", "Stock exchange", "Broadcast tower", "Research lab"]
static func steward(sim, c):
 if c.job: return
 for k in PLANS:
  if sim.allowed(k, c) and sim.shortage(c, k).is_empty():
   c.job = k
   return
