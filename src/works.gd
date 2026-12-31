extends RefCounted
## What can be built where. Infrastructure belongs to rural tiles, buildings stand in the city or
## on a matching piece of infrastructure, and each wonder claims a whole tile of the right ground.
## Every rule here reads the land itself, so the map decides what a people can build.
const Planet = preload("res://src/planet.gd")

## Resource: [group, food, industry, gold, science, culture, best infrastructure, cash crop or treasure]
const RES = {
"Wheat": ["Plant", 0, 0, 0, 0, 0, "Farm", false], "Rice": ["Plant", 0, 0, 0, 0, 0, "Farm", false], "Corn": ["Plant", 0, 0, 0, 0, 0, "Farm", false],
"Barley": ["Plant", 0, 0, 1, 0, 0, "Farm", false], "Potatoes": ["Plant", 1, 0, 0, 0, 0, "Farm", false],
"Grapes": ["Plant", 1, 0, 1, 0, 1, "Plantation", true], "Cotton": ["Plant", 0, 1, 2, 0, 0, "Plantation", true], "Sugar": ["Plant", 1, 0, 2, 0, 0, "Plantation", true],
"Spices": ["Plant", 1, 0, 3, 0, 0, "Plantation", true], "Coffee": ["Plant", 0, 0, 1, 1, 0, "Plantation", true], "Dates": ["Plant", 2, 0, 1, 0, 0, "Plantation", true], "Bananas": ["Plant", 3, 0, 0, 0, 0, "Plantation", false],
"Cattle": ["Animal", 0, 1, 0, 0, 0, "Pasture", false], "Sheep": ["Animal", 1, 1, 0, 0, 0, "Pasture", false], "Horses": ["Material", 0, 2, 0, 0, 0, "Pasture", false],
"Furs": ["Animal", 0, 0, 1, 0, 0, "Camp", true], "Deer": ["Animal", 0, 0, 0, 0, 0, "Camp", false], "Boar": ["Animal", 0, 0, 0, 0, 0, "Camp", false], "Gazelle": ["Animal", 0, 0, 0, 0, 0, "Camp", false],
"Bison": ["Animal", 0, 1, 0, 0, 0, "Camp", false], "Reindeer": ["Animal", 1, 0, 0, 0, 0, "Camp", false],
"Fish": ["Animal", 0, 0, 0, 0, 0, "Fishing boats", false], "Whales": ["Animal", 1, 1, 2, 0, 0, "Fishing boats", true], "Pearls": ["Animal", 0, 0, 3, 0, 1, "Fishing boats", true],
"Wood": ["Material", 0, 1, 0, 0, 0, "Lumber mill", false], "Stone": ["Material", 0, 1, 0, 0, 0, "Quarry", false], "Marble": ["Material", 0, 1, 0, 0, 2, "Quarry", true],
"Salt": ["Material", 1, 0, 2, 0, 0, "Mine", true], "Copper": ["Material", 0, 1, 0, 0, 0, "Mine", false],
"Iron": ["Material", 0, 2, 0, 0, 0, "Mine", false], "Coal": ["Material", 0, 2, 0, 0, 0, "Mine", false],
"Gold": ["Material", 0, 0, 3, 0, 0, "Mine", true], "Silver": ["Material", 0, 0, 3, 0, 0, "Mine", true], "Emeralds": ["Material", 0, 0, 4, 0, 1, "Mine", true], "Jade": ["Material", 0, 0, 2, 0, 3, "Mine", true], "Sapphires": ["Material", 0, 0, 3, 1, 1, "Mine", true], "Rubies": ["Material", 0, 0, 4, 0, 1, "Mine", true], "Opals": ["Material", 0, 0, 3, 0, 2, "Mine", true],
"Oil": ["Material", 0, 2, 1, 0, 0, "Oil well", false], "Uranium": ["Material", 0, 1, 0, 2, 0, "Mine", false],
"Aluminium": ["Material", 0, 2, 0, 0, 0, "Mine", false], "Diamonds": ["Material", 0, 0, 6, 0, 2, "Mine", true], "Tea": ["Plant", 0, 0, 2, 0, 1, "Plantation", true], "Cocoa": ["Plant", 1, 0, 2, 0, 1, "Plantation", true],
"Crabs": ["Animal", 2, 0, 0, 0, 0, "Fishing boats", false], "Lobsters": ["Animal", 1, 0, 3, 0, 1, "Fishing boats", true], "Dyes": ["Animal", 0, 0, 3, 0, 2, "Fishing boats", true], "Sea turtles": ["Animal", 1, 0, 1, 0, 1, "Fishing boats", true],
"Camels": ["Animal", 0, 1, 2, 0, 0, "Pasture", true], "Llamas": ["Animal", 1, 2, 0, 0, 0, "Pasture", true],
"Ivory": ["Animal", 0, 0, 4, 0, 1, "Camp", true], "Silk": ["Animal", 0, 0, 4, 0, 1, "Plantation", true], "Incense": ["Plant", 0, 0, 2, 0, 2, "Plantation", true],
"Obsidian": ["Material", 0, 2, 1, 0, 1, "Mine", true], "Amber": ["Material", 0, 0, 3, 0, 1, "Mine", true], "Meteorite": ["Material", 0, 3, 0, 3, 0, "Mine", true]}
## Game that roams. It is hunted where it is met and never lies on a tile as a deposit.
const WILD = ["Boar", "Gazelle"]
const GEMS = ["Emeralds", "Jade", "Sapphires", "Rubies", "Opals", "Diamonds"]
const ORES = ["Copper", "Iron", "Coal", "Gold", "Silver", "Emeralds", "Jade", "Sapphires", "Rubies", "Opals", "Diamonds", "Uranium", "Aluminium", "Oil", "Obsidian", "Amber", "Meteorite"]
## What a shaft may strike, by weight. "" is bare rock. The ground then leans the odds one way or another.
const VEINS = {"Iron": 18.0, "Copper": 16.0, "Coal": 11.0, "Silver": 6.0, "Aluminium": 5.0, "Gold": 4.0, "Uranium": 2.5, "Jade": 2.0, "Emeralds": 1.6, "Rubies": 1.4, "Sapphires": 1.4, "Opals": 1.0, "Diamonds": 0.6, "Obsidian": 0.6, "Amber": 0.6, "": 16.0}
const LEANS = {
"volcano": {"Obsidian": 9.0, "Gold": 2.4, "Copper": 1.8, "Diamonds": 4.0, "Opals": 3.0, "Rubies": 2.0, "Silver": 1.5, "Coal": 0.2},
"mountain": {"Silver": 1.8, "Emeralds": 2.0, "Sapphires": 1.8, "Gold": 1.4, "Jade": 1.5},
"river": {"Gold": 1.5, "Jade": 2.5},
"tropic": {"Diamonds": 3.0, "Emeralds": 2.5, "Rubies": 2.6, "Sapphires": 2.6, "Aluminium": 2.4, "Coal": 0.6},
"Desert": {"Opals": 5.0, "Copper": 1.6, "Gold": 1.6, "Uranium": 1.8, "Coal": 0.4, "Jade": 0.5},
"Forest": {"Coal": 2.0, "Iron": 1.3, "Jade": 1.4, "Amber": 3.0}, "Taiga": {"Amber": 4.0, "Coal": 2.0, "Iron": 1.3, "Diamonds": 2.0}, "Grassland": {"Iron": 1.4, "Coal": 1.4},
"Tundra": {"Aluminium": 1.5, "Silver": 1.6, "Diamonds": 2.4, "Uranium": 1.5}, "Ice": {"Aluminium": 1.5, "Silver": 1.4, "Uranium": 1.6},
"Swamp": {"Coal": 2.6, "": 1.5}, "Marsh": {"Coal": 2.4, "": 1.5}, "Bog": {"Coal": 2.6, "": 1.4}}

