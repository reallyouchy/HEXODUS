extends RefCounted
## Craft of the three ages beyond the planet, how far they reach, the way they find, what they fight and what they take.
## A body, a star system or a galaxy is to a fleet what a tile is to a regiment.

## Laid out as units are on the ground: discovery, work, power, range, moves, material, look, domain, then the age and what it is for.
const CRAFT = {
"Patrol cutter": ["Global Positioning", 58, 56, 4, 13, "Components", "corvette", "Space", "planetary", "Light. Fast and cheap. Runs down raiders and carriers"],
"Pathfinder": ["Interstellar Propulsion", 78, 62, 5, 14, "Components", "skirmisher", "Space", "stellar", "Light. Fast and cheap. Runs down raiders and carriers"],
"Rift cutter": ["Black Hole Singularity", 130, 75, 6, 15, "Components", "corvette", "Space", "galactic", "Light. Fast and cheap. Runs down raiders and carriers"],
"Rail destroyer": ["Megastructural Engineering", 124, 96, 9, 5, "Components", "warship", "Space", "planetary", "Siege. Strikes from another world without being struck back"],
"Interstellar settler": ["Engineered Biospheres", 130, 0, 0, 6, "Components", "liner", "Space", "stellar", "Settles a star system with a world that can live, and brings twice the people"],
"Intergalactic settler": ["Black Hole Singularity", 230, 0, 0, 7, "Components", "liner", "Space", "galactic", "Settles a whole galaxy"],
"Repair tender": ["Reusable Heavy-Lift Spacecraft", 84, 0, 0, 7, "Components", "liner", "Space", "planetary", "Support. Mends every craft beside it by 20 HP a turn"],
"Boarding sloop": ["Reusable Heavy-Lift Spacecraft", 96, 72, 4, 10, "Components", "skirmisher", "Space", "planetary", "Raider. Takes a beaten ship as a prize instead of destroying it"],
"Drone carrier": ["Quantum Computing", 150, 90, 10, 5, "Components", "carrier", "Space", "planetary", "Carrier. Its drones reach the next world and take no harm there"],
"Void raider": ["Interstellar Propulsion", 118, 88, 5, 13, "Components", "skirmisher", "Space", "stellar", "Raider. Takes a beaten ship as a prize instead of destroying it"],
"Fleet tender": ["Interstellar Propulsion", 120, 0, 0, 9, "Components", "liner", "Space", "stellar", "Support. Mends every craft beside it by 20 HP a turn"],
"Star carrier": ["Superintelligent Systems", 196, 120, 12, 6, "Components", "carrier", "Space", "stellar", "Carrier. Its wings strike at the next star and take no harm there"],
"Hush warden": ["Dark Energy", 200, 60, 4, 9, "Components", "liner", "Space", "galactic", "Support. Mends craft beside it, and drives the Hush from a cluster it stands in"],
"Rift carrier": ["Superintelligent Systems", 290, 166, 14, 7, "Components", "carrier", "Space", "galactic", "Carrier. Opens doors for its wings beside a galaxy far away"],
# Hired ships: gold down, gold every turn, and no yard to wait for. Each is its age's raider under other colors.
"Belt privateer": ["Reusable Heavy-Lift Spacecraft", 96, 72, 4, 10, "Components", "skirmisher", "Space", "planetary", "A raider for hire: 60 gold in any settlement of yours and ready next turn. Costs 3 gold a turn, and leaves when you cannot pay"],
"Star corsair": ["Interstellar Propulsion", 118, 88, 5, 13, "Components", "skirmisher", "Space", "stellar", "A raider for hire: 130 gold in any settlement of yours and ready next turn. Costs 6 gold a turn, and leaves when you cannot pay"],
"Void condottiere": ["Big Bang Singularity", 184, 122, 7, 12, "Components", "skirmisher", "Space", "galactic", "A raider for hire: 260 gold in any settlement of yours and ready next turn. Costs 10 gold a turn, and leaves when you cannot pay"],
# Ballistics: one flight, one blow, and nothing left to shoot back at.
"Rail missile": ["Reusable Heavy-Lift Spacecraft", 40, 130, 14, 8, "Components", "missile", "Space", "planetary", "Ballistic. Strikes once, from here or from the next world, takes no harm and is spent"],
"Nova torpedo": ["Interstellar Propulsion", 45, 205, 16, 11, "Components", "missile", "Space", "stellar", "Ballistic. Strikes once, from here or from the next star, takes no harm and is spent"],
"Void torpedo": ["Black Hole Singularity", 90, 320, 16, 12, "Components", "missile", "Space", "galactic", "Ballistic. Strikes once, from here or from the next galaxy, takes no harm and is spent"],
# Civilian craft of the space ages. A probe looks at a place before anyone goes there; a station settles into orbit,
# becomes your settlement over it, opens its production and lets settlers land.
"Probe": ["Rocketry", 24, 0, 0, 14, "Components", "corvette", "Space", "planetary", "Civilian. Flies to a world, moon or belt and surveys it: its ground, its riches and its surface"],
"Orbital station": ["Rocketry", 54, 0, 0, 7, "Components", "liner", "Space", "planetary", "Civilian. Settles into orbit over a world, or beside a star, a belt or a comet as a deep space station. It becomes your settlement there: things can be built there"],
"Interstellar merchant": ["Interstellar Propulsion", 80, 0, 0, 9, "Components", "liner", "Space", "stellar", "Civilian. Works a route between star systems where stations or people wait"],
"Star probe": ["Interstellar Propulsion", 44, 0, 0, 15, "Components", "corvette", "Space", "stellar", "Civilian. Flies to a star system and surveys it and its worlds"],
"Interstellar station": ["Interstellar Propulsion", 96, 0, 0, 7, "Components", "liner", "Space", "stellar", "Civilian. Settles over a world of a star system and becomes your settlement there. Production opens and settlers can follow"],
"Intergalactic merchant": ["Black Hole Singularity", 130, 0, 0, 9, "Components", "liner", "Space", "galactic", "Civilian. Works a route between galaxies where stations or people wait"],
"Void probe": ["Black Hole Singularity", 80, 0, 0, 16, "Components", "corvette", "Space", "galactic", "Civilian. Crosses to another galaxy and charts it"],
"Intergalactic station": ["Black Hole Singularity", 150, 0, 0, 7, "Components", "liner", "Space", "galactic", "Civilian. Settles at the heart of another galaxy and becomes your settlement there. Production opens and settlers can follow"]}
## The probe and the station of each age.
const PROBES = {"planetary": "Probe", "stellar": "Star probe", "galactic": "Void probe"}
const STATIONS = {"planetary": "Orbital station", "stellar": "Interstellar station", "galactic": "Intergalactic station"}
## Merchants and settlers of each age. The first of each is the one known from the ground.
const TRADERS = {"planetary": "Merchant", "stellar": "Interstellar merchant", "galactic": "Intergalactic merchant"}
const SETTLERS = {"planetary": "Settler", "stellar": "Interstellar settler", "galactic": "Intergalactic settler"}
## Craft that had other names before 0.49.
const RENAMED = {"Space station": "Interstellar station", "Deep station": "Intergalactic station", "Colony ark": "Interstellar settler", "Galaxy seeder": "Intergalactic settler",
 "Survey cutter": "Patrol cutter", "Rift scout": "Rift cutter", "Mass driver barge": "Rail destroyer", "Warp frigate": "Star cruiser", "Lance cruiser": "Star cruiser", "Battle station": "Star cruiser", "World ship": "Heavy line ship"}
