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
## Asks whether a menu lies under the pointer.
var hidden = Callable()
var moving = Node3D.new()
## One sign with a number for all the ships of one owner at a place.
const FLEET = "Military"
## Whether the menus of the chosen place are put away.
var bare = false
var realm = preload("res://src/domains.gd").new()
var plates = preload("res://src/spaceplates.gd").new()
## Whether names show, which bare names are close enough to read, and how far from the middle of a place its plate stands.
func names_on(): return not is_instance_valid(film)
func near(_k): return true
func clearance(k):
 var v = nodes[k].global_position
 return clampf(cam.unproject_position(v + cam.global_basis.x * nodes[k].get_meta("wide", 0.0)).distance_to(cam.unproject_position(v)), 22.0, 190.0)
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
 plates.map = self
 realm.map = self
 add_child(realm)
 add_child(plates)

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
  if glow == 0.0:
   # Whatever does not shine is plated, like the craft are.
   skins[key] = ShaderMaterial.new()
   skins[key].shader = preload("res://art/hull.gdshader")
   skins[key].set_shader_parameter("coded", false)
   skins[key].set_shader_parameter("paint", col)
   skins[key].set_shader_parameter("metal", metal * 0.6)
   return skins[key]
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
 c.radial_segments = 20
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

## Lights in the owner's colour at the corners of a craft.
func lamps(n, tone, spots):
 for at in spots:
  part(n, brick(Vector3.ONE * 0.022), skin(tone.lightened(0.35), 0.0, 3.0), at)
  var f = flare(0.12, Color(tone.lightened(0.3), 0.7))
  f.position = at
  n.add_child(f)

func drive(n, at, r):
 part(n, tube(r * 0.65, 0.09, r), skin(Color("596572")), at, Vector3(PI / 2, 0, 0))
 part(n, tube(r * 0.8, 0.012), skin(Color("8fd8ff"), 0.0, 3.0), at + Vector3(0, 0, 0.045), Vector3(PI / 2, 0, 0))
 var f = flare(r * 4.0, Color(0.5, 0.82, 1.0, 0.55))
 f.position = at + Vector3(0, 0, 0.09)
 n.add_child(f)

