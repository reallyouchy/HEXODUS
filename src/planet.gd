extends RefCounted
## Dual of a recursively refined icosahedron. Shared face centers form the cell corners.
## Worlds grow from tectonic plates: boundaries raise ranges, arcs and rifts, wind carries
## rain off warm seas, currents cool or warm coasts and rivers follow a filled drainage graph.
## The cells stay the simulation grid; `sample` turns them into one continuous landscape.
## Wild herds worth a camp, each in its own country.
const GAME = ["Deer", "Bison", "Boar", "Gazelle", "Reindeer"]
## The grazing herd a country keeps in place. Boar and gazelle only roam.
static func pasture(bio): return {"Jungle": "Cattle", "Swamp": "Cattle", "Marsh": "Cattle", "Bog": "Deer", "Savannah": "Cattle", "Desert": "Camels"}.get(bio, game(bio))
const ANIMALS = ["Cattle", "Sheep", "Horses", "Furs", "Deer", "Bison", "Boar", "Gazelle", "Reindeer", "Camels", "Llamas", "Ivory"]
static func game(bio): return {"Ice": "Reindeer", "Tundra": "Reindeer", "Taiga": "Reindeer", "Jungle": "Boar", "Swamp": "Boar", "Marsh": "Boar", "Bog": "Boar", "Savannah": "Gazelle", "Desert": "Gazelle", "Grassland": "Bison"}.get(bio, "Deer")
const PLANTS = ["Rice", "Wheat", "Corn", "Barley", "Potatoes"]
## Everything that has to be watered to grow.
const FLORA = PLANTS + ["Grapes", "Cotton", "Sugar", "Spices", "Coffee", "Dates", "Bananas", "Tea", "Cocoa", "Silk", "Incense"]
## Open desert with no river, oasis, lake, coast or navigable river at hand. Nothing grows wild there.
func parched(t): return t.bio == "Desert" and not t.water and t.river < 0 and not t.get("oasis", false) and not t.adj.any(func(a): return tiles[a].water or tiles[a].get("navigable", false))
func clear_parched():
 for i in tiles.size(): if tiles[i].res in FLORA and parched(tiles[i]): tiles[i].res = ["Camels", "Salt"][absi(hash([world_seed, i, "parched"])) % 2]
const CASH = ["Grapes", "Cotton", "Sugar", "Spices", "Coffee", "Dates", "Bananas", "Tea", "Cocoa", "Silk", "Incense"]
const WETLANDS = ["Swamp", "Marsh", "Bog", "Mangroves", "Wetland"]
const Marvels = preload("res://src/marvels.gd")
const PALETTE = {"Estuary": "54988b", "Mangroves": "367b69", "Swamp": "4c7045", "Marsh": "8f994a", "Bog": "847041", "Deep ocean": "14477c", "Shallow ocean": "218cb0", "Lake": "40bfce", "Sea ice": "cfebee", "Kelp forest": "147f87", "Seagrass": "1aaa9b", "Coral reef": "32c6c4", "Abyss": "102e5c", "Ice": "e2f2ff", "Tundra": "8a8466", "Taiga": "31553a", "Forest": "3d6430", "Grassland": "86893c", "Desert": "c9a46a", "Savannah": "aa8c47", "Jungle": "295d31", "Wetland": "4d6c42", "Mare": "5b5d63", "Regolith": "9a9a9e", "Highland": "c7c6c4", "Red dust": "b4573a", "Rust plains": "c97a4e", "Basalt": "4a4040", "Ash": "6f6a66", "Sulfur plains": "d9c25a", "Frost": "dfeaf2", "Ice sheet": "f1f7fb"}
## Biomes for worlds other than the home planet, from low ground to high.
const ALIEN = {"moon": ["Mare", "Regolith", "Highland"], "rust": ["Red dust", "Rust plains", "Basalt"], "ember": ["Sulfur plains", "Basalt", "Ash"], "ice": ["Frost", "Ice sheet", "Ice sheet"]}
const LAND_SHARE = 0.36
var tiles = []
var starts = []
var plates = []
var world_seed = 0
var midpoints = {}
var rand = RandomNumberGenerator.new()
var spacing: float = 0.07
## Width of a tile against one on the standard world. Ground is always worked out as if tiles were that
## wide and then scaled, so hills, cliffs and peaks have the same proportions on every size of world.
var lay: float = 1.0
func grain():
 lay = clampf(spacing / 0.0751, 0.4, 1.7)
 if absf(lay - 1.0) < 0.02: lay = 1.0
 detail = noise(9.0 / lay, 610, 3)
 ridges = noise(5.2 / lay, 352, 4)
 shore_noise = noise(2.4 / lay, 733, 2)

var detail: FastNoiseLite
var ridges: FastNoiseLite

func vertex(v):
 tiles.append(dict_for(v.normalized()))
 return tiles.size() - 1

func dict_for(v):
 return {"p": v, "adj": [], "corners": [], "kind": "", "bio": "", "res": "", "river": -1, "improvement": "", "height": 0.0, "water": false, "wet": 0.0, "heat": 0.0, "owner": -1, "cooldown": 0, "plate": -1, "base": 0.0, "rug": 0.0, "flow": 0.0, "form": "", "volcanic": false, "level": 0.0, "e": 0.0, "season": 0.0}

func mid(a, b):
 var key = Vector2i(min(a, b), max(a, b))
 if not midpoints.has(key):
  midpoints[key] = vertex(tiles[a].p + tiles[b].p)
 return midpoints[key]

func face(a, b, c, depth):
 if depth:
  var u = mid(a, b)
  var v = mid(b, c)
  var w = mid(c, a)
  face(a, u, w, depth - 1)
  face(u, b, v, depth - 1)
  face(w, v, c, depth - 1)
  face(u, v, w, depth - 1)
 else:
  var ctr = (tiles[a].p + tiles[b].p + tiles[c].p).normalized()
  for j in [a, b, c]:
   tiles[j].corners.append(ctr)
   for k in [a, b, c]:
    if j != k and not tiles[j].adj.has(k): tiles[j].adj.append(k)

## The same sphere at any frequency: each icosahedron face is cut into f x f triangles, and cells
## on shared edges are found by position. 10 f^2 + 2 cells in all.
func geodesic(a, b, c, f):
 var grid = {}
 for i in f + 1:
  for j in f + 1 - i:
   if i == 0 and j == 0: grid[Vector2i(i, j)] = a
   elif i == f: grid[Vector2i(i, j)] = b
   elif j == f: grid[Vector2i(i, j)] = c
   else:
    # Equal steps of angle keep the cells close to one size.
    var u = float(i) / f
    var v = float(j) / f
    var pt = (tiles[a].p * sin((1.0 - u - v) * 1.107) + tiles[b].p * sin(u * 1.107) + tiles[c].p * sin(v * 1.107)).normalized()
    var key = Vector3i((pt * 4000.0).round())
    var found = -1
    if i == 0 or j == 0 or i + j == f:
     for dx in range(-1, 2):
      for dy in range(-1, 2):
       for dz in range(-1, 2):
        found = maxi(found, midpoints.get(key + Vector3i(dx, dy, dz), -1))
    if found < 0:
     found = vertex(pt)
     if i == 0 or j == 0 or i + j == f: midpoints[key] = found
    grid[Vector2i(i, j)] = found
 for i in f:
  for j in f - i:
   face(grid[Vector2i(i, j)], grid[Vector2i(i + 1, j)], grid[Vector2i(i, j + 1)], 0)
   if i + j < f - 1: face(grid[Vector2i(i + 1, j)], grid[Vector2i(i + 1, j + 1)], grid[Vector2i(i, j + 1)], 0)

func patch(id, radius):
 var out = [id]
 var begin = 0
 var met = {id: true}
 for k in radius:
  var end = out.size()
  for j in range(begin, end):
   for n in tiles[out[j]].adj:
    if met.has(n): continue
    met[n] = true
    out.append(n)
  begin = end
 return out

func rings(id, radius):
 var dist = {id: 0}
 var front = [id]
 for k in radius:
  var nxt = []
  for j in front:
   for n in tiles[j].adj:
    if not dist.has(n):
     dist[n] = k + 1
     nxt.append(n)
  front = nxt
 return dist

func near(a, b):
 return tiles[a].p.distance_to(tiles[b].p) / spacing

## Tiles by the small block of space they lie in, so that `nearest` need not ask them all. Made for one list of tiles, whose
## places never change.
var blocks = {}
var blocks_of = null
const BLOCK = 24.0
func nearest(v):
 var best = -1.0
 var id = 0
 if tiles.size() > 2000:
  if not is_same(blocks_of, tiles) or blocks.get("n") != tiles.size():
   blocks = {"n": tiles.size()}
   blocks_of = tiles
   for i in tiles.size():
    var key = Vector3i((tiles[i].p * BLOCK).floor())
    if not blocks.has(key): blocks[key] = PackedInt32Array()
    blocks[key].append(i)
  # Whoever is nearest lies in a block next to that of v, or else farther than a block is wide: then all are asked.
  var at = Vector3i((v * BLOCK).floor())
  id = tiles.size()
  for x in 3: for y in 3: for z in 3: for i in blocks.get(at + Vector3i(x - 1, y - 1, z - 1), []):
   var d = tiles[i].p.dot(v)
   if d > best or d == best and i < id:
    id = i
    best = d
  if id < tiles.size() and tiles[id].p.distance_to(v) < 0.9 / BLOCK: return id
  best = -1.0
  id = 0
 for i in tiles.size():
  var d = tiles[i].p.dot(v)
  if d > best:
   id = i
   best = d
 return id

## Walk from a hint cell toward the cell containing v. Much faster than `nearest` for nearby points.
func locate(v, hint):
 var id = hint
 while true:
  var best = tiles[id].p.dot(v)
  var nxt = id
  for a in tiles[id].adj:
   var d = tiles[a].p.dot(v)
   if d > best:
    best = d
    nxt = a
  if nxt == id: return id
  id = nxt
 return id

func noise(freq, s, octaves = 4):
 var f = FastNoiseLite.new()
 f.seed = world_seed + s
 f.frequency = freq
 f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
 f.fractal_octaves = octaves
 return f

func heap_push(h, key, id):
 h.append(Vector2(key, id))
 var i = h.size() - 1
 while i > 0:
  var up = (i - 1) / 2
  if h[up].x <= h[i].x: break
  var tmp = h[up]
  h[up] = h[i]
  h[i] = tmp
  i = up

func heap_pop(h):
 var top = h[0]
 var last = h.pop_back()
 if h.size():
  h[0] = last
  var i = 0
  while true:
   var l = i * 2 + 1
   var r = l + 1
   var m = i
   if l < h.size() and h[l].x < h[m].x: m = l
   if r < h.size() and h[r].x < h[m].x: m = r
   if m == i: break
   var tmp = h[m]
   h[m] = h[i]
   h[i] = tmp
   i = m
 return top

## Map options: land (share of the surface above sea), heat and wet (climate shifts), plates (count).
# Indices follow Rules.CIVS. The same descriptions appear in civilization selection.
const START_BIASES = [
 ["River valleys near desert", {"river": 4.0, "Desert": 1.3}],
 ["Open plains below hills", {"Hills": 1.2, "Grassland": 1.1}],
 ["Gold deposits and desert trade routes", {"gold": 3.5, "Desert": 1.0, "Savannah": 0.6}],
 ["Grassland and grazing herds", {"Grassland": 1.8, "game": 1.3}],
 ["Mountain valleys and hills", {"Mountains": 2.1, "Hills": 1.0}],
 ["Fertile rivers and farmland", {"river": 3.0, "grain": 0.8}],
 ["Warm coasts and islands", {"coast": 4.5, "warm": 2.0, "sea": 0.8}],
 ["Cold coasts and forest", {"coast": 4.0, "cool": 2.5, "Taiga": 1.1, "Forest": 0.55}],
 ["Fertile plains and upland pastures", {"Grassland": 0.75, "Hills": 0.7, "game": 0.65}],
 ["Coastal hills and mountains", {"coast": 4.0, "Hills": 1.1, "Mountains": 1.3}],
 ["Lakes and wetlands", {"Lake": 3.0, "Wetland": 2.1, "warm": 0.7}],
 ["Metal and stone deposits", {"ore": 2.0, "river": 1.0}],
 ["Rainforest and river lowlands", {"Jungle": 2.6, "river": 1.2, "warm": 1.0}],
 ["Hills and rivers near a mild coast", {"Hills": 1.1, "river": 1.6, "coast": 1.6}],
 ["Great warm river plains", {"river": 3.4, "warm": 1.6}],
 ["Open grassland", {"Grassland": 2.4, "game": 1.0}],
 ["Temperate coasts and green country", {"coast": 4.2, "cool": 0.9, "Forest": 0.8, "Grassland": 0.8}],
 ["Savannah and cattle country", {"Savannah": 2.4, "game": 1.2, "river": 0.9}],
 ["Rich river farmland and woods", {"river": 2.4, "Forest": 0.8}],
 ["Temperate rivers and woodland", {"river": 2.4, "coast": 1.4, "Forest": 1.1}],
 ["Rich river farmland and woods", {"river": 2.2, "Forest": 1.1}],
 ["Dry hills with river valleys", {"river": 2.4, "Desert": 1.2, "Hills": 1.0}],
 ["Straits and mild coasts", {"coast": 3.6, "Hills": 0.9, "river": 1.0}],
 ["Great warm river plains", {"river": 3.2, "warm": 1.5}],
 ["High valleys beside jungle", {"Hills": 1.6, "Jungle": 1.5, "Mountains": 1.4, "warm": 0.8}],
 ["Cold forests and long rivers", {"cool": 2.6, "Taiga": 1.6, "Forest": 1.0, "river": 1.4}],
 ["Green country and old woods", {"Forest": 1.7, "Grassland": 1.3, "river": 1.0, "cool": 0.7}],
 ["River valleys between hills", {"river": 2.6, "Hills": 1.2, "coast": 1.6}],
 ["Warm islands and wet lowlands", {"coast": 4.0, "warm": 2.0, "Jungle": 1.1, "sea": 0.5}],
 ["Lakes and deep woods", {"Forest": 2.4, "Lake": 2.2, "river": 1.0}],
 ["Savannah and high stone", {"Savannah": 2.2, "Hills": 1.2, "river": 1.0, "warm": 0.8}],
 ["Mild coasts and narrow seas", {"coast": 3.8, "river": 1.2, "Hills": 0.8}],
 ["Cool plains and rivers", {"Grassland": 1.6, "river": 1.8, "cool": 1.0}],
 ["Dry uplands near the sea", {"coast": 3.0, "Hills": 1.4, "Grassland": 0.6}],
 ["Great rivers in dry country", {"river": 3.6, "Desert": 1.2}],
 ["Rivers across open plains", {"river": 3.6, "Grassland": 0.8, "grain": 0.8}],
 ["Rivers under rocky hills", {"river": 2.8, "Hills": 1.6, "ore": 0.8}],
 ["Marshes and river mouths", {"river": 3.2, "Wetland": 1.8, "warm": 0.6}],
 ["Broad river plains", {"river": 3.8, "warm": 0.8}],
 ["Jungle lakes and rivers", {"Jungle": 2.0, "Lake": 2.2, "river": 2.0, "Wetland": 1.0}],
 ["Green coasts and islands", {"coast": 4.4, "Forest": 1.2, "sea": 1.0, "Hills": 0.6}],
 ["Farmland between rivers", {"river": 3.4, "grain": 0.8}],
 ["River valleys near desert", {"river": 3.8, "Desert": 1.5}],
 ["Bright coasts and stony hills", {"coast": 4.0, "Hills": 1.4, "warm": 0.6}],
 ["Mountain valleys near the sea", {"Mountains": 1.8, "Hills": 1.6, "coast": 1.4}],
 ["Walled river valleys", {"river": 2.4, "Mountains": 1.4, "Hills": 1.0}],
 ["Hills and rivers near a mild coast", {"Hills": 1.1, "river": 1.8, "coast": 1.4}],
 ["Highlands above a warm sea", {"Hills": 2.0, "Mountains": 1.2, "coast": 1.4, "warm": 0.6}],
 ["Harbors on a warm coast", {"coast": 4.6, "warm": 1.0}],
 ["Rainforest by the sea", {"Jungle": 2.0, "coast": 3.0, "warm": 1.2}],
 ["Wide grassland and grazing herds", {"Grassland": 2.8, "game": 1.2}],
 ["Ocean coasts", {"coast": 4.6, "sea": 0.8, "Hills": 0.6}],
 ["Low rivers and wet coasts", {"Wetland": 2.4, "coast": 3.0, "river": 2.0, "cool": 0.6}],
 ["Dry hills above a warm sea", {"Hills": 2.2, "coast": 1.4, "warm": 1.0, "river": 0.8}],
 ["Open plains and wild herds", {"Grassland": 2.6, "Steppe": 1.6, "game": 1.4}],
 ["Broad rivers and deep woods", {"river": 2.6, "Forest": 1.6, "Grassland": 1.2, "cool": 0.6}],
 ["Dry high valleys", {"Hills": 1.8, "Steppe": 1.8, "Desert": 0.8, "river": 1.0}],
 ["Oases on the open steppe", {"Steppe": 2.4, "Desert": 0.8, "river": 1.8, "Grassland": 0.8}],
 ["Green river valleys under mountains", {"river": 2.4, "Forest": 1.4, "Hills": 1.4, "cool": 0.6}],
 ["Warm river plains", {"river": 2.6, "Valley": 1.6, "warm": 1.4, "Grassland": 0.8}],
 ["Warm coasts and river deltas", {"coast": 2.6, "river": 2.0, "warm": 1.6, "Valley": 0.8}],
 ["High green valleys", {"Hills": 2.6, "Mountains": 0.8, "Forest": 1.2, "river": 1.0}],
 ["Level fields and forest rivers", {"Grassland": 2.4, "Forest": 1.4, "river": 1.4, "cool": 0.8}],
 ["The river at the desert's edge", {"river": 2.8, "Savannah": 1.6, "Desert": 1.0, "Valley": 1.0}],
 ["Cold lakes and iron hills", {"cool": 1.6, "Taiga": 1.8, "Hills": 1.2, "coast": 1.4}],
 ["Islands and cold straits", {"coast": 3.4, "sea": 0.6, "cool": 1.0, "Grassland": 0.8}],
 ["Rice rivers in warm forest", {"river": 2.4, "Jungle": 1.6, "Wetland": 1.2, "warm": 1.4}],
 ["Forest rivers and rolling hills", {"Forest": 2.2, "river": 2.0, "Hills": 1.0, "cool": 0.6}],
 ["Wide plains by a great river", {"Grassland": 2.6, "river": 2.2, "Steppe": 0.8}],
 ["Green country by a narrow sea", {"coast": 2.2, "Grassland": 2.0, "river": 1.2, "cool": 0.6}],
 ["Oases under snowy mountains", {"Desert": 1.8, "Hills": 1.4, "Savannah": 0.8, "coast": 0.8}]
]

func start_features(i):
 var t = tiles[i]
 var f = {"Wetland": float(t.bio in WETLANDS), "river": float(t.river >= 0), "warm": t.heat, "cool": 1.0 - t.heat, "sea": 0, "coast": 0, "mild": 1.0 - 2.0 * absf(t.heat - 0.5), "bank": 0.0}
 f[t.bio] = 1.0
 for a in t.adj:
  var n = tiles[a]
  if n.river == i: f.river = 1.0
  if n.river >= 0 or n.kind == "Lake": f.bank = 1.0
  if n.water and n.kind != "Lake":
   f.sea += 1
   f.coast = 1
  f[n.bio] = f.get(n.bio, 0.0) + 0.7
  if n.kind != n.bio: f[n.kind] = f.get(n.kind, 0.0) + 0.7
  if n.kind == "Lake": f.Lake = 1.0
  if n.bio in WETLANDS: f.Wetland = 1.0
  if n.kind == "Hills" or n.res in ["Copper", "Iron", "Gold", "Silver", "Marble"]: f.ore = f.get("ore", 0) + 1
  if n.res == "Gold": f.gold = 1.0
  if n.res in ["Cattle", "Horses", "Sheep", "Camels", "Llamas"] + GAME: f.game = f.get("game", 0) + 1
  if n.res in ["Wheat", "Corn", "Rice"]: f.grain = 1.0
 return f

## The country a clan may camp in: any open land, however cold or wet, with a note of which of it is an island.
func wild_country(claimed):
 var out = {}
 var small = maxi(10, int(tiles.size() / 100.0))
 var seen = {}
 for i in tiles.size():
  if tiles[i].water or seen.has(i): continue
  var land = [i]
  seen[i] = true
  for j in land:
   for a in tiles[j].adj:
    if tiles[a].water or seen.has(a): continue
    seen[a] = true
    land.append(a)
  for j in land:
   var t = tiles[j]
   if t.kind not in ["Plains", "Hills"] or t.river >= 0 or t.bio == "Ice" or claimed.has(j) or t.get("natural_id", 0) > 0: continue
   var f = start_features(j)
   f.isle = float(land.size() > 1 and land.size() <= small)
   out[j] = f
 return out

func start_score(features, civ): return suits(features, START_BIASES[civ][1]) + (ISLE * features.get("isle", 0.0) if civ in ISLANDERS else 0.0)
## Peoples who lived on islands look for one first: a land of its own with room for a few towns, but no continent.
const ISLANDERS = [6, 9, 16, 26, 28, 40, 65]
const ISLE = 7.0
func mark_isles(sites):
 var seen = {}
 for i in tiles.size():
  if tiles[i].water or seen.has(i): continue
  var land = [i]
  seen[i] = true
  for j in land:
   for a in tiles[j].adj:
    if tiles[a].water or seen.has(a): continue
    seen[a] = true
    land.append(a)
  if land.size() < 10 or land.size() > maxi(60, int(tiles.size() / 22.0)): continue
  for j in land: if sites.has(j): sites[j].isle = 1.0

func suits(features, weights):
 var result = 0.0
 for key in weights: result += weights[key] * features.get(key, 0.0)
 return result

const WOODS=["Forest","Taiga","Jungle"]
## The one material a tile always offers: wood from forest, taiga and jungle, and stone from bare hills.
static func sources(t):
 if t.bio in WOODS and not t.water:return ["Wood"]
 return ["Stone"] if t.kind=="Hills" else []

## Each people starts within a step or two of both stone and wood.
func provision(id):
 for want in ["Wood","Stone"]:
  if patch(id,1).any(func(j):return want in sources(tiles[j])):continue
  for j in tiles[id].adj+patch(id,2):
   var t=tiles[j]
   if j==id or j in starts or t.water or t.kind!="Plains" or t.river>=0 or t.bio in WETLANDS or sources(t):continue
   if t.adj.any(func(a):return tiles[a].river==j):continue
   if want=="Wood":t.bio="Taiga" if t.heat<.34 else ("Jungle" if t.heat>.72 and t.wet>.5 else "Forest")
   else:
    t.kind="Hills"
    t.form=""
    t.rug=.09
    t.base+=.03
   break
 # And beside two fields at least that can be sown without any craft but Agriculture.
 var fields=patch(id,2).filter(func(j):return arable(tiles[j])).size()
 for j in tiles[id].adj+patch(id,2):
  if fields>=2:break
  var t=tiles[j]
  if j==id or j in starts or t.water or t.kind!="Plains" or t.bio in WETLANDS+["Ice"] or arable(t) or t.get("natural_id",0)>0:continue
  if t.bio in WOODS and patch(id,1).filter(func(a):return tiles[a].bio in WOODS).size()<2 and j in tiles[id].adj:continue
  t.bio="Grassland"
  fields+=1

## Ground that any farmer can sow, with no other craft.
func arable(t):return t.kind=="Plains" and not t.water and not t.get("navigable",false) and (t.bio=="Grassland" or t.bio in ["Savannah","Desert"] and (t.river>=0 or riverside(t)))

var opts = {}
const Pace = preload("res://src/pace.gd")
const Earth = preload("res://src/earth.gd")
const Shores = preload("res://src/shores.gd")
const Paint = preload("res://src/paint.gd")
## The bare grid of cells: where each tile lies, before anything is known of the land.
func lay_grid():
 var g = (sqrt(5) + 1) / 2
 for v in [Vector3(-1, g, 0), Vector3(1, g, 0), Vector3(-1, -g, 0), Vector3(1, -g, 0), Vector3(0, -1, g), Vector3(0, 1, g), Vector3(0, -1, -g), Vector3(0, 1, -g), Vector3(g, 0, -1), Vector3(g, 0, 1), Vector3(-g, 0, -1), Vector3(-g, 0, 1)]: vertex(v)
 for tri in [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]:
  if opts.has("freq"): geodesic(tri[0], tri[1], tri[2], opts.freq)
  else: face(tri[0], tri[1], tri[2], opts.get("depth", 4))

func clear(settings):
 polar_cells.clear()
 opts = settings
 heritage = {}
 tiles.clear()
 starts.clear()
 midpoints.clear()
 plates.clear()

## The corners of each tile in order round it, and the distance between tiles.
func set_grid():
 var total = 0.0
 for t in tiles:
  var u = t.p.cross(Vector3.FORWARD if abs(t.p.y) > 0.99 else Vector3.UP).normalized()
  var v = t.p.cross(u)
  t.corners.sort_custom(func(a, b): return atan2(a.dot(v), a.dot(u)) < atan2(b.dot(v), b.dot(u)))
  total += t.p.distance_to(tiles[t.adj[0]].p)
 spacing = total / tiles.size()

