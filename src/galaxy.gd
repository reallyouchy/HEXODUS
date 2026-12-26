extends RefCounted
## The home galaxy: a spiral of star systems generated from the world seed.
## Positions are in light years from the galactic center; home sits on an outer arm.
const CLASSES = [["O", "9bb0ff", 0.01], ["B", "aabfff", 0.03], ["A", "cad7ff", 0.06], ["F", "f8f7ff", 0.1], ["G", "fff4ea", 0.16], ["K", "ffd2a1", 0.24], ["M", "ffcc6f", 0.4]]
const FEATURES = ["Nebula", "Black hole", "Neutron star", "Star cluster"]
## [discovery, components, light years per turn, what it does]
const VOYAGES = {
"Warp probe": ["Interstellar Propulsion", 2, 1500.0, "Surveys a system and its worlds"],
"Generation ship": ["Stellar Engineering Science", 8, 140.0, "Founds a colony that grows on its own"],
"Warp colony": ["Galactic Charter", 10, 900.0, "Founds a colony quickly along a warp lane"]}
var systems = []
var home = 0
## Other star-faring peoples, each ruling a sphere of systems around its home star.
var polities = []
const POLITY_NAMES = [["Vellan Concord", "8fd0ff", 6], ["Thraxi Hegemony", "ff7a5a", -8], ["Oru Collective", "9be87a", 3], ["Sable Choir", "c49cff", 0], ["Kethri Drift", "ffd27a", -3], ["Ilith Remnant", "7ae8d8", 8],
 ["Anhur Pentarchy", "f29fd0", 2, "Radial"], ["Skolo Burrows", "d98a4a", -5, "Myriapod"], ["Ummar Aerostats", "a9d9ff", 7, "Floater"], ["The Tally", "c9d36a", -10, "Swarm"], ["Custodians of Ro", "b9c4d6", 1, "Machine"], ["Eldwen Groves", "6fcf8a", 9, "Rooted"], ["Moru Caravanserai", "ffb0a0", 5, "Shelled"], ["Issk Dominion", "e05f8a", -7, "Serpent"]]
## Peoples of the galaxies beyond our own. One of them may live in any galaxy that is entered.
const FAR_NAMES = [["Ansible Court", "9fe0c0", 4, "Machine"], ["Vhoorl Tide", "ff8f6a", -9, "Swarm"], ["Lumen Shoal", "ffe08a", 6, "Floater"], ["Quorum of Six", "b0a0ff", 0, "Radial"], ["Hallow Roots", "8fd08f", 8, "Rooted"], ["Ophid Mandate", "e07ab0", -6, "Serpent"], ["Deep Carriers", "d9b38a", 3, "Shelled"], ["Chitin League", "e0a050", -4, "Myriapod"], ["Glass Synod", "a0e8ff", 2, "Crystalline"], ["Tall Walkers", "c0c890", 5, "Strider"], ["Brood of Carrow", "ff7070", -12, "Mantid"], ["Stone Fathers", "b8b0a8", 1, "Colossus"]]

