extends Node3D
## 3D strategic map of the galaxy. One unit is a thousand light years.
var galaxy
var sim
var cam = Camera3D.new()
var yaw = 0.9
var pitch = 0.95
var distance = 90.0
var nodes = {}
var selected = ""
var marker = MeshInstance3D.new()
var lanes = Node3D.new()

func _ready():
 add_child(cam)
 cam.fov = 45.0
 cam.far = 600.0
 add_child(lanes)
 var ring = TorusMesh.new()
 ring.inner_radius = 0.9
 ring.outer_radius = 1.05
 marker.mesh = ring
 var mm = StandardMaterial3D.new()
 mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mm.albedo_color = Color("ffdc78")
 marker.material_override = mm
 add_child(marker)

func dot(r, col, alpha = 1.0):
 var m = MeshInstance3D.new()
 var s = SphereMesh.new()
 s.radius = r
 s.height = r * 2
 s.radial_segments = 12
 s.rings = 6
 m.mesh = s
 var mat = StandardMaterial3D.new()
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color = Color(col, alpha)
 if alpha < 1.0:
  mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
  mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
 m.material_override = mat
 return m

func build(g, s):
 galaxy = g
 sim = s
 for k in nodes: nodes[k].queue_free()
 nodes.clear()
 for old in get_children():
  if old is WorldEnvironment: old.queue_free()
 var env = WorldEnvironment.new()
 var e = Environment.new()
 e.background_mode = Environment.BG_SKY
 e.sky = Sky.new()
 var pano = PanoramaSkyMaterial.new()
 pano.panorama = preload("res://art/deepfield.jpg")
 e.sky.sky_material = pano
 env.environment = e
 add_child(env)
 nodes["_core"] = dot(7.0, Color("ffe2b0"), 0.22)
 add_child(nodes["_core"])
 var rng = RandomNumberGenerator.new()
 rng.seed = 5
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 var quad = SphereMesh.new()
 quad.radius = 0.12
 quad.height = 0.24
 quad.radial_segments = 4
 quad.rings = 2
 mm.mesh = quad
 mm.instance_count = 2400
 for k in 2400:
  var arm = k % 4
  var t = rng.randf_range(0.05, 1.0)
  var ang = arm * TAU / 4.0 + t * 4.2 + rng.randf_range(-0.4, 0.4)
  var r = t * 50.0 + rng.randf_range(-2.0, 2.0)
  mm.set_instance_transform(k, Transform3D(Basis(), Vector3(cos(ang) * r, rng.randf_range(-1.0, 1.0) * (1.0 - t * 0.7), sin(ang) * r)))
  mm.set_instance_color(k, Color("a9c4ff").lerp(Color("ffd9a8"), rng.randf()))
 var haze = MultiMeshInstance3D.new()
 haze.multimesh = mm
 var hm = StandardMaterial3D.new()
 hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 hm.vertex_color_use_as_albedo = true
 hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 hm.albedo_color = Color(1, 1, 1, 0.45)
 haze.material_override = hm
 add_child(haze)
 nodes["_haze"] = haze
 for sys in galaxy.systems:
  var col = Color("ffe9c4")
  for c in galaxy.CLASSES:
   if c[0] == sys.cls: col = Color(c[1])
  var size = 0.32
  var n
  match sys.kind:
   "Black hole":
    n = dot(0.9, Color("120a1a"))
    var glow = dot(1.6, Color("ff9a5a"), 0.35)
    n.add_child(glow)
   "Nebula":
    n = dot(2.2, Color("c48cff"), 0.25)
   "Neutron star": n = dot(0.22, Color("bfe9ff"))
   "Star cluster":
    n = dot(0.5, Color("fff2d2"), 0.6)
   _: n = dot(size * (1.3 if sys.kind == "Binary" else 1.0), col)
  if sys.name == "Home":
   n.free()
   n = dot(0.55, Color("67d8c4"))
  n.position = sys.pos / 1000.0
  add_child(n)
  nodes[sys.name] = n
 refresh()

func refresh():
 for c in lanes.get_children(): c.queue_free()
 if sim == null or galaxy == null: return
 var home = galaxy.systems[galaxy.home].pos / 1000.0
 var st = sim.p.get("stars", {})
 var targets = []
 for v in st.get("voyages", []): targets.append([v.target, Color("ffdc78")])
 for c in st.get("colonies", {}): targets.append([c, Color("67d8c4")])
 for t in targets:
  var i = galaxy.find(t[0])
  if i < 0: continue
  var im = ImmediateMesh.new()
  im.surface_begin(Mesh.PRIMITIVE_LINES)
  im.surface_add_vertex(home)
  im.surface_add_vertex(galaxy.systems[i].pos / 1000.0)
  im.surface_end()
  var m = MeshInstance3D.new()
  m.mesh = im
  var mat = StandardMaterial3D.new()
  mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.albedo_color = t[1]
  m.material_override = mat
  lanes.add_child(m)

func _process(_delta):
 if not visible or galaxy == null: return
 cam.position = Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch)) * distance
 cam.look_at(Vector3.ZERO)
 if selected and nodes.has(selected):
  marker.visible = true
  marker.position = nodes[selected].position
  marker.look_at(cam.global_position)
  marker.rotate_object_local(Vector3.RIGHT, PI * 0.5)
 else: marker.visible = false

func drag(rel):
 yaw += rel.x * 0.006
 pitch = clamp(pitch + rel.y * 0.005, 0.12, 1.5)

func zoom(step):
 distance = clamp(distance * step, 10.0, 200.0)

func pick(pt):
 var best = ""
 var dist = 24.0
 for k in nodes:
  if k.begins_with("_"): continue
  var w = nodes[k].global_position
  if cam.is_position_behind(w): continue
  var d = cam.unproject_position(w).distance_to(pt)
  if d < dist:
   dist = d
   best = k
 return best
