extends SkeletonModifier3D
## What keeps a ruler from being a statue: they breathe, blink, shift their weight, hold your eye, glance away
## while they think, and let their brow and mouth show what they make of you. Laid over every baked action.
var eye_on            # the camera they are talking to
var mood = ""         # "", Pleased or Angry
var talking = false
var busy = 0.0        # one while their eyes are on their work
var partner           # someone beside them who is speaking
var calm = false
var seed_ = 0.0
var t = 0.0
var look = Vector2.ZERO
var dart = Vector2.ZERO
var next_dart = 1.0
var next_blink = 2.0
var shut = 0.0
var twice = false
var joy = 0.0
var ire = 0.0
var nature = "stern"   # how this face is set when nothing is asked of it
var face               # the mesh that carries the acting shapes
var keys = {}          # shape -> index
var now = {}           # what the face is doing
var beat = [{}, Vector3.ZERO]  # what it is moving toward: muscles, and the set of the head
var beat_left = 0.0
var rate = 4.0
var poise = Vector3.ZERO
var last = ""
var seen = 0.0         # the instant of noticing you
var ids = {}

## Each nature acts from its own few thoughts: muscles, then the head's nod, turn and tilt.
const THOUGHTS = {
 "stern": [[{"frown": 0.55, "press": 0.5, "squint": 0.35}, [0.07, 0, 0]], [{"archL": 0.75, "frown": 0.2, "press": 0.35}, [-0.02, 0.06, 0.05]], [{"scorn": 0.4, "frown": 0.35, "squint": 0.45}, [-0.07, -0.08, 0]], [{"frown": 0.8, "flare": 0.4, "press": 0.7}, [0.11, 0, -0.03]]],
 "fierce": [[{"frown": 0.95, "flare": 0.7, "squint": 0.4}, [0.13, 0, 0]], [{"frown": 0.75, "snarl": 0.42, "archR": 0.4}, [0.05, 0.1, 0.07]], [{"scorn": 0.65, "frown": 0.6, "flare": 0.5}, [-0.1, -0.08, 0]], [{"frown": 0.6, "smirk": 0.5, "squint": 0.55}, [0.09, 0.05, -0.08]]],
 "proud": [[{"archR": 0.75, "scorn": 0.35, "squint": 0.2}, [-0.11, 0.07, 0]], [{"press": 0.4, "archL": 0.6, "archR": 0.3}, [-0.07, -0.05, 0.04]], [{"frown": 0.4, "squint": 0.5, "down": 0.25}, [-0.08, 0.04, 0]], [{"smirk": 0.35, "archL": 0.6, "squint": 0.3}, [-0.05, 0, -0.06]]],
 "grave": [[{"grief": 0.85, "down": 0.4, "press": 0.25}, [0.06, 0, 0.05]], [{"grief": 0.55, "frown": 0.6, "squint": 0.4}, [0.1, -0.05, 0]], [{"grief": 0.65, "press": 0.65}, [-0.03, 0.08, 0.06]], [{"frown": 0.5, "down": 0.45, "wide": 0.15}, [0.03, 0, -0.03]]],
 "wry": [[{"smirk": 0.75, "archR": 0.75, "squint": 0.25}, [0.04, 0.08, 0.09]], [{"squint": 0.6, "smirk": 0.35, "frown": 0.25}, [0.08, -0.05, -0.05]], [{"archL": 0.9, "press": 0.45}, [-0.04, 0.05, 0.07]], [{"scorn": 0.35, "archR": 0.6, "smirk": 0.4}, [-0.07, 0, 0]]],
 "warm": [[{"grief": 0.4, "smile": 0.35, "squint": 0.25}, [0.03, 0, 0.09]], [{"smile": 0.55, "squint": 0.45, "archL": 0.3}, [0.0, 0.07, 0.05]], [{"grief": 0.55, "press": 0.35, "frown": 0.2}, [0.07, -0.05, -0.06]], [{"archL": 0.45, "archR": 0.45, "smile": 0.25}, [-0.05, 0, 0.03]]],
}
const RAGE = {
 "hot": [[{"frown": 1.15, "snarl": 0.7, "flare": 0.9, "squint": 0.4}, [0.15, 0, 0]], [{"frown": 1.0, "press": 0.9, "flare": 1.0}, [0.17, 0.06, 0.04]], [{"frown": 0.9, "scorn": 0.9, "wide": 0.45}, [-0.06, -0.08, -0.06]]],
 "cold": [[{"frown": 0.85, "press": 0.9, "squint": 0.7}, [0.1, 0, 0]], [{"scorn": 0.95, "archR": 0.7, "squint": 0.55}, [-0.12, 0.09, 0]], [{"frown": 0.9, "down": 0.6, "flare": 0.6}, [0.08, -0.05, 0.05]]],
 "hurt": [[{"grief": 0.9, "frown": 0.8, "press": 0.7}, [0.09, 0, 0.04]], [{"grief": 1.0, "down": 0.8, "wide": 0.3}, [-0.02, 0.07, 0.06]], [{"frown": 1.0, "flare": 0.7, "snarl": 0.3}, [0.12, 0, 0]]],
}
const DELIGHT = {
 "stern": [[{"smirk": 0.75, "squint": 0.45, "archL": 0.2}, [0.05, 0, 0.05]], [{"smile": 0.5, "press": 0.3, "squint": 0.4}, [0.09, 0, 0]]],
 "warm": [[{"smile": 0.95, "squint": 0.6, "grief": 0.2}, [-0.03, 0, 0.1]], [{"smile": 0.8, "archL": 0.5, "archR": 0.5, "squint": 0.3}, [0.05, 0.06, -0.05]]],
}
var rests = {}

