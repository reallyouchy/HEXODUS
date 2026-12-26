extends RefCounted
## The natural wonders of other worlds. Each stands on one tile of a living world, on ground shaped for it, and is found
## by the first people who look at that world from close by.
const Kindred = preload("res://src/kindred.gd")
## name, what the ground does, what it gives each turn to a people with a town on that world, and a line about it
const ALL = [
 ["Singing Spires", "rise", {"culture": 4}, "Needles of glass that hum in the wind. Every one holds a note of its own"],
 ["Hanging Isles", "bowl", {"sch": 4}, "Rock lighter than air, tied to the ground by nothing but its own roots"],
 ["World Tree", "rise", {"food": 6}, "One tree, older than the seas around it, with a country under its boughs"],
 ["Lantern Caldera", "crater", {"sch": 3, "prod": 2}, "A lake of living light in the throat of a dead mountain"],
 ["Bone Arches", "level", {"culture": 4}, "Something this large once walked here. Its ribs are a road now"],
 ["Giant's Stair", "level", {"prod": 4}, "Columns of black stone, each with six sides, going up to nowhere"],
 ["Mirror Terraces", "level", {"food": 3, "culture": 2}, "Pool under pool, still enough to count the stars in"],
 ["Great Geode", "bowl", {"prod": 5}, "A hill broken open, and the light that was shut up in it"],
 ["Petrified Wave", "level", {"culture": 4}, "A sea turned to stone between one breath and the next"],
 ["Storm Crown", "rise", {"sch": 5}, "Nine horns of metal with a ball of lightning that has never gone out"],
 ["Eye of the World", "crater", {"sch": 3, "culture": 2}, "Ring in ring in ring, and at the middle something that seems to look back"],
 ["Coral Cathedral", "level", {"food": 2, "culture": 3}, "Built by creatures no larger than a grain, under a sea that left long ago"]]

static func model(k, w):
 var j = Kindred.Joiner.new()
 var b = w.bloom
 j.add(Kindred.piece("Marvel %d" % k), Transform3D.IDENTITY, Kindred.tones(w.leaf.lerp(w.bark, 0.1) if k == 2 else w.rock.lerp(w.sand, 0.25), w.leaf.lerp(b, 0.3) if k == 1 else b, w.bark.lightened(0.1) if k in [1, 2] else w.sand.lightened(0.15)), -1.0)
 return j.mesh()

## The wonders of one living world, by number: one on a small world, up to three on a large one.
static func here(sim, name):
 var b = sim.sky_of(name).find(name)
 if b == null or not b.get("living", false): return []
 var r = RandomNumberGenerator.new()
 r.seed = hash([sim.world.world_seed, name, "marvels"])
 var bag = range(ALL.size())
 var out = []
 for k in 1 + int(b.nature.size * 1.6 + r.randf() * 0.8): out.append(bag.pop_at(r.randi() % bag.size()))
 return out

## Finds each of them a place on the map of its world: dry, level, away from rivers and from one another.
static func settle(sim, name, planet):
 var out = {}
 var r = RandomNumberGenerator.new()
 r.seed = hash([name, "places"])
 for k in here(sim, name):
  var best = -1
  var most = -INF
  for n in 260:
   var i = r.randi() % planet.tiles.size()
   var t = planet.tiles[i]
   if t.water or t.kind not in ["Plains", "Hills"] or t.river >= 0 or absf(t.p.y) > 0.8 or out.has(i): continue
   var worth = r.randf()
   for a in t.adj:
    var o = planet.tiles[a]
    if o.water or o.river >= 0: worth -= 0.6
    if o.kind == "Mountains": worth -= 0.3
   for o in out: if planet.tiles[o].p.distance_to(t.p) < planet.spacing * 5.0: worth -= 3.0
   if worth > most:
    most = worth
    best = i
  if best >= 0:
   out[best] = k
   planet.tiles[best].kind = "Plains"
 return out

## Written down once by each people, the first time it sees that world from close by. Returns the names that are new.
static func find(sim, f, name):
 var known = f.space.get("marvels", {})
 if known.has(name): return []
 var all = here(sim, name)
 if all.is_empty(): return []
 known[name] = all
 f.space.marvels = known
 return all.map(func(k): return ALL[k][0])

## What they bring home from every world where this people has a town, or whose system it has settled.
static func yields(sim, f, key):
 var total = 0
 var known = f.get("space", {}).get("marvels", {})
 for name in known:
  if f.space.get("worlds", {}).get(name, {}).get("habitats", []).is_empty() and f.space.get("sites", {}).get(name, "") != "Colony" and not f.get("stars", {}).get("colonies", {}).has(sim.star_of(name)): continue
  for k in known[name]: total += ALL[k][2].get(key, 0)
 return total
static func gives(k):
 var words = {"sch": "science", "prod": "production", "food": "food", "culture": "culture"}
 return ", ".join(ALL[k][2].keys().map(func(g): return "+%d %s" % [ALL[k][2][g], words[g]]))
