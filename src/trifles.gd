extends RefCounted
## Little things that lie about in wild country: a mossy log with mushrooms, a termite mound, driftwood
## and shells, lilies on a pond. Each is one small scene about a unit across, sunk into the ground.
const Arbor = preload("res://src/arbor.gd")
const Leafage = preload("res://src/leafage.gd")
const Stones = preload("res://src/stones.gd")
## Scenes found in each kind of country, most common first.
const COUNTRY = {
 "Forest": ["Deadfall", "Mossrock", "Toadstools", "Brush", "Stump", "Burrow"],
 "Redwoods": ["Deadfall", "Toadstools", "Mossrock", "Brush", "Deadfall"],
 "Taiga": ["Deadfall", "Mossrock", "Toadstools", "Stump", "Cairn"],
 "Jungle": ["Bigleaf", "Bigleaf", "Deadfall", "Mossrock", "Toadstools"],
 "Savannah": ["Tussock", "Pebbles", "Tussock", "Burrow", "Tussock", "Pebbles"],
 "Grassland": ["Tussock", "Pebbles", "Burrow", "Mossrock", "Tussock", "Brush"],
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
 # Fair round forms, uneven in slow swells and not from corner to corner.
 var b = Stones.ball(1 if size.x + size.z > 0.1 else 0)
 var ph = Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU
 var pts = b[0].map(func(d): return at + d * size * (1.0 + rough * (sin(d.x * 3.3 + ph.x + d.y * 2.0) * 0.7 + sin(d.z * 4.1 + ph.y + d.x * 2.3) * 0.6)))
 Stones.skin(st, pts, b[1], func(p, n): return low.lerp(high, smoothstep(-0.2, 0.85, n.y) * (0.88 + 0.12 * sin(p.x * 37.0 + p.z * 29.0 + ph.z))), 0.92, at.y - size.y * 0.5)

static func rock(st, at, size, low, high, rng, moss = null): Stones.boulder(st, at, size, [low, high] if moss == null else [low, high, moss], rng, 2 if size.x > 0.3 else (1 if size.x > 0.075 else 0), 7, 0.4)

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
 Leafage.tuft(st, at, height * (0.3 + 0.35 * spread), height * 1.1, clampi(count / 3, 2, 5), Leafage.GRASS, low, high, rng, spread * 0.6)

static func spot(rng, near, far): return Vector3.RIGHT.rotated(Vector3.UP, TAU * rng.randf()) * rng.randf_range(near, far)

static func scene(kind):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(kind)
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_uv2(Vector2.ZERO)
 var bark = Color("5d4a38")
 var moss = Color("6d8a34")
 var up = Vector3.UP
 match kind:
  "Deadfall":
   # A fallen trunk, broken off short, with moss along its back and brackets of fungus.
   var low = Color("4a3a2c")
   var high = Color("8d765c")
   Stones.limb(st, [Vector3(-0.82, 0.07, -0.12), Vector3(-0.45, 0.09, -0.04), Vector3(0.05, 0.095, 0.05), Vector3(0.5, 0.075, 0.16), Vector3(0.95, 0.05, 0.3)], [0.135, 0.128, 0.115, 0.095, 0.05], low, high, 11, 0.07, 5)
   # The broken end: pale wood in splinters round a hollow.
   var heart = Vector3(-0.82, 0.07, -0.12)
   for k in 9:
    var o = Vector3(0, sin(TAU * k / 9.0), cos(TAU * k / 9.0)) * rng.randf_range(0.06, 0.11)
    Stones.limb(st, [heart + o + Vector3(0.05, 0, 0), heart + o * 1.05 - Vector3(rng.randf_range(0.05, 0.17), 0, 0)], [0.026, 0.004], Color("9a7850"), Color("d3b283"), 4, 0.0)
   lump(st, heart - Vector3(0.004, 0, 0), Vector3(0.012, 0.075, 0.075), Color("2a1e14"), Color("3a2a1c"), rng, 0.1)
   for q in [[Vector3(0.35, 0.13, 0.1), Vector3(0.47, 0.32, -0.08), Vector3(0.6, 0.46, -0.3), 0.036], [Vector3(-0.2, 0.13, 0.02), Vector3(-0.17, 0.26, 0.17), Vector3(-0.05, 0.36, 0.32), 0.03], [Vector3(0.1, 0.12, 0.05), Vector3(0.16, 0.24, -0.06), Vector3(0.14, 0.31, -0.1), 0.026]]: Stones.limb(st, [q[0], q[1], q[2]], [q[3], q[3] * 0.65, q[3] * 0.2], low, high, 6, 0.0)
   for k in 7: lump(st, Vector3(-0.68 + 0.2 * k, 0.185 - 0.008 * k, -0.08 + 0.045 * k), Vector3(0.14, 0.032, 0.085 - 0.006 * k), Color("414f25"), Color("78874a"), rng, 0.3)
   for k in 5: lump(st, Vector3(-0.5 + 0.13 * k, 0.08 + 0.025 * (k % 2), 0.075 + 0.035 * k), Vector3(0.05, 0.014, 0.05), Color("a86a38"), Color("ecc890"), rng, 0.08)
   for k in 9: leaf(st, spot(rng, 0.2, 0.8) + up * 0.015, spot(rng, 1.0, 1.0), 0.09, 0.03, Color("7a522e"), Color("a87c44"), 0.0)
   blades(st, Vector3(0.2, 0.0, -0.25), 9, 0.3, 0.6, Color("3f5228"), Color("7f9148"), rng)
   blades(st, Vector3(-0.45, 0.0, 0.28), 7, 0.22, 0.6, Color("3f5228"), Color("7f9148"), rng)
  "Mossrock":
   for k in 6:
    var p = spot(rng, 0.0, 0.62)
    var s = rng.randf_range(0.14, 0.34) * (1.25 - p.length())
    rock(st, p + up * s * 0.22, Vector3(s * 1.2, s * 0.85, s), Color("5b5a55"), Color("a09c90"), rng, Color("67753e"))
   blades(st, Vector3(0.45, 0.0, 0.2), 9, 0.26, 0.7, Color("445a2a"), Color("8b9c52"), rng, 0.025)
   blades(st, Vector3(-0.4, 0.0, -0.3), 7, 0.22, 0.7, Color("445a2a"), Color("8b9c52"), rng, 0.025)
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
    var s = rng.randf_range(0.14, 0.24)
    lump(st, p + up * s * 0.7, Vector3(s, s * 0.8, s) * 0.62, Color("26331c"), Color("3f5228"), rng, 0.2)
    for j in 9:
     var o = Vector3.RIGHT.rotated(up, j * 2.4) * sqrt(1.0 - pow(1.0 - j / 6.0, 2.0)) if j < 9 else up
     o = (o + up * (1.0 - j / 6.0)).normalized()
     Leafage.card(st, p + up * s * 0.75 + o * s * 0.85, o.cross(Vector3(0.3, 1, 0.1)).normalized() * s * 0.6, (up - o * o.y + o * 0.2).normalized() * s * 0.6, Leafage.FINE if k % 3 else Leafage.BROAD, (o + up * 0.6).normalized(), Color("3d5228"), Color("8a9c52").lerp(Color("6d8444"), rng.randf()))
    if k % 2: for j in 6: lump(st, p + up * s * 0.9 + spot(rng, s * 0.6, s) + up * rng.randf_range(-0.03, 0.08), Vector3.ONE * 0.016, Color("7e2230"), Color("c84a48"), rng, 0.05)
  "Stump":
   var low = Color("4a3a2c")
   var high = Color("8d765c")
   var ring = [Vector3.DOWN * 0.06, up * 0.03, up * 0.13, up * 0.25, up * 0.262]
   Stones.limb(st, ring, [0.31, 0.235, 0.2, 0.19, 0.183], low, high, 16, 0.07, 7)
   # The cut face, ring by ring.
   for j in 5:
    for k in 16:
     var a0 = TAU * k / 16.0
     var a1 = TAU * (k + 1) / 16.0
     var r0 = 0.036 * j
     var r1 = 0.036 * (j + 1)
     for q in [[a0, r0], [a1, r1], [a0, r1], [a0, r0], [a1, r0], [a1, r1]]:
      st.set_normal(up)
      st.set_color((Color("c9a26a") if j % 2 else Color("e0c08c")).darkened(0.25 if j == 4 else 0.0).srgb_to_linear())
      st.add_vertex(Vector3(cos(q[0]), 0, sin(q[0])) * q[1] + up * 0.264)
   for k in 6:
    var d = Vector3.RIGHT.rotated(up, TAU * k / 6.0 + 0.3 * sin(k * 3.0))
    Stones.limb(st, [d * 0.14 + up * 0.1, d * 0.3 + up * 0.03, d * 0.52 - up * 0.04], [0.07, 0.048, 0.012], low, high, 6, 0.0)
   lump(st, Vector3(0.14, 0.13, 0.16), Vector3(0.09, 0.1, 0.05), Color("414f25"), Color("78874a"), rng, 0.25)
   blades(st, Vector3(-0.3, 0.0, 0.2), 8, 0.3, 0.6, Color("3f5228"), Color("7f9148"), rng, 0.026)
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
    rock(st, p, Vector3(s * 1.3, s * 0.75, s), Color("6f675b").lerp(Color("8f6a4c"), rng.randf()), Color("b3a78f").lerp(Color("c9a27a"), rng.randf()), rng)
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
    rock(st, p + up * 0.03, Vector3(s * 1.3, s * 0.42, s), Color("55565a"), Color("a2a3a0"), rng)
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
   var low = grey.darkened(0.35)
   Stones.limb(st, [Vector3(-0.8, 0.03, 0.14), Vector3(-0.4, 0.07, 0.02), Vector3(0.0, 0.07, 0.0), Vector3(0.28, 0.1, -0.09), Vector3(0.5, 0.18, 0.0), Vector3(0.74, 0.27, 0.13)], [0.025, 0.05, 0.058, 0.062, 0.035, 0.008], low, grey.lightened(0.15), 9, 0.1, 3)
   Stones.limb(st, [Vector3(0.22, 0.1, -0.09), Vector3(0.36, 0.15, -0.24), Vector3(0.45, 0.25, -0.42)], [0.04, 0.026, 0.006], low, grey.lightened(0.1), 6, 0.0)
   Stones.limb(st, [Vector3(-0.35, 0.025, 0.52), Vector3(0.0, 0.05, 0.45), Vector3(0.34, 0.05, 0.43)], [0.012, 0.027, 0.014], low, grey, 6, 0.0)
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
 var uv = data[Mesh.ARRAY_TEX_UV2]
 for i in range(0, v.size(), 3):
  # Leaves cut from the picture are seen from both sides as they are.
  if uv and uv[i].x > 0.001: continue
  if (v[i + 2] - v[i]).cross(v[i + 1] - v[i]).dot(n[i] + n[i + 1] + n[i + 2]) >= 0.0: continue
  for list in [v, n, c]:
   var keep = list[i + 1]
   list[i + 1] = list[i + 2]
   list[i + 2] = keep
 # An alpha of a half tells the shader that this lies low, out of the dusk that gathers at the foot of a tree.
 for i in c.size(): c[i].a = 0.5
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
 if preload("res://src/habitat.gd").barren(w, t): list = ["Pebbles", "Bones"]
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
  if g.scape and g.scape.grading.maps.has(id) and g.scape.cleared(id, v, 0): continue
  var h = s[0]
  var kind = list[int(pow(rng.randf(), 1.25) * list.size())]
  # Fallen logs and rings of toadstools are half as many as the list alone would bring.
  if kind in ["Deadfall", "Toadstools"] and absi(hash([id, n, "thin"])) % 2:
   if t.bio in ["Jungle", "Swamp", "Bog"]: continue
   kind = ["Mossrock", "Brush", "Pebbles"][n % 3] if t.bio != "Taiga" else "Cairn"
  var wet = s[2] > 0.3
  if h < 0.004 * w.lay: continue
  if seaside and h < 0.03 * w.lay and t.bio not in ["Ice", "Tundra"]: kind = "Driftwood"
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
