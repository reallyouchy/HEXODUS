extends RefCounted
const Planet = preload("res://src/planet.gd")
const Calendar = preload("res://src/almanac.gd")


const DATA = {
 "min_people": 0.1,
 "price_floor": 0.45, "price_ceiling": 2.5, "mud_rain": 0.45, "exhaustion": 60.0, "strain": 0.005,
 "mobilize": 30, "war_interval": 4, "rest": 26.0, "garrison": 8,
 "surplus": 0.55, "ration": 2.0,
 "rotation_cycle": 3, "intensive_gain": 0.32, "intensive_cost": 2.5,
 "depletion": 0.014, "fallow": 0.021, "rotation": 0.015,
 "canopy": 0.055, "erosion": 0.12, "flood": 0.009,
 "travel": {"Sea": 1, "River": 2, "Road": 5, "Land": 20}, "freight_scale": 0.018,
 "price": {"Wood": 3, "Stone": 3, "Horses": 7, "Metals": 8, "Fuel": 9},
 "basket": {"Wood": ["Wood"], "Stone": ["Stone"], "Horses": ["Horses"], "Metals": ["Copper", "Iron", "Steel", "Bronze", "Aluminium"], "Fuel": ["Coal", "Oil"]},
 "reserve_gold": 200, "reserve_age": 100, "patronage": 0.08, "culture_cost": 12, "court": 18.0, "dearer": 0.6, "fortune": 3,
 "building": 0.15, "unit": 0.5, "wage": 0.4, "supply": 4, "reach": 12, "loss": 5, "winter": 9, "mud": 3,
 "faith_share": 0.6, "faith_peoples": 2, "influence_lead": 50, "cultural_share": 0.55, "wealth": 530, "economic_share": 0.5, "first_claim": 148,
 "wear": 0.8, "recover": 2.0, "advantage": 1.4, "invasion": 15.0, "bonus": 0.09
}

## Fresh water at the door, or brought by a main from a city that has it.
static func fresh(sim, c): return c.get("piped", false) or spring(sim, c)
static func spring(sim, c):
 var t = sim.world.tiles[c.at]
 return t.river >= 0 or t.get("oasis", false) or t.adj.any(func(i): return sim.world.tiles[i].river == c.at or sim.world.tiles[i].kind == "Lake") or sim.world.riverside(t)

## How the people of every settlement come and go: camps, villages, cities, colonies and city states alike. Births less deaths is
## the growth of a place; whoever moves in or out is counted apart, in society.gd. All of it in percent of its people a turn.
## The numbers are set so that the demographic transition comes about by itself. At first many are born and many die. Clean water, medicine and better farming bring
## deaths down while births stay high, and the place booms. City life, factories, schools and learning then bring births down too,
## until both are low, and in the end a very learned and ageing people has fewer children than it buries.
const LIFE = {
 "birth": 5.1, "fed": 0.5, "lean": 0.9, "care": 0.3, "water": 0.2, "glad": 0.008, "idle": 1.5, "city": 1.2, "weary": 0.012,
 "death": 4.6, "want": 0.7, "hunger": 9.0, "health": 1.1, "clean": 0.4, "plague": 2.5, "siege": 1.0, "worldly": 12.0, "old": 0.4, "young": 2.0,
 "least_births": 0.4, "least_deaths": 0.4
}
## A few families on open land with plenty to eat have many children: what that adds to births, by residents.
const OPEN_LAND = [0.0, 15.8, 1.0, 0.5]
## What each technology takes off births or deaths in every settlement of a people, and each building in its own city, in percent of
## the people a turn. None of them comes before the Bronze Age.
const LEARNING = {"Writing": 0.05, "Literature": 0.05, "Philosophy": 0.05, "Paper": 0.05, "Algebra": 0.05, "Scholasticism": 0.1, "Printing Press": 0.2, "Newspapers": 0.2, "Scientific Method": 0.2, "Sociology": 0.3, "Pharmacology": 0.3,
 "Telecommunications": 0.1, "Television": 0.15, "Computers": 0.2, "Internet": 0.15, "Transhumanism": 0.2, "Superintelligent Systems": 0.1, "Universal Consciousness": 0.1}
