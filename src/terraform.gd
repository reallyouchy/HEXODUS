extends RefCounted
## Two ways to remake land.
##  Whole worlds are remade from orbit: a station of yours over the world, with the work for that task built there.
##  One region is remade by its city, which first raises a sky dome. The dome is not a roof but air held in place: warm,
##  wet and still as its keepers choose, for three tiles out from the building. Within it the land does as it is told.
## Remaking a whole world can cost the settlements that stand on it. Sky domes shelter most of them.
const DOME = "Sky dome"
const REACH = 3
## A sky dome turns away three losses in four.
const SHELTER = 0.25
## The work a station needs for each kind of change.
const PLANTS = {"Air": "Atmosphere plant", "Warmth": "Orbital mirrors", "Water": "Comet harbor", "Life": "Seed vault", "Land": "Mantle engine"}
## Your own world already has air and a shape. These are the changes it can take.
const HOME = {
"Warmth": ["Warmer", "Cooler"],
"Water": ["Raise the seas", "Drain the seas"],
"Life": ["Temperate", "Forest", "Jungle", "Savannah", "Swamp", "Desert", "Tundra", "Ice", "Volcanic"],
"Land": ["Raise mountain ranges", "Level the ranges"]}
## What a dome itself costs: components, electricity and turns.
const RAISE = [4, 4, 4]
## Working the whole dome at once costs this many times one tile, and two turns more.
const WIDE = 3
const FATES = {
"sea": ["lies under the new sea", "drowned"],
"peak": ["was thrown up into the new mountains", "buried under new mountains"],
"ice": ["is buried under the new ice", "buried in ice"],
"lava": ["was lost to new volcanoes", "burned by new volcanoes"],
"air": ["lost its air", "left without air"],
"storm": ["was torn apart by the storms of the new sky", "torn apart by storms"],
"dust": ["was lost to the new desert", "lost to the desert"]}
const LIVING = ["Grassland", "Forest", "Jungle", "Savannah", "Taiga", "Marsh", "Swamp", "Bog", "Mangroves", "Rainforest"]

# ---- where things stand

static func home(sim, place): return sim.Realms.home(sim, place)
static func solid(sim, place): return home(sim, place) or sim.Realms.kind(sim, "planetary", place) in ["Terrestrial", "Moon", "Dwarf"]
static func picks(sim, place, k): return HOME.get(k, []) if home(sim, place) else sim.ENGINES[k][7]

## Changes under way at a place.
static func tasks(sim, f, place):
 if not f.has("space"): return []
 if home(sim, place): return f.space.get("reshaping", [])
 return sim.worlds(f).get(place, {}).get("tasks", [])
static func add_task(sim, f, place, t):
 if home(sim, place):
  if not f.space.has("reshaping"): f.space.reshaping = []
  f.space.reshaping.append(t)
  return
 if not sim.worlds(f).has(place): sim.worlds(f)[place] = {"habitats": []}
 var wd = sim.worlds(f)[place]
 if not wd.has("tasks"): wd.tasks = []
 wd.tasks.append(t)
static func span(sim, t):
 if t.has("since"): return t.due - t.since
 return ceili(sim.ENGINES[t.kind][4] / 2.0) if t.has("tile") else sim.ENGINES[t.kind][4]

## The tiles of a place with who neighbours whom: the world itself at home, a bare grid of the right size elsewhere.
static func frame(sim, place): return sim.world if home(sim, place) else sim.world_frame(place)

## The sky domes of a people at a place, by the tile each stands on.
static func domes(sim, f, place):
 if home(sim, place): return standing(sim).get(f.id, [])
 var patch = sim.worlds(f).get(place, {}).get("patch", {}) if f.has("space") else {}
 return patch.keys().filter(func(i): return patch[i].get("dome", false))

## Every sky dome at home by its owner, found in one walk over the world, however many peoples are asked about.
static func standing(sim) -> Dictionary:
 var out = {}
 var i: int = 0
 for t: Dictionary in sim.world.tiles:
  if t.improvement == DOME:
   if not out.has(t.owner): out[t.owner] = []
   out[t.owner].append(i)
  i += 1
 return out

## Every tile under those domes, and the dome it answers to.
static func cover(sim, f, place):
 var w = frame(sim, place)
 var out = {}
 var far = {}
 for d in domes(sim, f, place):
  if d >= w.tiles.size(): continue
  var got = w.rings(d, REACH)
  for i in got: if not far.has(i) or got[i] < far[i]:
   far[i] = got[i]
   out[i] = d
 return out

static func dome_over(sim, f, place, tile):
 var own = domes(sim, f, place)
 if own.is_empty(): return -1
 for i in frame(sim, place).rings(tile, REACH): if i in own: return i
 return -1

