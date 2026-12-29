extends RefCounted
## What the first peoples made and wore: clubs and axes of stone, a dog at heel, people sitting by a fire, and the
## great stones and mounds that outlast every camp. All of it is cut here from code, in the format of the other models.
const Arbor = preload("res://src/arbor.gd")
const WOODEN = 3.0
const FUR = 11.0
const ROCKY = 13.0
const EARTHY = 14.0
const LICHEN = Color("8c8a7e")
const TURF = Color("7f9a52")

static func open():
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 return st

static func corner(st, p, n, c, code):
 st.set_normal(n)
 st.set_color(c)
 st.set_uv(Vector2(code, 0))
 st.set_uv2(Vector2.ZERO)
 st.add_vertex(p)

## The soft grain of every hand-made surface.
static func grain(p, k): return sin(p.x * 11.0 + k) * sin(p.y * 9.0 + k * 1.7) * sin(p.z * 10.0 + k * 2.3)

## An uneven boulder or upright: a ball pressed toward a box, narrower at the top, with a broken face.
static func stone(st, at, size, yaw, seed_value, col = LICHEN, lean = 0.0, square = 0.55, taper = 0.3, code = ROCKY):
 var ico = Arbor.ico()
 var spin = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, lean)
 var pts = []
 for tri in ico[1]:
  var a = ico[0][tri[0]]
  var b = ico[0][tri[1]]
  var c = ico[0][tri[2]]
  var ab = (a + b).normalized()
  var bc = (b + c).normalized()
  var ca = (c + a).normalized()
  pts.append_array([[a, ab, ca], [b, bc, ab], [c, ca, bc], [ab, bc, ca]])
 var form = func(v):
  var m = maxf(absf(v.x), maxf(absf(v.y), absf(v.z)))
  var q = v.lerp(v / m * 0.86, square) * (1.0 + 0.13 * grain(v * 0.5, seed_value) + 0.05 * grain(v * 1.6, seed_value * 3.1))
  var up = q.y * 0.5 + 0.5
  var thin = 1.0 - taper * smoothstep(0.2, 1.0, up)
  return at + spin * Vector3(q.x * thin * size.x, up * size.y, q.z * thin * size.z)
 for t in pts:
  var p = [form.call(t[0]), form.call(t[1]), form.call(t[2])]
  var n = (p[2] - p[0]).cross(p[1] - p[0]).normalized()
  # Turned the right way out, so that nobody sees through to the inside of the far face.
  if n.dot(spin * (t[0] + t[1] + t[2])) < 0.0:
   n = -n
   p = [p[0], p[2], p[1]]
   t = [t[0], t[2], t[1]]
  var shade = col * (0.9 + 0.2 * absf(grain(t[0] * 2.0, seed_value + 5.0)))
  shade.a = 1.0
  for k in 3: corner(st, p[k], n.lerp((spin * t[k]).normalized(), 0.45).normalized(), shade.darkened(0.3 * (1.0 - smoothstep(0.0, 0.35, t[k].y * 0.5 + 0.5))), code)

## A plain block: middle, foot, half length, half thickness and height.
static func slab(st, x, y, long, thick, tall, col):
 for n in [Vector3.UP, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
  var u = Vector3.UP if n != Vector3.UP else Vector3.BACK
  var s = u.cross(n)
  var half = Vector3(long, tall * 0.5, thick)
  for e in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]: corner(st, Vector3(x, y + tall * 0.5, 0.0) + (n + s * e[0] + u * e[1]) * half, n, col, ROCKY)

static func rod(st, a, b, ra, rb, col, code = WOODEN, sides = 6):
 var axis = (b - a).normalized()
 var side = axis.cross(Vector3.FORWARD if absf(axis.z) < 0.9 else Vector3.RIGHT).normalized()
 var up = axis.cross(side)
 for i in sides:
  var n0 = side * cos(TAU * i / sides) + up * sin(TAU * i / sides)
  var n1 = side * cos(TAU * (i + 1) / sides) + up * sin(TAU * (i + 1) / sides)
  for e in [[a + n0 * ra, n0], [a + n1 * ra, n1], [b + n1 * rb, n1], [a + n0 * ra, n0], [b + n1 * rb, n1], [b + n0 * rb, n0]]: corner(st, e[0], e[1], col, code)
  corner(st, b, axis, col, code)
  corner(st, b + n0 * rb, axis, col, code)
  corner(st, b + n1 * rb, axis, col, code)