static func probe(s): return s.unit.kind in PROBES.values()
static func station(s): return s.unit.kind in STATIONS.values()
## Civilian craft carry no guns and are listed apart from combat units.
static func civilian(sim, k): return k in TRADERS.values() or k in SETTLERS.values() or k in PROBES.values() or k in STATIONS.values() or not weapon(sim, k) and spec(sim, k)[2] <= 0
## Every kind of craft, and the one each age flies: the newer takes the place of the older the moment it is known, on every
## map, for it does all that the older one did and goes farther.
const CLASSES = {
"Probe": ["Probe", "Star probe", "Void probe"], "Station": ["Orbital station", "Interstellar station", "Intergalactic station"],
"Settler": ["Settler", "Interstellar settler", "Intergalactic settler"], "Merchant": ["Merchant", "Interstellar merchant", "Intergalactic merchant"],
"Light": ["Patrol cutter", "Pathfinder", "Rift cutter"], "Medium": ["Orbital interceptor", "Escort corvette", "Filament runner"], "Heavy": ["Orbital fleet", "Star cruiser", "Heavy line ship"],
"Raider": ["Boarding sloop", "Void raider", "Phase skirmisher"], "Siege": ["Rail destroyer", "Siege monitor", "Void dreadnought"], "Carrier": ["Drone carrier", "Star carrier", "Rift carrier"],
"Support": ["Repair tender", "Fleet tender", "Hush warden"], "Mercenary": ["Belt privateer", "Star corsair", "Void condottiere"], "Ballistic": ["Rail missile", "Nova torpedo", "Void torpedo"]}
const FIGHTING = ["Light", "Medium", "Heavy", "Raider", "Siege", "Carrier", "Support", "Ballistic"]
static var classed = {}
static func class_of(k):
 if classed.is_empty(): for c in CLASSES: for x in CLASSES[c]: classed[x] = c
 return classed.get(k, "")
## The best craft of a class that this people can build and that can be used on a map of this scale, or "".
static func newest(sim, f, c, scale = "planetary"):
 var out = ""
 for i in range(ORDER.find(scale), 3):
  var k = CLASSES[c][i]
  if k in ["Merchant", "Settler"] or sim.has(spec(sim, k)[0], f): out = k
 return out
## What took this craft's place for these people, or "".
static func heir(sim, f, k):
 var c = class_of(k)
 if c == "": return ""
 var n = newest(sim, f, c, ORDER[CLASSES[c].find(k)])
 return n if n != k else ""
## A craft at a place of its own can be rebuilt as what took its place, for gold.
static func refit_price(sim, f, s): return sim.Money.dear(f, maxi(20, int(1.2 * spec(sim, heir(sim, f, s.unit.kind))[1] - 0.5 * spec(sim, s.unit.kind)[1])))
static func refit_check(sim, f, s):
 var k = heir(sim, f, s.unit.kind)
 if k == "" or k in TRADERS.values() or HIRE.has(k): return "Nothing newer to rebuild it as"
 if s.to: return "Still under way"
 if not (sim.Realms.home(sim, s.at) or sim.Townships.lived(sim, f, s.scale, s.at) or sim.Realms.station_at(f, s.at)): return "Only in a settlement of yours"
 if f.stock.get("Gold", 0) < refit_price(sim, f, s): return "Needs %d gold" % refit_price(sim, f, s)
 return ""
static func refit(sim, f, s):
 var why = refit_check(sim, f, s)
 if why: return why
 f.stock.Gold -= refit_price(sim, f, s)
 var was = sim.unit_name(s.unit)
 s.unit.kind = heir(sim, f, s.unit.kind)
 s.berth = sim.turn
 sim.log_event(f.id, "%s rebuilt as %s" % [was, s.unit.kind])
 return ""

## Which class has the better of which, as arms do on the ground. Hired ships are raiders like any other.
const BEATS = {"Light": ["Raider", "Carrier"], "Medium": ["Light", "Support"], "Heavy": ["Medium", "Light", "Raider"], "Raider": ["Siege", "Support"], "Carrier": ["Heavy", "Siege"], "Siege": ["Heavy"], "Ballistic": ["Heavy", "Siege"]}
## How each class fights, in the words the ground uses.
const WAYS = {"Light": "fast and cheap: runs down raiders and carriers", "Medium": "ranged: strikes and takes no harm in return", "Heavy": "melee: closes in, and both sides bleed", "Siege": "strikes the next place over without being struck back", "Raider": "takes a beaten ship as a prize", "Carrier": "strikes the next place over with its wings", "Support": "mends the craft beside it", "Ballistic": "strikes once and is spent"}
## Gold to hire, and gold every turn after that.
const HIRE = {"Belt privateer": [60, 3], "Star corsair": [130, 6], "Void condottiere": [260, 10]}
## "Medium (ranged)" and the like, for lists and cards.
static func trade(k):
 var r = role(k)
 return r + (" for hire" if HIRE.has(k) else {"Medium": " (ranged)", "Heavy": " (melee)"}.get(r, ""))
