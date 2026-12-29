extends RefCounted
const Leafage = preload("res://src/leafage.gd")





static var _ico = []

static func ico():
 if _ico.size(): return _ico
 var t = (1.0 + sqrt(5.0)) / 2.0
 var v = [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
 for i in v.size(): v[i] = v[i].normalized()
 var f = [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
 var mids = {}
 var out = []
 for tri in f:
  var m = []
  for k in 3:
   var a = tri[k]
   var b = tri[(k + 1) % 3]
   var key = Vector2i(mini(a, b), maxi(a, b))
   if not mids.has(key):
    mids[key] = v.size()
    v.append((v[a] + v[b]).normalized())
   m.append(mids[key])
  out.append_array([[tri[0], m[0], m[2]], [tri[1], m[1], m[0]], [tri[2], m[2], m[1]], [m[0], m[1], m[2]]])
 _ico = [v, out, f]
 return _ico

static func tube(st, a, b, ra, rb, col, sides = 6):
 var axis = (b - a).normalized()
 var side = axis.cross(Vector3.FORWARD if absf(axis.z) < 0.9 else Vector3.RIGHT).normalized()
 var up = axis.cross(side)
 for i in sides:
  var a0 = TAU * i / sides
  var a1 = TAU * (i + 1) / sides
  var n0 = side * cos(a0) + up * sin(a0)
  var n1 = side * cos(a1) + up * sin(a1)
  var quad = [[a + n0 * ra, n0, col.darkened(0.25)], [a + n1 * ra, n1, col.darkened(0.25)], [b + n1 * rb, n1, col], [b + n0 * rb, n0, col]]
  for idx in [0, 1, 2, 0, 2, 3]:
   st.set_normal(quad[idx][1])
   st.set_color(quad[idx][2].srgb_to_linear())
   st.add_vertex(quad[idx][0])



static func broadleaf(seed_value, p):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_uv2(Vector2.ZERO)
 var h = p.h
 var cy = p.cy
 var rad = p.r
 var lean = Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * p.get("lean", 0.04)
 var top = Vector3(0, cy, 0) + lean
 var thick = p.get("thick", 0.035)
 var bark = p.bark
 var mid = Vector3(0, cy * 0.55, 0) + lean * 0.5
 var far = p.get("far", 0)
 if far == 0:
  tube(st, Vector3(0, -0.08, 0), mid, thick * 1.35, thick, bark, 6)
  tube(st, mid, top, thick, thick * 0.55, bark.lightened(0.06), 5)
 else: tube(st, Vector3(0, -0.08, 0), top, thick * 1.3, thick * 0.7, bark, 5 - far)
 if p.get("roots", false) and far < 2:

  for i in 7:
   var ang = TAU * i / 7.0 + rng.randf_range(-0.3, 0.3)
   var foot = Vector3(cos(ang), 0, sin(ang)) * rng.randf_range(0.2, 0.3) - Vector3(0, 0.1, 0)
   var knee = Vector3(cos(ang), 0, sin(ang)) * 0.13 + Vector3(0, 0.22, 0)
   var start = Vector3(0, rng.randf_range(0.28, 0.4), 0)
   tube(st, start, knee, thick * 0.42, thick * 0.36, bark, 3)
   tube(st, knee, foot, thick * 0.36, thick * 0.3, bark.darkened(0.1), 3)
 var geo = ico()
 var verts = geo[0]
 var faces = geo[2] if p.get("coarse", false) else geo[1]
 var n = p.clusters if far == 0 else (mini(p.clusters, 6) if far == 1 else mini(p.clusters, 4))
 var centres = []
 for i in n:
  var ang = TAU * i / n + rng.randf_range(-0.35, 0.35)
  var ring = rng.randf_range(0.35, 0.85) if i > 0 else 0.0
  var y = rng.randf_range(-0.35, 0.55) * rad.y
  if p.get("flat", false): y = rng.randf_range(-0.1, 0.2) * rad.y
  var c = top + Vector3(cos(ang) * rad.x * ring, y, sin(ang) * rad.z * ring)
  if p.get("droop", false) and i > 0: c.y -= ring * rad.y * 0.9
  centres.append(c)
  if i > 0 and ring > 0.4:
   var fork = mid.lerp(top, rng.randf_range(0.35, 0.85))
   if far == 0: tube(st, fork, c.lerp(top, 0.25), thick * 0.5, thick * 0.22, bark, 3)
 var dark = p.dark
 var light = p.light
 var droop = p.get("droop", false)
 var flat_ = p.get("flat", false)
 var cell = p.get("leaf", Leafage.BROAD)
 # The shade within: a few dark masses that close the crown, while the leaves outside give it its edge.
 for i in n:
  var c = centres[i]
  var s = Vector3(rad.x, rad.y, rad.z) * rng.randf_range(0.36, 0.5) * (1.18 if i == 0 else 1.0) * [0.8, 0.9, 1.22][far]
  if flat_: s.y *= 0.45
  if droop: s.y *= 1.35
  var jitter = []
  for v in verts: jitter.append(1.0 + rng.randf_range(-0.16, 0.16))
  var tint = dark.lerp(light, rng.randf_range(0.0, 0.25))
  for tri in geo[2]:
   for k in [0, 2, 1]:
    var d = verts[tri[k]]
    var pos = c + d * s * jitter[tri[k]]
    if droop and d.y < 0.0: pos.y += d.y * s.y * 0.6
    var crown_n = (pos - top) * Vector3(1.0, 1.25, 1.0)
    var outward = clampf((pos - top).length() / maxf(rad.x, rad.y), 0.0, 1.0)
    var height = clampf((pos.y - (top.y - rad.y)) / (2.0 * rad.y), 0.0, 1.0)
    var shade = clampf(0.18 + 0.5 * outward * (0.5 + 0.5 * d.y) + 0.45 * height, 0.0, 1.0)
    var col = dark.darkened(0.3).lerp(tint.lerp(light, 0.6), shade * (1.0 if far == 2 else 0.6))
    st.set_normal((crown_n.normalized() * 0.65 + d * 0.35 + Vector3.UP * 0.2).normalized())
    st.set_color(col.srgb_to_linear())
    st.add_vertex(pos)
 if far == 2: return st.commit()
 # Sprays of leaves all over it, each turned its own way.
 var sprays = p.get("sprays", [82, 26][far])
 for k in sprays:
  var c = centres[k % n]
  var y = 1.0 - 1.62 * fmod((k / n + 0.5) * 0.618 + 0.13 * (k % n), 1.0)
  var turn = k * 2.4 + rng.randf()
  var d = Vector3(cos(turn) * sqrt(maxf(0.0, 1.0 - y * y)), y, sin(turn) * sqrt(maxf(0.0, 1.0 - y * y)))
  var s = rad * (0.5 if k % n else 0.58)
  if flat_: s.y *= 0.5
  var at = c + d * s * rng.randf_range(0.72, 1.06)
  var size = maxf(rad.x, rad.y) * rng.randf_range(0.27, 0.4) * [1.0, 1.55][far] * p.get("big", 1.0)
  var height = clampf((at.y - (top.y - rad.y)) / (2.0 * rad.y), 0.0, 1.0)
  var tint = dark.lerp(light, clampf(0.12 + 0.72 * height + rng.randf_range(-0.2, 0.28), 0.0, 1.0))
  var normal = ((at - top).normalized() * 0.65 + d * 0.45 + Vector3.UP * 0.3).normalized()
  if droop:
   # A weeping crown hangs in curtains from its rim.
   var out_ = Vector3(d.x, 0, d.z).normalized()
   Leafage.card(st, c + out_ * Vector3(s.x, 0, s.z) * rng.randf_range(0.8, 1.15) - Vector3.UP * size * rng.randf_range(0.2, 1.1), out_.cross(Vector3.UP) * size * 0.85, (Vector3.UP - out_ * 0.12) * size * 1.35, Leafage.STRAND, (out_ + Vector3.UP * 0.5).normalized(), tint.darkened(0.12), tint)
   continue
  var face = (d + Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.4, 0.9), rng.randf_range(-0.8, 0.8)) * (0.75 if not flat_ else 0.3) + Vector3.UP * (1.2 if flat_ else 0.25)).normalized()
  var side = face.cross(Vector3.UP if absf(face.y) < 0.9 else Vector3.RIGHT).normalized().rotated(face, rng.randf() * TAU)
  Leafage.card(st, at, side * size, side.cross(face) * size, cell, normal, tint.darkened(0.1), tint.lightened(0.04))
 return st.commit()


