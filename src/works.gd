extends RefCounted
## What can be built where. Infrastructure belongs to rural tiles, buildings stand in the city or
## on a matching piece of infrastructure, and each wonder claims a whole tile of the right ground.
## Every rule here reads the land itself, so the map decides what a people can build.
const Planet = preload("res://src/planet.gd")

## Resource: [group, food, industry, gold, scholarship, culture, best infrastructure, cash crop or treasure]
const RES = {
"Wheat": ["Plant", 0, 0, 0, 0, 0, "Farm", false], "Rice": ["Plant", 0, 0, 0, 0, 0, "Farm", false], "Corn": ["Plant", 0, 0, 0, 0, 0, "Farm", false],
"Barley": ["Plant", 0, 0, 1, 0, 0, "Farm", false], "Potatoes": ["Plant", 1, 0, 0, 0, 0, "Farm", false],
"Grapes": ["Plant", 1, 0, 1, 0, 1, "Plantation", true], "Cotton": ["Plant", 0, 1, 2, 0, 0, "Plantation", true], "Sugar": ["Plant", 1, 0, 2, 0, 0, "Plantation", true],
"Spices": ["Plant", 1, 0, 3, 0, 0, "Plantation", true], "Coffee": ["Plant", 0, 0, 1, 1, 0, "Plantation", true], "Dates": ["Plant", 2, 0, 1, 0, 0, "Plantation", true],
"Cattle": ["Animal", 0, 1, 0, 0, 0, "Pasture", false], "Sheep": ["Animal", 1, 1, 0, 0, 0, "Pasture", false], "Horses": ["Animal", 0, 2, 0, 0, 0, "Pasture", false],
"Furs": ["Animal", 0, 0, 1, 0, 0, "Hunting lodge", true], "Deer": ["Animal", 0, 0, 0, 0, 0, "Hunting lodge", false], "Boar": ["Animal", 0, 0, 0, 0, 0, "Hunting lodge", false], "Gazelle": ["Animal", 0, 0, 0, 0, 0, "Hunting lodge", false],
"Bison": ["Animal", 0, 1, 0, 0, 0, "Hunting lodge", false], "Reindeer": ["Animal", 1, 0, 0, 0, 0, "Hunting lodge", false],
"Fish": ["Animal", 0, 0, 0, 0, 0, "Fishing boats", false], "Whales": ["Animal", 1, 1, 2, 0, 0, "Fishing boats", true], "Pearls": ["Animal", 0, 0, 3, 0, 1, "Fishing boats", true],
"Wood": ["Material", 0, 1, 0, 0, 0, "Lumber mill", false], "Stone": ["Material", 0, 1, 0, 0, 0, "Quarry", false], "Marble": ["Material", 0, 1, 0, 0, 2, "Quarry", true],
"Salt": ["Material", 1, 0, 2, 0, 0, "Mine", true], "Copper": ["Material", 0, 1, 0, 0, 0, "Mine", false],
"Tin": ["Material", 0, 1, 0, 0, 0, "Mine", false], "Iron": ["Material", 0, 2, 0, 0, 0, "Mine", false], "Coal": ["Material", 0, 2, 0, 0, 0, "Mine", false],
"Gold": ["Material", 0, 0, 3, 0, 0, "Mine", true], "Silver": ["Material", 0, 0, 3, 0, 0, "Mine", true], "Emeralds": ["Material", 0, 0, 4, 0, 1, "Mine", true], "Jade": ["Material", 0, 0, 2, 0, 3, "Mine", true], "Sapphires": ["Material", 0, 0, 3, 1, 1, "Mine", true], "Rubies": ["Material", 0, 0, 4, 0, 1, "Mine", true], "Opals": ["Material", 0, 0, 3, 0, 2, "Mine", true],
"Oil": ["Material", 0, 2, 1, 0, 0, "Oil well", false], "Uranium": ["Material", 0, 1, 0, 2, 0, "Mine", false],
"Aluminium": ["Material", 0, 2, 0, 0, 0, "Mine", false], "Diamonds": ["Material", 0, 0, 6, 0, 2, "Mine", true], "Tea": ["Plant", 0, 0, 2, 0, 1, "Plantation", true], "Cocoa": ["Plant", 1, 0, 2, 0, 1, "Plantation", true]}
const GEMS = ["Emeralds", "Jade", "Sapphires", "Rubies", "Opals", "Diamonds"]
const ORES = ["Copper", "Tin", "Iron", "Coal", "Gold", "Silver", "Emeralds", "Jade", "Sapphires", "Rubies", "Opals", "Diamonds", "Uranium", "Aluminium", "Oil"]
## What a shaft may strike, by weight. "" is bare rock. The ground then leans the odds one way or another.
const VEINS = {"Iron": 18.0, "Copper": 16.0, "Coal": 11.0, "Tin": 9.0, "Silver": 6.0, "Aluminium": 5.0, "Gold": 4.0, "Uranium": 2.5, "Jade": 2.0, "Emeralds": 1.6, "Rubies": 1.4, "Sapphires": 1.4, "Opals": 1.0, "Diamonds": 0.6, "": 16.0}
const LEANS = {
"volcano": {"Gold": 2.4, "Copper": 1.8, "Diamonds": 4.0, "Opals": 3.0, "Rubies": 2.0, "Silver": 1.5, "Coal": 0.2},
"mountain": {"Silver": 1.8, "Emeralds": 2.0, "Sapphires": 1.8, "Gold": 1.4, "Tin": 1.4, "Jade": 1.5},
"river": {"Gold": 1.5, "Jade": 2.5, "Tin": 1.3},
"tropic": {"Diamonds": 3.0, "Emeralds": 2.5, "Rubies": 2.6, "Sapphires": 2.6, "Aluminium": 2.4, "Coal": 0.6},
"Desert": {"Opals": 5.0, "Copper": 1.6, "Gold": 1.6, "Uranium": 1.8, "Coal": 0.4, "Jade": 0.5},
"Forest": {"Coal": 2.0, "Iron": 1.3, "Jade": 1.4}, "Taiga": {"Coal": 2.0, "Iron": 1.3, "Diamonds": 2.0}, "Grassland": {"Iron": 1.4, "Coal": 1.4, "Tin": 1.3},
"Tundra": {"Aluminium": 1.5, "Silver": 1.6, "Diamonds": 2.4, "Uranium": 1.5}, "Ice": {"Aluminium": 1.5, "Silver": 1.4, "Uranium": 1.6},
"Swamp": {"Coal": 2.6, "": 1.5}, "Marsh": {"Coal": 2.4, "": 1.5}, "Bog": {"Coal": 2.6, "": 1.4}}

