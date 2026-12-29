extends RefCounted
const Leafage = preload("res://src/leafage.gd")

static func face(st, a, b, c, tint, soft = false):
 var normal = (b - a).cross(c - a).normalized()
 if normal.y < 0.0: normal = -normal
 st.set_color(tint.srgb_to_linear())
 for p in [a, b, c]:

  var n = normal
  if soft: n = (normal * 0.35 + (Vector3(p.x, 0.0, p.z).normalized() * 0.8 + Vector3.UP * 0.55)).normalized()
  st.set_normal(n)
  st.add_vertex(p)

## Boughs in whorls round a straight stem, long and drooping below, short and lifted at the crown. `far` is the plainer tree.
static func conifer(seed_value, height, radius, dark, light, far = 0):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = Leafage.open()
 for i in [6, 4][far]:
  var a = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / [6.0, 4.0][far]) * 0.036 - Vector3.UP * 0.12
  face(st, a, a.rotated(Vector3.UP, TAU / [6.0, 4.0][far]), Vector3.UP * height * 0.98, Color("634337") * rng.randf_range(0.75, 1.08))
 # The dusk within, so that nobody looks through the tree.
 for i in 7:
  var a = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 7.0) * radius * 0.5 + Vector3.UP * height * 0.24
  face(st, a, a.rotated(Vector3.UP, TAU / 7.0), Vector3.UP * height * 0.9, dark.darkened(0.25), true)
 var rows = [11, 7][far]
 for row in rows:
  var f = row / float(rows)
  var count = maxi(3, int(([8, 6][far] - f * [4.5, 3.0][far])))
  var r = radius * (pow(1.0 - f, 0.78) * 1.12 + 0.05)
  var stem = Vector3.UP * height * (0.2 + 0.74 * f)
  for j in count:
   var dir = Vector3.RIGHT.rotated(Vector3.UP, TAU * (j + rng.randf_range(-0.16, 0.16)) / count + row * 2.4)
   var out_ = r * rng.randf_range(0.82, 1.12)
   var sag = lerpf(0.42, -0.35, f) * out_
   var tint = dark.lerp(light, clampf(0.12 + 0.55 * f + rng.randf_range(-0.14, 0.34), 0.0, 1.0))
   var root = stem + Vector3.UP * r * 0.12
   var path = [root, root + dir * out_ * 0.55 - Vector3.UP * sag * 0.35, root + dir * out_ - Vector3.UP * sag] if far == 0 else [root, root + dir * out_ - Vector3.UP * sag]
   Leafage.frond(st, path, out_ * [0.58, 0.76][far] + 0.012, 0.42, Leafage.BOUGH, tint.darkened(0.3), tint.lightened(0.08))
 for k in 2: Leafage.card(st, Vector3.UP * height * 0.95, Vector3.RIGHT.rotated(Vector3.UP, k * PI * 0.5) * radius * 0.2, Vector3.UP * height * 0.075, Leafage.BOUGH, Vector3.UP, light.darkened(0.2), light)
 return st.commit()

## Leaves at the foot and spikes of bloom above them.
static func flowers(seed_value, tint):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = Leafage.open()
 for j in 7: Leafage.tuft(st, Vector3.RIGHT.rotated(Vector3.UP, j * 2.4) * 0.3 * sqrt(j) - Vector3.UP * 0.07, 0.17, 0.3, 1, Leafage.GRASS, Color("4f6f2c"), Color("96a849"), rng)
 for j in 17:
  var out_ = Vector3.RIGHT.rotated(Vector3.UP, TAU * rng.randf())
  var side = out_.cross(Vector3.UP)
  var base = out_ * rng.randf_range(0.05, 0.9) - Vector3.UP * 0.08
  var top = base + Vector3.UP * rng.randf_range(0.3, 0.56) + out_ * 0.07
  face(st, base - side * 0.013, base + side * 0.013, top, Color("719246"))
  var hue = tint.lerp(Color("fff3ce"), rng.randf_range(0.0, 0.36))
  # Whorls of petals up the spike, smaller toward the tip.
  for k in 3:
   var at = top + Vector3.UP * 0.05 * k
   var wide = 0.052 * (1.0 - 0.27 * k)
   for a in 3:
    var d = out_.rotated(Vector3.UP, TAU * a / 3.0 + k)
    face(st, at, at + d * wide + d.cross(Vector3.UP) * wide * 0.55 + Vector3.UP * 0.02, at + d * wide - d.cross(Vector3.UP) * wide * 0.55 + Vector3.UP * 0.02, hue.darkened(0.08 * a))
 return st.commit()

