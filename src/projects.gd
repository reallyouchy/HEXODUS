extends RefCounted
## Projects: work that leaves an achievement behind instead of a unit or a building. A city takes one on like
## any other order. The road to space runs through them, one after another, from a launch pad.

## name: [discovery, industry, what it does, bill, project that must come first, needs a launch pad]
const ROWS = {
"Satellite": ["Rocketry", 80, "Reveals the whole planet", {"Components": 2}, "", true],
"Spacewalk": ["Rocketry", 100, "+1 movement for every craft in space", {"Components": 2}, "Satellite", true],
"Moon landing": ["Rocketry", 140, "Opens the solar system: orbits, missions and fleets", {"Components": 3}, "Spacewalk", true],
"Lunar port": ["Reusable Heavy-Lift Spacecraft", 180, "+15 science. Craft launch from the Moon a turn sooner", {"Components": 4}, "Moon landing", true],
"Star ark": ["Interstellar Propulsion", 260, "+30 industry", {"Components": 6}, "Lunar port", true],
"Exodus": ["Galactic Charter", 480, "Launch a galactic civilization", {"Components": 10}, "Star ark", true],
"Harvest festival": ["Agriculture", 24, "+6 culture, and this city grows more loyal", {}, "", false],
"Public works": ["Masonry", 34, "+25 loyalty here, and wounds to the walls are mended", {"Stone": 3}, "", false],
"Great games": ["Philosophy", 60, "+15 culture and +10 loyalty in every city", {"Wood": 4}, "", false],
"World's fair": ["Mechanization", 150, "+40 culture and +60 tourism", {"Steel": 3}, "", false],
"Seed vault": ["Genetics", 160, "Plague and famine do half the harm to your people, for good", {"Steel": 3}, "", false],
"Clean skies": ["Carbon Capture", 200, "Cools the planet by a fifth of a degree", {"Aluminium": 3}, "", false],
"Atmospheric cooling": ["Climate Control", 220, "Draws 0.03° of warming out of the sky each turn, for good. Twice that with Planetary Engineering", {"Aluminium": 3}, "", false],
"Weather control": ["Climate Control", 200, "Storms, floods, fires and droughts strike your cities a quarter as often and a grade weaker, for good", {"Aluminium": 3}, "", false],
"Gathering songs": ["Language", 16, "+10 influence for this city's culture, and +2 culture", {}, "", false],
"Granary drive": ["Pottery", 22, "A feast from full granaries: half a resident of growth here", {}, "", false],
"Survey party": ["Trade", 28, "Pushes this city's border outward", {}, "", false],
"Royal procession": ["Hierarchy", 36, "+12 culture and +5 loyalty in every city", {}, "", false],
"Militia drill": ["Bronze", 40, "Troops in and beside this city gain 8 experience and full morale", {}, "", false],
"Pilgrim feast": ["Religion", 44, "Your faith wins 4 residents here and 2 in every city nearby", {}, "", false],
"Merchant fair": ["Currency", 48, "+30 gold, and 4 more for each luxury this city works", {}, "", false],
"Scholars' debate": ["Philosophy", 60, "A leap toward the discovery you study", {}, "", false],
"Art salon": ["Painting", 80, "+20 culture and +20 tourism", {}, "", false],
"Inoculation": ["Pharmacology", 120, "This city's sick recover, and +20 loyalty here", {}, "", false],
"Film festival": ["Movies", 130, "+45 tourism, and your culture wins 2 residents in every city you know", {}, "", false],
"Rewilding": ["Ecology", 120, "Cools the planet a little, and +10 culture", {}, "", false],
"Coin wealth": ["Currency", 14, "Steady work. Turns industry into gold until you order something else", {}, "", false],
"Fund study": ["Writing", 14, "Steady work. Turns industry into progress on your discovery", {}, "", false],
"Patronage": ["Drama", 14, "Steady work. Turns industry into culture", {}, "", false],
"Drum circle": ["Music", 14, "+2 culture and +10 loyalty here", {}, "", false],
"Painted cave": ["Cave Art", 18, "+6 culture and +5 tourism", {}, "", false],
"Glass fair": ["Glassmaking", 50, "+40 gold", {}, "", false],
"Philosopher's stone": ["Alchemy", 60, "+20 gold and a leap toward the discovery you study", {}, "", false],
"Opera season": ["Opera", 76, "+25 culture and +15 tourism", {}, "", false],
"World portrait": ["Photography", 84, "+30 tourism", {}, "", false],
"Telegraph line": ["Electromagnetism", 90, "+5 loyalty in every city, and a leap toward the discovery you study", {}, "", false],
"Jazz festival": ["Jazz", 96, "+40 tourism and +10 loyalty here", {}, "", false],
"Star catalogue": ["Astrophysics", 100, "A great leap toward the discovery you study", {}, "", false],
"Cloud chamber": ["Atomic Physics", 100, "A great leap toward the discovery you study", {}, "", false],
"Eclipse expedition": ["Relativity", 104, "+10 culture and a great leap toward the discovery you study", {}, "", false],
"Deep sea survey": ["Oceanography", 110, "+80 gold and a leap toward the discovery you study", {}, "", false],
"World tour": ["Pop", 120, "+60 tourism", {}, "", false],
"Brain atlas": ["Neurology", 124, "A great leap toward the discovery you study", {}, "", false],
"Championship": ["Video Games", 124, "+50 tourism and +5 loyalty in every city", {}, "", false],
"Deep detector": ["Dark Matter", 150, "A great leap toward the discovery you study", {}, "", false],
"Sleeper vault": ["Cryonics", 150, "One more resident here, woken from the cold", {}, "", false],
"Holographic theater": ["Holography", 150, "+60 tourism and +30 culture", {}, "", false],
"Giants' return": ["Cloning", 160, "+40 tourism and +20 culture", {}, "", false],
"Virtual world": ["Virtual Reality", 170, "+80 tourism and +10 loyalty in every city", {}, "", false]}
## What the plainer projects give when done: culture, tourism, gold, loyalty here, loyalty everywhere, study, growth here.
const YIELDS = {
"Drum circle": [2, 0, 0, 10, 0, 0.0, 0.0], "Painted cave": [6, 5, 0, 0, 0, 0.0, 0.0], "Glass fair": [0, 0, 40, 0, 0, 0.0, 0.0], "Philosopher's stone": [0, 0, 20, 0, 0, 2.0, 0.0],
"Opera season": [25, 15, 0, 0, 0, 0.0, 0.0], "World portrait": [0, 30, 0, 0, 0, 0.0, 0.0], "Telegraph line": [0, 0, 0, 0, 5, 2.0, 0.0], "Jazz festival": [0, 40, 0, 10, 0, 0.0, 0.0],
"Star catalogue": [0, 0, 0, 0, 0, 3.5, 0.0], "Cloud chamber": [0, 0, 0, 0, 0, 3.5, 0.0], "Eclipse expedition": [10, 0, 0, 0, 0, 3.5, 0.0], "Deep sea survey": [0, 0, 80, 0, 0, 2.0, 0.0],
"World tour": [0, 60, 0, 0, 0, 0.0, 0.0], "Brain atlas": [0, 0, 0, 0, 0, 3.5, 0.0], "Championship": [0, 50, 0, 0, 5, 0.0, 0.0], "Deep detector": [0, 0, 0, 0, 0, 3.5, 0.0],
"Sleeper vault": [0, 0, 0, 0, 0, 0.0, 1.0], "Holographic theater": [30, 60, 0, 0, 0, 0.0, 0.0], "Giants' return": [20, 40, 0, 0, 0, 0.0, 0.0], "Virtual world": [0, 80, 0, 0, 10, 0.0, 0.0]}
## Work a city can be left to: it starts over by itself until the queue holds something else.
const STEADY = ["Coin wealth", "Fund study", "Patronage"]
## These can be done once by each people. The rest may be repeated.
const ONCE = ["Satellite", "Spacewalk", "Moon landing", "Lunar port", "Star ark", "Exodus", "Seed vault", "Atmospheric cooling", "Weather control"]
const ROAD = ["Satellite", "Spacewalk", "Moon landing", "Lunar port", "Star ark", "Exodus"]
const PAD = "Launch pad"