const SCHOOLS = {"Library": 0.1, "School": 0.15, "University": 0.2, "Observatory": 0.05, "Laboratory": 0.15, "Research lab": 0.15, "Quantum lab": 0.1}
const FACTORIES = {"Factory": 0.2, "Foundry": 0.15, "Refinery": 0.1, "Electronics plant": 0.1}
const CARE = {"Engineering": 0.15, "Medicine": 0.2, "Machines": 0.1, "Anatomy": 0.2, "Botany": 0.1, "Chemistry": 0.25, "Biology": 0.2, "Mechanization": 0.2, "Pharmacology": 0.35, "Genetic Engineering": 0.15, "Regenerative Medicine": 0.2}
## The first ages are hard: few children live to grow up. What each discovery of those ages takes off that toll.
const HARD = 2.4
## Before pipes and medicine a big town buries more than a small one. This is what keeps early cities small.
const CROWDED = 0.2
const DRAINS = {"Aqueduct": 0.25, "Bathhouse": 0.1, "Hospital": 0.3}
const HYGIENE = {"Medicine": 0.08, "Machines": 0.05, "Architecture": 0.1, "Anatomy": 0.07, "Chemistry": 0.12, "Biology": 0.08, "Pharmacology": 0.15}
const EASE = {"Shelter": 0.2, "Fishing": 0.1, "Domestication": 0.1, "Pottery": 0.2, "Agriculture": 0.25, "Herblism": 0.2, "Wheel": 0.1, "Masonry": 0.25, "Writing": 0.1, "Iron": 0.3, "Engineering": 0.25, "Medicine": 0.15, "Machines": 0.2}
const CLEAN = {"Aqueduct": 0.25, "Bathhouse": 0.1, "Hospital": 0.3}
## Any other building that makes science counts a little. One that stands for a common one is counted as that.
static func schooling(sim, k):
 if SCHOOLS.has(k): return SCHOOLS[k]
 return 0.05 if sim.BUILD.has(k) and k not in sim.WONDERS and not sim.Instead.WORKS.has(k) and "science" in sim.BUILD[k][2] else 0.0
static func sum_of(table, held): return table.keys().reduce(func(n, k): return n + (table[k] if k in held else 0.0), 0.0)
## What a city's own buildings do to births and deaths.
static func works(sim, c): return {"schools": c.built.reduce(func(n, k): return n + schooling(sim, k), 0.0), "factories": sum_of(FACTORIES, c.built), "clean": sum_of(CLEAN, c.built), "drains": sum_of(DRAINS, c.built)}
static func learning(held): return {"learned": sum_of(LEARNING, held), "care": sum_of(CARE, held), "hard": maxf(0.0, HARD - sum_of(EASE, held)), "hygiene": sum_of(HYGIENE, held)}
static func effect(sim, k):
 var out = []
 var fewer = LEARNING.get(k, 0.0) + schooling(sim, k) + FACTORIES.get(k, 0.0)
 var saved = CARE.get(k, 0.0) + EASE.get(k, 0.0) + CLEAN.get(k, 0.0)
 if fewer > 0.0: out.append("births fall by %.2f%% a turn" % fewer)
 if saved > 0.0: out.append("deaths fall by %.2f%% a turn" % saved)
 return " and ".join(out)

## Everything about a place that bears on births and deaths.
static func facts(sim, c, net):
 var f = sim.players[c.owner]
 var has = func(k): return int(k in c.built)
 return {"pop": c.pop, "net": net, "health": sim.health(c), "water": fresh(sim, c), "happy": sim.society.happiness(sim, c), "idle": sim.society.unemployed(sim, c),
  "room": 16 + 6 * int(sim.drained(c)) + 3 * has.call("Bathhouse") + 3 * has.call("Park"),
  "weary": f.get("weariness", 0.0), "taxes": sim.Taxes.births(sim, c), "plague": c.get("plague", 0) > sim.turn, "siege": sim.Siege.besieged(sim, c)}.merged(works(sim, c)).merged(learning(f.tech))