## A rounded hill of turf, low at the hem so that it runs out into the grass around it.
static func hill(st, rx, rz, h, col, seed_value, steep = 1.0):
 var rings = 10
 var sides = 28
 var at = func(i, j):
  var r = float(i) / rings
  var a = TAU * j / sides
  var y = pow(0.5 + 0.5 * cos(PI * r), steep) * h * (1.0 + 0.05 * sin(a * 3.0 + seed_value) * r) - 0.012 * r
  return Vector3(sin(a) * rx * r, y, cos(a) * rz * r)
 var way = func(i, j):
  var e = at.call(minf(rings, i + 0.5), j) - at.call(maxf(0.0, i - 0.5), j)
  var f = at.call(maxf(i, 0.4), j + 0.5) - at.call(maxf(i, 0.4), j - 0.5)
  var n = e.cross(f).normalized()
  return n if n.y > 0.0 else -n
 for i in rings:
  for j in sides:
   for k in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
    corner(st, at.call(k[0], k[1]), way.call(k[0], k[1]), col * Color(1, 1, 1) * (0.94 + 0.1 * absf(sin(k[1] * 2.3 + k[0]))), EARTHY)

## A copy of a finished model with its points moved by `form` and its colours by `dye`.
static func remake(mesh, form = Callable(), dye = Callable()):
 var a = mesh.surface_get_arrays(0)
 if form.is_valid(): for i in a[0].size(): a[0][i] = form.call(a[0][i])
 if dye.is_valid(): for i in a[3].size(): a[3][i] = dye.call(a[3][i], a[0][i])
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
 return out

## A figure with something in its hand.
static func arm(mesh, add):
 var out = remake(mesh)
 var st = open()
 add.call(st)
 st.commit(out)
 return out

static func sit(p):
 var hip = 0.026
 if p.y > hip: return Vector3(p.x, p.y - 0.019, p.z)
 var t = (hip - p.y) / hip
 return Vector3(p.x * (1.0 + 0.5 * t), 0.003 + 0.004 * (1.0 - t) + 0.3 * maxf(0.0, p.z + 0.008), p.z + 0.021 * t)

