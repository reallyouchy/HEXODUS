extends Node3D
## Every unit on the map as a small formation of people, mounts, engines or ships, drawn at the scale of
## the towns they came from. Models come from tools/troops.py.
var g
var meshes = {}
var march
var squads = {}
var facing = {}
## Torches, lanterns and later lamps that companies light at night: [squad, flame, light].
var torches = []

## Model, how many, spacing between them, size. Several rows make a mixed company.
## Somewhat larger than life, so that an army is seen among houses without standing over the roofs of a whole quarter. The Unit size setting picks the column:
## people and riders first, then engines, then aircraft, which are long to begin with, then ships and boats, which
## have to fit a coastal tile and the bed of a navigable river.
const GROW = [[1.6, 2.1, 2.8, 3.7], [1.25, 1.6, 2.1, 2.7], [1.0, 1.25, 1.6, 2.1], [0.85, 1.0, 1.2, 1.45]]
## Soldiers of later ages are people too, though they come from the yard that builds the engines.
const SUITED = ["Powered infantry", "Star marines", "Void legion", "Railgun team", "Photon riflemen", "Quasar gunners", "Orbital rangers", "Star rangers", "Quantum scouts", "Plasma lancers", "Graviton lancers", "Singularity lancers", "Nanite medics", "Star surgeons", "Void menders"]
const LONG = ["Air wing", "Bomber", "Jet fighter", "Swarm fighter", "Stratospheric bomber", "Star fighter", "Stealth bomber", "Antimatter bomber", "Phase fighter", "Eclipse bomber"]
var size = 1
func grow(kind, sea): return GROW[3 if sea else (2 if kind in LONG else (1 if ENGINES.has(kind) and kind not in SUITED else 0))][size]
const FOOT = [12, 0.057, 1.0]
const RIDE = [7, 0.105, 0.95]
const CAST = {
"Hunter-gatherer": [["Settler", 2], ["Huntress", 1], ["Settler woman", 2], ["Huntress", 1]],
# With stone tools the same band carries spears, axes and hammerstones.
"Toolmakers": [["Hunter", 2], ["Axeman", 1], ["Quarrier", 1], ["Settler woman", 1], ["Axeman", 1]],
"Settler": [["Handcart", 1], ["Settler", 2], ["Settler woman", 2], ["Packhorse", 1], ["Settler", 1]],
"Colonist": [["Handcart", 1], ["Settler", 1], ["Noble", 1], ["Settler woman", 2], ["Packhorse", 2], ["Settler", 1]],
"Archeologist": [["Digger", 2], ["Worker", 2]],
"Paleontologist": [["Digger", 2], ["Worker", 1], ["Packhorse", 1]],
"Merchant": [["Merchant", 1], ["Packhorse", 2], ["Merchant", 1]],
"Missionary": [["Priest", 4]], "Dervish": [["Priest", 3]], "Bhikkhu": [["Priest", 5]], "Jesuit": [["Priest", 3], ["Noble", 1]], "Inquisitor": [["Priest", 2], ["Swordsman", 2]], "Magus": [["Noble", 1], ["Priest", 3]], "Palmer": [["Priest", 2], ["Packhorse", 1], ["Settler", 1]], "Druid": [["Priest", 3], ["Archer", 3]], "Standard bearers": [["Standard bearer", 1], ["Swordsman", 3], ["Standard bearer", 1], ["Swordsman", 2]], "Field surgeons": [["Field surgeon", 2], ["Handcart", 1], ["Field surgeon", 2]], "Combat medics": [["Combat medic", 2], ["Stretcher", 1], ["Combat medic", 3]], "Pike and shot": [["Pikeman", 3], ["Musketeer", 2], ["Pikeman", 3]]}
const LOOKS = {"Composite bowmen": "Composite bowmen", "Greatswordsmen": "Greatswordsmen", "Axemen": "Bronze axeman", "Line infantry": "Line infantryman", "Explorer": "Continental", 
"Saadi arquebusier": "Musketeer", "Colorado": "Rifleman", "Iron Brigade": "Rifleman", "Sparabara": "Immortal", "Grenzer": "Musketeer", "Khevsur": "Swordsman", "Huscarl": "Swordsman", "Argive hoplite": "Hoplite", "Gurkha": "Rifleman", "Warrior monk": "Spearman", "Sōhei": "Samurai", "Zealot": "Tribal", "Nihang": "Swordsman", "Continental": "Continental", "Janissary": "Janissary", "Mohawk warrior": "Mohawk", "Imbangala": "Imbangala", "Potsdam Giants": "Grenadier", "Nim warrior": "Holy guard", "Kasir guard": "Holy guard", "Toa": "Toa", "Redum": "Holy guard", "Spartiate": "Spartiate", "Terracotta guard": "Terracotta guard", "Legio X Equestris": "Praetorian", "Sarawit": "Spearman", "Gibborim": "Swordsman", 
"Spearmen": "Spearman", "Medjay": "Medjay", "Immortals": "Immortal", "Spearman": "Hoplite", "Swordsmen": "Swordsman", "Legion": "Legionary", "Praetorian": "Praetorian",
"Samurai": "Samurai", "Eagle warrior": "Eagle knight", "Holkan": "Maya holkan", "Impi": "Zulu warrior", "Archers": "Archer", "Warak'aq": "Archer", "Ta-Seti archers": "Archer",
"Crossbowmen": "Crossbowman", "Pikemen": "Pikeman", "Musketeers": "Musketeer", "Riflemen": "Rifleman", "Old Guard": "Old Guard", "Infantry": "Trooper", "Missile team": "Missileer"}
const RIDERS = {"Mounted archers": "Mounted archers", "Mounted scouts": "Mounted scouts", "Ranger": "Ranger", "Cuirassiers": "Cuirassiers", "Mounted crossbowmen": "Mounted crossbowman", "Dragoons": "Dragoon",
"Comanche rider": "Horseman", "Qauchin": "Knight", "Ashvapati": "Horse archer", "Winged hussar": "Hussar", "Songhai lancer": "Mandekalu", "Hakkapeliitta": "Hussar", "Loricatus": "Knight", "Íjász": "Horse archer", "Norman knight": "Knight", "Camel archer": "Horse archer", "Knight Templar": "Knight", "Hospitaller": "Knight", "Ghazi": "Horseman", "Paladin": "Knight", "Mamluk": "Mamluk", "Mansabdar": "Knight", "Llanero": "Hussar", "Cossack": "Cossack", "Bucellarii": "Horse archer", "Conquistador": "Conquistador", "Ghulam": "Mamluk", "Dragão": "Hussar", "Hun raider": "Horse archer", "Companion": "Companion", "Mandekalu": "Mandekalu", "Horse Archer": "Horse archer", "Keshig": "Horse archer", "Horsemen": "Horseman", "Knights": "Knight", "Cataphract": "Knight"}
# Model, count, spacing, size, crew
const ENGINES = {"Armored car": ["Armored car", 3, 0.17, 0.95, ""], "Motorized scouts": ["Motorized scouts", 3, 0.18, 0.95, ""], "Field cannon": ["Field cannon", 2, 0.19, 1.05, "Musketeer"], "Medevac crew": ["Medevac crew", 2, 0.24, 0.72, ""], "Stealth bomber": ["Stealth bomber", 2, 0.4, 0.9, ""],
"Nanite medics": ["Nanite medics", 4, 0.12, 1.0, ""], "Star surgeons": ["Star surgeons", 4, 0.12, 1.0, ""], "Void menders": ["Void menders", 3, 0.14, 1.05, ""],
"Bireme": ["Bireme", 1, 0.3, 1.45, ""], "Paralos": ["Paralos", 1, 0.3, 1.45, ""], "Quinquereme": ["Quinquereme", 1, 0.3, 1.5, ""], "Caravela redonda": ["Caravela redonda", 1, 0.3, 1.3, ""], "Heavy cruiser": ["Heavy cruiser", 1, 0.3, 1.45, ""], "Hydrofoil corvette": ["Hydrofoil corvette", 1, 0.3, 1.4, ""], "Phase cutter": ["Phase cutter", 1, 0.3, 1.35, ""],
"Nuclear submarine": ["Nuclear submarine", 1, 0.3, 1.3, ""], "Abyss hunter": ["Abyss hunter", 1, 0.3, 1.35, ""], "Aircraft carrier": ["Aircraft carrier", 1, 0.3, 1.45, ""], "Supercarrier": ["Supercarrier", 1, 0.3, 1.45, ""], "Swarm carrier": ["Swarm carrier", 1, 0.3, 1.4, ""], "Grav carrier": ["Grav carrier", 1, 0.3, 1.4, ""], "Phase carrier": ["Phase carrier", 1, 0.3, 1.4, ""],
"Recon drones": ["Drone", 4, 0.15, 0.75, ""], "Carrack": ["Carrack", 1, 0.3, 1.4, ""], 
"Plasma lancers": ["Plasma lancers", 4, 0.12, 1.05, ""], "Hoverbikes": ["Hoverbikes", 4, 0.16, 0.95, ""], "Nanite tank": ["Nanite tank", 2, 0.22, 1.0, ""], "Plasma artillery": ["Plasma artillery", 2, 0.2, 1.05, ""], "Hunter submersible": ["Hunter submersible", 1, 0.24, 1.3, ""], "Arsenal ship": ["Arsenal ship", 1, 0.3, 1.3, ""], "Swarm fighter": ["Jet", 5, 0.2, 0.7, ""], "Stratospheric bomber": ["Bomber", 1, 0.3, 1.35, ""],
"Orbital rangers": ["Orbital rangers", 3, 0.11, 1.0, ""], "Star marines": ["Star marines", 5, 0.105, 1.0, ""], "Graviton lancers": ["Graviton lancers", 4, 0.12, 1.05, ""], "Photon riflemen": ["Photon riflemen", 6, 0.095, 0.95, ""], "Grav skimmers": ["Grav skimmers", 4, 0.17, 0.95, ""], "Fusion walker": ["Fusion walker", 2, 0.24, 1.0, ""], "Antimatter mortar": ["Antimatter mortar", 2, 0.2, 1.05, ""], "Star rangers": ["Star rangers", 3, 0.11, 1.0, ""], "Grav cutter": ["Grav cutter", 1, 0.3, 1.35, ""], "Fusion dreadnought": ["Fusion dreadnought", 1, 0.3, 1.25, ""], "Star fighter": ["Star fighter", 3, 0.27, 0.95, ""], "Antimatter bomber": ["Antimatter bomber", 2, 0.36, 0.85, ""], "Void legion": ["Void legion", 5, 0.11, 1.05, ""], "Singularity lancers": ["Singularity lancers", 4, 0.12, 1.05, ""], "Quasar gunners": ["Quasar gunners", 6, 0.095, 0.95, ""], "Phase riders": ["Phase riders", 4, 0.17, 0.95, ""], "Titan": ["Titan", 1, 0.24, 1.05, ""], "Worldbreaker": ["Worldbreaker", 1, 0.24, 1.15, ""], "Quantum scouts": ["Quantum scouts", 3, 0.11, 1.0, ""], "Phase submersible": ["Phase submersible", 1, 0.3, 1.3, ""], "Leviathan": ["Leviathan", 1, 0.3, 1.2, ""], "Phase fighter": ["Phase fighter", 3, 0.27, 0.95, ""], "Eclipse bomber": ["Eclipse bomber", 1, 0.36, 0.95, ""], "Railgun team": ["Railgun team", 6, 0.095, 0.95, ""],
"Battering ram": ["Battering ram", 1, 0.2, 0.95, "Swordsman"], "Machine gun crew": ["Machine gun", 3, 0.13, 1.0, "Rifleman"], "Mobile air defense": ["Air defense", 2, 0.19, 0.9, ""], "Powered infantry": ["Powered trooper", 5, 0.095, 1.0, ""], "Orbital interceptor": ["Orbital interceptor", 3, 0.2, 1.0, ""], "Escort corvette": ["Escort corvette", 2, 0.22, 1.0, ""], "Siege monitor": ["Siege monitor", 1, 0.3, 1.1, ""], "Phase skirmisher": ["Phase skirmisher", 3, 0.2, 1.0, ""], "Heavy line ship": ["Heavy line ship", 1, 0.3, 1.25, ""],
"Chang suek": ["War elephant", 3, 0.17, 0.95, ""], "Sangara": ["Galley", 1, 0.3, 1.5, ""], "Carbantos": ["Chariot", 3, 0.17, 0.95, ""], "Hwacha": ["Hwacha", 2, 0.17, 0.95, "Musketeer"], "Jong": ["Galleon", 1, 0.3, 1.5, ""], "Siege tower": ["Siege tower", 1, 0.17, 0.95, "Swordsman"], "War cart": ["Chariot", 3, 0.17, 1.0, ""], "Ballista elephant": ["Ballista elephant", 3, 0.17, 0.95, ""], "Khepesh chariot": ["Chariot", 3, 0.17, 0.95, ""], "Trireme": ["Trireme", 1, 0.3, 1.45, ""], "Caravel": ["Galleon", 1, 0.3, 1.25, ""], "Watergeus": ["Galleon", 1, 0.3, 1.3, ""], 
"Chariot": ["Chariot", 3, 0.17, 0.95, ""], "War elephant": ["War elephant", 3, 0.17, 0.95, ""],
"Catapult": ["Catapult", 2, 0.17, 0.95, "Swordsman"], "Trebuchet": ["Trebuchet", 1, 0.2, 1.0, "Swordsman"], "Cannon": ["Cannon", 2, 0.14, 1.1, "Musketeer"],
"Artillery": ["Howitzer", 2, 0.15, 1.1, "Rifleman"], "Anti-tank gun": ["Howitzer", 2, 0.15, 0.9, "Trooper"], "Rocket artillery": ["Rocket truck", 2, 0.17, 1.0, "Trooper"],
"Tank": ["Tank", 3, 0.17, 0.85, ""], "Battle tank": ["Battle tank", 3, 0.19, 0.85, ""], "Mech infantry": ["Mech", 4, 0.13, 0.9, ""], "Helicopter": ["Helicopter", 2, 0.24, 0.72, ""],
"Kinetic lance": ["Kinetic lance", 1, 0.2, 1.0, ""], "Plasma torpedo": ["Plasma torpedo", 1, 0.2, 1.0, ""], "Singularity missile": ["Singularity missile", 1, 0.2, 1.1, ""], "Missile": ["Missile", 1, 0.2, 1.0, "Trooper"], "Nuclear missile": ["Missile", 1, 0.2, 1.4, "Trooper"], "Atomic bomb": ["Atomic bomb", 1, 0.2, 1.2, "Trooper"], "Cruise missile": ["Missile", 2, 0.16, 0.75, ""],
"Air wing": ["Fighter", 3, 0.26, 1.0, ""], "Bomber": ["Bomber", 2, 0.36, 0.95, ""], "Jet fighter": ["Jet", 3, 0.26, 1.0, ""], 
"Galley": ["Galley", 1, 0.3, 1.5, ""], "Wa'a": ["Canoe", 2, 0.22, 1.3, ""], "Longship": ["Longship", 1, 0.3, 1.5, ""], "Frigate": ["Frigate", 1, 0.3, 1.35, ""], "Galleon": ["Galleon", 1, 0.3, 1.5, ""],
"Ship of the line": ["Galleon", 1, 0.3, 1.7, ""], "Ironclad": ["Ironclad", 1, 0.3, 1.5, ""], "Destroyer": ["Destroyer", 1, 0.3, 1.35, ""], "Battleship": ["Battleship", 1, 0.3, 1.45, ""], "Submarine": ["Submarine", 1, 0.3, 1.35, ""]}