## Craft and works, all about one unit long, nose towards -Z.
const Shipwright = preload("res://src/shipwright.gd")
const HullWork = preload("res://src/hullwork.gd")
func craft(kind, tone):
 if Grand.has(kind): return Grand.build(self, kind, 0.5, tone)
 if kind in ["Planet ring", "Dreadmoon", "Dyson sphere", "Ringworld", "Stellar engine"]: return monument(kind, 0.3, tone)
 if HullWork.book(kind): return HullWork.build(self, kind, tone)
 var own = Shipwright.build(self, kind, tone)
 if own: return own
 var n = Node3D.new()
 var hull = skin(Color("d8dde2"))
 var dark = skin(Color("596572"))
 var gold = skin(Color("d2a64a"), 0.8)
 var panel = skin(Color("27468c"), 0.7)
 var foil = skin(Color("e0b45c"), 0.95, 0.06)
 var glint = skin(Color("bfe9ff"), 0.0, 1.9)
 var team = skin(tone, 0.3, 0.35)
 var lie = Vector3(PI / 2, 0, 0)
 match kind:
  "station":
   # A turning wheel on spokes, a stack of modules down the middle, wings of panels and a dish.
   part(n, hoop(0.4, 0.5), hull)
   part(n, hoop(0.495, 0.51), glint)
   for k in 12: part(n, brick(Vector3(0.1, 0.075, 0.05)), dark if k % 3 else team, Vector3(cos(k * TAU / 12.0), 0, sin(k * TAU / 12.0)) * 0.47, Vector3(0, -k * TAU / 12.0, 0))
   for k in 3: part(n, tube(0.018, 0.84), dark, Vector3.ZERO, Vector3(PI / 2, k * PI / 3, 0))
   for e in [[0.13, 0.2, 0.0], [0.09, 0.3, 0.22], [0.09, 0.3, -0.22], [0.11, 0.07, 0.38], [0.06, 0.12, -0.42]]: part(n, tube(e[0], e[1]), hull if e[2] != 0.0 else dark, Vector3(0, e[2], 0))
   part(n, hoop(0.125, 0.14), glint, Vector3(0, 0.05, 0))
   for s in [-1, 1]:
    part(n, tube(0.012, 0.62), dark, Vector3(0, s * 0.33, 0), Vector3(0, 0, PI / 2))
    for u in [-1, 1]:
     for k in 2: part(n, brick(Vector3(0.21, 0.008, 0.26)), panel, Vector3(u * (0.21 + k * 0.23), s * 0.33, 0))
   part(n, tube(0.02, 0.05, 0.13), hull, Vector3(0.0, 0.5, 0), Vector3(0, 0, 0.5))
   lamps(n, tone, [Vector3(0, 0.46, 0), Vector3(0, -0.5, 0), Vector3(0.5, 0, 0), Vector3(-0.5, 0, 0)])
  "collector":
   # A flower of six-sided mirrors that feeds one bright eye.
   for k in 19:
    var at = [Vector2.ZERO] + range(6).map(func(q): return Vector2.from_angle(q * PI / 3) * 0.2) + range(12).map(func(q): return Vector2.from_angle(q * PI / 6) * (0.4 if q % 2 == 0 else 0.346))
    var mirror = tube(0.108, 0.008)
    mirror.radial_segments = 6
    var p = at[k]
    part(n, mirror, panel if k % 2 else foil, Vector3(p.x, p.y, -p.length_squared() * 0.55), Vector3(PI / 2, 0, 0))
   for k in 3: part(n, tube(0.008, 0.46), dark, Vector3(cos(k * TAU / 3) * 0.17, sin(k * TAU / 3) * 0.17, -0.2), Vector3(PI / 2 - sin(k * TAU / 3) * 0.7, cos(k * TAU / 3) * 0.7, 0))
   part(n, tube(0.05, 0.09), gold, Vector3(0, 0, -0.42), lie)
   part(n, tube(0.07, 0.24), hull, Vector3(0, 0, 0.13), lie)
   lamps(n, tone, [Vector3(0, 0, -0.48), Vector3(0, 0, 0.27)])
  "gate":
   part(n, hoop(0.4, 0.52), dark, Vector3.ZERO, lie)
   part(n, hoop(0.385, 0.415), skin(Color("7deedb"), 0.0, 2.6), Vector3.ZERO, lie)
   for k in 8:
    var a = k * TAU / 8.0
    part(n, brick(Vector3(0.12, 0.09, 0.2)), hull if k % 2 else team, Vector3(cos(a), sin(a), 0) * 0.5, Vector3(0, 0, a + PI / 2))
    part(n, tube(0.012, 0.14, 0.002), glint, Vector3(cos(a), sin(a), 0) * 0.6, Vector3(0, 0, a - PI / 2))
   var veil = flare(0.86, Color(0.35, 0.95, 0.9, 0.5))
   n.add_child(veil)
  "probe":
   var bus = tube(0.14, 0.2)
   bus.radial_segments = 8
   part(n, bus, foil, Vector3.ZERO, lie)
   part(n, tube(0.27, 0.09, 0.05), hull, Vector3(0, 0, -0.19), lie)
   part(n, tube(0.01, 0.16), dark, Vector3(0, 0, -0.28), lie)
   part(n, tube(0.045, 0.12, 0.07), dark, Vector3(0, 0, 0.16), lie)
   for s in [-1, 1]: for k in 2: part(n, brick(Vector3(0.23, 0.008, 0.2)), panel, Vector3(s * (0.28 + k * 0.25), 0, 0))
   part(n, tube(0.006, 0.5), hull, Vector3(0, 0.3, 0.05))
   lamps(n, tone, [Vector3(0, 0.56, 0.05)])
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
   # A long armoured prow, turrets fore and aft, a bridge, and four drives.
   part(n, tube(0.13, 0.62, 0.1), dark, Vector3(0, 0, 0.12), lie)
   part(n, tube(0.12, 0.36, 0.015), hull, Vector3(0, -0.005, -0.37), Vector3(-PI / 2, 0, 0))
   for s in [-1, 1]:
    part(n, brick(Vector3(0.03, 0.15, 0.66)), hull, Vector3(s * 0.13, 0, 0.08), Vector3(0, s * 0.06, s * 0.25))
    part(n, brick(Vector3(0.012, 0.05, 0.4)), team, Vector3(s * 0.158, 0.015, 0.08), Vector3(0, s * 0.06, s * 0.25))
    part(n, brick(Vector3(0.24, 0.018, 0.2)), dark, Vector3(s * 0.25, -0.03, 0.3), Vector3(0, s * 0.5, 0))
    for u in [-1, 1]: drive(n, Vector3(s * 0.1, u * 0.055, 0.47), 0.05)
   for z in [-0.18, 0.02, 0.32]:
    part(n, tube(0.05, 0.04), hull, Vector3(0, 0.13, z))
    for s in [-1, 1]: part(n, tube(0.009, 0.16), dark, Vector3(s * 0.018, 0.145, z - 0.09), lie)
   part(n, brick(Vector3(0.08, 0.1, 0.14)), hull, Vector3(0, 0.16, 0.18))
   part(n, brick(Vector3(0.084, 0.018, 0.1)), glint, Vector3(0, 0.19, 0.15))
   lamps(n, tone, [Vector3(0, 0.23, 0.2), Vector3(0.36, -0.03, 0.34), Vector3(-0.36, -0.03, 0.34)])
  "ark":
   # Drums of land turning about a spine, a shield before them and drives behind.
   part(n, tube(0.03, 1.0), dark, Vector3.ZERO, lie)
   part(n, tube(0.2, 0.05, 0.12), hull, Vector3(0, 0, -0.5), lie)
   for k in 3:
    part(n, tube(0.17, 0.2), hull, Vector3(0, 0, -0.28 + k * 0.24), lie)
    part(n, hoop(0.165, 0.182), skin(Color("8fe08a"), 0.0, 1.6), Vector3(0, 0, -0.28 + k * 0.24), lie)
    part(n, hoop(0.165, 0.18), team, Vector3(0, 0, -0.2 + k * 0.24), lie)
   for k in 4: drive(n, Vector3(cos(k * PI / 2), sin(k * PI / 2), 0) * 0.1 + Vector3(0, 0, 0.5), 0.06)
   lamps(n, tone, [Vector3(0, 0.2, -0.5), Vector3(0, -0.2, -0.5)])
  "lance":
   part(n, tube(0.05, 0.95), hull, Vector3(0, 0, -0.05), lie)
   for k in 5: part(n, hoop(0.07, 0.13 - k * 0.012), dark if k % 2 else team, Vector3(0, 0, 0.3 - k * 0.17), lie)
   part(n, tube(0.035, 0.02), skin(Color("ff6a5a"), 0.0, 4.0), Vector3(0, 0, -0.535), lie)
   part(n, brick(Vector3(0.22, 0.2, 0.24)), dark, Vector3(0, 0, 0.42))
   for s in [-1, 1]: part(n, brick(Vector3(0.36, 0.008, 0.22)), panel, Vector3(s * 0.3, 0, 0.42))
   lamps(n, tone, [Vector3(0, 0.13, 0.42), Vector3(0, -0.13, 0.42)])
  "rods":
   for k in 7:
    var at = Vector3.ZERO if k == 0 else Vector3(cos(k * TAU / 6.0), sin(k * TAU / 6.0), 0) * 0.1
    part(n, tube(0.032, 0.8, 0.006), hull, at + Vector3(0, 0, -0.08), Vector3(-PI / 2, 0, 0))
   for z in [0.0, 0.26]: part(n, hoop(0.13, 0.17), team, Vector3(0, 0, z), lie)
   part(n, brick(Vector3(0.24, 0.24, 0.14)), dark, Vector3(0, 0, 0.4))
   lamps(n, tone, [Vector3(0, 0.15, 0.4)])
  "rock":
   var stone = SphereMesh.new()
   stone.radius = 0.32
   stone.height = 0.56
   stone.radial_segments = 9
   stone.rings = 5
   part(n, stone, skin(Color("7b6a58"), 0.05), Vector3.ZERO, Vector3(0.4, 0.2, 0.3))
   for k in 3:
    var at = Vector3(cos(k * TAU / 3.0), sin(k * TAU / 3.0), 0) * 0.24 + Vector3(0, 0, 0.24)
    part(n, brick(Vector3(0.09, 0.09, 0.12)), team, at)
    drive(n, at + Vector3(0, 0, 0.08), 0.045)
  "bomb":
   var heart = SphereMesh.new()
   heart.radius = 0.17
   heart.height = 0.34
   part(n, heart, skin(Color("b98cff"), 0.0, 2.6))
   for k in 3: part(n, hoop(0.21, 0.25), dark if k else team, Vector3.ZERO, Vector3(k * PI / 3, 0, k * PI / 3))
   part(n, tube(0.07, 0.4), hull, Vector3(0, 0, 0.36), lie)
   drive(n, Vector3(0, 0, 0.58), 0.07)
   n.add_child(flare(0.8, Color(0.75, 0.5, 1.0, 0.5)))
   lamps(n, tone, [Vector3(0, 0.08, 0.3)])
  "battery":
   part(n, tube(0.2, 0.1), dark)
   part(n, tube(0.15, 0.12, 0.11), hull, Vector3(0, 0.1, 0))
   for k in 2:
    part(n, tube(0.032, 0.62, 0.024), hull, Vector3((k * 2 - 1) * 0.07, 0.12, -0.33), lie)
    part(n, tube(0.042, 0.08), dark, Vector3((k * 2 - 1) * 0.07, 0.12, -0.62), lie)
    part(n, tube(0.02, 0.01), glint, Vector3((k * 2 - 1) * 0.07, 0.12, -0.665), lie)
   part(n, hoop(0.21, 0.25), team)
   for s in [-1, 1]: part(n, brick(Vector3(0.3, 0.008, 0.18)), panel, Vector3(s * 0.38, -0.02, 0.05))
   lamps(n, tone, [Vector3(0, 0.18, 0.08)])
  "mine":
   part(n, tube(0.24, 0.1, 0.2), dark)
   part(n, tube(0.1, 0.14), hull, Vector3(0, 0.12, 0))
   part(n, hoop(0.1, 0.115), glint, Vector3(0, 0.12, 0))
   for k in 4:
    var a = k * PI / 2 + PI / 4
    part(n, tube(0.022, 0.5), hull, Vector3(cos(a) * 0.26, -0.2, sin(a) * 0.26), Vector3(sin(a) * -0.3, 0, cos(a) * 0.3))
    part(n, brick(Vector3(0.1, 0.02, 0.1)), dark, Vector3(cos(a) * 0.33, -0.44, sin(a) * 0.33))
    part(n, brick(Vector3(0.12, 0.12, 0.12)), [gold, team][k % 2], Vector3(cos(k * PI / 2) * 0.24, 0.05, sin(k * PI / 2) * 0.24))
   part(n, tube(0.06, 0.42, 0.012), gold, Vector3(0, -0.28, 0), Vector3(PI, 0, 0))
   lamps(n, tone, [Vector3(0, 0.22, 0)])
  "scoop":
   part(n, tube(0.34, 0.3, 0.1), hull, Vector3(0, 0, -0.22), lie)
   part(n, hoop(0.32, 0.35), glint, Vector3(0, 0, -0.37), lie)
   part(n, tube(0.1, 0.62), dark, Vector3(0, 0, 0.2), lie)
   for k in 3:
    var a = k * TAU / 3 + PI / 2
    part(n, tube(0.085, 0.36), gold if k else team, Vector3(cos(a) * 0.19, sin(a) * 0.19, 0.2), lie)
    drive(n, Vector3(cos(a) * 0.19, sin(a) * 0.19, 0.42), 0.05)
   lamps(n, tone, [Vector3(0, 0.3, 0.2)])
  "synchrotron":
   part(n, hoop(0.39, 0.5), dark, Vector3.ZERO, lie)
   part(n, hoop(0.43, 0.505), skin(Color("ff7ae0"), 0.0, 3.0), Vector3.ZERO, lie).scale.y = 0.3
   for k in 16: part(n, brick(Vector3(0.05, 0.14, 0.15)), hull if k % 4 else team, Vector3(cos(k * TAU / 16), sin(k * TAU / 16), 0) * 0.45, Vector3(0, 0, k * TAU / 16))
   for k in 2: part(n, tube(0.014, 0.8), dark, Vector3.ZERO, Vector3(0, 0, k * PI / 2))
   part(n, tube(0.09, 0.28), gold, Vector3.ZERO, lie)
   lamps(n, tone, [Vector3(0, 0, -0.18), Vector3(0, 0, 0.18)])
  _:
   # A ship of the line of discovery: a cabin, a waist of tanks, radiators and three drives.
   part(n, tube(0.1, 0.3), hull, Vector3(0, 0, -0.12), lie)
   part(n, tube(0.1, 0.22, 0.02), hull, Vector3(0, 0, -0.38), Vector3(-PI / 2, 0, 0))
   part(n, hoop(0.09, 0.108), glint, Vector3(0, 0, -0.24), lie)
   part(n, hoop(0.09, 0.112), team, Vector3(0, 0, 0.02), lie)
   part(n, tube(0.035, 0.4), dark, Vector3(0, 0, 0.2), lie)
   for k in 4:
    var a = k * PI / 2 + PI / 4
    part(n, tube(0.055, 0.22), foil if k % 2 else hull, Vector3(cos(a) * 0.085, sin(a) * 0.085, 0.17), lie)
   for s in [-1, 1]:
    part(n, brick(Vector3(0.34, 0.008, 0.2)), panel, Vector3(s * 0.28, 0, 0.14), Vector3(0, s * -0.12, 0))
    part(n, brick(Vector3(0.008, 0.18, 0.16)), hull, Vector3(0, s * 0.2, 0.2))
   for k in 3: drive(n, Vector3(cos(k * TAU / 3 + PI / 2) * 0.06, sin(k * TAU / 3 + PI / 2) * 0.06, 0.4), 0.05)
   lamps(n, tone, [Vector3(0.45, 0, 0.14), Vector3(-0.45, 0, 0.14), Vector3(0, 0.3, 0.2)])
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

