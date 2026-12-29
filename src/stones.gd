extends RefCounted
## Stone, ice, dead wood and cactus: things without leaves, worn smooth or split along their joints.
const Leafage = preload("res://src/leafage.gd")
static var balls = {}

## A ball of even triangles, split `n` times: points and faces.
static func ball(n):
 if balls.has(n): return balls[n]
 var v = []
 var f = []
 if n == 0:
  var t = (1.0 + sqrt(5.0)) / 2.0
  v = [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)].map(func(p): return p.normalized())
  f = [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
 else:
  var last = ball(n - 1)
  v = last[0].duplicate()
  var mids = {}
  for tri in last[1]:
   var m = []
   for k in 3:
    var key = Vector2i(mini(tri[k], tri[(k + 1) % 3]), maxi(tri[k], tri[(k + 1) % 3]))
    if not mids.has(key):
     mids[key] = v.size()
     v.append((v[key.x] + v[key.y]).normalized())
    m.append(mids[key])
   f.append_array([[tri[0], m[0], m[2]], [tri[1], m[1], m[0]], [tri[2], m[2], m[1]], [m[0], m[1], m[2]]])
 balls[n] = [v, f]
 return balls[n]

## Points joined by faces, lit partly as one rounded body and partly face by face: `round` says how much.
static func skin(st, pts, faces, tint, soft = 0.6, floor_ = -9.0):
 var smooth_ = []
 smooth_.resize(pts.size())
 smooth_.fill(Vector3.ZERO)
 var flat = []
 for tri in faces:
  var n = (pts[tri[1]] - pts[tri[0]]).cross(pts[tri[2]] - pts[tri[0]])
  flat.append(n.normalized())
  for q in tri: smooth_[q] += n
 for i in smooth_.size(): smooth_[i] = smooth_[i].normalized()
 for i in faces.size():
  var tri = faces[i]
  if pts[tri[0]].y < floor_ and pts[tri[1]].y < floor_ and pts[tri[2]].y < floor_: continue
  for q in [0, 2, 1]:
   var n = flat[i].lerp(smooth_[tri[q]], soft).normalized()
   st.set_normal(n)
   st.set_color(tint.call(pts[tri[q]], n).srgb_to_linear())
   st.add_vertex(pts[tri[q]])

## A boulder: a lump cut by a few flat breaks, with the edges worn. tone: low, high, and what grows on it (or nothing).
static func boulder(st, at, size, tone, rng, detail = 2, breaks = 6, wear = 0.55, beds = 0.0, tilt = 0.0):
 var b = ball(detail)
 var cuts = []
 for k in breaks: cuts.append([Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.25, 1.0), rng.randf_range(-1, 1)).normalized(), rng.randf_range(0.56, 0.86)])
 var ph = Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU
 var turn = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, tilt)
 var pts = b[0].map(func(d):
  var r = 1.0 + 0.09 * sin(d.x * 3.1 + ph.x) * sin(d.z * 2.7 + ph.y) + 0.05 * sin(d.y * 7.0 + ph.z + d.x * 4.0)
  for c in cuts:
   var k = c[0].dot(d)
   if k > 0.05: r = minf(r, c[1] / k)
  # Bedded stone weathers into ledges.
  if beds > 0.0: r *= 1.0 - beds * (0.5 + 0.5 * sin(d.y * 11.0 + ph.x))
  return at + turn * (d * r * size))
 var low = tone[0]
 var high = tone[1]
 var moss = tone[2] if tone.size() > 2 else null
 skin(st, pts, b[1], func(p, n):
  var q = (p - at) / size
  var c = low.lerp(high, clampf(0.45 + 0.4 * n.y + 0.22 * sin(q.x * 5.0 + ph.y) * sin(q.z * 4.0 + q.y * 3.0), 0.0, 1.0))
  if beds > 0.0: c = c.lerp(low.darkened(0.2) if sin(q.y * 11.0 + ph.x) > 0.3 else high, 0.35)
  if moss: c = c.lerp(moss, smoothstep(0.62, 0.92, n.y + 0.22 * sin(q.x * 6.0 + ph.z) * sin(q.z * 7.0 + ph.x)) * 0.75)
  # Damp and shaded where it meets the ground.
  return c.darkened(0.34 * smoothstep(0.1, -0.5, q.y)), wear, at.y - size.y * 0.75)

