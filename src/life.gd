extends SkeletonModifier3D
## What keeps a ruler from being a statue: they breathe, blink, shift their weight, hold your eye, glance away
## while they think, and let their brow and mouth show what they make of you. Laid over every baked action.
var eye_on            # the camera they are talking to
var mood = ""         # "", Pleased or Angry
var talking = false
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
var ids = {}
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

func _process(delta):
 if calm: return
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
  want = Vector2(clampf(want.x, -0.95, 0.95), clampf(want.y, -0.4, 0.4))
  look = look.lerp(want, 1.0 if calm else 0.09)
  var share = 0.7 if talking else 0.62
  var tilt = 0.035 * sin(s * 0.41) + 0.05 * joy
  turn(sk, "neck", Vector3(look.y * share * 0.4, look.x * share * 0.4, 0))
  turn(sk, "head", Vector3(look.y * share * 0.6 + 0.06 * ire - 0.03 * joy, look.x * share * 0.6, tilt))
  var rest = Vector2(clampf(look.x * (1.0 - share) + dart.x, -0.42, 0.42), clampf(look.y * (1.0 - share) + dart.y, -0.22, 0.22))
  for side in [".L", ".R"]: turn(sk, "eye" + side, Vector3(rest.y, rest.x, 0))
 var lid = 0.62 * (sin(shut * PI) if shut > 0.0 else 0.0) + 0.1 * ire + 0.12 * joy
 for side in [".L", ".R"]:
  var way = 1.0 if side == ".L" else -1.0
  turn(sk, "lid" + side, Vector3(lid, 0, 0))
  turn(sk, "low" + side, Vector3(-0.12 * joy - 0.08 * ire, 0, 0))
  var b = bone(sk, "brow" + side)
  if b >= 0: sk.set_bone_pose_position(b, sk.get_bone_pose_position(b) + rests["brow" + side].inverse() * Vector3(-way * 0.0025 * ire, 0.0035 * joy - 0.004 * ire + (0.003 * maxf(0.0, sin(s * 0.9)) if talking else 0.0), 0))
  turn(sk, "brow" + side, Vector3(0.07 * ire - 0.05 * joy - (0.03 * maxf(0.0, sin(s * 0.9)) if talking else 0.0), 0, way * 0.06 * ire))