## Whether a point lies on the disc of a place, where a click means the place and not the ships before it.
func on_disc(pt, k):
 if not nodes.has(k) or cam.is_position_behind(nodes[k].global_position): return false
 var v = nodes[k].global_position
 var at = cam.unproject_position(v)
 return pt.distance_to(at) <= maxf(10.0, cam.unproject_position(v + cam.global_basis.x * nodes[k].get_meta("wide", 0.0)).distance_to(at))

## The fleet in hand, which the plates point out.
var held = -1
## Fire exchanged round a place, in the way of whoever struck.
const Skirmish = preload("res://src/skirmish.gd")
var arms = ""
func fight(at, size, _col = Color(1.0, 0.5, 0.25), down = false):
 Skirmish.rage(self, at, size, arms, sim.hue(sim.p).lerp(Color("8fdcff"), 0.45), down)
 arms = ""
func realm_scale(): return "planetary"
const Voyage = preload("res://src/voyage.gd")
## Where every fleet was when the map was last drawn: uid to [place on the map, whether under way]. Whoever has moved since is
## seen to fly there.
var last_seen = {}
var flying = {}
var seen_on = ""
func flights(spot_, size):
 var on = str([realm_scale(), get("gal"), get("system").star.name if get("system") and get("system").get("star") else ""])
 var now = {}
 for o in sim.players: if o.has("realm"): for s in o.realm.fleet:
  var id = s.unit.uid
  if s.scale != realm_scale() or not is_instance_valid(crew.get(id)) or not crew[id].visible and not is_instance_valid(flying.get(id)): continue
  var rest = spot_.call(s.at)
  var p = crew[id].position if s.to else rest
  if p == null: continue
  now[id] = [p, s.to != ""]
  if seen_on != on or not last_seen.has(id):
   if is_instance_valid(flying.get(id)): crew[id].visible = false
   continue
  var was = last_seen[id]
  if was[0].distance_to(p) > size * 1.2 and is_visible_in_tree():
   if is_instance_valid(flying.get(id)): flying[id].queue_free()
   flying[id] = Voyage.flight(self, s.unit.kind, sim.hue(o), was[0], p, size, realm_scale(), func():
    if is_instance_valid(crew.get(id)): crew[id].visible = true)
  elif s.to and not was[1]: Voyage.leave(self, p, size, realm_scale())
  if is_instance_valid(flying.get(id)) and not flying[id].is_queued_for_deletion(): crew[id].visible = false
 last_seen = now
 seen_on = on