## A round stem through points, one radius each, with furrows and a darker underside. Dead wood, columns, coral.
static func limb(st, path, radii, low, high, sides = 8, flute = 0.08, ribs = 4, soft = 1.0, shade = 0.3):
 var pts = []
 var faces = []
 var e = Vector3.RIGHT
 for j in path.size():
  var d = (path[mini(j + 1, path.size() - 1)] - path[maxi(j - 1, 0)]).normalized()
  if j == 0 and absf(d.dot(e)) > 0.9: e = Vector3.FORWARD
  e = (e - d * d.dot(e)).normalized()
  var o = d.cross(e)
  for k in sides:
   var a = TAU * k / sides
   pts.append(path[j] + (e * cos(a) + o * sin(a)) * radii[j] * (1.0 + flute * cos(ribs * a + j * 0.4)))
 for j in path.size() - 1:
  for k in sides:
   var m = (k + 1) % sides
   faces.append([j * sides + k, j * sides + m, j * sides + sides + m])
   faces.append([j * sides + k, j * sides + sides + m, j * sides + sides + k])
 for end in [0, path.size() - 1]:
  var c = pts.size()
  pts.append(path[end])
  for k in sides:
   var m = (k + 1) % sides
   faces.append([c, end * sides + m, end * sides + k] if end == 0 else [c, end * sides + k, end * sides + m])
 var mid = path[path.size() / 2]
 var r0 = maxf(0.001, radii.max())
 skin(st, pts, faces, func(p, n): return low.lerp(high, clampf(0.5 + 0.4 * n.y + 0.25 * sin(p.x * 31.0 / r0 * 0.1 + p.z * 27.0 + p.y * 19.0), 0.0, 1.0)).darkened(shade * smoothstep(0.1, -0.9, n.y)), soft)

## Bends a straight line of `n` points between two ends by a little wander.
static func wander(a, b, n, by, rng):
 var out = []
 for i in n:
  var f = i / float(n - 1)
  out.append(a.lerp(b, f) + (Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * by if i > 0 and i < n - 1 else Vector3.ZERO))
 return out

static func taper(a, b, n): return range(n).map(func(i): return lerpf(a, b, i / float(n - 1)))

const TONES = {
 "Granite": ["5f5c58", "aba59a", "6c7050"], "Shale": ["474644", "85827c", "5e6148"], "Redstone": ["83492e", "cf9468", ""],
 "Lichen": ["55534c", "99958a", "646b46"], "IceShard": ["6ea9c6", "f0f8fb", ""]
}
## A group of stones: one large, some at its foot.
static func outcrop(kind, far = 0):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(kind) % 977
 var st = Leafage.open()
 var row = TONES[kind]
 var tone = [Color(row[0]), Color(row[1])]
 if row[2] != "": tone.append(Color(row[2]))
 var ice = kind == "IceShard"
 for j in [6, 4, 2][far]:
  var r = 0.34 / (1.0 + j * 0.42)
  var at = Vector3.RIGHT.rotated(Vector3.UP, j * 2.4 + 0.4) * (0.33 if j else 0.0)
  var high = r * (rng.randf_range(0.9, 1.35) if ice else (rng.randf_range(0.42, 0.62) if kind == "Shale" else rng.randf_range(0.6, 0.85)))
  boulder(st, at + Vector3.UP * high * 0.12, Vector3(r * 1.12, high, r * rng.randf_range(0.85, 1.1)), tone, rng, maxi(0, [2 if j < 1 else (1 if j < 4 else 0), 1 if j < 2 else 0, 0][far]), 9 if ice else 8, 0.2 if ice else 0.3, 0.13 if kind in ["Shale", "Redstone"] else 0.0, rng.randf_range(-0.3, 0.3))
 return st.commit()

