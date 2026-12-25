extends Node3D
## The last moments of a world, a star or a galaxy, played on the space maps: the weapon takes hold, the thing itself
## gives way, and what is left flies out past the camera.
const RUIN = preload("res://art/ruin.gdshader")
const FALL = 3.2   # when it gives way
const LONG = 10.5
var view
var place = ""
var kind = ""
var size = 1.0
var t = 0.0
var broke = false
var chunks
var flights = []
var core
var beam
var ring
var ring2
var shell
var disc
var cracks
var hole
var flash
var glare
var grow = 1.0
var sound = Callable()

func setup(v, where, what, wide):
 view = v
 place = where
 kind = what
 size = wide
 v.add_child(self)
 global_position = v.nodes[where].global_position
 var warm = Color(1.0, 0.72, 0.36)
 var star = kind in ["Nova bomb", "Black hole weapon"]
 grow = {"World breaker": 6.0, "Nova bomb": 9.0, "Black hole weapon": 6.0, "Galaxy breaker": 4.0}[kind]
 flash = v.flare(size * 10.0, Color(1, 1, 1, 0))
 add_child(flash)
 core = v.flare(size * 2.4, Color(1.0, 0.8, 0.5, 0.0))
 add_child(core)
 if kind == "World breaker":
  cracks = ball(3, size * 1.02, Color(1.0, 0.45, 0.12), warm)
  beam = MeshInstance3D.new()
  var rod = CylinderMesh.new()
  rod.top_radius = size * 0.05
  rod.bottom_radius = size * 0.09
  rod.height = 1.0
  beam.mesh = rod
  var light = StandardMaterial3D.new()
  light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  light.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
  light.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
  light.albedo_color = Color(0.45, 1.0, 0.62, 0.95)
  beam.material_override = light
  add_child(beam)
  var from = Vector3(1.0, 0.75, 0.55).normalized() * size * 16.0
  beam.look_at_from_position(global_position + from * 0.5, global_position, Vector3.UP)
  beam.rotate_object_local(Vector3.RIGHT, PI / 2.0)
  beam.scale.y = from.length()
  debris(150)
 elif kind == "Galaxy breaker": debris(900)
 if kind in ["Black hole weapon", "Galaxy breaker"]:
  disc = plate(2, size * (5.0 if star else 3.2), Color(1.0, 0.78, 0.45), Color(0.45, 0.4, 1.0))
  hole = MeshInstance3D.new()
  var b = SphereMesh.new()
  b.radius = 1.0
  b.height = 2.0
  hole.mesh = b
  var black = StandardMaterial3D.new()
  black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  black.albedo_color = Color.BLACK
  hole.material_override = black
  hole.scale = Vector3.ONE * 0.001
  add_child(hole)
 shell = ball(0, 1.0, {"World breaker": Color(1.0, 0.5, 0.2), "Nova bomb": Color(0.75, 0.9, 1.0), "Galaxy breaker": Color(0.8, 0.6, 1.0)}.get(kind, warm), {"World breaker": Color(0.5, 0.12, 0.04), "Nova bomb": Color(1.0, 0.25, 0.4)}.get(kind, Color(0.3, 0.35, 1.0)))
 ring = plate(1, 1.0, Color(1.0, 0.9, 0.7), Color(0.4, 0.75, 1.0))
 ring2 = plate(1, 1.0, Color(1.0, 0.6, 0.3), Color(0.9, 0.3, 0.2))
 ring.rotation = Vector3(0.25, 0, 0.15)
 ring2.rotation = Vector3(-1.1, 0.4, 0.5)
 for m in [shell, ring, ring2]: m.visible = false
 glare = OmniLight3D.new()
 glare.omni_range = size * 40.0
 glare.light_color = warm
 glare.light_energy = 0.0
 add_child(glare)

func paint(part, a, b):
 var m = ShaderMaterial.new()
 m.shader = RUIN
 m.set_shader_parameter("part", part)
 m.set_shader_parameter("hot", a)
 m.set_shader_parameter("cold", b)
 m.render_priority = 10
 return m
func ball(part, r, a, b):
 var m = MeshInstance3D.new()
 var s = SphereMesh.new()
 s.radius = r
 s.height = r * 2.0
 s.radial_segments = 96
 s.rings = 48
 m.mesh = s
 m.material_override = paint(part, a, b)
 m.cast_shadow = 0
 add_child(m)
 return m
func plate(part, r, a, b):
 var m = MeshInstance3D.new()
 var s = PlaneMesh.new()
 s.size = Vector2.ONE * r * 2.0
 m.mesh = s
 m.material_override = paint(part, a, b)
 m.cast_shadow = 0
 add_child(m)
 return m

