extends Node3D
## Every unit on the map as a small formation of people, mounts, engines or ships, drawn at the scale of
## the towns they came from. Models come from tools/troops.py.
var g
var meshes = {}
var march
var squads = {}
var facing = {}
var trains = []

## Model, how many, spacing between them, size. Several rows make a mixed company.
## Larger than life, so that an army stands out among houses. The Unit size setting picks the column:
## people and riders first, then engines, then ships and aircraft, which are long to begin with.
const GROW = [[1.5, 2.3, 3.1], [1.5, 2.0, 2.5], [1.5, 1.7, 1.95]]
const LONG = ["Air wing", "Bomber", "Jet fighter"]
var size = 1
func grow(kind, sea): return GROW[2 if sea or kind in LONG else (1 if ENGINES.has(kind) else 0)][size]
const FOOT = [8, 0.062, 1.0]
const RIDE = [5, 0.11, 0.95]
const CAST = {
"Hunter-gatherer": [["Hunter", 2], ["Huntress", 2], ["Settler woman", 1], ["Hunter", 1]],
"Scout": [["Scout", 3]],
"Settler": [["Handcart", 1], ["Settler", 2], ["Settler woman", 2], ["Packhorse", 1], ["Settler", 1]],
"Builder": [["Worker", 4], ["Handcart", 1]],
"Merchant": [["Merchant", 1], ["Packhorse", 2], ["Merchant", 1]],
"Missionary": [["Priest", 4]], "Dervish": [["Priest", 3]], "Bhikkhu": [["Priest", 5]], "Jesuit": [["Priest", 3], ["Noble", 1]], "Inquisitor": [["Priest", 2], ["Swordsman", 2]], "Magus": [["Noble", 1], ["Priest", 3]], "Palmer": [["Priest", 2], ["Packhorse", 1], ["Settler", 1]], "Druid": [["Priest", 3], ["Archer", 3]],
"Great person": [["Noble", 1], ["Settler", 2]]}
const LOOKS = {"Warrior monk": "Spearman", "Sōhei": "Samurai", "Zealot": "Tribal", "Nihang": "Swordsman", "Continental": "Musketeer", "Janissary": "Musketeer", "Mohawk warrior": "Tribal", "Imbangala": "Tribal", "Potsdam Giants": "Musketeer", "Nim warrior": "Hoplite", "Kasir guard": "Hoplite", "Toa": "Tribal", "Redum": "Spearman", "Spartiate": "Hoplite", "Terracotta guard": "Crossbowman", "Legio X Equestris": "Legionary", "Sarawit": "Spearman", "Sacred Band": "Hoplite", 
"Spearmen": "Spearman", "Medjay": "Spearman", "Immortals": "Hoplite", "Bronze Guard": "Hoplite", "Legion": "Legionary", "Praetorian": "Legionary",
"Samurai": "Samurai", "Eagle warrior": "Tribal", "Holkan": "Tribal", "Impi": "Tribal", "Archers": "Archer", "Warak'aq": "Archer", "Ta-Seti archers": "Archer",
"Crossbowmen": "Crossbowman", "Pikemen": "Pikeman", "Musketeers": "Musketeer", "Riflemen": "Rifleman", "Old Guard": "Rifleman", "Infantry": "Trooper", "Missile team": "Missileer"}
const RIDERS = {"Knight Templar": "Knight", "Hospitaller": "Knight", "Ghazi": "Horseman", "Paladin": "Knight", "Mamluk": "Horseman", "Mansabdar": "Knight", "Llanero": "Hussar", "Cossack": "Hussar", "Bucellarii": "Horse archer", "Conquistador": "Knight", "Ghulam": "Horse archer", "Dragão": "Hussar", "Hun raider": "Horse archer", "Companion": "Companion", "Mandekalu": "Mandekalu", "Horse Archer": "Horse archer", "Keshig": "Horse archer", "Horsemen": "Horseman", "Knights": "Knight", "Cataphract": "Knight", "Hussars": "Hussar"}
# Model, count, spacing, size, crew
const ENGINES = {"Carbantos": ["Chariot", 3, 0.17, 0.95, ""], "Hwacha": ["Catapult", 2, 0.17, 0.95, "Musketeer"], "Jong": ["Galleon", 1, 0.3, 1.5, ""], "Siege tower": ["Catapult", 2, 0.17, 1.05, "Swordsman"], "War cart": ["Chariot", 3, 0.17, 1.0, ""], "Ballista elephant": ["~Elephantry", 3, 0.17, 1.9, ""], "Khepesh chariot": ["Chariot", 3, 0.17, 0.95, ""], "Trireme": ["Galley", 1, 0.3, 1.5, ""], "Caravel": ["Galleon", 1, 0.3, 1.25, ""], "Watergeus": ["Galleon", 1, 0.3, 1.3, ""], 
"Chariot": ["Chariot", 3, 0.17, 0.95, ""], "War elephant": ["~Elephantry", 3, 0.17, 1.9, ""],
"Catapult": ["Catapult", 2, 0.17, 0.95, "Swordsman"], "Trebuchet": ["Trebuchet", 1, 0.2, 1.0, "Swordsman"], "Cannon": ["Cannon", 2, 0.14, 1.1, "Musketeer"],
"Artillery": ["Howitzer", 2, 0.15, 1.1, "Rifleman"], "Anti-tank gun": ["Howitzer", 2, 0.15, 0.9, "Trooper"], "Rocket artillery": ["Rocket truck", 2, 0.17, 1.0, "Trooper"],
"Tank": ["Tank", 3, 0.17, 0.85, ""], "Battle tank": ["Battle tank", 3, 0.19, 0.85, ""], "Mech infantry": ["Mech", 4, 0.13, 0.9, ""], "Helicopter": ["Helicopter", 2, 0.24, 1.0, ""],
"Missile": ["Missile", 1, 0.2, 1.0, "Trooper"], "Nuclear missile": ["Missile", 1, 0.2, 1.4, "Trooper"], "Cruise missile": ["Missile", 2, 0.16, 0.75, ""],
"Air wing": ["Fighter", 3, 0.26, 1.0, ""], "Bomber": ["Bomber", 2, 0.36, 0.95, ""], "Jet fighter": ["Jet", 3, 0.26, 1.0, ""], "Drone swarm": ["Drone", 6, 0.13, 0.9, ""],
"Galley": ["Galley", 1, 0.3, 1.5, ""], "Wa'a": ["Canoe", 2, 0.22, 1.3, ""], "Longship": ["Longship", 1, 0.3, 1.5, ""], "Frigate": ["Galleon", 1, 0.3, 1.25, ""], "Galleon": ["Galleon", 1, 0.3, 1.5, ""],
"Ship of the line": ["Galleon", 1, 0.3, 1.7, ""], "Ironclad": ["Ironclad", 1, 0.3, 1.5, ""], "Destroyer": ["Destroyer", 1, 0.3, 1.35, ""], "Battleship": ["Battleship", 1, 0.3, 1.45, ""], "Submarine": ["Submarine", 1, 0.3, 1.35, ""]}

