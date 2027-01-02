extends RefCounted
## Living animals that share the map. Herds graze, migrate and bolt from people; predators stalk
## herds, hunters and small camps; the great beasts stand their ground. For early peoples they are
## food and danger at once. Species keep to the country they evolved for.
const Almanac = preload("res://src/almanac.gd")

## power, toughness, food, hides, speed, temper, herd size, country, plural, tame form
const KINDS = {
"Deer": [2, 34, 5, 1, 2, "flee", 5, ["Forest", "Grassland", "Taiga", "Jungle"], "deer", ""],
"Reindeer": [3, 40, 6, 1, 2, "flee", 6, ["Tundra", "Taiga"], "reindeer", ""],
"Gazelle": [1, 24, 4, 1, 3, "flee", 6, ["Savannah", "Desert"], "gazelles", ""],
"Wild horses": [4, 48, 6, 1, 3, "flee", 5, ["Grassland"], "wild horses", "Horses"],
"Mouflon": [3, 32, 4, 2, 2, "flee", 5, ["Tundra", "Desert", "Grassland"], "wild sheep", "Sheep"],
"Aurochs": [12, 86, 9, 2, 1, "stand", 4, ["Grassland", "Forest", "Marsh", "Savannah"], "aurochs", "Cattle"],
"Bison": [13, 92, 10, 2, 1, "stand", 6, ["Grassland"], "bison", ""],
"Boar": [9, 46, 5, 1, 1, "stand", 4, ["Forest", "Jungle", "Swamp"], "boar", ""],
"Bear": [17, 96, 7, 2, 1, "stand", 1, ["Forest", "Taiga", "Tundra"], "a bear", ""],
"Mammoth": [24, 170, 20, 4, 1, "stand", 3, ["Tundra", "Taiga", "Ice"], "mammoths", ""],
"Elephant": [22, 160, 16, 2, 1, "stand", 4, ["Savannah", "Jungle"], "elephants", ""],
"Wolves": [11, 44, 2, 2, 2, "hunt", 5, ["Taiga", "Forest", "Tundra", "Grassland"], "a wolf pack", ""],
"Lions": [15, 62, 3, 2, 2, "hunt", 4, ["Savannah"], "a pride of lions", ""],
"Tiger": [19, 74, 3, 2, 2, "hunt", 1, ["Jungle", "Swamp"], "a tiger", ""],
"Crocodile": [16, 80, 4, 2, 1, "hunt", 2, ["Swamp", "Marsh", "Mangroves", "Savannah"], "crocodiles", ""],
"Woolly rhino": [23, 150, 16, 4, 1, "stand", 2, ["Tundra", "Taiga", "Grassland"], "woolly rhinos", ""],
"Giant elk": [9, 88, 11, 3, 2, "stand", 3, ["Forest", "Grassland", "Taiga"], "giant elk", ""],
"Giant sloth": [16, 150, 15, 3, 1, "stand", 2, ["Savannah", "Forest", "Jungle"], "giant sloths", ""],
"Sabertooth": [21, 82, 4, 3, 2, "hunt", 2, ["Grassland", "Savannah", "Forest", "Desert"], "sabertooths", ""],
"Cave lions": [19, 76, 4, 3, 2, "hunt", 3, ["Tundra", "Taiga", "Grassland"], "cave lions", ""],
"Dire wolves": [15, 58, 3, 2, 2, "hunt", 6, ["Forest", "Taiga", "Grassland", "Savannah"], "a pack of dire wolves", ""],
"Cave bear": [22, 130, 9, 3, 1, "hunt", 1, ["Forest", "Taiga", "Tundra"], "a cave bear", ""],
"Raiders": [11, 62, 0, 0, 1, "raid", 6, [], "raiders", ""],
"Horse raiders": [12, 58, 0, 0, 2, "raid", 4, [], "horse raiders", ""],
"War band": [17, 88, 0, 0, 1, "raid", 8, [], "a war band", ""],
"Barbarian camp": [9, 100, 0, 0, 0, "camp", 1, [], "a barbarian camp", ""]}
## The giants of the ice age. They thin out as peoples spread and are gone by the age of bronze.
const ICE_AGE = ["Mammoth", "Woolly rhino", "Giant elk", "Giant sloth", "Sabertooth", "Cave lions", "Dire wolves", "Cave bear"]
const Hordes = preload("res://src/hordes.gd")
## How crowded the wild is in each age, against the numbers of a settled world.
const PLENTY = [2.0, 1.85, 1.6, 1.3, 1.1, 1.0, 0.9, 0.85, 0.8, 0.7, 0.55, 0.5]
static func full(b): return b.get("max", KINDS[b.kind][1])
static func named(b): return "the " + Hordes.title(b) if Hordes.ours(b) and b.kind != Hordes.CAMP else KINDS[b.kind][8]
static func cap(s): return s.left(1).to_upper() + s.substr(1)
static func might(b): return KINDS[b.kind][0] * b.get("force", 1.0)
static func wild(sim): return sim.beasts.filter(func(b): return not Hordes.ours(b))
const PREY = ["Deer", "Reindeer", "Gazelle", "Wild horses", "Mouflon", "Boar"]

