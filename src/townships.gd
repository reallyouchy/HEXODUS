extends RefCounted
## The people of every place beyond the home world. A world, a star system or a galaxy is worked like the land around a
## city: it has so many sectors, its residents work them, and a focus says what they make.
const FOCUS = {"Balanced": "Government", "Food": "Food", "Production": "Mine", "Gold": "Gold", "Science": "Knowledge", "Mining": "Workshop"}
## What one resident makes a turn under each focus. Mining brings up what the place itself is made of.
const MAKES = {"Balanced": {"food": 0.5, "prod": 0.5, "sch": 0.5}, "Food": {"food": 1.5}, "Production": {"prod": 1.2}, "Gold": {"Gold": 1.6}, "Science": {"sch": 1.2}, "Mining": {}}
const LODES = {"Terrestrial": ["Iron", 0.6], "Moon": ["Aluminium", 0.6], "Belt": ["Iron", 0.8], "Dwarf": ["Copper", 0.6], "Comet": ["Helium-3", 0.3], "Gas giant": ["Helium-3", 0.5], "Ice giant": ["Helium-3", 0.4], "Star": ["Energy", 1.0]}
const SECTORS = {"Terrestrial": 6, "Moon": 3, "Belt": 4, "Dwarf": 2, "Comet": 1, "Gas giant": 6, "Ice giant": 4, "Star": 6, "Ruins": 1}
const HOUSES = {"Orbital habitat": 6, "Planet ring": 12, "Space elevator": 4, "Ringworld": 14, "Dome city": 8, "Colony hub": 10, "Horizon city": 10, "Birch planet": 40, "Cradle worlds": 30, "Stellar shipyard": 2, "Galactic shipyard": 4}

static func folk(f):
 var r = f.realm
 if not r.has("folk"): r.folk = {}
 return r.folk

static func towns(sim, f, place): return f.space.get("worlds", {}).get(place, {}).get("habitats", []).size()

## Whether anyone of yours lives there, the home world aside.
static func lived(sim, f, scale, place):
 if sim.Realms.home(sim, place): return false
 match scale:
  "planetary": return f.space.sites.get(place, "") in ["Colony", "Outpost"] or towns(sim, f, place) > 0
  "stellar": return f.stars.colonies.has(place) or f.realm.claims.has(place)
 return f.stars.get("galaxies", {}).has(place)

static func room(sim, f, scale, place):
 var n = 0
 match scale:
  "planetary": n = 2 + 3 * towns(sim, f, place)
  "stellar":
   var i = sim.galaxy.find(place)
   n = 6 + 5 * sim.galaxy.systems[i].habitable if f.stars.colonies.has(place) else 2
  _: n = 40
 n += f.realm.get("housed", {}).get(place, 0)
 if scale == "planetary": n += 4 * sim.Terraform.domes(sim, f, place).size()
 for k in sim.Realms.stands(f, place): n += HOUSES.get(k, 0)
 return n

static func sectors(sim, scale, place):
 match scale:
  "planetary": return SECTORS.get(sim.Realms.kind(sim, scale, place), 1)
  "stellar":
   var i = sim.galaxy.find(place)
   return 2 + 2 * sim.galaxy.systems[i].worlds if i >= 0 else 1
 return 40

static func people(sim, f, scale, place):
 if sim.Realms.home(sim, place): return sim.towns(f.id).reduce(func(n, c): return n + c.pop, 0)
 if not lived(sim, f, scale, place): return 0.0
 return folk(f).get(place, {}).get("n", 1.0 + towns(sim, f, place))

static func focus(f, place): return folk(f).get(place, {}).get("focus", "Balanced")
static func set_focus(sim, f, scale, place, k): folk(f)[place] = {"n": people(sim, f, scale, place), "focus": k}

