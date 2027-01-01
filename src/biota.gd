extends Node3D
## The living ground of another world, as full as the country at home: woods of several kinds of tree with their own
## undergrowth, meadows in flower, herds with their young that wander as they graze, hunters, and the crops, beasts and ores
## that lie in the land, each under the name it has there. Only what the camera is near to stands, and every tile always
## grows the same. main.gd plants one on every living world of another star.
const Aliens = preload("res://src/aliens.gd")
const Kindred = preload("res://src/kindred.gd")
const Legions = preload("res://src/legions.gd")
const Works = preload("res://src/works.gd")
## Beasts of home that answer to another of their kin there.
const LIKE = {"Bison": "Cattle", "Ivory": "Elephant", "Gazelle": "Deer", "Reindeer": "Deer", "Sea turtles": "Pearls", "Lobsters": "Crabs", "Dyes": "Pearls"}
## What a crop is called after: the part of it that people want.
const HARVEST = {"Wheat": "grain", "Barley": "grain", "Rice": "reed", "Corn": "cob", "Potatoes": "root", "Cotton": "floss", "Sugar": "cane", "Tea": "leaf", "Cocoa": "pod", "Coffee": "bean", "Spices": "spice", "Grapes": "berry", "Dates": "fruit", "Bananas": "fruit", "Incense": "resin"}
## How much grows on a tile of each of Aliens.LANDS: [trees, undergrowth, flowers, share of tiles with a band of beasts].
const THICK = [[15, 15, 9, 0.38], [12, 12, 9, 0.36], [2, 12, 16, 0.5], [2, 4, 3, 0.22], [7, 13, 8, 0.34]]
## Beasts stand out among the trees, as the herds do at home.
const GIRTH = 1.5
const NEAR = 6.5
const KEEP = 190
var globe
var wild
var built = {}
var tiles = {}
var bands = []
var queue = []
var fauna = []
var herds = []
var stock = {}
var turn_ = 0
var full = 1.0
## Fields and homesteads round the towns of whoever was born here: {tile: town it feeds}, and what a homestead looks like.
var farms = {}
var house

func plant(g, w, taken, lush):
 globe = g
 wild = w
 built = taken
 full = lush
 name = "Biota"
 fauna = Legions.fauna(w) + Legions.fauna(w, true).slice(0, 6)
 for k in Aliens.LANDS.size(): herds.append(Aliens.herd(w, k))

# ---- names

static func title(w, res):
 if not Works.RES.has(res) or Works.RES[res][0] == "Material" and res not in ["Horses", "Camels"]: return res
 var like = LIKE.get(res, res)
 for k in Legions.FAUNA.size(): if Legions.FAUNA[k][0] == like:
  var s = clampi([1, 1, 2, 3, 3][w.stage] - int((k + int(w.seed)) % 4 == 0), 0, 3)
  return "%s, %s (like %s)" % [Kindred.title(w.seed, 20 + k, s), Legions.FAUNA[k][1], res.to_lower()]
 return "%s%s (like %s)" % [Kindred.title(w.seed, 60 + absi(hash(res)) % 900, 0), HARVEST.get(res, "fruit"), res.to_lower()]

## Who grazes or hunts on a tile, or "".
func dwellers(i): return tiles[i].get_meta("who", "") if tiles.has(i) else ""

# ---- what grows