## Everything the companies wear and hold.
static func figures(meshes):
 if not meshes.has("Settler"): return
 var grip = Vector3(0.0105, 0.027, 0.008)
 var bark = Color("6d4a2a")
 var flint = Color("5f6468")
 meshes["Stone warrior"] = arm(meshes.Settler, func(st):
  rod(st, grip - Vector3(0, 0.006, 0.003), grip + Vector3(0.004, 0.026, 0.006), 0.0011, 0.0019, bark)
  stone(st, grip + Vector3(0.0042, 0.021, 0.0062), Vector3(0.0048, 0.0085, 0.0042), 0.4, 3.0, flint, 0.1, 0.2, 0.1)
  rod(st, grip + Vector3(0.0036, 0.021, 0.0052), grip + Vector3(0.0044, 0.0245, 0.0064), 0.0031, 0.0031, Color("b79a63")))
 meshes["Club bearer"] = arm(meshes["Settler woman"] if meshes.has("Settler woman") else meshes.Settler, func(st):
  rod(st, grip - Vector3(0, 0.005, 0.002), grip + Vector3(0.002, 0.018, 0.005), 0.0011, 0.0024, bark)
  rod(st, grip + Vector3(0.002, 0.018, 0.005), grip + Vector3(0.0032, 0.028, 0.0075), 0.0028, 0.0036, bark.lightened(0.12))
  for j in 5: stone(st, grip + Vector3(0.0028 + 0.0032 * sin(j * 1.3), 0.0215 + 0.001 * j, 0.0065 + 0.0032 * cos(j * 1.3)), Vector3(0.0011, 0.0022, 0.0011), j, 2.0 + j, Color("cfc9b8"), 0.0, 0.1))
 meshes["Axeman"] = arm(meshes.Settler, func(st):
  rod(st, grip - Vector3(0, 0.008, 0.002), grip + Vector3(0.001, 0.022, 0.004), 0.0011, 0.0013, bark)
  stone(st, grip + Vector3(0.001, 0.0165, 0.0065), Vector3(0.0014, 0.0055, 0.0062), 0.0, 6.0, Color("7d8478"), 0.0, 0.1, 0.0))
 # The mace of a mail-clad foot soldier, beaten out into the broad edge of a bronze axe.
 if meshes.has("Maceman"):
  var top = 0.0
  for v in meshes.Maceman.surface_get_arrays(0)[0]: top = maxf(top, v.y)
  var knob = top * 0.905
  var mid = Vector3.ZERO
  var many = 0
  for v in meshes.Maceman.surface_get_arrays(0)[0]:
   if v.y > knob:
    mid += v
    many += 1
  mid /= maxi(1, many)
  meshes["Bronze axeman"] = remake(meshes.Maceman, func(v):
   if v.y <= knob: return v
   var d = v - mid
   var out = clampf(d.z / 0.0026, -1.0, 1.0)
   return mid + Vector3(d.x * 0.22, d.y * (0.55 + 0.75 * maxf(0.0, out)), d.z * (1.0 + 1.5 * maxf(0.0, out))), func(col, v): return Color(0.8, 0.52, 0.22, col.a) if v.y > knob else col)
 meshes["Quarrier"] = arm(meshes["Huntress"] if meshes.has("Huntress") else meshes.Settler, func(st):
  rod(st, grip - Vector3(0, 0.004, 0.002), grip + Vector3(0.001, 0.014, 0.003), 0.0011, 0.0013, bark)
  stone(st, grip + Vector3(0.001, 0.0095, 0.003), Vector3(0.0035, 0.0065, 0.0035), 0.3, 9.0, Color("9a948a"), 0.0, 0.3, 0.0))
 meshes["Spear thrower"] = arm(meshes.Settler, func(st):
  rod(st, grip + Vector3(-0.001, -0.022, -0.016), grip + Vector3(0.002, 0.036, 0.02), 0.0009, 0.0008, Color("8a6338"))
  rod(st, grip + Vector3(0.002, 0.036, 0.02), grip + Vector3(0.0025, 0.0435, 0.0247), 0.001, 0.0001, Color("3a2718"))
  for j in 2: rod(st, Vector3(-0.004 + 0.004 * j, 0.018, -0.0085), Vector3(-0.007 + 0.006 * j, 0.062, -0.0095), 0.0008, 0.0003, Color("7a5530")))

