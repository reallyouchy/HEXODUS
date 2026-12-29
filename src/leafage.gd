extends RefCounted
## Leaves for everything that grows. A card is a flat piece that carries a place in the picture art/foliage.png (tools/foliage.py)
## in UV2, and art/woodland.gdshader cuts the leaves out of it. Stems, rocks and all else keep UV2 at nothing.
enum {BROAD, BOUGH, STRAND, FROND, GRASS, FINE, LANCE, PALM, FAN}

static func open():
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_uv2(Vector2.ZERO)
 return st

## Where a point of a cell lies in the whole picture. A little is left at the rim, so that no cell shows in its neighbour.
static func place(cell, u, v): return Vector2((cell % 3 + lerpf(0.012, 0.988, u)) / 3.0, (cell / 3 + lerpf(0.012, 0.988, v)) / 4.0)

static func corner(st, p, uv, n, c):
 st.set_uv2(uv)
 st.set_normal(n)
 st.set_color(c)
 st.add_vertex(p)

## One flat card about `at`: half its width, half its height, the way its light falls and its colour, below and above.
static func card(st, at, side, up, cell, n, low, high):
 var a = low.srgb_to_linear()
 var b = high.srgb_to_linear()
 for q in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]: corner(st, at + side * q[0] + up * q[1], place(cell, 0.5 + 0.5 * q[0], 0.5 - 0.5 * q[1]), n, b if q[1] > 0 else a)
 st.set_uv2(Vector2.ZERO)

## A card bent along its middle and drooping toward its tip: a bough or a frond. `path` runs from root to tip.
static func frond(st, path, wide, fold, cell, low, high, lift = 0.75):
 var n_ = path.size()
 for j in n_ - 1:
  var f = float(j) / (n_ - 1)
  var h = float(j + 1) / (n_ - 1)
  var a = path[j]
  var b = path[j + 1]
  var dir = (b - a).normalized()
  var side = dir.cross(Vector3.UP).normalized() * wide
  var over = side.normalized().cross(dir)
  var ca = low.lerp(high, f).srgb_to_linear()
  var cb = low.lerp(high, h).srgb_to_linear()
  for s in [-1.0, 1.0]:
   var ea = a + side * s - over * wide * fold
   var eb = b + side * s - over * wide * fold
   var n = (over * lift + side.normalized() * s * fold * 0.6 + dir * 0.25 + Vector3.UP * 0.2).normalized()
   var u = 0.5 + 0.5 * s
   for e in [[a, 0.5, f, ca], [eb, u, h, cb], [ea, u, f, ca], [a, 0.5, f, ca], [b, 0.5, h, cb], [eb, u, h, cb]]: corner(st, e[0], place(cell, e[1], 1.0 - e[2]), n, e[3])
 st.set_uv2(Vector2.ZERO)

## Grass: cards that stand crosswise and lean out from the middle.
static func tuft(st, at, wide, high, cards, cell, low, top, rng, lean = 0.35):
 for k in cards:
  var a = TAU * (k + rng.randf() * 0.6) / cards
  var dir = Vector3(cos(a), 0, sin(a))
  var side = Vector3(-dir.z, 0, dir.x) * wide * rng.randf_range(0.8, 1.15)
  var h = high * rng.randf_range(0.75, 1.15)
  var up = (Vector3.UP + dir * lean * rng.randf_range(0.5, 1.3)) * h * 0.5
  card(st, at + dir * wide * 0.35 * rng.randf() + up - Vector3.UP * h * 0.06, side, up, cell, (Vector3.UP * 1.5 + dir * 0.6).normalized(), low, top.lerp(low, 0.35 * rng.randf()))

## What grows close to the ground stays out of the dusk that art/woodland.gdshader lays at the foot of a tree: an alpha of a half says so.
static func lowly(mesh):
 var data = mesh.surface_get_arrays(0)
 var c = data[Mesh.ARRAY_COLOR]
 for i in c.size(): c[i].a = 0.5
 data[Mesh.ARRAY_COLOR] = c
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
 return out
