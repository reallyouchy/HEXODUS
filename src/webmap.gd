extends "res://src/starmap.gd"
## The cosmic web: galaxies along filaments of gas. Open filaments shine, silent clusters go dark.
var cosmos

func build_web(c, s):
 cosmos = c
 sim = s
 galaxy = null
 wipe()
 bounds = [18.0, 700.0]
 cam.far = 2000.0
 # Out here there are no stars to see, only galaxies. The rest is black.
 backdrop(preload("res://art/space/milkyway.webp"), 0.4)
 cam.environment.background_mode = Environment.BG_COLOR
 cam.environment.background_color = Color("02030a")
 cam.environment.ambient_light_energy = 0.35
 lamps_out()
 var R = sim.Realms
 var r = R.state(sim.p)
 var known = sim.has("Space Navigation")
 var charted = sim.p.get("stars", {}).get("charted", {})
 var net = R.network(sim, sim.p)
 var rng = RandomNumberGenerator.new()
 rng.seed = 23
 # Gas gathers along each filament.
 var dust = []
 for f in cosmos.filaments:
  var a = cosmos.nodes[f[0]]
  var b = cosmos.nodes[f[1]]
  var bend = Vector3(rng.randfn(0, 1), rng.randfn(0, 1), rng.randfn(0, 1)) * a.distance_to(b) * 0.05
  var live = net.has(f[0]) and net.has(f[1])
  var dead = f[0] in r.hush or f[1] in r.hush
  var col = Color(0.35, 0.95, 0.85) if live else (Color(0.5, 0.12, 0.14) if dead else Color(0.42, 0.42, 0.85))
  for k in int(a.distance_to(b) * 5.0):
   var t = rng.randf()
   dust.append([a.lerp(b, t) + bend * sin(t * PI) + Vector3(rng.randfn(0, 1), rng.randfn(0, 1), rng.randfn(0, 1)) * (0.8 + 1.4 * absf(t - 0.5) * 2.0), pow(rng.randf(), 2.0) * 5.0 + 0.5, Color(col.lerp(Color(0.85, 0.5, 0.75) if not live and not dead else col, rng.randf() * 0.5), (0.09 if live else 0.07) * (1.0 if known else 0.4))])
 for k in cosmos.nodes.size(): for j in 26: dust.append([cosmos.nodes[k] + Vector3(rng.randfn(0, 4), rng.randfn(0, 3), rng.randfn(0, 4)), rng.randf_range(5.0, 13.0), Color(Color(0.75, 0.5, 0.75) if k not in r.hush else Color(0.4, 0.05, 0.08), 0.035)])
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 var quad = QuadMesh.new()
 mm.mesh = quad
 mm.instance_count = dust.size()
 for k in dust.size():
  mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * dust[k][1]), dust[k][0]))
  mm.set_instance_color(k, dust[k][2])
 var gas = MultiMeshInstance3D.new()
 gas.multimesh = mm
 var gm = glow(Color.WHITE)
 gm.vertex_color_use_as_albedo = true
 gas.material_override = gm
 add_child(gas)
 for g in cosmos.galaxies:
  var mine = g.name == "Home galaxy"
  var seen = known or charted.has(g.name) or mine
  # Small enough to stand apart from its neighbours, and never so bright that nothing can be read before it.
  var size = 7.0 if mine else 0.72 * {"Elliptical": 8.5, "Dwarf": 3.0, "Lenticular": 6.4, "Irregular": 4.6}.get(g.kind, 7.2) * rng.randf_range(0.65, 1.45)
  var tilt = Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU) if not mine else Vector3(0.3, 0, 0.2)
  var n = Node3D.new()
  var fade_ = 0.42 if seen else 0.24
  if s.Doom.ruin(s, g.name):
   # Nothing is left but a thin smear of dust.
   n.add_child(sheet(spot(), size * 1.4, tilt, Color(0.35, 0.2, 0.5, 0.25)))
  elif mine: n.add_child(sheet(preload("res://art/space/galaxy.webp"), size, tilt, Color(0.75, 0.75, 0.75)))
  else: n.add_child(island(g, size, tilt, fade_))
  n.set_meta("wide", size * 0.4)
  n.position = g.pos
  add_child(n)
  nodes[g.name] = n
 refresh_marks()

