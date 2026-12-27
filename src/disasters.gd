extends RefCounted
const Life = preload("res://src/livelihood.gd")
const Almanac = preload("res://src/almanac.gd")
const Tempests = preload("res://src/tempests.gd")

## Natural disasters strike where the planet makes them likely: earthquakes along plate boundaries,
## eruptions at volcanoes, floods on rivers and deltas, hurricanes on warm coasts, tsunamis on coasts
## near faults, droughts, wildfires, sandstorms and locusts in dry lands, blizzards in the cold,
## avalanches under steep mountains, tornadoes on open plains. A meteorite may fall anywhere.
## Each round every settlement rolls against the worst hazards in its surroundings, and a few strike
## out in the wild. Knowledge softens the blow, and every one of them leaves something behind.
const KINDS = {
"Earthquake": {"icon": "quake", "guard": "Engineering", "note": "Fault lines", "harm": "walls and buildings fall, and a coast may be hit by a tsunami", "gift": "may lay bare a seam of ore"},
"Eruption": {"icon": "volcano", "guard": "Scientific Method", "note": "Volcanoes", "harm": "lava and ash bury fields and kill", "gift": "ash makes rich soil"},
"Flood": {"icon": "flood", "guard": "Engineering", "note": "Rivers, deltas and floodplains", "harm": "harvests drown and works wash away", "gift": "silt makes rich soil"},
"Hurricane": {"icon": "storm", "guard": "Telecommunications", "note": "Warm, wet coasts", "harm": "roofs, ships and lives are lost", "gift": "rain ends any drought and driftwood can be gathered"},
"Tsunami": {"icon": "wave", "guard": "Telecommunications", "note": "Coasts near faults", "harm": "the shore is swept clean", "gift": "silt feeds the fields and shoals come inshore"},
"Drought": {"icon": "sun", "guard": "Agriculture", "note": "Dry grass and desert", "harm": "harvests fail", "gift": "dry riverbeds give up clay and stone"},
"Wildfire": {"icon": "fire", "guard": "Architecture", "note": "Dry forests and grassland", "harm": "it runs from tile to tile and burns what is built there", "gift": "embers feed the soil"},
"Blizzard": {"icon": "snow", "guard": "Shelter", "note": "Cold lands", "harm": "work stops and travellers freeze", "gift": "meltwater soaks the fields"},
"Tornado": {"icon": "storm", "guard": "Telecommunications", "note": "Open interior plains in spring and summer", "harm": "it cuts a track across several tiles", "gift": "fallen timber can be gathered"},
"Meteorite": {"icon": "star", "guard": "Rocketry", "note": "Anywhere on land, very rarely", "harm": "the blast flattens all around it and leaves a crater for good", "gift": "iron from the sky, and new questions for scholars"},
"Avalanche": {"icon": "snow", "guard": "Engineering", "note": "Below steep mountains, in cold or wet country", "harm": "snow, mud and rock bury works and travellers", "gift": "broken stone lies ready to use"},
"Sandstorm": {"icon": "storm", "guard": "Shelter", "note": "Open desert", "harm": "work stops and travellers are lost", "gift": "dust feeds the fields downwind"},
"Locusts": {"icon": "sun", "guard": "Agriculture", "note": "Farms beside dry grassland", "harm": "harvests are stripped", "gift": "their remains feed the soil"},
"Plague": {"icon": "plague", "guard": "Medicine", "note": "Crowded, unhealthy settlements, and any town that trades with a sick one", "harm": "residents fall ill and die, and health stays low until it passes", "gift": "scholars learn from it"}}
## Every kind is measured on its own scale of three grades, from a nuisance to the worst on record.
const GRADES = {
"Earthquake": ["M 5.8", "M 7.4", "M 9.1"], "Eruption": ["VEI 3", "VEI 5", "VEI 7"],
"Flood": ["10-year", "50-year", "500-year"], "Hurricane": ["Category 1", "Category 3", "Category 5"],
"Tsunami": ["3 m wave", "12 m wave", "35 m wave"], "Drought": ["D1", "D3", "Megadrought"],
"Wildfire": ["Class D", "Class F", "Megafire"], "Blizzard": ["Category 1", "Category 3", "Category 5"],
"Tornado": ["EF1", "EF3", "EF5"], "Meteorite": ["5 m rock", "20 m rock", "120 m rock"],
"Avalanche": ["D1", "D3", "D5"], "Sandstorm": ["Class 1", "Class 3", "Black storm"],
"Locusts": ["Outbreak", "Great swarm", "Plague swarm"], "Plague": ["Outbreak", "Great epidemic", "Great death"],
"Meteor swarm": ["Light fall", "Heavy fall", "Bombardment"], "Dust storm": ["Regional", "Hemispheric", "Global"],
"Moonquake": ["M 4.0", "M 5.5", "M 7.0"], "Great storm": ["Oval", "Great oval", "Planet-wide"],
"Debris cascade": ["Stage 1", "Stage 2", "Stage 3"], "Comet strike": ["1 km nucleus", "5 km nucleus", "20 km nucleus"],
"Ion storm": ["Class 1", "Class 3", "Class 5"], "Gamma burst": ["Glancing", "Near", "Direct hit"],
"Star plague": ["Outbreak", "Great epidemic", "Great death"], "Magnetar quake": ["Glitch", "Starquake", "Giant flare"],
"Supernova": ["Type Ia", "Type II", "Hypernova"], "Rogue star": ["Red dwarf", "Yellow star", "Blue giant"],
"Quasar flare": ["Flicker", "Flare", "Blazar"], "Galactic collision": ["Grazing", "Passing", "Head-on"],
"Dark tide": ["Ebb", "Surge", "Deep surge"]}
const SHADES = ["d8d35c", "ee7a30", "d8302c"]
static func grade_name(kind, grade): return GRADES[kind][clampi(grade, 0, 2)]

