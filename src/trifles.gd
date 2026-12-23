extends RefCounted
## Little things that lie about in wild country: a mossy log with mushrooms, a termite mound, driftwood
## and shells, lilies on a pond. Each is one small scene about a unit across, sunk into the ground.
const Arbor = preload("res://src/arbor.gd")
## Scenes found in each kind of country, most common first.
const COUNTRY = {
 "Forest": ["Deadfall", "Mossrock", "Toadstools", "Brush", "Stump", "Burrow"],
 "Redwoods": ["Deadfall", "Toadstools", "Mossrock", "Brush", "Deadfall"],
 "Taiga": ["Deadfall", "Mossrock", "Toadstools", "Stump", "Cairn"],
 "Monsoon forest": ["Deadfall", "Bigleaf", "Toadstools", "Termites", "Brush"],
 "Jungle": ["Bigleaf", "Bigleaf", "Deadfall", "Mossrock", "Toadstools"],
 "Savannah": ["Tussock", "Pebbles", "Tussock", "Burrow", "Tussock", "Pebbles"],
 "Grassland": ["Tussock", "Pebbles", "Burrow", "Mossrock", "Tussock", "Brush"],
 "Steppe": ["Tussock", "Pebbles", "Tumble", "Burrow", "Bones", "Tussock"],
 "Desert": ["Pebbles", "Agave", "Tumble", "Bones", "Pebbles", "Agave"],
 "Tundra": ["Cotton", "Cairn", "Tussock", "Cairn", "Cotton", "Pebbles"],
 "Swamp": ["Lilies", "Cattails", "Deadfall", "Cattails", "Lilies"],
 "Marsh": ["Cattails", "Lilies", "Tussock", "Cattails"],
 "Bog": ["Cotton", "Lilies", "Tussock", "Deadfall", "Cotton"],
 "Wetland": ["Cattails", "Lilies", "Cattails", "Tussock"],
 "Mangroves": ["Driftwood", "Cattails"],
 "Ice": ["Drift", "Drift", "Cairn"]
}
const KINDS = ["Deadfall", "Mossrock", "Toadstools", "Brush", "Stump", "Burrow", "Bigleaf", "Termites", "Tussock", "Pebbles", "Bones", "Tumble", "Agave", "Cotton", "Cairn", "Lilies", "Cattails", "Driftwood", "Drift"]
## Those that keep their colour all year.
const STILL = ["Deadfall", "Mossrock", "Toadstools", "Stump", "Burrow", "Termites", "Pebbles", "Bones", "Tumble", "Agave", "Cairn", "Driftwood", "Drift"]

static func lump(st, at, size, low, high, rng, rough = 0.18):
 var geo = Arbor.ico()
 var pts = []
 for p in geo[0]: pts.append(at + p * size * (1.0 + rng.randf_range(-rough, rough)))
 for tri in geo[1]:
  var a = pts[tri[0]]
  var b = pts[tri[1]]
  var c = pts[tri[2]]
  var n = (b - a).cross(c - a).normalized()
  if n.dot((a + b + c) / 3.0 - at) < 0.0: n = -n
  if n.y < -0.5: continue
  st.set_normal(n)
  st.set_color(low.lerp(high, smoothstep(-0.1, 0.8, n.y) * rng.randf_range(0.75, 1.0)).srgb_to_linear())
  for p in [a, b, c]: st.add_vertex(p)

static func leaf(st, base, dir, length, width, low, high, droop = 0.4):
 var side = dir.cross(Vector3.UP).normalized() * width
 var last = [base, base]
 for k in 3:
  var f = (k + 1) / 3.0
  var mid = base + dir * length * f + Vector3.DOWN * droop * length * f * f
  var wide = side * sin(PI * minf(0.97, 0.18 + f * 0.8))
  var now = [mid - wide, mid + wide]
  for p in [last[0], now[0], now[1], last[0], now[1], last[1]]:
   st.set_normal((Vector3.UP + dir * 0.3).normalized())
   st.set_color(low.lerp(high, f).srgb_to_linear())
   st.add_vertex(p)
  last = now

static func blades(st, at, count, height, spread, low, high, rng, width = 0.02):
 for k in count:
  var dir = Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + rng.randf()) / count)
  leaf(st, at + dir * spread * 0.2 * rng.randf(), (dir * spread + Vector3.UP * height).normalized(), height * rng.randf_range(0.7, 1.15), width, low, high.lerp(low, 0.4 * rng.randf()), 0.35)

