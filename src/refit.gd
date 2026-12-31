extends RefCounted
## What was built long ago keeps up with its owners. Every model that has no form of its own for a later age gets one here,
## made from the one it has: old roofs give way to tile, slate and glass, timber to plaster and steel, and round its foot come
## the lamps, masts and lights of the age. Flood walls, sea walls and the waggons of settlers and merchants are drawn here
## from the ground up. A look is one letter: a for the Stone and Copper ages, none for Bronze to High Middle, c for Late
## Middle and Early Modern, d for Industrial and Information, e for Planetary, f for Stellar and Galactic.
const StoneAge = preload("res://src/stoneage.gd")
const ORDER = ["_a", "", "_c", "_d", "_e", "_f"]
const PLAIN = 0.0
const STONE = 1.0
const TILE = 2.0
const WOOD = 3.0
const FACADE = 4.0
const GLASS = 5.0
const METAL = 6.0
const GLOW = 9.0
const THATCH = 12.0
const PLASTER = 15.0
const CLOTH = 18.0

# ---- drawing

static func face(st, a, b, c, n, col, code):
 for p in ([a, c, b] if (c - a).cross(b - a).dot(n) < 0.0 else [a, b, c]): StoneAge.corner(st, p, n, col, code)
static func quad(st, a, b, c, d, n, col, code):
 face(st, a, b, c, n, col, code)
 face(st, a, c, d, n, col, code)

## A block: the middle of its foot and its full size. `top` narrows it upward.
static func box(st, at, size, col, code = PLAIN, top = 1.0, yaw = 0.0):
 var b = Basis(Vector3.UP, yaw)
 var p = func(x, y, z): return at + b * Vector3(x * size.x * 0.5 * (top if y else 1.0), y * size.y, z * size.z * 0.5 * (top if y else 1.0))
 quad(st, p.call(-1, 1, -1), p.call(1, 1, -1), p.call(1, 1, 1), p.call(-1, 1, 1), Vector3.UP, col, code)
 for e in [[Vector3(0, 0, 1), -1, 1, 1, 1], [Vector3(0, 0, -1), -1, -1, 1, -1], [Vector3(1, 0, 0), 1, -1, 1, 1], [Vector3(-1, 0, 0), -1, -1, -1, 1]]:
  quad(st, p.call(e[1], 0, e[2]), p.call(e[3], 0, e[4]), p.call(e[3], 1, e[4]), p.call(e[1], 1, e[2]), b * e[0], col, code)

## One outline drawn out along x, closed at both ends. The outline runs up one side and down the other: [z, y].
static func run(st, line, x0, x1, col, code = PLAIN):
 var mid = Vector2.ZERO
 for q in line: mid += q / line.size()
 for k in line.size():
  var a = line[k]
  var b = line[(k + 1) % line.size()]
  var n = Vector3(0, -(b.x - a.x), b.y - a.y).normalized()
  if Vector2(n.z, n.y).dot((a + b) * 0.5 - mid) < 0.0: n = -n
  quad(st, Vector3(x0, a.y, a.x), Vector3(x1, a.y, a.x), Vector3(x1, b.y, b.x), Vector3(x0, b.y, b.x), n, col, code)
  for x in [x0, x1]: face(st, Vector3(x, a.y, a.x), Vector3(x, b.y, b.x), Vector3(x, mid.y, mid.x), Vector3(-1 if x == x0 else 1, 0, 0), col, code)