## The chance of each find under a tile, adding to one, as a prospector would judge it.
static func odds(sim, id, k = "Mine"):
 var t = sim.world.tiles[id]
 if k == "Oil well":
  var rich = clampf(sim.world.plenty, 0.1, 3.0) * {"Desert": 0.23, "Tundra": 0.19, "Swamp": 0.17, "Marsh": 0.17, "Savannah": 0.13}.get(t.bio, 0.12)
  return {"Oil": rich, "": 1.0 - rich}
 var w = VEINS.duplicate()
 var on = [t.bio]
 if near(sim, id, "volcano"): on.append("volcano")
 if near(sim, id, "mountain"): on.append("mountain")
 if t.river >= 0: on.append("river")
 if t.get("heat", 0.5) > 0.68 and t.bio != "Desert": on.append("tropic")
 for lean in on: for m in LEANS.get(lean, {}): w[m] *= LEANS[lean][m]
 # The stones of its own region lie under a hill far more often than any others.
 if t.has("lode"):
  for m in w: if m in sim.Planet.DUG: w[m] *= 3.5 if m in t.lode else 0.12
 var total = 0.0
 for m in w: total += w[m] if m else 0.0
 # Flat country hides its ore deep: most shafts there find nothing.
 if t.kind != "Hills": w[""] = total * (0.9 if near(sim, id, "hill") or near(sim, id, "mountain") else 1.7)
 # Half of what the ground might hold is barren: ore is worth looking for, and worth trading for.
 w[""] = 2.0 * w[""] + total
 # The campaign's own setting makes the whole earth poorer or richer.
 w[""] = maxf(0.05 * total, (w[""] + total) / clampf(0.85 * sim.world.plenty, 0.1, 3.0) - total)
 total += w[""]
 for m in w: w[m] /= total
 return w

## What a shaft here will bring up: decided once, before anyone digs, and never changed by what grows above it.
static func vein(sim, id, k = "Mine"):
 var t = sim.world.tiles[id]
 var fits = t.res == "Oil" if k == "Oil well" else (t.res in ORES and t.res != "Oil")
 if fits: return t.res
 # One tile holds one deposit and no more.
 if t.get("struck", false) or t.res != "": return ""
 if k == "Oil well" and vein(sim, id) != "" and t.kind in ["Plains", "Hills"]: return ""
 var key = "well" if k == "Oil well" else "vein"
 if not t.has(key):
  var roll = float(absi(hash([sim.world.world_seed, id, k])) % 100000) / 100000.0
  var w = odds(sim, id, k)
  t[key] = ""
  for m in w:
   roll -= w[m]
   if roll <= 0.0:
    t[key] = m
    break
 return t[key]

## Every deposit of the world is laid down when it is made, and in older games when they are opened.
static func lay_veins(sim, fresh = false):
 for id in sim.world.tiles.size():
  var t = sim.world.tiles[id]
  if t.kind in ["Plains", "Hills"]: vein(sim, id)
  if t.kind in ["Plains", "Shallow ocean"]: vein(sim, id, "Oil well")
 drain(sim, fresh)

## Ground too wet to dig: a river runs through it, or it is marsh. A crater keeps its own ground dry.
static func sodden(t): return not t.water and not t.has("crater") and (t.river >= 0 or t.bio in Planet.WETLANDS)

## No shaft can be sunk in wet ground, so what the lots put there lies in the nearest dry ground instead, and nobody's
## country grows poorer for its rivers. Salt and marble are seen from the start and move only in a new world.
static func drain(sim, fresh):
 var w = sim.world
 for id in w.tiles.size():
  var t = w.tiles[id]
  if not sodden(t) or t.get("struck", false) or t.improvement or t.get("broken", "") in ["Mine", "Quarry", "Oil well"]: continue
  for key in ["res", "vein", "well"]:
   var what = t.get(key, "")
   if not what or key == "res" and what not in ORES and not (fresh and what in ["Salt", "Marble"]): continue
   var oil = what == "Oil"
   var best = -1
   var least = INF
   for j in w.patch(id, 3):
    var o = w.tiles[j]
    if o.water or sodden(o) or o.has("natural_id") or o.get("struck", false) or o.improvement or o.get("wonder", "") or o.res or o.get("vein", "") or o.get("well", "") or sim.city_at(j): continue
    if o.kind != "Plains" and (oil or o.kind != "Hills") or oil and suits(sim, j, INFRA["Oil well"]) != "": continue
    var far = w.near(id, j) - 0.8 * int(o.kind == "Hills")
    if far < least:
     least = far
     best = j
   if best < 0 and key == "res" and not fresh: continue
   t[key] = ""
   if best >= 0: w.tiles[best][key] = what

static func named(sim, m): return m != "" and (not sim.REVEAL.has(m) or sim.REVEAL[m] in sim.p.tech)

## The deposits still in the ground that this people can put a name to, for the map.
static func buried(sim, id):
 var t = sim.world.tiles[id]
 # Fields, roofs and streets over a deposit do not hide it from people who know that it is there.
 if t.get("struck", false) or t.improvement in ["Mine", "Oil well"] or t.has("natural_id") or sodden(t) or sim.city_at(id): return []
 var out = []
 if t.kind in ["Plains", "Hills"]:
  var ore = vein(sim, id)
  if named(sim, ore): out.append(ore)
 if sim.has(INFRA["Oil well"].tech) and suits(sim, id, INFRA["Oil well"]) == "" and vein(sim, id, "Oil well") == "Oil": out.append("Oil")
 return out

## What the sky and the water give at a place, from none to full, and the discovery that lets a people judge it by eye.
const FORCES = {
"Windmill": ["wind", "Ecology"], "Wind farm": ["wind", "Ecology"], "Solar farm": ["sun", "Ecology"],
"Hydro dam": ["flow", "Electricity"], "Geothermal plant": ["heat below", "Geology"]}
static func force(sim, id, what):
 var t = sim.world.tiles[id]
 var up = absf(t.p.y)
 match what:
  "wind":
   var open = {"Desert": 0.55, "Grassland": 0.6, "Savannah": 0.5, "Tundra": 0.68, "Ice": 0.75}.get(t.bio, 0.3)
   return clampf((0.72 if t.water else open) + 0.18 * int(t.kind == "Hills") + 0.25 * int(t.kind in ["Mountains", "Volcano"]) + 0.12 * int(not t.water and near(sim, id, "coast")) + 0.22 * (exp(-pow((up - 0.75) / 0.2, 2.0)) - 0.5) + float(absi(hash([sim.world.world_seed, id, "wind"])) % 13 - 6) / 100.0, 0.04, 0.98)
  "sun": return clampf({"Desert": 0.94, "Savannah": 0.82, "Grassland": 0.66}.get(t.bio, 0.52) * (1.0 - 0.62 * pow(up, 2.2)), 0.05, 0.98)
  "flow": return 0.0 if not near(sim, id, "river") else clampf(0.35 + 0.25 * int(t.kind == "Hills") + 0.35 * int(t.get("falls", false)) + 0.15 * int(near(sim, id, "mountain")), 0.0, 1.0)
 return 1.0 if t.kind == "Volcano" else (0.7 if near(sim, id, "volcano") else 0.0)

## What a tile tells about the building now being placed, as [words, whether it is good news], or [] when it has no say.
## Whoever can name a deposit is told which it is. Anything else stays unknown until somebody digs.
static func tells(sim, id, building):
 if building in ["Mine", "Oil well"]:
  var found = vein(sim, id, building)
  if named(sim, found): return [found, true]
  if sim.world.tiles[id].get("struck", false): return ["Bare rock", false]
  return ["Nothing known here", false]
 if not FORCES.has(building) or suits(sim, id, INFRA[building]) != "": return []
 var row = FORCES[building]
 var much = force(sim, id, row[0])
 if much <= 0.0: return []
 if not sim.has(row[1]): return [row[0].capitalize() + " not measured yet", false]
 return [("Strong " if much >= 0.7 else ("Fair " if much >= 0.45 else "Weak ")) + row[0], much >= 0.45]

static func hope(sim, id):
 var t = sim.world.tiles[id]
 return (3.0 if t.kind == "Hills" else -2.0) + 1.5 * int(near(sim, id, "mountain")) - 2.0 * int(t.get("struck", false) and t.res == "")

## The shaft is sunk and the ground gives its answer, once and for all.
static func strike(sim, id, k):
 var t = sim.world.tiles[id]
 var found = vein(sim, id, k)
 if not t.get("struck", false) and (t.res == "" or t.res in ORES): t.res = found
 t.struck = true
 var seen = sim.shown_res(t)
 var what = "The mine" if k == "Mine" else "The well"
 var gem = seen in RES and RES[seen][7]
 if seen: sim.log_event(sim.p.id, ("%s strikes %s   ·   a luxury for the city and its merchants" if gem else "%s strikes %s") % [what, seen.to_lower()], id)
 elif t.res in ORES: sim.log_event(sim.p.id, "%s brings up a rock nobody can put a name to yet" % what, id)
 else: sim.log_event(sim.p.id, "%s finds only bare rock   ·   it still gives work" % what, id)