## The station of a place, as large as the people in it have made it.
func station_of(f, scale, place, tone): return craft(HullWork.Stations.grown({"planetary": 0, "stellar": 1, "galactic": 2}[scale], sim.Townships.people(sim, f, scale, place)), tone)
## A shield that stands round a place shows itself when the place is struck.
func guard_up(node, r, scale, place):
 var B = preload("res://src/bulwark.gd")
 if B.over(sim, scale, place): B.flare_up(self, node, r, scale, cam.global_position - node.global_position + cam.global_basis.x * eased * 0.6)

## A ship of one of the peoples out there, sized by its strength.
func stranger(name, kind, tone): return Shipwright.alien(self, sim.Starfolk.body(sim, name).base, tone, 0.8 + minf(0.7, sim.Armada.spec(sim, kind)[2] / 220.0), sim.Armada.role(kind))
## The ships of empires, free ports and corsairs on one map. `spot_` gives where a place lies, or null when it is not on it.
func strangers(scale, spot_, size, lift, seen):
 for name in sim.Starfolk.ours(sim, scale):
  var e = sim.Starfolk.row(sim, name)
  var heap_ = {}
  for x in e.fleet:
   if not (seen.call(x.at) or x.to and seen.call(x.to)): continue
   var a = spot_.call(x.at)
   if a == null: continue
   var tone = Color(e.color)
   var ship = Node3D.new()
   ship.add_child(stranger(name, x.unit.kind, tone))
   ship.scale = Vector3.ONE * size
   moving.add_child(ship)
   plates.guests.append({"node": ship, "unit": x.unit, "kind": x.unit.kind, "name": name, "col": tone, "foe": sim.Starfolk.hostile(sim, sim.p, name), "hp": x.unit.get("hp", 100), "place": "" if x.to else x.at})
   heap_[x.at] = heap_.get(x.at, 0) + 1
   ship.position = a + Vector3(-1.5 * heap_[x.at], 1.0, 0.3) * lift
   var b = spot_.call(x.to) if x.to else null
   if b != null:
    ship.position = a.lerp(b, clampf((sim.turn - x.since) / maxf(1.0, x.due - x.since), 0.05, 0.95)) + Vector3(0, 0.6, 0) * lift
    if absf((b - a).normalized().y) < 0.98: ship.look_at_from_position(ship.position, ship.position + b - a)