static func palm(seed_value, far = 0):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_uv2(Vector2.ZERO)
 var bark = Color("8a7356")
 var prev = Vector3(0, -0.08, 0)
 var top = Vector3.ZERO
 for k in 6:
  var f = (k + 1) / 6.0
  var pt = Vector3(0.14 * f * f, 1.18 * f, 0.03 * f)
  # Seen from afar the stem is a few straight lengths.
  if far == 0 or k % (2 if far == 1 else 3) == (1 if far == 1 else 2):
   tube(st, prev, pt, 0.045 - 0.018 * f + 0.01, 0.04 - 0.018 * f, bark.lightened(0.08 * (k % 2)), [5, 4, 3][far])
   prev = pt
  top = pt
 var fronds = [17, 11, 7][far]
 var cuts = [5, 4, 3][far]
 for i in fronds:
  var young = i % 3 == 0
  var ang = TAU * i / fronds + rng.randf_range(-0.2, 0.2)
  var dir = Vector3(cos(ang), 0, sin(ang))
  var length = rng.randf_range(0.6, 0.78)
  var lift = rng.randf_range(0.34, 0.46) if young else rng.randf_range(0.1, 0.24)
  var path = range(cuts).map(func(j):
   var f = j / float(cuts - 1)
   return top + dir * length * f + Vector3.UP * (lift * sin(f * PI * 0.8) - (0.2 if young else 0.42) * f * f))
  Leafage.frond(st, path, [0.135, 0.14, 0.15][far], 0.7, Leafage.PALM, Color("37552a").lerp(Color("567038"), rng.randf()), Color("8a9a50"))
 if far == 0:
  for i in 4:
   var c = top + Vector3(cos(i * 1.7), -0.6, sin(i * 1.7)) * 0.05
   for tri in ico()[2]: for q in [0, 2, 1]:
    var d = ico()[0][tri[q]]
    st.set_normal(d)
    st.set_color(Color("7a5a30").lerp(Color("a58a48"), 0.5 + 0.5 * d.y).srgb_to_linear())
    st.add_vertex(c + d * 0.032)
 return st.commit()