## [births, deaths], each a list of [what, percent of the people a turn]. The lists are the rule itself, so they always add up.
static func parts(q):
 var plenty = clampf(q.net / (DATA.surplus * q.pop + 1.0), 0.0, 1.0)
 var diet = clampf(q.net / (DATA.ration * q.pop), -1.0, 1.0)
 var hunger = -minf(0.0, diet)
 # Learning changes families in the big cities first. Small towns and villages keep more of the old ways.
 var worldly = clampf(q.pop / LIFE.worldly, 0.3, 1.0)
 var fed = diet * LIFE.fed - (1.0 - plenty) * LIFE.lean
 var born = [["Usual births", LIFE.birth], ["Hunger" if q.net < 0 else ("Food to spare" if fed > 0.0 else "Little food to spare"), fed],
  ["Few people on open land", OPEN_LAND[q.pop] * plenty if q.pop < OPEN_LAND.size() else 0.0], ["Health", q.health * 0.01 * LIFE.care], ["Fresh water", LIFE.water * int(q.water)],
  ["Happiness" if q.happy >= 50 else "Unhappiness", (q.happy - 50) * LIFE.glad], ["No work", -LIFE.idle * q.idle / maxf(1.0, q.pop)], ["City life", -LIFE.city * minf(1.0, q.pop / float(q.room))],
  ["Factory work", -q.factories], ["Learning technologies", -q.learned * worldly], ["Libraries, schools and labs", -q.schools], ["War weariness", -LIFE.weary * q.weary], ["Taxes", q.taxes * 0.1]]
 floor_at(born, LIFE.least_births)
 var dead = [["Usual deaths", LIFE.death], ["A hard life without better tools", q.hard], ["Hunger" if q.net < 0 else "Little food to spare", (1.0 - plenty) * LIFE.want + hunger * LIFE.hunger], ["Health", -q.health * 0.01 * LIFE.health],
  ["Medicine and better farming", -q.care], ["Clean water and hospitals", -q.clean], ["Fresh water", -LIFE.clean * int(q.water)], ["Crowded streets", CROWDED * maxf(0.0, q.pop - 5.0) * maxf(0.04, 1.0 - q.drains - q.hygiene)], ["Plague", LIFE.plague * int(q.plague)], ["Siege", LIFE.siege * int(q.siege)]]
 floor_at(dead, LIFE.least_deaths)
 # Where few are born the people grow old.
 dead.append(["An ageing people", LIFE.old * maxf(0.0, LIFE.young - total(born))])
 return [born, dead]
static func floor_at(rows, least):
 var sum = total(rows)
 if sum < least: rows.append(["Never fewer than this", least - sum])

static func total(rows): return rows.reduce(func(n, r): return n + r[1], 0.0)
static func rates(sim, c, net): return parts(facts(sim, c, net)).map(total)

## The people of a rival grow faster the harder the game, whenever births outrun deaths.
static func spur(sim, c, v): return sim.Rival.level(sim).yield if c.owner >= sim.humans and c.owner < sim.players.size() and v > 0 else 1.0
## The people born less those who die in a turn.
static func gain(sim, c, v): return c.pop * (v[0] - v[1]) * spur(sim, c, v[0] - v[1]) / 100.0 * (2.0 if v[0] > v[1] and c.owner < sim.players.size() and sim.Creeds.has(sim, sim.players[c.owner], "barays") else 1.0)
## Less than this and nobody is at home.
const EMPTY = 0.5
## The residents of a place with the share of the next one, after whatever came or went since the last count.
static func folk(c): return c.get("people", float(c.pop)) + c.pop - c.get("census", c.pop)
static func count(c, people):
 c.people = maxf(DATA.min_people, people)
 c.pop = maxi(1, floori(c.people + 0.5001))
 c.census = c.pop
## Food from outside its own fields feeds new families at once: 5 for the second resident, 8 for the third, 11 for the next.
static func need(pop): return 5.0 + 5.0 * (pop - 1)
static func store(c, n):
 var people = folk(c)
 while n > 0:
  var size = maxi(1, floori(people + 0.5001))
  var room = (size + 0.5 - people) * need(size)
  people += minf(n, room) / need(size)
  if n >= room: people = size + 0.5
  n -= room
 count(c, people)
static func demographics(sim, c, net):
 var v = rates(sim, c, net)
 c.births = v[0]
 c.deaths = v[1]
 count(c, folk(c) + gain(sim, c, v))
 for aspect in [c.culture, c.faith]:
  var excess = aspect.values().reduce(func(a, b): return a + b, 0) - c.pop
  for id in aspect:
   if excess <= 0: break
   var n = mini(excess, aspect[id])
   aspect[id] -= n
   excess -= n

## [share of the way to the next resident, turns until then. Below zero: the turns until one is lost]. Moving in and out counts too.
static func growth(sim, c, net):
 var people = folk(c)
 var each = gain(sim, c, rates(sim, c, net)) + c.get("flow", 0.0)
 var share = clampf(people + 0.5 - c.pop, 0.0, 1.0)
 if each > 0.0005: return [share, maxi(1, ceili((c.pop + 0.5 - people) / each - 0.01))]
 return [share, 0 if each > -0.0005 or people <= DATA.min_people + 0.5 else -maxi(1, ceili((people + 0.5 - c.pop) / -each - 0.01))]
static func ahead(turns): return "Grows in %d turn%s" % [turns, "" if turns == 1 else "s"] if turns > 0 else ("Neither grows nor shrinks" if turns == 0 else "Loses one in %d turn%s" % [-turns, "" if turns == -1 else "s"])

