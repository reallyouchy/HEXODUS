extends RefCounted
const Planet = preload("res://src/planet.gd")
const Calendar = preload("res://src/almanac.gd")


const DATA = {
 "birth_diet": 5.0, "birth_care": 3.0, "birth_water": 2.0, "birth_crowd": 5.0, "urban_scale": 16.0,
 "min_birth": 6.0, "min_death": 4.0, "health": 11.0, "hunger": 32.0, "famine": 20.0, "min_people": 0.1,
 "irrigation": 0.55, "soil_base": 0.45, "rain_base": 0.14, "winter_crop": 0.2,
 "farm": 6.0, "wild_crop": 3.4, "arid": 0.16, "seed_stock": 0.04, "min_soil": 0.05,
 "price_floor": 0.45, "price_ceiling": 2.5, "mud_rain": 0.45, "exhaustion": 60.0, "strain": 0.005,
 "mobilize": 30, "war_interval": 6, "rest": 12.0, "garrison": 8,
 "birth": 46.0, "death": 32.0, "education": 0.2, "urban": 10.0, "medicine": 12.0,
 "crowd": 22.0, "water": 4.0, "cohort": 2.2, "ration": 2.0, "reserve": 4.0,
 "warm": 0.26, "lapse": 0.12, "rotation_cycle": 3, "intensive_gain": 0.32, "intensive_cost": 2.5,
 "depletion": 0.014, "fallow": 0.021, "rotation": 0.015,
 "game": 0.13, "fish": 0.21, "catch": 0.17, "canopy": 0.055, "erosion": 0.12, "flood": 0.009,
 "travel": {"Sea": 1, "River": 2, "Road": 5, "Land": 20}, "freight_scale": 0.018,
 "price": {"Food": 2, "Wood": 3, "Stone": 3, "Metals": 8, "Fuel": 9, "Goods": 12},
 "basket": {"Food": ["Food"], "Wood": ["Wood"], "Stone": ["Stone", "Clay"], "Metals": ["Copper", "Iron", "Tin", "Steel", "Bronze"], "Fuel": ["Coal", "Oil", "Fuel"], "Goods": ["Tools", "Machinery", "Components", "Electronics"]},
 "reserve_gold": 195, "patronage": 0.32, "culture_cost": 12,
 "building": 0.15, "unit": 0.5, "wage": 0.4, "supply": 4, "reach": 12, "loss": 5, "winter": 5, "mud": 3,
 "faith_share": 0.6, "faith_peoples": 2, "tourism": 2200, "cultural_share": 0.55, "wealth": 530, "economic_share": 0.42, "first_claim": 148,
 "wear": 0.8, "recover": 2.0, "advantage": 1.55, "invasion": 13.0, "bonus": 0.09
}

static func fresh(sim, c):
 var t = sim.world.tiles[c.at]
 return t.river >= 0 or t.get("oasis", false) or t.adj.any(func(i): return sim.world.tiles[i].river == c.at or sim.world.tiles[i].kind == "Lake")

static func rates(sim, c, net):
 var f = sim.players[c.owner]
 var crowd = maxf(0.0, float(c.pop) / sim.housing(c) - 1.0)
 var water = float(fresh(sim, c))
 var diet = clampf(net / (DATA.ration * c.pop), -1.0, 1.0)
 var care = sim.health(c) * 0.01
 var sanitation = 0.5 * int("Engineering" in f.tech) + 0.5 * int("Medicine" in f.tech)
 var urban = minf(1.0, c.pop / DATA.urban_scale)
 var births = DATA.birth + diet * DATA.birth_diet + care * DATA.birth_care + water * DATA.birth_water - sim.society.education(sim, c) * DATA.education - urban * DATA.urban - crowd * DATA.birth_crowd
 var deaths = DATA.death + DATA.crowd * crowd - care * DATA.health - DATA.medicine * sanitation - water * DATA.water - minf(0.0, diet) * DATA.hunger
 return [maxf(DATA.min_birth, births), maxf(DATA.min_death, deaths)]

