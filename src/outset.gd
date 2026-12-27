extends RefCounted
## Campaigns that begin beyond the ground: how far along the peoples are, and where among the worlds each of them stands.
const AGES = [["Stone Age", "Everyone begins on the ground, with nothing"], ["Planetary Age", "A capital at home, rockets, and the first ships in orbit"], ["Stellar Age", "Star drives, colonies and a war fleet"], ["Galactic Age", "Gates between the galaxies stand open"]]
const SPREADS = [["Home world", "Nobody lives beyond the home world yet"], ["Own worlds", "Each people already holds a world, a star or a galaxy of its own, far from the others"], ["Shared world", "Every people has a town on the same world out there, side by side"]]
const LAND = [["Earthlike", "Green and blue, as the home world has always been"], ["Alien", "The home world itself has strange colours, plants and seas"]]
const HOME_WORKS = {"planetary": ["Orbital shipyard", "Solar collector"], "stellar": ["Stellar shipyard", "Relay"], "galactic": ["Galactic shipyard", "Filament gate"]}

static func begin(sim):
 var far = int(sim.options.get("outset", 0))
 if far <= 0: return
 var age = 11 + far
 sim.turn = 1
 while sim.age_at(sim.turn) < age and sim.turn < 4000: sim.turn += 1
 # The limit counts from where the campaign begins.
 sim.options.span = sim.options.turn_limit
 if sim.options.turn_limit > 0: sim.options.turn_limit += sim.turn
 sim.options.outset_turn = sim.turn
 var was = sim.p
 for f in sim.players:
  sim.p = f
  sim.active = f.id
  people(sim, f, far, age)
 sim.p = was
 sim.active = was.id
 sim.Starfolk.muster(sim)
 spread(sim, far)
 for f in sim.players: sim.refresh_vision(f)

static func people(sim, f, far, age):
 f.erase("dormant")
 for name in sim.lore.order: if sim.lore.nodes[name].age < age and name not in f.tech: f.tech.append(name)
 for name in [["Interstellar Propulsion", "Stellar Engineering Science"], ["Black Hole Singularity", "Space Navigation"]][far - 2] if far >= 2 else []: if name not in f.tech: f.tech.append(name)
 if f.target in f.tech:
  f.target = ""
  for name in sim.lore.order: if name not in f.tech and f.target == "": f.target = name
 f.age = age
 for k in ["Satellite", "Moon landing", "Orbital station"]: if k not in f.projects: f.projects.append(k)
 sim.Realms.stations(f)[sim.system.home_body()] = sim.turn
 # The first band settles where it stands, and the city has had time to grow.
 for u in sim.troops(f.id): if u.kind in ["Hunter-gatherer", "Settler"] and sim.towns(f.id).is_empty():
  u.kind = "Settler"
  u.mp = 2
  sim.found(u)
 for c in sim.towns(f.id): c.pop = 12 + 3 * far
 f.stock.Gold = 200 + 100 * far
 for e in [["Components", 20 + 15 * far], ["Helium-3", 10 * far], ["Antimatter", 15 * (far - 1)]]: if e[1] > 0: sim.Realms.put(sim, f, "Home galaxy", e[0], e[1])
 for k in ["Steel", "Aluminium", "Uranium", "Oil", "Iron"]: sim.gain(f, k, 20)
 for n in 2: sim.spawn(f.id, "Settler", sim.Siege.berth(sim, f.id, "Settler", f.home))
 var hub = sim.system.bodies[2].name
 var seats = {"planetary": hub, "stellar": sim.galaxy.systems[sim.galaxy.home].name, "galactic": "Home galaxy"}
 var b = sim.Realms.state(f).built
 for j in far:
  var scale = sim.Armada.ORDER[j]
  # The home system belongs to everyone who lives in it, so each people has its own yards there.
  b[seats[scale]] = b.get(seats[scale], []) + HOME_WORKS[scale]
  for k in [["Orbital interceptor", "Orbital fleet"], ["Escort corvette", "Warp frigate"], ["Rift scout", "Phase skirmisher"]][j]: ship(sim, f, k, scale, seats[scale])
 for m in sim.system.bodies.slice(0, 5): f.space.probed[m.name] = true

