extends RefCounted
## How a ruler carries themselves toward the visitor. War, hostility, indifference and friendship each have a stance of their
## own, and in each of them a ruler can stand idle, talk, agree and disagree. All of it is made from the few movements every
## ruler already has: the body leans, turns away or opens, and the head nods or shakes.

const STANCES = ["war", "hostile", "neutral", "friendly"]
const RATE = 15.0
## Degrees a joint is moved out of its usual place, by stance: head, neck and spine as [nod, turn, tilt], then how far the arms
## come in and how far the forearms lift. Last: how lively the whole movement is.
const HOLD = {
"war": {"head": Vector3(7, 0, 0), "neck": Vector3(4, 0, 0), "spine": Vector3(7, 0, 0), "arm": 7.0, "fore": 16.0, "life": 1.5},
"hostile": {"head": Vector3(-7, 13, 4), "neck": Vector3(-3, 6, 0), "spine": Vector3(-5, 7, 0), "arm": -4.0, "fore": 9.0, "life": 0.7},
"neutral": {"head": Vector3.ZERO, "neck": Vector3.ZERO, "spine": Vector3.ZERO, "arm": 0.0, "fore": 0.0, "life": 1.0},
"friendly": {"head": Vector3(1, -4, -7), "neck": Vector3(0, 0, -2), "spine": Vector3(3, -3, 0), "arm": 5.0, "fore": 7.0, "life": 1.25}}
## The movement each answer starts from, by stance.
const BASE = {"Yes": {"war": "Idle", "hostile": "Idle", "neutral": "Talk", "friendly": "Pleased"}, "No": {"war": "Angry", "hostile": "Angry", "neutral": "Talk", "friendly": "Talk"}}
const JOINTS = ["head", "neck", "spine", "upperarm.L", "upperarm.R", "forearm.L", "forearm.R"]

## "Talk war" is talk, "Yes friendly" a pleased answer and "No war" an angry one, for whoever watches the ruler.
static func plain(clip):
 return {"Yes": "Pleased", "No": "Angry"}.get(clip.get_slice(" ", 0), clip.get_slice(" ", 0))

## The name of the movement to play, or the ordinary one where a ruler has none of their own.
static func clip(player, what, stance):
 var k = "%s %s" % [what, stance]
 return k if player.has_animation(k) else {"Yes": "Pleased", "No": "Angry"}.get(what, what)

static func teach(player):
 if not player.has_animation("Idle") or not player.has_animation("Talk"): return
 var book = player.get_animation_library("")
 for stance in STANCES:
  for what in ["Idle", "Talk", "Yes", "No"]:
   var from = what if what in ["Idle", "Talk"] else BASE[what][stance]
   if not player.has_animation(from): from = "Talk"
   var made = pose(player.get_animation(from), what, stance)
   made.loop_mode = Animation.LOOP_LINEAR if what in ["Idle", "Talk"] else Animation.LOOP_NONE
   book.add_animation("%s %s" % [what, stance], made)

static func pose(source, what, stance):
 var out = source.duplicate(true)
 var hold = HOLD[stance]
 var steps = maxi(2, ceili(source.length * RATE))
 for i in out.get_track_count():
  if out.track_get_type(i) != Animation.TYPE_ROTATION_3D: continue
  var bone = str(out.track_get_path(i)).get_slice(":", 1)
  if bone not in JOINTS or out.track_get_key_count(i) == 0: continue
  for j in range(out.track_get_key_count(i) - 1, -1, -1): out.track_remove_key(i, j)
  for j in steps + 1:
   var t = source.length * j / steps
   var q = source.rotation_track_interpolate(i, t)
   var e = lean(bone, hold) + move(bone, what, stance, t, source.length)
   out.rotation_track_insert_key(i, t, (q * Quaternion.from_euler(e * PI / 180.0)).normalized())
 return out

static func lean(bone, hold):
 match bone:
  "head", "neck", "spine": return hold[bone]
  "upperarm.L": return Vector3(0, 0, hold.arm)
  "upperarm.R": return Vector3(0, 0, -hold.arm)
  "forearm.L", "forearm.R": return Vector3(hold.fore, 0, 0)
 return Vector3.ZERO

## What is added on top while time goes by. Everything starts and ends at rest, so one movement runs into the next.
static func move(bone, what, stance, t, length):
 var life = HOLD[stance].life
 var round_ = TAU * t / length
 match what:
  "Idle":
   # A slow shift of weight, and a look to the side now and then.
   match bone:
    "head": return Vector3(1.2 * sin(round_ * 2.0), 3.5 * sin(round_), 1.0 * sin(round_ + 1.0) - sin(1.0)) * life
    "spine": return Vector3(0.8 * sin(round_), 1.6 * sin(round_), 0) * life
  "Talk":
   # Words stress the head, and a hand keeps time with them.
   match bone:
    "head": return Vector3(2.4 * sin(round_ * 4.0), 3.0 * sin(round_ * 2.0), 1.4 * sin(round_ * 3.0)) * life
    "spine": return Vector3(1.6 * sin(round_ * 2.0), 0, 0) * life
    "forearm.R": return Vector3(7.0 * (1.0 - cos(round_ * 3.0)), 0, 0) * life
    "forearm.L": return Vector3(4.0 * (1.0 - cos(round_ * 2.0)), 0, 0) * life
  "Yes", "No":
   # Two or three nods, or a shake of the head, in the first two seconds. An enemy gives one curt nod.
   var span = minf(2.2 if stance != "war" else 1.1, length * 0.9)
   if t >= span: return Vector3.ZERO
   var u = t / span
   var env = sin(PI * u)
   if what == "Yes":
    var nods = {"war": 1.0, "hostile": 1.0, "neutral": 2.0, "friendly": 3.0}[stance]
    var n = 0.5 * (1.0 - cos(TAU * nods * u))
    match bone:
     "head": return Vector3(15.0 * n, 0, 0)
     "neck": return Vector3(5.0 * n, 0, 0)
     "spine": return Vector3((7.0 if stance in ["friendly", "neutral"] else 2.0) * env, 0, 0)
   else:
    var shake = sin(TAU * (3.0 if stance in ["war", "friendly"] else 2.0) * u) * env
    match bone:
     "head": return Vector3(-3.0 * env, 17.0 * shake, 0)
     "neck": return Vector3(0, 6.0 * shake, 0)
     "spine": return Vector3((6.0 if stance == "war" else -4.0) * env, 0, 0)
     "forearm.R": return Vector3(14.0 * env, 0, 0)
 return Vector3.ZERO
