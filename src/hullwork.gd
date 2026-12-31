extends RefCounted
## The yard where every craft of the three space ages is drawn, plate by plate, as one mesh with its moving parts in it.
## Craft are about one long with the nose to -Z. art/hull.gdshader paints them; the numbers here tell it what each face is.
const CODE = {"hull": 0, "dark": 1, "team": 2, "glass": 3, "glow": 4, "fire": 5, "solar": 6, "foil": 7, "heat": 8, "beacon": 9, "hide": 10, "rock": 11, "shell": 12, "crystal": 13}
## The look of each age: white ceramic and gold foil, then steel, then something near black with light in its seams.
const TIERS = [
{"hull": Color("e6e7e2"), "dark": Color("737b86"), "foil": Color("ecbc62"), "glow": Color("8fdcff"), "fire": Color("9fd6ff"), "glass": Color("ffe3a8"), "grain": 12.0},
{"hull": Color("bcc8d4"), "dark": Color("51606f"), "foil": Color("d9a066"), "glow": Color("58e6ff"), "fire": Color("5fc8ff"), "glass": Color("bdf2ff"), "grain": 15.0},
{"hull": Color("8480a2"), "dark": Color("45435c"), "foil": Color("d8b45e"), "glow": Color("bd86ff"), "fire": Color("c79bff"), "glass": Color("ffd890"), "grain": 18.0}]

var v = PackedVector3Array()
var n = PackedVector3Array()
var c = PackedColorArray()
var uv = PackedVector2Array()
var cu = PackedFloat32Array()
var jets = []
var lamps = []
## What only light can draw: ["flare", place, size, colour], ["glass", place, radius, colour, squash], ["veil", size, colour], ["beam", place, length, colour].
var mist = []
# How the next parts are laid down.
var at = Transform3D.IDENTITY
var twin = false
var spin = 0.0
var whirl = 0.0
var sway = 0.0
var coat
var tone
var rng = RandomNumberGenerator.new()

func _init(tier = 0, team = Color("3f8fd8"), salt = 1):
 coat = TIERS[tier]
 tone = team
 rng.seed = salt

func shade(k):
 if k is Color: return k
 return {"team": tone, "beacon": tone.lightened(0.35), "solar": Color.BLACK, "heat": Color.BLACK, "rock": Color("8a7d6c"), "hide": tone.darkened(0.25), "shell": Color("cfc4ae").lerp(tone, 0.2), "crystal": tone.lightened(0.25)}.get(k, coat.get(k, Color.WHITE))

func push(p, normal, k, col, u):
 v.append(at * p)
 n.append((at.basis * normal).normalized())
 c.append(col)
 uv.append(u)
 cu.append_array([float(k), spin, whirl, sway])

func tri(p, normals, k, col, u):
 for side in (2 if twin else 1):
  for i in 3:
   push(p[i], normals[i], k, col, u[i])
   if side:
    var j = v.size() - 1
    v[j].x = -v[j].x
    n[j].x = -n[j].x

func quad(a, b, d, e, k, col, u, normals = null):
 var m = (b - a).cross(e - a)
 if m.length_squared() < 1e-12: m = (d - b).cross(e - b)
 var f = normals if normals else [m, m, m, m]
 tri([a, b, d], [f[0], f[1], f[2]], k, col, [u[0], u[1], u[2]])
 tri([a, d, e], [f[0], f[2], f[3]], k, col, [u[0], u[2], u[3]])

## A hull through sections of [z, half width, half height, y, how far the corners are cut, how wide the top is, x].
func loft(secs, what = "hull", col = null):
 var k = CODE[what]
 var tint = col if col else shade(what)
 var rings = []
 for s in secs:
  var w = s[1]
  var h = s[2]
  var y = s[3] if s.size() > 3 else 0.0
  var cut = s[4] if s.size() > 4 else 0.35
  var top = s[5] if s.size() > 5 else 1.0
  var x = s[6] if s.size() > 6 else 0.0
  var ring = []
  for e in [[1 - cut, 1, top], [1, 1 - cut, lerpf(1.0, top, 0.7)], [1, cut - 1, 1], [1 - cut, -1, 0.86], [cut - 1, -1, 0.86], [-1, cut - 1, 1], [-1, 1 - cut, lerpf(1.0, top, 0.7)], [cut - 1, 1, top]]: ring.append(Vector3(x + e[0] * w * e[2], y + e[1] * h, s[0]))
  rings.append(ring)
 for i in rings.size() - 1:
  var run = 0.0
  for j in 8:
   var a = rings[i][j]
   var b = rings[i][(j + 1) % 8]
   var d = rings[i + 1][(j + 1) % 8]
   var e = rings[i + 1][j]
   var wide = maxf(a.distance_to(b), e.distance_to(d))
   quad(a, b, d, e, k, tint, [Vector2(a.z, run), Vector2(b.z, run + wide), Vector2(d.z, run + wide), Vector2(e.z, run)])
   run += wide + 0.013
 for r in [rings[0], rings.back()]:
  var mid = Vector3.ZERO
  for p in r: mid += p / 8.0
  for j in 8: quad(r[j], r[(j + 1) % 8], mid, mid, k, tint, [Vector2(r[j].x, r[j].y), Vector2(r[(j + 1) % 8].x, r[(j + 1) % 8].y), Vector2(mid.x, mid.y), Vector2(mid.x, mid.y)])