## Rock torn from a world, or the suns of a galaxy, each on a course of its own.
func debris(n):
 var world_ = kind == "World breaker"
 var rng = RandomNumberGenerator.new()
 rng.seed = 5
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 if world_:
  var b = SphereMesh.new()
  b.radius = 1.0
  b.height = 2.0
  b.radial_segments = 7
  b.rings = 4
  var st = SurfaceTool.new()
  st.create_from(b, 0)
  var data = MeshDataTool.new()
  data.create_from_surface(st.commit(), 0)
  for i in data.get_vertex_count():
   var v = data.get_vertex(i)
   data.set_vertex(i, v * (0.7 + 0.5 * absf(sin(v.x * 5.0 + 1.0) * cos(v.y * 4.0 + v.z * 3.0))) * Vector3(1.2, 0.7, 0.95))
  var arr = ArrayMesh.new()
  data.commit_to_surface(arr)
  var tidy = SurfaceTool.new()
  tidy.create_from(arr, 0)
  tidy.generate_normals()
  mm.mesh = tidy.commit()
 else:
  var q = QuadMesh.new()
  q.size = Vector2.ONE
  mm.mesh = q
 mm.instance_count = n
 for k in n:
  var u = Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
  if world_:
   var big = size * (0.035 + 0.2 * pow(rng.randf(), 4.0))
   flights.append({"at": u * (size * rng.randf_range(0.2, 0.92)), "go": (u + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.25) * size * rng.randf_range(0.25, 1.5) * (0.5 + 0.03 * size / big), "big": big, "spin": Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized(), "rate": rng.randf_range(0.4, 3.0)})
   mm.set_instance_color(k, Color("6a5a4c").lerp(Color("b98f66"), rng.randf()))
  else:
   var a = rng.randf() * TAU
   var r = size * pow(rng.randf(), 0.6)
   flights.append({"a": a, "r": r, "y": rng.randfn() * size * 0.03, "big": size * rng.randf_range(0.012, 0.045), "go": u * size * rng.randf_range(1.0, 5.0)})
   mm.set_instance_color(k, Color("ffd9a0").lerp(Color("9fc0ff"), r / size))
 chunks = MultiMeshInstance3D.new()
 chunks.multimesh = mm
 if world_:
  var mat = StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo = true
  mat.roughness = 0.95
  mat.emission_enabled = true
  mat.emission = Color(1.0, 0.32, 0.06)
  mat.emission_energy_multiplier = 0.0
  chunks.material_override = mat
 else:
  var mat = view.glow(Color.WHITE)
  mat.vertex_color_use_as_albedo = true
  chunks.material_override = mat
 chunks.cast_shadow = 0
 chunks.visible = not world_
 add_child(chunks)

func hide_it():
 strip(view, view.nodes[place])
 if view.nodes[place] is MeshInstance3D: view.nodes[place].mesh = null

## Everything that made up the thing itself, but not its moons.
static func strip(view_, node):
 for c in node.get_children():
  if c in view_.nodes.values(): continue
  strip(view_, c)
  if c is VisualInstance3D and not c is Label3D: c.visible = false