static func mood(sim, f, scale, place):
 var n = 62 + 4 * mini(6, sim.Realms.stands(f, place).size())
 if sim.Realms.still(sim, f, place): n -= 35
 if f.realm.fleet.any(func(s): return s.has("route") and place in [s.route.a, s.route.b]): n += 10
 if people(sim, f, scale, place) > room(sim, f, scale, place): n -= 15
 n += int(sim.Heavens.rule(sim, f, "health", place) / 2.0 + (sim.Heavens.loyal(f, place) - 70.0) / 4.0) + sim.Heavens.works(sim, f, place, "happy")
 for k in ["happy", "health", "crime"]: n += sim.Governors.at(sim, f, place, k)
 return clampi(n - int(f.realm.get("siege", {}).get(place, 0.0) / 4.0), 0, 100)

## Residents who come of age in a turn.
static func growth(sim, f, scale, place):
 var n = people(sim, f, scale, place)
 var most = float(room(sim, f, scale, place))
 return maxf(0.0, (0.06 + 0.035 * n) * (1.0 - n / most) * mood(sim, f, scale, place) / 70.0 * (1.0 + sim.Governors.at(sim, f, place, "food%") / 100.0)) if n < most else 0.0

static func lode(sim, scale, place):
 if scale == "stellar": return ["Antimatter", 0.15]
 if scale == "galactic": return ["Dark energy", 0.12]
 return LODES.get(sim.Realms.kind(sim, scale, place), ["Iron", 0.2])

## Everything the residents of one place make in a turn.
static func makes(sim, f, scale, place):
 var out = {}
 if sim.Realms.home(sim, place) or not lived(sim, f, scale, place) or sim.Realms.still(sim, f, place): return out
 # People who no longer trust those who rule them stop working.
 if sim.Heavens.loyal(f, place) < sim.Loyalty.REVOLT: return out
 var hands = minf(floorf(people(sim, f, scale, place)), sectors(sim, scale, place))
 var way = focus(f, place)
 for k in MAKES[way]: out[k] = hands * MAKES[way][k] * (1.0 + sim.Governors.at(sim, f, place, {"sch": "sci%", "Gold": "gold%"}.get(k, k + "%")) / 100.0)
 if way == "Mining":
  var e = lode(sim, scale, place)
  out[e[0]] = hands * e[1]
 return out

static func places(sim, f):
 var out = []
 var seen = {}
 for k in f.space.sites.keys() + f.space.get("worlds", {}).keys(): if not seen.has(k) and lived(sim, f, "planetary", k):
  seen[k] = true
  out.append(["planetary", k])
 for k in f.stars.colonies.keys() + f.get("realm", {}).get("claims", {}).keys(): if not seen.has(k) and lived(sim, f, "stellar", k):
  seen[k] = true
  out.append(["stellar", k])
 for k in f.stars.get("galaxies", {}): out.append(["galactic", k])
 return out

static func yields(sim, f, key):
 var n = 0.0
 for e in places(sim, f): n += makes(sim, f, e[0], e[1]).get(key, 0.0)
 return int(n)

static func turn(sim, f):
 var gold = 0.0
 for e in places(sim, f):
  var grown = people(sim, f, e[0], e[1]) + growth(sim, f, e[0], e[1])
  folk(f)[e[1]] = {"n": grown, "focus": focus(f, e[1])}
  var got = makes(sim, f, e[0], e[1])
  for k in got:
   if k == "Gold": gold += got[k]
   elif k not in ["food", "prod", "sch"]: sim.Realms.put(sim, f, e[1], k, got[k])
 if gold >= 1.0: sim.gain(f, "Gold", int(gold))
 # Walls are mended while nobody is firing at them.
 for k in f.realm.get("siege", {}).keys():
  f.realm.siege[k] -= 6.0
  if f.realm.siege[k] <= 0.0: f.realm.siege.erase(k)

## Your people on every map, for the summary under a place's own.
static func census(sim, f):
 var out = {"home": people(sim, f, "planetary", sim.system.bodies[2].name), "planetary": 0.0, "stellar": 0.0, "galactic": 0.0, "places": 0}
 for e in places(sim, f):
  out[e[0]] += people(sim, f, e[0], e[1])
  out.places += 1
 return out
