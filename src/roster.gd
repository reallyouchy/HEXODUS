extends RefCounted
## The second roster's ways of living, as data. Yields are [food 0, industry 1, scholarship 2, gold 3,
## influence 4], amount, what is counted, and an optional list or cap.
const Works = preload("res://src/works.gd")
const Planet = preload("res://src/planet.gd")
const ARTS = ["Theater", "Museum", "Playhouse", "Hermitage", "Odeon", "Salon", "Monument"]
const PERKS = {
 9: {"price": ["shot", 0.75], "att": [1.15, "shot", 0, "massed volleys"], "yield": [[1, 1, "built", 0, 8]]},
 19: {"price": ["army", 0.9], "att": [1.2, "home", 0, "home ground"], "def": [1.2, "home"], "yield": [[3, 2, "flat"], [4, 1, "flat"]]},
 20: {"price": ["mounted", 0.8], "att": [1.15, "mounted", 0, "paladin charge"], "yield": [[2, 2, "scholar"], [4, 3, "faith"]]},
 21: {"def": [1.25, "city"], "yield": [[3, 3, "faith"], [2, 2, "faith"]], "win": {"renown": 12}},
 22: {"price": ["siege", 0.75], "wonder": 0.85, "att": [1.25, "storm", 0, "great bombards"], "yield": [[3, 3, "coast"]]},
 23: {"price": ["mounted", 0.8], "yield": [[4, 1, "friends", 0, 4], [3, 1, "friends", 0, 4]]},
 24: {"moves": ["land", 1], "att": [1.15, "rough", 0, "over the Andes"], "win": {"renown": 12}},
 25: {"housing": 2, "yield": [[3, 1, "bio", ["Forest", "Taiga", "Tundra"]], [4, 3, "arts"]]},
 26: {"att": [1.3, "wounded", 0, "fury of the wronged"], "yield": [[1, 1, "bio", ["Forest"]]], "sack": 40},
 27: {"yield": [[2, 2, "scholar"], [4, 1, "scholar"], [0, 1, "riverfarm"]]},
 28: {"price": ["sea", 0.8], "moves": ["sea", 1], "yield": [[3, 1, "towns", 0, 6]]},
 29: {"def": [1.3, "woods"], "yield": [[0, 1, "bio", ["Forest"]], [1, 1, "bio", ["Forest"]], [4, 3, "peace"]]},
 30: {"att": [1.2, "larger", 0, "war of the small"], "yield": [[3, 3, "route"], [0, 1, "bio", ["Savannah"]]]},
 31: {"wonder": 0.85, "def": [1.15, "city"], "yield": [[4, 3, "faith"], [3, 2, "faith"], [2, 2, "faith"]]},
 32: {"price": ["army", 0.9], "xp": 1, "att": [1.2, "massed", 0, "oblique order"], "yield": [[2, 1, "scholar"]]},
 33: {"moves": ["sea", 1], "att": [1.15, "heretic", 0, "reconquista"], "yield": [[3, 4, "faith"], [4, 2, "faith"]]},
 34: {"yield": [[3, 2, "route"], [2, 1, "route", 0, 4], [2, 2, "scholar"], [2, 2, "river"]]},
 35: {"price": ["melee", 0.8], "yield": [[1, 1, "towns", 0, 6]], "sack": 40},
 36: {"price": ["siege", 0.8], "att": [1.2, "siege", 0, "breakers of walls"], "yield": [[2, 3, "library"]], "win": {"gold": 8}},
 37: {"def": [1.3, "city"], "att": [1.15, "beside", 0, "with Enkidu"], "yield": [[1, 1, "bio", ["Forest"]], [0, 1, "rivertile"]]},
 38: {"wonder": 0.8, "yield": [[4, 3, "wonder"], [4, 2, "named", ["Garden", "Temple", "City walls"]]]},
 39: {"housing": 3, "yield": [[0, 1, "wet"], [4, 4, "named", ["Temple", "Sacred site"]]]},
 40: {"moves": ["sea", 2], "yield": [[0, 1, "water"], [4, 1, "wild"]]},
 41: {"yield": [[2, 2, "peace"], [4, 2, "peace"], [3, 2, "named", ["Courthouse", "Market", "Library", "Edubba"]]]},
 42: {"wonder": 0.8, "att": [1.2, "mounted", 0, "thunder of Kadesh"], "yield": [[1, 1, "bio", ["Desert"]]]},
 43: {"price": ["sea", 0.85], "yield": [[4, 2, "arts"], [4, 2, "scholar"], [3, 2, "coast"], [2, 1, "coast"]]},
 44: {"price": ["melee", 0.85], "xp": 2, "att": [1.15, "melee", 0, "Spartan drill"], "def": [1.25, "hills"]},
 45: {"wonder": 0.75, "walls": 1, "yield": [[1, 1, "built", 0, 6], [1, 1, "improved", ["Mine", "Quarry"]]]},
 46: {"moves": ["land", 1], "att": [1.15, "beside", 0, "veni, vidi, vici"], "sack": 60},
 47: {"yield": [[3, 2, "route"], [4, 1, "route", 0, 4], [4, 3, "faith"], [0, 1, "kind", ["Hills"]]]},
 48: {"price": ["sea", 0.8], "settlers": 0.8, "yield": [[3, 4, "coast"], [0, 1, "coast"]]},
 49: {"yield": [[2, 2, "scholar"], [4, 2, "arts"], [3, 1, "bio", ["Jungle"]], [2, 2, "peace"]]},
 50: {"price": ["mounted", 0.7], "att": [1.2, "mounted", 0, "scourge of God"], "win": {"gold": 10}, "sack": 30},
 51: {"price": ["sea", 0.8], "moves": ["sea", 2], "yield": [[3, 3, "route"], [2, 2, "named", ["Harbor", "Lighthouse"]]]},
 52: {"def": [1.2, "city"], "yield": [[0, 2, "marsh"], [3, 1, "marsh"], [3, 1, "route"]]},
 53: {"att": [1.25, "larger", 0, "David and Goliath"], "def": [1.2, "hills"], "yield": [[4, 3, "faith"], [2, 2, "faith"]]},
 54: {"price": ["mounted", 0.75], "att": [1.25, "mounted", 0, "lords of the plains"], "win": {"gold": 8}, "yield": [[3, 2, "improved", ["Pasture"]], [0, 1, "improved", ["Pasture"]]]},
 55: {"price": ["army", 0.85], "att": [1.15, "larger", 0, "a new birth of freedom"], "yield": [[1, 1, "built", 0, 6], [4, 2, "flat"]]},
 56: {"wonder": 0.9, "yield": [[3, 2, "route"], [4, 1, "route", 0, 4], [3, 1, "towns", 0, 6]]},
 57: {"price": ["mounted", 0.8], "att": [1.25, "storm", 0, "the iron limper"], "sack": 60, "yield": [[4, 3, "wonder"]]},
 58: {"def": [1.15, "city"], "yield": [[4, 1, "friends", 0, 4], [2, 1, "friends", 0, 4], [2, 2, "scholar"]]},
 59: {"att": [1.15, "beside", 0, "the digvijaya"], "win": {"renown": 12}, "yield": [[2, 2, "scholar"], [3, 2, "faith"]]},
 60: {"price": ["sea", 0.8], "moves": ["sea", 1], "yield": [[4, 3, "named", ["Temple", "Sacred site"]], [3, 2, "named", ["Temple", "Sacred site"]], [0, 1, "riverfarm"]]},
 61: {"def": [1.3, "hills"], "yield": [[3, 1, "kind", ["Hills"]], [4, 3, "faith"], [2, 2, "faith"]]},
 62: {"settlers": 0.8, "def": [1.2, "city"], "yield": [[0, 1, "bio", ["Grassland"]], [3, 2, "named", ["Market", "Courthouse", "City walls"]]]},
 63: {"att": [1.15, "mounted", 0, "lancers of the Niger"], "yield": [[3, 3, "route"], [3, 1, "rivertile"], [2, 2, "scholar"]]},
 64: {"price": ["siege", 0.8], "xp": 1, "att": [1.2, "shot", 0, "the salvo"], "yield": [[1, 2, "improved", ["Mine"]]]},
 65: {"moves": ["sea", 1], "att": [1.15, "melee", 0, "housecarls"], "sack": 40, "yield": [[3, 2, "coast"], [4, 2, "coast"]]},
 66: {"price": ["mounted", 0.75], "yield": [[4, 1, "friends", 0, 4], [3, 1, "friends", 0, 4], [0, 1, "wet"], [0, 1, "rivertile"]]},
 67: {"price": ["mounted", 0.85], "yield": [[4, 3, "faith"], [1, 2, "faith"], [4, 1, "towns", 0, 5]]},
 68: {"att": [1.2, "mounted", 0, "the feigned flight"], "yield": [[3, 3, "faith"], [4, 2, "faith"], [0, 1, "bio", ["Grassland"]]]},
 69: {"price": ["mounted", 0.85], "sack": 60, "yield": [[3, 2, "named", ["City walls", "Courthouse", "Motte and bailey"]], [4, 2, "named", ["City walls", "Courthouse", "Motte and bailey"]]]},
 70: {"att": [1.2, "shot", 0, "the marksmen of Tondibi"], "win": {"gold": 8}, "yield": [[3, 3, "route"], [3, 1, "bio", ["Desert"]]]}
}