## A rounded body: `at` is its middle, `size` its full size. `square` 1 is an egg, less is nearer to a box.
static func pod(st, at, size, col, code = PLAIN, square = 0.6, nose = 0.0):
 var rows = 9
 var sides = 18
 var bend = func(x): return signf(x) * pow(absf(x), square)
 var here = func(j, k):
  var a = PI * j / rows - PI * 0.5
  var b = TAU * k / sides
  var q = Vector3(bend.call(cos(b)) * bend.call(cos(a)), bend.call(sin(a)), bend.call(sin(b)) * bend.call(cos(a)))
  q.x *= 1.0 - nose * maxf(0.0, q.z)
  q.y *= 1.0 - nose * 0.6 * maxf(0.0, q.z)
  return q
 var out_ = func(q): return Vector3(signf(q.x) * pow(absf(q.x), 2.0 / square - 1.0) / size.x, signf(q.y) * pow(absf(q.y), 2.0 / square - 1.0) / size.y, signf(q.z) * pow(absf(q.z), 2.0 / square - 1.0) / size.z).normalized()
 for j in rows: for k in sides:
  var c = [here.call(j, k), here.call(j, k + 1), here.call(j + 1, k + 1), here.call(j + 1, k)]
  for f in [[0, 1, 2], [0, 2, 3]]:
   var v = f.map(func(e): return at + c[e] * size * 0.5)
   var n = f.map(func(e): return out_.call(c[e]))
   if (v[1] - v[0]).cross(v[2] - v[0]).length_squared() < 1e-16: continue
   if (v[2] - v[0]).cross(v[1] - v[0]).dot(n[0] + n[1] + n[2]) < 0.0:
    v = [v[0], v[2], v[1]]
    n = [n[0], n[2], n[1]]
   for e in 3: StoneAge.corner(st, v[e], n[e], col, code)

static func lamp(st, x, z, y, tall, col, bulb, s = 1.0):
 StoneAge.rod(st, Vector3(x, y, z), Vector3(x, y + tall, z), 0.0011 * s, 0.0008 * s, col, METAL, 5)
 box(st, Vector3(x, y + tall, z), Vector3(0.0045, 0.0022, 0.0045) * s, bulb, GLOW, 0.6)

static func ring(st, at, rx, rz, thick, col, code = GLOW, sides = 28):
 for k in sides:
  var a = TAU * k / sides
  var b = TAU * (k + 1) / sides
  StoneAge.rod(st, at + Vector3(cos(a) * rx, 0, sin(a) * rz), at + Vector3(cos(b) * rx, 0, sin(b) * rz), thick, thick, col, code, 5)

# ---- walls against the water

