extends RefCounted
## Projects: work that leaves an achievement behind instead of a unit or a building. A city takes one on like
## any other order. The road to space runs through them, one after another, from a launch pad.

## These open a step of the road to space, keep an idle city busy or do something nothing else does.
## name: [discovery, industry, what it does, bill, project that must come first, needs a launch pad]
const SPECIAL = {
"Satellite": ["Rocketry", 80, "Reveals the whole planet, and lets you draw back far enough to see all of it", {"Components": 2}, "", true],
"Spacewalk": ["Rocketry", 100, "+1 movement for every craft in space", {"Components": 2}, "Satellite", true],
"Moon landing": ["Rocketry", 140, "Opens the view of your star and its worlds", {"Components": 3}, "Satellite", true],
"Orbital station": ["Rocketry", 160, "A station over your home world. Opens space: probes, stations, missions and fleets", {"Components": 4}, "Moon landing", true],
"Lunar port": ["Reusable Heavy-Lift Spacecraft", 180, "+15 science. Craft launch from the Moon a turn sooner", {"Components": 4}, "Orbital station", true],
"Star ark": ["Interstellar Propulsion", 260, "+30 industry", {"Components": 6}, "Lunar port", true],
"Exodus": ["Galactic Charter", 480, "Launch a galactic civilization", {"Components": 10}, "Star ark", true],
"Seed vault": ["Ecology", 160, "Plague and famine do half the harm to your people, for good", {"Steel": 3}, "", false],
"Clean skies": ["Renewble Energy", 200, "Cools the planet by a fifth of a degree", {"Aluminium": 3}, "", false],
"Atmospheric cooling": ["Climate Control", 220, "Puts the climate in your hands, for good: the world moves 0.03° a turn toward the warmth you choose in the Environment menu. Twice that with Planetary Engineering", {"Aluminium": 3}, "", false],
"Weather control": ["Climate Control", 200, "Choose the weather over your land in the Environment menu, for good: calm skies, or rain on time", {"Aluminium": 3}, "", false],
"Coin wealth": ["Currency", 14, "Steady work. Turns industry into gold until you order something else", {}, "", false],
"Fund research": ["Writing", 14, "Steady work. Turns industry into progress on what you research, up to half as fast again as your scholars can go", {}, "", false],
"Patronage": ["Drama", 14, "Steady work. Turns industry into culture", {}, "", false]}