func setup(globe):
 g = globe
 # One material for all: what each figure is doing travels with the figure.
 march = g.scape.lone_mat
 march.set_shader_parameter("gait", 0.0)
 for pack in [preload("res://art/troops.glb"), preload("res://art/uniquetroops.glb"), preload("res://art/people.glb"), preload("res://art/signature.glb"), preload("res://art/legion.glb"), preload("res://art/future.glb"), preload("res://art/ranks.glb")]:
  var scene = pack.instantiate()
  for m in scene.get_children(): if m is MeshInstance3D: meshes[str(m.name)] = m.mesh
  scene.free()
 meshes["Dog"] = g.scape.meshes.get("Dog", null)
 if meshes.has("War canoe"):
  meshes["Dugout"] = preload("res://src/stoneage.gd").dugout(meshes["War canoe"])
 meshes.merge(preload("res://src/refit.gd").waggons())
 meshes["~Elephantry"] = g.scape.meshes.get("~Elephantry", null)

func clear():
 for s in squads.values(): if not s.has("lost"): s.node.queue_free()
 squads = {}
 torches = []

const SEAFARERS = ["Kamehameha", "Kupe", "Gajah"]
func canoe(f): return "Canoe" if g.sim.CIVS[f.civ][6] in SEAFARERS else "Dugout"

