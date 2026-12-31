extends Node3D
## Everything people build, the deposits they work and the animals around them, set piece by piece on
## the real terrain. Each house, furrow, pylon and grazing cow samples the ground beneath it, so a farm
## follows its slope and a city wraps its hills. Lists are cached per tile and rebuilt only on change.
const Works = preload("res://src/works.gd")
const Wildlife = preload("res://src/wildlife.gd")
const Almanac = preload("res://src/almanac.gd")
const Dykes = preload("res://src/dykes.gd")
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
## Cut and fill under every structure: see src/grading.gd.
const Grading = preload("res://src/grading.gd")
var grading
## Where the roads run: see src/ways.gd.
const Ways = preload("res://src/ways.gd")
const Streets = preload("res://src/streets.gd")
const Skyline = preload("res://src/skyline.gd")
var ways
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

const StoneAge = preload("res://src/stoneage.gd")
const Strata = preload("res://src/strata.gd")
func setup(globe):
 g = globe
 grading = Grading.new(self)
 ways = Ways.new(self)
 mat.shader = preload("res://art/works.gdshader")
 mat.set_shader_parameter("gait", 0.0)
 walk_mat = mat.duplicate()
 walk_mat.set_shader_parameter("gait", 1.0)
 # Beasts at pasture and in the wild: a few steps, a mouthful of grass, a few steps more. Fish go round without rest.
 for k in ROAMING:
  var m = mat.duplicate()
  m.set_shader_parameter("roam", ROAMING[k][0])
  m.set_shader_parameter("pace", ROAMING[k][1])
  m.set_shader_parameter("restless", ROAMING[k][2])
  roam_mats[k] = m
 lone_mat = mat.duplicate()
 lone_mat.set_shader_parameter("lone", 1.0)
 road_mat.shader = preload("res://art/road.gdshader")
 for pack in [preload("res://art/works.glb"), preload("res://art/wonders.glb"), preload("res://art/naturals.glb"), preload("res://art/beasts.glb"), preload("res://art/shoal.glb"), preload("res://art/footings.glb"), preload("res://art/uniques.glb"), preload("res://art/palaces.glb"), preload("res://art/signature.glb"), preload("res://art/holy.glb"), preload("res://art/civic.glb"), preload("res://art/ages.glb"), preload("res://art/eras.glb"), preload("res://art/bulwarks.glb"), preload("res://art/skyline.glb")]:
  var scene = pack.instantiate()
  for m in scene.get_children():
   if m is MeshInstance3D:
    var k = str(m.name)
    # An animal and a deposit can share a name with a building, so animals keep their own drawer.
    if pack.resource_path.ends_with("beasts.glb") or pack.resource_path.ends_with("shoal.glb"): k = "~" + k
    meshes[k] = m.mesh
    heights[k] = m.mesh.get_aabb().end.y
  scene.free()
 var troops = preload("res://art/troops.glb").instantiate()
 var people = {}
 for m in troops.get_children():
  if m is MeshInstance3D: people[str(m.name)] = m.mesh
  if str(m.name) in ["Tribal", "Spearman", "Archer", "Horseman", "Horse archer", "Swordsman"]:
   meshes["~" + str(m.name)] = m.mesh
   heights["~" + str(m.name)] = m.mesh.get_aabb().end.y
 troops.free()
 StoneAge.stage(meshes, people)
 StoneAge.remains(meshes)
 for k in Strata.LOOKS + ["Rubble", "Remains field", "Fish trap", "Clay store", "Glasshouse", "Haybarn"]: heights[k] = meshes[k].get_aabb().end.y
 # The land's own creatures stand for their resource wherever one is shown alone.
 for k in CREATURE: meshes[k] = meshes["~" + CREATURE[k][0]]
 for k in CREATURE: heights[k] = meshes[k].get_aabb().end.y
 var made = meshes.keys()
 preload("res://src/menagerie.gd").fill(meshes)
 for k in meshes: if k not in made: heights[k] = meshes[k].get_aabb().end.y
 for k in ["Sitter_0", "Sitter_1", "Sitter_2", "Dog", "Standing stone", "Tomb door"] + range(15).map(func(j): return "Row stone_%d" % j) + range(16).map(func(j): return "Ring stone_%d" % j) + range(3).map(func(j): return "Kerb stone_%d" % j): if meshes.has(k): heights[k] = meshes[k].get_aabb().end.y
 for n in 3:
  meshes["Liana_%d" % n] = preload("res://src/arbor.gd").liana(41 + n)
  heights["Liana_%d" % n] = 0.0
 var walls = Refit.walls()
 for k in walls:
  meshes[k] = walls[k]
  heights[k] = walls[k].get_aabb().end.y
 add_child(paths)
 paths.material_override = road_mat
 paths.cast_shadow = 0
 add_child(group)
 add_child(herds)

func materials(): return [mat, walk_mat, lone_mat, road_mat] + roam_mats.values()
## How creatures move about by themselves: how wide a ring they walk, in tile widths, how often they set off, and whether they ever stop.
const ROAMING = {"graze": [0.034, 0.1, 0.0], "crawl": [0.008, 0.21, 0.0], "swim": [0.055, 0.035, 1.0], "cruise": [0.16, 0.012, 1.0]}
const GAITS = {"~Crab": "crawl", "~Lobster": "crawl", "~Oysters": "", "~Murex": "", "~Skerry_0": "", "~Skerry_1": "", "~Fish": "swim", "~Turtle": "swim", "~Whale": "cruise", "~Dog": "", "~Tribal": "", "~Spearman": "", "~Archer": "", "~Horseman": "", "~Horse archer": "", "~Swordsman": ""}
var roam_mats = {}
## The creature that stands for a resource, how many go in a company, and what they keep to: open water, rocks awash or the land.
const CREATURE = {"Fish": ["Fish", 4, "water"], "Whales": ["Whale", 2, "water"], "Sea turtles": ["Turtle", 5, "water"], "Crabs": ["Crab", 4, "rock"], "Lobsters": ["Lobster", 3, "rock"], "Pearls": ["Oysters", 3, "rock"], "Dyes": ["Murex", 3, "rock"], "Camels": ["Camel", 5, "land"], "Llamas": ["Llama", 6, "land"], "Ivory": ["Elephant", 3, "land"]}
## Sea creatures in their own water, seen from `spots`: shoals circle there, and shellfish sit on low rocks awash.
func sea_life(res, spots, out):
 var row = CREATURE.get(res, [])
 if row.is_empty(): return
 for n in spots.size():
  var on: Transform3D = spots[n]
  var h = hash(on.origin)
  if row[2] == "water":
   put(out, "~" + row[0], on.scaled_local(Vector3.ONE * (1.05 + 0.02 * (h % 11))), 1)
   continue
  put(out, "~Skerry_%d" % (h % 2), on.scaled_local(Vector3.ONE * (1.45 - 0.1 * (h % 3))), 1)
  for j in row[1]:
   var a = j * GOLDEN + h % 7
   var q = 0.0 if j == 0 else 0.017
   put(out, "~" + row[0], (on * Transform3D(Basis(Vector3.UP, a * 1.7), Vector3(sin(a) * q, 0.0004 if j == 0 else -0.0008, cos(a) * q))).scaled_local(Vector3.ONE * (1.1 + 0.07 * (j % 3))), 1)


func reset():
 # Whatever was half built belonged to another world.
 if work: for e in work.go.get_connections(): work.go.disconnect(e.callable)
 surveying = false
 work = null
 slicing = false
 again = false
 cursor = 0
 grading.asleep = false
 cache.clear()
 edges.clear()
 strips.clear()
 road_jobs = null
 road_todo = []
 paved = false
 sure_id = -1
 grading.clear()
 ways.clear()
 greens.clear()
 bare.clear()
 towns.clear()
 streams.clear()
 bends.clear()
 marshes.clear()
 pools_seen.clear()
 if g.w:
  g.w.carve.clear()
  g.w.worn.clear()
 lots_worn.clear()
 for i in pools.keys(): drain(i)
 draped.clear()
 packs.clear()
 rests.clear()
 shown.clear()
 moving.clear()
 band = -1
 road_stamp = ""
 pad_img = null

# Geometry -------------------------------------------------------------------------------------

func width(): return g.R * g.w.spacing

## The driest open ground on a tile for something as wide as a stone circle: its middle, and how much of its full size fits.
func dry_seat(i):
 var e = {}
 Earthworks.dry_seat(self, i, e)
 return [local_to(i, e.at), e.fit]

## Where a place lies from the middle of its tile, in the measure that `offset` takes.
func local_to(id, v):
 var b = g.pose(g.w.tiles[id].p)
 var d = v - g.w.tiles[id].p
 return Vector2(d.dot(b.x), d.dot(b.z)) / g.w.spacing

func offset(id, x, z, yaw = 0.0):
 var t = g.w.tiles[id]
 var b = g.pose(t.p) * Basis(Vector3.UP, yaw)
 return (t.p + (b.x * x + b.z * z) * g.w.spacing).normalized()

## 1 at a tile's centre, 0 on its rim: the same measure the terrain mesh carries in UV2.
## The sides of a tile never move, so each is worked out once.
var edges = {}
func depth(v: Vector3, id: int) -> float:
 var t: Dictionary = g.w.tiles[id]
 var p: Vector3 = t.p
 if not edges.has(id):
  var list = []
  for k in t.corners.size():
   var a = t.corners[k] / t.corners[k].dot(t.p) - t.p
   var b = t.corners[k - 1] / t.corners[k - 1].dot(t.p) - t.p
   var n = (b - a).cross(t.p)
   var span = n.dot(a)
   if absf(span) > 1e-9: list.append([n, span])
  edges[id] = list
 var d: Vector3 = v / maxf(0.2, v.dot(p)) - p
 var out: float = 0.0
 for e: Array in edges[id]:
  var n: Vector3 = e[0]
  out = maxf(out, n.dot(d) / e[1])
 return 1.0 - out

func level(v: Vector3, id: int) -> float:
 var h: float = g.w.landscape(v, id)[0]
 return h + grading.lift(v, id) if grading.maps.has(id) else h

func spot(v, id, yaw = 0.0, size = 1.0, sink = 0.0, tilt = 0.0):
 var h: float = sure_h if v == sure_v and id == sure_id else level(v, id)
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
const Waters = preload("res://src/waters.gd")
## Water led aside in a tile, as lines of stations like the rivers' own.
var races = {}
func waters(i) -> Array: return (g.w.carve[i].get("runs", []) if g.w.carve.has(i) else []) + races.get(i, [])
func fineness(i) -> int: return g.w.carve[i].get("fine", 0) if g.w.carve.has(i) else 0
func led(i, runs):
 if hash(runs) == hash(races.get(i, [])): return
 if runs: races[i] = runs
 else: races.erase(i)
 streams.erase(i)
 g.reground_soon.call_deferred([i])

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
 for line in waters(id): for p in line: out.append([p[0], p[1] / w.spacing])
 streams[id] = out
 return out

## The rivers of the tiles next door where they swing across the border, or close to it.
var bends = {}
func bend(id):
 if bends.has(id): return bends[id]
 var w = g.w
 var out = []
 for i in w.tiles[id].adj:
  var t = w.tiles[i]
  if t.river < 0 or t.river == id or t.water: continue
  for k in 25:
   var at: Vector3 = w.river_at(i, k / 24.0)[0]
   if at.distance_to(w.tiles[id].p) < 0.72 * w.spacing: out.append([at, Geology.channel_width(t, w.tiles[t.river], k / 24.0)])
 bends[id] = out
 return out
## The land has changed: where its water lies is looked up again.
func dry_up():
 for c in [streams, bends, marshes, pools_seen]: c.clear()

## Whether any water lies on a tile or reaches over its border: only then does a building have to look where it stands.
func watery(id) -> bool: return pool(id) or marshy(id) or not stream(id).is_empty() or not bend(id).is_empty()

## The pool of an oasis is water like any other: nothing is built in it.
const POOL = 0.2
func pool(id): return g.w.tiles[id].get("oasis", false)

func dry(v: Vector3, id: int, margin: float) -> bool:
 if pool(id) and v.distance_to(g.w.tiles[id].p) / g.w.spacing < POOL + margin: return false
 for p: Array in stream(id):
  if v.distance_to(p[0]) / g.w.spacing < p[1] + margin: return false
 for p: Array in bend(id):
  if v.distance_to(p[0]) / g.w.spacing < p[1] + margin: return false
 return not marshy(id) or not soaked(v, id, margin)

## Whether a tile has pools of its own, or a marsh next door whose pools reach over the border.
var marshes = {}
func marshy(id) -> bool:
 if not marshes.has(id):
  var w = g.w
  marshes[id] = not w.tiles[id].water and ([id] + w.tiles[id].adj).any(func(i): return w.tiles[i].bio in w.WETLANDS and not w.tiles[i].water)
 return marshes[id]
## Whether a pool of a marsh lies under a place or within so much of it. The ground itself says where its pools are.
var pools_seen = {}
func soaked(v: Vector3, id: int, margin: float) -> bool:
 var b: Basis = g.pose(v)
 for q: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
  if q != Vector2.ZERO and margin < 0.008: break
  var at: Vector3 = (v + (b.x * q.x + b.z * q.y) * margin * g.w.spacing).normalized()
  var key = Vector3i((at * 70.0 / g.w.spacing).round())
  if not pools_seen.has(key): pools_seen[key] = g.w.landscape(at, g.w.locate(at, id))[2] > 0.08
  if pools_seen[key]: return true
 return false

## The last spot found good to build on, whose height is wanted again a moment later.
var sure_v = Vector3.ZERO
var sure_id = -1
var sure_h: float = 0.0
## Ground on the tile now being laid out that something older already holds, as [place, room].
const Fields = preload("res://src/fields.gd")
const Wrecks = preload("res://src/wrecks.gd")
var holds = []
var holding = -1
func hold(v, id, r):
 if id != holding: holds = []
 holding = id
 holds.append([v, r * g.w.spacing])
func taken_up(v: Vector3, id: int) -> bool:
 if id != holding: return false
 for h: Array in holds: if v.distance_to(h[0]) < h[1]: return true
 return false
func ground_ok(v: Vector3, id: int, margin: float = 0.04, steep: float = 0.55) -> bool:
 if taken_up(v, id): return false
 # Water is the cheapest thing to look for, and the lie of the land the dearest.
 if not dry(v, id, margin): return false
 var h: float = level(v, id)
 if h <= 0.012: return false
 var b: Basis = g.pose(v)
 var run: float = 0.05 * width()
 var reach: float = g.w.spacing
 if absf(level((v + b.x * 0.05 * reach).normalized(), id) - h) / run >= steep: return false
 if absf(level((v + b.z * 0.05 * reach).normalized(), id) - h) / run >= steep: return false
 sure_v = v
 sure_id = id
 sure_h = h
 return true

func rand(id, k): return fposmod(sin(float(id) * 12.9898 + float(k) * 78.233) * 43758.5453, 1.0)

func climate(t):
 if t.heat < 0.3: return "cold"
 if t.bio in ["Desert", "Savannah"] and t.heat > 0.45: return "dry"
 if t.bio in ["Wetland", "Marsh", "Bog", "Swamp", "Jungle", "Mangroves"]: return "wet"
 return "wood"

# Building the land ----------------------------------------------------------------------------

## Working buildings are drawn a little over scale so they hold their own beside mature trees.
const LARGE = ["Farmhouse", "Barn", "Silo", "Haystack", "Villa", "Ranch", "Kiosk", "Adit", "Headframe", "Spoil", "Blocks", "Sawmill shed", "Logs", "Stump", "Lodge cabin", "Pumpjack", "Derrick", "Tank", "Coal plant", "Nuclear plant", "Geothermal plant", "Windmill", "Turbine", "Trawler", "Skiff", "Net buoys", "Fish", "Whales", "Pearls", "Pylon"]
## Engines and masts of the open country may tower over a roof. Farmhouses, barns, sheds and spoil keep to about twice a house at most.
const TALL_WORKS = ["Headframe", "Pumpjack", "Derrick", "Coal plant", "Nuclear plant", "Geothermal plant", "Windmill", "Turbine", "Trawler", "Skiff", "Net buoys", "Pylon"]
## The nearest place to `v` that stands clear of running water, with room `r` (in tile widths) about it.
func ashore(v: Vector3, id: int, r: float) -> Vector3:
 var S: float = g.w.spacing
 for n in 4:
  var short: float = 0.0
  var by: Vector3 = Vector3.ZERO
  for p in stream(id) + ([[g.w.tiles[id].p, POOL]] if pool(id) else []):
   var lack: float = p[1] + r - v.distance_to(p[0]) / S
   if lack > short:
    short = lack
    by = p[0]
  if short <= 0.001: break
  # Straight away from the river, or towards the middle of the tile when it stands in midstream.
  var away: Vector3 = (v - by).slide(by)
  if away.length() < 0.002 * S: away = (g.w.tiles[id].p - by).slide(by)
  if away.length() < 0.002 * S: away = by.cross(Vector3.UP if absf(by.y) < 0.95 else Vector3.RIGHT)
  v = (v + away.normalized() * (short + 0.004) * S).normalized()
 return v

## No building may tower out of scale. How high each kind may stand, in thousandths of a tile width: the walls and roof of a house reach about 40.
const TALLEST = {"Windmill": 120, "Turbine": 182, "Coal plant": 150, "Nuclear plant": 124, "Geothermal plant": 88, "Derrick": 120, "Headframe": 115, "Adit": 98, "Fort": 111, "Fort_0": 111, "Fort_1": 111, "Fort_2": 150, "Fort_3": 140, "Fort_4": 120, "National bank": 125, "National bank_e": 130, "Platform mound": 110,
 "Barn": 88, "Farmhouse": 84, "Silo": 90, "Lodge cabin": 88, "Sawmill shed": 88, "Villa": 78, "Ranch": 76, "Pumpjack": 80, "Missile silo": 75, "Mulberry grove": 78, "Haystack": 40, "Spoil": 50, "Tank": 55,
 "Arc_0": 219, "Broadcast tower": 172, "Stock exchange": 124, "Factory": 115, "Foundry": 111, "Refinery": 115, "Courthouse": 111, "Pagoda": 120, "Temple": 110, "Stele field": 102, "Workshop": 88, "Watermill": 88, "Polder mill": 94, "Market": 92, "Granary": 88, "University": 111, "Monument": 102, "Spaceport": 118, "Külliye": 112, "Tenshu": 118, "Meeting house": 95}
var highs = {}
## While the works of a tile are laid out this holds the letter of the owner's age, and each takes the look of that age if it has one.
var dressing = ""
## Public buildings and works go with their age: huts and awnings first, then brick and copper, iron and glass, and shells of light.
static func dress(age): return "_a" if age <= 3 else ("_c" if age in [8, 9] else ("_d" if age in [10, 11] else ("_e" if age == 12 else ("_f" if age > 12 else ""))))
## Forms that are made here for ages that nobody drew them for: see refit.gd.
const Refit = preload("res://src/refit.gd")
var refitted = {}
## Works of the country that take the look of their age this way, beside those that were drawn for each.
const RENEWED = ["Fence", "Solar", "Hydro dam", "Canal garden", "Gold dredge", "Reef islet", "Pearl bank", "Mulberry grove", "Silo", "Tank", "Glasshouse", "Blocks", "Net buoys", "Haybarn", "Clay store", "Windmill", "Turbine", "Watermill", "Weir"]
func dressed(k, look):
 if meshes.has(k + look): return k + look
 if look == "_f" and meshes.has(k + "_e") or k in RENEWED and look not in ["_a", ""]: return Refit.fit(self, k, look, "_d" if k in ["Solar", "Hydro dam", "Turbine", "Tank"] else "")
 return k
## The name of a model without the letter of its age.
static func plain(k):
 k = Wrecks.base(k)
 return k.left(-2) if k.length() > 2 and k[-2] == "_" and k[-1] in "acdef" else k
func put(out, k, tr, near = 0):
 if dressing: k = dressed(k, dressing)
 var kind = plain(k)
 if kind in LARGE: tr.basis = tr.basis.scaled_local(Vector3.ONE * (1.5 if kind in TALL_WORKS else 1.3))
 if (TALLEST.has(k) or TALLEST.has(kind)) and meshes.has(k):
  if not highs.has(k): highs[k] = maxf(0.0001, meshes[k].get_aabb().end.y)
  tr.basis = tr.basis.scaled_local(Vector3.ONE * minf(1.0, TALLEST.get(k, TALLEST.get(kind)) * 0.001 * width() / (highs[k] * tr.basis.y.length())))
 out.append([k, tr, near])

## The age that ruins are laid out in, while they are.
var past_age = -1
func age_of(id): return past_age if past_age >= 0 else 0 if id < 0 else (g.sim.players[id].age if id < g.sim.players.size() else g.sim.p.age)

## Which map of cut and filled ground each tile wears, and how built up it is. The terrain shader reads the same table.
func write_pads(dirty):
 var w = g.w
 var rows = int(ceil(w.tiles.size() / 64.0))
 if pad_img == null:
  pad_img = Image.create(64, rows, false, Image.FORMAT_RGBAF)
  pad_tex = ImageTexture.create_from_image(pad_img)
  g.terrain_mat.set_shader_parameter("pads", pad_tex)
  for i in w.tiles.size(): pad_img.set_pixel(i % 64, i / 64, Color(0, 0, 0, mark_of(i)))
 for i in dirty:
  pad_img.set_pixel(i % 64, i / 64, Color((age_of(w.tiles[i].owner) + 1.0) / 16.0 if towns.has(i) else 0.0, grading.layer[i] + 2.0 if grading.layer.has(i) else 0.0, towns.get(i, 0.0), mark_of(i)))
 pad_tex.update(pad_img)

## Which landmark's ground a tile wears, plus 128 while a finer copy of its terrain is on show.
## The ground beside a volcano that has outgrown its tile is coloured as part of the mountain.
func ground_mark(i):
 var t = g.w.tiles[i]
 if t.has("natural_id"): return maxf(0.0, g.Planet.Landmarks.mark(t.natural_id))
 for a in t.adj: if g.w.tiles[a].get("natural_id", -1) in [36, 39, 49]: return g.Planet.Landmarks.mark(g.w.tiles[a].natural_id) + 0.25
 return 0.0
func mark_of(i): return ground_mark(i) + 128.0 * int(g.fine_tiles.has(i)) if not g.w.carve.has(i) else ground_of(g.w.carve[i]) + 128.0 * int(g.fine_tiles.has(i))

## The stone a shaped tile shows: that of its trade, or of the wonder that stands on it.
func ground_of(e): return Earthworks.MARK[e.kind] if Earthworks.MARK.has(e.kind) else Estates.STONE[e.d.p]

func stamp_mark(i):
 var c = pad_img.get_pixel(i % 64, i / 64)
 c.a = mark_of(i)
 pad_img.set_pixel(i % 64, i / 64, c)

## Ground people have cut or raised here, as a shape for the terrain itself, or null.
const Earthworks = preload("res://src/earthworks.gd")
const Estates = preload("res://src/estates.gd")
var pools = {}
var draped = {}
## Where the wonders inside cities ended up: place, height, size and turn, by centre tile.
var hearts = {}
## Fronts look south, toward the usual camera, give or take a little.
func sunward(id):
 var p = g.w.tiles[id].p
 var a = yaw_to(p, p + Vector3.DOWN * 0.1)
 return a + 0.5 * (rand(id, 14) - 0.5)

