extends Node3D
## 3D strategic map of the home star system. Distances use a square-root scale so the
## inner worlds and the outer giants fit on one screen; motion follows the turn clock.
var system
var sim
var cam = Camera3D.new()
var yaw = 0.6
var pitch = 0.72
var distance = 46.0
var nodes = {}
var orbit_mat = StandardMaterial3D.new()
var selected = ""
var marker = MeshInstance3D.new()
var flights = Node3D.new()
var drift = 0.0

func scale_au(a):
 return 4.6 * sqrt(a)

func _ready():
 add_child(cam)
 cam.fov = 42.0
 cam.far = 400.0
 orbit_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 orbit_mat.albedo_color = Color(0.55, 0.7, 0.9, 0.35)
 orbit_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 add_child(flights)
 var ring = TorusMesh.new()
 ring.inner_radius = 0.55
 ring.outer_radius = 0.62
 marker.mesh = ring
 var mm = StandardMaterial3D.new()
 mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mm.albedo_color = Color("ffdc78")
 marker.material_override = mm
 add_child(marker)

func sphere(r, col, glow = 0.0):
 var m = MeshInstance3D.new()
 var s = SphereMesh.new()
 s.radius = r
 s.height = r * 2
 s.radial_segments = 28
 s.rings = 14
 m.mesh = s
 var mat = StandardMaterial3D.new()
 mat.albedo_color = col
 mat.roughness = 0.85
 if glow > 0:
  mat.emission_enabled = true
  mat.emission = col
  mat.emission_energy_multiplier = glow
 m.material_override = mat
 return m

func circle(r, ecc = 0.0):
 var im = ImmediateMesh.new()
 im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
 for k in 129:
  var t = TAU * k / 128.0
  var rr = r
  if ecc > 0: rr = r * (1.0 - ecc * ecc) / (1.0 + ecc * cos(t))
  im.surface_add_vertex(Vector3(cos(t) * rr, 0, sin(t) * rr))
 im.surface_end()
 var m = MeshInstance3D.new()
 m.mesh = im
 m.material_override = orbit_mat
 return m

func build(sys, s):
 system = sys
 sim = s
 for k in nodes: nodes[k].queue_free()
 nodes.clear()
 var sun = sphere(1.6, Color("ffd98a"), 3.0)
 add_child(sun)
 nodes["Star"] = sun
 var light = OmniLight3D.new()
 light.omni_range = 260.0
 light.light_energy = 2.2
 light.omni_attenuation = 0.2
 sun.add_child(light)
 var env = WorldEnvironment.new()
 var e = Environment.new()
 e.background_mode = Environment.BG_SKY
 e.sky = Sky.new()
 var pano = ShaderMaterial.new()
 pano.shader = preload("res://art/stars.gdshader")
 e.sky.sky_material = pano
 e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color = Color("3a4a66")
 e.ambient_light_energy = 0.6
 env.environment = e
 sun.add_child(env)
 for b in system.bodies:
  if b.kind == "Belt":
   var mm = MultiMesh.new()
   mm.transform_format = MultiMesh.TRANSFORM_3D
   var rock = SphereMesh.new()
   rock.radius = 0.07
   rock.height = 0.14
   rock.radial_segments = 6
   rock.rings = 3
   mm.mesh = rock
   mm.instance_count = 260
   var rng = RandomNumberGenerator.new()
   rng.seed = 11
   for k in 260:
    var t = rng.randf() * TAU
    var r = scale_au(b.a * rng.randf_range(0.86, 1.14))
    mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * rng.randf_range(0.5, 1.6)), Vector3(cos(t) * r, rng.randf_range(-0.25, 0.25), sin(t) * r)))
   var inst = MultiMeshInstance3D.new()
   inst.multimesh = mm
   var rm = StandardMaterial3D.new()
   rm.albedo_color = Color(system.KINDS.Belt)
   inst.material_override = rm
   add_child(inst)
   nodes[b.name] = inst
   add_child(circle(scale_au(b.a)))
   continue
  var col = Color(system.KINDS[b.kind])
  if b.home: col = Color("3f8fd6")
  var m = sphere(max(0.18, b.radius), col, 0.15 if b.kind == "Comet" else 0.0)
  add_child(m)
  nodes[b.name] = m
  add_child(circle(scale_au(b.a) if not b.has("ecc") else scale_au(b.a), b.get("ecc", 0.0)))
  if b.kind == "Gas giant" and b.name == "Ochre":
   var ring = MeshInstance3D.new()
   var t = TorusMesh.new()
   t.inner_radius = b.radius * 1.3
   t.outer_radius = b.radius * 1.9
   ring.mesh = t
   ring.scale = Vector3(1, 0.04, 1)
   var rmat = StandardMaterial3D.new()
   rmat.albedo_color = Color("cdb48a")
   ring.material_override = rmat
   m.add_child(ring)
  if b.kind == "Comet":
   var tail = MeshInstance3D.new()
   var cone = CylinderMesh.new()
   cone.top_radius = 0.0
   cone.bottom_radius = 0.28
   cone.height = 3.0
   tail.mesh = cone
   var tm = StandardMaterial3D.new()
   tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
   tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
   tm.albedo_color = Color(0.8, 0.92, 1.0, 0.35)
   tail.material_override = tm
   tail.name = "Tail"
   m.add_child(tail)
  for moon in b.moons:
   var mn = sphere(max(0.08, moon.radius), Color(system.KINDS.Moon))
   m.add_child(mn)
   nodes[moon.name] = mn
 place(0.0)