static func bamboo(seed_value, far = 0):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_uv2(Vector2.ZERO)
 for i in [11, 7, 4][far]:
  var ang = rng.randf() * TAU
  var base = Vector3(cos(ang), 0, sin(ang)) * rng.randf_range(0.0, 0.12)
  var lean = Vector3(cos(ang), 0, sin(ang)) * rng.randf_range(0.12, 0.3)
  var height = rng.randf_range(1.0, 1.45)
  var prev = base - Vector3(0, 0.06, 0)
  var parts = [5, 2, 1][far]
  for k in parts:
   var f = (k + 1) / float(parts)
   var pt = base + Vector3(0, height * f, 0) + lean * f * f
   tube(st, prev, pt, 0.016, 0.013, Color("7e8f3e").lerp(Color("a8a058"), rng.randf() * 0.5), 3)
   prev = pt
  for k in [7, 4, 2][far]:
   var f = 0.34 + 0.66 * (k + rng.randf()) / [7.0, 4.0, 2.0][far]
   var a = rng.randf() * TAU
   var out_ = Vector3(cos(a), 0, sin(a))
   var size = rng.randf_range(0.1, 0.15) * [1.0, 1.4, 2.0][far]
   var tint = Color("4a6a28").lerp(Color("9db052"), rng.randf())
   Leafage.card(st, base + Vector3(0, height * f, 0) + lean * f * f + out_ * size * 0.7, out_.cross(Vector3.UP) * size, (out_ * 0.8 + Vector3.UP * 0.55).normalized() * size * 1.15, Leafage.LANCE, (Vector3.UP * 0.8 + out_ * 0.5).normalized(), tint.darkened(0.15), tint)
 return st.commit()