## The chance of each find under a tile, adding to one, as a prospector would judge it. A vein that is really
## there is never hinted at: that is for the shaft to show.
static func odds(sim, id, k = "Mine"):
 var t = sim.world.tiles[id]
 if k == "Oil well":
  var rich = {"Desert": 0.46, "Tundra": 0.38, "Swamp": 0.34, "Marsh": 0.34, "Savannah": 0.26}.get(t.bio, 0.24)
  return {"Oil": rich, "": 1.0 - rich}
 var w = VEINS.duplicate()
 var on = [t.bio]
 if near(sim, id, "volcano"): on.append("volcano")
 if near(sim, id, "mountain"): on.append("mountain")
 if t.river >= 0: on.append("river")
 if t.get("heat", 0.5) > 0.68 and t.bio != "Desert": on.append("tropic")
 for lean in on: for m in LEANS.get(lean, {}): w[m] *= LEANS[lean][m]
 var total = 0.0
 for m in w: total += w[m] if m else 0.0
 # Flat country hides its ore deep: most shafts there find nothing.
 if t.kind != "Hills": w[""] = total * (0.9 if near(sim, id, "hill") or near(sim, id, "mountain") else 1.7)
 total += w[""]
 for m in w: w[m] /= total
 return w

## The best a player may hope for, as a line of text.
static func prospect(sim, id, k = "Mine"):
 var w = odds(sim, id, k)
 var list = w.keys().filter(func(m): return m != "" and sim.REVEAL.get(m, "") in sim.p.tech)
 list.sort_custom(func(a, b): return w[a] > w[b])
 return "   ·   ".join(list.slice(0, 3).map(func(m): return "%s %d%%" % [m, roundi(100 * w[m])]) + ["nothing %d%%" % roundi(100 * w[""])])

static func hope(sim, id):
 var t = sim.world.tiles[id]
 return (3.0 if t.kind == "Hills" else -2.0) + 1.5 * int(near(sim, id, "mountain")) - 2.0 * int(t.get("struck", false) and t.res == "")

## The shaft is sunk and the ground gives its answer, once and for all.
static func strike(sim, id, k):
 var t = sim.world.tiles[id]
 var fits = t.res == "Oil" if k == "Oil well" else (t.res in ORES and t.res != "Oil")
 if not t.get("struck", false) and not fits and (t.res == "" or t.res in ORES):
  var roll = float(absi(hash([sim.world.world_seed, id, k])) % 100000) / 100000.0
  var w = odds(sim, id, k)
  var found = ""
  for m in w:
   roll -= w[m]
   if roll <= 0.0:
    found = m
    break
  t.res = found
 t.struck = true
 var seen = sim.shown_res(t)
 var what = "The mine" if k == "Mine" else "The well"
 var gem = seen in RES and RES[seen][7]
 if seen: sim.log_event(sim.p.id, ("%s strikes %s   ·   a luxury for the city and its merchants" if gem else "%s strikes %s") % [what, seen.to_lower()], id)
 elif t.res in ORES: sim.log_event(sim.p.id, "%s brings up a rock nobody can put a name to yet" % what, id)
 else: sim.log_event(sim.p.id, "%s finds only bare rock   ·   it still gives work" % what, id)

const GROUPS = ["Plant", "Animal", "Material", "Energy"]

