extends Node3D
## What the three maps beyond the planet share: a camera that eases onto its subject, glows, names, craft and paths.
var sim
var cam = Camera3D.new()
var yaw = 0.6
var pitch = 0.72
var distance = 46.0
var eased = 46.0
var middle = Vector3.ZERO
var nodes = {}
var labels = {}
var selected = ""
var turn_to = null
var marker
var moving = Node3D.new()
var bounds = [1.2, 150.0]
static var spot_tex
static var ring_tex
static var skins = {}

func _ready():
 add_child(cam)
 cam.fov = 42.0
 cam.near = 0.02
 cam.far = 900.0
 add_child(moving)
 marker = flare(1.0, Color(1.0, 0.86, 0.47), ring())
 marker.sorting_offset = 50.0
 add_child(marker)

static func spot():
 if not spot_tex:
  spot_tex = GradientTexture2D.new()
  spot_tex.fill = GradientTexture2D.FILL_RADIAL
  spot_tex.fill_from = Vector2(0.5, 0.5)
  spot_tex.fill_to = Vector2(0.5, 0.0)
  spot_tex.width = 128
  spot_tex.height = 128
  var g = Gradient.new()
  g.offsets = PackedFloat32Array([0.0, 0.06, 0.18, 0.45, 1.0])
  g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.3), Color(1, 1, 1, 0.07), Color(1, 1, 1, 0)])
  spot_tex.gradient = g
 return spot_tex

static func ring():
 if not ring_tex:
  ring_tex = GradientTexture2D.new()
  ring_tex.fill = GradientTexture2D.FILL_RADIAL
  ring_tex.fill_from = Vector2(0.5, 0.5)
  ring_tex.fill_to = Vector2(0.5, 0.0)
  ring_tex.width = 256
  ring_tex.height = 256
  var g = Gradient.new()
  g.offsets = PackedFloat32Array([0.0, 0.8, 0.885, 0.9, 0.915, 1.0])
  g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.3), Color.WHITE, Color(1, 1, 1, 0.3), Color(1, 1, 1, 0)])
  ring_tex.gradient = g
 return ring_tex

## A soft light that always faces the camera.
func flare(size, col, tex = null, plain = false):
 var m = MeshInstance3D.new()
 var q = QuadMesh.new()
 q.size = Vector2.ONE * size
 m.mesh = q
 m.material_override = glow(col, tex, plain)
 m.cast_shadow = 0
 return m

func glow(col, tex = null, plain = false):
 var mat = StandardMaterial3D.new()
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 if not plain: mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
 mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
 mat.billboard_keep_scale = true
 mat.albedo_texture = tex if tex else spot()
 mat.albedo_color = col
 mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
 return mat

func title(words, col = Color("ffe9b6"), size = 26, up = 0.0):
 var l = Label3D.new()
 l.text = words
 l.font = preload("res://art/Cinzel.ttf")
 l.font_size = size
 l.outline_size = 8
 l.modulate = col
 l.outline_modulate = Color(0.02, 0.05, 0.08, 0.85)
 l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 l.fixed_size = true
 l.pixel_size = 0.00062
 l.no_depth_test = true
 l.offset = Vector2(0, up)
 l.render_priority = 20
 l.outline_render_priority = 19
 return l

## An icon of the interface, standing in space.
func badge(path, col, size = 0.00034, up = 0.0):
 var s = Sprite3D.new()
 s.texture = load("res://art/icons/%s.svg" % path)
 s.modulate = col
 s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 s.fixed_size = true
 s.pixel_size = size
 s.no_depth_test = true
 s.offset = Vector2(0, up)
 s.render_priority = 18
 return s

func skin(col, metal = 0.6, glow = 0.0):
 var key = [col, metal, glow]
 if not skins.has(key):
  var mat = StandardMaterial3D.new()
  mat.albedo_color = col
  mat.metallic = metal
  mat.roughness = 0.45
  if glow:
   mat.emission_enabled = true
   mat.emission = col
   mat.emission_energy_multiplier = glow
  skins[key] = mat
 return skins[key]

func part(parent, mesh, mat, at = Vector3.ZERO, turn = Vector3.ZERO):
 var m = MeshInstance3D.new()
 m.mesh = mesh
 m.material_override = mat
 m.position = at
 m.rotation = turn
 parent.add_child(m)
 return m