## A kind of tree, bush or bloom of one sort of country, made once.
func sort(k, what, n):
 var key = [k, what, n]
 if stock.has(key): return stock[key]
 var w = wild
 var h = absi(hash([int(w.seed), key]))
 var under = Aliens.soil(w, k)
 var leaves = [[w.leaf, w.leaf2, w.bloom.lerp(w.leaf, 0.35)], [w.leaf2, w.leaf, w.cold], [w.grass, w.leaf2, w.bloom2], [w.dust.lerp(w.leaf, 0.5), w.open, w.bloom], [w.fen, w.leaf2, w.bloom2.lerp(w.fen, 0.4)]][k]
 var leaf = Aliens.apart(leaves[n % 3], under)
 var bloom = [w.bloom, w.bloom2, w.bloom.lightened(0.3)][(n + h) % 3]
 var m
 match what:
  "tree":
   var size = [0.2, 0.18, 0.15, 0.1, 0.13][k] * [1.15, 0.8, 0.55][n % 3]
   m = Kindred.dawn(h, leaf, bloom, w.bark.lightened(0.2), -1.0, size) if w.stage == 0 else Kindred.flora(h % 9000, leaf, bloom, w.bark.lightened(0.15), -1.0, size, 1.2)
  "under": m = Aliens.tuft(w, k, n)
  "bloom": m = Aliens.plant(w, k, true) if n == 0 else Kindred.dawn(h, leaf.lightened(0.1), bloom, w.bloom2.lightened(0.3), -1.0, 0.06 + 0.02 * n)
  _: m = Kindred.flora(h % 9000, leaf.lightened(0.05), [w.bloom, w.bloom2][h % 2].lightened(0.1), w.bark.lightened(0.3), -1.0, 0.085, 1.3)
 stock[key] = m
 return m

func put(hub, mesh, rows):
 if rows.is_empty(): return null
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_custom_data = true
 mm.use_colors = true
 mm.mesh = mesh
 mm.instance_count = rows.size()
 for j in rows.size():
  mm.set_instance_transform(j, rows[j][0])
  mm.set_instance_custom_data(j, rows[j][1])
  # An alpha of two tells the shader that this lives, and not by our rules.
  mm.set_instance_color(j, Color(1, 1, 1, 2))
 var m = MultiMeshInstance3D.new()
 m.multimesh = mm
 m.material_override = globe.scape.mat
 hub.add_child(m)
 return m

func mark(at, r):
 var site = globe.site_data(at)
 return Color(float(2 * site[0] + 4 * (r.randi() % 16) + 64 * int(at / 2048)), 0.0, float(at % 2048), site[1])

## One thing on the ground near the middle of a tile, or null where it would stand in water or on a wall of rock.
func stand(i, r, far, size, dry = true):
 var w = globe.w
 var q = sqrt(r.randf()) * far
 var a = r.randf() * TAU
 var v = globe.scape.offset(i, sin(a) * q, cos(a) * q)
 var at = w.locate(v, i)
 if w.tiles[at].water or built.has(at) or dry and not globe.scape.ground_ok(v, at, 0.02, 0.9): return null
 return [Transform3D((globe.pose(v) * Basis(Vector3.UP, r.randf() * TAU)).scaled_local(Vector3.ONE * size * globe.cell_scale() * r.randf_range(0.75, 1.3)), v * (globe.R + globe.scape.level(v, at))), mark(at, r)]

func sow(i):
 var w = globe.w
 var t = w.tiles[i]
 var hub = Node3D.new()
 add_child(hub)
 tiles[i] = hub
 if built.has(i) or t.bio in ["Glacier", "Sea ice"] or t.kind == "Volcano": return
 var icy = t.bio in ["Ice", "Ice sheet"]
 var r = RandomNumberGenerator.new()
 r.seed = hash([int(wild.seed), i, "ground"])
 if farms.has(i) and not t.water and t.kind != "Mountains":
  till(hub, i, r)
  return
 if not t.water:
  var k = 4 if icy else Aliens.land_of(t.bio)
  var thin = (0.22 if icy else 1.0) * (0.3 if t.kind == "Mountains" else 1.0) * full * (1.0 if wild.get("whole", false) else 0.8)
  if not t.res or Works.RES.get(t.res, [""])[0] != "Plant":
   for e in [["tree", THICK[k][0], 3, 0.52], ["under", THICK[k][1], 2, 0.54], ["bloom", THICK[k][2], 3, 0.5]]:
    var rows = {}
    for j in roundi(e[1] * thin):
     var spot_ = stand(i, r, e[3], 1.0)
     if spot_ == null: continue
     # Each country has patches where one of its kinds is at home.
     var n = (i + j if r.randf() < 0.45 else i) % e[2]
     if not rows.has(n): rows[n] = []
     rows[n].append(spot_)
    for n in rows: put(hub, sort(k, e[0], n), rows[n])
 if t.res: lay(hub, i, t, r)
 elif not t.water and t.kind != "Mountains" and not (icy and r.randf() < 0.6) and r.randf() < THICK[Aliens.land_of(t.bio)][3]: roam(hub, i, r)