## Whether nothing can hit back at what it strikes, and how much of its strength a blow carries.
static func clear(s, far): return far or role(s.unit.kind) in ["Medium", "Ballistic"]
static func weight(s, far): return 1.0 if role(s.unit.kind) == "Ballistic" else (0.7 if far else (0.8 if role(s.unit.kind) == "Medium" else 1.0))
## The strength something defends with. A missile on its rack is hardly any help.
static func stand(sim, g, x): return sim.Realms.might(sim, g, x) * (0.15 if role(x.unit.kind) == "Ballistic" else 1.0)
static func role(k):
 var c = class_of(k)
 return "Raider" if c == "Mercenary" else (c if c in FIGHTING else "")
## How much harder one kind of craft hits another than its strength says.
static func edge(a, b): return 1.35 if role(b) in BEATS.get(role(a), []) else 1.0
## What tenders beside it mend in a turn.
static func tended(sim, f, s):
 var n = 0
 for x in sim.Realms.fleet_at(f, s.scale, s.at): if x != s: n = maxi(n, 20 if role(x.unit.kind) == "Support" else 0)
 for q in sim.posts: if q.get("star", "") == s.at and q.type == "Envoy" and q.get("overlord", -1) == f.id and not q.get("fallen", false): n = maxi(n, 20)
 return n
## Where gates of yours stand on a map, for the craft that step between them.
static func gates(sim, f, scale):
 var k = sim.Realms.GATES[scale]
 return f.realm.built.keys().filter(func(p): return k in f.realm.built[p] and not sim.Realms.still(sim, f, p)) if f.has("realm") and f.realm.has("raid") else []
## Which age the craft known from the ground belong to.
const AGES = {"Orbital fleet": "planetary", "Orbital interceptor": "planetary", "Escort corvette": "stellar", "Star cruiser": "stellar", "Siege monitor": "stellar", "Phase skirmisher": "galactic", "Filament runner": "galactic", "Void dreadnought": "galactic", "Heavy line ship": "galactic"}
const ORDER = ["planetary", "stellar", "galactic"]
const YARD = {"planetary": "Orbital shipyard", "stellar": "Stellar shipyard", "galactic": "Galactic shipyard"}
## Works that shoot back, by age.
const GUARDS = {"Orbital battery": 90.0, "Bastion": 160.0, "Void bastion": 280.0}

static func weapon(sim, k): return sim.Doom.ARMS.has(k)
static func spec(sim, k):
 if sim.UNITS.has(k): return sim.UNITS[k]
 if CRAFT.has(k): return CRAFT[k]
 var row = sim.Doom.ARMS[k]
 return [row[1], 60 + 20 * row[2].Components, 0, 0, 4, "Components", "weapon", "Weapon", row[0], row[5]]
static func age(sim, k):
 if AGES.has(k): return AGES[k]
 if not sim.UNITS.has(k): return spec(sim, k)[8]
 # Soldiers from the ground are as far from home as the age that raised them could reach.
 var need = sim.UNITS[k][0]
 return ORDER[clampi((sim.lore.nodes[need].age if sim.lore.nodes.has(need) else 0) - 12, 0, 2)]
static func settler(s): return s.unit.kind in SETTLERS.values()
static func warship(sim, s): return spec(sim, s.unit.kind)[2] > 0 and role(s.unit.kind) != "Ballistic"
static func label(sim, k): return {"Merchant": "Planetary merchant", "Settler": "Planetary settler"}.get(k, sim.title(k))

## Everything that can be laid down on a map of this scale: of each class the newest these people know. The ground's own
## merchant and settler go up from any place where your people live, until something better crosses the sky.
static func roster(sim, f, scale):
 var out = []
 for c in CLASSES:
  var k = newest(sim, f, c, scale)
  if k and k not in out: out.append(k)
 out.sort_custom(func(a, b): return spec(sim, a)[1] < spec(sim, b)[1])
 return out
static func arsenal(sim, scale): return sim.Doom.ARMS.keys().filter(func(k): return sim.Doom.ARMS[k][0] == scale)

## No more than this many of one kind may keep station at one place, for each people.
const CROWD = 4
static func crowded(sim, f, k, scale, place, but = null):
 var r = sim.Realms.state(f)
 var n = r.get("yard", []).filter(func(j): return j.kind == k and j.place == place).size()
 for s in r.fleet: if s != but and s.unit.kind == k and s.scale == scale and (s.at == place and not s.to or s.to and goal_of(s) == place): n += 1
 return "%s already has %d of these. That is all there is room for" % [place, CROWD] if n >= CROWD else ""

static func build_check(sim, f, k, place, scale):
 var R = sim.Realms
 if weapon(sim, k) and sim.Doom.ARMS[k][0] != scale: return "Not made on this map"
 if k not in sim.Treasures.DIGGERS and ORDER.find(age(sim, k)) < ORDER.find(scale): return "Made for shorter journeys"
 var full = crowded(sim, f, k, scale, place)
 if full: return full
 var need = spec(sim, k)[0]
 if k not in ["Merchant", "Settler"] and not sim.has(need, f): return "Requires " + need
 # Merchants, settlers, probes and stations are made in any settlement of yours: the home world, a town, or a station.
 var free = k in TRADERS.values() or k in SETTLERS.values() or HIRE.has(k) or k in PROBES.values() or k in STATIONS.values()
 if free and (R.home(sim, place) or sim.Townships.lived(sim, f, scale, place) or R.station_at(f, place)): return ""
 if free: return "Made only in a settlement of yours"
 if YARD[scale] not in R.stands(f, place): return "Needs a%s %s here" % ["n" if scale == "planetary" else "", YARD[scale].to_lower()]
 return ""

