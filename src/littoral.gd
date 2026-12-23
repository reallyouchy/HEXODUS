extends RefCounted
const Botany = preload("res://src/botany.gd")
const MARINE = ["Mangroves", "Seagrass", "Estuary", "Kelp forest", "Coral reef"]
const MESHES = ["RibbonGrass", "Oarweed", "Staghorn", "PlateCoral"]
static func grow(meshes):
 for kind in MESHES:
  var st = SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  var rng = RandomNumberGenerator.new()
  rng.seed = hash(kind)
  for i in (13 if kind == "RibbonGrass" else 7):
   var dir = Vector3.RIGHT.rotated(Vector3.UP, i * 2.4)
   var side = dir.cross(Vector3.UP)
   var p = dir * rng.randf_range(0.02, 0.42) - Vector3.UP * 0.08
   var length = rng.randf_range(0.54, 1.12)
   if kind == "PlateCoral":
    var center = p + Vector3.UP * (0.22 + i * 0.082)
    var radius = rng.randf_range(0.17, 0.43)
    for j in 10:
     var a = center + dir.rotated(Vector3.UP, j * TAU / 10.0) * radius + Vector3.UP * 0.068
     var b = center + dir.rotated(Vector3.UP, (j + 1) * TAU / 10.0) * radius + Vector3.UP * 0.068
     Botany.face(st, center, a, b, Color("ef9276"))
     Botany.face(st, p, a, b, Color("b7565b"))
   elif kind == "Staghorn":
    var tip = p + Vector3.UP * length + dir * 0.26
    branch(st, p, tip, 0.078, Color("cc7043"))
    for sign_x in [-1, 1]:
     var joint = p.lerp(tip, 0.54)
     branch(st, joint, joint + side * 0.19 * sign_x + Vector3.UP * 0.39, 0.045, Color("ffd294"))
   else:
    var tall = kind == "Oarweed"
    var leaf = Color("808535") if tall else Color("53ae6d")
    var half = side * (0.069 if tall else 0.033)
    var last = p
    var width = half
    for j in range(1, 6):
     var f = j * 0.2
     var end = p + Vector3.UP * length * f + dir * (0.24 * f + 0.064 * sin(f * 7.0)) + Vector3.RIGHT * f * f * 0.31
     var tip = half * (1.0 - pow(f, 4.0))
     var tint = leaf.darkened((1.0 - f) * 0.52)
     Botany.face(st, last - width, last + width, end - tip, tint)
     if j < 5: Botany.face(st, last + width, end + tip, end - tip, tint.lightened(0.09))
     if tall and j < 5: Botany.face(st, last, end, end + side * 0.29 * (-1 if j % 2 else 1) + Vector3.UP * 0.11, tint)
     last = end
     width = tip
  meshes[kind] = st.commit()

static func branch(st, p, q, r, color):
 for j in 4:
  var a = Vector3.RIGHT.rotated(Vector3.UP, j * PI * 0.5) * r
  var b = a.rotated(Vector3.UP, PI * 0.5)
  Botany.face(st, p + a, p + b, q + a * 0.43, color)
  Botany.face(st, p + b, q + b * 0.43, q + a * 0.43, color.lightened(0.18))
  Botany.face(st, q, q + a * 0.43, q + b * 0.43, Color("fff2c0"))

static func bed(g, id, rng):
 var w = g.w
 var t = w.tiles[id]
 var roots = t.bio == "Mangroves"
 var result = []
 var banks = t.adj.filter(func(j): return not w.tiles[j].water)
 var counts = {"Mangroves": 44, "Coral reef": 30, "Seagrass": 56, "Kelp forest": 38, "Estuary": 36}
 for n in counts[t.bio]:
  var angle = rng.randf() * TAU
  var v = (t.p + g.pose(t.p) * Vector3(cos(angle), 0, sin(angle)) * w.spacing * 0.48 * sqrt(rng.randf())).normalized()
  if roots:
   if not banks: continue
   var toward = w.tiles[banks[n % banks.size()]].p
   var offset = t.p.cross(toward).normalized() * rng.randf_range(-0.24, 0.24) * w.spacing
   var low = 0.0
   var high = 0.89
   for j in 5:
    var f = (low + high) * 0.5
    var test = (t.p.lerp(toward, f) + offset).normalized()
    if w.landscape(test, w.locate(test, id))[0] < -0.006 * w.lay: low = f
    else: high = f
   v = (t.p.lerp(toward, maxf(0.08, low - rng.randf() * 0.12)) + offset).normalized()
  var height = w.landscape(v, w.locate(v, id))[0]
  if height > -0.002 or height < (-0.076 if roots else -0.16): continue
  var species = "RibbonGrass"
  if roots: species = "Mangrove"
  elif t.bio == "Coral reef": species = "Staghorn" if n % 3 else "PlateCoral"
  elif t.bio == "Kelp forest": species = "Oarweed"
  var size = rng.randf_range(0.048, 0.098) * g.cell_scale()
  var y = minf(-height * 0.94, size * 0.79)
  if roots: y = size * 1.17 - height
  elif species == "Oarweed": y = -height * rng.randf_range(0.82, 1.04)
  elif species == "RibbonGrass": y = minf(y, 0.048)
  var tr = Transform3D(g.pose(v) * Basis(Vector3.UP, angle) * Basis.from_scale(Vector3(size, y, size)), v * (g.R + height))
  result.append([species, tr, v.distance_to(t.p) / w.spacing])
 return result