## The shape a work is drawn in: its own where there is one.
func work_kind(k): return k if HullWork.book(k) or Grand.has(k) or k in ["Planet ring", "Dreadmoon", "Dyson sphere", "Ringworld", "Stellar engine"] else Shipwright.WORKS.get(k, Shipwright.PARTS.get(k, "Orbital station"))
func craft_kind(k): return k if HullWork.book(k) else Shipwright.LOOKS[k] if Shipwright.LOOKS.has(k) else {"Merchant": "freighter", "Interstellar merchant": "freighter", "Intergalactic merchant": "freighter", "Orbital fleet": "ship", "Star cruiser": "warship", "Orbital interceptor": "interceptor", "Escort corvette": "corvette", "Siege monitor": "monitor", "Phase skirmisher": "skirmisher", "Heavy line ship": "liner", "Pathfinder": "skirmisher", "Rift cutter": "corvette", "Void dreadnought": "warship", "Interstellar settler": "ark", "Intergalactic settler": "ark",
 "Space laser": "lance", "World breaker": "lance", "Galaxy breaker": "lance", "Orbital strike": "rods", "Asteroid impact": "rock", "Disaster engine": "synchrotron", "Antimatter bomb": "bomb", "Nova bomb": "bomb", "Black hole weapon": "bomb"}.get(k, "ship")

## The reach of a model from its middle, in its own measure.
func breadth(n, turn = Transform3D.IDENTITY):
 var far = 0.0
 for c in n.get_children():
  if not c is Node3D or c is Sprite3D or c is Label3D: continue
  var at = turn * c.transform
  if c is MeshInstance3D and c.mesh and not c.mesh is QuadMesh:
   var b = at * c.mesh.get_aabb()
   far = maxf(far, maxf(b.position.abs()[b.position.abs().max_axis_index()], b.end.abs()[b.end.abs().max_axis_index()]))
  far = maxf(far, breadth(c, at))
 return far

## Builds a room onto a station: it stands at the end of a short arm, and the next one takes the next place round the hull.
func dock(hub, piece, tone):
 var n = hub.get_meta("rooms", 0)
 hub.set_meta("rooms", n + 1)
 if not hub.has_meta("reach"): hub.set_meta("reach", maxf(0.4, breadth(hub)))
 var wide = hub.get_meta("reach")
 var size = wide * 0.62
 var tier = n / 6
 var a = n * TAU / 6.0 + tier * PI / 6.0
 var way = Vector3(cos(a), 0.0, sin(a))
 var far = wide * (0.98 + 0.5 * tier) + size * 0.55
 beam(hub, way * wide * 0.12, way * far, wide * 0.045, skin(Color("8d99a3"), 0.6))
 part(hub, tube(wide * 0.1, wide * 0.1), skin(tone, 0.3, 0.5), way * (far - size * 0.62))
 hub.add_child(piece)
 piece.scale = Vector3.ONE * size / maxf(0.2, breadth(piece))
 piece.position = way * far
 piece.rotation.y = -a + PI / 2.0

## The great works that are part of a place instead of circling it. `r` is the size of the world or star they belong to.
func collector(reach):
 var m = ShaderMaterial.new()
 m.shader = preload("res://art/collector.gdshader")
 m.set_shader_parameter("reach", reach)
 return m

## A strut from one point to another.
func beam(n, a, b, thick, mat):
 var up = (b - a).normalized()
 var side = up.cross(Vector3.UP if absf(up.y) < 0.95 else Vector3.RIGHT).normalized()
 var m = part(n, tube(thick, a.distance_to(b)), mat, (a + b) * 0.5)
 m.basis = Basis(side, up, side.cross(up))
 return m