static func demographics(sim, c, net):
 var v = rates(sim, c, net)
 c.births = v[0]
 c.deaths = v[1]

 var people = c.get("people", float(c.pop)) + c.pop - c.get("census", c.pop)
 if c.food < 0: c.deaths += DATA.famine
 c.people = maxf(DATA.min_people, people * (1.0 + (c.births - c.deaths) * DATA.cohort / 1000.0))
 c.pop = maxi(1, roundi(c.people))
 c.census = c.pop
 c.food = clampf(c.food, 0.0, DATA.reserve * c.pop)
 for aspect in [c.culture, c.faith]:
  var excess = aspect.values().reduce(func(a, b): return a + b, 0) - c.pop
  for id in aspect:
   if excess <= 0: break
   var n = mini(excess, aspect[id])
   aspect[id] -= n
   excess -= n

static func warm_days(t):
 if not t.has("warm_days"):
  var days = 0
  for phase in Calendar.YEAR:
   if Calendar.heat(phase + 1, t) - DATA.lapse * t.height > DATA.warm: days += 1
  t.warm_days = days / float(Calendar.DAY)
 return t.warm_days

static func stock(t, turn):
 var x = t.get("wildlife", 1.0)
 if x >= 1.0: return 1.0
 var r = DATA.fish if t.res == "Fish" else DATA.game
 return 1.0 / (1.0 + (1.0 / x - 1.0) * exp(-r * maxi(0, turn - t.last_catch)))

static func catch_stock(t, turn):
 t.wildlife = maxf(DATA.seed_stock, stock(t, turn) * (1.0 - DATA.catch))
 t.last_catch = turn

static func fertility(t, turn):
 var rested = maxi(0, turn - t.get("cropped", turn) - 1)
 return minf(1.0, t.soil + minf(t.get("depleted", 0.0), rested * DATA.fallow))

static func watered(t):
 return t.river >= 0 or t.get("floodplain", false) or t.get("oasis", false)

static func crop(t, turn):
 var irrigated = watered(t)
 var rain = clampf(Calendar.rain(turn, t) + DATA.irrigation * int(irrigated), 0.0, 1.0)
 var season = warm_days(t) * Calendar.DAY / Calendar.YEAR
 var potential = (DATA.soil_base + fertility(t, turn)) * (DATA.rain_base + rain) * (DATA.winter_crop + (1.0 - DATA.winter_crop) * season)
 var food = potential * (DATA.farm if t.improvement == "Farm" else DATA.wild_crop) + int(irrigated) + int(t.get("floodplain", false))
 if t.bio == "Desert" and not irrigated: food *= DATA.arid
 return food


const PLANS = ["Rotation", "Intensive", "Fallow"]
static func field(t):
 return not t.water and t.kind not in ["Mountains", "Volcano"] and (t.res in Planet.PLANTS or (t.improvement == "Farm" and t.res not in Planet.ANIMALS and t.res not in ["Fish"]))

static func plan(t, turn):
 if turn < t.get("plan_end", 0) and t.owner == t.plan_owner and field(t): return t.plan
 return "Rotation"

static func soil_after(t, turn, rotate, intensive = false):
 var loss = DATA.depletion * (1.0 + t.get("erosion", 0.0))
 var change = DATA.rotation if rotate else -loss * (DATA.intensive_cost if intensive else 1.0)
 return clampf(fertility(t, turn) + change, DATA.min_soil, 1.0)

static func cultivate(t, turn, rotate, intensive = false):
 if t.get("cropped", 0) == turn: return
 var soil = soil_after(t, turn, rotate, intensive)
 t.depleted = maxf(0.0, t.get("depleted", 0.0) + t.soil - soil)
 t.soil = soil
 t.cropped = turn

