extends RefCounted
const Planet = preload("res://src/planet.gd")
const Calendar = preload("res://src/almanac.gd")


const DATA = {
 "birth_diet": 5.0, "birth_care": 3.0, "birth_water": 2.0, "birth_crowd": 9.0, "urban_scale": 16.0,
 "min_birth": 6.0, "min_death": 4.0, "health": 11.0, "hunger": 32.0, "famine": 20.0, "min_people": 0.1,
 "irrigation": 0.55, "soil_base": 0.45, "rain_base": 0.14, "winter_crop": 0.2,
 "farm": 6.0, "wild_crop": 3.4, "arid": 0.16, "seed_stock": 0.04, "min_soil": 0.05,
 "price_floor": 0.45, "price_ceiling": 2.5, "mud_rain": 0.45, "exhaustion": 60.0, "strain": 0.005,
 "mobilize": 30, "war_interval": 4, "rest": 26.0, "garrison": 8,
 "birth": 46.0, "death": 32.0, "modern": 1.1, "surplus": 0.55, "urban": 10.0, "medicine": 12.0,
 "crowd": 7.0, "water": 4.0, "cohort": 1.05, "ration": 2.0,
 "warm": 0.26, "lapse": 0.12, "rotation_cycle": 3, "intensive_gain": 0.32, "intensive_cost": 2.5,
 "depletion": 0.014, "fallow": 0.021, "rotation": 0.015,
 "game": 0.13, "fish": 0.21, "catch": 0.17, "canopy": 0.055, "erosion": 0.12, "flood": 0.009,
 "travel": {"Sea": 1, "River": 2, "Road": 5, "Land": 20}, "freight_scale": 0.018,
 "price": {"Wood": 3, "Stone": 3, "Horses": 7, "Metals": 8, "Fuel": 9},
 "basket": {"Wood": ["Wood"], "Stone": ["Stone"], "Horses": ["Horses"], "Metals": ["Copper", "Iron", "Tin", "Steel", "Bronze", "Aluminium"], "Fuel": ["Coal", "Oil"]},
 "reserve_gold": 195, "patronage": 0.32, "culture_cost": 12,
 "building": 0.15, "unit": 0.5, "wage": 0.4, "supply": 4, "reach": 12, "loss": 5, "winter": 5, "mud": 3,
 "faith_share": 0.6, "faith_peoples": 2, "influence_lead": 50, "cultural_share": 0.55, "wealth": 530, "economic_share": 0.42, "first_claim": 148,
 "wear": 0.8, "recover": 2.0, "advantage": 1.4, "invasion": 15.0, "bonus": 0.09
}

## Fresh water at the door, or brought by a main from a city that has it.
static func fresh(sim, c): return c.get("piped", false) or spring(sim, c)
static func spring(sim, c):
 var t = sim.world.tiles[c.at]
 return t.river >= 0 or t.get("oasis", false) or t.adj.any(func(i): return sim.world.tiles[i].river == c.at or sim.world.tiles[i].kind == "Lake") or sim.world.riverside(t)

static func rates(sim, c, net):
 var f = sim.players[c.owner]
 # Families grow while there is food to spare. As the surplus runs out, so does growth.
 var crowd = 1.0 - clampf(net / (DATA.surplus * c.pop + 1.0), 0.0, 1.0)
 var water = float(fresh(sim, c))
 var diet = clampf(net / (DATA.ration * c.pop), -1.0, 1.0)
 var care = sim.health(c) * 0.01
 var sanitation = 0.5 * int("Engineering" in f.tech) + 0.5 * int("Medicine" in f.tech)
 var urban = minf(1.0, c.pop / DATA.urban_scale)
 var births = DATA.birth + diet * DATA.birth_diet + care * DATA.birth_care + water * DATA.birth_water - f.age * DATA.modern - urban * DATA.urban - crowd * DATA.birth_crowd
 var deaths = DATA.death + DATA.crowd * crowd - care * DATA.health - DATA.medicine * sanitation - water * DATA.water - minf(0.0, diet) * DATA.hunger
 births += (sim.society.happiness(sim, c) - 50) * 0.08 + sim.Taxes.births(sim, c)
 return [maxf(DATA.min_birth, births), maxf(DATA.min_death, deaths)]