const SYLLABLES = ["ka", "lo", "ve", "tar", "an", "or", "is", "mu", "re", "th", "el", "yn", "os", "dra", "pha", "qi"]
func generate(s):
 var rng = RandomNumberGenerator.new()
 rng.seed = s * 977 + 3
 systems.clear()
 roll = {}
 entered = []
 systems.append({"name": "Core", "kind": "Black hole", "pos": Vector3.ZERO, "cls": "", "worlds": 0, "habitable": 0})
 for i in 150:
  var arm = i % 4
  var t = rng.randf_range(0.15, 1.0)
  var ang = arm * TAU / 4.0 + t * 4.2 + rng.randf_range(-0.28, 0.28)
  var r = t * 48000.0 + rng.randf_range(-1500, 1500)
  systems.append(one(rng, Vector3(cos(ang) * r, rng.randf_range(-900, 900) * (1.0 - t * 0.6), sin(ang) * r), SYLLABLES))
 var best = 1
 var target = Vector3(cos(0.3) * 27000, 0, sin(0.3) * 27000)
 for i in range(1, systems.size()):
  if systems[i].pos.distance_to(target) < systems[best].pos.distance_to(target): best = i
 home = best
 systems[home].name = "Home"
 systems[home].kind = "Star"
 systems[home].cls = "G"
 systems[home].habitable = max(1, systems[home].habitable)
 systems[home].worlds = max(8, systems[home].worlds)
 polities.clear()
 var used = [home]
 for k in POLITY_NAMES.size():
  var best_i = -1
  for tries in 40:
   var i = rng.randi_range(1, systems.size() - 1)
   if i in used or systems[i].kind in FEATURES: continue
   if systems[i].pos.distance_to(systems[home].pos) < 9000.0: continue
   if used.any(func(u): return systems[u].pos.distance_to(systems[i].pos) < 12000.0): continue
   best_i = i
   break
  if best_i < 0 and k >= 6:
   # The galaxy has filled up. The later peoples live closer to their neighbours.
   for i in range(1, systems.size()): if best_i < 0 and systems[i].kind not in FEATURES and i not in used and systems[i].pos.distance_to(systems[home].pos) > 7000.0 and not used.any(func(u): return systems[u].pos.distance_to(systems[i].pos) < 7000.0): best_i = i
  if best_i < 0: continue
  used.append(best_i)
  var row = POLITY_NAMES[k]
  systems[best_i].habitable = max(2, systems[best_i].habitable)
  polities.append({"name": row[0], "color": row[1], "temper": row[2], "home": best_i, "sphere": rng.randf_range(6500.0, 11000.0), "tech": rng.randf_range(0.3, 1.0), "age": rng.randi_range(0, 13), "pace": rng.randf_range(0.004, 0.02)})
  if row.size() > 3: polities.back().base = row[3]
 if not aliens: polities.clear()
 # A people that has never left its world holds only that world.
 for q in polities: if q.age < 12: q.sphere = 900.0
 return systems

var aliens = true
func polity_of(i):
 for q in polities:
  if not q.has("home"): continue
  if systems[i].pos.distance_to(systems[q.home].pos) <= q.sphere: return q
 return null

func polity(name):
 for q in polities:
  if q.name == name: return q
 return null

## Looked up often, so the names are kept with their numbers. The first of two stars with one name answers to it.
var roll = {}
func find(name):
 if roll.get("", -1) != systems.size():
  roll = {"": systems.size()}
  for i in systems.size(): if not roll.has(systems[i].name): roll[systems[i].name] = i
 return roll.get(name, -1) if name is String and name else -1

func distance(i):
 return systems[i].pos.distance_to(systems[home].pos)

## Turns to arrive and turns for a message to come back at light speed, compressed to game time.
func voyage(i, kind):
 var ly = distance(i)
 return [ceili(max(1.0, ly / VOYAGES[kind][2])), ceili(ly / 1500.0)]

## One system at a place: what shines there, what it is called and how many worlds go round it.
func one(rng, pos, syll):
 var roll_ = rng.randf()
 var cls = "M"
 var acc = 0.0
 for c in CLASSES:
  acc += c[2]
  if roll_ < acc * 1.0:
   cls = c[0]
   break
 var kind = "Star"
 if rng.randf() < 0.08: kind = FEATURES[rng.randi() % FEATURES.size()]
 elif rng.randf() < 0.22: kind = "Binary"
 var name = (syll[rng.randi() % 16] + syll[rng.randi() % 16] + (syll[rng.randi() % 16] if rng.randf() < 0.4 else "")).capitalize()
 var worlds = 0 if kind in ["Nebula", "Black hole", "Neutron star"] else rng.randi_range(1, 9)
 var habitable = 0
 for w in worlds:
  if cls in ["F", "G", "K"] and rng.randf() < 0.18: habitable += 1
  elif cls == "M" and rng.randf() < 0.06: habitable += 1
 return {"name": name, "kind": kind, "pos": pos, "cls": cls, "worlds": worlds, "habitable": habitable}

# ---- the other galaxies. Each has stars of its own, laid out by what kind of galaxy it is. They are added to the
# list of systems the first time anyone goes in, and lie so far off that nothing reaches across but a galactic craft.