## A settlement that stands on a deposit opens it from its own cellars, as soon as its people know the ore and the craft.
static func cellar(sim, c):
 var t = sim.world.tiles[c.at]
 if t.get("struck", false) or t.res != "" and t.res not in ORES: return
 for k in ["Mine", "Oil well"]:
  if not sim.has(INFRA[k].tech): continue
  var found = vein(sim, c.at, k)
  if found == "" or not named(sim, found): continue
  t.res = found
  t.struck = true
  sim.work_cache.clear()
  sim.log_event(sim.p.id, "%s stands on %s   ·   its people work it from the town itself" % [c.name, found.to_lower()], c.at)
  return

const GROUPS = ["Plant", "Animal", "Material", "Energy"]

const WOODED = ["Forest", "Taiga", "Jungle"]
const FROZEN = ["Ice", "Sea ice"]
const GREEN = ["Grassland", "Savannah", "Forest", "Jungle", "Marsh", "Swamp", "Bog", "Wetland", "Taiga"]
## Infrastructure: what it needs from the land, what it gives, and what it costs to raise.
## kinds and bios list acceptable ground, not_bios rules ground out, res asks for a deposit,
## near asks for something beside the tile, any accepts one of several conditions.
const INFRA = {
"Farm": {"tech": "Agriculture", "note": "+2 food. Clears the ground for crops. Grassland can be sown at once, and savannah and desert beside a river. Desert away from water waits for Genetic Engineering. All other ground waits for the craft that tames it", "kinds": ["Plains", "Hills"], "not_bios": ["Ice"]},
"Pasture": {"firm": true, "tech": "Animal Husbandry", "note": "+1 food and +2 industry from grazing herds", "kinds": ["Plains", "Hills"], "any": {"res": ["Cattle", "Sheep", "Horses", "Camels", "Llamas"], "bios": ["Grassland", "Savannah"]}, "food": 1, "prod": 2},
"Camp": {"firm": true, "tech": "Animal Husbandry", "note": "+1 food and +2 gold where game runs", "kinds": ["Plains", "Hills"], "any": {"res": ["Furs", "Deer", "Bison", "Reindeer", "Ivory"], "bios": ["Taiga", "Forest", "Tundra"]}, "food": 1, "gold": 2},
"Plantation": {"tech": "Calendar", "note": "+3 gold from orchards, vines and cash crops", "kinds": ["Plains", "Hills"], "res": ["Grapes", "Cotton", "Sugar", "Spices", "Coffee", "Dates", "Bananas", "Tea", "Cocoa", "Silk", "Incense"], "gold": 3, "food": 1},
"Mine": {"tech": "Metallurgy", "note": "+2 industry and the ore, metal or gems below. Only on a deposit that your people can name, which the map shows, and never on a river or in wetland", "kinds": ["Hills", "Plains"], "prod": 2, "dry": true},
"Quarry": {"tech": "Construction", "note": "+1 stone and +2 industry from cut rock. Never on a river or in wetland", "kinds": ["Hills", "Plains"], "prod": 2, "stock": "Stone", "dry": true},
"Lumber mill": {"firm": true, "tech": "Metallurgy", "note": "+1 wood and +2 industry. Keeps the forest standing", "kinds": ["Hills", "Plains"], "bios": WOODED, "prod": 2, "stock": "Wood"},
"Fishing boats": {"tech": "Fishing", "note": "+2 food and +1 gold from any shallow sea, or from a catch in a great river", "water": true, "river": true, "open": ["Shallow ocean"], "res": ["Fish", "Whales", "Pearls", "Crabs", "Lobsters", "Dyes", "Sea turtles"], "food": 2, "gold": 1},
"Fish trap": {"tech": "Seafaring", "note": "+1 food from the shallow sea. A ring of stakes that a camp sets, and the tide fills", "water": true, "kinds": ["Shallow ocean"], "food": 1, "camp": true},
"Windmill": {"firm": true, "tech": "Machines", "note": "+2 food and +2 industry on open, windy ground", "kinds": ["Hills", "Plains"], "any": {"near": ["coast"], "kinds": ["Hills"], "bios": ["Grassland"]}, "not_bios": WOODED + FROZEN, "food": 2, "prod": 2},
"Moai": {"firm": true, "tech": "Sculpture", "note": "+3 influence and +1 science. Stone faces that watch over a coast", "kinds": ["Plains", "Hills"], "bios": ["Grassland", "Savannah"], "near": ["coast"], "cult": 3, "lore": 1},
"Mulberry grove": {"firm": true, "tech": "Agriculture", "note": "+3 gold and +1 influence from silk", "kinds": ["Plains", "Hills"], "not_bios": ["Ice", "Tundra", "Desert"], "gold": 3, "cult": 1},
"Canal garden": {"tech": "Agriculture", "note": "+4 food from ditches that carry the river inland", "kinds": ["Plains"], "near": ["river"], "food": 4},
"Reef islet": {"tech": "Fishing", "note": "+3 food, +1 industry and +1 gold. Basalt islets raised on the shallows", "water": true, "near": ["coast"], "food": 3, "prod": 1, "gold": 1},
"Pearl bank": {"tech": "Fishing", "note": "+4 gold and +1 influence from divers' boats over the oyster beds", "water": true, "near": ["coast"], "gold": 4, "cult": 1},
"Gold dredge": {"tech": "Metallurgy", "note": "+3 industry and +2 gold from river gravel", "kinds": ["Plains", "Hills"], "near": ["river"], "prod": 3, "gold": 2},
"Platform mound": {"firm": true, "tech": "Construction", "note": "+2 influence, +1 food and +1 gold on open ground", "kinds": ["Plains"], "not_bios": WOODED + FROZEN, "food": 1, "gold": 1, "cult": 2},
"Standing stone": {"firm": true, "tech": "Stone Tools", "note": "+1 influence. One tall stone, raised by a camp and left standing for ever", "kinds": ["Plains", "Hills"], "cost": {"Stone": 1}, "cult": 1, "camp": true, "old": true},
"Stone alignment": {"firm": true, "tech": "Language", "note": "+2 influence. Rows of stones that a camp sets toward the rising sun", "kinds": ["Plains", "Hills"], "cost": {"Stone": 2}, "cult": 2, "camp": true, "old": true},
"Stone circle": {"firm": true, "tech": "Ritual", "note": "+2 influence and +1 science. A ring of stones where bands meet each year", "kinds": ["Plains", "Hills"], "cost": {"Stone": 2}, "cult": 2, "lore": 1, "camp": true, "old": true},
"Earth mound": {"firm": true, "tech": "Shelter", "note": "+1 influence. Basket upon basket of earth, heaped over a place that matters", "kinds": ["Plains", "Hills"], "cult": 1, "old": true},
"Earth tomb": {"firm": true, "tech": "Ritual", "note": "+2 influence. A stone chamber under a grass mound, where the ancestors lie", "kinds": ["Plains", "Hills"], "cost": {"Stone": 1}, "cult": 2, "old": true},
"Fort": {"firm": true, "tech": "Masonry", "note": "+50% defense for a garrison, and +1 sight", "kinds": ["Hills", "Plains"], "cost": {"Stone": 1}},
"Sea wall": {"tech": "Mechanization", "note": "Concrete poured along the shore. Holds back the rising sea from this tile and every tile beside it, a city included, and a tsunami strikes a grade weaker there. It does nothing against a river in flood", "kinds": ["Plains", "Hills"], "near": ["coast"], "cost": {"Stone": 3, "Steel": 1}},
"Sky dome": {"firm": true, "tech": "Climate Control", "note": "Holds the air within 3 tiles warm, wet and still. No pollution gathers in the city, storms and the rising sea stay out, and you can shape every tile inside. Draws 12 MW. One for each city", "kinds": ["Plains", "Hills"], "cost": {"Aluminium": 4}, "load": 12},
"Oil well": {"tech": "Petroleum", "note": "+1 industry, and +1 oil with +4 industry if the drill strikes it. Never on a river or in wetland", "kinds": ["Plains"], "bios": ["Desert", "Tundra", "Savannah", "Ice"], "prod": 1, "dry": true},
"Oil plant": {"dry": true, "tech": "Petroleum", "note": "+50 MW. Burns 1 oil each turn. Needs 1 resident to run", "kinds": ["Plains", "Hills"], "cost": {"Stone": 2}, "energy": 50, "burns": "Oil", "dirt": 2},
"Coal plant": {"dry": true, "tech": "Electricity", "note": "+40 MW. Burns 1 coal each turn and dirties the air. Needs 1 resident to run", "kinds": ["Plains", "Hills"], "cost": {"Stone": 2}, "energy": 40, "burns": "Coal", "dirt": 3},
"Hydro dam": {"tech": "Electricity", "note": "+50 MW from a river held between hills", "kinds": ["Hills", "Plains"], "near": ["river"], "any": {"kinds": ["Hills"], "near": ["mountain", "hill"]}, "cost": {"Stone": 3}, "energy": 50},
"Geothermal plant": {"dry": true, "tech": "Geology", "note": "+45 MW from volcanic heat", "kinds": ["Plains", "Hills"], "near": ["volcano"], "cost": {"Steel": 1}, "energy": 45},
"Wind farm": {"firm": true, "tech": "Renewble Energy", "note": "+25 MW. Hills, coasts and open grassland catch the wind", "kinds": ["Plains", "Hills"], "any": {"kinds": ["Hills"], "near": ["coast"], "bios": ["Grassland", "Tundra"]}, "not_bios": WOODED, "cost": {"Steel": 1}, "energy": 25},
"Solar farm": {"firm": true, "tech": "Renewble Energy", "note": "+30 MW under dry, clear skies", "kinds": ["Plains"], "bios": ["Desert", "Savannah", "Grassland"], "cost": {"Aluminium": 1}, "energy": 30},
"Nuclear plant": {"dry": true, "tech": "Nuclear Physics", "note": "+140 MW. Needs cooling water and 1 uranium every eight turns", "kinds": ["Plains"], "near": ["fresh", "coast"], "cost": {"Steel": 2}, "energy": 140, "burns": "Uranium", "every": 8},
"Airport": {"dry": true, "tech": "Aviation", "note": "+10 gold from visitors. Aircraft are built only in a city with an airport on its land. One for each city", "kinds": ["Plains"], "cost": {"Steel": 3, "Stone": 3}, "gold": 10, "load": 14},
"Launch pad": {"dry": true, "tech": "Rocketry", "note": "Opens space projects and lets craft reach orbit", "kinds": ["Plains"], "not_bios": ["Ice", "Jungle", "Swamp", "Marsh", "Wetland"], "cost": {"Steel": 4, "Stone": 4}},
"Missile silo": {"dry": true, "tech": "Rocketry", "note": "Launches nuclear missiles kept in this city up to 15 tiles", "kinds": ["Plains", "Hills"], "cost": {"Steel": 3, "Stone": 3}},
"Power lines": {"tech": "Electricity", "note": "Run to the city you choose, at a price for every tile. Cities joined by lines share what their power stations have to spare", "kinds": ["Plains", "Hills"], "link": true},
"Water main": {"tech": "Engineering", "note": "Runs to the city you choose, at a price for every tile. Fresh water flows from any city that has it to every city on the main", "kinds": ["Plains", "Hills"], "link": true},
"Levee": {"tech": "Construction", "note": "Banks of earth along both sides of a river. Choose a river tile, and every tile of that river in the city's land gets them, at a price for each. They take 50% off the harm of level 1 floods and 25% off level 2, and halve the good that river mud does, on the river's tiles and on the ground beside a navigable river", "kinds": ["Plains", "Hills"], "link": true},
"Floodwall": {"tech": "Steel", "note": "Concrete walls along both sides of a river. Choose a river tile, and every tile of that river in the city's land gets them, at a price for each, or at half price where a levee stands. They take 100% off the harm of level 1 floods, 50% off level 2 and 25% off level 3, and halve the good that river mud does", "kinds": ["Plains", "Hills"], "link": true},
"Path": {"tech": "Shelter", "note": "A beaten track to the city you choose, at a price for every tile. Jungle, marsh and hills slow nobody on it", "kinds": ["Plains", "Hills"], "link": true},
"Stone road": {"tech": "Wheel", "note": "Raises paths, or runs over new ground, to the city you choose. One move a tile over any ground and river, and cheaper freight", "kinds": ["Plains", "Hills"], "link": true},
"Road": {"tech": "Engineering", "note": "Paved from end to end. Raises paths and stone roads, or runs over new ground, to the city you choose. Freight goes twice as far as over open land", "kinds": ["Plains", "Hills"], "link": true},
"Highway": {"tech": "Internal Combustion", "note": "Asphalt. Raises older roads, or runs over new ground, to the city you choose. The first tile of each turn on it is free", "kinds": ["Plains", "Hills"], "link": true},
"Railroad": {"tech": "Steam Engine", "note": "Runs to the city you choose, at a price for every tile, and costs less over an existing road. +1 industry on its tiles, and the fastest way over land", "kinds": ["Plains", "Hills"], "link": true, "cost": {"Steel": 1}}}

