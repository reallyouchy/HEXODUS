extends RefCounted
## A map drawn by hand: how it is written down, how a brush changes a tile, and how it becomes a world to play on.
## A map is plain data and fits in JSON: its size as `Planet.generate` takes it ("freq" or "depth"), then one letter for each tile
## in "kind" and "bio", the side a river leaves by in "river" (0 to 5, "." for none), and "res" as {name: [tiles]}.
const Works = preload("res://src/works.gd")
const KINDS = {"d": "Deep ocean", "s": "Shallow ocean", "l": "Lake", "p": "Plains", "h": "Hills", "m": "Mountains", "v": "Volcano"}
const BIOS = {"g": "Grassland", "a": "Savannah", "d": "Desert", "f": "Forest", "j": "Jungle", "t": "Taiga", "u": "Tundra", "i": "Ice", "m": "Marsh", "w": "Swamp", "b": "Bog",
 "c": "Coral reef", "k": "Kelp forest", "s": "Seagrass", "x": "Sea ice", "y": "Abyss", "n": "Mangroves", "e": "Estuary", ".": ""}
const LAND_BIOS = ["Grassland", "Savannah", "Desert", "Forest", "Jungle", "Taiga", "Tundra", "Ice", "Marsh", "Swamp", "Bog"]
const SEA_BIOS = ["Coral reef", "Kelp forest", "Seagrass", "Sea ice"]
const MIRES = ["Marsh", "Swamp", "Bog"]
const LADDER = ["Deep ocean", "Shallow ocean", "Plains", "Hills", "Mountains"]
const SEA_LIFE = ["Fish", "Crabs", "Lobsters", "Whales", "Pearls", "Dyes", "Sea turtles", "Oil"]
## What the ground of each kind of country is like: [coldest, warmest, wetness].
const CLIMATE = {"Ice": [-0.1, -0.01, 0.3], "Tundra": [0.04, 0.19, 0.3], "Taiga": [0.22, 0.4, 0.45], "Grassland": [0.42, 0.8, 0.31], "Forest": [0.42, 0.8, 0.55], "Savannah": [0.71, 0.95, 0.24],
 "Desert": [0.45, 1.0, 0.08], "Jungle": [0.82, 1.05, 0.75], "Marsh": [0.42, 0.75, 0.6], "Swamp": [0.67, 1.0, 0.75], "Bog": [0.2, 0.45, 0.6], "Sea ice": [-0.1, 0.03, 1.0]}
const EMPTY = "."

static func flip(d):
 var out = {}
 for k in d: out[d[k]] = k
 return out

static func size_of(map): return {"freq": int(map.freq)} if map.has("freq") else {"depth": int(map.get("depth", 4))}
static func count_of(map): return 10 * int(map.freq) * int(map.freq) + 2 if map.has("freq") else 10 * int(pow(4, int(map.get("depth", 4)))) + 2
## The settings of a new game on this map.
static func settings(map):
 var out = size_of(map)
 out.merge({"type": "earth", "wonders": [], "paint": map})
 return out

## Whether this is a map that can be read. A shared file may hold anything.
static func sound(map):
 if not map is Dictionary: return false
 for k in ["freq", "depth"]: if map.has(k) and not (map[k] is int or map[k] is float): return false
 if not map.has("freq") and not map.has("depth"): return false
 if map.has("freq") and (map.freq < 4 or map.freq > 60) or map.has("depth") and (map.depth < 2 or map.depth > 6): return false
 for k in ["kind", "bio", "river"]: if not map.get(k) is String or map[k].length() != count_of(map): return false
 return map.get("res", {}) is Dictionary

## The world as a map to keep or send.
static func read(w, size):
 var kinds = flip(KINDS)
 var bios = flip(BIOS)
 var kind = PackedStringArray()
 var bio = PackedStringArray()
 var river = PackedStringArray()
 var res = {}
 for i in w.tiles.size():
  var t = w.tiles[i]
  kind.append(kinds.get(t.kind, "p"))
  bio.append(bios.get(t.bio, EMPTY))
  river.append(EMPTY if t.river < 0 else str(t.adj.find(t.river)))
  if t.res: res.get_or_add(t.res, []).append(i)
 var out = size.duplicate()
 out.merge({"kind": "".join(kind), "bio": "".join(bio), "river": "".join(river), "res": res})
 return out