## Folk by the fire and what stays in the ground after them, for the town drawer.
static func stage(meshes, people):
 var names = ["Settler", "Settler woman", "Huntress"]
 for j in 3: if people.has(names[j]): meshes["Sitter_%d" % j] = remake(people[names[j]], sit)
 if meshes.has("~Wolves"): meshes["Dog"] = dog(meshes["~Wolves"])
 var st = open()
 stone(st, Vector3(0, -0.02, 0), Vector3(0.03, 0.19, 0.022), 0.3, 1.0, LICHEN, 0.05, 0.6, 0.35)
 for j in 5: stone(st, Vector3(0.05 * sin(j * 1.35), -0.006, 0.045 * cos(j * 1.35)), Vector3(0.012, 0.018, 0.011), j, 4.0 + j, LICHEN.darkened(0.12), 0.0, 0.3)
 meshes["Standing stone"] = st.commit()
 st = open()
 for row in 3:
  for k in 5:
   var f = k / 4.0
   var tall = lerpf(0.062, 0.03, f) * (0.86 + 0.28 * absf(sin(row * 5.1 + k * 2.7)))
   stone(st, Vector3((row - 1) * 0.082 + 0.008 * sin(k * 2.1 + row), -0.012, (k - 2) * 0.098 + 0.01 * sin(row * 3.3 + k)), Vector3(0.017, tall + 0.012, 0.014), row + k * 1.7, row * 9.0 + k, LICHEN.lerp(Color("a39c86"), absf(sin(k + row * 2.0)) * 0.6), 0.06 * sin(k * 3.0), 0.5, 0.35)
 meshes["Stone alignment"] = st.commit()
 st = open()
 for j in 14:
  var a = TAU * j / 14.0
  var tall = 0.1 + 0.03 * absf(sin(j * 2.9))
  stone(st, Vector3(sin(a) * 0.24, -0.014, cos(a) * 0.24), Vector3(0.026, tall, 0.013), a, 20.0 + j, LICHEN.lerp(Color("9a8f7a"), 0.5 * absf(sin(j * 1.7))), 0.05 * sin(j * 4.0), 0.6, 0.3)
 stone(st, Vector3(0, -0.012, 0.02), Vector3(0.05, 0.034, 0.03), 0.5, 41.0, LICHEN.darkened(0.08), 0.0, 0.75, 0.05)
 stone(st, Vector3(0.05, -0.012, 0.35), Vector3(0.024, 0.13, 0.018), 0.3, 47.0, LICHEN, 0.12, 0.5, 0.4)
 meshes["Stone circle"] = st.commit()
 st = open()
 for j in 3:
  # Poured concrete: a broad foot, a smooth face and a parapet on top.
  for row in 3: stone(st, Vector3((j - 1) * 0.024, [-0.03, 0.004, 0.05][row], [0.0, -0.003, 0.004][row]), Vector3(0.0128, [0.034, 0.05, 0.012][row], [0.024, 0.013, 0.017][row]), 0.0, 80.0, Color("b4b8b6").darkened(0.06 * int(row == 0)), 0.0, 0.985, 0.0)
 meshes["Sea wall"] = st.commit()
 # One panel of a floodwall: poured concrete on a broad foot, with a coping along the top and a rib at the joint.
 st = open()
 for b in [[0.0, 0.0, 0.036, 0.02, 0.0045, 0.05], [0.0, 0.048, 0.036, 0.004, 0.0068, 0.0068], [0.033, 0.0, 0.003, 0.024, 0.0075, 0.046], [0.0, -0.02, 0.036, 0.014, 0.011, 0.028]]: slab(st, b[0], b[1], b[2], b[4], b[5], Color("8f8c84") if b[1] <= 0.0 else Color("a5a299"))
 meshes["Floodwall"] = st.commit()
 st = open()
 hill(st, 0.24, 0.33, 0.1, TURF, 4.0, 0.8)
 for s in [-1.0, 1.0]: stone(st, Vector3(0.028 * s, -0.01, 0.285), Vector3(0.014, 0.068, 0.014), 0.2 * s, 51.0 + s, LICHEN, 0.0, 0.7, 0.1)
 stone(st, Vector3(0, 0.05, 0.283), Vector3(0.052, 0.02, 0.022), 0.05, 57.0, LICHEN.lightened(0.05), 0.0, 0.75, 0.05)
 stone(st, Vector3(0, -0.01, 0.262), Vector3(0.022, 0.06, 0.008), 0.0, 59.0, Color("1c1a18"), 0.0, 0.9, 0.0)
 for j in 22:
  var a = 0.32 + (TAU - 0.64) * j / 21.0
  stone(st, Vector3(sin(a) * 0.215, -0.008, cos(a) * 0.298), Vector3(0.014, 0.026 + 0.008 * absf(sin(j * 2.2)), 0.011), a, 60.0 + j, LICHEN.darkened(0.1), 0.0, 0.5, 0.2)
 meshes["Earth tomb"] = st.commit()