const PIECE = 0.072
const DEEP = -0.05
## Which way the land lies: the water is on the side of -z.
static func walls() -> Dictionary:
 var out = {}
 var h = PIECE * 0.5
 var make = func(k, draw):
  var st = StoneAge.open()
  draw.call(st)
  out[k] = st.commit()
 var v = func(z, y): return Vector2(z, y)
 var sand = Color("b9ad95")
 var grey = Color("84888a")
 var pale = Color("ccd3d6")
 var steel = Color("5d6a72")
 var cyan = Color("6fe6da")
 var gold = Color("ffd890")
 # Flood walls. Dressed stone, then concrete panels with a railing, then a white barrier with glass, then a wall of light.
 make.call("Floodwall", func(st):
  run(st, [v.call(-0.0075, DEEP), v.call(-0.0055, 0.03), v.call(0.0055, 0.03), v.call(0.0075, DEEP)], -h, h, sand, STONE)
  run(st, [v.call(-0.0075, 0.03), v.call(-0.0075, 0.034), v.call(0.0075, 0.034), v.call(0.0075, 0.03)], -h, h, sand.lightened(0.18), PLASTER))
 make.call("Floodwall_d", func(st):
  run(st, [v.call(-0.0085, DEEP), v.call(-0.0085, 0.006), v.call(-0.0036, 0.011), v.call(-0.003, 0.036), v.call(0.003, 0.036), v.call(0.0036, 0.011), v.call(0.0085, 0.006), v.call(0.0085, DEEP)], -h, h, grey, PLASTER)
  run(st, [v.call(-0.0048, 0.036), v.call(-0.0048, 0.039), v.call(0.0048, 0.039), v.call(0.0048, 0.036)], -h, h, grey.lightened(0.25), PLASTER)
  for x in [-0.024, 0.0, 0.024]: box(st, Vector3(x, 0.008, 0.0), Vector3(0.0045, 0.0275, 0.0092), grey.darkened(0.12), PLASTER)
  run(st, [v.call(-0.0039, 0.026), v.call(-0.0039, 0.028), v.call(-0.0025, 0.028), v.call(-0.0025, 0.026)], -h, h, Color("e2b23a"), PLAIN))
 make.call("Floodwall_e", func(st):
  run(st, [v.call(-0.008, DEEP), v.call(-0.0072, 0.012), v.call(-0.0034, 0.018), v.call(0.0034, 0.018), v.call(0.0072, 0.012), v.call(0.008, DEEP)], -h, h, pale, PLASTER)
  run(st, [v.call(-0.0013, 0.018), v.call(-0.0013, 0.038), v.call(0.0013, 0.038), v.call(0.0013, 0.018)], -h, h, Color("8fc6d6"), GLASS)
  run(st, [v.call(-0.0022, 0.038), v.call(-0.0022, 0.0405), v.call(0.0022, 0.0405), v.call(0.0022, 0.038)], -h, h, pale, METAL)
  run(st, [v.call(-0.0074, 0.0125), v.call(-0.0058, 0.0148), v.call(-0.0052, 0.0142), v.call(-0.0068, 0.0119)], -h, h, cyan, GLOW))
 make.call("Floodwall_f", func(st):
  run(st, [v.call(-0.007, DEEP), v.call(-0.006, 0.007), v.call(0.006, 0.007), v.call(0.007, DEEP)], -h, h, Color("dcd6ee"), METAL)
  for j in 4: run(st, [v.call(-0.0009, 0.0105 + j * 0.0085), v.call(-0.0009, 0.0135 + j * 0.0085), v.call(0.0009, 0.0135 + j * 0.0085), v.call(0.0009, 0.0105 + j * 0.0085)], -h, h, Color("a99bff").lerp(cyan, j / 3.0), GLOW))
 # What stands at every bend and at the ends, so that no gap shows between two lengths.
 make.call("Floodwall post", func(st):
  box(st, Vector3(0, DEEP, 0), Vector3(0.017, 0.087, 0.017), sand.darkened(0.06), STONE, 0.94)
  box(st, Vector3(0, 0.037, 0), Vector3(0.0195, 0.0035, 0.0195), sand.lightened(0.18), PLASTER))
 make.call("Floodwall post_d", func(st):
  box(st, Vector3(0, DEEP, 0), Vector3(0.0125, 0.0905, 0.0125), grey.darkened(0.08), PLASTER)
  box(st, Vector3(0, 0.0405, 0), Vector3(0.0145, 0.0026, 0.0145), grey.lightened(0.25), PLASTER))
 make.call("Floodwall post_e", func(st):
  box(st, Vector3(0, DEEP, 0), Vector3(0.0115, 0.0935, 0.0115), pale, METAL, 0.8)
  box(st, Vector3(0, 0.0435, 0), Vector3(0.007, 0.0018, 0.007), cyan, GLOW))
 make.call("Floodwall post_f", func(st):
  box(st, Vector3(0, DEEP, 0), Vector3(0.0105, 0.094, 0.0105), Color("dcd6ee"), METAL, 0.62)
  box(st, Vector3(0, 0.0445, 0), Vector3(0.0062, 0.0062, 0.0062), Color("b9adff"), GLOW, 0.4))
 # Sea walls. The sea comes at them harder: a stepped apron below, a curved face that throws the wave back, and a walk on top.
 make.call("Sea wall", func(st):
  run(st, [v.call(-0.02, DEEP), v.call(-0.011, 0.03), v.call(0.011, 0.03), v.call(0.012, DEEP)], -h, h, sand, STONE)
  run(st, [v.call(-0.0125, 0.03), v.call(-0.0125, 0.0385), v.call(-0.008, 0.0385), v.call(-0.008, 0.03)], -h, h, sand.lightened(0.12), STONE))
 make.call("Sea wall_d", func(st):
  for j in 4: run(st, [v.call(-0.042 + j * 0.0065, DEEP), v.call(-0.042 + j * 0.0065, -0.004 + j * 0.0048), v.call(-0.0345 + j * 0.0065, -0.004 + j * 0.0048), v.call(-0.0345 + j * 0.0065, DEEP)], -h, h, grey.darkened(0.16 - j * 0.03), PLASTER)
  # The hollow face, and its lip out over the water.
  run(st, [v.call(-0.0165, DEEP), v.call(-0.0165, 0.012), v.call(-0.0128, 0.02), v.call(-0.0118, 0.027), v.call(-0.0138, 0.034), v.call(-0.018, 0.0385), v.call(-0.0165, 0.0405), v.call(-0.0085, 0.0405), v.call(-0.007, 0.036), v.call(-0.007, DEEP)], -h, h, grey.lightened(0.1), PLASTER)
  run(st, [v.call(-0.0075, DEEP), v.call(-0.0075, 0.027), v.call(0.016, 0.027), v.call(0.0185, DEEP)], -h, h, Color("8f8b84"), PLASTER)
  run(st, [v.call(0.0125, 0.027), v.call(0.0125, 0.0295), v.call(0.0162, 0.0295), v.call(0.0162, 0.027)], -h, h, pale, PLASTER)
  for y in [0.0325, 0.0365]: StoneAge.rod(st, Vector3(-h, y, 0.0145), Vector3(h, y, 0.0145), 0.0006, 0.0006, steel, METAL, 4)
  for j in 5: StoneAge.rod(st, Vector3(-h + PIECE * (j + 0.5) / 5.0, 0.0295, 0.0145), Vector3(-h + PIECE * (j + 0.5) / 5.0, 0.0368, 0.0145), 0.0006, 0.0006, steel, METAL, 4)
  lamp(st, 0.0, 0.006, 0.027, 0.03, steel, gold, 1.2))
 make.call("Sea wall_e", func(st):
  run(st, [v.call(-0.04, DEEP), v.call(-0.036, -0.002), v.call(-0.021, 0.012), v.call(-0.017, DEEP)], -h, h, pale.darkened(0.1), PLASTER)
  run(st, [v.call(-0.019, DEEP), v.call(-0.018, 0.016), v.call(-0.0135, 0.026), v.call(0.016, 0.026), v.call(0.0185, DEEP)], -h, h, pale, PLASTER)
  run(st, [v.call(-0.0125, 0.026), v.call(-0.0185, 0.0445), v.call(-0.0168, 0.045), v.call(-0.0105, 0.026)], -h, h, Color("8fc6d6"), GLASS)
  run(st, [v.call(-0.0192, 0.0442), v.call(-0.0192, 0.0466), v.call(-0.0158, 0.0466), v.call(-0.0158, 0.0442)], -h, h, pale, METAL)
  run(st, [v.call(-0.0186, 0.0168), v.call(-0.0166, 0.0212), v.call(-0.0158, 0.0206), v.call(-0.0178, 0.0162)], -h, h, cyan, GLOW)
  run(st, [v.call(0.004, 0.026), v.call(0.004, 0.0268), v.call(0.012, 0.0268), v.call(0.012, 0.026)], -h, h, Color("6f9a5a"), PLAIN)
  for x in [-0.018, 0.018]: lamp(st, x, 0.001, 0.026, 0.02, pale, cyan, 1.1))
 make.call("Sea wall_f", func(st):
  run(st, [v.call(-0.032, DEEP), v.call(-0.018, 0.012), v.call(0.012, 0.018), v.call(0.018, DEEP)], -h, h, Color("dcd6ee"), METAL)
  for j in 6: run(st, [v.call(-0.0138 - j * 0.0011, 0.017 + j * 0.0072), v.call(-0.0142 - j * 0.0011, 0.0192 + j * 0.0072), v.call(-0.0126 - j * 0.0011, 0.0192 + j * 0.0072), v.call(-0.0122 - j * 0.0011, 0.017 + j * 0.0072)], -h, h, Color("a99bff").lerp(cyan, j / 5.0), GLOW))
 for look in [["", sand.darkened(0.05), STONE, sand.lightened(0.15), PLASTER, 0.042], ["_d", grey, PLASTER, gold, GLOW, 0.045], ["_e", pale, METAL, cyan, GLOW, 0.052], ["_f", Color("dcd6ee"), METAL, Color("b9adff"), GLOW, 0.064]]:
  make.call("Sea wall post" + look[0], func(st):
   box(st, Vector3(0, DEEP, 0), Vector3(0.041, look[5] - DEEP, 0.041), look[1], look[2], 0.8)
   box(st, Vector3(0, look[5], 0), Vector3(0.026, 0.004, 0.026), look[3], look[4], 0.8))
 return out