## What covers the ground, each kind in its own habit: grass in tufts, ferns in crowns of fronds, heath in low cushions.
static func ground(kind, seed_value):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = Leafage.open()
 var low = Vector3.UP * 0.07
 if kind == "Fern":
  for j in 3:
   var at = Vector3.RIGHT.rotated(Vector3.UP, j * 2.1) * 0.2 - low
   for k in 6:
    var dir = Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + 0.4 * rng.randf()) / 6.0 + j)
    var l = rng.randf_range(0.24, 0.34)
    Leafage.frond(st, [at, at + dir * l * 0.5 + Vector3.UP * l * 0.85, at + dir * l * 1.15 + Vector3.UP * l * 0.6], 0.085, 0.25, Leafage.FROND, Color("3a5a26"), Color("88a64a").lerp(Color("5f8436"), rng.randf()))
 elif kind == "Heath":
  for j in 11:
   var at = Vector3.RIGHT.rotated(Vector3.UP, j * 2.4) * 0.13 * sqrt(j)
   var hue = [Color("6d6a34"), Color("7f6a42"), Color("8c5878")][j % 3]
   for k in 2: Leafage.card(st, at + Vector3.UP * 0.06, Vector3.RIGHT.rotated(Vector3.UP, j + k * PI * 0.5) * 0.13, Vector3.UP * 0.12, Leafage.FINE, (Vector3.UP + at).normalized(), Color("3f4a22"), hue.lerp(Color("5f7434"), 0.3 * rng.randf()))
 else:
  var tone = {"Sedge": ["5a6f30", "a8a850", 0.4, 9], "Straw": ["8a7a3e", "d8bd6c", 0.42, 9], "Rush": ["4f7034", "9ab054", 0.52, 9], "Meadow": ["557430", "a6b554", 0.36, 10]}[kind]
  for j in tone[3]:
   var at = Vector3.RIGHT.rotated(Vector3.UP, j * 2.4) * 0.125 * sqrt(j) - low
   Leafage.tuft(st, at, 0.15, tone[2] * rng.randf_range(0.7, 1.1), 2 if j % 3 else 1, Leafage.GRASS, Color(tone[0]), Color(tone[1]), rng, 0.4)
  if kind == "Meadow":
   for j in 14:
    var at = Vector3.RIGHT.rotated(Vector3.UP, j * 2.4 + 0.7) * 0.11 * sqrt(j) + Vector3.UP * rng.randf_range(0.2, 0.32)
    var hue = [Color("f4e9c8"), Color("f0c648"), Color("d886a8"), Color("f4e9c8")][j % 4]
    for a in 4:
     var d = Vector3.RIGHT.rotated(Vector3.UP, TAU * a / 4.0 + j)
     face(st, at, at + (d + d.cross(Vector3.UP) * 0.5) * 0.034 + Vector3.UP * 0.008, at + (d - d.cross(Vector3.UP) * 0.5) * 0.034 + Vector3.UP * 0.008, hue)
 return st.commit()

static func add_species(meshes):
 meshes.Fir = conifer(37, 1.72, 0.30, Color("0d2a22"), Color("3f6038"))
 meshes["Fir~1"] = conifer(37, 1.72, 0.30, Color("0d2a22"), Color("3f6038"), 1)
 meshes.Sprig = conifer(64, 1.42, 0.33, Color("10291f"), Color("4c6a44"))
 meshes["Sprig~1"] = conifer(64, 1.42, 0.33, Color("10291f"), Color("4c6a44"), 1)
 meshes.Cedar = conifer(88, 1.23, 0.36, Color("253b24"), Color("798f48"))
 meshes["Cedar~1"] = conifer(88, 1.23, 0.36, Color("253b24"), Color("798f48"), 1)
 meshes.Fireweed = Leafage.lowly(flowers(14, Color("e44887")))
 meshes.Lupine = Leafage.lowly(flowers(27, Color("9266cd")))
 meshes.Yarrow = Leafage.lowly(flowers(53, Color("ffbb34")))
 for k in ["Fern", "Heath", "Sedge", "Straw", "Rush", "Meadow"]: meshes[k] = Leafage.lowly(ground(k, hash(k) % 1000))
