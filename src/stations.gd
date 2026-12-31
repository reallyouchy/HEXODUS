extends RefCounted
## Stations that grow as cities do. The first people live in the bare hub of their age. A town adds wheels, gardens under glass
## and docks; a city adds a whole ring of land, towers and yards. "Station 1 2" is the city of the stellar age. What is built
## there as a hall joins the hull by itself (see dock() in spacescape.gd), and infrastructure flies apart from it.
const BULK = {}
const LAND = Color("9be07a")
static func has(name): return name.begins_with("Station ")
static func tier(name): return int(name.get_slice(" ", 1))
## The name of a station by its age and how many live in it.
static func grown(tier_, people): return "Station %d %d" % [tier_, 0 if people < 4.0 else (1 if people < 10.0 else 2)]

static func ways(n, first = 0.0): return range(n).map(func(k): return Vector3(cos(first + k * TAU / n), 0, sin(first + k * TAU / n)))
## A garden under glass on the end of an arm.
static func garden(y, p, r, glass):
 y.orb(p, r * 0.86, "team", 16, Vector3(1, 0.34, 1), LAND.darkened(0.15))
 y.box(p - Vector3(0, r * 0.18, 0), Vector3(r * 1.9, r * 0.22, r * 1.9), "hull")
 for k in 7: y.box(p + Vector3(sin(k * 2.4) * r * 0.5, r * 0.2, cos(k * 2.4) * r * 0.5), Vector3(r * 0.13, r * (0.25 + 0.2 * (k % 3)), r * 0.13), "glass")
 y.mist.append(["glass", p, r, glass, Vector3(1, 0.8, 1)])
## Towers along a ring, lit from within.
static func towers(y, n, r, h, high, first = 0.0):
 for k in n:
  var o = ways(n, first)[k]
  var up = high * (0.55 + 0.45 * absf(sin(k * 2.7 + 1.0)))
  y.box(o * r + Vector3(0, h + up * 0.5, 0), Vector3(0.036, up, 0.036), "hull", Vector3(0, -first - k * TAU / n, 0))
  y.box(o * r + Vector3(0, h + up * 0.5, 0), Vector3(0.039, up * 0.8, 0.02), "glass", Vector3(0, -first - k * TAU / n, 0))
  if k % 3 == 0: y.light(o * r + Vector3(0, h + up + 0.01, 0))
## A band of country bent into a ring, with walls on both sides and the land on its inner face.
static func country(y, r, wide, h, what = "hull"):
 y.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, h, 0))
 y.lathe([[-wide, r - 0.012], [-wide, r + 0.012], [wide, r + 0.012], [wide, r - 0.012]], what, 72)
 y.lathe([[wide, r - 0.012], [-wide, r - 0.012]], "team", 72, LAND.darkened(0.08))
 for z in [-wide, wide]: y.ring(r, 0.01, "glass", 72, z)
 y.ring(r + 0.012, 0.008, "team", 72, 0.0)
 y.at = Transform3D.IDENTITY
## Ships drawn up along a boom.
static func quay(y, way, h, near, far, t):
 var side = way.cross(Vector3.UP)
 y.bar(way * near + Vector3(0, h, 0), way * far + Vector3(0, h, 0), 0.012, "dark")
 for k in 3: for s in [-1, 1]:
  var p = way * lerpf(near + 0.08, far, k / 2.0) + side * s * 0.055 + Vector3(0, h, 0)
  y.at = Transform3D(Basis.looking_at(side * s, Vector3.UP), p)
  y.loft([[-0.05, 0.004, 0.004], [-0.03, 0.013, 0.01], [0.03, 0.012, 0.011]], ["hull", "team", "foil"][(k + t) % 3])
  y.at = Transform3D.IDENTITY

static func draw(y, name):
 var t = tier(name)
 var size = int(name.get_slice(" ", 2))
 var D = preload("res://src/hulls.gd")
 var glass = [Color(0.6, 0.85, 1.0), Color(0.5, 0.95, 1.0), Color(0.78, 0.55, 1.0)][t]
 match t:
  0:
   D.hub(y, 1, 0)
   if size >= 1:
    for o in ways(3, 0.4):
     y.bar(o * 0.07 + Vector3(0, -0.2, 0), o * 0.27 + Vector3(0, -0.2, 0), 0.014, "hull")
     garden(y, o * 0.32 + Vector3(0, -0.2, 0), 0.075, glass)
    quay(y, Vector3(1, 0, 0), 0.2, 0.08, 0.36, t)
   if size >= 2:
    y.whirl = -0.12
    country(y, 0.56, 0.05, 0.0)
    towers(y, 18, 0.535, -0.045, 0.085)
    for o in ways(6): y.bar(o * 0.1, o * 0.55, 0.011, "dark")
    y.whirl = 0.0
    quay(y, Vector3(-1, 0, 0), 0.2, 0.08, 0.36, t + 1)
    y.at = Transform3D.IDENTITY
  1:
   D.hub(y, 2, 1)
   if size >= 1:
    y.whirl = 0.1
    country(y, 0.52, 0.035, 0.02)
    towers(y, 16, 0.5, 0.0, 0.1, 0.2)
    for o in ways(4, 0.4): y.bar(o * 0.08, o * 0.51 + Vector3(0, 0.02, 0), 0.016, "foil")
    y.whirl = 0.0
    for s in [-1, 1]: garden(y, Vector3(0, s * 0.5, 0), 0.09, glass)
   if size >= 2:
    y.whirl = -0.07
    country(y, 0.7, 0.06, -0.06)
    towers(y, 30, 0.67, -0.11, 0.13)
    for o in ways(8, 0.2): y.bar(o * 0.52, o * 0.7 + Vector3(0, -0.06, 0), 0.01, "hull")
    y.whirl = 0.0
    for o in ways(4, 0.8): quay(y, o, 0.3, 0.06, 0.3, 1)
  2:
   D.draw(y, "Intergalactic station")
   if size >= 1:
    y.whirl = 0.12
    country(y, 0.54, 0.03, 0.0)
    y.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
    y.ring(0.575, 0.008, "glow", 72, 0.0)
    y.at = Transform3D.IDENTITY
    # Whole quarters of the city that float beside it, held by nothing one can see.
    for k in 5:
     var o = ways(5, 0.3)[k]
     var p = o * 0.43 + Vector3(0, 0.1 * sin(k * 2.0), 0)
     y.box(p, Vector3(0.07, 0.022, 0.07), "hull", Vector3(0, k, 0))
     for j in 5: y.box(p + Vector3(sin(j * 2.4) * 0.02, 0.03 + 0.012 * (j % 3), cos(j * 2.4) * 0.02), Vector3(0.012, 0.05 + 0.03 * (j % 3), 0.012), "glass")
     y.box(p - Vector3(0, 0.016, 0), Vector3(0.05, 0.008, 0.05), "glow", Vector3(0, k, 0))
    y.whirl = 0.0
   if size >= 2:
    y.whirl = -0.05
    country(y, 0.74, 0.055, 0.02)
    towers(y, 34, 0.715, -0.03, 0.12)
    y.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
    y.ring(0.79, 0.007, "glow", 90, -0.02)
    y.at = Transform3D.IDENTITY
    y.whirl = 0.0
    y.mist.append(["glass", Vector3.ZERO, 0.3, Color(0.7, 0.45, 1.0), Vector3(1, 0.55, 1)])
