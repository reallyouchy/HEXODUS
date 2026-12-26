extends RefCounted
## Life that is put together from parts, as life is. A body, a head, limbs, a tail and something to carry make a beast;
## a stem and its crowns make a plant. All the beasts of a world come of a few lines that share their limbs, and every
## line has four steps, from a small plain ancestor to a giant with everything grown out. The pieces are modelled in
## tools/alien_parts.py, whose measures the sockets here repeat.
const U = 0.06
## Where things join each body: neck, tail root, hips [out, down, from, to along z], back [height, middle z, length], half width.
const BODY = [
 {"neck": Vector3(0, 0.1, 0.66), "rear": Vector3(0, 0.06, -0.66), "hip": [0.2, -0.1, -0.44, 0.44], "back": [0.3, -0.02, 0.95], "wide": 0.33},
 {"neck": Vector3(0, 0.07, 1.04), "rear": Vector3(0, 0.02, -1.04), "hip": [0.14, -0.08, -0.78, 0.8], "back": [0.19, -0.02, 1.5], "wide": 0.23},
 {"neck": Vector3(0, 0.02, 0.58), "rear": Vector3(0, 0.0, -0.58), "hip": [0.4, -0.06, -0.34, 0.34], "back": [0.19, 0.0, 0.75], "wide": 0.6},
 {"neck": Vector3(0, -0.04, 0.6), "rear": Vector3(0, -0.08, -0.62), "hip": [0.2, -0.14, -0.4, 0.4], "back": [0.54, -0.06, 0.6], "wide": 0.34},
 {"neck": Vector3(0, 0.08, 0.56), "rear": Vector3(0, 0.02, -0.86), "hip": [0.1, -0.08, -0.12, 0.44], "back": [0.24, -0.46, 0.55], "wide": 0.2},
 {"neck": Vector3(0, 0.72, 0.1), "rear": Vector3(0, -0.36, -0.24), "hip": [0.17, -0.2, -0.14, 0.1], "back": [0.16, -0.24, 0.4], "wide": 0.28},
 {"neck": Vector3(0, 0.04, 0.94), "rear": Vector3(0, 0.0, -0.96), "hip": [0.15, -0.08, -0.8, 0.8], "back": [0.2, 0.0, 1.4], "wide": 0.24},
 {"neck": Vector3(0, -0.06, 0.52), "rear": Vector3(0, -0.12, -0.52), "hip": [0.36, -0.1, -0.36, 0.36], "back": [0.46, 0.0, 0.4], "wide": 0.55},
 {"neck": Vector3(0, -0.04, 0.46), "rear": Vector3(0, -0.04, -0.5), "hip": [0.26, -0.18, -0.34, 0.34], "back": [0.44, 0.0, 0.5], "wide": 0.4},
 {"neck": Vector3(0, 0.07, 0.62), "rear": Vector3(0, 0.08, -0.82), "hip": [0.26, -0.12, -0.36, 0.42], "back": [0.22, -0.1, 0.9], "wide": 0.4}]
const HEADS = 12
const LIMBS = 8
const TAILS = 7
const BACKS = 10
const STEMS = 8
const CROWNS = 14
const DAWNS = 6
## How far life has come on a world, and what is said of it.
const AGES = [["Dawn of life", "Mats, vases and quilted fronds. Nothing walks yet"], ["First on land", "Small soft walkers under the first low trees"], ["Age of giants", "Great beasts, each kind the last word of its line"],
 ["Age of herds", "Old lines at their height, and herds that know one another"], ["Age of peoples", "One of its lines looks back at you"]]

static var pieces = {}
static func piece(k):
 if pieces.is_empty():
  var scene = preload("res://art/alien_parts.glb").instantiate()
  for m in scene.get_children(): if m is MeshInstance3D: pieces[str(m.name).replace("_", " ")] = m.mesh.surface_get_arrays(0)
  scene.free()
 return pieces[k]

