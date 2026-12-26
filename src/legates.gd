extends RefCounted
## Governors beyond the home world. The ground's rules hold one scale up: each is posted to a world, a star system or a
## galaxy, settles in, serves, learns and is promoted. An order keeps as many governors as it keeps laws, and what a
## governor gives is worth more on a star than on a world, and more again in a galaxy.
##
## f.sky.legates: [{name, place ("" or a name), wait (turns until in office), xp, traits: [[line, step]]}]
const SETTLE = 3
const LEVELS = [10, 26, 50, 82, 122]
## name: [species ("" is human), calling, words, [scale where they are at home, what that adds, words for it]]
const POOL = {
"Halima Voss": ["", "Dockmaster", "Dockmaster of the nine docks", ["planetary", {"prod": 4}, "Nine docks"]],
"Ren Ishikawa": ["", "Gardener", "Keeper of gardens under glass", ["planetary", {"food": 4, "mood": 5}, "Soil made by hand"]],
"Cassius Thorne": ["", "Marshal", "Marshal of the dark side", ["stellar", {"guard": 60}, "Night watch"]],
"Ottoline Grey": ["", "Magistrate", "Magistrate of the short laws", ["stellar", {"loyal": 2}, "Short laws"]],
"Kwame Solari": ["", "Trade prince", "Prince of the open market", ["galactic", {"gold": 4}, "Every door open"]],
"Ix of the Long Count": ["Mantid", "Comptroller", "Comptroller who counts in base six", ["planetary", {"gold": 5}, "The long count"]],
"Tidewife Ulloo": ["Cephalid", "Scholar", "Scholar of eight open books", ["stellar", {"sch": 3}, "Eight books at once"]],
"Warden Skarr": ["Saurian", "Marshal", "Warden of a wall nobody has crossed", ["galactic", {"guard": 60, "loyal": 1}, "The uncrossed wall"]],
"Sower Mott": ["Fungal", "Gardener", "Sower whose garden is one mind", ["galactic", {"growth": 40, "food": 2}, "One garden"]],
"Facet Nine": ["Crystalline", "Cantor", "Cantor of a choir made of light", ["stellar", {"cult": 3, "preach": 3}, "The choir of light"]]}
## line: [icon, three steps of [name, effects]]. "work" is a share of what the residents make, "build" a share off the time of works.
const LINES = {
"Industry": ["factory", [["Shift boss", {"prod": 2}], ["Master of works", {"build": 25}], ["Captain of industry", {"prod": 4, "work": 20}]]],
"Gardens": ["granary", [["Dome gardener", {"food": 3}], ["Water keeper", {"growth": 30}], ["Green thumb of a world", {"food": 5, "mood": 8}]]],
"Commerce": ["bank", [["Dock dues", {"gold": 3}], ["Exchange", {"gold": 5}], ["Free port", {"gold": 6, "work": 15}]]],
"Learning": ["school", [["Tutor", {"sch": 2}], ["Observatory keeper", {"sch": 3}], ["Rector of the far schools", {"sch": 5}]]],
"Arts": ["masks", [["Patron", {"cult": 2}], ["Festival maker", {"cult": 2, "mood": 6}], ["Muse", {"cult": 5}]]],
"Defense": ["walls", [["Watch captain", {"guard": 40}], ["Shield keeper", {"guard": 60}], ["Unbroken", {"guard": 100, "loyal": 1}]]],
"Order": ["court", [["Mediator", {"loyal": 1}], ["Listener", {"mood": 12}], ["Beloved", {"loyal": 3, "mood": 8}]]],
"Faith": ["temple", [["Chaplain", {"preach": 2}], ["Almoner", {"preach": 3, "food": 2}], ["Saintly", {"preach": 5, "cult": 3}]]]}
## What grows with the size of the place. The rest is the same everywhere.
const GROWS = ["food", "prod", "sch", "gold", "cult", "guard"]
const SAYS = {"food": "+%d food", "prod": "+%d production", "sch": "+%d science", "gold": "+%d gold", "cult": "+%d culture", "guard": "+%d defense", "mood": "+%d contentment", "loyal": "+%d loyalty a turn", "growth": "+%d%% growth",
 "preach": "+%d%% faith a turn", "work": "+%d%% from residents", "build": "Works are built %d%% faster"}

static func words(r, size = 1): return ", ".join(r.keys().map(func(k): return SAYS[k] % (r[k] * (size if k in GROWS else 1))))

static func list(f):
 var s = f.get("sky", {})
 if not s.has("legates"): s.legates = []
 return s.legates

## As many as the order keeps laws. Offices once given are not taken back.
static func seats(sim, f):
 f.sky.offices = maxi(f.sky.get("offices", 0), mini(sim.Heavens.slots(f), POOL.size()))
 return f.sky.offices
static func vacant(sim, f): return maxi(0, seats(sim, f) - list(f).size())

