extends RefCounted
## The ground under built things. Every structure gets a plot of its own: a floor at one height, chosen from the
## land under its whole footprint, a narrow margin to walk on, and a bank that runs out into the untouched slope.
## The plots of a tile are baked into a small map of how far the ground was cut or filled there. The terrain shader
## and level() read the same map, so what is drawn, what stands on it and what walks over it agree at every zoom.
## Nothing here touches the rules of the game: it is worked out from the finished town, the same way every time.

## Texels along one side of a map, the half width it covers in tile widths, and the coarser net of natural heights.
const N = 64
const HALF = 0.62
const NET = 42
const FULL = 1000.0

var s
var g
## tile -> {owner of the plots: [plot]}. A plot: [x, z, cos, sin, half x, half z, floor, bank, margin, kind].
var plots = {}
## tile -> natural heights, asked for once and kept.
var nets = {}
## tile -> [image bytes as floats: lift, yard, paved, wall], and its layer in the texture.
var maps = {}
var layer = {}
var free = []
var tex
var frames
var frame_img
var room = 0
var axes = {}
var feet = {}
## Tiles whose plots changed since the last bake.
var stale = {}
## owner -> [[item, tile, plot, place on untouched ground], the tiles it touches]
var lists = {}
## While a town is being composed the ground is read as nature left it.
var asleep = false
## Tiles baked since the townscape last asked, and a count of bakes.
var fresh = {}
var stamp = 0

func _init(scape):
 s = scape
 g = scape.g

func clear():
 hushed = false
 unsaid.clear()
 plots.clear()
 nets.clear()
 maps.clear()
 layer.clear()
 free = range(room)
 axes.clear()
 stale.clear()
 fresh.clear()
 lists.clear()

## Forget the natural heights of a tile whose own ground has been reshaped.
func forget(id):
 nets.erase(id)
 if plots.has(id): stale[id] = true

func frame(id):
 if not axes.has(id): axes[id] = [g.w.tiles[id].p, g.pose(g.w.tiles[id].p)]
 return axes[id]

func local(v: Vector3, id: int) -> Vector2:
 var f = frame(id)
 var p: Vector3 = f[0]
 var b: Basis = f[1]
 var q: Vector3 = v / maxf(0.2, v.dot(p)) - p
 return Vector2(q.dot(b.x), q.dot(b.z)) / g.w.spacing

func point(id, x, z): 
 var f = frame(id)
 return (f[0] + (f[1].x * x + f[1].z * z) * g.w.spacing).normalized()

## Natural height, read from a net over the tile that fills itself in as it is used.
func rest(x: float, z: float, id: int) -> float:
 if not nets.has(id):
  var fresh = PackedFloat32Array()
  fresh.resize(NET * NET)
  fresh.fill(INF)
  nets[id] = fresh
 var net: PackedFloat32Array = nets[id]
 var u: float = clampf((x + HALF) / (2.0 * HALF) * (NET - 1), 0.0, NET - 1.001)
 var w: float = clampf((z + HALF) / (2.0 * HALF) * (NET - 1), 0.0, NET - 1.001)
 var i: int = int(u)
 var j: int = int(w)
 var got = [0.0, 0.0, 0.0, 0.0]
 var wrote = false
 for k in 4:
  var at: int = (j + (k >> 1)) * NET + i + (k & 1)
  if net[at] == INF:
   net[at] = g.w.landscape(point(id, (float(i + (k & 1)) / (NET - 1) * 2.0 - 1.0) * HALF, (float(j + (k >> 1)) / (NET - 1) * 2.0 - 1.0) * HALF), id)[0]
   wrote = true
  got[k] = net[at]
 if wrote: nets[id] = net
 return lerpf(lerpf(got[0], got[1], u - i), lerpf(got[2], got[3], u - i), w - j)

## How far the ground was cut or filled at a point.
func lift(v: Vector3, id: int) -> float:
 if asleep or not maps.has(id): return 0.0
 var p = local(v, id)
 return ease_(id, v, read(maps[id], p.x, p.y, 0))

## At a border the two maps meet halfway. The terrain shader does the same.
func ease_(id: int, v: Vector3, own: float) -> float:
 var edge: float = s.depth(v, id)
 if edge >= 0.1: return own
 var mate = -1
 var near = -2.0
 for j in g.w.tiles[id].adj:
  var d: float = v.dot(g.w.tiles[j].p)
  if d > near:
   near = d
   mate = j
 var f: float = smoothstep(0.0, 0.1, edge)
 if not maps.has(mate): return own * f
 var q = local(v, mate)
 return lerpf(read(maps[mate], q.x, q.y, 0), own, 0.5 + 0.5 * f)