## Turned on a lathe about the keel: [[z, radius], ...].
func lathe(row, what = "hull", sides = 16, col = null, soft = true, arc = 1.0):
 var k = CODE[what]
 var tint = col if col else shade(what)
 for i in row.size() - 1:
  var r0 = row[i][1]
  var r1 = row[i + 1][1]
  var z0 = row[i][0]
  var z1 = row[i + 1][0]
  var lean = (r0 - r1) / maxf(0.0001, Vector2(z1 - z0, r1 - r0).length()) * (1.0 if z1 >= z0 else -1.0)
  var out = sqrt(maxf(0.0, 1.0 - lean * lean))
  for j in sides:
   var a = j * TAU * arc / sides
   var b = (j + 1) * TAU * arc / sides
   var pa = Vector3(cos(a), sin(a), 0)
   var pb = Vector3(cos(b), sin(b), 0)
   var na = pa * out + Vector3(0, 0, lean)
   var nb = pb * out + Vector3(0, 0, lean)
   var big = maxf(r0, r1)
   quad(pa * r0 + Vector3(0, 0, z0), pb * r0 + Vector3(0, 0, z0), pb * r1 + Vector3(0, 0, z1), pa * r1 + Vector3(0, 0, z1), k, tint, [Vector2(z0 + r0, a * big), Vector2(z0 + r0, b * big), Vector2(z1 + r1, b * big), Vector2(z1 + r1, a * big)] if absf(z1 - z0) > 0.001 else [Vector2(r0, a * big), Vector2(r0, b * big), Vector2(r1, b * big), Vector2(r1, a * big)], [na, nb, nb, na] if soft else null)

func orb(p, r, what = "hull", sides = 14, squash = Vector3.ONE, col = null):
 var keep = at
 at = at * Transform3D(Basis.from_scale(squash), p)
 var row = []
 for i in 9: row.append([-cos(i * PI / 8.0) * r, maxf(0.0001, sin(i * PI / 8.0) * r)])
 lathe(row, what, sides, col)
 at = keep

## A ring about the keel, or about whatever `at` has been turned to.
func ring(big, small, what = "hull", sides = 36, z = 0.0, flat = 1.0, col = null):
 var k = CODE[what]
 var tint = col if col else shade(what)
 for j in sides:
  var a = [j * TAU / sides, (j + 1) * TAU / sides]
  for i in 8:
   var b = [i * TAU / 8.0 + PI / 8, (i + 1) * TAU / 8.0 + PI / 8]
   var p = []
   for e in [[0, 0], [1, 0], [1, 1], [0, 1]]: p.append(Vector3(cos(a[e[0]]), sin(a[e[0]]), 0) * (big + small * cos(b[e[1]])) + Vector3(0, 0, z + small * flat * sin(b[e[1]])))
   quad(p[0], p[1], p[2], p[3], k, tint, [Vector2(a[0] * big, i * small * 0.8), Vector2(a[1] * big, i * small * 0.8), Vector2(a[1] * big, (i + 1) * small * 0.8), Vector2(a[0] * big, (i + 1) * small * 0.8)])

func box(p, size, what = "hull", turn = Vector3.ZERO, col = null):
 var keep = at
 at = at * Transform3D(Basis.from_euler(turn), p)
 var h = size / 2.0
 var k = CODE[what]
 var tint = col if col else shade(what)
 for e in [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.UP, Vector3.RIGHT, Vector3.BACK], [Vector3.BACK, Vector3.RIGHT, Vector3.UP]]:
  for s in [-1.0, 1.0]:
   var o = e[0] * h * s
   var a = e[1] * h
   var b = e[2] * h
   var wa = a.length()
   var wb = b.length()
   var u = [Vector2(-wb, -wa), Vector2(-wb, wa), Vector2(wb, wa), Vector2(wb, -wa)]
   quad(o - a - b, o + a - b, o + a + b, o - a + b, k, tint, u, [e[0] * s, e[0] * s, e[0] * s, e[0] * s])
 at = keep