func afloat(u): return g.w.tiles[u.at].water or (g.w.waterway(u.at) and g.sim.UNITS[u.kind][7] == "Sea")

## People who bear no arms dress and travel as their age does: carts and pack horses give way to lorries, rovers and barges.
const Refit = preload("res://src/refit.gd")
const FOLK = ["Settler", "Settler woman", "Merchant", "Noble", "Priest", "Digger", "Worker", "Scout"]
const CIVIL = ["Settler", "Colonist", "Merchant", "Archeologist", "Paleontologist", "Missionary", "Scout", "Palmer"]
func of_age(rows, kind, age):
 var look = g.scape.dress(age)
 if kind not in CIVIL or look not in Refit.DRESS: return rows
 var out = []
 var ridden = false
 for r in rows:
  if r[0] in ["Handcart", "Packhorse"] and look != "_c":
   # One waggon carries what took them a train of horses.
   if not ridden: out.append(["Waggon" + look, 0.0, 0.0, 1.15])
   ridden = true
   continue
  if r[0] in FOLK and meshes.has(r[0]):
   if not meshes.has(r[0] + look): meshes[r[0] + look] = Refit.clothes(meshes[r[0]], look)
   r = [r[0] + look] + r.slice(1)
  out.append(r)
 # Those on foot walk beside it.
 if ridden: for n in out.size(): if out[n][0] != "Waggon" + look: out[n] = [out[n][0], (0.056 if n % 2 else -0.056), 0.05 - 0.032 * n, out[n][3]]
 return out