## A galaxy of its own kind, drawn from its name: how many arms, how tightly wound, how old its light, how it lies.
func island(g, size, tilt, fade_):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(g.name)
 var form = {"Spiral": 0, "Elliptical": 2, "Lenticular": 3, "Irregular": 4, "Dwarf": 5}.get(g.kind, 0)
 if form == 0 and rng.randf() < 0.42: form = 1
 if form == 4 and rng.randf() < 0.35: form = 6
 var m = MeshInstance3D.new()
 var q = PlaneMesh.new()
 q.size = Vector2.ONE * size
 m.mesh = q
 m.rotation = tilt
 m.cast_shadow = 0
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/island.gdshader")
 var old = [Color("ffcf94"), Color("ffb27a"), Color("ffe3b8"), Color("ffc4a0")][rng.randi() % 4]
 var young = [Color("7fa8ff"), Color("9fd0ff"), Color("a795ff"), Color("6fd6e8"), Color("c9d6ff")][rng.randi() % 5]
 for e in [["form", form], ["seed", rng.randf() * 40.0], ["arms", float([2, 2, 2, 3, 4, 5][rng.randi() % 6])], ["wind", rng.randf_range(1.7, 4.6) * (1 if rng.randf() < 0.5 else -1)], ["squash", rng.randf_range(0.5, 1.0) if form in [2, 5] else 1.0],
  ["core", old], ["limb", young], ["nursery", [Color("ff5c8d"), Color("ff7a5a"), Color("e86bff")][rng.randi() % 3]], ["power", fade_ * rng.randf_range(0.9, 1.5)]]: mat.set_shader_parameter(e[0], e[1])
 m.material_override = mat
 var n = Node3D.new()
 n.add_child(m)
 if form in [2, 5]: mat.set_shader_parameter("ball", true)
 else: n.add_child(flare(size * 0.2, Color(old, 0.4 * fade_)))
 return n

## Fleets between the galaxies, drawn as they are between the stars.
func ships():
 var heap = {}
 var f = sim.p
 for o in sim.players:
  if o.id != f.id and not o.has("realm"): continue
  var tone = Color(sim.CIVS[o.civ][7])
  for s in sim.Realms.state(o).fleet:
   if s.scale != "galactic" or cosmos.find(s.at) < 0 or o.id != f.id and s.at != "Home galaxy" and not f.get("stars", {}).get("charted", {}).has(s.at): continue
   var ship = craft(craft_kind(s.unit.kind), tone)
   crew[s.unit.uid] = ship
   ship.scale = Vector3.ONE * 0.5
   moving.add_child(ship)
   var mark_ = Color("ff8a70") if o.id in f.war else tone.lightened(0.4)
   if s.to: ship.add_child(badge(sim.Emblems.of(s.unit.kind), mark_, 0.00026, 60))
   else: plates.sign_(s.at, FLEET, mark_)
   var a = cosmos.galaxies[cosmos.find(s.at)].pos
   heap[s.at] = heap.get(s.at, 0) + 1
   ship.position = a + Vector3(1.1 * (heap[s.at] % 5) - 2.2, 1.6 + 0.9 * int(heap[s.at] / 5.0), 0)
   if s.to and cosmos.find(s.to) >= 0:
    var b = cosmos.galaxies[cosmos.find(s.to)].pos
    var part_ = clampf((sim.turn - s.since) / maxf(1.0, s.due - s.since), 0.05, 0.95)
    ship.position = a.lerp(b, part_) + Vector3(0, 2.0, 0)
    if absf((b - a).normalized().y) < 0.98: ship.look_at(b + Vector3(0, 2.0, 0))
    moving.add_child(lane(a, b, tone, part_))

func strike(place, _down = false):
 if nodes.has(place): fight(nodes[place].position, 7.0)