## Collects pieces, each moved into place, and gives them back as one mesh in the three colours asked for.
class Joiner:
 var at = PackedVector3Array()
 var out = PackedVector3Array()
 var col = PackedColorArray()
 var uv = PackedVector2Array()
 var uv2 = PackedVector2Array()
 var ids = PackedInt32Array()
 ## `tones` are the linear colours that red, green and blue stand for. Motion below 0 keeps what the piece came with.
 func add(rows, place: Transform3D, tones, motion = 0.0, pivot = Vector2.ZERO, code = -1.0, dim = 1.0):
  var base = at.size()
  var v: PackedVector3Array = place * (rows[Mesh.ARRAY_VERTEX] as PackedVector3Array)
  var turn = place.basis.inverse().transposed()
  var n: PackedVector3Array = rows[Mesh.ARRAY_NORMAL]
  var c: PackedColorArray = rows[Mesh.ARRAY_COLOR]
  var u: PackedVector2Array = rows[Mesh.ARRAY_TEX_UV]
  var u2: PackedVector2Array = rows[Mesh.ARRAY_TEX_UV2]
  at.append_array(v)
  for i in n.size():
   out.append((turn * n[i]).normalized())
   var q = c[i]
   var t = (tones[0] * q.r + tones[1] * q.g + tones[2] * q.b) * dim
   col.append(Color(minf(t.r, 1.0), minf(t.g, 1.0), minf(t.b, 1.0), 1.0))
   uv.append(Vector2(u[i].x if code < 0.0 else code, motion if motion >= 0.0 else u[i].y))
   uv2.append(pivot if motion >= 0.0 else u2[i])
  var f: PackedInt32Array = rows[Mesh.ARRAY_INDEX]
  var flip = place.basis.determinant() < 0.0
  for k in range(0, f.size(), 3):
   ids.append(base + f[k])
   ids.append(base + f[k + (2 if flip else 1)])
   ids.append(base + f[k + (1 if flip else 2)])
 func mesh(size = 1.0, code = -1.0):
  var rows = []
  rows.resize(Mesh.ARRAY_MAX)
  if size != 1.0:
   for i in at.size(): at[i] *= size
   # A pivot is a height, and a head's has a depth as well. Phases stay as they are.
   for i in uv2.size(): uv2[i] = uv2[i] * (Vector2(size, size) if uv[i].y == 3.0 else Vector2(size, 1.0))
  rows[Mesh.ARRAY_VERTEX] = at
  rows[Mesh.ARRAY_NORMAL] = out
  rows[Mesh.ARRAY_COLOR] = col
  rows[Mesh.ARRAY_TEX_UV] = uv
  rows[Mesh.ARRAY_TEX_UV2] = uv2
  rows[Mesh.ARRAY_INDEX] = ids
  var m = ArrayMesh.new()
  m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, rows)
  return m

static func tones(a, b, c): return [a.srgb_to_linear(), b.srgb_to_linear(), c.srgb_to_linear()]

# ---- beasts

## One line of beasts: what its last and greatest step looks like. Limbs are shared by all lines of a world.
static func line(world, n):
 var clan = RandomNumberGenerator.new()
 clan.seed = hash([world, "clan"])
 var limbs = [clan.randi() % LIMBS, clan.randi() % LIMBS]
 var pairs = [1, 2, 2, 3, 3, 4, 5][clan.randi() % 7]
 var r = RandomNumberGenerator.new()
 r.seed = hash([world, "line", n])
 var g = {"body": r.randi() % BODY.size(), "head": r.randi() % HEADS, "limb": limbs[r.randi() % 2], "pairs": clampi(pairs + r.randi_range(-1, 1), 1, 5), "tail": r.randi() % (TAILS + 1) - 1, "back": r.randi() % (BACKS + 2) - 2,
  "leg": r.randf_range(0.45, 1.15), "fat": r.randf_range(0.85, 1.25), "long": r.randf_range(0.85, 1.2), "brow": r.randf_range(0.8, 1.15), "thick": r.randf_range(0.8, 1.2), "mass": pow(r.randf(), 1.6)}
 # What stands on one pair of legs stands up, what floats has arms and no feet, and a flat body lies low.
 if g.pairs == 1: g.body = [5, 0, 3][r.randi() % 3]
 if g.pairs == 1: g.limb = [3, 1, 7, 0][r.randi() % 4]
 if g.body == 8: g.limb = 4
 if g.body in [2, 7]: g.leg = minf(g.leg, 0.7)
 if g.body == 7: g.back = [-1, 3, 8][r.randi() % 3]
 if g.limb == 2: g.thick *= 0.85
 if g.pairs >= 4: g.leg *= 0.75
 return g