const Grand = preload("res://src/grandworks.gd")
func monument(k, r, tone):
 if Grand.has(k): return Grand.build(self, k, r, tone)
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
  "Planet ring":
   # The same country as on a ringworld, bent round one world, with ports on its rims and lifts down to the ground.
   n.add_child(ribbon(r * 1.4, r * 0.46, tone, r))
   for j in 28:
    var a = TAU * (j / 2) / 14.0
    var out = Vector3(cos(a), 0, sin(a))
    part(n, brick(Vector3(r * 0.035, r * 0.05, r * 0.09)), hull, out * r * 1.41 + Vector3.UP * r * (0.26 if j % 2 else -0.26), Vector3(0, -a, 0))
   for j in 4:
    var a = TAU * j / 4.0 + 0.4
    part(n, tube(r * 0.006, r * 0.42), glow_, Vector3(cos(a), 0, sin(a)) * r * 1.19, Vector3(0, -a, PI / 2))
   n.rotation = Vector3(0.5, 0, 0.22)
  "Dreadmoon":
   var ball_ = SphereMesh.new()
   ball_.radius = r
   ball_.height = r * 2
   part(n, ball_, skin(Color("7d858d"), 0.35))
   var belt_ = part(n, hoop(r * 0.985, r * 1.012), dark)
   belt_.scale.y = 1.5
   # Hull plates of two greys, laid close like the scales of a fish, with a few towers among them.
   for tone_ in 3:
    var mm = MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.mesh = brick([Vector3(0.2, 0.13, 0.03), Vector3(0.12, 0.2, 0.024), Vector3(0.025, 0.025, 0.13)][tone_] * r)
    var spots = []
    for j in 420:
     var y = 1.0 - 2.0 * (j + 0.5) / 420.0
     var a = j * 2.399963
     if j % 7 in [[0, 2, 5], [1, 4], [6]][tone_] and absf(y) > 0.07: spots.append(Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)))
    mm.instance_count = spots.size()
    for j in spots.size(): mm.set_instance_transform(j, Transform3D(Basis.looking_at(-spots[j], Vector3.UP if absf(spots[j].y) < 0.95 else Vector3.RIGHT), spots[j] * r))
    var plates = MultiMeshInstance3D.new()
    plates.multimesh = mm
    plates.material_override = skin([Color("69727b"), Color("8b949c"), Color("a9b2ba")][tone_], 0.4)
    n.add_child(plates)
   var eye = Vector3(0.45, 0.5, 0.74).normalized()
   var dish = part(n, tube(r * 0.36, r * 0.05, r * 0.3), dark)
   dish.look_at_from_position(eye * r * 0.97, eye * r * 2.0)
   dish.rotate_object_local(Vector3.RIGHT, PI / 2)
   var lamp = flare(r * 0.9, Color(0.4, 1.0, 0.5, 0.9))
   lamp.position = eye * r * 1.04
   n.add_child(lamp)
  "Ringworld":
   n.add_child(ribbon(r, preload("res://src/system.gd").RING_WIDE, tone))
   # Ports along both rims, and near the star the plates that make its nights.
   var wide = preload("res://src/system.gd").RING_WIDE
   var docks = MultiMesh.new()
   docks.transform_format = MultiMesh.TRANSFORM_3D
   docks.mesh = brick(Vector3(0.07, 0.1, 0.2))
   docks.instance_count = 72
   for j in 72:
    var a = TAU * (j / 2) / 36.0
    var out = Vector3(cos(a), 0, sin(a))
    docks.set_instance_transform(j, Transform3D(Basis(out, Vector3.UP, out.cross(Vector3.UP)), out * (r + 0.03) + Vector3.UP * (wide * 0.5 + 0.09) * (1.0 if j % 2 else -1.0)))
   var piers = MultiMeshInstance3D.new()
   piers.multimesh = docks
   piers.material_override = hull
   n.add_child(piers)
   # Each plate is bent like the ring itself, seven slats to a night.
   var shades = MultiMesh.new()
   shades.transform_format = MultiMesh.TRANSFORM_3D
   shades.mesh = brick(Vector3(0.012, wide * 0.42, r * 0.052))
   shades.instance_count = NIGHTS * 7
   for j in NIGHTS * 7:
    var a = TAU * (j / 7 + ((j % 7) - 3) * 0.055) / NIGHTS
    var out = Vector3(cos(a), 0, sin(a))
    shades.set_instance_transform(j, Transform3D(Basis(out, Vector3.UP, out.cross(Vector3.UP)), out * r * 0.76))
   var plates = MultiMeshInstance3D.new()
   plates.multimesh = shades
   plates.material_override = dark
   n.add_child(plates)
  "Dyson sphere":
   # A shell of panels, still open where the last ones wait to be hung.
   var mm = MultiMesh.new()
   mm.transform_format = MultiMesh.TRANSFORM_3D
   var cell = CylinderMesh.new()
   cell.top_radius = r * 0.142
   cell.bottom_radius = r * 0.142
   cell.height = r * 0.022
   cell.radial_segments = 6
   cell.rings = 1
   mm.mesh = cell
   var spots = []
   for j in 760:
    var y = 1.0 - 2.0 * (j + 0.5) / 760.0
    var a = j * 2.399963
    var v = Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
    if sin(v.x * 5.0 + 1.0) * cos(v.y * 4.0) * sin(v.z * 5.0) < 0.28: spots.append(v)
   mm.instance_count = spots.size()
   for j in spots.size(): mm.set_instance_transform(j, Transform3D(Basis.looking_at(-spots[j], Vector3.UP if absf(spots[j].y) < 0.95 else Vector3.RIGHT) * Basis(Vector3.RIGHT, PI / 2), spots[j] * r * 1.95))
   var inst = MultiMeshInstance3D.new()
   inst.multimesh = mm
   inst.material_override = collector(r * 0.142)
   n.add_child(inst)
   for j in 3: part(n, hoop(r * 1.96, r * 2.0), hull, Vector3.ZERO, Vector3(j * PI / 3, 0, j * 0.6))
  "Stellar engine":
   # A bowl of mirrors over one pole throws the star's light back at it, and the star leaves by the other.
   var mm = MultiMesh.new()
   mm.transform_format = MultiMesh.TRANSFORM_3D
   var cell = CylinderMesh.new()
   cell.top_radius = r * 0.15
   cell.bottom_radius = r * 0.15
   cell.height = r * 0.022
   cell.radial_segments = 6
   cell.rings = 1
   mm.mesh = cell
   var spots = []
   for j in 900:
    var y = 1.0 - 2.0 * (j + 0.5) / 900.0
    if y < 0.42: break
    var a = j * 2.399963
    spots.append(Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)))
   mm.instance_count = spots.size()
   for j in spots.size(): mm.set_instance_transform(j, Transform3D(Basis.looking_at(-spots[j], Vector3.UP if absf(spots[j].y) < 0.95 else Vector3.RIGHT) * Basis(Vector3.RIGHT, PI / 2), spots[j] * r * 2.1))
   var bowl = MultiMeshInstance3D.new()
   bowl.multimesh = mm
   bowl.material_override = collector(r * 0.15)
   n.add_child(bowl)
   part(n, hoop(r * 1.88, r * 1.97), hull, Vector3(0, r * 0.88, 0))
   part(n, hoop(r * 1.3, r * 1.4), hull, Vector3(0, -r * 1.25, 0))
   part(n, hoop(r * 0.62, r * 0.7), glow_, Vector3(0, -r * 1.9, 0))
   for j in 8:
    var out = Vector3(cos(j * TAU / 8.0), 0, sin(j * TAU / 8.0))
    beam(n, out * r * 1.92 + Vector3.UP * r * 0.88, out * r * 1.35 - Vector3.UP * r * 1.25, r * 0.028, hull)
    beam(n, out * r * 1.35 - Vector3.UP * r * 1.25, out * r * 0.66 - Vector3.UP * r * 1.9, r * 0.022, hull)
    part(n, brick(Vector3.ONE * r * 0.12), dark, out * r * 1.92 + Vector3.UP * r * 0.88, Vector3(0, -j * TAU / 8.0, 0))
   # The jet: a bright thread in a wide veil, and a glow where it leaves the last ring.
   for j in 2:
    var jet = part(n, tube(r * [0.05, 0.02][j], r * 5.0, r * [0.42, 0.13][j]), preload("res://src/skirmish.gd").light(Color(0.45, 0.75, 1.0), [0.5, 1.8][j]), Vector3(0, -r * 3.7, 0))
    jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   var lamp = flare(r * 1.8, Color(0.5, 0.8, 1.0, 0.7))
   lamp.position.y = -r * 1.9
   n.add_child(lamp)
 return n