func generate(s, settings = {}):
 clear(settings)
 world_seed = s
 rand.seed = s
 lay_grid()
 set_grid()
 var n = tiles.size()
 detail = noise(9.0, 610, 3)
 ridges = noise(5.2, 352, 4)
 var crust = noise(1.6, 0)
 var rain_noise = noise(2.9, 81)
 if Pace.on: await Pace.rest(0.02, "Plates drift, collide and raise the ranges")
	# Plates grow outward from random seeds along noisy fronts.
 # How much the ground holds: 1 for the usual world, half of it for a scarce one, half as much again for an abundant one.
 plenty = float(opts.get("plenty", 1.0))
 var rich = 0.26
 var count = opts.get("plates", 10) + rand.randi() % 5
 var front = []
 for k in count:
  var id = rand.randi() % n
  while tiles[id].plate >= 0: id = rand.randi() % n
  var pole = Vector3(rand.randf_range(-1, 1), rand.randf_range(-1, 1), rand.randf_range(-1, 1)).normalized()
  plates.append({"continental": k < ceil(count * 0.45), "pole": pole, "spin": rand.randf_range(0.35, 1.0)})
  tiles[id].plate = k
  front.append(id)
 while front.size():
  var j = rand.randi() % front.size()
  var id = front[j]
  var open = tiles[id].adj.filter(func(a): return tiles[a].plate < 0)
  if open.is_empty():
   front[j] = front.back()
   front.pop_back()
   continue
  var a = open[rand.randi() % open.size()]
  tiles[a].plate = tiles[id].plate
  front.append(a)
 var e = PackedFloat32Array()
 e.resize(n)
 var volcanic = []
 volcanic.resize(n)
 volcanic.fill(false)
 var boundary = []
 boundary.resize(n)
 boundary.fill(99)
 for i in n:
  var t = tiles[i]
  var pl = plates[t.plate]
  e[i] = (0.15 if pl.continental else -0.3) + crust.get_noise_3dv(t.p) * 0.16

 for i in n:
  var t = tiles[i]
  var pa = plates[t.plate]
  var cross = t.adj.filter(func(x): return tiles[x].plate != t.plate)
  if cross.is_empty(): continue
  boundary[i] = 0
  var reach = rings(i, 4)
  var share = max(1.0, cross.size() * 0.75)
  for a in cross:
   var q = tiles[a]
   var pb = plates[q.plate]
   var dir = (q.p - t.p).normalized()
   var rel = (pa.pole.cross(t.p) * pa.spin - pb.pole.cross(q.p) * pb.spin).dot(dir)
   var st = clamp(abs(rel) / 1.1, 0.15, 1.0)
   for id in reach:
    var d = float(reach[id])
    if tiles[id].plate != t.plate: continue
    var add = 0.0
    if rel > 0:
     if pa.continental and pb.continental: add = 0.42 * st * exp(-d * d / 5.0)
     elif pa.continental:
      add = 0.34 * st * exp(-d * d / 2.6)
      if d <= 1 and st > 0.3: volcanic[id] = true
     elif pb.continental: add = -0.3 * st * exp(-d * d / 0.6)
     elif t.plate > q.plate:
      add = 0.36 * st * exp(-d * d / 1.1)
      if d <= 1: volcanic[id] = true
     else: add = -0.26 * st * exp(-d * d / 0.7)
    else:
     if pa.continental and pb.continental: add = -0.16 * st * exp(-d * d / 0.9)
     elif not pa.continental and not pb.continental: add = 0.13 * st * exp(-d * d / 1.4)
    e[id] += add / share
 if Pace.on: await Pace.rest(0.05)
	# Distance from the nearest boundary marks quiet continental shields.
 var dist_front = []
 for i in n: if boundary[i] == 0: dist_front.append(i)
 var depth = 0
 while dist_front.size():
  depth += 1
  var nxt = []
  for i in dist_front:
   for a in tiles[i].adj:
    if boundary[a] > depth:
     boundary[a] = depth
     nxt.append(a)
  dist_front = nxt
	# Hotspots punch volcanic islands and highlands through plate interiors.
 for k in 2 + rand.randi() % 3:
  var id = rand.randi() % n
  for j in patch(id, 1):
   e[j] += 0.32 if j == id else 0.12
  volcanic[id] = true
	# Folded belts at three wavelengths break up the broad plate uplift.
 var warp = noise(2.6, 901, 3)
 var fold_noise = noise(4.4, 902, 3)
 var spur = noise(8.1, 903, 2)
 var belts = PackedFloat32Array()
 belts.resize(n)
 for i in n:
  var p = tiles[i].p
  var offset = Vector3(warp.get_noise_3dv(p), warp.get_noise_3dv(p + Vector3.UP), warp.get_noise_3dv(p + Vector3.BACK)) * 0.115
  var fold = absf(fold_noise.get_noise_3dv(p + offset))
  var rib = absf(spur.get_noise_3dv(p - offset))
  belts[i] = (0.68 * exp(-fold * fold * 38.0) + 0.32 * exp(-rib * rib * 65.0)) - 0.45
  e[i] += detail.get_noise_3dv(p) * 0.085 + belts[i] * 0.148
	# Thermal erosion relaxes slopes that are too steep to stand.
 for step in 3:
  var moved = e.duplicate()
  for i in n:
   for a in tiles[i].adj:
    var diff = e[i] - e[a]
    if diff > 0.16:
     moved[i] -= (diff - 0.16) * 0.12
     moved[a] += (diff - 0.16) * 0.12
  e = moved
	# Sea level is set by the land share, except on the real Earth.
 var terra_map = opts.get("type", "") == "terra"
 if terra_map:
  if Heritage.has_map(n): heritage = Heritage.survey(n, opts.get("wonders", range(NATURALS.size())), opts.get("start_civs", []) if opts.has("homes") else [])
  terra(e, volcanic, boundary)
 else:
  for i in n:
   e[i] = e[i] * 0.78 + 0.125 * tanh(e[i] * 2.0) + 0.08 * belts[i]
  var sorted = e.duplicate()
  sorted.sort()
  var sea = sorted[int(n * (1.0 - opts.get("land", LAND_SHARE)))]
  for i in n: e[i] -= sea
  carve_coasts(e, belts)
  # One range of elevation for every planet size: the high country is always equally high,
  # and the ocean floor equally deep.
  var high = sorted[int(n * 0.985)] - sea
  var deep = sea - sorted[int(n * 0.03)]
  for i in n: e[i] *= (HIGH / maxf(0.05, high)) if e[i] > 0.0 else (DEEP / maxf(0.05, deep))
  settle_coasts(e)
		# Chains on submerged ridges, separated by shallow saddles.
  if opts.get("type", "earth") == "earth":
   var chains = 0
   for i in n:
    if chains >= maxi(3, int(n / 430.0 * float(opts.get("arcs", 1.0)))): break
    if e[i] > -0.075 or e[i] < -0.31 or absf(tiles[i].p.y) > 0.83: continue
    if not tiles[i].adj.all(func(j): return e[j] < -0.035): continue
    if belts[i] < 0.18 or absi(hash([i, s])) % (7 if opts.get("arcs", 1.0) < 2.0 else 3) != 0: continue
    var axis = tiles[i].p.cross(Vector3(0.31, 0.82, 0.22)).normalized()
    var at = i
    # Arcs bend as they run, like the Aleutians or the Antilles, and their islands differ in size.
    var bend = (fposmod(sin(i * 12.9898) * 43758.5453, 1.0) - 0.5) * 0.9
    for step in 6 + i % 4:
     axis = axis.rotated(tiles[at].p, bend)
     e[at] = (0.092 if step == 0 else 0.033 + 0.024 * sin(at)) if step % 2 == 0 else -0.044
     if step % 4 == 2:
      for j in tiles[at].adj:
       if e[j] < -0.044 and (i + j) % 5 == 0: e[j] = 0.026
     var next = -1
     var best = 0.47
     for j in tiles[at].adj:
      var d = axis.dot((tiles[j].p - tiles[at].p).normalized())
      if d > best and e[j] < -0.054:
       best = d
       next = j
     if next < 0: break
     at = next
    chains += 1


 if not terra_map:
  var comp = PackedInt32Array()
  comp.resize(n)
  comp.fill(-1)
  var limit = maxi(10, int(n * 0.004))
  for i in n:
   if e[i] >= 0.0 or comp[i] >= 0: continue
   var members = [i]
   comp[i] = i
   var k = 0
   while k < members.size():
    for a in tiles[members[k]].adj:
     if e[a] < 0.0 and comp[a] < 0:
      comp[a] = i
      members.append(a)
    k += 1
   if members.size() < limit:
    for m in members: e[m] = 0.012 + 0.012 * absf(sin(float(m) * 1.7))

 if not terra_map: sink_basins(e, boundary)
 if Pace.on: await Pace.rest(0.09, "Rain follows warm seas and rivers find their valleys")
 for i in n:
  var t = tiles[i]
  var alat = abs(asin(clamp(t.p.y, -1.0, 1.0))) / (PI * 0.5)
  t.heat = 1.05 - 1.12 * pow(alat, 1.35) - max(0.0, e[i]) * 0.54 + opts.get("heat", 0.0)
  if not terra_map: t.heat += 0.087 * warp.get_noise_3dv(t.p * 1.45)
  t.water = e[i] < 0
  if terra_map and lakes.has(i) and t.water:
   t.kind = "Lake"
   var shore_e = t.adj.filter(func(a): return e[a] > 0).map(func(a): return e[a])
   t.level = max(0.01, (shore_e.reduce(func(x, y): return x + y, 0.0) / shore_e.size() - 0.01) if shore_e else 0.01)
 for i in n:
  var t = tiles[i]
  if t.water: continue
  var alat = abs(asin(clamp(t.p.y, -1.0, 1.0))) / (PI * 0.5)
  var east = Vector3.UP.cross(t.p).normalized()
  var west_sea = 0
  var east_sea = 0
  for j in patch(i, 2):
   if not tiles[j].water: continue
   var side = (tiles[j].p - t.p).dot(east)
   if side < -0.02: west_sea += 1
   elif side > 0.02: east_sea += 1
  if west_sea > east_sea + 1:
   if alat > 0.14 and alat < 0.42: t.heat -= 0.06
   elif alat > 0.5 and alat < 0.78: t.heat += 0.08
  elif east_sea > west_sea + 1 and alat < 0.45: t.heat += 0.03
  t.season = clamp(alat * 1.3 * (1.0 - min(1.0, (west_sea + east_sea) / 10.0)), 0.0, 1.0)
	# Moisture rides the prevailing wind bands and rains out on rising ground.
 var moist = PackedFloat32Array()
 moist.resize(n)
 var rainfall = PackedFloat32Array()
 rainfall.resize(n)
 var winds = []
 for i in n:
  var t = tiles[i]
  var alat = abs(asin(clamp(t.p.y, -1.0, 1.0))) / (PI * 0.5)
  var east = Vector3.UP.cross(t.p).normalized()
  var toward_equator = -t.p.cross(east).normalized() * sign(t.p.y)
  var wind = (-east + toward_equator * 0.35) if alat < 0.34 else (east if alat < 0.67 else -east)
  winds.append(wind.normalized())
  moist[i] = clamp(t.heat, 0.08, 1.0) if t.water else 0.0
 for step in 9:
  var nxt = moist.duplicate()
  for i in n:
   var t = tiles[i]
   if t.water: continue
   var inc = 0.0
   var wsum = 0.0
   var upwind_e = 0.0
   for a in t.adj:
    var wgt = max(0.0, winds[a].dot((t.p - tiles[a].p).normalized()))
    inc += moist[a] * wgt
    upwind_e += max(0.0, e[a]) * wgt
    wsum += wgt
   if wsum > 0:
    inc /= wsum
    upwind_e /= wsum
   var lift = max(0.0, e[i] - upwind_e)
   var fall = inc * clamp(0.16 + lift * 3.2, 0.0, 0.85)
   nxt[i] = inc - fall
   rainfall[i] = fall
  moist = nxt
 for i in n:
  var t = tiles[i]
  var alat = abs(asin(clamp(t.p.y, -1.0, 1.0))) / (PI * 0.5)
  var band = 0.42 * exp(-pow(alat / 0.13, 2.0)) - 0.215 * exp(-pow((alat - 0.3) / 0.1, 2.0)) + 0.14 * exp(-pow((alat - 0.58) / 0.12, 2.0))
  t.wet = 1.0 if t.water else clamp(0.2 + opts.get("wet", 0.0) + rainfall[i] * 2.2 + moist[i] * 0.35 + band + rain_noise.get_noise_3dv(t.p) * 0.245 + 0.082 * spur.get_noise_3dv(t.p), 0.0, 1.0)
  if terra_map and not t.water and KOPPEN.has(t.get("kg", 0)):
   t.wet = clamp(KOPPEN[t.kg][0] + (t.green - 0.5) * 0.18, 0.0, 1.0)
 if Pace.on: await Pace.rest(0.13)
	# Drainage: priority-flood from the sea fills basins and gives every land cell a route down.
 var filled = PackedFloat32Array()
 filled.resize(n)
 var down = PackedInt32Array()
 down.resize(n)
 down.fill(-1)
 var done = []
 done.resize(n)
 done.fill(false)
 var heap = []
 var order = []
 for i in n:
  if tiles[i].water:
   filled[i] = e[i]
   done[i] = true
   if tiles[i].adj.any(func(a): return not tiles[a].water): heap_push(heap, e[i], i)
 while heap.size():
  var c = int(heap_pop(heap).y)
  for a in tiles[c].adj:
   if done[a]: continue
   done[a] = true
   filled[a] = max(e[a], filled[c] + 0.001)
   down[a] = c
   order.append(a)
   heap_push(heap, filled[a], a)
	# Deep pits become lakes.
 for i in order:
  var t = tiles[i]
  if not terra_map and filled[i] - e[i] > 0.075 and t.adj.all(func(a): return not tiles[a].water or tiles[a].kind == "Lake"):
   t.water = true
   t.kind = "Lake"
   t.level = filled[i]
 var flow = PackedFloat32Array()
 flow.resize(n)
 for i in n: flow[i] = 0.0 if tiles[i].water else 0.25 + tiles[i].wet
 for k in range(order.size() - 1, -1, -1):
  var i = order[k]
  if tiles[i].water and tiles[i].kind != "Lake": continue
  if down[i] >= 0: flow[down[i]] += flow[i]
 var land_flow = []
 for i in n: if not tiles[i].water: land_flow.append(flow[i])
 land_flow.sort()
 var river_min = max(1.75, land_flow[int(land_flow.size() * 0.74)] if land_flow.size() else 1.75)
 for i in n:
  var t = tiles[i]
  t.flow = flow[i]
  if not t.water and flow[i] >= river_min and down[i] >= 0 and not terra_map:
   t.river = down[i]
   e[i] -= min(0.05, 0.012 * log(flow[i]))

 if terra_map:
  Earth.rivers(self, e)
	# Landforms and biomes.
 var land_e = []
 var relief_rank = e.duplicate()
 for i in n:
  if tiles[i].water: continue
  if not terra_map:
   var local = 0.0
   for a in tiles[i].adj: local += e[a]
   local /= tiles[i].adj.size()
   relief_rank[i] = minf(0.255, e[i] * 0.54) + 0.34 * (e[i] - local) + 0.36 * belts[i] + 0.038 * int(boundary[i] < 2)
 if not terra_map: relief_rank = gather(relief_rank)
 for i in n: if not tiles[i].water: land_e.append(relief_rank[i])
 land_e.sort()
 var peak = land_e[int(land_e.size() * 0.9)] if land_e.size() else 0.3
 var hill = land_e[int(land_e.size() * 0.7)] if land_e.size() else 0.17
 if terra_map:
  peak = 0.25
  hill = 0.1
 if not terra_map: link_ranges(relief_rank, peak)
 var spots = []
 var claimed = heritage.get("cells", {})
 for i in n:
  var t = tiles[i]
  t.e = e[i]
  t.volcanic = volcanic[i]
  t.fault = boundary[i]
  var coast = t.adj.any(func(a): return tiles[a].water and tiles[a].kind != "Lake")
  var h = t.heat
  var r = rand.randf()
  var relief = 0.0
  for a in t.adj: relief = max(relief, abs(e[a] - e[i]))
  if t.water:
   var near_land = t.adj.any(func(a): return not tiles[a].water)
   if t.kind == "Lake":
    t.bio = "Lake"
    t.level = t.level * 0.5 + 0.025
    t.base = t.level - 0.05
   else:
    t.kind = "Shallow ocean" if near_land or e[i] > -0.09 else "Deep ocean"
    t.bio = t.kind
    t.base = e[i] * 0.62 - (0.05 if t.kind == "Shallow ocean" else 0.1)
    if t.kind == "Shallow ocean": t.base = clampf(t.base, -0.095, -0.043)
    else: t.base = minf(t.base, -0.25)
   t.rug = 0.012
   if h < SEA_ICE_T: t.bio = "Sea ice"
   elif t.kind == "Deep ocean" and e[i] < -0.44: t.bio = "Abyss"
   elif t.kind == "Shallow ocean" and r < 0.45: t.bio = "Coral reef" if h > 0.79 else ("Kelp forest" if h < 0.52 else "Seagrass")
   # Life and oil keep to the shelf. The deep holds nothing a boat could work.
   t.res = "Fish" if t.kind == "Shallow ocean" and r > 0.44 else ""
   if t.kind == "Shallow ocean" and t.res == "" and rand.randf() < 0.05 * rich / 0.3: t.res = "Oil" if rand.randf() < 0.6 else ""
   if t.res == "Fish":
    var luck = absi(hash([i, world_seed, "sea life"])) % 12
    if h < 0.5 and luck < 3: t.res = "Whales"
    elif h > 0.68 and luck < 5: t.res = ["Pearls", "Lobsters", "Sea turtles", "Dyes", "Crabs"][luck]
    elif luck == 5: t.res = "Crabs"
    elif h > 0.56 and luck == 6: t.res = "Dyes"
    elif h < 0.62 and luck == 7: t.res = "Lobsters"
   t.height = t.level if t.kind == "Lake" else 0.0
   continue
  t.kind = "Plains"
  if relief_rank[i] >= peak: t.kind = "Volcano" if volcanic[i] and r > 0.6 else "Mountains"
  elif relief_rank[i] >= hill: t.kind = "Volcano" if volcanic[i] and r > 0.9 else "Hills"
  if t.kind in ["Volcano", "Mountains"]:
   if t.river >= 0 and (t.flow >= river_min * 1.35 or terra_map): t.kind = "Hills"
   else: t.river = -1
  t.form = ""
  if coast: t.form = "Coast"
  if t.kind == "Hills" and relief < 0.07: t.form = "Plateau"
  if t.river >= 0:
   var around = 0.0
   for a in t.adj: around += e[a]
   around /= t.adj.size()
   if tiles[t.river].water and tiles[t.river].kind != "Lake": t.form = "Delta"
   elif around - e[i] > 0.05: t.form = "Valley"
   elif t.kind == "Plains" and e[i] < hill * 0.6: t.form = "Valley"
  if plates[t.plate].continental == false and boundary[i] > 1: t.form = t.form if t.form else "Island"
  var w = t.wet



  if h < ICE_T: t.bio = "Ice"
  elif h < TUNDRA_T: t.bio = "Tundra"
  elif h < TAIGA_T: t.bio = "Taiga" if w > TAIGA_W else "Grassland"
  elif w < DESERT_W: t.bio = "Desert"
  elif h > TROPIC_T: t.bio = "Jungle" if w > JUNGLE_W else "Savannah"
  elif w < DRY_W: t.bio = "Savannah" if h > 0.7 else "Grassland"
  elif w < GRASS_W: t.bio = "Grassland"
  else: t.bio = "Forest" if w > FOREST_W else "Grassland"
  if terra_map and KOPPEN.has(t.get("kg", 0)):
   var kb = KOPPEN[t.kg][1]
   if kb == "Forest/Grassland": kb = "Forest" if t.green >= 0.5 else "Grassland"
   elif kb == "Savannah" and t.green >= 0.86: kb = "Jungle"
   elif kb == "Taiga" and t.green < 0.35: kb = "Tundra" if h < 0.3 else "Grassland"
   t.bio = kb
   if home_cells.has(i) and t.bio == "Tundra" and abs(t.p.y) < 0.5: t.bio = "Grassland"
   if t.bio == "Ice" and t.kind == "Mountains" and relief < 0.08:
    t.kind = "Hills"
    t.form = "Plateau"
  if t.kind == "Plains" and e[i] < 0.165 and h > 0.1:
   var lake = t.adj.any(func(a): return tiles[a].kind == "Lake")
   # Never where a river runs through, but gladly beside one, so that streams can end in it.
   var bank = t.adj.any(func(a): return tiles[a].river >= 0)
   var damp = t.river < 0 and (lake or bank or coast or w > 0.62)
   if damp and h < 0.46 and w > 0.36 and r < 0.26: t.bio = "Bog"
   elif damp and h > 0.47 and w > 0.62 and r < 0.12: t.bio = "Swamp"
   elif t.river < 0 and (lake or bank or coast) and w > 0.4 and r > 0.91: t.bio = "Marsh"
  var land_h = minf(0.03 + e[i] * 0.4 + maxf(0.0, e[i] - 0.18) * 0.6, 0.5)
  # Open country lies low and level, so hills and ranges stand clear of it.
  if t.kind == "Plains" and t.form != "Plateau": land_h = 0.03 + (land_h - 0.03) * 0.54
  # Hills keep their broken ground, but the ground itself rises a little less.
  if t.kind == "Hills" and t.form != "Plateau": land_h = 0.03 + (land_h - 0.03) * 0.55
  t.base = land_h
  t.rug = {"Mountains": 0.2, "Volcano": 0.08, "Hills": 0.08, "Plains": 0.011}[t.kind]
  if t.form == "Plateau": t.rug = 0.025
  t.res = ""
  # Deposits follow the ground: ore in the ranges, salt and spice in dry country, herds on grass.
  var options = ["Deer", "Cattle", "Wheat", "Corn", "Stone", "Sheep", "Barley"]
  match t.bio:
   "Ice", "Tundra": options = ["Furs", "Furs", "Aluminium", "Oil", "Reindeer"]
   "Taiga": options = ["Amber", "Wood", "Furs", "Furs", "Reindeer", "Coal", "Aluminium"]
   "Forest": options = ["Wood", "Wood", "Furs", "Deer", "Coal", "Silk" if h > 0.56 else "Amber", "Grapes" if h > 0.55 else "Potatoes"]
   "Jungle": options = ["Cocoa", "Bananas", "Bananas", "Rice", "Spices", "Silk", "Ivory", "Tea", "Sugar", "Coffee", "Diamonds", "Tea", "Aluminium", "Cotton"]
   "Desert": options = ["Aluminium", "Oil", "Copper", "Gold", "Salt", "Salt", "Oil", "Camels", "Camels", "Incense", "Dates" if t.river >= 0 or coast else "Opals"]
   "Savannah": options = ["Ivory", "Cattle", "Cotton", "Corn", "Coffee", "Sheep", "Diamonds", "Incense"]
   "Grassland": options = ["Bison", "Cattle", "Wheat", "Barley", "Horses", "Sheep", "Horses", "Potatoes" if h < 0.6 else "Grapes", "Stone"]
   "Swamp", "Marsh", "Bog": options = ["Rice", "Coal", "Rice", "Sugar" if h > 0.68 else "Rice"]
  if t.kind != "Plains":
   if boundary[i] <= 3: options = ["Copper", "Stone", "Iron", "Gold", "Silver", "Marble", "Copper", "Iron", "Emeralds", "Sapphires", "Jade", "Llamas", "Llamas"]
   else: options = ["Iron", "Stone", "Uranium", "Iron", "Coal", "Marble", "Sheep"]
   if volcanic[i]: options = ["Stone", "Gold", "Copper", "Diamonds", "Rubies", "Obsidian", "Obsidian"]
  elif boundary[i] > 5 and plates[t.plate].continental: options += ["Iron", "Uranium"]
  if t.river >= 0 and h > 0.44: options = ["Wheat", "Rice" if h > 0.62 else "Barley", "Cattle", "Dates" if t.bio == "Desert" else ("Sugar" if h > 0.75 else "Potatoes")]
  if rand.randf() < rich and t.kind not in ["Mountains", "Volcano"]: t.res = options[rand.randi() % options.size()]
  # Every hill yields stone and every forest wood, so neither is a deposit.
  if t.res in ["Wood", "Stone", "Clay"]: t.res = ""
  if t.kind == "Plains" and h > 0.4 and t.bio not in WETLANDS and t.adj.filter(func(a): return not tiles[a].water).size() >= 4 and not claimed.has(i): spots.append(i)
 for i in n:
  var t = tiles[i]
  if t.kind == "Shallow ocean" and t.heat > 0.68 and t.bio != "Sea ice":
   var sheltered = 0
   var estuary = false
   for a in t.adj:
    var bank = tiles[a]
    if bank.kind == "Plains" and bank.wet > 0.32: sheltered += 1
    if bank.river == i: estuary = true
   if (estuary or sheltered >= 2) and rand.randf() < (0.63 if estuary else 0.25):
    t.bio = "Mangroves"
    t.base = maxf(-0.048, t.base)
  if t.kind == "Lake": t.water = true
 # A map drawn by hand takes the place of everything the plates and winds have made.
 var drawn = opts.has("paint")
 if drawn: spots = Paint.lay(self, opts.paint)
 if Pace.on: await Pace.rest(0.18, "Forests climb to the tree line and herds move with the grass")
 var civs = opts.get("start_civs", [])
 var sites = {}
 var lands = opts.get("lands", [])
 var wild = wild_country(claimed) if lands.size() > opts.get("states", lands.size()) and not opts.has("homes") else {}
 if civs and not opts.has("homes"):
  for i in spots: sites[i] = start_features(i)
  # A small island has fewer inland tiles than the usual start asks for, so its shores count as well.
  if civs.any(func(k): return k in ISLANDERS):
   for i in n:
    var t = tiles[i]
    if sites.has(i) or t.kind != "Plains" or t.water or t.heat < 0.3 or t.bio in WETLANDS or claimed.has(i) or t.adj.filter(func(a): return not tiles[a].water).size() < 3: continue
    sites[i] = start_features(i)
    sites[i].shore = true
   mark_isles(sites)
 var seats = opts.get("seats", 4)
 # Closer packing on small, crowded worlds.
 var apart = clampf(sqrt(n / float(seats + 4)) * 0.45, 3.2, 7.0)
 # The starts that hold their ground. Those who wait for their time do not keep anyone off it.
 var firm = []
 for k in seats + opts.get("minors", 4):
  var best = -INF
  var id = -1
  if k in opts.get("waits", []) and home_tile(opts.homes[k]) >= 0:
   starts.append(home_tile(opts.homes[k]))
   continue
  if opts.has("homes") and k < opts.homes.size():
   # Neighbouring homelands collapse onto the same few cells of a small globe. A people that finds its own
   # ground taken goes to the next place it truly held, and only then to the nearest open country.
   var gap = 1.9 if opts.has("placed") else (2.5 if n < 2000 else 3.3) if k < seats else 2.4
   var crowded = func(j): return j < 0 or firm.any(func(x): return near(j, x) < gap)
   var tries = [opts.homes[k]] + (opts.seconds[k] if opts.has("seconds") and k < opts.seconds.size() else [])
   for h in tries:
    var j = home_tile(h)
    if not crowded.call(j):
     id = j
     break
   if id < 0:
    var first = from_latlon(opts.homes[k][0], opts.homes[k][1])
    var bd = -2.0
    for j in n:
     var t = tiles[j]
     if t.water or claimed.has(j) or t.kind in ["Mountains", "Volcano"] or t.bio in ["Ice", "Tundra"] or t.p.dot(first) <= bd or crowded.call(j): continue
     # Somewhere with room to grow, not a bare islet.
     if t.adj.filter(func(q): return not tiles[q].water).size() < (3 if k < seats else 2): continue
     bd = t.p.dot(first)
     id = j
   if id >= 0 and id not in firm:
    starts.append(id)
    firm.append(id)
    spots.erase(id)
    tiles[id].res=""
    provision(id)
    continue
   id = -1
  # Clans camp where no city would be founded: in marsh, on tundra, on small islands.
  var clan = k - seats if wild and k - seats >= opts.get("states", 0) and k - seats < lands.size() else -1
  if clan >= 0:
   for i in wild:
    var score = rand.randf() + suits(wild[i], lands[clan])
    if starts.any(func(x): return near(i, x) < apart * 0.64): score -= 30
    if score > best:
     best = score
     id = i
  var islander = k < seats and k < civs.size() and civs[k] in ISLANDERS and not sites.is_empty()
  for i in (spots + sites.keys().filter(func(j): return sites[j].has("shore") and sites[j].has("isle")) if islander else spots) if clan < 0 else []:
   var t = tiles[i]
   var score = rand.randf() + (1.28 if t.river >= 0 else 0) + (0.74 if t.bio in ["Grassland", "Savannah", "Forest"] else 0) + (0.97 if t.adj.any(func(a): return tiles[a].water) else 0)
   if k < seats and k < civs.size() and sites.has(i):
    score += start_score(sites[i], civs[k])
   # City states and clans have a taste in land too, but only among what the peoples have left.
   elif k >= seats and k - seats < lands.size() and sites.has(i): score += suits(sites[i], lands[k - seats])
   for x in starts:
    if near(i, x) < (apart if k < seats else apart * 0.64): score -= 30
   if score > best:
    best = score
    id = i
  if id < 0:
   for i in n:
    if not tiles[i].water and tiles[i].kind == "Plains" and i not in starts and not claimed.has(i):
     id = i
     break
  starts.append(id)
  spots.erase(id)
  tiles[id].res=""
  var m = 0
  for a in tiles[id].adj:
   if tiles[a].water or a in starts or tiles[a].kind in ["Volcano", "Mountains"]: continue
   if tiles[a].res in ["Gold", "Iron", "Copper"]: continue
   if m<(3 if tiles[id].river>=0 else 2) and not (drawn and tiles[a].res):tiles[a].res=[pasture(tiles[a].bio),"Wheat","Cattle"][m]
   m += 1
  provision(id)
 if opts.get("type", "earth") not in ["earth", "terra"]:
  alien(opts.type)
  settle_lakes()
 else:
  if opts.get("wonders", true): place_naturals(terra_map)
  if terra_map: Earth.settle(self, starts)
  settle_lakes()
  shape_rivers()
  assign_coasts()
  assign_oases()
 if not drawn: thin_resources(starts)
 if opts.get("type", "earth") == "earth" and not terra_map and not drawn: share_riches(starts)
 if not drawn:
  if opts.get("type", "earth") == "earth" and not terra_map: even_ores(starts)
  home_goods(starts, seats)
  clear_parched()
 # The map maker only needs the plan of the land, not its heights.
 if opts.get("sketch", false): return
 for i in n:
  var t = tiles[i]
  if t.kind in ["Mountains", "Volcano"]: t.res = ""
  if not t.water: t.height = max(0.01, sample(t.p, i)[0])
  if Pace.on and i % 24 == 0: await Pace.rest(0.22 + 0.1 * i / n)

## Fine goods belong to their own part of the world. The land is cut into regions, and each has a few luxuries that hardly
## any other has, so that nobody finds everything at home. How far a region lies from anybody does not matter. On a map of
## the Earth the great deposits already lie where they truly are.
const GROWN = {"Furs": ["Ice", "Tundra", "Taiga", "Forest"], "Amber": ["Taiga", "Forest"], "Silk": ["Forest", "Jungle", "Grassland"], "Grapes": ["Forest", "Grassland"], "Tea": ["Jungle", "Forest", "Grassland"],
 "Cotton": ["Savannah", "Jungle", "Grassland"], "Sugar": ["Jungle", "Swamp", "Savannah"], "Spices": ["Jungle", "Swamp"], "Coffee": ["Jungle", "Savannah"], "Cocoa": ["Jungle"], "Dates": ["Desert"], "Incense": ["Desert", "Savannah"],
 "Ivory": ["Savannah", "Jungle"], "Salt": ["Desert", "Grassland", "Tundra"], "Opals": ["Desert", "Savannah"], "Camels": ["Desert"], "Llamas": ["Tundra", "Grassland", "Savannah"]}
const DUG = ["Marble", "Gold", "Silver", "Emeralds", "Jade", "Sapphires", "Rubies", "Diamonds", "Obsidian"]
const FISHED = {"Pearls": [0.6, 1.0], "Sea turtles": [0.6, 1.0], "Dyes": [0.52, 1.0], "Lobsters": [0.3, 0.75], "Whales": [0.0, 0.55]}
## Set when the world is made, from the map setting for resources.
var plenty = 1.0
func share_riches(starts):
 var land = range(tiles.size()).filter(func(i): return not tiles[i].water and tiles[i].kind in ["Plains", "Hills"])
 if land.size() < 40: return
 # The middles of the regions lie as far from one another as they can, the same ones for the same world.
 var many = clampi(roundi(land.size() / 85.0), 3, 26)
 var gap = {}
 var mids = []
 var next = land[absi(hash([world_seed, "riches"])) % land.size()]
 for k in many:
  mids.append(next)
  var top = -1.0
  for i in land:
   var d = tiles[i].p.distance_squared_to(tiles[mids[k]].p)
   if d < gap.get(i, [INF])[0]: gap[i] = [d, k]
   if gap[i][0] > top:
    top = gap[i][0]
    next = i
 var fold = []
 for k in many: fold.append([])
 for i in land:
  fold[gap[i][1]].append(i)
 var used = {}
 var regions = []
 for k in many:
  var bios = {}
  var warm = 0.0
  for i in fold[k]:
   bios[tiles[i].bio] = bios.get(tiles[i].bio, 0) + 1
   warm += tiles[i].heat / fold[k].size()
  var pick = func(names, count, fit):
   var rank = []
   for g in names:
    var f = fit.call(g)
    if f > 0.0: rank.append([f - 1.6 * used.get(g, 0) + 0.3 * float(absi(hash([world_seed, k, g])) % 100) / 100.0, g])
   rank.sort()
   rank.reverse()
   var out = rank.slice(0, count).map(func(r): return r[1])
   for g in out: used[g] = used.get(g, 0) + 1
   return out
  var share = func(g):
   var n = 0
   for b in GROWN[g]: n += bios.get(b, 0)
   return 0.0 if n < 4 else minf(1.0, 4.0 * n / fold[k].size())
  regions.append({"grown": pick.call(GROWN.keys(), 2, share), "dug": pick.call(DUG, 2, func(_g): return 1.0), "fished": pick.call(FISHED.keys(), 1, func(g): return 1.0 if warm >= FISHED[g][0] - 0.08 and warm <= FISHED[g][1] + 0.05 else 0.0)})
 for i in land: tiles[i].lode = regions[gap[i][1]].dug
 for i in tiles.size():
  var t = tiles[i]
  if t.res == "" or t.get("natural_id", 0) > 0: continue
  var luck = absi(hash([world_seed, i, "kind"]))
  if FISHED.has(t.res) and t.water:
   var by = 0
   for k in many: if t.p.distance_squared_to(tiles[mids[k]].p) < t.p.distance_squared_to(tiles[mids[by]].p): by = k
   var sea = regions[by].fished.filter(func(g): return t.heat >= FISHED[g][0] - 0.12 and t.heat <= FISHED[g][1] + 0.1)
   t.res = sea[luck % sea.size()] if sea else "Crabs"
  elif gap.has(i) and t.res in DUG:
   var dug = regions[gap[i][1]].dug
   t.res = dug[luck % dug.size()]
  elif gap.has(i) and GROWN.has(t.res):
   var own = regions[gap[i][1]].grown.filter(func(g): return t.bio in GROWN[g])
   # Where nothing of the region would grow, there is no fine crop at all.
   t.res = own[luck % own.size()] if own else ""
 # Whatever a region is known for is really there: two places at least, on ground that carries nothing else. A scarce world
 # promises one, and an abundant one three.
 var least = maxi(1, roundi(2.0 * plenty))
 for k in many:
  for g in regions[k].grown + regions[k].dug:
   var have = fold[k].filter(func(i): return tiles[i].res == g).size()
   if have >= least: continue
   var free = fold[k].filter(func(i): return tiles[i].res == "" and i not in starts and not tiles[i].get("navigable", false) and tiles[i].get("natural_id", 0) <= 0 and not tiles[i].has("oasis") and (tiles[i].kind == "Hills" if g in DUG else tiles[i].bio in GROWN[g] and tiles[i].kind == "Plains"))
   free.sort_custom(func(a, b): return hash([world_seed, a, g]) < hash([world_seed, b, g]))
   for i in free.slice(0, least - have): tiles[i].res = g

## What every people needs sooner or later lies everywhere in the same measure. No two deposits of an ore crowd together, and
## no country lies farther from one than the second number: [tiles kept between two of a kind, tiles to the nearest].
const ORES = {"Copper": [4, 6], "Iron": [4, 7], "Coal": [5, 8], "Aluminium": [6, 10], "Oil": [5, 10], "Uranium": [8, 14]}
func bare_ground(i, taken): return not tiles[i].water and tiles[i].res == "" and tiles[i].kind in ["Plains", "Hills"] and not taken.has(i) and tiles[i].get("natural_id", 0) <= 0 and not tiles[i].get("navigable", false) and not tiles[i].has("oasis")
func even_ores(starts):
 var taken = {}
 for i in starts: taken[i] = true
 var scale = 1.0 / sqrt(maxf(0.25, plenty))
 var land = range(tiles.size()).filter(func(i): return not tiles[i].water)
 for k in ORES:
  var apart_ = roundi(ORES[k][0] * scale)
  var most = roundi(ORES[k][1] * scale)
  var order = land.duplicate()
  var luck = {}
  for i in land: luck[i] = hash([world_seed, i, k])
  order.sort_custom(func(a, b): return luck[a] < luck[b])
  # Steps from every tile to the nearest deposit, kept up to date as they come and go.
  var gone = {}
  var claim = func(i, reach):
   var ring = [i]
   gone[i] = 0
   for n in range(1, reach + 1):
    var next = []
    for j in ring: for a in tiles[j].adj:
     if gone.get(a, 99) <= n: continue
     gone[a] = n
     next.append(a)
    ring = next
  # Those near a home come first, so that a neighbour never costs anybody theirs.
  var have = order.filter(func(i): return tiles[i].res == k)
  have = have.filter(func(i): return starts.any(func(s): return near(i, s) < 2.6)) + have.filter(func(i): return not starts.any(func(s): return near(i, s) < 2.6))
  for i in have:
   if gone.get(i, 99) < apart_: tiles[i].res = ""
   else: claim.call(i, most)
  for i in order:
   if gone.get(i, 99) <= most: continue
   # The best ground close by takes it: hills for metal, and for oil the flat and dry.
   var best = -1
   var top = -1.0
   for j in patch(i, 2):
    if not bare_ground(j, taken): continue
    var fit = float(tiles[j].kind == ("Plains" if k == "Oil" else "Hills")) * 2.0 + float(k == "Oil" and tiles[j].bio in ["Desert", "Tundra", "Savannah"]) + float(absi(hash([world_seed, j, k, "bed"])) % 100) / 100.0
    if gone.get(j, 99) < apart_: fit -= 5.0
    if fit > top:
     top = fit
     best = j
   if best < 0: continue
   tiles[best].res = k
   claim.call(best, most)

## Every people starts with a fine good within two tiles of home, copper within four and iron within five. A city state has a single
## city to live from, so it gets two fine goods and something to eat or to forge as near.
const NEEDS = {"Copper": 4, "Iron": 5}
func home_goods(starts, seats):
 var taken = {}
 for i in starts: taken[i] = true
 var fine = {}
 for k in GROWN: fine[k] = true
 for k in DUG + ["Pearls", "Sea turtles", "Dyes", "Lobsters", "Whales"]: fine[k] = true
 for n in starts.size():
  var home = starts[n]
  if home < 0: continue
  var close = patch(home, 2).slice(1)
  var want = 1 if n < seats else 2
  var have = close.filter(func(i): return fine.has(tiles[i].res)).map(func(i): return tiles[i].res)
  var free = close.filter(func(i): return bare_ground(i, taken) and not tiles[i].has("urban"))
  free.sort_custom(func(a, b): return hash([world_seed, a, "home"]) < hash([world_seed, b, "home"]))
  # On crowded ground a common crop or a herd gives way.
  free += close.filter(func(i): return tiles[i].res in ["Deer", "Potatoes", "Barley", "Corn", "Rice", "Boar", "Gazelle", "Reindeer", "Bison"] and not tiles[i].water and not taken.has(i) and tiles[i].get("natural_id", 0) <= 0)
  # On a shore or among great rivers there may be no such ground, and then one tile farther has to do.
  if have.is_empty(): free += patch(home, 3).slice(close.size() + 1).filter(func(i): return bare_ground(i, taken))
  # What the country round about is known for comes first, so that luxuries still belong to a part of the world.
  var known = {}
  for i in patch(home, 7): if fine.has(tiles[i].res) and not tiles[i].water: known[tiles[i].res] = true
  for i in free:
   if have.size() >= want: break
   var t = tiles[i]
   var fits = GROWN.keys().filter(func(k): return t.bio in GROWN[k])
   if t.kind == "Hills": fits += t.get("lode", [DUG[absi(hash([world_seed, i, "lode"])) % DUG.size()]])
   fits = fits.filter(func(k): return k not in have)
   if fits.is_empty(): continue
   var local = fits.filter(func(k): return known.has(k))
   if local: fits = local
   t.res = fits[absi(hash([world_seed, i, "fine"])) % fits.size()]
   have.append(t.res)
  if n >= seats:
   if not close.any(func(i): return tiles[i].res != "" and not fine.has(tiles[i].res)):
    var spare = close.filter(func(i): return bare_ground(i, taken))
    if spare: tiles[spare[absi(hash([world_seed, home, "bread"])) % spare.size()]].res = pasture(tiles[home].bio) if tiles[home].bio != "Desert" else "Copper"
   continue
  for k in NEEDS:
   var round_ = patch(home, NEEDS[k])
   if round_.any(func(i): return tiles[i].res == k): continue
   var beds = round_.filter(func(i): return bare_ground(i, taken))
   if beds.is_empty(): continue
   var hills = beds.filter(func(i): return tiles[i].kind == "Hills")
   if hills: beds = hills
   tiles[beds[absi(hash([world_seed, home, k])) % beds.size()]].res = k