const WOODED = ["Forest", "Taiga", "Jungle"]
const FROZEN = ["Ice", "Sea ice"]
const GREEN = ["Grassland", "Savannah", "Forest", "Jungle", "Marsh", "Swamp", "Bog", "Wetland", "Taiga"]
## Infrastructure: what it needs from the land, what it gives, and what it costs to raise.
## kinds and bios list acceptable ground, not_bios rules ground out, res asks for a deposit,
## near asks for something beside the tile, any accepts one of several conditions.
const INFRA = {
"Farm": {"tech": "Agriculture", "note": "Clears the ground for crops. Yield follows soil, water and climate", "kinds": ["Plains", "Hills"], "not_bios": ["Ice", "Tundra"]},
"Pasture": {"tech": "Animal Husbandry", "note": "+1 food and +2 industry from grazing herds", "kinds": ["Plains", "Hills"], "any": {"res": ["Cattle", "Sheep", "Horses"], "bios": ["Grassland", "Savannah"]}, "food": 1, "prod": 2},
"Hunting lodge": {"tech": "Agriculture", "note": "+1 food and +2 gold where game runs", "kinds": ["Plains", "Hills"], "any": {"res": ["Furs", "Deer", "Bison", "Boar", "Gazelle", "Reindeer"], "bios": ["Taiga", "Forest", "Tundra"]}, "food": 1, "gold": 2},
"Plantation": {"tech": "Calendar", "note": "+3 gold from orchards, vines and cash crops", "kinds": ["Plains", "Hills"], "res": ["Grapes", "Cotton", "Sugar", "Spices", "Coffee", "Dates"], "gold": 3, "food": 1},
"Mine": {"tech": "Metallurgy", "note": "+2 industry, and whatever lies below. Nobody knows until the shaft is sunk", "kinds": ["Hills", "Plains"], "prod": 2},
"Quarry": {"tech": "Construction", "note": "+1 stone and +2 industry from cut rock", "kinds": ["Hills", "Plains"], "any": {"res": ["Stone", "Marble"], "kinds": ["Hills"]}, "prod": 2, "stock": "Stone"},
"Lumber mill": {"tech": "Construction", "note": "+1 wood and +2 industry. Keeps the forest standing", "kinds": ["Hills", "Plains"], "bios": WOODED, "prod": 2, "stock": "Wood"},
"Fishing boats": {"tech": "Fishing", "note": "+2 food from the sea", "water": true, "res": ["Fish", "Whales", "Pearls"], "food": 2, "gold": 1},
"Windmill": {"tech": "Machines", "note": "+2 food and +2 industry on open, windy ground", "kinds": ["Hills", "Plains"], "any": {"near": ["coast"], "kinds": ["Hills"], "bios": ["Grassland"]}, "not_bios": WOODED + FROZEN, "food": 2, "prod": 2},
"Moai": {"tech": "Sculpture", "note": "+3 influence and +1 scholarship. Stone faces that watch over a coast", "kinds": ["Plains", "Hills"], "bios": ["Grassland", "Savannah"], "near": ["coast"], "cult": 3, "lore": 1},
"Mulberry grove": {"tech": "Agriculture", "note": "+3 gold and +1 influence from silk", "kinds": ["Plains", "Hills"], "not_bios": ["Ice", "Tundra", "Desert"], "gold": 3, "cult": 1},
"Canal garden": {"tech": "Agriculture", "note": "+4 food from ditches that carry the river inland", "kinds": ["Plains"], "near": ["river"], "food": 4},
"Reef islet": {"tech": "Fishing", "note": "+3 food, +1 industry and +1 gold. Basalt islets raised on the shallows", "water": true, "near": ["coast"], "food": 3, "prod": 1, "gold": 1},
"Pearl bank": {"tech": "Fishing", "note": "+4 gold and +1 influence from divers' boats over the oyster beds", "water": true, "near": ["coast"], "gold": 4, "cult": 1},
"Tin dredge": {"tech": "Metallurgy", "note": "+3 industry and +2 gold from river gravel", "kinds": ["Plains", "Hills"], "near": ["river"], "prod": 3, "gold": 2},
"Platform mound": {"tech": "Construction", "note": "+2 influence, +1 food and +1 gold on open ground", "kinds": ["Plains"], "not_bios": WOODED + FROZEN, "food": 1, "gold": 1, "cult": 2},
"Standing stone": {"tech": "Stone Tools", "note": "+1 influence. One tall stone, raised by a camp and left standing for ever", "kinds": ["Plains", "Hills"], "cost": {"Stone": 1}, "cult": 1, "camp": true, "old": true},
"Stone alignment": {"tech": "Language", "note": "+2 influence. Rows of stones that a camp sets toward the rising sun", "kinds": ["Plains", "Hills"], "cost": {"Stone": 2}, "cult": 2, "camp": true, "old": true},
"Stone circle": {"tech": "Ritual", "note": "+2 influence and +1 scholarship. A ring of stones where bands meet each year", "kinds": ["Plains", "Hills"], "cost": {"Stone": 2}, "cult": 2, "lore": 1, "camp": true, "old": true},
"Earth mound": {"tech": "Shelter", "note": "+1 influence. Basket upon basket of earth, heaped over a place that matters", "kinds": ["Plains", "Hills"], "cult": 1, "old": true},
"Earth tomb": {"tech": "Ritual", "note": "+2 influence. A stone chamber under a grass mound, where the ancestors lie", "kinds": ["Plains", "Hills"], "cost": {"Stone": 1}, "cult": 2, "old": true},
"Fort": {"tech": "Construction", "note": "+50% defense for a garrison, and +1 sight", "kinds": ["Hills", "Plains"], "cost": {"Stone": 1}},
"Sea wall": {"tech": "Engineering", "note": "Holds back the sea from this tile and every tile beside it, a city included. Floods and tsunamis strike a grade weaker there", "kinds": ["Plains", "Hills"], "near": ["coast"], "cost": {"Stone": 3}},
"Oil well": {"tech": "Mechanization", "note": "+1 industry, and +1 oil with +4 industry if the drill strikes it", "kinds": ["Plains"], "bios": ["Desert", "Tundra", "Savannah", "Swamp", "Marsh", "Wetland", "Bog", "Ice"], "prod": 1},
"Oil plant": {"tech": "Electricity", "note": "+50 MW. Burns 1 oil each turn. Needs 1 resident to run", "kinds": ["Plains", "Hills"], "cost": {"Stone": 2}, "energy": 50, "burns": "Oil", "dirt": 2},
"Coal plant": {"tech": "Electricity", "note": "+40 MW. Burns 1 coal each turn and dirties the air. Needs 1 resident to run", "kinds": ["Plains", "Hills"], "cost": {"Stone": 2}, "energy": 40, "burns": "Coal", "dirt": 3},
"Hydro dam": {"tech": "Electricity", "note": "+50 MW from a river held between hills", "kinds": ["Hills", "Plains"], "near": ["river"], "any": {"kinds": ["Hills"], "near": ["mountain", "hill"]}, "cost": {"Stone": 3}, "energy": 50},
"Geothermal plant": {"tech": "Geology", "note": "+45 MW from volcanic heat", "kinds": ["Plains", "Hills"], "near": ["volcano"], "cost": {"Steel": 1}, "energy": 45},
"Wind farm": {"tech": "Renewble Energy", "note": "+25 MW. Hills, coasts and open grassland catch the wind", "kinds": ["Plains", "Hills"], "any": {"kinds": ["Hills"], "near": ["coast"], "bios": ["Grassland", "Tundra"]}, "not_bios": WOODED, "cost": {"Steel": 1}, "energy": 25},
"Solar farm": {"tech": "Renewble Energy", "note": "+30 MW under dry, clear skies", "kinds": ["Plains"], "bios": ["Desert", "Savannah", "Grassland"], "cost": {"Aluminium": 1}, "energy": 30},
"Nuclear plant": {"tech": "Nuclear Physics", "note": "+140 MW. Needs cooling water and 1 uranium every eight turns", "kinds": ["Plains"], "near": ["fresh", "coast"], "cost": {"Steel": 2}, "energy": 140, "burns": "Uranium", "every": 8},
"Launch pad": {"tech": "Rocketry", "note": "Opens space projects and lets craft reach orbit", "kinds": ["Plains"], "not_bios": ["Ice", "Jungle", "Swamp", "Marsh", "Wetland"], "cost": {"Steel": 4, "Stone": 4}},
"Missile silo": {"tech": "Rocketry", "note": "Launches nuclear missiles kept in this city up to 15 tiles", "kinds": ["Plains", "Hills"], "cost": {"Steel": 3, "Stone": 3}},
"Power lines": {"tech": "Electricity", "note": "Joins this settlement to the national grid", "kinds": ["Plains", "Hills"]},
"Road": {"tech": "Wheel", "note": "Runs to the city you choose, at a price for every tile. Faster movement and cheaper freight", "kinds": ["Plains", "Hills"], "link": true},
"Railroad": {"tech": "Steam Engine", "note": "Runs to the city you choose, at a price for every tile, and costs less over an existing road. +1 industry on its tiles, and the fastest way over land", "kinds": ["Plains", "Hills"], "link": true, "cost": {"Steel": 1}}}