func bone(sk, name):
 if not ids.has(name):
  ids[name] = sk.find_bone(name)
  if ids[name] >= 0: rests[name] = sk.get_bone_global_rest(ids[name]).basis.get_rotation_quaternion()
 return ids[name]

## Turn a bone about the body's own axes: x nods, y turns, z tilts.
func turn(sk, name, e):
 var i = bone(sk, name)
 if i < 0: return
 var q = Quaternion.from_euler(e)
 sk.set_bone_pose_rotation(i, sk.get_bone_pose_rotation(i) * (rests[name].inverse() * q * rests[name]))

func thoughts():
 if busy > 0.5: return [[{"frown": 0.6, "squint": 0.65, "press": 0.35}, [0.0, 0, 0.03]], [{"frown": 0.4, "ooh": 0.3, "squint": 0.5}, [0.0, 0, -0.05]], [{"grief": 0.3, "press": 0.6, "squint": 0.45}, [0.0, 0, 0]]]
 if mood == "Angry": return RAGE[{"fierce": "hot", "stern": "hot", "grave": "hurt", "warm": "hurt"}.get(nature, "cold")]
 if mood == "Pleased": return DELIGHT["warm" if nature in ["warm", "grave"] else "stern"]
 return THOUGHTS.get(nature, THOUGHTS.stern)

## The face goes from thought to thought: it arrives quickly, then holds, as an actor holds for the camera.
func think(delta):
 var state = "%s%s" % [mood, busy > 0.5]
 if state != last:
  if last.ends_with("true") and state.ends_with("false"): seen = 1.0
  last = state
  beat_left = 0.0
 seen = move_toward(seen, 0.0, delta * 1.1)
 beat_left -= delta
 if beat_left <= 0.0:
  var all = thoughts().filter(func(b): return b != beat)
  beat = all[randi() % all.size()]
  beat_left = randf_range(1.4, 3.2) if talking or mood != "" else randf_range(2.6, 5.5)
  rate = randf_range(5.0, 9.0) if mood != "" or talking else randf_range(2.2, 4.5)
 var k = 1.0 - exp(-rate * delta)
 for a in keys:
  var want = beat[0].get(a, 0.0)
  if seen > 0.0: want = lerpf(want, {"archL": 0.9, "archR": 0.8, "wide": 0.6}.get(a, 0.0), smoothstep(0.0, 0.7, seen))
  now[a] = lerpf(now.get(a, 0.0), want, k)
 poise = poise.lerp(Vector3(beat[1][0], beat[1][1], beat[1][2]), k * 0.6)

## Straight to the held expression, for a still frame or reduced motion.
func settle():
 beat = thoughts()[0]
 beat_left = 9.0
 last = "%s%s" % [mood, busy > 0.5]
 seen = 0.0
 for a in keys: now[a] = beat[0].get(a, 0.0)
 poise = Vector3(beat[1][0], beat[1][1], beat[1][2])
 wear()

func wear():
 if not is_instance_valid(face): return
 # Under the words the brow marks the stress and the lips change shape; it never moves both sides alike.
 var u = t * 5.3 + seed_
 var say = maxf(0.0, sin(u) * 0.6 + sin(u * 1.73) * 0.5) if talking else 0.0
 var alt = maxf(0.0, sin(u * 0.81 + 2.0) * 0.7 + sin(u * 1.31) * 0.4) if talking else 0.0
 var stress = pow(maxf(0.0, sin(t * 1.9 + seed_)), 3.0) if talking else 0.0
 for a in keys:
  var v = now.get(a, 0.0) + 0.02 * sin(t * 0.9 + keys[a] * 2.1)
  match a:
   "ooh": v += 0.45 * say
   "ee": v += 0.5 * alt
   "press": v *= 1.0 - 0.7 * maxf(say, alt)
   "snarl": v *= 1.0 - 0.35 * say
   "frown": v += 0.3 * stress * (1.0 if mood != "Pleased" else 0.0)
   "archL": v += 0.35 * stress
   "archR": v += 0.18 * stress
  face.set_blend_shape_value(keys[a], clampf(v, 0.0, 1.3))