## At home the tiles under any dome are marked, so that storms, foul air and the sea know it at a glance.
static func mark(sim):
 var w = sim.world
 for t in w.tiles: t.erase("domed")
 for i in w.tiles.size(): if w.tiles[i].improvement == DOME: for j in w.rings(i, REACH): w.tiles[j].domed = true

## Tiles near enough to a town for it to raise a dome there.
static func reach_of_town(sim, f, place, tile): return frame(sim, place).rings(tile, 2).keys().any(func(i): return i in sim.outposts(f, place))

# ---- one region, by its city

## At home the dome runs on the city's own power, so work there takes components alone.
static func price(sim, k, pick, wide = false, own = false):
 if pick == "Raise a sky dome": return RAISE
 var row = sim.ENGINES[k]
 var m = WIDE if wide else 1
 return [ceili(row[2] / 2.0) * m, 0 if own else ceili(row[3] / 3.0) * m, ceili(row[4] / 2.0) - 1 + 2 * int(wide)]

## Why one tile cannot take a change, from the ground itself.
static func ground_check(sim, place, k, pick, tile, ground):
 if ground == null or tile < 0 or tile >= ground.tiles.size(): return ""
 var t = ground.tiles[tile]
 var own = home(sim, place)
 var town = sim.city_at(tile) != null or t.has("urban") if own else sim.players.any(func(o): return tile in sim.outposts(o, place))
 if own and ground.hallowed(tile): return "A natural wonder stays as it is"
 if pick == "Raise a sky dome":
  if t.water: return "Needs dry ground"
  if t.kind in ["Mountains", "Volcano"]: return "Too steep"
  return ""
 if k in ["Water", "Land"] and pick not in ["Level it", "Drain it"]:
  if town: return "A settlement stands here"
  if own and t.improvement == DOME: return "The sky dome stands here"
  if own and t.get("wonder", ""): return "%s stands here" % t.wonder
  if own and (t.river >= 0 or t.get("navigable", false)): return "A river runs here"
 match pick:
  "Fill a lake":
   if t.kind in ["Mountains", "Volcano"]: return "A lake cannot lie on a peak"
   if t.water: return "Water lies here already"
  "Drain it": if not t.water or t.kind == "Deep ocean": return "Too deep to drain" if t.water else "No water lies here"
  "Swamp": if t.kind != "Plains": return "Wetlands lie only on flat ground"
  "Raise mountains", "Raise hills":
   if t.water: return "Drain it first"
   if t.kind == {"Raise mountains": "Mountains", "Raise hills": "Hills"}[pick]: return "It is so already"
  "Level it": if t.kind not in ["Mountains", "Volcano", "Hills"]: return "The ground is flat already"
 if t.water and k in ["Life", "Warmth"]: return "Open water"
 return ""

static func local_check(sim, f, place, k, pick, tile, ground = null, wide = false):
 if not solid(sim, place): return "There is no ground here to work"
 var row = sim.ENGINES[k]
 var raising = pick == "Raise a sky dome"
 if home(sim, place) and ground == null: ground = sim.world
 if not sim.has(row[1], f): return "Requires " + row[1]
 if home(sim, place):
  if raising: return "Order it from a city as infrastructure"
 elif not sim.settled(f, place): return "Needs a town here"
 if tile < 0: return "Click the ground to choose where"
 if raising:
  if tile in domes(sim, f, place): return "A sky dome stands here already"
  if not reach_of_town(sim, f, place, tile): return "Too far from a town of yours"
  if tasks(sim, f, place).any(func(t): return t.pick == pick): return "One sky dome at a time"
  if domes(sim, f, place).size() >= sim.outposts(f, place).size(): return "One sky dome for each town"
 elif dome_over(sim, f, place, tile) < 0: return "Only within 3 tiles of a sky dome of yours"
 for t in tasks(sim, f, place): if tile in t.get("tiles", [t.get("tile", -1)]): return "Under way   ·   %d turns" % maxi(1, t.due - sim.turn)
 var why = ground_check(sim, place, k, pick, tile, ground)
 if why: return why
 if home(sim, place) and dim(sim, f, tile): return "The city has too little power for its dome"
 var due = price(sim, k, pick, wide, home(sim, place))
 for e in [["Components", due[0]], ["Energy", due[1]]]: if sim.Realms.purse(sim, f, e[0], place) < e[1]: return "Needs %d %s here, has %d" % [e[1], {"Energy": "electricity"}.get(e[0], e[0].to_lower()), sim.Realms.purse(sim, f, e[0], place)]
 return ""

## Whether the dome over a tile at home belongs to a city that meets less than half its need for power.
static func dim(sim, f, tile):
 var c = sim.nearest(f, dome_over(sim, f, sim.system.bodies[2].name, tile))
 return c != null and c.has("energy") and c.energy[2] < 0.5

