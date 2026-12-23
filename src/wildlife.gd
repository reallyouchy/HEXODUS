extends RefCounted
## Living animals that share the map. Herds graze, migrate and bolt from people; predators stalk
## herds, hunters and small camps; the great beasts stand their ground. For early peoples they are
## food, hides and danger at once. Species keep to the country they evolved for.
const Almanac = preload("res://src/almanac.gd")

## power, toughness, food, hides, speed, temper, herd size, country, plural, tame form
const KINDS = {
"Deer": [2, 34, 5, 1, 2, "flee", 5, ["Forest", "Grassland", "Taiga", "Monsoon forest"], "deer", ""],
"Reindeer": [3, 40, 6, 1, 2, "flee", 6, ["Tundra", "Taiga"], "reindeer", ""],
"Gazelle": [1, 24, 4, 1, 3, "flee", 6, ["Savannah", "Desert", "Steppe"], "gazelles", ""],
"Wild horses": [4, 48, 6, 1, 3, "flee", 5, ["Steppe", "Grassland"], "wild horses", "Horses"],
"Mouflon": [3, 32, 4, 2, 2, "flee", 5, ["Steppe", "Tundra", "Desert", "Grassland"], "wild sheep", "Sheep"],
"Aurochs": [12, 86, 9, 2, 1, "stand", 4, ["Grassland", "Forest", "Marsh", "Savannah"], "aurochs", "Cattle"],
"Bison": [13, 92, 10, 2, 1, "stand", 6, ["Steppe", "Grassland"], "bison", ""],
"Boar": [9, 46, 5, 1, 1, "stand", 4, ["Forest", "Jungle", "Monsoon forest", "Swamp"], "boar", ""],
"Bear": [17, 96, 7, 2, 1, "stand", 1, ["Forest", "Taiga", "Tundra"], "a bear", ""],
"Mammoth": [24, 170, 20, 4, 1, "stand", 3, ["Tundra", "Taiga", "Ice"], "mammoths", ""],
"Elephant": [22, 160, 16, 2, 1, "stand", 4, ["Savannah", "Jungle", "Monsoon forest"], "elephants", ""],
"Wolves": [11, 44, 2, 2, 2, "hunt", 5, ["Taiga", "Forest", "Tundra", "Steppe"], "a wolf pack", ""],
"Lions": [15, 62, 3, 2, 2, "hunt", 4, ["Savannah", "Steppe"], "a pride of lions", ""],
"Tiger": [19, 74, 3, 2, 2, "hunt", 1, ["Jungle", "Monsoon forest", "Swamp"], "a tiger", ""],
"Crocodile": [16, 80, 4, 2, 1, "hunt", 2, ["Swamp", "Marsh", "Mangroves", "Savannah"], "crocodiles", ""]}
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

static func open(sim, id):
 var t = sim.world.tiles[id]
 return not t.water and t.kind not in ["Mountains", "Volcano"] and not t.has("urban") and not t.get("wonder", "") and sim.city_at(id) == null and sim.unit_at(id) == null and sim.post_at(id) == null and at(sim, id) == null

static func add(sim, kind, id):
 sim.uid += 1
 var b = {"kind": kind, "at": id, "hp": KINDS[kind][1], "n": KINDS[kind][6], "uid": sim.uid, "from": id}
 sim.beasts.append(b)
 return b

static func quota(sim):
 return clampi(sim.world.tiles.filter(func(t): return not t.water).size() / 17, 12, 130)

static func choose(sim, rng, id, hunters = true):
 var bag = []
 for k in KINDS:
  if k == "Mammoth" and sim.players.any(func(f): return f.age >= 4): continue
  if not hunters and KINDS[k][5] != "flee": continue
  if fits(sim, k, id):
   for n in (1 if KINDS[k][5] == "hunt" else 2): bag.append(k)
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
  if KINDS[kind][5] != "flee" and sim.players.any(func(f): return sim.world.near(f.home, i) < 4.0): continue
  add(sim, kind, i)

## Attack or hunt an adjacent herd. Returns "" once the attempt is spent.
static func strike(sim, u, b):
 var spec = sim.UNITS[u.kind]
 if spec[2] == 0: return "%s cannot fight %s" % [u.get("person", u.kind), KINDS[b.kind][8]]
 if sim.world.near(u.at, b.at) > spec[3] + 0.44: return "Target outside attack range"
 if u.mp <= 0: return "Rest until next turn"
 var k = KINDS[b.kind]
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, u.uid, b.uid, b.hp])
 var tracker = u.kind in ["Hunter-gatherer", "Scout"]
 var edge = 1.25 if sim.players[u.owner].civ == 3 else 1.0
 var damage = int((15.0 + 1.9 * sim.power(u) + 9.0 * int(tracker)) * edge * rng.randf_range(0.85, 1.25))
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
  var hurt = maxi(0, int(k[0] * rng.randf_range(0.9, 1.5)) - int(sim.power(u) * 0.25)) if k[5] != "flee" and sim.world.near(u.at, home) < 1.5 else 0
  u.hp -= hurt
  sim.log_event(u.owner, "%s struck %s for %d%s" % [u.get("person", u.kind), k[8], damage, "   ·   %d damage taken" % hurt if hurt else ""])
  if u.hp <= 0:
   sim.units.erase(u)
   sim.log_event(u.owner, "%s fell to %s" % [u.get("person", u.kind), k[8]])
  return ""
 # The kill feeds whoever made it.
 sim.beasts.erase(b)
 var f = sim.players[u.owner]
 var food = k[2] + int(f.civ == 3) * 3
 sim.gain(f, "Food", food, sim.nearest(f, b.at))
 sim.gain(f, "Hides", k[3], sim.nearest(f, b.at))
 u.hp = mini(100, u.hp + 4 * k[2])
 u.xp += 2 if k[0] > 10 else 1
 u.at = b.at if sim.can_move(u, b.at) and spec[3] == 1 else u.at
 var extra = ""
 if b.kind in ["Mammoth", "Bear", "Lions", "Tiger", "Elephant"]:
  sim.honor(f, 3)
  extra = " and 3 renown"
 sim.see_unit(f, u)
 sim.log_event(u.owner, "Brought down %s   ·   %d food, %d hides%s" % [k[8], food, k[3], extra])
 return ""