## Who stands where: [model, x, z, size], x to the right and z ahead, in tile widths.
func ranks(kind, hp, boat = "", person = ""):
 var out = []
 if g and g.sim: kind = g.sim.Instead.stand_in(g.sim, kind, g.sim.p)
 if boat in ["Dugout", "Canoe"]: return [[boat, 0.0, 0.0, 1.35]]
 if boat: return [[boat, 0.0, 0.0, 1.3]]
 # A great person walks alone, a head taller than any company.
 if person and meshes.has(person): return [[person, 0.0, 0.0, 1.5]]
 if kind == "Scout": return [["Scout", -0.012, 0.0, 1.05], ["Dog", 0.03, 0.022, 1.9]]
 if kind == "Stone warrior":
  var n = maxi(1, ceili(6 * clampf(hp / 100.0, 0.1, 1.0)))
  for j in n: out.append([["Stone warrior", "Club bearer"][j % 2], (j % 3 - 1) * 0.062, -(j / 3) * 0.078 + 0.03, 0.98 + 0.03 * (j % 3)])
  return out
 if CAST.has(kind):
  var file = []
  for e in CAST[kind]: for j in e[1]: file.append(e[0])
  for j in file.size():
   var a = j * 2.39996 + kind.length()
   var q = 0.062 * sqrt(j + 0.2)
   out.append([file[j], sin(a) * q * 1.1, cos(a) * q * 1.3, 0.94 + 0.03 * (j % 4)])
  return out
 var spec
 var crew = ""
 if ENGINES.has(kind):
  spec = ENGINES[kind].duplicate()
  crew = spec[4]
 elif RIDERS.has(kind): spec = [RIDERS[kind]] + RIDE
 else: spec = [LOOKS.get(kind, "Spearman")] + FOOT
 # A people's own soldiers, riders, engines and ships wear their own look.
 if meshes.has(kind) and kind != "Spearman": spec[0] = kind
 # Losses thin the ranks.
 var n = maxi(1, ceili(spec[1] * clampf(hp / 100.0, 0.1, 1.0)))
 var wide = spec[1] if spec[1] <= 3 else (3 if spec[1] == 5 else (4 if spec[1] > 6 else ceili(spec[1] / 2.0)))
 var air = kind in ["Air wing", "Bomber", "Jet fighter", "Drone swarm", "Helicopter"]
 for j in n:
  var row = int(j / wide)
  var across = mini(wide, spec[1] - row * wide)
  var x = (j % wide - (across - 1) * 0.5) * spec[2]
  var z = (ceili(spec[1] / float(wide)) - 1) * 0.6 * spec[2] - row * spec[2] * 1.25
  if air or spec[1] == 3: z -= absf(x) * 0.6 - spec[2] * 0.3
  # Ranks of living men are never ruled with a line, and no two are of one height.
  if spec[1] > 3 and not air:
   x += (fposmod(j * 0.754878, 1.0) - 0.5) * 0.46 * spec[2]
   z += (fposmod(j * 0.569840 + 0.3, 1.0) - 0.5) * 0.5 * spec[2]
  out.append([spec[0], x, z, spec[3] * (0.96 + 0.08 * fposmod(j * 0.618034, 1.0)) if spec[1] > 3 else spec[3]])
 if crew:
  for j in maxi(1, ceili(3 * hp / 100.0)): out.append([crew, (j - 1) * 0.085 * (1.0 if spec[1] < 2 else 1.4), -0.13, 1.0])
 return out

func assemble(rows, parent):
 var node = Node3D.new()
 parent.add_child(node)
 var groups = {}
 for r in rows:
  if not groups.has(r[0]): groups[r[0]] = []
  groups[r[0]].append(r)
 var parts = []
 for k in groups:
  if meshes.get(k, null) == null: continue
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  # Colours are asked for only because figures without them come out black in the Compatibility renderer.
  mm.use_colors = true
  mm.use_custom_data = true
  mm.mesh = meshes[k]
  mm.instance_count = groups[k].size()
  for j in groups[k].size():
   mm.set_instance_color(j, Color.WHITE)
   mm.set_instance_custom_data(j, Color(IDLE, 0.0, own(k, j), 0.0))
  var inst = MultiMeshInstance3D.new()
  inst.multimesh = mm
  inst.material_override = g.scape.lone_mat
  inst.cast_shadow = int(g.shade > 0)
  node.add_child(inst)
  parts.append([inst, groups[k], jointed(k), k])
 return {"node": node, "parts": parts}

## What a figure is doing, as art/works.gdshader knows it, and the number that sets one apart from the next.
const IDLE = 0.0
const STRIKE = 1.0
const TOIL = 2.0
const JOLT = 3.0
const FALL = 4.0
const CHEER = 5.0
func own(k, j): return fposmod(j * 0.381966 + absi(hash(k)) % 97 * 0.0103, 1.0)
var joints = {}
## Whether a model has limbs that bend by themselves.
func jointed(k):
 if not joints.has(k): joints[k] = meshes[k].surface_get_format(0) & Mesh.ARRAY_FORMAT_CUSTOM0 != 0
 return joints[k]
## Tells every figure of a company what to do. `gait` runs from 0 at rest over 1 at a walk to 2 at a run.
func tell(s, act, f, gait = 0.0, spread = 0.0):
 for part in s.parts:
  for j in part[1].size():
   var o = own(part[3], j)
   part[0].multimesh.set_instance_custom_data(j, Color(act, clampf(f - o * spread, 0.0, 1.0) if act else f + o, o, gait))

## Where a hull floats: on the sea, on the level of a lake, or on the river under it. Drawn up on land, it lies on the ground.
func float_at(v, id):
 var top = g.water_top(v, id)
 return g.R + 0.006 + (top if top > -INF else maxf(0.0, g.scape.level(v, id)))

## How high above the ground each kind keeps.
## Whether anyone is still walking, fighting or at work on the map.
func under_way(): return squads.values().any(func(s): return s.has("time") or s.has("act") or s.has("toil")) or g.clash != null and not g.clash.live.is_empty()

func height_of(kind): return 0.2 if kind in LONG else (0.12 if kind in ["Drone swarm", "Helicopter", "Medevac crew", "Recon drones"] else (0.03 if kind in ["Hoverbikes", "Grav skimmers", "Phase riders", "Grav cutter"] else 0.0))