## The first dog is a small wolf in a tan coat with a pale chest, and its tail is up.
static func dog(wolf):
 var top = wolf.get_aabb().end.y
 return remake(wolf, func(p): return Vector3(p.x * 1.15, p.y * 0.94 + 0.35 * maxf(0.0, -p.z - 0.005), p.z * 0.9), func(c, p):
  var tan_ = Color("a8713a").lerp(Color("e8d6b4"), 1.0 - smoothstep(0.15, 0.5, p.y / top) if p.z > -0.002 else 0.0)
  return tan_ * (0.55 + 1.6 * c.get_luminance()) if c.get_luminance() > 0.045 else c)

## What is left above the ground of whatever stood here: tumbled hearth stones, broken columns, the feet of thick walls,
## cracked slabs with their iron showing, and the bare ribs of a dome.
static func remains(meshes):
 var st = open()
 for j in 9: stone(st, Vector3(sin(j * 0.72) * (0.1 + 0.02 * (j % 2)), -0.008, cos(j * 0.72) * 0.11), Vector3(0.018, 0.022 + 0.012 * (j % 3), 0.016), j * 1.1, 60.0 + j, LICHEN, 0.1 * sin(j * 3.0))
 for j in 3: rod(st, Vector3(-0.05 + 0.05 * j, -0.01, 0.02 * j), Vector3(-0.045 + 0.05 * j, 0.05 - 0.012 * j, 0.02 * j + 0.012), 0.005, 0.003, Color("6f5a42"))
 meshes["Remains stones"] = st.commit()
 st = open()
 var pale = Color("c9bfa6")
 for j in 6:
  var at = Vector3(-0.14 + 0.056 * j, 0, -0.07 if j % 2 else 0.07)
  var tall = [0.13, 0.05, 0.16, 0.09, 0.03, 0.12][j]
  stone(st, at - Vector3(0, 0.01, 0), Vector3(0.022, 0.024, 0.022), 0.0, 70.0 + j, pale.darkened(0.12), 0.0, 0.9, 0.0)
  rod(st, at + Vector3(0, 0.012, 0), at + Vector3(0.002, tall, 0.001), 0.0135, 0.0115, pale, ROCKY, 10)
 rod(st, Vector3(0.0, 0.012, 0.0), Vector3(0.1, 0.014, 0.024), 0.0125, 0.0125, pale.darkened(0.08), ROCKY, 10)
 for j in 5: stone(st, Vector3(0.16 * sin(j * 2.3), -0.006, 0.12 * cos(j * 1.9)), Vector3(0.02, 0.018, 0.015), j, 80.0 + j, pale.darkened(0.2), 0.2, 0.8, 0.0)
 meshes["Remains columns"] = st.commit()
 st = open()
 var grey = Color("9b9384")
 for j in 22:
  var side = j % 4
  var run = (j / 4) * 0.045 - 0.11
  var at = Vector3(run, 0, -0.12) if side == 0 else (Vector3(run, 0, 0.12) if side == 1 else (Vector3(-0.13, 0, run) if side == 2 else Vector3(0.13, 0, run)))
  stone(st, at - Vector3(0, 0.012, 0), Vector3(0.027, 0.03 + 0.05 * absf(sin(j * 2.7)), 0.02) if side < 2 else Vector3(0.02, 0.03 + 0.05 * absf(sin(j * 1.9)), 0.027), 0.0, 90.0 + j, grey, 0.0, 0.92, 0.05)
 for j in 4: stone(st, Vector3(-0.13, 0.025 * j - 0.01, -0.12), Vector3(0.034 - 0.003 * j, 0.032, 0.034 - 0.003 * j), j * 0.4, 120.0 + j, grey.darkened(0.06), 0.0, 0.9, 0.0)
 meshes["Remains walls"] = st.commit()
 st = open()
 var bare_ = Color("8d8f8f")
 for j in 6:
  var at = Vector3(0.12 * sin(j * 1.05), -0.008, 0.11 * cos(j * 1.05))
  stone(st, at, Vector3(0.045, 0.014 + 0.09 * float(j % 3 == 0), 0.012 if j % 3 == 0 else 0.035), j * 1.3, 130.0 + j, bare_, 0.16 * sin(j * 2.0), 0.97, 0.0)
  for k in 3: rod(st, at + Vector3(0.012 * k - 0.012, 0.01, 0), at + Vector3(0.016 * k - 0.014, 0.045 + 0.1 * float(j % 3 == 0) + 0.008 * k, 0.01 * k), 0.0016, 0.0014, Color("7a4a30"), ROCKY, 5)
 meshes["Remains slabs"] = st.commit()
 st = open()
 for j in 9:
  var a = TAU * j / 9.0
  var far = 0.6 + 0.4 * absf(sin(j * 2.4))
  var last = Vector3(sin(a), 0, cos(a)) * 0.15
  for k in 5:
   var b = (k + 1) / 5.0 * far * PI * 0.48
   var next = Vector3(sin(a) * cos(b), sin(b), cos(a) * cos(b)) * 0.15
   rod(st, last, next, 0.0055, 0.0055, Color("aab2b8"), ROCKY, 6)
   last = next
 for j in 5: stone(st, Vector3(0.07 * sin(j * 1.3), -0.006, 0.07 * cos(j * 1.3)), Vector3(0.026, 0.012, 0.02), j, 150.0 + j, Color("747c84"), 0.1, 0.95, 0.0)
 meshes["Remains ribs"] = st.commit()
 # Loose broken masonry, for the foot of any ruin.
 st = open()
 for j in 7: stone(st, Vector3(0.014 * sin(j * 2.4) * (0.3 + 0.12 * j), -0.003, 0.014 * cos(j * 2.4) * (0.3 + 0.12 * j)), Vector3(0.0065, 0.0055 + 0.002 * (j % 3), 0.005), j * 1.7, 160.0 + j, Color("a0988a").darkened(0.05 * (j % 4)), 0.25 * sin(j * 1.9), 0.85, 0.1)
 meshes["Rubble"] = st.commit()
 # A field of battle: low graves, broken spears and lost shields.
 st = open()
 for j in 5: hill(st, 0.022, 0.036, 0.012, TURF.darkened(0.15), 3.0 + j)
 for j in 13:
  var at = Vector3(0.15 * sin(j * 2.4) * sqrt((j + 1) / 13.0), -0.004, 0.15 * cos(j * 2.4) * sqrt((j + 1) / 13.0))
  rod(st, at, at + Vector3(0.018 * sin(j * 1.7), 0.03 + 0.022 * absf(sin(j * 3.1)), 0.018 * cos(j * 2.9)), 0.0017, 0.0013, Color("6f5a42"), WOODEN, 5)
  if j % 3 == 0: rod(st, at + Vector3(0.02, 0.001, 0.008), at + Vector3(0.021, 0.004, 0.0085), 0.011, 0.009, Color("7a5138") if j % 2 else Color("77736a"), WOODEN, 10)
 for j in 4: stone(st, Vector3(0.12 * sin(j * 1.6 + 0.5), -0.005, 0.12 * cos(j * 1.6 + 0.5)), Vector3(0.007, 0.024, 0.005), j, 170.0 + j, LICHEN, 0.08 * j, 0.8, 0.2)
 meshes["Remains field"] = st.commit()
 # A heart of stakes with two long arms that lead the fish in, wattle between them.
 st = open()
 var ring = []
 for j in 15: ring.append(Vector3(sin(0.42 + (TAU - 0.84) * j / 14.0), 0, cos(0.42 + (TAU - 0.84) * j / 14.0)) * 0.075)
 var arms = [[], []]
 for s in 2: for j in 8: arms[s].append(Vector3((0.03 + 0.017 * j) * (1.0 if s else -1.0), 0, 0.069 + 0.015 * j))
 for line in [ring] + arms:
  for j in line.size():
   rod(st, line[j] - Vector3(0, 0.03, 0), line[j] + Vector3(0.001, 0.021 + 0.004 * absf(sin(j * 2.2)), 0), 0.0024, 0.0018, Color("6b5138"), WOODEN, 5)
   if j: for h in [0.003, 0.0085, 0.014]: rod(st, line[j - 1] + Vector3(0, h, 0), line[j] + Vector3(0, h, 0), 0.0015, 0.0015, Color("9a7a50"), WOODEN, 4)
 meshes["Fish trap"] = st.commit()
 # Grain kept off the ground in a clay jar as tall as a man, under a cap of thatch.
 st = open()
 for j in 4: rod(st, Vector3(0.007 * (1 if j % 2 else -1), -0.012, 0.007 * (1 if j < 2 else -1)), Vector3(0.007 * (1 if j % 2 else -1), 0.006, 0.007 * (1 if j < 2 else -1)), 0.0017, 0.0017, Color("5f4a34"), WOODEN, 5)
 rod(st, Vector3(0, 0.005, 0), Vector3(0, 0.014, 0), 0.0095, 0.0125, Color("a87b52"), EARTHY, 12)
 rod(st, Vector3(0, 0.014, 0), Vector3(0, 0.024, 0), 0.0125, 0.0105, Color("b0835a"), EARTHY, 12)
 rod(st, Vector3(0, 0.023, 0), Vector3(0, 0.036, 0), 0.0165, 0.001, Color("b89a5c"), WOODEN, 12)
 meshes["Clay store"] = st.commit()
 # Posts, a steep roof of thatch and the hay beneath it.
 st = open()
 for x in [-0.02, 0.0, 0.02]: for z in [-0.012, 0.012]: rod(st, Vector3(x, -0.012, z), Vector3(x, 0.017, z), 0.0016, 0.0014, Color("5f4a34"), WOODEN, 5)
 slab(st, 0.0, -0.01, 0.018, 0.009, 0.022, Color("c2a45a"))
 for s in [-1.0, 1.0]:
  var a = Vector3(-0.026, 0.0155, 0.018 * s)
  var b = Vector3(0.026, 0.0155, 0.018 * s)
  var c = Vector3(0.026, 0.034, 0.0)
  var d = Vector3(-0.026, 0.034, 0.0)
  var up = Vector3(0, 0.7, 0.72 * s).normalized()
  for q in [a, b, c, a, c, d, a, c, b, a, d, c]: corner(st, q, up, Color("a98c52"), WOODEN)
 for x in [-0.026, 0.026]: for q in [Vector3(x, 0.0155, -0.018), Vector3(x, 0.0155, 0.018), Vector3(x, 0.034, 0), Vector3(x, 0.0155, 0.018), Vector3(x, 0.0155, -0.018), Vector3(x, 0.034, 0)]: corner(st, q, Vector3(signf(x), 0, 0), Color("8a7042"), WOODEN)
 meshes["Haybarn"] = st.commit()
 # A long house of glass with its ribs showing and green within.
 st = open()
 slab(st, 0.0, -0.01, 0.034, 0.014, 0.014, Color("c9cfce"))
 slab(st, 0.0, 0.0035, 0.031, 0.011, 0.004, Color("5f9a4a"))
 for j in 8:
  var x = -0.034 + 0.068 * j / 7.0
  var last = Vector3(x, 0.004, -0.014)
  for k in 6:
   var a = PI * (k + 1) / 6.0
   var next = Vector3(x, 0.004 + 0.016 * sin(a), -0.014 * cos(a))
   rod(st, last, next, 0.0008, 0.0008, Color("e6ecec"), ROCKY, 4)
   if j < 7 and k % 2 == j % 2:
    var far = Vector3(0.068 / 7.0, 0, 0)
    var out_ = ((last + next) * 0.5 - Vector3(x, 0.004, 0)).normalized()
    for q in [last, next, next + far, last, next + far, last + far, last, next + far, next, last, last + far, next + far]: corner(st, q, out_, Color("a9d6d8"), ROCKY)
   last = next
 meshes["Glasshouse"] = st.commit()