## A handful of families fills empty land quickly. A town of six or more grows at the common pace.
static func pace(c): return DATA.cohort * (1.0 + 2.2 * clampf((6.0 - c.pop) / 5.0, 0.0, 1.0))
## The people of a rival grow faster the harder the game, whenever births outrun deaths.
static func spur(sim, c, v): return sim.Rival.level(sim).yield if c.owner >= sim.humans and c.owner < sim.players.size() and v > 0 else 1.0
static func demographics(sim, c, net):
 var v = rates(sim, c, net)
 c.births = v[0]
 c.deaths = v[1]

 var people = c.get("people", float(c.pop)) + c.pop - c.get("census", c.pop)
 if net < 0: c.deaths += DATA.famine * minf(1.0, -net / (DATA.ration * c.pop))
 c.people = maxf(DATA.min_people, people * (1.0 + (c.births - c.deaths) * pace(c) * spur(sim, c, c.births - c.deaths) / 1000.0))
 # Ships from home bring more families to a young colony.
 if sim.Colonies.young(c) and net >= 0 and sim.Colonies.supplied(sim, c): c.people += sim.Colonies.ARRIVALS
 c.pop = maxi(1, roundi(c.people))
 c.census = c.pop
 for aspect in [c.culture, c.faith]:
  var excess = aspect.values().reduce(func(a, b): return a + b, 0) - c.pop
  for id in aspect:
   if excess <= 0: break
   var n = mini(excess, aspect[id])
   aspect[id] -= n
   excess -= n

## [share of the way to the next resident, turns until then, or below zero while the city shrinks or stands still]
static func growth(sim, c, net):
 var v = rates(sim, c, net)
 var people = c.get("people", float(c.pop)) + c.pop - c.get("census", c.pop)
 var deaths = v[1] + (DATA.famine * minf(1.0, -net / (DATA.ration * c.pop)) if net < 0 else 0.0)
 var gain = people * (v[0] - deaths) * pace(c) / 1000.0
 var left = c.pop + 0.5 - people
 return [clampf(1.0 - left, 0.0, 1.0), ceili(left / gain) if gain > 0.0005 else (0 if gain > -0.0005 else -1)]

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

static func crop(t, turn, riverside = false):
 var irrigated = riverside or watered(t)
 var rain = clampf(Calendar.rain(turn, t) + DATA.irrigation * int(irrigated), 0.0, 1.0)
 var season = warm_days(t) * Calendar.DAY / Calendar.YEAR
 # Under a sky dome it rains when the farmers ask, and no field sees a winter.
 if t.get("domed", false):
  rain = maxf(rain, 0.75)
  season = 1.0
 var potential = (DATA.soil_base + fertility(t, turn)) * (DATA.rain_base + rain) * (DATA.winter_crop + (1.0 - DATA.winter_crop) * season)
 var food = potential * (DATA.farm if t.improvement == "Farm" else DATA.wild_crop) + int(irrigated) + int(t.get("floodplain", false))
 if t.bio == "Desert" and not irrigated: food *= DATA.arid
 return food


static func field(t):
 return not t.water and t.kind not in ["Mountains", "Volcano"] and (t.res in Planet.PLANTS or (t.improvement == "Farm" and t.res not in Planet.ANIMALS and t.res not in ["Fish"]))