static func level(g): return 1 + LEVELS.filter(func(x): return g.xp >= x).size()
static func due(g): return level(g) - g.traits.size()
static func row(t): return LINES[t[0]][1][t[1]]
static func seated(g): return g.place != "" and g.wait <= 0

## The first choice is among three opening steps. Later ones follow what the governor knows.
static func offers(sim, g):
 if due(g) <= 0: return []
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, g.name, g.traits.size(), "legate"])
 var ready = []
 for k in LINES:
  var step = g.traits.filter(func(t): return t[0] == k).size()
  if step < 3 and (step == 0 or level(g) > step): ready.append([k, step])
 var out = ready.filter(func(t): return t[1] > 0).slice(0, 2)
 ready = ready.filter(func(t): return t not in out)
 while out.size() < 3 and ready: out.append(ready.pop_at(rng.randi() % ready.size()))
 return out

## Aliens serve only those who have met an alien people. Nobody serves two realms.
static func able(sim, f):
 var met = not sim.ties.contacts(f).is_empty()
 return POOL.keys().filter(func(k): return (met or POOL[k][0] == "") and not sim.players.any(func(o): return o.has("sky") and list(o).any(func(g): return g.name == k)))

static func recruit(sim, f):
 if vacant(sim, f) <= 0: return "An order that holds more laws keeps more governors"
 var who = able(sim, f)
 if who.is_empty(): return "Everyone fit to govern already serves"
 var name = who[absi(hash([sim.world.world_seed, f.id, list(f).size(), "legate"])) % who.size()]
 list(f).append({"name": name, "place": "", "wait": 0, "xp": 0, "traits": []})
 sim.log_event(f.id, "%s entered your service as a governor in space" % name)
 return ""

static func promote(sim, g, t):
 if t not in offers(sim, g): return "Not offered"
 g.traits.append(t)
 return ""

static func of(f, place):
 for g in list(f): if g.place == place and place != "": return g
 return null

## How long until they would be in office there: the journey, and the time to settle in.
static func journey(sim, g, place): return SETTLE + (sim.Realms.haul(sim, g.place if g.place else sim.Heavens.hub(sim), place) if g.place != place else 0)
static func post(sim, f, g, place):
 if place == g.place: return ""
 if place != "" and place not in sim.Heavens.places(sim, f): return "Governors serve where your people live"
 var days = journey(sim, g, place) if place else 0
 var was = of(f, place)
 if was:
  was.place = ""
  was.wait = 0
 g.place = place
 g.wait = days
 if place: sim.log_event(f.id, "%s left to govern %s   ·   in office on turn %d" % [g.name, place, sim.turn + days])
 return ""

## All that a governor in office adds to a place, by key.
static func gifts(g): return g.traits.map(func(t): return row(t)[1])
static func sum(sim, f, place, key):
 var g = of(f, place)
 if g == null or not seated(g): return 0.0
 var scale = sim.Heavens.scale_of(sim, place)
 var n = 0.0
 for r in gifts(g): n += r.get(key, 0)
 var own = POOL[g.name][3]
 if own[0] == scale: n += own[1].get(key, 0)
 return n * (sim.Heavens.rank(scale) if key in GROWS else 1)

static func turn(sim, f):
 seats(sim, f)
 var lived = sim.Heavens.places(sim, f)
 for g in list(f):
  if g.place and g.place not in lived:
   sim.log_event(f.id, "%s came home. %s is no longer yours to govern" % [g.name, g.place])
   g.place = ""
   g.wait = 0
  if g.place == "": continue
  if g.wait > 0:
   g.wait -= 1
   if g.wait == 0: sim.log_event(f.id, "%s took office in %s" % [g.name, g.place])
   continue
  var was = level(g)
  g.xp += 1 + int(sim.Townships.people(sim, f, sim.Heavens.scale_of(sim, g.place), g.place) / 8.0)
  if level(g) > was: sim.log_event(f.id, "%s has earned a promotion" % g.name)

## The computer peoples send the best they have to where most people live.
static func think(sim, f):
 while vacant(sim, f) > 0 and recruit(sim, f) == "": pass
 for g in list(f):
  while offers(sim, g): promote(sim, g, offers(sim, g)[0])
  if g.place: continue
  var spots = sim.Heavens.places(sim, f).filter(func(k): return of(f, k) == null)
  spots.sort_custom(func(a, b): return sim.Townships.people(sim, f, sim.Heavens.scale_of(sim, a), a) > sim.Townships.people(sim, f, sim.Heavens.scale_of(sim, b), b))
  if spots: post(sim, f, g, spots[0])

## An empty office, a promotion not chosen, or a governor without a place while one is free.
static func waiting(sim, f):
 return vacant(sim, f) > 0 and not able(sim, f).is_empty() or list(f).any(func(g): return due(g) > 0 or g.place == "" and sim.Heavens.places(sim, f).any(func(k): return of(f, k) == null))
