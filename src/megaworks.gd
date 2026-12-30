extends Node3D
## A wonder of space going up. Its parts are flown in and welded together while the years run past, then the camera goes
## round what has been made. Plays on the map of the star system, over the wonder that already stands there.
const RAISE = 6.0
const LONG = 15.0
var view
var work             # the wonder itself
var kind = ""
var span = 1.0       # how far out it reaches
var t = 0.0
var parts = []       # [node, where it belongs, its size, when it comes]
var swarms = []      # [multimesh, how many]
var ring
var tugs = []
var sparks = []
var flash
var start = 0.0
var sound = Callable()
var rang = false
var sky = null
var bright = 1.0

func setup(v, k):
 view = v
 kind = k
 for c in v.moving.get_children(): if c.get_meta("wonder", "") == k and not c.is_queued_for_deletion(): work = c
 if work == null: return false
 v.add_child(self)
 v.film = self
 v.clear_marks()
 # The heart of a galaxy is too bright to film as it is.
 if k in preload("res://src/grandworks.gd").AROUND:
  sky = v.cam.environment
  if sky:
   bright = sky.tonemap_exposure
   sky.tonemap_exposure = bright * 0.4
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(k)
 # How far it reaches as it is drawn on this map, where some are shown larger or smaller than they were made.
 var box = 0.0
 var list = work.find_children("*", "GeometryInstance3D", true, false)
 for m in list:
  if m is MultiMeshInstance3D:
   swarms.append([m.multimesh, m.multimesh.instance_count])
   m.multimesh.visible_instance_count = 0
   box = maxf(box, m.multimesh.get_aabb().size.x * 0.5 * m.global_basis.get_scale().x)
  elif m.material_override is ShaderMaterial and k in ["Ringworld", "Planet ring"]: ring = m.material_override
  else: parts.append([m, m.position, m.scale, 0.0])
  if m is MeshInstance3D: box = maxf(box, m.global_position.distance_to(work.global_position) + m.mesh.get_aabb().size.length() * 0.35 * m.global_basis.get_scale().x)
 for j in parts.size(): parts[j][3] = RAISE * 0.82 * j / maxf(1.0, parts.size())
 span = {"Ringworld": v.system.ring_at if "system" in v else box, "Space elevator": box * 0.85}.get(k, box)
 var craft_size = span * (0.035 if k == "Ringworld" else 0.11)
 for j in 7:
  var tug = v.craft("freighter" if j % 3 == 0 else "ship", Color("ffc86a"))
  add_child(tug)
  tug.scale = Vector3.ONE * craft_size
  tugs.append([tug, rng.randf() * TAU, rng.randf_range(0.5, 1.1) * (1.0 if j % 2 else -1.0), rng.randf_range(-0.35, 0.35), rng.randf_range(1.05, 1.3)])
 for j in 16:
  var f = v.flare(craft_size * 1.6, Color(0.75, 0.9, 1.0, 0.0) if j % 3 else Color(1.0, 0.75, 0.4, 0.0))
  add_child(f)
  sparks.append([f, rng.randf() * 9.0, Vector3.ZERO])
 flash = v.flare(span * 3.2, Color(1.0, 0.95, 0.85, 0.0))
 add_child(flash)
 var out = work.global_position
 # Begin on the side the star lights. A work round the star itself can be seen from anywhere.
 start = atan2(-out.z, -out.x) + 0.35 if out.length() > 0.1 else 0.6
 step(0.0)
 return true

func busy(): return t < RAISE
func done(): return smoothstep(0.0, 1.0, clampf(t / RAISE, 0.0, 1.0))

func finish():
 if sky: sky.tonemap_exposure = bright
 for e in parts: if is_instance_valid(e[0]):
  e[0].visible = true
  e[0].position = e[1]
  e[0].scale = e[2]
 for e in swarms: e[0].visible_instance_count = -1
 if ring: ring.set_shader_parameter("built", 1.0)
 if is_instance_valid(view):
  view.film = null
  view.eased = maxf(view.eased, span * 2.4)
 queue_free()