## A tube along any line of points, for pipes, struts, limbs and feelers.
func sweep(list, radii, what = "dark", sides = 6, col = null):
 var k = CODE[what]
 var tint = col if col else shade(what)
 var up = Vector3.UP
 var rows = []
 for i in list.size():
  var way = (list[mini(i + 1, list.size() - 1)] - list[maxi(i - 1, 0)]).normalized()
  var side = way.cross(up)
  if side.length() < 0.05: side = way.cross(Vector3.RIGHT)
  side = side.normalized()
  up = side.cross(way).normalized()
  var r = radii[i] if radii is Array else radii
  rows.append([list[i], side, up, r])
 var run = 0.0
 for i in rows.size() - 1:
  var step = rows[i][0].distance_to(rows[i + 1][0])
  for j in sides:
   var a = j * TAU / sides
   var b = (j + 1) * TAU / sides
   var f = []
   var p = []
   for e in [[i, a], [i, b], [i + 1, b], [i + 1, a]]:
    var q = rows[e[0]]
    f.append(q[1] * cos(e[1]) + q[2] * sin(e[1]))
    p.append(q[0] + f.back() * q[3])
   var r = maxf(rows[i][3], 0.01)
   quad(p[0], p[1], p[2], p[3], k, tint, [Vector2(run, a * r), Vector2(run, b * r), Vector2(run + step, b * r), Vector2(run + step, a * r)], f)
  run += step

func bar(a, b, r = 0.006, what = "dark"): sweep([a, b], r, what, 4)