func read(map: PackedFloat32Array, x: float, z: float, part: int) -> float:
 var u: float = (x + HALF) / (2.0 * HALF) * N - 0.5
 var w: float = (z + HALF) / (2.0 * HALF) * N - 0.5
 if u < 0.0 or w < 0.0 or u >= N - 1 or w >= N - 1: return 0.0
 var i: int = int(u)
 var j: int = int(w)
 var at: int = (j * N + i) * 4 + part
 return lerpf(lerpf(map[at], map[at + 4], u - i), lerpf(map[at + N * 4], map[at + N * 4 + 4], u - i), w - j)

# What stands on the ground ---------------------------------------------------------------------

const SOFT = ["Stone", "Blocks", "Logs", "Stump", "Spoil", "Haystack", "Cart", "Lamp", "Torch", "Fence", "Hedge", "Kitchen garden", "Paddy", "Quarry pit", "Seep", "Solar", "Pylon", "City wall", "City tower", "Glazed wall",
 "Glazed tower", "Wall span", "Great Wall", "Aqueduct", "Cistern", "Cables", "Sea wall", "Floodwall", "Sea wall post", "Floodwall post", "Weir", "Gold dredge", "Canal garden", "Hydro dam", "Hoover Dam", "Footing", "Jetty", "Harbor", "Cothon", "Rowboat", "Skiff", "Trawler", "Net buoys",
 "Fish", "Whales", "Pearls", "Reef islet", "Pearl bank", "Well", "Statue", "Dog", "Olive", "Shade tree", "Dates", "Bananas", "Cypress tree", "Palm", "Orchard", "Cloud forest", "Cardon", "Black pine", "Savannah palm", "Kapok", "Lotus", "Victoria lily", "Greens",
 "Gold dredge", "Scaffold", "Crane", "Prayer flags", "Tortoise", "Geyser", "Pillar rock", "Turbine", "Machu Picchu", "Petra", "Plinth", "Steps", "Town gate", "Buttress", "Varanasi ghats", "Remains stones", "Remains columns", "Remains walls", "Remains slabs", "Remains ribs", "Remains field", "Rubble", "Fish trap", "Gems", "Stone bridge", "Timber bridge", "Iron bridge", "Modern bridge", "Watermill", "Ishtar Gate"]
const SOFT_START = ["Row stone_", "Ring stone_", "Kerb stone_", "Tomb door", "Yard_", "Gear_", "Timber", "Bulwark_", "Turret_", "Gateway_", "~", "Sitter_", "Liana_", "Moso_", "Redwood_", "Baobab_", "Berg_", "Dragon tree", "Autumn", "Stall_", "Bridge"]
func hard(k):
 if feet.has(k): return feet[k] != null
 feet[k] = null
 # A damaged building keeps the floor it was built on.
 if "!" in k:
  var sound = hard(k.get_slice("!", 0))
  feet[k] = feet[k.get_slice("!", 0)]
  return sound
 if s.plain(k) in SOFT or SOFT_START.any(func(a): return k.begins_with(a)) or s.Works.RES.has(k) or not s.meshes.has(k): return false
 # Where the walls meet the floor. Roofs and awnings reach further, and trees in a court do not count.
 var lo = Vector2(9, 9)
 var hi = Vector2(-9, -9)
 for v in s.meshes[k].surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
  if v.y > 0.012 or v.y < 0.0012 and s.meshes[k].get_aabb().end.y > 0.02: continue
  lo = Vector2(minf(lo.x, v.x), minf(lo.y, v.z))
  hi = Vector2(maxf(hi.x, v.x), maxf(hi.y, v.z))
 # Walls drawn as one piece have no corner so near the ground: then everything low is taken.
 if hi.x < lo.x or hi.y < lo.y:
  for v in s.meshes[k].surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
   if v.y > 0.012: continue
   lo = Vector2(minf(lo.x, v.x), minf(lo.y, v.z))
   hi = Vector2(maxf(hi.x, v.x), maxf(hi.y, v.z))
 if hi.x - lo.x < 0.016 or hi.y - lo.y < 0.012: return false
 feet[k] = Rect2(lo, hi - lo)
 return true

