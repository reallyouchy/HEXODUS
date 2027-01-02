extends "res://src/starmap.gd"
## The cosmic web: galaxies along filaments of gas. Open filaments shine, silent clusters go dark.
var cosmos

func build_web(c, s):
 cosmos = c
 sim = s
 galaxy = null
 wipe()
 bounds = [18.0, 700.0]
 cam.far = 6000.0
 # What lies past the last galaxy that can be visited is more of the same, as far as light has come.
 backdrop(preload("res://art/space/web.webp"), 0.14, 0.05, 0.42)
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
 beyond()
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
  else:
   var body = Galaxies.body(self, cosmos, g, size, fade_)
   body.rotation = tilt
   n.add_child(body)
  n.set_meta("wide", size * 0.4)
  n.position = g.pos
  add_child(n)
  nodes[g.name] = n
 refresh_marks()

## The web goes on past the part of it that anyone has charted: strands from knot to knot in every direction, paler and finer the
## farther they are, until they run into the sky behind them.
static var reaches = {}
func beyond():
 var rng = RandomNumberGenerator.new()
 rng.seed = 41
 var mid = Vector3.ZERO
 for p in cosmos.nodes: mid += p / cosmos.nodes.size()
 var wide = 1.0
 for p in cosmos.nodes: wide = maxf(wide, p.distance_to(mid))
 var key = [cosmos.nodes.size(), Vector3i(mid), int(wide)]
 if not reaches.has(key):
  reaches.clear()
  var knots = []
  for k in 420:
   var u = Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
   knots.append(mid + u * wide * lerpf(1.05, 5.0, pow(rng.randf(), 0.62)))
  var gas = []
  var lights = []
  var tied = {}
  # The outer nodes of the charted part are tied into it, so that there is no edge.
  var rim = Array(cosmos.nodes).filter(func(p): return p.distance_to(mid) > wide * 0.55)
  var all = knots + rim
  for i in all.size():
   var a = all[i]
   var near = range(knots.size()).filter(func(j): return j != i and knots[j].distance_squared_to(a) < pow(wide * 1.3, 2.0))
   near.sort_custom(func(x, y): return knots[x].distance_squared_to(a) < knots[y].distance_squared_to(a))
   for j in near.slice(0, 3 if i < knots.size() else 2):
    var tie = Vector2i(mini(i, j), maxi(i, j))
    if tied.has(tie): continue
    tied[tie] = true
    var b = knots[j]
    var long = a.distance_to(b)
    var bow = Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * long * 0.09
    var far = clampf((a.distance_to(mid) / wide - 1.0) / 4.0, 0.0, 1.0)
    for q in int(clampf(long / wide * 60.0, 14.0, 60.0)):
     var t = rng.randf()
     var fat = 0.012 + 0.03 * pow(absf(t - 0.5) * 2.0, 2.0)
     var p = a.lerp(b, t) + bow * sin(t * PI) + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * wide * fat
     gas.append([p, wide * rng.randf_range(0.035, 0.11) * (1.0 + far), Color(Color(0.3, 0.34, 0.86).lerp(Color(0.72, 0.42, 0.8), rng.randf() * 0.7), lerpf(0.085, 0.035, far))])
     if rng.randf() < 0.42: lights.append([p, wide * rng.randf_range(0.004, 0.011) * (1.0 + 0.8 * far), Color(Color(1.0, 0.86, 0.66).lerp(Color(0.72, 0.82, 1.0), rng.randf()), lerpf(0.85, 0.5, far))])
  for i in knots.size():
   # Where strands meet, clusters shine warm.
   for q in 7: gas.append([knots[i] + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * wide * 0.035, wide * rng.randf_range(0.06, 0.15), Color(0.95, 0.6, 0.5, 0.05)])
   for q in 9: lights.append([knots[i] + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * wide * 0.03, wide * rng.randf_range(0.005, 0.014), Color(1.0, 0.88, 0.7, 0.8)])
  reaches[key] = [gas, lights]
 for list in reaches[key]:
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  mm.use_colors = true
  mm.mesh = QuadMesh.new()
  mm.instance_count = list.size()
  for k in list.size():
   mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * list[k][1]), list[k][0]))
   mm.set_instance_color(k, list[k][2])
  var m = MultiMeshInstance3D.new()
  m.multimesh = mm
  var mat = glow(Color.WHITE)
  mat.vertex_color_use_as_albedo = true
  m.material_override = mat
  add_child(m)

