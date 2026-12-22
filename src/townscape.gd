extends Node3D
## Everything people build, the deposits they work and the animals around them, set piece by piece on
## the real terrain. Each house, furrow, pylon and grazing cow samples the ground beneath it, so a farm
## follows its slope and a city wraps its hills. Lists are cached per tile and rebuilt only on change.
const Works = preload("res://src/works.gd")
const Wildlife = preload("res://src/wildlife.gd")
const Almanac = preload("res://src/almanac.gd")
const Geology = preload("res://src/planet.gd").Geology
const GOLDEN = 2.399963

var g
var meshes = {}
var heights = {}
var mat = ShaderMaterial.new()
var walk_mat
var lone_mat
var road_mat = ShaderMaterial.new()
var cache = {}
var pads = {}
var pad_img
var pad_tex
var bare = {}
var towns = {}
var streams = {}
var group = Node3D.new()
var paths = MeshInstance3D.new()
var herds = Node3D.new()
var axis = Vector3.ZERO
var band = -1
var stamp = 0
var road_stamp = ""
var shown = {}
var moving = []

func setup(globe):
 g = globe
 mat.shader = preload("res://art/works.gdshader")
 mat.set_shader_parameter("gait", 0.0)
 walk_mat = mat.duplicate()
 walk_mat.set_shader_parameter("gait", 1.0)
 lone_mat = mat.duplicate()
 lone_mat.set_shader_parameter("lone", 1.0)
 road_mat.shader = preload("res://art/road.gdshader")
 for pack in [preload("res://art/works.glb"), preload("res://art/wonders.glb"), preload("res://art/naturals.glb"), preload("res://art/beasts.glb")]:
  var scene = pack.instantiate()
  for m in scene.get_children():
   if m is MeshInstance3D:
    var k = str(m.name)
    # An animal and a deposit can share a name with a building, so animals keep their own drawer.
    if pack.resource_path.ends_with("beasts.glb"): k = "~" + k
    meshes[k] = m.mesh
    heights[k] = m.mesh.get_aabb().end.y
  scene.free()
 add_child(paths)
 paths.material_override = road_mat
 paths.cast_shadow = 0
 add_child(group)
 add_child(herds)

func materials(): return [mat, walk_mat, lone_mat, road_mat]

func reset():
 cache.clear()
 pads.clear()
 bare.clear()
 towns.clear()
 streams.clear()
 shown.clear()
 moving.clear()
 band = -1
 road_stamp = ""
 pad_img = null

# Geometry -------------------------------------------------------------------------------------

func width(): return g.R * g.w.spacing

func offset(id, x, z, yaw = 0.0):
 var t = g.w.tiles[id]
 var b = g.pose(t.p) * Basis(Vector3.UP, yaw)
 return (t.p + (b.x * x + b.z * z) * g.w.spacing).normalized()

## 1 at a tile's centre, 0 on its rim: the same measure the terrain mesh carries in UV2.
func depth(v, id):
 var t = g.w.tiles[id]
 var d = v / maxf(0.2, v.dot(t.p)) - t.p
 var out = 0.0
 for k in t.corners.size():
  var a = t.corners[k] / t.corners[k].dot(t.p) - t.p
  var b = t.corners[k - 1] / t.corners[k - 1].dot(t.p) - t.p
  var n = (b - a).cross(t.p)
  var span = n.dot(a)
  if absf(span) > 1e-9: out = maxf(out, n.dot(d) / span)
 return 1.0 - out

func level(v, id):
 var h = g.w.landscape(v, id)[0]
 if pads.has(id): h = lerpf(h, pads[id][0], smoothstep(0.12, 0.5, depth(v, id)) * pads[id][1])
 return h

func spot(v, id, yaw = 0.0, size = 1.0, sink = 0.0, tilt = 0.0):
 var h = level(v, id)
 var b = g.pose(v)
 if tilt > 0.0:
  var e = 0.03
  var n = (b.y - b.x * (level((v + b.x * e * g.w.spacing).normalized(), id) - h) / (e * width()) * tilt - b.z * (level((v + b.z * e * g.w.spacing).normalized(), id) - h) / (e * width()) * tilt).normalized()
  var x = b.x.slide(n).normalized()
  b = Basis(x, n, x.cross(n))
 b = b * Basis(Vector3.UP, yaw)
 return Transform3D(b.scaled_local(Vector3.ONE * size * width()), v * (g.R + h - sink * width()))

func yaw_to(from, to):
 var b = g.pose(from)
 var d = to - from
 return atan2(d.dot(b.x), d.dot(b.z))

func slope(v, id):
 var b = g.pose(v)
 var e = 0.05
 var h = level(v, id)
 return maxf(absf(level((v + b.x * e * g.w.spacing).normalized(), id) - h), absf(level((v + b.z * e * g.w.spacing).normalized(), id) - h)) / (e * width())

## River course through a tile as sampled points with a half width, all in tile widths.
func stream(id):
 if streams.has(id): return streams[id]
 var w = g.w
 var out = []
 for i in [id] + w.tiles[id].adj:
  var t = w.tiles[i]
  if t.river < 0 or (i != id and t.river != id): continue
  var q = w.tiles[t.river]
  for k in 13:
   var f = k / 12.0
   out.append([w.river_at(i, f)[0], Geology.channel_width(t, q, f)])
 streams[id] = out
 return out

func dry(v, id, margin):
 for p in stream(id):
  if v.distance_to(p[0]) / g.w.spacing < p[1] + margin: return false
 return true

func ground_ok(v, id, margin = 0.04, steep = 0.55):
 return level(v, id) > 0.012 and dry(v, id, margin) and slope(v, id) < steep

func rand(id, k): return fposmod(sin(float(id) * 12.9898 + float(k) * 78.233) * 43758.5453, 1.0)

func climate(t):
 if t.heat < 0.3: return "cold"
 if t.bio in ["Desert", "Savannah", "Steppe"] and t.heat > 0.45: return "dry"
 if t.bio in ["Wetland", "Marsh", "Bog", "Swamp", "Jungle", "Mangroves", "Monsoon forest"]: return "wet"
 return "wood"

# Building the land ----------------------------------------------------------------------------

## Working buildings are drawn a little over scale so they hold their own beside mature trees.
const LARGE = ["Farmhouse", "Barn", "Silo", "Haystack", "Villa", "Ranch", "Kiosk", "Adit", "Headframe", "Spoil", "Blocks", "Sawmill shed", "Logs", "Stump", "Lodge cabin", "Pumpjack", "Derrick", "Tank", "Coal plant", "Nuclear plant", "Geothermal plant", "Windmill", "Turbine", "Trawler", "Skiff", "Net buoys", "Fish", "Whales", "Pearls", "Pylon"]
func put(out, k, tr, near = 0):
 if k in LARGE: tr.basis = tr.basis.scaled_local(Vector3.ONE * 1.35)
 out.append([k, tr, near])

func age_of(id): return 0 if id < 0 else (g.sim.players[id].age if id < g.sim.players.size() else g.sim.p.age)