# ---- waggons

static func wheel(st, x, y, z, r, wide, col = Color("23262a")):
 StoneAge.rod(st, Vector3(x - wide * 0.5, y, z), Vector3(x + wide * 0.5, y, z), r, r, col, PLAIN, 14)
 for s in [-1, 1]: StoneAge.rod(st, Vector3(x + s * wide * 0.5, y, z), Vector3(x + s * wide * 0.56, y, z), r * 0.55, r * 0.5, Color("b8bec2"), METAL, 10)

static func waggons() -> Dictionary:
 var out = {}
 var st = StoneAge.open()
 # A lorry with a canvas back, for the Industrial and Information ages.
 var paint = Color("3f6f8c")
 box(st, Vector3(0, 0.011, 0), Vector3(0.03, 0.005, 0.105), Color("33383c"), METAL)
 for z in [-0.034, -0.019, 0.036]: for x in [-0.0155, 0.0155]: wheel(st, x, 0.0095, z, 0.0095, 0.007)
 box(st, Vector3(0, 0.016, 0.037), Vector3(0.033, 0.019, 0.026), paint, METAL, 0.96)
 box(st, Vector3(0, 0.035, 0.0345), Vector3(0.031, 0.012, 0.02), Color("2f3d49"), GLASS, 0.84)
 box(st, Vector3(0, 0.047, 0.0345), Vector3(0.027, 0.002, 0.018), paint.lightened(0.1), METAL)
 box(st, Vector3(0, 0.016, 0.0505), Vector3(0.03, 0.006, 0.003), Color("c9ced2"), METAL)
 for x in [-0.011, 0.011]: box(st, Vector3(x, 0.024, 0.0502), Vector3(0.005, 0.004, 0.002), Color("ffe9b0"), GLOW)
 box(st, Vector3(0, 0.016, -0.015), Vector3(0.036, 0.009, 0.072), Color("7a5a3a"), WOOD)
 var bow = []
 for j in 9: bow.append(Vector2(cos(PI * j / 8.0) * 0.0178, 0.025 + sin(PI * j / 8.0) * 0.026))
 for k in 8:
  var n = Vector3(cos(PI * (k + 0.5) / 8.0), sin(PI * (k + 0.5) / 8.0), 0)
  quad(st, Vector3(bow[k].x, bow[k].y, -0.05), Vector3(bow[k + 1].x, bow[k + 1].y, -0.05), Vector3(bow[k + 1].x, bow[k + 1].y, 0.02), Vector3(bow[k].x, bow[k].y, 0.02), n, Color("c8bd9c"), CLOTH)
  for z in [-0.05, 0.02]: face(st, Vector3(bow[k].x, bow[k].y, z), Vector3(bow[k + 1].x, bow[k + 1].y, z), Vector3(0, 0.025, z), Vector3(0, 0, signf(z)), Color("a89d7e"), CLOTH)
 out["Waggon_d"] = st.commit()
 # A six-wheeled rover with a glass cabin and sun wings, for the Planetary age.
 st = StoneAge.open()
 var white = Color("e9edee")
 for z in [-0.034, 0.0, 0.034]: for x in [-0.019, 0.019]: wheel(st, x, 0.0105, z, 0.0105, 0.009, Color("3a4046"))
 box(st, Vector3(0, 0.012, 0), Vector3(0.028, 0.008, 0.1), Color("7c868c"), METAL)
 pod(st, Vector3(0, 0.03, -0.012), Vector3(0.04, 0.024, 0.076), white, METAL, 0.45)
 pod(st, Vector3(0, 0.031, 0.031), Vector3(0.034, 0.023, 0.042), Color("6fb4c8"), GLASS, 0.7)
 pod(st, Vector3(0, 0.0215, 0.0), Vector3(0.042, 0.003, 0.1), Color("6fe6da"), GLOW, 0.5)
 for x in [-1, 1]: box(st, Vector3(x * 0.031, 0.043, -0.016), Vector3(0.026, 0.0015, 0.05), Color("27406e"), GLASS)
 StoneAge.rod(st, Vector3(-0.044, 0.0425, -0.016), Vector3(0.044, 0.0425, -0.016), 0.001, 0.001, white, METAL, 5)
 StoneAge.rod(st, Vector3(0.012, 0.04, -0.04), Vector3(0.012, 0.068, -0.043), 0.0007, 0.0005, white, METAL, 4)
 out["Waggon_e"] = st.commit()
 # A barge that rides on light, for the Stellar and Galactic ages.
 st = StoneAge.open()
 pod(st, Vector3(0, 0.032, 0), Vector3(0.042, 0.021, 0.118), Color("ddd8ee"), METAL, 0.72, 0.45)
 pod(st, Vector3(0, 0.031, 0), Vector3(0.0435, 0.0035, 0.112), Color("8affea"), GLOW, 0.72, 0.42)
 for x in [-1, 1]:
  pod(st, Vector3(x * 0.028, 0.026, -0.008), Vector3(0.012, 0.011, 0.08), Color("a79fce"), METAL, 0.85, 0.3)
  pod(st, Vector3(x * 0.028, 0.0205, -0.008), Vector3(0.008, 0.004, 0.068), Color("a99bff"), GLOW, 0.85)
 pod(st, Vector3(0, 0.041, 0.018), Vector3(0.023, 0.014, 0.036), Color("7ea6e0"), GLASS, 0.9, 0.2)
 for j in 3: pod(st, Vector3(0, 0.0435, -0.036 + j * 0.0155), Vector3(0.024, 0.013, 0.0135), Color("c8b8ff") if j % 2 else Color("efeaf8"), METAL, 0.5)
 out["Waggon_f"] = st.commit()
 return out