static func at(sim, id):
 for b in sim.beasts:
  if b.at == id: return b
 return null

static func fits(sim, kind, id):
 var w = sim.world
 var t = w.tiles[id]
 if t.water or t.kind in ["Mountains", "Volcano"] or t.has("urban"): return false
 if t.bio not in KINDS[kind][7]: return false
 if kind == "Crocodile": return t.heat > 0.7 and (t.river >= 0 or t.bio != "Savannah" or t.adj.any(func(j): return w.tiles[j].kind == "Lake"))
 return true

## No beast swims a river that ships can sail.
static func open(sim, id):
 var t = sim.world.tiles[id]
 return not t.water and not t.get("navigable", false) and not sim.world.barred(id) and t.kind not in ["Mountains", "Volcano"] and not t.has("urban") and not t.get("wonder", "") and sim.city_at(id) == null and sim.unit_at(id) == null and sim.post_at(id) == null and at(sim, id) == null

static func add(sim, kind, id):
 sim.uid += 1
 var b = {"kind": kind, "at": id, "hp": KINDS[kind][1], "n": KINDS[kind][6], "uid": sim.uid, "from": id}
 sim.beasts.append(b)
 return b

static func quota(sim):
 return int(clampi(sim.world.tiles.filter(func(t): return not t.water).size() / 17, 12, 130) * PLENTY[mini(Hordes.era(sim), PLENTY.size() - 1)] * sim.Nature.plenty(sim))

static func choose(sim, rng, id, hunters = true):
 var bag = []
 var age = Hordes.era(sim)
 for k in KINDS:
  if k in ICE_AGE and age >= 2: continue
  if not hunters and KINDS[k][5] != "flee": continue
  if fits(sim, k, id):
   for n in ((2 if age < 3 else 1) if KINDS[k][5] == "hunt" else 2): bag.append(k)
 return bag[rng.randi() % bag.size()] if bag else ""

static func populate(sim):
 sim.beasts.clear()
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, "wildlife"])
 # Every people wakes within reach of game, and never beside a predator.
 for f in sim.players:
  var ring = sim.world.rings(f.home, 3).keys()
  ring.sort_custom(func(a, b): return sim.world.near(a, f.home) < sim.world.near(b, f.home) if absf(sim.world.near(a, f.home) - sim.world.near(b, f.home)) > 0.01 else a < b)
  var given = 0
  for i in ring:
   if i == f.home or given >= 2 or sim.world.near(i, f.home) < 1.4 or not open(sim, i): continue
   var kind = choose(sim, rng, i, false)
   if kind:
    add(sim, kind, i)
    given += 1
 var tries = 0
 while sim.beasts.size() < quota(sim) and tries < 6000:
  tries += 1
  var i = rng.randi() % sim.world.tiles.size()
  if not open(sim, i): continue
  var kind = choose(sim, rng, i)
  if not kind: continue
  if KINDS[kind][5] != "flee" and sim.players.any(func(f): return sim.world.near(f.home, i) < 3.4): continue
  add(sim, kind, i)