## Most deposits are taken away, so each one matters more. What lies round a starting place is kept, and the rest are
## thinned evenly over the world, on land and at sea.
const KEPT = 0.22
func thin_resources(starts):
 # A navigable river is water to stand on. Nothing that grows on land or lies under it can be worked there.
 for t in tiles: if t.get("navigable", false) and not t.water: t.res = ""
 var near = {}
 for id in starts: for j in rings(id, 2): near[j] = true
 var all = []
 var kept = 0
 for i in tiles.size():
  if tiles[i].res == "" or tiles[i].water: continue
  if near.has(i): kept += 1
  else: all.append(i)
 var drop = mini(all.size(), int((all.size() + kept) * (1.0 - KEPT * plenty)))
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([world_seed, "fewer deposits"])
 for k in range(all.size() - 1, 0, -1):
  var j = rng.randi() % (k + 1)
  var x = all[k]
  all[k] = all[j]
  all[j] = x
 for k in drop: tiles[all[k]].res = ""
 for i in tiles.size():
  var t = tiles[i]
  if not t.water or t.res == "": continue
  if float(absi(hash([world_seed, i, "sea share"])) % 1000) / 1000.0 > 0.62 * plenty: t.res = ""
 # Every people finds horses within a few days of home, wherever there is grass for them.
 for id in starts:
  var round_ = patch(id, 4)
  if round_.any(func(j): return tiles[j].res == "Horses"): continue
  for j in round_:
   var t = tiles[j]
   if j in starts or t.res or t.water or t.kind != "Plains" or t.bio not in ["Grassland", "Savannah"] or t.get("natural_id", 0) or t.get("navigable", false): continue
   t.res = "Horses"
   break
 # Aluminium is rare, but no people has to cross the world for it: one deposit lies within a week of each home.
 for id in starts:
  var round_ = patch(id, 7)
  if round_.any(func(j): return tiles[j].res == "Aluminium"): continue
  for wild in [true, false]:
   var fit = round_.filter(func(j): return j not in starts and tiles[j].res == "" and not tiles[j].water and tiles[j].kind in ["Plains", "Hills"] and not tiles[j].get("natural_id", 0) and not tiles[j].get("navigable", false) and (not wild or tiles[j].kind == "Hills" or tiles[j].bio in ["Desert", "Tundra", "Taiga", "Jungle", "Savannah"]) and near(j, id) > 2.5)
   if fit:
    tiles[fit[absi(hash([world_seed, id, "aluminium"])) % fit.size()]].res = "Aluminium"
    break
 # Bananas grow wherever there is jungle: about one grove for every forty tiles of it.
 var wet = range(tiles.size()).filter(func(i): return tiles[i].bio == "Jungle" and tiles[i].kind in ["Plains", "Hills"] and tiles[i].res == "" and not tiles[i].water and i not in starts and not tiles[i].get("natural_id", 0) and not tiles[i].get("navigable", false))
 wet.sort_custom(func(a, b): return hash([world_seed, a, "groves"]) < hash([world_seed, b, "groves"]))
 for i in wet.slice(0, ceili(plenty * wet.size() / 40.0)): tiles[i].res = "Bananas"
 # Fish run in the great rivers. About every other stretch is worth a net.
 for i in tiles.size():
  var t = tiles[i]
  if t.get("navigable", false) and not t.water and t.kind == "Plains" and not t.get("natural_id", 0) and absi(hash([world_seed, i, "river fish"])) % 2 == 0: t.res = "Fish"

## Every lake fills its hollow almost to the brim: the water stands a little below the lowest ground
## on its shore, and no bank is left to drop into it like a pit.
const LAKE_DROP = 0.014
## The bed must stay above the sea, or it would be painted as sea floor.
const LAKE_LOWEST = 0.05
func settle_lakes():
 var done = {}
 # The gorge below a great falls keeps its depth, however near the lake lies.
 var gorge = {}
 for i in naturals:
  if tiles[i].get("natural_id", -1) not in FALLS or tiles[i].wonder_center != i: continue
  var j = tiles[i].river
  for k in 3:
   if j < 0 or tiles[j].water: break
   gorge[j] = true
   j = tiles[j].river
 for i in tiles.size():
  if tiles[i].kind == "Lake" and not done.has(i): settle_lake(i, done, gorge)

## One lake, every tile of it. Returns the shore tiles whose ground it may have raised.
func settle_lake(i, done = {}, gorge = {}):
 var lake = [i]
 done[i] = true
 var low = INF
 var k = 0
 while k < lake.size():
  for a in tiles[lake[k]].adj:
   if tiles[a].kind == "Lake":
    if not done.has(a):
     done[a] = true
     lake.append(a)
   elif not tiles[a].water and not gorge.has(a): low = minf(low, tiles[a].base)
  k += 1
 var level = maxf(LAKE_LOWEST, (low if low < INF else 0.04) - LAKE_DROP)
 for j in lake:
  tiles[j].level = level
  tiles[j].height = level
  tiles[j].base = level - 0.03
 # The shore stands clear of the water, and the ring behind it is not low enough to drag it under.
 var shore = {}
 for j in lake:
  for a in tiles[j].adj:
   if tiles[a].water or gorge.has(a): continue
   tiles[a].base = maxf(tiles[a].base, level + LAKE_DROP)
   shore[a] = true
   for b in tiles[a].adj: if not tiles[b].water and not gorge.has(b):
    tiles[b].base = maxf(tiles[b].base, level + 0.5 * LAKE_DROP)
    shore[b] = true
 return lake + shore.keys()

func beside_lake(t):
 var out = 0.0
 # The gorge below a falls runs past the lake above it, and answers only to the water it runs into.
 var below = t.get("natural_id", -1) in FALLS and not t.get("falls", false)
 for a in t.adj: if tiles[a].kind == "Lake" and (not below or a == t.river): out = maxf(out, tiles[a].level)
 return out

## The bed of every river, falling all the way to its mouth and never far below its own banks.
const FALL_DROP = 0.05
const RAPID_DROP = 0.018
func settle_beds():
 var fed = {}
 var mouths = []
 for i in tiles.size():
  var t = tiles[i]
  t.erase("bed")
  if t.river < 0: continue
  if not fed.has(t.river): fed[t.river] = []
  fed[t.river].append(i)
  if tiles[t.river].water or tiles[t.river].river < 0: mouths.append(i)
 var order = mouths
 var k = 0
 var met = {}
 while k < order.size():
  var i = order[k]
  k += 1
  if met.has(i): continue
  met[i] = true
  var t = tiles[i]
  var q = tiles[t.river]
  t.bed = maxf(channel_floor(t), minf(channel_floor(q), t.base - 0.006))
  order.append_array(fed.get(i, []))
 for n in range(order.size() - 1, -1, -1):
  var t = tiles[order[n]]
  var q = tiles[t.river]
  if q.has("bed"): q.bed = minf(q.bed, t.bed)
 # Nothing beside a lake is cut below its water, or the lake would run out over the banks.
 for i in order: tiles[i].bed = maxf(tiles[i].bed, beside_lake(tiles[i]))
 # Where a river comes down far between one tile and the next it goes over an edge. A lesser drop is a run of rapids.
 for i in order:
  var t = tiles[i]
  t.erase("rapids")
  if t.get("natural_id", -1) in FALLS: continue
  var drop = t.bed - channel_floor(tiles[t.river])
  var open = not t.get("navigable", false) and not t.get("canyon", false) and not t.has("amazon") and not (tiles[t.river].water and tiles[t.river].kind != "Lake")
  t.falls = open and t.kind == "Hills" and drop >= FALL_DROP
  if open and not t.falls and drop >= RAPID_DROP: t.rapids = true
 shoal_rivers()

## Lesser rivers are drawn shallower than their beds were settled: `shoal` is how much of the cut is left as ground. They
## still fall all the way to their mouths, and what the rules ask of a bed (falls, rapids, dams) goes by the settled one.
func shoal_rivers():
 var waiting = {}
 for t in tiles:
  t.erase("shoal")
  if t.river >= 0: waiting[t.river] = waiting.get(t.river, 0) + 1
 var limit = {}
 var order = range(tiles.size()).filter(func(i): return tiles[i].river >= 0 and not waiting.has(i))
 var k = 0
 while k < order.size():
  var i = order[k]
  k += 1
  var t = tiles[i]
  var bed = channel_floor(t)
  if not t.water and not t.get("navigable", false) and not t.get("falls", false) and not t.has("amazon") and t.get("natural_id", -1) <= 0:
   var spare = minf(minf(0.5 * (t.base - bed), 0.02), limit.get(i, INF) - bed)
   if spare > 0.0: t.shoal = spare
  limit[t.river] = minf(limit.get(t.river, INF), bed + t.get("shoal", 0.0))
  waiting[t.river] -= 1
  if waiting[t.river] == 0 and tiles[t.river].river >= 0: order.append(t.river)
 clear_courses()

## No river touches a wonder but the one it is made of, which enters it at the head. Any other stream that
## would run into one turns aside to the nearest water it can reach, or dries up.
func free_wonders():
 for t in tiles: if t.get("natural_id", 0) > 0 and t.natural_id not in RIVERINE: t.river = -1
 # The Okavango never finds the sea. If its world has no river to end here, one is led down from the higher ground.
 for i in naturals:
  if tiles[i].get("natural_id", -1) != 51: continue
  var head = i
  for n in 3:
   var up = feeder(head)
   if up < 0 or tiles[up].has("natural_id"):
    up = -1
    for a in tiles[head].adj:
     var o = tiles[a]
     if o.water or o.has("natural_id") or o.kind in ["Mountains", "Volcano"] or o.river >= 0 and n > 0: continue
     if up < 0 or o.p.distance_to(tiles[i].p) + o.base > tiles[up].p.distance_to(tiles[i].p) + tiles[up].base: up = a
    if up < 0: break
    tiles[up].river = head
    tiles[up].flow = maxf(tiles[up].get("flow", 1.0), 3.0 - 0.6 * n)
   head = up
 var fed = {}
 for i in tiles.size():
  var q = tiles[i].river
  if q < 0 or tiles[q].get("natural_id", 0) <= 0: continue
  if not fed.has(q): fed[q] = []
  fed[q].append(i)
 for id in fed:
  var t = tiles[id]
  var stem = -1
  # The lake above a falls is all the river it needs.
  var own = (t.natural_id in RIVERINE or t.natural_id == 51) and t.wonder_center == id and not t.has("inlet")
  for j in fed[id]:
   if tiles[j].get("wonder_center", -1) == t.wonder_center and tiles[j].get("natural_id", 0) == t.natural_id: continue
   if own and (stem < 0 or tiles[j].flow > tiles[stem].flow): stem = j
  for j in fed[id]:
   if j == stem or tiles[j].get("natural_id", 0) == t.natural_id: continue
   tiles[j].river = turn_aside(j)

## A wonder that a river runs through always has that river above it as well as below. Where the world gave it none,
## or only a stub, one is led in from the country above, a few tiles long.
func feed_wonders():
 for id in naturals:
  var t = tiles[id]
  if t.get("natural_id", -1) not in RIVERINE or t.river < 0 or t.has("inlet"): continue
  var down = {id: true}
  var k = t.river
  while k >= 0 and not down.has(k):
   down[k] = true
   k = -1 if tiles[k].water else tiles[k].river
  var fed = river_feeds()
  var head = id
  var course = [id]
  while course.size() < 5:
   var up = -1
   if fed.has(head):
    for j in tiles.size(): if tiles[j].river == head and not down.has(j) and (up < 0 or tiles[j].flow > tiles[up].flow): up = j
   if up < 0:
    up = spring_above(head, course, down)
    if up < 0: break
    tiles[up].river = head
    tiles[up].flow = maxf(tiles[up].get("flow", 1.0), maxf(1.0, minf(tiles[head].flow, 6.0) - 0.8))
   if tiles[up].kind in ["Mountains", "Volcano"]: break
   tiles[up].base = maxf(tiles[up].base, tiles[head].base + 0.002) if head == id and t.natural_id != 7 else tiles[up].base
   course.append(up)
   head = up

## The tile a river could come from to reach `head`: dry land on its far side, and higher ground if there is any.
func spring_above(head, course, down):
 var t = tiles[head]
 var ahead = (tiles[t.river].p - t.p).normalized()
 var best = -1
 var score = -INF
 for pass_ in 2:
  if best >= 0: break
  for a in t.adj:
   var o = tiles[a]
   if o.water or a in course or down.has(a) or o.get("natural_id", 0) > 0 or o.kind == "Volcano": continue
   # A mountain is worn down to a hill only when there is no other way in.
   if o.kind == "Mountains" and (pass_ == 0 or course.size() > 1): continue
   if a in starts and pass_ == 0 or o.river >= 0 and pass_ == 0 and course.size() > 1: continue
   if o.river >= 0 and leads_to_wonder(a): continue
   var s = 2.5 * -ahead.dot((o.p - t.p).normalized()) + 3.0 * o.base + 0.8 * float(o.river >= 0)
   # Clear of the river farther down, so that the two do not run side by side.
   s -= 1.2 * o.adj.filter(func(b): return b != head and (b in course or down.has(b) or tiles[b].water or tiles[b].river >= 0)).size()
   if s > score:
    score = s
    best = a
 if best >= 0 and tiles[best].kind == "Mountains":
  tiles[best].kind = "Hills"
  tiles[best].rug = minf(tiles[best].rug, 0.08)
 return best

func leads_to_wonder(i):
 var k = tiles[i].river
 var steps = 0
 while k >= 0 and steps < 400:
  if tiles[k].get("natural_id", 0) > 0: return true
  k = -1 if tiles[k].water else tiles[k].river
  steps += 1
 return false

func turn_aside(j):
 var best = -1
 for a in tiles[j].adj:
  var o = tiles[a]
  if o.get("natural_id", 0) > 0 or o.kind in ["Mountains", "Volcano"] or not o.water and (o.river < 0 or o.base > tiles[j].base + 0.03): continue
  if best >= 0 and o.base >= tiles[best].base: continue
  # Never back into itself.
  var k = a
  var steps = 0
  while k >= 0 and k != j and steps < 400:
   k = -1 if tiles[k].water else tiles[k].river
   steps += 1
  if k < 0: best = a
 return best

## A marsh gathers water that goes no further: a tile with a river running on through it is firm ground.
func firm(t):
 if t.river >= 0 and not t.water and t.bio in ["Marsh", "Bog", "Swamp"]: t.bio = "Jungle" if t.heat > 0.72 and t.wet > 0.6 else ("Taiga" if t.heat < 0.3 else ("Forest" if t.wet > 0.66 else "Grassland"))

## Many a lesser stream never reaches the sea: it spreads out over low ground beside its course and makes a marsh there.
func lose_streams():
 var fed = river_feeds()
 for i in tiles.size():
  var t = tiles[i]
  if t.river < 0 or t.water or t.flow >= 5.0 or t.has("natural_id") or t.kind != "Plains" or not fed.has(i): continue
  var q = tiles[t.river]
  if q.bio in WETLANDS or q.has("natural_id") or absi(hash([i, world_seed, 57])) % 5 > 1: continue
  for a in t.adj:
   var o = tiles[a]
   if o.water or o.river >= 0 or o.kind != "Plains" or o.res != "" or a in starts or o.has("natural_id") or o.bio in ["Desert", "Ice"] or fed.has(a) or o.base > t.base + 0.03: continue
   if o.adj.any(func(b): return tiles[b].water): continue
   o.bio = "Bog" if o.heat < 0.46 else ("Swamp" if o.heat > 0.66 else "Marsh")
   t.river = a
   break

## Navigation follows an unbroken reach to a lake or sea, independent
## of vegetation, salinity and river size.
func shape_rivers():
 # The rivers of the Earth and of a map drawn by hand run where they were put.
 var as_drawn = Earth.on(self) or opts.has("paint")
 _arch.clear()
 clear_courses()
 var incoming = {}
 var mouths = []
 var marshes = []
 if not as_drawn: lose_streams()
 for i in tiles.size():
  var t = tiles[i]
  t.outlet = ""
  t.erase("mouths")
  if t.bio in ["Marsh", "Bog", "Swamp"] and t.kind == "Plains" and not t.has("natural_id"):
			# Closed, saturated basins absorb small tributaries.
   if not as_drawn and t.river >= 0 and t.flow < 7.0 and not tiles[t.river].water and t.adj.any(func(j): return tiles[j].river == i): t.river = -1
   if not t.has("natural_id"): firm(t)
   if t.river < 0:
    marshes.append(i)
				# Divert a small upland brook into a nearby low-lying reed bed.
    if not as_drawn and not t.adj.any(func(j): return tiles[j].river == i):
     for j in t.adj:
      var stream = tiles[j]
      if stream.river < 0 or stream.flow >= 5.6 or stream.base < 0.036 or stream.has("natural_id"): continue
      if tiles[stream.river].water or stream.kind not in ["Hills", "Plains"]: continue
      if tiles[stream.river].bio in WETLANDS: continue
      stream.river = i
      break
  if not t.water and t.adj.all(func(j): return tiles[j].water):
   t.islet = true
   t.base = maxf(0.079, t.base)


 free_wonders()
 for t in tiles:
  if t.kind in ["Mountains", "Volcano"] or (t.river >= 0 and tiles[t.river].kind in ["Mountains", "Volcano"]): t.river = -1
 feed_wonders()
 var pruning = true
 while pruning:
  pruning = false
  var fed = river_feeds()
  for i in tiles.size():
   var t = tiles[i]
   if t.river < 0 or t.has("natural_id"): continue
   var q = tiles[t.river]
   var dead = not q.water and q.river < 0 and q.bio not in ["Bog", "Swamp", "Marsh"]


   var lone = not fed.has(i) and branch_length(i, fed, false) < 2
   if lone and not dead and i in starts and lengthen_branch(i):
    pruning = true
    continue
   if dead or lone:
    t.river = -1
    pruning = true
 for i in tiles.size():
  var t = tiles[i]
  t.navigable = false
  t.canyon = false
  t.falls = false
  if t.kind in ["Mountains", "Volcano"] or (t.river >= 0 and tiles[t.river].kind in ["Mountains", "Volcano"]): t.river = -1
  if t.river < 0:
   if t.form in ["Delta", "Valley"]: t.form = ""
   continue
  if not t.has("natural_id"): firm(t)
  var q = tiles[t.river]
  if not incoming.has(t.river): incoming[t.river] = []
  incoming[t.river].append(i)
  if t.kind == "Hills":
   if t.form == "Delta": t.form = "Valley"

   t.canyon = (t.kind == "Hills" and (t.bio in ["Desert"] or t.flow >= 6.0)) or t.get("natural_id", -1) == 7
   var smoke = t.get("natural_id", -1) in FALLS and t.wonder_center == i
   if smoke or t.get("natural_id", -1) in FALLS + [30]: t.canyon = false
   t.falls = smoke or (not t.canyon and t.get("natural_id", -1) not in FALLS and t.bio in ["Taiga", "Forest", "Jungle", "Swamp"])
   if t.falls: t.base = maxf(t.base, maxf(0.0, q.base) + (FALL_RISE[t.natural_id] if smoke else 0.1))
   if t.canyon: t.base = maxf(0.158 if t.get("natural_id", -1) == 7 else 0.09, t.base)
  if q.water:
   if q.kind == "Lake": t.outlet = "Lake"
   elif q.bio == "Estuary" or (q.kind == "Shallow ocean" and q.bio != "Sea ice" and q.get("natural_id", -1) <= 0 and absi(hash([t.river, world_seed, 91])) % 3 == 0):
    q.bio = "Estuary"
    q.base = -0.059
    t.outlet = "Estuary"
   else: t.outlet = "Delta"
   if t.kind == "Plains":
    t.form = t.outlet
    if t.flow >= 6.0 and t.heat > 0.11: mouths.append(i)
  elif q.river < 0 and q.bio in ["Bog", "Swamp", "Marsh"]:
   t.outlet = "Wetland"
   # Where the stream opens into the pools of the marsh.
   q.get_or_add("mouths", []).append(i)
 # Lesser falls hold up the country behind them too, or the stream would have cut the edge away. One to a river.
 for i in tiles.size():
  if not tiles[i].falls or tiles[i].get("natural_id", -1) in FALLS or tiles[i].river < 0: continue
  var above = incoming.get(i, []).duplicate()
  var met = {i: true}
  while above:
   var j = above.pop_back()
   if met.has(j): continue
   met[j] = true
   if tiles[j].get("natural_id", 0) > 0 or tiles[j].base >= tiles[tiles[j].river].base + 0.003: continue
   tiles[j].falls = false
   tiles[j].base = tiles[tiles[j].river].base + 0.003
   above.append_array(incoming.get(j, []))
 # Everything upstream of the great falls lies on the plateau they fall from.
 for i in naturals:
  if tiles[i].get("natural_id", -1) not in FALLS or tiles[i].river < 0: continue
  tiles[i].base = maxf(tiles[i].base, maxf(0.0, tiles[tiles[i].river].base) + FALL_RISE[tiles[i].natural_id])
  if tiles[i].has("inlet"): raise_shore(tiles[i].inlet, i)
  var above = incoming.get(i, []).duplicate()
  var met = {i: true}
  while above:
   var j = above.pop_back()
   if met.has(j): continue
   met[j] = true
   # A second falls farther up the same river stands higher still, and keeps its full drop.
   var step = FALL_RISE[tiles[j].natural_id] if tiles[j].falls and tiles[j].get("natural_id", -1) in FALLS else 0.004
   tiles[j].base = maxf(tiles[j].base, tiles[tiles[j].river].base + step)
   above.append_array(incoming.get(j, []))
 mouths.sort_custom(func(a, b): return tiles[a].flow > tiles[b].flow)
 var selected = []
 for i in mouths:
  if selected.size() >= clampi(roundi(tiles.size() / 740.0), 2, 5): break
  if selected.any(func(j): return near(i, j) < 3.0): continue
  selected.append(i)
 mouths = selected
 # A map drawn by hand says itself which of its rivers carry ships.
 if opts.get("wide", false):
  mouths = []
  for t in tiles:
   if not t.has("wide") or t.river < 0: continue
   t.navigable = true
   t.canyon = false
   t.falls = false
 var idx = 0
 while idx < mouths.size():
  var i = mouths[idx]
  idx += 1
  var t = tiles[i]
  if t.navigable: continue
  t.navigable = true
  for a in incoming.get(i, []):
   var u = tiles[a]
   if u.kind == "Plains" and u.flow >= 5.5 and u.heat > 0.11: mouths.append(a)


 for i in tiles.size():
  if not tiles[i].has("sail"): continue
  # Ships come this far only if they can come all the way from open water.
  var run = []
  var j = i
  while j >= 0 and not tiles[j].water and j not in run and tiles[j].bio != "Ice" and tiles[j].get("natural_id", -1) not in FALLS:
   run.append(j)
   j = tiles[j].river
  if j < 0 or not tiles[j].water: continue
  for k in run:
   # Ships need level water all the way.
   if tiles[k].kind in ["Hills", "Mountains", "Volcano"]: tiles[k].kind = "Plains"
   tiles[k].navigable = true
   tiles[k].canyon = false
   tiles[k].falls = false
 for t in tiles: t.erase("sail")
 for t in tiles: if t.get("natural_id", -1) in FALLS: t.navigable = false
 var trimming = true
 while trimming:
  trimming = false
  var nav_fed = {}
  for i in tiles.size():
   var t = tiles[i]
   if t.navigable and t.river >= 0 and tiles[t.river].get("navigable", false): nav_fed[t.river] = nav_fed.get(t.river, 0) + 1
  for i in tiles.size():
   if not tiles[i].navigable or nav_fed.has(i): continue
   var run = navigable_branch(i, nav_fed)
   if run.size() <= 2:
    for j in run: tiles[j].navigable = false
    trimming = true

 var seen = {}
 for i in tiles.size():
  if not tiles[i].navigable or seen.has(i): continue
  var run = [i]
  seen[i] = true
  var k = 0
  while k < run.size():
   var j = run[k]
   k += 1
   var links = incoming.get(j, []).duplicate()
   if tiles[j].river >= 0: links.append(tiles[j].river)
   for n in links:
    if tiles[n].get("navigable", false) and not seen.has(n):
     seen[n] = true
     run.append(n)
  if run.size() <= 2:
   for j in run: tiles[j].navigable = false
 # The Amazon is one great river from the foot of its mountains to the sea: wide, open to ships, and in rain forest all the
 # way. It meets the ocean in a delta.
 for i in naturals:
  if tiles[i].get("natural_id", -1) != 42 or tiles[i].wonder_center != i: continue
  var stem = [i]
  while stem.size() < 40:
   var up = feeder(stem.back())
   if up < 0 or up in stem or tiles[up].kind in ["Mountains", "Volcano", "Lake"] or tiles[up].has("natural_id"): break
   stem.append(up)
  stem.reverse()
  var j = tiles[i].river
  while j >= 0 and not tiles[j].water and (not hallowed(j) or tiles[j].get("natural_id", -1) == 42) and j not in stem:
   stem.append(j)
   j = tiles[j].river
  # Another wonder on its way to the sea, such as a great falls, keeps ships out of it.
  if j < 0 or not tiles[j].water: continue
  for n in stem.size():
   var t = tiles[stem[n]]
   if t.river < 0: continue
   t.amazon = smoothstep(-1.0, 3.0, n)
   t.navigable = true
   t.canyon = false
   t.falls = false
   # Ships need level water all the way.
   if t.kind == "Hills": t.kind = "Plains"
   if not t.has("natural_id") and t.heat > 0.45: t.bio = "Jungle"
   var q = tiles[t.river]
   if q.water and q.kind != "Lake":
    t.outlet = "Delta"
    t.form = "Delta"
    if q.kind == "Shallow ocean" and q.get("natural_id", -1) <= 0: q.bio = "Mangroves"
 for t in tiles:
  if t.river < 0: continue
  t.width = (0.134 if t.navigable else 0.041) + 0.012 * log(maxf(1.0, t.flow))
  if t.get("natural_id", -1) in FALLS: t.width = {1: 0.152, 24: 0.14, 25: 0.12}[t.natural_id] if t.get("falls", false) else {1: 0.046, 24: 0.085, 25: 0.068}[t.natural_id]
  if t.get("falls", false): t.width = maxf(t.width, 0.078)
  if t.has("amazon"): t.width *= lerpf(0.75, 1.55, t.amazon)
 clear_courses()

 for i in incoming:
  var q = tiles[i]
  var join = q.get("width", 0.0)
  for j in incoming[i]: join = maxf(join, tiles[j].width)
  q.join_width = join
 settle_marshes(marshes)
 settle_lakes()
 settle_beds()

## The lake above a falls fills up to the river that drains it, and the land round it rises with it.
func raise_shore(lake, falls):
 var body = [lake]
 for j in body:
  for a in tiles[j].adj:
   if a == tiles[falls].river: continue
   if tiles[a].kind == "Lake":
    if a not in body: body.append(a)
   elif not tiles[a].water: tiles[a].base = maxf(tiles[a].base, tiles[falls].base + 0.006)

## Wetlands lie level with the country around them, only a hand lower, so the water can gather.
func settle_marshes(marshes):
 for n in 3:
  for i in marshes:
   var t = tiles[i]
   var sum = 0.0
   var count = 0
   var lowest = INF
   for a in t.adj:
    var q = tiles[a]
    if q.water: continue
    sum += minf(q.base, 0.15)
    count += 1
    if q.river == i: lowest = minf(lowest, q.base - 0.004)
   if count: t.base = maxf(0.04, minf(sum / count - 0.008, lowest))

## Share of reef, weed, silt and fresh water around a point, and how sheer the coast is. Blended with
## the same kernel as the height of the sea floor, so no colour stops at a cell's edge.
const SEA_LIFE = {"Coral reef": Color(1, 0, 0, 0), "Kelp forest": Color(0, 1, 0, 0), "Seagrass": Color(0.15, 0.8, 0, 0), "Estuary": Color(0, 0.1, 1, 0), "Mangroves": Color(0, 0.35, 0.8, 0), "Swamp": Color(0, 0.3, 0.8, 0.3), "Bog": Color(0, 0.3, 0.7, 0.4), "Marsh": Color(0, 0.4, 0.7, 0.3)}
func sea_mix(v, c):
 var out = Color(0, 0, 0, 0)
 var sum = 0.0
 var ids = [c] + tiles[c].adj
 for id in ids:
  var t = tiles[id]
  var k = 1.0 - v.distance_squared_to(t.p) / (spacing * spacing * 1.08)
  if k <= 0.0: continue
  k *= k
  sum += k
  if t.kind == "Lake" or t.get("oasis", false): out.a += k * 1.3
  else: out += SEA_LIFE.get(t.bio, Color(0, 0, 0, 0)) * k
 if tiles[c].kind == "Lake" or tiles[c].get("oasis", false): out.a = maxf(out.a, sum)
 return [out / maxf(sum, 0.001), cliff_soft(v, c)]

## Ocean surface current at a point; art/water.gdshader draws the same field.
func current(v):
 var east = Vector3(v.z, 0, -v.x).normalized()
 var lat_v = asin(clampf(v.y, -1.0, 1.0))
 var lon_v = atan2(v.x, v.z)
 return east * -cos(3.0 * lat_v) + v.cross(east) * 0.8 * sin(2.0 * lon_v + 0.9 * sin(2.0 * lat_v)) * sin(3.0 * absf(lat_v)) * signf(lat_v)

func waterway(i):
 return tiles[i].water or tiles[i].get("navigable", false)

## Natural wonders are to be looked at, not walked over. The Amazon carries whoever comes, and the auroras are only light in the sky.
func barred(id): return tiles[id].get("natural_id", 0) in CLOSED_NATURALS
## Ground that belongs to a natural wonder: nobody settles, builds or starts there.
func hallowed(id): return tiles[id].get("natural_id", 0) > 0

func sailing_link(a, b):
 var u = tiles[a]
 var v = tiles[b]
 return (u.water and v.water) or (waterway(a) and waterway(b) and (u.river == b or v.river == a))

func channel_floor(t):
 if t.water: return t.level if t.kind == "Lake" else 0.0
 if t.has("bed"): return t.bed
 # Only the Grand Canyon is cut deep. Other streams lie a little under their banks.
 var cut = 0.013
 if t.get("natural_id", -1) == 7: cut = 0.215
 elif t.get("canyon", false): cut = 0.042
 elif t.kind != "Plains": cut = 0.026
 elif t.get("navigable", false): cut = 0.024
 return maxf(0.009, t.base - cut - t.get("deep", 0.0))

## The bed as it is drawn, and how deep the water stands in it.
func river_floor(t): return channel_floor(t) + (t.get("shoal", 0.0) if t.river >= 0 and not t.water else 0.0)
func draught(t, q, f): return lerpf(0.007 if t.has("shoal") else 0.011, 0.007 if q.has("shoal") else 0.011, f)

func river_height(t, q, f, drawn = true):
 var a = channel_floor(t)
 var b = channel_floor(q)
 if drawn:
  # Toward a sea or a lake the bed goes down as it was settled, so that the mouth stays open.
  a += (river_floor(t) - a) * (1.0 - smoothstep(0.0, 0.35, f) if q.water else 1.0)
  b = river_floor(q)
 if t.get("falls", false) and a > b:
  # The great falls stand well inside their own tile, with their gorge below them.
  f = 0.1 * f + 0.9 * smoothstep(0.3, 0.33, f) if t.get("natural_id", -1) in FALLS else 0.12 * f + 0.88 * smoothstep(0.455, 0.495, f)
 elif t.get("rapids", false) and a > b:
  # Ledge after ledge, with a short slick of level water between.
  var x = clampf((f - 0.1) / 0.8, 0.0, 1.0) * 4.0
  f = lerpf(f, minf(1.0, (floorf(x) + smoothstep(0.45, 0.95, x - floorf(x))) / 4.0), 0.8)
 return lerpf(a, b, f)

## Fixed per-vent cycles and disaster overrides are reproducible after a reload.
func vent_state(i, turn):
 var t = tiles[i]
 if t.kind != "Volcano": return 0
 if t.get("erupted", -100) == turn: return 2
 if turn - t.get("erupted", -100) < 4 or t.get("waking", -1) >= turn: return 1
 var phase = posmod(turn + absi(hash([world_seed, i, "vent"])), 35 + i % 21)
 return 1 if phase < 7 else 0

## Footprint, real name, Earth coordinates, city food, industry and culture.
const NATURALS = [
 [1, "Polar Auroras", 69.6, 18.9, 0, 0, 5],
 [2, "Victoria Falls", -17.9, 25.85, 2, 1, 3],
 [4, "Great Barrier Reef", -18.3, 147.7, 3, 0, 2],
 [3, "Mount Everest", 27.99, 86.93, 0, 3, 5],
 [1, "Mount Kilimanjaro", -3.07, 37.35, 1, 2, 3],
 [2, "Salar de Uyuni", -20.13, -67.49, 0, 2, 3],
 [3, "Redwood National Park", 41.2, -124.0, 2, 2, 2],
 [3, "Grand Canyon", 36.1, -112.1, 0, 2, 4],
 [1, "Uluru", -25.34, 131.04, 0, 1, 5],
 [1, "Mount Fuji", 35.36, 138.73, 1, 1, 4],
 [2, "Giant's Causeway", 55.24, -6.51, 1, 2, 3],
 [1, "Grand Prismatic Spring", 44.52, -110.84, 1, 1, 4],
 [2, "Ha Long Bay", 20.91, 107.18, 3, 1, 3],
 [3, "Zhangjiajie Pillars", 29.32, 110.43, 1, 2, 4],
 [1, "Delicate Arch", 38.74, -109.5, 0, 1, 4],
 [1, "Great Blue Hole", 17.32, -87.53, 2, 1, 3],
 [3, "Angel Falls", 5.97, -62.54, 1, 2, 4],
 [2, "White Cliffs of Dover", 51.13, 1.34, 1, 1, 3],
 [1, "Pamukkale", 37.92, 29.12, 1, 1, 4],
 [1, "Devils Tower", 44.59, -104.72, 0, 2, 4],
 [1, "Eye of the Sahara", 21.12, -11.4, 0, 2, 4],
 [1, "Perito Moreno Glacier", -50.5, -73.14, 1, 1, 4],
 [1, "Meteor Crater", 35.03, -111.02, 0, 3, 3],
 [1, "Avenue of the Baobabs", -20.25, 44.42, 2, 1, 3],
 [2, "Iguazu Falls", -25.69, -54.44, 2, 2, 3],
 [2, "Niagara Falls", 43.08, -79.07, 1, 4, 2],
 [3, "Yosemite Valley", 37.73, -119.6, 2, 1, 4],
 [3, "Galápagos Islands", -0.6, -90.6, 3, 0, 4],
 [1, "Matterhorn", 45.98, 7.66, 0, 2, 4],
 [2, "Torres del Paine", -50.94, -72.97, 1, 1, 4],
 [3, "Li River", 24.9, 110.5, 3, 1, 3],
 [3, "Lysefjord", 59.0, 6.3, 2, 1, 4],
 [1, "Bamboo Grove", 35.02, 135.67, 1, 2, 4],
 [1, "Crater Lake", 42.94, -122.11, 1, 1, 4],
 [1, "Kiama Blowhole", -34.67, 150.86, 2, 1, 3],
 [3, "Guanabara Bay", -22.85, -43.15, 3, 1, 4],
 [1, "Parícutin", 19.49, -102.25, 1, 3, 3],
 [3, "Chocolate Hills", 9.83, 124.14, 3, 1, 3],
 [1, "Socotra", 12.5, 53.85, 2, 1, 5],
 [1, "Mount Vesuvius", 40.82, 14.43, 3, 1, 3],
 [3, "Table Mountain", -33.96, 18.41, 1, 2, 4],
 [1, "Jeju Island", 33.36, 126.53, 3, 1, 4],
 [3, "Amazon River", -3.1, -60.0, 5, 1, 4],
 [1, "Komodo Island", -8.58, 119.45, 2, 1, 4],
 [2, "Puerto Princesa Underground River", 10.0, 118.8, 3, 1, 4],
 [2, "Cliffs of Moher", 52.97, -9.43, 1, 1, 5],
 [3, "Milford Sound", -44.65, 167.9, 1, 2, 5],
 [2, "Land's End", 22.88, -109.9, 2, 2, 4],
 [1, "Mount Bromo", -7.94, 112.95, 2, 2, 4],
 [1, "Krakatoa", -6.1, 105.42, 2, 2, 4],
 [3, "Thor Peak", 66.53, -65.32, 0, 3, 5],
 [3, "Okavanga Delta", -19.0, 22.6, 3, 0, 4],
 [1, "Old Faithful", 44.46, -110.83, 0, 1, 5],
 [2, "Dead Sea", 31.5, 35.48, 0, 2, 4],
 [2, "Iceland", 64.9, -18.9, 2, 3, 4],
 [2, "Acadia", 44.35, -68.2, 2, 1, 4],
 [1, "Cenote Ik Kil", 20.66, -88.55, 2, 0, 5],
 [1, "Yoshino Cherry Forest", 34.37, 135.86, 3, 0, 5],
 [3, "Hawaii Island", 19.6, -155.5, 3, 2, 4]]