## Levelled ground under the great works. The terrain shader reads the same table.
func write_pads(dirty):
 var w = g.w
 var rows = int(ceil(w.tiles.size() / 64.0))
 if pad_img == null:
  pad_img = Image.create(64, rows, false, Image.FORMAT_RGBAF)
  pad_tex = ImageTexture.create_from_image(pad_img)
  g.terrain_mat.set_shader_parameter("pads", pad_tex)
  for i in w.tiles.size(): pad_img.set_pixel(i % 64, i / 64, Color(0, 0, 0, mark_of(i)))
 for i in dirty:
  var p = pads.get(i, [0.0, 0.0])
  pad_img.set_pixel(i % 64, i / 64, Color(p[0], p[1], towns.get(i, 0.0), mark_of(i)))
 pad_tex.update(pad_img)

## Which landmark's ground a tile wears, plus 32 while a finer copy of its terrain is on show.
func mark_of(i): return maxf(0.0, g.w.tiles[i].get("natural_id", -1) + 1.0) + 32.0 * int(g.fine_tiles.has(i))

func stamp_mark(i):
 var c = pad_img.get_pixel(i % 64, i / 64)
 c.a = mark_of(i)
 pad_img.set_pixel(i % 64, i / 64, c)

func pad_for(id, t, town):
 var k = t.improvement
 var firm = 0.0
 if t.get("wonder", "") and t.wonder not in ["Great Wall", "Hoover Dam"]: firm = 0.97
 elif town: firm = 0.72
 elif k in ["Fort", "Quarry", "Coal plant", "Gas plant", "Oil plant", "Nuclear plant", "Geothermal plant"]: firm = 0.92
 elif k in ["Farm", "Plantation"]: firm = 0.3
 elif k: firm = 0.45
 if firm == 0.0 or t.water or stream(id).size() > 0 and firm > 0.8 and not t.get("wonder", ""): return null
 var mean = 0.0
 for j in 7: mean += g.w.landscape(offset(id, 0.17 * sin(j * TAU / 6.0) * int(j > 0), 0.17 * cos(j * TAU / 6.0) * int(j > 0)), id)[0]
 var h = maxf(mean / 7.0, 0.034)
 if stream(id).size(): h = maxf(0.03, minf(h, g.w.landscape(t.p, id)[0] + 0.02))
 return [h, firm]

func refresh():
 if not g.w: return
 if g.title:
  group.visible = false
  herds.visible = false
  paths.visible = false
  return
 group.visible = true
 herds.visible = true
 paths.visible = true
 if pad_img == null: write_pads([])
 var sim = g.sim
 var w = g.w
 var changed = false
 # Which tiles each city's built-up area covers, and how strongly.
 var sprawl = {}
 var hosts = {}
 # City states are towns like any other, built in the way of their country and age.
 for post in sim.posts:
  if post.type != "Envoy" or post.at in hosts or not sim.p.seen.has(post.at): continue
  var age = sim.p.age
  hosts[post.at] = {"at": post.at, "owner": post.id, "pop": 7 + 2 * age, "built": ["City walls", "Market", "Temple"] if age > 2 else [], "urban": []}
  sprawl[post.at] = 0.8
 for c in sim.cities:
  if not sim.p.seen.has(c.at): continue
  hosts[c.at] = c
  for i in c.get("urban", []): hosts[i] = c
  var r = Works.reach(sim, c) * (1.0 if sim.stage(c) > 0 else 0.4)
  for i in Works.cores(c):
   sprawl[i] = 1.0
   for j in w.tiles[i].adj:
    if not w.tiles[j].water: sprawl[j] = maxf(sprawl.get(j, 0.0), clampf((r - 0.42) * 0.72, 0.0, 0.8))
 var dirty = []
 for i in w.tiles.size():
  var t = w.tiles[i]
  if not sim.p.seen.has(i): continue
  var res = sim.shown_res(t) if not t.cooldown else ""
  var site = t.get("wonder", "") + t.get("building", "")
  if t.get("natural_id", 0) > 0: site += t.natural
  var season = Almanac.season(sim.turn, t.p.y) if t.improvement in ["Farm", "Plantation"] else 0
  var sig = "" if not (t.improvement or res or site or t.get("road", "") or sprawl.has(i)) else "%s|%s|%s|%s|%.2f|%d|%d" % [t.improvement, res, site, t.owner, sprawl.get(i, 0.0), season, age_of(t.owner)]
  var c = hosts.get(i, null) if i in hosts and hosts[i].at == i else null
  if c: sig += "|%d|%d|%s|%d|%s|%s" % [c.pop, sim.stage(c), c.built.size(), c.get("urban", []).size(), str(c.get("sites", {}).size()), str(c.get("planetary", false))]
  if not cache.has(i) and sig == "": continue
  if cache.has(i) and cache[i][0] == sig: continue
  changed = true
  dirty.append(i)
  cache[i] = [sig, []]
  pads.erase(i)
  bare.erase(i)
  towns.erase(i)
  if sprawl.has(i): towns[i] = sprawl[i] * (0.4 if i in hosts and sim.stage(hosts[i]) == 0 else 1.0)
  var pad = pad_for(i, t, i in hosts and sim.stage(hosts[i]) > 0)
  if pad: pads[i] = pad
  if not t.water: g.surface_heights[i] = maxf(0.005, level(t.p, i))
 if dirty:
  # Towns reach over their neighbours, so a change anywhere nearby redraws them.
  for c in sim.cities:
   if cache.has(c.at) and c.at not in dirty and Works.cores(c).any(func(i): return w.tiles[i].adj.any(func(j): return j in dirty)): dirty.append(c.at)
  for i in dirty:
   var out = []
   if cache[i][0] != "": compose(i, out, hosts, sprawl)
   cache[i][1] = out
  write_pads(dirty)
  g.grove_band = -1
 changed = lay_roads(hosts) or changed
 if changed or band < 0: stream_in(true)
 stock()

func compose(i, out, hosts, sprawl):
 var sim = g.sim
 var t = g.w.tiles[i]
 var res = sim.shown_res(t) if not t.cooldown else ""
 if hosts.has(i):
  bare[i] = 1.0
  if hosts[i].at == i: town(hosts[i], out)
  return
 if t.get("natural_id", 0) > 0: landmark(i, t, out)
 if t.get("wonder", ""):
  wonder(i, t.wonder, out)
  return
 if t.improvement: infrastructure(i, t, res, out)
 elif res: deposit(i, t, res, out)
 if t.get("building", ""):
  var v = offset(i, 0.0, 0.0) if t.improvement not in ["Farm", "Plantation", "Pasture"] else offset(i, 0.2, 0.12, rand(i, 4) * TAU)
  put(out, model_for(t.building, t.owner), spot(v, i, rand(i, 9) * TAU, 1.5))