static func group(sim, k, which):
 if not sim.UNITS.has(k): return false
 var row = sim.UNITS[k]
 var arm = sim.Warfare.arm(k)
 match which:
  "army": return row[7] in ["Land", "Siege"] and row[2] > 0
  "land": return row[7] == "Land" or row[7] == "Siege"
  "sea": return row[7] == "Sea"
  "siege": return row[7] == "Siege"
  "mounted": return "cavalry" in arm and not "Anti" in arm and not "Mechan" in row[0] and row[6] != "Armor"
  "melee": return arm in ["Land melee", "Anti-cavalry"] and row[5] not in ["Steel", "Aluminium"]
  "shot": return arm in ["Land ranged", "Siege"]
 return false

static func moves(f, k, domain):
 var m = PERKS.get(f.civ, {}).get("moves", [])
 if m.is_empty(): return 0
 return m[1] if (domain == "Sea") == (m[0] == "sea") and domain in ["Sea", "Land", "Siege"] else 0

static func price(sim, f, k):
 var perk = PERKS.get(f.civ, {})
 var out = 1.0
 if perk.has("price") and group(sim, k, perk.price[0]): out *= perk.price[1]
 if perk.has("wonder") and (k in sim.WONDERS or (perk.has("walls") and k == "City walls")): out *= perk.wonder
 if perk.has("settlers") and k == "Settler": out *= perk.settlers
 return out