# ---- distances, reach and the way from one place to another

static func bodies(sky):
 var out = [sky.key]
 for b in sky.bodies:
  out.append(b.name)
  for m in b.moons: out.append(m.name)
 return out

static func places(sim, scale, near):
 match scale:
  "planetary": return bodies(sim.sky_of(near))
  "stellar": return sim.galaxy.inside(sim.galaxy.place_of(near)).map(func(s): return s.name)
 return sim.cosmos.galaxies.filter(func(g): return not sim.Doom.ruin(sim, g.name)).map(func(g): return g.name)

## Where a place lies: thousands of light years between stars, megaparsecs between galaxies, and among worlds the same
## drawn-in distances the map shows.
static func where(sim, scale, place):
 match scale:
  "planetary":
   var sky = sim.sky_of(place)
   if place == sky.key: return Vector3.ZERO
   var host = sky.parent_of(place)
   var b = host if host else sky.find(place)
   if b == null: return Vector3.ZERO
   sim.Realms.lanes(sim, sky)
   return sky.spot(b, sim.turn)
  "stellar": return sim.galaxy.systems[maxi(0, sim.galaxy.find(place))].pos / 1000.0
 return sim.cosmos.galaxies[maxi(0, sim.cosmos.find(place))].pos

## How far one leg can go.
static func leap(sim, s):
 var v = spec(sim, s.unit.kind)[4]
 return {"planetary": 1.3 * (13.0 + v), "stellar": 10.0 + 0.35 * v, "galactic": 30.0 + 2.0 * v}[s.scale] * (1.5 if s.scale == "stellar" and s.get("far", false) else 1.0)

## Turns one leg takes.
static func leg(sim, f, s, a, b, d = -1.0):
 var R = sim.Realms
 if d < 0.0 and s.scale != "planetary": d = where(sim, s.scale, a).distance_to(where(sim, s.scale, b))
 match s.scale:
  "planetary": return maxi(1, sim.sky_of(b).transfer(b, sim.turn, a)[0] - int(R.has(f, "Fuel depot")) - int("Lunar port" in f.projects) - int("Moon landing" in f.projects and R.speed(sim, s) > 5))
  "stellar": return maxi(1, ceili(d / (0.9 * R.speed(sim, s)) * (0.5 if R.has(f, "Pulsar clock") else 1.0)))
 return maxi(1, ceili(d / (2.0 * R.speed(sim, s))))

## Everywhere the next leg could end.
static func within(sim, s):
 if s.to: return []
 var far = leap(sim, s)
 var from = where(sim, s.scale, s.at)
 return places(sim, s.scale, s.at).filter(func(k): return k != s.at and where(sim, s.scale, k).distance_to(from) <= far)
## The gates it could step to from where it lies.
static func beyond(sim, f, s):
 var g = gates(sim, f, s.scale)
 return g.filter(func(k): return k != s.at and (s.scale != "planetary" or sim.sky_of(k) == sim.sky_of(s.at))) if s.at in g and not s.to else []

## The quickest way there, stop by stop, as [[place, turns so far], ...]. No leg is longer than the craft can go. Where
## no such way exists it jumps blind, which takes twice as long.
static func way(sim, f, s, goal):
 if goal == s.at: return []
 var all = places(sim, s.scale, s.at)
 s.far = f.has("tank_") or sim.Realms.has(f, "Pulsar lighthouse") if f.has("stock") else false
 var doors = gates(sim, f, s.scale).filter(func(k): return s.scale != "planetary" or k in all)
 # A gate may stand in another galaxy, and then the stars round it can be reached as well.
 if s.scale == "stellar" and doors:
  var seen = {sim.galaxy.place_of(s.at): true}
  for k in doors: if not seen.has(sim.galaxy.place_of(k)):
   seen[sim.galaxy.place_of(k)] = true
   if sim.galaxy.place_of(k) == sim.galaxy.place_of(goal): all = all + places(sim, s.scale, k)
 if goal not in all: return []
 var far = leap(sim, s)
 var spots = {}
 for k in all: spots[k] = where(sim, s.scale, k)
 var time = {s.at: 0}
 var back = {}
 var open = {s.at: true}
 var shut = {}
 while open:
  var a = ""
  for k in open: if a == "" or time[k] < time[a]: a = k
  if a == goal: break
  open.erase(a)
  shut[a] = true
  for b in all:
   if shut.has(b): continue
   var step = a in doors and b in doors
   if not step and spots[a].distance_to(spots[b]) > far: continue
   var t = time[a] + (1 if step else leg(sim, f, s, a, b, spots[a].distance_to(spots[b])))
   if not time.has(b) or t < time[b]:
    time[b] = t
    back[b] = a
    open[b] = true
 if not back.has(goal) and s.scale == "stellar" and sim.galaxy.place_of(goal) != sim.galaxy.place_of(s.at): return []
 if not back.has(goal): return [[goal, 2 * leg(sim, f, s, s.at, goal)]]
 var out = []
 var k = goal
 while k != s.at:
  out.push_front([k, time[k]])
  k = back[k]
 return out

static func fuel(sim, s, legs): return sim.Realms.fare(s) + legs - 1