## Buildings that depend on the land around the settlement.
const GROUND = {
"Harbor": {"near": ["coast", "quay"]}, "Watermill": {"near": ["river"]}, "Garden": {"any": {"near": ["fresh"], "bios": GREEN}}, "Aqueduct": {"near": ["mountain", "hill", "fresh"]},
"Observatory": {"any": {"near": ["mountain", "hill"], "bios": ["Desert", "Tundra"]}}, "Stable": {"any": {"near": ["pasture"], "bios": ["Grassland", "Savannah"]}},
"Park": {"any": {"near": ["fresh"], "bios": GREEN}}, "Spaceport": {"not_bios": ["Ice"]}, "Sawmill": {"near": ["wood"]}}
## A building raised on matching infrastructure works better: [infrastructure, yield, amount].
const PAIRS = {
"Watermill": [["Farm", "food", 3]], "Garden": [["Farm", "culture", 2], ["Plantation", "culture", 3]], "Granary": [["Farm", "food", 3]], "Workshop": [["Mine", "industry", 3], ["Quarry", "industry", 3], ["Lumber mill", "industry", 3]],
"Sawmill": [["Lumber mill", "industry", 4]], "Stable": [["Pasture", "industry", 3]], "Market": [["Plantation", "gold", 4], ["Pasture", "gold", 2]], "Sacred site": [["Farm", "culture", 2], ["Quarry", "culture", 2]],
"Observatory": [["Fort", "science", 3], ["Mine", "science", 2]], "Barracks": [["Fort", "industry", 2]], "Foundry": [["Mine", "industry", 4]], "Factory": [["Coal plant", "industry", 5], ["Mine", "industry", 3]],
"Refinery": [["Oil well", "industry", 5]], "University": [["Farm", "science", 2], ["Camp", "science", 2]], "Manor": [["Farm", "gold", 3], ["Pasture", "gold", 3], ["Plantation", "gold", 3]],
"Laboratory": [["Solar farm", "science", 4], ["Nuclear plant", "science", 5]], "Research lab": [["Solar farm", "science", 4], ["Nuclear plant", "science", 5]], "Library": [["Farm", "science", 1]], "Park": [["Lumber mill", "culture", 3], ["Camp", "culture", 3]]}
## The land each wonder asks for. A wonder replaces whatever stood on its tile.
## Buildings that can only stand on finished infrastructure. The others also fit in the city center.
const TIED = ["Sawmill", "Stable"]
const SITES = {
"Göbekli Tepe": {"kinds": ["Hills"], "bios": ["Savannah", "Desert"], "text": "a dry hilltop in savannah or desert"},
"Oracle of Delphi": {"kinds": ["Hills"], "bios": ["Forest", "Grassland"], "near": ["mountain", "hill"], "warm": 0.38, "cool": 0.75, "text": "a green hillside among heights, in a mild country"},
"Temple of Solomon": {"kinds": ["Hills"], "bios": ["Savannah", "Desert"], "warm": 0.42, "text": "a dry, warm hill in savannah or desert"},
"Church of the Holy Sepulchre": {"kinds": ["Hills"], "bios": ["Savannah", "Desert", "Grassland"], "warm": 0.42, "city": 1.6, "with": ["Temple"], "faith": true, "text": "a rocky hill in warm country"},
"Great Mosque of Djenné": {"kinds": ["Plains"], "bios": ["Savannah"], "near": ["bank"], "warm": 0.55, "faith": true, "text": "hot savannah plains beside a river"},
"Great Mosque of Samarra": {"kinds": ["Plains"], "bios": ["Desert"], "near": ["bank"], "warm": 0.5, "faith": true, "text": "desert plains beside a river"},
"Mahabodhi Temple": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "near": ["bank", "fresh"], "warm": 0.55, "faith": true, "text": "warm, open plains near fresh water"},
"Varanasi ghats": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "near": ["river"], "warm": 0.5, "text": "a warm, open riverbank on the plains"},
"Ise Grand Shrine": {"kinds": ["Plains"], "bios": ["Forest"], "text": "flat ground deep in temperate forest"},
"Harmandir Sahib": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "near": ["fresh", "bank"], "warm": 0.45, "faith": true, "text": "warm, open plains with water for its pool"},
"Fire Temple of Yazd": {"kinds": ["Plains"], "bios": ["Desert"], "text": "desert plains"},
"Temple of Heaven": {"kinds": ["Plains"], "bios": ["Grassland"], "cool": 0.66, "city": 1.6, "text": "temperate grassland plains"},
"Borobudur": {"kinds": ["Hills"], "bios": ["Jungle"], "warm": 0.6, "text": "a hill in the jungle"},
"Shwedagon Pagoda": {"kinds": ["Hills"], "bios": ["Jungle", "Savannah"], "warm": 0.58, "faith": true, "text": "a hill in jungle or hot savannah"},
"Karnak": {"kinds": ["Plains"], "bios": ["Desert", "Savannah"], "near": ["bank"], "warm": 0.5, "text": "dry plains on a riverbank"},
"Newgrange": {"kinds": ["Hills", "Plains"], "bios": ["Grassland"], "near": ["bank", "fresh"], "cool": 0.62, "text": "cool grassland above a river or lake"},
"Lalibela": {"kinds": ["Hills"], "bios": ["Savannah", "Grassland"], "warm": 0.45, "text": "warm highland hills, green or savannah"},
"Teotihuacan": {"kinds": ["Plains"], "bios": ["Savannah"], "near": ["hill", "mountain"], "warm": 0.45, "text": "a savannah valley floor below hills or mountains"},
"Uppsala temple": {"kinds": ["Plains"], "bios": ["Taiga", "Forest"], "cool": 0.52, "text": "flat ground in cold northern forest"},
"Mount Athos": {"kinds": ["Hills", "Mountains"], "bios": ["Forest", "Grassland"], "near": ["coast"], "steep": true, "warm": 0.35, "cool": 0.75, "faith": true, "text": "a steep, green headland above the sea"},
"Ellora Caves": {"kinds": ["Hills"], "bios": ["Savannah", "Desert"], "warm": 0.5, "text": "warm hills of solid rock in savannah or desert"},
"Taputapuātea": {"kinds": ["Plains"], "bios": ["Jungle", "Savannah"], "near": ["coast"], "warm": 0.58, "text": "a flat tropical shore"},
"Stonehenge": {"kinds": ["Plains"], "bios": ["Grassland"], "cool": 0.62, "text": "open grassland plains in a mild country"},
"Pyramids": {"kinds": ["Plains"], "bios": ["Desert"], "near": ["bank"], "text": "desert plains beside a river"},
"Hanging Gardens": {"kinds": ["Plains"], "bios": ["Desert", "Savannah"], "near": ["bank"], "warm": 0.5, "text": "hot, dry plains beside a river"},
"Great Library": {"kinds": ["Plains"], "bios": ["Savannah", "Desert", "Grassland"], "near": ["coast"], "warm": 0.45, "city": 1.6, "with": ["Library"], "text": "warm, flat land on the coast"},
"Colossus": {"not_bios": ["Ice", "Tundra", "Taiga"], "water": true, "isle": true, "warm": 0.45, "city": 2.6, "with": ["Harbor"], "text": "warm shallow water off the shore near the city"},
"Great Lighthouse": {"not_bios": ["Ice", "Tundra", "Taiga"], "water": true, "isle": true, "warm": 0.35, "with": ["Harbor"], "text": "shallow water just off a mild shore"},
"Petra": {"kinds": ["Hills", "Mountains"], "bios": ["Desert"], "steep": true, "text": "desert hills or mountains"},
"Parthenon": {"kinds": ["Hills"], "bios": ["Grassland", "Savannah"], "warm": 0.4, "text": "a warm, open hill"},
"Colosseum": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "warm": 0.4, "city": 1.6, "with": ["Barracks"], "text": "warm, open plains"},
"Great Wall": {"kinds": ["Hills", "Plains"], "bios": ["Grassland", "Forest", "Desert"], "city": 1.6, "with": ["City walls"], "text": "land beside the city, for a wall that rings the six tiles about it and stops at the water"},
"Machu Picchu": {"kinds": ["Mountains"], "bios": ["Jungle", "Forest", "Grassland"], "steep": true, "warm": 0.4, "text": "green mountains, never dry or frozen"},
"Chichen Itza": {"kinds": ["Plains"], "bios": ["Jungle"], "warm": 0.6, "text": "flat jungle"},
"Potala Palace": {"kinds": ["Mountains"], "bios": ["Tundra", "Taiga", "Grassland"], "steep": true, "cool": 0.6, "with": ["Temple"], "text": "cold, high mountains"},
"Neuschwanstein": {"kinds": ["Hills"], "bios": ["Forest", "Taiga"], "near": ["mountain"], "cool": 0.62, "text": "wooded hills under mountains in a cool country"},
"Hagia Sophia": {"kinds": ["Plains"], "bios": ["Grassland", "Forest", "Savannah"], "near": ["coast"], "warm": 0.35, "cool": 0.78, "city": 1.6, "with": ["Temple"], "faith": true, "text": "mild, open land on the coast"},
"Angkor Wat": {"kinds": ["Plains"], "bios": ["Jungle"], "near": ["fresh"], "warm": 0.6, "with": ["Temple"], "text": "flat jungle with fresh water for its moat"},
"Forbidden City": {"kinds": ["Plains"], "bios": ["Grassland", "Forest"], "cool": 0.66, "city": 1.6, "capital": true, "text": "broad green plains in a temperate country"},
"Taj Mahal": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "near": ["bank"], "warm": 0.5, "text": "warm, open plains beside a river"},
"Eiffel Tower": {"kinds": ["Plains"], "bios": ["Grassland", "Forest"], "near": ["bank"], "cool": 0.66, "city": 1.6, "with": ["Factory"], "text": "temperate green plains beside a river"},
"Statue of Liberty": {"not_bios": ["Ice"], "water": true, "isle": true, "cool": 0.78, "city": 2.6, "with": ["Harbor"], "text": "temperate shallow water off the shore near the city"},
"Hoover Dam": {"kinds": ["Hills", "Plains"], "bios": ["Desert", "Savannah"], "near": ["river"], "any": {"kinds": ["Hills"], "near": ["mountain", "hill"]}, "text": "a river among dry hills"},
"Apollo Program": {"kinds": ["Plains"], "bios": ["Marsh", "Swamp", "Savannah"], "near": ["coast"], "warm": 0.5, "with": ["Spaceport"], "text": "warm, flat coast in marsh, swamp or savannah"},
"Temple of Artemis": {"kinds": ["Plains"], "bios": ["Marsh", "Grassland"], "near": ["coast", "fresh"], "warm": 0.4, "text": "low marsh or meadow near the sea or fresh water"},
"Statue of Zeus": {"kinds": ["Plains"], "bios": ["Forest", "Grassland"], "near": ["hill"], "warm": 0.38, "cool": 0.76, "text": "a green valley floor beside hills"},
"Mausoleum at Halicarnassus": {"water": true, "isle": true, "warm": 0.42, "city": 2.6, "with": ["Harbor"], "text": "warm shallow water off the shore near the city"},
"Abu Simbel": {"kinds": ["Hills", "Plains"], "bios": ["Desert"], "near": ["bank"], "warm": 0.5, "text": "a desert riverbank, facing the water"},
"Terracotta Army": {"kinds": ["Plains"], "bios": ["Grassland", "Forest"], "near": ["hill", "mountain"], "cool": 0.72, "with": ["Barracks"], "text": "green plains below hills or mountains"},
"Pantheon": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "warm": 0.4, "city": 1.6, "with": ["Temple"], "text": "warm, open plains"},
"Tikal": {"kinds": ["Hills"], "bios": ["Jungle"], "warm": 0.6, "text": "jungle hills"},
"Prambanan": {"kinds": ["Plains"], "bios": ["Jungle", "Savannah"], "near": ["volcano", "hill"], "warm": 0.58, "with": ["Temple"], "text": "hot plains beneath hills or volcanoes, in jungle or savannah"},
"Angkor Thom": {"kinds": ["Plains"], "bios": ["Jungle"], "warm": 0.6, "with": ["City walls"], "text": "flat jungle"},
"Bagan": {"kinds": ["Plains"], "bios": ["Savannah"], "near": ["bank"], "warm": 0.5, "faith": true, "text": "a hot savannah plain beside a river"},
"Mont-Saint-Michel": {"water": true, "isle": true, "cool": 0.75, "faith": true, "not_bios": ["Ice", "Desert", "Jungle"], "text": "shallow tidal water off a cool, green coast"},
"Alhambra": {"kinds": ["Hills"], "bios": ["Grassland", "Savannah", "Forest"], "near": ["mountain", "hill"], "warm": 0.4, "cool": 0.78, "city": 2.6, "text": "a hill among heights in a warm country"},
"Notre-Dame": {"kinds": ["Plains"], "bios": ["Grassland", "Forest"], "near": ["bank"], "cool": 0.68, "city": 1.6, "with": ["Temple"], "faith": true, "text": "temperate plains beside a river"},
"Leaning Tower of Pisa": {"kinds": ["Plains"], "bios": ["Grassland", "Forest"], "near": ["coast", "bank"], "warm": 0.35, "cool": 0.76, "city": 2.6, "with": ["Market"], "text": "soft green plains near a river or the sea"},
"Sigiriya": {"kinds": ["Hills"], "bios": ["Jungle", "Savannah"], "near": ["wood"], "warm": 0.55, "text": "a hill in hot, wooded country"},
"Himeji Castle": {"kinds": ["Hills"], "bios": ["Grassland", "Forest"], "cool": 0.68, "with": ["Barracks"], "text": "a green hill in a temperate country"},
"Saint Basil's Cathedral": {"kinds": ["Plains"], "bios": ["Taiga", "Tundra", "Grassland"], "cool": 0.5, "city": 1.6, "with": ["City walls"], "faith": true, "text": "cold northern plains"},
"Meenakshi Temple": {"kinds": ["Plains"], "bios": ["Savannah"], "warm": 0.58, "city": 2.6, "with": ["Temple"], "faith": true, "text": "hot savannah plains"},
"Sagrada Família": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "near": ["coast"], "warm": 0.4, "city": 1.6, "with": ["Temple"], "faith": true, "text": "flat land on a mild, open coast"},
"Christ the Redeemer": {"kinds": ["Mountains", "Hills"], "bios": ["Jungle", "Forest"], "near": ["coast"], "steep": true, "warm": 0.5, "faith": true, "text": "a wooded height over the sea"},
"Las Vegas Strip": {"kinds": ["Plains"], "bios": ["Desert"], "with": ["Broadcast tower"], "text": "desert plains"},
"Sydney Opera House": {"water": true, "isle": true, "warm": 0.4, "city": 2.6, "with": ["Theater"], "not_bios": ["Ice", "Tundra"], "text": "mild shallow water beside the shore near the city"},
"Burj Khalifa": {"kinds": ["Plains"], "bios": ["Desert"], "near": ["coast", "fresh"], "warm": 0.5, "with": ["Stock exchange"], "text": "desert plains near water"}}