func setup(globe):
 g = globe
 march = g.scape.lone_mat.duplicate()
 march.set_shader_parameter("gait", 1.0)
 g.scape.lone_mat.set_shader_parameter("gait", 0.0)
 var scene = preload("res://art/troops.glb").instantiate()
 for m in scene.get_children(): if m is MeshInstance3D: meshes[str(m.name)] = m.mesh
 scene.free()
 meshes["~Elephantry"] = g.scape.meshes.get("~Elephantry", null)

func clear():
 for s in squads.values(): s.node.queue_free()
 for s in trains: s.node.queue_free()
 squads = {}
 trains = []

func afloat(u): return g.w.tiles[u.at].water or (g.w.waterway(u.at) and g.sim.UNITS[u.kind][7] == "Sea")

## Who stands where: [model, x, z, size], x to the right and z ahead, in tile widths.
func ranks(kind, hp, boat = ""):
 var out = []
 if boat: return [[boat, 0.0, 0.0, 1.3]]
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
  spec = ENGINES[kind]
  crew = spec[4]
 elif RIDERS.has(kind): spec = [RIDERS[kind]] + RIDE
 else: spec = [LOOKS.get(kind, "Spearman")] + FOOT
 # Losses thin the ranks.
 var n = maxi(1, ceili(spec[1] * clampf(hp / 100.0, 0.1, 1.0)))
 var wide = spec[1] if spec[1] <= 3 else (3 if spec[1] == 5 else ceili(spec[1] / 2.0))
 var air = kind in ["Air wing", "Bomber", "Jet fighter", "Drone swarm", "Helicopter"]
 for j in n:
  var row = int(j / wide)
  var across = mini(wide, spec[1] - row * wide)
  var x = (j % wide - (across - 1) * 0.5) * spec[2]
  var z = -row * spec[2] * 1.25 + (0.5 * spec[2] if spec[1] > wide else 0.0)
  if air or spec[1] == 3: z -= absf(x) * 0.6 - spec[2] * 0.3
  out.append([spec[0], x, z, spec[3]])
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
  mm.mesh = meshes[k]
  mm.instance_count = groups[k].size()
  var inst = MultiMeshInstance3D.new()
  inst.multimesh = mm
  inst.material_override = g.scape.lone_mat
  inst.cast_shadow = int(g.shade > 0)
  node.add_child(inst)
  parts.append([inst, groups[k]])
 return {"node": node, "parts": parts}