func carving(id, t):
 var w = g.w
 var kind = ""
 var k = t.get("wonder", "")
 # Terraces and pits stay cut into the land when the works on them are struck down.
 var made = t.improvement if t.improvement else t.get("broken", "")
 if t.get("natural_id", 0) > 0 or t.water and not Estates.DATA.get(k, {}).has("i"): return null
 # A town can hold a hill of its own under a wonder, as Athens holds the Acropolis.
 if k == "" and (t.has("urban") or g.sim.city_at(id)):
  for c in g.sim.cities:
   for q in c.get("sites", {}):
    if c.sites[q] != id or q not in Works.HEART or q not in c.built or Estates.DATA[q].get("l", 0.0) <= 0.05: continue
    if w.carve.has(id) and w.carve[id].kind == q: return w.carve[id]
    w.carve.erase(id)
    var e = Estates.seat(self, id, q)
    e.d = e.d.duplicate()
    e.d.erase("v")
    return e
 if Earthworks.MARK.has(k): kind = k
 elif k:
  if not Estates.DATA.has(k) or not Estates.DATA[k].has("c"): return null
  if w.carve.has(id) and w.carve[id].kind == k: return w.carve[id]
  w.carve.erase(id)
  return Estates.seat(self, id, k)
 elif made == "Earth tomb": kind = "Earth mound"
 elif made in ["Quarry", "Earth mound", "Hydro dam", "Gold dredge", "Canal garden"]: kind = made
 elif made == "Mine" and t.kind == "Hills": kind = "Mine"
 elif made in ["Farm", "Plantation"] and t.kind == "Hills":
  kind = "Paddy" if Fields.flooded(t, g.sim.shown_res(t)) else "Terrace"
 if (kind == "" or kind in ["Terrace", "Paddy"]) and Wrecks.mounded(t): kind = "Earth mound"
 if kind == "" or kind in ["Quarry", "Mine"] and stream(id).size(): return null
 if w.carve.has(id) and w.carve[id].kind == kind: return w.carve[id]
 w.carve.erase(id)
 var W = width()
 var yaw = uphill(id)
 var e = {"kind": kind, "width": W, "at": t.p, "seed": rand(id, 8) * TAU, "base": w.landscape(t.p, id)[0]}
 match kind:
  "Earth mound":
   Earthworks.dry_seat(self, id, e)
   # A tomb is a smaller heap than the mounds that whole peoples raised.
   if made == "Earth tomb": e.fit = minf(e.fit, 0.72)
  "Quarry", "Mine":
   # The face is worked back into the hill, so the pit sits a little below the high ground.
   if kind == "Mine": e.at = offset(id, sin(yaw) * 0.05, cos(yaw) * 0.05)
   var wet = t.adj.any(func(j): return w.tiles[j].water or w.tiles[j].river >= 0)
   e.base = maxf(w.landscape(e.at, id)[0] - W * (0.17 if kind == "Quarry" else 0.035), (0.014 if wet else -0.12) * w.lay)
  "Petra":
   yaw = sunward(id)
   var low = 9.0
   for j in 5: low = minf(low, w.landscape(offset(id, 0.08 * (j - 2), 0.15, yaw), id)[0])
   e.base = maxf(0.03 * w.lay, low)
  "Machu Picchu":
   yaw = sunward(id)
   var mean = 0.0
   for j in 8: mean += w.landscape(offset(id, 0.4 * sin(j * TAU / 8.0), 0.4 * cos(j * TAU / 8.0)), id)[0] / 8.0
   e.base = mean / W + 0.27
  "Gold dredge", "Canal garden":
   if stream(id).is_empty(): return null
   return Waters.pond(self, id, e) if kind == "Gold dredge" else Waters.garden(self, id, e)
  "Hoover Dam", "Hydro dam":
   var pts = stream(id)
   if pts.is_empty(): return null
   var best = 0
   for j in pts.size(): if pts[j][0].distance_to(t.p) < pts[best][0].distance_to(t.p): best = j
   e.at = pts[best][0]
   # Downstream runs toward the mouth of whichever reach passes the centre.
   var reach = best / 13 * 13
   var a = maxi(reach, best - 1)
   var b = mini(reach + 12, best + 1)
   yaw = yaw_to(pts[a][0], pts[b][0])
   e.base = w.landscape(e.at, id)[0]
   e.floor = maxf(0.075, pts[best][1] * 1.2)
   e.line = []
   var rows = []
   for r in pts.size() / 13: rows.append(range(r * 13, r * 13 + 13).map(func(n): return pts[n][0]))
   # Join the reach that arrives with the reach that leaves into one line.
   var run = rows[best / 13]
   if best / 13 == 0:
    for r in range(1, rows.size()): if rows[r][12].distance_to(rows[0][0]) < 0.1 * w.spacing:
     run = rows[r] + run
     break
   elif w.tiles[id].river >= 0: run = run + rows[0]
   e.line = run
   if kind == "Hoover Dam":
    # The river leaves the gorge no lower than the country beyond lets it, and runs level from the dam to there.
    e.base = Waters.gorge(self, id, e, yaw)
    e.rim = e.base + W * (0.138 * clampf(e.floor / 0.075, 1.0, 1.35) + 0.022)
    e.runs = [Waters.tail(self, id, e, yaw)]
   if kind == "Hydro dam":
    e.floor = maxf(0.055, pts[best][1] * 1.15)
    e.base = Waters.level(self, id, e.at)
    e.rim = e.base + W * 0.108
    e.runs = [Waters.tail(self, id, e, yaw)]
  "Terrace", "Paddy":
   e.grid = []
   for j in 37:
    var a = j * GOLDEN
    var q = 0.56 * sqrt(j / 36.0)
    var x = sin(a) * q
    var z = cos(a) * q
    e.grid.append(Vector3(x, z, w.landscape(offset(id, x, z, yaw), id)[0]))
 var frame = g.pose(t.p) * Basis(Vector3.UP, yaw)
 e.ex = frame.x
 e.ez = frame.z
 e.yaw = yaw
 e.d = Estates.DATA.get(kind, {})
 e.k = 1.0
 e.mid = 1.0
 e.land = 1.0
 e.lots = []
 return e

func reshape(i, t):
 var w = g.w
 var old = w.carve.get(i, null)
 var now = carving(i, t)
 if old == now and now != null: return
 if now == null: w.carve.erase(i)
 else: w.carve[i] = now
 if old == null and now == null: return
 draped.erase(i)
 streams.erase(i)
 for j in [i] + Array(w.tiles[i].adj): g.stream_lines.erase(j)
 grading.forget(i)
 ways.forget(i)
 greens.erase(i)
 g.recut(i)
 drain(i)
 # A mound is seen from far off, so the coarse ground has to rise too.
 # And water led aside belongs to the coarse mesh, which carries the rivers.
 if "Earth mound" in [old.kind if old else "", now.kind if now else ""] or old and old.has("runs") or now and now.has("runs"): g.reground_soon.call_deferred([i])

func drain(i):
 if pools.has(i) and is_instance_valid(pools[i]): pools[i].queue_free()
 pools.erase(i)

## Trees left standing on reshaped ground, moved to its new surface.
func drape(i, j, tr):
 if grading.maps.has(i):
  var by = grading.lift(tr.origin.normalized(), i)
  if by != 0.0: tr = Transform3D(tr.basis, tr.origin + tr.origin.normalized() * by)
 if not g.w.carve.has(i): return tr
 if not draped.has(i): draped[i] = {}
 if not draped[i].has(j):
  var v = tr.origin.normalized()
  draped[i][j] = Transform3D(tr.basis, v * (tr.origin.length() + g.w.landscape(v, i)[0] - g.w.sample(v, i, true)[0]))
 return draped[i][j]

## The lake behind a dam: level water that fills the canyon and narrows into the river it drowns.
func reservoir(i, e, crest):
 var w = g.w
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var t = w.tiles[i]
 var prev = null
 var wide = [0.0, 0.0]
 var open_from = -1.0
 for k in 25:
  var f = k / 24.0
  var z = lerpf(-0.03, -0.56, f)
  # Follow the drowned river from the dam back to where it enters the tile.
  var mid = 0.0
  var gap = 9.0
  for p in e.line:
   var d = p - e.at
   if absf(d.dot(e.ez) / w.spacing - z) < gap:
    gap = absf(d.dot(e.ez) / w.spacing - z)
    mid = d.dot(e.ex) / w.spacing
  mid *= smoothstep(0.05, 0.25, f)
  # The water reaches as far as the banks do and no further.
  var y = e.base + width() * crest + 0.008
  var side = [0.0, 0.0]
  var shut = true
  for q in 2:
   var x = 0.0
   while x < 0.44 and w.landscape((e.at + (e.ex * (mid + x * (q * 2 - 1)) + e.ez * z) * w.spacing).normalized(), i)[0] < y: x += 0.012
   side[q] = x + 0.012
   if x >= 0.44: shut = false
  if not shut and open_from < 0.0: open_from = f
  if open_from >= 0.0:
   # Where the valley lies open the lake has narrowed to the river that feeds it.
   var end = smoothstep(open_from - 0.05, open_from + 0.3, f)
   if end >= 1.0: break
   for q in 2: side[q] = lerpf(minf(side[q], maxf(wide[q], e.floor * 1.1)), e.floor * 1.1, end)
   y = lerpf(y, Waters.level(self, i, (e.at + (e.ex * mid + e.ez * z) * w.spacing).normalized()), end)
  # Its shore runs on from row to row and never steps.
  if prev: for q in 2: side[q] = clampf(side[q], wide[q] - 0.05, wide[q] + 0.05)
  wide = side
  var row = []
  for n in 9:
   var v = (e.at + (e.ex * (mid + (side[0] if n < 4 else side[1]) * (n - 4) / 4.0) + e.ez * (z - 0.05 * (1.0 - pow((n - 4) / 4.0, 2.0)) * (1.0 - f))) * w.spacing).normalized()
   row.append(v * (g.R + y))
  if prev:
   for n in 8: for q in [[prev, n, -1], [row, n, 0], [prev, n + 1, -1], [row, n, 0], [row, n + 1, 0], [prev, n + 1, -1]]:
    st.set_normal(e.ez)
    st.set_color(Color(t.heat, 1.0, 1.0, 0.0))
    st.set_uv(Vector2(i, 0.8 * pow((q[1] - 4) / 4.0, 2.0)))
    st.set_uv2(Vector2(0.2, 0.0))
    st.add_vertex(q[0][q[1]])
  prev = row
 drain(i)
 pools[i] = g.mesh_node(g.land, st.commit(), g.river_mat)
 pools[i].cast_shadow = 0

## Wear the ground smoother under every town, and lay whatever stands on it again where that has changed.
var lots_worn = {}
func wear(hosts):
 var w = g.w
 var live = {}
 var redo = {}
 for i in hosts:
  var c = hosts[i]
  if c.at != i: continue
  var cores = Works.cores(c)
  var stage = g.sim.stage(c)
  var r = Works.reach(g.sim, c) * (1.0 if stage > 0 else 0.4)
  var sig = [cores, stage, int(minf(r, 0.5) * 20.0)]
  live[i] = true
  if lots_worn.has(i) and lots_worn[i][0] == sig: continue
  var f = w.Easing.field(w, cores, r, stage)
  for j in f.tiles + (lots_worn[i][1].tiles if lots_worn.has(i) else []): redo[j] = true
  lots_worn[i] = [sig, f]
 for i in lots_worn.keys(): if not live.has(i):
  for j in lots_worn[i][1].tiles: redo[j] = true
  lots_worn.erase(i)
 if redo.is_empty(): return
 w.worn.clear()
 for i in lots_worn: for j in lots_worn[i][1].tiles:
  if not w.worn.has(j): w.worn[j] = []
  w.worn[j].append(lots_worn[i][1])
 sure_id = -1
 for j in redo:
  if cache.has(j) and cache[j][0] != "": cache[j][0] = "worn"
  w.carve.erase(j)
  draped.erase(j)
  greens.erase(j)
  grading.forget(j)
  ways.forget(j)
  loosen(j)
 g.reground_soon.call_deferred(redo.keys())

## Where to go on next frame when there was too much new country to furnish in one.
var cursor = 0
var unshown = false
## Chimneys may have changed. They are lit again once everything has been set down.
var smoky = false
## Set as a turn ends: what the others built is then set down a little at a time, a town or a few tiles to a picture.
var gentle = false
## Once a world is open, building goes on for a few milliseconds a frame and then waits for the next one. `work` is what it waits
## on while something is half built: the old town stands until the new one is complete, and whoever asks for a refresh meanwhile
## gets it afterwards. Nothing is asked to wait while a world loads, in tests, or when another part of the game calls `town`.
class Work:
 signal go
var work = null
var slicing = false
var until = 0
var again = false
## While the land is gone over for what has changed, no new ground is cut: a tile further on may still alter its neighbours.
var surveying = false
## Everybody else sees the ground as it is while the town being composed reads it as nature left it.
func rest():
 var was = grading.asleep
 var mine = work
 grading.asleep = false
 slicing = false
 sure_id = -1
 await mine.go
 grading.asleep = was
 slicing = true
 sure_id = -1

func refresh(from = 0):
 if not g.w: return
 if work and not g.title:
  again = true
  return
 again = false
 slicing = g.streaming and paved and not g.Pace.on and not g.title
 if slicing:
  work = Work.new()
  until = Time.get_ticks_usec() + 8000
 var own = slicing
 await furnish(from)
 if not own: return
 work = null
 slicing = false

func furnish(from):
 g.w.fresh()
 sure_id = -1
 cursor = 0
 g.leveled.clear()
 surveying = slicing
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
  if post.type not in ["Envoy", "Free"] or post.at in hosts or not sim.p.seen.has(post.at): continue
  var age = sim.p.age
  if post.has("city"):
   hosts[post.at] = post.city.merged({"owner": post.id}, true)
   sprawl[post.at] = 0.8
   continue
  hosts[post.at] = {"at": post.at, "owner": post.id, "pop": 7 + 2 * age, "built": ["City walls", "Market", "Temple"] if age > 2 else [], "urban": []}
  sprawl[post.at] = 0.8
 for post in sim.posts:
  if post.type != "Warden" or post.at in hosts or not sim.p.seen.has(post.at): continue
  hosts[post.at] = {"at": post.at, "owner": post.id, "pop": 1.4, "built": [], "urban": [], "camp": true}
  sprawl[post.at] = 0.6
 for c in sim.cities:
  if not sim.p.seen.has(c.at): continue
  hosts[c.at] = c
  for i in c.get("urban", []): hosts[i] = c
  var r = Works.reach(sim, c) * (1.0 if sim.stage(c) > 0 else 0.4)
  for i in Works.cores(c):
   sprawl[i] = 1.0
   for j in w.tiles[i].adj:
    if not w.tiles[j].water: sprawl[j] = maxf(sprawl.get(j, 0.0), clampf((r - 0.42) * 0.72, 0.0, 0.8))
 wear(hosts)
 var dirty = []
 var load_ = 0
 for i in range(from, w.tiles.size()):
  var t = w.tiles[i]
  if not g.laid(i): continue
  if g.streaming and (load_ >= 3 if gentle else dirty.size() >= (4 if from > 0 else 12)):
   cursor = i
   break
  var res = sim.shown_res(t) if not t.cooldown else ""
  var site = t.get("wonder", "") + t.get("building", "")
  if t.get("natural_id", 0) > 0: site += t.natural
  if not hosts.has(i):
   var past = Wrecks.beneath(self, t)
   if past: site += "%s!%d" % past.slice(0, 2)
   site += t.get("broken", "") + ("ruined" if t.get("ruined", false) else "") + ("mound" if t.has("strata") and Wrecks.mounded(t) else "") + Fields.idle(sim, i, t, res)
  var season = Almanac.season(sim.turn, t.p.y) if t.improvement in ["Farm", "Plantation"] else 0
  var sig = "" if not (t.improvement or res or site or t.get("road", "") or t.get("cable", false) or t.get("pipe", false) or Dykes.rank(t) or sprawl.has(i)) else "%s|%s|%s|%s|%.2f|%d|%d" % [t.improvement, res, site, t.owner, sprawl.get(i, 0.0), season, age_of(t.owner)]
  var c = hosts.get(i, null) if i in hosts and hosts[i].at == i else null
  if res: sig += "|%.1f" % g.density
  if "Farm" in [t.improvement, t.get("broken", "")]: sig += "|" + t.bio
  var arms = arms_of(i, hosts)
  for k in ["cable", "pipe"]: if t.get(k, false): sig += "|%s%s" % [k, strung(i, k, hosts)]
  if Dykes.rank(t): sig += "|dyke%d" % Dykes.rank(t)
  if arms: sig += "|%s|%d" % [arms, int(age_of(t.owner) >= 5)]
  if c and "City walls" in c.built + c.get("broken", []): sig += "|w%d" % sim.wall_era(c)
  if c: sig += "|%d|%d|%s|%d|%s|%s" % [c.pop, sim.stage(c), c.built.size(), c.get("urban", []).size(), str(c.get("sites", {}).size()) + str(c.get("broken", [])), str(c.get("planetary", false))]
  if not cache.has(i) and sig == "": continue
  if cache.has(i) and cache[i][0] == sig: continue
  changed = true
  if slicing and Time.get_ticks_usec() > until: await rest()
  dirty.append(i)
  load_ += 3 if i in hosts else 1
  loosen(i)
  # What stands there is shown until its successor is finished.
  cache[i] = [sig, cache[i][1] if slicing and cache.has(i) else []]
  if slicing and i in hosts: bare[i] = 1.0
  else: bare.erase(i)
  towns.erase(i)
  if sprawl.has(i): towns[i] = sprawl[i] * (0.4 if i in hosts and sim.stage(hosts[i]) == 0 else 1.0)
  reshape(i, t)
  if not t.water: g.surface_heights[i] = maxf(0.005, level(t.p, i))
 surveying = false
 if dirty:
  # Towns reach over their neighbours, so a change anywhere nearby redraws them.
  for c in sim.cities:
   if cache.has(c.at) and c.at not in dirty and Works.cores(c).any(func(i): return w.tiles[i].adj.any(func(j): return j in dirty)): dirty.append(c.at)
  grading.asleep = true
  for i in dirty:
   grading.drop(i)
   grading.drop("road %d" % i)
   grading.drop(Dykes.mark(i))
   ways.course.erase(i)
   ways.decks.erase(i)
   ways.hubs.erase(i)
  # What stands in the country comes first. Then the roads go round it, and towns are built along the roads.
  var built = {}
  for i in dirty:
   if cache[i][0] == "" or i in hosts: continue
   if slicing and Time.get_ticks_usec() > until: await rest()
   built[i] = []
   await compose(i, built[i], hosts, sprawl)
   grading.survey(i, i, built[i])
  for i in dirty: if cache[i][0] != "":
   if slicing and Time.get_ticks_usec() > until: await rest()
   pave(i, hosts, built)
   # Banks and walls along a river leave gaps for the roads just laid.
   var held = Dykes.draw(self, i)
   if held:
    if not built.has(i): built[i] = []
    built[i].append_array(held)
    if not hosts.has(i): for e in held: grading.lists[i][0].append([e, i, null, e[1].origin])
  for i in dirty:
   if cache[i][0] == "" or i not in hosts: continue
   if slicing and Time.get_ticks_usec() > until: await rest()
   var out = built.get(i, [])
   await compose(i, out, hosts, sprawl)
   if slicing and Time.get_ticks_usec() > until: await rest()
   grading.survey(i, i, out)
   lanes(i)
  grading.asleep = false
  # The new ground and what stands on it are worked out first and then shown together.
  grading.hushed = slicing
  while slicing and grading.stale.size() > 1:
   if Time.get_ticks_usec() > until: await rest()
   grading.bake(grading.stale.keys()[0])
  var touched = grading.settle_down()
  # Whatever stands on ground that anyone has since cut or filled moves with it.
  var fresh = {}
  for i in dirty: if cache[i][0] == "": fresh[i] = []
  for key in grading.lists.keys():
   if key not in dirty and not grading.lists[key][1].keys().any(func(j): return touched.has(j)): continue
   if slicing and Time.get_ticks_usec() > until: await rest()
   fresh[key] = grading.settle(key)
  grading.speak()
  for key in fresh:
   cache[key][1] = fresh[key]
   packs.erase(key)
   if key in hosts: reseat(key, fresh[key])
  for i in touched:
   if i not in dirty: dirty.append(i)
   loosen(i)
   g.wood_cache.erase(i)
   if not w.tiles[i].water: g.surface_heights[i] = maxf(0.005, level(w.tiles[i].p, i))
  if work: for i in g.leveled: g.bare_height(i)
  # A wood that came into view meanwhile may have been fitted round a town that was not there yet.
  if work: for i in dirty: g.wood_cache.erase(i)
  write_pads(dirty)
  smoky = true
 unshown = unshown or changed
 if cursor == 0: gentle = false
 if cursor > 0 and band >= 0: return
 if smoky: g.stacks()
 smoky = false
 if slicing and Time.get_ticks_usec() > until: await rest()
 if unshown: g.grove_band = -1
 changed = lay_roads(hosts) or unshown
 unshown = false
 if changed or band < 0: stream_in(true)
 stock()

func compose(i, out, hosts, sprawl):
 var sim = g.sim
 var t = g.w.tiles[i]
 var res = sim.shown_res(t) if not t.cooldown else ""
 if hosts.has(i):
  bare[i] = 1.0
  if hosts[i].at == i: await town(hosts[i], out)
  return
 if t.get("natural_id", 0) > 0: landmark(i, t, out)
 if t.get("wonder", ""):
  wonder(i, t.wonder, out)
  return
 for k in ["cable", "pipe"]: if t.get(k, false): string_up(i, k, hosts, out)
 var first_ = out.size()
 holding = i
 holds = []
 if w_mound(i): hold(t.p, i, 0.23)
 var broken = t.get("broken", "") if not t.improvement else ""
 var past = Wrecks.beneath(self, t)
 var idle = Fields.idle(sim, i, t, res)
 # Fields are laid out around what is already there. Anything else is raised first, and the past keeps to its edge.
 var first = t.improvement in Fields.SPREAD or broken in Fields.SPREAD or t.improvement + broken + res == ""
 if first:
  if past: Wrecks.leave(self, i, t, past, out)
  if idle: Fields.strew(self, i, t, idle, out)
 var from = out.size()
 if t.improvement: infrastructure(i, t, res, out)
 elif broken:
  # What was struck down stays where it stood, burnt and half gone, until somebody mends it.
  t.improvement = broken
  infrastructure(i, t, "" if t.water else res, out)
  t.improvement = ""
  Wrecks.ravage(self, out, from, i, Wrecks.HURT)
  bare[i] = maxf(bare.get(i, 0.0), 0.7)
 elif res: deposit(i, t, res, out)
 if t.get("building", ""):
  var v = offset(i, 0.0, 0.0) if t.improvement not in ["Farm", "Plantation", "Pasture"] else offset(i, 0.2, 0.12, rand(i, 4) * TAU)
  from = out.size()
  put(out, model_for(t.building, t.owner), spot(v, i, rand(i, 9) * TAU, 1.5))
  ashore_all(i, out, from)
  if t.get("ruined", false): Wrecks.ravage(self, out, from, i, Wrecks.HURT)
 if not first:
  if past: Wrecks.leave(self, i, t, past, out)
  if idle: Fields.strew(self, i, t, idle, out)
 holding = -1
 clear_water(i, out, first_)

## Things that belong in the water or beside it, and may stand in it.
const WET = ["Harbor", "Watermill", "Weir", "Polder", "Skiff", "Trawler", "Net", "Pier", "Dock", "Boat", "Bridge", "Dam", "Paddy", "Rice", "Jetty", "Pump", "Lock", "Levee", "Dike", "Buoy", "Reed", "Raft", "Fish", "Offshore", "Lotus", "Rush", "Sea wall"]
static func wades(k): return WET.any(func(q): return k.begins_with(q))
## Whether a place lies between a river and the bank or wall that holds it, where nothing is built.
func before_wall(v: Vector3, id: int) -> bool:
 var raised = Dykes.rank(g.w.tiles[id])
 if raised == 0: return false
 for p: Array in stream(id): if v.distance_to(p[0]) / g.w.spacing < p[1] + (0.075 if raised == 2 else 0.1): return true
 return false
## Whether all of what a thing stands on is on dry land.
func footing(k, tr, id):
 if not (watery(id) or g.w.tiles[id].adj.any(func(a): return g.w.tiles[a].water)) or not meshes.has(k): return true
 var form: AABB = meshes[k].get_aabb()
 var c = form.get_center()
 # A wide building is felt for along its walls and floor as well as at its corners, so that no pool lies under its middle.
 var cells = clampi(ceili(maxf(form.size.x, form.size.z) * tr.basis.x.length() / width() / 0.07), 1, 6)
 for j in cells + 1: for k_ in cells + 1:
  var v = (tr * Vector3(c.x + form.size.x * (float(j) / cells - 0.5), 0.0, c.z + form.size.z * (float(k_) / cells - 0.5))).normalized()
  var at = g.w.locate(v, id)
  if g.w.tiles[at].water or not dry(v, at, 0.012) or level(v, at) < 0.006 or before_wall(v, at): return false
 return true
## Whatever was laid out on a tile keeps clear of its water with all of its foot: a building moves up the bank, and a
## field that would lie in the pool is not sown.
func clear_water(i, out, from):
 if g.w.tiles[i].water or not watery(i): return
 var j = from
 var tried = -1
 var shrunk = 0
 while j < out.size():
  var e = out[j]
  if wades(e[0]) or footing(e[0], e[1], i):
   j += 1
   continue
  if not grading.hard(e[0]):
   out.remove_at(j)
   continue
  var form: AABB = meshes[e[0]].get_aabb()
  var room = 0.5 * Vector2(form.size.x, form.size.z).length() * e[1].basis.x.length() / width()
  var was = e[1].origin.normalized()
  var v = ashore(was, i, room)
  var up = e[1].origin.length() - g.R - level(was, i)
  var set_down = func(to): return Transform3D(Basis(Quaternion(was, to)) * e[1].basis, to * (g.R + level(to, i) + up))
  var home = v if g.w.locate(v, i) == i and depth(v, i) >= 0.02 and footing(e[0], set_down.call(v), i) else Vector3.ZERO
  # Between the pools of a marsh the nearest firm ground may lie on any side.
  for n in range(1, 60):
   if home != Vector3.ZERO: break
   var q = 0.045 * sqrt(float(n))
   v = offset(i, local_to(i, was).x + sin(n * GOLDEN) * q, local_to(i, was).y + cos(n * GOLDEN) * q)
   if depth(v, i) < 0.06 or not footing(e[0], set_down.call(v), i): continue
   if range(from, j).any(func(o): return grading.hard(out[o][0]) and out[o][1].origin.normalized().distance_to(v) < room * 0.9 * g.w.spacing): continue
   home = v
  if home == Vector3.ZERO:
   # Where no ground is wide enough, a smaller one of the same kind is tried before it is given up.
   e[1].basis = e[1].basis.scaled(Vector3.ONE * 0.75)
   shrunk = shrunk + 1 if tried == j else 1
   tried = j
   if shrunk > 2: out.remove_at(j)
   else: out[j][1] = e[1]
   continue
  out[j][1] = set_down.call(home)
  j += 1