func stand(s, v, id, yaw, lift = 0.0, file = 0.0):
 var foot = not s.get("sea", false) and lift == 0.0
 # On a road the company falls into a column, two abreast, and every rank turns where the road does.
 var way: PackedVector3Array = s.way if file > 0.0 else PackedVector3Array()
 var rank = 0
 var sheet = 0
 for part in s.parts:
  for j in part[1].size():
   var r = part[1][j]
   var a = Vector2(r[1], r[2]) * s.grow * 0.94 * minf(1.0, pow(3.0 / s.grow, 0.6))
   var b = g.pose(v) * Basis(Vector3.UP, yaw)
   var at = (v + (b.x * a.x + b.z * a.y) * g.w.spacing).normalized()
   var own = Clash.pose(s.act.style, s.act.f, j, s.act.beat) if s.has("act") else null
   if own:
    # Jointed figures lean, duck and swing with their own bodies.
    if part[2]: own = [own[0], own[1], own[2] if s.act.style == "leap" else 0.0, own[3] * 0.4 if s.act.style == "gallop" else 0.0, own[4] * (1.0 if s.act.style in ["whirl", "circle", "swirl"] else 0.3)]
    at = (at + (b.z * own[0] + b.x * own[1]) * g.w.spacing).normalized()
   var line = file
   if file > 0.0:
    var place = along(way, s.gone - (rank / 2) * 0.05 * s.grow * minf(1.0, pow(3.0 / s.grow, 0.6)))
    var side = place[1].cross(place[0]).normalized() * (0.015 if rank % 2 else -0.015) * g.w.spacing
    if part[1].size() < 2 and s.parts.size() < 2: side = Vector3.ZERO
    at = at.lerp((place[0] + side).normalized(), file).normalized()
    b.z = b.z.lerp(place[1], file).normalized()
    b.y = at
    rank += 1
   var where = g.w.locate(at, id)
   # Nobody waits in the stream: whoever would, closes up on the bank.
   if foot and line < 0.5:
    for t in 5:
     if g.scape.dry(at, where, 0.012): break
     at = at.lerp(v, 0.3).normalized()
     where = g.w.locate(at, id)
   var tr
   if s.get("sea", false): tr = g.scape.afloat(at, 0.0, r[3])
   else: tr = g.scape.spot(at, where, 0.0, r[3], -lift, 0.5 if r[3] < 1.0 and lift == 0.0 else 0.0)
   if s.get("sea", false) or not g.w.tiles[where].water:
    if s.get("sea", false): tr.origin = at * float_at(at, where)
   else: tr.origin = at * maxf(g.R + 0.02 + lift * g.scape.width(), tr.origin.length())
   if foot: tr.origin = at * (g.R + g.scape.ways.walk(at, where, tr.origin.length() - g.R))
   # Everyone faces along the company's heading rather than their own north.
   var fwd = b.z.slide(tr.basis.y.normalized()).normalized()
   var up = tr.basis.y.normalized()
   var big = r[3] * s.grow * g.scape.width()
   var turn = Basis(up.cross(fwd), up, fwd)
   # Each looks a little his own way.
   if part[2] and not own and line < 0.5: turn = turn * Basis(Vector3.UP, (fposmod(j * 0.381966 + 0.2, 1.0) - 0.5) * 0.36)
   if own:
    turn = turn * Basis(Vector3.UP, own[4]) * Basis(Vector3.RIGHT, own[3])
    tr.origin += up * own[2] * g.scape.width()
   # From above a slender figure is a stroke; broader shoulders let it be read.
   tr.basis = turn.scaled_local(Vector3(1.15, 1.0, 1.15) * big if part[2] and not ENGINES.has(part[3]) else Vector3.ONE * big)
   part[0].multimesh.set_instance_transform(j, tr)
   if s.has("wake"):
    trail(s, sheet, part, tr)
    sheet += 1

## Boats on a river keep to its channel, one behind the other, with their bows along the stream.
func in_river(id): return not g.w.tiles[id].water and g.w.tiles[id].river >= 0 and g.w.tiles[id].get("navigable", false) and not g.sim.city_at(id)

## Where a company stands on its tile: the middle, or the green beside a town.
func post(id, sea = false):
 if g.sim.city_at(id): return g.scape.green(id)
 if sea and in_river(id): return g.w.river_at(id, 0.0)[0]
 if g.w.tiles[id].water or g.scape.stream(id).is_empty(): return g.w.tiles[id].p
 if posts.has(id): return posts[id]
 # By a stream they stand on whichever bank has the most room.
 var best = -INF
 var out = g.w.tiles[id].p
 for k in 17:
  var a = k * TAU / 8.0
  var r = 0.0 if k == 0 else (0.1 if k < 9 else 0.2)
  var v = g.scape.offset(id, sin(a) * r, cos(a) * r)
  var gap = 0.17
  for p in g.scape.stream(id): gap = minf(gap, v.distance_to(p[0]) / g.w.spacing - p[1])
  if g.w.landscape(v, id)[0] < 0.012: continue
  var score = gap - 0.25 * r - 0.05 * g.scape.slope(v, id)
  if score > best:
   best = score
   out = v
 posts[id] = out
 return out
var posts = {}
var posts_of

## A point so far along a line, and the way it runs there. Distances are in tile widths.
func along(way, d):
 d = maxf(0.0, d) * g.w.spacing
 for k in range(1, way.size()):
  var run: float = way[k].distance_to(way[k - 1])
  if d <= run or k == way.size() - 1: return [way[k - 1].lerp(way[k], clampf(d / maxf(1e-9, run), 0.0, 1.0)).normalized(), (way[k] - way[k - 1]).normalized()]
  d -= run
 return [way[0], (way[1] - way[0]).normalized()]

func refresh():
 var was = squads if g.motion and not g.quick_fight and g.height() < 9.0 and DisplayServer.get_name() != "headless" else {}
 mourn(was)
 clear()
 if posts_of != g.w:
  posts_of = g.w
  posts = {}
 var sim = g.sim
 var done = {}
 for u in sim.units:
  if u.at in done or (u.owner != sim.active and u.at not in sim.p.vision) or u.get("aboard", -1) >= 0 or sim.Warfare.unseen(sim, sim.p, u): continue
  done[u.at] = true
  if sim.UNITS[u.kind][7] == "Space": continue
  var boat = ""
  if sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege"] and u.kind != "Helicopter" and g.w.waterway(u.at) and not sim.city_at(u.at) and sim.sailing(sim.players[u.owner]):
   var age = sim.players[u.owner].age
   # Until a people knows Sailing it paddles a canoe with no sail. The great seafarers of the islands sail their double canoes from the start.
   boat = canoe(sim.players[u.owner]) if not sim.has("Sailing", sim.players[u.owner]) else "Landing craft" if u.kind == "Marines" else "Galley" if age < 8 else ("Galleon" if age < 10 else ("Ironclad" if age < 12 or not meshes.has("Landing craft") else "Landing craft"))
  var s = assemble(of_age(ranks("Toolmakers" if u.kind == "Hunter-gatherer" and sim.has("Stone Tools", sim.players[u.owner]) else u.kind, u.hp, boat, u.get("person", "")), "" if boat or u.get("person", "") else u.kind, sim.players[u.owner].age), self)
  # A company that fights for pay wears its own colors.
  var wash = sim.Instead.colors(u)
  if wash != Color.WHITE: for part in s.parts: for j in part[1].size(): part[0].multimesh.set_instance_color(j, wash)
  s.grow = grow(u.kind, boat != "" or sim.UNITS[u.kind][7] == "Sea")
  s.sea = boat != "" or sim.UNITS[u.kind][7] == "Sea"
  s.lift = height_of(u.kind)
  s.at = u.at
  if s.sea and s.lift == 0.0: launch(s)
  if boat == "": s.last = ["Toolmakers" if u.kind == "Hunter-gatherer" and sim.has("Stone Tools", sim.players[u.owner]) else u.kind, u.hp, u.get("person", "")]
  if not facing.has(u.uid): facing[u.uid] = fposmod(u.uid * 2.4, TAU)
  squads[u.uid] = s
  if s.sea and in_river(u.at):
   for part in s.parts: for r in part[1]: r[1] = 0.0
   facing[u.uid] = g.scape.yaw_to(post(u.at, true), g.w.river_at(u.at, 0.15)[0])
  stand(s, post(u.at, s.sea), u.at, facing[u.uid], s.lift)
  if sim.has("Fire", sim.players[u.owner]) and s.lift == 0.0: kindle(s, sim.players[u.owner])