## Every tile a click would change: the one chosen, or all that will take it under the same dome.
static func spread(sim, f, place, k, pick, tile, ground):
 if home(sim, place) and ground == null: ground = sim.world
 var under = cover(sim, f, place)
 var hub = under.get(tile, -1)
 var busy = {}
 for t in tasks(sim, f, place): for i in t.get("tiles", []): busy[i] = true
 return under.keys().filter(func(i): return under[i] == hub and not busy.has(i) and ground_check(sim, place, k, pick, i, ground) == "")

static func begin_local(sim, f, place, k, pick, tile, ground = null, wide = false):
 # Lakes and single peaks are placed by hand. Everything else can be laid over the whole dome.
 wide = wide and k != "Water" and pick != "Raise a sky dome"
 var why = local_check(sim, f, place, k, pick, tile, ground, wide)
 if why: return why
 var due = price(sim, k, pick, wide, home(sim, place))
 sim.Realms.charge(sim, f, "Components", due[0], place)
 sim.Realms.charge(sim, f, "Energy", due[1], place)
 add_task(sim, f, place, {"kind": k, "pick": pick, "tile": tile, "tiles": spread(sim, f, place, k, pick, tile, ground) if wide else [tile], "since": sim.turn, "due": sim.turn + due[2]})
 return ""

static func finish_local(sim, f, place, t):
 var spots = t.get("tiles", [t.tile])
 if home(sim, place):
  # A dome that has fallen meanwhile takes its unfinished work with it.
  var under = cover(sim, f, place)
  var done = []
  for i in spots: if under.has(i) and ground_check(sim, place, t.kind, t.pick, i, sim.world) == "":
   remake_tile(sim, i, t.kind, t.pick, f)
   done.append(i)
  settle(sim, done)
 else:
  var wd = sim.worlds(f)[place]
  if not wd.has("patch"): wd.patch = {}
  for i in spots:
   if not wd.patch.has(i): wd.patch[i] = {}
   var e = wd.patch[i]
   # Marks made before sky domes had a reach of their own also touched the tiles around them.
   if t.pick != "Raise a sky dome": e.one = true
   match t.kind:
    "Air": e.dome = true
    "Warmth": e.warmth = e.get("warmth", 0) + (1 if t.pick == "Warm it" else -1)
    "Water": e.lake = 1 if t.pick == "Fill a lake" else -1
    "Life": e.life = t.pick
    "Land": e.land = t.pick
 var where = " on " + place if not home(sim, place) else ""
 sim.log_event(f.id, "Sky dome raised%s   ·   the land within 3 tiles is yours to shape" % where if t.pick == "Raise a sky dome" else "%s   ·   done under the sky dome%s" % [t.pick, where], t.tile if home(sim, place) else -1)

# ---- whole worlds, from orbit

static func global_check(sim, f, place, k, pick):
 if not solid(sim, place): return "There is no ground here to reshape"
 var row = sim.ENGINES[k]
 if not sim.has(sim.WHOLE[k], f): return "Requires " + sim.WHOLE[k]
 if not sim.Realms.station_at(f, place): return "Needs an orbital station of yours here"
 if PLANTS[k] not in sim.Realms.stands(f, place): return "Needs %s %s on the station" % ["an" if PLANTS[k].left(1) in "AO" else "a", PLANTS[k].to_lower()]
 if sim.Realms.still(sim, f, place): return "The station stands idle"
 if pick not in picks(sim, place, k): return "Not possible here"
 for o in sim.players: for t in tasks(sim, o, place): if t.kind == k and not t.has("tile"): return "Under way   ·   %d turns" % maxi(1, t.due - sim.turn)
 if home(sim, place):
  if pick == "Cooler" and sim.society.warming + sim.Climate.Epochs.tuned(sim) <= -2.0 and not sim.world.tiles.any(func(t): return not t.water and t.bio not in ["Ice", "Tundra"]): return "As cold as it can be"
  if pick == "Raise the seas" and dry_share(sim) < 0.1: return "No land is left to flood"
 else:
  var m = sim.made(f, place)
  var alive = sim.born_alive(place)
  match pick:
   "Thicken": if m.Air >= 3: return "The air is as thick as it can be"
   "Thin": if m.Air <= (-2 if alive else 0): return "There is no more to take away"
   "Warmer": if m.Warmth >= 3: return "As warm as it can be"
   "Cooler": if m.Warmth <= -3: return "As cold as it can be"
   "Raise the seas":
    if m.Air < 1 and not alive: return "Water boils away without air. Thicken it first"
    if m.Water >= 4: return "No land is left to flood"
   "Drain the seas": if m.Water <= (-3 if alive else 0): return "There is no more to take away"
  if k == "Life" and not alive and (m.Air < 2 or m.Water < 1): return "Needs air to breathe and water first"
  if k == "Land" and m.Water < 1 and not alive: return "Needs seas first, or there is no shore to shape"
  if m[k] is String and m[k] == pick: return "It is so already"
 if sim.Realms.purse(sim, f, "Components", place) < row[2]: return "Needs %d components here, has %d" % [row[2], sim.Realms.purse(sim, f, "Components", place)]
 if sim.Realms.purse(sim, f, "Energy", place) < row[3]: return "Needs %d electricity here, has %d" % [row[3], sim.Realms.purse(sim, f, "Energy", place)]
 return ""