func w_mound(i): return g.w.carve.has(i) and g.w.carve[i].kind == "Earth mound"

## Whatever was added to a tile since `from` steps out of the river, by as much as its own foot needs.
func ashore_all(i, out, from):
 if stream(i).is_empty() and not pool(i): return
 for n in range(from, out.size()):
  var e = out[n]
  if e[2] == 1 or not meshes.has(e[0]): continue
  var box: AABB = meshes[e[0]].get_aabb()
  var at: Vector3 = e[1].origin.normalized()
  var v = ashore(at, i, minf(0.2, 0.5 * maxf(box.size.x, box.size.z) * e[1].basis.x.length() / width() + 0.012))
  if v.distance_to(at) < 0.002 * g.w.spacing: continue
  var tr = e[1]
  tr.origin = v * (e[1].origin.length() + level(v, i) - level(at, i))
  out[n] = [e[0], tr, e[2]]

func shatter(out, from, i): Wrecks.ravage(self, out, from, i, Wrecks.HURT)

## Natural wonders whose overhangs, towers and falling water no height field can hold.
func landmark(i, t, out):
 var w = g.w
 match t.natural_id:
  1: bare[i] = 0.3
  24:
   if i == t.wonder_center: jungle_ledges(i, 24, out)
  25:
   bare[i] = 0.35
   if i == t.wonder_center: goat_island(i, out)
  26, 31:
   bare[i] = 0.2 if t.natural_id == 26 else 0.45
   # Pines on the meadows' edge and wherever the rim is broken enough to hold soil.
   for j in 210:
    var a = j * GOLDEN
    var r = 0.6 * sqrt((j + 0.5) / 210.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if slope(v, i) < 0.55 and ground_ok(v, i, 0.02, 0.6) and w.detail.get_noise_3dv(v * 5.0) > (-0.1 if t.natural_id == 26 else 0.1): put(out, "Redwood_%d" % (j % 3), spot(v, i, a, 0.2 + 0.12 * rand(i, j), 0.004), 1)
  27:
   # Scalesia woods in the garua, prickly pear on the dry slopes, and tortoises between them.
   for j in 150:
    var a = j * GOLDEN
    var r = 0.56 * sqrt((j + 0.5) / 150.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if w.locate(v, i) != i: continue
    var y = level(v, i)
    if y < 0.012 or slope(v, i) > 0.7: continue
    if y > 0.036 and y < 0.09 and w.detail.get_noise_3dv(v * 6.0) > -0.12: put(out, "Cloud forest", spot(v, i, a, 0.42 + 0.25 * rand(i, j), 0.004), 1)
    elif y < 0.05 and j % 4 == 0 and slope(v, i) < 0.4: put(out, "Tortoise", spot(v, i, rand(i, j) * TAU, 1.0 + 0.35 * rand(i, j + 9), 0.0, 0.6))
  29:
   # Lenga woods along the foot of the massif, never up on the rock.
   bare[i] = 0.8
   for j in 150:
    var a = j * GOLDEN
    var r = 0.6 * sqrt((j + 0.5) / 150.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if slope(v, i) > 0.5 or not ground_ok(v, i, 0.02, 0.17) or w.detail.get_noise_3dv(v * 5.0) < -0.05: continue
    put(out, "Redwood_%d" % (j % 3), spot(v, i, a, 0.13 + 0.07 * rand(i, j), 0.004), 1)
  28, 33: bare[i] = 0.3
  48: bare[i] = 0.72
  16:
   # Cloud forest on the fallen rock below the walls, and only here and there a tuft on the bare summit.
   bare[i] = 0.93
   for j in 260:
    var a = j * GOLDEN
    var r = 0.62 * sqrt((j + 0.5) / 260.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    var y = level(v, i) - w.Landmarks.lift_of(w, t)
    if w.locate(v, i) != i or slope(v, i) > 0.9 or y > 0.2 and j % 9: continue
    if ground_ok(v, i, 0.02, 0.9): put(out, "Cloud forest", spot(v, i, a, (0.34 if y < 0.2 else 0.16) + 0.16 * rand(i, j), 0.004), 1)
  3: bare[i] = 0.85
  34: bare[i] = 0.75
  35:
   # Atlantic forest on every slope that holds soil, and palms behind the beaches.
   bare[i] = 0.4
   for j in 240:
    var a = j * GOLDEN
    var r = 0.6 * sqrt((j + 0.5) / 240.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if w.locate(v, i) != i or slope(v, i) > 0.7 or not ground_ok(v, i, 0.022, 0.34): continue
    put(out, "Cloud forest", spot(v, i, a, 0.34 + 0.24 * rand(i, j), 0.004), 1)
  36:
   bare[i] = 0.75
   if meshes.has("San Juan"): put(out, "San Juan", spot(offset(i, 0.36, -0.3), i, 2.2, 1.0, 0.004, 0.0))
  37:
   # Forest fills the flats and stops at the foot of every hill.
   bare[i] = 0.8
   for j in 200:
    var a = j * GOLDEN
    var r = 0.6 * sqrt((j + 0.5) / 200.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if w.locate(v, i) == i and slope(v, i) < 0.22 and level(v, i) < w.Landmarks.lift_of(w, t) + 0.02 and ground_ok(v, i, 0.02, 0.3): put(out, "Cloud forest", spot(v, i, a, 0.22 + 0.16 * rand(i, j), 0.004), 1)
  42:
   # Kapoks stand out of the canopy, palms lean over the bank, and lily pads as broad as a boat lie in the slack water.
   bare[i] = 0.1
   for j in 200:
    var a = j * GOLDEN
    var r = 0.6 * sqrt((j + 0.5) / 200.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if w.locate(v, i) != i or not ground_ok(v, i, 0.02, 0.4): continue
    if j % 6 == 0: put(out, "Kapok", spot(v, i, a, 0.85 + 0.35 * rand(i, j), 0.004), 0)
    else: put(out, "Cloud forest", spot(v, i, a, 0.34 + 0.24 * rand(i, j), 0.004), 1)
   var run = stream(i)
   for j in run.size():
    if j % 3: continue
    var side = g.pose(run[j][0]).x
    if j + 1 < run.size(): side = (run[j + 1][0] - run[j][0]).cross(run[j][0]).normalized()
    for e in [-1.0, 1.0]:
     var v = (run[j][0] + side * e * run[j][1] * w.spacing * (0.72 + 0.12 * rand(i, j))).normalized()
     if w.locate(v, i) == i: put(out, "Victoria lily", spot(v, i, j * GOLDEN, 0.8 + 0.4 * rand(i, j + 9), -0.004), 1)
  43:
   # Lontar palms and tamarinds in the folds of the hills, and the dragons out on the open grass and the pink sand.
   var shown = 0
   for j in 60:
    var a = j * GOLDEN + 1.0
    var r = 0.06 + 0.42 * sqrt((j + 0.5) / 60.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if shown > 7 or j % 4 or level(v, i) < 0.02 or slope(v, i) > 0.6: continue
    shown += 1
    put(out, "Komodo dragon", spot(v, i, a * 1.7, 1.1 if shown == 1 else 0.85, 0.0, 0.7))
  51:
   # Palms and big shade trees on the islands, and herds that have walked across a desert to drink.
   for j in 60:
    var a = j * GOLDEN
    var r = 0.55 * sqrt((j + 0.5) / 60.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if w.locate(v, i) != i or w.Landmarks.delta(w, t.wonder_center, v).x > 0.02 or w.detail.get_noise_3dv(v * 6.0) < 0.06: continue
    put(out, "Savannah palm", spot(v, i, a, 1.3 + 0.7 * rand(i, j), 0.003), 1)
   var herd = 0
   for j in 40:
    var a = j * GOLDEN + i
    var r = 0.1 + 0.36 * sqrt((j + 0.5) / 40.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if herd > 4 or w.Landmarks.delta(w, t.wonder_center, v).x > 0.01: continue
    herd += 1
    put(out, "~Elephant", spot(v, i, a * 1.7, 0.9 if herd % 3 else 0.6, 0.0, 0.7))
  44:
   if i == t.wonder_center:
    var ax = w.facet(i, 44)
    var c = w.Landmarks.CAVE
    var v = (ax[2] + (ax[0] * c.x + ax[1] * (c.y + 0.045)) * w.spacing).normalized()
    var v2 = (ax[2] + (ax[0] * c.x + ax[1] * (c.y - 0.2)) * w.spacing).normalized()
    var tr = spot(v, w.locate(v, i), yaw_to(v, v2), 1.0)
    tr.origin = v * (g.R - 0.004)
    put(out, "Saint Paul cave", tr)
  45:
   bare[i] = 0.8
   if i == t.wonder_center:
    var ax = w.facet(i, 45)
    var v = (ax[2] + ax[0] * 0.16 * w.spacing).normalized()
    put(out, "O'Brien's Tower", spot(v, w.locate(v, i), 0.4, 1.0, 0.003))
  46:
   for j in 260:
    var a = j * GOLDEN
    var r = 0.62 * sqrt((j + 0.5) / 260.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    var y = level(v, i)
    if w.locate(v, i) == i and y > 0.02 and y < 0.26 and slope(v, i) < 1.5: put(out, "Redwood_%d" % (j % 3), spot(v, i, a, 0.09 + 0.06 * rand(i, j), 0.006), 1)
  47:
   bare[i] = 0.85
   if i == t.wonder_center:
    for j in 60:
     var u = along(i, 47, -0.55 + 0.5 * rand(i, j), (rand(i, j + 40) - 0.5) * 1.0)
     if w.locate(u, i) == i and ground_ok(u, i, 0.02, 0.3) and slope(u, i) < 0.7: put(out, "Cardon", spot(u, i, j * GOLDEN, 0.8 + 0.5 * rand(i, j + 80), 0.002), 1)
  48:
   # Casuarinas and tree ferns on the outer slopes, tussock on the sand's edge, nothing at all on the ash.
   bare[i] = 0.4
   for j in 240:
    var a = j * GOLDEN
    var r = 0.64 * sqrt((j + 0.5) / 240.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if r < 0.5 or w.locate(v, i) != i or slope(v, i) > 0.9 or not ground_ok(v, i, 0.02, 0.3): continue
    put(out, "Cloud forest", spot(v, i, a, 0.45 + 0.25 * rand(i, j), 0.004), 1)
  41:
   # Black pines above the cliffs, autumn woods up the mountain, palms by the shore; the fields and the crater stay open.
   bare[i] = 0.3
   for j in 260:
    var a = j * GOLDEN
    var r = 0.62 * sqrt((j + 0.5) / 260.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    var y = level(v, i)
    if y < 0.02 or slope(v, i) > 0.85 or y > 0.17 or w.locate(v, i) != i: continue
    if y < 0.06 and w.detail.get_noise_3dv(v * 6.0) < 0.06: continue
    var tint = rand(i, j)
    if y > 0.075 and tint > 0.45: put(out, "Autumn wood_%d" % (j % 3), spot(v, i, a, 1.15 + 0.5 * rand(i, j + 5), 0.003), 1)
    elif y < 0.05 and tint > 0.72: put(out, "Cloud forest", spot(v, i, a, 0.2 + 0.1 * tint, 0.003), 1)
    else: put(out, "Black pine", spot(v, i, a, 1.2 + 0.6 * rand(i, j + 5), 0.003), 1)
  38:
   # Dragon's blood trees over the tableland.
   for j in 130:
    var a = j * GOLDEN
    var r = 0.62 * sqrt((j + 0.5) / 130.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    var y = level(v, i)
    if y < 0.03 or slope(v, i) > 0.7 or y > 0.2: continue
    put(out, "Dragon tree_%d" % (j % 2), spot(v, i, a, 0.55 + 0.4 * rand(i, j), 0.002))
  39:
   bare[i] = 0.3
   for j in 160:
    var a = j * GOLDEN
    var r = 0.6 * sqrt((j + 0.5) / 160.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if w.locate(v, i) == i and slope(v, i) < 0.6 and ground_ok(v, i, 0.03, 0.26) and w.detail.get_noise_3dv(v * 5.0) > -0.05: put(out, "Cloud forest", spot(v, i, a, 0.24 + 0.16 * rand(i, j), 0.004), 1)
  40: bare[i] = 0.55
  30:
   # Bare limestone, with a tuft of trees on a crown here and there and a little bamboo by the water.
   bare[i] = 0.94
   for j in 460:
    var a = j * GOLDEN
    var r = 0.6 * sqrt((j + 0.5) / 460.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    if w.locate(v, i) != i or slope(v, i) > 2.4: continue
    if level(v, i) > w.Landmarks.lift_of(w, t) + 0.06:
     if j % 6 == 0: put(out, "Cloud forest", spot(v, i, a, 0.42 + 0.3 * rand(i, j), 0.004), 1)
    elif j % 38 == 0 and depth(v, i) > 0.03 and ground_ok(v, i, 0.03, 0.5): put(out, "Moso_%d" % (j % 3), spot(v, i, a, 0.34 + 0.12 * rand(i, j)))
  32:
   bare[i] = 1.0
   # Canes stand shoulder to shoulder on both sides of one winding path.
   for j in 58:
    var a = j * GOLDEN
    var r = 0.52 * sqrt((j + 0.5) / 58.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    var q = (v - t.p) / w.spacing
    var ax = w.facet(i, 32)
    if absf(q.dot(ax[1]) - w.Landmarks.grove_path(q.dot(ax[0]))) < 0.075 or not ground_ok(v, i, 0.02, 0.9): continue
    put(out, "Moso_%d" % (j % 3), spot(v, i, a * 3.0, 0.6 + 0.42 * rand(i, j)))
  5, 20, 22: bare[i] = 0.97
  6:
   # Old growth in the fog belt: tallest and closest along the shore, then smaller and farther apart until, a tile
   # inland, the last of them stand scattered in the ordinary woods.
   var middle = w.tiles[i].wonder_center
   if i == middle:
    var group = w.Landmarks.table(w, i)
    var shore = {}
    for a in group: for b in w.tiles[a].adj: for c in [b] + w.tiles[b].adj: if w.tiles[c].water and w.tiles[c].kind != "Lake": shore[c] = true
    for a in group: for b in [a] + w.tiles[a].adj:
     if w.tiles[b].water or b != a and (b in group or shore.has(-b - 1) or w.tiles[b].has("natural_id")): continue
     if b != a: shore[-b - 1] = true
     for j in 40:
      var a_ = j * GOLDEN + rand(b, 2) * TAU
      var r = 0.56 * sqrt((j + 0.5) / 40.0)
      var v = offset(b, sin(a_) * r, cos(a_) * r)
      if w.locate(v, b) != b: continue
      var gap = 1.6
      for c in shore: if c >= 0: gap = minf(gap, v.distance_to(w.tiles[c].p) / w.spacing - 0.5)
      var near_ = exp(-pow(maxf(0.0, gap) / 0.62, 1.5)) * (1.0 if b in group else 0.55)
      if rand(b, j + 7) > 0.12 * float(b in group) + near_ or not ground_ok(v, b, 0.03, 1.4): continue
      put(out, "Redwood_%d" % (j % 3), spot(v, b, a_, (0.68 + 0.66 * near_) * (0.85 + 0.35 * rand(b, j))))
  8, 10, 14: bare[i] = 0.9
  9: bare[i] = 1.0
  11:
   bare[i] = 0.93
  52:
   # The pines round the clearing are ordinary woods: see Habitat.
   pass
  53:
   bare[i] = 1.0
   # Date palms at Ein Gedi, and nothing else that grows.
   if i == t.wonder_center:
    var ax = w.facet(i, 53)
    for j in 26:
     var v = (ax[2] + (ax[0] * (-0.12 + 0.05 * sin(j * 2.4) * (1 + j % 3)) + ax[1] * (-0.27 + 0.03 * cos(j * 1.7))) * w.spacing).normalized()
     if level(v, w.locate(v, i)) > w.Landmarks.tarn(w, i, 53) + 0.006 and slope(v, w.locate(v, i)) < 0.7: put(out, "Palm", spot(v, w.locate(v, i), j * 1.3, 0.75 + 0.3 * rand(i, j), 0.003))
  56:
   # The forest crowds the brink, and lets its roots and creepers down toward the water.
   var pool = w.Landmarks.tarn(w, i, 56) * w.lay
   for j in 46:
    var a = j * TAU / 46.0 + 0.08 * rand(i, j)
    var r = 0.33
    var top = level(offset(i, sin(a) * r, cos(a) * r), i)
    while r > 0.12 and level(offset(i, sin(a) * (r - 0.006), cos(a) * (r - 0.006)), i) > top - 0.02: r -= 0.006
    var v = offset(i, sin(a) * (r - 0.004), cos(a) * (r - 0.004))
    var hang = spot(v, i, a + PI, 1.0, 0.0)
    hang.origin = v * (g.R + top)
    var long = (top - pool) * (0.55 + 0.6 * rand(i, j + 60))
    hang.basis = g.pose(v) * Basis(Vector3.UP, a + PI) * Basis.from_scale(Vector3(0.17 * g.cell_scale(), long, 0.17 * g.cell_scale()))
    put(out, "Liana_%d" % (j % 3), hang)
    if j % 4 == 1: put(out, "Palm", spot(offset(i, sin(a) * (r + 0.045), cos(a) * (r + 0.045)), i, a, 0.55 + 0.35 * rand(i, j), 0.004), 1)
  54:
   # Small horses and sheep on the green rim.
   var grazing = 0
   for j in 110:
    var a = j * GOLDEN
    var r = 0.56 * sqrt((j + 0.5) / 110.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    var y = level(v, i)
    if w.locate(v, i) != i or y < 0.025 or y > 0.085 or slope(v, i) > 0.4: continue
    if j % 6 == 0 and grazing < 5:
     grazing += 1
     put(out, "~Horse" if grazing % 3 == 0 else "~Sheep", spot(v, i, a * 1.7, 0.95, 0.0, 0.7))
  12, 13:
   # Trees take hold on every ledge and summit.
   for j in 420:
    var a = j * GOLDEN
    var r = 0.52 * sqrt((j + 0.5) / 420.0)
    var v = offset(i, sin(a) * r, cos(a) * r)
    var y = level(v, i)
    if t.water and y < 0.035 or slope(v, i) > 1.1: continue
    var high = t.water or y > level(t.p, i) + 0.12
    if high or j % 5 == 0: put(out, "Cloud forest", spot(v, i, a, (0.5 if high else 0.8) + 0.35 * rand(i, j), 0.004), 1)
  17: bare[i] = 0.35
  18: bare[i] = 0.8
  19: bare[i] = 0.4
  21:
   bare[i] = 1.0
   # Ice broken from the front drifts out across the bay.
   for j in 9:
    var v = along(i, 21, 0.94 + 0.32 * rand(i, j), (rand(i, j + 20) - 0.5) * 0.9)
    var q = w.locate(v, i)
    if w.tiles[q].water: put(out, "Berg_%d" % (j % 2), afloat(v, rand(i, j + 40) * TAU, 0.55 + 0.6 * rand(i, j + 60)))
  23:
   bare[i] = 0.86
   # All over the plain, far apart, no two alike: old squat giants, tall slim ones, and saplings.
   var stood = []
   for j in 44:
    var a_ = j * GOLDEN + rand(i, 71) * TAU
    var r = 0.6 * sqrt((j + 0.5) / 44.0) * (0.92 + 0.16 * rand(i, j + 80))
    var v = offset(i, sin(a_) * r, cos(a_) * r)
    if w.locate(v, i) != i or not ground_ok(v, i, 0.04): continue
    if stood.any(func(o): return o.distance_to(v) < 0.105 * w.spacing): continue
    stood.append(v)
    var age = rand(i, j + 90)
    var tr = spot(v, i, rand(i, j + 100) * TAU, 0.34 + 0.8 * age * age + 0.12 * rand(i, j + 110))
    var girth = 0.78 + 0.6 * rand(i, j + 120)
    tr.basis = tr.basis * Basis.from_scale(Vector3(girth, 1.3 - 0.35 * girth, girth))
    put(out, "Baobab_%d" % (int(rand(i, j + 130) * 3.0) % 3), tr)

## The woods of Goat Island, between the two falls of Niagara.
func goat_island(i, out):
 var L = g.w.Landmarks
 for j in 26:
  var v = L.gorge_rim(g.w, i, 25, L.GOAT + (rand(i, j) - 0.5) * 0.1, 0.012 + 0.06 * rand(i, j + 40))[0]
  put(out, "Redwood_%d" % (j % 3), spot(v, g.w.locate(v, i), j * GOLDEN, 0.1 + 0.05 * rand(i, j + 80), 0.004), 1)

## Rain forest on the plateau behind the brink, right up to the water.
func jungle_ledges(i, k, out):
 var w = g.w
 var L = w.Landmarks
 for j in 90:
  var v = L.gorge_rim(w, i, k, lerpf(-1.25, 1.25, (j + rand(i, j + 500)) / 90.0), 0.13 + 0.2 * rand(i, j + 600))[0]
  if L.feed_at(w, i, k, v).x < 0.3: continue
  put(out, "Cloud forest", spot(v, w.locate(v, i), j * GOLDEN, 0.36 + 0.3 * rand(i, j + 700), 0.004), 1)

## A point so far along the way a wonder faces and so far to its side, in tile widths.
func along(i, k, f, s):
 var ax = g.w.facet(i, k)
 return (g.w.tiles[i].p + (ax[0] * f + ax[1] * s) * g.w.spacing).normalized()

func face_yaw(i, k):
 var p = g.w.tiles[i].p
 return yaw_to(p, p + g.w.facet(i, k)[0] * 0.05)

## Buildings with a look of their own. The rest borrow a close relation.
const LOOKS = {"Riad": "Stone madrasa", "Sun lodge": "Ger camp", "Land-grant college": "Library", "Apadana": "Museum", "Registan": "Stone madrasa", "Coffee house": "Museum", "Mahavihara": "Library", "Gopuram": "Pyramid shrine", "Svan tower": "Kurgan", "Sukiennice": "Market", "Sankore hall": "Library", "Bruk": "Forge", "Trelleborg": "Ikanda", "Wat": "Stupa", "Kaiserpfalz": "Forum", "Ispán castle": "Barracks", "Motte and bailey": "Barracks", "Meeting house": "Courthouse", "Palatine school": "Library", "Madrasa": "Stone madrasa", "Külliye": "Temple", "Ibadat Khana": "Museum", "Hermitage": "Museum", "Nemeton": "Kurgan", "Candi bentar": "Pyramid shrine", "Kilombo": "Ikanda", "Exerzierhaus": "Barracks", "House of Wisdom": "Library", "Tablet house": "Library", "Royal library": "Library", "Arogyasala": "Pagoda", "Edubba": "Library", "Syssitia": "Barracks", "Straight road": "Workshop", "Rostra": "Forum", "Imperial observatory": "Observatory", "Wagon ring": "Ger camp", "Feitoria": "Harbor", "Polder mill": "Windmill", "City of David": "Forum", "Chinampa": "Garden", "Iron forge": "Forge", "Salon": "Museum", "City walls": "", "Sawmill": "Sawmill shed", "Manor": "Villa", "Guild hall": "Workshop", "Electronics plant": "Laboratory", "Research lab": "Laboratory", "Quantum lab": "Fusion plant", "Antimatter reactor": "Fusion plant", "Arcology": "Arc_0"}
## How large a civic building is drawn.
func stature(model, _k):
 if model == "Arc_0": return 1.9
 if not statures.has(model):
  # Public buildings come out near one another: about twice a house, the great ones a little more and the small ones a little less.
  var box = meshes[model].get_aabb()
  var span = 1.65 * maxf(maxf(box.size.x, box.size.z), box.end.y) / width()
  statures[model] = 1.65 * clampf(pow(0.108 / maxf(0.001, span), 0.6), 0.8, 1.2)
 return statures[model]
var statures = {}

## The country home of whoever holds this land.
func farmhouse(t, n):
 var age = age_of(t.owner)
 if age < 2: return "Home_1_%d" % (n % 3)
 return "Home_%d_2" % age if age >= 10 else "Home_%d_%s_%d" % [age, climate(t), 2 if n % 3 else 1]

## Every fort covers as much ground as the one of the Middle Era does, whatever measure its model was made in.
const FORT = 2
func fort_size(era):
 var wide = func(k):
  var b = meshes[k].get_aabb()
  return maxf(0.001, maxf(b.size.x, b.size.z))
 return wide.call("Fort_%d" % FORT) / wide.call("Fort_%d" % era)

func model_for(k, owner = -1):
 var plain_ = form_of(k, owner)
 var look = dress(age_of(owner))
 # Wonders are left as their builders made them. Whatever else has no form for this age is brought up to date.
 if look in ["_a", ""] or k in g.sim.WONDERS or plain_ == "" or plain_[-2] == "_" and plain_[-1] in "acdef" and (look != "_f" or plain_[-1] == "f"): return plain_
 return Refit.fit(self, k if plain_.trim_suffix("_e") == k else plain_, look, born(k))
## The look of the age in which a building is first known: its plain form belongs to that one.
func born(k):
 var tech = g.sim.BUILD[k][0] if g.sim.BUILD.has(k) else ""
 return dress(g.sim.lore.nodes[tech].age) if tech is String and g.sim.lore.nodes.has(tech) else ""
func form_of(k, owner = -1):
 if k == "Palace" and owner >= 0 and owner < g.sim.players.size(): return "Palace_%d" % g.sim.root(g.sim.players[owner].civ)
 if k == "Temple" and owner >= 0 and owner < g.sim.players.size():
  var civ = g.sim.CIVS[g.sim.players[owner].civ][0]
  if civ in ["Han", "China", "Japan"]: return "Pagoda"
  if civ in ["Aztec", "Aztecs", "Maya", "Inca"]: return "Pyramid shrine"
  if civ == "Maurya": return "Stupa"
 if k == "Sacred site" and owner >= 0 and owner < g.sim.players.size():
  return g.sim.Faiths.SITES.get(g.sim.players[owner].get("site", ""), ["", {}, k])[2]
 var age = age_of(owner)
 var look = dress(age)
 if look and meshes.has(k + look): return k + look
 if k == "Smelter": return "Smelter_a" if age < 9 else "Smelter_d"
 return k if meshes.has(k) else LOOKS.get(k, k)

func wonder(i, k, out):
 var e = g.w.carve.get(i)
 bare[i] = 0.97
 if e and e.d.has("c"):
  put(out, k, Transform3D((g.pose(e.at) * Basis(Vector3.UP, e.yaw)).scaled_local(Vector3.ONE * width() * e.k), e.at * (g.R + e.base)))
  pond(i, e)
 elif e: carved_wonder(i, k, e, out)
 else:
  bare[i] = 0.5
  great_wall(i, out)
  e = {"d": Estates.DATA[k], "at": g.w.tiles[i].p, "ex": g.pose(g.w.tiles[i].p).x, "ez": g.pose(g.w.tiles[i].p).z, "yaw": 0.0, "k": 1.0, "mid": 1.0, "land": 1.0, "seed": 0.0, "width": width(), "base": 0.0, "lots": []}
 Estates.dress(self, i, e, out)

func pond(i, e):
 var mesh = Estates.water(self, i, e)
 drain(i)
 if mesh:
  pools[i] = g.mesh_node(g.land, mesh, g.river_mat)
  pools[i].cast_shadow = 0

## Works that stand in ground shaped for them: only the masonry is a model, the rock is the land.
func carved_wonder(i, k, e, out):
 bare[i] = 0.97
 match k:
  "Hoover Dam":
   var wide = 0.84 * clampf(e.floor / 0.075, 1.0, 1.35)
   put(out, k, Transform3D((g.pose(e.at) * Basis(Vector3.UP, e.yaw)).scaled_local(Vector3.ONE * width() * wide), e.at * (g.R + e.base)))
   reservoir(i, e, 0.165 * wide)
  "Machu Picchu":
   put(out, k, spot(g.w.tiles[i].p, i, e.yaw, 1.0))
   # Houses stand on the terraces below the citadel.
   for j in 26:
    var v = offset(i, lerpf(-0.18, 0.18, rand(i, j + 60)), lerpf(0.11, 0.3, rand(i, j + 90)), e.yaw)
    if g.w.landscape(v, i)[4].w > 0.9 and slope(v, i) < 0.9: put(out, "Inca house", spot(v, i, e.yaw + 0.2 * (rand(i, j) - 0.5), 0.85), 1)
   for j in 200:
    var a = j * GOLDEN
    var q = 0.46 * sqrt((j + 0.5) / 200.0)
    var v = offset(i, sin(a) * q, cos(a) * q)
    if g.w.landscape(v, i)[4].w < 0.03 and slope(v, i) < 1.9:
     put(out, "Cloud forest", spot(v, i, a, 0.7 + 0.5 * rand(i, j), 0.004), 1)
  "Petra": put(out, k, spot(offset(i, 0.0, -0.01, e.yaw), i, e.yaw, 1.0))

## The wall climbs from one side of its tile to the other along the highest ground.
func great_wall(i, out):
 var w = g.w
 var t = w.tiles[i]
 # Where it belongs to a city beside it the wall itself is drawn with the city, and here stands the garrison's beacon.
 for c in g.sim.cities:
  if "Great Wall" not in c.built or c.get("sites", {}).get("Great Wall", -1) != i: continue
  if i not in w.tiles[c.at].adj: break
  bare[i] = 0.6
  var best = t.p
  var most = -9.0
  for j in 40:
   var v = offset(i, sin(j * GOLDEN) * 0.03 * sqrt(j), cos(j * GOLDEN) * 0.03 * sqrt(j))
   if ground_ok(v, i, 0.09, 0.6) and level(v, i) > most:
    most = level(v, i)
    best = v
  out.append(["Great Wall", spot(best, i, yaw_to(best, w.tiles[c.at].p), 1.1), 0])
  return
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
 var line = joints(points, i)
 chain("Wall span", line, i, out, 2, 0.62, 0, 0.1)
 for k in range(5, 44, 11): out.append(["Great Wall", spot(points[k], i, yaw_to(points[k], points[k + 1]), 0.85), 0, {"at": line[k]}])

## The Great Wall of a city rings the six tiles about it. Of all the lines it could take it follows the high ground and the
## gentle grades; it keeps back from every shore and leaves the water to guard itself, stands off on both banks of a
## river, and opens in a gate wherever a road goes through.
const RING = 132
func long_wall(c, out):
 var w = g.w
 var W = width()
 var rows = []
 for k in RING:
  var a = TAU * k / RING
  var row = []
  for n in 7:
   var r = 1.12 + 0.05 * n
   var v = offset(c.at, sin(a) * r, cos(a) * r)
   var id = w.locate(v, c.at)
   var wet = w.tiles[id].water
   if not wet: for e in [[0.17, 0.0], [-0.17, 0.0], [0.0, 0.17], [0.0, -0.17]]: if w.tiles[w.locate(offset(c.at, sin(a) * r + e[0], cos(a) * r + e[1]), id)].water: wet = true
   var h = w.landscape(v, id)[0]
   if h < 0.014 or w.tiles[id].get("natural_id", 0) > 0 or w.carve.has(id) and depth(v, id) > 0.12: wet = true
   row.append([v, id, h / W, wet, not wet and dry(v, id, 0.03)])
  rows.append(row)
 # The cheapest way round: each step weighs the climb, the turn, the height of the ground and what is lost to water.
 var cost = [rows[0].map(func(_q): return 0.0)]
 var back = [[]]
 for k in range(1, RING + 1):
  var now = rows[k % RING]
  var was = rows[k - 1]
  var line_ = []
  var from = []
  for n in 7:
   var least = INF
   var pick = 0
   for m in range(maxi(0, n - 1), mini(7, n + 2)):
    var toll = cost[k - 1][m] + 1.6 * absf(now[n][2] - was[m][2]) + 0.05 * absi(n - m)
    if toll < least:
     least = toll
     pick = m
   line_.append(least - 0.12 * now[n][2] + 0.04 * float(now[n][3]) + 0.012 * absf(n - 3))
   from.append(pick)
  cost.append(line_)
  back.append(from)
 var at = 3
 for n in 7: if cost[RING][n] < cost[RING][at]: at = n
 var pick_ = []
 for k in range(RING, 0, -1):
  pick_.push_front(float(at))
  at = back[k][at]
 # Eased, so that no length stands at a hard angle to the next, and the ends of the ring meet.
 for pass_ in 4: pick_ = range(RING).map(func(k): return 0.5 * pick_[k] + 0.25 * (pick_[k - 1] + pick_[(k + 1) % RING]))
 var far = range(RING).map(func(k): return 1.12 + 0.05 * pick_[k - 1])
 # Roads that pass: where, and at what turn of the ring.
 var doors = []
 for i in [c.at] + Array(w.tiles[c.at].adj):
  for j in ways.course.get(i, {}):
   var way = ways.course[i][j]
   for k in range(1, way[0].size()):
    var p = grading.local(grading.point(i, way[0][k].x, way[0][k].y), c.at)
    var q = grading.local(grading.point(i, way[0][k - 1].x, way[0][k - 1].y), c.at)
    var x = fposmod(atan2(p.x, p.y), TAU) / TAU * RING
    var r = lerpf(far[int(x) % RING], far[(int(x) + 1) % RING], fposmod(x, 1.0))
    if (p.length() < r) == (q.length() < r): continue
    if way[2].any(func(b): return k >= b[0] - 1 and k <= b[1] + 1): continue
    if doors.all(func(d): return absf(angle_difference(d[0], x / RING * TAU)) > 0.22): doors.append([x / RING * TAU, r])
 var ring = []
 for k in RING:
  var a = TAU * k / RING
  if doors.all(func(d): return absf(angle_difference(d[0], a)) * d[1] > 0.1): ring.append([a, far[k], -1, 0])
 for k in doors.size(): for e in [-1, 1]: ring.append([fposmod(doors[k][0] + e * 0.066 / doors[k][1], TAU), doors[k][1], k, e])
 ring.sort_custom(func(x, y): return x[0] < y[0])
 var line = joints(ring.map(func(q): return offset(c.at, sin(q[0]) * q[1], cos(q[0]) * q[1])), c.at)
 var good = func(v, id):
  if w.tiles[id].water or w.tiles[id].get("natural_id", 0) > 0 or w.landscape(v, id)[0] < 0.014 or not dry(v, id, 0.012) or w.carve.has(id) and depth(v, id) > 0.12: return false
  var b = g.pose(v)
  for e in 12: if w.tiles[w.locate((v + (b.x * sin(e * TAU / 12) + b.z * cos(e * TAU / 12)) * 0.14 * w.spacing).normalized(), id)].water: return false
  return true
 var m = ring.size()
 var firm = line.map(func(q): return good.call(q[0], q[1]))
 var has = []
 for k in m:
  var q = (k + 1) % m
  var mid = line[k][0].lerp(line[q][0], 0.5).normalized()
  has.append(not (ring[k][2] >= 0 and ring[k][2] == ring[q][2]) and firm[k] and firm[q] and good.call(mid, w.locate(mid, c.at)))
 # A scrap of wall between two gaps guards nothing.
 for k in m:
  if has[k] and not has[k - 1]:
   var n = 0
   while n < m and has[(k + n) % m]: n += 1
   if n < 4: for q in n: has[(k + q) % m] = false
 for d in doors:
  var v = offset(c.at, sin(d[0]) * d[1], cos(d[0]) * d[1])
  var id = w.locate(v, c.at)
  if good.call(v, id): put(out, "Town gate", spot(v, id, yaw_to(w.tiles[c.at].p, v), 1.95))
 var since = 0
 for k in m:
  if has[k]: chain("Wall span", [line[k], line[(k + 1) % m]], c.at, out, 2, 0.62, 0, 0.1)
  since += 1
  if (has[k] or has[k - 1]) and (has[k] != has[k - 1] or since >= 11 and ring[k][2] < 0):
   since = 0
   out.append(["Great Wall", spot(line[k][0], line[k][1], yaw_to(line[k - 1][0], line[(k + 1) % m][0]), 0.85), 0, {"at": line[k]}])

## Crop choice follows the deposit, then climate, then varies by field.
## Hillside fields: short rows laid along each bench, a village on the broadest one.
func terraces(i, t, res, out, crops):
 bare[i] = 0.93
 var season = Almanac.season(g.sim.turn, t.p.y)
 var short = Fields.grown(t, res, season)
 var wet = g.w.carve[i].kind == "Paddy"
 var homes = 0
 for a in range(-9, 10):
  for b in range(-9, 10):
   var x = (a + 0.5 * (b & 1)) * 0.05
   var z = b * 0.043
   var v = offset(i, x, z)
   if depth(v, i) < 0.1: continue
   if taken_up(v, i) or g.w.landscape(v, i)[4].w < 0.93 or not dry(v, i, 0.04): continue
   # Rows run across the slope, so aim them by the lie of the hill rather than of the bench.
   var e = g.w.carve[i]
   var p = Vector2(v.dot(e.ex), v.dot(e.ez)) / g.w.spacing - Vector2(e.at.dot(e.ex), e.at.dot(e.ez)) / g.w.spacing
   var dx = Earthworks.swell(e, p.x + 0.03, p.y) - Earthworks.swell(e, p.x - 0.03, p.y)
   var dz = Earthworks.swell(e, p.x, p.y + 0.03) - Earthworks.swell(e, p.x, p.y - 0.03)
   var yaw = atan2(dx, dz) + e.yaw
   if rand(i, a * 31 + b) < 0.05 and homes < 5:
    homes += 1
    put(out, farmhouse(t, homes) if homes < 5 else "Barn", spot(v, i, yaw + PI, 0.95), 1)
    continue
   var k = Fields.crop(self, t, res, int(rand(i, b + 20) * 17.0)) if not wet else "Rice"
   var tr = spot(v, i, yaw, 1.0)
   tr.basis = tr.basis.scaled_local(Vector3(0.52, 1.1 * (1.0 if crops else short), 0.36))
   put(out, k, tr, 1)

## Round the pool of an oasis the fields lie in rings that follow its bank, with a gap for the yard.
func grove(i, t, res, out, crops, turn, short):
 for ring in 3:
  var far = POOL + 0.075 + ring * 0.084
  var many = int(TAU * far / 0.122)
  for k in many:
   var a = TAU * (k + 0.5 * (ring % 2)) / many
   if absf(angle_difference(a, 0.0)) < 0.115 / far: continue
   var v = offset(i, cos(a) * far, sin(a) * far, turn)
   if depth(v, i) < 0.1 or not ground_ok(v, i, 0.03, 0.7): continue
   if not crops and rand(i, ring * 40 + k) < 0.1: continue
   var kind = Fields.crop(self, t, res, int(rand(i, ring * 9 + int(k / 3.0)) * 17.0))
   var tr = spot(v, i, turn - a + PI / 2.0, 1.0, 0.0, 1.0)
   tr.basis = tr.basis.scaled_local(Vector3(1.0, 1.35 * short if not crops else 1.25, 1.0))
   put(out, kind, tr, 1)
 return Vector2(POOL + 0.12, 0.0)

func farm(i, t, res, out, crops):
 if g.w.carve.has(i) and g.w.carve[i].kind in ["Terrace", "Paddy"]:
  terraces(i, t, res, out, crops)
  return
 var turn = rand(i, 1) * PI
 var season = Almanac.season(g.sim.turn, t.p.y)
 var short = Fields.grown(t, res, season)
 var yard = Vector2(0.245, 0.0).rotated(rand(i, 2) * TAU)
 bare[i] = 0.88
 if pool(i): yard = grove(i, t, res, out, crops, turn, short)
 else: for a in range(-3, 4):
  for b in range(-5, 6):
   var x = a * 0.118
   var z = b * 0.08
   if Vector2(x, z).distance_to(yard) < 0.115: continue
   var v = offset(i, x, z, turn)
   if depth(v, i) < 0.16 + 0.07 * rand(i, a * 13 + b): continue
   if not ground_ok(v, i, 0.045, 0.62): continue
   var lot = int(floor((a + 3) / 3.0)) * 4 + int(floor((b + 5) / 3.0))
   if not crops and rand(i, lot + 40) < 0.12: continue
   var k = Fields.crop(self, t, res, int(rand(i, lot) * 17.0))
   var tr = spot(v, i, turn, 1.0, 0.0, 1.0)
   if not crops: tr.basis = tr.basis.scaled_local(Vector3(1.0, 1.35 * short, 1.0))
   else: tr.basis = tr.basis.scaled_local(Vector3(1.0, 1.25, 1.0))
   if k == "Rice": put(out, "Paddy", spot(v, i, turn, 1.0, 0.0, 1.0), 1)
   put(out, k, tr, 1)
   # Hedges and fences part the fields.
   if (b + 5) % 3 == 0 and a % 2 == 0: Fields.part(self, t, offset(i, x + 0.03, z - 0.041, turn), i, turn, out)
 var centre = offset(i, yard.x, yard.y, turn)
 var style = climate(t)
 if level(centre, i) < 0.014 or not dry(centre, i, 0.05): centre = offset(i, -yard.x, -yard.y, turn)
 var pieces = [["Farmhouse" if style == "wood" and age_of(t.owner) in range(6, 10) else farmhouse(t, i), 0.0, 0.0, 1.35], ["Barn", 0.075, 0.02, 1.3], ["Haystack", 0.03, 0.062, 1.2], ["Haystack", 0.055, 0.075, 1.0], ["Kiosk", -0.055, 0.03, 0.9]]
 var age = age_of(t.owner)
 if crops: pieces = [["Villa", 0.0, 0.0, 1.25], ["Barn", 0.085, 0.02, 1.1], [farmhouse(t, i), -0.06, 0.05, 1.0]]
 # The yard grows with the times: clay stores and ricks, then a timbered barn, then silos, and at last houses of glass.
 if age < 4:
  pieces = [[farmhouse(t, i), 0.0, 0.0, 1.3], ["Clay store", 0.07, 0.015, 1.2], ["Clay store", 0.07, -0.03, 1.0], ["Haystack", 0.03, 0.062, 1.1]]
  if age >= 2: pieces += [["Haybarn", -0.065, 0.03, 1.1], [farmhouse(t, i + 1), 0.02, -0.07, 1.05]]
 elif age < 7: pieces.append(["Haybarn", 0.02, -0.07, 1.2])
 else:
  pieces.append(["Silo", 0.1, -0.03, 1.2])
  if age >= 9: pieces.append(["Silo", 0.128, -0.03, 1.1])
  if age >= 11:
   pieces = pieces.filter(func(p): return p[0] not in ["Haystack", "Kiosk"])
   pieces += [["Glasshouse", 0.02, 0.07, 1.25], ["Glasshouse", 0.02, 0.115, 1.25]]
  if age >= 13: pieces.append(["Glasshouse", -0.07, 0.07, 1.25])
 for p in pieces:
  var v = (centre + (g.pose(centre) * Basis(Vector3.UP, turn) * Vector3(p[1], 0, p[2])) * g.w.spacing).normalized()
  if ground_ok(v, i, 0.03, 0.8): put(out, p[0], spot(v, i, turn + PI * 0.5 * int(rand(i, p[1] * 90) * 4), p[3]))

func ring_fence(i, r, out, centre = Vector2.ZERO):
 var n = maxi(8, int(TAU * r / 0.07))
 for k in n:
  if k == 0: continue
  var pair = []
  for e in [-0.5, 0.5]:
   var a = TAU * (k + e) / n
   pair.append(offset(i, centre.x + sin(a) * r, centre.y + cos(a) * r))
  if pair.all(func(v): return ground_ok(v, i, 0.02, 0.9)): chain("Fence", joints(pair, i, false), i, out, 0, 1.16, 1)

func herd(i, k, n, r, out, size = 1.0, centre = Vector2.ZERO):
 for j in n:
  var a = j * GOLDEN + rand(i, j) * 2.0
  var q = r * sqrt((j + 0.6) / n)
  var v = offset(i, centre.x + sin(a) * q, centre.y + cos(a) * q)
  if ground_ok(v, i, 0.05, 0.6): put(out, "~" + k, spot(v, i, rand(i, j + 60) * TAU, beast_scale(k) * size * (0.88 + 0.14 * rand(i, j + 7)), 0.0, 0.6), 1)

## Beasts that stand among houses share one scale with them: true to each other, but the small ones helped a little.
func herd_scale(k): return 2.75 * pow(0.015 / maxf(0.004, heights.get("~" + k, 0.015)), 0.42)

## Every other kind of deposit fills a patch of about the same size, however large its model was cut.
var fits_ = {}
func even(k):
 if not fits_.has(k):
  var box = meshes[k].get_aabb()
  var grown = COVER.has(k)
  fits_[k] = clampf(minf((0.082 if grown else 0.084) / maxf(0.001, maxf(box.size.x, box.size.z)), (0.061 if grown else 0.046) / maxf(0.001, box.end.y)), 0.35, 1.6)
 return fits_[k]

func scale_of(k):
 if k == "Tribal": return 5.2 * pow(0.014 / maxf(0.004, heights.get("~Tribal", 0.012)), 0.5)
 return herd_scale(k) * 1.06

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
 var from = out.size()
 var age = age_of(t.owner)
 dressing = dress(age)
 lay_works(i, t, res, out)
 dressing = ""
 if t.improvement in LANDED: ashore_all(i, out, from)
 if t.improvement in GEARED: gear(i, "Gear_%d" % clampi(age, 0, 14), out, from)

const GEARED = ["Farm", "Plantation", "Pasture", "Mine", "Quarry", "Lumber mill", "Camp", "Windmill", "Fort", "Sky dome", "Launch pad", "Missile silo", "Oil well", "Coal plant", "Nuclear plant", "Geothermal plant", "Oil plant", "Wind farm", "Solar farm", "Hydro dam", "Gold dredge", "Mulberry grove"]
## Works that belong on solid ground, wherever a river crosses their tile.
const LANDED = ["Mine", "Quarry", "Lumber mill", "Camp", "Fort", "Airport", "Launch pad", "Missile silo", "Mulberry grove", "Platform mound", "Moai", "Standing stone", "Stone alignment", "Stone circle", "Earth tomb", "Windmill", "Sky dome", "Oil well", "Coal plant", "Nuclear plant", "Geothermal plant", "Oil plant", "Wind farm", "Solar farm"]
## The tools of the trade, which change with every age, stand on open ground beside the works.
func gear(i, k, out, from):
 var W: float = width()
 var held = []
 for n in range(from, out.size()):
  var e = out[n]
  if e[2] == 0 and meshes.has(e[0]):
   var box = meshes[e[0]].get_aabb()
   held.append([e[1] * box.get_center(), 0.5 * Vector2(box.size.x, box.size.z).length() * e[1].basis.x.length()])
 var left = 2
 for j in 60:
  var a = j * GOLDEN + rand(i, 31) * TAU
  var q = 0.1 + 0.25 * j / 60.0
  var v = offset(i, sin(a) * q, cos(a) * q)
  if depth(v, i) < 0.09 or not ground_ok(v, i, 0.04, 0.6): continue
  var tr = spot(v, i, a, 1.6, 0.0, 0.6)
  if held.any(func(h): return h[0].distance_to(tr.origin) < h[1] * 0.85 + 0.026 * W): continue
  put(out, k, tr, 1)
  held.append([tr.origin, 0.12 * W])
  left -= 1
  if left == 0: return

func lay_works(i, t, res, out):
 var w = g.w
 var k = t.improvement
 var yaw = rand(i, 1) * TAU
 match k:
  "Farm": farm(i, t, res, out, false)
  "Plantation": farm(i, t, res, out, true)
  "Moai":
   bare[i] = 0.7
   var out_to = Vector3.ZERO
   for j in t.adj: if g.w.tiles[j].water: out_to += g.w.tiles[j].p - t.p
   var turned = yaw_to(t.p, t.p + out_to) if out_to.length() > 0.001 else yaw
   put(out, "Moai", spot(t.p, i, turned, 0.55))
  "Mulberry grove", "Platform mound":
   bare[i] = 0.9
   put(out, k, spot(t.p, i, yaw, 1.15))
  "Earth mound": bare[i] = 0.4
  "Standing stone":
   bare[i] = 0.35
   put(out, k, spot(offset(i, dry_seat(i)[0].x, dry_seat(i)[0].y), i, yaw, 0.95))
  # Every stone of a ring, a row or a tomb stands on its own piece of ground, wherever that rises or falls.
  "Stone alignment":
   bare[i] = 0.5
   var seat = dry_seat(i)
   var east = sunward(i)
   for j in 15:
    var row = Vector2((int(j / 5) - 1) * 0.075, (j % 5 - 2) * 0.088).rotated(-east) * seat[1] + seat[0]
    put(out, "Row stone_%d" % j, spot(offset(i, row.x, row.y), i, east, 0.85 * lerpf(0.5, 1.0, seat[1])))
  "Stone circle":
   bare[i] = 0.45
   var seat = dry_seat(i)
   for j in 16:
    var a = TAU * j / 14.0 + yaw
    var far = (0.13 if j < 14 else (0.19 if j == 14 else 0.0)) * seat[1]
    put(out, "Ring stone_%d" % j, spot(offset(i, seat[0].x + sin(a) * far, seat[0].y + cos(a) * far), i, a, 0.55 * lerpf(0.5, 1.0, seat[1])))
  "Earth tomb":
   bare[i] = 0.45
   var heap = g.w.carve.get(i, {})
   var mid = local_to(i, heap.at) if heap.has("at") else Vector2.ZERO
   var wide = 0.24 * heap.get("fit", 1.0)
   var way_in = sunward(i)
   put(out, "Tomb door", spot(offset(i, mid.x + sin(way_in) * wide * 0.74, mid.y + cos(way_in) * wide * 0.74), i, way_in, 0.8))
   for j in 20:
    var a = way_in + 0.36 + (TAU - 0.72) * j / 19.0
    put(out, "Kerb stone_%d" % (j % 3), spot(offset(i, mid.x + sin(a) * wide * 0.92, mid.y + cos(a) * wide * 0.92), i, a, 0.75))
  "Reef islet", "Pearl bank": put(out, k, afloat(t.p, yaw, 1.15))
  "Fish trap":
   for j in 2: put(out, k, afloat(offset(i, 0.13 - 0.26 * j, 0.05 * j, yaw), yaw + 0.5 * j, 1.0 - 0.2 * j, i))
   put(out, "Skiff", afloat(offset(i, 0.02, 0.2, yaw), yaw + 1.0, 1.1, i))
   sea_life(res, [afloat(offset(i, -0.05, -0.24, yaw), yaw, 1.0, i)], out)
  "Pasture":
   bare[i] = 0.74
   var animal = {"Sheep": "Sheep", "Horses": "Horse", "Camels": "Camel", "Llamas": "Llama"}.get(res, "Cow")
   var c = Vector2(0.03, 0.02)
   ring_fence(i, 0.255, out, c)
   herd(i, animal, 5, 0.19, out, 0.62, c)
   var v = offset(i, 0.1, -0.31, 0.0)
   if ground_ok(v, i, 0.03, 0.9): put(out, "Haybarn" if age_of(t.owner) < 4 else "Ranch", spot(v, i, 0.2, 1.4))
   if age_of(t.owner) >= 8:
    v = offset(i, 0.17, -0.3, 0.0)
    if ground_ok(v, i, 0.02, 0.9): put(out, "Silo", spot(v, i, 0.2, 1.1))
   scatter(i, "Haystack", 3, 0.28, 0.33, 1.1, out)
  "Mine":
   bare[i] = 0.6
   var a = uphill(i)
   var face = 0.175 if w.carve.has(i) else 0.19
   put(out, "Adit", spot(offset(i, sin(a) * face, cos(a) * face), i, a + PI, 1.4 if w.carve.has(i) else 1.7, 0.012))
   # The winding gear stands on whichever side of the mouth is dry, and clear of the heaps.
   var pit = offset(i, sin(a + 2.3) * 0.1, cos(a + 2.3) * 0.1)
   var ease = slope(pit, i) if dry(pit, i, 0.06) else 9.0
   for turn in [-2.3, 2.7, -2.7, 3.1]:
    var v = offset(i, sin(a + turn) * 0.13, cos(a + turn) * 0.13)
    if dry(v, i, 0.06) and slope(v, i) < ease - 0.12:
     ease = slope(v, i)
     pit = v
   put(out, "Headframe", spot(pit, i, a + 0.6, 1.5))
   for e in [[-2.0, 0.18, 1.7, 0.0], [3.2, 0.23, 1.3, 2.0]]:
    var v = offset(i, sin(a + e[0]) * e[1], cos(a + e[0]) * e[1])
    if dry(v, i, 0.085): put(out, "Spoil", spot(v, i, a + e[3], e[2], 0.004, 1.0))
   for j in 2: put(out, "Hut_%s_%d" % [climate(t), j], spot(ashore(offset(i, sin(a + 1.5 + j * 0.45) * 0.24, cos(a + 1.5 + j * 0.45) * 0.24), i, 0.045), i, a + j, 1.2))
   var ore = "Gems" if res in Works.GEMS and not meshes.has(res) else res
   # What the shaft brings up breaks the surface all round it and lies heaped by the mouth, so that anyone can tell gold from coal.
   if meshes.has(ore):
    put(out, ore, spot(offset(i, sin(a - 1.1) * 0.12, cos(a - 1.1) * 0.12), i, yaw, 1.5 * even(ore), 0.0, 0.6))
    for j in 7:
     var b = a + 1.9 + j * 0.62
     var v = offset(i, sin(b) * (0.24 + 0.05 * (j % 3)), cos(b) * (0.24 + 0.05 * (j % 3)))
     if ground_ok(v, i, 0.03, 1.2): put(out, ore, spot(v, i, rand(i, j) * TAU, even(ore) * (0.95 + 0.4 * rand(i, j + 2)), 0.0, 0.8))
  "Quarry":
   bare[i] = 0.68
   # Cranes and cut stone on the floor, a second crane on the benches, offices on the lip.
   put(out, "Quarry pit", spot(ashore(t.p, i, 0.1), i, yaw, 1.15))
   put(out, "Quarry pit", spot(ashore(offset(i, sin(yaw + 2.0) * 0.17, cos(yaw + 2.0) * 0.17), i, 0.08), i, yaw + 2.4, 0.9))
   var ring = 0
   for j in 40:
    var a = j * GOLDEN + yaw
    var q = 0.09 + 0.24 * j / 40.0
    var v = offset(i, sin(a) * q, cos(a) * q)
    if slope(v, i) < 0.3 and dry(v, i, 0.045):
     put(out, "Blocks", spot(v, i, a, 0.85), 1)
     ring += 1
     if ring > 9: break
   var lip = uphill(i) + PI
   put(out, "Workshop", spot(ashore(offset(i, sin(lip) * 0.34, cos(lip) * 0.34), i, 0.06), i, lip, 0.9, 0.0, 0.5))
   put(out, "Hut_%s_0" % climate(t), spot(ashore(offset(i, sin(lip + 0.35) * 0.34, cos(lip + 0.35) * 0.34), i, 0.045), i, lip, 1.0, 0.0, 0.5))
   put(out, "Spoil", spot(ashore(offset(i, sin(lip - 0.5) * 0.35, cos(lip - 0.5) * 0.35), i, 0.06), i, lip, 1.6, 0.004, 1.0))
   if res in ["Marble"]: scatter(i, res, 2, 0.2, 0.27, 1.0, out)
  "Lumber mill":
   bare[i] = 0.55
   put(out, "Sawmill shed", spot(offset(i, 0.03, 0.02, yaw), i, yaw, 1.6))
   for j in 3: put(out, "Logs", spot(offset(i, -0.1 + 0.055 * j, 0.13 - 0.02 * j, yaw), i, yaw + 0.3 * j, 1.35))
   put(out, "Hut_%s_0" % climate(t), spot(offset(i, 0.14, -0.08, yaw), i, yaw + 1.0, 1.2))
   scatter(i, "Stump", 22, 0.12, 0.27, 1.5, out, 1)
  "Camp":
   bare[i] = 0.35
   put(out, "Lodge cabin", spot(offset(i, 0.0, 0.0, yaw), i, yaw, 1.7))
   put(out, "Hut_%s_1" % climate(t), spot(offset(i, 0.1, 0.05, yaw), i, yaw + 1.2, 1.1))
   scatter(i, "Logs", 2, 0.08, 0.12, 0.8, out)
   if res: deposit(i, t, res, out)
  "Fishing boats" when not t.water:
   for j in 3:
    var a = rand(i, j) * TAU
    put(out, "Trawler" if age_of(t.owner) >= 6 else "Skiff", adrift(i, 0.28 + 0.2 * j, [0.35, -0.4, 0.3][j], a, 1.7))
    put(out, "Net buoys", adrift(i, 0.36 + 0.2 * j, [-0.4, 0.35, -0.35][j], a, 1.3))
   sea_life(res, [adrift(i, 0.5, 0.0, yaw, 1.0)], out)
  "Fishing boats":
   for j in 3:
    var a = yaw + j * 2.2
    put(out, "Trawler" if age_of(t.owner) >= 6 else "Skiff", afloat(offset(i, sin(a) * 0.17, cos(a) * 0.17), a + 1.2, 1.7, i))
    put(out, "Net buoys", afloat(offset(i, sin(a + 0.6) * 0.23, cos(a + 0.6) * 0.23), a, 1.4, i))
   sea_life(res, [afloat(t.p, yaw, 1.0, i), afloat(offset(i, sin(yaw + 1.1) * 0.3, cos(yaw + 1.1) * 0.3), yaw + 2.0, 1.0, i)], out)
  "Windmill":
   bare[i] = 0.4
   var a = uphill(i)
   put(out, "Windmill", spot(offset(i, sin(a) * 0.14, cos(a) * 0.14), i, a + PI, 1.75))
   scatter(i, "Haystack", 3, 0.2, 0.3, 1.1, out)
  "Sea wall":
   sea_line(i, out)
  "Fort":
   # A fort looks like the age of whoever holds it.
   var era = g.sim.era_of(age_of(t.owner))
   bare[i] = 0.72
   put(out, "Fort_%d" % era, spot(t.p, i, yaw, 1.75 * fort_size(era)))
   if era < 3: scatter(i, "Hut_%s_0" % climate(t), 4, 0.27, 0.32, 1.0, out)
  "Airport":
   bare[i] = 0.85
   put(out, model_for("Airport", t.owner), spot(t.p, i, yaw, 1.75))
  "Sky dome":
   # A domed hall, with the tanks of air that it holds the sky with.
   bare[i] = 0.7
   # Beside an oasis or a river it stands on the bank.
   var hall = offset(i, sin(yaw) * 0.32, cos(yaw) * 0.32) if t.get("oasis", false) else t.p
   for j in 12:
    if dry(hall, i, 0.1): break
    hall = offset(i, sin(j * TAU / 12.0) * 0.2, cos(j * TAU / 12.0) * 0.2)
   put(out, "Observatory", spot(hall, i, yaw, 3.2))
   scatter(i, "Tank", 5, 0.25, 0.31, 1.4, out)
  "Launch pad":
   bare[i] = 0.8
   put(out, "Spaceport", spot(t.p, i, yaw, 1.5))
   scatter(i, "Tank", 4, 0.24, 0.32, 1.2, out)
  "Missile silo":
   bare[i] = 0.7
   put(out, "Missile silo", spot(t.p, i, yaw, 2.4))
  "Oil well":
   bare[i] = 0.7
   for j in 3: put(out, "Pumpjack", spot(offset(i, sin(yaw + j * 2.1) * 0.15, cos(yaw + j * 2.1) * 0.15), i, yaw + j, 1.5))
   put(out, "Derrick", spot(t.p, i, yaw, 1.5))
   for j in 3: put(out, "Tank", spot(offset(i, 0.2 + 0.055 * (j % 2), -0.06 + 0.06 * j, yaw), i, yaw, 1.3))
   put(out, "Seep", spot(offset(i, -0.17, -0.1, yaw), i, yaw, 1.2, -0.003, 1.0))
  "Coal plant", "Nuclear plant", "Geothermal plant", "Oil plant":
   bare[i] = 0.8
   var v = t.p
   for j in 12:
    if dry(v, i, 0.13): break
    v = offset(i, sin(j * TAU / 12.0) * 0.16, cos(j * TAU / 12.0) * 0.16)
   put(out, k, spot(v, i, yaw, 1.7))
   if k == "Coal plant": put(out, "Spoil", spot(ashore(offset(i, 0.2, 0.2, yaw), i, 0.06), i, yaw, 1.5))
  "Hydro dam":
   var e = w.carve.get(i)
   if e == null: return
   bare[i] = 0.55
   put(out, k, Transform3D((g.pose(e.at) * Basis(Vector3.UP, e.yaw)).scaled_local(Vector3.ONE * width() * 1.5), e.at * (g.R + e.base + 0.02 * width())))
   reservoir(i, e, 0.078)
  "Gold dredge":
   var e = w.carve.get(i)
   if e == null: return
   bare[i] = 0.6
   put(out, k, Transform3D((g.pose(e.at) * Basis(Vector3.UP, e.yaw)).scaled_local(Vector3.ONE * width() * 1.15), e.at * (g.R + e.base)))
   # Washed gravel heaped along the bank behind it.
   for j in 14:
    var a = e.yaw + PI + 2.2 * (rand(i, j) - 0.5)
    var v = (e.at + (g.pose(e.at) * Vector3(sin(a), 0, cos(a))) * (0.17 + 0.1 * rand(i, j + 20)) * w.spacing).normalized()
    if depth(v, i) > 0.15 and ground_ok(v, i, 0.045, 0.6): put(out, "Spoil", spot(v, i, a, 0.7 + 0.5 * rand(i, j + 40), 0.004), 1)
  "Canal garden":
   var e = w.carve.get(i)
   if e == null: return
   bare[i] = 0.7
   put(out, k, Transform3D((g.pose(e.at) * Basis(Vector3.UP, e.yaw)).scaled_local(Vector3.ONE * width() * e.k), e.at * (g.R + e.base)))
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
  "Power lines" when not t.get("cable", false):
   var c = null
   for x in g.sim.cities: if x.owner == t.owner and (c == null or w.near(x.at, i) < w.near(c.at, i)): c = x
   var to = w.tiles[c.at].p if c else w.tiles[t.adj[0]].p
   var masts = []
   for j in 7:
    var v = (t.p + (to - t.p).slide(t.p).normalized() * (j - 3) * 0.15 * w.spacing).normalized()
    v = ashore(v, i, 0.03)
    if level(v, w.locate(v, i)) > 0.012:
     put(out, "Pylon", spot(v, w.locate(v, i), yaw_to(t.p, to), 0.92))
     masts.append(v)
    else: masts.append(null)
   for j in 6: if masts[j] != null and masts[j + 1] != null: chain("Cables", joints([masts[j], masts[j + 1]], i, false), i, out, 2, 1.472, 1, 1.0)

## A place on the water of a navigable river: how far along it, and how far across from its middle.
func adrift(i, along, across, yaw, size, lift = 0.004):
 var line = g.river_lines(i, {i: true})[0]
 var at = line[clampi(roundi(along * (line.size() - 1)), 0, line.size() - 1)]
 var side = at[4].cross(at[0]).normalized()
 var v = (at[0] + side * at[1] * across).normalized()
 return Transform3D((g.pose(v) * Basis(Vector3.UP, yaw)).scaled_local(Vector3.ONE * size * width()), v * (g.R + at[2] + lift))

func afloat(v, yaw, size, id = -1):
 return Transform3D((g.pose(v) * Basis(Vector3.UP, yaw)).scaled_local(Vector3.ONE * size * width()), v * (g.R + 0.004 + (maxf(0.0, g.water_top(v, id)) if id >= 0 else 0.0)))

const COVER = {"Wheat": 62, "Barley": 62, "Corn": 48, "Rice": 60, "Potatoes": 44, "Cotton": 44, "Sugar": 46, "Tea": 50, "Cocoa": 24, "Coffee": 28, "Spices": 34, "Grapes": 30, "Dates": 12, "Bananas": 26, "Silk": 20, "Incense": 18}
## A resource shows across its whole tile: crops stand edge to edge, herds graze in company, ore
## breaks the surface in veins, and fish school wherever the water is worth a net.
func deposit(i, t, res, out):
 if res in Works.GEMS and not meshes.has(res): res = "Gems"
 var much = func(n): return maxi(1, roundi(n * g.density))
 if t.water:
  var schools = maxi(1, much.call({"Fish": 4, "Whales": 2, "Sea turtles": 5}.get(res, 3)))
  var spots = []
  for j in schools:
   var a = j * GOLDEN + rand(i, 6) * TAU
   var q = 0.06 + 0.3 * sqrt(float(j) / schools)
   spots.append(afloat(offset(i, sin(a) * q, cos(a) * q), rand(i, j) * TAU, 1.0, i))
  sea_life(res, spots, out)
  return
 if res == "Fish":
  # Shoals near the surface, along the whole reach, so that the water shows what it holds.
  sea_life(res, range(5).map(func(j): return adrift(i, 0.12 + 0.19 * j, 0.7 * (rand(i, j) - 0.5), rand(i, j + 9) * TAU, 1.15, 0.011)), out)
  return
 match res:
  "Cattle": herd(i, "Aurochs" if age_of(t.owner) < 2 else "Cow", much.call(4), 0.36, out)
  "Sheep": herd(i, "Mouflon" if age_of(t.owner) < 2 else "Sheep", much.call(6), 0.36, out)
  "Horses": herd(i, "Wild horses", much.call(4), 0.38, out)
  "Furs": herd(i, "Fox", much.call(3), 0.38, out)
  "Deer":
   herd(i, "Hind", much.call(4), 0.36, out)
   herd(i, "Deer", 1, 0.2, out)
  "Camels", "Llamas", "Ivory": herd(i, CREATURE[res][0], much.call(CREATURE[res][1]), 0.36, out)
  "Bison", "Boar", "Gazelle", "Reindeer": herd(i, res, much.call(4 if res == "Bison" else 5), 0.36, out)
  "Wood":
   scatter(i, "Stump", much.call(7), 0.05, 0.16, 1.7, out, 1)
   if ground_ok(t.p, i, 0.04, 0.8): put(out, "Timber", spot(t.p, i, rand(i, 6) * TAU, 1.5, 0.0, 0.8), 1)
  "Oil":
   for j in 4: put(out, "Seep", spot(offset(i, sin(j * GOLDEN) * 0.09 * j, cos(j * GOLDEN) * 0.09 * j), i, j * 1.7, 1.9 - 0.25 * j, -0.003, 1.0))
  _:
   if COVER.has(res):
    # Wild plants grow in a few loose tufts. Sown fields appear only with a farm or plantation.
    var n = much.call(COVER[res] / 4.0)
    for j in n:
     var a = j * GOLDEN + rand(i, 3)
     var q = 0.47 * sqrt((j + 0.5) / n)
     var v = offset(i, sin(a) * q + 0.03 * (rand(i, j) - 0.5), cos(a) * q + 0.03 * (rand(i, j + 9) - 0.5))
     var id = g.w.locate(v, i)
     if id != i: continue
     var ok = ground_ok(v, i, 0.05, 0.9) or (res == "Rice" and depth(v, i) > -0.02 and depth(v, i) < 0.08)
     if ok: put(out, res, spot(v, i, rand(i, j) * TAU, even(res) * (0.95 + 0.3 * rand(i, j + 5)), 0.0, 1.0), 1)
   elif meshes.has(res):
    var veins = much.call(8)
    for j in veins:
     var a = j * GOLDEN + rand(i, 6) * TAU
     var q = 0.1 + 0.33 * sqrt(j / float(veins))
     var v = offset(i, sin(a) * q, cos(a) * q)
     if ground_ok(v, i, 0.02, 1.0): put(out, res, spot(v, i, rand(i, j) * TAU, even(res) * (1.3 if j == 0 else 0.75 + 0.35 * rand(i, j + 2)), 0.0, 0.7))

# Cities ---------------------------------------------------------------------------------------

func town(c, out):
 var sim = g.sim
 var w = g.w
 var stage = sim.stage(c)
 var t = w.tiles[c.at]
 var civ = sim.CIVS[sim.players[c.owner].civ][0] if c.owner < sim.players.size() else ""
 var age = age_of(c.owner)
 var style = climate(t)
 var cores = Works.cores(c)
 var reach = Works.reach(sim, c)
 var base = rand(c.at, 1) * TAU
 var taken = [[green(c.at), 0.1]]
 # A hearth: a ring of stones and split logs around the great fire.
 if stage == 0 and "Hearth" in c.built:
  var f = g.pose(green(c.at))
  for j in 15:
   var a = TAU * j / 15.0
   var log = j >= 11
   var q = 0.013 if log else 0.04
   if not log: a = TAU * j / 11.0
   var v = (green(c.at) + (f.x * sin(a) + f.z * cos(a)) * q * w.spacing).normalized()
   var what = "Timber" if log else "Stone"
   if meshes.has(what): put(out, what, spot(v, w.locate(v, c.at), a, 0.4 if log else 0.28))
 # Before anyone knows how to raise a roof a camp is a fire, the people round it and the dark.
 if stage == 0 and c.owner < sim.players.size() and not sim.has("Shelter", sim.players[c.owner]):
  var hearth = green(c.at)
  var folk = mini(4 + 2 * c.pop, 10)
  for j in folk:
   var a = base + TAU * (j + 0.3 * rand(c.at, j)) / folk
   var q = 0.085 + 0.02 * (j % 2)
   var f = g.pose(hearth)
   var v = (hearth + (f.x * sin(a) + f.z * cos(a)) * q * w.spacing).normalized()
   if ground_ok(v, w.locate(v, c.at), 0.005, 0.9): put(out, "Sitter_%d" % (j % 3), spot(v, w.locate(v, c.at), yaw_to(v, hearth), 1.75))
  for j in 7:
   var a = TAU * j / 7.0
   var f = g.pose(hearth)
   var v = (hearth + (f.x * sin(a) + f.z * cos(a)) * 0.034 * w.spacing).normalized()
   put(out, "Stone", spot(v, w.locate(v, c.at), a, 0.16), 1) if meshes.has("Stone") else null
  return
 # A cathedral, a forum or a great mosque takes the best ground first, with an open square before its doors.
 hearts.erase(c.at)
 for k in c.get("sites", {}):
  # The Mausoleum once rose in the city centre, and in older games it still does.
  if k not in Works.HEART and k != "Mausoleum at Halicarnassus" or k not in c.built or w.tiles[c.sites[k]].get("wonder", "") == k or not meshes.has(k): continue
  var core = c.sites[k]
  var form: AABB = meshes[k].get_aabb()
  var rock = w.carve.get(core)
  if rock and rock.kind == k:
   put(out, k, Transform3D((g.pose(rock.at) * Basis(Vector3.UP, rock.yaw)).scaled_local(Vector3.ONE * width() * rock.k), rock.at * (g.R + rock.base)))
   Estates.dress(self, core, rock, out)
   hearts[core] = [rock.at, rock.base, rock.k, rock.yaw, k]
   taken.append([rock.at, rock.k * maxf(rock.d.c[0], rock.d.c[1]) + 0.05])
   continue
  var size = Estates.fit(k, form)
  var span = 0.5 * size * Vector2(form.size.x, form.size.z).length()
  var turn = sunward(core)
  var best = -9.0
  var spot_v = w.tiles[core].p
  for j in 25:
   var q = 0.045 * sqrt(float(j))
   var v = offset(core, sin(j * GOLDEN) * q, cos(j * GOLDEN) * q)
   var gap = 0.5
   for p in stream(core): gap = minf(gap, v.distance_to(p[0]) / w.spacing - p[1])
   var score = minf(gap, span + 0.03) * 4.0 - q - 0.6 * slope(v, core) - 0.5 * maxf(0.0, 0.16 + span * 0.5 - v.distance_to(taken[0][0]) / w.spacing)
   if score > best:
    best = score
    spot_v = v
  var tr = spot(spot_v, core, turn, size)
  put(out, k, tr)
  hearts[core] = [spot_v, tr.origin.length() - g.R, size, turn, k]
  var f = g.pose(spot_v) * Basis(Vector3.UP, turn)
  var hx = form.size.x * 0.5 * size
  var hz = form.size.z * 0.5 * size
  var disc = minf(hx, hz)
  for j in 5: taken.append([(spot_v + (f.x * lerpf(-hx + disc, hx - disc, j / 4.0) + f.z * lerpf(-hz + disc, hz - disc, j / 4.0)) * w.spacing).normalized(), disc * 1.12])
  taken.append([(spot_v + f.z * (hz + 0.06) * w.spacing).normalized(), 0.06])
  for e in [["Fountain" if age > 3 else "Well", 0.0, hz + 0.055, 1.5], ["Statue", -hx * 0.7, hz + 0.04, 1.3], ["Statue", hx * 0.7, hz + 0.04, 1.3]]:
   var v = (spot_v + (f.x * e[1] + f.z * e[2]) * w.spacing).normalized()
   if ground_ok(v, core, 0.02, 0.8): put(out, e[0], spot(v, core, turn, e[3]))
  for j in 6:
   var v = (spot_v + (f.x * (hx + 0.025) * (1 if j % 2 else -1) + f.z * lerpf(-hz, hz, (j / 2) / 2.0)) * w.spacing).normalized()
   if ground_ok(v, core, 0.02, 0.8): put(out, ["Cypress tree", "Shade tree"][int(style != "dry")], spot(v, core, j, 1.1), 1)
 # The sea wall of the country beside it goes on along the shore of the town.
 for i in cores: if fenced(i):
  var laid = out.size()
  sea_line(i, out)
  for n in range(laid, out.size()): taken.append([out[n][1].origin.normalized(), 0.03])
 var fits = func(v, id, r):
  if ways.near(v, id, r + 0.017): return false
  for q in taken: if v.distance_to(q[0]) < (q[1] + r) * w.spacing: return false
  return true
 # Every building keeps its own ground: a new one may touch a neighbour, like houses in a row, but not stand in it.
 var plots = {}
 var room = func(k, tr, id, keep = true, lap = 0.004):
  if not grading.hard(k): return true
  if not wades(k) and not footing(k, tr, id): return false
  var foot: Rect2 = grading.feet[k]
  var b = g.pose(t.p)
  var o = tr * Vector3(foot.get_center().x, 0.0, foot.get_center().y)
  o = o.normalized() / o.normalized().dot(t.p) - t.p
  var at = Vector2(o.dot(b.x), o.dot(b.z)) / w.spacing
  var ax = Vector2(tr.basis.x.dot(b.x), tr.basis.x.dot(b.z)).normalized()
  var half = Vector2(foot.size.x * tr.basis.x.length(), foot.size.y * tr.basis.z.length()) * 0.5 / width()
  var cell = Vector2i((at / 0.12).floor())
  for x in [-1, 0, 1]: for y in [-1, 0, 1]:
   for q in plots.get(cell + Vector2i(x, y), []):
    if apart(at, ax, half, q[0], q[1], q[2]) < -lap: return false
  if not keep: return true
  # Large works fill more than one square of the ledger.
  var r = int(ceil(half.length() / 0.12)) - 1
  for x in range(-r, r + 1): for y in range(-r, r + 1):
   var c_ = cell + Vector2i(x, y)
   if not plots.has(c_): plots[c_] = []
   plots[c_].append([at, ax, half])
  return true
 # The streets come first, and everything else lines them. A camp has none: its shelters gather about the fire.
 var wanted = int(4 + c.pop * 7.2 * (1.0 if stage < 5 else 0.88) * (1.0 + 0.1 * stage))
 wanted = mini(wanted, [150, 220, 330, 460][g.quality])
 # Public buildings that already stand keep their ground, and streets go round them.
 var stood = []
 for k in c.get("stands", {}): if k != "Palace": stood.append([c.stands[k][0], 0.05])
 var site = func(v, id):
  var q = w.tiles[id]
  if q.water or q.kind in ["Mountains", "Volcano"] or q.get("wonder", "") or (q.improvement and id not in cores and (q.improvement in ["Farm", "Plantation", "Pasture"] or depth(v, id) > 0.3)) or (q.owner != c.owner and q.owner >= 0) or (id not in cores and q.bio in ["Wetland", "Marsh", "Bog", "Swamp", "Mangroves"]): return false
  if id not in cores and cores.size() > 1 and depth(v, id) > 0.8: return false
  for n in taken + stood: if v.distance_to(n[0]) < (n[1] - 0.004) * w.spacing: return false
  return ground_ok(v, id, 0.012, 0.6)
 var net = null
 var built = reach
 if stage > 0 and age > 1:
  # An old town keeps the lanes it was born with: only one founded since the Middle Ages has straight streets.
  var lanes: Dictionary = c.get_or_add("lanes", {})
  if not lanes.has(c.at): lanes[c.at] = c.get("first_age", age) >= 5
  if "Palace" in c.built or "Palace" in c.get("broken", []): court(c, taken, stood)
  net = Streets.new(self, c.at, site)
  await net.lay(cores, clampf(snappedf(0.34 + 0.034 * sqrt(wanted), 0.08), 0.4, 1.3), base, 0.06 if lanes[c.at] else 0.85, stage + int(age > 3) - 1)
  net.parcel()
  if net.lots:
   var far = net.lots.slice(0, int(wanted * 0.66) + 1).map(func(e): return e[1].distance_to(net.middle))
   far.sort()
   built = maxf(0.2, far[int(far.size() * 0.94)] + 0.03)
  # Nothing is built in the street itself.
  for e in net.streets:
   var line: PackedVector2Array = e[0]
   for j in line.size() - 1:
    var run = line[j].distance_to(line[j + 1])
    if run < 1e-4: continue
    var m = (line[j] + line[j + 1]) * 0.5
    var cell = Vector2i((m / 0.12).floor())
    if not plots.has(cell): plots[cell] = []
    plots[cell].append([m, (line[j + 1] - line[j]) / run, Vector2(run * 0.5, Streets.WIDE[e[1]] - 0.002)])
 # Where a building of that size stands on a lot, with its front to the street.
 var fronted = func(k, lot, size, shift = 0.0):
  var foot = grading.feet[k] if grading.hard(k) else Rect2(-0.012, -0.012, 0.024, 0.024)
  var from: Vector2 = lot[1] + lot[3] * shift + lot[2] * (Streets.WIDE[net.streets[lot[5]][1]] + 0.004)
  var v = net.round_(from + lot[2] * foot.end.y * size)
  return [v, w.locate(v, c.at), yaw_to(v, net.round_(from - lot[2] * 0.1))]
 # Civic buildings take the middle of town and the squares around it.
 var civic = []
 for k in c.built:
  if k in sim.WONDERS or c.get("sites", {}).has(k) or sim.Instead.within(c, k): continue
  var model = model_for(k, c.owner)
  if model and meshes.has(model): civic.append([k, model])
 if t.improvement == "Sky dome": civic.append(["Sky dome", "Observatory"])
 # What has been struck down keeps its place in ruins.
 for k in c.get("broken", []):
  var model = model_for(k, c.owner)
  if not c.get("sites", {}).has(k) and model and meshes.has(model): civic.append([k, model, true])
 for k in marks(stage, age, c) + Skyline.crowns(self, c, stage, age, civ): civic.append([k, k])
 # What stands keeps its ground however the town grows: every public building remembers where it was raised, and
 # the landmarks on the edge hand their ground on from one age to the next.
 var kept: Dictionary = c.get_or_add("stands", {})
 var edges = 0
 var crowns = 0
 for e in civic:
  if e.size() < 3: e.append(false)
  e.append(e[0])
  if e[0].begins_with("Mark_") and e[0].ends_with("_1"):
   e[3] = "edge %d" % edges
   edges += 1
  elif e[0].begins_with("Crown_"):
   e[3] = "crown %d" % crowns
   crowns += 1
 for k in kept.keys(): if civic.all(func(e): return e[3] != k): kept.erase(k)
 if "Watermill" not in c.built: for core in cores: led(core, [])
 var ring = 0
 var doors = []
 var rank = {}
 for j in civic.size(): rank[civic[j][3]] = j + (0 if kept.has(civic[j][3]) else 3000) - 1000 * (int(civic[j][0] == "Palace") * 2 + int(civic[j][0] == "Sacred site" and c.has("holy")))
 civic.sort_custom(func(a, b): return rank[a[3]] < rank[b[3]])
 for e in civic:
  if slicing and Time.get_ticks_usec() > until: await rest()
  var k = e[0]
  var placed = null
  var size = stature(e[1], k)
  # The seat of a people, and the shrine of a holy city, stand above the rest.
  if k == "Palace": size = 2.2
  elif k == "Sacred site" and c.has("holy"): size = 2.0
  if k.begins_with("Mark_"): size = 2.15 if k.ends_with("_0") else 1.6
  elif k.begins_with("Crown_"): size = [2.35, 1.7, 1.95, 1.55, 1.65][int(e[3].right(1)) % 5]
  elif k.begins_with("Tower_"): size = 1.4
  var turned = ring
  var old = kept.get(e[3])
  if old and k not in ["Harbor", "Watermill"]:
   var q = w.tiles[old[1]]
   var free = not (q.improvement or q.get("wonder", "") or q.water) and w.locate(old[0], old[1]) == old[1] and not ways.near(old[0], old[1], 0.03)
   for n in taken: if n.size() < 3 and n[0].distance_to(old[0]) < n[1] * 0.8 * w.spacing: free = false
   if free: placed = old
  if k == "Harbor":
   placed = shore(cores)
   if placed == null: placed = bank(cores)
  elif k == "Watermill":
   placed = bank(cores)
   if placed:
    # A weir holds the river back just above the wheel, and the water breaks white below both.
    var weir = Waters.weir(self, placed[1], placed[0])
    led(placed[1], weir[1])
    put(out, "Weir", weir[0])
  if placed == null and net:
   # Each on a street of its own: the palace on the square, the rest spread through the quarters, the works at the edge.
   var edge = k in ["Spaceport", "Refinery", "Factory", "Foundry", "Fusion plant", "Recycling center"] or k.begins_with("Mark_") and k.ends_with("_1")
   var goal = 0.0 if k == "Palace" or k == "Sacred site" and c.has("holy") else built * (0.92 if edge else 0.2 + 0.5 * sqrt(turned / float(civic.size() + 1)))
   var order = []
   for j in net.lots.size(): order.append([absf(net.lots[j][1].distance_to(net.middle) - goal) + 0.05 * rand(net.lots[j][4], turned), j])
   order.sort()
   grading.hard(e[1])
   for j in mini(order.size(), 60):
    if slicing and Time.get_ticks_usec() > until: await rest()
    var at_ = fronted.call(e[1], net.lots[order[j][1]], size)
    var id = at_[1]
    if w.tiles[id].improvement or w.tiles[id].get("wonder", "") or w.tiles[id].water or not fits.call(at_[0], id, 0.03) or not ground_ok(at_[0], id, 0.03, 0.42): continue
    if not room.call(e[1], spot(at_[0], id, at_[2], size), id, false): continue
    placed = at_
    break
  if placed == null:
   var far = 0.74 if k in ["Spaceport", "Refinery", "Factory", "Foundry", "Fusion plant", "Recycling center"] or k.begins_with("Mark_") and k.ends_with("_1") else 0.0
   var best = INF
   var seen_ = 0
   for j in range(int(far * 60), 140):
    if slicing and Time.get_ticks_usec() > until: await rest()
    var a = base + j * GOLDEN
    var q = 0.062 * sqrt(float(j))
    var v = offset(cores[ring % cores.size()], sin(a) * q, cos(a) * q)
    var id = w.locate(v, c.at)
    if w.tiles[id].improvement or w.tiles[id].get("wonder", "") or w.tiles[id].water: continue
    if fits.call(v, id, 0.1 if k == "Palace" or (k == "Sacred site" and c.has("holy")) else 0.062) and ground_ok(v, id, 0.034 * size + 0.012, 0.5):
     # Of the first few good sites, the one that asks least digging.
     var fall = slope(v, id)
     var score = q + 0.9 * fall
     var way = facing(v, id, a + PI, fall)
     if score < best and room.call(e[1], spot(v, id, way, size), id, false):
      best = score
      placed = [v, id, way]
     seen_ += 1
     if seen_ > 7: break
  ring += 1
  if placed == null: continue
  kept[e[3]] = placed
  room.call(e[1], spot(placed[0], placed[1], placed[2], size), placed[1], true, 9.0)
  var from = out.size()
  put(out, e[1], spot(placed[0], placed[1], placed[2], size))
  if e[2]: shatter(out, from, c.at)
  if not net: taken.append([placed[0], 0.05 * size])
  if not e[2] and k != "Harbor" and k != "Watermill": doors.append([placed, 0.05 * size])
 # What stands about a public building belongs to its age, from the hearth to the hovering car.
 for e in doors:
  if slicing and Time.get_ticks_usec() > until: await rest()
  for j in 8:
   var a = e[0][2] + [0.75, -0.75, 1.5, -1.5, 0.0, 2.3, -2.3, 3.1][j]
   var ax = Vector2(sin(a), cos(a)) * (e[1] + 0.026)
   var u = g.pose(e[0][0])
   var v = (e[0][0] + (u.x * ax.x + u.z * ax.y) * w.spacing).normalized()
   var id = w.locate(v, e[0][1])
   var tr = spot(v, id, e[0][2], 1.5, 0.0, 0.5)
   if w.tiles[id].improvement or w.tiles[id].get("wonder", "") or not fits.call(v, id, 0.02) or not ground_ok(v, id, 0.03, 0.6) or not room.call("Yard_%d" % clampi(age, 0, 14), tr, id): continue
   put(out, "Yard_%d" % clampi(age, 0, 14), tr, 1)
   taken.append([v, 0.024])
   break
 if slicing and Time.get_ticks_usec() > until: await rest()
 if "Great Wall" in c.built: long_wall(c, out)
 if "City walls" in c.built: walls(c, out, taken)
 elif "City walls" in c.get("broken", []):
  var from = out.size()
  walls(c, out, taken)
  shatter(out, from, c.at)
 if slicing and Time.get_ticks_usec() > until: await rest()
 if "Aqueduct" in c.built: aqueduct(c, out, taken)
 # Homes: one spiral over every centre tile, filled from the heart outward as people arrive.
 # An old town keeps the lanes it was born with: only quarters laid out since the Middle Ages have straight streets.
 if net: await rows(c, out, net, fits, room, fronted, wanted, built, stage, age, style, civ, taken)
 var step = 0.055
 var lots = []
 var seen = {}
 for core in (cores if not net else []):
  var planned = false
  var span = int(ceil((reach + 0.12) / step)) + 1
  var heart: Vector3 = w.tiles[core].p
  var turned: Basis = g.pose(heart) * Basis(Vector3.UP, base)
  # Nothing beyond this can be moved back inside by the wandering of the streets.
  var brink: float = (reach + 0.18) * (reach + 0.18)
  for a: int in range(-span, span + 1):
   if slicing and Time.get_ticks_usec() > until: await rest()
   for b: int in range(-span, span + 1):
    # Streets: old quarters wander, planned ones keep a grid with avenues.
    var x: float = a * step
    var z: float = b * step
    var street = false
    if x * x + z * z > brink: continue
    if planned:
     street = posmod(a, 4) == 0 or posmod(b, 5) == 0
    else:
     var n = a * 57 + b * 131 + core
     x += (rand(n, 1) - 0.5) * 0.03 + 0.02 * sin(z * 14.0 + core)
     z += (rand(n, 2) - 0.5) * 0.03 + 0.02 * sin(x * 12.0)
     if rand(n, 3) < 0.16: continue
    var d = Vector2(x, z).length()
    if d > reach + 0.1: continue
    var v: Vector3 = (heart + (turned.x * x + turned.z * z) * w.spacing).normalized()
    var key = Vector3i((v * 1600.0 / (w.spacing / 0.0697)).round())
    if seen.has(key): continue
    seen[key] = true
    var score = d + 0.1 * rand(a * 31 + b, core) + 0.05 * sin(atan2(x, z) * 3.0 + core) + (0.6 if street else 0.0)
    lots.append([score, v, core, d, a, b])
 lots.sort()
 var done = 0
 for lot in lots:
  if done >= wanted: break
  if slicing and Time.get_ticks_usec() > until: await rest()
  var v = lot[1]
  var id = w.locate(v, lot[2])
  var q = w.tiles[id]
  if q.water or q.kind in ["Mountains", "Volcano"] or q.get("wonder", "") or (q.improvement and id not in cores and (q.improvement in ["Farm", "Plantation", "Pasture"] or depth(v, id) > 0.3)) or (q.owner != c.owner and q.owner >= 0): continue
  if not fits.call(v, id, 0.022) or not ground_ok(v, id, 0.035, 0.6): continue
  if lot[2] != c.at and id not in cores and depth(v, id) > 0.8: continue
  var mid = clampf(1.0 - lot[3] / maxf(0.2, reach), 0.0, 1.0)
  # A house belongs to its lot, so it stays the same house while others are built round it.
  var lot_no = absi(lot[4] * 57 + lot[5] * 131 + lot[2]) % 9973
  var r = rand(lot_no * 7 + c.at, 5)
  var pick = int(r * 97.0)
  var k = home(stage, age, mid, r, style, pick, civ, c)
  var yaw = base + (atan2(lot[1].dot(g.pose(t.p).x), lot[1].dot(g.pose(t.p).z)) + (r - 0.5) * 0.9 + PI * int(pick % 2))
  yaw = facing(v, id, yaw, slope(v, id))
  # Toward the heart of town houses stand larger and taller, so that a city has a skyline.
  var size = 1.34 * (0.9 + 0.22 * rand(lot_no, 8)) * (0.95 + 0.17 * mid)
  var tall = k.begins_with("Home_1") and k.count("_") == 2 and int(k.get_slice("_", 1)) >= 10
  if tall: size = 1.16
  var tr = spot(v, id, yaw, size)
  if tall and k.right(1) in ["0", "3"]: tr.basis = tr.basis.scaled_local(Vector3(1.0, 0.5 + 0.45 * mid + 0.3 * r, 1.0))
  else: tr.basis = tr.basis.scaled_local(Vector3(1.0, 1.0 + 0.05 * stage * mid + 0.14 * rand(lot_no, 9), 1.0))
  if not room.call(k, tr, id): continue
  put(out, k, tr, 0 if mid > 0.45 or lot_no % 3 == 0 else 2)
  done += 1
  # What people keep about their doors: trees for shade, beds of greens at the edge of town, carts, light in the street.
  var side = 1.0 if r > 0.5 else -1.0
  var by = (v + (tr.basis.x.normalized() * side * 0.031 + tr.basis.z.normalized() * 0.006) * w.spacing).normalized()
  var extra = ""
  var big = 1.0
  match (lot_no * 7 + c.at) % 9:
   0, 5: extra = {"dry": "Olive", "wood": "Shade tree", "wet": "Dates", "cold": "Shade tree"}[style]
   1: extra = "Lamp" if age >= 8 else ("Torch" if age >= 3 else "")
   3: extra = "Kitchen garden" if mid < 0.4 and age >= 2 and age < 10 else ("Shade tree" if age >= 10 else "")
   7: extra = "Cart" if age >= 3 and age < 10 else ""
  if extra and meshes.has(extra) and ground_ok(by, id, 0.02, 0.6) and fits.call(by, id, 0.012): put(out, extra, spot(by, id, yaw + r * 3.0, big * (0.9 + 0.3 * r)), 1)
 market_day(c, out, stage, age, fits, taken)
 # Houses and yards along a street answer to the same rule as everything else: none stands in water or before its wall.
 for n in range(out.size() - 1, -1, -1):
  if (out[n][0].begins_with("Home_") or out[n][0].begins_with("Yard_")) and not footing(out[n][0], out[n][1], w.locate(out[n][1].origin.normalized(), c.at)): out.remove_at(n)
 waterfront(cores, out, age)

## The palace stands on the square and looks across it, on the side the roads leave free. Its ground is kept before any
## street is laid.
func court(c, taken, stood):
 var k = model_for("Palace", c.owner)
 if not k or not meshes.has(k) or not grading.hard(k): return
 var foot: Rect2 = grading.feet[k]
 var size = 2.2
 var kept: Dictionary = c.get_or_add("stands", {})
 var mid = green(c.at)
 var b = g.pose(mid)
 var half = 0.5 * maxf(foot.size.x, foot.size.y) * size
 var old = kept.get("Palace")
 var best = -INF
 var from = rand(c.at, 1) * TAU
 for j in 24:
  if old and old.size() > 3 and not ways.near(old[0], old[1], half * 0.8): break
  var a = from + TAU * j / 24.0
  var q = Streets.PLAZA + 0.022 + foot.end.y * size
  var v = (mid + (b.x * sin(a) + b.z * cos(a)) * q * g.w.spacing).normalized()
  var id = g.w.locate(v, c.at)
  if g.w.tiles[id].improvement or g.w.tiles[id].get("wonder", "") or g.w.tiles[id].water or not ground_ok(v, id, half + 0.01, 0.45): continue
  if (taken.slice(1) + stood).any(func(n): return n[0].distance_to(v) < (n[1] + half) * g.w.spacing): continue
  var score = -1.4 * slope(v, id) + 0.03 * cos(TAU * j / 24.0)
  for r in [half * 1.15, half * 0.9, half * 0.7]: if ways.near(v, id, r): score -= 0.4
  if score > best:
   best = score
   kept["Palace"] = [v, id, yaw_to(v, mid), true]
 if best > -INF or old and old.size() > 3: taken.append([kept["Palace"][0], half * 0.94, "Palace"])

## The rows of houses along the streets of a town, best lots first, and the streets themselves as far as they are lived in.
func rows(c, out, net, fits, room, fronted, wanted, built, stage, age, style, civ, taken):
 var w = g.w
 var sky = Skyline.new(self, c, net, built, stage, age)
 var done = 0
 var used = {}
 for lot in net.lots:
  if done >= wanted: break
  if slicing and Time.get_ticks_usec() > until: await rest()
  var d = lot[1].distance_to(net.middle)
  var mid = clampf(1.0 - d / built, 0.0, 1.0)
  # A gap here and there leads to the yards behind, more of them toward the edge.
  for part in 2:
   var no = (lot[4] * 2 + part) % 9973
   var r = rand(no * 7 + c.at, 5)
   if rand(no, 3) < (0.03 if mid > 0.4 else 0.16): continue
   var pick = int(r * 97.0)
   var plan = sky.block(lot[1], mid, r, pick) if age >= 10 else []
   var k = plan[0] if plan else home(stage, age, mid, r, style, pick, civ, c)
   if not meshes.has(k): continue
   var size = plan[1] if plan else 1.34 * (0.94 + 0.12 * rand(no, 8)) * (0.96 + 0.1 * mid)
   var wide = (grading.feet[k].size.x if grading.hard(k) else 0.03) * size
   var slots = 1 if part == 1 or wide < Streets.SLOT * 1.22 else 2
   # Houses in the heart of town touch; at the edge each has its own ground.
   var fill = 0.985 if mid > 0.3 else 0.86
   var sx = clampf(slots * Streets.SLOT * fill / wide, 0.7, 1.16) if not plan or plan[2] < 1.0 else 1.0
   var place = fronted.call(k, lot, size, Streets.SLOT * (0.0 if slots == 2 else part - 0.5))
   var v = place[0]
   var id = place[1]
   if not fits.call(v, id, 0.016) or not ground_ok(v, id, 0.028, 0.6): continue
   var tr = spot(v, id, place[2], size)
   var tall = plan[2] if plan else (1.0 + 0.07 * stage * mid + 0.16 * rand(no, 9)) * sky.lift(lot[1])
   tr.basis = tr.basis.scaled_local(Vector3(sx, tall, 1.0))
   if not room.call(k, tr, id, true, 0.009): continue
   put(out, k, tr, 0 if mid > 0.45 or no % 3 == 0 else 2)
   done += 1
   used[lot[5]] = maxf(used.get(lot[5], 0.0), lot[6] + 0.05)
   if slots == 2: break
 # As a town fills, the courts behind the rows are built over too.
 for lot in net.lots.slice(0, int(done * 0.9)):
  if done >= wanted: break
  if slicing and Time.get_ticks_usec() > until: await rest()
  var mid = clampf(1.0 - lot[1].distance_to(net.middle) / built, 0.0, 1.0)
  var no = (lot[4] * 2 + 7) % 9973
  if mid < 0.12 or rand(no, 3) < 0.25: continue
  var r = rand(no * 7 + c.at, 5)
  var plan = sky.block(lot[1] + lot[2] * 0.08, mid * 0.8, r, int(r * 97.0)) if age >= 10 else []
  var k = plan[0] if plan else home(stage, age, mid * 0.6, r, style, int(r * 97.0), civ, c)
  if not meshes.has(k) or not grading.hard(k): continue
  var size = (plan[1] if plan else 1.3) * 0.94
  var v = net.round_(lot[1] + lot[2] * (0.082 + 0.012 * r) + lot[3] * 0.03 * (r - 0.5))
  var id = w.locate(v, c.at)
  if not fits.call(v, id, 0.02) or not ground_ok(v, id, 0.03, 0.5): continue
  var tr = spot(v, id, yaw_to(v, net.round_(lot[1])), size)
  tr.basis = tr.basis.scaled_local(Vector3(1.0, plan[2] if plan else 1.0, 1.0))
  if not room.call(k, tr, id, true, 0.006): continue
  put(out, k, tr, 2 if no % 3 else 0)
  done += 1
 # Trees, beds and carts in the yards behind.
 var extras = {"dry": "Olive", "wood": "Shade tree", "wet": "Dates", "cold": "Shade tree"}
 var n = 0
 for lot in net.lots.slice(0, int(done * 0.8)):
  if slicing and Time.get_ticks_usec() > until: await rest()
  n += 1
  if n % 3: continue
  var mid = clampf(1.0 - lot[1].distance_to(net.middle) / built, 0.0, 1.0)
  var k = extras[style] if n % 2 or age >= 10 else ("Kitchen garden" if mid < 0.5 and age < 10 else ("Cart" if age >= 3 and age < 10 else "Lamp"))
  if not meshes.has(k): continue
  var v = net.round_(lot[1] + lot[2] * (0.066 + 0.01 * rand(lot[4], 4)))
  var id = w.locate(v, c.at)
  if ground_ok(v, id, 0.02, 0.6) and fits.call(v, id, 0.012): put(out, k, spot(v, id, lot[4], 0.9 + 0.3 * rand(lot[4], 6)), 1)
 # What is lived in is paved.
 var laid = []
 for id in net.streets.size():
  if net.streets[id][1] == 0 or not used.has(id) and id > 0: continue
  var gone = 0.0
  var line: PackedVector2Array = net.streets[id][0]
  var run = []
  for k in line.size():
   if k > 0: gone += line[k - 1].distance_to(line[k])
   var v = net.round_(line[k])
   var barred = taken.slice(1).any(func(q): return q[0].distance_to(v) < q[1] * w.spacing)
   if not barred: run.append(v)
   if barred or k == line.size() - 1 or id > 0 and gone > used[id]:
    if run.size() > 1: laid.append([run, Streets.WIDE[net.streets[id][1]]])
    run = []
    if id > 0 and gone > used[id]: break
 paved_[c.at] = [laid, 0.0 if age < 5 else (1.0 if age < 9 else (4.0 if age == 11 else 3.0))]

## On a slope a building lies along the hill, its door on the downhill side or, if that is nearer, the uphill one.
## The gap between two rectangles, below zero where they overlap.
func apart(a: Vector2, ax: Vector2, ha: Vector2, b: Vector2, bx: Vector2, hb: Vector2) -> float:
 var d = b - a
 var out = -INF
 for n: Vector2 in [ax, ax.orthogonal(), bx, bx.orthogonal()]:
  out = maxf(out, absf(d.dot(n)) - ha.x * absf(ax.dot(n)) - ha.y * absf(ax.orthogonal().dot(n)) - hb.x * absf(bx.dot(n)) - hb.y * absf(bx.orthogonal().dot(n)))
 return out

func facing(v, id, yaw, fall):
 if fall < 0.13: return yaw
 var b = g.pose(v)
 var h = level(v, id)
 var e = 0.05 * g.w.spacing
 var down = atan2(h - level((v + b.x * e).normalized(), id), h - level((v + b.z * e).normalized(), id))
 return down if cos(down - yaw) > -0.5 else down + PI

## Stalls and a well by the green, where the lanes meet.
func market_day(c, out, stage, age, fits, taken):
 if stage < 1: return
 var mid = green(c.at)
 var b = g.pose(mid)
 var put_by = func(k, a, r, size):
  var v = (mid + (b.x * sin(a) + b.z * cos(a)) * r * g.w.spacing).normalized()
  var id = g.w.locate(v, c.at)
  if meshes.has(k) and ground_ok(v, id, 0.02, 0.6): put(out, k, spot(v, id, a + PI, size), 1)
 put_by.call("Fountain" if age >= 5 else "Well", 0.0, 0.0 if age >= 5 else 0.035, 1.3)
 if age >= 10: return
 for j in clampi(stage + int("Market" in c.built) * 3, 1, 8): put_by.call("Stall_%d" % (j % 3), j * TAU / 8.0 + rand(c.at, 4), 0.064 + 0.01 * (j % 2), 1.05)

## Boats drawn up at the landing of any town on the water.
func waterfront(cores, out, age):
 var land_ = shore(cores)
 if land_ == null: return
 var v = land_[0]
 var id = land_[1]
 var yaw = land_[2]
 var dir = g.pose(v) * Vector3(sin(yaw), 0, cos(yaw))
 var side = g.pose(v) * Vector3(cos(yaw), 0, -sin(yaw))
 for j in 5:
  var u = (v + (dir * (0.05 + 0.05 * (j % 2)) + side * (j - 2) * 0.075) * g.w.spacing).normalized()
  var here = g.w.locate(u, id)
  if g.w.landscape(u, here)[0] < -0.002: out.append(["Rowboat" if age < 8 or j % 2 else "Skiff", afloat(u, yaw + j, 1.1, here), 1])

## Open ground beside the middle of a settlement: the camp fire burns here and garrisons muster on it.
var greens = {}
func green(id):
 if greens.has(id): return greens[id]
 var was = grading.asleep
 grading.asleep = true
 var v = green_(id)
 var least = INF
 # The levelest dry ground at about that distance.
 for k in 8:
  var a = rand(id, 1) * TAU + 2.1 + k * TAU / 8.0
  var q = offset(id, sin(a) * 0.17, cos(a) * 0.17)
  if g.w.tiles[id].water or level(q, id) < 0.014 or not dry(q, id, 0.06): continue
  var score = slope(q, id) + 0.012 * k
  if score < least:
   least = score
   v = q
 grading.asleep = was
 greens[id] = v
 return v
func green_(id):
 var a = rand(id, 1) * TAU + 2.1
 var v = offset(id, sin(a) * 0.2, cos(a) * 0.2)
 return v if level(v, id) > 0.012 or g.w.tiles[id].water else g.w.tiles[id].p

## The homes of each age, from tools/ages.py: 0 for the heart of a town, 1 for its streets, 2 for its edge, and 3 for a
## second kind of great building. One house in twenty still stands from the age before.
func home(stage, age, mid, r, _style, pick, civ, c):
 var at = age
 if rand(c.at + pick * 13, 61) < 0.05 and age > mini(age, c.get("first_age", 0)): at = age - 1
 # Peoples of the steppe go on living in felt.
 if civ in ["Mongolia", "Scythia"] and at < 10 and (r < 0.5 or stage < 3): return "Ger"
 var kind = 1
 if mid > [2.0, 0.86, 0.74, 0.7, 0.66, 0.6, 0.55, 0.5][clampi(stage, 0, 7)]: kind = 0
 elif mid < [0.8, 0.7, 0.55, 0.45, 0.38, 0.32, 0.28, 0.24][clampi(stage, 0, 7)]: kind = 2 if r < 0.8 else 1
 elif r > 0.86: kind = 0 if at < 10 else 1
 if at >= 10:
  if at == 11 and stage >= 3 and kind == 1 and mid > 0.45: kind = 0
  if kind == 0 and pick % 2: kind = 3
  # The works stand among the terraces, thickest toward the edge.
  if at == 10 and stage > 0 and mid < 0.6 and pick % 6 == 0: kind = 4
  return "Home_%d_%d" % [at, kind]
 if at < 2: return "Home_%d_%d" % [at, pick % 3 if stage > 0 else 1 + pick % 2]
 if at == 7 and kind != 2 and pick % 7 == 0: kind = 3
 return "Home_%d_%s_%d" % [at, _style, kind]

## What marks the age in the middle of a town and on its edge. A town that has stood for long keeps the great landmarks
## of the ages it has come through.
func marks(stage, age, c):
 var out = []
 if stage < 1: return out
 out.append("Mark_%d_0" % age)
 var first = c.get("first_age", age)
 for k in range(age - 1, maxi(3, first - 1), -1):
  if out.size() > clampi(stage - 2, 0, 3): break
  out.append("Mark_%d_0" % k)
 for j in 1 + int(stage >= 4) + int(stage >= 6): out.append("Mark_%d_1" % age)
 return out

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
    var v = (p[0] + side * e * (p[1] + 0.038) * g.w.spacing).normalized()
    if level(v, core) > 0.012: return [v, core, yaw_to(v, p[0]) + PI * 0.5]
 return null

func walls(c, out, taken):
 var r = clampf(Works.reach(g.sim, c) * 0.62, 0.3, 0.46)
 var n = int(TAU * r / 0.068)
 # Babylon's walls are glazed blue, and the gate of Ishtar opens at the end of the Processional way.
 var blue = "Processional way" in c.built
 var era = clampi(g.sim.wall_era(c), 0, 4)
 var gate = 0
 if blue:
  var best = -9.0
  for k in n:
   var a = TAU * k / n
   var wob = r * (1.0 + 0.05 * sin(a * 3.0 + c.at))
   var v = offset(c.at, sin(a) * wob, cos(a) * wob)
   var id = g.w.locate(v, c.at)
   if level(v, id) < 0.014 or g.w.tiles[id].water or not dry(v, id, 0.03): continue
   var score = -absf(angle_difference(a, sunward(c.at))) - 2.0 * slope(v, id)
   if score > best:
    best = score
    gate = k
 var doors = []
 if blue: 
  var a = TAU * gate / n
  var wob = r * (1.0 + 0.05 * sin(a * 3.0 + c.at))
  doors.append([offset(c.at, sin(a) * wob, cos(a) * wob), a, "Ishtar Gate", 1.45, 0.075])
 else: for q in gates_of(c, r, n): doors.append([q[0], q[2], ["Gateway_0", "Town gate", "Town gate", "Gateway_3", "Gateway_4"][era], 1.35, 0.05])
 # The wall is a ring of joints, and every length of wall runs from one joint to the next. A gate stands where a road
 # goes through, and the wall on either side is tied into its towers.
 var ring = []
 for k in n:
  var a = TAU * (k + 0.5) / n
  var wob = r * (1.0 + 0.05 * sin(a * 3.0 + c.at))
  var v = offset(c.at, sin(a) * wob, cos(a) * wob)
  if doors.all(func(q): return q[0].distance_to(v) > 0.074 * g.w.spacing): ring.append([a, v, -1, 0])
 for k in doors.size():
  var d = doors[k]
  var tx = g.pose(d[0]) * Basis(Vector3.UP, d[1]) * Vector3.RIGHT
  for e in [-1, 1]:
   var v = (d[0] + tx * e * 0.045 * g.w.spacing).normalized()
   var p = grading.local(v, c.at)
   ring.append([fposmod(atan2(p.x, p.y), TAU), v, k, e])
 ring.sort_custom(func(x, y): return x[0] < y[0])
 var line = joints(ring.map(func(q): return q[1]), c.at)
 var good = func(v, id): return level(v, id) >= 0.014 and not g.w.tiles[id].water and dry(v, id, 0.01)
 var stands_ = line.map(func(q): return good.call(q[0], q[1]))
 var m = ring.size()
 var has = []
 for k in m:
  var q = (k + 1) % m
  var mid = line[k][0].lerp(line[q][0], 0.5).normalized()
  has.append(not (ring[k][3] == -1 and ring[q][2] == ring[k][2]) and stands_[k] and stands_[q] and good.call(mid, g.w.locate(mid, c.at)))
 for k in doors.size():
  var d = doors[k]
  if not good.call(d[0], g.w.locate(d[0], c.at)): continue
  put(out, d[2], spot(d[0], g.w.locate(d[0], c.at), d[1], d[3]))
  taken.append([d[0], d[4]])
 for k in m:
  if has[k]:
   chain("Glazed wall" if blue else "Bulwark_%d" % era, [line[k], line[(k + 1) % m]], c.at, out, 0, 1.2)
   taken.append([out[-1][1].origin.normalized(), 0.012])
  # Towers at every few joints, and wherever the wall ends at the water.
  if ring[k][2] < 0 and (has[k] or has[k - 1]) and (k % 5 == 0 or has[k] != has[k - 1]):
   var e = ["Glazed tower" if blue else "Turret_%d" % era, spot(line[k][0], line[k][1], ring[k][0], 1.5), 0, {"at": line[k]}]
   out.append(e)
   taken.append([line[k][0], 0.02])

## Where the roads of a town pass its walls: the place, the length of wall that gives way, and the way the road runs.
func gates_of(c, r, n):
 var out = []
 for j in ways.course.get(c.at, {}):
  var way = ways.course[c.at][j][0]
  for k in range(1, way.size()):
   var p: Vector2 = way[k]
   var a = atan2(p.x, p.y)
   var wob = r * (1.0 + 0.05 * sin(a * 3.0 + c.at))
   if p.length() < wob or way[k - 1].length() >= wob: continue
   if ways.course[c.at][j][2].any(func(b): return k >= b[0] - 1 and k <= b[1] + 1): break
   var v = grading.point(c.at, p.x, p.y)
   var from = grading.point(c.at, way[k - 1].x, way[k - 1].y)
   if out.all(func(q): return q[0].distance_to(v) > 0.09 * g.w.spacing): out.append([v, posmod(roundi(a / TAU * n), n), yaw_to(from, v)])
   break
 return out

func aqueduct(c, out, taken):
 var w = g.w
 var t = w.tiles[c.at]
 # Every way out of town is tried: water comes from the side that gives the longest unbroken run of arches,
 # and of equals from the higher land. A stub of two arches against a cliff is no aqueduct.
 var best = []
 var from = -1
 var worth = 0.0
 for j in t.adj:
  var q = w.tiles[j]
  if q.water: continue
  var run = arches(c.at, j)
  var score = run.size() + 4.0 * clampf(q.height - t.height, -1.0, 1.0)
  if run.size() >= 5 and (from < 0 or score > worth):
   best = run
   from = j
   worth = score
 if from < 0: return
 var W = width()
 var tall = 0.0945 * 1.2 * W
 # Each arch springs from the pier of the one before, at the height the channel has there.
 var line = joints(best.map(func(q): return q[0]), c.at, false)
 for k in best.size() - 1:
  chain("Aqueduct", [line[k], line[k + 1]], c.at, out, 0, 1.2, 0, 0.034)
  out[-1][3].merge({"ha": best[k][2] - tall, "hb": best[k + 1][2] - tall, "tall": tall})
  taken.append([best[k][0], 0.014])
 # A spring house at the head and a water house in town close the two ends.
 for k in [0, best.size() - 1]:
  var tr = spot(best[k][0], best[k][1], yaw_to(t.p, w.tiles[from].p) + PI * 0.5, 1.2)
  out.append(["Cistern", tr, 0, {"at": line[k], "h": best[k][2] - tall}])
  taken.append([best[k][0], 0.024])

## Points where the pieces of a wall, a fence or a channel meet: the place, its tile, and the ground a little to each
## side, which steadies the height there. Two pieces that share a joint share its height, so their edges always meet.
func joints(pts, home, steady = true):
 var out = []
 for k in pts.size():
  var row = [pts[k], g.w.locate(pts[k], home)]
  if steady:
   for q in [pts[k - 1], pts[(k + 1) % pts.size()]]:
    if q.distance_to(pts[k]) > 0.12 * g.w.spacing: continue
    var v = pts[k].lerp(q, 0.5).normalized()
    row.append([v, g.w.locate(v, home)])
  out.append(row)
 return out

## Lay pieces from joint to joint. `axis` is the way the model runs, 0 for x and 2 for z, and `long` its length there.
func chain(k, line, home, out, axis, size, near = 0, long = 0.0):
 if long <= 0.0:
  var box: AABB = meshes[k].get_aabb()
  long = box.size[axis]
 for n in line.size() - 1:
  var v = line[n][0].lerp(line[n + 1][0], 0.5).normalized()
  var yaw = yaw_to(line[n][0], line[n + 1][0]) - (PI * 0.5 if axis == 0 else 0.0)
  out.append([k, spot(v, g.w.locate(v, home), yaw, size), near, {"a": line[n], "b": line[n + 1], "axis": axis, "size": size, "long": long}])

## Whether the sea wall runs along a tile: it has one, or it is the ground of a town with a sea wall right beside it.
func fenced(i) -> bool:
 var t = g.w.tiles[i]
 return t.improvement == "Sea wall" or (t.has("urban") or g.sim.city_at(i) != null) and t.adj.any(func(a): return g.w.tiles[a].improvement == "Sea wall")
func sea_line(i, out):
 var t = g.w.tiles[i]
 # One line of wall along every side that the sea can reach. Where the next tile has its wall too, both run to the
 # corner that they share, so that the wall goes on without a gap.
 var ring = Array(t.adj).map(func(j): return [fposmod(yaw_to(t.p, g.w.tiles[j].p), TAU), j])
 ring.sort_custom(func(a, b): return a[0] < b[0])
 var salt = func(n): return g.w.tiles[ring[posmod(n, ring.size())][1]].water and g.w.tiles[ring[posmod(n, ring.size())][1]].kind != "Lake"
 for n in ring.size():
  if not salt.call(n): continue
  var pts = []
  for e in [-1, 1]:
   var half = fposmod(e * (ring[posmod(n + e, ring.size())][0] - ring[n][0]), TAU) * 0.5
   var beside = g.w.tiles[ring[posmod(n + e, ring.size())][1]]
   var to = offset(i, sin(ring[n][0] + e * half) * 0.36 / cos(half), cos(ring[n][0] + e * half) * 0.36 / cos(half))
   if not beside.water and fenced(ring[posmod(n + e, ring.size())][1]):
    # The corner itself, drawn a little inland the same way from both tiles.
    var out_ = g.w.tiles[ring[n][1]].p
    to = (t.p + beside.p + out_).normalized().lerp((t.p + beside.p).normalized(), 0.34).normalized()
   pts.append(to)
  var line = []
  for m in 7: line.append(pts[0].lerp(pts[1], m / 6.0).normalized())
  rampart("Sea wall", line, i, out)

## A wall against the water in the form of its age, with a pier at every bend and at both ends. It keeps one level where the
## ground dips, so that no length of it stands lower than the next.
func rampart(k, line, home, out, piers = 2):
 var look = dress(age_of(g.w.tiles[home].owner))
 var wall = k + (look if look in ["_d", "_e", "_f"] else "")
 var pier = k + " post" + (look if look in ["_d", "_e", "_f"] else "")
 var row = joints(line, home, false)
 var low: float = 0.007
 var tops = row.map(func(q): return maxf(low, level(q[0], q[1])))
 for pass_ in 2: for n in range(1, tops.size() - 1): tops[n] = maxf(tops[n], 0.5 * (tops[n - 1] + tops[n + 1]))
 for n in row.size() - 1:
  chain(wall, [row[n], row[n + 1]], home, out, 0, 1.0, 0, Refit.PIECE)
  out[-1][3].merge({"ha": tops[n], "hb": tops[n + 1]})
 for n in row.size():
  if n % piers and n < row.size() - 1: continue
  var way = yaw_to(row[maxi(0, n - 1)][0], row[mini(row.size() - 1, n + 1)][0]) - PI * 0.5
  out.append([pier, spot(row[n][0], row[n][1], way, 1.0), 0, {"at": row[n], "h": tops[n]}])

## The arches between a town and one neighbour: place, tile, height of the channel and of the ground. The channel falls
## gently all the way to town. Where the ground drops away, tier stands on tier; where it rises to meet the water, there
## is the spring; where it drops out of reach or into water, the run ends.
func arches(at, from):
 var w = g.w
 var t = w.tiles[at]
 var W = width()
 var tall = 0.0945 * 1.2 * W
 var start = t.p.lerp(w.tiles[from].p, 0.14).normalized()
 var deck = level(start, w.locate(start, at)) + tall
 var run = []
 for k in 16:
  var v = t.p.lerp(w.tiles[from].p, 0.14 + k * 0.0405).normalized()
  var id = w.locate(v, at)
  var h = level(v, id)
  deck += 0.0025 * W
  if h < 0.01 or h > deck - 0.012 * W or deck - h > tall * 4.0: break
  run.append([v, id, deck, h])
 return run

# Lines and pipes ------------------------------------------------------------------------------

## The neighbours a tile's line or pipe runs on to. Of three in a ring, the pair with the higher numbers is left out.
func strung(i, k, hosts):
 var w = g.w
 var on = func(j): return w.tiles[j].get(k, false) or hosts.has(j)
 var mates = w.tiles[i].adj.filter(on)
 return mates.filter(func(j): return not mates.any(func(m): return m != j and m in w.tiles[j].adj and (hosts.has(j) or i + j > maxi(i + m, j + m)) and not (hosts.has(m) and hosts.has(j) and m > j)))

func string_up(i, k, hosts, out):
 var w = g.w
 var side = 0.13 if k == "cable" else -0.13
 var post = func(id): return ashore(offset(id, side, side), id, 0.02)
 var here = post.call(i)
 var ends = strung(i, k, hosts)
 if k == "cable": put(out, "Pylon", spot(here, i, yaw_to(here, w.tiles[ends[0]].p) if ends else 0.0, 0.92))
 for j in ends:
  # The higher number builds the span between two marked tiles, and a city never builds one.
  if not hosts.has(j) and j > i: continue
  var there = post.call(j) if not hosts.has(j) else here.lerp(w.tiles[j].p, 0.62).normalized()
  var line = []
  var parts = 3 if k == "cable" else 5
  for n in parts + 1:
   var v = here.lerp(there, n / float(parts)).normalized()
   line.append(v)
   if k == "cable" and n > 0 and (n < parts or hosts.has(j)) and level(v, w.locate(v, i)) > 0.004: put(out, "Pylon", spot(v, w.locate(v, i), yaw_to(here, there), 0.92))
  for n in parts: chain("Cables" if k == "cable" else "Main", joints([line[n], line[n + 1]], i, false), i, out, 2, 1.472 if k == "cable" else 1.0, 1, 1.0 if k == "cable" else 0.1)

# Roads ----------------------------------------------------------------------------------------

## The neighbours a tile's roads run to. Where three linked tiles meet, the worst of the three roads is left out: the
## other two already lead there, and a net of triangles is nobody's idea of a road map.
func arms_of(i, hosts):
 var t = g.w.tiles[i]
 if t.water or not linked(i, hosts): return []
 var mates = t.adj.filter(func(j): return not g.w.tiles[j].water and linked(j, hosts))
 var out = mates.filter(func(j):
  var own = toil(i, j, hosts)
  for k in mates: if k != j and k in g.w.tiles[j].adj and own > maxf(toil(i, k, hosts), toil(j, k, hosts)): return false
  return true)
 return [t.adj.filter(func(j): return not g.w.tiles[j].water)[0]] if out.is_empty() and t.get("road", "") and t.adj.any(func(j): return not g.w.tiles[j].water) else out

func toil(i, j, hosts) -> float:
 var a = g.w.tiles[i]
 var b = g.w.tiles[j]
 var rail = a.get("road", "") == "Railroad" and b.get("road", "") == "Railroad"
 return absf(a.height - b.height) / g.w.lay - 2.0 * int(rail) - 0.12 * int(hosts.has(i) or hosts.has(j)) + 0.03 * int(a.river >= 0 or b.river >= 0) + 1e-6 * (mini(i, j) * 7 + maxi(i, j))

func is_core(id): return g.sim.cities.any(func(c): return id in Works.cores(c)) or g.sim.posts.any(func(q): return q.at == id and q.type in ["Envoy", "Free", "Warden"])

func pave(i, hosts, built):
 var mates = arms_of(i, hosts)
 if mates.is_empty(): return
 var blocks = grading.plots.get(i, {}).get(i, []) if not hosts.has(i) else []
 # Roads go round the court of a wonder, and round the ramps before it.
 var seat = g.w.carve.get(i)
 if seat and g.w.tiles[i].get("wonder", "") != "" and seat.d.has("c"):
  var mid = grading.local(seat.at, i)
  var frame = g.pose(g.w.tiles[i].p)
  var ax = Vector2(seat.ex.dot(frame.x), seat.ex.dot(frame.z)).normalized()
  var az = Vector2(-ax.y, ax.x)
  blocks = blocks.duplicate()
  blocks.append([mid.x, mid.y, ax.x, ax.y, seat.d.c[0] * seat.k, seat.d.c[1] * seat.k])
  if seat.d.has("z"):
   var foot: float = seat.d.z[3][0][1] - 0.02
   var at = mid + az * (seat.d.c[1] + foot) * 0.5 * seat.k
   blocks.append([at.x, at.y, ax.x, ax.y, 0.2 * seat.k, (foot - seat.d.c[1]) * 0.5 * seat.k])
 ways.lay(i, mates, blocks, not linked(mates[0], hosts))
 var out = []
 ways.bridges(i, age_of(g.w.tiles[i].owner), out)
 if not built.has(i): built[i] = []
 built[i].append_array(out)
 # The bridges of a tile stand with whatever else is on it.
 if not hosts.has(i): for e in out: grading.lists[i][0].append([e, i, null, e[1].origin])
 for q in ways.benches(i): grading.add("road %d" % i, i, q)

## The streets of each town, as [points, half width], and how they are paved.
var paved_ = {}
## The town's own streets, and footpaths from the doors of public buildings to the nearest road.
func lanes(i):
 for street in paved_.get(i, [[]])[0]: for k in street[0].size() - 1:
  var q = [street[0][k], street[0][k + 1], street[1]]
  var id = g.w.locate((q[0] + q[1]).normalized(), i)
  if g.w.tiles[id].water: continue
  var a = grading.local(q[0], id)
  var b = grading.local(q[1], id)
  var run = a.distance_to(b)
  if run < 1e-4: continue
  var ha = grading.rest(a.x, a.y, id)
  var hb = grading.rest(b.x, b.y, id)
  var m = (a + b) * 0.5
  var ax = (b - a) / run
  grading.add(i, id, [m.x, m.y, ax.x, ax.y, run * 0.5, q[2], (ha + hb) * 0.5, 0.02, 0.002, "lane", 0.0, (hb - ha) / run])
 if paved_.has(i): return
 for row in grading.lists[i][0]:
  var q = row[2]
  if q == null or maxf(q[4], q[5]) < 0.05 or not ways.course.has(row[1]): continue
  var door = Vector2(q[0], q[1]) + Vector2(-q[3], q[2]) * (q[5] + 0.012)
  var best = 0.16
  var to = null
  for j in ways.course[row[1]]: for p in ways.course[row[1]][j][0]: if p.distance_to(door) < best:
   best = p.distance_to(door)
   to = p
  if to == null or best < 0.03: continue
  var n = maxi(1, int(best / 0.03))
  for k in n:
   var a: Vector2 = door.lerp(to, float(k) / n)
   var b: Vector2 = door.lerp(to, float(k + 1) / n)
   if not dry(grading.point(row[1], b.x, b.y), row[1], 0.012): break
   var ha = grading.rest(a.x, a.y, row[1])
   var hb = grading.rest(b.x, b.y, row[1])
   var run = a.distance_to(b)
   var m = (a + b) * 0.5
   var ax = (b - a) / run
   grading.add(i, row[1], [m.x, m.y, ax.x, ax.y, run * 0.5, 0.007, (ha + hb) * 0.5, 0.02, 0.003, "lane", 0.0, (hb - ha) / run])

func linked(i, hosts): return g.w.tiles[i].get("road", "") != "" or g.w.tiles[i].get("wonder", "") != "" or hosts.has(i)

func lay_roads(hosts):
 var w = g.w
 var list = []
 for i in g.sim.p.seen:
  if linked(i, hosts) and not w.tiles[i].water: list.append(i)
 var sig = str(hash(list.map(func(i): return [i, w.tiles[i].get("road", ""), age_of(w.tiles[i].owner) >= 5, hosts.has(i)])) + grading.stamp)
 if sig == road_stamp: return false
 road_stamp = sig
 road_jobs = []
 for i in list:
  var t = w.tiles[i]
  var mates = arms_of(i, hosts)
  if ways.course.get(i, {}).has(-1): mates.append(-1)
  for j in mates:
   var rail = j >= 0 and t.get("road", "") == "Railroad" and (w.tiles[j].get("road", "") == "Railroad" or hosts.has(j))
   # A stretch is as good as the road under it. Where a road runs into a town the street takes after it.
   var own = t.get("road", "")
   if own == "" and j >= 0: own = w.tiles[j].get("road", "")
   var code = 2.0 if rail else {"Stone road": 1.0, "Road": 3.0, "Railroad": 3.0, "Highway": 4.0}.get(own, 0.0)
   road_jobs.append([i, j, code])
  if hosts.has(i) and hosts[i].at == i and paved_.has(i): road_jobs.append([i, -2, paved_[i][1]])
 # A great reveal can uncover a thousand stretches at once. Those before the camera come first, and the old
 # roads stay until the new ones are ready.
 var look = g.shell.basis.inverse() * Vector3.BACK
 road_todo = road_jobs.filter(func(job): return not has_strip(job))
 var first = not paved
 paved = true
 if not first and g.streaming and not g.Pace.on and road_todo.size() > 24:
  road_todo = road_todo.map(func(job): return [look.dot(w.tiles[job[0]].p), job])
  road_todo.sort()
  road_todo = road_todo.map(func(e): return e[1])
  road_due = Time.get_ticks_msec() + 500
  return pave_on(Time.get_ticks_usec() + 8000)
 return pave_on()

## Wonders inside a city stand where the settling of the town left them.
func reseat(i, out):
 for core in hearts:
  if core != i and i not in g.w.tiles[core].adj: continue
  for e in out: if e[0] == hearts[core][4] and e[1].origin.normalized().distance_to(hearts[core][0]) < 0.02 * g.w.spacing: hearts[core][1] = e[1].origin.length() - g.R

var road_jobs = null
var road_todo = []
## False until the roads of this world have been laid once, all together, as the world opens.
var paved = false
var road_due = 0
func pave_on(until = 0):
 while road_todo.size():
  stretch(road_todo.pop_back())
  if until > 0 and Time.get_ticks_usec() > until: break
 if road_todo.size() and Time.get_ticks_msec() < road_due: return false
 road_due = Time.get_ticks_msec() + 500
 var tv = PackedVector3Array()
 var tn = PackedVector3Array()
 var tu = PackedVector2Array()
 var tu2 = PackedVector2Array()
 for job in road_jobs:
  if road_todo.size() and not has_strip(job): continue
  var got = stretch(job)
  tv.append_array(got[0])
  tn.append_array(got[1])
  tu.append_array(got[2])
  tu2.append_array(got[3])
 if road_todo.is_empty(): road_jobs = null
 paths.mesh = null
 if tv.is_empty(): return true
 var arr = []
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX] = tv
 arr[Mesh.ARRAY_NORMAL] = tn
 arr[Mesh.ARRAY_TEX_UV] = tu
 arr[Mesh.ARRAY_TEX_UV2] = tu2
 var mesh = ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
 paths.mesh = mesh
 return true

## Each half of a road between two tiles, kept until the ground near it changes, so that one new stretch
## does not lay every road in the world again.
var strips = {}
func loosen(i):
 sure_id = -1
 strips.erase(i)
 for j in g.w.tiles[i].adj: strips.erase(j)

func has_strip(job): return strips.has(job[0]) and strips[job[0]].has(job[1] * 8 + int(job[2]))
func stretch(job):
 var i = job[0]
 var key = job[1] * 8 + int(job[2])
 if not strips.has(i): strips[i] = {}
 if not strips[i].has(key): strips[i][key] = strip(i, job[1], job[2])
 return strips[i][key]

## The surveyed points of a road joined by one flowing line, that meets its other half across the border without a corner.
const FINE = 4
func curve(points, beyond):
 var out = PackedVector2Array()
 var n = points.size()
 if n < 2: return points
 for k in n - 1:
  var a = points[k - 1] if k > 0 else points[0] * 2.0 - points[1]
  var b = points[k]
  var c = points[k + 1]
  var d = points[k + 2] if k + 2 < n else (beyond if beyond != Vector2.ZERO else c * 2.0 - b)
  # Tangents no longer than the stretch itself, so that a short one beside a long one does not loop.
  var most = b.distance_to(c)
  var u = ((c - a) * 0.5).limit_length(most)
  var v = ((d - b) * 0.5).limit_length(most)
  for q in FINE:
   var t = float(q) / FINE
   var t2 = t * t
   var t3 = t2 * t
   out.append(b * (2.0 * t3 - 3.0 * t2 + 1.0) + u * (t3 - 2.0 * t2 + t) + c * (3.0 * t2 - 2.0 * t3) + v * (t3 - t2))
 out.append(points[n - 1])
 return out

func strip(i, j, code):
 if j == -2: return ribbon(i, code)
 var w = g.w
 var tv = PackedVector3Array()
 var tn = PackedVector3Array()
 var tu = PackedVector2Array()
 var tu2 = PackedVector2Array()
 var way = ways.course.get(i, {}).get(j)
 if not way: return [tv, tn, tu, tu2]
 var broad = [0.012, 0.018, 0.017, 0.024, 0.034][int(code)] * w.spacing
 var along = 0.0
 var prev = []
 var lone = j < 0 or way[0][-1].distance_to(grading.local(ways.gate(i, j), i)) > 0.03
 var line = curve(way[0], Vector2.ZERO if lone else grading.local((ways.gate(i, j) + (w.tiles[j].p - w.tiles[i].p) * 0.1).normalized(), i))
 var last = line.size() - 1
 for k in last + 1:
  var v = grading.point(i, line[k].x, line[k].y) if k < last or lone else ways.gate(i, j)
  var from = grading.point(i, line[maxi(0, k - 1)].x, line[maxi(0, k - 1)].y)
  var to = grading.point(i, line[mini(last, k + 1)].x, line[mini(last, k + 1)].y)
  # At the border both halves use the same line across.
  var side = (to - from).cross(v).normalized() if k < last or lone else (w.tiles[j].p - w.tiles[i].p).cross(v).normalized()
  var deck = 0.0
  for q in way[2]: if k >= q[0] * FINE - 1 and k <= q[1] * FINE + 1: deck = q[2] + 0.0008 * width()
  var pair = []
  for e in [-1.0, 0.0, 1.0]:
   var u = (v + side * broad * e).normalized()
   pair.append(u * (g.R + (deck if deck > 0.0 else maxf(level(u, i), 0.006)) + 0.003))
  if k == 0 and code != 2.0:
   # A round end, so that arms meeting at any angle close over one another without a gap.
   var back = (from - to).slide(v).normalized()
   for q in 8:
    var a0 = -PI * 0.5 + PI * q / 8.0
    var a1 = a0 + PI / 8.0
    for e in [[0.0, 0.0], [a0, 1.0], [a1, 1.0]]:
     var u = (v + (side * sin(e[0]) + back * cos(e[0])) * broad * e[1] * 0.74).normalized()
     tv.append(u * (g.R + (deck if deck > 0.0 else maxf(level(u, i), 0.006)) + 0.0028))
     tn.append(v)
     tu.append(Vector2(0.5 + 0.34 * e[1], 0.025))
     tu2.append(Vector2(code, i))
  if prev:
   var len = prev[1].distance_to(pair[1])
   for s in 2:
    for q in [[prev[s], s, along], [pair[s], s, along + len], [pair[s + 1], s + 1, along + len], [prev[s], s, along], [pair[s + 1], s + 1, along + len], [prev[s + 1], s + 1, along]]:
     tn.append(v)
     tu.append(Vector2(q[1] * 0.5, q[2] / width()))
     tu2.append(Vector2(code, i))
     tv.append(q[0])
   along += len
  prev = pair
 return [tv, tn, tu, tu2]

## The streets of a town as ribbons, a little under the roads they meet.
func ribbon(i, code):
 var tv = PackedVector3Array()
 var tn = PackedVector3Array()
 var tu = PackedVector2Array()
 var tu2 = PackedVector2Array()
 for street in paved_.get(i, [[]])[0]:
  var line = curve(PackedVector2Array(street[0].map(func(v): return grading.local(v, i))), Vector2.ZERO)
  var along = 0.0
  var prev = []
  for k in range(0, line.size(), 2):
   var v = grading.point(i, line[k].x, line[k].y)
   var from = grading.point(i, line[maxi(0, k - 2)].x, line[maxi(0, k - 2)].y)
   var to = grading.point(i, line[mini(line.size() - 1, k + 2)].x, line[mini(line.size() - 1, k + 2)].y)
   var side = (to - from).cross(v).normalized() * (street[1] + 0.003) * g.w.spacing
   var pair = []
   for e in [-1.0, 1.0]:
    var u = (v + side * e).normalized()
    pair.append(u * (g.R + maxf(level(u, g.w.locate(u, i)), 0.006) + 0.0022))
   if prev:
    var len = prev[0].distance_to(pair[0]) * 0.5 + prev[1].distance_to(pair[1]) * 0.5
    for q in [[prev[0], 0.0, along], [pair[0], 0.0, along + len], [pair[1], 1.0, along + len], [prev[0], 0.0, along], [pair[1], 1.0, along + len], [prev[1], 1.0, along]]:
     tv.append(q[0])
     tn.append(v)
     tu.append(Vector2(q[1], q[2] / width()))
     tu2.append(Vector2(code, i))
    along += len
   prev = pair
 return [tv, tn, tu, tu2]

# Drawing --------------------------------------------------------------------------------------

## Removes trees and scrub where people have cleared the ground. Keeps a few as street trees.
func cleared(i, at, k):
 var cut = bare.get(i, 0.0)
 var v = at.normalized()
 if g.w.carve.has(i):
  var e = g.w.carve[i]
  if e.kind == "Earth mound": return v.distance_to(e.at) < 0.2 * e.get("fit", 1.0) * g.w.spacing
  if e.lots:
   var p = Estates.local(g.w, e, v)
   for q in e.lots: if absf(q.x - p.x) + absf(q.y - p.y) < 0.045: return true
  if e.d.has("c") and not Estates.open(e, Estates.local(g.w, e, v), 0.012): return true
  return g.w.landscape(v, i)[4].w > 0.12 or slope(v, i) > 1.5
 if cut > 0.0 and cut < 1.0 and depth(v, i) > 1.0 - cut: return true
 # Nothing grows through a floor or on a doorstep.
 if grading.maps.has(i):
  var p = grading.local(v, i)
  if grading.read(grading.maps[i], p.x, p.y, 3) > 0.25: return true
 if towns.get(i, 0.0) <= 0.0: return false
 for c in g.sim.cities:
  if g.w.tiles[c.at].p.distance_to(v) > 4.0 * g.w.spacing: continue
  var r = Works.reach(g.sim, c) * (0.96 if g.sim.stage(c) > 0 else 0.62)
  for core in Works.cores(c):
   if g.w.tiles[core].p.distance_to(v) < r * g.w.spacing: return k % 11 != 0
 return false

func stream_in(force = false):
 if g.title or not visible: return
 sure_id = -1
 var look = g.shell.basis.inverse() * Vector3.BACK
 var near = 0 if g.height() < 6.2 else (1 if g.height() < 13.0 else 2)
 if not force and near == band and look.distance_squared_to(axis) < [0.004, 0.02, 0.05][near]: return
 axis = look
 band = near
 var crowd = {}
 for i in cache:
  if cache[i][1].is_empty(): continue
  var d = look.distance_squared_to(g.w.tiles[i].p)
  if d > [1.0, 1.5, 2.1][near] * g.reach_far: continue
  var t = g.w.tiles[i]
  var lit = int(t.owner >= 0 and t.owner < g.sim.players.size() and g.sim.has("Electricity", g.sim.players[t.owner]))
  var tier = 2 if near == 2 else int(near > 0 or d > (0.2 if g.quality >= 2 else 0.1))
  var got = packed(i, int(g.remembered(i)), lit, tier)
  for k in got:
   if crowd.has(k): crowd[k].append_array(got[k])
   else: crowd[k] = got[k].duplicate()
 for k in stands: if not crowd.has(k): stands[k].visible = false
 for k in crowd:
  if not meshes.has(k): continue
  if not stands.has(k):
   stands[k] = swarm(k, [], roam_mats.get(GAITS.get(k, "graze"), mat) if k[0] == "~" else mat)
   group.add_child(stands[k])
  g.pour(stands[k].multimesh, crowd[k])
  stands[k].visible = true
  stands[k].cast_shadow = int(g.shade > 0 and band == 0)

## A tile's buildings as ready-made numbers: worked out once, then only copied as the camera moves.
var packs = {}
var stands = {}
func packed(i, dim, lit, tier):
 var sig = dim + 2 * lit + 4 * tier
 if not packs.has(i): packs[i] = {}
 if packs[i].has(sig): return packs[i][sig]
 var out = {}
 var site = g.site_data(i)
 for e in cache[i][1]:
  if e[2] == 1 and tier > 0 or e[2] == 2 and tier == 2: continue
  if not out.has(e[0]): out[e[0]] = PackedFloat32Array()
  g.pack(out[e[0]], e[1], 1.0 - lit, float(2 * site[0] + 4 * (hash(e[1].origin) % 16) + 64 * int(i / 2048)), float(dim), float(i % 2048), site[1])
 packs[i][sig] = out
 return out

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
 inst.cast_shadow = int(g.shade > 0 and band == 0)
 return inst

# Wild animals ---------------------------------------------------------------------------------

const BANDS = {"Raiders": ["Tribal", "Tribal", "Archer", "Spearman"], "Horse raiders": ["Horseman", "Horse archer"], "War band": ["Swordsman", "Spearman", "Archer", "Tribal", "Swordsman"]}
const GIANTS = ["Mammoth", "Elephant", "Woolly rhino", "Giant sloth", "Giant elk"]
const PACKS = {"Deer": ["Deer", "Hind"], "Lions": ["Lions", "Lioness"]}
func pose_of(b, j, v, id, yaw):
 var cast = PACKS.get(b.kind, [b.kind])
 var k = cast[0] if j == 0 or cast.size() == 1 else cast[1]
 if BANDS.has(b.kind): k = BANDS[b.kind][j % BANDS[b.kind].size()]
 var a = j * GOLDEN + b.uid
 var size = beast_scale(k)
 var long = meshes["~" + k].get_aabb().size.z * size
 var q = 0.0 if b.n == 1 else minf(0.36, maxf(0.09, long * 0.62) * sqrt(j + 0.35))
 var u = (v + g.pose(v) * Vector3(sin(a) * q, 0, cos(a) * q) * g.w.spacing).normalized()
 return ["~" + k, spot(u, id, yaw + 0.5 * sin(j * 5.1 + b.uid), size * (1.0 if j % 4 else 0.86), 0.0, 0.6)]

## Wild animals stand beside troops at the size of troops, and follow the Unit size setting with them. A horse of the wild is
## as big as a horse with a rider; the small are helped a little and the giants held back, so none is lost or fills its tile.
const MAN = 0.0198  # a grown man on the scale the animals were modelled at
func beast_scale(k):
 var man = g.troops.meshes.get("Settler")
 var box = meshes["~" + k].get_aabb()
 var tall = (man.get_aabb().end.y if man else 0.054) * g.troops.grow("", false)
 # Raiders on foot are as tall as any soldier, and on horseback as tall as any rider.
 if k in ["Horseman", "Horse archer"]: return tall * 1.6 / maxf(0.004, box.end.y)
 if g.troops.meshes.has(k) or k == "Tribal": return tall * 1.1 / maxf(0.004, box.end.y)
 var stature = maxf(box.end.y, box.size.z * 0.6)
 return 0.9 * tall / MAN * pow(stature / MAN, -0.35)

## Huts round a fire, then a fence of stakes, then watchtowers and a hall.
func camp_poses(b, id):
 var out = []
 var lvl = b.get("level", 1)
 var hut = "Hut_%s_" % climate(g.w.tiles[id])
 var ring = [4, 7, 10][lvl - 1]
 var add = func(k, x, z, turn, size): if meshes.has(k): out.append([k, spot(offset(id, x, z), id, turn, size)])
 for j in ring:
  var a = j * TAU / ring + b.uid
  var r = 0.11 + 0.035 * (j % 2) + 0.02 * lvl
  add.call("Ger" if j % 3 == 2 else hut + str(j % 2), sin(a) * r, cos(a) * r, a + PI, 2.0)
 add.call("Torch", 0.0, 0.0, 0.0, 2.2)
 add.call("Logs", 0.05, 0.03, 0.8, 1.2)
 add.call("Cart", -0.06, 0.04, 0.8, 1.4)
 if lvl > 1:
  var n = 20
  for j in n:
   if j == 0: continue
   var a = j * TAU / n + b.uid
   add.call("Fence", sin(a) * 0.25, cos(a) * 0.25, a, 2.0)
 if lvl > 2:
  add.call("Longhouse", 0.0, -0.06, 0.3 + b.uid, 1.1)
  for j in 3: add.call("City tower", sin(j * TAU / 3 + b.uid) * 0.25, cos(j * TAU / 3 + b.uid) * 0.25, 0.0, 1.0)
 for j in 2 + lvl:
  var a = j * GOLDEN + b.uid
  add.call("~Tribal", sin(a) * (0.05 + 0.02 * j), cos(a) * (0.05 + 0.02 * j), a, scale_of("Tribal") * 0.62)
 return out

func stock():
 var live = {}
 for b in g.sim.beasts:
  if not g.sim.p.vision.has(b.at): continue
  live[b.uid] = b
  if shown.has(b.uid) and shown[b.uid].at != b.at:
   shown[b.uid].from = shown[b.uid].at
   shown[b.uid].at = b.at
   shown[b.uid].time = STRIDE if g.quick else 0.0
  elif not shown.has(b.uid): shown[b.uid] = {"at": b.at, "from": b.at, "time": 9.0, "yaw": rand(b.uid, 3) * TAU}
 for k in shown.keys(): if not live.has(k): shown.erase(k)
 draw_herds()

const STRIDE = 2.4
## Resting herds are worked out once and copied; only the ones moving in front of the camera are
## walked step by step. Everything else in the world costs nothing from frame to frame.
var rests = {}
var folds = {}
## A band of barbarians stands and marches as the company it fights as.
func company(b, v, id, yaw):
 var out = []
 var men = g.troops.ranks(b.unit, 100.0 * b.hp / Wildlife.full(b))
 var size = g.troops.grow(b.unit, false)
 var gap = size * 0.94 * minf(1.0, pow(3.0 / size, 0.6))
 var face = g.pose(v) * Basis(Vector3.UP, yaw)
 for r in men:
  var k = "~" + r[0]
  if not meshes.has(k):
   if g.troops.meshes.get(r[0], null) == null: continue
   meshes[k] = g.troops.meshes[r[0]]
   heights[k] = meshes[k].get_aabb().end.y
  out.append([k, spot((v + (face.x * r[1] + face.z * r[2]) * gap * g.w.spacing).normalized(), id, yaw, r[3] * size, 0.0, 0.5)])
 return out

func herd_pack(b, s, v, id):
 var out = {}
 var count = maxi(1, ceili(b.n * float(b.hp) / Wildlife.full(b)))
 # Beside a great work, never on its court.
 if g.w.tiles[id].get("wonder", ""): v = offset(id, 0.4, 0.34)
 var site = g.site_data(id)
 var poses = camp_poses(b, id) if b.kind == "Barbarian camp" else company(b, v, id, s.yaw) if b.has("unit") and g.troops.meshes.size() else range(mini(count, 4) if b.kind in GIANTS else count).map(func(j): return pose_of(b, j, v, id, s.yaw))
 for e in poses:
  if not out.has(e[0]): out[e[0]] = PackedFloat32Array()
  g.pack(out[e[0]], e[1], 1.0, float(2 * site[0] + 4 * (hash(e[1].origin) % 16) + 64 * int(id / 2048)), 0.0, float(id % 2048), site[1])
 return out

func draw_herds():
 var still = {}
 var running = {}
 var look = g.shell.basis.inverse() * Vector3.BACK
 var tiles = g.w.tiles
 for b in g.sim.beasts:
  if not shown.has(b.uid): continue
  var s = shown[b.uid]
  # Nothing beyond the horizon, and no herds at all from orbit.
  if look.distance_squared_to(tiles[s.at].p) > (1.0 if g.height() < 6.2 else 1.5) * g.reach_far: continue
  var f = clampf(s.time / STRIDE, 0.0, 1.0)
  if f < 1.0:
   var v = tiles[s.from].p.lerp(tiles[s.at].p, smoothstep(0.0, 1.0, f)).normalized()
   if s.from != s.at: s.yaw = yaw_to(v, tiles[s.at].p)
   var got = herd_pack(b, s, v, g.w.locate(v, s.at))
   for k in got:
    if running.has(k): running[k].append_array(got[k])
    else: running[k] = got[k]
  else:
   var sig = "%d %d %d %.2f %d %d" % [s.at, b.n + 100 * b.get("level", 0), b.hp, s.yaw, g.quality, g.troops.size]
   if not rests.has(b.uid) or rests[b.uid][0] != sig: rests[b.uid] = [sig, herd_pack(b, s, tiles[s.at].p, s.at)]
   var got = rests[b.uid][1]
   for k in got:
    if still.has(k): still[k].append_array(got[k])
    else: still[k] = got[k].duplicate()
 for set in [[still, "s", mat], [running, "r", walk_mat]]:
  for k in set[0]:
   if not meshes.has(k): continue
   var key = set[1] + k
   if not folds.has(key):
    folds[key] = swarm(k, [], set[2])
    herds.add_child(folds[key])
   g.pour(folds[key].multimesh, set[0][k])
   folds[key].visible = true
 for key in folds: if not (still if key[0] == "s" else running).has(key.substr(1)): folds[key].visible = false

func advance(delta):
 if g.title: return
 if work:
  until = Time.get_ticks_usec() + clampi(int(delta * 300000.0), 6000, 30000)
  work.go.emit()
 elif again: refresh()
 # A town waits for the ground it is to stand on.
 elif cursor > 0 and not g.relaying(): refresh(cursor)
 elif road_jobs != null: pave_on(Time.get_ticks_usec() + clampi(int(delta * 300000.0), 5000, 60000))
 var was = axis
 stream_in()
 var look = g.shell.basis.inverse() * Vector3.BACK
 var busy = was != axis
 for k in shown:
  if shown[k].time < STRIDE:
   # Herds out of sight simply arrive.
   if g.range_now > 9.0 or look.distance_squared_to(g.w.tiles[shown[k].at].p) > 0.35: shown[k].time = STRIDE
   else: shown[k].time += delta
   busy = true
 if busy: draw_herds()