## Every ship lies in a sheet of water of her own: a ring of foam about the hull and, under way, the arms off the bow and
## the broken water astern. art/wake.gdshader draws it from her speed and the way she has come.
var wake_mesh
var wake_mat
func launch(s):
 if wake_mat == null:
  wake_mat = ShaderMaterial.new()
  wake_mat.shader = preload("res://art/wake.gdshader")
  wake_mat.set_shader_parameter("vapor", preload("res://art/vapor.png"))
  var st = SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  for k in 7:
   for e in [[-1, k], [1, k], [1, k + 1], [-1, k], [1, k + 1], [-1, k + 1]]:
    var back = -0.12 + e[1] * 0.52
    st.set_normal(Vector3.UP)
    st.set_uv(Vector2(e[0] * (0.3 + 0.29 * maxf(0.0, back)), back))
    st.add_vertex(Vector3(e[0] * (0.3 + 0.29 * maxf(0.0, back)), 0.0, 0.5 - back))
  wake_mesh = st.commit()
 var n = 0
 for part in s.parts: n += part[1].size()
 var inst = MultiMeshInstance3D.new()
 inst.multimesh = MultiMesh.new()
 inst.multimesh.transform_format = MultiMesh.TRANSFORM_3D
 inst.multimesh.use_custom_data = true
 inst.multimesh.mesh = wake_mesh
 inst.multimesh.instance_count = n
 inst.material_override = wake_mat
 inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 s.node.add_child(inst)
 s.wake = inst.multimesh
 s.run = 0.0
 s.came = 0.0

## Lay the sheet under the hull. In the bed of a river there is less room for it.
func trail(s, j, part, tr):
 var box = meshes[part[3]].get_aabb()
 var hull = maxf(0.001, box.size.z)
 var at = tr.translated_local(Vector3(0, 0, box.get_center().z))
 at.origin += tr.basis.y.normalized() * 0.0035
 var near = 0.62 if in_river(s.at) else 1.0
 s.wake.set_instance_transform(j, Transform3D(at.basis.scaled_local(Vector3(hull * near, hull, hull)), at.origin))
 s.wake.set_instance_custom_data(j, Color(s.run, s.came, own(part[3], j), minf(0.115, 0.42 * box.size.x / hull)))

## A ship under way carries her speed a while after she arrives.
func drift(s, delta, speed):
 if not s.has("wake"): return
 s.run = maxf(speed, s.run - delta * 0.38)
 for j in s.wake.instance_count:
  var c = s.wake.get_instance_custom_data(j)
  c.r = s.run
  c.g = s.came
  s.wake.set_instance_custom_data(j, c)

## Whoever is gone since the last look falls where they stood, a moment later, when the blow lands. After a whole round of
## turns too much has changed to show, and the map only shows how things stand.
var fallen = []
func mourn(was):
 var gone = []
 var live = {}
 for u in g.sim.units: live[u.uid] = u
 for uid in was:
  var s = was[uid]
  if s.get("sea", false) or not s.at in g.sim.p.vision: continue
  if not live.has(uid):
   if s.has("last"): gone.append([s, {}])
  elif s.has("last") and live[uid].hp < s.last[1] - 1.0:
   # Those who are left close up; the rest stay behind.
   var left = {}
   for r in ranks(s.last[0], live[uid].hp, "", s.last[2]): left[r[0]] = left.get(r[0], 0) + 1
   if s.parts.any(func(p): return p[1].size() > left.get(p[3], 0)): gone.append([s, left])
 if gone.size() > 5: return
 for e in gone:
  var s = e[0]
  s.lost = true
  s.keep = e[1]
  s.t = -0.45
  s.erase("act")
  s.erase("time")
  for c in s.node.get_children(): if not c is MultiMeshInstance3D: c.queue_free()
  for part in s.parts:
   for j in part[1].size():
    if j < s.keep.get(part[3], 0): part[0].multimesh.set_instance_transform(j, Transform3D(Basis().scaled(Vector3.ONE * 1e-6), part[0].multimesh.get_instance_transform(j).origin))
  fallen.append(s)

func bury(delta):
 for s in fallen.duplicate():
  s.t += delta
  if s.t >= 4.2 or not g.motion:
   s.node.queue_free()
   fallen.erase(s)
   continue
  if s.t < 0.0: continue
  tell(s, FALL, minf(1.0, s.t / 1.1), 0.0, 0.3)
  for part in s.parts:
   for j in part[1].size():
    if j < s.keep.get(part[3], 0): continue
    var mm = part[0].multimesh
    var tr = mm.get_instance_transform(j)
    # Engines have no knees: they settle on one side. In the end the ground takes everything.
    var up = tr.origin.normalized()
    if not part[2] and s.t < 0.9: tr.basis = Basis(tr.basis.z.normalized(), delta * 0.35 * (1.0 if j % 2 else -1.0)) * tr.basis
    if s.t > 2.6: tr.origin -= up * delta * 0.05 * s.grow * g.scape.width()
    mm.set_instance_transform(j, tr)

## Whoever stands on a tile when a blow lands there staggers.
func struck(id):
 if not g.motion or g.quick_fight: return
 for s in squads.values(): if s.at == id and not s.has("act") and not s.has("time"): s.jolt = 0.0