static func begin_global(sim, f, place, k, pick):
 var why = global_check(sim, f, place, k, pick)
 if why: return why
 var row = sim.ENGINES[k]
 sim.Realms.charge(sim, f, "Components", row[2], place)
 sim.Realms.charge(sim, f, "Energy", row[3], place)
 add_task(sim, f, place, {"kind": k, "pick": pick, "since": sim.turn, "due": sim.turn + row[4]})
 sim.log_event(f.id, "%s begins on %s" % [row[0], place])
 # Everyone who lives there is told what is coming, and how likely it is to reach them.
 var told = {}
 for e in toll(sim, place, k, pick): if e.owner < sim.players.size(): told[e.owner] = told.get(e.owner, []) + [e]
 for id in told:
  var worst = told[id][0]
  sim.log_event(id, "%s will be remade in %d turns%s   ·   %s   ·   sky domes shelter most" % [place, row[4], "" if id == f.id else " by " + sim.label(f.id), "%d%% risk to %s" % [roundi(worst.chance * 100), worst.name] if told[id].size() == 1 else "%d settlements at risk, %s most of all at %d%%" % [told[id].size(), worst.name, roundi(worst.chance * 100)]], worst.tile if home(sim, place) else -1)
 return ""

## Who stands to lose what: [{owner, tile, name, chance, fate, domed}], the greatest danger first. Those in no danger are left out.
static func toll(sim, place, k, pick):
 var out = []
 if home(sim, place):
  for c in sim.cities:
   var risk = home_risk(sim, c.at, pick)
   if risk[0] <= 0.0: continue
   var domed = sim.world.tiles[c.at].get("domed", false)
   out.append({"owner": c.owner, "tile": c.at, "name": c.name, "chance": risk[0] * (SHELTER if domed else 1.0), "fate": risk[1], "domed": domed})
 else:
  for o in sim.players:
   var spots = sim.outposts(o, place)
   if spots.is_empty(): continue
   var risk = far_risk(sim, o, place, k, pick)
   if risk[0] <= 0.0: continue
   var under = cover(sim, o, place)
   for i in spots: out.append({"owner": o.id, "tile": i, "name": sim.outpost(o, place, i), "chance": risk[0] * (SHELTER if under.has(i) else 1.0), "fate": risk[1], "domed": under.has(i)})
 out.sort_custom(func(a, b): return a.chance > b.chance or a.chance == b.chance and a.tile < b.tile)
 return out

## The danger to a town on another world follows how much dry land the change takes away.
static func far_risk(sim, o, place, k, pick):
 var m = sim.made(o, place)
 var alive = sim.born_alive(place)
 match pick:
  "Raise the seas":
   var now = land_share(sim, o, place, {})
   return [clampf(1.0 - land_share(sim, o, place, {"Water": m.Water + 1}) / maxf(0.01, now), 0.1, 0.9), "sea"]
  "Thicken": return [0.06, "storm"]
  "Thin": return [0.5, "air"] if sim.breathable(o, place) and m.Air - 1 < (-1 if alive else 2) else [0.0, ""]
  "Warmer": return [0.1, "sea"] if alive or m.Water > 0 else [0.0, ""]
  "Cooler": return [0.2 if m.Warmth <= -1 else 0.06, "ice"]
  "Volcanic": return [0.25, "lava"]
  "Ice": return [0.15, "ice"]
  "Desert": return [0.08, "dust"]
 if k == "Land":
  var dry = land_share(sim, o, place, {"Land": pick})
  return [clampf(0.15 + 0.7 * (1.0 - dry), 0.15, 0.85), "sea" if dry < 0.7 else "peak"]
 return [0.0, ""]

static func land_share(sim, f, place, change):
 var m = sim.made(f, place).duplicate()
 m.merge(change, true)
 var n = sim.nature_of(f, place, m)
 return n.get("land", 1.0)

