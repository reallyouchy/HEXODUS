extends Node3D
## One piece of the museum on its stand. The piece turns, the camera never moves.
## The wall is grey. Relics lie on an altar in gold light, artifacts on a gallery plinth in teal, great works on an Ionic column in purple.
const DIR = "res://art/works/models/"
const HUES = {"Relic": Color("e0a02e"), "Artifact": Color("14a39b"), "Work": Color("8a45e0")}
var turner = Node3D.new()
var eye = Camera3D.new()
var framed = false
var held = false
var spin = 0.42
var time = 0.0
var far = 8.0
var tall = 2.0
var wide = 2.0
static func has(slug): return ResourceLoader.exists(DIR + slug + ".glb")
static func hue(kind): return HUES.get(kind, HUES.Work)

const Knapped = preload("res://src/knapped.gd")
## `alone` pieces bring their own camera, light and wall. In a gallery the room has those already.
func _init(slug, kind, art = null, alone = true):
 add_child(turner)
 if has(slug):
  var body = carve(slug, turner)
  tall = body.size.y
  wide = Vector2(body.size.x, body.size.z).length()
 elif Knapped.has(slug):
  turner.add_child(Knapped.build(slug))
  tall = 2.0
  wide = 1.3
 else:
  framed = true
  var shape = art.get_size()
  if shape.x > shape.y * 6.0: wide = scroll(art, shape.x / shape.y)
  else: wide = canvas(art, shape.x / shape.y)
  tall = 2.2 if shape.x <= shape.y * 6.0 else 1.1
 carve("stand_" + {"Relic": "altar", "Artifact": "museum"}.get(kind, "column"), self)
 if not alone:
  rest = -0.3 if not framed else -0.06
  turner.rotation.y = rest
  return
 var glow = hue(kind)
 var sky = ProceduralSkyMaterial.new()
 sky.sky_top_color = Color(0.86, 0.86, 0.88)
 sky.sky_horizon_color = Color(0.42, 0.42, 0.45).lerp(glow, 0.25)
 sky.ground_horizon_color = Color(0.24, 0.22, 0.2).lerp(glow, 0.2)
 sky.ground_bottom_color = Color(0.09, 0.08, 0.08)
 var env = Environment.new()
 env.background_mode = Environment.BG_COLOR
 env.background_color = Color.BLACK
 env.sky = Sky.new()
 env.sky.sky_material = sky
 env.sky.radiance_size = Sky.RADIANCE_SIZE_128
 env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
 env.ambient_light_energy = 0.55
 env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure = 0.9
 env.tonemap_white = 1.6
 eye.environment = env
 eye.fov = 26.0
 far = maxf(tall * 1.26, wide * 0.98) * 0.5 / tan(deg_to_rad(13.0)) * 1.16
 var mid = Vector3(0, tall * 0.5 - 0.14, 0)
 add_child(eye)
 eye.look_at_from_position(mid + Vector3(0, 0.17, 1).normalized() * far, mid)
 var back = QuadMesh.new()
 back.size = Vector2(32, 18) * far / 12.0
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/works/glow.gdshader")
 mat.set_shader_parameter("hue", glow)
 back.material = mat
 var wall = MeshInstance3D.new()
 wall.mesh = back
 wall.position = Vector3(0, 0, -far * 2.0)
 wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 eye.add_child(wall)
 wall.scale = Vector3.ONE * 1.7
 for l in [[Vector3(-1.8, 3.0, 3.6), Color(1.0, 0.95, 0.87), 1.05, true], [Vector3(3.2, 1.0, 2.2), Color(0.8, 0.86, 1.0), 0.55, false], [Vector3(1.6, 1.8, -3.0), glow.lightened(0.15), 2.3, false], [Vector3(-2.4, 1.0, -2.6), glow.lightened(0.05), 2.0, false]]:
  var lamp = DirectionalLight3D.new()
  lamp.light_color = l[1]
  lamp.light_energy = l[2]
  # The coloured light behind never falls on a picture.
  if l[0].z < 0.0: lamp.light_cull_mask = 1
  lamp.shadow_enabled = l[3]
  lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
  lamp.directional_shadow_max_distance = far + 3.0
  add_child(lamp)
  lamp.look_at_from_position(l[0], Vector3.ZERO)
 turner.rotation.y = -0.3 if not framed else -0.2

func carve(slug, parent):
 var body = load(DIR + slug + ".glb").instantiate()
 parent.add_child(body)
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/works/piece.gdshader")
 var ways = ["_face", "_back", "_skin"]
 for i in 3: if ResourceLoader.exists(DIR + slug + ways[i] + ".webp"):
  mat.set_shader_parameter("face", load(DIR + slug + ways[i] + ".webp"))
  mat.set_shader_parameter("way", i + 1)
 var box = AABB()
 for m in body.find_children("*", "MeshInstance3D", true, false):
  m.material_override = mat
  box = box.merge(m.get_aabb())
 return box

func block(size, at, color, metal = 0.0, rough = 0.5):
 var m = MeshInstance3D.new()
 m.mesh = BoxMesh.new()
 m.mesh.size = size
 m.position = at
 m.material_override = paint(color, metal, rough)
 turner.add_child(m)
 return m
func paint(color, metal = 0.0, rough = 0.5):
 var mat = StandardMaterial3D.new()
 mat.albedo_color = color
 mat.metallic = metal
 mat.roughness = rough
 return mat