## Where the shots of a company leave: each figure's own hands or muzzle, and all along the side for a broadside.
func muzzle(id, n, style, way):
 for s in squads.values():
  if s.at != id: continue
  for part in s.parts:
   var mesh = part[0].multimesh.mesh
   if part[3] in ["Settler", "Dog", "Packhorse"]: continue
   var tr = part[0].multimesh.get_instance_transform(n % part[1].size())
   var box = mesh.get_aabb()
   if style == "broad":
    var side = signf(tr.basis.x.dot(way))
    return tr * Vector3(side * box.size.x * 0.32, 0.024, box.size.z * (fmod(n * 0.381966, 1.0) - 0.5) * 0.55)
   return tr * Vector3(-0.002 if box.size.z < 0.08 else 0.0, minf(box.size.y * 0.72, 0.05), minf(box.end.z, 0.09))
 return null

## A band at work: digging, gathering, building.
func toil(uid):
 if squads.has(uid) and g.motion and not g.quick: squads[uid].toil = 0.0

## Once a people has fire, its companies carry their own light after dark.
func kindle(s, f):
 var modern = g.sim.has("Electricity", f)
 for part in s.parts:
  for j in range(0, part[1].size(), 3):
   if torches.size() > 60: return
   var pole = MeshInstance3D.new()
   pole.mesh = stick()
   pole.material_override = wood
   pole.cast_shadow = 0
   s.node.add_child(pole)
   var flame
   if modern:
    flame = MeshInstance3D.new()
    flame.mesh = bulb()
    flame.material_override = lamp
   else:
    flame = g.kit.get_node("Firelight").duplicate()
    flame.material_override = g.flame_mat
    for bit in flame.get_children(): bit.material_override = g.flame_mat
   flame.cast_shadow = 0
   s.node.add_child(flame)
   var glow = MeshInstance3D.new()
   glow.mesh = halo_mesh
   glow.material_override = halo_cool if modern else halo_warm
   glow.cast_shadow = 0
   s.node.add_child(glow)
   var light = null
   if j == 0 and not s.has("lit"):
    s.lit = true
    light = OmniLight3D.new()
    light.light_color = Color("ffe9c0") if modern else Color("ff9a45")
    light.omni_range = 0.4 * g.cell_scale()
    light.shadow_enabled = false
    s.node.add_child(light)
   torches.append([s, part[0], j, pole, flame, light, modern, s.get("sea", false), glow])
 carry()

## A soft halo around each flame, so that it shows from afar.
var halo_mesh = QuadMesh.new()
var halo_warm = halo(Color(1.0, 0.55, 0.2, 0.55))
var halo_cool = halo(Color(1.0, 0.88, 0.62, 0.45))
func halo(c):
 halo_mesh.size = Vector2(0.08, 0.08)
 var m = flat(c, true)
 var fade = GradientTexture2D.new()
 fade.gradient = Gradient.new()
 fade.gradient.set_color(0, Color(1, 1, 1, 1))
 fade.gradient.set_color(1, Color(1, 1, 1, 0))
 fade.gradient.add_point(0.35, Color(1, 1, 1, 0.3))
 fade.fill = GradientTexture2D.FILL_RADIAL
 fade.fill_from = Vector2(0.5, 0.5)
 fade.fill_to = Vector2(0.5, 0.0)
 m.albedo_texture = fade
 m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
 m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
 return m

var wood = flat(Color("5a3c22"))
var lamp = flat(Color("fff0c4"), true)
func flat(c, glow = false):
 var m = StandardMaterial3D.new()
 m.albedo_color = c
 if glow: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 return m
var stick_mesh
func stick():
 if not stick_mesh:
  stick_mesh = CylinderMesh.new()
  stick_mesh.top_radius = 0.0011
  stick_mesh.bottom_radius = 0.0008
  stick_mesh.height = 0.032
  stick_mesh.radial_segments = 5
  stick_mesh.rings = 1
 return stick_mesh
var bulb_mesh
func bulb():
 if not bulb_mesh:
  bulb_mesh = SphereMesh.new()
  bulb_mesh.radius = 0.0032
  bulb_mesh.height = 0.0064
  bulb_mesh.radial_segments = 8
  bulb_mesh.rings = 4
 return bulb_mesh

func carry():
 var dark = g.night > 0.55
 var flick = 0.85 + 0.15 * sin(g.time * 11.0) * sin(g.time * 7.3)
 for t in torches:
  t[3].visible = dark and not t[7]
  t[4].visible = dark
  t[8].visible = dark
  if t[5]: t[5].visible = dark
  if not dark: continue
  var tr = t[1].multimesh.get_instance_transform(t[2])
  var hand = Vector3(0.0125, 0.062, 0.012) if not t[7] else Vector3(0.0, 0.09, -0.06)
  t[3].transform = tr * Transform3D(Basis(), hand - Vector3(0, 0.017, 0))
  t[4].transform = tr * Transform3D(Basis().scaled(Vector3.ONE * (1.0 if t[6] else 0.0085)), hand)
  t[8].position = tr * hand
  if t[5]:
   t[5].position = tr * (hand + Vector3(0, 0.02, 0.01))
   t[5].light_energy = (0.75 if t[6] else 0.85 * flick) * smoothstep(0.55, 0.8, g.night)

func trail_of(uid):
 for u in g.sim.units: if u.uid == uid: return u.get("trail", []) if u.has("trade") else []
 return []

## The line over a run of tiles: along the road where there is one, from middle to middle where there is none.
func tread(trail, sea):
 var way = PackedVector3Array([post(trail[0], sea)])
 for k in range(1, trail.size()):
  var road = g.scape.ways.between(trail[k - 1], trail[k])
  if road.size() > 1: way.append_array(road)
  elif k < trail.size() - 1: way.append(post(trail[k], g.w.tiles[trail[k]].water))
 way.append(post(trail[-1], sea))
 return way

func walk(uid, origin):
 if not squads.has(uid) or origin == squads[uid].at: return
 var s = squads[uid]
 var from = post(origin, s.sea)
 var to = post(s.at, s.sea)
 s.old = facing.get(uid, 0.0)
 facing[uid] = g.scape.yaw_to(from, to)
 if not g.motion or g.quick:
  stand(s, to, s.at, facing[uid], s.lift)
  return
 s.from = from
 s.time = 0.0
 s.erase("way")
 var trail = trail_of(uid)
 if trail.size() > 2 and trail[0] == origin and trail[-1] == s.at:
  # A merchant goes many tiles in a turn, and is seen on every one of them.
  s.way = tread(trail, s.sea)
  s.steps = trail.size() - 1
  s.long = 0.0
  for k in range(1, s.way.size()): s.long += s.way[k].distance_to(s.way[k - 1]) / g.w.spacing
 elif s.lift == 0.0 and not s.sea:
  s.erase("steps")
  var way = g.scape.ways.between(origin, s.at)
  if way.size() > 2:
   way.insert(0, from)
   way.append(to)
   s.way = way
   s.long = 0.0
   for k in range(1, way.size()): s.long += way[k].distance_to(way[k - 1]) / g.w.spacing
 s.far = s.long if s.has("way") else from.distance_to(to) / g.w.spacing
 stand(s, from, origin, s.old, s.lift)