## An open lattice between two points on the keel.
func truss(z0, z1, w, cells, what = "dark", x = 0.0, y = 0.0):
 var q = [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
 var mid = Vector3(x, y, 0)
 for e in q: bar(mid + Vector3(e.x * w, e.y * w, z0), mid + Vector3(e.x * w, e.y * w, z1), w * 0.13, what)
 for i in cells + 1:
  var z = lerpf(z0, z1, i / float(cells))
  for j in 4:
   var a = q[j] * w
   var b = q[(j + 1) % 4] * w
   bar(mid + Vector3(a.x, a.y, z), mid + Vector3(b.x, b.y, z), w * 0.08, what)
   if i < cells: bar(mid + Vector3(a.x, a.y, z), mid + Vector3(b.x, b.y, z + (z1 - z0) / cells), w * 0.08, what)

## A tapering blade from its root to its tip: wings, fins, radiators and panels of cells.
func blade(root, chord, tip, tip_chord, thick, what = "hull", col = null):
 var k = CODE[what]
 var tint = col if col else shade(what)
 var way = tip - root
 var up = way.cross(Vector3.BACK).normalized() * thick / 2.0
 var fore = Vector3(0, 0, chord / 2.0)
 var far = Vector3(0, 0, tip_chord / 2.0)
 var span = way.length()
 for s in [-1.0, 1.0]:
  quad(root - fore, tip - far, tip + up * s * 0.4, root + up * s, k, tint, [Vector2(-chord / 2, 0), Vector2(-tip_chord / 2, span), Vector2(0, span), Vector2(0, 0)])
  quad(root + up * s, tip + up * s * 0.4, tip + far, root + fore, k, tint, [Vector2(0, 0), Vector2(0, span), Vector2(tip_chord / 2, span), Vector2(chord / 2, 0)])

## A drive: a bell with fire in its throat and a plume behind it.
func jet(p, r, long = 1.0, col = null):
 var keep = at
 at = at * Transform3D(Basis.IDENTITY, p)
 lathe([[-r * 1.3, r * 0.62], [-r * 0.5, r * 0.6], [r * 0.1, r * 0.85], [r * 0.7, r], [r * 0.7, r * 0.9], [r * 0.05, r * 0.7]], "dark", 14)
 lathe([[-r * 0.9, r * 0.72], [-r * 0.75, r * 0.72]], "foil", 14)
 lathe([[r * 0.12, r * 0.72], [r * 0.12, 0.0001]], "fire", 14)
 at = keep
 for s in ([-1.0, 1.0] if twin else [1.0]): jets.append([(at * p) * Vector3(s, 1, 1), r, long, col if col else coat.fire])

func turret(p, s, barrels = 2, up = 1.0, long = 3.4):
 var keep = at
 at = at * Transform3D(Basis.IDENTITY if up > 0 else Basis(Vector3.BACK, PI), p)
 box(Vector3(0, s * 0.12, 0), Vector3(s * 1.5, s * 0.24, s * 1.6), "dark")
 loft([[-s * 0.95, s * 0.42, s * 0.22, s * 0.45, 0.3, 0.7], [-s * 0.3, s * 0.72, s * 0.36, s * 0.55, 0.3, 0.75], [s * 0.75, s * 0.6, s * 0.3, s * 0.5, 0.3, 0.8]])
 for i in barrels:
  var x = (i - (barrels - 1) / 2.0) * s * 0.42
  var gun = [Vector3(x, s * 0.5, -s * 0.8), Vector3(x, s * 0.56, -s * long * 0.7), Vector3(x, s * 0.58, -s * long * 0.72), Vector3(x, s * 0.6, -s * long)]
  sweep(gun, [s * 0.1, s * 0.075, s * 0.12, s * 0.12], "dark", 7)
 at = keep

## Boxes, pipes and vents along a deck, so that nothing big is ever bare.
func clutter(z0, z1, w, y, many, size = 0.03, up = 1.0):
 for i in many:
  var s = Vector3(rng.randf_range(0.5, 1.6), rng.randf_range(0.3, 0.9), rng.randf_range(0.6, 2.4)) * size
  box(Vector3(rng.randf_range(-w, w), y + up * s.y * 0.35, rng.randf_range(z0, z1)), s, ["hull", "dark", "dark", "hull", "foil"][i % 5])

func dish(p, r, turn = Vector3.ZERO):
 var keep = at
 at = at * Transform3D(Basis.from_euler(turn), p)
 lathe([[0.0, r * 0.12], [-r * 0.12, r * 0.5], [-r * 0.4, r]], "hull", 18)
 for j in 3: bar(Vector3(cos(j * TAU / 3) * r * 0.8, sin(j * TAU / 3) * r * 0.8, -r * 0.28), Vector3(0, 0, -r * 0.85), r * 0.03)
 orb(Vector3(0, 0, -r * 0.88), r * 0.1, "foil", 8)
 at = keep

## Two long panels of cells on a boom to one side. With `twin` set, on both.
func wings(z, x, wide, long, tilt = 0.0, parts = 3, y = 0.0):
 bar(Vector3(0, y, z), Vector3(x + wide, y, z), 0.006, "dark")
 for i in parts: box(Vector3(x + wide * (i + 0.5) / parts, y, z), Vector3(wide / parts * 0.92, 0.006, long), "solar", Vector3(tilt, 0, 0))

func light(p): 
 box(p, Vector3.ONE * 0.016, "beacon")
 for s in ([-1.0, 1.0] if twin else [1.0]): lamps.append((at * p) * Vector3(s, 1, 1))

static var paint = null
static var fire_ = null
static func skin():
 if paint == null:
  paint = {}
  fire_ = ShaderMaterial.new()
  fire_.shader = preload("res://art/plume.gdshader")
 return paint

## Everything laid down so far as one mesh, with the plumes on a surface of their own.
func mesh(grain):
 var form = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
 var out = ArrayMesh.new()
 var a = []
 a.resize(Mesh.ARRAY_MAX)
 a[Mesh.ARRAY_VERTEX] = v
 a[Mesh.ARRAY_NORMAL] = n
 a[Mesh.ARRAY_COLOR] = c
 a[Mesh.ARRAY_TEX_UV] = uv
 a[Mesh.ARRAY_CUSTOM0] = cu
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, form)
 skin()
 if not paint.has(grain):
  paint[grain] = ShaderMaterial.new()
  paint[grain].shader = preload("res://art/hull.gdshader")
  paint[grain].set_shader_parameter("grain", grain)
 out.surface_set_material(0, paint[grain])
 if jets:
  var solid = v.size()
  v = PackedVector3Array()
  n = PackedVector3Array()
  c = PackedColorArray()
  uv = PackedVector2Array()
  cu = PackedFloat32Array()
  twin = false
  for j in jets:
   var r = j[1]
   var far = r * 7.0 * j[2]
   for layer in 2:
    var w = [1.0, 0.55][layer]
    var row = [[0.0, r * 0.85 * w], [far * 0.12, r * 1.05 * w], [far * 0.45, r * 0.7 * w], [far, r * 0.12 * w]]
    for i in 3: for s in 12:
     var p = []
     var q = []
     var u = []
     for e in [[i, s], [i, s + 1], [i + 1, s + 1], [i + 1, s]]:
      var dir = Vector3(cos(e[1] * TAU / 12), sin(e[1] * TAU / 12), 0)
      p.append(j[0] + dir * row[e[0]][1] + Vector3(0, 0, r * 0.6 + row[e[0]][0]))
      q.append(dir)
      u.append(Vector2(0, row[e[0]][0] / far))
     for t in [[0, 1, 2], [0, 2, 3]]: for i_ in t:
      v.append(p[i_])
      n.append(q[i_])
      c.append(j[3])
      uv.append(u[i_])
      cu.append_array([j[0].z, 0.0, 0.0, 0.0])
  a[Mesh.ARRAY_VERTEX] = v
  a[Mesh.ARRAY_NORMAL] = n
  a[Mesh.ARRAY_COLOR] = c
  a[Mesh.ARRAY_TEX_UV] = uv
  a[Mesh.ARRAY_CUSTOM0] = cu
  out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, form)
  out.surface_set_material(1, fire_)
  out.set_meta("faces", solid / 3)
 return out