## Two crops in rows that follow one another across the tile, with homesteads in the style of the town between them.
func till(hub, i, r):
 var w = globe.w
 var yaw = r.randf() * TAU
 var k = Aliens.land_of(w.tiles[i].bio)
 var rows = [[], []]
 for x in 9: for z in 9:
  var at2 = Vector2((x - 4) * 0.105, (z - 4) * 0.095)
  if at2.length() > 0.43 or absf(at2.x) < 0.02: continue
  var v = globe.scape.offset(i, at2.x, at2.y, yaw)
  var at = w.locate(v, i)
  if w.tiles[at].water or built.has(at) or not globe.scape.ground_ok(v, at, 0.02, 0.9): continue
  rows[int(x > 4)].append([Transform3D((globe.pose(v) * Basis(Vector3.UP, yaw)).scaled_local(Vector3.ONE * 0.78 * globe.cell_scale() * r.randf_range(0.9, 1.1)), v * (globe.R + globe.scape.level(v, at))), mark(at, r)])
 for n in 2: put(hub, sort(k, "crop", 1000 + n + 2 * (i % 2)), rows[n])
 for n in 2:
  var v = globe.scape.offset(i, 0.0, [-0.27, 0.2][n], yaw)
  var at = w.locate(v, i)
  if w.tiles[at].water or not house.is_valid() or not globe.scape.ground_ok(v, at, 0.03, 0.9): continue
  var home = house.call()
  home.transform = Transform3D((globe.pose(v) * Basis(Vector3.UP, r.randf() * TAU)).scaled_local(Vector3.ONE * w.spacing * globe.R * [0.24, 0.17][n]), v * (globe.R + globe.scape.level(v, at)))
  hub.add_child(home)

## What the land holds: a field of the crop, a herd of the beast, or the ore as it lies at home.
func lay(hub, i, t, r):
 var kind = Works.RES.get(t.res, ["Material"])[0]
 if kind == "Plant":
  var rows = []
  for j in roundi(26 * minf(1.0, full)):
   var s = stand(i, r, 0.46, 1.0)
   if s: rows.append(s)
  put(hub, sort(Aliens.land_of(t.bio), "crop", absi(hash(t.res)) % 999), rows)
  return
 var like = LIKE.get(t.res, t.res)
 var beast = fauna.filter(func(e): return e.like == like)
 if beast:
  band(hub, i, r, beast[0].mesh, beast[0].size * 4.0, 2 if t.res == "Whales" else 6, beast[0].name, t.water)
  return
 if t.water: return
 var out = []
 globe.scape.deposit(i, t, t.res, out)
 var kinds = {}
 for e in out:
  if not globe.scape.meshes.has(e[0]): continue
  if not kinds.has(e[0]): kinds[e[0]] = []
  kinds[e[0]].append([e[1], i, 0, 0.0])
 for k in kinds: hub.add_child(globe.scape.swarm(k, kinds[k], globe.scape.mat))

func roam(hub, i, r):
 if globe.w.tiles[i].river >= 0: return
 var fit = fauna.filter(func(e): return e.where != "sea" and Legions.suits(globe.w, i, e.where))
 var k = Aliens.land_of(globe.w.tiles[i].bio)
 if fit and r.randf() < 0.6:
  var e = fit[r.randi() % fit.size()]
  band(hub, i, r, e.mesh, e.size * 4.0, 2 if "hunter" in e.call or "stalker" in e.call or "thunder" in e.call else 4 + r.randi() % 3, e.name)
 elif herds[k]:
  var e = herds[k][r.randi() % herds[k].size()]
  band(hub, i, r, e[1], e[2] * 4.0, 2 if e[2] > 0.42 else 4, e[0])

