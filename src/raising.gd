extends Node3D
## A wonder going up: masonry rises course by course behind scaffolds and cranes while dust drifts off the site.
var g
var i = -1
var at = Vector3.UP
var base = 0.0
var tall = 0.5
var wide = 0.4
var mats = []
var frames = []
var dust
var fine = 1.0
var kind = ""
## Whether the wonder is one piece on its own foot, so that all the rest near it is the old town.
var whole = false
## The town is laid out anew around a wonder while the game runs on. Until that is done its old houses would stand on the site.
var held = 0.0
const HOLD = 8.0
func laid():
 var scape = g.scape
 if scape.work or scape.again: return false
 for j in [i] + g.w.tiles[i].adj:
  if scape.cache.has(j) and scape.cache[j][1].any(func(e): return e[0] == kind): return true
 return false
## True once the scene may go on. The site is measured again as soon as the new town stands.
func ready(delta):
 if held < 0.0: return true
 held += delta
 if not laid() and held < HOLD: return false
 for c in get_children():
  remove_child(c)
  c.queue_free()
 frames.clear()
 setup(g, i, kind)
 held = -1.0
 return true

func setup(globe, id, k):
 g = globe
 i = id
 kind = k
 var t = g.w.tiles[i]
 var e = g.w.carve.get(i)
 var scape = g.scape
 at = e.at if e else t.p
 base = e.base if e and e.d.has("c") else g.scape.level(at, i)
 var W = scape.width()
 var size = e.k if e else 1.0
 # A wonder in a city centre is seated by the town around it.
 var heart = scape.hearts.get(i)
 if heart:
  e = null
  at = heart[0]
  base = heart[1]
  size = heart[2]
 var box = scape.meshes[k].get_aabb() if scape.meshes.has(k) else AABB(Vector3.ZERO, Vector3(0.5, 0.3, 0.5))
 tall = maxf(0.12, box.end.y) * W * size * 1.04
 wide = 0.8 * size * maxf(box.size.x, box.size.z) * W
 mats = scape.materials().filter(func(m): return m.shader == scape.mat.shader)
 var frame = Basis(e.ex, at, e.ez) if e else (g.pose(at) * Basis(Vector3.UP, heart[3] if heart else 0.0))
 var hx = maxf(0.08, box.size.x * 0.5) * size + 0.02
 var hz = maxf(0.08, box.size.z * 0.5) * size + 0.02
 var own = ShaderMaterial.new()
 own.shader = scape.mat.shader
 own.set_shader_parameter("lone", 1.0)
 own.set_shader_parameter("gait", 0.0)
 var stand = func(k, x, z, turn, big):
  if not scape.meshes.has(k): return
  var m = MeshInstance3D.new()
  m.mesh = scape.meshes[k]
  m.material_override = own
  var v = (at + (frame.x * x + frame.z * z) * g.w.spacing).normalized()
  var b = (g.pose(v) * Basis(Vector3.UP, scape.yaw_to(v, (v + frame.z * 0.05).normalized()) + turn)).scaled_local(Vector3.ONE * W * big)
  m.transform = Transform3D(b, v * (g.R + base - 0.004 * W))
  m.set_meta("rest", m.transform)
  add_child(m)
  frames.append([m, k])
 # Scaffolds shrink with a small work, so that they dress it rather than bury it.
 fine = clampf(size / 0.8, 0.42, 1.1)
 var step = 0.075 * fine
 for n in int(hx * 2.0 / step) + 1:
  var x = -hx + n * step
  if n % 2 == 0:
   stand.call("Scaffold", x, hz, 0.0, 1.2 * fine)
   stand.call("Scaffold", x, -hz, PI, 1.2 * fine)
 for n in int(hz * 2.0 / step) + 1:
  var z = -hz + n * step
  if n % 2 == 1:
   stand.call("Scaffold", hx, z, PI * 0.5, 1.2 * fine)
   stand.call("Scaffold", -hx, z, -PI * 0.5, 1.2 * fine)
 stand.call("Crane", hx + 0.03, hz + 0.03, PI * 1.25, 1.6 * fine)
 stand.call("Crane", -hx - 0.03, -hz - 0.03, PI * 0.25, 1.6 * fine)
 stand.call("Work yard", hx + 0.05, 0.0, 0.0, 1.3 * fine)
 stand.call("Work yard", -hx * 0.5, hz + 0.06, 0.4, 1.3 * fine)
 dust = CPUParticles3D.new()
 dust.amount = 46
 preload("res://src/motes.gd").still(dust)
 dust.lifetime = 1.7
 dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
 dust.emission_box_extents = Vector3(hx * W, 0.01, hz * W)
 dust.direction = Vector3.UP
 dust.gravity = Vector3.ZERO
 dust.spread = 40.0
 dust.initial_velocity_min = 0.03
 dust.initial_velocity_max = 0.09
 dust.scale_amount_min = 0.5
 dust.scale_amount_max = 1.5
 var quad = QuadMesh.new()
 quad.size = Vector2.ONE * 0.09
 var m = StandardMaterial3D.new()
 m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
 m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 m.vertex_color_use_as_albedo = true
 var soft = GradientTexture2D.new()
 soft.fill = GradientTexture2D.FILL_RADIAL
 soft.fill_from = Vector2(0.5, 0.5)
 soft.fill_to = Vector2(0.5, 0.0)
 soft.gradient = Gradient.new()
 soft.gradient.colors = PackedColorArray([Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
 m.albedo_texture = soft
 quad.material = m
 dust.mesh = quad
 var fade = Gradient.new()
 fade.colors = PackedColorArray([Color(0.78, 0.68, 0.52, 0.0), Color(0.78, 0.68, 0.52, 0.4), Color(0.8, 0.74, 0.62, 0.0)])
 fade.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
 dust.color_ramp = fade
 dust.transform = Transform3D(frame.orthonormalized(), at * (g.R + base + 0.01))
 add_child(dust)
 whole = false
 for j in [i] + g.w.tiles[i].adj:
  if scape.cache.has(j): for q in scape.cache[j][1]: if q[0] == kind and q[1].origin.normalized().distance_to(at) < 0.03 * g.w.spacing: whole = true
 progress(0.0)

func progress(f):
 var up = (g.land.global_transform.basis * at).normalized()
 var foot = g.land.global_transform * (at * (g.R + base - 0.02 * tall))
 # Foundations go quickly, the crown last and slowest.
 var h = tall * (0.03 + 1.02 * (1.0 - pow(1.0 - f, 1.35)))
 var open = f < 1.0
 for m in mats:
  m.set_shader_parameter("raising", Vector4(foot.x, foot.y, foot.z, h if open else -1.0))
  m.set_shader_parameter("raising_up", Vector4(up.x, up.y, up.z, wide))
  m.set_shader_parameter("clearing", Vector4(g.cam.global_position.x, g.cam.global_position.y, g.cam.global_position.z, (1.0 - smoothstep(0.86, 1.0, f)) if whole else -1.0))
 var grow = smoothstep(0.0, 0.12, f) * (1.0 - smoothstep(0.88, 1.0, f))
 visible = grow > 0.01 or f < 0.5
 for e in frames:
  var tr = e[0].get_meta("rest")
  # Scaffolds climb with the walls.
  var lift = maxf(1.0, minf(h, tall * 0.8) / (0.085 * fine * g.scape.width())) if e[1] == "Scaffold" else (clampf(tall / (0.13 * fine * g.scape.width()), 1.0, 3.2) if e[1] == "Crane" else 1.0)
  tr.basis = tr.basis.scaled_local(Vector3(1.0, lift, 1.0) * maxf(0.01, grow))
  if e[1] == "Crane": tr.basis = tr.basis * Basis(Vector3.UP, 0.7 * sin(f * 19.0 + e[0].position.x * 9.0))
  e[0].transform = tr
 if is_instance_valid(dust): dust.emitting = f > 0.02 and f < 0.93

func finish():
 for m in mats:
  m.set_shader_parameter("raising", Vector4(0, 0, 0, -1))
  m.set_shader_parameter("clearing", Vector4(0, 0, 0, -1))
 queue_free()