func refresh_marks():
 for c in moving.get_children(): c.queue_free()
 plates.clear()
 var known_ = sim.p.get("stars", {}).get("charted", {})
 var people = sim.p.get("stars", {}).get("galaxies", {})
 plates.put("Home galaxy", "Home galaxy", Color("7deedb"), 0)
 for k in known_: if cosmos.find(k) >= 0: plates.put(k, k, Color("7deedb") if people.has(k) else Color("c9b98a"), 1 if people.has(k) else 3)
 crew = {}
 var R = sim.Realms
 var r = R.state(sim.p)
 var tone = Color(sim.CIVS[sim.p.civ][7])
 for k in r.built:
  if cosmos.find(k) < 0: continue
  var great = r.built[k].filter(func(b): return R.STRUCTURES.has(b))
  for j in great.size():
   var m = named(craft("stargate" if great[j] == "Filament gate" else Shipwright.WORKS.get(great[j], Shipwright.PARTS.get(great[j], "station")), tone), great[j])
   # In a ring round the galaxy, each with room of its own.
   m.scale = Vector3.ONE * (0.75 if great[j] in R.WONDERS else (0.62 if great[j] in R.GATES.values() else 0.5))
   m.position = cosmos.galaxies[cosmos.find(k)].pos + Vector3(0, 0, nodes[k].get_meta("wide", 3.0) + 1.3).rotated(Vector3.UP, 0.6 + j * TAU / maxf(4.0, great.size()))
   moving.add_child(m)
  if great: plates.sign_(k, WORKS_SIGN, tone.lightened(0.4), great.size())
 for k in r.hush:
  var veil = flare(26.0, Color(0.55, 0.03, 0.06, 0.55))
  veil.position = cosmos.nodes[k]
  moving.add_child(veil)
  veil.add_child(title("Silent", Color("ff8a7a"), 17, 30))
 for w in r.work:
  if R.PROJECTS[w.kind][0] != "galactic" or cosmos.find(w.place) < 0: continue
  plates.sign_(w.place, sim.Emblems.of(w.kind), Color("ffdc78"))
 for e in sim.p.get("stars", {}).get("expeditions", []):
  var i = cosmos.find(e.target)
  if i >= 0: moving.add_child(lane(Vector3.ZERO, cosmos.galaxies[i].pos, Color("ffdc78"), 0.5))
 # People of yours who live out there.
 for k in sim.p.get("stars", {}).get("galaxies", {}):
  if cosmos.find(k) < 0: continue
  plates.sign_(k, sim.Emblems.of("Settler"), Color("7deedb"))
 ships()
 var W = sim.Tempests
 for e in W.all(sim):
  if e.scale != "galactic" or cosmos.find(e.place) < 0 or not W.seen(sim, sim.p, e): continue
  var row = W.KINDS[e.kind]
  var m = flare(13.0 if W.raging(sim, e) else 8.0, Color(Color(row[10]), 0.3 if W.raging(sim, e) else 0.16))
  m.position = cosmos.galaxies[cosmos.find(e.place)].pos
  moving.add_child(m)
  plates.sign_(e.place, "../production/" + row[9], Color(row[10]).lightened(0.2))
 for k in sim.Finds.marvels(sim):
  if cosmos.find(k) < 0 or not sim.p.get("stars", {}).get("charted", {}).has(k): continue
  var row = sim.Finds.MARVELS[sim.Finds.marvel(sim, k)]
  plates.sign_(k, "../production/" + row[3], Color(row[4]).lightened(0.2))

func refresh():
 if cosmos and sim: build_web(cosmos, sim)

func _process(delta):
 if not visible or cosmos == null: return
 aim(delta, nodes[selected].position if selected and nodes.has(selected) else Vector3.ZERO)
 mark_ship(7.0)
 marker.visible = selected != "" and nodes.has(selected)
 if marker.visible:
  marker.position = nodes[selected].position
  marker.scale = Vector3.ONE * maxf(6.0, eased * 0.055)