static func pad(sim, f):
 for c in sim.towns(f.id): for i in sim.territory(c): if sim.world.tiles[i].improvement == PAD: return i
 return -1

## Work it takes. Orders on the ground cost twice what the table says, like everything else a city makes.
static func price(k): return ROWS[k][1] * (1 if k in ROAD else 2)

static func done(f, k): return k in f.projects

## The way to the stars is open once a people has walked on the Moon.
static func spacefaring(f): return f != null and "Moon landing" in f.projects

## Why a city cannot take this on, or "".
static func check(sim, f, c, k):
 var row = ROWS[k]
 # A campaign that opens in a space age has everything the exodus needs, so it has to wait its time.
 if k == "Exodus" and sim.options.has("outset_turn") and sim.turn < sim.options.outset_turn + 100: return "Your people are not ready to leave. Possible from turn %d" % (sim.options.outset_turn + 100)
 if not sim.has(row[0], f): return "Discover " + row[0]
 if k in ONCE and done(f, k): return "Already done"
 if row[4] and not done(f, row[4]): return "Complete %s first" % row[4]
 if row[5] and pad(sim, f) < 0: return "Build a launch pad first"
 if k in ONCE and sim.towns(f.id).any(func(o): return (o != c) and (o.job == k or k in o.get("queue", []))): return "Another city is working on it"
 if k == "Exodus" and sim.exodus_missing(f): return "Needs " + sim.exodus_missing(f)
 return ""