## Fleets between the galaxies, drawn as they are between the stars.
func ships():
 var heap = {}
 var f = sim.p
 for o in sim.players:
  if o.id != f.id and not o.has("realm"): continue
  var tone = sim.hue(o)
  for s in sim.Realms.state(o).fleet:
   if s.scale != "galactic" or cosmos.find(s.at) < 0 or o.id != f.id and s.at != "Home galaxy" and not f.get("stars", {}).get("charted", {}).has(s.at): continue
   var ship = craft(craft_kind(s.unit.kind), tone)
   crew[s.unit.uid] = ship
   ship.scale = Vector3.ONE * 0.4
   if s.to: Voyage.wake(self, ship, "galactic", tone)
   moving.add_child(ship)
   var a = cosmos.galaxies[cosmos.find(s.at)].pos
   heap[s.at] = heap.get(s.at, 0) + 1
   if not s.to: circle(ship, a, nodes[s.at].get_meta("wide", 3.0) + 0.9 + 0.3 * (heap[s.at] % 4), heap[s.at])
   if s.to and cosmos.find(s.to) >= 0:
    var b = cosmos.galaxies[cosmos.find(s.to)].pos
    var part_ = clampf((sim.turn - s.since) / maxf(1.0, s.due - s.since), 0.05, 0.95)
    ship.position = a.lerp(b, part_) + Vector3(0, 2.0, 0)
    if absf((b - a).normalized().y) < 0.98: ship.look_at(b + Vector3(0, 2.0, 0))

func realm_scale(): return "galactic"
## The web has no plane to slide along. The hand carries it across the view.
func flat(): return false
func strike(place, _down = false):
 if not nodes.has(place): return
 guard_up(nodes[place], nodes[place].get_meta("wide", 3.0) * 1.45, "galactic", place)
 fight(nodes[place].position, 7.0)

func refresh_marks():
 for c in moving.get_children(): c.queue_free()
 orbiters = []
 plates.clear()
 var known_ = sim.p.get("stars", {}).get("charted", {})
 var people = sim.p.get("stars", {}).get("galaxies", {})
 plates.put("Home galaxy", "Home galaxy", Color("7deedb"), 0)
 for k in known_: if cosmos.find(k) >= 0: plates.put(k, k, Color("7deedb") if people.has(k) else Color("c9b98a"), 1 if people.has(k) else 3)
 crew = {}
 var R = sim.Realms
 var r = R.state(sim.p)
 var tone = sim.hue(sim.p)
 for k in R.stations(sim.p): if nodes.has(k):
  var hub = station_of(sim.p, "galactic", k, tone)
  moving.add_child(hub)
  hub.scale = Vector3.ONE * 0.6
  plates.hubs[k] = hub
  circle(hub, cosmos.galaxies[cosmos.find(k)].pos, nodes[k].get_meta("wide", 3.0) + 1.2, 11)
 for k in r.built:
  if cosmos.find(k) < 0: continue
  var great = r.built[k].filter(func(b): return R.STRUCTURES.has(b))
  for j in great.size():
   var m = named(craft(work_kind(great[j]), tone), great[j])
   if R.hall(great[j]) and is_instance_valid(plates.hubs.get(k)):
    dock(plates.hubs[k], m, tone)
    continue
   if great[j] == "Void shield":
    m.free()
    m = named(preload("res://src/bulwark.gd").cage(self, nodes[k].get_meta("wide", 3.0) * 1.45, "galactic", tone), great[j])
    moving.add_child(m)
    circle(m, cosmos.galaxies[cosmos.find(k)].pos, 0.0, 0)
    continue
   # In a ring round the galaxy, each with room of its own.
   m.scale = Vector3.ONE * (2.0 if great[j] == "Artificial galaxy" else 0.45 if great[j] in R.WONDERS else (0.38 if great[j] in R.GATES.values() else 0.28))
   moving.add_child(m)
   circle(m, cosmos.galaxies[cosmos.find(k)].pos, nodes[k].get_meta("wide", 3.0) + (2.8 if great[j] == "Artificial galaxy" else 1.6 + 0.35 * (j % 3)), j + 5)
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
  # The way there shows only while its galaxy is picked.
  if i >= 0 and selected == e.target: moving.add_child(lane(Vector3.ZERO, cosmos.galaxies[i].pos, Color("ffdc78"), 0.5))
 # People of yours who live out there.
 for k in sim.p.get("stars", {}).get("galaxies", {}):
  if cosmos.find(k) < 0: continue
  plates.sign_(k, sim.Emblems.of("Settler"), Color("7deedb"))
 ships()
 flights(func(k): return cosmos.galaxies[cosmos.find(k)].pos + Vector3(0, 1.6, 0) if cosmos.find(k) >= 0 else null, 0.45)
 realm.round_ = true
 realm.claim(realm.seats(sim, self, "galactic"), 6.5, 1.8)
 plates.settle("galactic")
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
 turn_round()
 bounds[0] = closest() if closest() > 0.0 else 18.0
 distance = maxf(distance, bounds[0])
 aim(delta, nodes[selected].position if selected and nodes.has(selected) else Vector3.ZERO)
