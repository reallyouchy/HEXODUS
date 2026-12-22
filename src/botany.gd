extends RefCounted

static func face(st, a, b, c, tint, soft = false):
 var normal = (b - a).cross(c - a).normalized()
 if normal.y < 0.0: normal = -normal
 st.set_color(tint.srgb_to_linear())
 for p in [a, b, c]:

  var n = normal
  if soft: n = (normal * 0.35 + (Vector3(p.x, 0.0, p.z).normalized() * 0.8 + Vector3.UP * 0.55)).normalized()
  st.set_normal(n)
  st.add_vertex(p)

static func conifer(seed_value, height, radius, dark, light):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 6:
  var a = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 6.0) * 0.033 - Vector3.UP * 0.12
  var b = a.rotated(Vector3.UP, TAU / 6.0)
  face(st, a, b, Vector3.UP * height, Color("634337") * rng.randf_range(0.75, 1.08))
	# Offset whorls of folded boughs, with deep shade below the branch tips.
 for row in 13:
  var f = row / 13.0
  var count = 9 - int(f * 5.0)
  var r = radius * pow(1.0 - f, 0.74)
  var stem = Vector3.UP * height * (0.29 + 0.68 * f)
  for j in count:
   var direction = Vector3.RIGHT.rotated(Vector3.UP, TAU * (j + rng.randf_range(-0.16, 0.16)) / count + row * 2.4)
   var side = direction.cross(Vector3.UP) * r * rng.randf_range(0.26, 0.47)
   var tip = stem + direction * r * rng.randf_range(0.73, 1.13) - Vector3.UP * r * rng.randf_range(0.17, 0.57)
   var shoulder = stem.lerp(tip, 0.69) - Vector3.UP * r * 0.19
   var ridge = stem + Vector3.UP * (0.063 + 0.34 * r)
   var tint = dark.lerp(light, clampf(0.62 * f + rng.randf_range(-0.18, 0.42), 0.0, 1.0))
   face(st, ridge, shoulder + side, tip, tint, true)
   face(st, ridge, tip, shoulder - side, tint.darkened(0.13), true)
   face(st, shoulder - side, tip, shoulder + side, tint.darkened(0.37), true)
   for e in [-1.0, 1.0]:
    var root = stem.lerp(tip, 0.45) + side * 0.3 * e
    face(st, root + Vector3.UP * r * 0.1, root + side * e * 0.55 + direction * r * 0.1, root + side * 1.25 * e + direction * r * 0.34 - Vector3.UP * r * 0.32, tint.lightened(0.05), true)
 return st.commit()

static func flowers(seed_value, tint):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 16:
  var radial = Vector3.RIGHT.rotated(Vector3.UP, TAU * rng.randf())
  var side = radial.cross(Vector3.UP)
  var base = radial * rng.randf_range(0.05, 0.94) - Vector3.UP * 0.09
  var top = base + Vector3.UP * rng.randf_range(0.26, 0.56) + radial * 0.076
  face(st, base - side * 0.022, base + side * 0.022, top, Color("719246"))
  face(st, base, base + radial * 0.14 + Vector3.UP * 0.21, base + Vector3.UP * 0.17, Color("96a849"))
  var hue = tint.lerp(Color("fff3ce"), rng.randf_range(0.0, 0.36))
  for across in [side, radial]:
   face(st, top - across * 0.048, top + across * 0.048, top + Vector3.UP * 0.124, hue)
   face(st, top - across * 0.048, top + across * 0.048, top - Vector3.UP * 0.056, hue.darkened(0.17))
 return st.commit()

static func add_species(meshes):
 meshes.Fir = conifer(37, 1.72, 0.30, Color("0d2a22"), Color("3f6038"))
 meshes.Sprig = conifer(64, 1.42, 0.33, Color("10291f"), Color("4c6a44"))
 meshes.Cedar = conifer(88, 1.23, 0.36, Color("253b24"), Color("798f48"))
 meshes.Fireweed = flowers(14, Color("e44887"))
 meshes.Lupine = flowers(27, Color("9266cd"))
 meshes.Yarrow = flowers(53, Color("ffbb34"))
