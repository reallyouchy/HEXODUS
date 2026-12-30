extends RefCounted
## Fights between ships, each class with its own way of making war: streams of light bolts, broadsides and beams, the one
## great shot of a siege gun, wings of small craft, and missiles that arrive on a tail of smoke.
static var glows = {}
static func glow(col, much = 2.4):
 var k = [col, much]
 if not glows.has(k):
  var m = StandardMaterial3D.new()
  m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
  m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
  m.cull_mode = BaseMaterial3D.CULL_DISABLED
  m.albedo_color = Color(col.r * much, col.g * much, col.b * much, 1.0)
  glows[k] = m
 return glows[k]

static var lights = {}
static func light(col, much):
 var k = [col, much]
 if not lights.has(k):
  lights[k] = ShaderMaterial.new()
  lights[k].shader = preload("res://art/bolt.gdshader")
  lights[k].set_shader_parameter("tone", Vector3(col.r, col.g, col.b))
  lights[k].set_shader_parameter("much", much)
 return lights[k]

static func rod(stage, r, long, col, much = 2.4):
 var m = MeshInstance3D.new()
 var c = CapsuleMesh.new()
 # Its light falls off towards the edge, so it is made wider than it looks.
 r *= 1.7
 c.radius = r
 c.height = maxf(long, r * 2.1)
 c.radial_segments = 14
 c.rings = 3
 m.mesh = c
 m.material_override = light(col, much)
 m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 m.visible = false
 stage.add_child(m)
 return m
static func aim(m, a, b):
 var way = (b - a).normalized()
 m.basis = Basis(Quaternion(Vector3.UP, way)) if absf(way.y) < 0.999 else Basis.IDENTITY