const Designs = preload("res://src/hulls.gd")
const Works = preload("res://src/spaceworks.gd")
const Strange = preload("res://src/strange.gd")
const Abodes = preload("res://src/abodes.gd")
const Stations = preload("res://src/stations.gd")
static var made = {}
static func book(name):
 for b in [Designs, Works, Strange, Abodes, Stations]: if b.has(name): return b
 return null
## One craft by name, ready to stand on a map. `sc` lends its soft lights.
static func build(sc, name, team, big = 1.0):
 var key = [name, team]
 if not made.has(key):
  var from = book(name)
  var y = new(from.tier(name), team, hash(name))
  from.draw(y, name)
  var grain = y.coat.grain * from.BULK.get(name, 0.8 if from == Works else 1.0)
  made[key] = [y.mesh(grain), y.lamps, y.jets, y.mist]
 var row = made[key]
 var node = Node3D.new()
 var m = MeshInstance3D.new()
 m.mesh = row[0]
 node.add_child(m)
 for p in row[1]:
  var f = sc.flare(0.07, Color(team.lightened(0.3), 0.5))
  f.position = p
  node.add_child(f)
 if row[2]:
  var mid = Vector3.ZERO
  var r = 0.0
  for j in row[2]:
   mid += j[0] / row[2].size()
   r = maxf(r, j[1])
  var f = sc.flare(clampf(r * 7.0, 0.16, 0.5), Color(row[2][0][3], 0.4))
  f.position = mid + Vector3(0, 0, r)
  node.add_child(f)
 for e in row[3]: node.add_child(haze(sc, e))
 node.scale = Vector3.ONE * big
 return node

static func haze(sc, e):
 if e[0] == "flare":
  var f = sc.flare(e[2], e[3])
  f.position = e[1]
  return f
 var m = MeshInstance3D.new()
 m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 match e[0]:
  "glass":
   var ball = SphereMesh.new()
   ball.radius = e[2]
   ball.height = e[2] * 2
   ball.radial_segments = 32
   ball.rings = 16
   m.mesh = ball
   m.material_override = sheen(e[3])
   m.position = e[1]
   if e.size() > 4: m.scale = e[4]
  "veil":
   var q = QuadMesh.new()
   q.size = Vector2.ONE * e[1]
   m.mesh = q
   m.material_override = ShaderMaterial.new()
   m.material_override.shader = preload("res://art/veil.gdshader")
   m.material_override.set_shader_parameter("tint", e[2])
  "beam":
   # Two shafts of light that sweep round the mast.
   var y = new()
   y.whirl = 0.7
   y.twin = true
   for s in 14:
    var a = s * TAU / 14
    var b = (s + 1) * TAU / 14
    var u = func(t, r): return Vector3(0.05 + e[2] * r, sin(t) * (0.02 + 0.13 * r), cos(t) * (0.02 + 0.13 * r))
    y.quad(u.call(a, 0.0), u.call(b, 0.0), u.call(b, 1.0), u.call(a, 1.0), 0, Color(e[3], 1.0), [Vector2(0, 0), Vector2(0, 0), Vector2(0, 1), Vector2(0, 1)])
   m.mesh = y.mesh(1.0)
   m.material_override = ShaderMaterial.new()
   m.material_override.shader = preload("res://art/shaft.gdshader")
   m.material_override.set_shader_parameter("tint", e[3])
   m.position = e[1]
 return m

## Glass and fields of force: clear in the middle, bright at the rim.
static var sheens = {}
static func sheen(col):
 if not sheens.has(col):
  sheens[col] = ShaderMaterial.new()
  sheens[col].shader = preload("res://art/sheen.gdshader")
  sheens[col].set_shader_parameter("tint", col)
 return sheens[col]
