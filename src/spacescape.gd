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
  "freighter":
   # A long spine with holds slung along it, a cabin at the bow and drives at the stern.
   part(n, brick(Vector3(0.05, 0.05, 1.0)), dark)
   part(n, tube(0.09, 0.2, 0.05), hull, Vector3(0, 0.02, -0.56), Vector3(-PI / 2, 0, 0))
   part(n, brick(Vector3(0.1, 0.02, 0.05)), skin(Color("9fe6ff"), 0.0, 2.4), Vector3(0, 0.08, -0.56))
   for k in 3: for s in [-1, 1]: for u in [-1, 1]:
    part(n, brick(Vector3(0.13, 0.13, 0.2)), [gold, skin(tone, 0.4), hull][(k + (s + 1) / 2 + (u + 1)) % 3], Vector3(s * 0.1, u * 0.09, -0.3 + k * 0.24))
   for s in [-1, 1]:
    part(n, brick(Vector3(0.42, 0.01, 0.16)), panel, Vector3(s * 0.4, 0, 0.42))
    part(n, tube(0.06, 0.14, 0.08), hull, Vector3(s * 0.09, 0, 0.55), lie)
    part(n, tube(0.05, 0.03), skin(Color("8fd8ff"), 0.0, 3.0), Vector3(s * 0.09, 0, 0.64), lie)
  "warship":
   part(n, brick(Vector3(0.18, 0.14, 0.85)), dark)
   part(n, brick(Vector3(0.1, 0.12, 0.4)), hull, Vector3(0, 0.12, 0.1))
   for s in [-1, 1]:
    part(n, tube(0.06, 0.5), hull, Vector3(s * 0.2, -0.02, 0.24), lie)
    part(n, tube(0.05, 0.03), skin(Color("8fd8ff"), 0.0, 3.0), Vector3(s * 0.2, -0.02, 0.5), lie)
  "battery":
   part(n, tube(0.16, 0.16), dark)
   for k in 3: part(n, tube(0.03, 0.55), hull, Vector3((k - 1) * 0.1, 0.06, -0.3), lie)
   part(n, hoop(0.2, 0.24), skin(tone, 0.2, 0.8))
  "mine":
   part(n, brick(Vector3(0.4, 0.14, 0.4)), dark)
   for k in 4: part(n, tube(0.03, 0.5), hull, Vector3(0.17 * (1 if k % 2 else -1), -0.24, 0.17 * (1 if k > 1 else -1)))
   part(n, tube(0.08, 0.5, 0.02), gold, Vector3(0, -0.3, 0), Vector3(PI, 0, 0))
   part(n, brick(Vector3(0.1, 0.1, 0.1)), skin(tone, 0.0, 1.6), Vector3(0, 0.12, 0))
  "scoop":
   part(n, tube(0.32, 0.3, 0.1), hull, Vector3(0, 0, -0.2), lie)
   part(n, tube(0.12, 0.6), dark, Vector3(0, 0, 0.2), lie)
   for s in [-1, 1]: part(n, tube(0.1, 0.42), gold, Vector3(s * 0.24, 0, 0.2), lie)
  "synchrotron":
   part(n, hoop(0.4, 0.5), dark, Vector3.ZERO, lie)
   part(n, hoop(0.43, 0.46), skin(Color("ff7ae0"), 0.0, 3.0), Vector3.ZERO, lie)
   part(n, tube(0.1, 0.24), gold, Vector3.ZERO, lie)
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

## The fleet under the pointer, or -1.
var crew = {}
func pick_ship(pt):
 var best = -1
 var dist = 24.0
 for id in crew:
  if not is_instance_valid(crew[id]) or cam.is_position_behind(crew[id].global_position): continue
  var d = cam.unproject_position(crew[id].global_position).distance_to(pt)
  if d < dist:
   dist = d
   best = id
 return best

## A ring round the fleet in hand.
var held = -1
var halo
func mark_ship(size):
 if halo == null:
  halo = flare(1.0, Color(0.5, 1.0, 0.9), ring())
  halo.sorting_offset = 60.0
  add_child(halo)
 halo.visible = crew.has(held) and is_instance_valid(crew[held])
 if halo.visible:
  halo.global_position = crew[held].global_position
  halo.scale = Vector3.ONE * maxf(size, eased * 0.05) * (1.0 + 0.06 * sin(Time.get_ticks_msec() * 0.005))