## A band of land round a star: seas, country, cloud and cities on the inside, high walls at the rims, a ribbed hull behind.
func ribbon(r, wide, tone, globe = 0.0):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var n = 360
 # Each sheet runs from one radius and height to another: the land, two walls with their tops and outsides, and the back.
 var hw = wide * 0.5
 var wall = wide * 0.085
 var top = wide * 0.03
 var back = r + wide * 0.045
 var sheets = [[r, -hw, r, hw, 0], [r, hw, r - wall, hw, 1], [r - wall, hw, r - wall, hw + top, 1], [r - wall, hw + top, back, hw + top, 1], [r - wall, -hw, r, -hw, 1], [r - wall, -hw - top, r - wall, -hw, 1], [back, -hw - top, r - wall, -hw - top, 1], [back, hw + top, back, -hw - top, 2]]
 for e in sheets:
  # Which way the sheet looks: in at the middle, out from it, or up and down.
  var out = 1.0 if e[4] == 2 else (-1.0 if e[0] == e[2] else 0.0)
  var up = signf(e[1]) if e[0] != e[2] else 0.0
  if e[0] != e[2] and absf(e[1]) == hw: up = -up
  for k in n:
   for v in [[k, 0], [k + 1, 0], [k, 1], [k + 1, 0], [k + 1, 1], [k, 1]]:
    var a = TAU * v[0] / n
    var far = e[2] if v[1] else e[0]
    st.set_uv(Vector2(v[0] / float(n), v[1]))
    st.set_uv2(Vector2(e[4], 0))
    st.set_normal(Vector3(cos(a) * out, up, sin(a) * out))
    st.add_vertex(Vector3(cos(a) * far, e[3] if v[1] else e[1], sin(a) * far))
 var m = MeshInstance3D.new()
 m.mesh = st.commit()
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/ringworld.gdshader")
 mat.set_shader_parameter("tone", tone.lightened(0.3))
 mat.set_shader_parameter("far", r)
 mat.set_shader_parameter("globe", globe)
 mat.set_shader_parameter("nights", float(NIGHTS))
 m.material_override = mat
 return m
## How many stretches of night lie on a ringworld at once, one behind each plate.
const NIGHTS = 7

func ball(r, mat, detail = 48):
 var m = MeshInstance3D.new()
 var s = SphereMesh.new()
 s.radius = r
 s.height = r * 2
 s.radial_segments = detail
 s.rings = detail / 2
 m.mesh = s
 m.material_override = mat
 return m

## Many small lights at once. `place` gives each its spot, size and colour.
func suns_at(count, size, place):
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

## A flat ring. UV.x runs from its inner edge to its outer.
func annulus(a, b, rows = 1):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in rows:
  for k in 128:
   for v in [[k, 0], [k + 1, 0], [k, 1], [k + 1, 0], [k + 1, 1], [k, 1]]:
    var t = TAU * v[0] / 128.0
    var out = (j + v[1]) / float(rows)
    st.set_uv(Vector2(out, 0.5))
    st.add_vertex(Vector3(cos(t), 0, sin(t)) * lerpf(a, b, out))
 return st.commit()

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

## The dark is the same black at every scale. `deep` is how much of the light painted on the sky comes through.
func backdrop(tex, glow = 0.7, ambient = 0.05, deep = 0.5):
 var e = Environment.new()
 e.background_mode = Environment.BG_SKY
 e.sky = Sky.new()
 e.sky.radiance_size = Sky.RADIANCE_SIZE_32
 var pano = PanoramaSkyMaterial.new()
 pano.panorama = tex
 pano.energy_multiplier = deep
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

## Two suns far off, so that hulls and works between the stars have a bright side and a dim one.
func lamps_out():
 for e in [[Vector3(-0.9, 0.7, 0), Color("fff1dc"), 1.7], [Vector3(-0.2, -2.3, 0), Color("86a8ff"), 0.9], [Vector3(0.9, 2.0, 0), Color("a0b8e0"), 0.6]]:
  var l = DirectionalLight3D.new()
  l.rotation = e[0]
  l.light_color = e[1]
  l.light_energy = e[2]
  add_child(l)

func wipe():
 for c in get_children():
  if c in [cam, moving, plates, realm]: continue
  c.queue_free()
 for c in moving.get_children(): c.queue_free()
 nodes = {}
 labels = {}
 plates.clear()

## Where the camera looks, eased so that a new choice glides into the middle.
var last_at = Vector3.ZERO
var last_key = "-"
## A scene that has taken over the camera, or null.
var film
## Set when a fleet is taken in hand: the camera keeps to the craft itself, also while it is between two places.
var chase = false
## The place whose station the camera keeps to, or "".
var post = ""
func post_node(): return plates.hubs.get(post) if post else null
## Whether a click lies on the station of a place rather than on the place itself.
func near_post(k, pt):
 var n = plates.hubs.get(k)
 return is_instance_valid(n) and n.is_inside_tree() and not cam.is_position_behind(n.global_position) and cam.unproject_position(n.global_position).distance_to(pt) < clampf(seen_as(n), 14.0, 80.0) and not on_disc(pt, k)