static func home_risk(sim, i, pick):
 var w = sim.world
 var t = w.tiles[i]
 var shore = t.adj.any(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake")
 match pick:
  "Raise the seas":
   if t.kind == "Plains" and shore: return [0.45, "sea"]
   if shore: return [0.12, "sea"]
   return [0.1, "sea"] if t.kind == "Plains" and w.rings(i, 2).keys().any(func(a): return w.tiles[a].kind == "Shallow ocean") else [0.0, ""]
  "Warmer": return [0.1, "sea"] if shore and t.kind == "Plains" else [0.0, ""]
  "Cooler": return [0.25, "ice"] if t.heat < 0.3 else ([0.08, "ice"] if t.heat < 0.45 else [0.0, ""])
  "Volcanic": return [0.15, "lava"]
  "Ice": return [0.12, "ice"]
  "Desert": return [0.06, "dust"]
  "Raise mountain ranges": return [0.15, "peak"]
 return [0.0, ""]

static func finish_global(sim, f, place, t):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, place, t.kind, t.pick])
 # Fates are drawn first, and the land is then laid so that it agrees with them.
 var lost = []
 var safe = []
 for e in toll(sim, place, t.kind, t.pick): (lost if rng.randf() < e.chance else safe).append(e)
 if home(sim, place): remake_home(sim, f, t.kind, t.pick, lost, rng)
 else:
  var was = sim.greened(f, place)
  var m = sim.made(f, place).duplicate()
  match t.kind:
   "Life", "Land": m[t.kind] = t.pick
   _: m[t.kind] += 1 if t.pick in ["Thicken", "Warmer", "Raise the seas"] else -1
  if not sim.worlds(f).has(place): sim.worlds(f)[place] = {"habitats": []}
  sim.worlds(f)[place].made = m
  # A world is the same world for everyone who lives on it.
  for o in sim.players: if o.has("space") and sim.worlds(o).get(place, {}).has("made"): sim.worlds(o)[place].made = m.duplicate()
  var wd = sim.worlds(f)[place]
  if not wd.has("patch"): wd.patch = {}
  for o in sim.players: for e in (sim.worlds(o).get(place, {}).get("patch", {}) if o.has("space") else {}).values():
   # Older scars go when the seas are drained or the whole world takes a new shape.
   if t.kind in ["Land", "Water"]: e.erase("fate")
  for o in sim.players: for i in sim.outposts(o, place):
   if not wd.patch.has(i): wd.patch[i] = {"one": true}
   wd.patch[i].keep = true
  for e in lost: lose_town(sim, f, place, e)
  if sim.greened(f, place) and not was: sim.log_event(f.id, "%s is alive   ·   green country under an open sky" % place)
 sim.log_event(f.id, "%s complete on %s%s" % [sim.ENGINES[t.kind][0], place, "" if lost.is_empty() else "   ·   %d settlement%s lost" % [lost.size(), "" if lost.size() == 1 else "s"]])
 for e in lost:
  if e.owner < sim.players.size():
   sim.log_event(e.owner, "%s %s" % [e.name, FATES[e.fate][0]], e.tile if home(sim, place) else -1)
   if e.owner != f.id:
    sim.players[e.owner].opinion[f.id] -= 30
    sim.remember(sim.players[e.owner], f.id, 14.0, "%s destroyed %s by remaking %s" % [sim.label(f.id), e.name, place])
 sim.remade.append({"place": place, "pick": t.pick, "by": f.id, "lost": lost})

## A town on another world is gone. Half its people reach the towns that still stand.
static func lose_town(sim, by, place, e):
 var o = sim.players[e.owner]
 var wd = sim.worlds(o)[place]
 var many = wd.habitats.size()
 var folk = o.get("realm", {}).get("folk", {})
 if folk.has(place) and many > 1: folk[place].n = maxf(1.0, folk[place].n * (1.0 - 0.5 / many))
 wd.habitats.erase(e.tile)
 if wd.has("names"): wd.names.erase(e.tile)
 var patch = sim.worlds(by)[place].patch
 patch[e.tile] = {"one": true, "fate": e.fate}
 # A dome with no town left beside it goes dark.
 for d in domes(sim, o, place): if not reach_of_town(sim, o, place, d): wd.patch[d].erase("dome")
 if not wd.habitats.is_empty(): return
 folk.erase(place)
 if o.space.sites.get(place, "") == "Colony": o.space.sites.erase(place)
 var star = sim.star_of(place)
 if not sim.sky_of(place).own and not sim.worlds(o).keys().any(func(k): return k != place and sim.star_of(k) == star and sim.worlds(o)[k].habitats): o.stars.colonies.erase(star)

# ---- how other worlds are drawn once people have worked on them

const COLDER = ["Ice", "Tundra", "Taiga", "Forest", "Grassland", "Savannah", "Desert"]
static func patches(sim, place):
 var out = {}
 for o in sim.players: if o.has("space"):
  var some = o.space.get("worlds", {}).get(place, {}).get("patch", {})
  for i in some:
   if out.has(i): out[i] = out[i].merged(some[i], true)
   else: out[i] = some[i]
 return out

