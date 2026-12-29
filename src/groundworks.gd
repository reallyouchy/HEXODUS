extends RefCounted
## What stands on the ground of another world is the work of the towns that live there, not of the station overhead. The
## station is the hub: it and every town below draw on one store, and what they all make is counted at the station.
const WORKS = ["Surface mine", "Dome city", "Far-side observatory", "World academy", "Gallery of worlds", "Colonial court"]
## Of these each town may build one. Of the rest one serves the whole world.
const EACH = ["Surface mine", "Dome city"]
const GROUND = ["Terrestrial", "Moon", "Dwarf"]
const HIGH = ["Surface mine", "Far-side observatory"]
const FAR = 2

## Whether a work is built on the ground there, by a town. Over the home world and out in a belt there is no such ground.
static func on(sim, k, place): return k in WORKS and sim.Realms.kind(sim, "planetary", place) in GROUND
static func list(sim, place): return WORKS.filter(func(k): return on(sim, k, place) and sim.Realms.kind(sim, "planetary", place) in sim.Realms.STRUCTURES[k][4])

static func check(sim, f, k, place):
 var towns = sim.outposts(f, place).size()
 if towns == 0: return "Found a town on the ground first"
 var have = sim.Realms.stands(f, place).count(k)
 var under = sim.Realms.state(f).get("yard", []).filter(func(j): return j.kind == k and j.place == place).size()
 var most = towns if k in EACH else 1
 if have >= most: return "Already built" if most == 1 else "Every town here has one"
 return "Under construction" if have + under >= most else ""

## Where on a world the works of one people stand: {tile: which}.
static func spots(f, place): return f.get("space", {}).get("worlds", {}).get(place, {}).get("works", {})

## Why a work cannot stand on a tile. `ground` is the planet itself when it is at hand.
static func tile_check(sim, f, k, place, tile, ground = null):
 var frame = ground if ground else sim.world_frame(place)
 if tile < 0 or tile >= frame.tiles.size(): return "Choose a tile"
 for o in sim.players:
  if tile in sim.outposts(o, place): return "A town stands here"
  if spots(o, place).has(tile): return "%s stands here" % spots(o, place)[tile]
 for j in sim.Realms.state(f).get("yard", []): if j.place == place and j.get("tile", -1) == tile: return "Work is under way here"
 if not within(sim, f, place, frame).has(tile): return "Outside your land"
 if ground:
  var t = ground.tiles[tile]
  if t.water: return "Needs dry ground"
  if t.river >= 0: return "A river runs here"
  if t.kind in ["Mountains", "Volcano"] and k not in HIGH: return "Too steep"
  if t.kind == "Volcano" or t.has("natural_id") or ground.marvels.has(tile): return "Nothing can be built here"
 return ""

## The tiles within reach of a people's towns.
static func within(sim, f, place, frame):
 var out = {}
 for at in sim.outposts(f, place):
  if at < 0 or at >= frame.tiles.size(): continue
  var line = [at]
  out[at] = true
  for n in FAR:
   var next = []
   for i in line: for a in frame.tiles[i].adj: if not out.has(a):
    out[a] = true
    next.append(a)
   line = next
 return out

static func open_tiles(sim, f, k, place, ground):
 return within(sim, f, place, ground).keys().filter(func(i): return tile_check(sim, f, k, place, i, ground) == "")

## The best tile left: mines and observatories on high ground, the rest close to the oldest town.
static func pick(sim, f, k, place, ground):
 var best = -1
 var most = -INF
 var home_ = sim.outposts(f, place)
 for i in open_tiles(sim, f, k, place, ground):
  var t = ground.tiles[i]
  var worth = -t.p.distance_to(ground.tiles[home_[0]].p) / ground.spacing
  if k in HIGH and t.kind in ["Hills", "Mountains"]: worth += 3.0
  if k == "Surface mine" and t.res in ["Iron", "Copper", "Aluminium", "Uranium", "Gold", "Silver", "Coal"]: worth += 4.0
  if worth > most:
   most = worth
   best = i
 return best

static func set_down(sim, f, k, place, tile):
 var wd = sim.worlds(f).get(place)
 if wd == null or tile < 0: return
 if not wd.has("works"): wd.works = {}
 wd.works[tile] = k

## Works without a tile of their own get one: those the station built in older saves, and those of peoples who never look.
static func tidy(sim, place, ground):
 for f in sim.players:
  if not f.has("realm") or sim.outposts(f, place).is_empty(): continue
  var wd = sim.worlds(f)[place]
  var left = sim.Realms.stands(f, place).filter(func(k): return on(sim, k, place))
  for i in spots(f, place).keys():
   if wd.works[i] in left and i < ground.tiles.size() and not ground.tiles[i].water and i not in sim.outposts(f, place): left.erase(wd.works[i])
   else: wd.works.erase(i)
  for k in left: set_down(sim, f, k, place, pick(sim, f, k, place, ground))

## Everything a world gives in a turn, the works of the station and of the ground together with the work of its people.
static func gives(sim, f, scale, place):
 var R = sim.Realms
 var out = {}
 if not f.has("realm"): return out
 if not R.still(sim, f, place):
  for k in R.stands(f, place):
   var share = R.powered(sim, f, R.money(R.STRUCTURES[k][0])) if R.draw(k) > 0 else 1.0
   for g in R.STRUCTURES[k][5]: out[g] = out.get(g, 0.0) + R.STRUCTURES[k][5][g] * share
 var made = sim.Townships.makes(sim, f, scale, place)
 for g in made: out[g] = out.get(g, 0.0) + made[g]
 if scale != "planetary": return out
 var n = sim.outposts(f, place).size()
 for e in [["sch", n], ["prod", 2 * n], ["food", 2 * n if f.space.sites.get(place, "") == "Colony" else 0]]: if e[1]: out[e[0]] = out.get(e[0], 0.0) + e[1]
 return out

## Peoples led by the game: their towns build what their knowledge allows, and send for freight when the store is short.
static func think(sim, f):
 var R = sim.Realms
 for place in f.get("space", {}).get("worlds", {}):
  if sim.outposts(f, place).is_empty() or R.lane(f, place, true): continue
  for k in list(sim, place):
   if R.plan_check(sim, f, k, place): continue
   R.build(sim, f, k, place)
   var hub = sim.system.bodies[2].name
   if R.dues(sim, f, k, place) and R.state(f).fleet.filter(R.trader).size() < 2 and not R.queue(f, hub).any(func(j): return j.kind == "Merchant"): R.order(sim, f, "Merchant", hub)
   return true
 return false

## The box round a craft with everything on it, in its own space.
static func bulk(node, at = Transform3D.IDENTITY):
 var box = AABB()
 var first = true
 for c in node.get_children():
  if not c is Node3D: continue
  var lies = at * c.transform
  var part = bulk(c, lies)
  if c is MeshInstance3D and c.mesh: part = part.merge(lies * c.mesh.get_aabb()) if part.size != Vector3.ZERO else lies * c.mesh.get_aabb()
  if part.size == Vector3.ZERO: continue
  box = part if first else box.merge(part)
  first = false
 return box