## Natural wonders whose overhangs, towers and falling water no height field can hold.
func landmark(i, t, out):
 var w = g.w
 match t.natural_id:
  1:
   if i != t.wonder_center or t.river < 0: return
   # The curtain stands where the river drops, square to its course.
   var q = w.tiles[t.river]
   var pts = stream(i).filter(func(p): return true)
   var f = 0.5
   var v = w.river_at(i, f)[0]
   var up = w.river_at(i, 0.2)[0]
   var down = w.river_at(i, 0.85)[0]
   var low = g.w.landscape(down, w.locate(down, i))[0]
   var high = maxf(g.w.landscape(up, i)[0], low + 0.1)
   var tr = Transform3D((g.pose(v) * Basis(Vector3.UP, yaw_to(up, down))).scaled_local(Vector3(0.62, (high - low + 0.02) / (0.2 * width()), 0.8) * width()), v * (g.R + low + 0.005))
   put(out, "Victoria Falls", tr)
  5: bare[i] = 0.97
  6:
   # Old growth: giants in loose company, their crowns well clear of the ordinary forest.
   for j in 26:
    var a = j * GOLDEN + rand(i, 2) * TAU
    var r = 0.5 * sqrt((j + 0.5) / 26.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if depth(v, i) > 0.04 and ground_ok(v, i, 0.05, 1.4): put(out, "Redwood_%d" % (j % 3), spot(v, i, a, 0.82 + 0.4 * rand(i, j)))
  8:
   bare[i] = 0.82
   put(out, "Uluru", spot(t.p, i, rand(i, 1) * TAU, 1.08))
  10:
   bare[i] = 0.9
   var dir = Vector3.ZERO
   for j in t.adj: if w.tiles[j].water: dir += w.tiles[j].p - t.p
   put(out, "Giant's Causeway", spot((t.p + dir.normalized() * 0.1 * w.spacing).normalized(), i, yaw_to(t.p, t.p + dir), 1.12, 0.01))
  11:
   bare[i] = 0.8
   for j in 3: put(out, "Geyser", spot(offset(i, sin(j * 2.2 + i) * 0.36, cos(j * 2.2 + i) * 0.36), i, j, 0.8 + 0.3 * rand(i, j)))
  12: put(out, "Ha Long Bay", afloat(t.p, rand(i, 1) * TAU, 1.12))
  13:
   bare[i] = 0.7
   put(out, "Zhangjiajie Pillars", spot(t.p, i, rand(i, 1) * TAU, 1.12, 0.02))
  14:
   bare[i] = 0.75
   put(out, "Delicate Arch", spot(t.p, i, rand(i, 1) * TAU, 1.1))

## Buildings with a look of their own. The rest borrow a close relation.
const LOOKS = {"Nilometer": "Temple", "Ballcourt": "Pyramid shrine", "Basilikoi": "Museum", "Caravanserai": "Market", "Kurgan": "Sacred site", "Terrace farm": "Granary", "Imperial academy": "Pagoda", "Heiau": "Sacred site", "Mead hall": "House_cold_1", "Pairidaeza": "Garden", "Torii gate": "Pagoda", "Chinampa": "Garden", "Iron forge": "Forge", "Forum": "Courthouse", "Ger camp": "Ger", "Playhouse": "Theater", "Ikanda": "Barracks", "Salon": "Museum", "City walls": "", "Sawmill": "Sawmill shed", "Manor": "Villa", "Guild hall": "Workshop", "Electronics plant": "Laboratory", "Research lab": "Laboratory", "Quantum lab": "Fusion plant", "Arcology": "Arc_0"}
func model_for(k, owner = -1):
 if k == "Temple" and owner >= 0:
  var civ = g.sim.CIVS[g.sim.players[owner].civ][0]
  if civ in ["Han", "China", "Japan"]: return "Pagoda"
  if civ in ["Aztec", "Aztecs", "Maya", "Inca"]: return "Pyramid shrine"
  if civ == "Maurya": return "Stupa"
 return LOOKS.get(k, k)

func wonder(i, k, out):
 var w = g.w
 var t = w.tiles[i]
 bare[i] = 0.86
 if k == "Great Wall":
  great_wall(i, out)
  return
 var yaw = rand(i, 3) * TAU
 var shift = Vector2.ZERO
 var size = 0.98
 var sea = t.adj.filter(func(j): return w.tiles[j].water)
 if sea:
  # Turn the front, and a coastal wonder's plinth, toward open water.
  var dir = Vector3.ZERO
  for j in sea: dir += w.tiles[j].p - t.p
  if dir.length() > 0.001:
   yaw = yaw_to(t.p, t.p + dir)
   if k in ["Colossus", "Great Lighthouse", "Statue of Liberty", "Moai"]: shift = Vector2(sin(yaw), cos(yaw)) * 0.1
 var v = offset(i, shift.x, shift.y)
 if k == "Hoover Dam" and stream(i).size():
  var next = w.tiles[t.river].p if t.river >= 0 else t.p
  yaw = yaw_to(t.p, next)
 elif stream(i).size():
  var best = -1.0
  for j in 12:
   var u = offset(i, sin(j * TAU / 12.0) * 0.2, cos(j * TAU / 12.0) * 0.2)
   var gap = 9.0
   for p in stream(i): gap = minf(gap, u.distance_to(p[0]) / w.spacing - p[1])
   if gap > best:
    best = gap
    v = u
  size = clampf(best * 2.5, 0.52, 0.8)
 if k == "Machu Picchu":
  var peak = t.adj.filter(func(j): return w.tiles[j].kind == "Mountains")
  if peak: yaw = yaw_to(t.p, w.tiles[peak[0]].p) + PI
 put(out, k, spot(v, i, yaw, size))

## The wall climbs from one side of its tile to the other along the highest ground.
func great_wall(i, out):
 var w = g.w
 var t = w.tiles[i]
 var top = t.adj.duplicate()
 top.sort_custom(func(a, b): return w.tiles[a].height > w.tiles[b].height)
 var a = top[0]
 var b = top[0]
 for j in t.adj: if w.tiles[j].p.distance_to(w.tiles[a].p) > w.tiles[b].p.distance_to(w.tiles[a].p): b = j
 var start = t.p.lerp(w.tiles[a].p, 0.52)
 var end = t.p.lerp(w.tiles[b].p, 0.52)
 var side = (end - start).cross(t.p).normalized() * w.spacing
 var points = []
 for k in 45:
  var f = k / 44.0
  points.append((start.lerp(end, f) + side * (0.13 * sin(f * 9.0 + i) + 0.05 * sin(f * 21.0))).normalized())
 for k in 44:
  var v = points[k].lerp(points[k + 1], 0.5).normalized()
  var tr = spot(v, i, yaw_to(points[k], points[k + 1]), 0.62)
  var rise = level(points[k + 1], i) - level(points[k], i)
  tr.basis = tr.basis * Basis(Vector3.RIGHT, -atan2(rise, points[k].distance_to(points[k + 1]) * g.R))
  tr.basis = tr.basis.scaled_local(Vector3(1.0, 1.0, points[k].distance_to(points[k + 1]) / w.spacing / 0.062 * 1.12))
  put(out, "Wall span", tr)
  if k % 11 == 5: put(out, "Great Wall", spot(v, i, yaw_to(points[k], points[k + 1]), 0.85))

## Crop choice follows the deposit, then climate, then varies by field.
func crop_for(t, res, n):
 if meshes.has(res) and res in ["Wheat", "Rice", "Corn", "Barley", "Potatoes", "Grapes", "Cotton", "Sugar", "Spices", "Coffee", "Dates", "Tea", "Cocoa"]: return res
 var bag = ["Wheat", "Greens", "Barley", "Wheat", "Corn"]
 if t.heat < 0.36: bag = ["Barley", "Potatoes", "Greens", "Barley"]
 elif t.heat > 0.72 and t.wet > 0.5: bag = ["Rice", "Rice", "Greens", "Corn"]
 elif t.heat > 0.66: bag = ["Corn", "Greens", "Wheat"]
 return bag[n % bag.size()]

func farm(i, t, res, out, crops):
 var turn = rand(i, 1) * PI
 var season = Almanac.season(g.sim.turn, t.p.y)
 var short = 0.35 if season == 3 and t.heat < 0.6 else (0.62 if season == 0 and t.heat < 0.6 else 1.0)
 var yard = Vector2(0.245, 0.0).rotated(rand(i, 2) * TAU)
 bare[i] = 0.88
 for a in range(-3, 4):
  for b in range(-5, 6):
   var x = a * 0.118
   var z = b * 0.08
   if Vector2(x, z).distance_to(yard) < 0.115: continue
   var v = offset(i, x, z, turn)
   if depth(v, i) < 0.16 + 0.07 * rand(i, a * 13 + b): continue
   if not ground_ok(v, i, 0.045, 0.62): continue
   var lot = int(floor((a + 3) / 3.0)) * 4 + int(floor((b + 5) / 3.0))
   if not crops and rand(i, lot + 40) < 0.12: continue
   var k = crop_for(t, res, int(rand(i, lot) * 17.0))
   var tr = spot(v, i, turn, 1.0, 0.0, 1.0)
   if not crops: tr.basis = tr.basis.scaled_local(Vector3(1.0, 1.35 * short, 1.0))
   else: tr.basis = tr.basis.scaled_local(Vector3(1.0, 1.25, 1.0))
   if k == "Rice": put(out, "Paddy", spot(v, i, turn, 1.0, 0.0, 1.0), 1)
   put(out, k, tr, 1)
   # Hedges and fences part the fields.
   if (b + 5) % 3 == 0 and a % 2 == 0: put(out, "Hedge" if t.wet > 0.4 else "Fence", spot(offset(i, x + 0.03, z - 0.041, turn), i, turn, 1.0, 0.0, 1.0), 1)
 var centre = offset(i, yard.x, yard.y, turn)
 var style = climate(t)
 if level(centre, i) < 0.014 or not dry(centre, i, 0.05): centre = offset(i, -yard.x, -yard.y, turn)
 var pieces = [["Farmhouse" if style == "wood" else "House_%s_%d" % [style, i % 3], 0.0, 0.0, 1.35], ["Barn", 0.075, 0.02, 1.3], ["Haystack", 0.03, 0.062, 1.2], ["Haystack", 0.055, 0.075, 1.0], ["Kiosk", -0.055, 0.03, 0.9]]
 if crops: pieces = [["Villa", 0.0, 0.0, 1.25], ["Barn", 0.085, 0.02, 1.1], ["House_%s_%d" % [style, i % 3], -0.06, 0.05, 1.0]]
 if age_of(t.owner) >= 7: pieces.append(["Silo", 0.1, -0.03, 1.2])
 for p in pieces:
  var v = (centre + (g.pose(centre) * Basis(Vector3.UP, turn) * Vector3(p[1], 0, p[2])) * g.w.spacing).normalized()
  if ground_ok(v, i, 0.03, 0.8): put(out, p[0], spot(v, i, turn + PI * 0.5 * int(rand(i, p[1] * 90) * 4), p[3]))

func ring_fence(i, r, out, centre = Vector2.ZERO):
 var n = maxi(8, int(TAU * r / 0.07))
 for k in n:
  if k == 0: continue
  var a = TAU * k / n
  var v = offset(i, centre.x + sin(a) * r, centre.y + cos(a) * r)
  if ground_ok(v, i, 0.02, 0.9): put(out, "Fence", spot(v, i, a, 1.16, 0.0, 0.6), 1)

func herd(i, k, n, r, out, size = 1.0, centre = Vector2.ZERO):
 for j in n:
  var a = j * GOLDEN + rand(i, j) * 2.0
  var q = r * sqrt((j + 0.6) / n)
  var v = offset(i, centre.x + sin(a) * q, centre.y + cos(a) * q)
  if ground_ok(v, i, 0.02, 0.8): put(out, "~" + k, spot(v, i, rand(i, j + 60) * TAU, scale_of(k) * size * (0.86 + 0.22 * rand(i, j + 7)), 0.0, 0.7), 1)

## Animals are drawn larger than life, small ones most of all, so a herd reads from the air.
func scale_of(k):
 var h = heights.get("~" + k, 0.012)
 return 5.2 * pow(0.014 / maxf(0.004, h), 0.5)

func scatter(i, k, n, r0, r1, size, out, near = 0, tilt = 0.4):
 for j in n:
  var a = j * GOLDEN + rand(i, 5) * TAU
  var q = lerpf(r0, r1, rand(i, j + 21))
  var v = offset(i, sin(a) * q, cos(a) * q)
  if ground_ok(v, i, 0.02, 0.9): put(out, k, spot(v, i, rand(i, j + 33) * TAU, size * (0.85 + 0.3 * rand(i, j + 44)), 0.0, tilt), near)

func uphill(i):
 var best = 0.0
 var top = -9.0
 for k in 12:
  var h = level(offset(i, sin(k * TAU / 12.0) * 0.27, cos(k * TAU / 12.0) * 0.27), i)
  if h > top:
   top = h
   best = k * TAU / 12.0
 return best

func infrastructure(i, t, res, out):
 var w = g.w
 var k = t.improvement
 var yaw = rand(i, 1) * TAU
 match k:
  "Farm": farm(i, t, res, out, false)
  "Plantation": farm(i, t, res, out, true)
  "Pasture":
   bare[i] = 0.74
   var animal = {"Sheep": "Sheep", "Horses": "Horse"}.get(res, "Cow")
   var c = Vector2(0.03, 0.02)
   ring_fence(i, 0.255, out, c)
   herd(i, animal, 9, 0.21, out, 1.0, c)
   var v = offset(i, 0.1, -0.31, 0.0)
   if ground_ok(v, i, 0.03, 0.9): put(out, "Ranch", spot(v, i, 0.2, 1.4))
   scatter(i, "Haystack", 3, 0.28, 0.33, 1.1, out)
  "Mine":
   bare[i] = 0.6
   var a = uphill(i)
   put(out, "Adit", spot(offset(i, sin(a) * 0.19, cos(a) * 0.19), i, a + PI, 1.7, 0.012))
   put(out, "Headframe", spot(offset(i, sin(a + 2.3) * 0.1, cos(a + 2.3) * 0.1), i, a + 0.6, 1.5))
   put(out, "Spoil", spot(offset(i, sin(a - 2.0) * 0.18, cos(a - 2.0) * 0.18), i, a, 1.7, 0.004, 1.0))
   put(out, "Spoil", spot(offset(i, sin(a + 3.2) * 0.23, cos(a + 3.2) * 0.23), i, a + 2.0, 1.3, 0.004, 1.0))
   for j in 2: put(out, "Hut_%s_%d" % [climate(t), j], spot(offset(i, sin(a + 1.5 + j * 0.45) * 0.24, cos(a + 1.5 + j * 0.45) * 0.24), i, a + j, 1.2))
   if meshes.has(res): put(out, res, spot(offset(i, sin(a - 1.1) * 0.12, cos(a - 1.1) * 0.12), i, yaw, 1.0, 0.0, 0.6))
  "Quarry":
   bare[i] = 0.68
   put(out, "Quarry pit", spot(t.p, i, uphill(i), 1.7))
   scatter(i, "Blocks", 5, 0.24, 0.3, 1.5, out)
   put(out, "Workshop", spot(offset(i, 0.27, -0.13, yaw), i, yaw, 1.0))
   if res in ["Marble", "Clay"]: scatter(i, res, 2, 0.2, 0.27, 1.0, out)
  "Lumber mill":
   bare[i] = 0.55
   put(out, "Sawmill shed", spot(offset(i, 0.03, 0.02, yaw), i, yaw, 1.6))
   for j in 3: put(out, "Logs", spot(offset(i, -0.1 + 0.055 * j, 0.13 - 0.02 * j, yaw), i, yaw + 0.3 * j, 1.35))
   put(out, "Hut_%s_0" % climate(t), spot(offset(i, 0.14, -0.08, yaw), i, yaw + 1.0, 1.2))
   scatter(i, "Stump", 22, 0.12, 0.27, 1.5, out, 1)
  "Hunting lodge":
   bare[i] = 0.35
   put(out, "Lodge cabin", spot(offset(i, 0.0, 0.0, yaw), i, yaw, 1.7))
   put(out, "Hut_%s_1" % climate(t), spot(offset(i, 0.1, 0.05, yaw), i, yaw + 1.2, 1.1))
   scatter(i, "Logs", 2, 0.08, 0.12, 0.8, out)
   if res: deposit(i, t, res, out)
  "Fishing boats":
   for j in 3:
    var a = yaw + j * 2.2
    put(out, "Trawler" if age_of(t.owner) >= 6 else "Skiff", afloat(offset(i, sin(a) * 0.17, cos(a) * 0.17), a + 1.2, 1.7))
    put(out, "Net buoys", afloat(offset(i, sin(a + 0.6) * 0.23, cos(a + 0.6) * 0.23), a, 1.4))
   if res: put(out, res, afloat(t.p, yaw, 1.5))
  "Windmill":
   farm(i, t, res, out, false)
   var a = uphill(i)
   put(out, "Windmill", spot(offset(i, sin(a) * 0.14, cos(a) * 0.14), i, a + PI, 1.75))
   for e in range(out.size() - 1, -1, -1): if out[e][2] == 1 and out[e][1].origin.distance_to(out[-1][1].origin) < 0.07 * width(): out.remove_at(e)
   put(out, "Windmill", spot(offset(i, sin(a) * 0.14, cos(a) * 0.14), i, a + PI, 1.75))
  "Fort":
   bare[i] = 0.72
   put(out, "Fort", spot(t.p, i, yaw, 1.75))
   scatter(i, "Hut_%s_0" % climate(t), 4, 0.27, 0.32, 1.0, out)
  "Oil well", "Gas well":
   bare[i] = 0.7
   for j in 3: put(out, "Pumpjack", spot(offset(i, sin(yaw + j * 2.1) * 0.15, cos(yaw + j * 2.1) * 0.15), i, yaw + j, 1.5))
   put(out, "Derrick", spot(t.p, i, yaw, 1.5))
   for j in 3: put(out, "Tank", spot(offset(i, 0.2 + 0.055 * (j % 2), -0.06 + 0.06 * j, yaw), i, yaw, 1.3))
   put(out, "Seep", spot(offset(i, -0.17, -0.1, yaw), i, yaw, 1.2, -0.003, 1.0))
  "Coal plant", "Nuclear plant", "Geothermal plant", "Gas plant", "Oil plant":
   bare[i] = 0.8
   var v = t.p
   for j in 12:
    if dry(v, i, 0.13): break
    v = offset(i, sin(j * TAU / 12.0) * 0.16, cos(j * TAU / 12.0) * 0.16)
   put(out, k, spot(v, i, yaw, 1.7))
   if k == "Coal plant": put(out, "Spoil", spot(offset(i, 0.2, 0.2, yaw), i, yaw, 1.5))
  "Hydro dam":
   var next = w.tiles[t.river].p if t.river >= 0 else (w.tiles[t.adj[0]].p)
   var pts = stream(i).duplicate()
   pts.sort_custom(func(a, b): return a[0].distance_to(t.p) < b[0].distance_to(t.p))
   var v = pts[0][0] if pts else t.p
   var tr = spot(v, i, yaw_to(t.p, next), 1.4)
   tr.origin = v * (g.R + g.w.landscape(v, i)[0] + 0.02 * width())
   put(out, "Hydro dam", tr)
  "Wind farm":
   var best = []
   for j in 26:
    var a = j * GOLDEN + yaw
    var v = offset(i, sin(a) * 0.34 * sqrt((j + 0.5) / 26.0), cos(a) * 0.34 * sqrt((j + 0.5) / 26.0))
    if ground_ok(v, i, 0.02, 1.2): best.append([level(v, i), v])
   best.sort_custom(func(a, b): return a[0] > b[0])
   var kept = []
   for e in best:
    if kept.size() < 7 and kept.all(func(q): return q.distance_to(e[1]) > 0.17 * w.spacing): kept.append(e[1])
   for v in kept: put(out, "Turbine", spot(v, i, yaw, 1.75))
  "Solar farm":
   bare[i] = 0.84
   for a in range(-2, 3):
    for b in range(-4, 5):
     var v = offset(i, a * 0.135, b * 0.062, yaw)
     if depth(v, i) > 0.2 and ground_ok(v, i, 0.03, 0.8): put(out, "Solar", spot(v, i, yaw, 1.15))
   put(out, "Laboratory", spot(offset(i, 0.0, 0.33, yaw), i, yaw, 0.9))
  "Power lines":
   var c = null
   for x in g.sim.cities: if x.owner == t.owner and (c == null or w.near(x.at, i) < w.near(c.at, i)): c = x
   var to = w.tiles[c.at].p if c else w.tiles[t.adj[0]].p
   for j in 7:
    var v = (t.p + (to - t.p).slide(t.p).normalized() * (j - 3) * 0.15 * w.spacing).normalized()
    if level(v, w.locate(v, i)) > 0.012: put(out, "Pylon", spot(v, w.locate(v, i), yaw_to(t.p, to), 1.8))

func afloat(v, yaw, size):
 return Transform3D((g.pose(v) * Basis(Vector3.UP, yaw)).scaled_local(Vector3.ONE * size * width()), v * (g.R + 0.004))

const COVER = {"Wheat": 62, "Barley": 62, "Corn": 48, "Rice": 60, "Potatoes": 44, "Cotton": 44, "Sugar": 46, "Tea": 50, "Cocoa": 24, "Coffee": 28, "Spices": 34, "Grapes": 30, "Dates": 12}
## A resource shows across its whole tile: crops stand edge to edge, herds graze in company, ore
## breaks the surface in veins, and fish school wherever the water is worth a net.
func deposit(i, t, res, out):
 if t.water:
  if not meshes.has(res): return
  var schools = {"Fish": 5, "Whales": 2, "Pearls": 5}.get(res, 1)
  for j in schools:
   var a = j * GOLDEN + rand(i, 6) * TAU
   var q = 0.12 + 0.26 * sqrt(float(j) / schools)
   put(out, res, afloat(offset(i, sin(a) * q, cos(a) * q), rand(i, j) * TAU, (1.7 if j == 0 else 1.25) * (1.0 + 0.2 * rand(i, j + 4))))
  return
 match res:
  "Cattle": herd(i, "Aurochs" if age_of(t.owner) < 2 else "Cow", 11, 0.38, out)
  "Sheep": herd(i, "Mouflon" if age_of(t.owner) < 2 else "Sheep", 15, 0.36, out)
  "Horses": herd(i, "Wild horses", 9, 0.38, out)
  "Furs": herd(i, "Fox", 7, 0.38, out)
  "Meat":
   var k = "Hind"
   if t.bio in ["Ice", "Tundra", "Taiga"]: k = "Reindeer"
   elif t.bio in ["Steppe", "Savannah", "Desert"]: k = "Gazelle"
   herd(i, k, 11, 0.38, out)
   if k == "Hind": herd(i, "Deer", 2, 0.2, out)
  "Wood": scatter(i, "Stump", 7, 0.05, 0.16, 1.7, out, 1)
  "Oil", "Natural gas":
   for j in 4: put(out, "Seep", spot(offset(i, sin(j * GOLDEN) * 0.09 * j, cos(j * GOLDEN) * 0.09 * j), i, j * 1.7, 1.9 - 0.25 * j, -0.003, 1.0))
  _:
   if COVER.has(res):
    # Wild stands follow the lie of the land in drifts that run on to the edge of the tile.
    var n = COVER[res]
    for j in n:
     var a = j * GOLDEN + rand(i, 3)
     var q = 0.47 * sqrt((j + 0.5) / n)
     var v = offset(i, sin(a) * q + 0.03 * (rand(i, j) - 0.5), cos(a) * q + 0.03 * (rand(i, j + 9) - 0.5))
     var id = g.w.locate(v, i)
     if id != i: continue
     var ok = ground_ok(v, i, 0.02, 0.9) or (res == "Rice" and depth(v, i) > -0.02 and depth(v, i) < 0.08)
     if ok: put(out, res, spot(v, i, rand(i, j) * TAU, 0.95 + 0.35 * rand(i, j + 5), 0.0, 1.0), 1)
   elif meshes.has(res):
    for j in 8:
     var a = j * GOLDEN + rand(i, 6) * TAU
     var q = 0.1 + 0.33 * sqrt(j / 8.0)
     var v = offset(i, sin(a) * q, cos(a) * q)
     if ground_ok(v, i, 0.02, 1.0): put(out, res, spot(v, i, rand(i, j) * TAU, (1.55 if j == 0 else 0.75 + 0.5 * rand(i, j + 2)), 0.0, 0.7))

# Cities ---------------------------------------------------------------------------------------

func town(c, out):
 var sim = g.sim
 var w = g.w
 var stage = sim.stage(c)
 if stage == 0: return
 var t = w.tiles[c.at]
 var civ = sim.CIVS[sim.players[c.owner].civ][0] if c.owner < sim.players.size() else ""
 var age = age_of(c.owner)
 var style = climate(t)
 var cores = Works.cores(c)
 var reach = Works.reach(sim, c)
 var base = rand(c.at, 1) * TAU
 var taken = []
 var fits = func(v, id, r):
  for q in taken: if v.distance_to(q[0]) < (q[1] + r) * w.spacing: return false
  return true
 # Civic buildings take the middle of town and the squares around it.
 var civic = []
 for k in c.built:
  if k in sim.WONDERS or c.get("sites", {}).has(k): continue
  var model = model_for(k, c.owner)
  if model and meshes.has(model): civic.append([k, model])
 if civic.is_empty(): civic.append(["", "Kiosk" if stage < 3 else "Monument"])
 var ring = 0
 for e in civic:
  var k = e[0]
  var placed = null
  if k == "Harbor": placed = shore(cores)
  elif k == "Watermill": placed = bank(cores)
  if placed == null:
   var far = 0.74 if k in ["Airport", "Spaceport", "Refinery", "Factory", "Foundry", "Fusion plant", "Recycling center"] else 0.0
   for j in range(int(far * 60), 140):
    var a = base + j * GOLDEN
    var q = 0.062 * sqrt(float(j))
    var v = offset(cores[ring % cores.size()], sin(a) * q, cos(a) * q)
    var id = w.locate(v, c.at)
    if w.tiles[id].improvement or w.tiles[id].get("wonder", "") or w.tiles[id].water: continue
    if ground_ok(v, id, 0.07, 0.5) and fits.call(v, id, 0.062):
     placed = [v, id, a + PI]
     break
  ring += 1
  if placed == null: continue
  var size = 1.35 if e[1] not in ["Airport", "Arc_0"] else 1.6
  put(out, e[1], spot(placed[0], placed[1], placed[2], size))
  taken.append([placed[0], 0.055 * size])
 if "City walls" in c.built and age < 8: walls(c, out, taken)
 if "Aqueduct" in c.built: aqueduct(c, out, taken)
 # Homes: one spiral over every centre tile, filled from the heart outward as people arrive.
 var planned = age >= 5
 var step = 0.052 if stage < 5 else 0.05
 var wanted = int(4 + c.pop * 6.5 * (1.0 if stage < 5 else 0.85))
 var cap = [150, 220, 330, 460][g.quality]
 if c.get("planetary", false): cap = 60
 wanted = mini(wanted, cap)
 var lots = []
 var seen = {}
 for core in cores:
  var span = int(ceil((reach + 0.12) / step)) + 1
  for a in range(-span, span + 1):
   for b in range(-span, span + 1):
    # Streets: old quarters wander, planned ones keep a grid with avenues.
    var x = a * step
    var z = b * step
    if planned:
     if posmod(a, 4) == 0 or posmod(b, 5) == 0: continue
    else:
     var n = a * 57 + b * 131 + core
     x += (rand(n, 1) - 0.5) * 0.03 + 0.02 * sin(z * 14.0 + core)
     z += (rand(n, 2) - 0.5) * 0.03 + 0.02 * sin(x * 12.0)
     if rand(n, 3) < 0.16: continue
    var d = Vector2(x, z).length()
    if d > reach + 0.1: continue
    var v = offset(core, x, z, base)
    var key = Vector3i((v * 1600.0 / (w.spacing / 0.0697)).round())
    if seen.has(key): continue
    seen[key] = true
    var score = d + 0.1 * rand(a * 31 + b, core) + 0.05 * sin(atan2(x, z) * 3.0 + core)
    lots.append([score, v, core, d, a, b])
 lots.sort_custom(func(p, q): return p[0] < q[0])
 var done = 0
 for lot in lots:
  if done >= wanted: break
  var v = lot[1]
  var id = w.locate(v, lot[2])
  var q = w.tiles[id]
  if q.water or q.kind in ["Mountains", "Volcano"] or q.get("wonder", "") or (q.improvement and id not in cores) or (q.owner != c.owner and q.owner >= 0): continue
  if not ground_ok(v, id, 0.035, 0.62) or not fits.call(v, id, 0.022): continue
  if lot[2] != c.at and id not in cores and depth(v, id) > 0.8: continue
  var mid = clampf(1.0 - lot[3] / maxf(0.2, reach), 0.0, 1.0)
  var r = rand(done * 7 + c.at, 5)
  var pick = int(r * 97.0)
  var k = home(stage, age, mid, r, style, pick, civ, c)
  var yaw = base + (PI * 0.5 * int(pick % 2) if planned else atan2(lot[1].dot(g.pose(t.p).x), lot[1].dot(g.pose(t.p).z)) + (r - 0.5) * 0.9 + PI * int(pick % 2))
  var size = 1.12 * (0.9 + 0.22 * rand(done, 8))
  if k.begins_with("Terrace") or k.begins_with("Block"): size = 1.0
  var tr = spot(v, id, yaw, size)
  if k.begins_with("Tower") or k.begins_with("Arc"): tr.basis = tr.basis.scaled_local(Vector3(1.0, 0.5 + 0.45 * mid + 0.3 * r, 1.0))
  put(out, k, tr, 0 if mid > 0.45 or done % 3 == 0 else 2)
  done += 1

func home(stage, age, mid, r, style, pick, civ, c):
 if stage >= 7 or age >= 10:
  if mid > 0.62: return "Arc_%d" % (pick % 3)
  if mid > 0.3: return "Tower_%d" % (pick % 4)
  return "Block_%d" % (pick % 4) if r < 0.7 else "Terrace_%d" % (pick % 4)
 if age >= 8:
  if mid > 0.68 and stage >= 5: return "Tower_%d" % (pick % 4)
  if mid > 0.36: return "Block_%d" % (pick % 4) if r < 0.75 else "Terrace_%d" % (pick % 4)
  return "Terrace_%d" % (pick % 4) if r < 0.6 else "House_%s_%d" % [style, pick % 3]
 if age >= 6:
  if mid > 0.7 and stage >= 5: return "Block_%d" % (pick % 4)
  if mid > 0.35: return "Terrace_%d" % (pick % 4)
  return "House_%s_%d" % [style, pick % 3]
 if civ in ["Mongolia", "Scythia"] and (r < 0.6 or stage < 3): return "Ger"
 if age >= 3 or stage >= 3:
  if stage >= 4 and mid > 0.66 and r < 0.4: return "Terrace_%d" % (1 if style == "wood" else 3)
  return "House_%s_%d" % [style, pick % 3] if mid > 0.25 or r < 0.55 else "Hut_%s_%d" % [style, pick % 2]
 return "Hut_%s_%d" % [style, pick % 2]

func shore(cores):
 var w = g.w
 for core in cores:
  for j in w.tiles[core].adj:
   if not w.tiles[j].water: continue
   var a = w.tiles[core].p
   var b = w.tiles[j].p
   for k in range(6, 40):
    var v = a.lerp(b, k / 40.0).normalized()
    if level(v, w.locate(v, core)) < 0.012: return [a.lerp(b, (k - 1.5) / 40.0).normalized(), core, yaw_to(a, b)]
 return null

func bank(cores):
 for core in cores:
  var pts = stream(core)
  for k in pts.size():
   var p = pts[(k + pts.size() / 3) % pts.size()]
   if depth(p[0], core) < 0.35: continue
   var q = pts[mini(pts.size() - 1, pts.find(p) + 1)][0]
   var side = (q - p[0]).cross(p[0]).normalized()
   for e in [1.0, -1.0]:
    var v = (p[0] + side * e * (p[1] + 0.045) * g.w.spacing).normalized()
    if level(v, core) > 0.012: return [v, core, yaw_to(v, p[0]) + PI * 0.5]
 return null

func walls(c, out, taken):
 var r = clampf(Works.reach(g.sim, c) * 0.62, 0.3, 0.46)
 var n = int(TAU * r / 0.068)
 for k in n:
  var a = TAU * k / n
  var wob = r * (1.0 + 0.05 * sin(a * 3.0 + c.at))
  var v = offset(c.at, sin(a) * wob, cos(a) * wob)
  var id = g.w.locate(v, c.at)
  if level(v, id) < 0.014 or g.w.tiles[id].water or not dry(v, id, 0.01): continue
  if k % 5 == 0:
   put(out, "City tower", spot(v, id, a, 1.5))
   taken.append([v, 0.02])
  if k % 10 != 7: put(out, "City wall", spot(v, id, a, 1.2))
  taken.append([v, 0.012])

func aqueduct(c, out, taken):
 var w = g.w
 var t = w.tiles[c.at]
 var from = t.adj[0]
 for j in t.adj:
  var q = w.tiles[j]
  if not q.water and q.height + 0.3 * int(q.kind in ["Mountains", "Hills"]) > w.tiles[from].height + 0.3 * int(w.tiles[from].kind in ["Mountains", "Hills"]) or w.tiles[from].water: from = j
 var yaw = yaw_to(t.p, w.tiles[from].p) + PI * 0.5
 for k in 16:
  var v = t.p.lerp(w.tiles[from].p, 0.14 + k * 0.0405).normalized()
  var id = w.locate(v, c.at)
  if level(v, id) < 0.01: continue
  put(out, "Aqueduct", spot(v, id, yaw, 1.2))
  taken.append([v, 0.014])

# Roads ----------------------------------------------------------------------------------------

func linked(i, hosts): return g.w.tiles[i].get("road", "") != "" or hosts.has(i)

func lay_roads(hosts):
 var w = g.w
 var list = []
 for i in g.sim.p.seen:
  if linked(i, hosts) and not w.tiles[i].water: list.append(i)
 var sig = str(hash(list.map(func(i): return [i, w.tiles[i].get("road", ""), age_of(w.tiles[i].owner) >= 5, hosts.has(i)])))
 if sig == road_stamp: return false
 road_stamp = sig
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var any = false
 for i in list:
  var t = w.tiles[i]
  var mates = t.adj.filter(func(j): return linked(j, hosts) and not w.tiles[j].water)
  if hosts.has(i) and t.get("road", "") == "" and mates.is_empty(): continue
  if mates.is_empty() and t.get("road", ""): mates = [t.adj[0]]
  for j in mates:
   var rail = t.get("road", "") == "Railroad" and (w.tiles[j].get("road", "") == "Railroad" or hosts.has(j))
   var code = 2.0 if rail else (1.0 if age_of(t.owner) >= 5 else 0.0)
   var a = t.p
   var b = w.tiles[j].p
   var side = (b - a).cross(a).normalized()
   var bend = 0.05 * sin(float(mini(i, j) * 7 + maxi(i, j) * 3))
   if i > j: bend = -bend
   var prev = []
   var broad = (0.02 if code == 1.0 else 0.017) * w.spacing
   var along = 0.0
   for k in 15:
    var f = k / 28.0
    var v = (a.lerp(b, f) + side * bend * sin(PI * f) * w.spacing).normalized()
    var id = w.locate(v, i)
    var pair = []
    for e in [-1.0, 0.0, 1.0]:
     var u = (v + side * broad * e).normalized()
     var h = level(u, id)
     for p in stream(id): if u.distance_to(p[0]) / w.spacing < p[1] + 0.02: h = maxf(h, w.landscape(p[0], id)[0] + 0.055)
     pair.append(u * (g.R + maxf(h, 0.006) + 0.0045))
    if prev:
     var len = prev[1].distance_to(pair[1])
     for s in 2:
      for q in [[prev[s], s, along], [pair[s], s, along + len], [pair[s + 1], s + 1, along + len], [prev[s], s, along], [pair[s + 1], s + 1, along + len], [prev[s + 1], s + 1, along]]:
       st.set_normal(v)
       st.set_uv(Vector2(q[1] * 0.5, q[2] / width()))
       st.set_uv2(Vector2(code, i))
       st.add_vertex(q[0])
     along += len
     any = true
    prev = pair
 paths.mesh = st.commit() if any else null
 return true

# Drawing --------------------------------------------------------------------------------------

## Removes trees and scrub where people have cleared the ground. Keeps a few as street trees.
func cleared(i, at, k):
 var cut = bare.get(i, 0.0)
 var v = at.normalized()
 if cut > 0.0 and cut < 1.0 and depth(v, i) > 1.0 - cut: return true
 if towns.get(i, 0.0) <= 0.0: return false
 for c in g.sim.cities:
  if g.w.tiles[c.at].p.distance_to(v) > 4.0 * g.w.spacing: continue
  var r = Works.reach(g.sim, c) * (0.96 if g.sim.stage(c) > 0 else 0.62)
  for core in Works.cores(c):
   if g.w.tiles[core].p.distance_to(v) < r * g.w.spacing: return k % 11 != 0
 return false

func stream_in(force = false):
 if g.title or not visible: return
 var look = g.shell.basis.inverse() * Vector3.BACK
 var near = 0 if g.range_now < 6.2 else (1 if g.range_now < 13.0 else 2)
 if not force and near == band and look.distance_squared_to(axis) < [0.004, 0.02, 0.05][near]: return
 axis = look
 band = near
 var crowd = {}
 for i in cache:
  var items = cache[i][1]
  if items.is_empty(): continue
  var d = look.distance_squared_to(g.w.tiles[i].p)
  if d > [0.62, 1.4, 2.1][near]: continue
  var dim = g.remembered(i)
  var lit = 0.0
  var t = g.w.tiles[i]
  if t.owner >= 0 and t.owner < g.sim.players.size() and g.sim.has("Electricity", g.sim.players[t.owner]): lit = 1.0
  for e in items:
   if e[2] == 1 and (near > 0 or d > (0.2 if g.quality >= 2 else 0.1)): continue
   if e[2] == 2 and near == 2: continue
   if not crowd.has(e[0]): crowd[e[0]] = []
   crowd[e[0]].append([e[1], i, dim, lit])
 for n in group.get_children():
  group.remove_child(n)
  n.queue_free()
 for k in crowd:
  if meshes.has(k): group.add_child(swarm(k, crowd[k], mat))

func swarm(k, items, material):
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_custom_data = true
 mm.use_colors = true
 mm.mesh = meshes[k]
 mm.instance_count = items.size()
 for j in items.size():
  var e = items[j]
  var site = g.site_data(e[1])
  mm.set_instance_transform(j, e[0])
  mm.set_instance_color(j, Color(1, 1, 1, 1.0 - e[3]))
  mm.set_instance_custom_data(j, Color(float(2 * site[0] + 4 * (hash(e[0].origin) % 16) + 64 * int(e[1] / 2048)), float(e[2]), float(e[1] % 2048), site[1]))
 var inst = MultiMeshInstance3D.new()
 inst.multimesh = mm
 inst.material_override = material
 inst.cast_shadow = int(g.quality >= 2 and band == 0)
 return inst

# Wild animals ---------------------------------------------------------------------------------

const PACKS = {"Deer": ["Deer", "Hind"], "Lions": ["Lions", "Lioness"]}
func pose_of(b, j, v, id, yaw):
 var cast = PACKS.get(b.kind, [b.kind])
 var k = cast[0] if j == 0 or cast.size() == 1 else cast[1]
 var a = j * GOLDEN + b.uid
 var q = 0.0 if b.n == 1 else 0.115 * sqrt(j + 0.35)
 var u = (v + g.pose(v) * Vector3(sin(a) * q, 0, cos(a) * q) * g.w.spacing).normalized()
 return ["~" + k, spot(u, id, yaw + 0.5 * sin(j * 5.1 + b.uid), scale_of(k) * (1.0 if j % 4 else 0.86), 0.0, 0.6)]

func stock():
 var live = {}
 for b in g.sim.beasts:
  if not g.sim.p.vision.has(b.at): continue
  live[b.uid] = b
  if shown.has(b.uid) and shown[b.uid].at != b.at:
   shown[b.uid].from = shown[b.uid].at
   shown[b.uid].at = b.at
   shown[b.uid].time = 0.0
  elif not shown.has(b.uid): shown[b.uid] = {"at": b.at, "from": b.at, "time": 9.0, "yaw": rand(b.uid, 3) * TAU}
 for k in shown.keys(): if not live.has(k): shown.erase(k)
 draw_herds()

const STRIDE = 2.4
func draw_herds():
 for n in herds.get_children():
  herds.remove_child(n)
  n.queue_free()
 var still = {}
 var running = {}
 for b in g.sim.beasts:
  if not shown.has(b.uid): continue
  var s = shown[b.uid]
  var f = clampf(s.time / STRIDE, 0.0, 1.0)
  var v = g.w.tiles[s.from].p.lerp(g.w.tiles[s.at].p, smoothstep(0.0, 1.0, f)).normalized()
  var id = g.w.locate(v, s.at)
  if s.from != s.at and f < 1.0: s.yaw = yaw_to(v, g.w.tiles[s.at].p)
  var bag = running if f < 1.0 else still
  var count = maxi(1, ceili(b.n * float(b.hp) / Wildlife.KINDS[b.kind][1]))
  for j in count:
   var e = pose_of(b, j, v, id, s.yaw)
   if not bag.has(e[0]): bag[e[0]] = []
   bag[e[0]].append([e[1], id, false, 0.0])
 for k in still: if meshes.has(k): herds.add_child(swarm(k, still[k], mat))
 for k in running: if meshes.has(k): herds.add_child(swarm(k, running[k], walk_mat))

func advance(delta):
 if g.title: return
 stream_in()
 var busy = false
 for k in shown:
  if shown[k].time < STRIDE:
   shown[k].time += delta
   busy = true
 if busy: draw_herds()
