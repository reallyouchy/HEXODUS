extends RefCounted
## The health of nature, from 0 to 1 for every tile of the home world. It is kept on the tile as t.life and left out while it is
## whole. What people do wears it down: fields, quarters, mines, cleared woods, foul air, a warming sky and too much hunting.
## The craft of Ecology and what follows it, and parks, take the edge off all of that, until even a crowded world can be lush.
## Each tile feels what is done around it, and comes round to it slowly, so health is a thing of whole regions.
## Plants, animals, birds and the water show it. Below one half the fields, herds and nets of a region give less.
const CAUSES = ["Fields and herds", "Streets and works", "Mines and wells", "Cleared woods", "Foul air", "A warmer world", "Hunting"]
const POOR = 0.5  # below this, food is lost
const WORST = 0.3  # the share of it lost where nothing is left
const STEPS = 4  # turns in which every tile is looked at once
const FALL = 0.4  # how far a tile goes toward its aim each time it is looked at
const HEAL = 0.22
const REST = 30.0  # turns until hunted ground is full of game again
const WORKED = {"Farm": 0.34, "Plantation": 0.26, "Pasture": 0.2, "Canal garden": 0.3, "Mulberry grove": 0.14, "Windmill": 0.3, "Camp": 0.06, "Lumber mill": 0.16, "Fishing boats": 0.16, "Fish trap": 0.05, "Reef islet": 0.1, "Pearl bank": 0.1}
const BUILT = {"Fort": 0.2, "Hydro dam": 0.4, "Geothermal plant": 0.35, "Wind farm": 0.12, "Solar farm": 0.2, "Nuclear plant": 0.5, "Airport": 0.6, "Launch pad": 0.6, "Sea wall": 0.2, "Coal plant": 0.7, "Oil plant": 0.65}
const DUG = {"Mine": 0.5, "Quarry": 0.45, "Oil well": 0.5, "Gold dredge": 0.45}
## What spares nature: [discovery, share of the strain, how it reads].
const CARE = [["Ecology", 0.2, "Ecology"], ["Genetic Engineering", 0.2, "Hardier seed and breeds"], ["Engineered Biospheres", 0.35, "Living worlds made to order"]]
const PARKS = {"Park": 0.1, "Recycling center": 0.08}

static func of(t) -> float: return t.get("life", 1.0)
static func world(sim) -> float: return sim.options.get("vital", 1.0)
static func word(v): return "Lush" if v >= 0.85 else "Healthy" if v >= 0.68 else "Worn" if v >= POOR else "Failing" if v >= 0.28 else "Collapsed"
static func tone(v): return Color("e2574c").lerp(Color("f0cd4a"), clampf(v / 0.5, 0.0, 1.0)) if v < 0.5 else Color("f0cd4a").lerp(Color("5fcf74"), clampf((v - 0.5) / 0.35, 0.0, 1.0))

## What presses on one tile, cause by cause. air: how foul it is there, 0 to 1.
static func strain(sim, i, air: float) -> Array:
 var t = sim.world.tiles[i]
 var out = [WORKED.get(t.improvement, 0.0), BUILT.get(t.improvement, 0.0), DUG.get(t.improvement, 0.0), 0.0, 0.75 * air, 0.5 * smoothstep(0.6, 4.5, sim.society.warming), 0.0]
 if t.has("urban") or sim.city_at(i) and sim.stage(sim.city_at(i)) > 0: out[1] = maxf(out[1], 0.6)
 elif t.get("road", ""): out[1] += 0.03
 if t.get("cleared", false): out[3] = 0.22
 if t.has("hunted"): out[6] = 0.3 * clampf(1.0 - (sim.turn - t.hunted) / REST, 0.0, 1.0)
 return out
## The share of the strain that a people, and the city whose land it is, takes off.
static func care(sim, f, c = null) -> float:
 if f == null: return 0.0
 var n = 0.0
 for e in CARE: if sim.has(e[0], f): n += e[1]
 if c: for k in PARKS: if k in c.built: n += PARKS[k]
 return minf(n, 0.9)

## The air and the care over every tile that belongs to somebody.
static func skies(sim) -> Dictionary:
 var out = {}
 for c in sim.cities:
  if c.owner < 0 or c.owner >= sim.players.size(): continue
  var e = [clampf(c.get("pollution", 0.0) / 60.0, 0.0, 1.0), 1.0 - care(sim, sim.players[c.owner], c)]
  for i in sim.territory(c): out[i] = e
 return out

static func play_round(sim):
 var w = sim.world
 var over = skies(sim)
 var load = {}
 var press = func(i):
  if not load.has(i):
   var e = over.get(i, [0.0, 1.0])
   load[i] = 0.0 if w.tiles[i].get("domed", false) else strain(sim, i, e[0]).reduce(func(a, b): return a + b) * e[1]
  return load[i]
 for i in range(sim.turn % STEPS, w.tiles.size(), STEPS):
  var t = w.tiles[i]
  var near = 0.0
  for a in t.adj: near += press.call(a)
  var aim = clampf(1.0 - (0.45 * press.call(i) + 0.75 * near / maxf(1.0, t.adj.size())), 0.0, 1.0)
  var now = of(t)
  now = snappedf(move_toward(lerpf(now, aim, FALL if aim < now else HEAL), aim, 0.004), 0.001)
  if now > 0.995: t.erase("life")
  else: t.life = now
  dry_out(sim, i, now)
  if t.has("hunted") and sim.turn - t.hunted > REST: t.erase("hunted")
 var sum = 0.0
 var many = 0
 for t in w.tiles:
  if t.water: continue
  sum += t.get("life", 1.0)
  many += 1
 sim.options.vital = sum / maxi(1, many)
 tell(sim)