func body_pos(b, turn):
 if b.kind == "Belt": return Vector3(scale_au(b.a), 0, 0)
 var p = system.position(b, turn)
 var r = p.length()
 var d = scale_au(r)
 var dir = p.normalized() if r > 0 else Vector2.RIGHT
 return Vector3(dir.x * d, 0, dir.y * d)

func place(extra):
 var turn = float(sim.turn) + extra
 for b in system.bodies:
  if b.kind == "Belt": continue
  var n = nodes[b.name]
  n.position = body_pos(b, turn)
  if b.kind == "Comet":
   var tail = n.get_node("Tail")
   var away = n.position.normalized()
   tail.position = away * 1.6
   tail.basis = Basis(Quaternion(Vector3.DOWN, away))
  for moon in b.moons:
   var t = moon.phase + TAU * turn / moon.period
   nodes[moon.name].position = Vector3(cos(t), 0, sin(t)) * moon.r
 if selected and nodes.has(selected):
  marker.visible = true
  marker.global_position = nodes[selected].global_position
  marker.scale = Vector3.ONE * max(1.0, (system.find(selected).radius if system.find(selected) else 0.5) * 2.2)
 else: marker.visible = false
 for c in flights.get_children(): c.queue_free()
 var home = system.bodies[2]
 for mission in sim.p.get("space", {}).get("missions", []):
  var target = system.find(mission.target)
  var host = system.parent_of(mission.target)
  if host: target = host
  if target == null: continue
  var start = mission.launched
  var span = max(1.0, mission.arrive - start)
  var f = clamp((turn - start) / span, 0.0, 1.0)
  var a = body_pos(home, start)
  var b2 = body_pos(target, mission.arrive)
  var dot = sphere(0.12, Color("ffdc78"), 2.0)
  flights.add_child(dot)
  dot.position = a.lerp(b2, f) + Vector3(0, sin(f * PI) * 2.0, 0)

func _process(delta):
 if not visible or system == null: return
 drift += delta * 0.08
 place(fmod(drift, 1.0))
 cam.position = Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch)) * distance
 cam.look_at(Vector3.ZERO)

func drag(rel):
 yaw += rel.x * 0.006
 pitch = clamp(pitch + rel.y * 0.005, 0.12, 1.45)

func zoom(step):
 distance = clamp(distance * step, 12.0, 120.0)

func pick(pt):
 var best = ""
 var dist = 36.0
 for k in nodes:
  if k == "Star" or not nodes[k] is MeshInstance3D: continue
  var w = nodes[k].global_position
  if cam.is_position_behind(w): continue
  var d = cam.unproject_position(w).distance_to(pt)
  if d < dist:
   dist = d
   best = k
 for b in system.bodies:
  if b.kind == "Belt" and best == "":
   var c = cam.unproject_position(Vector3.ZERO)
   var r = cam.unproject_position(Vector3(scale_au(b.a), 0, 0)).distance_to(c)
   if abs(pt.distance_to(c) - r) < 14: best = b.name
 return best