## Puts the map on a bare grid.
static func write(w, map):
 for i in w.tiles.size():
  var t = w.tiles[i]
  t.kind = KINDS.get(map.kind[i], "Plains")
  t.water = t.kind in ["Deep ocean", "Shallow ocean", "Lake"]
  t.bio = BIOS.get(map.bio[i], "")
  if t.kind == "Lake": t.bio = "Lake"
  elif t.water and (t.bio == "" or t.bio in LAND_BIOS): t.bio = t.kind
  elif not t.water and t.bio not in LAND_BIOS: t.bio = "Grassland"
  t.res = ""
  var side = map.river[i]
  t.river = t.adj[int(side)] if side.is_valid_int() and int(side) < t.adj.size() and not t.water else -1
 for k in map.get("res", {}):
  if not Works.RES.has(k): continue
  for i in map.res[k]: if int(i) >= 0 and int(i) < w.tiles.size(): w.tiles[int(i)].res = k

## An open ocean of the given size, ready to be drawn on.
static func blank(w, size):
 w.clear(size)
 w.lay_grid()
 w.set_grid()
 for t in w.tiles:
  t.kind = "Deep ocean"
  t.bio = t.kind
  t.water = true

static func warmth(t): return 1.05 - 1.12 * pow(absf(asin(clampf(t.p.y, -1.0, 1.0))) / (PI * 0.5), 1.35)
## The country that would grow at this latitude if nobody chose.
static func usual(t):
 var h = warmth(t)
 var far = absf(asin(clampf(t.p.y, -1.0, 1.0))) / (PI * 0.5)
 if h < 0.03: return "Ice"
 if h < 0.2: return "Tundra"
 if h < 0.41: return "Taiga"
 if far < 0.12: return "Jungle"
 if far < 0.2: return "Savannah"
 if far < 0.34: return "Desert"
 return "Forest" if far > 0.5 else "Grassland"

static func fits(k, t):
 if t.kind in ["Mountains", "Volcano", "Deep ocean", "Lake"]: return false
 return k in SEA_LIFE if t.water else k not in SEA_LIFE or k == "Oil"

## The brushes. Each keeps the tile whole: no river in the sea, no marsh on a hill, no wheat under water.
static func set_kind(w, i, kind):
 var t = w.tiles[i]
 var was = t.water
 t.kind = kind
 t.water = kind in ["Deep ocean", "Shallow ocean", "Lake"]
 if t.water: t.bio = kind
 elif was: t.bio = usual(t)
 if kind != "Plains" and t.bio in MIRES: t.bio = {"Marsh": "Grassland", "Swamp": "Forest", "Bog": "Taiga"}[t.bio]
 if t.water or kind in ["Mountains", "Volcano"]: t.river = -1
 if kind in ["Mountains", "Volcano"]: for a in t.adj: if w.tiles[a].river == i: w.tiles[a].river = -1
 if t.res and not fits(t.res, t): t.res = ""

static func step(w, i, by):
 var t = w.tiles[i]
 var at = LADDER.find({"Lake": "Shallow ocean", "Volcano": "Mountains"}.get(t.kind, t.kind))
 var to = LADDER[clampi(at + by, 0, LADDER.size() - 1)]
 if to != t.kind and not (t.kind == "Volcano" and by > 0): set_kind(w, i, to)

static func set_bio(w, i, bio):
 var t = w.tiles[i]
 if bio in SEA_BIOS:
  if t.water and t.kind != "Lake" and (t.kind == "Shallow ocean" or bio == "Sea ice"): t.bio = bio
 elif t.water:
  if bio == "": t.bio = t.kind
 elif bio == "": t.bio = usual(t)
 elif bio not in MIRES or t.kind == "Plains": t.bio = bio

static func set_res(w, i, res):
 var t = w.tiles[i]
 if res == "" or fits(res, t): t.res = res

## Whether water leaving j ever comes back to i.
static func circles(w, i, j):
 for n in w.tiles.size():
  if j == i: return true
  if j < 0 or w.tiles[j].water: return false
  j = w.tiles[j].river
 return true

## Sends the river of tile i on into its neighbour j.
static func flow(w, i, j):
 var t = w.tiles[i]
 if t.water or t.kind in ["Mountains", "Volcano"] or w.tiles[j].kind in ["Mountains", "Volcano"] or j not in t.adj or circles(w, i, j): return false
 t.river = j
 return true

## A river needs an end: the sea, a lake or a marsh. One that stops on dry ground runs dry when the game begins.
static func runs_dry(w, i):
 var j = i
 for n in w.tiles.size():
  var t = w.tiles[j]
  if t.water: return false
  if t.river < 0: return t.bio not in MIRES
  j = t.river
 return true

