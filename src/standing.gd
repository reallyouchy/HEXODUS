extends RefCounted
## Wonders that outlive their city. When a city is razed its wonders stay where they stand, held by nobody. The people whose
## land comes to include such a tile keeps the wonder in its nearest city, with everything it does.

## The city lets go of a wonder that has a tile of its own. Returns whether it still stands.
static func orphan(sim, c, k):
 var at = c.get("sites", {}).get(k, -1)
 if k not in sim.WONDERS or at < 0 or sim.world.tiles[at].water: return false
 c.built.erase(k)
 c.sites.erase(k)
 c.get("desks", {}).erase(k)
 sim.world.tiles[at].wonder = k
 sim.wonders[k] = -2
 return true

## Called at the end of a people's turn, and as soon as it has founded or taken a city.
static func adopt(sim, f):
 if -2 not in sim.wonders.values(): return
 for c in sim.towns(f.id):
  if c.has("razing"): continue
  for i in sim.territory(c):
   var k = sim.world.tiles[i].get("wonder", "")
   if k == "" or sim.wonders.get(k, -1) != -2: continue
   var near = c
   for o in sim.towns(f.id): if not o.has("razing") and i in sim.territory(o) and sim.world.near(o.at, i) < sim.world.near(near.at, i): near = o
   if k not in near.built: near.built.append(k)
   if not near.has("sites"): near.sites = {}
   near.sites[k] = i
   sim.wonders[k] = f.id
   sim.work_cache.clear()
   sim.shifts.clear()
   for other in sim.players: sim.log_event(other.id, "The %s stands in the land of %s now   ·   %s" % [k, near.name, "its gifts are yours" if other.id == f.id else sim.label(f.id) + " has its gifts"], i)
