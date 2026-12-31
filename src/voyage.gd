extends RefCounted
## How craft go from place to place on the maps beyond the planet. Within a star system they burn all the way, between stars they
## ride in a bubble with the light drawn out behind it, and between galaxies they go in at one rift and come out at another.
const BURN = preload("res://art/fireball.gdshader")
const Skirmish = preload("res://src/skirmish.gd")
const LIGHT = {"planetary": Color("8fd0ff"), "stellar": Color("5fe6ff"), "galactic": Color("b56bff")}

## A burst that always faces the eye: 0 fire, 1 a ring that runs outward, 2 a glint, 3 a hole.
static func burst(parent, at, size, long, mode, tone):
 var m = MeshInstance3D.new()
 var q = QuadMesh.new()
 q.size = Vector2.ONE * 2.0
 m.mesh = q
 m.scale = Vector3.ONE * size
 var mat = ShaderMaterial.new()
 mat.shader = BURN
 mat.set_shader_parameter("mode", mode)
 mat.set_shader_parameter("tone", Vector3(tone.r, tone.g, tone.b))
 mat.set_shader_parameter("chance", randf())
 mat.render_priority = 3
 m.material_override = mat
 m.cast_shadow = 0
 parent.add_child(m)
 m.position = at
 var tw = m.create_tween()
 tw.tween_method(func(a): mat.set_shader_parameter("age", a), 0.0, 1.0, long)
 tw.tween_callback(m.queue_free)
 return m

## What a craft under way carries with it, as part of the craft: it is one long with the nose to -Z.
static func wake(sc, ship, scale, tone):
 var light = LIGHT[scale].lerp(tone.lightened(0.3), 0.25)
 var back = sc.flare(1.3, Color(light, 0.9))
 back.position.z = 0.62
 ship.add_child(back)
 var tails = [[Vector3.ZERO, 5.0, 0.055]] if scale == "planetary" else [[Vector3(0.1, 0, 0), 4.5, 0.04], [Vector3(-0.1, 0, 0), 4.5, 0.04]]
 for e in tails:
  var m = Skirmish.rod(ship, e[2], e[1], light, 1.1)
  m.visible = true
  m.rotation.x = PI / 2
  m.position = e[0] + Vector3(0, 0, 0.6 + e[1] * 0.5)
 if scale == "stellar":
  # The bubble, and starlight drawn out into threads as it goes by.
  var b = MeshInstance3D.new()
  var s = SphereMesh.new()
  s.radius = 0.62
  s.height = 1.24
  b.mesh = s
  b.scale = Vector3(0.8, 0.65, 1.7)
  b.material_override = sc.HullWork.sheen(Color(light, 1.0))
  ship.add_child(b)
  for k in 9:
   var a = k * 2.4
   var m = Skirmish.rod(ship, 0.009, 2.0 + 0.7 * (k % 3), Color("cfeaff"), 0.8)
   m.visible = true
   m.rotation.x = PI / 2
   m.position = Vector3(cos(a) * (0.7 + 0.14 * (k % 3)), sin(a) * (0.6 + 0.12 * (k % 3)), 0.5 * sin(k * 1.3))
 elif scale == "galactic":
  var m = MeshInstance3D.new()
  var q = QuadMesh.new()
  q.size = Vector2.ONE * 1.9
  m.mesh = q
  m.material_override = ShaderMaterial.new()
  m.material_override.shader = preload("res://art/veil.gdshader")
  m.material_override.set_shader_parameter("tint", light)
  m.position.z = -0.95
  ship.add_child(m)

static func leave(sc, at, size, scale):
 burst(sc, at, size * 1.6, 0.55, 2, LIGHT[scale])
 burst(sc, at, size * 1.5, 0.9, 1, LIGHT[scale])
 if scale == "galactic": burst(sc, at, size * 1.2, 1.3, 3, LIGHT[scale])
static func arrive(sc, at, size, scale):
 burst(sc, at, size * 2.1, 0.7, 2, LIGHT[scale])
 burst(sc, at, size * 1.9, 1.0, 1, LIGHT[scale])
 if scale == "galactic": burst(sc, at, size * 1.3, 1.1, 3, LIGHT[scale])

## The way made since the map was last drawn, flown before the player's eyes. The craft itself waits unseen meanwhile.
static func flight(sc, kind, tone, a, b, size, scale, done):
 var ship = Node3D.new()
 var body = sc.craft(sc.craft_kind(kind), tone)
 ship.add_child(body)
 wake(sc, ship, scale, tone)
 sc.add_child(ship)
 var way = b - a
 var long = clampf(0.75 + 0.05 * way.length() / maxf(size, 0.1), 0.9, 1.7)
 var face = Basis.looking_at(way.normalized(), Vector3.UP if absf(way.normalized().y) < 0.97 else Vector3.RIGHT)
 var bow = Vector3(0, way.length() * 0.06, 0)
 var go = func(f):
  ship.position = a.lerp(b, f) + bow * 4.0 * f * (1.0 - f)
  # Drawn out while it is fastest.
  var pull = 1.0 + (0.8 if scale != "planetary" else 0.25) * sin(f * PI)
  ship.basis = face * Basis.from_scale(Vector3(size, size, size * pull))
 go.call(0.0)
 leave(sc, a, size, scale)
 var tw = ship.create_tween()
 tw.tween_method(go, 0.0, 1.0, long).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
 tw.tween_callback(func():
  arrive(sc, b, size, scale)
  if done.is_valid(): done.call()
  ship.queue_free())
 return ship