## Clothes of the age for people who bear no arms: cloth, leather and hats take new colours.
const DRESS = {"_c": ["5a4660", "3d5a78", "7a5236", "2e4a44"], "_d": ["4a5f7c", "a8562c", "59616a", "3a4a3c"], "_e": ["e6ebed", "8fc9c4", "d7dde2", "6f9fb8"], "_f": ["e4def4", "a698e0", "cfe8ee", "7f86c4"]}
static func clothes(mesh, look):
 var a = mesh.surface_get_arrays(0)
 for i in a[Mesh.ARRAY_VERTEX].size():
  var code = roundf(a[Mesh.ARRAY_TEX_UV][i].x)
  var c: Color = a[Mesh.ARRAY_COLOR][i]
  if code in [CLOTH, 20.0]:
   # The same garment takes one colour, by the colour that it had.
   var dye = Color(DRESS[look][int(c.h * 11.0 + c.s * 5.0) % 4])
   a[Mesh.ARRAY_COLOR][i] = dye * clampf(0.55 + 1.1 * c.get_luminance(), 0.6, 1.15)
   a[Mesh.ARRAY_COLOR][i].a = c.a
  elif code == THATCH:
   a[Mesh.ARRAY_TEX_UV][i].x = METAL if look != "_c" else CLOTH
   a[Mesh.ARRAY_COLOR][i] = {"_c": Color("3a3230"), "_d": Color("e2b23a"), "_e": Color("eef2f3"), "_f": Color("d9d2f2")}[look]
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, mesh.surface_get_format(0) & (0xfff << Mesh.ARRAY_FORMAT_CUSTOM_BASE))
 return out