## Fire exchanged round a place: beams crossing, shells bursting, and a last great flash.
func fight(at, size, col = Color(1.0, 0.5, 0.25), down = false):
 var stage = Node3D.new()
 add_child(stage)
 stage.position = at
 var rng = RandomNumberGenerator.new()
 for k in 16:
  var a = Vector3(rng.randfn(), rng.randfn() * 0.4, rng.randfn()).normalized() * size * 1.7
  var b = a.normalized() * size if down else -a.rotated(Vector3.UP, rng.randf_range(-0.6, 0.6))
  var im = ImmediateMesh.new()
  im.surface_begin(Mesh.PRIMITIVE_LINES)
  for v in [a, b]:
   im.surface_set_color(Color([col, Color(0.45, 0.9, 1.0)][k % 2] if not down else col, 1.0))
   im.surface_add_vertex(v)
  im.surface_end()
  var beam = MeshInstance3D.new()
  beam.mesh = im
  beam.material_override = line_mat()
  beam.visible = false
  stage.add_child(beam)
  var burst = flare(size * rng.randf_range(0.5, 1.1), Color(1.0, 0.75, 0.4, 0.95))
  burst.position = b
  burst.scale = Vector3.ONE * 0.01
  stage.add_child(burst)
  var tw = create_tween()
  tw.tween_interval(k * 0.09)
  tw.tween_callback(func(): beam.visible = true)
  tw.tween_property(burst, "scale", Vector3.ONE, 0.12)
  tw.tween_callback(func(): beam.visible = false)
  tw.tween_property(burst, "scale", Vector3.ONE * 0.01, 0.35)
 var end = create_tween()
 end.tween_interval(2.4)
 end.tween_callback(stage.queue_free)

func craft_kind(k): return {"Merchant": "freighter", "Orbital fleet": "ship", "Warp frigate": "warship", "Star cruiser": "warship", "Battle station": "station", "Orbital interceptor": "interceptor", "Escort corvette": "corvette", "Siege monitor": "monitor", "Phase skirmisher": "skirmisher", "Heavy line ship": "liner"}.get(k, "ship")