## A burst: a flash, a ring that runs outward, and sparks that cool as they go.
static func burst(sc, stage, p, size, col, wait):
 var f = sc.flare(size * 1.6, Color(col.lerp(Color.WHITE, 0.35), 0.95))
 f.position = p
 f.scale = Vector3.ONE * 0.01
 stage.add_child(f)
 var ring = MeshInstance3D.new()
 var t = TorusMesh.new()
 t.inner_radius = 0.93
 t.outer_radius = 1.0
 t.rings = 36
 t.ring_segments = 4
 ring.mesh = t
 ring.material_override = glow(col, 1.0).duplicate()
 ring.position = p
 ring.rotation = Vector3(p.x * 9.0, 0, p.z * 7.0 + 0.6)
 ring.scale = Vector3.ONE * 0.01
 ring.visible = false
 stage.add_child(ring)
 var s = CPUParticles3D.new()
 s.emitting = false
 s.one_shot = true
 s.explosiveness = 0.95
 s.amount = 18
 preload("res://src/motes.gd").still(s)
 s.lifetime = 0.8
 s.direction = Vector3.UP
 s.spread = 180.0
 s.gravity = Vector3.ZERO
 s.initial_velocity_min = size * 0.7
 s.initial_velocity_max = size * 2.2
 s.damping_min = size
 s.damping_max = size * 1.6
 var bit = SphereMesh.new()
 bit.radius = size * 0.03
 bit.height = size * 0.06
 bit.radial_segments = 6
 bit.rings = 3
 bit.material = glow(col.lerp(Color("ffe0a0"), 0.5), 2.0)
 s.mesh = bit
 var fade = Curve.new()
 fade.add_point(Vector2(0, 1))
 fade.add_point(Vector2(1, 0))
 s.scale_amount_curve = fade
 s.position = p
 stage.add_child(s)
 var tw = stage.create_tween()
 tw.tween_interval(wait)
 tw.tween_callback(func(): ring.visible = true; s.emitting = true)
 tw.tween_property(f, "scale", Vector3.ONE, 0.09)
 tw.parallel().tween_property(ring, "scale", Vector3.ONE * size * 1.5, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
 tw.parallel().tween_property(ring.material_override, "albedo_color", Color(0, 0, 0, 0), 0.6)
 tw.parallel().tween_property(f, "scale", Vector3.ONE * 0.01, 0.5).set_delay(0.1)

static func bolt(sc, stage, a, b, size, col, wait, fast = 0.22, thick = 0.012, hit = true):
 var m = rod(stage, size * thick, size * 0.28, col)
 aim(m, a, b)
 m.position = a
 var tw = stage.create_tween()
 tw.tween_interval(wait)
 tw.tween_callback(func(): m.visible = true)
 tw.tween_property(m, "position", b, fast)
 tw.tween_callback(func(): m.visible = false)
 if hit: burst(sc, stage, b, size * 0.2, col, wait + fast)

static func beam(sc, stage, a, b, size, col, wait, thick = 0.03, long = 0.35):
 for k in 2:
  var m = rod(stage, size * thick * [1.0, 0.4][k], a.distance_to(b), [col, Color.WHITE][k], [0.7, 2.0][k])
  aim(m, a, b)
  m.position = (a + b) / 2.0
  var tw = stage.create_tween()
  tw.tween_interval(wait)
  tw.tween_callback(func(): m.visible = true)
  tw.tween_property(m, "scale", Vector3(0.05, 1, 0.05), long).set_ease(Tween.EASE_IN)
  tw.tween_callback(func(): m.visible = false)
 burst(sc, stage, b, size * 0.32, col, wait + 0.04)

static func missile(sc, stage, a, b, size, wait, kind, col):
 var m = sc.craft(kind, col)
 m.scale = Vector3.ONE * size * 0.4
 m.visible = false
 stage.add_child(m)
 var trail = CPUParticles3D.new()
 trail.amount = 60
 preload("res://src/motes.gd").still(trail)
 trail.lifetime = 0.9
 trail.local_coords = false
 trail.emitting = false
 trail.gravity = Vector3.ZERO
 trail.spread = 14.0
 trail.initial_velocity_max = size * 0.05
 var puff = QuadMesh.new()
 puff.size = Vector2.ONE * size * 0.16
 var mat = glow(Color(0.8, 0.6, 0.45), 0.32).duplicate()
 mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
 mat.albedo_texture = sc.spot()
 puff.material = mat
 trail.mesh = puff
 stage.add_child(trail)
 var bend = (a + b) / 2.0 + Vector3(0, size * 0.6, 0) + (b - a).cross(Vector3.UP).normalized() * size * 0.5
 var fly = func(t):
  var p = a.lerp(bend, t).lerp(bend.lerp(b, t), t)
  var q = a.lerp(bend, t + 0.02).lerp(bend.lerp(b, t + 0.02), t + 0.02)
  m.position = p
  trail.position = p
  if p.distance_to(q) > 0.0001: m.basis = Basis.looking_at(q - p, Vector3.UP if absf((q - p).normalized().y) < 0.98 else Vector3.RIGHT).scaled(Vector3.ONE * size * 0.4)
 var tw = stage.create_tween()
 tw.tween_interval(wait)
 tw.tween_callback(func(): m.visible = true; trail.emitting = true)
 tw.tween_method(fly, 0.0, 1.0, 0.95).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
 tw.tween_callback(func(): m.visible = false; trail.emitting = false)
 burst(sc, stage, b, size * 1.25, Color(1.0, 0.62, 0.3), wait + 0.95)
 for k in 4: burst(sc, stage, b + Vector3(sin(k * 2.1), cos(k * 3.0), cos(k * 1.7)) * size * 0.3, size * 0.4, Color(1.0, 0.75, 0.4), wait + 1.02 + 0.07 * k)

static func rage(sc, at, size, how, tone, down):
 var stage = Node3D.new()
 sc.add_child(stage)
 stage.position = at
 var rng = RandomNumberGenerator.new()
 rng.randomize()
 var foe = Color(1.0, 0.5, 0.25)
 var spin = rng.randf() * TAU
 var a = Vector3(cos(spin), 0.35, sin(spin)) * size * 1.6
 var b = a.normalized() * size * 0.95 if down else Vector3(-cos(spin), 0.1, -sin(spin)) * size * 1.2
 var off = func(n): return Vector3(rng.randfn(), rng.randfn() * 0.5, rng.randfn()) * size * n
 match how:
  "Ballistic":
   missile(sc, stage, a * 1.8, b * 0.4, size, 0.0, {"planetary": "Rail missile", "stellar": "Nova torpedo"}.get(sc.realm_scale(), "Void torpedo"), tone)
  "Siege":
   # It gathers, it fires once, and everything shakes.
   var gather = sc.flare(size * 1.1, Color(tone.lightened(0.4), 0.9))
   gather.position = a
   gather.scale = Vector3.ONE * 0.01
   stage.add_child(gather)
   var tw = stage.create_tween()
   tw.tween_property(gather, "scale", Vector3.ONE, 0.6).set_ease(Tween.EASE_IN)
   tw.tween_property(gather, "scale", Vector3.ONE * 0.01, 0.25)
   beam(sc, stage, a, b * 0.6, size, tone.lightened(0.3), 0.6, 0.075, 0.7)
   burst(sc, stage, b * 0.6, size * 1.1, foe, 0.66)
   for k in 5: burst(sc, stage, b * 0.6 + off.call(0.25), size * 0.35, Color(1.0, 0.7, 0.35), 0.8 + 0.12 * k)
  "Carrier":
   for k in 12:
    var m = sc.craft("Orbital interceptor", tone)
    m.scale = Vector3.ONE * size * 0.13
    stage.add_child(m)
    var from = a + off.call(0.12)
    var past = -a * 0.9 + off.call(0.2)
    var side = off.call(0.35)
    var go = func(t):
     var p = from.lerp(past, t) + side * sin(t * PI) + Vector3(0, size * 0.25, 0) * sin(t * PI)
     var q = from.lerp(past, t + 0.02) + side * sin((t + 0.02) * PI) + Vector3(0, size * 0.25, 0) * sin((t + 0.02) * PI)
     m.position = p
     if p.distance_to(q) > 0.0001: m.basis = Basis.looking_at(q - p).scaled(Vector3.ONE * size * 0.13)
    go.call(0.0)
    var tw = stage.create_tween()
    tw.tween_interval(0.06 * k)
    tw.tween_method(go, 0.0, 1.0, 1.25)
    tw.tween_callback(func(): m.visible = false)
    bolt(sc, stage, from.lerp(past, 0.35) + side, b * 0.4 + off.call(0.15), size, tone.lightened(0.4), 0.45 + 0.06 * k, 0.14, 0.008)
  "Heavy", "":
   # Broadsides both ways, and beams between the shells.
   for k in 14: bolt(sc, stage, (a if k % 2 else b) + off.call(0.1), (b if k % 2 else a) * 0.8 + off.call(0.12), size, tone.lightened(0.35) if k % 2 else foe, 0.09 * k, 0.26, 0.022)
   for k in 3: beam(sc, stage, a + off.call(0.06), b * 0.8 + off.call(0.08), size, tone.lightened(0.3), 0.25 + 0.4 * k)
   beam(sc, stage, b + off.call(0.06), a * 0.85, size, foe, 0.6)
   burst(sc, stage, b * 0.8, size * 0.9, foe, 1.45)
  _:
   # Quick ships pour out light bolts and are gone before anything comes back.
   var col = tone.lightened(0.35) if how != "Mercenary" else Color("ffb040")
   for k in 30: bolt(sc, stage, a + off.call(0.07), b * 0.75 + off.call(0.11), size, col, 0.045 * k, 0.16, 0.009, k % 3 == 0)
   burst(sc, stage, b * 0.75, size * 0.6, foe, 1.4)
 var end = stage.create_tween()
 end.tween_interval(3.4)
 end.tween_callback(stage.queue_free)