func _process(delta):
 t += delta
 if view == null or not view.nodes.has(place) or not is_instance_valid(view.nodes[place]): return
 global_position = view.nodes[place].global_position
 view.yaw += delta * 0.07
 var charge = clampf(t / FALL, 0.0, 1.0)
 var after = maxf(0.0, t - FALL)
 # Close at first, then thrown back by the blast.
 view.distance = size * lerpf(6.5, 5.0, charge) if after == 0.0 else size * lerpf(5.0, 6.5 + grow * 2.2, 1.0 - exp(-after * 0.9))
 view.bounds[0] = 0.01
 var quake = 0.02 * charge * charge if after == 0.0 else 0.16 * exp(-after * 1.3)
 view.cam.h_offset = randf_range(-1.0, 1.0) * quake * size
 view.cam.v_offset = randf_range(-1.0, 1.0) * quake * size
 if after == 0.0:
  core.material_override.albedo_color.a = charge * (0.9 if kind == "World breaker" else 1.0)
  core.scale = Vector3.ONE * (0.3 + (0.9 if not disc else 0.25) * charge) * (1.0 + 0.1 * sin(t * 38.0))
  if kind == "Nova bomb": core.scale = Vector3.ONE * lerpf(2.2, 0.35, pow(charge, 3.0)) * (1.0 + 0.12 * sin(t * 26.0))
 if beam:
  beam.visible = t > 0.6 and t < FALL + 0.2
  beam.scale.x = 0.7 + 0.5 * absf(sin(t * 31.0))
  beam.scale.z = beam.scale.x
  cracks.material_override.set_shader_parameter("age", clampf((t - 0.8) / (FALL - 0.8), 0.0, 1.0))
  cracks.visible = after == 0.0
 if disc:
  disc.material_override.set_shader_parameter("age", clampf(t / 8.5, 0.0, 1.0))
  disc.scale = Vector3.ONE * lerpf(1.4, 0.8, smoothstep(0.0, 7.0, t))
  disc.rotation = Vector3(0.3, -t * 0.6, 0.2)
  hole.scale = Vector3.ONE * size * maxf(0.001, 0.42 * smoothstep(1.2, FALL + 1.5, t) * (1.0 if kind == "Black hole weapon" else 0.6))
  # The light of the star is drawn out and in.
  if not broke: view.nodes[place].scale = Vector3.ONE * maxf(0.02, 1.0 - 0.98 * pow(charge, 2.0))
 if chunks: fly(after, delta)
 if after > 0.0 and not broke:
  broke = true
  hide_it()
  view.nodes[place].scale = Vector3.ONE
  chunks_out()
  for m in [shell, ring, ring2]: m.visible = true
  if sound.is_valid(): sound.call("impact")
 if broke:
  var out = 1.0 - exp(-after * 0.75)
  var age = clampf(after / (LONG - FALL - 0.6), 0.0, 1.0)
  shell.scale = Vector3.ONE * size * (0.3 + grow * 0.55 * out)
  ring.scale = Vector3.ONE * size * (0.3 + grow * 1.5 * out)
  ring2.scale = Vector3.ONE * size * (0.3 + grow * 0.95 * out)
  for m in [shell, ring, ring2]: m.material_override.set_shader_parameter("age", age)
  flash.material_override.albedo_color.a = (1.0 if not disc else 0.6) * exp(-after * 2.4)
  flash.scale = Vector3.ONE * (1.0 + 2.5 * exp(-after * 3.0))
  core.scale = Vector3.ONE * ((1.6 if not disc else 0.7) * exp(-after * 0.6) + 0.12)
  core.material_override.albedo_color = Color(1.0, 0.7, 0.4, exp(-after * 0.45)) if kind != "Nova bomb" else Color(0.8, 0.92, 1.0, 0.25 + 0.75 * exp(-after * 0.4))
 glare.light_energy = 1.6 * charge if not broke else (14.0 if not disc else 5.0) * exp(-after * 1.8)

func chunks_out(): if chunks: chunks.visible = true

func fly(after, _delta):
 var mm = chunks.multimesh
 if kind == "World breaker":
  if after == 0.0: return
  var gone = (1.0 - exp(-after * 0.55)) / 0.55
  chunks.material_override.emission_energy_multiplier = 2.6 * exp(-after * 0.7)
  for k in mm.instance_count:
   var e = flights[k]
   mm.set_instance_transform(k, Transform3D(Basis(e.spin, after * e.rate).scaled(Vector3.ONE * e.big), e.at + e.go * gone))
  return
 # Suns wind inward, and the last of them are flung out again.
 var turn_ = view.cam.global_basis
 for k in mm.instance_count:
  var e = flights[k]
  var f = clampf(t / (FALL * (0.55 + 0.6 * e.r / size)), 0.0, 1.0)
  var r = e.r * (1.0 - f * f)
  var a = e.a + t * 0.6 + 7.0 * f * f
  var pt = Vector3(cos(a) * r, e.y * (1.0 - f), sin(a) * r)
  if after > 0.0: pt = e.go * (1.0 - exp(-after * 0.5))
  mm.set_instance_transform(k, Transform3D(turn_.scaled(Vector3.ONE * e.big * (1.0 if after == 0.0 else exp(-after * 0.35))), pt))

func finish():
 if view:
  view.cam.h_offset = 0.0
  view.cam.v_offset = 0.0
 queue_free()

## What is left of a world: a slow swarm of its own rock along the way it used to go.
static func wreck(view, name, wide):
 var node = view.nodes[name]
 strip(view, node)
 if node is MeshInstance3D: node.mesh = null
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(name)
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 var b = SphereMesh.new()
 b.radius = 1.0
 b.height = 2.0
 b.radial_segments = 6
 b.rings = 3
 mm.mesh = b
 mm.instance_count = 90
 for k in 90:
  var big = wide * (0.03 + 0.24 * pow(rng.randf(), 5.0))
  var pt = Vector3(rng.randfn(), rng.randfn() * 0.4, rng.randfn()) * wide * 0.9
  mm.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU).scaled(Vector3(1.3, 0.7, 1.0) * big), pt))
  mm.set_instance_color(k, Color("5c5148").lerp(Color("9a7d60"), rng.randf()))
 var m = MultiMeshInstance3D.new()
 m.multimesh = mm
 var mat = StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo = true
 mat.roughness = 0.95
 m.material_override = mat
 node.add_child(m)
 node.add_child(view.flare(wide * 1.4, Color(1.0, 0.4, 0.15, 0.35)))
