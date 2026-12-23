extends RefCounted
const Life = preload("res://src/livelihood.gd")
const Almanac = preload("res://src/almanac.gd")

## Natural disasters strike where the planet makes them likely: earthquakes along plate
## boundaries, eruptions at volcanoes, floods on rivers and deltas, hurricanes on warm coasts,
## tsunamis on coasts near faults, droughts and wildfires in dry lands, blizzards in the cold.
## Each round every settlement rolls against the worst hazards in its surroundings. Knowledge
## softens the blow, and some disasters leave something behind: ash and silt enrich the soil.
const KINDS = {
"Earthquake": {"icon": "quake", "guard": "Engineering", "note": "Fault lines"},
"Eruption": {"icon": "volcano", "guard": "Scientific Method", "note": "Volcanoes"},
"Flood": {"icon": "flood", "guard": "Engineering", "note": "Rivers, deltas and floodplains"},
"Hurricane": {"icon": "storm", "guard": "Telecommunications", "note": "Warm, wet coasts"},
"Tsunami": {"icon": "wave", "guard": "Telecommunications", "note": "Coasts near faults"},
"Drought": {"icon": "sun", "guard": "Agriculture", "note": "Dry grass and desert"},
"Wildfire": {"icon": "fire", "guard": "Architecture", "note": "Dry forests and steppe"},
"Blizzard": {"icon": "snow", "guard": "Shelter", "note": "Cold lands"},
"Tornado": {"icon": "storm", "guard": "Telecommunications", "note": "Open interior plains in spring and summer"}}
const DRY = ["Desert", "Steppe", "Savannah"]
const BURN = ["Forest", "Taiga", "Steppe", "Savannah", "Grassland"]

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
 scale *= 1.0 + sim.society.warming * 0.12
 if sim.statecraft.active(sim, "Planetary defense"): scale *= 0.7
 if scale <= 0.0: return recent
	# Remote vents erupt too. Nearby towns take damage only once per event.
 for i in w.tiles.size():
  if w.vent_state(i, sim.turn) != 1 or sim.turn - w.tiles[i].get("erupted", -100) < 5: continue
  if rng.randf() > 0.063 * scale: continue
  w.tiles[i].erupted = sim.turn

  for a in w.tiles[i].adj: w.tiles[a].ashfall = sim.turn
  var affected = sim.cities.filter(func(c): return c.at in w.tiles[i].adj)
  if affected:
   strike(sim, "Eruption", affected[0], i, 1 + int(rng.randf() < 0.4), rng)
  elif i in sim.p.seen: recent.append({"kind": "Eruption", "at": i, "city": "", "owner": -1, "sev": 1, "msg": "A volcano erupted"})
 for c in sim.cities.duplicate():
  var ex = exposure(w, c.at)
  var owner = sim.players[c.owner] if c.owner < sim.players.size() else null
  for kind in ex:
   if kind == "Eruption": continue
   var tile = w.tiles[c.at]
   var season = (Almanac.season(sim.turn, tile.p.y) + 1) % 4
   var factor = lerpf(1.0, season_factor(kind, season), smoothstep(0.06, 0.48, absf(tile.p.y)))
   var wet = Almanac.rain(sim.turn, tile)
   if kind in ["Wildfire", "Drought"]: factor *= 1.45 - wet
   if kind == "Flood": factor *= 0.67 + wet
   if kind == "Blizzard" and Almanac.heat(sim.turn, tile) > 0.34: continue
   var chance = ex[kind][0] * factor * scale
   var guard = KINDS[kind].guard
   if owner and guard in owner.tech: chance *= 0.55
   if rng.randf() < chance:
    var sev = 1 + int(rng.randf() < 0.45) + int(rng.randf() < 0.18)
    if owner and guard in owner.tech: sev = max(1, sev - 1)
    strike(sim, kind, c, ex[kind][1], sev, rng)
    break
 return recent