static func lay_over(sim, place, w):
 var all = patches(sim, place)
 var wet = false
 for at in all:
  if at >= w.tiles.size(): continue
  var e = all[at]
  var c = w.tiles[at]
  # Kept dry and level because a town outlived the change that made the land round it.
  if e.get("keep", false) and not e.has("fate"):
   if c.water:
    wet = true
    make_land(w, at)
    for i in c.adj: if hash([i, at]) % 3 and w.tiles[i].water: make_land(w, i)
   if c.kind in ["Mountains", "Volcano"]: make_flat(w, at)
  match e.get("fate", ""):
   "sea":
    wet = true
    make_sea(w, at)
    for i in c.adj: if hash([i, at, "sea"]) % 2 and not all.get(i, {}).get("keep", false) and not w.tiles[i].water: make_sea(w, i)
   "peak":
    make_peak(w, at)
    for i in c.adj: if not w.tiles[i].water and not all.get(i, {}).get("keep", false): make_hill(w, i)
   "ice": if not c.water: for i in [at] + c.adj: if not w.tiles[i].water: w.tiles[i].bio = "Ice"
   "lava": if not c.water: make_peak(w, at, "Volcano")
  for i in [at] if e.get("one", false) else [at] + c.adj:
   var t = w.tiles[i]
   if e.get("lake", 0) == -1 and i == at and t.water:
    wet = true
    make_land(w, i)
   if t.water: continue
   if e.has("life"): t.bio = w.REIGN[e.life][hash([i, at]) % 4]
   var step = e.get("warmth", 0)
   if step: t.bio = COLDER[clampi((COLDER.find(t.bio) if t.bio in COLDER else 3) + step, 0, 6)]
   if e.get("land", "") == "Level it": make_flat(w, i)
  if not c.water: match e.get("land", ""):
   "Raise mountains": make_peak(w, at)
   "Raise hills": make_hill(w, at)
  # Whatever was done, the rules of the land still hold: no wetland climbs a hill and no lake sits on a peak.
  for i in [at] + c.adj: w.keep_rules(i)
  if e.get("lake", 0) > 0 and not c.water and c.kind not in ["Mountains", "Volcano"]:
   wet = true
   make_lake(w, at)
 if wet: w.restore()

static func make_land(w, i, bio = ""):
 var t = w.tiles[i]
 if bio == "":
  for a in t.adj: if not w.tiles[a].water: bio = w.tiles[a].bio
 for k in ["dry", "level", "cliff", "haven"]: t.erase(k)
 t.merge({"water": false, "kind": "Plains", "bio": bio if bio else "Grassland", "res": "", "river": -1, "form": "", "base": 0.035, "height": 0.03, "rug": 0.011, "level": 0.0}, true)
static func make_flat(w, i):
 var t = w.tiles[i]
 if t.water or t.kind == "Plains": return
 if t.kind == "Volcano" or t.bio in ["Mountains", "Volcano"]: t.bio = "Grassland" if t.wet > 0.35 else "Desert"
 t.merge({"kind": "Plains", "rug": 0.011, "base": minf(t.get("base", 0.05), 0.07)}, true)
static func make_hill(w, i):
 var t = w.tiles[i]
 if t.water or t.kind in ["Mountains", "Volcano"] and t.has("natural_id"): return
 t.merge({"kind": "Hills", "rug": 0.08, "base": clampf(t.get("base", 0.06), 0.06, 0.14)}, true)
 w.keep_rules(i)
static func make_peak(w, i, kind = "Mountains"):
 var t = w.tiles[i]
 t.merge({"water": false, "kind": kind, "res": "", "river": -1, "form": "", "rug": 0.2 if kind == "Mountains" else 0.08, "base": maxf(t.get("base", 0.1), 0.14)}, true)
 w.keep_rules(i)
