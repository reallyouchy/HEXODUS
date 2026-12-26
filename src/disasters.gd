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

## Chance per round that each hazard strikes at tile i.
func risk(w, i):
 var t = w.tiles[i]
 var out = {}
 if t.water: return out
 var fault = t.get("fault", 9)
 var coast = t.form == "Coast" or t.adj.any(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake")
 if fault <= 1: out["Earthquake"] = 0.01
 elif fault == 2: out["Earthquake"] = 0.004
 if t.kind == "Volcano": out["Eruption"] = 0.014

 if t.river >= 0: out["Flood"] = 0.012 if t.get("floodplain", false) or t.form in ["Delta", "Valley"] else 0.005
 elif t.form == "Floodplain": out["Flood"] = 0.006
 if t.get("erosion", 0.0) > 0.0: out["Flood"] = out.get("Flood", 0.0) + Life.DATA.flood * t.erosion / Life.DATA.erosion
 if coast and t.heat > 0.62 and t.wet > 0.38: out["Hurricane"] = 0.011
 if coast and fault <= 2: out["Tsunami"] = 0.003
 if t.bio in DRY or (t.wet < 0.22 and t.heat > 0.4): out["Drought"] = 0.009
 if t.bio in BURN and t.wet < 0.55 and t.heat > 0.35: out["Wildfire"] = 0.007
 if t.heat < 0.24 or t.bio in ["Tundra", "Ice", "Taiga"]: out["Blizzard"] = 0.01
 if t.kind == "Plains" and not coast and t.bio in ["Grassland", "Savannah", "Forest"] and absf(t.p.y) > 0.28 and absf(t.p.y) < 0.72: out["Tornado"] = 0.006
 if t.bio == "Desert" and t.kind != "Mountains": out["Sandstorm"] = 0.006
 if t.bio in ["Savannah", "Grassland"] and t.heat > 0.5 and t.wet < 0.5: out["Locusts"] = 0.004
 if t.kind == "Mountains" and (t.heat < 0.42 or t.wet > 0.5): out["Avalanche"] = 0.006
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
  if affected:
   strike(sim, "Eruption", affected[0], i, roll(sim, "Eruption", rng), rng)
  elif i in sim.p.seen: recent.append({"kind": "Eruption", "at": i, "city": "", "owner": -1, "sev": 1, "grade": 0, "path": [i], "msg": "A volcano erupted"})
 wild(sim, scale, rng)
 for c in sim.cities.duplicate():
  var ex = exposure(w, c.at)
  # The sky is the same over every town, so it is no part of the lens that shows where hazards lie.
  ex["Meteorite"] = [0.0006, c.at]
  var owner = sim.players[c.owner] if c.owner < sim.players.size() else null
  if c.pop >= 5: ex["Plague"] = [contagion(sim, c), c.at]
  for kind in ex:
   if kind == "Eruption" or kind == "Plague" and c.get("plague", 0) > sim.turn - 12: continue
   var tile = w.tiles[c.at]
   var season = (Almanac.season(sim.turn, tile.p.y) + 1) % 4
   var factor = lerpf(1.0, season_factor(kind, season), smoothstep(0.06, 0.48, absf(tile.p.y)))
   var wet = Almanac.rain(sim.turn, tile)
   if kind in ["Wildfire", "Drought", "Sandstorm", "Locusts"]: factor *= 1.45 - wet
   if kind == "Flood": factor *= 0.67 + wet
   if kind == "Blizzard" and Almanac.heat(sim.turn, tile) > 0.34: continue
   var chance = ex[kind][0] * factor * scale
   if owner: chance *= 1.0 - mini(80, sim.Gifts.rule(sim, owner, "ward%")) / 100.0
   if owner and kind in ["Drought", "Flood"] and sim.Gifts.rule(sim, owner, "calm"): continue
   var guard = KINDS[kind].guard
   if owner and guard in owner.tech: chance *= 0.55
   if kind == "Drought" and owner and sim.Boons.rule(sim, owner, "rain") or kind in ["Drought", "Flood"] and "Hoover Dam" in c.built: continue
   var fed = kind in sim.Climate.FED
   if fed: chance *= fury
   # The weather stops at a sky dome.
   if fed and tile.get("domed", false): continue
   var calm = fed and owner and sim.Climate.running(sim, owner, "shield")
   if calm: chance *= 0.25
   if rng.randf() < chance:
    var sev = roll(sim, kind, rng) - int(owner != null and guard in owner.tech) - int(calm)
    if kind in ["Flood", "Tsunami"] and sim.Climate.walled(sim, c.at): sev -= 1
    sev = maxi(0, sev)
    strike(sim, kind, c, ex[kind][1], sev, rng)
    if kind == "Earthquake": sea_answers(sim, c, sev, rng)
    break
 return recent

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

## What strikes country where nobody lives. It is seen, heard and remembered by whoever knows the land.
const WILD = {"Meteorite": 0.005, "Tornado": 0.03, "Wildfire": 0.03, "Avalanche": 0.02, "Sandstorm": 0.02}
func wild(sim, scale, rng):
 var w = sim.world
 for kind in WILD:
  if rng.randf() > WILD[kind] * scale * (sim.Climate.fury(sim) if kind in sim.Climate.FED else 1.0): continue
  for attempt in 60:
   var i = rng.randi() % w.tiles.size()
   if w.tiles[i].water or kind != "Meteorite" and not risk(w, i).has(kind) or sim.city_at(i) or w.tiles[i].adj.any(func(a): return sim.city_at(a)): continue
   var grade = roll(sim, kind, rng)
   var sev = grade + 1
   var path = mark(sim, kind, i, i, sev, rng, [])
   if kind == "Tornado": w.tiles[path[-1]].gale = grade
   hurt(sim, path, 14 + 8 * sev)
   if kind == "Meteorite":
    if not w.tiles[path[0]].water: w.tiles[path[0]].res = "Meteorite"
    for f in sim.players: if path[0] in f.seen: study(sim, f, 2.0)
   recent.append({"kind": kind, "at": path[0], "city": "", "owner": -1, "sev": sev, "grade": grade, "path": path, "msg": {"Meteorite": "A meteorite has fallen. Its iron lies in the crater", "Tornado": "A tornado crossed empty country", "Wildfire": "Fire swept through the wild. New growth will follow", "Avalanche": "A mountainside came down", "Sandstorm": "A wall of dust crossed the desert"}[kind]})
   break

## A quake on the coast may push up the sea.
func sea_answers(sim, c, sev, rng):
 var w = sim.world
 if sev < 1 or rng.randf() > 0.4 * sev: return
 for o in sim.cities:
  if w.near(o.at, c.at) < 4.5 and w.tiles[o.at].adj.any(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake"):
   strike(sim, "Tsunami", o, o.at, maxi(0, sev - int(sim.Climate.walled(sim, o.at))), rng)
   return

func study(sim, f, much):
 if f.get("target", "") and f.has("progress"): f.progress[f.target] = f.progress.get(f.target, 0.0) + much

func enrich(t, n): t.soil = minf(1.0, t.get("soil", 0.0) + n)

## Ore or stone laid bare on a tile that had nothing of the kind.
func bare_ore(sim, area, rng, kinds):
 var w = sim.world
 var free = area.filter(func(i):
  var t = w.tiles[i]
  return not t.water and not t.res and not t.improvement and not t.has("natural_id") and not sim.city_at(i))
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
   for i in path:
    var t = w.tiles[i]
    if t.improvement and rng.randf() < 0.3 * sev:
     lost.append(t.improvement + " torn apart")
     t.improvement = ""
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
    if t.improvement and not sim.city_at(i):
     lost.append(t.improvement + " burned")
     t.improvement = ""
    t["burnt"] = sim.turn
    enrich(t, 0.1)
  "Avalanche":
   var down = w.tiles[center].adj.filter(func(a): return not w.tiles[a].water and w.tiles[a].kind != "Mountains")
   down.sort_custom(func(a, b): return w.near(a, home) < w.near(b, home))
   path.append_array(down.slice(0, sev))
   for i in path.slice(1):
    var t = w.tiles[i]
    if t.improvement and not sim.city_at(i):
     lost.append(t.improvement + " buried")
     t.improvement = ""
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
   t.crater = 0.13 + 0.05 * sev
   t.res = "Iron"
   t.struck = true
   t.burnt = sim.turn
   w._marks.clear()
   for a in t.adj:
    var o = w.tiles[a]
    if o.water: continue
    o.burnt = sim.turn
    if o.improvement and not sim.city_at(a) and rng.randf() < 0.3 * sev:
     lost.append(o.improvement + " flattened")
     o.improvement = ""
  "Sandstorm":
   for i in w.patch(center, 2): if not w.tiles[i].water: enrich(w.tiles[i], 0.05)
 return path

func strike(sim, kind, c, center, grade, rng):
 grade = clampi(grade, 0, 2)
 var sev = grade + 1
 var w = sim.world
 var area = [center] + w.tiles[center].adj
 # Only storms and waves from the sea trouble ships.
 if kind not in ["Hurricane", "Tsunami"]: area = area.filter(func(i): return not w.tiles[i].water)
 var lost = []
 var gift = ""
 var path = [center]
 var f = sim.players[c.owner] if c.owner < sim.players.size() else null
 if f: sim.Gifts.event(sim, f, "lost", c)
 c.shock_end = sim.turn + 2 + sev
 c.shock = kind.to_lower()
 var start_pop = c.pop
 match kind:
  "Earthquake":
   c.pop = max(1, c.pop - (sev - 1))
   c.hp = max(10, c.hp - 18 * sev)
   if c.built.size() and rng.randf() < 0.22 * sev:
    var b = c.built[rng.randi() % c.built.size()]
    if b not in sim.WONDERS:
     c.built.erase(b)
     lost.append(b + " collapsed")
   if rng.randf() < 0.25 + 0.15 * sev:
    var ore = bare_ore(sim, area, rng, ["Copper", "Iron", "Gold", "Coal", "Tin"])
    if ore: gift = "a seam of %s laid bare" % ore.to_lower()
  "Eruption":
   if w.tiles[center].kind == "Volcano": w.tiles[center].erupted = sim.turn
   for a in w.tiles[center].adj: w.tiles[a].ashfall = sim.turn
   c.pop = max(1, c.pop - sev)
   for i in area:
    var t = w.tiles[i]
    if t.improvement: lost.append(t.improvement + " buried")
    t.improvement = ""
    t.soil = min(1.0, t.soil + 0.15)
   gift = "the soil will be richer"
   hurt(sim, area, 25 + 12 * sev)
  "Flood":
   sim.blight(c, 1 + sev)
   if sev >= 3: c.pop = max(1, c.pop - 1)
   for i in area:
    var t = w.tiles[i]
    if t.river >= 0 or t.form in ["Floodplain", "Delta"]:
     t.flooded = sim.turn
     if t.improvement and rng.randf() < 0.35 * sev:
      lost.append(t.improvement + " washed away")
      t.improvement = ""
     t.soil = min(1.0, t.soil + 0.08)
   gift = "the soil will be richer"
  "Hurricane":
   c.hp = max(10, c.hp - 20 * sev)
   if sev >= 2: c.pop = max(1, c.pop - 1)
   c.prod = int(c.prod * 0.5)
   hurt(sim, area, 20 + 10 * sev)
   for o in sim.cities: if o.at in w.patch(center, 3) and o.get("drought", 0) > 0: o.drought = 0
   if f:
    sim.gain(f, "Wood", 4 * sev, c)
    gift = "%d wood gathered from the wreckage, and any drought is over" % (4 * sev)
  "Tsunami":
   c.pop = max(1, c.pop - sev)
   c.hp = max(10, c.hp - 25)
   for i in area:
    var t = w.tiles[i]
    if t.form == "Coast" and t.improvement:
     lost.append(t.improvement + " swept away")
     t.improvement = ""
    if not t.water: enrich(t, 0.06)
   hurt(sim, area, 30)
   var bays = area.filter(func(i): return w.tiles[i].kind == "Shallow ocean" and not w.tiles[i].res and not w.tiles[i].has("natural_id"))
   if bays:
    w.tiles[bays[rng.randi() % bays.size()]].res = "Fish"
    gift = "shoals of fish have come inshore"
  "Drought":
   c["drought"] = 2 + 2 * sev
   if f:
    sim.gain(f, "Stone", 5 * sev, c)
    gift = "%d stone dug from dry riverbeds" % (5 * sev)
  "Wildfire":
   if sev >= 3: c.pop = max(1, c.pop - 1)
   path = mark(sim, kind, center, c.at, sev, rng, lost)
   hurt(sim, path, 10 + 6 * sev)
   gift = "the soil will be richer"
   if c.owner < sim.players.size(): sim.spend(sim.players[c.owner], "Wood", mini(int(6 * sev), sim.at_hand(c, "Wood")), c)
  "Tornado":

   c.hp = max(10, c.hp - 15 * sev)
   c.prod = int(c.prod * 0.6)
   path = mark(sim, kind, center, c.at, sev, rng, lost)
   hurt(sim, path, 18 + 8 * sev)
   if f:
    sim.gain(f, "Wood", 3 * sev, c)
    gift = "%d wood gathered from fallen trees" % (3 * sev)
  "Blizzard":
   sim.blight(c, sev)
   c.prod = max(0, c.prod - 8 * sev)
   hurt(sim, area, 15 + 8 * sev)
   for i in area: if not w.tiles[i].water: enrich(w.tiles[i], 0.05)
   gift = "meltwater will feed the fields"
  "Meteorite":
   path = mark(sim, kind, center, c.at, sev, rng, lost)
   if not w.tiles[path[0]].water: w.tiles[path[0]].res = "Meteorite"
   var close = w.near(path[0], c.at) < 1.6
   c.hp = max(10, c.hp - (22 if close else 10) * sev)
   if close: c.pop = max(1, c.pop - sev)
   hurt(sim, [path[0]] + w.tiles[path[0]].adj, 30 + 15 * sev)
   if f:
    sim.gain(f, "Iron", 6 * sev, c)
    study(sim, f, 2.0 + 1.5 * sev)
    gift = "%d iron from the sky, and scholars have new questions" % (6 * sev)
  "Avalanche":
   path = mark(sim, kind, center, c.at, sev, rng, lost)
   c.prod = max(0, c.prod - 6 * sev)
   if sev >= 2 and c.at in path: c.pop = max(1, c.pop - 1)
   hurt(sim, path, 22 + 10 * sev)
   if f:
    sim.gain(f, "Stone", 5 * sev, c)
    gift = "%d stone from the fallen rock" % (5 * sev)
  "Sandstorm":
   path = mark(sim, kind, center, c.at, sev, rng, lost)
   c.prod = int(c.prod * (0.8 - 0.15 * sev))
   hurt(sim, area, 10 + 6 * sev)
   gift = "dust has fed the fields downwind"
  "Locusts":
   sim.blight(c, 1 + sev)
   for i in area:
    var t = w.tiles[i]
    if t.improvement in ["Farm", "Plantation"]: enrich(t, 0.08)
   sim.feed(c, 2 * sev)
   gift = "the swarm was eaten too, and its remains feed the soil"
  "Plague":
   var mild = 0.5 if f and "Seed vault" in f.projects else 1.0
   c.plague = sim.turn + maxi(2, int((2 + 2 * sev) * mild))
   c.pop = maxi(1, c.pop - maxi(1, int(c.pop * 0.07 * sev * mild)))
   if f:
    study(sim, f, 0.5 * sev)
    gift = "scholars learn from it"
 if kind == "Tornado": w.tiles[path[-1]].gale = grade
 var msg = "%s (%s) struck %s" % [kind, grade_name(kind, grade), c.name]
 if start_pop > c.pop: msg += "   ·   %d %s lost" % [start_pop - c.pop, "resident" if start_pop - c.pop == 1 else "residents"]
 if kind == "Drought": msg += "   ·   harvests fail for %d turns" % c.drought
 if lost.size(): msg += "   ·   " + ", ".join(lost.slice(0, 2))
 if gift: msg += "   ·   " + gift
 if c.owner < sim.players.size(): sim.log_event(c.owner, msg)
 recent.append({"kind": kind, "at": center, "city": c.name, "owner": c.owner, "sev": sev, "grade": grade, "path": path, "msg": msg})

func hurt(sim, area, dmg):
 for u in sim.units:
  if u.at in area: u.hp = u.hp - dmg

## Share of a player's settlements exposed to each hazard, for the hazards lens and advisors.
func summary(sim, id):
 var tally = {}
 for c in sim.towns(id):
  for k in exposure(sim.world, c.at): tally[k] = tally.get(k, 0) + 1
 return tally