# ---- anything else

## For each look: what becomes of each surface [new surface, colour it goes toward, how far].
const RENEW = {
"_c": {THATCH: [TILE, "a8553a", 0.7], WOOD: [PLASTER, "d8c8a6", 0.45], PLASTER: [PLASTER, "e6dabd", 0.35], STONE: [STONE, "cdbf9f", 0.25]},
"_d": {THATCH: [METAL, "56626b", 0.75], TILE: [METAL, "5d5a5c", 0.5], WOOD: [STONE, "9a5a42", 0.5], PLASTER: [PLASTER, "d9d8d2", 0.45], STONE: [STONE, "b9b4aa", 0.25]},
"_e": {THATCH: [GLASS, "4f86a0", 0.8], TILE: [GLASS, "3f7690", 0.62], WOOD: [METAL, "e6ebed", 0.65], PLASTER: [PLASTER, "f1f4f4", 0.6], STONE: [PLASTER, "e3e6e4", 0.5], METAL: [METAL, "dfe6ea", 0.5]},
"_f": {THATCH: [GLASS, "7a72c8", 0.8], TILE: [GLASS, "7a72c8", 0.68], WOOD: [METAL, "ddd6f0", 0.75], PLASTER: [METAL, "e6e0f6", 0.65], STONE: [METAL, "d2cce6", 0.6], METAL: [METAL, "d8d0f0", 0.55], GLASS: [GLASS, "7f8fe0", 0.45], PLAIN: [PLAIN, "ded8f0", 0.4], GLOW: [GLOW, "a99bff", 0.6]}}
static func renew(mesh, look):
 var a = mesh.surface_get_arrays(0)
 var rule = RENEW[look]
 var foot = [INF, INF, -INF, -INF]
 var tall = 0.0
 for i in a[Mesh.ARRAY_VERTEX].size():
  var p: Vector3 = a[Mesh.ARRAY_VERTEX][i]
  tall = maxf(tall, p.y)
  if p.y < 0.02 and p.y > -0.02: foot = [minf(foot[0], p.x), minf(foot[1], p.z), maxf(foot[2], p.x), maxf(foot[3], p.z)]
  var row = rule.get(roundf(a[Mesh.ARRAY_TEX_UV][i].x))
  if row == null: continue
  a[Mesh.ARRAY_TEX_UV][i].x = row[0]
  var c: Color = a[Mesh.ARRAY_COLOR][i]
  # Light and shade stay where they were.
  var to = Color(row[1]) * clampf(0.5 + 1.0 * c.get_luminance(), 0.55, 1.12)
  a[Mesh.ARRAY_COLOR][i] = Color(lerpf(c.r, to.r, row[2]), lerpf(c.g, to.g, row[2]), lerpf(c.b, to.b, row[2]), c.a)
 var st = SurfaceTool.new()
 var base = ArrayMesh.new()
 base.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 if foot[0] < foot[2]: trim(st, look, foot, tall)
 var more = st.commit()
 var both = SurfaceTool.new()
 both.append_from(base, 0, Transform3D.IDENTITY)
 if more.get_surface_count(): both.append_from(more, 0, Transform3D.IDENTITY)
 return both.commit()

