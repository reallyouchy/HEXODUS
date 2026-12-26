extends "res://src/spacescape.gd"
## The home galaxy. One unit is a thousand light years. Claims, relays, raids, fleets and works stand where they are.
var galaxy
## The title shows the galaxy alone, with nothing marked on it.
var plain = false:
 set(v):
  plain = v
  if nodes.has("Home"): for c in nodes.Home.get_children(): c.visible = not v
  for sys in galaxy.systems if galaxy else []: if sys.kind == "Black hole" and nodes.has(sys.name) and sys.name != "Core": nodes[sys.name].visible = not v
  moving.visible = not v

func _ready():
 super()
 yaw = 0.9
 pitch = 0.95
 distance = 90.0
 eased = 90.0
 bounds = [5.0, 200.0]

var old = Vector3.ZERO
## Many small lights at once. `place` gives each its spot, size and colour.
func suns(_rng, count, size, place):
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 var quad = QuadMesh.new()
 quad.size = Vector2.ONE * size
 mm.mesh = quad
 mm.instance_count = count
 for k in count:
  var e = place.call(k)
  mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * e[1]), e[0]))
  mm.set_instance_color(k, e[2])
 var m = MultiMeshInstance3D.new()
 m.multimesh = mm
 var mat = glow(Color.WHITE)
 mat.vertex_color_use_as_albedo = true
 m.material_override = mat
 return m

## Which galaxy is shown, and where a system of it stands with the middle of that galaxy at the centre.
var gal = "Home galaxy"
func at_star(sys): return (sys.pos - galaxy.middle_of(gal)) / 1000.0 if gal != "Home galaxy" else sys.pos / 1000.0
func seat_of(k):
 var i = galaxy.find(k)
 return at_star(galaxy.systems[i]) if i >= 0 and galaxy.systems[i].get("in", "Home galaxy") == gal else null

## The disc or the cloud of light that another galaxy is, seen from inside.
func elsewhere():
 var kind = sim.cosmos.galaxies[sim.cosmos.find(gal)].kind
 var shape = galaxy.shape_of(gal)
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(gal)
 var old = [Color("ffcf94"), Color("ffb27a"), Color("ffe3b8"), Color("ffc4a0")][rng.randi() % 4]
 var young = [Color("7fa8ff"), Color("9fd0ff"), Color("a795ff"), Color("6fd6e8"), Color("c9d6ff")][rng.randi() % 5]
 var rosy = [Color("ff4f86"), Color("ff7a5a"), Color("e86bff"), Color("5fd8e0")][rng.randi() % 4]
 var wide = 21.0 if kind == "Dwarf" else 47.0
 add_child(suns(rng, 5000 if kind == "Dwarf" else 13000, 0.34, func(k):
  var t = pow(rng.randf(), 1.5 if kind == "Elliptical" else 0.8)
  var p = galaxy.lie(rng, kind, shape, t, k) / 1000.0
  if k % 6 == 0 and kind not in ["Irregular", "Dwarf"]: p = Vector3(rng.randfn(), rng.randfn() * 0.7, rng.randfn()) * 4.6
  var warm = clampf(1.25 * exp(-p.length() / (wide * 0.22)) + (0.7 if kind in ["Elliptical", "Lenticular"] else 0.25) * rng.randf(), 0.0, 1.0)
  return [p, 0.4 + pow(rng.randf(), 7.0) * 2.4, Color(young.lerp(Color.WHITE, rng.randf()).lerp(old, warm), (0.3 + 0.5 * rng.randf()) * (0.4 if p.length() < 7.0 else 1.0))]))
 # Broad faint light under the suns, and clouds where new ones are born.
 add_child(suns(rng, 2600, 6.0, func(k):
  var t = pow(rng.randf(), 0.8)
  return [galaxy.lie(rng, kind, shape, t, k) / 1000.0, 0.4 + rng.randf(), Color(old.lerp(young, clampf(t * 1.3 + 0.3 * rng.randfn(), 0.0, 1.0)), 0.085)]))
 if kind not in ["Elliptical", "Lenticular"]: add_child(suns(rng, 520, 2.6, func(k): return [galaxy.lie(rng, kind, shape, 0.15 + 0.8 * rng.randf(), k) / 1000.0, 0.4 + 1.1 * rng.randf(), Color(rosy.lerp(young, 0.6 * float(k % 3 == 0)), 0.1 + 0.12 * rng.randf())]))
 add_child(flare(wide * 0.42, Color(old, 0.4)))
 # The other galaxies stand far off, small and dim.
 add_child(suns(rng, 60, 3.0, func(_k): return [Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized() * 190.0, 0.4 + rng.randf(), Color(old.lerp(young, rng.randf()), 0.3)]))

