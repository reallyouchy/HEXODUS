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

func sheet(tex, size, tilt = Vector3.ZERO, col = Color.WHITE):
 var m = MeshInstance3D.new()
 var q = PlaneMesh.new()
 q.size = Vector2.ONE * size
 m.mesh = q
 var mat = StandardMaterial3D.new()
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
 mat.cull_mode = BaseMaterial3D.CULL_DISABLED
 mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
 mat.albedo_texture = tex
 mat.albedo_color = col
 m.material_override = mat
 m.rotation = tilt
 return m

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

func build(g, s):
 galaxy = g
 sim = s
 wipe()
 backdrop(preload("res://art/deepfield.jpg"), 0.14)
 cam.environment.background_energy_multiplier = 0.5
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
 var rng = RandomNumberGenerator.new()
 rng.seed = 5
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
 for q in galaxy.polities:
  if not q.has("home"): continue
  var i = q.home if q.home is int else galaxy.find(q.home)
  if i >= 0 and i < galaxy.systems.size() and sim.ties.contacts(sim.p).has(q.name):
   var orb = flare(q.sphere / 450.0, Color(Color(q.color), 0.16))
   orb.position = galaxy.systems[i].pos / 1000.0
   add_child(orb)
   var name = title(q.name, Color(q.color), 20, 34)
   orb.add_child(name)
 for sys in galaxy.systems:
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
  n.position = sys.pos / 1000.0
  add_child(n)
  nodes[sys.name] = n
  if sys.name == "Home":
   n.add_child(flare(2.4, Color(0.4, 0.95, 0.82), ring()))
   n.add_child(title("Home", Color("7deedb"), 24, -36))
   for c in n.get_children(): c.visible = not plain
 plain = plain
 refresh()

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
 var at = func(k): return galaxy.systems[galaxy.find(k)].pos / 1000.0
 var mark = func(k, icon_, col, up = 60, size = 0.0003):
  var s = badge(icon_, col, size, up)
  s.position = at.call(k)
  moving.add_child(s)
 var st = f.get("stars", {})
 # What can be claimed from here.
 for k in [galaxy.systems[galaxy.home].name] + r.built.keys().filter(func(k): return "Relay" in r.built[k]):
  if galaxy.find(k) < 0: continue
  var reach = sheet(ring(), R.REACH / 1000.0 * 2.0 / 0.9, Vector3.ZERO, Color(tone, 0.35))
  reach.position = at.call(k)
  moving.add_child(reach)
 for k in r.claims: 
  var own = flare(2.6, Color(tone, 0.9), ring())
  own.position = at.call(k)
  moving.add_child(own)
  own.add_child(title(k, tone.lightened(0.4), 16, -32))
 for k in st.get("colonies", {}): mark.call(k, sim.Emblems.of("Settler"), Color("7deedb"), -60)
 for k in r.built:
  if galaxy.find(k) < 0: continue
  for j in r.built[k].size(): mark.call(k, sim.Emblems.of(R.STRUCTURES[r.built[k][j]][7]), tone.lightened(0.4), 60 + 70 * j, 0.00026)
 for k in r.raid:
  if galaxy.find(k) < 0: continue
  var red = flare(3.6, Color(1.0, 0.25, 0.15, 0.9), ring())
  red.position = at.call(k)
  moving.add_child(red)
  mark.call(k, "../production/rebel", Color("ff7a5a"), 120)
 for w in r.work: if R.PROJECTS[w.kind][0] == "stellar" and galaxy.find(w.place) >= 0: mark.call(w.place, sim.Emblems.of(w.kind), Color("ffdc78"), 60)
 for v in st.get("voyages", []): if galaxy.find(v.target) >= 0: moving.add_child(lane(home, at.call(v.target), Color("ffdc78"), 0.5))
 var all = []
 for o in sim.players: if o.id == f.id or o.has("realm"): for s in R.state(o).fleet: if s.scale == "stellar" and (o.id == f.id or f.stars.probed.has(s.at)): all.append([o, s])
 var heap = {}
 for e in all:
  var s = e[1]
  tone = Color(sim.CIVS[e[0].civ][7])
  var ship = craft(craft_kind(s.unit.kind), tone)
  crew[s.unit.uid] = ship
  ship.scale = Vector3.ONE * 0.9
  moving.add_child(ship)
  ship.add_child(badge(sim.Emblems.of(s.unit.kind), tone.lightened(0.4), 0.0003, 70))
  heap[s.at] = heap.get(s.at, 0) + 1
  # A merchant bound for another galaxy is last seen leaving home.
  if galaxy.find(s.at) < 0 or s.to and galaxy.find(s.to) < 0:
   ship.position = at.call(galaxy.systems[galaxy.home].name) + Vector3(0, 1.8, 0)
   continue
  ship.position = at.call(s.at) + Vector3(0.9 * (heap[s.at] - 1), 0.9, 0)
  if s.to:
   var part = clampf((sim.turn - s.since) / maxf(1.0, s.due - s.since), 0.05, 0.95)
   ship.position = at.call(s.at).lerp(at.call(s.to), part) + Vector3(0, 0.6, 0)
   var burn = flare(0.9, Color(0.55, 0.85, 1.0, 0.95))
   burn.position = Vector3(0, 0, 0.6)
   ship.add_child(burn)
   ship.look_at(at.call(s.to) + Vector3(0, 0.6, 0))
   moving.add_child(lane(at.call(s.at), at.call(s.to), tone, part))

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
 for sys in galaxy.systems:
  var k = sys.name
  var seen = f.stars.probed.has(k) or k == home
  var own = sim.Realms.held(sim, f, k)
  var q = sim.Aliens.of(sim, k) if seen else null
  var rival = null
  for o in sim.players: if o.id != f.id and o.has("realm") and o.realm.claims.has(k): rival = o
  var tint = Color("8fa3b5")
  for c in galaxy.CLASSES: if c[0] == sys.cls: tint = Color(c[1])
  if sys.cls == "": tint = Color("c9a6ff")
  var core = badge_of(spot(), tint, 0.00046 if seen else 0.00036)
  core.position = sys.pos / 1000.0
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

func badge_of(tex, col, size):
 var s = Sprite3D.new()
 s.texture = tex
 s.modulate = col
 s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 s.fixed_size = true
 s.pixel_size = size
 s.no_depth_test = true
 s.render_priority = 10
 return s