## Where each one belongs, in words for the player.
const HABITAT = ["The polar circles", "A river in warm savannah or jungle", "Warm shallow sea", "The heart of a mountain range", "Open savannah near the equator", "Flat desert, far from rivers", "Temperate forest near the coast", "A river through desert", "Flat desert, away from mountains", "Temperate country by the sea", "A cool northern or southern shore", "High, cool country beside hills", "Warm shallow sea beside the land", "Wet, wooded hills", "Flat inland desert", "Open tropical shallows", "Jungle uplands", "A temperate shore", "Warm hills away from the sea", "Temperate grassland or forest", "The deep desert", "A cold shore below mountains", "Flat, dry desert", "Dry savannah plains", "A river through warm forest or jungle", "A river in cool, wooded country, best of all below a lake", "Wooded uplands beside mountains", "Open tropical shallows, far from the mainland", "High in a cool mountain range", "Cold, windy uplands below mountains", "A slow river through warm, wet country", "A cold shore of steep hills", "Mild, wet woodland", "Cool, wooded highlands, away from rivers", "A cliff shore in mild country", "A jungle coast", "Warm, wooded uplands", "Warm, green lowlands", "Open tropical shallows", "A mild, fertile shore", "A dry, mild shore", "Temperate shallow sea, clear of every shore", "A great river through jungle. Ships and troops may use it", "Warm shallow sea, clear of every shore", "Warm shallow sea", "A cool, grassy shore", "A cold, wooded shore below mountains", "A dry, warm headland", "Warm, wet uplands", "Warm shallow sea, clear of every shore", "Bare, cold uplands far to the north or south", "The end of a river, in warm country far from the sea. Troops may cross it", "High, cool country beside hills", "A deep, dry valley far from the sea", "Cold, shallow seas clear of the coast", "A wooded coast where all four seasons come", "Level jungle near the sea", "Mild, wooded hills with a cold winter and a warm spring", "Warm open ocean, far from land"]
const Landmarks = preload("res://src/landmarks.gd")
## Landmarks that lie in the sea.
const MARINE_NATURALS = [2, 12, 15, 27, 38, 41, 43, 44, 49, 54, 58]
## Most wonders cannot be crossed. The auroras, open water, river valleys, forests and gentle plains stay open to the traveller.
const CLOSED_NATURALS = [1, 3, 4, 7, 8, 9, 10, 11, 13, 14, 16, 17, 18, 19, 20, 21, 22, 24, 25, 26, 28, 29, 31, 33, 34, 35, 36, 38, 39, 40, 41, 43, 44, 45, 46, 47, 48, 49, 50, 52, 53, 54, 55, 56, 58]
## Wonders of three tiles that meet in one corner.
const TRIOS = [3, 26, 27, 31, 35, 37, 46, 50, 58]
## Wonders that follow a river, tile after tile downstream.
const RIVERINE = [1, 7, 24, 25, 30, 42]
## The great waterfalls.
const FALLS = [1, 24, 25]
## How far the plateau of each stands above the gorge below it.
const FALL_RISE = {1: 0.17, 24: 0.26, 25: 0.17}
const Heritage = preload("res://src/heritage.gd")
var naturals = []
## The cells of the true Earth that belong to wonders, and the wonders that found no room: see heritage.gd.
var heritage = {}
## Heat below which each cold biome begins. Lower values hold ice and snow nearer the poles.
const ICE_T = 0.0
const SEA_ICE_T = 0.045
const TUNDRA_T = 0.2
const TAIGA_T = 0.41
const TAIGA_W = 0.13
const DESERT_W = 0.200
const TROPIC_T = 0.816
const JUNGLE_W = 0.5
const DRY_W = 0.262
const GRASS_W = 0.34
const HIGH = 0.42
const DEEP = 0.62
const FOREST_W = 0.375

## The country each land wonder belongs to: the heat it needs, the biomes that may surround it, and
## the one that takes over any neighbour that does not belong.
const SETTING = {
 1: [0.62, 2.0, ["Savannah", "Jungle"], "Savannah"],
 4: [0.6, 2.0, ["Savannah"], "Savannah"],
 5: [0.36, 2.0, ["Desert"], "Desert"],
 6: [0.38, 0.74, ["Forest"], "Forest"],
 7: [0.4, 2.0, ["Desert"], "Desert"],
 8: [0.45, 2.0, ["Desert"], "Desert"],
 9: [0.34, 0.76, ["Forest", "Grassland"], "Forest"],
 11: [0.2, 0.64, ["Taiga", "Forest", "Grassland"], "Taiga"],
 13: [0.46, 0.9, ["Forest", "Jungle"], "Forest"],
 14: [0.4, 2.0, ["Desert"], "Desert"],
 16: [0.62, 2.0, ["Jungle"], "Jungle"],
 17: [0.3, 0.74, ["Grassland", "Forest"], "Grassland"],
 18: [0.42, 0.86, ["Grassland", "Forest", "Savannah"], "Grassland"],
 19: [0.28, 0.74, ["Grassland", "Forest"], "Grassland"],
 20: [0.5, 2.0, ["Desert"], "Desert"],
 21: [0.02, 0.36, ["Tundra", "Taiga", "Ice"], "Tundra"],
 22: [0.4, 2.0, ["Desert"], "Desert"],
 23: [0.6, 2.0, ["Savannah"], "Savannah"],
 24: [0.56, 2.0, ["Jungle", "Forest"], "Jungle"],
 25: [0.3, 0.76, ["Forest", "Grassland", "Taiga"], "Forest"],
 26: [0.32, 0.84, ["Forest", "Taiga", "Grassland"], "Forest"],
 28: [0.14, 0.74, ["Grassland", "Forest", "Taiga", "Tundra"], "Grassland"],
 29: [0.08, 0.5, ["Grassland", "Tundra", "Taiga"], "Grassland"],
 30: [0.55, 2.0, ["Jungle", "Forest"], "Jungle"],
 31: [0.1, 0.56, ["Taiga", "Forest", "Tundra", "Grassland"], "Taiga"],
 32: [0.44, 0.9, ["Forest", "Jungle"], "Forest"],
 33: [0.26, 0.72, ["Forest", "Taiga"], "Forest"],
 34: [0.32, 0.84, ["Grassland", "Forest"], "Grassland"],
 35: [0.58, 2.0, ["Jungle", "Forest"], "Jungle"],
 36: [0.42, 0.94, ["Forest", "Grassland", "Savannah"], "Forest"],
 37: [0.6, 2.0, ["Jungle", "Grassland", "Savannah"], "Jungle"],
 39: [0.38, 0.86, ["Forest", "Grassland"], "Grassland"],
 40: [0.4, 0.88, ["Grassland", "Savannah", "Forest"], "Grassland"],
 42: [0.7, 2.0, ["Jungle"], "Jungle"],
 45: [0.3, 0.72, ["Grassland", "Forest", "Moor"], "Grassland"],
 46: [0.14, 0.6, ["Forest", "Taiga", "Grassland"], "Forest"],
 47: [0.55, 2.0, ["Desert", "Savannah"], "Desert"],
 48: [0.6, 2.0, ["Jungle", "Forest", "Savannah", "Grassland"], "Jungle"],
 50: [-0.2, 0.34, ["Tundra", "Taiga", "Ice"], "Tundra"],
 51: [0.5, 2.0, ["Savannah", "Grassland", "Desert", "Marsh"], "Savannah"],
 52: [0.18, 0.74, ["Grassland", "Taiga", "Forest"], "Taiga"], 53: [0.42, 1.0, ["Desert", "Savannah"], "Desert"],
 55: [0.2, 0.62, ["Forest", "Taiga"], "Forest"], 56: [0.55, 2.0, ["Jungle", "Forest", "Savannah"], "Jungle"], 57: [0.3, 0.74, ["Forest", "Grassland"], "Forest"]}

## No river runs through a tile, into it or out of it, and no lake lies beside it.
func calm(t):
 if t.river >= 0: return false
 var me = tiles[t.adj[0]].adj.filter(func(a): return tiles[a].p == t.p)[0]
 return not t.adj.any(func(a): return tiles[a].river == me or tiles[a].kind == "Lake")

func polar(t): return t.adj.any(func(a): return tiles[a].bio == "Sea ice")

## How many tiles off a coast a wonder of the sea may lie.
const OFFSHORE = 3
## Steps over water from every tile to the nearest land of some size. Specks in the ocean do not count.
func offing():
 var gap = PackedInt32Array()
 gap.resize(tiles.size())
 gap.fill(99)
 var seen = {}
 var edge = []
 for i in tiles.size():
  if seen.has(i) or tiles[i].water: continue
  var mass = [i]
  seen[i] = true
  var n = 0
  while n < mass.size():
   for a in tiles[mass[n]].adj:
    if not seen.has(a) and not tiles[a].water:
     seen[a] = true
     mass.append(a)
   n += 1
  if mass.size() >= 8: edge.append_array(mass)
 for i in edge: gap[i] = 0
 var n = 0
 while n < edge.size():
  for a in tiles[edge[n]].adj:
   if gap[a] > gap[edge[n]] + 1:
    gap[a] = gap[edge[n]] + 1
    edge.append(a)
  n += 1
 return gap

func inland(t): return not t.adj.any(func(a): return tiles[a].water)

## Whether a tile already is the right place. Land wonders are only ever put where this holds, or,
## on a world without such a place, where the heat, water and relief are right and dress() can finish it.
func natural_fits(k, t, exact = true):
 if SETTING.has(k):
  var need = SETTING[k]
  if t.heat < need[0] or t.heat > need[1]: return false
  if exact and t.bio not in need[2]: return false
 match k:
  0: return abs(t.p.y) > 0.84
  1, 24:
   if t.water or t.river < 0 or t.flow < 3.0: return false
   var q = tiles[t.river]
   if q.water or q.river < 0 or tiles[q.river].water: return false
   return inland(t) and inland(q)
  2: return t.bio == "Coral reef" and t.heat > 0.66
  3: return t.kind == "Mountains" and inland(t) and t.adj.filter(func(a): return tiles[a].kind in ["Mountains", "Hills"]).size() >= (3 if exact else 1)
  4: return not t.water and t.river < 0 and inland(t) and absf(t.p.y) < 0.42
  5: return not t.water and t.kind == "Plains" and t.river < 0 and inland(t)
  6: return not t.water and t.kind in ["Plains", "Hills"] and seas(t) >= 1 and (not exact or seas(t) <= 3)
  7: return not t.water and t.river >= 0 and t.kind in ["Hills", "Plains"] and inland(t) and not tiles[t.river].water
  8: return t.kind == "Plains" and t.river < 0 and inland(t) and not t.adj.any(func(a): return tiles[a].kind in ["Mountains", "Volcano"])
  9: return not t.water and t.kind in ["Mountains", "Volcano", "Hills"] and t.river < 0 and seas(t) in [0, 1, 2, 3] and t.adj.filter(func(a): return tiles[a].kind == "Mountains").size() < 3
  10: return t.kind == "Plains" and t.river < 0 and absf(t.p.y) > 0.5 and absf(t.p.y) < 0.86 and seas(t) in [2, 3, 4] and t.heat > 0.24
  53: return not t.water and calm(t) and seas(t) == 0 and t.kind in ["Plains", "Hills"] and t.heat > 0.45 and (not exact or t.bio in ["Desert", "Savannah"])
  11, 52: return t.kind == "Plains" and t.river < 0 and seas(t) == 0 and t.adj.any(func(a): return tiles[a].kind in ["Mountains", "Volcano", "Hills"])
  12: return t.kind == "Shallow ocean" and t.heat > 0.6 and seas(t) in [3, 4, 5]
  13: return t.kind == "Hills" and t.river < 0 and seas(t) == 0
  14: return t.kind == "Plains" and t.river < 0 and seas(t) == 0 and not t.adj.any(func(a): return tiles[a].kind in ["Mountains", "Volcano"])
  15: return t.kind == "Shallow ocean" and t.heat > 0.62 and seas(t) == t.adj.size()
  16: return not t.water and t.kind in ["Hills", "Mountains"] and calm(t) and seas(t) == 0
  17: return not t.water and t.kind in ["Plains", "Hills"] and calm(t) and seas(t) in [2, 3] and not polar(t)
  18: return not t.water and t.kind in ["Plains", "Hills"] and calm(t) and seas(t) == 0 and (not exact or t.adj.any(func(a): return tiles[a].kind == "Hills"))
  19: return t.kind == "Plains" and calm(t) and seas(t) == 0 and not t.adj.any(func(a): return tiles[a].kind in ["Mountains", "Volcano"])
  20: return t.kind == "Plains" and calm(t) and seas(t) == 0 and (not exact or not t.adj.any(func(a): return tiles[a].kind != "Plains"))
  21: return not t.water and t.kind in ["Plains", "Hills"] and calm(t) and seas(t) in [1, 2, 3] and not polar(t) and (not exact or t.adj.any(func(a): return tiles[a].kind in ["Mountains", "Hills"]))
  22: return t.kind == "Plains" and calm(t) and seas(t) == 0 and not t.adj.any(func(a): return tiles[a].kind in ["Mountains", "Volcano"])
  23: return t.kind == "Plains" and calm(t) and seas(t) == 0 and (not exact or t.adj.filter(func(a): return tiles[a].kind == "Plains").size() >= 4)
  25: return not t.water and t.river >= 0 and t.flow >= 2.4 and seas(t) == 0 and t.kind in ["Plains", "Hills"] and tiles[t.river].kind not in ["Mountains", "Volcano"] and not tiles[t.river].water
  26: return not t.water and calm(t) and seas(t) == 0 and (not exact or t.adj.any(func(a): return tiles[a].kind == "Mountains"))
  27: return t.kind == "Shallow ocean" and t.heat > 0.62 and seas(t) == t.adj.size()
  28: return not t.water and calm(t) and seas(t) == 0 and t.kind in ["Mountains", "Hills"] and (not exact or t.adj.filter(func(a): return tiles[a].kind == "Mountains").size() >= 2)
  29: return not t.water and calm(t) and seas(t) < 3 and not polar(t) and (not exact or t.adj.any(func(a): return tiles[a].kind in ["Mountains", "Volcano"]))
  30, 42: return not t.water and t.river >= 0 and t.flow >= (2.4 if k == 30 else 4.0) and t.kind in ["Plains", "Hills"]
  31, 46: return not t.water and calm(t) and seas(t) < 3 and not polar(t) and (not exact or t.kind in ["Hills", "Mountains"] or t.adj.any(func(a): return tiles[a].kind in ["Hills", "Mountains"]))
  32: return t.kind in ["Plains", "Hills"] and calm(t) and seas(t) < 3
  51: return not t.water and t.river >= 0 and t.flow >= 1.2 and not tiles[t.river].water and t.kind in ["Plains", "Hills"] and inland(t) and t.heat > 0.5 and (not exact or t.bio in ["Savannah", "Grassland", "Desert"])
  50: return not t.water and calm(t) and seas(t) < 3 and t.kind in ["Plains", "Hills", "Mountains"] and not polar(t)
  33: return not t.water and t.kind in ["Hills", "Mountains", "Volcano"] and calm(t) and seas(t) == 0
  34, 40, 45, 47: return not t.water and t.kind in ["Plains", "Hills"] and calm(t) and seas(t) in ([1, 2, 3] if k in [40, 45] else [2, 3] if k == 34 else [2, 3, 4]) and not polar(t)
  35: return not t.water and calm(t) and seas(t) < 3 and t.kind not in ["Mountains", "Volcano"]
  36, 48: return t.kind in ["Plains", "Hills"] and calm(t) and seas(t) < (1 if k == 36 else 3) and (not exact or t.adj.any(func(a): return tiles[a].kind in ["Hills", "Mountains", "Volcano"]))
  37: return t.kind in ["Plains", "Hills"] and calm(t) and seas(t) < 2
  41: return t.kind == "Shallow ocean" and t.heat > 0.36 and t.heat < 0.72 and seas(t) == t.adj.size()
  38, 43, 49: return t.kind == "Shallow ocean" and t.heat > 0.6 and seas(t) == t.adj.size()
  55: return not t.water and t.kind in ["Plains", "Hills"] and t.river < 0 and calm(t) and seas(t) in [1, 2, 3, 4] and t.heat > 0.22 and t.heat < 0.6 and (not exact or t.bio in ["Forest", "Taiga"])
  57: return not t.water and t.kind in ["Plains", "Hills"] and t.river < 0 and calm(t) and seas(t) < 5 and absf(t.p.y) > 0.45 and absf(t.p.y) < 0.74 and t.heat > 0.3 and t.heat < 0.74 and (not exact or t.bio == "Forest")
  56: return not t.water and t.kind == "Plains" and t.river < 0 and seas(t) < 4 and t.heat > 0.58 and (not exact or t.bio == "Jungle")
  # A lone volcano that stands on the floor of the open ocean, far from any shelf.
  58: return t.kind in ["Shallow ocean", "Deep ocean"] and t.bio != "Sea ice" and t.heat > 0.6 and seas(t) >= t.adj.size() - 1 and (not exact or seas(t) == t.adj.size())
  54: return t.kind == "Shallow ocean" and t.bio != "Sea ice" and t.heat > 0.1 and t.heat < 0.42 and seas(t) == t.adj.size() and (not exact or t.adj.any(func(a): return tiles[a].kind == "Shallow ocean" and seas(tiles[a]) == tiles[a].adj.size()))
  44: return t.kind == "Shallow ocean" and t.heat > 0.6 and seas(t) == t.adj.size() and (not exact or t.adj.any(func(a): return tiles[a].kind == "Shallow ocean" and seas(tiles[a]) == tiles[a].adj.size()))
  39: return not t.water and calm(t) and t.kind in ["Plains", "Hills"] and seas(t) in [1, 2, 3]
 return false

## The lake a river leaves here, if it starts from one: the largest beside it that no river of its own feeds.
func inlet_of(i):
 var t = tiles[i]
 if t.has("inlet"): return t.inlet
 for a in t.adj: if tiles[a].kind == "Lake" and a != t.river: return a
 return -1

## Gives a place chosen by hand the lie of the land its wonder is built on.
func ready(k, area):
 for id in area:
  var t = tiles[id]
  if t.water or k in MARINE_NATURALS: continue
  if t.kind in ["Mountains", "Volcano"] and k not in Landmarks.PEAKS: t.kind = "Hills"
  if k in [5, 8, 10, 11, 14, 36, 37, 39, 52, 55, 56]: t.kind = "Plains"
  if k in [13, 57]: t.kind = "Hills"
  t.rug = minf(t.rug, 0.08)
  t.base = minf(t.base, 0.16 if k != 9 else 0.06)
  t.form = ""
  if k in [24, 30, 35, 37, 42]: t.bio = "Jungle"
  if k in [42, 51]: t.kind = "Plains"
  if k == 51: t.bio = "Marsh"
  if k == 45: t.bio = "Grassland"
  if k == 46: t.bio = "Forest"
  if k == 47: t.bio = "Desert"
  if k in [48, 56]: t.bio = "Jungle"
  if k == 55 and t.bio != "Taiga": t.bio = "Forest"
  if k in [26, 33, 57]: t.bio = "Forest"
  if k == 31: t.bio = "Taiga"

## Makes the wonder and every tile touching it one kind of country.
func dress(k, area):
 if not SETTING.has(k): return
 var need = SETTING[k]
 for id in area:
  for a in [id] + ([] if opts.get("type", "") == "terra" else tiles[id].adj):
   var o = tiles[a]
   if o.water or o.bio in need[2] or a in starts or o.get("natural_id", k) != k: continue
   o.bio = need[3]
   o.res = ""

## Ground that can be made over for a wonder when the world has no place of its own for it.
func workable(k, t):
 if k == 58: return t.water and t.kind != "Lake" and t.heat > 0.5 and seas(t) >= t.adj.size() - 1
 if k in MARINE_NATURALS: return t.kind == "Shallow ocean" and (seas(t) == t.adj.size() if k in [15, 27, 38, 41, 43, 44, 49, 54] else seas(t) >= 3)
 if t.water: return false
 match k:
  1, 24, 25, 30, 42: return t.river >= 0 and t.flow > 0.5 and not tiles[t.river].water and t.kind in ["Plains", "Hills"]
  7: return t.river >= 0 and not tiles[t.river].water and t.kind in ["Plains", "Hills"] and inland(t)
  3, 4, 16, 26, 28, 33, 52, 53: return calm(t) and inland(t)
  29: return calm(t) and seas(t) < 3 and not polar(t)
  31, 35, 46: return calm(t) and seas(t) < 5 and not polar(t)
  50: return calm(t) and seas(t) < 5
  51: return t.river >= 0 and t.flow > 0.5 and not tiles[t.river].water and t.kind in ["Plains", "Hills"] and seas(t) < 3 and not polar(t)
  9: return calm(t) and seas(t) < 4
  10, 17, 21, 34, 39, 40, 45, 47: return calm(t) and seas(t) in [1, 2, 3, 4, 5] and t.kind in ["Plains", "Hills"] and not polar(t)
  0: return true
 return calm(t) and seas(t) < (2 if k != 6 else 4) and t.kind in ["Plains", "Hills"]

func off_climate(k, t):
 if k in MARINE_NATURALS: return maxf(0.0, 0.62 - t.heat)
 if k == 10: return maxf(0.0, 0.24 - t.heat) + maxf(0.0, t.heat - 0.62)
 if not SETTING.has(k): return 0.0
 return maxf(0.0, SETTING[k][0] - t.heat) + maxf(0.0, t.heat - SETTING[k][1])

## Makes the wonder's own tiles over where they are not yet the right ground.
func prepare(k, area):
 for id in area:
  var t = tiles[id]
  if k in MARINE_NATURALS: continue
  if k == 28:
   # The Matterhorn stands among its fellows, never alone on a meadow.
   for a in t.adj:
    var o = tiles[a]
    if o.water or o.river >= 0 or a in starts or o.has("natural_id") or o.kind == "Volcano": continue
    o.kind = "Mountains" if t.adj.find(a) % 3 != 1 else "Hills"
    o.rug = maxf(o.rug, 0.1)
    o.base = clampf(o.base, 0.14, 0.2)
    o.res = ""
  if k == 3:
   # A lone peak gets company: at least two shoulders to stand between.
   var near = t.adj.filter(func(a): return not tiles[a].water and tiles[a].river < 0 and a not in starts and not tiles[a].has("natural_id"))
   while t.adj.filter(func(a): return tiles[a].kind == "Mountains").size() < 2 and near:
    var o = tiles[near.pop_back()]
    o.kind = "Mountains"
    o.rug = maxf(o.rug, 0.14)
    o.base = maxf(o.base, 0.24)
    o.res = ""
  if SETTING.has(k) and t.bio not in SETTING[k][2] and id not in starts:
   t.bio = SETTING[k][3]
   t.res = ""

func seas(t): return t.adj.filter(func(a): return tiles[a].water and tiles[a].kind != "Lake").size()

## A stretch of one river, tile after tile downstream from where the wonder begins.
func reach_down(k, center, taken):
 var area = [center]
 while area.size() < NATURALS[k][0]:
  var t = tiles[area.back()]
  if t.river < 0 or t.river in area: return []
  var q = tiles[t.river]
  if q.water or q.river < 0 or q.kind in ["Mountains", "Volcano"] or taken.get(t.river, 9) < 1: return []
  if k == 7 and (tiles[q.river].water or not inland(q)): return []
  area.append(t.river)
 return area

## Three tiles that meet in one corner, laid about a valley or a fjord. It ends in the first of them and leaves
## between the other two, by way of the tile that lies beyond both.
func trio(k, center, taken):
 var best = []
 var score = -INF
 var ring = tiles[center].adj
 for a in ring:
  for b in ring:
   if a >= b or b not in tiles[a].adj: continue
   if [a, b].any(func(n): return taken.get(n, 9) < 1 or k not in [27, 58] and (tiles[n].water or tiles[n].kind == "Volcano" or not calm(tiles[n])) or k in [27, 58] and (not tiles[n].water or tiles[n].kind == "Lake" or tiles[n].bio == "Sea ice")): continue
   var beyond = tiles[a].adj.filter(func(n): return n != center and n in tiles[b].adj)
   if beyond.is_empty(): continue
   var o = tiles[beyond[0]]
   if k in [31, 35, 46] and (not o.water or o.kind == "Lake" or o.bio == "Sea ice") or k == 26 and o.kind == "Lake": continue
   var v = 2.0 * float(natural_fits(k, tiles[a], false)) + 2.0 * float(natural_fits(k, tiles[b], false)) - (3.0 * o.base if k == 26 else 0.0)
   # Hawaii has a corner to the east, one to the north-west and one to the south.
   if k == 58: v += 3.0 * cos(3.0 * Landmarks.bearing(self, [center, a, b], center))
   if v > score:
    score = v
    best = [center, a, b]
 return best

## Two tiles of land side by side for the table, and the shallow sea that lies against them both for the cape.
func cape(center, taken):
 var best = []
 var score = -INF
 for b in tiles[center].adj:
  var t = tiles[b]
  if t.water or t.kind in ["Volcano", "Mountains"] or t.has("natural_id") or taken.get(b, 9) < 2 or t.river >= 0: continue
  for c in t.adj:
   var o = tiles[c]
   if c not in tiles[center].adj or not o.water or o.kind != "Shallow ocean" or o.has("natural_id") or taken.get(c, 9) < 2 or o.bio in ["Sea ice", "Mangroves", "Estuary"]: continue
   var v = seas(o) + 2.0 * float(t.kind == "Plains")
   if v > score:
    score = v
    best = [center, b, c]
 return best

func footprint(k, center, taken):
 if k == 51: return fan_out(center, taken)
 if k in RIVERINE: return reach_down(k, center, taken)
 if k in TRIOS: return trio(k, center, taken)
 if k == 40: return cape(center, taken)
 var area = [center]
 while area.size() < NATURALS[k][0]:
  var best = -1
  var score = -INF
  for j in area:
   for n in tiles[j].adj:
    if n in area or taken.get(n, 9) < 1 or taken.get(n, 9) < 2 and not SETTING.has(k): continue
    var t = tiles[n]
    var v_ = 0.0
    if k in MARINE_NATURALS and (not t.water or t.kind == "Lake" or t.bio in ["Sea ice", "Mangroves"]): continue
    if k in [29, 45] and not calm(t): continue
    if k == 45 and seas(t) < 1: continue
    # The redwoods keep to the fog belt.
    if k == 6: v_ = 6.0 * float(seas(t) in [1, 2, 3])
    if k in [44, 54] and seas(t) < t.adj.size(): v_ = -6.0
    if k == 17 and (not calm(t) or seas(t) < 1): continue
    if k in [10, 47]:
     # The pavement runs from the land out into the sea.
     if not t.water or t.kind != "Shallow ocean" or t.bio in ["Sea ice", "Mangroves", "Estuary"]: continue
    elif k != 0 and k not in MARINE_NATURALS and (t.water or t.kind in ["Volcano", "Mountains"]): continue
    var v = v_ + 4.0 * int(natural_fits(k, t)) + near(center, n) + int(t.bio == tiles[center].bio)
    if v > score:
     best = n
     score = v
  if best < 0: return []
  area.append(best)
 return area

## The greatest stream that runs into a tile, or -1.
func feeder(i):
 var best = -1
 for a in tiles[i].adj: if tiles[a].river == i and not tiles[a].water and (best < 0 or tiles[a].flow > tiles[best].flow): best = a
 return best

## Whether a river goes on from here to a wonder that lives by it. Such a river may not be stopped.
func feeds_wonder(i):
 var k = i
 for n in 200:
  k = -1 if tiles[k].water else tiles[k].river
  if k < 0: return false
  if tiles[k].get("natural_id", -1) in RIVERINE: return true
 return false

## An inland delta spreads away from the river that makes it: the river ends in the first tile, and the fan lies beyond.
func fan_out(center, taken):
 var from = feeder(center)
 var away = tiles[center].p - tiles[from].p if from >= 0 else (tiles[tiles[center].river].p - tiles[center].p if tiles[center].river >= 0 else Vector3.ZERO)
 var best = []
 var top = -INF
 for a in tiles[center].adj:
  for b in tiles[center].adj:
   if a >= b or b not in tiles[a].adj: continue
   var fit = 0.0
   for j in [a, b]:
    var t = tiles[j]
    if t.water or t.kind in ["Mountains", "Volcano"] or t.has("natural_id") or j in starts or j == from or taken.get(j, 9) < 1: fit = -INF
    else: fit += (t.p - tiles[center].p).normalized().dot(away.normalized()) + 0.3 * int(t.bio in ["Savannah", "Grassland", "Desert"])
   if fit > top:
    top = fit
    best = [center, a, b]
 return best

var _delta = {}
func about_delta(ids):
 if ids.is_empty(): return -1
 var key: int = ids[0]
 if not _delta.has(key):
  _delta[key] = -1
  for i in [key] + tiles[key].adj: if tiles[i].get("natural_id", -1) == 51: _delta[key] = tiles[i].wonder_center
 return _delta[key]

func shares_river(i):
 for id in [i] + naturals.filter(func(n): return tiles[n].get("natural_id", -1) in FALLS):
  var k = id
  var steps = 0
  while k >= 0 and steps < 400:
   if k != id and (k == i or id == i and tiles[k].get("natural_id", -1) in FALLS): return true
   k = -1 if tiles[k].water else tiles[k].river
   steps += 1
 return false

## Whether a wonder set here would redress country that belongs to another.
func clash(k, area, realm):
 for id in area:
  for a in [id] + tiles[id].adj:
   var other = realm.get(a, k)
   if other == k or tiles[a].water: continue
   if not SETTING.has(k) or not SETTING.has(other): continue
   if SETTING[k][3] not in SETTING[other][2] or tiles[a].bio not in SETTING[k][2]: return true
 return false