## The plot of one structure: its place in the tile, its size, and the floor that asks least of the land.
func plot(k, tr, id):
 var W: float = s.width()
 var foot: Rect2 = feet[k]
 var mid = tr * Vector3(foot.get_center().x, 0.0, foot.get_center().y)
 var p = local(mid.normalized(), id)
 var b: Basis = frame(id)[1]
 var ax = Vector2(tr.basis.x.dot(b.x), tr.basis.x.dot(b.z)).normalized()
 var hx: float = foot.size.x * 0.5 * tr.basis.x.length() / W
 var hz: float = foot.size.y * 0.5 * tr.basis.z.length() / W
 var az = Vector2(-ax.y, ax.x)
 var lo = INF
 var hi = -INF
 var sum = 0.0
 # Corners, edges and the middle, and the doorstep in front.
 for a in [-1, 0, 1]: for c in [-1, 0, 1]:
  var q = p + ax * hx * a + az * hz * c
  var h = rest(q.x, q.y, id)
  lo = minf(lo, h)
  hi = maxf(hi, h)
  sum += h
 var big: float = maxf(hx, hz)
 # A house is let a little into the hill. A great work divides the labor between cutting and filling.
 var floor_: float = lerpf(sum / 9.0, hi, 0.22 if big < 0.08 else 0.08)
 floor_ = maxf(floor_, 0.018 * g.w.lay)
 var fall: float = (hi - lo) / W
 var bank: float = clampf(0.016 + 0.55 * fall, 0.018, 0.05 if big < 0.08 else 0.1)
 var margin: float = 0.011 if big < 0.08 else 0.018
 return [p.x, p.y, ax.x, ax.y, hx, hz, floor_, bank, margin, k, fall]

## Give every structure on a list its plot. The list is kept as it was composed, on untouched ground.
func survey(key, home, out):
 drop(key)
 var rows = []
 var on = {}
 for e in out:
  var v = e[1].origin.normalized()
  var id: int = g.w.locate(v, home)
  on[id] = true
  var row = [e, id, null, e[1].origin]
  rows.append(row)
  if g.w.tiles[id].water or not hard(e[0]): continue
  # Works seated in ground carved for them already stand level.
  var rock = g.w.carve.get(id)
  if rock and rock.d.has("c") and rock.kind == e[0]: continue
  row[2] = plot(e[0], e[1], id)
  add(key, id, row[2])
 lists[key] = [rows, on]

## A plot is written on every tile it reaches, so the ground runs on across the border.
func add(key, id, q):
 put(key, id, q)
 var reach: float = Vector2(q[4], q[5]).length() + q[7] + q[8]
 if s.depth(point(id, q[0], q[1]), id) * 0.5 > reach: return
 for j in g.w.tiles[id].adj:
  if g.w.tiles[j].water: continue
  var p = local(point(id, q[0], q[1]), j)
  if maxf(absf(p.x), absf(p.y)) > HALF + reach: continue
  if s.depth(point(j, p.x, p.y), j) < -reach * 2.0: continue
  var b: Basis = frame(id)[1]
  var c: Basis = frame(j)[1]
  var ax = b.x * q[2] + b.z * q[3]
  var o = q.duplicate()
  o[0] = p.x
  o[1] = p.y
  var way = Vector2(ax.dot(c.x), ax.dot(c.z)).normalized()
  o[2] = way.x
  o[3] = way.y
  put(key, j, o)

func put(key, id, q):
 if not plots.has(id): plots[id] = {}
 if not plots[id].has(key): plots[id][key] = []
 plots[id][key].append(q)
 stale[id] = true

## With every map baked, set the structures level on their plots and the rest on the new ground.
func settle(key):
 if not lists.has(key): return []
 var out = []
 for row in lists[key][0]:
  var e = row[0]
  var v: Vector3 = row[3].normalized()
  if row[2]:
   # Upright, whatever the slope: a wall that leans with the hill is a wall about to fall.
   e[1].origin = v * (g.R + row[2][6])
   out.append(e)
   found(row, out)
  elif e.size() > 3 and e[3].has("a"): link(e, out)
  elif e.size() > 3: post(e, out)
  elif e[0] in LINE: course(e, row[1], v, out)
  else:
   var by = 0.0 if g.w.tiles[row[1]].water else lift(v, row[1])
   if e[0].begins_with("~") or not e[0].ends_with("bridge"): e[1].origin = row[3] + v * by
   out.append(e)
 return out