static func clear_forest(sim, i, c = null):
 var t = sim.world.tiles[i]
 if t.bio not in ["Forest", "Jungle", "Taiga"]: return
 t.bio = "Grassland"
 t.cleared = true
 if t.res == "Wood": t.res = ""
 sim.gain(sim.p, "Wood", 2, c if c else sim.nearest(sim.p, i))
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
  for id in network:
   for k in DATA.basket:
    for res in DATA.basket[k]: available[k] += sim.held(sim.players[id], res)
  var prices = {}
  for k in available:
   prices[k] = maxi(1, roundi(DATA.price[k] * clampf(sqrt(demand / available[k]), DATA.price_floor, DATA.price_ceiling)))
  for id in network: sim.players[id].prices = prices

static func pay(sim):
 var f = sim.p
 f.weariness = clampf(f.get("weariness", 0.0) + (DATA.wear if f.war.any(func(w): return w < sim.players.size()) else -DATA.recover * (1 + sim.Boons.rule(sim, f, "rest"))), 0.0, DATA.exhaustion)
 if not sim.has("Currency"): return
 var cost = DATA.unit * sim.troops(f.id).size()
 for c in sim.towns(f.id):
  var staff = mini(c.built.size(), int(c.pop / 3.0))
  c.wages = DATA.wage * staff
  c.maintenance = DATA.building * c.built.size()
  cost += c.maintenance + c.wages
 f.freight = 0.0
 for l in f.lanes:
  if not l.raided:
   l.cost = freight(sim, l.path) * 0.5
   f.freight += l.cost * DATA.freight_scale
 f.expenses = roundi(cost + f.freight)
 f.stock.Gold = maxi(0, f.stock.Gold - f.expenses)


 if f.id >= sim.humans:
  var grants = floori(maxi(0, f.stock.Gold - DATA.reserve_gold) * DATA.patronage / DATA.culture_cost)
  f.stock.Gold -= grants * DATA.culture_cost
  sim.honor(f, grants)

static func loss(sim, u):
 var t = sim.world.tiles[u.at]
 var season = Calendar.season(sim.turn, t.p.y)
 var mud = season == 0 and Calendar.rain(sim.turn, t) > DATA.mud_rain and not t.get("road", "")
 return DATA.loss + int(season == 3) * DATA.winter + int(mud) * DATA.mud

static func war_plan(sim):
 var f = sim.p
 if f.war or f.has("design") or sim.Scenario.calm(sim) or sim.turn < DATA.mobilize or sim.turn % DATA.war_interval != f.id % int(DATA.war_interval) or f.get("weariness", 0.0) > DATA.rest: return
 var strength = sim.might(f.id)
 # Whoever means to win by the sword is readier to draw it.
 var war = minf(1.0, sim.Temperament.part(f, "war") + 0.3 * int(sim.Rival.plan(sim, f) == "Domination"))
 # From the Classical age on the world is full, and what a people wants more of is somebody else's.
 var full = clampf((f.age - 2) / 6.0, 0.0, 1.0)
 # The warlike are content with a smaller edge, and will fight a people they do not even dislike.
 var edge = DATA.advantage * (1.2 - 0.4 * war - 0.12 * full)
 var target = -1
 var best = 0.0
 for other in sim.players:
  if other == f or other.id in f.allies or other.get("overlord", -1) == f.id or sim.has_accord(f.id, other.id, "Non-aggression"): continue
  if not sim.met(f, other) or sim.Parley.mood(sim, f, other) > (45.0 + 25.0 * full) * war - 14.0 + 8.0 * full: continue
  var ratio = strength / float(maxi(DATA.garrison, sim.might(other.id)))
  if ratio < edge: continue
  var nearest = DATA.invasion + 1.5 * f.age
  var within = false
  for c in sim.towns(f.id):
   for b in sim.towns(other.id):
    var d = sim.world.near(c.at, b.at)
    if d < nearest:
     within = true
     nearest = d
  if not within: continue
  # The nearest is the first choice, unless somebody a little farther off is far weaker or all but finished.
  var worth = 40.0 - nearest + 4.0 * minf(4.0, ratio) + 6.0 / maxf(1.0, sim.towns(other.id).size())
  if worth > best:
   target = other.id
   best = worth
 if target >= 0: f.design = {"id": target, "turn": sim.turn}