## A band keeps to a ring round the middle of its tile and walks along it, the young close behind the grown.
func band(hub, i, r, mesh, size, n, who, wet = false):
 var rows = []
 var walk = []
 var ring = r.randf_range(0.16, 0.26)
 var from = r.randf() * TAU
 for j in n:
  var young = j % 3 == 2
  walk.append([from + j * (0.5 + 0.2 * r.randf()) * 0.2 / ring, ring + r.randf_range(-0.07, 0.07), size * GIRTH * globe.cell_scale() * (0.52 if young else r.randf_range(0.9, 1.1)), 0.0, 0.0])
  rows.append([Transform3D.IDENTITY, mark(i, r)])
 var m = put(hub, mesh, rows)
 hub.set_meta("who", who)
 var b = {"mm": m.multimesh, "at": i, "walk": walk, "wet": wet, "pace": r.randf_range(0.035, 0.06) * (1.0 if r.randf() < 0.5 else -1.0) * (1.4 if wet else 1.0), "hub": hub, "next": 0}
 for j in n:
  lift(b, j)
  walk[j][3] = walk[j][4]
 bands.append(b)
 step(b, 0.0)

func where(b, j, a): return globe.scape.offset(b.at, sin(a) * b.walk[j][1], cos(a) * b.walk[j][1])
## The height of the ground a little ahead of a beast, which it then walks up or down to.
func lift(b, j):
 var v = where(b, j, b.walk[j][0])
 var at = globe.w.locate(v, b.at)
 b.walk[j][4] = maxf(0.0, globe.water_top(v, at)) + 0.003 if b.wet else maxf(0.0, globe.scape.level(v, at))

func step(b, delta):
 for j in b.walk.size():
  var e = b.walk[j]
  e[0] += b.pace / e[1] * delta
  e[3] = move_toward(e[3], e[4], 0.02 * delta)
  var v = where(b, j, e[0])
  var on = globe.scape.offset(b.at, sin(e[0]) * e[1] + cos(e[0]) * 0.02 * signf(b.pace), cos(e[0]) * e[1] - sin(e[0]) * 0.02 * signf(b.pace))
  var ahead = (on - v).normalized()
  var basis_ = Basis(v.cross(ahead).normalized(), v, ahead)
  b.mm.set_instance_transform(j, Transform3D(basis_.scaled_local(Vector3.ONE * e[2]), v * (globe.R + e[3])))

# ---- what stands now

func _process(delta):
 if not globe or not globe.visible: return
 visible = globe.range_now < NEAR
 if not visible: return
 turn_ += 1
 if turn_ % 12 == 1: survey()
 # A few tiles a frame, the nearest first, so that flying over the land never halts.
 var stop = Time.get_ticks_msec() + 7
 while queue and Time.get_ticks_msec() < stop:
  var i = queue.pop_front()
  if not tiles.has(i): sow(i)
 if bands.is_empty(): return
 for b in bands: if b.hub.visible: step(b, minf(delta, 0.1))
 for n in 3:
  var b = bands[(turn_ * 3 + n) % bands.size()]
  if b.hub.visible:
   b.next = (b.next + 1) % b.walk.size()
   lift(b, b.next)

func survey():
 var eye = global_transform.affine_inverse() * globe.cam.global_position
 var mid = (global_basis.inverse() * Vector3.BACK).normalized()
 mid = mid.lerp(eye.normalized(), 0.35).normalized()
 var w = globe.w
 var far = cos(w.spacing * (3.4 + 1.5 * globe.range_now))
 var near = []
 for i in w.tiles.size():
  var d = w.tiles[i].p.dot(mid)
  if d > far: near.append([d, i])
  elif tiles.has(i): tiles[i].visible = false
 near.sort_custom(func(a, b): return a[0] > b[0])
 queue = []
 for e in near.slice(0, KEEP):
  if tiles.has(e[1]): tiles[e[1]].visible = true
  else: queue.append(e[1])
 if tiles.size() > KEEP * 2:
  for i in tiles.keys(): if not tiles[i].visible:
   tiles[i].queue_free()
   tiles.erase(i)
  bands = bands.filter(func(b): return is_instance_valid(b.hub) and not b.hub.is_queued_for_deletion())