const APART = 4000000.0
const FAR_SYLLABLES = ["zu", "ghe", "bri", "ola", "xan", "umi", "fre", "jor", "ych", "sta", "wen", "oke", "vau", "nim", "cho", "eth"]
## How many systems a galaxy of each kind shows.
const CROWD = {"Dwarf": 34, "Irregular": 56, "Elliptical": 84, "Lenticular": 72}
var entered = []
func place_of(name):
 var i = find(name)
 return systems[i].get("in", "Home galaxy") if i >= 0 else ""
func middle_of(gal): return Vector3((entered.find(gal) + 1) * APART, 0, 0)
func heart(gal):
 for s in systems: if s.get("in", "Home galaxy") == gal: return s.name
 return ""
func inside(gal): return systems.filter(func(s): return s.get("in", "Home galaxy") == gal)

## A point of a galaxy, `t` of the way out, in light years from its middle.
static func lie(rng, kind, shape, t, k):
 match kind:
  "Elliptical":
   var v = Vector3(rng.randfn(), rng.randfn() * 0.7, rng.randfn())
   return v.normalized() * t * 44000.0
  "Dwarf":
   var v = Vector3(rng.randfn(), rng.randfn() * 0.5, rng.randfn())
   return v.normalized() * t * 21000.0
  "Lenticular":
   var a = rng.randf() * TAU
   return Vector3(cos(a), 0, sin(a)) * t * 42000.0 + Vector3.UP * rng.randfn() * 700.0
  "Irregular":
   var a = shape.turn + (k % shape.arms) * 2.4
   var c = Vector3(cos(a), 0.1 * sin(a * 3.0), sin(a)) * (9000.0 + 6000.0 * (k % shape.arms))
   return c + Vector3(rng.randfn(), rng.randfn() * 0.35, rng.randfn()) * (4000.0 + 8000.0 * t)
 var a = shape.turn + (k % shape.arms) * TAU / shape.arms + t * shape.wind + rng.randfn() * 0.13
 return Vector3(cos(a), 0, sin(a)) * t * 47000.0 + Vector3.UP * rng.randfn() * 600.0

static func shape_of(gal):
 var r = RandomNumberGenerator.new()
 r.seed = hash(gal)
 return {"arms": [2, 2, 3, 4, 5][r.randi() % 5], "wind": r.randf_range(2.4, 5.4) * (1 if r.randf() < 0.5 else -1), "turn": r.randf() * TAU}

func enter(gal, kind, s):
 if gal in entered or gal == "Home galaxy": return
 entered.append(gal)
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([s, gal, "stars"])
 var mid = middle_of(gal)
 var shape = shape_of(gal)
 var first = systems.size()
 var word = gal.get_slice(" ", 0)
 while find(word + "heart") >= 0: word += "a"
 # What sits in the middle depends on the galaxy as well.
 systems.append({"name": word + "heart", "kind": "Star cluster" if kind in ["Dwarf", "Irregular"] else "Black hole", "pos": mid, "cls": "", "worlds": 0, "habitable": 0, "in": gal})
 for k in CROWD.get(kind, 90):
  var row = one(rng, mid + lie(rng, kind, shape, rng.randf_range(0.12, 1.0), k), FAR_SYLLABLES)
  while find(row.name) >= 0: row.name += FAR_SYLLABLES[rng.randi() % 16]
  row["in"] = gal
  systems.append(row)
 if not aliens: return
 # Now and then somebody is at home.
 for n in 1 + int(kind != "Dwarf"):
  if rng.randf() < 0.3: continue
  var row = FAR_NAMES[rng.randi() % FAR_NAMES.size()]
  if polity(row[0]): continue
  var i = rng.randi_range(first + 1, systems.size() - 1)
  if systems[i].kind in FEATURES or polities.any(func(q): return systems[q.home].pos.distance_to(systems[i].pos) < 12000.0): continue
  systems[i].habitable = maxi(2, systems[i].habitable)
  systems[i].worlds = maxi(3, systems[i].worlds)
  polities.append({"name": row[0], "color": row[1], "temper": row[2], "base": row[3], "home": i, "sphere": rng.randf_range(6500.0, 11000.0), "tech": 1.0, "age": rng.randi_range(11, 14), "pace": rng.randf_range(0.004, 0.02)})