static func clear_forest(sim, i):
 var t = sim.world.tiles[i]
 if t.bio not in ["Forest", "Jungle", "Taiga", "Monsoon forest"]: return
 t.bio = "Grassland"
 t.cleared = true
 if t.res == "Wood": t.res = ""
 sim.p.stock.Wood += 2
 for j in [i] + t.adj:
  var q = sim.world.tiles[j]
  if q.water: continue
  q.wet = maxf(0.0, q.wet - DATA.canopy)
  q.erosion = q.get("erosion", 0.0) + DATA.erosion
  q.soil = maxf(DATA.min_soil, q.soil - DATA.erosion * 0.25)

static func freight(sim, path):
 var total = 0
 for i in path.slice(1):
  var t = sim.world.tiles[i]
  var mode = "Sea" if t.water else ("River" if t.river >= 0 else ("Road" if t.get("road", "") else "Land"))
  total += DATA.travel[mode]
 return total

static func markets(sim):
 var seen = {}
 for f in sim.players:
  if seen.has(f.id): continue
  var network = [f.id]
  seen[f.id] = true
  var cursor = 0
  while cursor < network.size():
   for other in sim.players[network[cursor]].routes:
    if other < sim.players.size() and not seen.has(other):
     network.append(other)
     seen[other] = true
   cursor += 1
  var demand = 1.0
  var available = {}
  for key in DATA.basket: available[key] = 1.0
  for c in sim.cities:
   if c.owner in network:
    demand += c.pop
    available.Food += c.food
  for id in network:
   for k in DATA.basket:
    for res in DATA.basket[k]: available[k] += sim.players[id].stock.get(res, 0)
  var prices = {}
  for k in available:
   prices[k] = maxi(1, roundi(DATA.price[k] * clampf(sqrt(demand / available[k]), DATA.price_floor, DATA.price_ceiling)))
  for id in network: sim.players[id].prices = prices

static func pay(sim):
 var f = sim.p
 f.weariness = clampf(f.get("weariness", 0.0) + (-DATA.recover if not f.war else DATA.wear), 0.0, DATA.exhaustion)
 if not sim.has("Coinage"): return
 var cost = DATA.unit * sim.troops(f.id).size()
 for c in sim.towns(f.id):
  var staff = mini(c.built.size(), int(c.pop / 3.0))
  c.wages = DATA.wage * staff
  c.maintenance = DATA.building * c.built.size()
  cost += c.maintenance + c.wages
 f.freight = 0.0
 for l in f.lanes:
  if not l.raided:
   l.cost = freight(sim, l.path)
   f.freight += l.cost * DATA.freight_scale
 f.expenses = roundi(cost + f.freight)
 f.stock.Gold = maxi(0, f.stock.Gold - f.expenses)


 if f.id >= sim.humans:
  var grants = floori(maxi(0, f.stock.Gold - DATA.reserve_gold) * DATA.patronage / DATA.culture_cost)
  f.stock.Gold -= grants * DATA.culture_cost
  f.culture += grants

static func loss(sim, u):
 var t = sim.world.tiles[u.at]
 var season = Calendar.season(sim.turn, t.p.y)
 var mud = season == 0 and Calendar.rain(sim.turn, t) > DATA.mud_rain and not t.get("road", "")
 return DATA.loss + int(season == 3) * DATA.winter + int(mud) * DATA.mud

static func war_plan(sim):
 var f = sim.p
 if f.war or sim.turn < DATA.mobilize or sim.turn % DATA.war_interval != f.id or f.get("weariness", 0.0) > DATA.rest: return
 var strength = sim.might(f.id)
 var target = -1
 var nearest = DATA.invasion
 for other in sim.players:
  if other == f or other.id in f.allies or sim.has_accord(f.id, other.id, "Non-aggression"): continue
  if strength < DATA.advantage * maxi(DATA.garrison, sim.might(other.id)): continue
  for c in sim.towns(f.id):
   for b in sim.towns(other.id):
    var d = sim.world.near(c.at, b.at)
    if d < nearest:
     target = other.id
     nearest = d
 if target >= 0: sim.diplomacy(target, "Declare war")