func strike(sim, kind, c, center, sev, rng):
 var w = sim.world
 var area = [center] + w.tiles[center].adj
 var lost = []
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
  "Eruption":
   if w.tiles[center].kind == "Volcano": w.tiles[center].erupted = sim.turn
   for a in w.tiles[center].adj: w.tiles[a].ashfall = sim.turn
   c.pop = max(1, c.pop - sev)
   for i in area:
    var t = w.tiles[i]
    if t.improvement: lost.append(t.improvement + " buried")
    t.improvement = ""
    t.soil = min(1.0, t.soil + 0.15)
   hurt(sim, area, 25 + 12 * sev)
  "Flood":
   c.food = 0
   if sev >= 3: c.pop = max(1, c.pop - 1)
   for i in area:
    var t = w.tiles[i]
    if t.river >= 0 or t.form in ["Floodplain", "Delta"]:
     t.flooded = sim.turn
     if t.improvement and rng.randf() < 0.35 * sev:
      lost.append(t.improvement + " washed away")
      t.improvement = ""
     t.soil = min(1.0, t.soil + 0.08)
  "Hurricane":
   c.hp = max(10, c.hp - 20 * sev)
   if sev >= 2: c.pop = max(1, c.pop - 1)
   c.prod = int(c.prod * 0.5)
   hurt(sim, area, 20 + 10 * sev)
  "Tsunami":
   c.pop = max(1, c.pop - sev)
   c.hp = max(10, c.hp - 25)
   for i in area:
    var t = w.tiles[i]
    if t.form == "Coast" and t.improvement:
     lost.append(t.improvement + " swept away")
     t.improvement = ""
   hurt(sim, area, 30)
  "Drought":
   c.food = 0
   c["drought"] = 2 + 2 * sev
  "Wildfire":
   if sev >= 3: c.pop = max(1, c.pop - 1)
   for i in area:
    var t = w.tiles[i]
    if t.bio in BURN:
     if t.improvement: lost.append(t.improvement + " burned")
     t.improvement = ""
     t["burnt"] = sim.turn
   if c.owner < sim.players.size(): sim.spend(sim.players[c.owner], "Wood", mini(int(6 * sev), sim.stores(c).get("Wood", 0)), c)
  "Tornado":

   c.hp = max(10, c.hp - 15 * sev)
   c.prod = int(c.prod * 0.6)
   for i in area:
    var t = w.tiles[i]
    if t.improvement and rng.randf() < 0.2 * sev:
     lost.append(t.improvement + " torn apart")
     t.improvement = ""
   w.tiles[center].twister = sim.turn
   hurt(sim, area, 18 + 8 * sev)
  "Blizzard":
   c.food = max(0, c.food - 6 * sev)
   c.prod = max(0, c.prod - 8 * sev)
   hurt(sim, area, 15 + 8 * sev)
 var words = ["", "", "severe ", "catastrophic "][sev]
 var msg = "%s%s struck %s" % [words.capitalize() if words else "", kind.to_lower() if words else kind, c.name]
 if start_pop > c.pop: msg += "   ·   %d %s lost" % [start_pop - c.pop, "resident" if start_pop - c.pop == 1 else "residents"]
 if kind == "Drought": msg += "   ·   harvests fail for %d turns" % c.drought
 if lost.size(): msg += "   ·   " + ", ".join(lost.slice(0, 2))
 if kind in ["Eruption", "Flood"]: msg += "   ·   the soil will be richer"
 if c.owner < sim.players.size(): sim.log_event(c.owner, msg)
 recent.append({"kind": kind, "at": center, "city": c.name, "owner": c.owner, "sev": sev, "msg": msg})

func hurt(sim, area, dmg):
 for u in sim.units:
  if u.at in area: u.hp = u.hp - dmg

## Share of a player's settlements exposed to each hazard, for the hazards lens and advisors.
func summary(sim, id):
 var tally = {}
 for c in sim.towns(id):
  for k in exposure(sim.world, c.at): tally[k] = tally.get(k, 0) + 1
 return tally