func tube(r, h, r2 = -1.0):
 var c = CylinderMesh.new()
 c.bottom_radius = r
 c.top_radius = r if r2 < 0 else r2
 c.height = h
 c.radial_segments = 12
 c.rings = 1
 return c

func brick(v):
 var b = BoxMesh.new()
 b.size = v
 return b

func hoop(a, b):
 var t = TorusMesh.new()
 t.inner_radius = a
 t.outer_radius = b
 t.rings = 40
 t.ring_segments = 8
 return t

## Craft and works, all about one unit long, nose towards -Z.
func craft(kind, tone):
 var n = Node3D.new()
 var hull = skin(Color("d8dde2"))
 var dark = skin(Color("596572"))
 var gold = skin(Color("d2a64a"), 0.8)
 var panel = skin(Color("27468c"), 0.7)
 var lie = Vector3(PI / 2, 0, 0)
 match kind:
  "station":
   part(n, hoop(0.42, 0.5), hull)
   part(n, tube(0.09, 0.7), hull)
   for k in 4: part(n, tube(0.02, 0.84), dark, Vector3.ZERO, Vector3(PI / 2, k * PI / 4, 0))
   for s in [-1, 1]: part(n, brick(Vector3(0.9, 0.01, 0.2)), panel, Vector3(0, s * 0.42, 0))
   part(n, brick(Vector3(0.06, 0.06, 0.06)), skin(tone, 0.0, 2.0), Vector3(0, 0.38, 0))
  "collector":
   for x in 3:
    for y in 3: part(n, brick(Vector3(0.3, 0.3, 0.01)), panel, Vector3((x - 1) * 0.33, (y - 1) * 0.33, 0))
   part(n, tube(0.05, 0.3), gold, Vector3(0, 0, 0.12), lie)
  "gate":
   part(n, hoop(0.42, 0.52), dark, Vector3.ZERO, lie)
   part(n, hoop(0.4, 0.43), skin(Color("7deedb"), 0.0, 2.6), Vector3.ZERO, lie)
  "probe":
   part(n, brick(Vector3(0.24, 0.24, 0.3)), gold)
   part(n, tube(0.26, 0.09, 0.05), hull, Vector3(0, 0, -0.22), lie)
   for s in [-1, 1]: part(n, brick(Vector3(0.55, 0.01, 0.2)), panel, Vector3(s * 0.42, 0, 0))
  "interceptor", "corvette", "monitor", "skirmisher", "liner":
   # The same hulls that stand on the ground, turned to fly nose first and scaled to one length.
   var body = MeshInstance3D.new()
   body.mesh = hull_of({"interceptor": "Orbital interceptor", "corvette": "Escort corvette", "monitor": "Siege monitor", "skirmisher": "Phase skirmisher", "liner": "Heavy line ship"}[kind])
   var box = body.mesh.get_aabb()
   var k = 1.0 / maxf(box.size.z, box.size.x)
   body.transform = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * k), Vector3(0, 0, box.get_center().z * k))
   body.material_override = paint
   n.add_child(body)
   part(n, brick(Vector3(0.05, 0.02, 0.12)), skin(tone, 0.0, 2.0), Vector3(0, (box.end.y + 0.005) * k, 0.12))
  "warship":
   part(n, brick(Vector3(0.18, 0.14, 0.85)), dark)
   part(n, brick(Vector3(0.1, 0.12, 0.4)), hull, Vector3(0, 0.12, 0.1))
   for s in [-1, 1]:
    part(n, tube(0.06, 0.5), hull, Vector3(s * 0.2, -0.02, 0.24), lie)
    part(n, tube(0.05, 0.03), skin(Color("8fd8ff"), 0.0, 3.0), Vector3(s * 0.2, -0.02, 0.5), lie)
  _:
   part(n, tube(0.12, 0.5), hull, Vector3.ZERO, lie)
   part(n, tube(0.12, 0.2, 0.03), hull, Vector3(0, 0, -0.35), Vector3(-PI / 2, 0, 0))
   part(n, tube(0.14, 0.1, 0.07), dark, Vector3(0, 0, 0.3), Vector3(-PI / 2, 0, 0))
   part(n, tube(0.06, 0.03), skin(Color("8fd8ff"), 0.0, 3.0), Vector3(0, 0, 0.36), lie)
   for s in [-1, 1]: part(n, brick(Vector3(0.5, 0.01, 0.16)), panel, Vector3(s * 0.36, 0, 0.05))
 return n