static func spot(rng, near, far): return Vector3.RIGHT.rotated(Vector3.UP, TAU * rng.randf()) * rng.randf_range(near, far)

static func scene(kind):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(kind)
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var bark = Color("5d4a38")
 var moss = Color("6d8a34")
 var up = Vector3.UP
 match kind:
  "Deadfall":
   # A fallen trunk, broken off short, with moss along its back and brackets of fungus.
   Arbor.tube(st, Vector3(-0.8, 0.07, -0.1), Vector3(0.1, 0.1, 0.05), 0.13, 0.115, bark, 8)
   Arbor.tube(st, Vector3(0.1, 0.1, 0.05), Vector3(0.95, 0.06, 0.3), 0.115, 0.07, bark, 8)
   lump(st, Vector3(-0.8, 0.07, -0.1), Vector3(0.05, 0.12, 0.12), Color("a98a5e"), Color("c9a871"), rng, 0.3)
   Arbor.tube(st, Vector3(0.35, 0.12, 0.1), Vector3(0.55, 0.42, -0.25), 0.04, 0.012, bark, 5)
   Arbor.tube(st, Vector3(-0.2, 0.12, 0.0), Vector3(-0.1, 0.33, 0.3), 0.035, 0.01, bark, 5)
   for k in 6: lump(st, Vector3(-0.65 + 0.24 * k, 0.17, -0.07 + 0.06 * k), Vector3(0.15, 0.045, 0.09), moss.darkened(0.3), moss, rng, 0.25)
   for k in 4: lump(st, Vector3(-0.5 + 0.2 * k, 0.09, 0.09 + 0.05 * k), Vector3(0.05, 0.016, 0.055), Color("b5783c"), Color("f0cf95"), rng, 0.1)
   for k in 9: leaf(st, spot(rng, 0.2, 0.8) + up * 0.015, spot(rng, 1.0, 1.0), 0.09, 0.03, Color("8a5a2c"), Color("c08a3e"), 0.0)
   blades(st, Vector3(0.2, 0.0, -0.25), 8, 0.32, 0.6, Color("39521f"), Color("7f9a3f"), rng, 0.03)
  "Mossrock":
   for k in 6:
    var p = spot(rng, 0.0, 0.62)
    var s = rng.randf_range(0.12, 0.34) * (1.25 - p.length())
    lump(st, p + up * s * 0.2, Vector3(s * 1.2, s * 0.8, s), Color("5b5a55"), Color("9a978c"), rng, 0.2)
    lump(st, p + up * s * 0.52, Vector3(s * 0.95, s * 0.5, s * 0.8), moss.darkened(0.35), moss.lerp(Color("a3a955"), rng.randf() * 0.5), rng, 0.2)
   blades(st, Vector3(0.45, 0.0, 0.2), 9, 0.26, 0.7, Color("3f5a22"), Color("8ba348"), rng, 0.025)
   blades(st, Vector3(-0.4, 0.0, -0.3), 7, 0.22, 0.7, Color("3f5a22"), Color("8ba348"), rng, 0.025)
  "Toadstools":
   for k in 11:
    var p = Vector3.RIGHT.rotated(up, TAU * k / 11.0) * rng.randf_range(0.4, 0.62)
    var h = rng.randf_range(0.09, 0.22)
    Arbor.tube(st, p, p + up * h, 0.026, 0.02, Color("efe6d0"), 5)
    lump(st, p + up * h, Vector3(0.085, 0.045, 0.085) * (0.7 + h * 2.4), Color("9c3a22"), Color("d9552e") if k % 3 else Color("e2b36a"), rng, 0.07)
   for k in 14: leaf(st, spot(rng, 0.0, 0.8) + up * 0.012, spot(rng, 1.0, 1.0), 0.1, 0.034, Color("7d5228"), Color("b98a45"), 0.0)
  "Brush":
   for k in 7:
    var p = spot(rng, 0.0, 0.5)
    lump(st, p + up * 0.17, Vector3(0.2, 0.17, 0.2) * rng.randf_range(0.7, 1.2), Color("2f4a1e"), Color("7f9a42"), rng, 0.3)
    if k % 2: for j in 5: lump(st, p + up * 0.2 + spot(rng, 0.12, 0.2) + up * rng.randf_range(0.0, 0.12), Vector3.ONE * 0.022, Color("8e1f2a"), Color("d8433f"), rng, 0.05)
  "Stump":
   Arbor.tube(st, Vector3.DOWN * 0.05, up * 0.26, 0.24, 0.18, bark, 9)
   for k in 9:
    var a = Vector3.RIGHT.rotated(up, TAU * k / 9.0) * 0.18 + up * 0.26
    var b = Vector3.RIGHT.rotated(up, TAU * (k + 1) / 9.0) * 0.18 + up * 0.26
    for q in [[up * 0.27, "8f6b3f"], [b, "d9b47c"], [a, "d9b47c"]]:
     st.set_normal(up)
     st.set_color(Color(q[1]).srgb_to_linear())
     st.add_vertex(q[0])
   for k in 5:
    var d = Vector3.RIGHT.rotated(up, TAU * k / 5.0 + 0.3)
    Arbor.tube(st, d * 0.15 + up * 0.07, d * 0.5 - up * 0.04, 0.06, 0.02, bark, 5)
   lump(st, Vector3(0.12, 0.17, 0.15), Vector3(0.11, 0.1, 0.07), moss.darkened(0.3), moss, rng, 0.2)
   blades(st, Vector3(-0.3, 0.0, 0.2), 8, 0.3, 0.6, Color("39521f"), Color("7f9a3f"), rng, 0.026)
  "Burrow":
   # Fresh earth thrown out of a hole, with grass left standing behind it.
   lump(st, Vector3(0.0, 0.0, 0.1), Vector3(0.42, 0.13, 0.36), Color("6b4d31"), Color("9b7549"), rng, 0.14)
   lump(st, Vector3(0.0, 0.085, 0.25), Vector3(0.12, 0.07, 0.1), Color("20150d"), Color("2c1d12"), rng, 0.05)
   blades(st, Vector3(-0.05, 0.05, -0.2), 13, 0.3, 0.6, Color("5a6428"), Color("a8a552"), rng, 0.024)
   for k in 6: lump(st, spot(rng, 0.4, 0.75), Vector3.ONE * rng.randf_range(0.02, 0.05), Color("6b4d31"), Color("9b7549"), rng)
  "Bigleaf":
   for k in 3:
    var p = [Vector3.ZERO, Vector3(0.48, 0, 0.22), Vector3(-0.3, 0, 0.46)][k]
    for j in 9:
     var d = Vector3.RIGHT.rotated(up, TAU * j / 9.0 + k)
     leaf(st, p, (d + up * rng.randf_range(0.7, 1.7)).normalized(), rng.randf_range(0.42, 0.72) * (1.0 - 0.2 * k), 0.1, Color("1c4a22"), Color("62a03c"), 0.6)
    if k < 2: for j in 4: lump(st, p + up * (0.36 + 0.07 * j) + spot(rng, 0.0, 0.03), Vector3(0.05, 0.06, 0.05), Color("b3231f"), Color("f0662e"), rng, 0.1)
  "Termites":
   for k in 7:
    var p = spot(rng, 0.0, 0.28)
    var h = rng.randf_range(0.35, 0.95) * (1.2 - p.length() * 2.2)
    Arbor.tube(st, p - up * 0.05, p * 0.8 + up * h * 0.6, 0.17, 0.11, Color("a4623a"), 7)
    Arbor.tube(st, p * 0.8 + up * h * 0.6, p * 0.6 + up * h, 0.11, 0.025, Color("bd7a4b"), 7)
   lump(st, Vector3.ZERO, Vector3(0.5, 0.12, 0.46), Color("8b5231"), Color("b5774a"), rng, 0.14)
   blades(st, Vector3(0.45, 0.0, 0.1), 10, 0.34, 0.6, Color("8a7a36"), Color("d1b964"), rng, 0.022)
  "Tussock":
   for k in 5: blades(st, spot(rng, 0.0, 0.7), 11, rng.randf_range(0.2, 0.42), 0.7, Color("6d7031"), Color("bdb368"), rng, 0.022)
  "Pebbles":
   for k in 19:
    var p = spot(rng, 0.0, 0.85)
    var s = rng.randf_range(0.025, 0.1) * (1.15 - p.length() * 0.6)
    lump(st, p, Vector3(s * 1.3, s * 0.75, s), Color("6f675b").lerp(Color("8f6a4c"), rng.randf()), Color("b3a78f").lerp(Color("c9a27a"), rng.randf()), rng, 0.15)
  "Bones":
   var bone = Color("e6dcc3")
   Arbor.tube(st, Vector3(-0.55, 0.1, 0.0), Vector3(0.35, 0.16, 0.05), 0.03, 0.035, bone, 5)
   for k in 6:
    for side in [-1.0, 1.0]:
     var x = -0.35 + 0.12 * k
     Arbor.tube(st, Vector3(x, 0.13, 0.0), Vector3(x + 0.03, 0.27, side * 0.17), 0.013, 0.015, bone, 4)
     if (k + int(side)) % 4: Arbor.tube(st, Vector3(x + 0.03, 0.27, side * 0.17), Vector3(x + 0.05, 0.02, side * 0.27), 0.015, 0.008, bone, 4)
   lump(st, Vector3(0.52, 0.09, 0.08), Vector3(0.13, 0.08, 0.075), bone.darkened(0.3), bone, rng, 0.08)
   for side in [-1.0, 1.0]:
    Arbor.tube(st, Vector3(0.45, 0.14, 0.08 + side * 0.05), Vector3(0.4, 0.23, 0.08 + side * 0.24), 0.022, 0.016, Color("8a7a63"), 5)
    Arbor.tube(st, Vector3(0.4, 0.23, 0.08 + side * 0.24), Vector3(0.49, 0.36, 0.08 + side * 0.29), 0.016, 0.004, Color("8a7a63"), 5)
   blades(st, Vector3(-0.1, 0.0, 0.3), 7, 0.24, 0.6, Color("8a7a36"), Color("cdb566"), rng, 0.02)
  "Tumble":
   for k in 4:
    var p = [Vector3(0, 0.2, 0), Vector3(0.6, 0.13, 0.2), Vector3(-0.35, 0.1, 0.5), Vector3(0.2, 0.09, -0.55)][k]
    for j in 16:
     var a = Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
     var b = (a + Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))).normalized()
     Arbor.tube(st, p + a * p.y, p + b * p.y, 0.008, 0.006, Color("a8854f").lerp(Color("c9ab74"), rng.randf()), 3)
  "Agave":
   for k in 3:
    var p = [Vector3.ZERO, Vector3(0.55, 0, 0.15), Vector3(-0.3, 0, 0.5)][k]
    for j in 13:
     var d = Vector3.RIGHT.rotated(up, TAU * j * 0.382)
     leaf(st, p, (d + up * (0.35 + 0.12 * j)).normalized(), 0.32 - 0.05 * k, 0.045, Color("5c7a5e"), Color("a9bd8d"), -0.1)
   Arbor.tube(st, Vector3.ZERO, Vector3(0.03, 1.0, 0.02), 0.022, 0.012, Color("8f9a5c"), 5)
   for j in 7: lump(st, Vector3(0.03, 0.62 + 0.06 * j, 0.02) + spot(rng, 0.05, 0.11), Vector3(0.05, 0.02, 0.05), Color("b88a2c"), Color("f0d25a"), rng, 0.1)
   lump(st, Vector3(-0.5, 0.07, -0.3), Vector3(0.12, 0.13, 0.12), Color("3f5f38"), Color("86a560"), rng, 0.05)
   lump(st, Vector3(-0.5, 0.2, -0.3), Vector3(0.04, 0.02, 0.04), Color("c43a5c"), Color("f5779a"), rng, 0.1)
  "Cotton":
   blades(st, Vector3.ZERO, 14, 0.24, 0.8, Color("5e6a2c"), Color("a3a052"), rng, 0.018)
   for k in 17:
    var p = spot(rng, 0.05, 0.75)
    var h = rng.randf_range(0.2, 0.34)
    Arbor.tube(st, p, p + up * h, 0.006, 0.005, Color("8a8a48"), 3)
    lump(st, p + up * h, Vector3(0.032, 0.045, 0.032), Color("d9d6cc"), Color("ffffff"), rng, 0.2)
  "Cairn":
   # Frost-split slabs crusted with orange and grey-green lichen; a shed antler among them.
   for k in 7:
    var p = spot(rng, 0.0, 0.65)
    var s = rng.randf_range(0.12, 0.27)
    lump(st, p + up * 0.03, Vector3(s * 1.3, s * 0.35, s), Color("55565a"), Color("a2a3a0"), rng, 0.2)
    lump(st, p + up * (0.03 + s * 0.27) + spot(rng, 0.0, 0.05), Vector3(s * 0.55, 0.018, s * 0.42), Color("a8622a"), [Color("e0973d"), Color("c2cda0"), Color("d5c35c")][k % 3], rng, 0.3)
   var horn = Color("cbb694")
   for q in [[0.3, 0.05, 0.4, 0.5, 0.17, 0.52], [0.5, 0.17, 0.52, 0.72, 0.14, 0.42], [0.72, 0.14, 0.42, 0.88, 0.27, 0.28], [0.5, 0.17, 0.52, 0.55, 0.33, 0.62], [0.72, 0.14, 0.42, 0.8, 0.31, 0.52]]: Arbor.tube(st, Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), 0.02, 0.012, horn, 5)
  "Lilies":
   for k in 17:
    var p = spot(rng, 0.05, 0.85) + up * 0.05
    var s = rng.randf_range(0.06, 0.13)
    var turn = TAU * rng.randf()
    var tint = Color("3d6b2c").lerp(Color("83a848"), rng.randf())
    for j in 8:
     for q in [p, p + Vector3.RIGHT.rotated(up, turn + 0.74 * (j + 1)) * s, p + Vector3.RIGHT.rotated(up, turn + 0.74 * j) * s]:
      st.set_normal(up)
      st.set_color(tint.srgb_to_linear())
      st.add_vertex(q)
    if k % 4 == 0:
     for j in 8: leaf(st, p + up * 0.01, (Vector3.RIGHT.rotated(up, TAU * j / 8.0) + up * 0.9).normalized(), 0.075, 0.02, Color("e889b4"), Color("fff0f5"), 0.0)
     lump(st, p + up * 0.025, Vector3.ONE * 0.016, Color("e0a52e"), Color("ffd75c"), rng, 0.1)
  "Cattails":
   for k in 4: blades(st, spot(rng, 0.0, 0.55), 9, rng.randf_range(0.5, 0.75), 0.25, Color("3d5a24"), Color("94a552"), rng, 0.016)
   for k in 11:
    var p = spot(rng, 0.0, 0.6)
    var h = rng.randf_range(0.5, 0.8)
    var lean = spot(rng, 0.0, 0.06)
    Arbor.tube(st, p, p + up * h + lean, 0.009, 0.007, Color("7f8a45"), 4)
    Arbor.tube(st, p + up * h * 0.78 + lean * 0.78, p + up * h * 0.95 + lean * 0.95, 0.024, 0.022, Color("6a3f22"), 6)
  "Driftwood":
   var grey = Color("b5a893")
   Arbor.tube(st, Vector3(-0.75, 0.05, 0.1), Vector3(0.25, 0.09, -0.08), 0.045, 0.06, grey, 7)
   Arbor.tube(st, Vector3(0.25, 0.09, -0.08), Vector3(0.7, 0.24, 0.12), 0.06, 0.015, grey, 6)
   Arbor.tube(st, Vector3(0.2, 0.09, -0.08), Vector3(0.45, 0.2, -0.4), 0.04, 0.01, grey, 5)
   Arbor.tube(st, Vector3(-0.3, 0.03, 0.5), Vector3(0.3, 0.05, 0.42), 0.025, 0.018, grey.darkened(0.1), 5)
   for k in 9: lump(st, spot(rng, 0.25, 0.85) + up * 0.01, Vector3(0.036, 0.02, 0.028), Color("d3a58e"), [Color("fff3e6"), Color("f0c9b0"), Color("e9dcc6")][k % 3], rng, 0.1)
   for j in 5: leaf(st, Vector3(-0.4, 0.03, -0.42), Vector3.RIGHT.rotated(up, TAU * j / 5.0), 0.12, 0.028, Color("e0762f"), Color("f0a050"), 0.05)
   for k in 6: leaf(st, spot(rng, 0.2, 0.7) + up * 0.012, spot(rng, 1.0, 1.0), 0.2, 0.018, Color("3d4a1e"), Color("6c7030"), 0.0)
  "Drift":
   for k in 5:
    var p = Vector3(-0.6 + 0.3 * k, 0.0, 0.35 * sin(k * 2.1))
    lump(st, p, Vector3(0.36, 0.07 + 0.03 * (k % 3), 0.12), Color("a9c4dc"), Color("fbfdff"), rng, 0.07)
   for k in 6:
    var p = spot(rng, 0.2, 0.75)
    var h = rng.randf_range(0.1, 0.27)
    Arbor.tube(st, p - up * 0.03, p + up * h + spot(rng, 0.0, 0.08), 0.06, 0.008, Color("9cc9e6"), 4)
 return st.commit()