## Domesticate a calm herd beside a hunter: its animals become a lasting resource.
static func tame(sim, u):
 if not sim.has("Domestication"): return "Discover Domestication first"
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
  if b and KINDS[b.kind][9] and sim.world.tiles[j].res in ["", "Meat"]: return b
 return null

static func options(sim, b):
 return sim.world.tiles[b.at].adj.filter(func(j): return open(sim, j) and not sim.world.edge_cliff(b.at, j))

static func flee(sim, b, danger, rng):
 for n in 2:
  var ways = options(sim, b)
  if not ways: return
  ways.sort_custom(func(i, j): return sim.world.near(i, danger) - 0.5 * int(fits(sim, b.kind, i)) > sim.world.near(j, danger) - 0.5 * int(fits(sim, b.kind, j)))
  b.from = b.at
  b.at = ways[0]

## One round of animal life. Runs once after all peoples have moved.
static func play_round(sim):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, "herds"])
 var w = sim.world
 var people = {}
 for u in sim.units:
  if sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege"]: people[u.at] = u
 for b in sim.beasts.duplicate():
  if b not in sim.beasts: continue
  var k = KINDS[b.kind]
  b.from = b.at
  b.hp = mini(k[1], b.hp + 5)
  var close = w.tiles[b.at].adj.filter(func(j): return people.has(j) and people[j] in sim.units)
  if k[5] == "flee":
   if close and rng.randf() < 0.6: flee(sim, b, close[0], rng)
   elif rng.randf() < 0.5: wander(sim, b, rng)
   continue
  var bold = (0.42 if k[5] == "hunt" else 0.1) + 0.3 * int(b.get("scared", -9) >= sim.turn - 1)
  if close and rng.randf() < bold and sim.turn > 4:
   maul(sim, b, people[close[rng.randi() % close.size()]], rng)
   continue
  if k[5] == "hunt":
   # Predators follow game, then people, then the smell of a camp.
   var prey = w.tiles[b.at].adj.map(func(j): return at(sim, j)).filter(func(x): return x != null and x.kind in PREY)
   if prey and rng.randf() < 0.5:
    prey[0].hp -= 18
    if prey[0].hp <= 0: sim.beasts.erase(prey[0])
    b.hp = k[1]
    continue
   var town = null
   for j in w.tiles[b.at].adj:
    if sim.city_at(j): town = sim.city_at(j)
   if town and town.owner < sim.players.size() and town.pop <= 4 and sim.unit_at(town.at) == null and rng.randf() < 0.35:
    town.food = maxf(0.0, town.food - 3)
    town.hp = maxi(20, town.hp - 6)
    sim.log_event(town.owner, "%s raided the herds at %s   ·   3 food lost" % [k[8].capitalize(), town.name])
    continue
   var goal = -1
   var best = 3.6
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
 if sim.beasts.size() < quota(sim) * 0.85: breed(sim, rng)

static func maul(sim, b, u, rng):
 var k = KINDS[b.kind]
 var hurt = maxi(3, int(k[0] * rng.randf_range(1.1, 1.8)) - int(sim.power(u) * 0.3) * int(sim.UNITS[u.kind][2] > 0))
 u.hp -= hurt
 var who = u.get("person", u.kind)
 if u.hp <= 0:
  sim.units.erase(u)
  sim.log_event(u.owner, "%s killed your %s" % [k[8].capitalize(), who])
 else:
  if sim.UNITS[u.kind][2] > 0: b.hp -= 6 + int(sim.power(u) * 0.8)
  sim.log_event(u.owner, "%s attacked your %s   ·   %d damage" % [k[8].capitalize(), who, hurt])
  if b.hp <= 0:
   sim.beasts.erase(b)
   sim.gain(sim.players[u.owner], "Food", k[2], sim.nearest(sim.players[u.owner], u.at))
   sim.gain(sim.players[u.owner], "Hides", k[3], sim.nearest(sim.players[u.owner], u.at))
   sim.log_event(u.owner, "%s fought off the attack   ·   %d food, %d hides" % [who, k[2], k[3]])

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
  if sim.players.any(func(f): return f.vision.has(i)): continue
  var kind = choose(sim, rng, i)
  if not kind: continue
  add(sim, kind, i)
  return