## A dead tree: silver, twisted, its crown broken off.
static func snag(far = 0):
 var rng = RandomNumberGenerator.new()
 rng.seed = 41
 var st = Leafage.open()
 var low = Color("6b6054")
 var high = Color("b9ab97")
 var sides = [9, 6, 4][far]
 var trunk = [Vector3(0.01, -0.1, 0), Vector3(0, 0.05, 0.01), Vector3(0.02, 0.3, -0.01), Vector3(-0.01, 0.6, 0.02), Vector3(0.03, 0.86, 0.0), Vector3(0.02, 0.99, 0.02)]
 limb(st, trunk, [0.1, 0.062, 0.05, 0.04, 0.026, 0.007], low, high, sides, 0.12, 3)
 if far == 0: for k in 4:
  var d = Vector3.RIGHT.rotated(Vector3.UP, k * 1.6 + 0.3)
  limb(st, [d * 0.02 + Vector3.UP * 0.06, d * 0.09 - Vector3.UP * 0.0, d * 0.16 - Vector3.UP * 0.07], [0.03, 0.022, 0.006], low, high, 5, 0.0)
 for k in [7, 5, 3][far]:
  var f = 0.36 + 0.09 * k
  var d = Vector3.RIGHT.rotated(Vector3.UP, k * 2.4)
  var at = Vector3(0.01, f, 0)
  var l = rng.randf_range(0.12, 0.26) * (1.25 - f * 0.6)
  var elbow = at + d * l * 0.6 + Vector3.UP * l * rng.randf_range(-0.05, 0.35)
  var tip = elbow + d.rotated(Vector3.UP, rng.randf_range(-0.7, 0.7)) * l * 0.5 + Vector3.UP * l * rng.randf_range(0.3, 0.8)
  limb(st, [at, elbow, tip], [0.022, 0.013, 0.003], low, high, [5, 4, 3][far], 0.0)
  if far == 0: limb(st, [elbow, elbow + d.rotated(Vector3.UP, 1.1) * l * 0.4 + Vector3.UP * l * 0.15], [0.009, 0.002], low, high, 3, 0.0)
 return st.commit()

## A saguaro: pleated columns with pale thorns along every rib, arms that turn up, a few flowers at the crown.
static func cactus(far = 0):
 var st = Leafage.open()
 var low = Color("35502f")
 var high = Color("86a066")
 var ribs = [9, 6, 5][far]
 var column = func(path, radii):
  var sides = ribs * 2 if far < 2 else ribs
  limb(st, path, radii, low, high, sides, 0.13 if far < 2 else 0.0, ribs, 0.8, 0.1)
  if far == 0: for k in ribs:
   for j in range(1, path.size() - 1):
    var a = TAU * k / ribs
    var p = path[j] + Vector3(cos(a), 0, sin(a)) * radii[j] * 1.13
    var o = Vector3(cos(a), 0.25, sin(a)) * 0.022
    for q in [p - Vector3.UP * 0.006, p + o, p + Vector3.UP * 0.006]:
     st.set_normal(o.normalized())
     st.set_color(Color("e9dfb2").srgb_to_linear())
     st.add_vertex(q)
 column.call([Vector3(0, -0.08, 0), Vector3(0, 0.12, 0), Vector3(0, 0.3, 0), Vector3(0.004, 0.5, 0), Vector3(0, 0.7, 0), Vector3(0, 0.84, 0), Vector3(0, 0.89, 0), Vector3(0, 0.905, 0)], [0.066, 0.076, 0.08, 0.082, 0.076, 0.062, 0.038, 0.004])
 for q in [[0.2, 0.32, 0.4], [2.7, 0.44, 0.33], [4.5, 0.27, 0.24]]:
  var d = Vector3(cos(q[0]), 0, sin(q[0]))
  var y = q[1]
  var top = y + q[2]
  column.call([d * 0.04 + Vector3.UP * y, d * 0.13 + Vector3.UP * (y + 0.005), d * 0.195 + Vector3.UP * (y + 0.05), d * 0.21 + Vector3.UP * (y + 0.13), d * 0.21 + Vector3.UP * (top - 0.05), d * 0.21 + Vector3.UP * (top - 0.012), d * 0.21 + Vector3.UP * top], [0.036, 0.044, 0.05, 0.052, 0.047, 0.03, 0.004])
 if far == 0: for k in 6:
  var d = Vector3.RIGHT.rotated(Vector3.UP, k * 1.05)
  var at = Vector3.UP * 0.89 + d * 0.036
  for j in 5:
   var e = Vector3.RIGHT.rotated(Vector3.UP, j * TAU / 5.0) * 0.022
   for p in [at, at + e + Vector3.UP * 0.022, at + e.rotated(Vector3.UP, 0.9) + Vector3.UP * 0.022]:
    st.set_normal(Vector3.UP)
    st.set_color(Color("f7efd8").srgb_to_linear())
    st.add_vertex(p)
 return st.commit()