## A curtain of lianas and hanging roots, let down from the origin.
static func liana(seed_value):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for n in 9:
  var at = Vector3((n - 4) * 0.085 + rng.randf_range(-0.03, 0.03), 0.04, rng.randf_range(-0.04, 0.04))
  var steps = rng.randi_range(4, 9)
  var green = Color(0.13, 0.34, 0.08).lerp(Color(0.36, 0.55, 0.15), rng.randf())
  for k in steps:
   var to = at + Vector3(rng.randf_range(-0.025, 0.025), -0.11, rng.randf_range(-0.02, 0.02))
   tube(st, at, to, 0.009, 0.008, Color(0.3, 0.24, 0.14), 3)
   for side in [-1.0, 1.0]:
    var tip = to + Vector3(side * rng.randf_range(0.04, 0.075), -0.03, 0.035)
    var mid = to.lerp(tip, 0.5)
    for flip in [false, true]:
     var q = [to, mid + Vector3(0, 0.03, 0.02), tip, mid - Vector3(0, 0.035, 0)]
     if flip: q.reverse()
     for p in [q[0], q[1], q[2], q[0], q[2], q[3]]:
      st.set_color(green)
      st.set_normal(Vector3(0, 0.5, 0.86))
      st.add_vertex(p)
   at = to
 return st.commit()

static func add_species(meshes):
 var defs = {
  "Aspen": [11, {"leaf": Leafage.FINE, "h": 1.39, "cy": 0.95, "r": Vector3(0.24, 0.34, 0.22), "clusters": 6, "dark": Color("3f5a2a"), "light": Color("a9b65a"), "bark": Color("c9c3b0"), "thick": 0.028}],
  "Birchwood": [23, {"leaf": Leafage.FINE, "h": 1.29, "cy": 0.86, "r": Vector3(0.26, 0.33, 0.25), "clusters": 7, "dark": Color("4c6630"), "light": Color("b6c06a"), "bark": Color("e4e0d6"), "thick": 0.026, "lean": 0.07}],
  "Rowan": [37, {"h": 1.19, "cy": 0.74, "r": Vector3(0.42, 0.34, 0.34), "clusters": 7, "dark": Color("2f4a24"), "light": Color("8a9a4a"), "bark": Color("6a5848"), "thick": 0.04}],
  "Alder": [41, {"h": 1.25, "cy": 0.8, "r": Vector3(0.34, 0.4, 0.32), "clusters": 6, "dark": Color("26401f"), "light": Color("6f8640"), "bark": Color("4e4238"), "thick": 0.038}],
  "Canopy": [53, {"h": 1.3, "cy": 0.9, "r": Vector3(0.42, 0.28, 0.42), "clusters": 9, "dark": Color("173a1c"), "light": Color("5f8a3a"), "bark": Color("6e6450"), "thick": 0.055, "lean": 0.02}],
  "Willow": [67, {"h": 1.19, "cy": 0.82, "r": Vector3(0.44, 0.34, 0.42), "clusters": 8, "dark": Color("3a5226"), "light": Color("9aa55a"), "bark": Color("5a4a3a"), "thick": 0.05, "droop": true}],
  "Thorn": [71, {"leaf": Leafage.FINE, "h": 1.0, "cy": 0.78, "r": Vector3(0.66, 0.16, 0.56), "clusters": 8, "dark": Color("4a5428"), "light": Color("9d9a52"), "bark": Color("4f3f30"), "thick": 0.03, "flat": true, "lean": 0.08}],
  "SavannaGiant": [83, {"leaf": Leafage.FINE, "h": 1.16, "cy": 0.86, "r": Vector3(0.42, 0.17, 0.4), "clusters": 6, "dark": Color("45552b"), "light": Color("8f944c"), "bark": Color("8a7766"), "thick": 0.12, "flat": true}],
 }
 defs["Mangrove"] = [97, {"h": 1.22, "cy": 0.82, "r": Vector3(0.36, 0.24, 0.36), "clusters": 6, "dark": Color("23402a"), "light": Color("6a8a48"), "bark": Color("5c4a3a"), "thick": 0.032, "roots": true}]


 defs["Cherry"] = [109, {"leaf": Leafage.FINE, "h": 1.12, "cy": 0.76, "r": Vector3(0.52, 0.29, 0.5), "clusters": 9, "dark": Color("35522a"), "light": Color("7f9a4c"), "bark": Color("4a3a36"), "thick": 0.044, "lean": 0.04}]
 defs["Teak"] = [101, {"h": 1.4, "cy": 1.06, "r": Vector3(0.38, 0.2, 0.36), "clusters": 5, "dark": Color("3f5a24"), "light": Color("98ad52"), "bark": Color("8a7a66"), "thick": 0.034, "lean": 0.02}]
 defs["Sal"] = [103, {"h": 1.3, "cy": 0.9, "r": Vector3(0.32, 0.3, 0.3), "clusters": 6, "dark": Color("2d4720"), "light": Color("7d9645"), "bark": Color("5e4c3c"), "thick": 0.04}]

 defs["DwarfWillow"] = [107, {"leaf": Leafage.FINE, "sprays": 34, "h": 0.42, "cy": 0.22, "r": Vector3(0.26, 0.13, 0.24), "clusters": 4, "dark": Color("5c6424"), "light": Color("b8b04c"), "bark": Color("5a4634"), "thick": 0.016, "lean": 0.06}]
 defs["DwarfBirch"] = [109, {"leaf": Leafage.FINE, "sprays": 34, "h": 0.4, "cy": 0.2, "r": Vector3(0.22, 0.12, 0.22), "clusters": 4, "dark": Color("4e5a26"), "light": Color("9aa040"), "bark": Color("6a5040"), "thick": 0.014, "lean": 0.08}]
 for k in defs: meshes[k] = broadleaf(defs[k][0], defs[k][1])
 add_far(meshes, defs)
 # Shrubs no higher than a knee stand in full light, not in the shade of a crown.
 for k in meshes.keys(): if k.begins_with("Dwarf"): meshes[k] = Leafage.lowly(meshes[k])
 meshes.Bamboo = bamboo(113)
 meshes.Arch = arch(127)

 meshes.Palm = palm(19)
 meshes.Reeds = reeds(131, 22, 5)
 meshes[far_name("Reeds", 1)] = reeds(131, 9, 2)