## Buildings that depend on the land around the settlement.
const GROUND = {
"Harbor": {"near": ["coast"]}, "Watermill": {"near": ["river"]}, "Garden": {"any": {"near": ["fresh"], "bios": GREEN}}, "Aqueduct": {"near": ["mountain", "hill", "fresh"]},
"Observatory": {"any": {"near": ["mountain", "hill"], "bios": ["Desert", "Tundra"]}}, "Stable": {"any": {"near": ["pasture"], "bios": ["Grassland", "Savannah"]}},
"Park": {"any": {"near": ["fresh"], "bios": GREEN}}, "Spaceport": {"not_bios": ["Ice"]}, "Sawmill": {"near": ["wood"]}}
## A building raised on matching infrastructure works better: [infrastructure, yield, amount].
const PAIRS = {
"Watermill": [["Farm", "food", 3]], "Garden": [["Farm", "culture", 2], ["Plantation", "culture", 3]], "Granary": [["Farm", "food", 3]], "Workshop": [["Mine", "industry", 3], ["Quarry", "industry", 3], ["Lumber mill", "industry", 3]],
"Sawmill": [["Lumber mill", "industry", 4]], "Stable": [["Pasture", "industry", 3]], "Market": [["Plantation", "gold", 4], ["Pasture", "gold", 2]], "Sacred site": [["Farm", "culture", 2], ["Quarry", "culture", 2]],
"Observatory": [["Fort", "scholarship", 3], ["Mine", "scholarship", 2]], "Barracks": [["Fort", "industry", 2]], "Foundry": [["Mine", "industry", 4]], "Factory": [["Coal plant", "industry", 5], ["Mine", "industry", 3]],
"Refinery": [["Oil well", "industry", 5]], "University": [["Farm", "scholarship", 2], ["Hunting lodge", "scholarship", 2]], "Manor": [["Farm", "gold", 3], ["Pasture", "gold", 3], ["Plantation", "gold", 3]],
"Laboratory": [["Solar farm", "scholarship", 4], ["Nuclear plant", "scholarship", 5]], "Research lab": [["Solar farm", "scholarship", 4], ["Nuclear plant", "scholarship", 5]], "Library": [["Farm", "scholarship", 1]], "Park": [["Lumber mill", "culture", 3], ["Hunting lodge", "culture", 3]]}
## The land each wonder asks for. A wonder replaces whatever stood on its tile.
## Buildings that can only stand on finished infrastructure. The others also fit in the city center.
const TIED = ["Sawmill", "Stable"]
const SITES = {
"Göbekli Tepe": {"kinds": ["Hills"], "bios": ["Grassland", "Savannah", "Desert"], "text": "a dry or grassy hill"},
"Oracle of Delphi": {"kinds": ["Hills"], "bios": ["Grassland", "Savannah", "Forest"], "near": ["mountain", "hill"], "warm": 0.38, "cool": 0.75, "text": "a hillside in a mild country"},
"Temple of Solomon": {"kinds": ["Hills"], "bios": ["Grassland", "Savannah", "Desert"], "warm": 0.42, "text": "a dry, warm hill"},
"Church of the Holy Sepulchre": {"kinds": ["Plains", "Hills"], "bios": ["Grassland", "Savannah", "Desert"], "warm": 0.42, "city": 1.6, "with": ["Temple"], "faith": true, "text": "dry, open country"},
"Great Mosque of Djenné": {"kinds": ["Plains"], "bios": ["Savannah", "Desert"], "near": ["bank"], "warm": 0.55, "faith": true, "text": "a hot, dry floodplain beside a river"},
"Great Mosque of Samarra": {"kinds": ["Plains"], "bios": ["Desert", "Savannah"], "near": ["bank"], "warm": 0.5, "faith": true, "text": "dry plains beside a river"},
"Mahabodhi Temple": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Jungle"], "near": ["fresh", "wood"], "warm": 0.55, "faith": true, "text": "warm plains near woods or fresh water"},
"Varanasi ghats": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Jungle"], "near": ["river"], "warm": 0.5, "text": "a warm riverbank on the plains"},
"Ise Grand Shrine": {"kinds": ["Plains", "Hills"], "bios": ["Forest"], "text": "deep temperate forest"},
"Harmandir Sahib": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "near": ["fresh", "bank"], "warm": 0.45, "faith": true, "text": "warm plains with water for its pool"},
"Fire Temple of Yazd": {"kinds": ["Plains"], "bios": ["Desert", "Savannah"], "text": "dry plains"},
"Temple of Heaven": {"kinds": ["Plains"], "bios": ["Grassland", "Forest"], "cool": 0.66, "city": 1.6, "text": "temperate green plains"},
"Borobudur": {"kinds": ["Plains", "Hills"], "bios": ["Jungle"], "near": ["volcano", "hill"], "warm": 0.6, "text": "jungle beneath hills or volcanoes"},
"Shwedagon Pagoda": {"kinds": ["Plains", "Hills"], "bios": ["Jungle", "Savannah", "Grassland"], "near": ["hill"], "warm": 0.58, "faith": true, "text": "a hill, or land beside one, in a hot country"},
"Karnak": {"kinds": ["Plains"], "bios": ["Desert", "Savannah"], "near": ["bank"], "warm": 0.5, "text": "dry plains beside a river"},
"Newgrange": {"kinds": ["Plains", "Hills"], "bios": ["Grassland"], "near": ["bank", "fresh", "hill"], "cool": 0.62, "text": "green grassland above a river, in a mild country"},
"Lalibela": {"kinds": ["Hills"], "bios": ["Grassland", "Savannah", "Desert"], "warm": 0.45, "text": "warm highland hills of soft rock"},
"Teotihuacan": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Desert"], "near": ["hill", "mountain"], "warm": 0.45, "text": "a dry valley floor below hills or mountains"},
"Uppsala temple": {"kinds": ["Plains"], "bios": ["Taiga", "Forest", "Tundra", "Grassland"], "near": ["wood"], "cool": 0.52, "text": "northern plains beside dark woods"},
"Mount Athos": {"kinds": ["Plains", "Hills", "Mountains"], "bios": ["Grassland", "Forest", "Savannah"], "steep": true, "near": ["coast"], "warm": 0.35, "cool": 0.75, "faith": true, "text": "a steep wooded headland above the sea"},
"Ellora Caves": {"kinds": ["Hills"], "bios": ["Savannah", "Desert", "Grassland", "Jungle"], "warm": 0.5, "text": "warm hills of solid rock"},
"Taputapuātea": {"kinds": ["Plains"], "bios": ["Jungle", "Grassland", "Savannah"], "near": ["coast"], "warm": 0.58, "text": "a tropical shore"},
"Stonehenge": {"kinds": ["Plains"], "bios": ["Grassland"], "cool": 0.62, "with": ["Sacred site"], "text": "open grassland plains in a mild country"},
"Pyramids": {"kinds": ["Plains"], "bios": ["Desert"], "near": ["bank"], "text": "desert plains beside a river"},
"Hanging Gardens": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Desert"], "near": ["bank"], "warm": 0.5, "text": "warm, open plains beside a river"},
"Great Library": {"kinds": ["Plains", "Hills"], "bios": ["Grassland", "Savannah", "Desert"], "near": ["coast"], "warm": 0.45, "city": 1.6, "with": ["Library"], "text": "a warm, open coast"},
"Colossus": {"not_bios": ["Ice", "Tundra", "Taiga"], "water": true, "isle": true, "city": 2.6, "with": ["Harbor"], "text": "shallow water off the shore near the city"},
"Great Lighthouse": {"not_bios": ["Ice", "Tundra", "Taiga"], "water": true, "isle": true, "with": ["Harbor"], "text": "shallow water just off the shore"},
"Petra": {"kinds": ["Hills", "Mountains"], "bios": ["Desert"], "steep": true, "text": "desert hills or mountains"},
"Parthenon": {"kinds": ["Plains", "Hills"], "bios": ["Grassland", "Savannah"], "near": ["hill"], "warm": 0.4, "text": "warm open country with hills"},
"Colosseum": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "warm": 0.4, "city": 1.6, "with": ["Barracks"], "text": "warm, open plains"},
"Great Wall": {"kinds": ["Hills"], "bios": ["Grassland", "Forest", "Savannah", "Taiga", "Desert"], "with": ["City walls"], "text": "a line of hills"},
"Machu Picchu": {"kinds": ["Hills", "Mountains"], "bios": ["Jungle", "Forest", "Grassland"], "steep": true, "any": {"kinds": ["Mountains"], "near": ["mountain"]}, "warm": 0.4, "text": "green heights among mountains, never dry or frozen"},
"Chichen Itza": {"kinds": ["Plains"], "bios": ["Jungle"], "warm": 0.6, "text": "flat jungle"},
"Potala Palace": {"kinds": ["Hills", "Mountains"], "bios": ["Grassland", "Taiga", "Tundra", "Forest"], "steep": true, "any": {"kinds": ["Mountains"], "near": ["mountain"]}, "cool": 0.6, "with": ["Temple"], "text": "high, cold country among mountains"},
"Neuschwanstein": {"kinds": ["Hills", "Mountains"], "bios": ["Forest", "Taiga", "Grassland"], "steep": true, "near": ["wood"], "any": {"kinds": ["Mountains"], "near": ["mountain"]}, "cool": 0.62, "text": "wooded heights under mountains in a cool country"},
"Hagia Sophia": {"kinds": ["Plains", "Hills"], "bios": ["Grassland", "Savannah", "Forest"], "near": ["coast", "fresh"], "cool": 0.75, "city": 1.6, "with": ["Temple"], "faith": true, "text": "mild country beside the sea or a strait of fresh water"},
"Angkor Wat": {"kinds": ["Plains"], "bios": ["Jungle"], "near": ["fresh"], "warm": 0.6, "with": ["Temple"], "text": "flat jungle with fresh water for its moat"},
"Forbidden City": {"kinds": ["Plains"], "bios": ["Grassland", "Forest"], "cool": 0.66, "city": 1.6, "capital": true, "text": "broad green plains in a temperate country"},
"Taj Mahal": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "near": ["bank"], "warm": 0.5, "text": "warm, open plains beside a river"},
"Eiffel Tower": {"kinds": ["Plains"], "bios": ["Grassland", "Forest"], "near": ["bank"], "cool": 0.66, "city": 1.6, "with": ["Factory"], "text": "temperate green plains beside a river"},
"Statue of Liberty": {"not_bios": ["Ice", "Desert"], "water": true, "isle": true, "city": 2.6, "with": ["Harbor"], "text": "shallow water off the shore near the city"},
"Hoover Dam": {"kinds": ["Hills", "Plains"], "bios": ["Desert", "Savannah"], "near": ["river"], "any": {"kinds": ["Hills"], "near": ["mountain", "hill"]}, "text": "a river through dry hills"},
"Apollo Program": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Marsh", "Swamp"], "near": ["coast"], "warm": 0.5, "with": ["Spaceport"], "text": "warm, flat coast"},
"Temple of Artemis": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Marsh"], "near": ["coast", "fresh"], "warm": 0.4, "text": "low, watered ground near the coast"},
"Statue of Zeus": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Forest"], "near": ["hill"], "warm": 0.38, "cool": 0.76, "text": "a wooded valley floor beside hills"},
"Mausoleum at Halicarnassus": {"kinds": ["Plains", "Hills"], "bios": ["Grassland", "Savannah", "Desert"], "near": ["coast"], "warm": 0.42, "city": 2.6, "text": "a warm, dry coast"},
"Abu Simbel": {"kinds": ["Hills", "Plains"], "bios": ["Desert", "Savannah"], "near": ["river"], "warm": 0.5, "text": "a hot, dry riverbank, facing the water"},
"Terracotta Army": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Forest"], "near": ["hill", "mountain"], "cool": 0.72, "with": ["Barracks"], "text": "plains of deep soil below hills or mountains"},
"Pantheon": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "warm": 0.4, "city": 1.6, "with": ["Temple"], "text": "warm, open plains"},
"Tikal": {"kinds": ["Plains", "Hills"], "bios": ["Jungle"], "warm": 0.6, "text": "jungle"},
"Prambanan": {"kinds": ["Plains"], "bios": ["Jungle", "Grassland"], "near": ["volcano", "hill"], "warm": 0.58, "with": ["Temple"], "text": "hot green plains beneath hills or volcanoes"},
"Angkor Thom": {"kinds": ["Plains"], "bios": ["Jungle"], "warm": 0.6, "with": ["City walls"], "text": "flat jungle"},
"Bagan": {"kinds": ["Plains"], "bios": ["Savannah", "Grassland", "Desert"], "near": ["bank"], "warm": 0.5, "faith": true, "text": "a hot, dry plain beside a river"},
"Mont-Saint-Michel": {"water": true, "isle": true, "cool": 0.75, "faith": true, "not_bios": ["Ice", "Desert", "Jungle"], "text": "shallow tidal water off a cool, green coast"},
"Alhambra": {"kinds": ["Hills"], "bios": ["Grassland", "Savannah", "Forest"], "near": ["mountain", "hill"], "warm": 0.4, "cool": 0.78, "city": 2.6, "text": "a hill in a warm country"},
"Notre-Dame": {"kinds": ["Plains"], "bios": ["Grassland", "Forest"], "near": ["bank"], "cool": 0.68, "city": 1.6, "with": ["Temple"], "faith": true, "text": "temperate plains beside a river"},
"Leaning Tower of Pisa": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Forest"], "near": ["coast", "fresh", "bank"], "warm": 0.35, "cool": 0.76, "city": 2.6, "with": ["Market"], "text": "soft plains near a river or the sea"},
"Sigiriya": {"steep": true, "kinds": ["Hills", "Mountains"], "bios": ["Jungle", "Forest", "Savannah", "Grassland"], "near": ["wood"], "warm": 0.55, "text": "a height in hot, wooded country"},
"Himeji Castle": {"kinds": ["Hills"], "bios": ["Grassland", "Forest"], "cool": 0.68, "with": ["Barracks"], "text": "a green hill in a temperate country"},
"Saint Basil's Cathedral": {"kinds": ["Plains"], "bios": ["Grassland", "Forest", "Taiga", "Tundra"], "cool": 0.5, "city": 1.6, "with": ["City walls"], "faith": true, "text": "cold northern plains"},
"Meenakshi Temple": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Jungle"], "warm": 0.58, "city": 2.6, "with": ["Temple"], "faith": true, "text": "hot plains"},
"Sagrada Família": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah"], "near": ["coast", "fresh"], "warm": 0.4, "city": 1.6, "with": ["Temple"], "faith": true, "text": "a mild, open coast or riverside"},
"Christ the Redeemer": {"kinds": ["Hills", "Mountains"], "bios": ["Jungle", "Forest", "Grassland"], "steep": true, "near": ["coast"], "warm": 0.5, "faith": true, "text": "a green, warm height over the sea"},
"Las Vegas Strip": {"kinds": ["Plains"], "bios": ["Desert"], "with": ["Broadcast tower"], "text": "desert plains"},
"Sydney Opera House": {"water": true, "isle": true, "city": 2.6, "with": ["Theater"], "not_bios": ["Ice", "Tundra"], "text": "shallow water beside a mild shore near the city"},
"Burj Khalifa": {"kinds": ["Plains"], "bios": ["Desert", "Savannah"], "near": ["coast", "fresh"], "warm": 0.5, "with": ["Stock exchange"], "text": "dry plains near water"}}