## Dry country that is worked to death turns to desert, and greens again once it has recovered. Woods beside it hold it back, and
## so does water. What people built on it stays.
const SERE = 0.3
const GREEN = 0.6
static func dry_out(sim, i, v):
 var w = sim.world
 var t = w.tiles[i]
 if t.water or t.kind not in ["Plains", "Hills"]: return
 if t.has("was_bio"):
  if t.bio != "Desert": t.erase("was_bio")
  elif v >= GREEN: turn(sim, i, t.was_bio)
  return
 if v >= SERE or t.bio not in ["Savannah", "Grassland"] or t.bio == "Grassland" and (t.wet > 0.5 or t.heat < 0.4) or t.river >= 0 or t.get("oasis", false) or t.get("natural_id", 0) > 0 or t.get("domed", false) or sim.city_at(i):
  t.erase("sere")
  return
 if t.adj.filter(func(a): return w.tiles[a].bio in ["Forest", "Jungle"]).size() >= 2: return
 t.sere = t.get("sere", 0) + 1
 if t.sere < 3: return
 t.erase("sere")
 t.was_bio = t.bio
 turn(sim, i, "Desert")
static func turn(sim, i, bio):
 var t = sim.world.tiles[i]
 t.bio = bio
 t.erase("clime")
 if bio != "Desert": t.erase("was_bio")
 sim.society.changed.append(i)
 sim.work_cache.clear()
 if t.owner >= 0 and t.owner < sim.players.size():
  var f = sim.players[t.owner]
  # One word for a while of it, and not for every tile.
  if sim.turn - f.get("sand_told", -99) >= 12:
   f.sand_told = sim.turn
   sim.log_event(f.id, "Worn-out land turns to desert   ·   it greens again where nature recovers" if bio == "Desert" else "The desert draws back   ·   worn-out land is green again", i)

## Each people hears when its own land starts to fail, and when it is well again.
static func tell(sim):
 for f in sim.players:
  if f.has("dormant") or (sim.turn + f.id) % STEPS: continue
  var v = land(sim, f.id)
  if v < POOR - 0.02 and not f.get("barren_land", false):
   f.barren_land = true
   sim.log_event(f.id, "Nature is failing in your land   ·   fields, herds and nets give less until it recovers")
  elif v > POOR + 0.08 and f.get("barren_land", false):
   f.erase("barren_land")
   sim.log_event(f.id, "Your land is coming back to life   ·   fields, herds and nets give what they should")

static func land(sim, id) -> float:
 var own = sim.world.tiles.filter(func(t): return t.owner == id)
 return own.reduce(func(a, t): return a + of(t), 0.0) / own.size() if own else world(sim)
static func city(sim, c) -> float:
 var own = sim.territory(c)
 return own.reduce(func(a, i): return a + of(sim.world.tiles[i]), 0.0) / own.size() if own else 1.0

## What wears the land of a people, or the whole world, and what spares it: [[words, share], ...], the heaviest first.
static func reasons(sim, id = -1) -> Array:
 var over = skies(sim)
 var sums = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
 var spared = 0.0
 var many = 0
 for i in sim.world.tiles.size():
  var t = sim.world.tiles[i]
  if id >= 0 and t.owner != id or id < 0 and t.water or t.get("domed", false): continue
  many += 1
  var e = over.get(i, [0.0, 1.0])
  var s = strain(sim, i, e[0])
  for k in 7:
   sums[k] += s[k] * 1.2
   spared += s[k] * 1.2 * (1.0 - e[1])
 if many == 0: return []
 var out = []
 for k in 7: if sums[k] / many >= 0.005: out.append([CAUSES[k], -sums[k] / many])
 out.sort_custom(func(a, b): return a[1] < b[1])
 if spared / many >= 0.005: out.append(["Ecology, bioengineering and parks", spared / many])
 return out

## The share of its food that a tile loses.
static func cut(t) -> float: return 0.0 if not t.has("life") or t.get("domed", false) else WORST * clampf((POOR - t.life) / POOR, 0.0, 1.0)

# ---- the wild

static func hunted(sim, i): for a in [i] + sim.world.tiles[i].adj: sim.world.tiles[a].hunted = sim.turn
## Whether a tile can bring forth a new herd this time.
static func fertile(sim, i, rng) -> bool:
 var v = of(sim.world.tiles[i])
 return v > 0.8 or rng.randf() < smoothstep(0.15, 0.8, v)
## How many of the animals of an unspoilt world are left.
static func plenty(sim) -> float: return lerpf(0.2, 1.0, smoothstep(0.25, 0.85, world(sim)))
## Herds thin out where nothing is left for them.
static func starve(sim, rng):
 for b in sim.Wildlife.wild(sim): if of(sim.world.tiles[b.at]) < 0.35 and rng.randf() < 0.03: sim.beasts.erase(b)