## Wonders of the street: these rise in the middle of the city itself, with a square before them and the
## town all round. The rest take a tile of country of their own.
const HEART = ["Las Vegas Strip", "Burj Khalifa", "Parthenon", "Notre-Dame", "Pantheon", "Sagrada Família", "Saint Basil's Cathedral", "Hagia Sophia", "Church of the Holy Sepulchre", "Colosseum", "Great Library", "Meenakshi Temple", "Great Mosque of Djenné", "Fire Temple of Yazd"]

## The full condition in words: ground first, then what the city must already have.
static func demand(k):
 var rule = SITES[k]
 return rule.text + (". It rises in the city centre" if k in HEART else "") + (", and a " + " and ".join(rule.with.map(func(b): return b.to_lower())) if rule.has("with") else "") + (". Your people must have founded a religion" if rule.get("faith", false) else "")

static func prepared(sim, c, k):
 var rule = SITES[k]
 if rule.get("capital", false) and not sim.is_capital(c): return false
 if rule.get("faith", false) and not sim.players[c.owner].get("faith", ""): return false
 return rule.get("with", []).all(func(b): return b in c.built)

static func near(sim, id, what):
 var w = sim.world
 var t = w.tiles[id]
 match what:
  "coast": return t.adj.any(func(j): return w.tiles[j].water and w.tiles[j].kind != "Lake" and w.tiles[j].bio != "Sea ice")
  "quay": return t.get("navigable", false) or t.adj.any(func(j): return w.tiles[j].get("navigable", false))
  "river": return t.river >= 0 or t.adj.any(func(j): return w.tiles[j].river == id)
  "bank": return near(sim, id, "river") or t.adj.any(func(j): return w.tiles[j].river >= 0)
  "fresh": return t.river >= 0 or t.get("oasis", false) or t.adj.any(func(j): return w.tiles[j].river == id or w.tiles[j].kind == "Lake") or w.riverside(t)
  "mountain": return t.adj.any(func(j): return w.tiles[j].kind == "Mountains")
  "hill": return t.kind == "Hills" or t.adj.any(func(j): return w.tiles[j].kind == "Hills")
  "volcano": return t.get("volcanic", false) or t.adj.any(func(j): return w.tiles[j].kind == "Volcano")
  "wood": return t.bio in WOODED or t.adj.any(func(j): return w.tiles[j].bio in WOODED)
  "pasture": return t.adj.any(func(j): return w.tiles[j].improvement == "Pasture" or w.tiles[j].res in ["Cattle", "Horses", "Sheep"])
 return false