## Wonders of the street: these rise in the middle of the city itself, with a square before them and the
## town all round. The rest take a tile of country of their own.
const HEART = ["Las Vegas Strip", "Burj Khalifa", "Parthenon", "Notre-Dame", "Pantheon", "Sagrada Família", "Saint Basil's Cathedral", "Hagia Sophia", "Church of the Holy Sepulchre", "Colosseum", "Great Library", "Meenakshi Temple", "Great Mosque of Djenné", "Fire Temple of Yazd", "Mausoleum at Halicarnassus"]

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
  "river": return t.river >= 0 or t.adj.any(func(j): return w.tiles[j].river == id)
  "bank": return near(sim, id, "river") or t.adj.any(func(j): return w.tiles[j].river >= 0)
  "fresh": return t.river >= 0 or t.get("oasis", false) or t.adj.any(func(j): return w.tiles[j].river == id or w.tiles[j].kind == "Lake")
  "mountain": return t.adj.any(func(j): return w.tiles[j].kind == "Mountains")
  "hill": return t.kind == "Hills" or t.adj.any(func(j): return w.tiles[j].kind == "Hills")
  "volcano": return t.get("volcanic", false) or t.adj.any(func(j): return w.tiles[j].kind == "Volcano")
  "wood": return t.bio in WOODED or t.adj.any(func(j): return w.tiles[j].bio in WOODED)
  "pasture": return t.adj.any(func(j): return w.tiles[j].improvement == "Pasture" or w.tiles[j].res in ["Cattle", "Horses", "Sheep"])
 return false