## The common projects. Each part of a people's life has one for every age, from the age in which it begins: the discovery
## that brings it, what it is called and its picture. A newer one takes the place of the one before.
const CHAINS = {
"Culture": [["Tales by the fire", "Language", "flame"], ["Painted cave", "Cave Art", "portrait"], ["Carved totems", "Construction", "masks"], ["Song of the ancestors", "Mythology", "note"], ["Epic recital", "Literature", "epic"], ["Drama festival", "Drama", "stage"], ["Illuminated books", "Paper", "quill"], ["Mystery plays", "Theater", "masks"], ["Great fresco", "Painting", "portrait"], ["Salon of pictures", "Photography", "museum"], ["Jazz nights", "Telecommunications", "horn"], ["Film festival", "Television", "stage"], ["Shared dream", "Neural Web", "eye"], ["Charter pageant", "Galactic Charter", "procession"], ["Chorus of worlds", "Universal Law", "note"]],
"Science": [["Toolmaking lessons", "Stone Tools", "bone"], ["Kiln trials", "Pottery", "flame"], ["Seed trials", "Agriculture", "wheat"], ["Star counting", "Calendar", "sky"], ["Clay archive", "Writing", "tablets"], ["Circle of philosophers", "Philosophy", "wisdom"], ["House of algebra", "Algebra", "scrolls"], ["Reckoning tables", "Zero", "scrolls"], ["Star charts", "Astronomy", "observatory"], ["Royal society", "Scientific Method", "microscope"], ["Atom smasher", "Nuclear Physics", "lab"], ["Supercomputer run", "Computers", "chip"], ["Quantum survey", "Quantum Computing", "quantum"], ["Dark sky survey", "Dark Energy", "observatory"], ["The last question", "Technological Singularity", "halo"]],
"Food": [["Great hunt", "Hunting & Gathering", "hunter_gatherer"], ["Smoked fish", "Fishing", "fish_trap"], ["Communal sowing", "Agriculture", "wheat"], ["Ox teams", "Wheel", "wagons"], ["Irrigation ditches", "Masonry", "levee"], ["Iron plows", "Iron", "wheat"], ["Mill days", "Machines", "windmill"], ["Walled orchards", "Architecture", "tree"], ["New crops", "Cartography", "wheat"], ["Botanic garden", "Botany", "garden"], ["Tractor drive", "Internal Combustion", "ranch"], ["Green farming", "Ecology", "recycle"], ["Cloned harvest", "Genetic Engineering", "wheat"], ["Orbital greenhouses", "Stellar Megastructures", "orbital"], ["Matter kitchens", "Technological Singularity", "feast"]],
"Happiness": [["Night of drums", "Music", "flame"], ["Feast of the dogs", "Domestication", "feast"], ["Harvest festival", "Agriculture", "festival"], ["Chariot races", "Wheel", "chariot"], ["Regatta", "Sailing", "galley"], ["Athletic games", "Engineering", "colosseum"], ["Tournament", "Stirrup", "knight"], ["Fireworks", "Gunpowder", "festival"], ["Street carnival", "Printing Press", "masks"], ["Opening of the zoo", "Zoology", "elephant"], ["City of lights", "Electricity", "lamp"], ["Music festival", "Social Media", "note"], ["Weightless games", "Artificial Gravity", "orbit"], ["Solar regatta", "Space Navigation", "solar"], ["Feast of all minds", "Universal Consciousness", "feast"]],
"Health": [["Healing rite", "Shamanism", "antlers"], ["Herb gathering", "Herblism", "lotus"], ["Clean wells", "Masonry", "aqueduct"], ["House calls", "Medicine", "heal"], ["Apothecary's stock", "Alchemy", "heal"], ["Street drains", "Architecture", "aqueduct"], ["Lessons in anatomy", "Anatomy", "hospital"], ["Soap for all", "Chemistry", "bath"], ["Inoculation", "Pharmacology", "plague"], ["Clean air week", "Renewble Energy", "turbine"], ["New organs", "Regenerative Medicine", "hospital"], ["Tireless doctors", "Superintelligent Systems", "chip"], ["Age without sickness", "Technological Singularity", "heal"]],
"Order": [["Oath to the chief", "Hierarchy", "crown"], ["Public works", "Masonry", "builder"], ["Road gangs", "Engineering", "path"], ["Shire court", "Paper", "court"], ["New gatehouse", "Architecture", "splitgate"], ["Census", "Printing Press", "scrolls"], ["Town gazette", "Newspapers", "press"], ["Works program", "Steel", "builder"], ["Watchful streets", "Automation", "eye"], ["Settlers' charter", "Stellar Constitution", "scrolls"], ["Star passport", "Galactic Charter", "court"], ["Lasting covenant", "Universal Law", "council"]],
"Gold": [["Minting day", "Currency", "market"], ["Glass fair", "Glassmaking", "market"], ["Horse fair", "Stirrup", "stable"], ["Spice fair", "Compass", "caravanserai"], ["Bond issue", "Banking", "bank"], ["Share offering", "Stocks", "stocks"], ["Oil boom", "Petroleum", "derrick"], ["Online bazaar", "Internet", "market"], ["Token sale", "Cryptocurrency", "chip"], ["Star freight", "Interstellar Propulsion", "spaceport"], ["Exchange of worlds", "Universal Law", "stocks"]],
"Religion": [["Temple procession", "Religion", "procession"], ["Oracle's day", "Philosophy", "delphi"], ["Council of the learned", "Theology", "mitre"], ["Cathedral mass", "Architecture", "notre"], ["Great disputation", "Scholasticism", "monk"], ["Printed scripture", "Newspapers", "press"], ["Radio sermon", "Telecommunications", "horn"], ["World day of prayer", "Television", "pray"], ["Pilgrimage of the mind", "Transhumanism", "halo"], ["Vigil among the stars", "Space Navigation", "candles"], ["Communion of minds", "Universal Consciousness", "pray"]],
"Military": [["War dance", "Animal Husbandry", "club"], ["Copper muster", "Metallurgy", "axe"], ["Shield drill", "Bronze", "shield"], ["Legion drill", "Iron", "legion"], ["Riding school", "Stirrup", "horseman"], ["Powder trials", "Gunpowder", "musket"], ["Naval review", "Cartography", "galleon"], ["War college", "Scientific Method", "barracks"], ["Air show", "Aviation", "plane"], ["Field maneuvers", "Global Positioning", "tank"], ["Exosuit trials", "Nueral Chip", "mech"], ["Simulated wars", "Superintelligent Systems", "chip"], ["Grand deterrent", "Big Bang Singularity", "nuke"]],
"Diplomacy": [["State visit", "Diplomacy", "court"], ["Peace congress", "Newspapers", "council"], ["Red telephone", "Telecommunications", "horn"], ["Summit of leaders", "Television", "council"], ["Assembly of worlds", "Stellar Constitution", "council"], ["Envoys to the stars", "Galactic Charter", "spaceport"], ["Universal accord", "Universal Law", "court"]],
"Tourism": [["Grand tour", "Photography", "eiffel"], ["World's fair", "Mechanization", "eiffel"], ["Jet holidays", "Jet Engine", "jet"], ["Low orbit cruise", "Reusable Heavy-Lift Spacecraft", "orbital"], ["Nebula cruise", "Interstellar Propulsion", "warp"], ["Tour of the first light", "Big Bang Singularity", "sky"]]}
const FIRST = {"Culture": 0, "Science": 0, "Food": 0, "Happiness": 0, "Health": 2, "Order": 3, "Gold": 4, "Religion": 4, "Military": 2, "Diplomacy": 8, "Tourism": 9}
const WORK = [10, 12, 15, 18, 24, 30, 38, 48, 60, 75, 95, 120, 150, 185, 225]
const LASTS = 12
## What a project of a kind is worth in an age.
static func worth(kind, age):
 match kind:
  "Culture": return 3 + roundi(WORK[age] * 0.35)
  "Food": return 5 + roundi(WORK[age] * 0.3)
  "Happiness": return 8 + int(age / 2.0)
  "Health": return 10 + age
  "Order": return 20
  "Gold": return roundi(WORK[age] * 0.8)
  "Religion": return 2 + int(age / 3.0)
  "Military": return 4 + age
  "Diplomacy": return 5
  "Tourism": return roundi(WORK[age] * 0.5)
 return 0