const WORDS = {"coast": "a coast", "quay": "a navigable river", "river": "a river", "bank": "a river", "fresh": "fresh water", "mountain": "a mountain", "hill": "hills", "volcano": "volcanic ground", "wood": "woodland", "pasture": "herds"}
static func words(list): return " or ".join(list.map(func(k): return WORDS.get(k, str(k).to_lower())))

## The craft that opens each kind of ground to the plough. Grassland needs none, nor do savannah and desert beside a river.
const FIELDS = {"Savannah": "Calendar", "Forest": "Bronze", "Jungle": "Iron", "Taiga": "Iron", "Marsh": "Engineering", "Swamp": "Engineering", "Bog": "Engineering", "Wetland": "Engineering", "Desert": "Genetic Engineering", "Tundra": "Botany"}
const TERRACES = "Masonry"
const DAMP = "Machines"
## On water or beside it: a river, an oasis, a lake or the sea.
static func by_water(w, t): return wet(t) or t.adj.any(func(j): return wet(w.tiles[j]))
static func wet(t): return t.water or t.river >= 0 or t.get("oasis", false) or t.get("navigable", false)
## Every craft this people still lacks before it can farm a tile. `climbs` says whether it farms any hill already.
static func farm_lacks(sim, id, f = null, climbs = false):
 var t = sim.world.tiles[id]
 var out = []
 if t.kind == "Hills" and not climbs and not sim.has(TERRACES, f): out.append(TERRACES)
 var watered = t.bio in ["Savannah", "Desert"] and t.kind != "Hills" and (t.river >= 0 or sim.world.riverside(t))
 var need = "" if watered else FIELDS.get(t.bio, "")
 # Desert away from all water waits for crops that hardly drink.
 if t.bio == "Desert" and need and by_water(sim.world, t): need = DAMP
 if need and not sim.has(need, f) and need not in out: out.append(need)
 return out
static func fields_text(): return "Grassland plains can be farmed from the start, and savannah and desert plains beside a river. " + ". ".join(["Dry savannah: Calendar", "Hills: Masonry", "Forest: Bronze", "Jungle and taiga: Iron", "Wetland: Engineering", "Desert beside other water: Machines", "Tundra: Botany", "Desert away from water: Genetic Engineering"])