## Attack or hunt an adjacent herd. Returns "" once the attempt is spent.
## What a fight with a beast or a band may bring: [least dealt, most dealt, least taken, most taken].
static func brunt(sim, u, b):
 var full_ = (15.0 + 1.9 * sim.power(u) * sim.Warfare.footing(sim, u) + 9.0 * int(u.kind in ["Hunter-gatherer", "Scout"])) * (1.25 if sim.players[u.owner].civ == 3 else 1.0) * (1.6 if u.kind == "Spear thrower" and not Hordes.ours(b) else 1.0)
 var bites = KINDS[b.kind][5] != "flee" and sim.world.near(u.at, b.at) < 1.5 and sim.Warfare.exposed(sim, u)
 var back = func(x): return sim.wound(u, maxi(0, int(might(b) * x) - int(sim.power(u) * sim.Warfare.footing(sim, u) * 0.25))) if bites else 0
 return [int(full_ * 0.85), int(full_ * 1.25), back.call(0.9), back.call(1.5)]

static func strike(sim, u, b):
 var spec = sim.UNITS[u.kind]
 if spec[2] == 0 or sim.Warfare.mends(u.kind): return "%s cannot fight %s" % [u.get("person", u.kind), KINDS[b.kind][8]]
 if sim.Warfare.boatbound(sim, u): return sim.Warfare.BOATBOUND
 if sim.world.near(u.at, b.at) > spec[3] + 0.44: return "Target outside attack range"
 if u.mp <= 0: return "Rest until next turn"
 var k = KINDS[b.kind]
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, u.uid, b.uid, b.hp])
 var tracker = u.kind in ["Hunter-gatherer", "Scout"]
 var edge = 1.25 if sim.players[u.owner].civ == 3 else 1.0
 if u.kind == "Spear thrower" and not Hordes.ours(b): edge *= 1.6
 var damage = int((15.0 + 1.9 * sim.power(u) * sim.Warfare.footing(sim, u) + 9.0 * int(tracker)) * edge * rng.randf_range(0.85, 1.25))
 u.mp = 0
 u.erase("fortified")
 sim.act("hunt")
 b.hp -= damage
 b.scared = sim.turn
 if b.hp > 0:
  var home = b.at
  if k[5] == "flee" and rng.randf() < 0.55:
   flee(sim, b, u.at, rng)
   sim.log_event(u.owner, "The %s bolted, wounded" % [b.kind.to_lower()])
   return ""
  var hurt = maxi(0, int(might(b) * rng.randf_range(0.9, 1.5)) - int(sim.power(u) * sim.Warfare.footing(sim, u) * 0.25)) if k[5] != "flee" and sim.world.near(u.at, home) < 1.5 and sim.Warfare.exposed(sim, u) else 0
  hurt = sim.wound(u, hurt)
  u.hp -= hurt
  sim.log_event(u.owner, "%s struck %s for %d%s" % [u.get("person", u.kind), named(b), damage, "   ·   %d damage taken" % hurt if hurt else ""])
  if u.hp <= 0:
   sim.units.erase(u)
   sim.log_event(u.owner, "%s fell to %s" % [u.get("person", u.kind), named(b)], u.at)
  return ""
 # The kill feeds whoever made it.
 sim.act("kill")
 sim.beasts.erase(b)
 if not Hordes.ours(b): sim.Nature.hunted(sim, b.at)
 if Hordes.ours(b):
  Hordes.broken(sim, sim.players[u.owner], u, b)
  u.xp += 3
  if spec[3] == 1 and sim.can_move(u, b.at): u.at = b.at
  sim.see_unit(sim.players[u.owner], u)
  return ""
 var f = sim.players[u.owner]
 var food = k[2] + int(f.civ == 3) * 3
 sim.gain(f, "Food", food, sim.nearest(f, b.at))
 u.hp = mini(sim.full_hp(u), u.hp + (10 if tracker else 4) * k[2])
 u.xp += 2 if k[0] > 10 else 1
 u.at = b.at if sim.can_move(u, b.at) and spec[3] == 1 else u.at
 var extra = ""
 if b.kind in ["Bear", "Lions", "Tiger", "Elephant"] or b.kind in ICE_AGE and k[0] > 14:
  sim.honor(f, 3)
  extra = " and 3 culture"
 sim.see_unit(f, u)
 sim.log_event(u.owner, "Brought down %s   ·   %d food%s" % [k[8], food, extra])
 return ""

