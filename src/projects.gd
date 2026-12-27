extends RefCounted
## Projects: work that leaves an achievement behind instead of a unit or a building. A city takes one on like
## any other order. The road to space runs through them, one after another, from a launch pad.

## Each one opens a step of the road to space, keeps an idle city busy or does something nothing else does.
## name: [discovery, industry, what it does, bill, project that must come first, needs a launch pad]
const ROWS = {
"Satellite": ["Rocketry", 80, "Reveals the whole planet, and lets you draw back far enough to see all of it", {"Components": 2}, "", true],
"Spacewalk": ["Rocketry", 100, "+1 movement for every craft in space", {"Components": 2}, "Satellite", true],
"Moon landing": ["Rocketry", 140, "Opens the view of your star and its worlds", {"Components": 3}, "Satellite", true],
"Orbital station": ["Rocketry", 160, "A station over your home world. Opens space: probes, stations, missions and fleets", {"Components": 4}, "Moon landing", true],
"Lunar port": ["Reusable Heavy-Lift Spacecraft", 180, "+15 science. Craft launch from the Moon a turn sooner", {"Components": 4}, "Orbital station", true],
"Star ark": ["Interstellar Propulsion", 260, "+30 industry", {"Components": 6}, "Lunar port", true],
"Exodus": ["Galactic Charter", 480, "Launch a galactic civilization", {"Components": 10}, "Star ark", true],
"Harvest festival": ["Agriculture", 24, "+6 culture, and this city grows more loyal", {}, "", false],
"Public works": ["Masonry", 34, "+25 loyalty here, and wounds to the walls are mended", {"Stone": 3}, "", false],
"World's fair": ["Mechanization", 150, "+40 culture and +60 tourism", {"Steel": 3}, "", false],
"Seed vault": ["Ecology", 160, "Plague and famine do half the harm to your people, for good", {"Steel": 3}, "", false],
"Clean skies": ["Renewble Energy", 200, "Cools the planet by a fifth of a degree", {"Aluminium": 3}, "", false],
"Atmospheric cooling": ["Climate Control", 220, "Draws 0.03° of warming out of the sky each turn, for good. Twice that with Planetary Engineering", {"Aluminium": 3}, "", false],
"Weather control": ["Climate Control", 200, "Storms, floods, fires and droughts strike your cities a quarter as often and a grade weaker, for good", {"Aluminium": 3}, "", false],
"Inoculation": ["Pharmacology", 120, "This city's sick recover, and +20 loyalty here", {}, "", false],
"Coin wealth": ["Currency", 14, "Steady work. Turns industry into gold until you order something else", {}, "", false],
"Fund research": ["Writing", 14, "Steady work. Turns industry into progress on what you research", {}, "", false],
"Patronage": ["Drama", 14, "Steady work. Turns industry into culture", {}, "", false]}
## Work a city can be left to: it starts over by itself until the queue holds something else.
const STEADY = ["Coin wealth", "Fund research", "Patronage"]
## These can be done once by each people. The rest may be repeated.
const ONCE = ["Satellite", "Spacewalk", "Moon landing", "Orbital station", "Lunar port", "Star ark", "Exodus", "Seed vault", "Atmospheric cooling", "Weather control"]
const ROAD = ["Satellite", "Spacewalk", "Moon landing", "Orbital station", "Lunar port", "Star ark", "Exodus"]
const PAD = "Launch pad"

static func pad(sim, f):
 for c in sim.towns(f.id): for i in sim.territory(c): if sim.world.tiles[i].improvement == PAD: return i
 return -1

## Work it takes. Orders on the ground cost twice what the table says, like everything else a city makes.
static func price(k): return ROWS[k][1] * (1 if k in ROAD else 2)

static func done(f, k): return k in f.projects

## The view of the star system opens once a people has walked on the Moon. Everything done out there starts from the
## station over the home world.
static func stargazing(f): return f != null and "Moon landing" in f.projects
static func spacefaring(f): return f != null and "Orbital station" in f.projects
## What still keeps a people on the ground, for a button that waits on it.
static func waits(f): return "Complete the Moon landing first" if not stargazing(f) else "Complete the Orbital station project first"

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
 match k:
  "Satellite": sim.refresh_vision(f)
  "Orbital station": sim.Realms.stations(f)[sim.system.home_body()] = sim.turn
  "Harvest festival":
   sim.honor(f, 6)
   c.loyalty = minf(100.0, c.get("loyalty", 100.0) + 15.0)
  "Public works":
   c.loyalty = minf(100.0, c.get("loyalty", 100.0) + 25.0)
   c.hp = sim.city_max(c)
   c.armor = sim.armor_max(c)
  "World's fair":
   sim.honor(f, 40)
   f.tourism += 60
  "Inoculation":
   c.erase("plague")
   c.loyalty = minf(100.0, c.get("loyalty", 100.0) + 20.0)
  "Coin wealth": f.stock.Gold += 7
  "Fund research": if f.target: f.progress[f.target] = f.progress.get(f.target, 0.0) + 0.4
  "Patronage": sim.honor(f, 2)
  "Clean skies": sim.society.warming = maxf(0.0, sim.society.warming - 0.2)
 sim.act("project")
 if k in ROAD: for o in sim.players: if o.id != f.id: sim.log_event(o.id, "%s completed the %s project" % [sim.label(f.id), k])

## What stands between a people and the solar system, as [step, finished].
static func road(sim, f):
 var out = [["Build a launch pad", pad(sim, f) >= 0 or not f.projects.is_empty()]]
 for k in ["Satellite", "Moon landing", "Orbital station"]: out.append([k, done(f, k)])
 return out