## Corals: a thicket of antlers, and thin scalloped plates one above another.
static func staghorn():
 var rng = RandomNumberGenerator.new()
 rng.seed = 7
 var st = Leafage.open()
 var low = Color("a95a38")
 var high = Color("f0b67c")
 for i in 9:
  var d = Vector3.RIGHT.rotated(Vector3.UP, i * 2.4)
  var root = d * rng.randf_range(0.02, 0.2) - Vector3.UP * 0.08
  var mid = root + d * 0.12 + Vector3.UP * rng.randf_range(0.25, 0.45)
  var tip = mid + d * 0.1 + Vector3.UP * rng.randf_range(0.25, 0.45)
  limb(st, [root, mid, tip, tip + Vector3.UP * 0.02], [0.05, 0.04, 0.026, 0.008], low, high, 6, 0.0)
  for k in 3:
   var at = root.lerp(mid, 0.6) if k == 0 else mid.lerp(tip, 0.3 * k)
   var o = d.rotated(Vector3.UP, [1.2, -1.1, 0.6][k])
   limb(st, [at, at + o * 0.1 + Vector3.UP * 0.09, at + o * 0.13 + Vector3.UP * 0.22], [0.03, 0.026, 0.009], low, Color("ffe0b8"), 5, 0.0)
 return st.commit()

static func plates():
 var rng = RandomNumberGenerator.new()
 rng.seed = 3
 var st = Leafage.open()
 for i in 7:
  var c = Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * rng.randf_range(0.02, 0.3) + Vector3.UP * (0.14 + 0.085 * i)
  var r = rng.randf_range(0.22, 0.42)
  var pts = [c - Vector3.UP * 0.06]
  var faces = []
  var n = 18
  for j in 2:
   for k in n: pts.append(c + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / n) * r * [0.5, 1.0 + 0.09 * sin(k * 2.3 + i) + 0.05 * sin(k * 5.1)][j] + Vector3.UP * ([0.0, 0.05][j] + 0.014 * sin(k * 1.7) * j))
  for k in n:
   var m = (k + 1) % n
   faces.append_array([[0, 1 + m, 1 + k], [1 + k, 1 + m, 1 + n + m], [1 + k, 1 + n + m, 1 + n + k]])
  var tone = [Color("c96f5f"), Color("b98a5a"), Color("a77a9a")][i % 3]
  skin(st, pts, faces, func(p, _n): return tone.darkened(0.25).lerp(tone.lightened(0.45), smoothstep(0.45, 1.0, Vector2(p.x - c.x, p.z - c.z).length() / r)), 0.8)
  limb(st, [c - Vector3.UP * (c.y + 0.08) * 0.9, c - Vector3.UP * 0.05], [0.06, 0.09], tone.darkened(0.5), tone.darkened(0.3), 6, 0.0)
 return st.commit()

static func add(meshes):
 for far in 3:
  var end = "" if far == 0 else "~%d" % far
  for k in TONES: meshes[k + end] = outcrop(k, far)
  meshes["Snag" + end] = snag(far)
  meshes["Cactus" + end] = cactus(far)