const WORDS = {"coast": "a coast", "river": "a river", "bank": "a river", "fresh": "fresh water", "mountain": "a mountain", "hill": "hills", "volcano": "volcanic ground", "wood": "woodland", "pasture": "herds"}
static func words(list): return " or ".join(list.map(func(k): return WORDS.get(k, str(k).to_lower())))

## Empty when the land suits a rule, otherwise a short reason.
static func suits(sim, id, rule):
 var t = sim.world.tiles[id]
 if t.water != rule.get("water", false): return "Needs open water" if rule.get("water", false) else "Needs land"
 if not t.water and (t.kind == "Volcano" or t.kind == "Mountains" and not rule.get("steep", false)): return "Too steep"
 if t.get("navigable", false) and "river" not in rule.get("near", []) and not rule.get("link", false): return "The river covers this ground"
 if t.bio == "Sea ice": return "Frozen over"
 if rule.has("isle") and (t.kind != "Shallow ocean" or not t.adj.any(func(j): return not sim.world.tiles[j].water)): return "Needs shallow water beside the shore"
 if rule.has("kinds") and t.kind not in rule.kinds: return "Needs " + words(rule.kinds)
 if rule.has("bios") and t.bio not in rule.bios: return "Needs " + words(rule.bios)
 if t.bio in rule.get("not_bios", []): return "Not on %s" % t.bio.to_lower()
 if rule.has("res") and sim.shown_res(t) not in rule.res: return "Needs " + words(rule.res)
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
  if t.get("road", "") == k or (k == "Road" and t.get("road", "") == "Railroad"): return "Already built"
 elif t.improvement == k: return "Already built"
 var why = suits(sim, id, rule)
 if why: return why
 return ""