## How high above the ground each kind keeps.
func height_of(kind): return 0.2 if kind in ["Air wing", "Bomber", "Jet fighter"] else (0.12 if kind in ["Drone swarm", "Helicopter"] else 0.0)

func stand(s, v, id, yaw, lift = 0.0):
 for part in s.parts:
  for j in part[1].size():
   var r = part[1][j]
   var a = Vector2(r[1], r[2]) * s.grow * (0.94 if s.grow > 2.0 else 1.0)
   var b = g.pose(v) * Basis(Vector3.UP, yaw)
   var at = (v + (b.x * a.x + b.z * a.y) * g.w.spacing).normalized()
   var where = g.w.locate(at, id)
   var tr
   if s.get("sea", false): tr = g.scape.afloat(at, 0.0, r[3])
   else: tr = g.scape.spot(at, where, 0.0, r[3], -lift, 0.5 if r[3] < 1.0 and lift == 0.0 else 0.0)
   if s.get("sea", false) or not g.w.tiles[where].water:
    if s.get("sea", false): tr.origin = at * maxf(tr.origin.length(), g.R + (g.scape.level(at, where) if not g.w.tiles[where].water else 0.0))
   else: tr.origin = at * maxf(g.R + 0.02 + lift * g.scape.width(), tr.origin.length())
   # Everyone faces along the company's heading rather than their own north.
   var fwd = b.z.slide(tr.basis.y.normalized()).normalized()
   var up = tr.basis.y.normalized()
   var big = r[3] * s.grow * g.scape.width()
   tr.basis = Basis(up.cross(fwd), up, fwd).scaled_local(Vector3.ONE * big)
   part[0].multimesh.set_instance_transform(j, tr)

## Where a company stands on its tile: the middle, or the green beside a town.
func post(id): return g.scape.green(id) if g.sim.city_at(id) else g.w.tiles[id].p