func place_naturals(earth):
 naturals.clear()
 _marks.clear()
 _facets.clear()
 _forms.clear()
 _skirt.clear()
 _gorges.clear()
 _lone.clear()
 var taken = {}
 # Which wonder the country round each one was dressed for.
 var realm = {}
 for j in starts:
  taken[j] = 0
  if not earth:
   for a in tiles[j].adj: taken[a] = 0
 # The ones that ask most of the land choose first, so that none is crowded out by its neighbours.
 var wanted = opts.get("wonders", range(NATURALS.size()))
 var order = [0, 3, 1, 7, 24, 25, 42, 30, 51, 28, 4, 9, 16, 33, 26, 53, 52, 21, 46, 50, 31, 35, 29, 17, 45, 47, 48, 40, 39, 34, 37, 36, 6, 12, 2, 27, 55, 56, 57, 58, 54, 44, 38, 43, 49, 41, 15, 20, 5, 8, 22, 14, 23, 13, 32, 11, 18, 19, 10].filter(func(k): return k in wanted or float(k) in wanted)
 var gap = offing()
 var drawn = opts.paint.get("marvels") if opts.has("paint") else null
 for k in order:
  var e = NATURALS[k]
  var target = from_latlon(e[2], e[3])
  var best = -INF
  var area = []
  # The true Earth has every place chosen by hand.
  if earth and heritage and k != 0:
   if k not in heritage.cells.values(): continue
   area = Heritage.SITES[tiles.size()][k].duplicate()
   ready(k, area)
  # So does a map drawn by hand.
  if drawn is Dictionary:
   area = drawn.get(e[1], []).map(func(i): return int(i)).filter(func(i): return i >= 0 and i < tiles.size() and not tiles[i].has("natural_id"))
   if area.is_empty(): continue
   if k != 0: ready(k, area)
  # First the right country as it stands, then the right climate and ground, then the best there is,
  # which prepare() makes over. The room kept between wonders gives way before a wonder is left out.
  for pass_ in 4:
   if area: break
   for i in tiles.size():
    var t = tiles[i]
    if taken.get(i, 9) < 3 - int(pass_ > 0) - int(pass_ > 2): continue
    if k in MARINE_NATURALS and (not t.water or t.kind == "Lake" or t.bio in ["Sea ice", "Mangroves"]): continue
    if k != 0 and k not in MARINE_NATURALS and t.water: continue
    var right = natural_fits(k, t)
    var close = right or natural_fits(k, t, false)
    if not earth and (not right if pass_ == 0 else (not close if pass_ < 2 else not workable(k, t))): continue
    if earth and k > 7 and not (close if pass_ < 2 else workable(k, t)): continue
    if k in Landmarks.PEAKS and not calm(t): continue
    if k in [1, 5, 6, 7, 24, 25, 30, 32, 42] and t.kind in ["Mountains", "Volcano"]: continue
    if (k in RIVERINE or k == 25) and not close and pass_ < 2: continue
    # Wonders of the sea lie within a short sail of a real coast.
    if k in MARINE_NATURALS and not earth and gap[i] > OFFSHORE and pass_ < 3: continue
    var score = rand.randf() + 5.0 * int(right)
    if k in MARINE_NATURALS and not earth: score -= 12.0 * maxi(0, gap[i] - OFFSHORE)
    if pass_ > 1: score += 3.0 * int(close) - 60.0 * off_climate(k, t)
    if k == 3: score += t.base * 4.0 + 0.5 * t.adj.filter(func(a): return tiles[a].kind == "Mountains").size()
    if k == 4: score += 1.2 * t.adj.filter(func(a): return tiles[a].river < 0).size() + 0.7 * t.adj.filter(func(a): return tiles[a].bio in ["Savannah", "Grassland", "Jungle"]).size()
    if k in [4, 9]: score -= 0.6 * t.adj.filter(func(a): return tiles[a].kind == "Mountains").size()
    if k in [1, 24, 25, 30]: score += minf(2.0, t.flow * 0.2)
    if k == 42: score += minf(8.0, t.flow * 0.8) + 2.0 * int(t.bio == "Jungle")
    if k == 51: score += 4.0 * int(feeder(i) >= 0) - 0.5 * maxf(0.0, t.flow - 5.0) - 30.0 * int(feeds_wonder(i))
    if k == 25: score += 6.0 * int(inlet_of(i) >= 0)
    if k in [26, 28, 29]: score += 0.7 * t.adj.filter(func(a): return tiles[a].kind == "Mountains").size()
    if k == 27: score += 0.25 * near(i, starts[0] if starts else i)
    if k == 58: score += 1.5 * t.adj.filter(func(a): return tiles[a].kind == "Deep ocean").size()
    if k == 2: score += t.heat + int(t.kind == "Shallow ocean")
    if k == 16: score += 0.5 * t.adj.filter(func(a): return tiles[a].bio == "Jungle").size()
    if k == 21: score += 0.8 * t.adj.filter(func(a): return tiles[a].kind == "Mountains").size()
    if k in [20, 5, 8, 22, 14]: score += 0.4 * t.adj.filter(func(a): return tiles[a].bio == "Desert").size()
    if k == 0: score = -absf(t.p.y - 0.917) + 0.001 * score
    elif earth: score = -target.angle_to(t.p) + 0.018 * int(right) + 4.0 * int(k in [1, 7] and t.river >= 0)
    elif (k in RIVERINE or k == 25) and t.river >= 0: score += 7.0
    else:
     for other in naturals: score -= 3.0 * max(0.0, 1.0 - t.p.angle_to(tiles[other].p) / 0.6)
    if k in FALLS and not earth and t.adj.any(func(a): return tiles[a].river == i and tiles[a].kind not in ["Mountains", "Volcano"]): score += 4.0
    # One river carries one great falls, or the upper would lose its height to the lower.
    if k in FALLS and not earth and shares_river(i):
     if pass_ < 3: continue
     score -= 20.0
    if score <= best: continue
    var group = footprint(k, i, taken)
    # The big ones keep off the slopes of a volcano, whose crater they would smooth away.
    if pass_ < 3 and k in [3, 26, 28, 29, 31, 35, 37, 40, 45, 46] and group.any(func(n): return tiles[n].adj.any(func(a): return tiles[a].kind == "Volcano")): continue
    # Never on ground that another wonder needs in a different dress, unless nothing else is left.
    if group and not earth and clash(k, group, realm):
     if pass_ < 3: continue
     score -= 40.0
     if score <= best: continue
    # Milford is a fjord in a mainland, never an island by itself.
    if group and k in [31, 46] and not earth:
     var shore = {}
     for n in group: for a in tiles[n].adj: if a not in group and not tiles[a].water: shore[a] = true
     if shore.size() < 4:
      if pass_ < 3: continue
      score -= 30.0
      if score <= best: continue
    if group:
     best = score
     area = group
  if area.is_empty(): continue
  naturals.append(area[0])
  if k == 25 and not earth and inlet_of(area[0]) >= 0: tiles[area[0]].inlet = inlet_of(area[0])
  prepare(k, area)
  dress(k, area)
  # Country dressed for one wonder stays its own: `taken` holds how many steps off each tile lies, and
  # the next wonder is set at least two tiles away while there is room.
  if not earth and k != 0:
   for id in area:
    realm[id] = k
    for a in tiles[id].adj:
     realm[a] = k
     taken[a] = mini(taken.get(a, 9), 1)
     for b in tiles[a].adj: taken[b] = mini(taken.get(b, 9), 2)
  for id in area:
   var tile = tiles[id]
   tile.natural = e[1]
   tile.natural_id = k
   tile.wonder_center = area[0]
   taken[id] = 0
   if k == 2:
    tile.kind = "Shallow ocean"
    tile.bio = "Coral reef"
    tile.base = -0.054
   if k == 5:
    tile.bio = "Desert"
    tile.rug = 0.003
   if k == 6: tile.bio = "Forest"
   if k == 7:
    tile.kind = "Hills"
    tile.bio = "Desert"
    tile.base = 0.265
    tile.rug = 0.081
    # The gorge is cut into a plateau, so the country beside it stands as high as its rim.
    for a in tile.adj:
     var o = tiles[a]
     if o.water or o.river >= 0 or o.has("natural_id") or o.kind in ["Mountains", "Volcano"]: continue
     o.base = maxf(o.base, 0.25 if seas(o) == 0 else 0.18)
     # Beyond it the plateau comes down by steps.
     for b in o.adj:
      var far = tiles[b]
      if far.water or far.river >= 0 or far.has("natural_id") or far.kind in ["Mountains", "Volcano"] or seas(far) > 0: continue
      far.base = maxf(far.base, 0.16)
   if k in FALLS and id == area[0] and tile.river >= 0:
    tile.kind = "Hills"
    if tile.bio in WETLANDS or tile.bio in ["Desert"]: tile.bio = SETTING[k][3]
    tile.base = maxf(tile.base, tiles[tile.river].base + 0.145)
   if k == 8:
    tile.bio = "Desert"
    tile.rug = 0.004
   if k in [10, 40, 47] and tile.water:
    if k != 10: tile.kind = "Shallow ocean"
    tile.base = -0.045
    tile.res = ""
    if k == 40: tile.cape = true
    continue
   if k == 10:
    tile.rug = 0.01
    tile.base = clampf(tile.base, 0.04, 0.09)
   if k == 53: tile.bio = "Desert"
   if k in [55, 56]:
    tile.kind = "Plains"
    tile.rug = 0.008
    tile.base = 0.09 if k == 55 else 0.12
    tile.res = ""
    if k == 56:
     # The country about it is one level shelf of limestone, so nothing gives the hole away.
     for a in tile.adj:
      var o = tiles[a]
      if o.water or o.river >= 0 or o.kind not in ["Plains", "Hills"] or o.has("natural_id") or tiles.any(func(q): return q.river == a): continue
      o.base = clampf(o.base, 0.105, 0.125)
      o.rug = minf(o.rug, 0.012)
      if a not in starts: o.kind = "Plains"
   if k in [11, 52]:
    tile.rug = 0.002
    # As high as the country round it, so that the spring does not lie in a pit.
    var high = 0.0
    var land = tile.adj.filter(func(a): return not tiles[a].water and tiles[a].kind not in ["Mountains", "Volcano"])
    for a in land: high += tiles[a].base + (0.05 if tiles[a].kind == "Hills" else 0.0)
    tile.base = maxf(maxf(tile.base, 0.06), high / maxf(1.0, land.size()))
   if k in [5, 8, 10, 11, 13, 14] or k > 15: tile.res = ""
   if k in FALLS and id != area[0]:
    # The gorge runs on through the second tile, far below the plateau.
    tile.kind = "Plains"
    tile.rug = 0.008
    tile.base = clampf(tile.base, 0.045, 0.065)
    if tile.bio in WETLANDS: tile.bio = SETTING[k][3]
   if k == 51:
    tile.kind = "Plains"
    tile.bio = "Marsh"
    tile.form = ""
    tile.rug = 0.002
    tile.base = clampf(tile.base, 0.05, 0.075)
    tile.res = ""
    # Flat country lies all about it, or the water would run off instead of spreading.
    for a in tile.adj:
     var o = tiles[a]
     if o.water or o.has("natural_id") or a in area: continue
     o.base = clampf(o.base, 0.05, 0.085)
     o.rug = minf(o.rug, 0.02)
     if o.kind == "Hills" and a not in starts: o.kind = "Plains"
   if k in [30, 42]:
    tile.kind = "Plains"
    tile.rug = 0.006
    tile.base = clampf(tile.base, 0.05, 0.085)
   if k == 32:
    tile.kind = "Plains"
    tile.rug = 0.012
    tile.base = clampf(tile.base, 0.06, 0.12)
   if k == 53:
    tile.kind = "Plains"
    tile.form = ""
    tile.rug = 0.008
    tile.base = 0.075
    for a in tile.adj:
     var o = tiles[a]
     if o.water or o.has("natural_id"): continue
     o.base = clampf(o.base, 0.06, 0.1)
     o.rug = minf(o.rug, 0.02)
     if o.kind in ["Hills", "Mountains"] and a not in starts: o.kind = "Plains"
   if k == 27:
    for a in tile.adj: if tiles[a].water and tiles[a].kind != "Lake" and a not in area: tiles[a].base = clampf(tiles[a].base, -0.17, -0.09)
   if k in [26, 28, 29, 31, 33, 35, 40, 45, 46, 47, 50]:
    # These stand among their own kind: the range or the coast round them stays as it is.
    tile.kind = "Mountains"
    tile.rug = 0.02
    tile.base = {26: 0.12, 28: 0.17, 29: 0.08, 31: 0.15, 33: 0.075, 35: 0.06, 40: 0.07, 45: 0.15, 46: 0.14, 47: 0.05, 50: 0.1}[k]
   if k == 58:
    # A ring of bright shallows lies all round it, and the ocean floor falls away beyond.
    for a in tile.adj:
     var o = tiles[a]
     if o.kind != "Deep ocean" or a in area or a in starts or o.has("natural_id"): continue
     o.kind = "Shallow ocean"
     o.bio = "Shallow ocean"
     o.base = -0.09
   if k in [27, 38, 41, 43, 44, 49, 54, 58]:
    tile.form = ""
    tile.rug = minf(tile.rug, 0.02)
    tile.kind = "Shallow ocean"
    tile.bio = "Shallow ocean" if id == area[0] else "Seagrass"
    tile.base = -0.05
    tile.res = ""
   if k in [45, 46, 47]:
    # No great range or cone crowds the shore beside them.
    for a in tile.adj:
     var o = tiles[a]
     if o.water or a in starts or o.has("natural_id") or o.adj.any(func(b): return tiles[b].get("natural_id", 0) == 28): continue
     if o.kind in ["Mountains", "Volcano"] and k != 46 or o.kind == "Volcano": o.kind = "Hills" if k != 47 else "Plains"
     if k != 46: o.rug = minf(o.rug, 0.03)
     if k == 45:
      # One plateau, as high behind the cliffs as at their brink.
      o.kind = "Plains"
      o.rug = 0.008
      if o.river < 0: o.base = clampf(o.base, 0.09, 0.125)
   if k == 50 and id == area[0]:
    # It stands in its range: summits behind and to either side of it, and low ground before the wall.
    var ahead = Vector3.DOWN if tile.p.y > 0.0 else Vector3.UP
    for b in area: for a in tiles[b].adj:
     var o = tiles[a]
     if o.water or a in starts or a in area or o.has("natural_id") or taken.get(a, 9) < 1: continue
     var front = (o.p - tiles[b].p).normalized().dot(ahead) > 0.35
     if front and o.kind in ["Mountains", "Volcano"]: o.kind = "Hills"
     elif not front and o.kind in ["Plains", "Hills", "Volcano"] and o.river < 0: o.kind = "Mountains"
     o.rug = minf(o.rug, 0.04) if front else (0.075 if o.kind == "Mountains" else o.rug)
   if k in [16, 9, 4, 36, 39, 48]:
    # One great mountain by itself: the country round it is low enough to show it.
    tile.kind = "Mountains"
    tile.rug = 0.02
    tile.base = 0.1 if k != 16 else maxf(0.12, minf(tile.base, 0.18))
    if k == 39: tile.base = 0.06
    for a in tile.adj:
     var o = tiles[a]
     if o.water or a in starts or o.has("natural_id"): continue
     if o.kind in ["Mountains", "Volcano"]: o.kind = "Hills"
     if k == 4 and o.kind == "Hills" and o.river < 0: o.kind = "Plains"
     o.rug = minf(o.rug, 0.02 if k == 4 else 0.05)
     o.base = clampf(o.base, 0.05, 0.1 if k != 16 else 0.18)
   if k in [17, 18, 19, 20, 22, 23, 34, 37]:
    tile.kind = "Plains"
    tile.rug = 0.008
    tile.base = clampf(tile.base, 0.1 if k in [17, 22, 34] else 0.06, 0.16 if k != 37 else 0.075)
   if k == 21:
    tile.kind = "Plains"
    tile.rug = 0.02
    tile.base = clampf(tile.base, 0.05, 0.09)
    # It comes down from a mountain or two behind it, between slopes that grow lower toward the water.
    var land = tile.adj.filter(func(a): return not tiles[a].water and tiles[a].river < 0 and a not in starts and taken.get(a, 9) > 0 and tiles[a].kind not in ["Volcano", "Mountains"])
    var bay = Vector3.ZERO
    for a in tile.adj: if tiles[a].water: bay += tiles[a].p - tile.p
    land.sort_custom(func(a, b): return (tiles[a].p - tile.p).dot(bay) < (tiles[b].p - tile.p).dot(bay))
    for n in land.size():
     var o = tiles[land[n]]
     o.kind = "Mountains" if n < 2 else "Hills"
     o.rug = maxf(o.rug, 0.1 if n < 2 else 0.06)
     o.base = maxf(o.base, 0.14)
     o.res = ""
   if k in [12, 15]:
    tile.kind = "Shallow ocean"
    tile.bio = "Coral reef" if k == 15 else "Seagrass"
    tile.base = -0.05
    tile.res = ""
   if k == 3:
    tile.kind = "Mountains"
    tile.rug = 0.18
    tile.base = maxf(0.29, tile.base)
    tile.res = ""

 # Whatever lies beside the Grand Canyon, other wonders and the ends of its river too, stands level with its rim.
 # Rivers there keep their beds and run that much deeper in the ground.
 for tile in tiles:
  if tile.get("natural_id", -1) != 7: continue
  for a in tile.adj:
   var o = tiles[a]
   if o.water or o.get("natural_id", -1) == 7 or o.kind == "Volcano" or o.kind == "Mountains" and not o.has("natural_id"): continue
   var up = maxf(o.base, 0.24 if seas(o) == 0 else 0.17)
   if o.river >= 0: o.deep = o.get("deep", 0.0) + up - o.base
   o.base = up

 polar_bands()

# One discovery shared by both circles. Never displace a terrestrial landmark.
var polar_cells = []
func polar_bands():
 polar_cells.clear()
 var origin = -1
 for j in naturals:
  if tiles[j].get("natural_id", -1) == 0: origin = j
 if origin < 0: return
 var limit = sin(deg_to_rad(66.55))
 for j in tiles.size():
  var t = tiles[j]
  if t.get("natural_id", -1) > 0: continue
  var low = false
  var high = false
  for pt in t.corners:
   if absf(pt.y) < limit: low = true
   else: high = true
  if (low and high) or j == origin:
   t.natural_id = 0
   t.natural = NATURALS[0][1]
   t.wonder_center = origin
   polar_cells.append(j)
  elif t.get("natural_id", -1) == 0:
   for field in ["natural", "natural_id", "wonder_center"]: t.erase(field)



const KOPPEN = {1: [0.95, "Jungle"], 2: [0.86, "Jungle"], 3: [0.55, "Savannah"], 4: [0.55, "Savannah"], 5: [0.27, "Grassland"], 6: [0.25, "Grassland"], 7: [0.05, "Desert"], 8: [0.08, "Desert"],
9: [0.7, "Forest/Grassland"], 10: [0.72, "Forest/Grassland"], 11: [0.75, "Forest"], 12: [0.4, "Grassland"], 13: [0.48, "Forest/Grassland"], 14: [0.48, "Forest/Grassland"],
15: [0.62, "Forest/Grassland"], 16: [0.6, "Forest/Grassland"], 17: [0.58, "Forest/Grassland"], 18: [0.58, "Forest/Grassland"], 19: [0.6, "Forest/Grassland"],
20: [0.55, "Taiga"], 21: [0.5, "Taiga"], 22: [0.36, "Grassland"], 23: [0.4, "Forest/Grassland"], 24: [0.45, "Taiga"], 25: [0.42, "Taiga"], 26: [0.55, "Forest/Grassland"],
27: [0.55, "Forest/Grassland"], 28: [0.5, "Taiga"], 29: [0.46, "Taiga"], 30: [0.2, "Ice"], 31: [0.34, "Tundra"]}
## Lakes that must show even where they are smaller than a cell.
const EARTH_LAKES = [[-1.0, 33.0], [-6.5, 29.7], [-12.0, 34.5], [47.7, -87.5], [44.0, -87.0], [44.8, -82.4], [42.2, -81.2], [43.7, -77.9], [53.5, 108.0], [66.0, -121.0],
[61.5, -114.0], [52.5, -97.8], [61.0, 31.5], [-15.9, -69.3], [13.2, 14.2], [46.5, 74.5], [45.0, 59.5], [11.6, -85.4], [42.0, 50.5], [39.0, 51.5], [45.5, 49.5], [38.0, -112.5], [46.5, 17.7], [6.5, -1.5]]
var earth_img: Image
func earth_at(lat, lon):
 if earth_img == null:
  var tex = load("res://art/earth.png")
  earth_img = tex.get_image() if tex else null
  if earth_img and earth_img.is_compressed(): earth_img.decompress()
 if earth_img == null: return Color(0, 0.5, 0)
 var x = int(fposmod((lon + 180.0) / 360.0 * 720.0, 720.0))
 var y = clampi(int((90.0 - lat) / 180.0 * 360.0), 0, 359)
 return earth_img.get_pixel(x, y)

var climate_img: Image
func climate_at(lat, lon):
 if climate_img == null:
  var tex = load("res://art/earth_climate.png")
  climate_img = tex.get_image() if tex else null
  if climate_img and climate_img.is_compressed(): climate_img.decompress()
 if climate_img == null: return Color(0, 0, 0)
 return climate_img.get_pixel(int(fposmod((lon + 180.0) / 360.0 * 720.0, 720.0)), clampi(int((90.0 - lat) / 180.0 * 360.0), 0, 359))

## Walk the grid toward the cell nearest v, starting from a nearby cell. Much faster than nearest().
func nearest_from(v, start):
 var id = start
 while true:
  var best = tiles[id].p.dot(v)
  var nxt = id
  for a in tiles[id].adj:
   var d = tiles[a].p.dot(v)
   if d > best:
    best = d
    nxt = a
  if nxt == id: return id
  id = nxt

## Cells under a lat/lon polyline, in order, one sample per third of a cell.
func trace(points):
 var out = []
 var id = nearest(from_latlon(points[0][0], points[0][1]))
 for k in points.size() - 1:
  var a = from_latlon(points[k][0], points[k][1])
  var b = from_latlon(points[k + 1][0], points[k + 1][1])
  var steps = maxi(2, int(a.angle_to(b) / (spacing * 0.3)))
  for j in steps + 1:
   id = nearest_from(a.slerp(b, float(j) / steps), id)
   if out.is_empty() or out.back() != id: out.append(id)
 return out

func latlon(v):
 return [rad_to_deg(asin(clamp(v.y, -1.0, 1.0))), rad_to_deg(atan2(v.x, v.z))]

func from_latlon(lat, lon):
 var a = deg_to_rad(lat)
 var o = deg_to_rad(lon)
 return Vector3(cos(a) * sin(o), sin(a), cos(a) * cos(o))

var lakes = {}
var home_cells = {}
func terra(e, volcanic, boundary):
 var share = PackedFloat32Array()
 share.resize(tiles.size())
 lakes.clear()
 var homes = {}
 home_cells = homes
 for h in opts.get("homes", []) + opts.get("sites", []): homes[nearest(from_latlon(h[0], h[1]))] = true
 for i in tiles.size():
  var t = tiles[i]
  var land = 0.0
  var elev = 0.0
  var geo = 0
  var lake = 0.0
  var green = 0.0
  var zones = {}
  var u = t.p.cross(Vector3.UP if abs(t.p.y) < 0.99 else Vector3.RIGHT).normalized()
  var w = t.p.cross(u)
  var pts = [t.p]
  for k in 6:
   var a = TAU * k / 6.0
   pts.append((t.p + (u * cos(a) + w * sin(a)) * spacing * 0.38).normalized())
  for q in pts:
   var ll = latlon(q)
   var c = earth_at(ll[0], ll[1])
   land += c.r
   elev += c.g * 2.0 - 1.0
   geo |= int(round(c.b * 255.0 / 30.0))
   var cl = climate_at(ll[0], ll[1])
   var z = int(round(cl.r * 255.0 / 7.0))
   if z >= 1 and z <= 31: zones[z] = zones.get(z, 0) + 1
   lake += cl.g
   green += cl.b
  land /= pts.size()
  elev /= pts.size()
  lake /= pts.size()
  var top = 0
  for z in zones: if top == 0 or zones[z] > zones[top]: top = z
  if top == 0 and asin(t.p.y) < -1.0: top = 30
  t.kg = top
  t.green = green / pts.size()
  share[i] = land
  if land >= 0.45 and elev < 0.02: elev = 0.03
  if land < 0.45 and elev >= 0.0: elev = -0.03
  if land < 0.45 and lake >= 0.3 and lake >= land * 0.6:
   lakes[i] = true
   elev = -0.03
  e[i] = elev + detail.get_noise_3dv(t.p) * 0.015
  volcanic[i] = geo & 1 != 0
  boundary[i] = 1 if geo & 2 else 6
 Earth.shape(self, e, lakes, share)
 # Islands too small for this map can be drawn larger than life: [latitude, longitude, radius in tiles].
 for h in opts.get("isles", []): for j in rings(nearest(from_latlon(h[0], h[1])), int(h[2])): e[j] = maxf(e[j], 0.06)
 for id in homes: if e[id] > 0.0: e[id] = maxf(e[id], 0.05)
 # A people whose homeland the survey shows as a peak lives in the high valleys below it.
 if opts.has("homes"):
  for id in Heritage.home_cells(tiles.size(), opts.get("start_civs", [])):
   homes[id] = true
   if e[id] > 0.0 and not lakes.has(id): e[id] = clampf(e[id], 0.05, 0.22)
   volcanic[id] = false
 Earth.raise(self, e, lakes, homes)

## The dry, open cell nearest to a place, on whatever shore is closest.
func home_tile(h):
 var at = from_latlon(h[0], h[1])
 var id = nearest(at)
 var best = -1
 var bd = -2.0
 for j in rings(id, 3):
  var t = tiles[j]
  if t.water or t.kind in ["Mountains", "Volcano"] or t.bio == "Ice" or heritage.get("cells", {}).has(j): continue
  var d = tiles[j].p.dot(at)
  if d > bd:
   bd = d
   best = j
 return best

func alien(kind):
 if kind == "gas": return cloud_deck()
 var bands = ALIEN.get(kind, ALIEN.moon)
 var by_e = range(tiles.size())
 by_e.sort_custom(func(a, b): return tiles[a].e < tiles[b].e)
 for k in by_e.size():
  var t = tiles[by_e[k]]
  t.bio = bands[mini(2, k * 3 / by_e.size())]
  t.res = ""
  t.improvement = ""
  t.form = ""
  if kind == "rust" and abs(t.p.y) > 0.88: t.bio = "Ice sheet"
  t.heat = (0.05 if kind == "ice" else (t.heat if kind == "rust" else 0.6))
  if kind == "ember": t.heat = 1.0
 if kind in ["moon", "rust", "ice"]:
  for c in 26 + rand.randi() % 20:
   var id = rand.randi() % tiles.size()
   var radius = rand.randi_range(0, 2)
   var depth = rand.randf_range(0.05, 0.14)
   var reach = rings(id, radius + 1)
   for j in reach:
    if reach[j] <= radius: tiles[j].base -= depth * (1.0 - 0.3 * reach[j])
    else: tiles[j].base += depth * 0.45
 var level = opts.get("terra", 0)
 if level > 0:
  for k in by_e.size():
   var f = float(k) / by_e.size()
   var t = tiles[by_e[k]]
   if f < 0.12 * level: t.bio = "Forest" if level >= 3 and f < 0.12 else ("Grassland" if level >= 2 and f < 0.2 else "Tundra")
   if f < 0.3 * level: t.heat = max(t.heat, 0.3 + 0.1 * level)
 for t in tiles: t.rug = max(t.rug, 0.03)

## Rebuild derived values after tiles come back from a save.
func restore():
 _arch.clear()
 for cache in [_marks, _facets, _forms, _skirt, _gorges, _lone]: cache.clear()
 clear_courses()
 naturals.clear()
 for i in tiles.size():
  if tiles[i].has("natural") and tiles[i].get("wonder_center", i) == i: naturals.append(i)
 polar_bands()

 for t in tiles:
  # Older saves had two more kinds of country.
  if t.bio == "Steppe": t.bio = "Grassland"
  if t.bio == "Monsoon forest": t.bio = "Jungle"
 var total = 0.0
 for t in tiles: total += t.p.distance_to(tiles[t.adj[0]].p)
 spacing = total / max(1, tiles.size())
 grain()
 assign_coasts()

## Crops colour the ground only where a farm or plantation has been built.
const STAND = {"Wheat": Color("c9a03c"), "Barley": Color("bfa858"), "Rice": Color("7fae45"), "Corn": Color("7f963a"), "Cotton": Color("b9b48c"), "Sugar": Color("86a848"), "Potatoes": Color("5f7a38"), "Tea": Color("3f7a34"), "Salt": Color("e6dfd2")}
## Bends a finished map to the climates of another world. Where there are two, each holds its own reaches of the land.
const REIGN = {"Desert": ["Desert", "Desert", "Desert", "Savannah"], "Ice": ["Tundra", "Ice", "Ice", "Taiga"], "Swamp": ["Grassland", "Marsh", "Swamp", "Bog"], "Volcanic": ["Desert", "Savannah", "Grassland", "Forest"],
 "Forest": ["Grassland", "Forest", "Forest", "Taiga"], "Jungle": ["Savannah", "Jungle", "Jungle", "Swamp"], "Savannah": ["Desert", "Savannah", "Savannah", "Grassland"], "Tundra": ["Tundra", "Tundra", "Taiga", "Bog"]}
func reign(climes):
 var split = noise(1.3, 977, 2)
 var land = range(tiles.size()).filter(func(i): return not tiles[i].water)
 land.sort_custom(func(a, b): return tiles[a].wet < tiles[b].wet)
 for k in land.size():
  var t = tiles[land[k]]
  var c = climes[0] if climes.size() < 2 or split.get_noise_3dv(t.p) > 0.0 else climes[1]
  if not REIGN.has(c): continue
  # The poles keep their ice unless the whole world is hot.
  if t.bio in ["Ice", "Ice sheet"] and c not in ["Desert", "Volcanic", "Jungle"]: continue
  t.bio = REIGN[c][mini(3, int(4.0 * k / land.size()))]
  if c == "Volcanic" and t.kind == "Mountains" and hash([land[k], world_seed]) % 3 == 0: t.kind = "Volcano"
  keep_rules(land[k])

## A giant has no ground: its face is a deck of clouds in bands from pole to pole, flat enough for cities to float over.
const STORM = "Great storm"
## Where the great storms of a giant stand, as [middle, width], and how far its bands wander, for the look of the clouds.
var whirls = []
var wander = null
func cloud_deck():
 var wave = noise(2.2, 4417, 2)
 var boil = noise(6.0, 9127, 3)
 # A few great storms, each a raised whirl of cloud over the deck round it.
 var storms = []
 whirls = storms
 wander = wave
 for k in 3 + rand.randi() % 3: storms.append([tiles[rand.randi() % tiles.size()].p, rand.randf_range(0.12, 0.3)])
 for i in tiles.size():
  var t = tiles[i]
  # The bands of art/giant.gdshader, without their curls.
  var y = asin(clampf(t.p.y, -1.0, 1.0)) + wave.get_noise_3dv(t.p) * 0.05
  var zone = clampf(0.5 + 1.5 * (0.27 * sin(y * 13.0 + 0.6) + 0.17 * sin(y * 23.7 + 2.1) + 0.1 * sin(y * 47.0)), 0.0, 1.0)
  t.water = false
  t.kind = "Plains"
  t.bio = "Frost" if zone > 0.42 else "Ice sheet"
  t.deck = "Cloud deck"
  # The bright zones stand high and the dark belts lie low, with towers of cloud boiling up along their edges.
  var lift = 0.03 + 0.06 * zone + 0.035 * absf(boil.get_noise_3dv(t.p))
  for e in storms:
   var d = t.p.distance_to(e[0])
   if d < e[1]: t.deck = STORM
   if d < e[1]: lift += 0.09 * (1.0 - d / e[1]) * (1.0 - d / e[1])
  t.base = lift
  t.rug = 0.0
  t.res = ""
  t.improvement = ""
  t.form = ""
  t.river = -1
  t.heat = 0.5
  t.wet = 0.5

## The rules of the land hold however a world is changed: wetlands, oases and estuaries lie only on flat ground,
## mangroves only where the sea touches, and an oasis only in the desert.
const FLAT_ONLY = {"Swamp": "Forest", "Marsh": "Grassland", "Bog": "Taiga", "Mangroves": "Jungle", "Wetland": "Grassland", "Oasis": "Desert", "Estuary": "Grassland"}
func keep_rules(i):
 var t = tiles[i]
 if t.water: return
 if FLAT_ONLY.has(t.bio) and t.kind != "Plains": t.bio = FLAT_ONLY[t.bio]
 if t.bio == "Mangroves" and not t.adj.any(func(a): return tiles[a].water): t.bio = "Swamp"
 if t.bio == "Volcano" and t.kind != "Volcano": t.bio = "Desert"
 if t.kind == "Volcano" and t.bio in WETLANDS: t.bio = "Desert"

## A living world of another star brings its own colours, one for each kind of country.
var palette = {}
## What lives on a world of another star, as src/aliens.gd describes it. Empty at home.
var wild = {}:
 set(v):
  wild = v
  if wild.is_empty(): return
  weft = noise(1.0 / (spacing * [1.0, 0.24, 1.0, 1.0, 0.5, 0.7, 1.0, 0.4, 0.36, 1.0][wild.ground]), 1301, 1)
  weft.noise_type = FastNoiseLite.TYPE_CELLULAR
  weft.fractal_type = FastNoiseLite.FRACTAL_NONE
  weft.cellular_return_type = {1: FastNoiseLite.RETURN_CELL_VALUE, 8: FastNoiseLite.RETURN_DISTANCE2_SUB}.get(wild.ground, FastNoiseLite.RETURN_DISTANCE)
var weft: FastNoiseLite
## The natural wonders of a world of another star, as {tile: which of Marvels.ALL}.
var marvels = {}

## The ground under a wonder of nature is levelled first and then raised, hollowed or broken open for it.
func marvel_ground(v: Vector3, h: float, near: PackedInt32Array) -> float:
 for id: int in near:
  if not marvels.has(id): continue
  var d: float = v.distance_to(tiles[id].p) / spacing + 0.05 * detail.get_noise_3dv(v * 3.0)
  if d > 0.75: continue
  var foot: float = maxf(0.05, tiles[id].base)
  h = lerpf(h, foot, 1.0 - smoothstep(0.42, 0.72, d))
  match Marvels.ALL[marvels[id]][1]:
   "rise": h += 0.07 * (1.0 - smoothstep(0.1, 0.6, d))
   "bowl": h += 0.045 * smoothstep(0.62, 0.45, d) - 0.075 * (1.0 - smoothstep(0.18, 0.45, d))
   "crater": h += 0.13 * exp(-pow((d - 0.4) / 0.11, 2.0)) + 0.02 * (1.0 - smoothstep(0.2, 0.34, d))
 return h

## The lie of ground that is made of something else than ours, by the numbers of Aliens.GROUNDS. Low swells and steps only:
## the hills, coasts and rivers are the work of the same forces as at home.
func weave_ground(v: Vector3, h: float) -> float:
 var k: float = smoothstep(0.03, 0.075, h)
 if k <= 0.0: return h
 match wild.ground:
  1: h += k * (0.013 + 0.014 * weft.get_noise_3dv(v))
  2:
   var f: float = h / 0.045 + 0.35 * detail.get_noise_3dv(v * 0.8)
   h = lerpf(h, h + 0.045 * (floorf(f) + smoothstep(0.55, 0.95, f - floorf(f)) - f), 0.9 * k)
  3: h -= k * 0.02 * (1.0 - smoothstep(0.0, 0.09, absf(detail.get_noise_3dv(v * 0.9))))
  4:
   var x: float = weft.get_noise_3dv(v) + 1.0
   h += k * 0.03 * exp(-pow((x - 0.62) / 0.13, 2.0))
  5: h += k * 0.014 * (1.0 - clampf(weft.get_noise_3dv(v) + 1.0, 0.0, 1.0))
  6:
   var x: float = v.dot(Vector3(0.72, 0.4, -0.56)) / spacing * 11.0 + 5.0 * detail.get_noise_3dv(v * 0.6)
   h += k * 0.017 * (1.0 - absf(sin(x)))
  7:
   var x: float = clampf(weft.get_noise_3dv(v) + 1.0, 0.0, 1.0)
   h += k * 0.032 * sqrt(1.0 - x * x)
  8: h += k * 0.03 * clampf(weft.get_noise_3dv(v) + 1.0, 0.0, 1.0)
  9: h += k * 0.012 * sin(ridges.get_noise_3dv(v * 0.7) * 14.0)
 return h
func color(t):
 if palette: return palette.get(t.kind if t.kind in ["Mountains", "Volcano"] else t.bio, palette.get("Grassland")) if not t.water else palette.Sea.lerp(palette.Shoal, float(t.kind == "Shallow ocean"))
 var base = ground_color(t)
 if t.improvement in ["Farm", "Plantation"] and STAND.has(t.res) and not t.water and not t.has("natural_id"): return base.lerp(STAND[t.res], 0.45)
 return base