static func send_check(sim, f, s, goal, path = null):
 var R = sim.Realms
 if s.has("route"): return "Close its trade route first"
 if s.to: return "Already under way"
 if s.get("berth", -1) == sim.turn: return "Bought this turn. It can set out next turn"
 if goal == s.at: return "Already there"
 var full = crowded(sim, f, s.unit.kind, s.scale, goal, s)
 if full: return full
 if sim.Tempests.grounded(sim, s.at): return "Nothing can set out until the %s has passed" % sim.Tempests.here(sim, s.at)[0].kind.to_lower()
 if s.scale == "planetary" and R.kind(sim, "planetary", goal) not in ["Home", "Moon", "Star"] and not sim.has("Reusable Heavy-Lift Spacecraft", f): return "Requires Reusable Heavy-Lift Spacecraft"
 if s.scale == "planetary" and sim.sky_of(goal) != sim.sky_of(s.at): return "In another star system. Leave for the stars first"
 # Settlers need no station over their own world to set out: the way to the Moon is enough.
 if not R.open(sim, f, s.scale) and not (s.scale == "planetary" and R.settler(s) and sim.Projects.stargazing(f)): return {"planetary": sim.Projects.waits(f), "stellar": "Requires Interstellar Propulsion", "galactic": "Requires Black Hole Singularity"}[s.scale]
 if R.kind(sim, s.scale, goal) in ["", "Void"]: return "Nothing to orbit there"
 if path == null: path = way(sim, f, s, goal)
 if path.is_empty(): return "No way there"
 var m = R.money(s.scale)
 # Craft among the worlds run on the electricity of their own reactors, and craft among the galaxies on dark energy they
 # gather as they go. Only the crossing between stars burns fuel.
 if m in R.CHARGE: return ""
 if R.purse(sim, f, m, s.at) < fuel(sim, s, path.size()) and s.get("tank", 0) < path.size(): return "%d stop%s need %d %s. %s has %d" % [path.size(), "" if path.size() == 1 else "s", fuel(sim, s, path.size()), m.to_lower(), s.at, int(R.purse(sim, f, m, s.at))]
 return ""

static func send(sim, f, s, goal, strike = false):
 var R = sim.Realms
 var path = way(sim, f, s, goal)
 var why = send_check(sim, f, s, goal, path)
 if why: return why
 # Fuel for the whole way comes from the store of the place left behind, which also fills the tank. Where there is none, the tank is what is left.
 var m = R.money(s.scale)
 var bill = fuel(sim, s, path.size())
 if m in R.CHARGE: pass
 elif R.purse(sim, f, m, s.at) >= bill:
  R.charge(sim, f, m, bill, s.at)
  while s.get("tank", 0) < 3 and R.purse(sim, f, m, s.at) >= R.fare(s) * 3:
   R.charge(sim, f, m, R.fare(s), s.at)
   s.tank = s.get("tank", 0) + 1
 else: s.tank -= path.size()
 s.erase("guard")
 s.path = path.map(func(e): return [e[0], e[1] + sim.turn])
 # Helium-3 burns hot enough to leave without waiting for a launch window.
 var wait = 0
 if s.scale == "planetary" and R.kind(sim, "planetary", s.at) == "Home":
  wait = mini(2, sim.sky_of(goal).transfer(path[0][0], sim.turn, s.at)[1])
  if wait and R.purse(sim, f, "Helium-3", s.at) >= 1:
   R.charge(sim, f, "Helium-3", 1, s.at)
   wait = 0
 if wait: for e in s.path: e[1] += wait
 if strike: s.strike = true
 else: s.erase("strike")
 depart(sim, s)
 return ""

static func depart(sim, s):
 s.since = sim.turn
 s.to = s.path[0][0]
 s.due = maxi(sim.turn + 1, s.path[0][1])
 s.path.pop_front()
static func goal_of(s): return s.path.back()[0] if s.get("path", []) else s.to
static func due_of(s): return s.path.back()[1] if s.get("path", []) else s.due

## It stops at the next place on its way.
static func halt(s):
 s.path = []
 s.erase("strike")

static func arrive(sim, f, s):
 var R = sim.Realms
 if s.at in gates(sim, f, s.scale) and s.to in gates(sim, f, s.scale): s.stepped = sim.turn
 s.at = s.to
 s.to = ""
 match s.scale:
  # Nothing but a probe surveys a place.
  "galactic": if not f.stars.has("charted"): f.stars.charted = {}
 if s.scale == "galactic" and s.unit.kind == "Hush warden" and R.node_of(sim, s.at) in R.state(f).hush:
  R.state(f).hush.erase(R.node_of(sim, s.at))
  sim.log_event(f.id, "The Hush draws back from %s" % s.at)
 sim.Finds.open(sim, f, s)
 # Nobody sails past an enemy who is waiting.
 var met = foes(sim, f, s, s.at).any(func(e): return e.has("fleet"))
 if s.get("path", []) and not met: return depart(sim, s)
 if s.get("path", []): sim.log_event(f.id, "%s was stopped by the enemy at %s" % [sim.unit_name(s.unit), s.at])
 else: sim.log_event(f.id, "%s reached %s" % [sim.unit_name(s.unit), s.at])
 s.path = []
 if s.get("strike", false):
  s.erase("strike")
  if strike_check(sim, f, s, s.at) == "": strike(sim, f, s, s.at)

# ---- between the maps

static func shift_check(sim, f, s, up):
 var R = sim.Realms
 if s.has("route"): return "Close its trade route first"
 if s.to: return "Still under way"
 var k = s.unit.kind
 # Craft of the planetary age stay with their star, those of the stellar age within the galaxy. Later ones go anywhere.
 var span = 2 if k in sim.Treasures.DIGGERS else ORDER.find(age(sim, k))
 if s.scale == "planetary":
  if not up: return "Already among the worlds"
  if not R.open(sim, f, "stellar"): return "Requires Interstellar Propulsion"
  return "" if span >= 1 else "Craft of the planetary age stay among the worlds of one star"
 if s.scale == "stellar":
  if not up: return "No worlds here to circle" if sim.sky(s.at).bodies.is_empty() else ""
  if not R.open(sim, f, "galactic"): return "Requires Black Hole Singularity or Space Navigation"
  return "" if span >= 2 else "Only craft of the galactic age can leave the galaxy"
 if up: return "There is nothing beyond"
 return "Nothing is left in there" if sim.Doom.ruin(sim, s.at) else ""

static func shift(sim, f, s, up):
 var why = shift_check(sim, f, s, up)
 if why: return why
 s.erase("guard")
 match s.scale:
  "planetary":
   s.at = sim.star_of(s.at)
   s.scale = "stellar"
  "stellar":
   s.scale = "galactic" if up else "planetary"
   s.at = sim.galaxy.place_of(s.at) if up else sim.sky(s.at).home_body()
  _:
   var gal = s.at
   sim.enter_galaxy(gal)
   s.at = sim.galaxy.systems[sim.galaxy.home].name if gal == "Home galaxy" else sim.galaxy.heart(gal)
   s.scale = "stellar"
   f.stars.probed[s.at] = true
 return ""