func build(g, s, of = "Home galaxy"):
 galaxy = g
 sim = s
 gal = of
 wipe()
 backdrop(preload("res://art/deepfield.jpg"), 0.14)
 cam.environment.background_energy_multiplier = 0.5
 cam.environment.ambient_light_energy = 0.35
 lamps_out()
 var rng = RandomNumberGenerator.new()
 rng.seed = 5
 if gal == "Home galaxy": disc(rng)
 else: elsewhere()
 for q in galaxy.polities:
  if not q.has("home"): continue
  var i = q.home if q.home is int else galaxy.find(q.home)
  if i >= 0 and i < galaxy.systems.size() and galaxy.systems[i].get("in", "Home galaxy") == gal and sim.ties.contacts(sim.p).has(q.name):
   var orb = flare(q.sphere / 450.0, Color(Color(q.color), 0.16))
   orb.position = at_star(galaxy.systems[i])
   add_child(orb)
   var name = title(q.name, Color(q.color), 20, 34)
   orb.add_child(name)
 for sys in galaxy.inside(gal):
  var col = Color("ffe9c4")
  for c in galaxy.CLASSES:
   if c[0] == sys.cls: col = Color(c[1])
  var n
  match sys.kind:
   "Black hole":
    n = Node3D.new()
    var hole = MeshInstance3D.new()
    var sm = SphereMesh.new()
    sm.radius = 0.32
    sm.height = 0.64
    hole.mesh = sm
    hole.material_override = skin(Color.BLACK, 0.0)
    n.add_child(hole)
    n.add_child(sheet(ring(), 2.6, Vector3(0.35, 0, 0.2), Color(1.0, 0.62, 0.3)))
    n.add_child(flare(2.8, Color(1.0, 0.55, 0.25, 0.55)))
   "Nebula":
    n = Node3D.new()
    for k in 5: 
     var puff = flare(rng.randf_range(2.2, 4.4), Color([Color("ff6f91"), Color("7fa8ff"), Color("c48cff")][k % 3], 0.4))
     puff.position = Vector3(rng.randfn(0, 0.6), rng.randfn(0, 0.4), rng.randfn(0, 0.6))
     n.add_child(puff)
   "Neutron star":
    n = flare(1.3, Color(0.7, 0.9, 1.0))
    n.add_child(sheet(spot(), 0.35, Vector3(0, 0, 1.2)))
   "Star cluster":
    n = Node3D.new()
    for k in 16:
     var one = flare(rng.randf_range(0.35, 0.8), Color("cfdcff").lerp(Color("fff0cf"), rng.randf()))
     one.position = Vector3(rng.randfn(0, 0.45), rng.randfn(0, 0.45), rng.randfn(0, 0.45))
     n.add_child(one)
   "Binary":
    n = Node3D.new()
    for k in 2:
     var one = flare(1.0 - 0.25 * k, col if k == 0 else Color("ffb27a"))
     one.position = Vector3(0.22 - 0.44 * k, 0, 0)
     n.add_child(one)
   _: n = flare({"O": 1.8, "B": 1.6, "A": 1.35, "F": 1.2, "G": 1.1, "K": 1.0}.get(sys.cls, 0.85), col)
  n.position = at_star(sys)
  add_child(n)
  nodes[sys.name] = n
  if sys.name == "Home":
   n.add_child(flare(2.4, Color(0.4, 0.95, 0.82), ring()))
   n.add_child(title("Home", Color("7deedb"), 24, -36))
   for c in n.get_children(): c.visible = not plain
 plain = plain
 refresh()