func ground_color(t):
 match t.get("natural_id", -1):
  2: return Color("40c9b6")
  3: return Color("b3c1ce")
  4: return Color("83838a")
  5: return Color("d9ded2")
  6: return Color("255235")
  7: return Color("af6944")
  8, 14: return Color("bd6a41")
  9: return Color("6b6462")
  11: return Color("cfc4ae")
  15: return Color("40c9b6")
  18: return Color("d8d2c2")
  20, 22: return Color("c99a66")
  21: return Color("b9cdd8")
  34: return Color("5f6a55")
  36: return Color("3b3634")
  37: return Color("7a5530")
  41: return Color("6f9a4a")
  43: return Color("a98f4c")
  44: return Color("3f7a3a")
  54: return Color("6c7f4c")
  58: return Color(PALETTE.Jungle)
  55: return Color("8a6d4c")
  56: return Color("2fa9a0")
  57: return Color("f2a9c4")
  45: return Color("6f8f45")
  46: return Color("4d6a58")
  47: return Color("c79a68")
  48: return Color("7d7466")
  50: return Color("a39a8c")
  51: return Color("6f8a3c")
  52: return Color("d8d0c0")
  53: return Color("c9ad82")
  49: return Color("4a4a42")
  38: return Color("b9a582")
  39: return Color("6d6257")
  40: return Color("8d8a7c")
 if t.bio == "Desert" and t.river >= 0: return Color(PALETTE.get(t.bio, "808080")).darkened(0.05)
 return Color(PALETTE.get(t.bio, "808080"))