# ---- fighting

static func wage(sim, f, g, why):
 if g.id in f.war: return
 f.war.append(g.id)
 if f.id not in g.war: g.war.append(f.id)
 for e in [[f, g], [g, f]]: if e[0].has("allies"): e[0].allies.erase(e[1].id)
 g.opinion[f.id] -= 30
 sim.remember(g, f.id, 40.0, why)
 sim.log_event(g.id, "%s began a war   ·   %s" % [sim.label(f.id), why])
 sim.log_event(f.id, "You are at war with %s" % sim.label(g.id))

## How far guns carry. Long guns reach the next world, star or galaxy.
static func gun(sim, s):
 var n = spec(sim, s.unit.kind)[3]
 return {"planetary": 0.0 if n < 8 else float(n), "stellar": 0.0 if n < 6 else n * 0.5, "galactic": 0.0 if n < 6 else n * 2.0}[s.scale]
static func in_guns(sim, s, place):
 if place == s.at: return true
 var far = gun(sim, s)
 return not s.to and far > 0.0 and place in places(sim, s.scale, s.at) and where(sim, s.scale, s.at).distance_to(where(sim, s.scale, place)) <= far

static func holds(sim, g, scale, place):
 if not g.has("realm") or sim.Realms.home(sim, place): return false
 match scale:
  "planetary": return g.space.sites.has(place) or not g.space.get("worlds", {}).get(place, {}).get("habitats", []).is_empty()
  "stellar": return g.realm.claims.has(place) or g.stars.colonies.has(place)
 return g.stars.get("galaxies", {}).has(place)

## Fleets, works and people of those you are at war with, in the order they stand in the way.
static func foes(sim, f, s, place):
 var out = []
 if s.to: return out
 for id in f.war:
  if id >= sim.players.size() or not sim.players[id].has("realm"): continue
  var g = sim.players[id]
  for x in sim.Realms.fleet_at(g, s.scale, place): out.append({"who": id, "fleet": x})
  if out.is_empty() and sim.Realms.stands(g, place): out.append({"who": id, "works": sim.Realms.stands(g, place)})
  if out.is_empty() and holds(sim, g, s.scale, place): out.append({"who": id, "town": true})
 # An escort stands in front of what it guards.
 if out.is_empty(): return sim.Starfolk.foes(sim, f, s.scale, place)
 out.sort_custom(func(a, b): return a.has("fleet") and b.has("fleet") and stand(sim, sim.players[a.who], a.fleet) > stand(sim, sim.players[b.who], b.fleet))
 return out

## Every place where this fleet could find an enemy it knows of.
static func hostile(sim, f, s): return places(sim, s.scale, s.at).filter(func(k): return not foes(sim, f, s, k).is_empty())

static func shield(sim, f, place):
 var n = 0.0
 for k in GUARDS: if k in sim.Realms.stands(f, place): n += GUARDS[k]
 # A governor sees to walls and garrison here as in a city.
 return n + 3.0 * sim.Governors.at(sim, f, place, "guard") + sim.Governors.at(sim, f, place, "armor")
static func town_guard(sim, g, scale, place): return maxf(0.0, 30.0 + 9.0 * sim.Townships.people(sim, g, scale, place) - g.realm.get("siege", {}).get(place, 0.0))

static func strike_check(sim, f, s, place):
 if sim.Realms.trader(s): return "Merchants carry no guns"
 var once = role(s.unit.kind) == "Ballistic"
 if not warship(sim, s) and not once: return "Carries no guns"
 if s.get("spent", -1) == sim.turn: return "This fleet has acted this turn"
 if s.get("berth", -1) == sim.turn: return "Bought this turn. It can fight next turn"
 if s.to: return "Still under way"
 if not in_guns(sim, s, place): return "Out of range"
 return "" if foes(sim, f, s, place) or not once and place == s.at and s.scale == "stellar" and sim.Realms.natives(sim, f, place) else "No enemy there"

## What a strike would come to, before anyone gives the order.
static func odds(sim, f, s, place):
 var R = sim.Realms
 var all = foes(sim, f, s, place)
 var mine = maxf(5.0, R.might(sim, f, s))
 if all.is_empty():
  var q = R.natives(sim, f, place)
  return "Assault the %s   ·   strength %d against %d" % [q.name, mine, R.garrison(sim, f, q)] if q else ""
 var foe = all[0]
 var far = place != s.at
 if foe.has("fleet"): mine *= edge(s.unit.kind, foe.fleet.unit.kind)
 if foe.has("folk"): return sim.Starfolk.odds(sim, mine, foe, place, s, far)
 var g = sim.players[foe.who]
 if foe.has("fleet"):
  var theirs = maxf(5.0, edge(foe.fleet.unit.kind, s.unit.kind) * stand(sim, g, foe.fleet) * (1.3 if foe.fleet.get("guard", false) else 1.0) + shield(sim, g, place))
  var deal = clampi(int(42.0 * mine / theirs * weight(s, far)), 8, 100)
  var take = 0 if clear(s, far) or deal >= foe.fleet.unit.hp else clampi(int(32.0 * theirs / mine), 5, 90)
  return "%s of %s   ·   they lose about %d HP, you lose about %d" % [sim.unit_name(foe.fleet.unit), sim.label(g.id), deal, take] + ("   ·   destroyed" if deal >= foe.fleet.unit.hp else "")
 if foe.has("works"): return "Destroys one work of %s" % sim.label(g.id) + ("   ·   its battery fires back" if shield(sim, g, place) and not clear(s, far) else "")
 return "Lays siege to the people of %s   ·   %d strength left" % [sim.label(g.id), town_guard(sim, g, s.scale, place)]