## A point of the wonder where something is being joined just now.
func seam(a, y):
 if kind in ["Ringworld", "Planet ring"]:
  a = TAU * done()
  return work.basis * (Vector3(cos(a), 0, sin(a)) * span * (1.0 if kind == "Ringworld" else 0.93) + Vector3.UP * y * span * 0.4)
 var live = parts.filter(func(e): return absf(e[3] + 0.6 - t) < 0.9)
 if live and not swarms: return work.basis * live[int(a * 7.0) % live.size()][1] + Vector3(sin(a * 5.0), y, cos(a * 3.0)) * span * 0.12
 return Vector3(cos(a) * 0.9, y * 1.8, sin(a) * 0.9) * span * 0.85

func step(delta):
 t += delta
 global_position = work.global_position
 for e in parts:
  var f = clampf((t - e[3]) / (RAISE * 0.18), 0.0, 1.0)
  var k = 1.0 - pow(1.0 - f, 3.0)
  e[0].visible = f > 0.0
  e[0].position = e[1] + (e[1].normalized() if e[1].length() > 0.01 else Vector3(0.5, 0.7, 0.5)) * span * 0.9 * (1.0 - k)
  e[0].scale = e[2] * maxf(0.001, lerpf(0.35, 1.0, k))
 for e in swarms: e[0].visible_instance_count = int(e[1] * done()) if busy() else -1
 if ring: ring.set_shader_parameter("built", done())
 var leave = smoothstep(RAISE - 0.4, RAISE + 1.4, t)
 for e in tugs:
  var a = e[1] + t * e[2]
  var far = span * (e[4] + leave * 1.8)
  var y = e[3] * span * (0.3 if kind == "Ringworld" else 1.0)
  e[0].position = Vector3(cos(a) * far, y, sin(a) * far)
  e[0].visible = leave < 0.98
  var ahead = global_position + Vector3(cos(a + 0.1 * signf(e[2])) * far, y, sin(a + 0.1 * signf(e[2])) * far)
  e[0].look_at(ahead)
 for e in sparks:
  var beat = fposmod(t * 3.1 + e[1], 1.0)
  if beat < e[0].get_meta("beat", 1.0): e[2] = seam(fposmod(t * 7.3 + e[1] * 3.0, TAU), 0.3 * sin(t * 11.0 + e[1] * 5.0))
  e[0].set_meta("beat", beat)
  e[0].position = e[2]
  e[0].material_override.albedo_color.a = (1.0 - beat) * 0.95 if busy() else 0.0
 # All its lamps come on at once.
 var pop = maxf(0.0, 1.0 - absf(t - RAISE - 0.15) * 2.2)
 flash.material_override.albedo_color.a = pop * 0.55
 if t >= RAISE and not rang:
  rang = true
  if sound.is_valid(): sound.call("discover")

func pose(a, tilt, far): return [Vector3(cos(a) * cos(tilt), sin(tilt), sin(a) * cos(tilt)) * span * far, Vector3.ZERO]

## Three shots: round the site while it is built, in close along the finished work, then back until all of it is seen.
func frame(cam, delta):
 step(delta)
 var a = start - 1.0 + t * 0.105
 var wide = 1.75 if kind == "Ringworld" else 3.0
 var one = pose(a, lerpf(0.55, 0.34, t / RAISE), lerpf(wide * 1.12, wide * 0.92, t / RAISE))
 var two
 if kind == "Ringworld":
  # Low over the land, with the far side of the ring standing up in the sky.
  var b = start + t * 0.1
  two = [Vector3(cos(b), 0, sin(b)) * (span * 0.88) + Vector3.UP * 0.34, Vector3(cos(b + 0.75), 0, sin(b + 0.75)) * (span * 0.98) - Vector3.UP * 0.12]
 else: two = pose(a + 0.25, 0.16, wide * 0.62)
 var three = pose(a + 0.35, 0.42, wide * lerpf(0.95, 1.25, clampf((t - 10.0) / 5.0, 0.0, 1.0)))
 var in_ = smoothstep(RAISE + 0.3, RAISE + 2.4, t)
 var out = smoothstep(10.0, 12.2, t)
 var eye = one[0].lerp(two[0], in_).lerp(three[0], out)
 var to = one[1].lerp(two[1], in_).lerp(three[1], out)
 cam.position = global_position + eye
 cam.look_at(global_position + to)