static func income(sim, c, worked, coastal, v):
 var f = sim.players[c.owner]
 for y in PERKS.get(f.civ, {}).get("yield", []):
  var want = y[3] if y.size() > 3 and y[3] is Array else []
  var n = 0
  match y[2]:
   "flat": n = 1
   "coast": n = int(coastal)
   "river": n = int(sim.world.tiles[c.at].river >= 0)
   "faith": n = int(sim.faithful(c))
   "peace": n = int(f.war.is_empty())
   "friends": n = sim.players.filter(func(o): return o.id != f.id and not f.war.has(o.id) and sim.towns(o.id).size() > 0).size()
   "route": n = f.routes.size()
   "towns": n = sim.towns(f.id).size() - 1
   "built": n = c.built.size()
   "wonder": n = c.built.filter(func(b): return b in sim.WONDERS).size()
   "arts": n = c.built.filter(func(b): return b in ARTS or b in sim.WONDERS).size()
   "scholar": n = c.built.filter(func(b): return b in sim.Civics.SCHOLARLY).size()
   "library": n = c.built.filter(func(b): return b in ["Library", "Royal library", "University"]).size()
   "named": n = c.built.filter(func(b): return b in want).size()
   _:
    for i in worked: n += int(ground(sim.world.tiles[i], y[2], want))
  if y.size() > 4: n = mini(n, y[4])
  v[y[0]] += y[1] * n

static func ground(t, test, want):
 match test:
  "bio": return t.bio in want and not t.water
  "kind": return t.kind in want
  "improved": return t.improvement in want
  "water": return t.water
  "wild": return t.bio in Planet.WOODS and not t.water and t.improvement == ""
  "rivertile": return t.river >= 0
  "riverfarm": return t.river >= 0 and t.improvement == "Farm"
  "wet": return t.kind == "Lake" or t.bio in Planet.WETLANDS or t.river >= 0
  "marsh": return t.kind == "Lake" or t.bio in Planet.WETLANDS or t.get("floodplain", false)
 return false

static func battle(sim, u, target, is_city, close):
 var out = [1.0, 1.0, ""]
 var here = sim.world.tiles[target.at]
 var perk = PERKS.get(sim.Civics.civ(sim, u.owner), {})
 if perk.has("att"):
  var a = perk.att
  var on = false
  match a[1]:
   "home": on = here.owner == u.owner
   "storm": on = is_city and group(sim, u.kind, "siege")
   "rough": on = here.kind in ["Hills", "Mountains"] or here.bio == "Jungle"
   "wounded": on = u.hp < 100
   "massed": on = close > 1
   "beside": on = close > 0
   "larger": on = target.owner >= 0 and target.owner < sim.players.size() and sim.towns(target.owner).size() > sim.towns(u.owner).size()
   "heretic": on = target.owner >= 0 and target.owner < sim.players.size() and sim.players[target.owner].get("faith", "") != sim.players[u.owner].get("faith", "")
   _: on = group(sim, u.kind, a[1])
  if on:
   out[0] = 1.0 + (a[0] - 1.0) * (1.0 - u.hp / 100.0) if a[1] == "wounded" else a[0]
   out[2] = "%s +%d%%" % [a[3], roundi((out[0] - 1.0) * 100.0)]
 var guard = PERKS.get(sim.Civics.civ(sim, target.owner), {}).get("def", [])
 if guard:
  var on = {"city": is_city, "home": here.owner == target.owner, "woods": here.bio in Works.WOODED, "hills": here.kind == "Hills"}[guard[1]]
  if on: out[1] = guard[0]
 return out

static func victory(sim, u, _target, is_city):
 var f = sim.players[u.owner]
 var perk = PERKS.get(f.civ, {})
 var won = perk.get("win", {})
 if won.has("renown"): sim.honor(f, won.renown)
 if won.has("gold"): f.stock.Gold = f.stock.get("Gold", 0) + won.gold
 if is_city and perk.has("sack"):
  sim.honor(f, perk.sack)
  f.stock.Gold = f.stock.get("Gold", 0) + 20