## A fight out there. Both sides bleed by the ratio of their strength, and a battery fights for whoever built it.
const Skybattle = preload("res://src/skybattle.gd")
static func strike(sim, f, s, place):
 var why = strike_check(sim, f, s, place)
 if why: return why
 # A person who is attacked sees it when their turn comes.
 var all = foes(sim, f, s, place) if f.id >= sim.humans else []
 var seen = Skybattle.brief(sim, f, s, place) if all and all[0].get("who", -1) >= 0 and all[0].who < sim.humans else null
 var out = blow(sim, f, s, place)
 if seen: sim.sky_fights.append([all[0].who, Skybattle.close(sim, f, seen, true)])
 if role(s.unit.kind) == "Ballistic": sim.Realms.state(f).fleet.erase(s)
 return out
static var aimed = -1
static func blow(sim, f, s, place):
 var R = sim.Realms
 s.spent = sim.turn
 s.erase("guard")
 var all = foes(sim, f, s, place)
 if all.is_empty(): return R.assault(sim, f, s)
 # The one that was pointed at is shot at first.
 for e in all: if e.has("fleet") and e.fleet.unit.get("uid", -2) == aimed:
  all = [e]
  break
 var foe = all[0]
 var far = place != s.at
 var mine = maxf(5.0, R.might(sim, f, s)) * (edge(s.unit.kind, foe.fleet.unit.kind) if foe.has("fleet") else 1.0)
 if foe.has("folk"): return sim.Starfolk.fight(sim, f, s, foe, place, far, mine)
 var g = sim.players[foe.who]
 sim.Strata.sky_blood(sim, place, f.id, foe.who)
 var guard = shield(sim, g, place)
 if foe.has("works"):
  # Nobody is home but the machines. The battery goes first.
  var k = foe.works[0]
  for q in GUARDS: if q in foe.works: k = q
  if guard and not clear(s, far): s.unit.hp -= clampi(int(28.0 * guard / mine), 8, 60)
  if s.unit.hp <= 0: return R.lost(sim, f, s, "to the guns at " + place)
  g.realm.built[place].erase(k)
  if not far: R.put(sim, f, place, "Components", 1 + int(R.STRUCTURES[k][2] / 3.0))
  sim.log_event(f.id, "%s destroyed at %s%s" % [k, place, "" if far else "   ·   salvage taken"])
  sim.log_event(g.id, "%s destroyed your %s at %s" % [sim.label(f.id), k.to_lower(), place])
  return ""
 if foe.has("town"):
  if not g.realm.has("siege"): g.realm.siege = {}
  g.realm.siege[place] = g.realm.siege.get(place, 0.0) + mine * (0.3 if far else 0.45)
  var left = town_guard(sim, g, s.scale, place)
  s.flash = sim.turn
  if left > 0.0 or far:
   sim.log_event(f.id, "Siege of %s   ·   %d strength left" % [place, left])
   sim.log_event(g.id, "%s is laying siege to %s" % [sim.label(f.id), place])
   return ""
  capture(sim, f, g, s.scale, place)
  return ""
 var x = foe.fleet
 var theirs = maxf(5.0, edge(x.unit.kind, s.unit.kind) * stand(sim, g, x) * (1.3 if x.get("guard", false) else 1.0) + guard)
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, s.unit.uid, x.unit.uid])
 x.unit.hp -= clampi(int(42.0 * mine / theirs * weight(s, far) * rng.randf_range(0.8, 1.2)), 8, 100)
 if x.unit.hp > 0 and not clear(s, far): s.unit.hp -= clampi(int(32.0 * theirs / mine * rng.randf_range(0.8, 1.2)), 5, 90)
 s.unit.xp = s.unit.get("xp", 0) + 3
 s.unit.rank = maxi(s.unit.get("rank", 0), mini(5, int(s.unit.xp / 9.0)))
 s.flash = sim.turn
 x.flash = sim.turn
 if x.unit.hp <= 0:
  R.lost(sim, g, x, "to " + sim.label(f.id))
  if role(s.unit.kind) == "Raider" and not far and s.unit.hp > 0:
   x.unit.owner = f.id
   x.unit.hp = 25
   for k in ["guard", "path", "route", "strike"]: x.erase(k)
   R.state(f).fleet.append(x)
   sim.log_event(f.id, "%s was taken as a prize" % sim.unit_name(x.unit))
  sim.honor(f, 5)
  sim.log_event(f.id, "%s destroyed the enemy at %s" % [sim.unit_name(s.unit), place])
 if s.unit.hp <= 0: R.lost(sim, f, s, "at " + place)
 return ""

## A place changes hands with its people, its stores and its towns.
static func capture(sim, f, g, scale, place):
 var bags = [[g.realm.claims, f.realm.claims], [g.realm.get("folk", {}), sim.Townships.folk(f)], [g.realm.get("stores", {}), stores(f)]]
 match scale:
  "planetary": bags += [[g.space.sites, f.space.sites], [g.space.get("worlds", {}), sim.worlds(f)]]
  "stellar": bags += [[g.stars.colonies, f.stars.colonies]]
  _: bags += [[g.stars.get("galaxies", {}), galaxies(f)]]
 for e in bags: if e[0].has(place):
  # Where both peoples lived side by side, the towns and the stores of the two become one.
  if e[1].has(place) and e[0][place] is Dictionary:
   var a = e[1][place]
   var b = e[0][place]
   for k in b: a[k] = a[k] + b[k] if a.has(k) and (b[k] is int or b[k] is float or b[k] is Array) and typeof(a[k]) == typeof(b[k]) else (a[k] if a.has(k) else b[k])
  else: e[1][place] = e[0][place]
  e[0].erase(place)
 g.realm.get("siege", {}).erase(place)
 if g.realm.has("yard"): g.realm.yard = g.realm.yard.filter(func(j): return j.place != place)
 sim.honor(f, 20)
 sim.log_event(f.id, "%s is yours" % place)
 sim.log_event(g.id, "%s took %s" % [sim.label(f.id), place])

static func stores(f):
 if not f.realm.has("stores"): f.realm.stores = {}
 return f.realm.stores
static func galaxies(f):
 if not f.stars.has("galaxies"): f.stars.galaxies = {}
 return f.stars.galaxies