## The same line at an earlier step, 0 to 3: smaller, plainer and nearer to what its cousins once were.
static func step(g, s):
 var e = g.duplicate()
 e.mass = g.mass * [0.1, 0.4, 0.85, 1.0][s]
 e.grown = [0.0, 0.6, 1.0, 1.35][s]
 if s == 0:
  e.head = [8, 4, 1][g.head % 3]
  e.tail = 0
  e.back = -1
  e.leg = g.leg * 0.6
  e.pairs = clampi(g.pairs + 1, 2, 5) if g.body not in [5, 8] else g.pairs
  if g.body == 5: e.body = 1
 elif s == 1:
  e.back = 1 if g.back >= 0 and g.back != 1 else -1
  e.leg = g.leg * 0.85
 return e

static func height(g): return 1.05 if g.body == 8 else maxf(0.12, g.leg) - BODY[g.body].hip[1] * g.fat

## The beast itself, in the size of a map figure. `hide`, `mark` and `horn` are its coat.
static func beast(g, hide, mark, horn):
 var j = Joiner.new()
 var t = tones(hide, mark, horn)
 var b = BODY[g.body]
 var y = height(g)
 var floats = g.body == 8
 var stretch = Vector3(g.fat, g.fat, g.long)
 var kind = 5.0 if floats else 0.0
 var sway = Vector2(0.09 * U, 1.1)
 var mid = Vector3(0, y, 0) * U
 j.add(piece("Body %d" % g.body), Transform3D(Basis.from_scale(stretch), mid), t, kind, sway)
 var grown = g.get("grown", 1.0)
 # The head, held on its neck. It nods about the neck when the beast grazes.
 var neck = (b.neck * stretch + Vector3(0, y, 0)) * U
 var hs = g.brow * lerpf(0.8, 1.08, minf(grown, 1.0)) * (1.35 if g.body in [2, 7, 9] else 1.0)
 j.add(piece("Head %d" % g.head), Transform3D(Basis.from_scale(Vector3.ONE * hs), neck), t, kind if floats else 3.0, sway if floats else Vector2(neck.y, neck.z))
 if g.tail >= 0:
  var rear = (b.rear * stretch + Vector3(0, y, 0)) * U
  j.add(piece("Tail %d" % g.tail), Transform3D(Basis.from_scale(Vector3.ONE * lerpf(0.55, 1.0, minf(grown, 1.0))), rear), t, kind if floats else 4.0, sway if floats else Vector2(rear.y, 0))
 if g.back >= 0 and grown > 0.0:
  var top = (Vector3(0, b.back[0], b.back[1]) * stretch + Vector3(0, y, 0)) * U
  var up = lerpf(0.7, 1.1, minf(grown, 1.0)) * (1.25 if grown > 1.0 else 1.0)
  # A tilt for a body that stands up.
  var lean = Basis(Vector3.RIGHT, -1.15) if g.body == 5 else Basis.IDENTITY
  # What sits on both sides has to reach them, whatever the width.
  j.add(piece("Back %d" % g.back), Transform3D(lean * Basis.from_scale(Vector3(clampf(b.wide / 0.3, 0.8, 1.7) * g.fat, up, b.back[2] * g.long)), top), t, kind, sway)
 var n = g.pairs
 for k in n:
  var z = lerpf(b.hip[3], b.hip[2], k / float(n - 1)) if n > 1 else (b.hip[2] + b.hip[3]) * 0.5
  # The middle legs of many stand a little further out.
  var spread = 1.0 + 0.12 * sin(PI * (k + 0.5) / n) if n > 2 else 1.0
  for side in [-1, 1]:
   var thick = g.thick * (1.0 if n < 4 else 0.75)
   var tall = maxf(0.12, g.leg) if not floats else 0.75
   var hip = Vector3(side * b.hip[0] * g.fat * spread, (0.0 if not floats else y - 0.75 + b.hip[1]), z * g.long) * U
   j.add(piece("Limb %d" % g.limb), Transform3D(Basis.from_scale(Vector3(side * thick, tall, thick * (1.0 if k < n / 2.0 or g.limb != 3 else 1.0))), hip), t, kind if floats else 2.0, sway if floats else Vector2(tall * U, PI * ((k + (1 if side > 0 else 0)) % 2)))
 # A long or tall frame is brought to the size its weight asks for.
 var box = AABB(j.at[0], Vector3.ZERO)
 for v in j.at: box = box.expand(v)
 var most = maxf(box.size.y, maxf(box.size.z * 0.8, box.size.x * 0.8))
 return j.mesh(U * 1.1 / maxf(most, 0.001))

