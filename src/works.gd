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
"Furs": ["Animal", 0, 0, 1, 0, 0, "Hunting lodge", true], "Meat": ["Animal", 0, 0, 0, 0, 0, "Hunting lodge", false],
"Fish": ["Animal", 0, 0, 0, 0, 0, "Fishing boats", false], "Whales": ["Animal", 1, 1, 2, 0, 0, "Fishing boats", true], "Pearls": ["Animal", 0, 0, 3, 0, 1, "Fishing boats", true],
"Wood": ["Material", 0, 1, 0, 0, 0, "Lumber mill", false], "Stone": ["Material", 0, 1, 0, 0, 0, "Quarry", false], "Marble": ["Material", 0, 1, 0, 0, 2, "Quarry", true],
"Salt": ["Material", 1, 0, 2, 0, 0, "Mine", true], "Copper": ["Material", 0, 1, 0, 0, 0, "Mine", false],
"Tin": ["Material", 0, 1, 0, 0, 0, "Mine", false], "Iron": ["Material", 0, 2, 0, 0, 0, "Mine", false], "Coal": ["Material", 0, 2, 0, 0, 0, "Mine", false],
"Gold": ["Material", 0, 0, 3, 0, 0, "Mine", true], "Silver": ["Material", 0, 0, 3, 0, 0, "Mine", true], "Gems": ["Material", 0, 0, 3, 0, 1, "Mine", true],
"Oil": ["Material", 0, 2, 1, 0, 0, "Oil well", false], "Uranium": ["Material", 0, 1, 0, 2, 0, "Mine", false],
"Aluminium": ["Material", 0, 2, 0, 0, 0, "Mine", false], "Diamonds": ["Material", 0, 0, 4, 0, 1, "Mine", true], "Tea": ["Plant", 0, 0, 2, 0, 1, "Plantation", true], "Cocoa": ["Plant", 1, 0, 2, 0, 1, "Plantation", true]}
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
"Hunting lodge": {"tech": "Agriculture", "note": "+1 food and +2 gold where game runs", "kinds": ["Plains", "Hills"], "any": {"res": ["Furs", "Meat"], "bios": ["Taiga", "Forest", "Tundra"]}, "food": 1, "gold": 2},
"Plantation": {"tech": "Calendar", "note": "+3 gold from orchards, vines and cash crops", "kinds": ["Plains", "Hills"], "res": ["Grapes", "Cotton", "Sugar", "Spices", "Coffee", "Dates"], "gold": 3, "food": 1},
"Mine": {"tech": "Masonry", "note": "+1 mined resource and +2 industry", "kinds": ["Hills", "Plains"], "any": {"res": ["Copper", "Tin", "Iron", "Coal", "Gold", "Silver", "Gems", "Salt", "Uranium", "Aluminium"], "kinds": ["Hills"]}, "prod": 2},
"Quarry": {"tech": "Masonry", "note": "+1 stone and +2 industry from cut rock", "kinds": ["Hills", "Plains"], "any": {"res": ["Stone", "Marble"], "kinds": ["Hills"]}, "prod": 2, "stock": "Stone"},
"Lumber mill": {"tech": "Construction", "note": "+1 wood and +2 industry. Keeps the forest standing", "kinds": ["Hills", "Plains"], "bios": WOODED, "prod": 2, "stock": "Wood"},
"Fishing boats": {"tech": "Fishing", "note": "+2 food from the sea", "water": true, "res": ["Fish", "Whales", "Pearls"], "food": 2, "gold": 1},
"Windmill": {"tech": "Machines", "note": "+2 food and +2 industry on open, windy ground", "kinds": ["Hills", "Plains"], "any": {"near": ["coast"], "kinds": ["Hills"], "bios": ["Grassland"]}, "not_bios": WOODED + FROZEN, "food": 2, "prod": 2},
"Moai": {"tech": "Sculpture", "note": "+3 influence and +1 scholarship. Stone faces that watch over a coast", "kinds": ["Plains", "Hills"], "near": ["coast"], "cult": 3, "lore": 1},
"Mulberry grove": {"tech": "Agriculture", "note": "+3 gold and +1 influence from silk", "kinds": ["Plains", "Hills"], "not_bios": ["Ice", "Tundra", "Desert"], "gold": 3, "cult": 1},
"Canal garden": {"tech": "Agriculture", "note": "+4 food from ditches that carry the river inland", "kinds": ["Plains"], "near": ["river"], "food": 4},
"Reef islet": {"tech": "Fishing", "note": "+3 food, +1 industry and +1 gold. Basalt islets raised on the shallows", "water": true, "near": ["coast"], "food": 3, "prod": 1, "gold": 1},
"Pearl bank": {"tech": "Fishing", "note": "+4 gold and +1 influence from divers' boats over the oyster beds", "water": true, "near": ["coast"], "gold": 4, "cult": 1},
"Tin dredge": {"tech": "Metallurgy", "note": "+3 industry and +2 gold from river gravel", "kinds": ["Plains", "Hills"], "near": ["river"], "prod": 3, "gold": 2},
"Platform mound": {"tech": "Construction", "note": "+2 influence, +1 food and +1 gold on open ground", "kinds": ["Plains"], "not_bios": WOODED + FROZEN, "food": 1, "gold": 1, "cult": 2},
"Fort": {"tech": "Construction", "note": "+50% defense for a garrison, and +1 sight", "kinds": ["Hills", "Plains"], "cost": {"Stone": 1}},
"Oil well": {"tech": "Mechanization", "note": "+1 oil and +3 industry", "kinds": ["Plains", "Hills"], "res": ["Oil"], "prod": 3, "stock": "Oil"},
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
"Oracle of Delphi": {"kinds": ["Hills", "Plains"], "near": ["mountain", "hill"], "not_bios": ["Ice", "Tundra", "Jungle", "Swamp", "Marsh"], "text": "open land under hills or mountains"},
"Temple of Solomon": {"kinds": ["Hills", "Plains"], "near": ["hill"], "bios": ["Grassland", "Savannah", "Desert"], "text": "a dry hill or the land beside it"},
"Church of the Holy Sepulchre": {"kinds": ["Plains", "Hills"], "city": 1.6, "with": ["Temple"], "faith": true, "not_bios": ["Ice", "Tundra", "Jungle", "Swamp", "Marsh"], "text": "firm ground beside the city"},
"Great Mosque of Djenné": {"kinds": ["Plains"], "bios": ["Desert", "Savannah", "Grassland"], "near": ["bank", "fresh"], "warm": 0.5, "faith": true, "text": "warm open plains near fresh water"},
"Great Mosque of Samarra": {"kinds": ["Plains"], "bios": ["Desert", "Savannah"], "faith": true, "text": "dry plains"},
"Mahabodhi Temple": {"kinds": ["Plains"], "near": ["wood", "fresh"], "warm": 0.5, "faith": true, "text": "warm plains near woods or fresh water"},
"Varanasi ghats": {"kinds": ["Plains", "Hills"], "near": ["bank"], "not_bios": ["Ice", "Tundra", "Taiga"], "text": "the bank of a river in mild country"},
"Ise Grand Shrine": {"kinds": ["Plains", "Hills"], "near": ["wood"], "not_bios": ["Ice", "Desert", "Savannah"], "text": "woodland or the land beside it"},
"Harmandir Sahib": {"kinds": ["Plains"], "near": ["fresh"], "not_bios": ["Ice", "Tundra", "Taiga"], "faith": true, "text": "plains near fresh water"},
"Fire Temple of Yazd": {"kinds": ["Plains", "Hills"], "bios": ["Desert", "Savannah"], "text": "desert or savannah"},
"Temple of Heaven": {"kinds": ["Plains"], "city": 1.6, "bios": ["Grassland", "Forest", "Savannah"], "text": "green plains beside the city"},
"Borobudur": {"kinds": ["Plains", "Hills"], "near": ["volcano", "hill", "wood"], "warm": 0.55, "not_bios": ["Desert"], "text": "warm green land near hills, woods or a volcano"},
"Shwedagon Pagoda": {"kinds": ["Plains", "Hills"], "near": ["fresh", "coast", "hill"], "warm": 0.55, "not_bios": ["Desert"], "faith": true, "text": "a warm green hill, or land near water"},
"Karnak": {"kinds": ["Plains"], "near": ["bank"], "bios": ["Desert", "Savannah", "Grassland"], "warm": 0.45, "text": "warm open plains beside a river"},
"Newgrange": {"kinds": ["Plains", "Hills"], "bios": ["Grassland", "Forest"], "text": "grassland or forest"},
"Lalibela": {"kinds": ["Hills"], "not_bios": ["Ice", "Tundra", "Taiga"], "text": "a hill in mild country"},
"Teotihuacan": {"kinds": ["Plains"], "bios": ["Savannah", "Grassland", "Desert"], "text": "open plains without woods"},
"Uppsala temple": {"kinds": ["Plains", "Hills"], "any": {"bios": ["Taiga", "Tundra"], "near": ["wood"]}, "cool": 0.6, "not_bios": ["Jungle", "Desert"], "text": "cool northern woods or the land beside them"},
"Mount Athos": {"kinds": ["Plains", "Hills", "Mountains"], "steep": true, "near": ["coast"], "faith": true, "not_bios": ["Ice", "Tundra"], "text": "a mild coast"},
"Ellora Caves": {"kinds": ["Hills"], "not_bios": ["Ice", "Tundra", "Taiga"], "text": "a hill in mild country"},
"Taputapuātea": {"kinds": ["Plains", "Hills"], "near": ["coast"], "warm": 0.5, "text": "a warm coast"},
"Stonehenge": {"kinds": ["Plains"], "bios": ["Grassland"], "with": ["Sacred site"], "text": "open grassland"},
"Pyramids": {"kinds": ["Plains"], "bios": ["Desert"], "text": "desert plains"},
"Hanging Gardens": {"kinds": ["Plains"], "near": ["bank"], "bios": ["Desert", "Savannah", "Grassland"], "text": "open plains beside a river"},
"Great Library": {"kinds": ["Plains"], "near": ["coast", "fresh"], "city": 1.6, "with": ["Library"], "text": "plains beside the city and near water"},
"Colossus": {"not_bios": ["Ice", "Tundra", "Taiga"], "water": true, "isle": true, "city": 2.6, "with": ["Harbor"], "text": "shallow water off the shore near the city"},
"Great Lighthouse": {"not_bios": ["Ice", "Tundra", "Taiga"], "water": true, "isle": true, "with": ["Harbor"], "text": "shallow water just off the shore"},
"Petra": {"steep": true, "kinds": ["Hills", "Mountains"], "bios": ["Desert"], "text": "desert hills or mountains"},
"Parthenon": {"bios": ["Grassland", "Savannah", "Forest", "Desert"], "text": "open country. The rock of its acropolis is raised within the city"},
"Colosseum": {"kinds": ["Plains"], "city": 1.6, "with": ["Barracks"], "bios": ["Grassland", "Savannah", "Forest", "Desert"], "text": "dry plains beside the city"},
"Great Wall": {"kinds": ["Hills", "Plains"], "any": {"kinds": ["Hills"], "near": ["mountain"]}, "with": ["City walls"], "text": "hills, or plains under a mountain"},
"Machu Picchu": {"steep": true, "kinds": ["Mountains", "Hills"], "any": {"kinds": ["Mountains"], "near": ["mountain"]}, "not_bios": ["Ice", "Tundra", "Desert"], "text": "a green mountain, or hills beside one"},
"Chichen Itza": {"kinds": ["Plains"], "bios": ["Jungle"], "warm": 0.62, "text": "level jungle"},
"Potala Palace": {"steep": true, "kinds": ["Mountains", "Hills"], "any": {"kinds": ["Mountains"], "near": ["mountain"]}, "not_bios": ["Jungle", "Ice", "Desert", "Savannah"], "with": ["Temple"], "text": "high ground among mountains"},
"Neuschwanstein": {"steep": true, "kinds": ["Hills", "Mountains"], "bios": ["Forest", "Taiga", "Grassland"], "near": ["wood"], "text": "wooded hills or mountains"},
"Hagia Sophia": {"faith": true, "not_bios": ["Ice", "Tundra"], "kinds": ["Plains", "Hills"], "near": ["coast", "fresh"], "city": 1.6, "with": ["Temple"], "text": "land beside the city and beside water"},
"Angkor Wat": {"kinds": ["Plains"], "bios": ["Jungle", "Swamp", "Marsh"], "near": ["fresh", "wood"], "warm": 0.68, "with": ["Temple"], "text": "wet tropical plains"},
"Forbidden City": {"kinds": ["Plains"], "city": 1.6, "capital": true, "bios": ["Grassland", "Forest"], "text": "temperate plains beside the capital"},
"Taj Mahal": {"kinds": ["Plains"], "near": ["bank"], "not_bios": ["Tundra", "Ice", "Taiga"], "text": "warm plains beside a river"},
"Eiffel Tower": {"kinds": ["Plains"], "bios": ["Grassland", "Forest", "Savannah"], "city": 1.6, "with": ["Factory"], "text": "green plains beside the city"},
"Statue of Liberty": {"not_bios": ["Ice", "Desert"], "water": true, "isle": true, "city": 2.6, "with": ["Harbor"], "text": "shallow water off the shore near the city"},
"Hoover Dam": {"kinds": ["Hills", "Plains"], "bios": ["Desert", "Savannah"], "near": ["river"], "any": {"kinds": ["Hills"], "near": ["mountain", "hill"]}, "text": "a river through dry hills"},
"Apollo Program": {"kinds": ["Plains"], "near": ["coast"], "warm": 0.75, "with": ["Spaceport"], "text": "a level coast"},
"Temple of Artemis": {"kinds": ["Plains"], "near": ["coast", "fresh"], "bios": ["Grassland", "Savannah", "Forest", "Marsh"], "text": "green plains near water"},
"Statue of Zeus": {"kinds": ["Plains"], "bios": ["Grassland", "Forest", "Savannah"], "near": ["wood", "bank"], "text": "green plains beside woods or a river"},
"Mausoleum at Halicarnassus": {"kinds": ["Plains", "Hills"], "near": ["coast"], "city": 2.6, "not_bios": ["Ice", "Tundra", "Taiga", "Jungle", "Swamp"], "text": "a mild coast near the city"},
"Abu Simbel": {"steep": true, "kinds": ["Hills", "Mountains"], "bios": ["Desert", "Savannah"], "text": "desert or savannah hills"},
"Terracotta Army": {"kinds": ["Plains"], "bios": ["Grassland", "Savannah", "Forest"], "near": ["hill", "mountain"], "with": ["Barracks"], "text": "plains under hills or mountains"},
"Pantheon": {"kinds": ["Plains"], "city": 1.6, "with": ["Temple"], "bios": ["Grassland", "Savannah", "Forest", "Desert"], "text": "dry plains beside the city"},
"Tikal": {"kinds": ["Plains", "Hills"], "bios": ["Jungle"], "warm": 0.6, "text": "deep jungle"},
"Prambanan": {"kinds": ["Plains"], "warm": 0.55, "near": ["volcano", "hill", "bank", "wood"], "not_bios": ["Desert"], "with": ["Temple"], "text": "warm green plains near hills, woods or a river"},
"Angkor Thom": {"kinds": ["Plains"], "bios": ["Jungle", "Swamp", "Marsh"], "warm": 0.6, "with": ["City walls"], "text": "wet tropical plains"},
"Bagan": {"kinds": ["Plains"], "bios": ["Savannah", "Grassland"], "warm": 0.55, "faith": true, "text": "warm dry plains"},
"Mont-Saint-Michel": {"water": true, "isle": true, "cool": 0.75, "faith": true, "not_bios": ["Ice", "Desert", "Jungle"], "text": "shallow tidal water off a cool, green coast"},
"Alhambra": {"steep": true, "kinds": ["Hills"], "near": ["mountain", "hill"], "bios": ["Grassland", "Savannah", "Forest", "Desert"], "city": 2.6, "text": "a hill near the city"},
"Notre-Dame": {"kinds": ["Plains"], "near": ["bank", "fresh"], "city": 1.6, "with": ["Temple"], "faith": true, "not_bios": ["Ice", "Desert"], "text": "plains beside the city and beside fresh water"},
"Leaning Tower of Pisa": {"kinds": ["Plains"], "near": ["bank", "coast", "fresh"], "city": 2.6, "not_bios": ["Ice", "Tundra", "Desert"], "with": ["Market"], "text": "soft plains near water and the city"},
"Himeji Castle": {"steep": true, "kinds": ["Hills"], "bios": ["Grassland", "Forest", "Taiga"], "with": ["Barracks"], "text": "a green hill"},
"Saint Basil's Cathedral": {"kinds": ["Plains"], "city": 1.6, "cool": 0.72, "with": ["City walls"], "faith": true, "not_bios": ["Desert", "Jungle"], "text": "cool plains beside the city"},
"Meenakshi Temple": {"kinds": ["Plains"], "warm": 0.6, "city": 2.6, "with": ["Temple"], "faith": true, "text": "warm plains near the city"},
"Sagrada Família": {"kinds": ["Plains"], "city": 1.6, "near": ["coast", "fresh"], "with": ["Temple"], "faith": true, "not_bios": ["Ice", "Tundra"], "text": "plains beside the city and beside water"},
"Christ the Redeemer": {"steep": true, "kinds": ["Hills", "Mountains"], "near": ["coast"], "warm": 0.5, "faith": true, "text": "a warm hill or mountain over the sea"},
"Las Vegas Strip": {"kinds": ["Plains"], "bios": ["Desert"], "with": ["Broadcast tower"], "text": "desert plains"},
"Sydney Opera House": {"water": true, "isle": true, "city": 2.6, "with": ["Theater"], "not_bios": ["Ice", "Tundra"], "text": "shallow water beside a mild shore near the city"},
"Burj Khalifa": {"kinds": ["Plains"], "bios": ["Desert", "Savannah"], "near": ["coast", "fresh"], "with": ["Stock exchange"], "text": "dry plains near water"}}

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
  # One to each centre tile, and only where the country round the city is right for it.
  if not sim.world.patch(c.at, 1).any(func(i): return i == c.at and rule.get("bios", []).has(sim.world.tiles[i].bio) and not rule.has("near") and not rule.has("warm") and not rule.has("cool") or suits(sim, i, rule) == ""): return out
  var full = {}
  for q in HEART: if q != k and c.get("sites", {}).has(q) and (q in c.built or q == c.job or q in c.get("queue", [])): full[c.sites[q]] = true
  return cores(c).filter(func(i): return not full.has(i) and not sim.world.tiles[i].water)
 var taken = sim.reserved(c.owner)
 for id in sim.territory(c):
  var t = sim.world.tiles[id]
  if id == c.at or sim.city_at(id) or t.has("urban") or t.get("wonder", "") or t.get("building", "") or t.has("natural_id") and t.natural_id != 0: continue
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
  if t.water or t.get("wonder", "") or t.get("building", "") or t.has("urban") or taken.has(id) and taken[id] != k: continue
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