var hulls = {}
var paint = null
func hull_of(name):
 if hulls.is_empty():
  var scene = preload("res://art/legion.glb").instantiate()
  for m in scene.get_children(): if m is MeshInstance3D: hulls[str(m.name)] = m.mesh
  scene.free()
  paint = StandardMaterial3D.new()
  paint.vertex_color_use_as_albedo = true
  paint.vertex_color_is_srgb = true
  paint.metallic = 0.35
  paint.roughness = 0.5
 return hulls[name]

func craft_kind(k): return {"Orbital fleet": "ship", "Warp frigate": "warship", "Star cruiser": "warship", "Battle station": "station", "Orbital interceptor": "interceptor", "Escort corvette": "corvette", "Siege monitor": "monitor", "Phase skirmisher": "skirmisher", "Heavy line ship": "liner"}.get(k, "ship")

## A dotted course between two points, and the part already flown in full.
func course(pts, col, done = 1.0):
 var im = ImmediateMesh.new()
 im.surface_begin(Mesh.PRIMITIVE_LINES)
 for k in pts.size() - 1:
  var flown = k < pts.size() * done
  if not flown and k % 2: continue
  im.surface_set_color(Color(col, 0.95 if flown else 0.5))
  im.surface_add_vertex(pts[k])
  im.surface_set_color(Color(col, 0.95 if flown else 0.5))
  im.surface_add_vertex(pts[k + 1])
 im.surface_end()
 var m = MeshInstance3D.new()
 m.mesh = im
 m.material_override = line_mat()
 return m

static var lines
static func line_mat():
 if not lines:
  lines = StandardMaterial3D.new()
  lines.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  lines.vertex_color_use_as_albedo = true
  lines.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
  lines.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
 return lines

func backdrop(tex, glow = 0.7, ambient = 0.05):
 var e = Environment.new()
 e.background_mode = Environment.BG_SKY
 e.sky = Sky.new()
 e.sky.radiance_size = Sky.RADIANCE_SIZE_32
 var pano = PanoramaSkyMaterial.new()
 pano.panorama = tex
 e.sky.sky_material = pano
 e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color = Color("8fa4c8")
 e.ambient_light_energy = ambient
 e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
 e.glow_enabled = glow > 0.0
 e.glow_intensity = glow
 e.glow_bloom = 0.04
 e.glow_hdr_threshold = 1.0
 e.sky_rotation = Vector3(1.0, 0.0, 0.45)
 cam.environment = e

func wipe():
 for c in get_children():
  if c in [cam, marker, moving]: continue
  c.queue_free()
 for c in moving.get_children(): c.queue_free()
 nodes = {}
 labels = {}

## Where the camera looks, eased so that a new choice glides into the middle.
func aim(delta, at):
 var k = 1.0 - exp(-delta * 4.5)
 middle = middle.lerp(at, k)
 eased = lerpf(eased, distance, k)
 if turn_to != null:
  yaw = lerp_angle(yaw, turn_to, k * 0.7)
  if absf(angle_difference(yaw, turn_to)) < 0.02: turn_to = null
 cam.position = middle + Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch)) * eased
 cam.look_at(middle)

func drag(rel):
 turn_to = null
 yaw += rel.x * 0.006
 pitch = clamp(pitch + rel.y * 0.005, -1.2, 1.5)

func zoom(step): distance = clamp(distance * step, bounds[0], bounds[1])

func pick(pt):
 var best = ""
 var dist = 26.0
 for k in nodes:
  if k.begins_with("_"): continue
  var w = nodes[k].global_position
  if cam.is_position_behind(w): continue
  var at = cam.unproject_position(w)
  var wide = cam.unproject_position(w + cam.global_basis.x * nodes[k].get_meta("wide", 0.0)).distance_to(at)
  var d = maxf(0.0, at.distance_to(pt) - wide)
  if d < dist or d == dist and best and w.distance_to(cam.position) < nodes[best].global_position.distance_to(cam.position):
   dist = d
   best = k
 return best