## Everything the game knows of a tile that a map does not say. Called while a world is made, in place of what the plates and
## winds would have given. Returns the tiles a people could begin on.
static func lay(w, map):
 write(w, map)
 var T = w.tiles
 # How far from the shore each tile lies: the land rises inland.
 var inland = PackedInt32Array()
 inland.resize(T.size())
 inland.fill(-1)
 var front = []
 for i in T.size():
  if T[i].water:
   inland[i] = 0
   front.append(i)
 for i in front:
  for a in T[i].adj:
   if inland[a] < 0:
    inland[a] = inland[i] + 1
    front.append(a)
 var feeds = PackedInt32Array()
 feeds.resize(T.size())
 for i in T.size():
  var t = T[i]
  for k in ["lake", "level"]: if t.has(k): t[k] = 0.0
  t.form = ""
  t.volcanic = t.kind == "Volcano"
  t.fault = 0 if t.volcanic else (1 if t.kind == "Mountains" else 6)
  var far = clampf(inland[i] if inland[i] >= 0 else 9, 0, 9)
  t.e = {"Deep ocean": -0.56 if t.bio == "Abyss" else -0.35, "Shallow ocean": -0.08, "Lake": -0.03, "Plains": 0.035 + 0.012 * far, "Hills": 0.17 + 0.008 * far, "Mountains": 0.36 + 0.008 * far, "Volcano": 0.34}[t.kind]
  t.heat = warmth(t) - maxf(0.0, t.e) * 0.3
  t.wet = 1.0 if t.water else 0.4
  if CLIMATE.has(t.bio):
   t.heat = clampf(t.heat, CLIMATE[t.bio][0], CLIMATE[t.bio][1])
   t.wet = CLIMATE[t.bio][2]
  elif t.water: t.heat = maxf(t.heat, 0.05)
  t.season = clampf(absf(asin(t.p.y)) / (PI * 0.5) * 0.13 * far, 0.0, 1.0)
  t.flow = 0.0
  if t.kind == "Lake":
   t.level = 0.06
   t.base = 0.01
  elif t.water: t.base = -0.06 if t.kind == "Shallow ocean" else t.e * 0.62 - 0.1
  else:
   var up = minf(0.03 + t.e * 0.4 + maxf(0.0, t.e - 0.18) * 0.6, 0.5)
   t.base = up if t.kind in ["Mountains", "Volcano"] else 0.03 + (up - 0.03) * 0.55
  t.rug = 0.012 if t.water else {"Mountains": 0.2, "Volcano": 0.08, "Hills": 0.08, "Plains": 0.011}[t.kind]
  t.height = t.level if t.kind == "Lake" else 0.0
  if t.river >= 0: feeds[t.river] += 1
 # Rivers gather from their springs down.
 var order = range(T.size()).filter(func(i): return T[i].river >= 0 and feeds[i] == 0)
 for i in order:
  var t = T[i]
  t.flow += 1.0 + t.wet
  var j = t.river
  if T[j].water: t.form = "Delta"
  elif t.kind == "Plains": t.form = "Floodplain"
  if T[j].river < 0: continue
  T[j].flow += t.flow
  feeds[j] -= 1
  if feeds[j] == 0: order.append(j)
 # A shared file may hold a river that runs in a ring. It never gets this far, and dries up.
 for i in T.size(): if T[i].river >= 0 and feeds[i] > 0: T[i].river = -1
 var out = []
 for i in T.size():
  var t = T[i]
  if t.water: continue
  if t.adj.any(func(a): return T[a].water and T[a].kind != "Lake") and t.form == "": t.form = "Coast"
  t.soil = clampf(0.25 + (0.5 if t.river >= 0 else 0.0) + (0.15 if t.bio in ["Grassland", "Forest"] else 0.0) - (0.25 if t.bio in ["Desert", "Ice", "Tundra"] else 0.0), 0.0, 1.0)
  if t.kind == "Plains" and t.heat > 0.4 and t.bio not in MIRES and t.adj.filter(func(a): return not T[a].water).size() >= 4: out.append(i)
 return out

## Maps kept on this computer. One file is one map, and can be sent to anyone.
const DIR = "user://maps"
static func path(title): return DIR.path_join(title.validate_filename().strip_edges() + ".json")
static func save(title, map):
 DirAccess.make_dir_recursive_absolute(DIR)
 var f = FileAccess.open(path(title), FileAccess.WRITE)
 if f == null: return false
 f.store_string(JSON.stringify({"hexodus": "map", "version": 1, "name": title, "map": map}))
 return true
static func open(file):
 var got = JSON.parse_string(FileAccess.get_file_as_string(file))
 return got if got is Dictionary and sound(got.get("map")) else null
static func list(): return Array(DirAccess.get_files_at(DIR)).filter(func(f): return f.ends_with(".json")) if DirAccess.dir_exists_absolute(DIR) else []