static func watered(t):
 return t.river >= 0 or t.get("oasis", false)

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
 # Everything a people keeps grows dearer with every age it reaches.
 var dear = 1.0 + DATA.dearer * f.age
 var bills = {"Troops": 0.0, "Buildings": 0.0, "Wages": 0.0, "Court": 0.0, "Freight": 0.0, "Patronage": 0.0}
 for u in sim.troops(f.id): if not (sim.Creeds.has(sim, f, "saddle") and sim.Gifts.group(sim, u.kind, "mounted")): bills.Troops += DATA.unit * dear
 var home = sim.towns(f.id)
 for c in home:
  var staff = mini(c.built.size(), int(c.pop / 3.0))
  c.wages = DATA.wage * staff * dear
  c.maintenance = DATA.building * c.built.size() * dear
  bills.Buildings += c.maintenance
  bills.Wages += c.wages
 bills.Court = court(sim, f) * f.get("takings", 0.0)
 f.freight = 0.0
 for l in f.lanes:
  if not l.raided:
   l.cost = freight(sim, l.path) * 0.5
   f.freight += l.cost * DATA.freight_scale
 bills.Freight = f.freight
 f.expenses = roundi(bills.values().reduce(func(a, b): return a + b, 0.0))
 f.stock.Gold = maxi(0, f.stock.Gold - f.expenses)
 # Gold that lies idle finds its way to painters, builders and cousins of the ruler. What is kept in a bank does not.
 var grants = floori(idle(f) * DATA.patronage / DATA.culture_cost)
 bills.Patronage = grants * DATA.culture_cost
 f.stock.Gold -= grants * DATA.culture_cost
 sim.honor(f, int(sqrt(grants) * 2.0))
 f.bills = bills

## Gold a treasury holds beyond what a people of its age needs at hand.
static func reserve(f): return DATA.reserve_gold + DATA.reserve_age * f.age
static func idle(f): return maxi(0, f.stock.Gold - reserve(f))
## The share of its earnings a people spends on ruling its cities. Every further city adds to it.
static func court(sim, f):
 var n = maxi(0, sim.towns(f.id).size() - 1)
 return n / (n + DATA.court)
## A people's share of all the gold the world earns, and the savings that would make it the richest there is.
static func share(sim, f): return f.get("takings", 0.0) / maxf(1.0, sim.players.reduce(func(n, x): return n + x.get("takings", 0.0), 0.0))
static func fortune(sim): return maxi(DATA.wealth, int(DATA.fortune * sim.players.reduce(func(n, x): return n + x.get("takings", 0.0), 0.0)))

static func loss(sim, u):
 var t = sim.world.tiles[u.at]
 var season = Calendar.season(sim.turn, t.p.y)
 var mud = season == 0 and Calendar.rain(sim.turn, t) > DATA.mud_rain and not t.get("road", "")
 return DATA.loss + int(season == 3) * DATA.winter + int(mud) * DATA.mud

static func war_plan(sim):
 var f = sim.p
 if f.war or f.has("design") or sim.Scenario.calm(sim) or sim.turn < DATA.mobilize or not sim.Seasons.warlike(sim, f) or sim.turn % DATA.war_interval != f.id % int(DATA.war_interval) or f.get("weariness", 0.0) > DATA.rest: return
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
  if sim.Seasons.standoff(sim, f, other): continue
  # Somebody about to win is fought by those who would not fight otherwise, as long as they can hope to.
  var rush = sim.Rival.wits(sim) > 0 and sim.Rival.closing(sim, other)
  if not sim.met(f, other) or not rush and sim.Parley.mood(sim, f, other) > (45.0 + 25.0 * full) * war - 14.0 + 8.0 * full: continue
  var ratio = strength / float(maxi(DATA.garrison, sim.might(other.id)))
  if ratio < edge * (0.6 if rush else 1.0): continue
  var nearest = DATA.invasion + 1.5 * f.age
  var within = false
  for c in sim.towns(f.id):
   for b in sim.towns(other.id):
    var d = sim.world.near(c.at, b.at)
    if d < nearest:
     within = true
     nearest = d
  if not within and not (rush and f.has("realm") and other.has("realm")): continue
  # The nearest is the first choice, unless somebody a little farther off is far weaker or all but finished.
  var worth = 40.0 - nearest + 4.0 * minf(4.0, ratio) + 6.0 / maxf(1.0, sim.towns(other.id).size())
  if rush: worth += 40.0
  if worth > best:
   target = other.id
   best = worth
 if target >= 0: f.design = {"id": target, "turn": sim.turn}
