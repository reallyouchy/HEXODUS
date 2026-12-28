extends RefCounted
## A map drawn by hand: how it is written down, how a brush changes a tile, and how it becomes a world to play on.
## A map is plain data and fits in JSON: its size as `Planet.generate` takes it ("freq" or "depth"), then one letter for each tile
## in "kind" and "bio", the side a river leaves by in "river" (0 to 5, "." for none), and "res" as {name: [tiles]}.
## Newer maps also say which rivers carry ships in "wide" [tiles], how a coast stands in "shore" ("c" cliff, "b" beach, "."
## no coast, and in a copy of a finished world a letter from "À" on that says which of its sides are cliffs), and where the natural wonders lie in "marvels" {name: [tiles]}. A map without these keys leaves them to the game, but for its
## coasts, which are all beaches.
## On a tile the same things are `wide`, `shore` and `marvel` [name, which of its tiles this is].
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

## A long list of tiles is written in runs: the first tile, how many follow on from it, the next first tile, and so on.
static func runs(list):
 var out = []
 var ids = list.duplicate()
 ids.sort()
 for i in ids:
  if out and i == out[-2] + out[-1]: out[-1] += 1
  elif not out or i > out[-2] + out[-1]: out.append_array([i, 1])
 return out
static func unruns(row, top):
 var out = []
 for k in range(0, row.size() - 1, 2): for i in range(maxi(0, int(row[k])), mini(top, int(row[k]) + int(row[k + 1]))): out.append(i)
 return out

static func flip(d):
 var out = {}
 for k in d: out[d[k]] = k
 return out

static func size_of(map): return {"freq": int(map.freq)} if map.has("freq") else {"depth": int(map.get("depth", 4))}
static func count_of(map): return 10 * int(map.freq) * int(map.freq) + 2 if map.has("freq") else 10 * int(pow(4, int(map.get("depth", 4)))) + 2
## The settings of a new game on this map.
static func settings(map):
 var out = size_of(map)
 out.merge({"type": "earth", "wonders": map.get("marvels", {}).keys().map(called).filter(func(k): return k >= 0), "paint": map})
 return out
## Which natural wonder bears this name.
static func called(name):
 for k in Works.Planet.NATURALS.size(): if Works.Planet.NATURALS[k][1] == name: return k
 return -1

## Whether this is a map that can be read. A shared file may hold anything.
static func sound(map):
 if not map is Dictionary: return false
 for k in ["freq", "depth"]: if map.has(k) and not (map[k] is int or map[k] is float): return false
 if not map.has("freq") and not map.has("depth"): return false
 if map.has("freq") and (map.freq < 4 or map.freq > 60) or map.has("depth") and (map.depth < 2 or map.depth > 6): return false
 for k in ["kind", "bio", "river"]: if not map.get(k) is String or map[k].length() != count_of(map): return false
 if map.has("shore") and (not map.shore is String or map.shore.length() != count_of(map)): return false
 return map.get("res", {}) is Dictionary and map.get("marvels", {}) is Dictionary and map.get("wide", []) is Array

## The world as a map to keep or send. A world the game has `made` tells its great rivers, coasts and wonders in its own words.
static func read(w, size, made = false):
 var kinds = flip(KINDS)
 var bios = flip(BIOS)
 var kind = PackedStringArray()
 var bio = PackedStringArray()
 var river = PackedStringArray()
 var res = {}
 var wide = []
 var marvels = {}
 var shore = PackedStringArray()
 for i in w.tiles.size():
  var t = w.tiles[i]
  if made:
   if t.get("navigable", false) and not t.water: wide.append(i)
   shore.append(stands(w, i))
   # The polar lights are kept as the one place they are named for. The game spreads them round both circles.
   if t.has("natural") and (t.natural_id != 0 or t.wonder_center == i):
    var area = marvels.get_or_add(t.natural, [])
    area.insert(0 if t.wonder_center == i else area.size(), i)
  else:
   if t.has("wide"): wide.append(i)
   shore.append(t.get("shore", EMPTY))
   if t.has("marvel"): marvels.get_or_add(t.marvel[0], []).append([t.marvel[1], i])
  kind.append(kinds.get(t.kind, "p"))
  bio.append(bios.get(t.bio, EMPTY))
  river.append(EMPTY if t.river < 0 else str(t.adj.find(t.river)))
  if t.res: res.get_or_add(t.res, []).append(i)
 var out = size.duplicate()
 if not made: for k in marvels:
  marvels[k].sort()
  marvels[k] = marvels[k].map(func(e): return e[1])
 out.merge({"kind": "".join(kind), "bio": "".join(bio), "river": "".join(river), "res": res, "wide": runs(wide), "shore": "".join(shore), "marvels": marvels})
 return out