static func road(t): return t.get("road", "")

## What infrastructure and a deposit add to a worked tile: [food, industry, gold, scholarship, culture].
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
  return sim.world.near(c.at, i) + 2.0 * int(t.improvement != "") + 1.5 * int(t.res != "") + 1.5 * int(k != "Hoover Dam" and near(sim, i, "river")) - 1.5 * int(rule.has("bios") and t.bio == rule.bios[0]) - 1.0 * int(rule.has("kinds") and t.kind == rule.kinds[0])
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
const LOAD = {"Factory": 20, "Foundry": 12, "Refinery": 12, "Electronics plant": 18, "Spaceport": 25, "Research lab": 12, "Quantum lab": 40, "Broadcast tower": 8, "Airport": 14, "Arcology": 30, "Hospital": 5, "Laboratory": 6, "Train station": 6}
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
 if "Fusion plant" in c.built: made += 260
 var need = 0
 if sim.has("Electricity", f):
  need = 3 * c.pop
  for b in c.built: need += LOAD.get(b, 0)
 return [made, need]

## Every settlement on the grid shares its surplus. Returns each one's share of demand met.
static func grid(sim, f):
 var pool = 0.0
 var want = 0.0
 var linked = []
 for c in sim.towns(f.id):
  for id in sim.territory(c):
   var t = sim.world.tiles[id]
   var rule = INFRA.get(t.improvement, {})
   if not rule.has("burns") or sim.turn % rule.get("every", 1): continue
   if sim.held(f, rule.burns) > 0: sim.spend(f, rule.burns, 1)
   else: t.idle = sim.turn + rule.get("every", 1) - 1
  var e = energy(sim, c)
  c.energy = [e[0], e[1], minf(1.0, float(e[0]) / maxf(1.0, e[1]))]
  if "Fusion plant" in c.built or sim.territory(c).any(func(i): return sim.world.tiles[i].improvement == "Power lines"):
   linked.append(c)
   pool += maxf(0.0, e[0] - e[1])
   want += maxf(0.0, e[1] - e[0])
 for c in linked:
  var gap = maxf(0.0, c.energy[1] - c.energy[0])
  if gap > 0.0: c.energy[2] = minf(1.0, (c.energy[0] + gap * minf(1.0, pool / want)) / c.energy[1])