## How large it stands among the others, as aliens.gd counts it.
static func bulk(g): return lerpf(0.17, 0.56, g.mass)

# ---- plants

## A plant by its number. The same number always gives the same plant.
static func flora(n, a, b, c, code = -1.0, size = 1.0, dim = 1.0):
 var r = RandomNumberGenerator.new()
 r.seed = hash([n, "flora"])
 var j = Joiner.new()
 var t = tones(a, b, c)
 var stem = r.randi() % STEMS
 var crown = r.randi() % CROWNS
 var tall = r.randf_range(0.5, 1.05)
 var wide = r.randf_range(0.7, 1.25)
 var stout = r.randf_range(0.85, 1.5)
 var heavy = crown in [5, 7, 13]
 var sides = 0 if heavy else [0, 1, 2, 3][r.randi() % 4]
 # Some have no stem to speak of and sit upon the ground.
 if r.randf() < 0.14:
  tall = 0.2
  wide = 1.35
  sides = 0
 j.add(piece("Stem %d" % stem), Transform3D(Basis.from_scale(Vector3(stout, tall, stout)), Vector3.ZERO), t, 0.0, Vector2.ZERO, code, dim)
 j.add(piece("Crown %d" % crown), Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(wide, wide * r.randf_range(0.8, 1.3), wide)), Vector3(0, tall, 0)), t, 0.0, Vector2.ZERO, code, dim)
 var from = r.randf() * TAU
 for k in sides:
  var way = from + k * 2.4
  var h = tall * r.randf_range(0.42, 0.78)
  var bough = Basis(Vector3.UP, way) * Basis(Vector3.RIGHT, r.randf_range(0.7, 1.15))
  var far = r.randf_range(0.28, 0.46)
  j.add(piece("Stem 1"), Transform3D(bough.scaled_local(Vector3(0.45, far, 0.45)), Vector3(0, h, 0)), t, 0.0, Vector2.ZERO, code, dim)
  var small = wide * r.randf_range(0.42, 0.62)
  j.add(piece("Crown %d" % crown), Transform3D(Basis(Vector3.UP, way).scaled(Vector3.ONE * small), Vector3(0, h, 0) + bough.y * far), t, 0.0, Vector2.ZERO, code, dim)
 return j.mesh(size)

static func dawn(k, a, b, c, code = -1.0, size = 1.0):
 var j = Joiner.new()
 j.add(piece("Dawn %d" % (k % DAWNS)), Transform3D.IDENTITY, tones(a, b, c), 0.0, Vector2.ZERO, code)
 return j.mesh(size)

# ---- names

const ROOTS = ["Ar", "Bel", "Cho", "Dre", "Esk", "Fen", "Gol", "Hru", "Ith", "Jor", "Kel", "Lum", "Mor", "Nax", "Oph", "Pell", "Quo", "Ras", "Syl", "Tov", "Ulm", "Vex", "Wyr", "Yth", "Zan"]
const ENDS = [["", "ling", "back", "gor"], ["i", "ike", "ara", "arax"], ["o", "oth", "omar", "omarch"], ["e", "ette", "ern", "ernoth"]]
## The name of a line and of one of its steps.
static func title(world, n, s):
 var r = RandomNumberGenerator.new()
 r.seed = hash([world, "name", n])
 return ROOTS[r.randi() % ROOTS.size()] + ROOTS[r.randi() % ROOTS.size()].to_lower() + ENDS[r.randi() % ENDS.size()][s]
