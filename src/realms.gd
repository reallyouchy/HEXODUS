extends RefCounted
## The three ages beyond the planet. Each has its own map, currency, structures, projects and danger.
##  Planetary: orbits move, so routes lengthen and shorten. The star's light becomes Energy, and flares put it out.
##  Stellar:   systems are claimed within reach of a relay. Antimatter grows there, and raiders come for it.
##  Galactic:  galaxies lie on filaments. Dark energy flows home only along open ones, and the Hush closes them.
const SCALES = {
"planetary": ["Planetary age", "Energy", "Orbit", "Collect the light of your star, mine the belt and move your people off one world."],
"stellar": ["Stellar age", "Antimatter", "Space", "Claim systems within reach of a relay and hold them against raiders."],
"galactic": ["Galactic age", "Dark energy", "Exodus", "Open the filaments between galaxies and keep the Hush from closing them."]}
const REACH = 7500.0

## name: [scale, discovery, components, realm currency, kinds of place, what it gives each turn, text, icon]
const STRUCTURES = {
"Solar collector": ["planetary", "Rocketry", 1, 0, ["Star", "Terrestrial", "Moon"], {"Energy": 3}, "+3 energy", "Solar farm"],
"Radiation shield": ["planetary", "Lasers", 2, 6, ["Home"], {}, "Solar storms no longer empty your batteries", "Orbit"],
"Fuel depot": ["planetary", "Reusable Heavy-Lift Spacecraft", 2, 6, ["Gas giant", "Ice giant", "Moon"], {}, "Every crossing takes a turn less", "Launch pad"],
"Belt foundry": ["planetary", "Megastructural Engineering", 2, 10, ["Belt", "Dwarf"], {"Steel": 3, "Aluminium": 2}, "+3 steel and +2 aluminium", "Foundry"],
"Orbital shipyard": ["planetary", "Megastructural Engineering", 3, 14, ["Home", "Moon"], {"Components": 1}, "+1 component", "Spaceport"],
"Orbital habitat": ["planetary", "Artificial Gravity", 3, 12, ["Home", "Terrestrial", "Moon", "Dwarf"], {"food": 6, "prod": 3}, "+6 food and +3 production at home", "Orbit"],
"Ice observatory": ["planetary", "Astrobiology", 2, 8, ["Comet", "Dwarf", "Ice giant"], {"sch": 6}, "+6 science", "Research lab"],
"Dyson swarm": ["planetary", "Stellar Megastructures", 8, 60, ["Star"], {"Energy": 24}, "+24 energy", "Satellite"],
"Relay": ["stellar", "Interstellar Propulsion", 2, 0, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula", "Black hole"], {}, "Systems within 7,500 light years can be claimed", "Broadcast tower"],
"Starlifter": ["stellar", "Stellar Engineering Science", 3, 6, ["Star", "Binary"], {"Antimatter": 3}, "+3 antimatter", "Refinery"],
"Penrose engine": ["stellar", "Black Hole Singularity", 6, 20, ["Black hole"], {"Antimatter": 9}, "+9 antimatter from a spinning black hole", "Orbit"],
"Star nursery": ["stellar", "Stellar Engineering Science", 3, 8, ["Nebula", "Star cluster"], {"sch": 8}, "+8 science", "Research lab"],
"Pulsar clock": ["stellar", "Space Navigation", 3, 8, ["Neutron star"], {}, "Fleets between the stars cross in half the time", "Lunar port"],
"Ringworld": ["stellar", "Stellar Megastructures", 8, 30, ["Star", "Binary"], {"food": 16, "prod": 14}, "+16 food and +14 production at home", "Star ark"],
"Bastion": ["stellar", "Stellar Megastructures", 4, 10, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula", "Black hole"], {}, "Raiders break against it", "Missile silo"],
"Filament gate": ["galactic", "Black Hole Singularity", 4, 0, ["Galaxy"], {}, "Opens this cluster, so its filaments carry dark energy", "Launch pad"],
"Void well": ["galactic", "Dark Energy", 5, 10, ["Galaxy"], {"Dark energy": 5}, "+5 dark energy while a path home is open", "Black hole"],
"Beacon": ["galactic", "Space Navigation", 4, 12, ["Galaxy"], {}, "The Hush cannot take this cluster", "Satellite"],
"Galactic archive": ["galactic", "Universal Law", 5, 16, ["Galaxy"], {"sch": 14}, "+14 science while a path home is open", "Library"]}

## name: [scale, discovery, components, realm currency, kinds, turns, what comes home, text, repeats]
const PROJECTS = {
"Asteroid capture": ["planetary", "Reusable Heavy-Lift Spacecraft", 2, 4, ["Belt"], 6, {"Iron": 14, "Aluminium": 8, "Copper": 6}, "Tow a metal asteroid home: 14 iron, 8 aluminium, 6 copper", true],
"Giant skimming": ["planetary", "Fusion Power", 2, 4, ["Gas giant", "Ice giant"], 7, {"Helium-3": 12}, "Scoop fuel from the clouds: 12 helium-3", true],
"Comet harvest": ["planetary", "Astrobiology", 2, 4, ["Comet"], 6, {"growth": 6}, "Water and organics: every city gains 6 food", true],
"Grand tour": ["planetary", "Global Positioning", 1, 0, ["Gas giant"], 8, {"survey": 1, "culture": 20}, "One probe passes every world: all bodies surveyed, +20 culture", false],
"Planetary defense": ["planetary", "Lasers", 3, 10, ["Home"], 5, {"culture": 25, "guard": 1}, "Turns aside comets and asteroids for good", false],
"Census of stars": ["stellar", "Interstellar Propulsion", 2, 4, ["Black hole", "Star cluster"], 6, {"survey": 1, "culture": 20}, "Surveys every system within 12,000 light years", false],
"Seed ships": ["stellar", "Engineered Biospheres", 4, 10, ["Star", "Binary"], 8, {"seed": 1}, "Makes one more world here habitable", true],
"Great peace": ["stellar", "Galactic Charter", 4, 24, ["Star", "Binary"], 8, {"peace": 1, "culture": 40}, "Ends raids for good, +10 relations with every polity", false],
"Lantern": ["galactic", "Dark Energy", 3, 12, ["Galaxy"], 4, {"dispel": 1}, "Drives the Hush from this cluster", true],
"Rekindling": ["galactic", "Universal Consciousness", 10, 80, ["Galaxy"], 12, {"rekindle": 1, "culture": 100}, "Ends the Hush everywhere, for good", false]}

static func state(f):
 if not f.has("realm"): f.realm = {"Energy": 6.0, "Dark energy": 0.0, "built": {}, "fleet": [], "work": [], "done": [], "claims": {}, "hush": [], "raid": {}, "storm": -99}
 if f.realm.has("Antimatter"):
  f.stock.Antimatter = f.stock.get("Antimatter", 0) + int(f.realm.Antimatter)
  f.realm.erase("Antimatter")
 return f.realm

## Antimatter lies in the common stockpile with everything else a people can count. The other two are only ever charge.
static func purse(f, m): return f.stock.get(m, 0) if m == "Antimatter" else state(f)[m]
static func charge(sim, f, m, n):
 if m == "Antimatter": sim.spend(f, m, n)
 else: state(f)[m] -= n

static func open(sim, f, scale):
 match scale:
  "planetary": return sim.Projects.spacefaring(f)
  "stellar": return sim.has("Interstellar Propulsion", f) or sim.has("Stellar Engineering Science", f)
 return sim.has("Black Hole Singularity", f) or sim.has("Space Navigation", f)

static func money(scale): return SCALES[scale][1]
static func stands(f, place): return state(f).built.get(place, [])
static func has(f, thing): return state(f).built.values().any(func(a): return thing in a)

static func kind(sim, scale, place):
 match scale:
  "planetary": return "Star" if place == "Star" else sim.system.kind_of(place)
  "stellar":
   var i = sim.galaxy.find(place)
   return sim.galaxy.systems[i].kind if i >= 0 else ""
 return "Galaxy" if sim.cosmos.find(place) >= 0 else ""

## Whether a people has a footing in a place to build on.
static func footing(sim, f, scale, place):
 match scale:
  "planetary": return "" if place == "Star" or kind(sim, scale, place) == "Home" or f.space.probed.has(place) else "Send a probe first"
  "stellar": return "" if held(sim, f, place) else "Claim this system first"
 return "" if sim.cosmos.find(place) == 0 or f.stars.get("charted", {}).has(place) else "Chart this galaxy first"

static func build_check(sim, f, k, place):
 var row = STRUCTURES[k]
 if kind(sim, row[0], place) not in row[4]: return "Cannot stand here"
 if not sim.has(row[1], f): return "Requires " + row[1]
 var foot = footing(sim, f, row[0], place)
 if foot: return foot
 if k in stands(f, place): return "Already built"
 return dues(f, row)

static func dues(f, row):
 if f.stock.get("Components", 0) < row[2]: return "Needs %d components" % row[2]
 if purse(f, money(row[0])) < row[3]: return "Needs %d %s" % [row[3], money(row[0]).to_lower()]
 return ""

static func pay(sim, f, row):
 sim.spend(f, "Components", row[2])
 charge(sim, f, money(row[0]), row[3])

static func build(sim, f, k, place):
 var why = build_check(sim, f, k, place)
 if why: return why
 pay(sim, f, STRUCTURES[k])
 var r = state(f)
 if not r.built.has(place): r.built[place] = []
 r.built[place].append(k)
 sim.log_event(f.id, "%s raised at %s" % [k, place])
 return ""

static func project_check(sim, f, k, place):
 var row = PROJECTS[k]
 if kind(sim, row[0], place) not in row[4]: return "Cannot be done here"
 if not sim.has(row[1], f): return "Requires " + row[1]
 var foot = footing(sim, f, row[0], place)
 if foot: return foot
 if not row[8] and k in state(f).done: return "Already done"
 if state(f).work.any(func(w): return w.kind == k and (w.place == place or not row[8])): return "Under way"
 if k == "Lantern" and node_of(sim, place) not in state(f).hush: return "The Hush is not here"
 return dues(f, row)

static func begin(sim, f, k, place):
 var why = project_check(sim, f, k, place)
 if why: return why
 pay(sim, f, PROJECTS[k])
 state(f).work.append({"kind": k, "place": place, "since": sim.turn, "due": sim.turn + PROJECTS[k][5]})
 sim.log_event(f.id, "%s begins at %s" % [k, place])
 return ""

static func finish(sim, f, w):
 var r = state(f)
 var row = PROJECTS[w.kind]
 if w.kind not in r.done: r.done.append(w.kind)
 for g in row[6]:
  var n = row[6][g]
  match g:
   "culture": sim.honor(f, n)
   "growth": for c in sim.towns(f.id): c.food += n
   "guard", "rekindle", "peace": r[g] = true
   "seed": sim.galaxy.systems[sim.galaxy.find(w.place)].habitable += 1
   "dispel": r.hush.erase(node_of(sim, w.place))
   "survey":
    if row[0] == "planetary": for b in sim.system.bodies: for o in [b] + b.moons: f.space.probed[o.name] = true
    else: for i in sim.galaxy.systems.size(): if sim.galaxy.distance(i) < 12000.0: f.stars.probed[sim.galaxy.systems[i].name] = true
   _: sim.gain(f, g, n)
 if w.kind == "Great peace": for c in sim.ties.contacts(f).values(): c.rel += 10
 if w.kind == "Rekindling": r.hush = []
 sim.log_event(f.id, "%s complete   ·   %s" % [w.kind, row[7]])

# ---- planetary: fleets and moving worlds

## Craft can always climb. Anything else rides a heavy lifter.
static func orbit_check(sim, f, u):
 if not sim.Projects.spacefaring(f): return "Complete the Moon landing first"
 if sim.UNITS[u.kind][7] != "Space" and not sim.has("Reusable Heavy-Lift Spacecraft", f): return "Requires Reusable Heavy-Lift Spacecraft"
 if sim.UNITS[u.kind][7] == "Sea": return "Ships of the sea stay at sea"
 if u.mp <= 0: return "Needs movement"
 var c = sim.city_at(u.at)
 if not (c and c.owner == f.id) and sim.world.tiles[u.at].improvement != sim.Projects.PAD and sim.UNITS[u.kind][7] != "Space": return "Lift off from a city or a launch pad"
 if sim.UNITS[u.kind][7] != "Space" and f.stock.get("Components", 0) < 1: return "Needs 1 component"
 return ""

static func orbit(sim, f, u):
 var why = orbit_check(sim, f, u)
 if why: return why
 if sim.UNITS[u.kind][7] != "Space": sim.spend(f, "Components", 1)
 sim.units.erase(u)
 state(f).fleet.append({"unit": u, "at": sim.system.bodies[2].name, "to": "", "since": sim.turn, "due": sim.turn, "scale": "planetary"})
 sim.log_event(f.id, "%s reached orbit" % sim.unit_name(u))
 return ""

static func land_check(sim, f, s):
 if s.to: return "Still under way"
 if s.scale != "planetary" or kind(sim, "planetary", s.at) != "Home": return "Return to your home world first"
 return "" if landing(sim, f, s) >= 0 else "No open ground near your cities"

static func landing(sim, f, s):
 for c in sim.towns(f.id):
  for i in [c.at] + sim.world.neighbors(c.at):
   if not sim.world.tiles[i].water and not sim.units.any(func(o): return o.at == i): return i
 return -1

static func land(sim, f, s):
 var why = land_check(sim, f, s)
 if why: return why
 s.unit.at = landing(sim, f, s)
 s.unit.mp = 0
 sim.units.append(s.unit)
 state(f).fleet.erase(s)
 sim.refresh_vision(f)
 return ""

static func speed(sim, s): return sim.UNITS[s.unit.kind][4]
static func power(sim, s): return sim.UNITS[s.unit.kind][2] * s.unit.hp / 100.0

static func trip(sim, f, s, place):
 match s.scale:
  "planetary":
   var plan = sim.system.transfer(place, sim.turn) if kind(sim, "planetary", place) != "Home" else sim.system.transfer(s.at, sim.turn)
   return maxi(1, plan[0] + plan[1] - int(has(f, "Fuel depot")) - int("Lunar port" in f.projects) - int("Spacewalk" in f.projects and speed(sim, s) > 5))
  "stellar":
   var gx = sim.galaxy
   var ly = gx.systems[gx.find(place)].pos.distance_to(gx.systems[gx.find(s.at)].pos)
   return maxi(1, ceili(ly / (450.0 * speed(sim, s)) * (0.5 if has(f, "Pulsar clock") else 1.0)))
 return 4

static func fare(s): return {"planetary": 1, "stellar": 2, "galactic": 3}[s.scale]

static func send_check(sim, f, s, place):
 if s.to: return "Already under way"
 if place == s.at: return "Already there"
 if s.scale == "planetary" and place != "Star" and kind(sim, "planetary", place) not in ["Home", "Moon"] and not sim.has("Reusable Heavy-Lift Spacecraft", f): return "Requires Reusable Heavy-Lift Spacecraft"
 if s.scale == "stellar" and not open(sim, f, "stellar"): return "Requires Interstellar Propulsion"
 if place == "Star" or kind(sim, s.scale, place) == "": return "Nothing to orbit there"
 if purse(f, money(s.scale)) < fare(s): return "Needs %d %s" % [fare(s), money(s.scale).to_lower()]
 return ""

static func send(sim, f, s, place):
 var why = send_check(sim, f, s, place)
 if why: return why
 charge(sim, f, money(s.scale), fare(s))
 s.to = place
 s.since = sim.turn
 s.due = sim.turn + trip(sim, f, s, place)
 return ""

## A fleet at the home world can leave for the stars, and come back the same way.
static func shift(sim, f, s):
 if s.to: return "Still under way"
 if s.scale == "planetary":
  if not open(sim, f, "stellar"): return "Requires Interstellar Propulsion"
  if sim.UNITS[s.unit.kind][7] != "Space": return "Only spacecraft can cross between stars"
  if kind(sim, "planetary", s.at) != "Home": return "Return to your home world first"
  s.scale = "stellar"
  s.at = sim.galaxy.systems[sim.galaxy.home].name
 else:
  if s.at != sim.galaxy.systems[sim.galaxy.home].name: return "Return to your home system first"
  s.scale = "planetary"
  s.at = sim.system.bodies[2].name
 return ""

static func fleet_at(f, scale, place): return state(f).fleet.filter(func(s): return s.scale == scale and s.at == place and not s.to)

# ---- stellar: claims

static func held(sim, f, place): return place == sim.galaxy.systems[sim.galaxy.home].name or state(f).claims.has(place) or f.stars.colonies.has(place)

static func in_reach(sim, f, place):
 var gx = sim.galaxy
 var here = gx.systems[gx.find(place)].pos
 if here.distance_to(gx.systems[gx.home].pos) <= REACH: return true
 for k in state(f).built: if "Relay" in state(f).built[k]: if gx.systems[gx.find(k)].pos.distance_to(here) <= REACH: return true
 return false

static func claim_cost(f): return 2 + state(f).claims.size()
static func claim_check(sim, f, place):
 if held(sim, f, place): return "Already yours"
 if not f.stars.probed.has(place): return "Survey it first"
 if not in_reach(sim, f, place): return "Out of reach. Build a relay nearer"
 var c = claim_cost(f)
 if purse(f, "Antimatter") < c: return "Needs %d antimatter" % c
 return ""

static func claim(sim, f, place):
 var why = claim_check(sim, f, place)
 if why: return why
 charge(sim, f, "Antimatter", claim_cost(f))
 state(f).claims[place] = sim.turn
 var q = sim.galaxy.polity_of(sim.galaxy.find(place))
 if q and sim.ties.contacts(f).has(q.name) and "Non-aggression" not in sim.ties.contacts(f)[q.name].treaties: sim.ties.contacts(f)[q.name].rel -= 8
 sim.log_event(f.id, "Claimed the %s system" % place)
 return ""

# ---- galactic: filaments

static func node_of(sim, place):
 var i = sim.cosmos.find(place)
 var best = 0
 for k in sim.cosmos.nodes.size(): if sim.cosmos.nodes[k].distance_to(sim.cosmos.galaxies[i].pos) < sim.cosmos.nodes[best].distance_to(sim.cosmos.galaxies[i].pos): best = k
 return best

static func gates(sim, f):
 var out = {0: true}
 for k in state(f).built: if "Filament gate" in state(f).built[k]: out[node_of(sim, k)] = true
 return out

## Clusters joined to home by open filaments. A gate opens its own cluster and every filament leading from it.
static func network(sim, f):
 var r = state(f)
 var g = gates(sim, f)
 var seen = {0: true}
 var todo = [0]
 while todo:
  var a = todo.pop_back()
  for e in sim.cosmos.filaments:
   var b = e[1] if e[0] == a else (e[0] if e[1] == a else -1)
   if b < 0 or seen.has(b) or b in r.hush or not (g.has(a) or g.has(b)): continue
   seen[b] = true
   if g.has(b): todo.append(b)
 return seen

static func beacons(sim, f):
 var out = {0: true}
 for k in state(f).built: if "Beacon" in state(f).built[k]: out[node_of(sim, k)] = true
 return out

# ---- turns

## What the realms send home, credited to the capital: "food", "prod" or "sch".
static func yields(sim, f, key):
 if not f.has("realm"): return 0
 var total = 0
 var net = null
 for place in f.realm.built:
  if f.realm.raid.has(place): continue
  for k in f.realm.built[place]:
   var n = STRUCTURES[k][5].get(key, 0)
   if n and STRUCTURES[k][0] == "galactic":
    if net == null: net = network(sim, f)
    if not net.has(node_of(sim, place)): n = 0
   total += n
 return total

static func income(sim, f):
 var out = {"Energy": 0.0, "Antimatter": 0.0, "Dark energy": 0.0}
 var r = state(f)
 if sim.Projects.spacefaring(f): out.Energy += 1.0
 for m in out: out[m] += yields(sim, f, m)
 if open(sim, f, "stellar"): out.Antimatter += 1.0 + 0.5 * r.claims.size()
 if open(sim, f, "galactic"):
  var net = network(sim, f)
  for k in f.stars.get("charted", {}): if net.has(node_of(sim, k)): out["Dark energy"] += 1.0
 if sim.turn - r.storm < 3: out.Energy = 0.0
 return out

static func turn(sim, f):
 if not sim.Projects.spacefaring(f): return
 var r = state(f)
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, f.id, "realms"])
 var got = income(sim, f)
 for m in ["Energy", "Dark energy"]: r[m] = minf(999.0, r[m] + got[m])
 # Whole grams only. What is left of a gram waits for the next turn.
 r.dust = r.get("dust", 0.0) + got.Antimatter
 if r.dust >= 1.0: sim.gain(f, "Antimatter", int(r.dust))
 r.dust = fposmod(r.dust, 1.0)
 for place in r.built: if not r.raid.has(place): for k in r.built[place]: for g in STRUCTURES[k][5]: if g not in ["food", "prod", "sch"] and not got.has(g): sim.gain(f, g, STRUCTURES[k][5][g])
 for s in r.fleet:
  if not s.to or sim.turn < s.due: continue
  s.at = s.to
  s.to = ""
  if s.scale == "planetary": f.space.probed[s.at] = true
  elif s.scale == "stellar": f.stars.probed[s.at] = true
  sim.log_event(f.id, "%s reached %s" % [sim.unit_name(s.unit), s.at])
 for w in r.work.duplicate():
  if sim.turn < w.due: continue
  r.work.erase(w)
  finish(sim, f, w)
 # The star flares, and collectors go dark for three turns.
 if rng.randf() < 0.04 and not has(f, "Radiation shield") and has(f, "Solar collector"):
  r.storm = sim.turn
  r.Energy *= 0.5
  sim.log_event(f.id, "A solar storm struck   ·   no energy for 3 turns")
 raids(sim, f, r, rng)
 hush(sim, f, r, rng)