## The height at which two pieces of a wall meet: the ground there, or the line between its neighbors over a dip.
func joint(q) -> float:
 var h: float = s.level(q[0], q[1])
 if q.size() < 4: return h
 return clampf(0.5 * h + 0.25 * (s.level(q[2][0], q[2][1]) + s.level(q[3][0], q[3][1])), h, h + 0.02 * s.width())

## One piece of a wall, a fence, an aqueduct or a cable, drawn from joint to joint. It leans along its length and stays
## upright across it, so its ends stand plumb and lie flush against the next piece on any slope.
func link(e, out):
 var W: float = s.width()
 var q = e[3]
 var a: Vector3 = q.a[0]
 var b: Vector3 = q.b[0]
 var ha: float = q.ha if q.has("ha") else joint(q.a)
 var hb: float = q.hb if q.has("hb") else joint(q.b)
 var up = (a + b).normalized()
 var tiers = 1
 var low = INF
 for f in [0.0, 0.25, 0.5, 0.75, 1.0]:
  var v = a.lerp(b, f).normalized()
  low = minf(low, s.level(v, g.w.locate(v, q.a[1])) - lerpf(ha, hb, f))
 if q.has("tall"): tiers = clampi(ceili(-low / q.tall + 0.98), 1, 5)
 var size: float = q.size * W
 for tier in tiers:
  var drop_: float = tier * q.get("tall", 0.0)
  var from = a * (g.R + ha - drop_)
  var to = b * (g.R + hb - drop_)
  var run = (to - from) / q.long
  var across = run.cross(up).normalized() if q.axis == 0 else up.cross(run).normalized()
  var tr = Transform3D(Basis(run, up * size, across * size) if q.axis == 0 else Basis(across * size, up * size, run), (from + to) * 0.5)
  if tier == 0:
   e[1] = tr
   out.append(e)
  else: out.append([e[0], tr, e[2]])
 if e[0] == "Cables" or q.has("tall"): return
 var box: AABB = s.meshes[e[0]].get_aabb()
 var deep: float = -box.position.y * q.size
 if -low / W > deep - 0.004 and e[0] != "Fence":
  var from = a * (g.R + ha)
  var to = b * (g.R + hb)
  var thick: float = box.size[2 - q.axis] * size
  var across = (to - from).cross(up).normalized()
  for n in clampi(ceili((-low / W - deep + 0.012) / 0.04), 1, 6):
   out.append(["Plinth", Transform3D(Basis(to - from, up * W, across * (thick + (0.006 + 0.004 * n) * W)), (from + to) * 0.5 - up * (deep - 0.004 + (n + 1) * 0.04) * W), 0])

## A tower or a water house at a joint.
func post(e, out):
 var q = e[3].at
 var h: float = e[3].h if e[3].has("h") else joint(q)
 e[1].origin = q[0] * (g.R + h)
 out.append(e)

## Walls step down a slope in level lengths, each on a footing that reaches the lowest ground beneath it.
const LINE = ["Bulwark_0", "Bulwark_1", "Bulwark_2", "Bulwark_3", "Bulwark_4", "Turret_0", "Turret_1", "Turret_2", "Turret_3", "Turret_4", "Gateway_0", "Gateway_3", "Gateway_4", "City wall", "City tower", "Glazed wall", "Glazed tower", "Town gate"]
func course(e, id, v, out):
 var W: float = s.width()
 var box: AABB = s.meshes[e[0]].get_aabb()
 var big: float = e[1].basis.y.length() / W
 var hx: float = box.size.x * 0.5 * big
 var hz: float = maxf(0.008, box.size.z * 0.5 * big)
 var p = local(v, id)
 var b: Basis = frame(id)[1]
 var ax = Vector2(e[1].basis.x.dot(b.x), e[1].basis.x.dot(b.z)).normalized()
 var az = Vector2(-ax.y, ax.x)
 var lo = INF
 var hi = -INF
 for x in [-1, 0, 1]: for z in [-1, 1]:
  var q = p + ax * hx * x + az * hz * z
  var h = ground(q.x, q.y, id)
  lo = minf(lo, h)
  hi = maxf(hi, h)
 var floor_: float = lerpf(lo, hi, 0.6) if e[0] != "Town gate" and not e[0].begins_with("Gateway_") else ground(p.x, p.y, id)
 e[1].origin = v * (g.R + floor_)
 out.append(e)
 var deep: float = -box.position.y * big
 if (floor_ - lo) / W > deep - 0.004:
  var turn: Basis = e[1].basis.orthonormalized()
  for n in clampi(ceili(((floor_ - lo) / W - deep + 0.012) / 0.04), 1, 6):
   out.append(["Plinth", Transform3D(turn.scaled_local(Vector3((hx + 0.002) * 2.0, 1.0, (hz + 0.003 + 0.002 * n) * 2.0) * W), v * (g.R + floor_ - (deep - 0.004 + (n + 1) * 0.04) * W)), 0])

