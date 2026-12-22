## Faceted planet relief: each cell is a low-poly patch whose rim, corners and edge midpoints are
## shared with its neighbours, river channels cut along the edges they cross, and coastlines are
## clipped exactly at sea level. Ported from the completed HEXODUS alpha 0.2.0 build.
extends RefCounted






const R = 10.0
var w
var hubs = []
var corners = {}
var mids = {}
var boundaries = {}
var patches = {}
var noise
var seed_value
var anchors = {}
var shore = {}

class Sample:
 var axis: Vector3
 var bed: float
 var sea: float
 var pigment: Color
 var channel: float
 var heat: float
 var lava: float
 var position: Vector3
 func _init(dir, height, datum, tint, river, temp, magma = 0.0):
  axis = dir
  bed = height
  sea = datum
  pigment = tint
  channel = river
  heat = temp
  lava = magma
  position = dir * (10.0 + maxf(bed, sea))

func _init(world):
 w = world
 seed_value = world.world_seed
 noise = w.noise(18.0, 709)
 for t in w.tiles:
  var depth = 0.0
  var col = w.color(t)
  if t.water:
   depth = 0.12 if t.kind == "Lake" else clampf(0.038 - t.e * 0.76, 0.065, 0.59)
   col = Color("eacb7c")
  elif t.kind in ["Mountains", "Volcano"]:
   col = col.lerp(Color("7e7265"), 0.75 if t.bio not in ["Ice", "Ice sheet"] else 0.2)
  elif t.kind == "Hills":
   col = col.lerp(Color("9c885c"), 0.29)
  elif t.bio in ["Swamp", "Bog", "Marsh", "Wetland"]:
   col = Color("599466")
  var stream = 0.14
  if t.river >= 0 and not t.water and t.kind != "Volcano":
   stream = -width(t)
   col = col.lerp(Color("649746"), 0.48)
  var datum = t.height if t.water else 0.0
  hubs.append(Sample.new(t.p, t.height - depth, datum, col, stream, t.heat, float(t.kind == "Volcano")))

## Height of a cell's center above the sea sphere, exaggerated so ranges read at globe scale.
static func lift(t, scale = 1.0):
 if t.water: return t.get("level", 0.0) if t.kind == "Lake" else 0.0
 var e = t.e
 var h = 0.052 + e * 0.31 + clampf((e - 0.16) * 1.51, 0.0, 0.6)
 match t.kind:
  "Hills": h = maxf(h, 0.12)
  "Mountains": h = maxf(h, 0.3)
  "Volcano": h = maxf(h, 0.34)
 return 0.052 + (minf(h, 0.72) - 0.052) * scale

func width(t):
 return clampf(0.015 + 0.006 * t.get("flow", 2.0), 0.02, 0.063)

func neighbor(t, dir):
 var best = -INF
 var idx = 0
 for i in t.adj:
  var val = w.tiles[i].p.dot(dir)
  if val > best:
   best = val
   idx = i
 return idx

func average(points, dir):
 var h = 0.0
 var datum = 0.0
 var heat = 0.0
 var tint = Color(0.0, 0.0, 0.0, 0.0)
 var land = 0
 for v in points:
  h += v.bed
  datum = maxf(datum, v.sea)
  heat += v.heat
  if v.bed > v.sea:
   tint += v.pigment
   land += 1
 var n = points.size()
 var detail = noise.get_noise_3dv(dir)
 h /= n
 if land > 0:
  if land == n: h += detail * clampf(h * 0.49, 0.028, 0.19)
  else:

   h = clampf(h, datum - 0.07, datum + 0.16) + detail * 0.082
  tint /= float(land)
  tint = tint.darkened(detail * 0.19)
 else: tint = Color("eacb7c")
 return Sample.new(dir, h, datum, tint, 0.127, heat / n)

func boundary(i):
 if boundaries.has(i): return boundaries[i]
 var t = w.tiles[i]
 var edge = []
 var n = t.corners.size()
 var adj = []
 for j in n: adj.append(neighbor(t, t.corners[j] + t.corners[j - 1]))
 for j in n:
  var other = adj[j]
  var key = Vector2i(mini(i, other), maxi(i, other))
  if not mids.has(key):
   var a = hubs[i]
   var b = hubs[other]
   var axis = (a.axis + b.axis).normalized()
   var v = average([a, b], axis)
   var upstream = i if t.river == other else (other if w.tiles[other].river == i else -1)
   if upstream >= 0:
    v.channel = -width(w.tiles[upstream])
    v.bed = (maxf(a.bed, a.sea) + maxf(b.bed, b.sea)) * 0.5
    v.position = axis * (R + v.bed)
   mids[key] = v
  edge.append(mids[key])
  var dir = t.corners[j]
  if not corners.has(dir):
   corners[dir] = average([hubs[i], hubs[other], hubs[adj[(j + 1) % n]]], dir)
  edge.append(corners[dir])
 boundaries[i] = edge
 return edge