## The great works that are part of a place instead of circling it. `r` is the size of the world or star they belong to.
func monument(k, r, tone):
 var n = Node3D.new()
 var hull = skin(Color("cfd6dc"), 0.75)
 var dark = skin(Color("3f4a55"), 0.6)
 var glow_ = skin(tone.lightened(0.25), 0.0, 1.8)
 match k:
  "Space elevator":
   part(n, tube(r * 0.012, r * 1.5), hull, Vector3(0, r * 1.7, 0))
   part(n, tube(r * 0.1, r * 0.08), dark, Vector3(0, r * 2.45, 0))
   part(n, hoop(r * 0.16, r * 0.2), hull, Vector3(0, r * 2.45, 0))
   part(n, brick(Vector3.ONE * r * 0.05), glow_, Vector3(0, r * 1.7, 0))
   part(n, brick(Vector3.ONE * r * 0.04), glow_, Vector3(0, r * 2.1, 0))
   n.rotation.z = 1.15
  "Moon ring":
   var band = part(n, hoop(r * 1.32, r * 1.5), hull)
   band.scale.y = 0.5
   part(n, hoop(r * 1.3, r * 1.34), glow_)
   for j in 4: part(n, tube(r * 0.03, r * 2.7), dark, Vector3.ZERO, Vector3(PI / 2, j * PI / 4, 0))
   n.rotation.x = 0.35
  "Dreadmoon":
   var ball_ = SphereMesh.new()
   ball_.radius = r
   ball_.height = r * 2
   part(n, ball_, skin(Color("7d858d"), 0.35))
   var belt_ = part(n, hoop(r * 0.985, r * 1.012), dark)
   belt_.scale.y = 1.5
   for j in 26:
    var a = j * 2.4
    var y = 1.0 - 2.0 * (j + 0.5) / 26.0
    var v = Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
    var plate = part(n, brick(Vector3(r * 0.34, r * 0.26, r * 0.05)), skin(Color("69727b") if j % 2 else Color("8b949c"), 0.4), v * r * 0.98)
    plate.look_at_from_position(v * r * 0.98, v * r * 2.0, Vector3.UP if absf(v.y) < 0.95 else Vector3.RIGHT)
   var eye = Vector3(0.45, 0.5, 0.74).normalized()
   var dish = part(n, tube(r * 0.36, r * 0.05, r * 0.3), dark)
   dish.look_at_from_position(eye * r * 0.97, eye * r * 2.0)
   dish.rotate_object_local(Vector3.RIGHT, PI / 2)
   var lamp = flare(r * 0.9, Color(0.4, 1.0, 0.5, 0.9))
   lamp.position = eye * r * 1.04
   n.add_child(lamp)
  "Ringworld":
   n.add_child(ribbon(r * 2.7, r * 0.55))
   n.rotation = Vector3(0.28, 0, 0.12)
  "Dyson sphere":
   # A shell of panels, still open where the last ones wait to be hung.
   var mm = MultiMesh.new()
   mm.transform_format = MultiMesh.TRANSFORM_3D
   mm.mesh = brick(Vector3(r * 0.3, r * 0.3, r * 0.02))
   var spots = []
   for j in 420:
    var y = 1.0 - 2.0 * (j + 0.5) / 420.0
    var a = j * 2.399963
    var v = Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
    if sin(v.x * 5.0 + 1.0) * cos(v.y * 4.0) * sin(v.z * 5.0) < 0.28: spots.append(v)
   mm.instance_count = spots.size()
   for j in spots.size(): mm.set_instance_transform(j, Transform3D(Basis.looking_at(-spots[j], Vector3.UP if absf(spots[j].y) < 0.95 else Vector3.RIGHT), spots[j] * r * 1.95))
   var inst = MultiMeshInstance3D.new()
   inst.multimesh = mm
   inst.material_override = skin(Color("a98a52"), 0.85, 0.22)
   n.add_child(inst)
   for j in 3: part(n, hoop(r * 1.93, r * 1.99), dark, Vector3.ZERO, Vector3(j * PI / 3, 0, j * 0.6))
  "Stellar engine":
   var cap = part(n, tube(r * 0.4, r * 0.5, r * 2.1), skin(Color("cdb27a"), 0.95, 0.15), Vector3(0, r * 2.3, 0))
   cap.scale = Vector3(1, 1, 1)
   for j in 6: part(n, tube(r * 0.03, r * 2.4), dark, Vector3(cos(j * PI / 3) * r * 1.5, r * 1.2, sin(j * PI / 3) * r * 1.5), Vector3(0.2, -j * PI / 3, 0))
   var jet = flare(r * 4.0, Color(0.5, 0.8, 1.0, 0.6))
   jet.position.y = -r * 2.6
   n.add_child(jet)
 return n

## Land on the inside of a wheel round a star: seas, green country and cloud, with dark walls and a dark back.
func ribbon(r, wide):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var noise = FastNoiseLite.new()
 noise.frequency = 0.9 / r * 1.2
 for k in 240:
  for j in 8:
   for v in [[k, j], [k + 1, j], [k, j + 1], [k + 1, j], [k + 1, j + 1], [k, j + 1]]:
    var a = TAU * v[0] / 240.0
    var p = Vector3(cos(a) * r, (v[1] / 8.0 - 0.5) * wide, sin(a) * r)
    var e = noise.get_noise_3dv(p * 2.0)
    var wall = v[1] in [0, 8]
    var cloud = noise.get_noise_3dv(p * 3.0 + Vector3(90, 0, 0)) > 0.22
    st.set_color(Color("5b6670") if wall else (Color("e9f0f4") if cloud else (Color("1d5c8e") if e < 0.02 else (Color("c9b47a") if e < 0.06 else (Color("3f7a35") if e < 0.3 else Color("8a7a62"))))))
    st.set_normal(Vector3(-cos(a), 0, -sin(a)))
    st.add_vertex(p)
 var m = MeshInstance3D.new()
 m.mesh = st.commit()
 var mat = StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo = true
 mat.vertex_color_is_srgb = true
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode = BaseMaterial3D.CULL_FRONT
 m.material_override = mat
 var back = MeshInstance3D.new()
 back.mesh = m.mesh
 back.scale = Vector3(1.012, 1.02, 1.012)
 back.material_override = skin(Color("55606b"), 0.7)
 var hold = Node3D.new()
 hold.add_child(m)
 hold.add_child(back)
 return hold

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
var last_at = Vector3.ZERO
var last_key = "-"
func aim(delta, at):
 # A world that moves takes the camera with it, so that only a new choice needs any easing.
 if selected == last_key: middle += at - last_at
 last_key = selected
 last_at = at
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
 var dist = 34.0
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