## Domesticate a calm herd beside a hunter: its animals become a lasting resource.
static func tame(sim, u):
 if not sim.has("Domestication"): return "Learn Domestication first"
 if not u.mp: return "No movement left"
 var b = tame_target(sim, u)
 if b == null: return "No herd here can be tamed"
 var t = sim.world.tiles[b.at]
 t.res = KINDS[b.kind][9]
 for k in ["wildlife", "last_catch"]: t.erase(k)
 sim.beasts.erase(b)
 u.mp = 0
 sim.act("hunt")
 sim.log_event(sim.p.id, "Tamed %s   ·   %s now graze here" % [KINDS[b.kind][8], t.res.to_lower()])
 return ""

static func tame_target(sim, u):
 for j in sim.world.tiles[u.at].adj:
  var b = at(sim, j)
  if b and KINDS[b.kind][9] and sim.world.tiles[j].res in [""] + sim.Planet.GAME: return b
 return null

static func options(sim, b):
 return sim.world.tiles[b.at].adj.filter(func(j): return open(sim, j) and not sim.world.edge_cliff(b.at, j) and not sim.world.tiles[j].get("navigable", false))

static func flee(sim, b, danger, rng):
 for n in 2:
  var ways = options(sim, b)
  if not ways: return
  ways.sort_custom(func(i, j): return sim.world.near(i, danger) - 0.5 * int(fits(sim, b.kind, i)) > sim.world.near(j, danger) - 0.5 * int(fits(sim, b.kind, j)))
  b.from = b.at
  b.at = ways[0]

## One round of animal life. Runs once after all peoples have moved.
## How many tiles off a predator notices people. Whoever gets farther away than this is left alone.
const SIGHT = 2
static func play_round(sim):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, "herds"])
 var w = sim.world
 var people = {}
 var era = Hordes.era(sim)
 fade(sim, rng, era)
 sim.Nature.starve(sim, rng)
 for u in sim.units:
  # Beasts do not go in among the houses, and meet the armed before those they guard.
  if sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege"] and sim.city_at(u.at) == null and not (people.has(u.at) and (sim.civilian(u) or u.kind in sim.CIVIL and not sim.civilian(people[u.at]))): people[u.at] = u
 for b in sim.beasts.duplicate():
  if b not in sim.beasts or Hordes.ours(b): continue
  var k = KINDS[b.kind]
  b.from = b.at
  b.hp = mini(k[1], b.hp + 5)
  var close = w.tiles[b.at].adj.filter(func(j): return people.has(j) and people[j] in sim.units)
  if k[5] == "flee":
   if close and rng.randf() < 0.6: flee(sim, b, close[0], rng)
   elif rng.randf() < 0.5: wander(sim, b, rng)
   continue
  var bold = (0.18 if era < 4 else 0.0) + (0.42 if k[5] == "hunt" else 0.1) + 0.3 * int(b.get("scared", -9) >= sim.turn - 1)
  if close and rng.randf() < bold and sim.turn > 4:
   maul(sim, b, people[close[rng.randi() % close.size()]], rng)
   continue
  if k[5] == "hunt":
   # Predators take game, then raid a camp beside them, then stalk people, but only while they see them.
   var prey = w.tiles[b.at].adj.map(func(j): return at(sim, j)).filter(func(x): return x != null and x.kind in PREY)
   if prey and rng.randf() < 0.5:
    prey[0].hp -= 18
    if prey[0].hp <= 0: sim.beasts.erase(prey[0])
    b.hp = k[1]
    continue
   var town = null
   for j in w.tiles[b.at].adj:
    if sim.city_at(j): town = sim.city_at(j)
   if town and town.owner < sim.players.size() and town.pop <= (6 if era < 4 else 4) and sim.unit_at(town.at) == null and rng.randf() < 0.35:
    sim.blight(town, 1)
    town.hp = maxi(20, town.hp - 6)
    sim.log_event(town.owner, "%s raided the herds at %s   ·   a harvest lost" % [k[8].capitalize(), town.name])
    continue
   var goal = -1
   var best = SIGHT + 0.5
   for i in people:
    if people[i] in sim.units and w.near(i, b.at) < best and people[i].kind in sim.CIVIL + ["Scout"]:
     best = w.near(i, b.at)
     goal = i
   if goal >= 0 and sim.turn > 4:
    var ways = options(sim, b).filter(func(j): return fits(sim, b.kind, j) or w.near(j, goal) < 1.5)
    ways.sort_custom(func(i, j): return w.near(i, goal) < w.near(j, goal))
    if ways and w.near(ways[0], goal) < w.near(b.at, goal): b.at = ways[0]
    continue
  if rng.randf() < 0.4: wander(sim, b, rng)
 var count = wild(sim).size()
 var room = quota(sim)
 if count < room * 0.85: breed(sim, rng)
 elif count > room * 1.08:
  # The wild shrinks as the settled world grows. Herds that no one is watching go first.
  var far = wild(sim).filter(func(b): return not sim.players.any(func(f): return f.vision.has(b.at)))
  if far: sim.beasts.erase(far[rng.randi() % far.size()])