func coast(a, b):
 if a.bed < a.sea: return coast(b, a)
 var key = [a, b]
 if shore.has(key): return shore[key]
 var da = a.bed - a.sea
 var db = b.bed - b.sea
 var f = clampf(da / (da - db), 0.012, 0.988)
 var sea = lerpf(a.sea, b.sea, f)
 var v = Sample.new(a.axis.lerp(b.axis, f).normalized(), sea, sea, a.pigment.lerp(b.pigment, f), lerpf(a.channel, b.channel, f), lerpf(a.heat, b.heat, f))
 shore[key] = v
 return v



func clip_shores(faces):
 var out = []
 for tri in faces:
  var a = tri[0].bed < tri[0].sea
  var b = tri[1].bed < tri[1].sea
  var c = tri[2].bed < tri[2].sea
  if a == b and b == c:
   out.append(tri)
   continue
  var j = 0 if b == c else (1 if a == c else 2)
  var pole = tri[j]
  var left = tri[(j + 1) % 3]
  var right = tri[j - 1]
  var u = coast(pole, left)
  var v = coast(pole, right)
  out.append([pole, u, v])
  out.append([u, left, right])
  out.append([u, right, v])
 return out



func side(edge, j):
 var route = [edge[j - 1]]
 for k in [j, j + 1]:
  var a = edge[k - 1]
  var b = edge[k]
  if (a.bed < a.sea) != (b.bed < b.sea): route.append(coast(a, b))
  route.append(b)
 return route

func outline(i):
 var edge = boundary(i)
 var route = []
 for j in range(0, edge.size(), 2):
  var segment = side(edge, j)
  segment.pop_back()
  route.append_array(segment)
 return route

func patch(i):
 if patches.has(i): return patches[i]
 var t = w.tiles[i]
 var edge = boundary(i)
 var center = hubs[i]
 var fine = not t.water or t.adj.any(func(a): return not w.tiles[a].water)
 var faces = []
 if not fine:
  for j in edge.size():
   faces.append([center, edge[j - 1], edge[j]])
  patches[i] = faces
  return faces
 var rim = []
 for j in edge.size():
  var b = edge[j]
  var fraction = 0.43 if t.kind != "Volcano" else 0.28
  var axis = center.axis.lerp(b.axis, fraction).normalized()
  var detail = noise.get_noise_3dv(axis)
  var side = axis.cross(b.axis).normalized()
  axis = (axis + side * detail * 0.006).normalized()
  var h = lerpf(center.bed, b.bed, fraction)
  var flow = 0.106
  if b.channel < 0.0:
   flow = b.channel
  elif t.kind == "Volcano":
   h = center.bed + 0.1 + 0.11 * detail
  elif t.kind == "Mountains":
   h += 0.2 * detail
  elif t.kind == "Hills":
   h += 0.059 * detail
  else:
   h += detail * 0.037
  var tint = center.pigment.lerp(b.pigment, fraction).darkened(detail * 0.137)
  rim.append(Sample.new(axis, h, lerpf(center.sea, b.sea, fraction), tint, flow, lerpf(center.heat, b.heat, fraction)))
 for j in edge.size():
  faces.append([center, rim[j - 1], rim[j]])
  faces.append([rim[j - 1], edge[j - 1], edge[j]])
  faces.append([rim[j - 1], edge[j], rim[j]])
 patches[i] = clip_shores(faces)
 return patches[i]


func surface(i, point):
 if anchors.has(point): return anchors[point]
 var dir = point.normalized()
 for tri in patch(i):
  var hit = Geometry3D.ray_intersects_triangle(dir * 12.0, -dir, tri[0].position, tri[1].position, tri[2].position)
  if hit != null:
   anchors[point] = hit
   return hit
 return null

## Writes cell i's faces. CUSTOM0.x carries the cell id for the state and lens textures.
func emit(st, i):
 var id = Color(float(i), 0.0, 0.0, 0.0)
 for tri in patch(i):
  var a = tri[0].position
  var norm = (tri[1].position - a).cross(tri[2].position - a).normalized()
  if norm.dot(a) < 0: norm = -norm
  for j in [0, 2, 1]:
   var v = tri[j]
   st.set_normal(norm.lerp(v.axis, 0.27).normalized())
   st.set_color(Color(v.pigment, 0.0))
   st.set_uv(Vector2(v.bed - v.sea, v.heat))
   st.set_uv2(Vector2(v.channel, v.lava))
   st.set_custom(0, id)
   st.add_vertex(v.position)