## Continuous surface height (world units above the sea sphere), blended color and river presence
## at unit direction v inside cell c. Pure in v, so shared mesh vertices agree across cells.
const MIRES = ["Swamp", "Bog", "Marsh"]
const SOGGY = ["Swamp", "Bog", "Marsh", "Wetland", "Mangroves"]
const Geology = preload("res://src/geology.gd")
# Render-only uplift. Keep movement costs, save data and world generation stable.
## The meeting of land and sea. The share of sea at a point, bent by coarse and fine noise, gives
## one wandering waterline with bays, headlands and coves that pays no heed to the cells.
## Along it the ground either shelves away as a beach or stands up as a cliff on its own scree.
static func smin(a: float, b: float, k: float) -> float:
 var x: float = clampf(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
 return lerpf(b, a, x) - k * x * (1.0 - x)

const BEACH = 0.13
## How far inland a point lies, in shares of a cell: above zero is land. Bays and headlands are broad,
## and the bends die away on either side, so no pond or islet is left behind the shore.
## `even` smooths the shore: 1 is the long clean wall of the White Cliffs.
func shore_line(v: Vector3, sea: float, even: float = 0.0) -> float:
 var bend: float = lerpf(0.36, 0.16, even) * detail.get_noise_3dv(v * 1.6) + 0.1 * (1.0 - even) * detail.get_noise_3dv(v * 4.7)
 return 0.5 - sea + bend * minf(1.0, 5.0 * sea * (1.0 - sea))

## The country rises gently toward the brink and simply stops there. `inland` is the distance behind the waterline.
func sea_wall(h: float, v: Vector3, inland: float, tall: float, even: float = 0.0) -> float:
 # Cliff: the brink is never higher
 # than the slope that leads up to it, so no lip or wall stands along the shore.
 var rough: float = 1.0 - 0.94 * even
 var rib: float = 0.5 + 0.5 * rough * detail.get_noise_3dv(v * 5.2)
 var joint: float = 0.5 + 0.5 * rough * detail.get_noise_3dv(v * 13.0 + Vector3(3.1, 0.7, 1.9))
 var face: float = inland + 0.07 * (rib - 0.5) + 0.02 * (joint - 0.5)
 # High ground comes down toward the sea before it breaks off.
 # Common cliffs keep below the great walls that are wonders.
 var stand: float = lerpf(0.74, 1.0, even)
 # The turf above the white walls runs level to the brink, so nothing holds it down there.
 var ceiling: float = (0.125 + 0.08 * tall + 0.045 * rib) * stand + 0.5 * smoothstep(0.0, 0.62, inland) + 0.5 * even
 var crown: float = smin(maxf(h, 0.05 + 0.03 * tall) + (0.06 + 0.05 * tall) * stand * (1.0 - smoothstep(0.0, 0.5, inland)) * (1.0 - 0.8 * even), ceiling, 0.05)
 var foot: float = minf(h, -0.02) * smoothstep(0.05, 0.32, -inland) - 0.014
 var up: float = smoothstep(lerpf(-0.03, -0.012, even), lerpf(0.06, 0.046, even), face)
 # Beds dip a little along the coast, so ledges run at a slant.
 var ledge: float = up * 3.0 + 0.4 * detail.get_noise_3dv(v * 4.0) * up * (1.0 - up) * 4.0
 up = lerpf(up, clampf((floor(ledge) + smoothstep(0.25, 0.9, fposmod(ledge, 1.0))) / 3.0, 0.0, 1.0), 0.45 * rough)
 var scree: float = 0.03 * smoothstep(-0.14, -0.01, face) * (1.0 - up) * (0.4 + 0.8 * joint)
 var cliff: float = lerpf(foot, crown, up) + scree
 var stack: float = smoothstep(0.16, 0.4, detail.get_noise_3dv(v * 3.6 + Vector3(9.0, 2.0, 5.0))) * smoothstep(-0.32, -0.2, inland) * (1.0 - smoothstep(-0.12, -0.05, inland)) * (1.0 - even)
 cliff = lerpf(cliff, 0.03 + 0.03 * rib, stack)
 return cliff

## `tall` is how surely the shore is a cliff; the surest ones stand highest.
func shoreline(h: float, v: Vector3, sea: float, steep: float, tall: float = 0.0, even: float = 0.0) -> float:
 var inland: float = shore_line(v, sea, even)
 # Beach: a definite waterline. The sand rises steadily away from it on one side and falls steadily on
 # the other, so there are no hollows for the sea to fill and no shoals to break the line.
 var beach: float = 0.0
 if inland > 0.0: beach = lerpf(0.003 + BEACH * inland, maxf(h, 0.024), smoothstep(0.05, 0.4, inland))
 else: beach = lerpf(0.003 + 0.17 * inland, minf(h, -0.03), smoothstep(0.06, 0.4, -inland))
 var cliff: float = sea_wall(h, v, inland, tall, even)
 var out: float = lerpf(beach, cliff, smoothstep(0.36, 0.64, steep))
 return lerpf(h, out, smoothstep(0.004, 0.07, sea) * (1.0 - smoothstep(0.93, 0.996, sea)))

## A lone island and the sea floor around it are one shape, worked out the same way on its own tile and
## on every tile beside it: a low crown, a beach or a cliff on each side, and a shelf that slopes away evenly into the deep.
func islets(h, raw, v, cell, c):
 for k in cell.adj.size() + 1:
  var id = c if k == 0 else cell.adj[k - 1]
  if not tiles[id].get("islet", false): continue
  var d = v.distance_to(tiles[id].p) / spacing
  if d > 1.0: continue
  # Bays and points at two scales, so no two islands are the same round button.
  var r = d + 0.17 * detail.get_noise_3dv(v * 1.9 + Vector3(1.3, 4.1, 2.2)) + 0.07 * detail.get_noise_3dv(v * 6.1)
  var inland = 0.43 - r
  var ring: Array = walls.get(id, [])
  var shape
  if inland > 0.0: shape = lerpf(0.003 + 0.1 * inland, maxf(raw, 0.034) + 0.025, smoothstep(0.03, 0.24, inland))
  else: shape = lerpf(0.003 + 0.16 * inland, minf(raw, -0.03), smoothstep(0.05, 0.42, -inland))
  # Each edge of the island is a cliff or a beach of its own.
  if 1.0 in ring:
   # The high ground behind the cliffs comes down to the beaches in one long slope.
   if inland > 0.0: shape = lerpf(0.003 + 0.12 * inland, maxf(raw, 0.13), clampf((inland - 0.03) / 0.27, 0.0, 1.0))
   var out: Vector3 = (v - tiles[id].p) / (spacing * maxf(d, 0.12))
   var steep: float = 0.0
   var sum: float = 0.0
   # Sharp at the water, where each edge has its own say, and soft on the land behind.
   var grip: float = lerpf(12.0, 4.0, smoothstep(0.02, 0.16, inland))
   for j: int in ring.size():
    var g: float = exp(-grip * out.distance_squared_to((tiles[tiles[id].adj[j]].p - tiles[id].p).normalized()))
    steep += g * ring[j]
    sum += g
   steep = smoothstep(0.25, 0.75, steep / maxf(sum, 0.000001))
   # No higher than the cliffs of the mainland, unless the island itself is.
   shape = lerpf(shape, smin(sea_wall(maxf(raw, 0.13), v, inland, 1.0), maxf(raw, 0.168), 0.01), steep)
  h = lerpf(shape, h, smoothstep(0.66, 0.98, d))
 return h

## Tiles whose ground people have reshaped, and how. Filled in by the townscape as works go up.
const Earthworks = preload("res://src/earthworks.gd")
var carve = {}
## Towns whose ground is worn smoother, by the tiles they reach.
const Easing = preload("res://src/easing.gd")
var worn = {}
func landscape(v: Vector3, c: int):
 var s = sample(v, c, true)
 if worn.has(c): for f in worn[c]: s[0] = Easing.ease_(self, f, v, s[0])
 return Earthworks.shape(self, carve[c], v, c, s) if carve.has(c) else s

## What a point needs to know about its cell and the ones around it. Thousands of points are asked for in the
## same few cells, so this is gathered once and kept until the next frame, or until something calls fresh().
const LOOK_ABYSS = 1
const LOOK_COAST = 2
const LOOK_HILL = 4
const LOOK_MOUNT = 8
const LOOK_LAKE = 16
const LOOK_ICE = 32
const LOOK_MIRE = 64
const LOOK_SOG = 128
const LOOK_CLIFF = 256
const LOOK_VOLCANO = 1024
const LOOK_CAP = 2048
## Land under an ice cap: a thick sheet lies over the ground and whatever grew there. Peaks stand out of it.
static func capped(t): return t.bio == "Ice" and not t.water and t.kind in ["Plains", "Hills"] and t.get("natural_id", 0) <= 0
const LOOK_HIGH = 4 + 8 + 1024
class Look:
 var ids = PackedInt32Array()
 var at = PackedVector3Array()
 var ground = PackedFloat64Array()
 var rug = PackedFloat64Array()
 var heat = PackedFloat64Array()
 var col = PackedColorArray()
 var rock = PackedVector4Array()
 var what = PackedInt32Array()
 var any = 0
 var streams = []
 var islets = false
 var chalk = false
 var springs = []
 var stature = PackedFloat64Array()
 var landings = PackedVector3Array()
var _looks = {}
var _look_frame = -1
func fresh(): _looks.clear()

func look(c: int, visual: bool) -> Look:
 var cell: Dictionary = tiles[c]
 var out = Look.new()
 var all: Array = [c]
 all.append_array(cell.adj)
 for id: int in all:
  var t: Dictionary = tiles[id]
  var land: String = t.kind
  var bio: String = t.bio
  var ground = footing(t) if visual else t.get("base", t.height)
  if visual and t.get("oasis", false):
   ground = oasis_ground(t)
   # A wonder next door keeps its own shape.
   var guard = PackedVector3Array()
   for a in t.adj: if tiles[a].get("natural_id", 0) > 0: guard.append(tiles[a].p)
   out.springs.append([t.p, oasis_level(t), guard])
  var what = 0
  match land:
   "Deep ocean": what = LOOK_ABYSS
   "Shallow ocean": what = LOOK_COAST
   "Hills": what = LOOK_HILL
   "Mountains": what = LOOK_MOUNT
   "Lake": what = LOOK_LAKE
   "Volcano": what = LOOK_VOLCANO
  if bio == "Sea ice": what |= LOOK_ICE
  elif visual and capped(t): what |= LOOK_CAP
  if bio in MIRES and not t.water: what |= LOOK_MIRE
  if bio in SOGGY: what |= LOOK_SOG
  if t.get("cliff", false): what |= LOOK_CLIFF
  if t.has("haven") and not t.get("islet", false): out.landings.append((t.p + tiles[t.haven].p).normalized())
  out.ids.append(id)
  out.at.append(t.p)
  out.ground.append(ground)
  out.rug.append(t.get("rug", 0.02))
  out.heat.append(t.heat)
  out.col.append(color(t))
  out.rock.append(Geology.profile(t) if visual else Vector4.ZERO)
  out.what.append(what)
  # Hills right behind a real beach are low ones.
  var stature: float = 1.0
  if visual and shores.size() and shores[id] < 0.0 and land == "Hills" and t.adj.any(func(a): return tiles[a].water and tiles[a].kind != "Lake"): stature = lerpf(1.0, 0.35, -shores[id])
  out.stature.append(stature)
  out.any |= what
  if t.get("islet", false): out.islets = true
  if t.get("natural_id", -1) in [17, 34]: out.chalk = true
  if t.river >= 0 and land != "Mountains" and land != "Volcano":
   var ab: Vector3 = tiles[t.river].p - t.p
   out.streams.append([id, t, ab, river_course(id, t, t.p, ab, ab.cross(t.p).normalized()), rises(id)])
 return out

## Whether a river has its spring here, and does not come out of a lake or go over a great fall.
func rises(id): return river_stem(id) < 0 and not tiles[id].has("inlet") and not tiles[id].get("falls", false) and tiles[id].get("natural_id", 0) <= 0

## The great ice on land: a slab with a broken front that stands like a wall over the country before it, a slow swell on top,
## crevasses behind the front, and blocks that have come away and lie at its foot. `own` is the share of ice-covered land about
## this point, `all` the same with the sea ice, which the sheet runs on into.
const CAP_THICK = 0.15
func ice_cap(h: float, floor_: float, v: Vector3, own: float, all: float, peaks: float, dye: Array) -> float:
 var n: float = detail.get_noise_3dv(v * 7.0)
 # The front stands a little inside the last tiles, so that it winds about and does not follow their sides.
 var m: float = all + 0.17 * n + 0.1 * detail.get_noise_3dv(v * 17.0) + 0.03 * detail.get_noise_3dv(v * 41.0)
 var sheet: float = smoothstep(0.6, 0.645, m)
 var deep_in: float = smoothstep(0.64, 1.0, m)
 # Long cracks, close together by the front and rare farther in.
 var crack: float = 1.0 - smoothstep(0.0, 0.055, absf(detail.get_noise_3dv(v * 10.0 + Vector3(4.0, 1.0, 7.0))))
 crack = maxf(crack, 0.7 * (1.0 - smoothstep(0.0, 0.05, absf(detail.get_noise_3dv(v * 21.0 + Vector3(2.0, 9.0, 3.0))))))
 var swell: float = 0.035 * detail.get_noise_3dv(v * 3.1) + 0.01 * absf(detail.get_noise_3dv(v * 26.0))
 var top: float = lerpf(maxf(h, floor_), floor_, 0.7) + CAP_THICK * (0.62 + 0.5 * deep_in) + swell - 0.032 * crack * (1.0 - 0.75 * deep_in)
 # It thins out on the flanks of mountains.
 top -= 0.1 * smoothstep(0.15, 0.5, peaks)
 var out: float = lerpf(h, maxf(top, h + 0.012), sheet)
 var block: float = smoothstep(0.17, 0.26, detail.get_noise_3dv(v * 33.0)) * smoothstep(0.44, 0.56, m) * (1.0 - sheet) * smoothstep(0.0, 0.1, own)
 out = lerpf(out, maxf(out, floor_ + 0.045 + 0.03 * detail.get_noise_3dv(v * 24.0)), block)
 dye[0] = maxf(dye[0], 1.3 * maxf(sheet, block))
 return out

func sample(v: Vector3, c: int, visual: bool = false):
 var facies = Vector4.ZERO
 if detail == null: grain()
 var r2: float = spacing * spacing * 1.08
 var hsum: float = 0.0
 var rug: float = 0.0
 var wsum: float = 0.0
 var col = Color(0, 0, 0, 0)
 var cone: float = 0.0
 var summit: float = 0.0
 var vent: float = 0.0
 var summit_keep: float = 0.0
 var heat: float = 0.0
 var abyss: float = 0.0
 var coast: float = 0.0
 var cell: Dictionary = tiles[c]
 var hillw: float = 0.0
 var mountw: float = 0.0
 var lakew: float = 0.0
 var lake_col = Color(0, 0, 0, 0)
 var lake_rock = Vector4.ZERO
 var icew: float = 0.0
 var capw: float = 0.0
 var wetw: float = 0.0
 var sogw: float = 0.0
 var cliffw: float = 0.0
 # Ice, chalk, red rock and lava; then how firmly a wonder holds its ground against a river's valley,
 # and how far it has let the sea in.
 var dye = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
 var worn: float = 0.0
 var karst: float = 0.0
 var butte: float = 0.0
 var verdure: float = 0.0
 var about: Look
 if visual:
  var now: int = Engine.get_process_frames()
  if now != _look_frame:
   _looks.clear()
   _look_frame = now
  about = _looks.get(c)
  if about == null:
   about = look(c, true)
   _looks[c] = about
 else: about = look(c, false)
 var near_ids: PackedInt32Array = about.ids
 var near_at: PackedVector3Array = about.at
 var near_what: PackedInt32Array = about.what
 var near_ground: PackedFloat64Array = about.ground
 var near_rug: PackedFloat64Array = about.rug
 var near_heat: PackedFloat64Array = about.heat
 var near_col: PackedColorArray = about.col
 var near_rock: PackedVector4Array = about.rock
 for k: int in near_ids.size():
  var d2: float = v.distance_squared_to(near_at[k])
  if d2 >= r2: continue
  var wgt: float = 1.0 - d2 / r2
  wgt *= wgt
  hsum += near_ground[k] * wgt
  rug += near_rug[k] * wgt
  col += near_col[k] * wgt
  if visual: facies += near_rock[k] * wgt
  heat += near_heat[k] * wgt
  wsum += wgt
  var what: int = near_what[k]
  if what == 0: continue
  if what & LOOK_ABYSS: abyss += wgt
  elif what & LOOK_COAST: coast += wgt
  elif what & LOOK_HILL: hillw += wgt
  elif what & LOOK_MOUNT: mountw += wgt
  elif what & LOOK_LAKE:
   lakew += wgt
   lake_col += near_col[k] * wgt
   lake_rock += near_rock[k] * wgt
  if what & LOOK_ICE: icew += wgt
  if what & LOOK_CAP: capw += wgt
  if what & LOOK_MIRE: wetw += wgt
  if what & LOOK_SOG: sogw += wgt
  if what & LOOK_CLIFF: cliffw += wgt
  if what & (LOOK_MOUNT | LOOK_VOLCANO) and d2 < spacing * spacing * 0.36:
   var id: int = near_ids[k]
   var t: Dictionary = tiles[id]
   var d = sqrt(d2) / spacing
   # Peaks reach the same heights however finely the planet is divided.
   var scale: float = seaside(id) if visual else 1.0
   if t.kind != "Volcano": worn += (1.0 - scale) * wgt
   var along: Vector3 = v - t.p
   var east: Vector3 = t.p.cross(Vector3.UP).normalized()
   var phase: float = atan2(along.dot(east), along.dot(east.cross(t.p))) + float(id % 17)
   var fold: float = absf(sin(phase * 3.0 + d * 2.8) + 0.38 * sin(phase * 7.0 - d * 5.0))
   if t.kind == "Volcano":


    var hv: float = fmod(float(id) * 0.7548776, 1.0)
    var hv2: float = fmod(float(id) * 0.5698403 + 0.3, 1.0)
    var radius: float = d * (1.0 + 0.066 * sin(phase * 5.0) + 0.035 * sin(phase * 9.0) + 0.05 * sin(phase * 2.0 + hv * 6.0))
    var crater: float = 0.132 * (0.8 + 0.6 * hv2)
    var flank: float = pow(maxf(0.0, 1.0 - maxf(0.0, radius - crater) / (0.43 + 0.1 * hv)), 1.15 + 0.6 * hv2)
    var bowl: float = (0.135 + 0.07 * hv2) * (1.0 - smoothstep(crater * 0.47, crater, radius))
    cone += scale * (flank * ((0.34 + 0.16 * hv) + 0.028 * fold) - bowl)
    vent = maxf(vent, 1.0 - smoothstep(0.11, 0.38, d))
    summit_keep = maxf(summit_keep, 1.0 - smoothstep(0.28, 0.46, d))
   else:
    summit += scale * massif(v, t, id, d, fold, along, east)
 if visual and mountw > 0.0: summit = join_range(summit, v, cell, c, mountw / maxf(wsum, 0.0001))
 if wsum <= 0.0: return [cell.get("base", 0.0), color(cell), 0.0, cell.heat, Vector4.ZERO]
 var h: float = hsum / wsum
 rug /= wsum
 var ridge: float = 1.0 - absf(ridges.get_noise_3dv(v))
 h += (ridge * ridge - 0.35) * rug * 1.6 + detail.get_noise_3dv(v) * (0.007 + rug * 0.27)
	# Mountains get sharp crests and gullies from a finer ridged layer.
 if rug > 0.1:
  var crest: float = 1.0 - absf(ridges.get_noise_3dv(v * 1.8 + Vector3(3.1, 7.7, 1.3)))
  h += (pow(crest, 3.0) - 0.25) * (rug - 0.1) * 0.8
 if visual:
  facies /= wsum
  h = Geology.relief(h, rug, ridge, detail.get_noise_3dv(v * 2.3), facies)
 h = lerpf(h, hsum / wsum, vent * 0.95) + (cone + summit) * (1.12 if visual else 1.0)
 # Ground detail runs on past the cell's edge wherever land has any say, so nothing stops at a border.
 var sea: float = (abyss + coast) / wsum
 if visual and (not cell.water or (sea > 0.0 and sea < 0.995 and cell.kind != "Lake")):
		# Fine ridges, benches, hummocks and wind ripple relief within the broad forms.
  var micro: float = detail.get_noise_3dv(v * 3.7)
  var shelves: float = ridges.get_noise_3dv(v * 2.8)
  var dry: float = facies.x
  var detail_weight: float = clampf(rug * 5.0, 0.09, 1.0)
  var hw: float = hillw / wsum
  var mw: float = mountw / wsum

  var calm: float = lerpf(0.13, 1.0, clampf((hw + mw) * 2.2, 0.0, 1.0))

  var hilly: float = lerpf(1.0, 0.45, clampf(hw * 2.0, 0.0, 1.0))
  h += (absf(micro) * 0.097 + 0.063 * shelves - 0.025) * detail_weight * (1.0 - vent) * calm * hilly
  h += 0.6 * (0.021 * micro + 0.012 * shelves) * (1.0 - vent) * calm


  if hw + mw > 0.02:
   var warp: Vector3 = Vector3(detail.get_noise_3dv(v * 1.7 + Vector3(5.2, 1.3, 8.8)), detail.get_noise_3dv(v * 1.7 + Vector3(9.1, 4.4, 2.7)), detail.get_noise_3dv(v * 1.7 + Vector3(1.9, 7.3, 3.1))) * 0.09 * lay
   var ra: float = 1.0 - absf(ridges.get_noise_3dv((v + warp) * 2.3))
   var rb: float = 1.0 - absf(ridges.get_noise_3dv((v + warp) * 5.1 + Vector3(2.0, 9.0, 4.0)))
   var spur: float = ra * ra * (0.62 + 0.38 * rb * rb)

   var rnd: float = 0.5 + 0.5 * detail.get_noise_3dv((v + warp) * 2.6)
   var hill_form: float = lerpf(rnd * rnd * (3.0 - 2.0 * rnd), spur, 0.3)
   h += hw * (0.075 + 0.18 * hill_form + 0.014 * micro - 0.01 * absf(shelves) + 0.01 * absf(detail.get_noise_3dv(v * 9.3)))
   var shoulder: float = smoothstep(0.07, 0.38, h)
   h += mw * shoulder * (0.13 * spur * rb + 0.04 * micro + 0.022 * absf(shelves))
   if dry > 0.45:

    var bench: float = h * 38.0 + micro * 1.2
    h += (hw + mw) * dry * 0.012 * (smoothstep(0.35, 0.62, fposmod(bench, 1.0)) - 0.5)
  if cell.kind in ["Hills", "Mountains"] and cell.bio == "Jungle":

   h += karst_towers(v, cell, c) * (1.0 if cell.kind == "Mountains" else 0.6)
  if wetw > 0.0:


   # Level, tussocky ground a finger above the water that stands in it.
   var ww: float = smoothstep(0.15, 0.6, wetw / wsum)
   var tussock: float = absf(detail.get_noise_3dv(v * 13.0))
   h = lerpf(h, hsum / wsum + 0.005 + 0.012 * tussock + 0.004 * micro, ww)
 # A tile with cliffs stands a little higher as a whole, so its slope up to them is long and even.
 var raised: float = 0.0
 if visual and cliffw > 0.0:
  raised = 0.07 * cliffw / wsum
  h += raised
 var raw: float = h
 var even: float = chalk_shore(v, cell, c) if about.chalk else 0.0
 if visual and sea > 0.004 and sea < 0.996 and lakew == 0.0:
  var rise: float = shore_rise(v, c)
  var steep: float = maxf(smoothstep(-0.13, 0.12, rise), even)
  var tall: float = maxf(smoothstep(-0.02, 0.08, rise), even)
  # Where the rules say cliff the ground is a cliff, not half of one.
  steep = maxf(steep, smoothstep(-0.05, 0.03, rise))
  # One edge of a walled island is left open, so that boats can land.
  var landing: float = 0.0
  for at: Vector3 in about.landings: landing = maxf(landing, 1.0 - smoothstep(0.3, 0.55, v.distance_to(at) / spacing))
  h = lerpf(shoreline(h, v, sea, steep * (1.0 - smoothstep(0.0, 0.35, (wetw + icew) / wsum)) * (1.0 - landing), tall, even), h, summit_keep)
 # High ground at the sea's edge has a broad, worn top.
 if visual and (sea > 0.0 or worn > 0.0) and h > 0.13 and cell.get("natural_id", 0) == 0:
  var over: float = h - 0.13
  h = lerpf(h, 0.13 + over / (1.0 + over * lerpf(4.0, 1.2, clampf(mountw / wsum * 2.0, 0.0, 1.0))), maxf(smoothstep(0.0, 0.22, sea), smoothstep(0.0, 0.3, worn / wsum)) * (1.0 - vent))
 if visual and coast > 0.0 and abyss > 0.0:
  var depth: float = abyss / wsum
  var shelf: float = coast / wsum
  var ledge: float = smoothstep(0.34, 0.68, depth + 0.105 * detail.get_noise_3dv(v * 3.4))
  h += minf(1.0, (shelf + depth) * 1.5) * 0.21 * (depth - ledge)
 if visual and icew > 0.0 and (cell.water or cell.bio == "Sea ice"):
  # Sea ice is water frozen over: a flat, low pack in broken plates with open leads between them, a few ridges where plates
  # press together, and loose floes toward the open sea. Thick, high ice is for land alone.
  var m: float = icew / wsum + 0.22 * detail.get_noise_3dv(v * 1.2) + 0.1 * detail.get_noise_3dv(v * 3.5)
  var packed: float = smoothstep(0.3, 0.95, m)
  var gape: float = lerpf(0.12, -0.03, packed)
  var leads: float = smoothstep(gape, gape + 0.05, absf(detail.get_noise_3dv(v * 1.5)))
  leads *= smoothstep(gape * 0.8, gape * 0.8 + 0.05, absf(detail.get_noise_3dv(v * 2.1 + Vector3(3.1, 7.7, 1.9))))
  var shelf: float = smoothstep(0.26, 0.32, m) * leads
  var press_: float = 1.0 - smoothstep(0.0, 0.05, absf(detail.get_noise_3dv(v * 2.6 + Vector3(9.2, 1.3, 4.4))))
  var top: float = 0.021 + 0.003 * detail.get_noise_3dv(v * 3.0) + 0.007 * press_ * packed
  # The floor comes up under the pack, so that an open lead shows dark water and no pit.
  h = lerpf(maxf(h, lerpf(h, -0.03, smoothstep(0.1, 0.3, m))), top, shelf)
  facies.y = maxf(facies.y, shelf)
  facies.x *= 1.0 - shelf
 if visual and sea > 0.0 and about.islets: h = islets(h, raw, v, cell, c)
 # Open plains lie nearly level.
 if visual and sea <= 0.0 and not cell.water: h = lerpf(h, hsum / wsum + raised, 0.45 * (1.0 - clampf((hillw + mountw + lakew) / wsum * 4.0, 0.0, 1.0)) * (1.0 - vent))
 # Hills that touch are one piece of high country. The tiles only say where it begins and ends; what it
 # looks like comes from the region, so no hill shows the shape or the middle of its tile.
 if visual and hillw > 0.0:
  var flat: float = hsum / wsum
  var share: float = clampf(hillw / wsum * 1.6, 0.0, 1.0) * (1.0 - smoothstep(0.05, 0.3, mountw / wsum)) * (1.0 - summit_keep)
  var bent: Vector3 = v + spacing * 0.46 * Vector3(detail.get_noise_3dv(v * 1.5 + Vector3(7.7, 3.2, 5.1)), detail.get_noise_3dv(v * 1.5 + Vector3(2.9, 6.4, 0.8)), detail.get_noise_3dv(v * 1.5 + Vector3(4.4, 8.1, 2.6)))
  # The edge is a long easy slope in some places and a wall of rock in others.
  var wall: float = smoothstep(-0.16, 0.1, detail.get_noise_3dv(v * 0.9 + Vector3(1.0, 5.0, 3.0)))
  var sharp: float = lerpf(13.0, 80.0, wall)
  var near_d: float = INF
  for q: Vector3 in near_at: near_d = minf(near_d, bent.distance_squared_to(q))
  var within: float = 0.0
  var pull: float = 0.0
  for k: int in near_at.size():
   var grip: float = exp(-sharp * (bent.distance_squared_to(near_at[k]) - near_d) / (spacing * spacing))
   pull += grip
   if near_what[k] & LOOK_HIGH: within += grip * about.stature[k]
  var rise: float = highland(v, wall) * within / pull
  h = lerpf(h, flat + rise + 0.08 * (h - flat), share)
 if visual and mountw > 0.0: h = stand(h, v, cell, c, sea)
 # On the true Earth hills behind a real beach come down to it, instead of standing in the surf.
 if visual and sea > 0.004 and lakew == 0.0 and not shores.is_empty() and cell.get("natural_id", 0) <= 0:
  var low: float = (1.0 - cliff_soft(v, c)) * smoothstep(0.004, 0.1, sea) * (1.0 - vent)
  if low > 0.0:
   var back: float = shore_line(v, sea, even)
   var apron: float = 0.003 + (BEACH * back + 0.45 * maxf(0.0, back - 0.08) if back > 0.0 else 0.17 * back)
   h = lerpf(h, minf(h, smin(h, apron, 0.01) if back > 0.0 else apron), low * (1.0 - smoothstep(0.16, 0.48, back)))
 if visual and wild and not cell.water and sea <= 0.6: h = lerpf(weave_ground(v, h), h, clampf((sogw + wetw) / wsum * 3.0, 0.0, 1.0))
 if visual and marvels: h = marvel_ground(v, h, near_ids)
 if visual: h = sculpt(h, v, cell, c, hsum / wsum, sea, dye)
 if visual and capw > 0.0: h = ice_cap(h, hsum / wsum, v, capw / wsum, (capw + 0.9 * icew) / wsum, mountw / wsum, dye)
 var lake_wet: float = 0.0
 # By a lake the ground keeps the colour of its own country, down to the bed: the shader is told so.
 var mere: float = 0.0
 var dam: float = -9.0
 # Where a river passes through the shore of a lake.
 var inlet: float = 0.0
 if visual:
  var lk = lake_field(v, cell, c) if about.any & LOOK_LAKE else null
  if lk:
   # A shore of sand and gravel climbs evenly out of the water, and the country beyond comes down to it.
   var x = lk[2]
   var bank: float = lk[1] + 0.002 + 0.12 * minf(x, 0.13)
   var brim: float = lk[1] + 0.002 + 0.12 * x + 0.4 * maxf(0.0, x - 0.17)
   if x > 0.0: h = lerpf(maxf(smin(h, brim, 0.012), bank), h, maxf(smoothstep(0.3, 0.58, x), dye[4]))
   else: h = lk[1] + maxf(0.002 + 0.2 * x, -0.024 + 0.012 * maxf(x, -0.4))
   lake_wet = lk[0]
   mere = 2.0
   # No lake has a beach. Down to the water the ground is that of the country around it, as if the lake had no colour of its own.
   var dry_land: float = smoothstep(-0.04, 0.0, x) * smoothstep(0.02, 0.12, 1.0 - lakew / wsum)
   if dry_land > 0.0:
    var rest: float = maxf(wsum - lakew, 0.001)
    col = col.lerp((col - lake_col) * (wsum / rest), dry_land)
    facies = facies.lerp((facies - lake_rock / wsum) * (wsum / rest), dry_land)
   # Dry country turns green beside it, as round an oasis, and the green breaks up into the sand.
   var parched: float = smoothstep(0.1, 0.6, facies.x)
   if parched > 0.0:
    var fringe: float = 1.0 - smoothstep(0.0, 0.27, x + minf(0.9 * maxf(x, 0.0), 0.1) * clampf(detail.get_noise_3dv(v * 4.0) + 0.5 * detail.get_noise_3dv(v * 11.0), -1.0, 1.0))
    verdure = maxf(verdure, parched * fringe)
   # Only the bed is sand.
   var bed_: float = 0.8 * (1.0 - smoothstep(-0.12, -0.05, x))
   facies.x = maxf(facies.x, bed_)
   col = col.lerp(palette.get("Strand", Color(0.78, 0.68, 0.48)) * wsum, bed_)
   dam = lk[1] + 0.006 - 0.3 * smoothstep(1.02, 1.3, lk[3]) - 2.0 * lk[0] - 0.6 * smoothstep(0.0, 0.2, sea)
 # Around a spring the country eases down from all sides, across the neighbouring tiles as well.
 for spring: Array in about.springs:
  var far: float = v.distance_to(spring[0]) / spacing
  if far >= 0.98: continue
  var ease: float = 1.0 - smoothstep(0.22, 0.98, far)
  for q: Vector3 in spring[2]: ease *= smoothstep(0.52, 0.72, v.distance_to(q) / spacing)
  var soft: float = spring[1] + 0.012 + 0.008 * detail.get_noise_3dv(v * 3.7)
  soft = lerpf(soft, maxf(soft, hsum / wsum), smoothstep(0.2, 0.75, far))
  h = lerpf(h, soft, ease)
 var wet: float = lake_wet
 # Where running water has cut the ground, and nothing else may shape it.
 var run: float = 0.0
 # Among hills a stream runs in a wide open valley, not between walls.
 var upland: float = clampf(hillw / wsum * 1.8, 0.0, 1.0) if visual else 0.0
 var reach: float = 0.68 if visual else 0.42
 # Broad noise that makes each side of a valley open and close by itself, so no bank mirrors the other.
 var lie: float = clampf(0.5 + 0.9 * detail.get_noise_3dv(v * 2.6 + Vector3(3.7, 8.1, 1.9)), 0.0, 1.0) if visual else 0.5
 var ragged: float = 0.1 * detail.get_noise_3dv(v * 4.3 + Vector3(5.3, 0.7, 6.1)) + 0.04 * detail.get_noise_3dv(v * 12.0) if visual else 0.0
 for brook: Array in about.streams:
  var t: Dictionary = brook[1]
  var a: Vector3 = t.p
  var ab: Vector3 = brook[2]
  var course: PackedVector3Array = brook[3]
  var f0: float = clampf((v - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
  if v.distance_to(a + ab * f0) > spacing * (course[33].x + 0.08 + reach): continue


  var f: float = 0.0
  var d: float = INF
  # Every fourth bend first, and then only the stretch around the nearest of them.
  var about_n: int = 0
  for n: int in range(0, 33, 4):
   var gap: float = v.distance_squared_to(course[n])
   if gap < d:
    d = gap
    about_n = n
  d = INF
  for n: int in range(maxi(0, about_n - 5), mini(32, about_n + 5)):
   var p0: Vector3 = course[n]
   var seg_v: Vector3 = course[n + 1] - p0
   var u: float = clampf((v - p0).dot(seg_v) / seg_v.length_squared(), 0.0, 1.0)
   var dd: float = v.distance_squared_to(p0 + seg_v * u)
   if dd < d:
    d = dd
    f = (n + u) / 32.0
  d = sqrt(d)
  var ck = mini(int(f * 32.0), 31)
  var center = course[ck].lerp(course[ck + 1], f * 32.0 - ck)
  d /= spacing
  var width: float = Geology.channel_width(t, tiles[t.river], f, visual)
  # A stream begins as a trickle and cuts deeper as it goes.
  var young: float = 1.0 - smoothstep(0.0, 0.4, f) if brook[4] else 0.0
  width *= 1.0 - 0.85 * young
  var terminal = t.get("outlet", "")

  if terminal == "Wetland" and tiles[t.river].get("natural_id", -1) == 51: terminal = ""
  if terminal != "" and terminal != "Lake" and f > (0.08 if t.has("amazon") else 0.26) and d < (0.85 if t.has("amazon") else 0.55):
   var mask = (smoothstep(0.08, 0.26, f) if t.has("amazon") else smoothstep(0.26, 0.58, f)) * (1.0 - smoothstep(0.9 if t.has("amazon") else 0.79, 1.0, f))
   var x = (v - center).dot(ab.cross(a).normalized()) / spacing
   var spread = Geology.spread(t, f)
   if terminal == "Estuary":
    run = maxf(run, mask * (1.0 - smoothstep(width + 0.4 * spread, width + 1.2 * spread, d)))
    h = lerpf(h, minf(h, -0.05), mask * (1.0 - smoothstep(width + 0.4 * spread, width + 1.2 * spread, d)))
   else:


    var wobble = 0.035 * detail.get_noise_3dv(v * 7.0)
    var fork = INF
    for arm in Geology.arms(t): fork = minf(fork, minf(absf(x - spread * arm + wobble), absf(x + spread * arm + wobble)))
    spread *= Geology.arms(t)[-1]
    var lobe = 1.0 - smoothstep(spread * 0.95, spread * 1.25 + 0.06, d + 0.04 * detail.get_noise_3dv(v * 4.0))
    var channel = 1.0 - smoothstep(0.018, 0.058, fork) if terminal == "Delta" else 0.0
    var levee = smoothstep(0.04, 0.07, fork) * (1.0 - smoothstep(0.07, 0.13, fork))

    var far_out = 0.16 if t.has("amazon") else 0.0
    var bar = 0.016 + 0.03 * far_out + (0.007 if t.has("amazon") else 0.018) * detail.get_noise_3dv(v * 5.0) + 0.008 * levee - 0.042 * channel - 0.05 * smoothstep(0.62 + far_out, 1.0 + far_out, f)
    # Where the river still stands above the sea, its islands stand above the river.
    if t.has("amazon"): bar += river_height(t, tiles[t.river], f, visual) * (1.0 - smoothstep(0.3, 0.7, f))
    if terminal == "Wetland": bar = hsum / wsum + 0.004 + 0.006 * detail.get_noise_3dv(v * 5.0)
    var low = 1.0 - smoothstep(0.05, 0.18, h - bar)
    var shape = mask * lobe * low
    h = lerpf(h, bar, shape * shape * (3.0 - 2.0 * shape))
    wet = maxf(wet, mask * channel * lobe * low)
    if terminal != "Wetland": run = maxf(run, shape)
  if terminal == "Estuary" and visual:

   var fe = (v - a).dot(ab) / ab.length_squared()
   if fe > 0.75 and fe < 1.9:
    var axis_pt = a + ab * fe
    var de = v.distance_to(axis_pt) / spacing
    var cw = 0.07 + 0.05 * (fe - 0.75)
    var cut = (1.0 - smoothstep(cw, cw * 2.4, de)) * smoothstep(0.75, 1.05, fe) * (1.0 - smoothstep(1.55, 1.9, fe))
    run = maxf(run, cut)
    h -= cut * (0.03 + 0.075 * smoothstep(0.9, 1.6, fe)) * (1.0 - smoothstep(0.02, 0.08, h))

  var drawn: float = width * 1.15 * Geology.junction_flare(t, tiles[t.river], f)
  if terminal == "Estuary": drawn += Geology.fan(f) * 0.5
  elif terminal in ["", "Lake"] and tiles[t.river].water: drawn *= 1.0 + 0.42 * smoothstep(0.6, 1.0, f)
  if d > maxf(reach, maxf(width * 3.0, drawn * 1.8)): continue
  var q = tiles[t.river]
  var bed: float = river_height(t, q, f, visual)
  var canyon = t.get("natural_id", -1) == 7
  var bank_width: float = maxf(0.07 if visual and not canyon else 0.079, width) if canyon or t.get("falls", false) else width
  var plain = t.kind == "Plains" and not canyon

  var flat_w: float = maxf(bank_width * (1.25 if plain else (0.93 if canyon else 1.15)), drawn * 1.08)
  var k2: float = smoothstep(flat_w, maxf(flat_w * 1.5, bank_width * (1.72 if canyon else ((2.1 if t.get("navigable", false) else 2.6) if plain else (1.45 if t.get("navigable", false) else 2.35)))), d)

  # A lesser river is slim and shallow, but its banks lie back as far as they would beside a broad one.
  if visual and t.has("shoal"):
   var back: float = 1.0 - smoothstep(0.0, 0.35, f) if q.water else 1.0
   k2 = smoothstep(flat_w, maxf(flat_w * 1.5, bank_width * (lerpf(2.6, 3.2, back) if plain else lerpf(2.35, 2.9, back))), d)

  # The rock on either side of a fall stands as high as its lip and drops sheer beside the water. Downstream the
  # same walls come down little by little until they are the banks of the river.
  var gorge: float = 0.0
  if visual and t.get("falls", false) and t.get("natural_id", -1) not in FALLS:
   gorge = smoothstep(0.44, 0.475, f) * (1.0 - smoothstep(0.62, 0.96, f + 0.4 * ragged))
   k2 = lerpf(k2, smoothstep(flat_w, flat_w + 0.022, d), gorge)
   var lip: float = river_height(t, q, 0.44) + 0.02 + 0.05 * absf(ragged) + 0.03 * lie
   lip = lerpf(lip, bed + 0.03, smoothstep(0.5, 0.92, f + 0.6 * ragged))
   h = maxf(h, lerpf(h, lip, smoothstep(0.0, 0.5, gorge) * (1.0 - smoothstep(flat_w + 0.05, flat_w + 0.2, d + ragged))))

  if t.get("navigable", false) and not canyon: k2 = smoothstep(flat_w, flat_w * lerpf(1.28, 1.6, upland) + lerpf(0.012, 0.05, upland), d + 0.006 * detail.get_noise_3dv(v * 21.0))

  if terminal == "Delta" and not t.get("navigable", false): k2 = maxf(k2, smoothstep(0.45, 0.75, f))
  elif terminal == "Wetland": k2 = maxf(k2, smoothstep(0.66, 0.8, f))
  # The walls of a great gorge are cut in landmarks.gd, and the stream at their foot leaves them alone.
  if dye[4] > 0.0: k2 = lerpf(k2, 1.0, dye[4])
  if visual and not canyon:
   # The country leans toward the stream, so what is left of the bank is low.
   var bank: float = lerpf(0.055 if t.get("canyon", false) else (0.02 if plain else 0.036), 0.024, upland)
   var steep: float = 3.2 if t.get("falls", false) and t.get("natural_id", -1) in FALLS else lerpf(0.62, 0.34, upland)
   if t.get("natural_id", -1) in FALLS or t.get("canyon", false):
    h = lerpf(smin(h, bed + bank + steep * maxf(0.0, d - flat_w), 0.025), h, maxf(smoothstep(lerpf(0.28, 0.24, upland), lerpf(0.42, 0.58, upland), d), dye[4]))
   else:
    # No wall at a set distance: the ground lifts slowly at first and then faster, and meets the country wherever
    # that happens to lie. Level on plains, and a narrow cleft where a spring rises in the hills.
    var gap: float = maxf(0.0, d - flat_w)
    gap = maxf(0.3 * gap, gap + ragged * smoothstep(0.0, 0.22, gap))
    # Hills keep their steep banks. Plains have hardly any.
    var rise: float = lerpf(lerpf(0.2, 0.05, lie), lerpf(0.7, 0.4, lie), upland)
    var bow: float = lerpf(lerpf(1.1, 0.45, lie), lerpf(1.1, 0.5, lie), upland)
    if t.flow < 2.0: rise += 0.5 * (1.0 - smoothstep(0.0, 0.3, f))
    rise += 6.0 * gorge
    var valley: float = bed + bank * lerpf(1.2, 0.7, lie) + rise * gap + bow * gap * gap
    # The higher the land above the stream, the broader the shoulder between them.
    h = lerpf(smin(h, valley, clampf(0.6 * (h - bed), 0.012, lerpf(0.09, 0.03, upland))), h, maxf(maxf(smoothstep(lerpf(0.34, 0.26, upland), lerpf(reach, 0.58, upland), d - ragged), 0.92 * young * (1.0 - upland)), maxf(dye[4], smoothstep(0.0, 0.25, vent))))
  if canyon:


   var rim = maxf(h, bed + 0.012)
   var wall: float = smoothstep(flat_w, flat_w + bank_width * 2.65, d + 0.012 * (detail.get_noise_3dv(v * 11.0) - 1.0))
   var steps = wall * 4.0
   var benched = (floor(steps) + smoothstep(0.5, 0.92, fposmod(steps, 1.0))) / 4.0
   var cut = lerpf(bed, rim, lerpf(benched, wall, 0.25))
   var fade = smoothstep(flat_w + bank_width * 2.65, flat_w + bank_width * 3.65, d)
   h = lerpf(cut, h, fade)
  elif h > bed or (t.get("falls", false) and f < 0.53) or (t.get("navigable", false) and not q.water): h = lerpf(bed, h, k2)
  run = maxf(run, 1.0 - smoothstep(0.0, 0.5, k2) if not plain else 1.0 - k2)
  if visual and q.kind == "Lake" and not canyon:
   # The shore of the lake opens for the river, whose bed goes on down under the lake.
   var way: float = (1.0 - smoothstep(drawn * 0.95, drawn * 1.45 + 0.02, d)) * smoothstep(0.3, 0.45, f)
   inlet = maxf(inlet, way)
   h = lerpf(h, minf(h, bed - 0.003 - 0.014 * smoothstep(0.45, 0.8, f)), way)
  wet = max(wet, 1.0 - smoothstep(width * 0.6, maxf(width, drawn), d))

  wet = max(wet, 0.035 * (1.0 - smoothstep(drawn, drawn * 1.35 + 0.03, d)))
  # A river through a desert keeps green banks: a broad strip along a great river, a narrow one along any other, as
  # green as the ground round an oasis.
  var arid: float = 0.0 if not visual or canyon else 1.0 if t.bio == "Desert" else smoothstep(0.35, 0.8, facies.x)
  if arid > 0.0:
   var broad: float = 0.4 if t.get("navigable", false) else 0.28
   # From the water outward the green thins slowly, in tongues, and never ends in a line.
   var silt: float = 1.0 - smoothstep(drawn, drawn + 0.52 * broad, d + 0.07 * detail.get_noise_3dv(v * 4.0) + 0.05 * detail.get_noise_3dv(v * 11.0))
   var moist: float = arid * silt * (1.0 - 0.6 * upland)
   wet = maxf(wet, 0.03 * moist)
   verdure = maxf(verdure, minf(1.0, moist * 1.15))
 if visual:


  var site = arch_site(c)
  if site:
   var a0 = (site[0] - site[1] * site[2] * 0.5 * spacing).normalized()
   var a1 = (site[0] + site[1] * site[2] * 0.5 * spacing).normalized()
   var seg = a1 - a0
   var fl = (v - a0).dot(seg) / seg.length_squared()
   var dl = v.distance_to(a0 + seg * clampf(fl, -1.0, 2.0)) / spacing
   var g = minf(fl, 1.0 - fl)
   var wall: float = (1.0 - smoothstep(0.0, 0.45, -g)) if g < 0.0 else (1.0 - smoothstep(0.0, 0.13, g))
   var half = 0.05 + 0.035 * wall + 0.012 * detail.get_noise_3dv(v * 24.0)
   h += wall * (1.0 - smoothstep(half * 0.55, half * 1.25, dl)) * (0.105 + 0.012 * detail.get_noise_3dv(v * 41.0))
 if verdure > 0.0:
  # The very green of an oasis.
  wet = maxf(wet, 0.03 * verdure)
  # On another world it is as green as whatever grows there.
  # Between the green and the sand lies a belt of dry grass, in a colour halfway.
  var turf: Color = palette.get("Oasis", Color(0.3, 0.44, 0.18))
  col = col.lerp((turf.lerp(Color(0.62, 0.57, 0.33), 0.75) if palette.is_empty() else turf) * wsum, smoothstep(0.0, 0.5, verdure) * 0.5)
  col = col.lerp(turf * wsum, smoothstep(0.25, 1.0, verdure) * 0.75)
  facies.x *= 1.0 - 0.85 * verdure
 for spring: Array in about.springs:
  var d: float = v.distance_to(spring[0]) / spacing
  if d > 0.8: continue
  var lvl: float = spring[1]
  var rim: float = 0.17 + 0.05 * detail.get_noise_3dv(v * 7.0)
  var pond: float = 1.0 - smoothstep(rim - 0.03, rim + 0.01, d)
  # Grass follows the damp ground out in tongues and thins into the sand.
  var green: float = 1.0 - smoothstep(rim, 0.37, d + 0.14 * detail.get_noise_3dv(v * 4.0) + 0.06 * detail.get_noise_3dv(v * 11.0))
  green *= 1.0 - smoothstep(0.28, 0.44, d)
  h = maxf(h, lerpf(lvl + 0.005 + 0.006 * smoothstep(rim, rim + 0.12, d), h, smoothstep(0.3, 0.45, d)))
  h = lerpf(h, lvl - 0.005 - 0.011 * (1.0 - smoothstep(0.0, rim, d)), pond)
  wet = maxf(wet, maxf(pond, 0.03 * green))
  col = col.lerp(palette.get("Oasis", Color(0.3, 0.44, 0.18)) * wsum, green * (1.0 - pond) * 0.75)
  facies.x *= 1.0 - 0.85 * green

 var mire = null
 var sunk: float = 0.0
 # A wetland is moulded out of the land: ponds and winding leads of the same water as a lake, with firm ground between.
 if visual and wetw > 0.0:
  # Still, shallow water, a hand below the turf.
  var level: float = hsum / wsum - 0.004
  var hold: float = 1.0 - smoothstep(0.0, 0.1, (sea * wsum + lakew) / wsum)
  var damp: float = smoothstep(0.52, 0.76, wetw / wsum) * hold * (1.0 - smoothstep(0.0, 0.3, run))
  # The country settles level around its pools, with low tussocks.
  h = lerpf(h, minf(h, level + 0.008 + 0.012 * absf(detail.get_noise_3dv(v * 7.0))), damp)
  var winding: float = absf(detail.get_noise_3dv(v * 2.0 + Vector3(6.1, 2.4, 8.3))) + 0.05 * detail.get_noise_3dv(v * 9.0)
  var broad: float = detail.get_noise_3dv(v * 2.7 + Vector3(1.7, 9.2, 3.3)) + 0.05 * detail.get_noise_3dv(v * 11.0)
  var pool: float = maxf(1.0 - smoothstep(0.014, 0.068, winding), smoothstep(0.13, 0.28, broad))
  # Every tile of marsh holds a few ponds of its own, whatever the lie of the leads.
  var mouth: float = 0.0
  if wetw / wsum > 0.35:
   for id: int in near_ids:
    var q: Dictionary = tiles[id]
    if q.bio not in WETLANDS or q.water: continue
    # The Okavango has a head of its own, as wide as its river.
    for stream: int in ([] if q.get("natural_id", -1) == 51 else q.get("mouths", [])):
     # The pool reaches some way up the stream and widens toward the marsh, so that the river opens into it.
     var gap: float = INF
     for n in 5: gap = minf(gap, v.distance_to(river_at(stream, 0.56 + 0.075 * n)[0]) / spacing - 0.022 * n)
     mouth = maxf(mouth, (1.0 - smoothstep(0.05, 0.155, gap + 0.06 * broad)) * smoothstep(0.5, 0.64, wetw / wsum) * hold)
    var side: Vector3 = q.p.cross(Vector3.UP if absf(q.p.y) < 0.95 else Vector3.RIGHT).normalized()
    var fore: Vector3 = side.cross(q.p)
    for n in 3:
     var a: float = id * 2.4 + n * 2.1
     var size: float = 0.115 + 0.045 * fposmod(id * 0.618 + n * 0.37, 1.0)
     var from: Vector3 = v - q.p - (side * cos(a) + fore * sin(a)) * 0.29 * spacing
     var far: float = Vector2(from.dot(side), 1.35 * from.dot(fore)).rotated(a).length() / spacing + 0.07 * broad
     pool = maxf(pool, 1.0 - smoothstep(size * 0.45, size, far))
  pool *= damp
  # The middle of a tile is dry, for whoever stands or builds there.
  if cell.p.distance_squared_to(v) < 0.04 * spacing * spacing: pool *= smoothstep(0.09, 0.19, v.distance_to(cell.p) / spacing)
  var delta: int = about_delta(near_ids)
  if delta >= 0:
   # The fan of the Okavango: open channels that part again and again, and lagoons between them.
   var fan: Vector2 = Landmarks.delta(self, delta, v)
   pool = maxf(pool * (1.0 - fan.y), fan.x * hold)
  # Where the ground already falls away to a river or the shore there is nothing to hold a pool.
  pool = maxf(pool * smoothstep(level - 0.016, level - 0.002, h), mouth)
  if pool < 0.04: pool = 0.0
  # The bank slopes into the water and the bed goes on falling to the middle.
  h = lerpf(h, minf(h, level - 0.005 - 0.02 * pool), smoothstep(0.0, 0.5, pool))
  # The sheet lies level under the turf round a pool, and sinks away where the marsh ends.
  if damp < 0.5 and pool <= 0.0: level = minf(level, h - 0.004)
  wet = maxf(wet, 0.9 * pool)
  sunk = pool
  mire = Vector2(lift(level) * lay, hold)
 if visual:
  # Dry land behind the beach never dips to the sea, or every swell would stand in the hollows.
  # A lone island has a waterline of its own and needs no such floor.
  var alone: bool = false
  if about.islets:
   var nearest_land: float = INF
   for k: int in near_ids.size():
    var gap: float = v.distance_squared_to(near_at[k])
    if gap < nearest_land and not tiles[near_ids[k]].water:
     nearest_land = gap
     alone = tiles[near_ids[k]].get("islet", false)
  if not alone and (sea < 0.9 and not cell.water or sea > 0.0 and sea < 0.9 and lakew == 0.0):
   var inland: float = shore_line(v, sea, even)
   var floor_h: float = minf(0.003 + (BEACH if inland > 0.0 else 3.0) * inland, 0.024)
   h = maxf(h, lerpf(floor_h, minf(floor_h, 0.005), sunk) - 0.6 * run - dye[5])
  h = lift(maxf(h, dam - 2.0 * dye[5] - 0.4 * inlet)) * lay
 # Basalt counts up from zero and marsh counts down, so one number carries both to the shader
 # and wet ground fades into dry without regard to the cells.
 if visual:
  facies.w -= sogw / wsum
  # What a wonder is made of. Chalk and red rock count down from zero in two channels of their own.
  if dye[0] > 0.0: facies.y = maxf(facies.y, dye[0])
  if dye[1] > 0.0: facies.x = lerpf(facies.x, -dye[1], smoothstep(0.0, 0.3, dye[1]))
  if dye[2] > 0.0: facies.z = lerpf(facies.z, -dye[2], smoothstep(0.0, 0.3, dye[2]))
  if dye[3] > 0.0: facies.w = maxf(facies.w, dye[3])
  facies.x += mere
 return [h, col / wsum, wet, heat / wsum, facies, mire]



## The shape of high country, the same whichever tile asks. Regions differ: stepped tablelands, rolling
## downs, or long parallel ridges. Everything is drawn out along a grain, so nothing closes into a ring.
const GRAIN_A = Vector3(0.62, 0.35, -0.70)
const GRAIN_B = Vector3(-0.48, 0.52, 0.71)
func highland(v: Vector3, wall: float) -> float:
 var bend: Vector3 = Vector3(detail.get_noise_3dv(v * 0.6 + Vector3(2.0, 0.0, 7.0)), detail.get_noise_3dv(v * 0.6 + Vector3(5.0, 3.0, 1.0)), detail.get_noise_3dv(v * 0.6 + Vector3(8.0, 6.0, 4.0))) * 0.05 * lay
 var q: Vector3 = v + bend
 var qa: Vector3 = q - GRAIN_A * q.dot(GRAIN_A) * 0.68
 var qb: Vector3 = q - GRAIN_B * q.dot(GRAIN_B) * 0.6
 var where: float = detail.get_noise_3dv(v * 0.3 + Vector3(11.0, 2.0, 6.0))
 var high: float = 0.035 * detail.get_noise_3dv(v * 0.45 + Vector3(3.0, 9.0, 2.0))
 var fine: float = detail.get_noise_3dv(v * 5.0 + Vector3(6.0, 2.0, 9.0))
 # Tableland: broad levels parted by long scarps.
 var level: float = detail.get_noise_3dv(qb * 0.95 + Vector3(3.3, 9.1, 1.7))
 var soft: float = lerpf(0.13, 0.03, wall)
 var table: float = 0.105 + 0.075 * smoothstep(-soft, soft, level + 0.1) + 0.06 * smoothstep(-soft, soft, level - 0.2) + 0.012 * fine
 # Downs: whalebacks and shallow dales.
 var downs: float = 0.115 + 0.17 * detail.get_noise_3dv(qb * 1.1 + Vector3(1.0, 4.0, 8.0)) + 0.03 * detail.get_noise_3dv(qa * 3.0) + 0.012 * fine
 # Ridges: spurs side by side with valleys between them.
 var spine: float = 1.0 - absf(ridges.get_noise_3dv(qa * 1.9 + Vector3(4.0, 1.0, 6.0)))
 var comb: float = 0.045 + 0.2 * spine * spine * spine + 0.045 * detail.get_noise_3dv(qa * 2.6) + 0.016 * fine
 return maxf(0.05, high + lerpf(lerpf(table, downs, smoothstep(-0.16, -0.04, where)), comb, smoothstep(0.05, 0.17, where)))

var _lone = {}
func massif(v: Vector3, t: Dictionary, id: int, d: float, fold: float, along: Vector3, east: Vector3) -> float:
 var north: Vector3 = east.cross(t.p)
 var flutes: float = (0.12 * fold - 0.058) * smoothstep(0.01, 0.18, d) * (1.0 - smoothstep(0.29, 0.6, d))
 var hid: float = fmod(float(id) * 0.6180339, 1.0)
 var height: float = peak_height(id)
 var nat = t.get("natural_id", -1)
 var turn: float = atan2(along.dot(east), along.dot(north))
 # Shaped as a whole in landmarks.gd, because they are far wider than one tile.
 if nat in Landmarks.PEAKS: return 0.0
 var company = kin(id)
 if company == 0: height *= 0.95 + 0.12 * fmod(hid * 3.1, 1.0)
 var a0: float = ridges.get_noise_3dv(t.p * 0.7) * TAU + float(id % 5) * 0.21
 var ax: Vector3 = east * cos(a0) + north * sin(a0)
 var side: Vector3 = ax.cross(t.p)
 var x: float = along.dot(ax) / spacing
 var y: float = along.dot(side) / spacing
 var best: float = 0.0
 var total: float = 0.0
 for s in 3:
  var hs: float = fmod(float(id) * 0.7548776 + s * 0.5698403, 1.0)
  var cx: float = (s - 1) * (0.21 if company > 0 else 0.13) + (hs - 0.5) * 0.08
  var cy: float = (fmod(hs * 7.31, 1.0) - 0.5) * 0.14
  var dd: float = Vector2(x - cx, (y - cy) * 1.35).length()
  var sharp: float = 1.0 + 0.8 * fmod(hid * 7.7 + s * 0.31, 1.0)
  var peak: float = pow(maxf(0.0, 1.0 - dd / (0.53 if s == 1 else 0.41)), sharp) * (1.0 if s == 1 else 0.45 + 0.45 * hs)
  total += peak * 0.18
  best = maxf(best, peak)

 var crest: float = maxf(0.0, 1.0 - absf(y) / 0.2) * smoothstep(0.62, 0.2, absf(x)) * 0.2 * float(company > 0)
 var form: float = maxf(best, crest) + total
 var dry: float = Geology.profile(t).x
 if dry > 0.5:

  var wobble: float = 0.07 * sin(atan2(y, x) * 3.0 + float(id)) + 0.05 * sin(atan2(y, x) * 7.0)
  var cap: float = (1.0 - smoothstep(0.27 + wobble, 0.36 + wobble, Vector2(x, y * 1.2).length())) * 0.8 + 0.12 * smoothstep(0.62, 0.25, d)
  form = lerpf(form, cap, smoothstep(0.5, 0.9, dry) * 0.75)
 return form * height + flutes

## How high a mountain stands. Neighbours in a range share a slow swell, so their summits run on
## from one another; only a mountain on its own keeps a height of its own.
func peak_height(id):
 var hid = fmod(float(id) * 0.6180339, 1.0)
 var own = 0.21 + 0.11 * hid + 0.03 * sin(float(id) * 1.74)
 return lerpf(own, 0.27 + 0.13 * detail.get_noise_3dv(tiles[id].p * 0.9), minf(1.0, kin(id) * 0.32))

func kin(id):
 if not _lone.has(id):
  var n = 0
  for a in tiles[id].adj:
   if tiles[a].kind in ["Mountains", "Volcano"]: n += 1
  _lone[id] = n
 return _lone[id]

## High ground keeps company: each tile leans toward the country round it, most of all toward its two
## highest neighbours, which draws peaks out into lines instead of scattering them.
func gather(rank):
 var out = rank.duplicate()
 for i in rank.size():
  if tiles[i].water: continue
  var best = -1.0
  var next = -1.0
  for a in tiles[i].adj:
   if tiles[a].water: continue
   if rank[a] > best:
    next = best
    best = rank[a]
   elif rank[a] > next: next = rank[a]
  if next > -1.0: out[i] = 0.62 * rank[i] + 0.38 * (best + next) * 0.5
 return out

## Closes the gaps in broken ranges and wears down most of the mountains that stand alone.
func link_ranges(rank, peak):
 var high = func(a): return not tiles[a].water and rank[a] >= peak
 for i in rank.size():
  if tiles[i].water or rank[i] >= peak or rank[i] < peak - 0.05 or tiles[i].river >= 0: continue
  var ends = tiles[i].adj.filter(high)
  # Only a real gap, with ends that do not already touch.
  if ends.size() == 2 and ends[1] not in tiles[ends[0]].adj: rank[i] = peak
 for i in rank.size():
  if high.call(i) and not tiles[i].adj.any(high) and absi(hash([i, world_seed, "alone"])) % 10 < 6: rank[i] = peak - 0.0001

## Breaks the smooth outline of the land into capes, bays, fjords and gulfs.
## `fray` roughens every shore, `rifts` opens long narrow seas like the Red Sea or the Baltic.
func carve_coasts(e, belts):
 var fray = noise(3.9, 911, 2)
 var bays = noise(2.7, 912, 2)
 var rift = noise(1.7, 913, 2)
 var where = noise(1.1, 914, 2)
 var rough = float(opts.get("fray", 1.0))
 var rifts = float(opts.get("rifts", 1.0))
 for i in e.size():
  var p = tiles[i].p
  var shore = exp(-pow(e[i] / 0.12, 2.0))
  var cold = smoothstep(0.62, 0.86, absf(p.y))
  # Ridged noise gives thin fingers; colder shores were gouged deeper by ice.
  var finger = 0.32 - absf(fray.get_noise_3dv(p)) * 1.5
  e[i] += shore * rough * (0.09 + 0.05 * cold) * finger + shore * rough * 0.2 * bays.get_noise_3dv(p)
  var line = absf(rift.get_noise_3dv(p))
  var open = smoothstep(0.02, 0.2, where.get_noise_3dv(p) + 0.1 * (rifts - 1.0))
  if e[i] > -0.02 and e[i] < 0.24: e[i] -= rifts * open * 0.3 * (1.0 - smoothstep(0.018, 0.06, line)) * (1.0 - clampf(belts[i], 0.0, 0.5))

## Joins scattered single tiles into proper shores: pinholes in the land fill, crumbs in the sea sink.
func settle_coasts(e):
 for step in 4:
  var was = e.duplicate()
  for i in e.size():
   var n = tiles[i].adj.size()
   var dry = 0
   var sum = 0.0
   for a in tiles[i].adj:
    if was[a] >= 0.0:
     dry += 1
     sum += was[a]
   if was[i] < 0.0 and (dry >= n - 1 or dry == n - 2 and step < 2): e[i] = maxf(0.02, 0.6 * sum / dry)
   elif was[i] >= 0.0 and dry <= 2 and step < 2 and absi(hash([i, world_seed, "crumb"])) % 5 > 0: e[i] = -0.05
   elif was[i] >= 0.0 and dry == 1 and absi(hash([i, world_seed, "crumb"])) % 3 > 0: e[i] = -0.05

## Lowers a few quiet stretches of the interior so that rain gathers there in great lakes.
func sink_basins(e, boundary):
 var n = e.size()
 var want = maxi(2, int(n / 420.0 * float(opts.get("basins", 1.0))))
 var made = []
 for k in n:
  if made.size() >= want: return
  # A fixed scatter through the cells, so basins spread over the whole world.
  var i = (k * 1597 + world_seed * 31) % n
  if e[i] < 0.045 or e[i] > 0.24 or boundary[i] < 2: continue
  if made.any(func(j): return near(i, j) < 6.0): continue
  var around = patch(i, 2)
  if around.any(func(j): return e[j] < 0.0): continue
  made.append(i)
  var bed = [i]
  for j in tiles[i].adj: if (i * 7 + j * 13) % 5 < 2: bed.append(j)
  for j in around:
   if j in bed: e[j] = 0.012
   else: e[j] = maxf(e[j], 0.105)

## Smaller landforms that give open country its character: buttes, granite domes, drumlins, pingos.
## Each stands well inside its tile, away from the middle where people build and from any river.
var _forms = {}
func landforms(h, v, cell, c):
 if not _forms.has(c):
  var list = []
  var luck = absi(hash([c, world_seed, "form"])) % 100
  if cell.kind == "Plains" and not cell.water and cell.river < 0 and cell.get("natural_id", -1) < 1 and cell.form not in ["Coast", "Delta", "Island"] and not cell.get("oasis", false) and not cell.adj.any(func(a): return tiles[a].river == c or tiles[a].water):
   var style = {"Desert": [34, 3, 0.10, 0.075, 0], "Savannah": [26, 3, 0.06, 0.06, 1], "Tundra": [30, 3, 0.045, 0.075, 1], "Grassland": [30, 4, 0.02, 0.1, 2], "Taiga": [20, 4, 0.02, 0.1, 2]}.get(cell.bio, null)
   if style and luck < style[0]:
    var u = cell.p.cross(Vector3.UP if absf(cell.p.y) < 0.9 else Vector3.RIGHT).normalized()
    var o = cell.p.cross(u)
    for k in 1 + luck % int(style[1]):
     var a = TAU * (k / float(style[1]) + 0.013 * luck)
     var far = 0.31 + 0.03 * sin(luck * 1.7 + k * 2.3)
     var size = style[3] * (0.7 + 0.5 * absf(sin(luck * 3.1 + k * 5.7)))
     list.append([(cell.p + (u * cos(a) + o * sin(a)) * far * spacing).normalized(), size, style[2] * (0.6 + 0.4 * absf(cos(luck + k * 4.1))), style[4], u.rotated(cell.p, 0.9 + 0.2 * sin(cell.p.x * 5.0))])
  _forms[c] = list
 for f in _forms[c]:
  var off = (v - f[0]) / spacing
  var d = off.length()
  if d > 0.2: continue
  var rough = detail.get_noise_3dv(v * 9.0)
  match f[3]:
   0:
    # A butte: sheer cap over a skirt of fallen rock.
    var q = d / f[1] + 0.35 * rough
    h += f[2] * (0.66 * (1.0 - smoothstep(0.55, 0.72, q)) + 0.34 * (1.0 - smoothstep(0.6, 1.5, q)))
   1: h += f[2] * sqrt(maxf(0.0, 1.0 - pow(d / f[1] + 0.12 * rough, 2.0)))
   2:
    # Drumlins lie side by side along the way the ice moved.
    var l = off.dot(f[4])
    var s = sqrt(maxf(0.0, d * d - l * l))
    h += f[2] * exp(-pow(s / (f[1] * 0.42), 2.0) - pow(l / f[1], 2.0)) * (1.0 - smoothstep(0.15, 0.2, d))
 return h

## Kilimanjaro: far wider than it is high. A long shield slope runs out over the savannah on every
## side, a steeper cone rises from it, and on top lies Kibo's broad flat summit with its shallow
## crater and ash cone. Jagged little Mawenzi stands to the east.
var _skirt = {}
func kilimanjaro(h, v, t, id, d, plain):
 var grown = Landmarks.GROWN[4]
 d /= grown
 if d > 1.12: return h
 if not _skirt.has(id): _skirt[id] = 1.08 if not t.adj.any(func(a): return tiles[a].water or tiles[a].river >= 0 or a in starts or tiles[a].adj.any(func(b): return tiles[b].river == a)) else 0.6
 var wide = _skirt[id]
 var along = (v - t.p).slide(t.p) / grown
 var east = Vector3.UP.cross(t.p).normalized()
 var north = t.p.cross(east)
 var turn = atan2(along.dot(east), along.dot(north))
 var r = d + 0.014 * detail.get_noise_3dv(v * 3.0)
 var own = 1.0 - smoothstep(0.4, 0.8, d)
 h = lerpf(h, plain, own)
 # Kibo: a broad summit as level as a table, cut off at a hard rim. The flanks fall steepest just below it and ease out
 # in one long curve into the flat savannah. Close-set ribs of lava stream straight down them from the rim.
 var t_ = clampf((r - 0.165) / 0.5, 0.0, 1.0)
 var cone = 0.31 * pow(1.0 - t_, 2.1) + 0.012 * (1.0 - smoothstep(0.4, wide, r))
 var bowl = 0.009 * (1.0 - smoothstep(0.08, 0.13, r)) + 0.008 * (1.0 - smoothstep(0.025, 0.05, r))
 var at = Vector2(along.dot(east), along.dot(north)) / spacing - Vector2(0.45, 0.05)
 var crag = absf(ridges.get_noise_3dv(v * 6.0))
 var mawenzi = (0.05 + 0.08 * crag) * (1.0 - smoothstep(0.0, 0.13, at.length() + 0.06 * crag))
 var bend = 2.5 * detail.get_noise_3dv(v * 2.0)
 var gullies = (0.009 * absf(sin(turn * 9.0 + bend)) + 0.005 * absf(sin(turn * 17.0 - bend * 1.6))) * smoothstep(0.17, 0.25, r) * (1.0 - smoothstep(0.34, 0.52, r))
 return h + (cone - bowl + mawenzi - gullies) * grown

## Landforms of the named wonders. Each fades out before the next ring of tiles, so shared edges agree.
var _marks = {}
var _facets = {}
func facet(id, k):
 if not _facets.has(id):
  var a = Landmarks.facing(self, id, k)
  var mid = tiles[id].p
  if k in FALLS and tiles[id].river >= 0: mid = river_at(id, 0.315)[0]
  if k == 40:
   mid = Vector3.ZERO
   for j in Landmarks.table(self, id): if not tiles[j].has("cape"): mid += tiles[j].p
   mid = mid.normalized()
   a = a.slide(mid).normalized()
  if k in [3, 27, 37, 44, 45, 50, 53, 54, 58]:
   for j in Landmarks.table(self, id): if j != id: mid += tiles[j].p
   mid = mid.normalized()
   a = a.slide(mid).normalized()
  _facets[id] = [a, a.cross(mid).normalized(), mid]
 return _facets[id]

## Hills and mountains come down toward a wonder over the length of a whole tile, by spurs and hollows, instead of being
## cut off in a ring where its own ground begins. The wonders of the high ranges keep their neighbours as tall as they are.
const RANGES = [2, 3, 12, 15, 26, 27, 28, 29, 31, 33, 35, 38, 41, 43, 44, 46, 49, 50, 54, 58]
var _calm = {}
func ease_in(h, v, c, plain):
 if h <= plain + 0.01: return h
 if not _calm.has(c):
  var out = []
  for i in patch(c, 2) if tiles[c].get("natural_id", -1) not in RANGES else []:
   if tiles[i].get("natural_id", -1) >= 0 and tiles[i].natural_id not in RANGES: out.append([tiles[i].p, 0.35 * (Landmarks.GROWN.get(int(tiles[i].natural_id), 1.0) - 1.0)])
  _calm[c] = out
 var near = INF
 for e in _calm[c]: near = minf(near, v.distance_to(e[0]) / spacing - e[1])
 if near > 1.45: return h
 # A volcano keeps its cone.
 var cone = INF
 for i in [c] + tiles[c].adj: if tiles[i].kind == "Volcano": cone = minf(cone, v.distance_to(tiles[i].p) / spacing)
 near += 1.5 * (1.0 - smoothstep(0.5, 0.95, cone))
 near += 0.42 * detail.get_noise_3dv(v * 1.7) + 0.16 * detail.get_noise_3dv(v * 4.3) + 0.12
 return lerpf(plain + (h - plain) * 0.12, h, smoothstep(0.55, 1.5, near) if near < 1.5 else 1.0)

func sculpt(h, v, cell, c, plain, sea, dye):
 if not _marks.has(c):
  var near = []
  var beside = [c] + cell.adj
  for i in patch(c, 2):
   var k = tiles[i].get("natural_id", -1)
   if i not in beside and not Landmarks.GROWN.has(k): continue
   # A wonder of several tiles is one piece of ground, worked out once from its heart.
   var at = tiles[i].wonder_center if k in Landmarks.WHOLE else i
   if (k == 4 or Landmarks.REACH.has(k)) and [k, at] not in near: near.append([k, at])
   if tiles[i].has("crater"): near.append([-1, i])
  # Always in the same order, so that both sides of an edge come out alike.
  near.sort()
  _marks[c] = near
 h = ease_in(h, v, c, plain)
 for m in _marks[c]:
  var t = tiles[m[1]]
  var d = v.distance_to(t.p) / spacing if m[0] not in Landmarks.WHOLE else Landmarks.whole_gap(self, m[1], v)
  if m[0] == 4: h = kilimanjaro(h, v, t, m[1], d, plain)
  elif m[0] == -1:
   # Struck from the sky. The scar stays for good, though grass returns to it.
   if d < 0.8:
    var n1 = detail.get_noise_3dv(v * 6.0)
    h = unlift(Landmarks.crater(lift(h), lift(maxf(0.09, plain)), d, t.crater, 1.0, n1, detail.get_noise_3dv(v * 19.0)))
    Landmarks.stain(dye, Landmarks.LAVA, 0.55 * (1.0 - smoothstep(t.crater * 0.8, t.crater * 2.4, d + 0.12 * n1)))
  elif d < Landmarks.reach(m[0]): h = Landmarks.shape(self, m[0], m[1], v, d, h, plain, sea, dye)
 if cell.kind == "Plains": h = landforms(h, v, cell, c)
 var lines = canyon_line(cell, c)
 if lines:
  var gap = INF
  for line in lines:
   for k in line.size() - 1:
    var ab = line[k + 1] - line[k]
    gap = minf(gap, v.distance_to(line[k] + ab * clampf((v - line[k]).dot(ab) / ab.length_squared(), 0.0, 1.0)) / spacing)
  var reach = gap
  var hold = 1.0 - smoothstep(0.42, 0.95, reach)
  if hold > 0.0:
   # A flat plateau cut by a terraced gorge whose side canyons bite into the rim.
   var bite = 0.16 * absf(ridges.get_noise_3dv(v * 2.6)) + 0.04 * detail.get_noise_3dv(v * 7.0)
   var q = clampf((gap + bite - 0.05) / 0.3, 0.0, 1.0)
   var steps = q * 5.0
   var stair = (floor(steps) + smoothstep(0.55, 0.95, fposmod(steps, 1.0))) / 5.0
   # The rim is as high as the plateau it is cut into, and no higher.
   var rim: float = maxf(0.07, plain)
   h = lerpf(h, 0.025 + (rim - 0.025) * lerpf(q, stair, 0.8), hold)
 return h

var _gorges = {}
## The gorge is cut along the river itself: the very curve its water follows through each canyon tile, from the
## border where it enters to the border where it leaves.
func canyon_line(cell, c):
 if _gorges.has(c): return _gorges[c]
 var out = []
 if ([c] + cell.adj).any(func(i): return tiles[i].get("natural_id", -1) == 7):
  var group = []
  for i in [c] + cell.adj:
   for j in [i] + tiles[i].adj: if tiles[j].get("natural_id", -1) == 7 and j not in group: group.append(j)
  for j in group:
   var up = river_stem(j)
   if up >= 0 and up not in group: out.append(gorge_reach(up, 16, 32))
   if tiles[j].river >= 0: out.append(gorge_reach(j, 0, 32 if tiles[j].river in group else 16))
 _gorges[c] = out
 return out

func gorge_reach(j, from, to):
 var ab = tiles[tiles[j].river].p - tiles[j].p
 var pts = river_course(j, tiles[j], tiles[j].p, ab, ab.cross(tiles[j].p).normalized())
 var out = PackedVector3Array()
 for k in range(from, to + 1, 2): out.append(pts[k])
 return out

func karst_towers(v: Vector3, cell, c: int) -> float:
 var axes: Vector3 = cell.p.cross(Vector3.UP).normalized()
 if axes.length_squared() < 0.5: axes = Vector3.RIGHT
 var other: Vector3 = axes.cross(cell.p)
 var along: Vector3 = v - cell.p
 var x: float = along.dot(axes) / spacing
 var y: float = along.dot(other) / spacing
 var out: float = 0.0
 for k in 6:
  var hk: float = fmod(float(c) * 0.618034 + k * 0.381966, 1.0)
  var ang: float = k * 1.047 + hk * 1.9
  var rad: float = 0.12 + 0.26 * fmod(hk * 5.3, 1.0)
  var dd: float = Vector2(x - cos(ang) * rad, y - sin(ang) * rad).length()
  var tower: float = (1.0 - smoothstep(0.055 + 0.03 * hk, 0.115 + 0.03 * hk, dd)) * (0.09 + 0.1 * fmod(hk * 3.7, 1.0))
  out = maxf(out, tower)
 return out * (1.0 - smoothstep(0.42, 0.56, v.distance_to(cell.p) / spacing))



static func lift(h: float) -> float: return h if h <= 0.025 else 0.025 + 0.92 * (h - 0.025) / (1.0 + 0.6 * (h - 0.025))
static func unlift(y: float) -> float: return y if y <= 0.025 else 0.025 + (y - 0.025) / (0.92 - 0.6 * (y - 0.025))



## Every land keeps one shore where a boat can be drawn up, however steep the rest of it is.
func assign_havens():
 var seen = {}
 walls.clear()
 for i in tiles.size():
  tiles[i].erase("haven")
 for i in tiles.size():
  if tiles[i].water or seen.has(i): continue
  var land = [i]
  seen[i] = true
  var open = false
  var best = []
  for x in land:
   for a in tiles[x].adj:
    if not tiles[a].water:
     if not seen.has(a):
      seen[a] = true
      land.append(a)
    elif tiles[a].kind != "Lake":
     if not edge_cliff(x, a): open = true
     else:
      # The lowest stretch of the wall makes the best landing, away from the mountains if it can be.
      var cost = edge_rise(x, a) + (10.0 if tiles[x].kind == "Mountains" else 0.0)
      if best.is_empty() or cost < best[0]: best = [cost, x, a]
  if not open and best: tiles[best[1]].haven = best[2]
 for i in tiles.size():
  if tiles[i].get("islet", false): walls[i] = tiles[i].adj.map(func(a): return 1.0 if edge_cliff(i, a) else 0.0)

## Which edges of each lone island are cliffs, in the order of its neighbours.
var walls = {}
func assign_coasts():
 # On the true Earth the shores are the real ones.
 # On a drawn map they stand as they were painted.
 shores = Shores.survey(self) if Earth.on(self) else Paint.shores(self)
 assign_havens()
 for i in tiles.size():
  var t = tiles[i]
  if t.water: continue
  var sea = t.adj.any(func(a): return tiles[a].water and tiles[a].kind != "Lake" and tiles[a].bio != "Sea ice")
  if not sea:
   t.erase("cliff")
   continue
  if t.adj.any(func(a): return edge_cliff(i, a)): t.cliff = true
  else: t.erase("cliff")

var shore_noise: FastNoiseLite
var shores = PackedFloat32Array()
## Above zero the shore stands up, below it lies flat. `c` is the cell that asks, or one beside it.
func shore_rise(v: Vector3, c: int) -> float:
 if shore_noise == null: grain()
 var own: float = shore_noise.get_noise_3dv(v)
 if shores.is_empty(): return own
 var near: Array = tiles[c].adj
 var r2: float = spacing * spacing * 1.08
 var sum: float = 0.0
 var total: float = 0.0
 for k: int in near.size() + 1:
  var id: int = c if k == 0 else near[k - 1]
  var g: float = 1.0 - v.distance_squared_to(tiles[id].p) / r2
  if g <= 0.0: continue
  g *= g
  sum += g
  total += g * (shores[id] if not rims.has(id) else rim(id, v))
 return 0.15 * own + (0.3 * total / sum if sum > 0.0 else 0.0)


## The sides of the tiles that are cliff on some and beach on others, and how steep such a tile is toward `v`.
var rims = {}
func rim(id: int, v: Vector3) -> float:
 var row: PackedFloat32Array = rims[id]
 var t = tiles[id]
 var sum: float = 0.0
 var total: float = 0.0
 for k: int in row.size():
  if row[k] == 0.0: continue
  var g: float = 1.0 - v.distance_squared_to((t.p + tiles[t.adj[k]].p) * 0.5) / (spacing * spacing * 0.36)
  if g <= 0.0: continue
  sum += g * g
  total += g * g * row[k]
 return total / sum if sum > 0.0 else 0.0

## The shore of the White Cliffs is a wall from end to end.
func chalk_shore(v, cell, c):
 var out = 0.0
 for i in [c] + cell.adj:
  if tiles[i].get("natural_id", -1) in [17, 34]: out = maxf(out, 1.0 - smoothstep(0.72, 0.98, v.distance_to(tiles[i].p) / spacing))
 return out

func cliff_soft(v: Vector3, c: int) -> float: return maxf(smoothstep(-0.13, 0.12, shore_rise(v, c)), chalk_shore(v, tiles[c], c))



## Mountains that stand with their feet in the sea are lower than those inland, so that they end in
## cliffs and headlands, not in spikes.
var seaside_of = {}
func seaside(id):
 if not seaside_of.has(id):
  var t = tiles[id]
  var n = 0
  for a in t.adj: if tiles[a].water and tiles[a].kind != "Lake": n += 1
  seaside_of[id] = 1.0 if t.get("natural_id", 0) > 0 else lerpf(1.0, 0.85 if t.kind == "Volcano" else 0.78, minf(1.0, n / 2.0))
 return seaside_of[id]

func edge_cliff(a, b):
 var u = tiles[a]
 var o = tiles[b]
 if u.water == o.water: return false
 var land = u if not u.water else o
 var sea = o if not u.water else u
 if sea.kind == "Lake" or sea.bio == "Sea ice" or land.bio in ["Mangroves"] + WETLANDS: return false
 if land.river == (b if not u.water else a): return false
 if land.has("shore"): return land.shore == "c" or land.shore != "b" and Paint.wall(land.shore, land.adj.find(b if not u.water else a))
 if land.has("haven") and land.haven == (b if not u.water else a): return false
 if land.get("natural_id", -1) in [17, 34]: return true
 return edge_rise(a, b) > 0.01

## How steep one edge is. The edges of a lone island differ more among themselves, so that few are all wall.
func edge_rise(a, b) -> float:
 var v: Vector3 = (tiles[a].p + tiles[b].p).normalized()
 var out: float = shore_rise(v, a)
 if tiles[a].get("islet", false) or tiles[b].get("islet", false): out += 0.35 * detail.get_noise_3dv(v * 1.4)
 return out

func local_island(v, d):
 var edge = detail.get_noise_3dv(v * 3.6)
 return (1.0 - smoothstep(0.34, 0.5, d)) * (0.046 * edge + 0.035 - 0.087 * smoothstep(0.19, 0.44, d + 0.14 * edge))

## Land beside a navigable river, close enough to draw on it.
func riverside(t): return not t.water and t.river < 0 and t.adj.any(func(j): return tiles[j].get("navigable", false) and not tiles[j].water)

## The food of land by its biome. The same everywhere and all year: no soil, rain, warmth or season comes into it.
const FOOD = {"Grassland": 2, "Savannah": 2, "Forest": 2, "Jungle": 2, "Swamp": 2, "Marsh": 2, "Bog": 2, "Mangroves": 2, "Wetland": 2, "Taiga": 1, "Tundra": 1, "Desert": 0, "Ice": 0,
"Shallow ocean": 2, "Lake": 2, "Deep ocean": 1, "Abyss": 1, "Sea ice": 0}
## What a tile feeds and why: [name, food]. Hills give 1 less, a river 2, the bank of a great river 1, an oasis 2, a lake beside desert 1, animals, crops
## and fish 1, a farm 2. `res` is the resource that can be seen there.
func food_parts(t, res = null):
 if t.kind in ["Mountains", "Volcano"] or t.bio == "Sea ice" or t.kind == "Sea ice": return []
 if res == null: res = t.res
 var out = []
 var ground = FOOD.get(t.bio, FOOD.get(t.kind, 2))
 if ground: out.append([t.bio.to_lower(), ground])
 # Hills cost a tile one food, but not in the cold, where there is only one to lose.
 if t.kind == "Hills" and ground and t.bio not in ["Taiga", "Tundra"]: out.append(["hills", -1])
 if t.river >= 0: out.append(["river", 2])
 elif riverside(t): out.append(["fresh water", 1])
 if t.get("oasis", false): out.append(["oasis", 2])
 if t.bio == "Desert" and not t.water and t.adj.any(func(j): return tiles[j].kind == "Lake"): out.append(["lake", 1])
 if res in ANIMALS or res in PLANTS or res == "Fish": out.append([res.to_lower(), 1])
 if t.improvement == "Farm": out.append(["farm", 2])
 return out

func tile_food(t, res = null):
 var food = 0
 for e in food_parts(t, res): food += e[1]
 return maxi(0, food)



var _arch = {}
func arch_site(i):
 if _arch.has(i): return _arch[i]

 if true: return null
 var t = tiles[i]
 var site = null
 if not t.water and t.bio in ["Desert", "Savannah", "Grassland"] and t.kind == "Mountains" and not t.has("natural_id") and absi(hash([i, world_seed, "arch"])) % (2 if t.bio == "Desert" else 4) == 0:
  var ref = Vector3.UP if absf(t.p.y) < 0.9 else Vector3.RIGHT
  var east = ref.cross(t.p).normalized()
  var north = t.p.cross(east)
  var ang = fmod(float(i) * 2.399963, TAU)

  var out = east * cos(ang) + north * sin(ang)
  var c = (t.p + out * 0.21 * spacing).normalized()
  var along = out.cross(c).normalized()
  var hid = fmod(float(i) * 0.6180339, 1.0)
  site = [c, along, 0.3 + 0.05 * hid, 0.22 + 0.07 * hid]
 _arch[i] = site
 return site



## Ties neighbouring mountains into one range. A broad saddle links every pair of peaks almost at the
## height of the peaks themselves, and where mountains stand on all sides the ground between them is
## lifted into a high plateau instead of falling back to the plain.
## Whatever the shore, the climate and the range around it have made of a mountain, it must still read as
## one: every mountain tile keeps a peak of its own that stands clear of the hills and of its own saddles.
func stand(h: float, v: Vector3, cell: Dictionary, c: int, sea: float) -> float:
 var y: float = lift(h)
 for k in cell.adj.size() + 1:
  var id = c if k == 0 else cell.adj[k - 1]
  var t = tiles[id]
  if t.kind != "Mountains" or t.get("natural_id", -1) in Landmarks.PEAKS: continue
  var hid: float = fmod(float(id) * 0.6180339, 1.0)
  var hid2: float = fmod(float(id) * 0.7548776, 1.0)
  var ax = Landmarks.axes(t.p)
  var off: Vector3 = (v - t.p) / spacing - ax[0] * (hid - 0.5) * 0.2 - ax[1] * (hid2 - 0.5) * 0.2
  var d: float = off.length()
  if d > 0.56: continue
  var n1: float = detail.get_noise_3dv(v * 6.0)
  var turn: float = atan2(off.dot(ax[0]), off.dot(ax[1]))
  # Three or four ribs run down from the top, hollowed between, and break up lower down.
  var ribs: float = 3.0 + float(id % 2)
  var rib: float = pow(absf(cos(turn * ribs * 0.5 + hid * 6.0 + 1.2 * n1)), 2.5)
  # In a range a ridge runs out toward every neighbour, so the crest line carries on from peak to peak.
  if d > 0.02:
   for a in t.adj:
    if tiles[a].kind != "Mountains": continue
    rib = maxf(rib, smoothstep(0.8, 0.99, off.dot((tiles[a].p - t.p).normalized()) / d + 0.05 * n1))
  var r: float = d * (1.3 - 0.52 * rib) + 0.05 * n1 + 0.014 * detail.get_noise_3dv(v * 19.0)
  var foot: float = lift(clampf(t.get("base", 0.1), 0.04, 0.24) + 0.35 * maxf(0.0, t.get("base", 0.1) - 0.24))
  var tall: float = 0.42 + 0.19 * hid2
  var peak: float = foot - 0.04 + tall * pow(clampf(1.0 - r / 0.54, 0.0, 1.0), 0.95 + 0.35 * hid)
  peak = lerpf(peak, y, smoothstep(0.42, 0.56, d))
  y = lerpf(y, Landmarks.smax(y, peak, 0.03), 1.0 - smoothstep(0.25, 0.7, sea))
 return unlift(y)

func join_range(summit: float, v: Vector3, cell: Dictionary, c: int, share: float) -> float:
 var ids = [c]
 ids.append_array(cell.adj)
 var out: float = 0.0
 for a in ids:
  if tiles[a].kind != "Mountains": continue
  for b in tiles[a].adj:
   if b <= a or not ids.has(b) or tiles[b].kind != "Mountains": continue
   var pa: Vector3 = tiles[a].p
   var ab: Vector3 = tiles[b].p - pa
   var f: float = clampf((v - pa).dot(ab) / ab.length_squared(), 0.0, 1.0)
   var hs: float = fmod(float(a * 31 + b * 17) * 0.6180339, 1.0)
   # The ridge line swings from side to side between the peaks.
   var sway: Vector3 = ab.cross(pa).normalized() * spacing * (hs - 0.5) * 0.24 * sin(PI * f)
   var ds: float = v.distance_to(pa + ab * f + sway) / spacing
   var high: float = lerpf(peak_height(a) * seaside(a), peak_height(b) * seaside(b), f)
   var crest: float = high * (0.96 - (0.1 + 0.15 * hs) * sin(PI * f)) * (1.0 + 0.22 * detail.get_noise_3dv(v * 6.0))
   out = maxf(out, crest * pow(1.0 - smoothstep(0.0, 0.44 + 0.08 * hs, ds), 1.7))
 var high_plain: float = 0.08 * smoothstep(0.5, 0.96, share) * (1.0 + 0.35 * detail.get_noise_3dv(v * 3.0))
 # Broken crests keep the long ridges from looking poured.
 var edge: float = 1.0 - absf(ridges.get_noise_3dv(v * 4.6 + Vector3(6.0, 2.0, 7.0)))
 var body: float = maxf(out, high_plain)
 body += minf(1.0, body * 6.0) * 0.07 * (edge * edge - 0.4)
 return maxf(0.0, -smin(-summit * 1.12, -body, 0.035)) if out + high_plain > 0.0 else summit


func lake_field(v: Vector3, cell: Dictionary, c: int):
 var ids = []
 if cell.kind == "Lake": ids.append(c)
 for a in cell.adj:
  if tiles[a].kind == "Lake": ids.append(a)
 if ids.is_empty(): return null
 var best: float = 9.0
 var level = tiles[ids[0]].level
 for a in ids:
  var t = tiles[a]
  var dd: float = v.distance_to(t.p) / spacing
  if dd < best:
   best = dd
   level = t.level
  for b in t.adj:
   if b <= a or not ids.has(b): continue
   var ab: Vector3 = tiles[b].p - t.p
   var f: float = clampf((v - t.p).dot(ab) / ab.length_squared(), 0.0, 1.0)
   best = minf(best, v.distance_to(t.p + ab * f) / spacing)
 # Arms, coves and points at several scales. The shore keeps well inside the tile, so land runs all
 # the way round the water and no lake shows the shape of its cell.
 var x: float = best - 0.36 + 0.24 * detail.get_noise_3dv(v * 1.9 + Vector3(3.7, 8.8, 1.2)) + 0.13 * detail.get_noise_3dv(v * 4.4) + 0.03 * detail.get_noise_3dv(v * 13.0)
 # Whatever the noise says there is water in the middle and dry ground at the rim beyond.
 x = clampf(x, best - 0.5, best - 0.17)
 return [1.0 - smoothstep(-0.03, 0.015, x), level, x, best]


## Rivers run as one curve from source to mouth. Every tile centre a river passes through has one
## bend point and one heading, shared by the water that arrives and the water that leaves, so
## neither the cut in the land nor the surface shows where one stretch ends and the next begins.
var _course = {}
var _stems = {}
var _knots = {}
var _miles = {}
func clear_courses():
 fresh()
 _course.clear()
 _stems.clear()
 _knots.clear()
 _miles.clear()
 _gorges.clear()
 _facets.clear()

## The largest stream feeding each tile.
func river_stem(i):
 if _stems.is_empty():
  for j in tiles.size():
   var t = tiles[j]
   if t.river < 0: continue
   var old = _stems.get(t.river, -1)
   if old < 0 or tiles[old].get("flow", 0.0) < t.get("flow", 0.0): _stems[t.river] = j
 return _stems.get(i, -1)

## Where a river crosses a tile, and which way it is heading there.
func river_knot(i, from):
 if _knots.has(i): return _knots[i]
 var t = tiles[i]
 var up = river_stem(i)
 var ahead
 if t.river >= 0 and not t.water:
  var out = (tiles[t.river].p - t.p).normalized()
  ahead = out if up < 0 else ((t.p - tiles[up].p).normalized() + out)
  if ahead.length() < 0.3: ahead = out
 else: ahead = t.p - tiles[from].p
 ahead = (ahead - t.p * ahead.dot(t.p)).normalized()
 var side = ahead.cross(t.p)
 var p = t.p
 if t.water: return [p, ahead]
 if up < 0 and t.has("inlet"):
  # Out of a lake: the river begins at the shore and heads straight for its valley.
  var from_lake = (t.p - tiles[t.inlet].p).normalized()
  _knots[i] = [(t.p - from_lake * spacing * 0.5).normalized(), (from_lake + ahead * 0.35).normalized()]
  return _knots[i]
 if up < 0:
  # Springs rise a little way off the middle and swing toward the valley.
  ahead = ahead.rotated(t.p, (fmod(i * 0.618, 1.0) - 0.5) * 1.5)
 else: p = (p + side * spacing * 0.2 * signf(sin(i * 2.4)) * (0.5 + 0.5 * fmod(i * 0.755, 1.0)) * (0.55 if t.kind == "Hills" else 1.0)).normalized()
 _knots[i] = [p, ahead]
 return _knots[i]

func river_course(id, t, a, ab, sd):
 var key = [id, t.river]
 if _course.has(key): return _course[key]
 var pts = PackedVector3Array()
 var amp = 0.0
 var k0 = river_knot(id, id)
 var k1 = river_knot(t.river, id)
 var reach = ab.length()
 var into = k1[1]
 if river_stem(t.river) != id:
  # A tributary leans into the main stream instead of doubling back to face it.
  into = into.lerp((k1[0] - k0[0]).normalized(), 0.6).normalized()
 # A marsh takes a river in as a lake does.
 var to_pool = t.get("outlet", "") == "Wetland" or tiles[t.river].kind == "Lake"
 var to_sea = tiles[t.river].water or to_pool
 if to_sea: into = (k1[0] - k0[0]).normalized()
 var small = t.get("width", 0.06) < 0.08
 # Below Victoria Falls the Zambezi runs in a zigzag of gorges, each cut along a joint in the basalt.
 var zigzag = t.get("natural_id", -1) == 1 and t.wonder_center != id
 var phase = fmod(float(id) * 2.399963, TAU)
 # Lowland rivers wander in wide loops; valleys in the hills hold theirs closer.
 var swing = (0.118 if small else 0.08) if t.kind == "Plains" else 0.062
 if t.get("canyon", false) or t.get("falls", false): swing = 0.045
 var along = ab.normalized()
 for n in 33:
  var f = n / 32.0
  var f2 = f * f
  var f3 = f2 * f
  var v = k0[0] * (2.0 * f3 - 3.0 * f2 + 1.0) + k0[1] * reach * 1.15 * (f3 - 2.0 * f2 + f) + k1[0] * (3.0 * f2 - 2.0 * f3) + into * reach * 1.15 * (f3 - f2)
  # Meanders die away with zero slope at both ends.
  var calm = smoothstep(0.0, 0.3, f) * smoothstep(1.0, 0.7, f)
  # The last reach runs straight out, so the mouth opens toward the sea.
  # Before still water the loops ease off sooner.
  if to_pool: calm *= 0.7 * (1.0 - smoothstep(0.15, 0.45, f))
  elif to_sea: calm *= 1.0 - smoothstep(0.32, 0.6, f)
  var bend = TAU * f * 1.75 + phase
  if zigzag:
   var x = f * 2.6
   v += sd * spacing * 0.17 * calm * (asin(0.97 * sin(PI * x)) / 1.33)
   v = v.normalized()
   amp = maxf(amp, v.distance_to((a + ab * f).normalized()) / spacing)
   pts.append(v)
   continue
  v += sd * spacing * swing * calm * (sin(bend) + 0.35 * sin(TAU * f * 3.1 + phase * 1.7))
  # Each bend overhangs the valley a little, as loops do when their outer banks wear back.
  v -= along * spacing * swing * 0.42 * calm * sin(2.0 * bend)
  v = v.normalized()
  amp = maxf(amp, v.distance_to((a + ab * f).normalized()) / spacing)
  pts.append(v)

 pts.append(Vector3(amp + 0.55, 0.0, 0.0))
 _course[key] = pts
 return pts

## Point on the river leaving tile id, f of the way to the next tile, with its left bank direction.
func river_at(id, f):
 var t = tiles[id]
 var ab = tiles[t.river].p - t.p
 var pts = river_course(id, t, t.p, ab, ab.cross(t.p).normalized())
 var x = clampf(f, 0.0, 1.0) * 32.0
 var k = mini(int(x), 31)
 var v = pts[k].lerp(pts[k + 1], x - k).normalized()
 # Headings are blended from point to point, so the banks turn smoothly.
 var here = pts[k + 1] - pts[maxi(0, k - 1)]
 var there = pts[mini(32, k + 2)] - pts[k]
 return [v, here.normalized().lerp(there.normalized(), x - k).cross(v).normalized()]

## Distance from the start of a tile's river down to the mouth, so ripples run on across tiles.
func river_miles(id):
 var chain = []
 var j = id
 while j >= 0 and tiles[j].river >= 0 and not _miles.has(j) and not chain.has(j) and chain.size() < 400:
  chain.append(j)
  j = tiles[j].river
 var sum = _miles.get(j, 0.0)
 while chain:
  j = chain.pop_back()
  var pts = river_course(j, tiles[j], tiles[j].p, tiles[tiles[j].river].p - tiles[j].p, (tiles[tiles[j].river].p - tiles[j].p).cross(tiles[j].p).normalized())
  for n in 32: sum += pts[n].distance_to(pts[n + 1]) * 10.0
  _miles[j] = sum
 return _miles.get(id, 0.0)


func river_feeds():
 var fed = {}
 for t in tiles:
  if t.river >= 0: fed[t.river] = fed.get(t.river, 0) + 1
 return fed



func branch_length(i, fed, _nav):
 var n = 0
 var j = i
 var seen = {}
 while j >= 0 and not seen.has(j):
  var t = tiles[j]
  if t.water or t.river < 0: break
  if j != i and fed.get(j, 0) >= 2: break
  seen[j] = true
  n += 1
  j = t.river
 return n

func navigable_branch(i, nav_fed):
 var run = []
 var j = i
 while j >= 0 and not run.has(j):
  var t = tiles[j]
  if t.water or not t.get("navigable", false): break
  if j != i and nav_fed.get(j, 0) >= 2: break
  run.append(j)
  j = t.river if t.river >= 0 else -1
 return run


func lengthen_branch(i):
 var best = -1
 for j in tiles[i].adj:
  var u = tiles[j]
  if u.water or u.river >= 0 or u.kind in ["Mountains", "Volcano"] or j in starts or u.has("natural_id"): continue
  if tiles[i].adj.has(j) and (best < 0 or u.base > tiles[best].base): best = j
 if best < 0: return false
 tiles[best].river = i
 tiles[best].flow = maxf(tiles[best].get("flow", 1.0), 1.0)
 return true



func assign_oases():
 var picks = []
 var desert = 0
 for i in tiles.size():
  var t = tiles[i]
  t.erase("oasis")
  if t.water or t.bio != "Desert" or t.kind != "Plains": continue
  desert += 1
  if t.river >= 0 or t.has("natural_id") or i in starts: continue
  if t.adj.any(func(a): return tiles[a].water or tiles[a].river == i): continue
  var around = 0.0
  var ridge = 0
  for a in t.adj:
   around += tiles[a].base
   if tiles[a].kind in ["Hills", "Mountains"]: ridge += 1
  var hollow = around / t.adj.size() - t.base
  if hollow <= 0.0 and ridge == 0: continue
  picks.append([hollow * 40.0 + 0.35 * ridge + 0.4 * fmod(absf(float(hash([i, world_seed, "oasis"]))) * 0.0001, 1.0), i])
 picks.sort_custom(func(a, b): return a[0] > b[0])

 var room = maxi(1, roundi(desert / 14.0))
 for p in picks:
  if room <= 0: break
  var t = tiles[p[1]]
  if t.adj.any(func(a): return tiles[a].get("oasis", false)): continue
  t.oasis = true
  # The spring lies barely lower than the desert around it.
  var around = 0.0
  for a in t.adj: around += minf(tiles[a].base, t.base + 0.06)
  t.base = maxf(t.base, around / t.adj.size() - 0.008)
  room -= 1

## The height a tile's country is built on. High ranges stand on lower ground than their mean height, so
## that there are valleys between the peaks.
func footing(t):
 var ground = t.get("base", t.height)
 return 0.24 + (ground - 0.24) * 0.35 if ground > 0.24 and t.kind == "Mountains" else ground

## An oasis lies at the mean height of the country around it, never in a pit of its own.
func oasis_ground(t):
 var around = 0.0
 for a in t.adj: around += footing(tiles[a])
 return maxf(t.base, around / t.adj.size())
func oasis_level(t): return oasis_ground(t) - 0.008