## Empty when the land suits a rule, otherwise a short reason.
static func suits(sim, id, rule):
 var t = sim.world.tiles[id]
 # Swamp, marsh and bog carry nothing heavier than what is made for them, and nothing at all stands in the pool of an oasis.
 if t.bio in Planet.WETLANDS and not t.water and (rule.get("firm", false) or rule.has("text") and t.bio not in rule.get("bios", []) and sim.city_at(id) == null): return "The ground is too wet to carry it"
 if rule.has("text") and t.get("oasis", false) and sim.city_at(id) == null: return "The pool of the oasis lies here"
 # Boats work a navigable river as they do the sea.
 var boats = rule.get("river", false) and t.get("navigable", false)
 if t.water != rule.get("water", false) and not boats: return "Needs open water" if rule.get("water", false) else "Needs land"
 if not t.water and (t.kind == "Volcano" or t.kind == "Mountains" and not rule.get("steep", false)): return "Too steep"
 if t.get("navigable", false) and not boats and "river" not in rule.get("near", []) and not rule.get("link", false): return "The river covers this ground"
 # Great works stand beside a river, never on it. Only ghats and dams go down to the water.
 if rule.has("text") and near(sim, id, "river") and "river" not in rule.get("near", []): return "The river runs through this tile"
 if t.bio == "Sea ice": return "Frozen over"
 if rule.has("isle") and (t.kind != "Shallow ocean" or not t.adj.any(func(j): return not sim.world.tiles[j].water)): return "Needs shallow water beside the shore"
 if rule.has("kinds") and t.kind not in rule.kinds: return "Needs " + words(rule.kinds)
 if rule.has("bios") and t.bio not in rule.bios: return "Needs " + words(rule.bios)
 if t.bio in rule.get("not_bios", []): return "Not on %s" % t.bio.to_lower()
 if rule.has("res") and t.kind not in rule.get("open", []) and sim.shown_res(t) not in rule.res: return "Needs " + words(rule.res)
 if rule.has("near") and not rule.near.any(func(k): return near(sim, id, k)): return "Needs %s nearby" % words(rule.near)
 if t.heat < rule.get("warm", -9.0): return "Too cold"
 if t.heat > rule.get("cool", 9.0): return "Too warm"
 if rule.has("any"):
  var a = rule.any
  var ok = t.kind in a.get("kinds", []) or t.bio in a.get("bios", []) or sim.shown_res(t) in a.get("res", ["-"]) or a.get("near", []).any(func(k): return near(sim, id, k))
  if not ok: return "Needs " + words(a.get("res", []) + a.get("kinds", []) + a.get("bios", []) + a.get("near", []))
 return ""

## Whether a builder can raise this here. Links share a tile with other work.
static func improve_check(sim, id, k):
 var rule = INFRA[k]
 var t = sim.world.tiles[id]
 if sim.city_at(id) or t.has("urban"): return "The city covers this tile"
 if t.get("wonder", ""): return "%s stands here" % t.wonder
 if sim.world.hallowed(id): return "Nothing can be built on a natural wonder"
 if rule.get("link", false):
  if t.get("navigable", false) and not sim.has("Engineering"): return "Bridging this river needs Engineering"
  if t.get("road", "") == k or (k in sim.Highways.GRADES and sim.Highways.ranked(t, k) >= sim.Highways.grade(k)) or t.get({"Power lines": "cable", "Water main": "pipe"}.get(k, "-"), false): return "Already built"
 elif t.improvement == k: return "Already built"
 # What was struck down can always be mended where it stood.
 if t.get("broken", "") == k and not t.water: return ""
 if rule.get("dry", false) and sodden(t): return "The river runs through this tile" if t.river >= 0 else "Wetland is too soft to %s" % ("dig" if k in ["Mine", "Quarry", "Oil well"] else "build on")
 var why = suits(sim, id, rule)
 if why: return why
 if k == "Farm":
  var lacks = farm_lacks(sim, id)
  if lacks: return "Farming %s needs %s" % ["these hills" if lacks[0] == TERRACES else "desert away from water" if FIELDS.Desert in lacks else t.bio.to_lower(), " and ".join(lacks)]
 # A shaft is sunk only where there is something to bring up.
 if k == "Mine" and not named(sim, vein(sim, id)): return "No ore that your people know lies here"
 return ""

static func road(t): return t.get("road", "")

## How many residents one tile can keep busy: one on open ground, two where something is built, three once there are machines.
static func seats(t, f):
 var rule = INFRA.get(t.improvement, {})
 if rule.is_empty() or t.get("fallout", 0): return 1
 if t.improvement != "Farm" and not (rule.has("food") or rule.has("prod") or rule.has("gold") or rule.has("sci") or rule.has("science") or rule.has("culture") or rule.has("stock")): return 1
 return 2 + int(f.age >= 8)
static func helping(v): return [int(v[0] * 0.6), int(v[1] * 0.6), int(v[2] * 0.6), int(v[3] * 0.6), int(v[4] * 0.6)]

## What infrastructure and a deposit add to a worked tile: [food, industry, gold, science, culture].
static func yields(sim, t, f):
 var v = [0, 0, 0, 0, 0]
 var key = sim.shown_res(t, f)
 var rule = INFRA.get(t.improvement, {})
 if sim.Clans.teacher(t.improvement) >= 0 and not sim.Clans.granted(sim, f, t.improvement): rule = {}
 v[0] += rule.get("food", 0)
 v[1] += rule.get("prod", 0) + int(road(t) == "Railroad")
 v[2] += rule.get("gold", 0)
 v[3] += rule.get("lore", 0)
 v[4] += rule.get("cult", 0)
 if RES.has(key):
  var r = RES[key]
  var times = 2 if r[6] == t.improvement else 1
  if r[7] or times == 2:
   for i in 5: v[i] += r[i + 1] * times
 return v

## How far the river falls below the country round a tile, on it or on the way out.
static func canyon(w, i) -> float:
 var t = w.tiles[i]
 return clampf(t.base - w.channel_floor(w.tiles[t.river] if t.river >= 0 else t), 0.0, 0.25)

## Tiles in a settlement's land where a wonder could stand, best first.
static func wonder_sites(sim, c, k):
 var out = []
 if not SITES.has(k): return out
 var rule = SITES[k]
 if not prepared(sim, c, k): return out
 if k in HEART:
  # One to each centre tile, and only on a tile whose own land and climate are right for it.
  var full = {}
  for q in HEART: if q != k and c.get("sites", {}).has(q) and (q in c.built or q == c.job or q in c.get("queue", [])): full[c.sites[q]] = true
  return cores(c).filter(func(i): return not full.has(i) and suits(sim, i, rule) == "")
 var taken = sim.reserved(c.owner)
 for id in sim.territory(c):
  var t = sim.world.tiles[id]
  if id == c.at or sim.city_at(id) or sim.posts.any(func(q): return q.at == id) or t.has("urban") or t.get("wonder", "") or t.get("building", "") or t.has("natural_id") and t.natural_id != 0: continue
  if taken.has(id) and taken[id] != k: continue
  if rule.has("city") and sim.world.near(c.at, id) > rule.city: continue
  if suits(sim, id, rule) == "": out.append(id)
 var score = func(i):
  var t = sim.world.tiles[i]
  return sim.world.near(c.at, i) + 2.0 * int(t.improvement != "") + 1.5 * int(t.res != "") - (12.0 * canyon(sim.world, i) if k == "Hoover Dam" else 0.0) + 1.5 * int(k != "Hoover Dam" and near(sim, i, "river")) - 1.5 * int(rule.has("bios") and t.bio == rule.bios[0]) - 1.0 * int(rule.has("kinds") and t.kind == rule.kinds[0])
 out.sort_custom(func(a, b): return score.call(a) < score.call(b))
 return out

## Tiles whose infrastructure makes this building better.
static func building_sites(sim, c, k):
 var out = []
 var taken = sim.reserved(c.owner)
 for id in sim.territory(c):
  var t = sim.world.tiles[id]
  if t.water or sim.world.hallowed(id) or t.get("wonder", "") or t.get("building", "") or t.has("urban") or taken.has(id) and taken[id] != k: continue
  if pair(k, t): out.append(id)
 return out

static func pair(k, t):
 for row in PAIRS.get(k, []):
  if row[0] == t.improvement: return row
 return null

## Why the ground around a settlement cannot hold a building, or empty.
static func building_check(sim, c, k):
 if k in sim.Instead.broken(c): return ""
 if k in TIED and building_sites(sim, c, k).is_empty(): return "Needs a free " + " or ".join(PAIRS[k].map(func(r): return r[0].to_lower()))
 if not GROUND.has(k): return ""
 var rule = GROUND[k]
 var t = sim.world.tiles[c.at]
 if t.bio in rule.get("not_bios", []): return "Not on %s" % t.bio.to_lower()
 var places = [c.at] + t.adj
 if rule.has("near") and not rule.near.any(func(w): return near(sim, c.at, w)): return "Needs " + words(rule.near)
 if rule.has("any"):
  var ok = rule.any.get("near", []).any(func(w): return near(sim, c.at, w)) or places.any(func(i): return sim.world.tiles[i].bio in rule.any.get("bios", []))
  if not ok: return "Needs " + words(rule.any.get("near", []) + rule.any.get("bios", []))
 return ""