static func says(kind, age):
 var n = worth(kind, age)
 match kind:
  "Culture": return "+%d culture" % n
  "Science": return "A fifth of a technology, worked into your research over a few turns"
  "Food": return "+%d food for this city" % n
  "Happiness": return "+%d happiness here for %d turns" % [n, LASTS]
  "Health": return "+%d health here for %d turns, and the sick recover" % [n, LASTS]
  "Order": return "+%d loyalty here, and wounds to the city and its walls are mended" % n
  "Gold": return "+%d gold" % n
  "Religion": return "Your faith wins %d residents here and one in each of your other cities" % n
  "Military": return "Troops on this city's land heal 40 HP and gain %d experience" % n
  "Diplomacy": return "Every people you have met thinks %d better of you" % n
  "Tourism": return "+%d tourism and +%d culture" % [n, int(n / 3.0)]
 return ""
## Everything a city can take on, the common projects first: {name: [as above]}.
## COMMON is {name: [kind, place in its chain, age, picture]}.
static var COMMON = {}
static var ROWS = all()
static func all():
 var out = {}
 for kind in CHAINS:
  for j in CHAINS[kind].size():
   var e = CHAINS[kind][j]
   var age = FIRST[kind] + j
   COMMON[e[0]] = [kind, j, age, e[2]]
   out[e[0]] = [e[1], WORK[age], says(kind, age), {}, "", false]
 out.merge(SPECIAL)
 return out
## The newest project of a kind that a people knows how to do, or "".
static func newest(sim, f, kind):
 for j in range(CHAINS[kind].size() - 1, -1, -1): if sim.has(CHAINS[kind][j][1], f): return CHAINS[kind][j][0]
 return ""