## How far the built-up area reaches from a settlement's heart, in tiles.
static func reach(sim, c):
 return 0.42 + 0.034 * minf(c.pop, 36)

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
 for k in ["building", "sown", "harvest_turn"]: t.erase(k)
 c.locked.erase(id)
 sim.Life.clear_forest(sim, id)
 sim.redraw_borders()
 sim.log_event(c.owner, "%s spreads across a new tile   ·   %d in its centre" % [c.name, cores(c).size()])

## Megalopolis: a neighbour close enough that the two built-up areas already meet.
static func partner(sim, c):
 var f = sim.players[c.owner]
 if not sim.has("Steel", f) or sim.stage(c) < 5 or c.get("merged", []).size() >= 4: return null
 for b in sim.towns(c.owner):
  if b != c and b.pop <= c.pop and sim.stage(b) >= 3 and sprawl_touches(sim, c, b): return b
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

## Ecumenopolis: one city around the whole planet. Every people must already stand with you.
const PLANET_CITY = {"tech": "Megastructural Engineering", "prod": 150}
static func planet_check(sim, c):
 var f = sim.players[c.owner]
 if not sim.has(PLANET_CITY.tech, f): return "Requires " + PLANET_CITY.tech
 if sim.stage(c) < 6: return "Requires a megalopolis"
 for other in sim.players:
  if other.id != f.id and sim.towns(other.id) and other.id not in f.allies and other.get("overlord", -1) != f.id: return "%s must be your ally or vassal" % sim.CIVS[other.civ][0]
 if sim.income(c)[1] < PLANET_CITY.prod: return "Needs %d industry a turn" % PLANET_CITY.prod
 return ""

static func form_planet_city(sim, c):
 var why = planet_check(sim, c)
 if why: return why
 for b in sim.cities.duplicate():
  if b != c: absorb(sim, c, b)
 c.planetary = true
 sim.log_event(c.owner, "%s now covers the planet   ·   an ecumenopolis" % c.name)
 for other in sim.players: if other.id != c.owner: sim.log_event(other.id, "Your cities joined the ecumenopolis of %s" % c.name)
 return ""
