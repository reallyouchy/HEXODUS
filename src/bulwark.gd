extends RefCounted
## Shields. The works that raise one stand round what they guard and are all that can be seen of it, until something strikes: then
## the shell lights where it was hit and fades again.
const LIT = [Color("7fe0ff"), Color("58ffd6"), Color("c08cff")]
const LEVELS = {"planetary": 0, "stellar": 1, "galactic": 2}
static func name_of(scale): return preload("res://src/tempests.gd").SHIELDS[scale]
## Whether anyone's shield stands round a place.
static func over(sim, scale, place):
 var home_ = scale == "planetary" and sim.Realms.kind(sim, scale, place) == "Home"
 for f in sim.players:
  if not f.has("realm"): continue
  if name_of(scale) in sim.Realms.stands(f, place): return true
  if home_ and (f.realm.get("guard", false) or "Planetary defense" in f.realm.get("done", [])): return true
 return false

## Three hoops round the thing itself, with the emitters set along them.
static func cage(sc, r, scale, tone):
 var t = LEVELS[scale]
 var n = Node3D.new()
 var hull = sc.skin(Color("bcc6d0"), 0.75)
 var dark = sc.skin(Color("333c48"), 0.6)
 var lamp = sc.skin(LIT[t], 0.0, 1.7)
 var mark = sc.skin(tone.lightened(0.15), 0.1, 0.7)
 for k in 3:
  var hoop = Node3D.new()
  hoop.rotation = [Vector3(0.12, 0, 0.1), Vector3(PI / 2 - 0.5, 0, 0.35), Vector3(PI / 2 + 0.5, 0, -0.6)][k]
  n.add_child(hoop)
  sc.part(hoop, sc.hoop(r * 0.994, r * 1.006), hull)
  sc.part(hoop, sc.hoop(r * 1.012, r * 1.016), lamp)
  for j in 6:
   var pod = Node3D.new()
   var a = TAU * (j + 0.3 * k) / 6.0
   pod.position = Vector3(cos(a), 0, sin(a)) * r
   pod.rotation.y = -a
   hoop.add_child(pod)
   var u = r * 0.06
   sc.part(pod, sc.brick(Vector3(1.0, 0.7, 1.7) * u), hull)
   sc.part(pod, sc.brick(Vector3(0.5, 0.74, 0.5) * u), mark, Vector3(u * 0.3, 0, 0))
   sc.part(pod, sc.tube(u * 0.25, u * 0.9, u * 0.7), dark, Vector3(u * 0.8, 0, 0), Vector3(0, 0, PI / 2))
   sc.part(pod, sc.tube(u * 0.6, u * 0.08), lamp, Vector3(u * 1.25, 0, 0), Vector3(0, 0, PI / 2))
   for s in [-1, 1]: sc.part(pod, sc.brick(Vector3(0.08, 0.9, 1.4) * u), sc.skin(Color("284a86"), 0.7), Vector3(-u * 0.2, s * u * 1.0, 0))
 return n

## The shell itself, struck from `from`. It is gone again within a few seconds.
static func flare_up(sc, node, r, scale, from, long = 2.6):
 var m = MeshInstance3D.new()
 var s = SphereMesh.new()
 s.radius = r
 s.height = r * 2.0
 s.radial_segments = 72
 s.rings = 36
 m.mesh = s
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/bulwark.gdshader")
 mat.set_shader_parameter("tone", LIT[LEVELS[scale]])
 mat.set_shader_parameter("struck", from.normalized())
 mat.set_shader_parameter("age", 0.0)
 m.material_override = mat
 m.cast_shadow = 0
 m.name = "Bulwark"
 node.add_child(m)
 m.global_rotation = Vector3.ZERO
 var tw = m.create_tween()
 tw.tween_method(func(a): mat.set_shader_parameter("age", a), 0.0, 1.0, long)
 tw.tween_callback(m.queue_free)
 return m
