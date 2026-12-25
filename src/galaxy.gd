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
const POLITY_NAMES = [["Vellan Concord", "8fd0ff", 6], ["Thraxi Hegemony", "ff7a5a", -8], ["Oru Collective", "9be87a", 3], ["Sable Choir", "c49cff", 0], ["Kethri Drift", "ffd27a", -3], ["Ilith Remnant", "7ae8d8", 8]]

func generate(s):
 var rng = RandomNumberGenerator.new()
 rng.seed = s * 977 + 3
 systems.clear()
 systems.append({"name": "Core", "kind": "Black hole", "pos": Vector3.ZERO, "cls": "", "worlds": 0, "habitable": 0})
 var syll = ["ka", "lo", "ve", "tar", "an", "or", "is", "mu", "re", "th", "el", "yn", "os", "dra", "pha", "qi"]
 for i in 150:
  var arm = i % 4
  var t = rng.randf_range(0.15, 1.0)
  var ang = arm * TAU / 4.0 + t * 4.2 + rng.randf_range(-0.28, 0.28)
  var r = t * 48000.0 + rng.randf_range(-1500, 1500)
  var pos = Vector3(cos(ang) * r, rng.randf_range(-900, 900) * (1.0 - t * 0.6), sin(ang) * r)
  var roll = rng.randf()
  var cls = "M"
  var acc = 0.0
  for c in CLASSES:
   acc += c[2]
   if roll < acc * 1.0:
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
  systems.append({"name": name, "kind": kind, "pos": pos, "cls": cls, "worlds": worlds, "habitable": habitable})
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
  if best_i < 0: continue
  used.append(best_i)
  var row = POLITY_NAMES[k]
  systems[best_i].habitable = max(2, systems[best_i].habitable)
  polities.append({"name": row[0], "color": row[1], "temper": row[2], "home": best_i, "sphere": rng.randf_range(6500.0, 11000.0), "tech": rng.randf_range(0.3, 1.0), "age": rng.randi_range(0, 13), "pace": rng.randf_range(0.004, 0.02)})
 if not aliens: polities.clear()
 # A people that has never left its world holds only that world.
 for q in polities: if q.age < 12: q.sphere = 900.0
 return systems

var aliens = true
func polity_of(i):
 for q in polities:
  if systems[i].pos.distance_to(systems[q.home].pos) <= q.sphere: return q
 return null

func polity(name):
 for q in polities:
  if q.name == name: return q
 return null

func find(name):
 for i in systems.size():
  if systems[i].name == name: return i
 return -1

func distance(i):
 return systems[i].pos.distance_to(systems[home].pos)

## Turns to arrive and turns for a message to come back at light speed, compressed to game time.
func voyage(i, kind):
 var ly = distance(i)
 return [ceili(max(1.0, ly / VOYAGES[kind][2])), ceili(ly / 1500.0)]