## The ice age ends slowly. Each turn a few more of its great beasts do not come back.
static func fade(sim, rng, era):
 var odds = [0.0, 0.003, 0.014, 0.04, 0.12][mini(era, 4)]
 if odds == 0.0: return
 for b in sim.beasts.duplicate():
  if b.kind not in ICE_AGE or rng.randf() > odds: continue
  sim.beasts.erase(b)
  if not sim.beasts.any(func(q): return q.kind == b.kind):
   for f in sim.players: sim.log_event(f.id, "No one has seen %s for years   ·   they are gone from the world" % (b.kind.to_lower() if b.kind.ends_with("s") or b.kind == "Giant elk" else b.kind.to_lower() + "s"))

static func maul(sim, b, u, rng):
 var k = KINDS[b.kind]
 var hurt = maxi(3, int(might(b) * rng.randf_range(1.1, 1.8)) - int(sim.power(u) * 0.3) * int(sim.UNITS[u.kind][2] > 0))
 hurt = sim.wound(u, hurt)
 u.hp -= hurt
 var who = u.get("person", u.kind)
 sim.clashed(u.owner, b.at, u.at, -1, b.get("unit", ""), "%s %s your %s%s" % [cap(named(b)), "killed" if u.hp <= 0 else "attacked", who, "" if u.hp <= 0 else " for %d" % hurt])
 if u.hp <= 0:
  sim.units.erase(u)
  sim.log_event(u.owner, "%s killed your %s" % [cap(named(b)), who], u.at)
 else:
  if sim.UNITS[u.kind][2] > 0: b.hp -= 6 + int(sim.power(u) * 0.8)
  sim.log_event(u.owner, "%s attacked your %s   ·   %d damage" % [cap(named(b)), who, hurt], u.at)
  if b.hp <= 0:
   sim.beasts.erase(b)
   if Hordes.ours(b):
    Hordes.broken(sim, sim.players[u.owner], u, b)
    return
   sim.gain(sim.players[u.owner], "Food", k[2], sim.nearest(sim.players[u.owner], u.at))
   sim.log_event(u.owner, "%s fought off the attack   ·   %d food" % [who, k[2]])

## Herds drift with the seasons and keep clear of settled land.
static func wander(sim, b, rng):
 var w = sim.world
 var ways = options(sim, b).filter(func(j): return fits(sim, b.kind, j))
 if not ways: return
 var warm = Almanac.warmth(sim.turn, w.tiles[b.at])
 var best = b.at
 var top = 0.4
 for j in ways:
  var t = w.tiles[j]
  var s = rng.randf() - 1.2 * int(t.owner >= 0) + signf(warm) * (absf(t.p.y) - absf(w.tiles[b.at].p.y)) * 6.0 + 0.3 * int(t.river >= 0)
  if s > top:
   top = s
   best = j
 b.at = best

static func breed(sim, rng):
 for n in 30:
  var i = rng.randi() % sim.world.tiles.size()
  if not open(sim, i) or sim.world.tiles[i].owner >= 0: continue
  if sim.players.any(func(f): return f.vision.has(i)) or not sim.Nature.fertile(sim, i, rng): continue
  var kind = choose(sim, rng, i)
  if not kind: continue
  add(sim, kind, i)
  return
