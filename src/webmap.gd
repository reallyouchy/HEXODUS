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
 backdrop(preload("res://art/space/milkyway.webp"), 0.4)
 cam.environment.background_energy_multiplier = 0.12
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
  for k in int(a.distance_to(b) * 3.2):
   var t = rng.randf()
   dust.append([a.lerp(b, t) + bend * sin(t * PI) + Vector3(rng.randfn(0, 1), rng.randfn(0, 1), rng.randfn(0, 1)) * (0.8 + 1.4 * absf(t - 0.5) * 2.0), rng.randf_range(1.6, 5.5), Color(col, (0.24 if live else 0.13) * (1.0 if known else 0.4))])
 for k in cosmos.nodes.size(): for j in 26: dust.append([cosmos.nodes[k] + Vector3(rng.randfn(0, 4), rng.randfn(0, 3), rng.randfn(0, 4)), rng.randf_range(5.0, 13.0), Color(Color(0.75, 0.5, 0.75) if k not in r.hush else Color(0.4, 0.05, 0.08), 0.07)])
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
  var size = 7.0 if mine else (5.0 if g.cluster else 3.4) * rng.randf_range(0.7, 1.3)
  var tilt = Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU) if not mine else Vector3(0.3, 0, 0.2)
  var n = Node3D.new()
  var fade_ = 1.0 if seen else 0.4
  if s.Doom.ruin(s, g.name):
   # Nothing is left but a thin smear of dust.
   n.add_child(sheet(spot(), size * 1.4, tilt, Color(0.35, 0.2, 0.5, 0.25)))
  elif g.kind in ["Spiral", "Irregular"]: n.add_child(sheet(preload("res://art/space/galaxy.webp"), size, tilt, Color(1.0, 1.0, 1.0, fade_) if g.kind == "Spiral" else Color(0.85, 0.7, 1.0, fade_ * 0.8)))
  else: n.add_child(sheet(spot(), size * 1.2, tilt, Color(1.0, 0.85, 0.62, fade_)))
  if not s.Doom.ruin(s, g.name): n.add_child(flare(size * 0.55, Color(1.0, 0.88, 0.7, 0.75 * fade_)))
  n.position = g.pos
  add_child(n)
  nodes[g.name] = n
  if mine or charted.has(g.name): n.add_child(title("Home galaxy" if mine else g.name, Color("7deedb") if mine else Color("ffe9b6"), 22 if mine else 17, -34))
 refresh_marks()

func refresh_marks():
 for c in moving.get_children(): c.queue_free()
 var R = sim.Realms
 var r = R.state(sim.p)
 var tone = Color(sim.CIVS[sim.p.civ][7])
 for k in r.built:
  if cosmos.find(k) < 0: continue
  for j in r.built[k].size():
   if r.built[k][j] == "Filament gate":
    var gate = craft("gate", tone)
    gate.scale = Vector3.ONE * 5.0
    gate.position = cosmos.galaxies[cosmos.find(k)].pos + Vector3(0, 4, 0)
    moving.add_child(gate)
   var s = badge(sim.Emblems.of(R.STRUCTURES[r.built[k][j]][7]), tone.lightened(0.4), 0.00028, 60 + 70 * j)
   s.position = cosmos.galaxies[cosmos.find(k)].pos
   moving.add_child(s)
 for k in r.hush:
  var veil = flare(26.0, Color(0.55, 0.03, 0.06, 0.55))
  veil.position = cosmos.nodes[k]
  moving.add_child(veil)
  veil.add_child(title("Silent", Color("ff8a7a"), 17, 30))
 for w in r.work:
  if R.PROJECTS[w.kind][0] != "galactic" or cosmos.find(w.place) < 0: continue
  var s = badge(sim.Emblems.of(w.kind), Color("ffdc78"), 0.0003, 60)
  s.position = cosmos.galaxies[cosmos.find(w.place)].pos
  moving.add_child(s)
 for e in sim.p.get("stars", {}).get("expeditions", []):
  var i = cosmos.find(e.target)
  if i >= 0: moving.add_child(lane(Vector3.ZERO, cosmos.galaxies[i].pos, Color("ffdc78"), 0.5))

func refresh():
 if cosmos and sim: build_web(cosmos, sim)

func _process(delta):
 if not visible or cosmos == null: return
 aim(delta, nodes[selected].position if selected and nodes.has(selected) else Vector3.ZERO)
 marker.visible = selected != "" and nodes.has(selected)
 if marker.visible:
  marker.position = nodes[selected].position
  marker.scale = Vector3.ONE * maxf(6.0, eased * 0.055)