## Every disaster there is, from the home fields to the far galaxies, told in the same words.
static func catalog():
 var out = KINDS.duplicate()
 for k in Tempests.KINDS: out[k] = Tempests.entry(k)
 return out

## Small ones are common and great ones rare. Heat shifts the odds for whatever feeds on it.
func roll(sim, kind, rng):
 var x = rng.randf()
 if kind in sim.Climate.FED: x = pow(x, 1.0 / (1.0 + 0.25 * sim.society.warming))
 return int(x > 0.55) + int(x > 0.88)
const DRY = ["Desert", "Savannah"]
const BURN = ["Forest", "Taiga", "Savannah", "Grassland"]

var recent = []

## Where each hazard can strike at all, and how likely it is there against the worst places for it. Nothing here bends:
## a sandstorm needs desert, an avalanche a snowy mountain, a wave from the sea a coast by a fault.
func risk(w, i):
 var t = w.tiles[i]
 var out = {}
 if t.water: return out
 var fault = t.get("fault", 9)
 var up = absf(t.p.y)
 var coast = t.form == "Coast" or t.adj.any(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake")
 if fault <= 1: out["Earthquake"] = 0.01
 elif fault == 2: out["Earthquake"] = 0.004
 if t.kind == "Volcano": out["Eruption"] = 0.014
 if t.river >= 0: out["Flood"] = 0.012 if t.get("floodplain", false) or t.form in ["Delta", "Valley", "Floodplain"] else 0.004
 elif t.form == "Floodplain": out["Flood"] = 0.006
 if coast and t.heat > 0.62 and t.wet > 0.38 and up > 0.07 and up < 0.62: out["Hurricane"] = 0.011
 if coast and fault <= 2: out["Tsunami"] = 0.003
 if t.bio == "Savannah" or t.bio == "Grassland" and t.wet < 0.4: out["Drought"] = 0.009
 if t.bio in BURN and t.wet < 0.55 and t.heat > 0.35: out["Wildfire"] = 0.007
 if t.heat < 0.24 or t.bio in ["Tundra", "Ice", "Taiga"]: out["Blizzard"] = 0.01
 if t.kind == "Plains" and not coast and t.bio in ["Grassland", "Savannah"] and up > 0.28 and up < 0.76: out["Tornado"] = 0.006
 if t.bio == "Desert" and t.kind in ["Plains", "Hills"]: out["Sandstorm"] = 0.006
 if t.bio in ["Savannah", "Grassland"] and t.heat > 0.5 and t.wet < 0.5: out["Locusts"] = 0.004
 if t.kind == "Mountains" and t.heat < 0.42: out["Avalanche"] = 0.006
 return out

## Worst hazards around a tile (the tile and its neighbors), with the tile that sets each.
func exposure(w, at):
 var best = {}
 for i in [at] + w.tiles[at].adj:
  var r = risk(w, i)
  for k in r:
   if not best.has(k) or r[k] > best[k][0]: best[k] = [r[k], i]
 return best

func season_factor(kind, season):
 match kind:
  "Hurricane": return 1.8 if season == 2 else (0.6 if season == 0 else 1.0)
  "Blizzard": return 2.0 if season == 0 else (0.2 if season == 2 else 1.0)
  "Flood": return 1.6 if season == 1 else 1.0
  "Drought", "Wildfire": return 1.7 if season == 2 else (0.4 if season == 0 else 1.0)
  "Sandstorm", "Locusts": return 1.5 if season in [1, 2] else 0.6
  "Avalanche": return 1.7 if season in [0, 1] else 0.6
  "Tornado": return 1.9 if season == 1 else (1.3 if season == 2 else 0.15)
 return 1.0

## Roll once per round for every settlement. Returns the disasters that struck.
func play_round(sim):
 recent = []
 var w = sim.world
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([w.world_seed, sim.turn, "disaster"])
 var scale = float(sim.options.get("disasters", 1))
 if sim.statecraft.active(sim, "Climate pact"): scale *= 0.8
 var fury = sim.Climate.fury(sim)
 if sim.statecraft.active(sim, "Planetary defense"): scale *= 0.7
 # The same dice are thrown for whoever lives beyond the planet.
 Tempests.round_(sim, scale)
 if scale <= 0.0: return recent
	# Remote vents erupt too. Nearby towns take damage only once per event.
 for i in w.tiles.size():
  if w.vent_state(i, sim.turn) != 1 or sim.turn - w.tiles[i].get("erupted", -100) < 5: continue
  if rng.randf() > 0.063 * scale: continue
  w.tiles[i].erupted = sim.turn

  for a in w.tiles[i].adj: w.tiles[a].ashfall = sim.turn
  var affected = sim.cities.filter(func(c): return c.at in w.tiles[i].adj)
  strike(sim, "Eruption", affected[0] if affected else nearest(sim, i), i, roll(sim, "Eruption", rng), rng)
 # Every other kind picks its own place on the map. Nobody's city draws it, and most of the world is empty.
 var wide = clampf(w.tiles.size() / 2500.0, 0.4, 2.0)
 for kind in OFTEN:
  var fed = kind in sim.Climate.FED
  if rng.randf() > OFTEN[kind] * wide * scale * (fury if fed else 1.0): continue
  var i = place(sim, kind, rng)
  if i < 0: continue
  var f = sim.players[w.tiles[i].owner] if w.tiles[i].owner >= 0 and w.tiles[i].owner < sim.players.size() else null
  var c = nearest(sim, i)
  # What a people knows and has built can turn a blow aside or soften it.
  if f:
   if rng.randf() < mini(80, sim.Gifts.rule(sim, f, "ward%")) / 100.0: continue
   if kind in ["Drought", "Flood"] and (sim.Gifts.rule(sim, f, "calm") or c and "Hoover Dam" in c.built) or kind == "Drought" and sim.Boons.rule(sim, f, "rain"): continue
  if fed and w.tiles[i].get("domed", false): continue
  var calm = fed and f and sim.Climate.running(sim, f, "shield")
  if calm and rng.randf() < 0.75: continue
  var sev = roll(sim, kind, rng) - int(f != null and KINDS[kind].guard in f.tech) - int(calm)
  if kind in ["Flood", "Tsunami"] and sim.Climate.walled(sim, i): sev -= 1
  sev = maxi(0, sev)
  strike(sim, kind, c, i, sev, rng)
  if kind == "Earthquake": sea_answers(sim, i, sev, rng)
 for c in sim.cities.duplicate():
  if c.pop < 5 or c.get("plague", 0) > sim.turn - 12 or rng.randf() > contagion(sim, c) * scale: continue
  var f = sim.players[c.owner] if c.owner < sim.players.size() else null
  strike(sim, "Plague", c, c.at, maxi(0, roll(sim, "Plague", rng) - int(f != null and "Medicine" in f.tech)), rng)
 return recent

## How often each kind strikes somewhere on a world of middling size, in a turn.
const OFTEN = {"Earthquake": 0.035, "Flood": 0.045, "Hurricane": 0.03, "Tsunami": 0.008, "Drought": 0.035, "Wildfire": 0.04,
"Blizzard": 0.035, "Tornado": 0.03, "Avalanche": 0.025, "Sandstorm": 0.035, "Locusts": 0.018, "Meteorite": 0.005}

## Any place on the world where this kind can strike, taken by chance, in the season and the weather it needs.
func place(sim, kind, rng):
 var w = sim.world
 for attempt in 260:
  var i = rng.randi() % w.tiles.size()
  var t = w.tiles[i]
  if t.has("natural_id"): continue
  if kind == "Meteorite":
   if not t.water and sim.city_at(i) == null: return i
   continue
  var odds = risk(w, i).get(kind, 0.0)
  if odds <= 0.0: continue
  var season = (Almanac.season(sim.turn, t.p.y) + 1) % 4
  var wet = Almanac.rain(sim.turn, t)
  if kind == "Blizzard" and Almanac.heat(sim.turn, t) > 0.34: continue
  if kind in ["Wildfire", "Drought", "Sandstorm", "Locusts"] and wet > 0.6: continue
  if kind == "Flood" and wet < 0.35: continue
  if rng.randf() < odds / 0.012 * lerpf(1.0, season_factor(kind, season), smoothstep(0.06, 0.48, absf(t.p.y))): return i
 return -1

## The settlement whose land a tile is, or the nearest one within a few days of it.
func nearest(sim, i):
 var best = null
 var far = 3.6
 for c in sim.cities:
  if c.at == i or i in c.get("land", []): return c
  var d = sim.world.near(c.at, i)
  if d < far and sim.world.tiles[i].owner in [-1, c.owner]:
   far = d
   best = c
 return best if sim.world.tiles[i].owner >= 0 else null

## Sickness breeds where people crowd without clean water and care, and it travels with caravans and ships.
func contagion(sim, c):
 var r = 0.002 + 0.00025 * c.pop + 0.0004 * maxf(0.0, 55.0 - sim.health(c))
 for o in sim.cities:
  if o.at == c.at or o.get("plague", 0) <= sim.turn: continue
  if sim.world.near(o.at, c.at) < 6.0: r += 0.05
 if c.owner < sim.players.size():
  for t in sim.players[c.owner].get("lanes", []):
   if t.path.is_empty() or c.at not in [t.path[0], t.path[-1]]: continue
   var o = sim.city_at(t.path[-1] if t.path[0] == c.at else t.path[0])
   if o and o.get("plague", 0) > sim.turn: r += 0.05
 return r

## A quake on the coast may push up the sea.
func sea_answers(sim, i, sev, rng):
 var w = sim.world
 if sev < 1 or rng.randf() > 0.4 * sev: return
 for j in w.patch(i, 4):
  if not risk(w, j).has("Tsunami"): continue
  strike(sim, "Tsunami", nearest(sim, j), j, maxi(0, sev - int(sim.Climate.walled(sim, j))), rng)
  return

func study(sim, f, much):
 if f.get("target", "") and f.has("progress"): f.progress[f.target] = f.progress.get(f.target, 0.0) + much

func enrich(t, n): t.soil = minf(1.0, t.get("soil", 0.0) + n)

## Ore or stone laid bare on a tile that had nothing of the kind.
func bare_ore(sim, area, rng, kinds):
 var w = sim.world
 var free = area.filter(func(i):
  var t = w.tiles[i]
  return not t.water and not t.get("navigable", false) and not t.res and not t.improvement and not t.has("natural_id") and not sim.city_at(i))
 if free.is_empty(): return ""
 var i = free[rng.randi() % free.size()]
 w.tiles[i].res = kinds[rng.randi() % kinds.size()]
 w.tiles[i].struck = true
 return w.tiles[i].res

## What a disaster does to the land itself, near a town or far from anyone. Returns the tiles it crossed,
## the worst hit first.
func mark(sim, kind, center, home, sev, rng, lost):
 var w = sim.world
 var path = [center]
 match kind:
  "Tornado":
   # The track runs on in one direction, wandering a little.
   var way = rng.randf() * TAU
   var ref = Vector3.UP.cross(w.tiles[center].p).normalized()
   way = ref * cos(way) + ref.cross(w.tiles[center].p) * sin(way)
   for n in 2 + sev:
    var here = w.tiles[path[-1]]
    var next = here.adj.filter(func(a): return a not in path and not w.tiles[a].water and w.tiles[a].kind != "Mountains")
    if next.is_empty(): break
    next.sort_custom(func(a, b): return (w.tiles[a].p - here.p).dot(way) > (w.tiles[b].p - here.p).dot(way))
    path.append(next[0] if rng.randf() < 0.75 or next.size() < 2 else next[1])
   w.tiles[path[-1]].twister = sim.turn
  "Wildfire":
   # Fire runs from tile to tile while there is dry country to burn.
   var k = 0
   while k < path.size() and path.size() < 2 + 3 * sev:
    for a in w.tiles[path[k]].adj:
     var t = w.tiles[a]
     if a in path or t.water or t.bio not in BURN or t.has("natural_id") or t.river >= 0 and rng.randf() < 0.6: continue
     if rng.randf() < 0.75 - 0.5 * t.wet + 0.12 * sev and path.size() < 2 + 3 * sev: path.append(a)
    k += 1
   for i in path:
    var t = w.tiles[i]
    if t.bio not in BURN: continue
    t["burnt"] = sim.turn
    enrich(t, 0.1)
  "Avalanche":
   var down = w.tiles[center].adj.filter(func(a): return not w.tiles[a].water and w.tiles[a].kind != "Mountains")
   down.sort_custom(func(a, b): return w.near(a, home) < w.near(b, home))
   path.append_array(down.slice(0, sev))
  "Meteorite":
   var spots = w.patch(center, 2).filter(func(i):
    var t = w.tiles[i]
    return i != home and not t.water and t.river < 0 and t.kind in ["Plains", "Hills"] and not t.has("natural_id") and not t.has("crater") and not t.get("wonder", "") and not w.carve.has(i) and not sim.city_at(i) and not sim.post_at(i) and not t.adj.any(func(a): return w.tiles[a].river == i or w.tiles[a].has("natural_id")))
   if home == center and center in spots: spots = [center]
   if spots.is_empty(): return path
   var i = spots[rng.randi() % spots.size()]
   var t = w.tiles[i]
   path = [i]
   if t.improvement: lost.append(t.improvement + " vaporised")
   t.improvement = ""
   t.erase("broken")
   t.crater = 0.13 + 0.05 * sev
   t.res = "Iron"
   t.struck = true
   t.burnt = sim.turn
   w._marks.clear()
   for a in t.adj:
    var o = w.tiles[a]
    if o.water: continue
    o.burnt = sim.turn
  "Sandstorm":
   for i in w.patch(center, 2): if not w.tiles[i].water: enrich(w.tiles[i], 0.05)
 return path

## What a blow does to whatever stands in its way, for each step of its strength: [chance to break an improvement, chance
## to break a building, health lost by units, chance that people of a worked tile die, health lost by a city, what is said].
const HARM = {
"Earthquake": [0.15, 0.1, 9, 0.05, 14, "collapsed"], "Eruption": [0.4, 0.15, 20, 0.16, 14, "buried in ash"],
"Flood": [0.25, 0.08, 8, 0.07, 6, "washed away"], "Hurricane": [0.15, 0.09, 13, 0.05, 14, "blown down"],
"Tsunami": [0.35, 0.16, 20, 0.16, 18, "swept away"], "Drought": [0.0, 0.0, 0, 0.0, 0, ""],
"Wildfire": [0.3, 0.08, 11, 0.07, 8, "burned"], "Blizzard": [0.0, 0.0, 12, 0.04, 0, ""],
"Tornado": [0.28, 0.13, 15, 0.08, 12, "torn apart"], "Meteorite": [0.35, 0.2, 28, 0.2, 18, "flattened"],
"Avalanche": [0.35, 0.1, 18, 0.12, 6, "buried"], "Sandstorm": [0.05, 0.0, 9, 0.02, 0, "choked with sand"],
"Locusts": [0.0, 0.0, 0, 0.0, 0, ""], "Plague": [0.0, 0.0, 0, 0.0, 0, ""]}

## Break, wound and kill along the path. Returns {who was hurt: true} for every people that lost something.
func harm(sim, kind, ground, sev, rng, lost):
 var w = sim.world
 var row = HARM[kind]
 var hit = {}
 var dead = {}
 for i in ground:
  var t = w.tiles[i]
  var town = sim.city_at(i)
  if t.owner >= 0: hit[t.owner] = true
  if t.improvement and town == null and rng.randf() < row[0] * sev:
   sim.Strata.blame(sim, i, row[5])
   lost.append("%s %s" % [sim.Instead.wreck(sim, i), row[5]])
  for c in sim.cities:
   for k in c.get("sites", {}):
    if c.sites[k] == i and k in c.built and rng.randf() < row[1] * sev and sim.Instead.damage(sim, c, k): lost.append("%s %s" % [k, row[5]])
  if town or t.has("urban"):
   var c = town if town else sim.city_at(t.urban)
   if c == null: continue
   var frail = sim.Instead.frail(sim, c).filter(func(k): return c.get("sites", {}).get(k, -1) < 0)
   for n in sev: if frail and rng.randf() < row[1] * 1.6:
    var k = frail[rng.randi() % frail.size()]
    frail.erase(k)
    if sim.Instead.damage(sim, c, k): lost.append("%s %s" % [k, row[5]])
   if row[4]: c.hp = maxi(10, c.hp - row[4] * sev)
  # Whoever was working there when it came.
  if row[3] > 0.0 and t.owner >= 0 and t.owner < sim.players.size():
   for c in sim.towns(t.owner):
    if i not in sim.territory(c) or i not in sim.work(c) or c.pop - dead.get(c.at, 0) <= 1: continue
    if rng.randf() < row[3] * sev: dead[c.at] = dead.get(c.at, 0) + 1
 for at in dead:
  var c = sim.city_at(at)
  c.pop = maxi(1, c.pop - dead[at])
 for u in sim.units:
  if u.at not in ground or row[2] == 0 or sim.UNITS[u.kind][7] in ["Air", "Missile"]: continue
  hit[u.owner] = true
  u.hp -= row[2] * sev + rng.randi() % 9
  if u.hp <= 0: lost.append("%s lost" % sim.unit_name(u))
 for u in sim.units.duplicate(): if u.hp <= 0: sim.units.erase(u)
 return [hit, dead]

## Strikes at a tile. c is the settlement whose land it is or lies close by, or null out in the wild.
func strike(sim, kind, c, center, grade, rng):
 grade = clampi(grade, 0, 2)
 var sev = grade + 1
 var w = sim.world
 var area = [center] + w.tiles[center].adj
 # Only storms and waves from the sea trouble ships.
 if kind not in ["Hurricane", "Tsunami"]: area = area.filter(func(i): return not w.tiles[i].water)
 if kind == "Hurricane" and sev > 1: area = w.patch(center, 2)
 var lost = []
 var gift = ""
 var path = [center]
 var f = sim.players[c.owner] if c and c.owner < sim.players.size() else null
 if f: sim.Gifts.event(sim, f, "lost", c)
 if c:
  c.shock_end = sim.turn + 2 + sev
  c.shock = kind.to_lower()
 var ground = area
 match kind:
  "Earthquake":
   if sim.players.size() and rng.randf() < 0.25 + 0.15 * sev:
    var ore = bare_ore(sim, area, rng, ["Copper", "Iron", "Gold", "Coal", "Tin"])
    if ore: gift = "a seam of %s laid bare" % ore.to_lower()
  "Eruption":
   if w.tiles[center].kind == "Volcano": w.tiles[center].erupted = sim.turn
   for a in w.tiles[center].adj: w.tiles[a].ashfall = sim.turn
   for i in area: enrich(w.tiles[i], 0.15)
   gift = "the soil will be richer"
  "Flood":
   ground = area.filter(func(i): return w.tiles[i].river >= 0 or w.tiles[i].form in ["Floodplain", "Delta", "Valley"] or w.tiles[i].get("floodplain", false))
   for i in ground:
    w.tiles[i].flooded = sim.turn
    enrich(w.tiles[i], 0.08)
   if c: sim.blight(c, 1 + sev)
   gift = "the soil will be richer"
  "Hurricane":
   for o in sim.cities: if o.at in w.patch(center, 3) and o.get("drought", 0) > 0: o.drought = 0
   if c: c.prod = int(c.prod * 0.5)
   if f:
    sim.gain(f, "Wood", 4 * sev, c)
    gift = "%d wood gathered from the wreckage" % (4 * sev)
  "Tsunami":
   ground = area.filter(func(i): return w.tiles[i].water or w.tiles[i].form == "Coast" or w.tiles[i].adj.any(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake"))
   for i in ground: if not w.tiles[i].water: enrich(w.tiles[i], 0.06)
   var bays = area.filter(func(i): return w.tiles[i].kind == "Shallow ocean" and not w.tiles[i].res and not w.tiles[i].has("natural_id"))
   if bays:
    w.tiles[bays[rng.randi() % bays.size()]].res = "Fish"
    gift = "shoals of fish have come inshore"
  "Drought":
   if c: c["drought"] = 2 + 2 * sev
   if f:
    sim.gain(f, "Stone", 5 * sev, c)
    gift = "%d stone dug from dry riverbeds" % (5 * sev)
  "Wildfire":
   path = mark(sim, kind, center, c.at if c else center, sev, rng, lost)
   ground = path
   gift = "the soil will be richer"
  "Tornado":
   path = mark(sim, kind, center, c.at if c else center, sev, rng, lost)
   ground = path
   if f:
    sim.gain(f, "Wood", 3 * sev, c)
    gift = "%d wood gathered from fallen trees" % (3 * sev)
  "Blizzard":
   if c:
    sim.blight(c, sev)
    c.prod = max(0, c.prod - 8 * sev)
   for i in area: enrich(w.tiles[i], 0.05)
   gift = "meltwater will feed the fields"
  "Meteorite":
   path = mark(sim, kind, center, c.at if c else center, sev, rng, lost)
   if not w.tiles[path[0]].water: w.tiles[path[0]].res = "Meteorite"
   ground = [path[0]] + w.tiles[path[0]].adj.filter(func(i): return not w.tiles[i].water)
   for g in sim.players: if path[0] in g.seen: study(sim, g, 2.0)
   gift = "its iron lies in the crater"
  "Avalanche":
   path = mark(sim, kind, center, c.at if c else center, sev, rng, lost)
   ground = path
   if f:
    sim.gain(f, "Stone", 5 * sev, c)
    gift = "%d stone from the fallen rock" % (5 * sev)
  "Sandstorm":
   path = mark(sim, kind, center, c.at if c else center, sev, rng, lost)
   ground = area.filter(func(i): return w.tiles[i].bio == "Desert")
   if c: c.prod = int(c.prod * (0.8 - 0.15 * sev))
   gift = "dust has fed the fields downwind"
  "Locusts":
   for i in area: if w.tiles[i].improvement in ["Farm", "Plantation"]: enrich(w.tiles[i], 0.08)
   if c:
    sim.blight(c, 1 + sev)
    sim.feed(c, 2 * sev)
   gift = "the swarm was eaten too"
  "Plague":
   var mild = 0.5 if f and "Seed vault" in f.projects else 1.0
   c.plague = sim.turn + maxi(2, int((2 + 2 * sev) * mild))
   var gone = maxi(1, int(c.pop * 0.07 * sev * mild))
   lost.append("%d residents died" % mini(gone, c.pop - 1))
   c.pop = maxi(1, c.pop - gone)
   if f:
    study(sim, f, 0.5 * sev)
    gift = "scholars learn from it"
 var toll = harm(sim, kind, ground, sev, rng, lost)
 if kind == "Plague": toll[0][c.owner] = true
 if kind == "Tornado": w.tiles[path[-1]].gale = grade
 var dead = toll[1].values().reduce(func(a, b): return a + b, 0)
 var msg = "%s (%s) %s" % [kind, grade_name(kind, grade), "struck %s" % c.name if c and center in [c.at] + c.get("urban", []) else ("struck near %s" % c.name if c else "in empty country")]
 if dead: msg += "   ·   %d %s lost" % [dead, "resident" if dead == 1 else "residents"]
 if kind == "Drought" and c: msg += "   ·   harvests fail for %d turns" % c.drought
 if lost.size(): msg += "   ·   " + ", ".join(lost.slice(0, 3))
 if gift: msg += "   ·   " + gift
 for id in toll[0]: if id < sim.players.size(): sim.log_event(id, msg, center)
 recent.append({"kind": kind, "at": path[0], "city": c.name if c else "", "owner": c.owner if c else -1, "sev": sev, "grade": grade, "path": path, "msg": msg, "hit": toll[0].keys()})

## Share of a player's settlements exposed to each hazard, for the hazards lens and advisors.
func summary(sim, id):
 var tally = {}
 for c in sim.towns(id):
  for k in exposure(sim.world, c.at): tally[k] = tally.get(k, 0) + 1
 return tally