const Clash = preload("res://src/clash.gd")
## A company goes at a tile in the way of its kind, and comes back to wherever it stands now.
func fight(uid, origin, target, kind):
 if not squads.has(uid) or not g.motion or g.quick_fight: return
 var s = squads[uid]
 var row = Clash.row(g.sim, kind)
 s.erase("time")
 s.erase("way")
 s.act = {"t": 0.0, "f": 0.0, "long": row[3], "style": row[0], "beat": Clash.beat(kind), "from": post(origin, s.sea), "to": post(target), "target": target, "shots": row[2]}
 s.erase("jolt")
 s.old = facing.get(uid, 0.0)
 facing[uid] = g.scape.yaw_to(s.act.from, s.act.to)

func act_out(uid, s, delta):
 var e = s.act
 e.t += delta
 e.f = minf(1.0, e.t / e.long)
 var lead = Clash.lead(e.style, e.f)
 var there = e.from.lerp(e.to, lead)
 var back = smoothstep(0.68, 1.0, e.f)
 var v = there.lerp(post(s.at, s.sea), back).normalized()
 # After the blow they turn their backs, go home and face the foe again.
 var about = PI * smoothstep(0.66, 0.73, e.f) * (1.0 - smoothstep(0.92, 1.0, e.f)) if s.lift == 0.0 and not s.sea and Clash.lead(e.style, 0.66) > 0.3 else 0.0
 stand(s, v, g.w.locate(v, s.at), lerp_angle(s.get("old", facing[uid]), facing[uid], smoothstep(0.0, 0.12, e.f)) + about, s.lift)
 # Feet keep time with the ground that goes by under them.
 var pace = v.distance_to(e.get("v", v)) / g.w.spacing / maxf(0.001, delta)
 e.v = v
 e.gone = e.get("gone", 0.0) + pace * delta * STRIDES
 if s.has("wake"):
  s.came = e.gone / STRIDES * 5.0
  drift(s, delta, clampf(pace * 0.8, 0.0, 1.0))
 e.pace = lerpf(e.get("pace", 0.0), clampf(pace * 1.6, 0.0, 2.0), minf(1.0, delta * 14.0))
 for part in s.parts:
  var mm = part[0].multimesh
  for j in part[1].size():
   var o = own(part[3], j)
   var blow = Clash.blow(e.style, e.f, j, e.beat, e.shots) if part[2] else -1.0
   mm.set_instance_custom_data(j, Color(STRIKE, blow, o, 0.0) if blow >= 0.0 and blow < 1.0 else Color(IDLE, e.gone + o * 0.35, o, e.pace))
 if e.f < 1.0: return
 var won = fallen.any(func(x): return x.at == e.target and x.keep.is_empty())
 s.erase("act")
 stand(s, post(s.at, s.sea), s.at, facing[uid], s.lift)
 tell(s, IDLE, 0.0)
 if won and not s.sea: s.cheer = 0.0

## How many strides a figure takes to cross a tile, by the size it is drawn at.
const STRIDES = 2.3
var tick = 0.0
func advance(delta):
 visible = g.height() < 16.0
 if fallen: bury(delta)
 if not visible: return
 for uid in squads:
  var s = squads[uid]
  if s.has("act"):
   act_out(uid, s, delta)
   continue
  if s.has("time"):
   travel(uid, s, delta)
   continue
  if s.get("run", 0.0) > 0.0: drift(s, delta, 0.0)
  for k in SHORT:
   if not s.has(k): continue
   s[k] += delta / SHORT[k][1]
   if s[k] < 1.0: tell(s, SHORT[k][0], s[k], 0.0, SHORT[k][2])
   else:
    s.erase(k)
    tell(s, IDLE, 0.0)
   break
 carry()

## Things done on the spot: which, for how long, and how far the figures fall out of step.
const SHORT = {"jolt": [JOLT, 0.7, 0.25], "toil": [TOIL, 2.6, 0.0], "cheer": [CHEER, 1.7, 0.2]}
func travel(uid, s, delta):
 s.time += delta
 var f = minf(1.0, s.time / (minf(4.5, 0.9 + 0.45 * s.get("steps", 1)) if s.has("way") else 0.95))
 var on = smoothstep(0.0, 1.0, f)
 var to = post(s.at, s.sea)
 var v = s.from.lerp(to, on).normalized()
 # They set off, find their pace and slow down again before they stand.
 var gait = clampf(6.0 * f * (1.0 - f) * maxf(0.8, s.far) * 1.3, 0.0, 2.0)
 var stride = on * s.far * STRIDES
 if s.has("wake"):
  s.came = on * s.far * 5.0
  drift(s, delta, clampf(gait * 0.9, 0.0, 1.0))
 for part in s.parts:
  var mm = part[0].multimesh
  for j in part[1].size():
   var o = own(part[3], j)
   mm.set_instance_custom_data(j, Color(IDLE, stride + o * 0.4, o, gait * (0.94 + 0.12 * o)))
 if s.has("way"):
  s.gone = on * s.long
  var at = along(s.way, s.gone)
  # They form up on the road, march, and open out again at the far end.
  stand(s, at[0], g.w.locate(at[0], s.at), atan2(at[1].dot(g.pose(at[0]).x), at[1].dot(g.pose(at[0]).z)), 0.0, maxf(0.001, smoothstep(0.0, 0.18, on) * (1.0 - smoothstep(0.86, 1.0, on))))
  if f >= 1.0: facing[uid] = atan2(at[1].dot(g.pose(at[0]).x), at[1].dot(g.pose(at[0]).z))
 else: stand(s, v, g.w.locate(v, s.at), lerp_angle(s.get("old", facing[uid]), facing[uid], smoothstep(0.0, 0.3, f)), s.lift)
 if f >= 1.0:
  s.erase("time")
  tell(s, IDLE, 0.0)