## A clump of tall reeds: thin arching blades with a few brown heads standing over them. The blades take
## their light from above, as a bed of reeds does, so that none turns black against the sun.
static func reeds(seed_value, blades, heads):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_uv2(Vector2.ZERO)
 for i in maxi(4, blades / 2):
  var a = i * 2.4
  var foot = Vector3(cos(a), 0, sin(a)) * 0.36 * sqrt((i + 0.5) / maxi(4, blades / 2))
  Leafage.tuft(st, foot - Vector3(0, 0.05, 0), 0.24, rng.randf_range(0.7, 1.1), 1, Leafage.GRASS, Color("5f7a34"), Color("b5c065"), rng, 0.2)
 for i in heads:
  var a = i * 2.4 + 1.1
  var foot = Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.05, 0.3)
  var top = foot * 1.25 + Vector3(0, rng.randf_range(0.95, 1.2), 0)
  tube(st, foot, top, 0.012, 0.009, Color("8a9450"), 3)
  tube(st, top, top + Vector3(0, 0.17, 0), 0.032, 0.026, Color("3d2818"), 4)
 return st.commit()

## The same trees with less to draw, for the middle distance (~1) and for the horizon (~2). They keep
## the outline and colours of the originals, so a wood looks like itself however far away it is.
static func far_name(k, level): return k + "~" + str(level)

static func add_far(meshes, defs):
 for k in defs:
  for level in [1, 2]:
   var p = defs[k][1].duplicate()
   p.far = level
   meshes[far_name(k, level)] = broadleaf(defs[k][0], p)
 for k in ["Fir", "Sprig", "Cedar"]:
  if not meshes.has(k): continue
  if not meshes.has(far_name(k, 1)): meshes[far_name(k, 1)] = conifer(meshes[k], 8, 7)
  meshes[far_name(k, 2)] = conifer(meshes[k], 5, 5)
 for level in [1, 2]:
  meshes[far_name("Palm", level)] = palm(19, level)
  meshes[far_name("Bamboo", level)] = bamboo(113, level)