func find_face():
 for m in get_skeleton().find_children("*", "MeshInstance3D", true, false):
  if m.mesh and m.mesh.get_blend_shape_count() > 0:
   face = m
   for i in m.mesh.get_blend_shape_count(): keys[str(m.mesh.get_blend_shape_name(i))] = i
 if face == null: face = self

func _process(delta):
 if face == null: 
  find_face()
  settle()
 if calm: 
  settle()
  return
 think(delta)
 wear()
 t += delta
 next_dart -= delta
 if next_dart <= 0.0:
  # Mostly they look at you. Now and then the eyes slide off while a thought is finished.
  var away = randf() < (0.35 if talking else 0.2)
  dart = Vector2(randf_range(-0.3, 0.3), randf_range(-0.12, 0.08)) if away else Vector2(randf_range(-0.03, 0.03), randf_range(-0.02, 0.02))
  next_dart = randf_range(0.35, 0.9) if away else randf_range(0.8, 2.8)
 next_blink -= delta
 if next_blink <= 0.0:
  twice = not twice and randf() < 0.2
  next_blink = 0.32 if twice else randf_range(2.0, 5.5) * (1.5 if mood == "Angry" else 1.0)
  shut = 1.0
 shut = maxf(0.0, shut - delta * 6.5)
 joy = move_toward(joy, 1.0 if mood == "Pleased" else 0.0, delta * 1.6)
 ire = move_toward(ire, 1.0 if mood == "Angry" else 0.0, delta * 2.2)

func _process_modification():
 var sk = get_skeleton()
 if sk == null: return
 var s = t + seed_
 var breath = sin(s * (1.35 + 0.5 * ire))
 turn(sk, "chest", Vector3(-0.016 * breath, 0, 0.008 * sin(s * 0.31)))
 turn(sk, "clav.L", Vector3(0, 0, 0.018 * breath))
 turn(sk, "clav.R", Vector3(0, 0, -0.018 * breath))
 turn(sk, "spine", Vector3(0.05 * ire, 0.02 * sin(s * 0.23), 0.014 * sin(s * 0.37)))
 var h = bone(sk, "head")
 if h >= 0 and is_instance_valid(eye_on) and eye_on.is_inside_tree():
  # Where the visitor stands, measured from the face as the action left it.
  var pose = sk.get_bone_global_pose(h)
  var q = pose.basis.get_rotation_quaternion() * rests["head"].inverse()
  var to = q.inverse() * (sk.global_transform.affine_inverse() * eye_on.global_position - pose.origin - Vector3(0, 0.09, 0)).normalized()
  var want = Vector2(atan2(to.x, to.z), -asin(clampf(to.y, -1.0, 1.0)))
  if to.z < 0.1: want = Vector2.ZERO
  if is_instance_valid(partner) and sin(s * 0.8) > -0.55:
   var her = q.inverse() * (sk.global_transform.affine_inverse() * (partner.global_position + Vector3(0, 1.55, 0)) - pose.origin).normalized()
   want = Vector2(atan2(her.x, maxf(her.z, 0.15)), 0.02)
  want *= 1.0 - busy
  want = Vector2(clampf(want.x, -0.95, 0.95), clampf(want.y, -0.4, 0.4))
  look = look.lerp(want, 1.0 if calm else 0.09)
  var share = 0.7 if talking else 0.62
  var tilt = 0.035 * sin(s * 0.41) + 0.05 * joy
  turn(sk, "neck", Vector3(look.y * share * 0.4, look.x * share * 0.4, 0))
  turn(sk, "head", Vector3(look.y * share * 0.6 + poise.x, look.x * share * 0.6 + poise.y, tilt * 0.6 + poise.z))
  var rest = Vector2(clampf(look.x * (1.0 - share) + dart.x - poise.y, -0.42, 0.42), clampf(look.y * (1.0 - share) + dart.y - poise.x, -0.26, 0.26))
  for side in [".L", ".R"]: turn(sk, "eye" + side, Vector3(rest.y, rest.x, 0))
 var lid = 0.62 * (sin(shut * PI) if shut > 0.0 else 0.0) + 0.03 * joy - 0.05 * ire + 0.03 * now.get("squint", 0.0) - 0.07 * now.get("wide", 0.0) + maxf(0.0, -poise.x) * 0.25
 for side in [".L", ".R"]:
  var way = 1.0 if side == ".L" else -1.0
  turn(sk, "lid" + side, Vector3(lid, 0, 0))
  turn(sk, "low" + side, Vector3(-0.12 * joy - 0.08 * ire, 0, 0))