static func finish(sim, f, c, k):
 if k in ONCE: f.projects.append(k)
 if YIELDS.has(k):
  var y = YIELDS[k]
  if y[0]: sim.honor(f, y[0])
  f.tourism += y[1]
  f.stock.Gold += y[2]
  c.loyalty = minf(100.0, c.get("loyalty", 100.0) + y[3])
  if y[4]: for o in sim.towns(f.id): o.loyalty = minf(100.0, o.get("loyalty", 100.0) + y[4])
  if y[5] and f.target: f.progress[f.target] = f.progress.get(f.target, 0.0) + y[5]
  c.people = c.get("people", float(c.pop)) + y[6]
 match k:
  "Satellite": sim.refresh_vision(f)
  "Harvest festival":
   sim.honor(f, 6)
   c.loyalty = minf(100.0, c.get("loyalty", 100.0) + 15.0)
  "Public works":
   c.loyalty = minf(100.0, c.get("loyalty", 100.0) + 25.0)
   c.hp = sim.city_max(c)
   c.armor = sim.armor_max(c)
  "Great games":
   sim.honor(f, 15)
   for o in sim.towns(f.id): o.loyalty = minf(100.0, o.get("loyalty", 100.0) + 10.0)
  "World's fair":
   sim.honor(f, 40)
   f.tourism += 60
  "Gathering songs":
   sim.spread(c, "culture", f.id, 3)
   sim.honor(f, 2)
  "Granary drive": c.people = c.get("people", float(c.pop)) + 0.5
  "Survey party": sim.grow_border(c, sim.border_cost(c, -1) * 1.5)
  "Royal procession":
   sim.honor(f, 12)
   for o in sim.towns(f.id): o.loyalty = minf(100.0, o.get("loyalty", 100.0) + 5.0)
  "Militia drill":
   for u in sim.troops(f.id):
    if sim.UNITS[u.kind][2] > 0 and sim.world.near(u.at, c.at) < 2.0:
     u.xp += 8
     u.morale = 80.0
  "Pilgrim feast":
   if f.faith:
    sim.spread(c, "faith", f.id, 4)
    for o in sim.cities: if o != c and sim.world.near(o.at, c.at) < 7.0: sim.spread(o, "faith", f.id, 2)
  "Merchant fair": f.stock.Gold += 30 + 4 * sim.luxuries(c).size()
  "Scholars' debate": if f.target: f.progress[f.target] = f.progress.get(f.target, 0.0) + 2.5
  "Art salon":
   sim.honor(f, 20)
   f.tourism += 20
  "Inoculation":
   c.erase("plague")
   c.loyalty = minf(100.0, c.get("loyalty", 100.0) + 20.0)
  "Film festival":
   f.tourism += 45
   for o in sim.cities: if o.at in f.seen: sim.spread(o, "culture", f.id, 2)
  "Rewilding":
   sim.society.warming = maxf(0.0, sim.society.warming - 0.05)
   sim.honor(f, 10)
  "Coin wealth": f.stock.Gold += 7
  "Fund study": if f.target: f.progress[f.target] = f.progress.get(f.target, 0.0) + 0.4
  "Patronage": sim.honor(f, 2)
  "Clean skies": sim.society.warming = maxf(0.0, sim.society.warming - 0.2)
 sim.act("project")
 if k in ROAD: for o in sim.players: if o.id != f.id: sim.log_event(o.id, "%s completed the %s project" % [sim.label(f.id), k])

## What stands between a people and the solar system, as [step, finished].
static func road(sim, f):
 var out = [["Build a launch pad", pad(sim, f) >= 0 or not f.projects.is_empty()]]
 for k in ROAD.slice(0, 3): out.append([k, done(f, k)])
 return out