static func ship(sim, f, k, scale, at): sim.Realms.raise(sim, f, {"kind": k, "place": at, "since": sim.turn, "due": sim.turn, "scale": scale})

static func settle(sim, f, scale, place, folk = 6.0):
 sim.Realms.state(f)
 match scale:
  "planetary":
   f.space.probed[place] = true
   f.space.sites[place] = "Colony"
  "stellar":
   f.stars.probed[place] = true
   f.stars.colonies[place] = sim.turn
   f.realm.claims[place] = sim.turn
  _:
   if not f.stars.has("charted"): f.stars.charted = {}
   f.stars.charted[place] = sim.turn
   sim.Armada.galaxies(f)[place] = sim.turn
 # Those who began there have homes already.
 f.realm.merge({"housed": {}})
 f.realm.housed[place] = int(folk)
 sim.Townships.folk(f)[place] = {"n": folk, "focus": "Industry"} if not "Balanced" in sim.Townships.FOCUS else {"n": folk, "focus": "Balanced"}

static func spread(sim, far):
 var how = int(sim.options.get("spread", 0))
 if how == 0: return
 var used = []
 for j in far:
  var scale = sim.Armada.ORDER[j]
  var all = grounds(sim, scale)
  if all.is_empty(): continue
  for f in sim.players:
   var place = all[0]
   if how == 1:
    var free = all.filter(func(k): return k not in used)
    if free.is_empty(): free = all
    # As far from the others as there is room for.
    var gap = func(k): return used.filter(func(u): return u in all).reduce(func(n, u): return minf(n, sim.Armada.where(sim, scale, k).distance_to(sim.Armada.where(sim, scale, u))), 1e12)
    if scale == "stellar" and used.any(func(u): return u in all): free.sort_custom(func(a, b): return gap.call(a) > gap.call(b))
    place = free[0]
    used.append(place)
   settle(sim, f, scale, place, 5.0 + 3.0 * far)
   ship(sim, f, "Settler", scale, place)

## Where a people could have made a home, the best first.
static func grounds(sim, scale):
 match scale:
  "planetary":
   var out = sim.system.bodies.filter(func(b): return b.kind == "Terrestrial" and not b.home).map(func(b): return b.name)
   return out + sim.Armada.bodies(sim.system).filter(func(k): return k not in out and sim.Realms.kind(sim, "planetary", k) in ["Moon", "Dwarf"])
  "stellar":
   var gx = sim.galaxy
   var list = range(gx.systems.size()).filter(func(i): return i != gx.home and not gx.systems[i].has("in") and gx.systems[i].kind in ["Star", "Binary"] and gx.systems[i].worlds > 0 and gx.polity_of(i) == null and gx.distance(i) < 26000.0 and sim.Starfolk.at(sim, gx.systems[i].name) == "")
   list.sort_custom(func(a, b): return gx.systems[a].habitable * 9000.0 - gx.distance(a) > gx.systems[b].habitable * 9000.0 - gx.distance(b))
   return list.map(func(i): return gx.systems[i].name)
 var all = sim.cosmos.galaxies.filter(func(g): return g.name != "Home galaxy")
 all.sort_custom(func(a, b): return a.pos.length() < b.pos.length())
 return all.map(func(g): return g.name)

## An alien home: the same country, in the colours and with the trees of another world.
static func dress(sim):
 if int(sim.options.get("home_look", 0)) != 1 or not sim.world.palette.is_empty(): return
 var w = sim.Aliens.wild(sim, "Home of %d" % sim.world.world_seed)
 var bios = {}
 for t in sim.world.tiles: bios[t.bio] = true
 sim.world.palette = sim.Aliens.palette(w, bios.keys() + ["Grassland", "Mountains", "Volcano", "Forest", "Savannah", "Desert"])
 sim.world.palette.Star = Color("ffeccb")
 sim.world.wild = w