## Whatever would otherwise hang in the air is let down into the soil, with no slab under it, and gets steps up to a door above
## the path. Only over a real drop, at a quay or a cliff, does stone still fill the gap.
func found(m, extra):
 var e = m[0]
 var id = m[1]
 var q = m[2]
 var W: float = s.width()
 var ax = Vector2(q[2], q[3])
 var az = Vector2(-ax.y, ax.x)
 var p = Vector2(q[0], q[1])
 var low = INF
 # Only what would show at the foot of the walls themselves counts; the bank beyond is the land's own affair.
 var out = 0.006
 for a in [-1, 0, 1]: for c in [-1, 0, 1]:
  if a == 0 and c == 0: continue
  var at = p + ax * (q[4] + out) * a + az * (q[5] + out) * c
  low = minf(low, ground(at.x, at.y, id))
 var gap: float = (q[6] - low) / W
 var b: Basis = frame(id)[1]
 var middle = point(id, p.x, p.y)
 var turn = Basis((b.x * ax.x + b.z * ax.y).normalized(), middle, (b.x * az.x + b.z * az.y).normalized()).orthonormalized()
 # Models reach a little below their own floor.
 var own: float = maxf(0.004, -s.meshes[e[0]].get_aabb().position.y * e[1].basis.y.length() / W - 0.004)
 if gap > own:
  var sink = minf(gap - own + 0.002, 0.022)
  e[1].origin -= middle * sink * W
  own += sink
 if gap > own + 0.03 and s.meshes.has("Plinth"):
  # Courses, each a little wider than the one above, down to the lowest ground.
  var course = 0.04
  for n in clampi(ceili((gap + 0.006) / course), 1, 6):
   var wide = 0.0015 + 0.0025 * n
   var tr = Transform3D(turn.scaled_local(Vector3((q[4] + wide) * 2.0, 1.0, (q[5] + wide) * 2.0) * W), middle * (g.R + q[6] + (0.0006 - (n + 1) * course) * W))
   extra.append(["Plinth", tr, 0 if q[4] > 0.05 else e[2]])
 # The door faces the front of the model.
 var door = p + az * (q[5] + 0.016)
 var step_ = (q[6] - ground(door.x, door.y, id)) / W
 if step_ > 0.006 and step_ < 0.09 and s.meshes.has("Steps"):
  var foot = point(id, (p + az * (q[5] + 0.002)).x, (p + az * (q[5] + 0.002)).y)
  var k = clampf(step_ / 0.03, 0.4, 3.0)
  extra.append(["Steps", Transform3D(turn.scaled_local(Vector3(clampf(q[4] * 18.0, 0.8, 5.0), k, clampf(k, 0.7, 1.6)) * W), foot * (g.R + q[6] + 0.0006 * W)), 1])

func ground(x, z, id): return rest(x, z, id) + (ease_(id, point(id, x, z), read(maps[id], x, z, 0)) if maps.has(id) else 0.0)

func drop(key):
 lists.erase(key)
 for id in plots.keys():
  if not plots[id].has(key): continue
  plots[id].erase(key)
  stale[id] = true
  if plots[id].is_empty(): plots.erase(id)