## A conifer turned from the outline of its detailed model: tiers of drooping boughs around a stem.
static func conifer(model, tiers, sides):
 var low = INF
 var high = -INF
 var pts = PackedVector3Array()
 var cols = PackedColorArray()
 for n in model.get_surface_count():
  var arr = model.surface_get_arrays(n)
  var v = arr[Mesh.ARRAY_VERTEX]
  var c = arr[Mesh.ARRAY_COLOR]
  for m in v.size():
   pts.append(v[m])
   cols.append(c[m] if c else Color("2c4327").srgb_to_linear())
   low = minf(low, v[m].y)
   high = maxf(high, v[m].y)
 var wide = []
 var tint = []
 var seen = []
 for n in tiers:
  wide.append(0.0)
  tint.append(Color(0, 0, 0))
  seen.append(0)
 var stem = Color("4a3a2c").srgb_to_linear()
 for m in pts.size():
  var n = clampi(int((pts[m].y - low) / (high - low) * tiers), 0, tiers - 1)
  wide[n] = maxf(wide[n], Vector2(pts[m].x, pts[m].z).length())
  # Bark counts toward the stem, needles toward the boughs.
  if cols[m].g > cols[m].r:
   tint[n] += cols[m]
   seen[n] += 1
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var step = (high - low) / tiers
 var needles = Color("2c4327").srgb_to_linear()
 for n in tiers:
  if seen[n] == 0: continue
  var col = tint[n] / float(seen[n])
  col.a = 1.0
  needles = col
  var foot = low + step * n
  var tip = Vector3(0, minf(high, foot + step * 1.75), 0)
  for q in sides:
   var a0 = TAU * (q + 0.5 * (n % 2)) / sides
   var a1 = a0 + TAU / sides
   var r0 = wide[n] * (0.92 if q % 2 else 0.78)
   var r1 = wide[n] * (0.78 if q % 2 or q == sides - 1 else 0.92)
   var a = Vector3(cos(a0) * r0, foot, sin(a0) * r0)
   var b = Vector3(cos(a1) * r1, foot, sin(a1) * r1)
   for e in [[a, 0.82], [tip, 1.12], [b, 0.82]]:
    var out = Vector3(e[0].x, 0, e[0].z) if e[0] != tip else (a + b) * Vector3(0.5, 0, 0.5)
    st.set_normal((out.normalized() * 0.7 + Vector3.UP * 0.6).normalized())
    var shade = col * e[1]
    shade.a = 1.0
    st.set_color(shade)
    st.add_vertex(e[0])
 tube(st, Vector3(0, low, 0), Vector3(0, low + step * 2.0, 0), (high - low) * 0.022, (high - low) * 0.016, stem.linear_to_srgb(), 4)
 return st.commit()


static func arch(seed_value):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var steps = 14
 var prev = []
 for k in steps + 1:
  var a = PI * k / steps
  var c = Vector3(cos(a) * 0.42, sin(a) * 0.62, 0.0)
  var thick = 0.12 + 0.06 * (1.0 - sin(a)) + rng.randf_range(-0.01, 0.01)
  var ring = []
  for j in 6:
   var b = TAU * j / 6.0
   var outward = Vector3(cos(a), sin(a), 0.0)
   var off = outward * cos(b) * thick + Vector3(0, 0, 1) * sin(b) * thick * 1.3
   ring.append([c + off, (outward * cos(b) + Vector3(0, 0, 1) * sin(b)).normalized(), Color("b5653a").lerp(Color("e0a06a"), 0.5 + 0.5 * sin(c.y * 30.0 + j))])
  if prev:
   for j in 6:
    var j2 = (j + 1) % 6
    for q in [prev[j], ring[j], ring[j2], prev[j], ring[j2], prev[j2]]:
     st.set_normal(q[1])
     st.set_color(q[2].srgb_to_linear())
     st.add_vertex(q[0] - Vector3(0, 0.06, 0))
  prev = ring
 return st.commit()