static func make_lake(w, i):
 var t = w.tiles[i]
 # Beside the sea a drowned tile is part of it.
 if t.adj.any(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake"): return make_sea(w, i)
 var brim = t.adj.filter(func(a): return not w.tiles[a].water).map(func(a): return w.tiles[a].get("height", 0.0))
 var level = maxf(0.012, minf(t.get("height", 0.0), brim.min() if brim else 0.02))
 # Lakes that touch are one lake and stand at one level.
 var pool = [i]
 for j in pool: for a in w.tiles[j].adj: if w.tiles[a].kind == "Lake" and a not in pool:
  pool.append(a)
  level = minf(level, w.tiles[a].get("level", level))
 t.merge({"water": true, "kind": "Lake", "bio": "Lake", "res": "", "base": level - 0.07, "rug": 0.012}, true)
 for j in pool: w.tiles[j].level = level
static func make_sea(w, i):
 w.tiles[i].merge({"kind": "Shallow ocean", "bio": "Shallow ocean", "res": "", "river": -1, "height": 0.0, "base": -0.05, "form": "", "water": true, "rug": 0.012, "outlet": ""}, true)

# ---- the home world, tile by tile

static func dry_share(sim): return float(sim.world.tiles.filter(func(t): return not t.water).size()) / sim.world.tiles.size()

## Work on one tile of the home world, under a dome.
static func remake_tile(sim, i, k, pick, f):
 var w = sim.world
 var t = w.tiles[i]
 match pick:
  "Fill a lake":
   sim.Climate.strip(sim, i, "flooded for a lake")
   make_lake(w, i)
   t.improvement = ""
  "Drain it":
   sim.Climate.strip(sim, i, "drained")
   make_land(w, i, "Marsh")
   t.improvement = ""
   t.owner = f.id if t.owner < 0 else t.owner
  "Raise mountains":
   sim.Climate.strip(sim, i, "buried")
   make_peak(w, i)
   t.improvement = ""
  "Raise hills": make_hill(w, i)
  "Level it": make_flat(w, i)
  "Warm it", "Cool it": shift_heat(w, i, 1 if pick == "Warm it" else -1)
  _:
   t.bio = w.REIGN[pick][absi(hash([i, pick])) % 4]
   t.erase("cleared")
 if not t.water: w.keep_rules(i)
 unfit(sim, i)

static func shift_heat(w, i, step):
 var t = w.tiles[i]
 t.heat = clampf(t.heat + 0.12 * step, 0.0, 1.0)
 if t.bio in COLDER: t.bio = COLDER[clampi(COLDER.find(t.bio) + step, 0, 6)]
 elif t.bio in ["Jungle", "Swamp", "Mangroves"] and step < 0: t.bio = "Forest"
 elif t.bio in ["Marsh", "Bog"]: t.bio = "Swamp" if step > 0 else "Bog"

## What stood on the tile goes if the ground will no longer carry it.
static func unfit(sim, i):
 var t = sim.world.tiles[i]
 if t.improvement == DOME or not sim.Works.INFRA.has(t.improvement): return
 var rule = sim.Works.INFRA[t.improvement]
 if t.kind not in rule.get("kinds", [t.kind]) and not rule.get("water", false) or t.bio in rule.get("not_bios", []) or rule.has("bios") and t.bio not in rule.bios: t.improvement = ""

static func remake_home(sim, f, k, pick, lost, rng):
 var w = sim.world
 mark(sim)
 var guard = {}
 for i in w.tiles.size(): if w.tiles[i].get("domed", false) or w.hallowed(i) or w.tiles[i].get("wonder", ""): guard[i] = true
 for c in sim.cities:
  guard[c.at] = true
  for j in c.get("urban", []): guard[j] = true
 for c in sim.posts: guard[c.at] = true
 var free = range(w.tiles.size()).filter(func(i): return not guard.has(i))
 var land = free.filter(func(i): return not w.tiles[i].water)
 var done = []
 match pick:
  "Raise the seas":
   var low = land.filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].river < 0 and w.tiles[i].adj.any(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake" and w.tiles[a].bio != "Sea ice"))
   low.sort_custom(func(a, b): return w.tiles[a].height < w.tiles[b].height or w.tiles[a].height == w.tiles[b].height and a < b)
   for i in low.slice(0, ceili(land.size() * 0.07)):
    drown_for_good(sim, i)
    done.append(i)
  "Drain the seas":
   for i in free: if w.tiles[i].has("dry"):
    sim.Climate.surface(sim, i)
    done.append(i)
   var shoal = free.filter(func(i): return w.tiles[i].kind == "Shallow ocean" and w.tiles[i].bio != "Sea ice" and w.tiles[i].adj.filter(func(a): return not w.tiles[a].water).size() >= 2)
   shoal.sort_custom(func(a, b): return w.tiles[a].base > w.tiles[b].base or w.tiles[a].base == w.tiles[b].base and a < b)
   for i in shoal.slice(0, ceili(land.size() * 0.05)):
    sim.Climate.strip(sim, i, "left dry")
    for u in sim.units.duplicate(): if u.at == i and sim.UNITS[u.kind][7] == "Sea": sim.units.erase(u)
    make_land(w, i)
    w.tiles[i].improvement = ""
    done.append(i)
  "Warmer", "Cooler":
   var step = 1 if pick == "Warmer" else -1
   sim.society.warming = clampf(sim.society.warming + 0.8 * step, 0.0, sim.Climate.MOST)
   for i in land: if rng.randf() < 0.35:
    shift_heat(w, i, step)
    w.keep_rules(i)
    unfit(sim, i)
    done.append(i)
  "Raise mountain ranges":
   var left = ceili(land.size() * 0.05)
   var flat = land.filter(func(i): return w.tiles[i].kind in ["Plains", "Hills"] and w.tiles[i].river < 0)
   var open = {}
   for i in flat: open[i] = true
   while left > 0 and flat:
    var at = flat[rng.randi() % flat.size()]
    for n in 5 + rng.randi() % 5:
     if left <= 0 or not open.has(at): break
     raise_peak(sim, at)
     open.erase(at)
     flat.erase(at)
     done.append(at)
     left -= 1
     var next = w.tiles[at].adj.filter(func(a): return open.has(a))
     for a in next: if rng.randf() < 0.45 and w.tiles[a].kind == "Plains":
      make_hill(w, a)
      unfit(sim, a)
      done.append(a)
     if next.is_empty(): break
     at = next[rng.randi() % next.size()]
  "Level the ranges":
   for i in land: if w.tiles[i].kind in ["Mountains", "Hills"] and rng.randf() < 0.6:
    if w.tiles[i].kind == "Mountains": make_hill_from_peak(w, i)
    else: make_flat(w, i)
    unfit(sim, i)
    done.append(i)
  _:
   # The poles keep their ice and every dome its own country.
   var kept = {}
   for i in guard: if w.tiles[i].get("domed", false) or w.hallowed(i): kept[i] = w.tiles[i].bio
   var before = w.tiles.map(func(t): return [t.bio, t.kind])
   w.reign([pick])
   for i in kept: w.tiles[i].bio = kept[i]
   for i in w.tiles.size():
    var t = w.tiles[i]
    if t.kind == "Volcano" and guard.has(i): t.kind = before[i][1]
    if t.bio == before[i][0] and t.kind == before[i][1]: continue
    t.erase("cleared")
    unfit(sim, i)
    done.append(i)
 # Last, the settlements that did not come through.
 for e in lost:
  var c = sim.city_at(e.tile)
  if c == null: continue
  match e.fate:
   "sea": drown_for_good(sim, e.tile, FATES.sea[1])
   "peak", "lava":
    sim.Climate.lose_city(sim, c, FATES[e.fate][1], FATES[e.fate][0])
    raise_peak(sim, e.tile, "Mountains" if e.fate == "peak" else "Volcano")
   _:
    sim.Climate.lose_city(sim, c, FATES[e.fate][1], FATES[e.fate][0])
    w.tiles[e.tile].bio = "Ice" if e.fate == "ice" else "Desert"
  done.append(e.tile)
 settle(sim, done)

static func make_hill_from_peak(w, i):
 w.tiles[i].kind = "Hills"
 if w.tiles[i].bio == "Mountains": w.tiles[i].bio = "Tundra" if w.tiles[i].heat < 0.3 else "Grassland"
 make_hill(w, i)

static func drown_for_good(sim, i, how = "drowned"):
 sim.Climate.drown(sim, i, how, FATES.sea[0])
 # This sea does not fall back when the world cools. Only draining brings the land up again.
 sim.world.tiles[i].dry.need = -99.0

static func raise_peak(sim, i, kind = "Mountains"):
 sim.Climate.strip(sim, i, "buried")
 make_peak(sim.world, i, kind)
 sim.world.tiles[i].improvement = ""

## The land has changed for good, so whatever was worked out from it is worked out again.
static func settle(sim, done):
 if done.is_empty(): return
 var w = sim.world
 sim.Climate.settle(sim)
 for i in done:
  if not w.tiles[i].water: w.tiles[i].height = maxf(0.01, w.sample(w.tiles[i].p, i)[0])
  if i not in sim.society.changed: sim.society.changed.append(i)
 sim.lane_cache.clear()
 sim.lane_trees.clear()
 sim.lane_ground.clear()
 mark(sim)

static func turn(sim, f):
 for place in f.get("space", {}).get("worlds", {}).keys() + [sim.system.bodies[2].name]:
  var line = tasks(sim, f, place)
  for t in line.duplicate():
   if sim.turn < t.due: continue
   line.erase(t)
   if t.has("tile"): finish_local(sim, f, place, t)
   # A station lost before the work was done leaves the world as it was.
   elif sim.Realms.station_at(f, place) or not t.has("since"): finish_global(sim, f, place, t)
   else: sim.log_event(f.id, "%s on %s was never finished   ·   the station is gone" % [sim.ENGINES[t.kind][0], place])

## Planted country under domes feeds people: one food for every four tiles that live.
static func harvest(sim, f):
 var n = 0
 for place in f.get("space", {}).get("worlds", {}): for e in f.space.worlds[place].get("patch", {}).values(): n += int(e.has("life") and e.life not in ["Desert", "Ice", "Volcanic"])
 return n / 4