## Raiders hold a claimed system until a fleet or a bastion throws them out. Nothing there works meanwhile.
static func raids(sim, f, r, rng):
 for place in r.raid.keys():
  var force = 0.0
  for s in fleet_at(f, "stellar", place): force += power(sim, s)
  if force <= 0.0: continue
  r.raid[place] -= force
  for s in fleet_at(f, "stellar", place): s.unit.hp = maxi(10, s.unit.hp - 12)
  if r.raid[place] > 0.0: continue
  r.raid.erase(place)
  sim.gain(f, "Antimatter", 6)
  sim.honor(f, 6)
  sim.log_event(f.id, "Raiders driven from %s   ·   +6 antimatter" % place)
 if r.get("peace", false) or r.claims.size() < 2 or rng.randf() > 0.07: return
 var open_to = r.claims.keys().filter(func(k): return "Bastion" not in stands(f, k) and not r.raid.has(k))
 if open_to.is_empty(): return
 var k = open_to[rng.randi() % open_to.size()]
 r.raid[k] = 80.0 + 12.0 * r.claims.size()
 sim.log_event(f.id, "Raiders seized %s. Send a fleet" % k)

## The Hush creeps along filaments from the far side of the web and closes one cluster after another.
static func hush(sim, f, r, rng):
 if r.get("rekindle", false) or f.stars.get("charted", {}).size() < 2 or sim.turn % 6: return
 var safe = beacons(sim, f)
 var cs = sim.cosmos
 if r.hush.is_empty():
  var far = 1
  for k in cs.nodes.size(): if cs.nodes[k].length() > cs.nodes[far].length(): far = k
  if not safe.has(far):
   r.hush.append(far)
   sim.log_event(f.id, "A cluster at the edge of the web has gone silent. The Hush has begun")
  return
 var next = {}
 for e in cs.filaments:
  for x in [[e[0], e[1]], [e[1], e[0]]]: if x[0] in r.hush and x[1] not in r.hush and not safe.has(x[1]): next[x[1]] = true
 if next.is_empty(): return
 var k = next.keys()[rng.randi() % next.size()]
 r.hush.append(k)
 if network(sim, f).size() < 2 or gates(sim, f).has(k): sim.log_event(f.id, "The Hush closed a cluster you had opened")