func refresh():
 clear()
 var sim = g.sim
 var done = {}
 for u in sim.units:
  if u.at in done or (u.owner != sim.active and u.at not in sim.p.vision): continue
  done[u.at] = true
  if sim.UNITS[u.kind][7] == "Space": continue
  var boat = ""
  if sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege"] and u.kind != "Helicopter" and g.w.waterway(u.at) and not sim.city_at(u.at) and sim.has("Sailing", sim.players[u.owner]):
   var age = sim.players[u.owner].age
   boat = "Galley" if age < 8 else ("Galleon" if age < 10 else "Ironclad")
  var s = assemble(ranks(u.kind, u.hp, boat), self)
  s.grow = grow(u.kind, boat != "" or sim.UNITS[u.kind][7] == "Sea")
  s.sea = boat != "" or sim.UNITS[u.kind][7] == "Sea"
  s.lift = height_of(u.kind)
  s.at = u.at
  if not facing.has(u.uid): facing[u.uid] = fposmod(u.uid * 2.4, TAU)
  squads[u.uid] = s
  stand(s, post(u.at), u.at, facing[u.uid], s.lift)
 for l in sim.p.get("lanes", []).slice(0, 14):
  var path = l.path.filter(func(i): return i in sim.p.seen)
  if path.size() < 2 or l.raided: continue
  var age = sim.p.age
  var rows = [["Galley" if age < 8 else ("Galleon" if age < 10 else "Ironclad"), 0.0, 0.0, 0.9]] if l.sea else ([["Merchant", 0.0, 0.1, 0.9], ["Packhorse", 0.0, 0.02, 0.85], ["Packhorse", 0.02, -0.07, 0.85], ["Merchant", -0.02, -0.14, 0.9]] if age < 9 else [["Rocket truck", 0.0, 0.0, 0.7]])
  if l.sea == false and age >= 9: rows = [["Handcart", 0.0, 0.05, 1.0], ["Packhorse", 0.0, -0.06, 0.9], ["Merchant", 0.05, 0.05, 0.9]]
  var s = assemble(rows, self)
  s.sea = l.sea
  s.grow = grow("", l.sea)
  s.path = path
  s.phase = randf() * path.size()
  for part in s.parts: part[0].material_override = march
  trains.append(s)

func walk(uid, origin):
 if not squads.has(uid) or origin == squads[uid].at: return
 var s = squads[uid]
 var from = post(origin)
 var to = post(s.at)
 facing[uid] = g.scape.yaw_to(from, to)
 if not g.motion or g.quick:
  stand(s, to, s.at, facing[uid], s.lift)
  return
 s.from = from
 s.time = 0.0
 for part in s.parts: part[0].material_override = march
 stand(s, from, origin, facing[uid], s.lift)

var tick = 0.0
func advance(delta):
 visible = g.range_now < 16.0
 if not visible: return
 for uid in squads:
  var s = squads[uid]
  if not s.has("time"): continue
  s.time += delta
  var f = minf(1.0, s.time / 0.75)
  var to = post(s.at)
  var v = s.from.lerp(to, smoothstep(0.0, 1.0, f)).normalized()
  stand(s, v, g.w.locate(v, s.at), facing[uid], s.lift)
  if f >= 1.0:
   s.erase("time")
   for part in s.parts: part[0].material_override = g.scape.lone_mat
 if not g.motion: return
 var look = g.shell.basis.inverse() * Vector3.BACK
 for s in trains:
  # There and back again.
  var span = s.path.size() - 1.0
  var k = pingpong(g.time * 0.22 + s.phase, span)
  var back = fposmod(g.time * 0.22 + s.phase, span * 2.0) > span
  var i = mini(int(k), s.path.size() - 2)
  var a = g.w.tiles[s.path[i]].p
  var b = g.w.tiles[s.path[i + 1]].p
  var v = a.lerp(b, k - i).normalized()
  s.node.visible = look.distance_squared_to(v) < 1.2
  if s.node.visible: stand(s, v, g.w.locate(v, s.path[i]), g.scape.yaw_to(v, a if back else b))