## Turn every face so that its front looks the way its normals point; the shader lights both sides.
static func outward(mesh):
 var data = mesh.surface_get_arrays(0)
 var v = data[Mesh.ARRAY_VERTEX]
 var n = data[Mesh.ARRAY_NORMAL]
 var c = data[Mesh.ARRAY_COLOR]
 for i in range(0, v.size(), 3):
  if (v[i + 2] - v[i]).cross(v[i + 1] - v[i]).dot(n[i] + n[i + 1] + n[i + 2]) >= 0.0: continue
  for list in [v, n, c]:
   var keep = list[i + 1]
   list[i + 1] = list[i + 2]
   list[i + 2] = keep
 data[Mesh.ARRAY_VERTEX] = v
 data[Mesh.ARRAY_NORMAL] = n
 data[Mesh.ARRAY_COLOR] = c
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
 return out

static func add_scenes(meshes):
 for k in KINDS: meshes[k] = outward(scene(k))

## Small scenes for one tile. They gather at the feet of trees and rocks that already stand there,
## the way shade, shelter and seed collect such things; a few keep to themselves.
static func strew(g, id, rng, hosts):
 var w = g.w
 var t = w.tiles[id]
 var out = []
 if t.water or t.kind == "Volcano" or t.bio == "Sea ice": return out
 var list = COUNTRY.get("Redwoods" if t.get("natural_id", -1) == 6 else t.bio, [])
 if list.is_empty(): return out
 var seaside = t.adj.any(func(i): return w.tiles[i].water and w.tiles[i].kind != "Lake")
 var scale = g.cell_scale()
 var count = 5 if t.kind == "Mountains" else (9 if t.bio in ["Desert", "Ice"] else 15)
 for n in count:
  var v
  if hosts.size() and n % 3:
   var host = hosts[rng.randi() % hosts.size()][1].origin.normalized()
   var side = host.cross(Vector3.UP).normalized().rotated(host, TAU * rng.randf())
   v = (host + side * w.spacing * rng.randf_range(0.035, 0.075)).normalized()
  else:
   var k = rng.randi() % t.corners.size()
   var a = rng.randf()
   var b = rng.randf() * (1.0 - a)
   v = (t.p + (t.corners[k] - t.p) * a + (t.corners[k - 1] - t.p) * b).normalized()
  var s = w.landscape(v, id)
  var h = s[0]
  var kind = list[int(pow(rng.randf(), 1.25) * list.size())]
  var wet = s[2] > 0.3
  if h < 0.004: continue
  if seaside and h < 0.03 and t.bio not in ["Ice", "Tundra"]: kind = "Driftwood"
  elif wet:
   if t.bio not in ["Swamp", "Marsh", "Bog", "Wetland"]: continue
   kind = "Lilies"
  elif s[2] > 0.025 and t.bio not in ["Ice", "Desert", "Tundra"]: kind = "Cattails" if n % 2 else "Pebbles"
  elif h > 0.3: kind = "Cairn" if t.bio not in ["Desert", "Savannah"] else "Pebbles"
  var size = rng.randf_range(0.05, 0.078) * scale * {"Termites": 1.15, "Lilies": 0.9, "Bones": 0.72, "Toadstools": 0.7, "Burrow": 0.75, "Stump": 0.85}.get(kind, 1.0)
  var up = v
  if kind not in ["Lilies", "Cattails", "Termites", "Bigleaf"]: up = lean(w, v, id, h)
  var basis = Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * size)
  out.append([kind, Transform3D(basis, v * (g.R + h - 0.0015)), v.distance_to(t.p) / w.spacing, g.site_data(id, s)])
 return out

## Which way the ground faces here.
static func lean(w, v, id, h):
 var a = v.cross(Vector3.UP).normalized()
 var b = v.cross(a)
 var e = 0.003
 var ha = w.landscape((v + a * e).normalized(), id)[0] - h
 var hb = w.landscape((v + b * e).normalized(), id)[0] - h
 return (v - (a * ha + b * hb).limit_length(0.03) / (e * 10.0) * 0.8).normalized()