# ---- settling stars and galaxies

static func found_check(sim, f, s):
 var R = sim.Realms
 if not settler(s): return "Carries no settlers"
 if s.to: return "Still under way"
 if R.home(sim, s.at): return "Send them to another place first"
 if not R.station_at(f, s.at): return "Establish %s here first" % R.a_station(sim, s.scale, s.at)
 # Several peoples can live side by side on one world or round one star, as long as they are not at war.
 for o in sim.players: if o.id != f.id and o.id in f.war and holds(sim, o, s.scale, s.at): return "%s holds this place, and you are at war" % sim.label(o.id)
 var folk = sim.Starfolk.at(sim, s.at)
 if folk and s.scale == sim.Starfolk.row(sim, folk).scale: return "The %s hold this place" % folk
 match s.scale:
  "planetary": return sim.settle_check(s)
  "stellar":
   if f.stars.colonies.has(s.at): return "Your people already live here"
   var i = sim.galaxy.find(s.at)
   if R.natives(sim, f, s.at): return "Another people lives here"
   if sim.galaxy.systems[i].habitable < 1 and "Ringworld" not in R.stands(f, s.at): return "No world here can be lived on. A ringworld or seed ships would change that"
  _:
   if R.kind(sim, "galactic", s.at) != "Galaxy": return "Nothing is left here"
   if galaxies(f).has(s.at): return "Your people already live here"
   if R.node_of(sim, s.at) in R.state(f).hush: return "The Hush holds this cluster"
 return ""

static func found(sim, f, s):
 var why = found_check(sim, f, s)
 if why: return why
 if s.scale == "stellar":
  f.stars.colonies[s.at] = sim.turn
  f.stars.probed[s.at] = true
 else: galaxies(f)[s.at] = sim.turn
 sim.Townships.folk(f)[s.at] = {"n": {"Settler": 2.0, "Interstellar settler": 4.0, "Intergalactic settler": 8.0}[s.unit.kind], "focus": "Balanced"}
 f.realm.fleet.erase(s)
 if f.id < sim.humans and not f.realm.get("kept", {}).has(s.at): sim.Stewards.far_new(f, s.at)
 sim.honor(f, 10)
 sim.log_event(f.id, "Your people settled " + s.at)
 return ""

# ---- how the computer peoples command theirs, once they are among the stars

static func think(sim, f):
 var R = sim.Realms
 var r = R.state(f)
 for s in r.fleet.duplicate():
  if s.unit.kind in sim.Treasures.DIGGERS:
   sim.Strata.sky_think(sim, f, s)
   continue
  if s.to or s not in r.fleet or s.has("route") or s.scale == "planetary" or weapon(sim, s.unit.kind): continue
  if settler(s):
   if found_check(sim, f, s) == "":
    found(sim, f, s)
    continue
   var near = within(sim, s).filter(func(k): return found_check(sim, f, {"unit": s.unit, "at": k, "to": "", "scale": s.scale}) == "")
   if near: send(sim, f, s, near[0])
   continue
  if not warship(sim, s): continue
  var prey = hostile(sim, f, s) if f.war else []
  var close = prey.filter(func(k): return strike_check(sim, f, s, k) == "")
  if close and s.unit.hp > 35: strike(sim, f, s, close[0])
  elif r.raid and s.scale == "stellar" and s.at not in r.raid: send(sim, f, s, r.raid.keys()[0])
  elif prey and s.unit.hp > 60: send(sim, f, s, prey[(sim.turn + s.unit.uid) % prey.size()], true)
  elif not prey:
   # In quiet years a strong fleet hunts corsairs, whose dens hold gold.
   var dens = sim.Starfolk.ours(sim, s.scale).filter(func(n): return sim.Starfolk.row(sim, n).kind == "corsair" and sim.Starfolk.hostile(sim, f, n) and sim.Starfolk.known(sim, f, n)) if s.unit.hp > 80 else []
   var den = sim.Starfolk.row(sim, dens[0]).seat if dens else ""
   if den and strike_check(sim, f, s, den) == "": strike(sim, f, s, den)
   elif den and s.at != den and (sim.turn + s.unit.uid) % 6 == 0: send(sim, f, s, den, true)
   else: s.guard = true
 if (sim.turn + f.id) % 5 or not R.open(sim, f, "stellar"): return
 var hub = sim.galaxy.systems[sim.galaxy.home].name
 # Works and wonders go up at the stars they hold, one at a time.
 for place in f.stars.colonies.keys() + r.claims.keys() + R.stations(f).keys().filter(func(k): return sim.galaxy.find(k) >= 0):
  if not R.queue(f, place).is_empty() or r.raid.has(place): continue
  var fit = R.STRUCTURES.keys().filter(func(k): return R.STRUCTURES[k][0] == "stellar" and k != "Ringworld" and R.build_check(sim, f, k, place) == "" and R.dues(sim, f, k, place) == "")
  if fit:
   R.build(sim, f, fit[(sim.turn + f.id) % fit.size()], place)
   break
 var idle = R.queue(f, hub).is_empty()
 if not idle: return
 if YARD.stellar not in R.stands(f, hub):
  if R.build_check(sim, f, YARD.stellar, hub) == "": R.build(sim, f, YARD.stellar, hub)
  return
 var ours = r.fleet.filter(func(s): return s.scale == "stellar")
 if ours.filter(func(s): return warship(sim, s)).size() < 3:
  var kinds = roster(sim, f, "stellar").filter(func(k): return spec(sim, k)[2] > 0)
  # Not always the same hull, so that a fleet has an answer to more than one kind of enemy.
  var k = kinds[-1 - (sim.turn + f.id) % mini(3, kinds.size())] if kinds else ""
  if k and R.dues(sim, f, k, hub) == "": R.ship(sim, f, k, hub, "stellar")
 elif not ours.any(settler):
  var ark = newest(sim, f, "Settler", "stellar")
  if ark and R.dues(sim, f, ark, hub) == "": R.ship(sim, f, ark, hub, "stellar")