## A framed picture in the shape of the original.
func canvas(art, ratio):
 var h = minf(1.92, 2.7 / ratio)
 var w = h * ratio
 var y = 0.14 + h * 0.5
 var pic = MeshInstance3D.new()
 pic.mesh = QuadMesh.new()
 pic.mesh.size = Vector2(w, h)
 pic.position = Vector3(0, y, 0.046)
 pic.layers = 2
 pic.material_override = paint(Color(0.74, 0.74, 0.74), 0.0, 0.7)
 pic.material_override.albedo_texture = art
 turner.add_child(pic)
 block(Vector3(w + 0.06, h + 0.06, 0.05), Vector3(0, y, 0), Color("4b3522"), 0.0, 0.9)
 # Four mouldings, each a step lower toward the picture.
 for s in [[0.07, 0.085, 0.075, Color("d8a645")], [0.025, 0.02, 0.095, Color("f0c869")], [0.022, 0.125, 0.06, Color("7c5620")]]:
  for q in [-1.0, 1.0]:
   var o = s[1]
   var t = s[0]
   block(Vector3(w + 2.0 * o + t, t, s[2] * 1.6), Vector3(0, y + q * (h * 0.5 + o * 0.5 + t * 0.25), 0.02), s[3], 0.75, 0.34)
   block(Vector3(t, h + 2.0 * o, s[2] * 1.6), Vector3(q * (w * 0.5 + o * 0.5 + t * 0.25), y, 0.02), s[3], 0.75, 0.34)
 block(Vector3(minf(w, 1.3), 0.06, 0.34), Vector3(0, 0.03, 0), Color("3a2616"), 0.0, 0.5)
 return w + 0.3

## A handscroll far longer than it is high runs around a drum, so that turning it unrolls the story.
func scroll(art, ratio):
 var h = 0.62
 var r = h * ratio / TAU
 if r > 1.7:
  h *= 1.7 / r
  r = 1.7
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 128:
  var q = []
  for k in [[i, 1.0], [i + 1, 1.0], [i + 1, 0.0], [i, 0.0]]:
   var a = -TAU * k[0] / 128.0
   q.append([Vector3(sin(a) * r, 0.16 + h * k[1], cos(a) * r), Vector3(sin(a), 0, cos(a)), Vector2(1.0 - k[0] / 128.0, 1.0 - k[1])])
  for j in [0, 1, 2, 0, 2, 3]:
   st.set_normal(q[j][1])
   st.set_uv(q[j][2])
   st.add_vertex(q[j][0])
 var m = MeshInstance3D.new()
 m.mesh = st.commit()
 m.layers = 2
 m.material_override = paint(Color(0.86, 0.86, 0.86), 0.0, 0.85)
 m.material_override.albedo_texture = art
 m.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
 turner.add_child(m)
 for e in [[0.02, 0.14, 0.05, Color("4a2a18")], [0.16 + h, 0.05, 0.04, Color("d8a645")]]:
  var c = MeshInstance3D.new()
  c.mesh = CylinderMesh.new()
  c.mesh.top_radius = r + e[2]
  c.mesh.bottom_radius = r + e[2]
  c.mesh.height = e[1]
  c.mesh.radial_segments = 96
  c.position.y = e[0] + e[1] * 0.5
  c.material_override = paint(e[3], 0.7 if e[2] < 0.05 else 0.0, 0.4)
  turner.add_child(c)
 framed = false
 return r * 2.0 + 0.2

## For the wide screen: the piece stands above the title, and to the left when there are words to read beside it.
func compose(beside):
 var mid = Vector3(0, tall * 0.5 - 0.1, 0)
 far = maxf(tall * 1.2, wide * (0.92 if beside else 0.62)) * 0.5 / tan(deg_to_rad(13.0)) * 1.62
 eye.look_at_from_position(mid + Vector3(0, 0.17, 1).normalized() * far, mid)
 var high = 2.0 * far * tan(deg_to_rad(13.0))
 eye.v_offset = -0.105 * high
 if beside: eye.h_offset = 0.33 * high

## The hand on the stand: dragging turns the piece, letting go lets it run on.
func drag(px):
 held = true
 turner.rotation.y += px * 0.008
 spin = clampf(px * 0.4, -5.0, 5.0)
func release(): held = false

## In the museum a piece is picked up in the hand: it lifts, turns about its own middle, and settles back when let go.
var loose = false
var rest = 0.0
var lift = 0.0
var pose = Basis()
func turn(by): pose = (Basis(Vector3.UP, by.x * 0.009) * Basis(Vector3.RIGHT, by.y * 0.009) * pose).orthonormalized()
func settle(delta):
 time += delta
 lift = lerpf(lift, 1.0 if held else 0.0, 1.0 - exp(-delta * 9.0))
 if not held: pose = pose.slerp(Basis(), 1.0 - exp(-delta * 7.0)).orthonormalized()
 var b = pose * Basis(Vector3.UP, rest + 0.16 * sin(time * 0.45) * (1.0 - lift))
 var mid = Vector3(0, tall * 0.5, 0)
 turner.transform = Transform3D(b, mid - b * mid + Vector3(0, 0.16, 0.45) * lift)
func _process(delta):
 if loose: return settle(delta)
 if held: return
 time += delta
 if framed and absf(spin) <= 0.42:
  turner.rotation.y = lerp_angle(turner.rotation.y, 0.34 * sin(time * 0.55 - 0.63), 1.0 - exp(-delta * 1.6))
  return
 spin = lerpf(spin, 0.42 * (1.0 if spin >= 0.0 or framed else -1.0), 1.0 - exp(-delta * 1.5))
 if framed and absf(spin) < 0.6: spin = 0.4
 turner.rotation.y += delta * spin