func disc(rng):
 # The disc is a body of light, walked through by its shader, with a drum of air around it to draw on.
 var body = MeshInstance3D.new()
 var drum = BoxMesh.new()
 drum.size = Vector3(118, 14, 118)
 body.mesh = drum
 var smoke = ShaderMaterial.new()
 smoke.shader = preload("res://art/galaxy.gdshader")
 smoke.set_shader_parameter("chart", preload("res://art/space/galaxy.webp"))
 smoke.set_shader_parameter("steps", 20 if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") else 34)
 # Dim enough that the systems you can go to stand out against it.
 smoke.set_shader_parameter("gain", 0.42)
 smoke.render_priority = -20
 body.material_override = smoke
 body.cast_shadow = 0
 body.sorting_offset = -200.0
 add_child(body)
 # Suns along the arms, a swarm round the middle and a thin halo far above and below the disc.
 add_child(suns(rng, 11000, 0.34, func(k):
  var t = pow(rng.randf(), 0.8)
  var r = t * 49.0 + rng.randfn(0.0, 0.9)
  var ang = (k % 4) * TAU / 4.0 + t * 4.2 + rng.randfn(0.0, 0.13 if k % 3 else 0.34)
  if k % 7 == 0:
   r = absf(rng.randfn(0.0, 4.6))
   ang = rng.randf() * TAU
  var tall = 0.3 + 0.016 * r + 2.1 * exp(-r / 3.6)
  var warm = clampf(1.25 * exp(-r / 10.0) + 0.25 * rng.randf(), 0.0, 1.0)
  var col = [Color("8fb4ff"), Color("b9d2ff"), Color("ffffff"), Color("ffd9a8"), Color("ff9f7a")][mini(4, int(pow(rng.randf(), 1.6) * 5.0))].lerp(Color("ffcf94"), warm)
  return [Vector3(cos(ang) * r, rng.randfn(0.0, tall), sin(ang) * r), 0.25 + pow(rng.randf(), 9.0) * 1.7, Color(col, 0.12 + 0.3 * rng.randf())]))
 add_child(suns(rng, 1500, 0.3, func(_k):
  var v = Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized() * (8.0 + 62.0 * pow(rng.randf(), 1.4))
  return [v, 0.3 + 0.7 * rng.randf(), Color(Color("ffe2bd"), 0.12 + 0.3 * rng.randf())]))
 # Star nurseries hang as rosy clouds just off the plane.
 add_child(suns(rng, 420, 1.9, func(k):
  var t = 0.18 + 0.8 * rng.randf()
  var ang = (k % 4) * TAU / 4.0 + t * 4.2 + rng.randfn(0.0, 0.07)
  var r = t * 48.0
  return [Vector3(cos(ang) * r, rng.randfn(0.0, 0.4), sin(ang) * r), 0.4 + 1.1 * rng.randf(), Color([Color("ff4f86"), Color("ff7aa8"), Color("5fd8e0"), Color("7f8cff")][rng.randi() % 4], 0.04 + 0.07 * rng.randf())]))
 # Old globular clusters circle the whole.
 add_child(suns(rng, 26 * 60, 0.24, func(k):
  if k % 60 == 0: old = Vector3(rng.randfn(), rng.randfn() * 0.8, rng.randfn()).normalized() * rng.randf_range(12.0, 44.0)
  var v = Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.32 * pow(rng.randf(), 0.7)
  return [old + v, 0.4 + 0.7 * rng.randf(), Color(Color("ffdca6"), 0.5)]))

func refresh():
 for c in moving.get_children(): c.queue_free()
 if sim == null or galaxy == null: return
 crew = {}
 pins()
 var f = sim.p
 var R = sim.Realms
 var r = R.state(f)
 var tone = Color(sim.CIVS[f.civ][7])
 var home = galaxy.systems[galaxy.home].pos / 1000.0
 var here = func(k): return seat_of(k) != null
 var at = func(k): return seat_of(k)
 var mark = func(k, icon_, col, up = 60, size = 0.0003):
  var s = badge(icon_, col, size, up)
  s.position = at.call(k)
  moving.add_child(s)
 var st = f.get("stars", {})
 # What can be claimed from here.
 for k in [galaxy.systems[galaxy.home].name] + r.built.keys().filter(func(k): return "Relay" in r.built[k]):
  if not here.call(k): continue
  var reach = sheet(ring(), R.REACH / 1000.0 * 2.0 / 0.9, Vector3.ZERO, Color(tone, 0.35))
  reach.position = at.call(k)
  moving.add_child(reach)
 for k in r.claims: 
  if not here.call(k): continue
  var own = flare(2.6, Color(tone, 0.9), ring())
  own.position = at.call(k)
  moving.add_child(own)
  own.add_child(title(k, tone.lightened(0.4), 16, -32))
 for k in st.get("colonies", {}): if here.call(k): mark.call(k, sim.Emblems.of("Settler"), Color("7deedb"), -60)
 for k in r.built:
  if not here.call(k): continue
  # Everything built stands there in full, small beside the star and in a ring round it, and has its sign as well.
  var great = r.built[k].filter(func(b): return R.STRUCTURES.has(b) and b not in ["Ringworld", "Stellar engine"])
  for j in great.size():
   var m = named(craft(Shipwright.WORKS.get(great[j], Shipwright.PARTS.get(great[j], "station")), tone), great[j])
   # Clear of the glare of a black hole.
   m.position = at.call(k) + Vector3(0, 0.1, -2.2 if galaxy.systems[galaxy.find(k)].kind == "Black hole" else -0.95 - 0.12 * int(j / 6.0)).rotated(Vector3.UP, 2.2 + j * TAU / maxf(3.0, minf(6.0, great.size())) + 0.5 * int(j / 6.0)) * (1.0 if great[j] != "Star shield" else 0.0)
   m.scale = Vector3.ONE * (0.42 if great[j] in R.WONDERS else (0.32 if great[j] in ["Star gate", "Star shield"] else 0.2))
   moving.add_child(m)
  for j in r.built[k].size(): if R.STRUCTURES.has(r.built[k][j]): mark.call(k, sim.Emblems.of(R.STRUCTURES[r.built[k][j]][7]), tone.lightened(0.4), 60 + 70 * j, 0.00026)
 for k in r.raid:
  if not here.call(k): continue
  var red = flare(3.6, Color(1.0, 0.25, 0.15, 0.9), ring())
  red.position = at.call(k)
  moving.add_child(red)
  mark.call(k, "../production/rebel", Color("ff7a5a"), 120)
 for w in r.work: if R.PROJECTS[w.kind][0] == "stellar" and here.call(w.place): mark.call(w.place, sim.Emblems.of(w.kind), Color("ffdc78"), 60)
 for v in st.get("voyages", []): if here.call(v.target) and gal == "Home galaxy": moving.add_child(lane(home, at.call(v.target), Color("ffdc78"), 0.5))
 var all = []
 for o in sim.players: if o.id == f.id or o.has("realm"): for s in R.state(o).fleet: if s.scale == "stellar" and (o.id == f.id or f.stars.probed.has(s.at)): all.append([o, s])
 var heap = {}
 for e in all:
  var s = e[1]
  tone = Color(sim.CIVS[e[0].civ][7])
  var ship = craft(craft_kind(s.unit.kind), tone)
  crew[s.unit.uid] = ship
  ship.scale = Vector3.ONE * 0.3
  moving.add_child(ship)
  ship.add_child(badge(sim.Emblems.of(s.unit.kind), tone.lightened(0.4), 0.0003, 70))
  heap[s.at] = heap.get(s.at, 0) + 1
  # A merchant bound for another galaxy is last seen leaving home.
  if not here.call(s.at) and not (s.to and here.call(s.to)):
   ship.visible = false
   continue
  if not here.call(s.at) or s.to and not here.call(s.to):
   ship.position = at.call(s.at if here.call(s.at) else s.to) + Vector3(0, 1.8, 0)
   continue
  ship.position = at.call(s.at) + Vector3(0.5 * (heap[s.at] - 1), 0.6, 0)
  if s.to:
   var part = clampf((sim.turn - s.since) / maxf(1.0, s.due - s.since), 0.05, 0.95)
   ship.position = at.call(s.at).lerp(at.call(s.to), part) + Vector3(0, 0.6, 0)
   var burn = flare(0.9, Color(0.55, 0.85, 1.0, 0.95))
   burn.position = Vector3(0, 0, 0.6)
   ship.add_child(burn)
   ship.look_at(at.call(s.to) + Vector3(0, 0.6, 0))
   moving.add_child(lane(at.call(s.at), at.call(s.to), tone, part))
 # A thread of light joins every pair of gates that are next to each other.
 var doors = sim.Armada.gates(sim, f, "stellar").filter(func(k): return here.call(k))
 for j in range(1, doors.size()): moving.add_child(lane(at.call(doors[j - 1]), at.call(doors[j]), Color(0.45, 0.85, 1.0, 0.5), 1.0))
 folk()
 weather()

## The other powers: the stars they hold, free ports, the dens of corsairs and every ship of theirs in sight.
func folk():
 var F = sim.Starfolk
 var f = sim.p
 for name in F.ours(sim, "stellar"):
  if not F.known(sim, f, name): continue
  var e = F.row(sim, name)
  var tone = Color(e.color)
  for k in e.stars + ([e.seat] if e.kind != "empire" else []):
   var v = seat_of(k)
   if v == null: continue
   var own = flare(2.0, Color(tone, 0.8), ring())
   own.position = v
   moving.add_child(own)
   if k != e.seat: continue
   var base = named(craft("port" if e.kind == "port" else "starforge", tone), name)
   base.position = v + Vector3(0, 0, 0.7)
   base.scale = Vector3.ONE * 0.45
   moving.add_child(base)
   own.add_child(title(name, tone.lightened(0.3), 17, 40))
 strangers("stellar", seat_of, 0.3, 0.5, func(k): return f.stars.probed.has(k) or sim.Realms.stands(f, k) or sim.Realms.fleet_at(f, "stellar", k))

## Storms, plagues and dying stars, and the marvels that have been seen.
func weather():
 var W = sim.Tempests
 for e in W.all(sim):
  var v = seat_of(e.place) if e.scale == "stellar" else null
  if v == null or not W.seen(sim, sim.p, e): continue
  var row = W.KINDS[e.kind]
  var m = flare(8.0 if e.kind == "Supernova" else (4.5 if W.raging(sim, e) else 2.4), Color(Color(row[10]), 0.75 if W.raging(sim, e) else 0.35))
  m.position = v
  moving.add_child(m)
  m.add_child(badge("../production/" + row[9], Color(row[10]), 0.0004, -80))
 for k in sim.Finds.marvels(sim):
  var v = seat_of(k)
  if v == null or not sim.p.stars.probed.has(k): continue
  var row = sim.Finds.MARVELS[sim.Finds.marvel(sim, k)]
  var s = badge("../production/" + row[3], Color(row[4]), 0.00034, -110)
  s.position = v
  moving.add_child(s)
  s.add_child(title(sim.Finds.marvel(sim, k), Color(row[4]).lightened(0.2), 14, -50))

## The wonders keep their names, so that the camera can find them when they are raised.
func named(node, k):
 node.set_meta("wonder", k)
 return node

func lane(a, b, col, part):
 var pts = []
 for k in 41: pts.append(a.lerp(b, k / 40.0) + Vector3(0, sin(k / 40.0 * PI) * a.distance_to(b) * 0.06, 0))
 return course(pts, col, part)

func _process(delta):
 if not visible or galaxy == null: return
 follow(delta)

func follow(delta):
 aim(delta, nodes[selected].position if selected and nodes.has(selected) else Vector3.ZERO)
 mark_ship(1.6)
 marker.visible = selected != "" and nodes.has(selected) and not plain
 if marker.visible:
  marker.position = nodes[selected].position
  marker.scale = Vector3.ONE * maxf(1.4, eased * 0.075)
 # Names stand beside the systems near the one in hand, and beside every one that means something to you.
 if plain: return
 for k in tags:
  var near = nodes[k].position.distance_to(middle) < clampf(eased * 0.24, 4.0, 13.0)
  tags[k][0].visible = near or tags[k][1] or k == selected

func strike(place, _down = false):
 if nodes.has(place): fight(nodes[place].position, 1.6)

## Every system carries a mark that keeps its size on the screen: a bright core in the colour of its star, and a ring
## that says whose it is, whether anyone has looked at it and whether anything could live there.
var tags = {}
func pins():
 tags = {}
 var f = sim.p
 var r = sim.Realms.state(f)
 var home = galaxy.systems[galaxy.home].name
 for sys in galaxy.inside(gal):
  var k = sys.name
  var seen = f.stars.probed.has(k) or k == home
  var own = sim.Realms.held(sim, f, k)
  var q = sim.Aliens.of(sim, k) if seen else null
  var rival = null
  for o in sim.players: if o.id != f.id and o.has("realm") and (o.realm.claims.has(k) or o.get("stars", {}).get("colonies", {}).has(k)): rival = o
  var tint = Color("8fa3b5")
  for c in galaxy.CLASSES: if c[0] == sys.cls: tint = Color(c[1])
  if sys.cls == "": tint = Color("c9a6ff")
  var core = badge_of(spot(), tint, 0.00046 if seen else 0.00036)
  core.position = at_star(sys)
  moving.add_child(core)
  var edge = Color("7deedb") if own else (Color(sim.CIVS[rival.civ][7]) if rival else (Color(q.color) if q else (Color("9be87a") if seen and sys.habitable > 0 else (Color(0.85, 0.92, 1.0, 0.75) if seen else Color(0.72, 0.84, 1.0, 0.8)))))
  var rim = badge_of(ring(), edge, 0.0002 if own or q or rival else (0.000165 if seen else 0.00013))
  rim.position = core.position
  moving.add_child(rim)
  var tag = title(k, edge.lightened(0.35) if own or q or rival else Color("d9e4ee"), 17 if own or q else 14, -26)
  tag.position = core.position
  tag.visible = false
  moving.add_child(tag)
  if k != home: tags[k] = [tag, own or q != null or rival != null]

## Any click near a system finds it: the nearest one within reach of the pointer.
func pick(pt):
 var best = ""
 var dist = 60.0
 for k in nodes:
  var w = nodes[k].global_position
  if k.begins_with("_") or cam.is_position_behind(w): continue
  var d = cam.unproject_position(w).distance_to(pt)
  if d < dist:
   dist = d
   best = k
 return best