## Electricity in megawatts: [supply from this settlement, demand].
const LOAD = {"Factory": 20, "Foundry": 12, "Refinery": 12, "Electronics plant": 18, "Spaceport": 25, "Research lab": 12, "Quantum lab": 40, "Broadcast tower": 8, "Arcology": 30, "Hospital": 5, "Laboratory": 6, "Train station": 6}
static func energy(sim, c):
 var f = sim.players[c.owner]
 var made = 0
 # Every plant that burns fuel needs a crew. A town short of people runs fewer of them.
 var crew = c.pop
 for id in sim.territory(c):
  var t = sim.world.tiles[id]
  var rule = INFRA.get(t.improvement, {})
  if rule.has("energy") and t.get("idle", -1) < sim.turn:
   if rule.has("burns"):
    if crew <= 0: continue
    crew -= 1
   made += rule.energy
  if t.get("wonder", "") == "Hoover Dam": made += 120
 if "Fusion plant" in c.built: made += 420 if c.get("lit", 0) > sim.turn else 260
 if "Antimatter reactor" in c.built and c.get("spark", 0) > sim.turn: made += 900
 var need = 0
 if sim.has("Electricity", f):
  need = 3 * c.pop
  for b in c.built: need += LOAD.get(b, 0)
  for id in sim.territory(c): need += INFRA.get(sim.world.tiles[id].improvement, {}).get("load", 0)
 return [made, need]

## Every settlement joined by power lines shares its surplus with the others on the same grid. Stations burn their fuel here.
static func grid(sim, f, burn = true):
 for c in sim.towns(f.id):
  for id in sim.territory(c):
   var t = sim.world.tiles[id]
   var rule = INFRA.get(t.improvement, {})
   if not burn or not rule.has("burns") or sim.turn % rule.get("every", 1): continue
   if sim.held(f, rule.burns) > 0: sim.spend(f, rule.burns, 1)
   else: t.idle = sim.turn + rule.get("every", 1) - 1
  if burn:
   # Helium-3 makes a fusion plant burn hotter. An antimatter reactor is dark without its fuel.
   for e in [["Fusion plant", "Helium-3", "lit", 4], ["Antimatter reactor", "Antimatter", "spark", 6]]:
    if e[0] in c.built and c.get(e[2], 0) <= sim.turn and sim.held(f, e[1]) >= 1:
     sim.spend(f, e[1], 1, c)
     c[e[2]] = sim.turn + e[3] + 1
  var e = energy(sim, c)
  c.energy = [e[0], e[1], minf(1.0, float(e[0]) / maxf(1.0, e[1]))]
 if not sim.has("Electricity", f): return
 for net in preload("res://src/highways.gd").nets(sim, f, "Power lines"):
  var pool = 0.0
  var want = 0.0
  for c in net:
   pool += maxf(0.0, c.energy[0] - c.energy[1])
   want += maxf(0.0, c.energy[1] - c.energy[0])
  for c in net:
   c.wired = net.size() - 1
   var gap = maxf(0.0, c.energy[1] - c.energy[0])
   if gap > 0.0: c.energy[2] = minf(1.0, (c.energy[0] + gap * minf(1.0, pool / want)) / c.energy[1])

## How far the built-up area reaches from a settlement's heart, in tiles.
static func reach(sim, c):
 return 0.37 + 0.031 * minf(c.pop, 36)

static func cores(c): return [c.at] + c.get("urban", [])

static func sprawl_touches(sim, a, b):
 var limit = reach(sim, a) + reach(sim, b)
 for i in cores(a):
  for j in cores(b):
   if sim.world.near(i, j) <= limit: return true
 return false

## A megacity's centre spreads to a second tile, then a third.
static func core_limit(sim, c):
 var s = sim.stage(c)
 if s < 5: return 1
 return 2 if c.pop < 34 and s < 6 else 3

## Tiles beside the centre that it could spread to next.
static func core_tiles(sim, c):
 var out = []
 if cores(c).size() >= core_limit(sim, c): return out
 for i in cores(c):
  for j in sim.world.tiles[i].adj:
   var t = sim.world.tiles[j]
   if j in out or t.water or t.kind in ["Mountains", "Volcano"] or t.owner != c.owner or t.has("urban") or sim.city_at(j) or t.get("wonder", "") or t.has("natural_id"): continue
   out.append(j)
 return out

static func core_choice(sim, c):
 var best = -1
 var top = -INF
 for j in core_tiles(sim, c):
   var t = sim.world.tiles[j]
   var s = -2.0 * int(t.kind == "Hills") - 1.5 * int(t.res != "") - sim.food_yield(t) * 0.3 + cores(c).filter(func(x): return x in t.adj).size() - 1.5 * int(t.bio in Planet.WETLANDS)
   if s > top:
    top = s
    best = j
 return best

static func urbanize(sim, c, id):
 var t = sim.world.tiles[id]
 if not c.has("urban"): c.urban = []
 c.urban.append(id)
 t.urban = c.at
 t.improvement = ""
 t.res = ""
 t.erase("building")
 while id in c.locked: c.locked.erase(id)
 sim.Life.clear_forest(sim, id)
 sim.redraw_borders()
 sim.log_event(c.owner, "%s spreads across a new tile   ·   %d in its centre" % [c.name, cores(c).size()])

## Megalopolis: a neighbour close enough that the two built-up areas already meet.
static func partner(sim, c):
 var f = sim.players[c.owner]
 if not sim.has("Steel", f) or sim.stage(c) < 5 or c.get("planetary", false): return null
 for b in sim.towns(c.owner):
  if b != c and b.pop <= c.pop and sim.stage(b) >= (3 if c.get("merged", []) else 5) and sprawl_touches(sim, c, b): return b
 return null

static func absorb(sim, a, b):
 a.pop += b.pop
 a.people = a.get("people", float(a.pop)) + b.get("people", float(b.pop))
 a.census = a.pop
 a.desks = {}
 if b.has("holy") and not a.has("holy"): a.holy = b.holy
 a.hp = maxi(a.hp, b.hp)
 if not a.has("urban"): a.urban = []
 a.urban.append_array([b.at] + b.get("urban", []))
 for i in a.urban: sim.world.tiles[i].urban = a.at
 for i in sim.land_of(b):
  if i not in a.land: a.land.append(i)
 for k in b.built: if k not in a.built: a.built.append(k)
 a.works.append_array(b.works)
 if not a.has("stock"): a.stock = {}
 for m in b.get("stock", {}): a.stock[m] = a.stock.get(m, 0) + b.stock[m]
 for aspect in ["culture", "faith"]:
  for who in b[aspect]: a[aspect][who] = a[aspect].get(who, 0) + b[aspect][who]
 if not a.has("merged"): a.merged = []
 a.merged.append_array([b.name] + b.get("merged", []))
 a.locked.clear()
 sim.cities.erase(b)
 for i in range(sim.units.size() - 1, -1, -1):
  if sim.units[i].supply == b.at: sim.units[i].supply = a.at
 sim.work_cache.clear()
 sim.shifts.clear()
 sim.redraw_borders()
 sim.claim_land()

static func form_megalopolis(sim, a):
 var b = partner(sim, a)
 if b == null: return "No neighbouring city has grown into this one"
 absorb(sim, a, b)
 sim.log_event(a.owner, "%s and %s grew together into a megalopolis" % [a.name, b.name])
 return ""

## Ecumenopolis: every city a people has on its planet has grown into one.
static func planet_check(sim, c):
 if c.get("planetary", false): return "Already an ecumenopolis"
 if c.get("merged", []).size() < 2: return "Join at least three cities first"
 var left = sim.towns(c.owner).size() - 1
 return "" if left == 0 else "%d of your settlements still stand%s apart" % [left, "s" if left == 1 else ""]

static func form_planet_city(sim, c):
 var why = planet_check(sim, c)
 if why: return why
 c.planetary = true
 sim.log_event(c.owner, "All your cities are one. %s is an ecumenopolis" % c.name)
 return ""