## How far a model reaches from its middle as it stands on the map, and as it looks on the screen in points.
var reaches_ = {}
func reach_of(n):
 var id = n.get_instance_id()
 if not reaches_.has(id):
  if reaches_.size() > 400: reaches_.clear()
  reaches_[id] = breadth(n)
 return reaches_[id] * n.global_basis.x.length()
func seen_as(n):
 var v = n.global_position
 if cam.is_position_behind(v): return 0.0
 return cam.unproject_position(v + cam.global_basis.x * reach_of(n)).distance_to(cam.unproject_position(v))
## How near the camera comes to whatever it looks at: near enough that it fills most of the view.
const FILL = 3.1
func girth_of(k): return nodes[k].get_meta("wide", 0.25) if nodes.has(k) else 0.25
func closest():
 var n = crew.get(held) if chase else post_node()
 if is_instance_valid(n) and n.is_inside_tree(): return maxf(0.05, reach_of(n) * FILL)
 return maxf(0.05, girth_of(selected) * FILL) if selected and nodes.has(selected) else -1.0
## A battle the camera has gone to watch, until the player moves the map.
var watched = null
func aim(delta, at):
 if is_instance_valid(film): return film.frame(cam, delta)
 var key = selected
 var ship = crew.get(held) if chase else post_node()
 if is_instance_valid(ship) and ship.is_inside_tree() and ship.visible:
  at = ship.global_position
  key = "·%d" % held if chase else "·post" + post
 if is_instance_valid(watched):
  at = watched.global_position
  key = "·battle"
 # A world that moves takes the camera with it, so that only a new choice needs any easing.
 if key == last_key: middle += at - last_at
 else: roam = Vector3.ZERO
 walk(delta)
 last_key = key
 last_at = at
 var k = 1.0 - exp(-delta * 4.5)
 middle = middle.lerp(at + roam, k)
 eased = lerpf(eased, distance, k)
 if turn_to != null:
  yaw = lerp_angle(yaw, turn_to, k * 0.7)
  if absf(angle_difference(yaw, turn_to)) < 0.02: turn_to = null
 cam.position = middle + Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch)) * eased
 cam.look_at(middle)

## How far the camera has been carried away from what is chosen. Choosing something new brings it back.
var roam = Vector3.ZERO
## Whether the map lies flat, so that the hand carries it along its own plane.
func flat(): return true
## Carries the camera over the map, so that the spot under the pointer stays under it.
func carry(rel):
 chase = false
 post = ""
 watched = null
 var step = 2.0 * eased * tan(deg_to_rad(cam.fov) * 0.5) / maxf(1.0, get_viewport().get_visible_rect().size.y)
 var right = cam.global_basis.x
 var up = cam.global_basis.y
 if flat():
  var ahead = Vector3(-cos(yaw), 0, -sin(yaw))
  up = ahead / maxf(0.35, absf(sin(pitch))) * (1.0 if pitch >= 0.0 else -1.0)
 var by = up * rel.y * step - right * rel.x * step
 var was = roam
 roam = (last_at + roam + by).limit_length(bounds[1] * 0.75) - last_at
 middle += roam - was
## Carries it to a spot of the map. It gets there by itself, as after any other choice.
func carry_to(at):
 chase = false
 post = ""
 watched = null
 roam = Vector3(at.x, last_at.y, at.z).limit_length(bounds[1] * 0.75) - last_at
## The arrow keys and W, A, S and D carry it as well, for as long as they are held.
func walk(delta):
 if hidden.is_valid() and hidden.call(Vector2(-99, -99)): return
 if get_viewport() == null or get_viewport().gui_get_focus_owner() is LineEdit: return
 var way = Vector2.ZERO
 for e in [[KEY_W, KEY_UP, Vector2(0, 1)], [KEY_S, KEY_DOWN, Vector2(0, -1)], [KEY_A, KEY_LEFT, Vector2(1, 0)], [KEY_D, KEY_RIGHT, Vector2(-1, 0)]]: if Input.is_physical_key_pressed(e[0]) or Input.is_physical_key_pressed(e[1]): way += e[2]
 if way != Vector2.ZERO: carry(way.normalized() * 900.0 * delta)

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

# ---- what the fleet in hand can reach, and the way it would take

var marks = []
var trail = []
func clear_marks():
 for m in marks: if is_instance_valid(m): m.queue_free()
 marks = []
 clear_trail()
func clear_trail():
 for m in trail: if is_instance_valid(m): m.queue_free()
 trail = []
 if has_meta("charted"): remove_meta("charted")

func spot_at(k): return nodes[k].global_position if nodes.has(k) else Vector3.ZERO

## A glow behind a place that a leg could end at, or that an enemy holds.
func mark_place(k, col, size):
 if not nodes.has(k): return
 var m = badge_of(spot(), Color(col, 0.9), size * 5.0)
 m.render_priority = 5
 nodes[k].add_child(m)
 marks.append(m)

## The edge of what can be reached, drawn round the place the fleet lies at.
func edge(k, far, col):
 if not nodes.has(k): return
 var m = sheet(ring(), far * 2.0 / 0.9, Vector3.ZERO, col)
 add_child(m)
 m.global_position = spot_at(k)
 marks.append(m)

## The way from stop to stop: a dotted arc for each leg, the turns it has taken at each stop, and at the end what comes of it.
func chart(stops, turns, col, words = ""):
 # The arrows themselves are drawn over the map each frame, so they keep to the worlds as they move.
 set_meta("charted", {"stops": stops, "turns": turns, "col": col, "words": words})
