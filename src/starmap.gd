extends "res://src/spacescape.gd"
## The home galaxy. One unit is a thousand light years. Claims, relays, raids, fleets and works stand where they are.
var galaxy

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

func build(g, s):
 galaxy = g
 sim = s
 wipe()
 backdrop(preload("res://art/deepfield.jpg"), 0.35)
 add_child(sheet(preload("res://art/space/galaxy.webp"), 120.0, Vector3.ZERO, Color(0.72, 0.72, 0.72)))
 add_child(flare(17.0, Color(1.0, 0.8, 0.5, 0.3)))
 # A haze of suns that gives the disc its thickness.
 var rng = RandomNumberGenerator.new()
 rng.seed = 5
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 var quad = QuadMesh.new()
 quad.size = Vector2.ONE * 0.5
 mm.mesh = quad
 mm.instance_count = 5200
 for k in 5200:
  var t = rng.randf_range(0.02, 1.0)
  var ang = (k % 4) * TAU / 4.0 + t * 4.2 + rng.randfn(0.0, 0.24)
  var r = t * 50.0 + rng.randfn(0.0, 1.4)
  if k % 6 == 0:
   r = absf(rng.randfn(0.0, 5.0))
   ang = rng.randf() * TAU
  var thick = 0.7 + 3.0 * exp(-r / 5.0)
  mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * (0.35 + pow(rng.randf(), 6.0) * 2.2)), Vector3(cos(ang) * r, rng.randfn(0.0, thick * 0.5), sin(ang) * r)))
  mm.set_instance_color(k, Color("9fbcff").lerp(Color("ffd9a8"), clampf(rng.randf() * 0.7 + 0.6 * exp(-r / 9.0), 0.0, 1.0)))
 var haze = MultiMeshInstance3D.new()
 haze.multimesh = mm
 var hm = flare(1.0, Color(1, 1, 1, 0.8)).material_override
 hm.vertex_color_use_as_albedo = true
 haze.material_override = hm
 add_child(haze)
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
 refresh()

func refresh():
 for c in moving.get_children(): c.queue_free()
 if sim == null or galaxy == null: return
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
 for s in r.fleet:
  if s.scale != "stellar": continue
  var ship = craft(craft_kind(s.unit.kind), tone)
  ship.scale = Vector3.ONE * 0.9
  moving.add_child(ship)
  ship.add_child(badge(sim.Emblems.of(s.unit.kind), tone.lightened(0.4), 0.0003, 70))
  ship.position = at.call(s.at) + Vector3(0, 0.9, 0)
  if s.to:
   var part = clampf((sim.turn - s.since) / maxf(1.0, s.due - s.since), 0.05, 0.95)
   ship.position = at.call(s.at).lerp(at.call(s.to), part) + Vector3(0, 0.6, 0)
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
 var near = clampf(1.0 - (distance - 18.0) / 60.0, 0.0, 1.0)
 aim(delta, nodes[selected].position * near if selected and nodes.has(selected) else Vector3.ZERO)
 marker.visible = selected != "" and nodes.has(selected)
 if marker.visible:
  marker.position = nodes[selected].position
  marker.scale = Vector3.ONE * maxf(1.4, eased * 0.055)