## The lamps, masts, wings and lights of an age, set round a foot [x0, z0, x1, z1].
static func trim(st, look, foot, tall):
 var x0 = foot[0]
 var z0 = foot[1]
 var x1 = foot[2]
 var z1 = foot[3]
 var wide = maxf(x1 - x0, z1 - z0)
 var s = clampf(wide / 0.11, 0.55, 1.7)
 var mid = Vector3((x0 + x1) * 0.5, 0, (z0 + z1) * 0.5)
 var o = 0.004 * s
 var corners = [[x0 - o, z0 - o], [x1 + o, z0 - o], [x1 + o, z1 + o], [x0 - o, z1 + o]]
 match look:
  "_c":
   for q in corners: lamp(st, q[0], q[1], -0.004, 0.017 * s, Color("3a332c"), Color("ffcf7a"), s)
   # A flagstaff by the door.
   var f = Vector3(x1 + o, 0, mid.z)
   StoneAge.rod(st, f, f + Vector3(0, 0.05 * s, 0), 0.0012 * s, 0.0008 * s, Color("6b4a2e"), WOOD, 5)
   for n in [Vector3.BACK, Vector3.FORWARD]: face(st, f + Vector3(0, 0.049, 0) * s, f + Vector3(0, 0.037, 0) * s, f + Vector3(0.018, 0.043, 0) * s, n, Color("b03a32"), CLOTH)
  "_d":
   for q in corners: lamp(st, q[0], q[1], -0.004, 0.024 * s, Color("4a545a"), Color("fff0c8"), s)
   var m = Vector3(x0 - o, 0, z0 + (z1 - z0) * 0.35)
   StoneAge.rod(st, m, m + Vector3(0, tall + 0.026 * s, 0), 0.0012 * s, 0.0005 * s, Color("8a949a"), METAL, 4)
   for j in 3: StoneAge.rod(st, m + Vector3(-0.006 * s, tall + (0.008 + 0.006 * j) * s, 0), m + Vector3(0.006 * s, tall + (0.008 + 0.006 * j) * s, 0), 0.0005 * s, 0.0005 * s, Color("8a949a"), METAL, 4)
   box(st, Vector3(x1 + 0.007 * s, -0.004, z0 + 0.012 * s), Vector3(0.011, 0.013, 0.015) * s, Color("aeb4b6"), METAL)
  "_e", "_f":
   var light = Color("6fe6da") if look == "_e" else Color("a99bff")
   var body = Color("e9edee") if look == "_e" else Color("ddd6f0")
   # A band of light along the foot of every wall.
   for k in 4:
    var p = corners[k]
    var q = corners[(k + 1) % 4]
    StoneAge.rod(st, Vector3(p[0], 0.0022 * s, p[1]), Vector3(q[0], 0.0022 * s, q[1]), 0.0011 * s, 0.0011 * s, light, GLOW, 4)
    box(st, Vector3(p[0], -0.004, p[1]), Vector3(0.006, (0.026 if look == "_e" else 0.034), 0.006) * s, body, METAL, 0.5)
    box(st, Vector3(p[0], (0.022 if look == "_e" else 0.03) * s, p[1]), Vector3(0.0036, 0.003, 0.0036) * s, light, GLOW)
   if look == "_e":
    # Sun wings on a mast.
    var m = Vector3(x0 - o, 0, mid.z)
    StoneAge.rod(st, m, m + Vector3(0, tall + 0.012 * s, 0), 0.0014 * s, 0.001 * s, body, METAL, 5)
    for e in [-1, 1]: box(st, m + Vector3(0, tall + 0.012 * s, e * 0.013 * s), Vector3(0.016, 0.0014, 0.022) * s, Color("27406e"), GLASS)
   else:
    # Two rings that hang over the roof.
    ring(st, mid + Vector3(0, tall + 0.012 * s, 0), wide * 0.34, wide * 0.34, 0.0013 * s, light)
    ring(st, mid + Vector3(0, tall + 0.022 * s, 0), wide * 0.2, wide * 0.2, 0.001 * s, Color("ffd890"), GLOW, 20)

## The name of a model as this look shows it, made on first use. `first` is the look that the plain model has by itself.
static func fit(scape, k, look, first = ""):
 if scape.meshes.has(k + look): return k + look
 var at = ORDER.find(look)
 if at < 2: return k
 # The nearest older form that was drawn by hand is the one to go on from.
 var from = k
 for n in range(at - 1, 1, -1): if scape.meshes.has(k + ORDER[n]) and not scape.refitted.has(k + ORDER[n]):
  from = k + ORDER[n]
  break
 if from == k and (not scape.meshes.has(k) or at <= ORDER.find(first)): return k
 scape.meshes[k + look] = renew(scape.meshes[from], look)
 scape.heights[k + look] = scape.meshes[k + look].get_aabb().end.y
 scape.refitted[k + look] = true
 return k + look