static func by_sea(w, i): return not w.tiles[i].water and w.tiles[i].adj.any(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake")
## How the coast of a finished world stands at a tile, side by side.
static func stands(w, i):
 if not by_sea(w, i): return EMPTY
 var t = w.tiles[i]
 var walls = 0
 var sea = 0
 for k in t.adj.size():
  if not w.tiles[t.adj[k]].water or w.tiles[t.adj[k]].kind == "Lake": continue
  sea |= 1 << k
  if w.edge_cliff(i, t.adj[k]): walls |= 1 << k
 return letter(walls, sea)
const SIDES = 0xC0
static func letter(walls, sea): return "b" if walls & sea == 0 else ("c" if walls & sea == sea else String.chr(SIDES + (walls & sea)))
## Whether a tile whose coast is written `how` is a cliff on its side k.
static func wall(how, k): return how == "c" or how != "b" and how != "" and bool(how.unicode_at(0) - SIDES >> k & 1)
static func written(how): return how in ["c", "b"] or how != "" and how.unicode_at(0) > SIDES and how.unicode_at(0) < SIDES + 64

## The White Cliffs are cliffs whoever paints them.
const CHALK = [17, 34]
static func chalk(t): return t.has("marvel") and called(t.marvel[0]) in CHALK

## Makes every coast one thing or the other. What nobody has painted is a beach, ground that no longer meets the sea forgets
## what it was, and a land that is cliffs all round keeps one beach where a boat can be drawn up. `touch` is told of each
## tile before it changes.
static func settle(w, touch = Callable(), only = null):
 var T = w.tiles
 var some = range(T.size()) if only == null else only
 var coast = []
 for i in some:
  var t = T[i]
  if t.water: continue
  var now = ""
  if by_sea(w, i):
   coast.append(i)
   now = "c" if chalk(t) else t.get("shore", "b")
   if now not in ["c", "b"]:
    var sea = 0
    for k in t.adj.size(): if T[t.adj[k]].water and T[t.adj[k]].kind != "Lake": sea |= 1 << k
    now = letter(now.unicode_at(0) - SIDES, sea)
  if now == t.get("shore", ""): continue
  if touch.is_valid(): touch.call(i)
  if now: t.shore = now
  else: t.erase("shore")
 var open = {}
 for i in coast:
  if open.has(i): continue
  var land = [i]
  var met = {i: true}
  var free = false
  var best = -1
  for x in land:
   var t = T[x]
   var sea = false
   for a in t.adj:
    if T[a].water:
     if T[a].kind == "Lake": continue
     sea = true
     if not w.edge_cliff(x, a): free = true
    elif not met.has(a):
     met[a] = true
     land.append(a)
   if free: break
   # The lowest stretch of the wall makes the best landing.
   if sea and not chalk(t) and (best < 0 or lofty(t) < lofty(T[best])): best = x
  open.merge(met)
  if free or best < 0: continue
  if touch.is_valid(): touch.call(best)
  T[best].shore = "b"
static func lofty(t): return ["Plains", "Hills", "Volcano", "Mountains"].find(t.kind)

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
  for k in ["wide", "shore", "marvel", "navigable", "natural", "natural_id", "wonder_center"]: t.erase(k)
  if map.has("shore") and written(map.shore[i]) and not t.water: t.shore = map.shore[i]
 for i in unruns(map.get("wide", []), w.tiles.size()): if w.tiles[i].river >= 0: w.tiles[i].wide = true
 for k in map.get("marvels", {}):
  if called(k) < 0 or not map.marvels[k] is Array: continue
  for n in map.marvels[k].size():
   var i = int(map.marvels[k][n])
   if i >= 0 and i < w.tiles.size(): w.tiles[i].marvel = [k, n]
 for k in map.get("res", {}):
  if not Works.RES.has(k): continue
  for i in map.res[k]: if int(i) >= 0 and int(i) < w.tiles.size(): w.tiles[int(i)].res = k
 settle(w)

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
 if t.river < 0: t.erase("wide")
 # Ships need level water, so a great river that is raised into hills is a small one from here up.
 elif kind == "Hills" and t.has("wide"): narrow(w, i)
 if t.water: t.erase("shore")
 if t.has("marvel") and t.water != was: clear_marvel(w, t.marvel[0])
 if kind in ["Mountains", "Volcano"]: for a in t.adj: if w.tiles[a].river == i: w.tiles[a].river = -1
 if t.res and not fits(t.res, t): t.res = ""

static func step(w, i, by):
 var t = w.tiles[i]
 var at = LADDER.find({"Lake": "Shallow ocean", "Volcano": "Mountains"}.get(t.kind, t.kind))
 var to = LADDER[clampi(at + by, 0, LADDER.size() - 1)]
 if to != t.kind and not (t.kind == "Volcano" and by > 0): set_kind(w, i, to)

## Any country can be painted on any ground. Hills and mountains keep their shape and water becomes a plain. Only a wetland
## has to lie flat, and only the sea can hold what grows in it: the deep rises to a shelf for a reef.
static func set_bio(w, i, bio):
 var t = w.tiles[i]
 if bio in SEA_BIOS:
  if not t.water or t.kind == "Lake": return
  if t.kind == "Deep ocean" and bio != "Sea ice": set_kind(w, i, "Shallow ocean")
  t.bio = bio
 elif bio == "": t.bio = t.kind if t.water else usual(t)
 else:
  if t.water or bio in MIRES and t.kind != "Plains": set_kind(w, i, "Plains")
  t.bio = bio
  if t.res and not fits(t.res, t): t.res = ""

## A coast that is all cliff lets nobody embark or land. A beach does.
static func set_shore(w, i, how):
 var t = w.tiles[i]
 if not by_sea(w, i): return
 # Wet ground and a rock with sea all round it have no cliffs.
 if how == "c" and (t.bio in MIRES or t.adj.all(func(a): return w.tiles[a].water)) or how == "b" and chalk(t): return
 t.shore = how

# ---- rivers that carry ships
## Everything downstream of a great river is as great, all the way to the sea or the lake it ends in. `touch` is told of each tile first.
static func widen(w, i, touch = Callable()):
 for n in w.tiles.size():
  if i < 0 or w.tiles[i].water: return
  if touch.is_valid(): touch.call(i)
  if w.tiles[i].river >= 0:
   if w.tiles[i].kind == "Hills": set_kind(w, i, "Plains")
   w.tiles[i].wide = true
  i = w.tiles[i].river
## And whatever flows into a small river is no greater than it.
static func narrow(w, i, touch = Callable()):
 var all = [i]
 for j in all:
  if touch.is_valid(): touch.call(j)
  w.tiles[j].erase("wide")
  for a in w.tiles[j].adj: if w.tiles[a].river == j and w.tiles[a].has("wide") and a not in all: all.append(a)

## What the rivers of a map will come to: "dry" holds those with no end, or of a single tile, and "ships" those that will carry
## ships. A great river is at least three tiles long, ends in a sea or a lake, and never runs into a smaller one.
static func streams(w):
 var T = w.tiles
 var fed = {}
 var ends = {}
 for i in T.size(): if T[i].river >= 0: fed[T[i].river] = fed.get(T[i].river, 0) + 1
 var dry = {}
 for i in T.size():
  if T[i].river < 0: continue
  var run = []
  var j = i
  while not ends.has(j) and T[j].river >= 0 and not T[j].water and run.size() < T.size():
   run.append(j)
   j = T[j].river
  var good = ends.get(j, 0) if ends.has(j) else (2 if T[j].water else 1 if T[j].bio in MIRES and T[j].river < 0 else 0)
  for r in run: ends[r] = good
  if good == 0 or not fed.has(i) and T[T[i].river].water: dry[i] = true
 var ships = {}
 for i in T.size():
  var j = i
  if T[i].has("wide") and ends.get(i, 0) == 2: while j >= 0 and not T[j].water and not ships.has(j):
   ships[j] = true
   j = T[j].river
 var again = true
 while again:
  again = false
  var joins = {}
  for i in ships: joins[T[i].river] = joins.get(T[i].river, 0) + 1
  for i in ships.keys():
   if joins.has(i): continue
   var run = [i]
   while ships.has(T[run[-1]].river) and joins.get(T[run[-1]].river, 0) < 2: run.append(T[run[-1]].river)
   if run.size() > 2: continue
   for r in run: ships.erase(r)
   again = true
 return {"dry": dry, "ships": ships}

# ---- natural wonders
static func clear_marvel(w, name): for t in w.tiles: if t.has("marvel") and t.marvel[0] == name: t.erase("marvel")
## The tiles a wonder would take if it began here, or the reason it cannot, in words.
static func marvel_ground(w, i, name):
 var k = called(name)
 var P = Works.Planet
 var t = w.tiles[i]
 var flows = k in P.RIVERINE or k == 51
 if t.has("marvel") and t.marvel[0] != name: return "%s lies here" % t.marvel[0]
 if k in P.MARINE_NATURALS:
  if not t.water or t.kind == "Lake" or t.bio == "Sea ice": return "It belongs in the open sea"
 elif t.water: return "It belongs on land"
 elif k in P.RIVERINE and t.river < 0: return "It belongs on a river"
 elif not flows and k != 0 and (t.river >= 0 or t.adj.any(func(a): return w.tiles[a].river == i)): return "No river may run through it"
 elif k in [10, 40, 47] and not by_sea(w, i): return "It belongs on a coast"
 # What the game asks of the land when it chooses for itself: how warm a place is and how much water it carries.
 var held = {}
 for j in w.patch(i, 3):
  held[j] = 0 if w.tiles[j].has("marvel") and w.tiles[j].marvel[0] != name else 9
  w.tiles[j].heat = warmth(w.tiles[j])
  w.tiles[j].flow = 4.0
 var area = w.footprint(k, i, held)
 return area if area else ("The river has to run on for %d tiles below here" % P.NATURALS[k][0] if k in P.RIVERINE else "There is no room for it here")
static func set_marvel(w, i, name, area):
 var k = called(name)
 clear_marvel(w, name)
 for n in area.size():
  var t = w.tiles[area[n]]
  if k in Works.Planet.MARINE_NATURALS and t.kind != "Shallow ocean": set_kind(w, area[n], "Shallow ocean")
  t.res = ""
  t.marvel = [name, n]
 if k != 0: w.ready(k, area)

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
 w.opts.wide = map.has("wide")
 if map.has("wide"):
  var great = streams(w).ships
  for i in T.size():
   if not great.has(i): T[i].erase("wide")
   else:
    T[i].wide = true
    if T[i].kind == "Hills": T[i].kind = "Plains"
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

## How steep the shores of a drawn map are, for `Planet.shore_rise`, or nothing on a world that was not drawn.
## A tile that is cliff on some sides only has them told one by one in `Planet.rims`.
static func shores(w):
 var out = PackedFloat32Array()
 w.rims = {}
 if not w.tiles.any(func(t): return t.has("shore")): return out
 out.resize(w.tiles.size())
 for i in w.tiles.size():
  var t = w.tiles[i]
  if t.water: continue
  var how = t.get("shore", "b")
  out[i] = {"c": 2.0, "b": -2.0}.get(how, 0.0)
  if how in ["c", "b"]: continue
  var row = PackedFloat32Array()
  for k in t.adj.size(): row.append(0.0 if not w.tiles[t.adj[k]].water else (2.0 if wall(how, k) else -2.0))
  w.rims[i] = row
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