## What a governor takes on when nothing is left to build: the kind their aim calls for, or each in turn.
const AIMS = {"Growth": ["Food", "Health"], "Industry": ["Order", "Gold"], "Gold": ["Gold", "Tourism"], "Science": ["Science"], "Culture": ["Culture", "Religion"], "Military": ["Military", "Order"]}
static func pick(sim, c, aim):
 var kinds = AIMS.get(aim, CHAINS.keys())
 for j in kinds.size():
  var k = newest(sim, sim.players[c.owner], kinds[(sim.turn + c.at + j) % kinds.size()])
  if k and check(sim, sim.players[c.owner], c, k) == "": return k
 return ""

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

static func exodus_wait(sim): return int(0.75 * sim.age_length()) if sim.options.get("even", false) else 100
## Why a city cannot take this on, or "".
static func check(sim, f, c, k):
 var row = ROWS[k]
 # A campaign that opens in a space age has everything the exodus needs, so it has to wait its time.
 if k == "Exodus" and sim.options.has("outset_turn") and sim.turn < sim.options.outset_turn + exodus_wait(sim): return "Your people are not ready to leave. Possible from turn %d" % (sim.options.outset_turn + exodus_wait(sim))
 if not sim.has(row[0], f): return "Learn " + row[0]
 if k in ONCE and done(f, k): return "Already done"
 if COMMON.has(k):
  var kind = COMMON[k][0]
  var now = newest(sim, f, kind)
  if now != k: return "%s has taken its place" % now
  if kind == "Religion" and not f.get("faith", ""): return "Found a religion first"
  if kind == "Science" and not f.get("target", ""): return "Choose something to research first"
  if kind == "Gold" and not sim.has("Currency", f): return "Learn Currency"
  if kind == "Diplomacy" and not sim.players.any(func(o): return o.id != f.id and sim.met(f, o)): return "You have met nobody yet"
 if row[4] and not done(f, row[4]): return "Complete %s first" % row[4]
 if row[5] and pad(sim, f) < 0: return "Build a launch pad first"
 if k in ONCE and sim.towns(f.id).any(func(o): return (o != c) and (o.job == k or k in o.get("queue", []))): return "Another city is working on it"
 if k == "Exodus" and sim.exodus_missing(f): return "Needs " + sim.exodus_missing(f)
 return ""

static func finish(sim, f, c, k):
 if k in ONCE: f.projects.append(k)
 if COMMON.has(k): common(sim, f, c, k)
 match k:
  "Satellite": sim.refresh_vision(f)
  "Orbital station": sim.Realms.stations(f)[sim.system.home_body()] = sim.turn
  "Coin wealth": f.stock.Gold += 7
  "Fund research": sim.lore.help(f, 0.4)
  "Patronage": sim.honor(f, 2)
  "Clean skies": sim.society.warming = maxf(0.0, sim.society.warming - 0.2)
 sim.act("project")
 if k in ROAD: for o in sim.players: if o.id != f.id: sim.log_event(o.id, "%s completed the %s project" % [sim.label(f.id), k])

static func common(sim, f, c, k):
 var kind = COMMON[k][0]
 var n = worth(kind, COMMON[k][2])
 match kind:
  "Culture": sim.honor(f, n)
  "Science": sim.lore.help(f, 1.2)
  "Food": sim.gain(f, "Food", n, c)
  "Happiness": c.cheer = [n, sim.turn + LASTS]
  "Health":
   c.tonic = [n, sim.turn + LASTS]
   c.erase("plague")
  "Order":
   c.loyalty = minf(100.0, c.get("loyalty", 100.0) + n)
   c.hp = sim.city_max(c)
   c.armor = sim.armor_max(c)
  "Gold": f.stock.Gold += n
  "Religion": for o in sim.towns(f.id): sim.spread(o, "faith", f.id, n if o == c else 1)
  "Military":
   var land = sim.territory(c)
   for u in sim.troops(f.id):
    if u.at not in land or not sim.Warfare.fights(sim, u): continue
    u.hp = mini(sim.full_hp(u), u.hp + 40)
    u.xp += n
  "Diplomacy": for o in sim.players: if o.id != f.id and sim.met(f, o): sim.shift(f, o.id, n)
  "Tourism":
   f.tourism += n
   sim.honor(f, int(n / 3.0))

## What stands between a people and the solar system, as [step, finished].
static func road(sim, f):
 var out = [["Build a launch pad", pad(sim, f) >= 0 or not f.projects.is_empty()]]
 for k in ["Satellite", "Moon landing", "Orbital station"]: out.append([k, done(f, k)])
 return out