## Work out one tile's map from its plots. Where two plots meet, the ground runs from one floor to the other.
func bake(id):
 stale.erase(id)
 fresh[id] = true
 stamp += 1
 if not plots.has(id):
  if layer.has(id): free.append(layer[id])
  layer.erase(id)
  maps.erase(id)
  return
 var sum = PackedFloat32Array()
 var high = PackedFloat32Array()
 var most = PackedFloat32Array()
 sum.resize(N * N)
 high.resize(N * N)
 most.resize(N * N)
 var map = PackedFloat32Array()
 map.resize(N * N * 4)
 var cell: float = 2.0 * HALF / N
 # Soil lies a finger below the floor.
 var sunk: float = 0.003 * s.width()
 for key in plots[id]: for q in plots[id][key]:
  var reach: float = Vector2(q[4], q[5]).length() + q[7] + q[8] + cell
  var core: float = q[8]
  var part: int = 2 if q.size() > 11 else 3
  var i0: int = clampi(int((q[0] - reach + HALF) / cell), 0, N - 1)
  var i1: int = clampi(int((q[0] + reach + HALF) / cell), 0, N - 1)
  var j0: int = clampi(int((q[1] - reach + HALF) / cell), 0, N - 1)
  var j1: int = clampi(int((q[1] + reach + HALF) / cell), 0, N - 1)
  for j in range(j0, j1 + 1):
   var dz: float = (j + 0.5) * cell - HALF - q[1]
   for i in range(i0, i1 + 1):
    var dx: float = (i + 0.5) * cell - HALF - q[0]
    var ex: float = absf(dx * q[2] + dz * q[3]) - q[4]
    var ez: float = absf(dz * q[2] - dx * q[3]) - q[5]
    var d: float = maxf(ex, ez) if ex < 0.0 or ez < 0.0 else sqrt(ex * ex + ez * ez)
    if d >= core + q[7]: continue
    var f: float = clampf((d - core) / q[7], 0.0, 1.0)
    var much: float = 1.0 - f * f * (3.0 - 2.0 * f)
    var at: int = j * N + i
    var pull: float = much * much / (1.0 + 1.0 / FULL - much)
    # Under a floor nobody else has a say.
    if part == 3 and d < 0.008: pull *= 30.0
    sum[at] += pull
    var level: float = q[6] - (sunk if part == 3 else 0.0)
    if q.size() > 11: level += clampf(dx * q[2] + dz * q[3], -q[4], q[4]) * q[11]
    high[at] += pull * level
    most[at] = maxf(most[at], much)
    if part == 3: map[at * 4 + 1] = maxf(map[at * 4 + 1], much)
    map[at * 4 + part] = maxf(map[at * 4 + part], 1.0 - smoothstep(-0.004, 0.02, d))
 var wet = s.stream(id)
 for j in N:
  for i in N:
   var at: int = j * N + i
   if most[at] <= 0.0: continue
   var x: float = (i + 0.5) * cell - HALF
   var z: float = (j + 0.5) * cell - HALF
   var v = point(id, x, z)
   # Banks and beds of streams keep the height nature gave them.
   var keep: float = 1.0
   for p in wet: keep = minf(keep, smoothstep(0.012, 0.04, v.distance_to(p[0]) / g.w.spacing - p[1]))
   map[at * 4] = (high[at] / sum[at] - rest(x, z, id)) * most[at] * keep
 maps[id] = map
 if not layer.has(id):
  if free.is_empty(): grow()
  layer[id] = free.pop_back()
 upload(id)

## While a town is built over several frames its new ground is worked out but not yet shown.
var hushed = false
var unsaid = {}
func speak():
 hushed = false
 for id in unsaid: if maps.has(id) and layer.has(id): upload(id)
 unsaid.clear()

## Bake what is waiting, and say which tiles have changed since the last time.
func settle_down():
 for id in stale.keys(): bake(id)
 var out = fresh
 fresh = {}
 return out

func image(map): return Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, map.to_byte_array())

func grow():
 var was = room
 room = maxi(24, room * 2)
 for n in range(room - 1, was - 1, -1): free.append(n)
 var blank = Image.create(N, N, false, Image.FORMAT_RGBAF)
 blank.convert(Image.FORMAT_RGBAH)
 var list: Array[Image] = []
 for n in room: list.append(blank)
 tex = Texture2DArray.new()
 tex.create_from_images(list)
 frame_img = Image.create(room, 2, false, Image.FORMAT_RGBAF)
 frames = ImageTexture.create_from_image(frame_img)
 g.terrain_mat.set_shader_parameter("plot_maps", tex)
 g.terrain_mat.set_shader_parameter("plot_frames", frames)
 g.terrain_mat.set_shader_parameter("plot_half", HALF)
 # The new card is blank, so everything goes on it at once.
 var quiet = hushed
 hushed = false
 for id in layer: if maps.has(id): upload(id)
 hushed = quiet

func upload(id):
 if hushed:
  unsaid[id] = true
  return
 var img = image(maps[id])
 img.convert(Image.FORMAT_RGBAH)
 tex.update_layer(img, layer[id])
 var f = frame(id)
 frame_img.set_pixel(layer[id], 0, Color(f[0].x, f[0].y, f[0].z, 1.0))
 frame_img.set_pixel(layer[id], 1, Color(f[1].x.x, f[1].x.y, f[1].x.z, 1.0))
 frames.update(frame_img)
