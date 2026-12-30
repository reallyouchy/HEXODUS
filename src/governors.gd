extends RefCounted
## Governors are officials posted to a city, or to a world, star system or galaxy where people live. Each makes its city better at what they know, and learns more
## the longer they serve. Newer governments keep more of them. A new posting takes a few turns to settle in.
##
## f.governors: [{name, city (tile or -1), place (a name, for a post beyond the home world), ready (turn), xp, traits, offer}]
const SETTLE = 3
## The discovery that opens the first office.
const FIRST = "Government"
const LEVELS = [10, 26, 50, 82, 122]
## name: [face, calling]. The order in which they enter service.
const POOL = {
"Amara": ["Quartermaster", "Quartermaster of the old granaries"], "Baldric": ["Marshal", "Marshal of the border forts"], "Chiyo": ["Architect", "Architect of bridges and halls"],
"Dario": ["Financier", "Financier who never lost a ledger"], "Esi": ["Scholar", "Scholar of three academies"], "Farouk": ["Envoy", "Envoy with a friend in every port"],
"Ingrid": ["Magistrate", "Magistrate feared by smugglers"], "Joaquin": ["Impresario", "Impresario of the great festivals"], "Kamala": ["Physician", "Physician to the crowded quarters"],
"Lucan": ["Prelate", "Prelate of the open doors"],
"Halima Voss": ["Dockmaster", "Dockmaster of the nine docks"], "Ren Ishikawa": ["Gardener", "Keeper of gardens under glass"], "Cassius Thorne": ["Marshal", "Marshal of the dark side"], "Ottoline Grey": ["Magistrate", "Magistrate of the short laws"],
"Kwame Solari": ["Trade prince", "Prince of the open market"], "Ix of the Long Count": ["Comptroller", "Comptroller who counts in base six"], "Tidewife Ulloo": ["Scholar", "Scholar of eight open books"],
"Warden Skarr": ["Warden", "Warden of a wall nobody has crossed"], "Sower Mott": ["Gardener", "Sower whose garden is one mind"], "Facet Nine": ["Cantor", "Cantor of a choir made of light"]}
## Those from Halima Voss on enter service in the Planetary age, and the ones of other species once a people knows an alien one.
const LATER = 12
## line: three steps, each [name, text, effects]. Shares are percentages; the rest are plain amounts.
const LINES = {
"Industry": ["factory", [["Foreman", "+15% industry", {"prod%": 15}], ["Master builder", "Wonders and buildings cost 15% less here", {"build%": 15}], ["Captain of industry", "+30% industry", {"prod%": 30}]]],
"Harvest": ["granary", [["Steward of fields", "+4 food", {"food": 4}], ["Irrigator", "+20% food and +6 health", {"food%": 20, "health": 6}], ["Breadbasket", "+8 food and +10 health", {"food": 8, "health": 10}]]],
"Commerce": ["bank", [["Tax reform", "+20% gold", {"gold%": 20}], ["Guild ties", "+6 gold", {"gold": 6}], ["Free port", "+35% gold", {"gold%": 35}]]],
"Learning": ["school", [["Librarian", "+15% science", {"sci%": 15}], ["Grants", "+5 science", {"sci": 5}], ["Rector", "+30% science", {"sci%": 30}]]],
"Arts": ["masks", [["Patron", "+20% influence", {"cult": 2}], ["Curator", "+4 tourism and +10% influence", {"tour": 4, "cult": 1}], ["Muse", "+60% influence", {"cult": 6}]]],
"Defense": ["walls", [["Castellan", "+30 city armor", {"armor": 30}], ["Garrison drill", "+12 city strength", {"guard": 12}], ["Unbroken", "The city mends 8 a turn even under siege", {"mend": 8, "armor": 30}]]],
"Command": ["barracks", [["Drill sergeant", "New troops start with 4 XP", {"xp": 4}], ["Armorer", "Troops cost 20% less here", {"army%": 20}], ["War college", "New troops start with 10 more XP", {"xp": 10}]]],
"Order": ["court", [["Magistrate", "-12 crime and steadier loyalty", {"crime": 12, "loyal": 3}], ["Conciliator", "+10 happiness", {"happy": 10}], ["Beloved", "+8 loyalty a turn and +8 happiness", {"loyal": 8, "happy": 8}]]],
"Welfare": ["hospital", [["Clean wells", "+10 health", {"health": 10}], ["Tenements", "+12 health", {"health": 12}], ["Garden city", "+15 health, +5 happiness and half the pollution", {"health": 15, "happy": 5, "clean": 50}]]],
"Faith": ["temple", [["Chaplain", "Faith spreads 2 further", {"faith": 2}], ["Almoner", "+3 gold and +3 food in a faithful city", {"gold": 3, "food": 3}], ["Saintly", "+30% influence and faith spreads 3 further", {"cult": 3, "faith": 3}]]],
"Trade": ["harbor", [["Harbor master", "+3 gold and +2 food", {"gold": 3, "food": 2}], ["Broker", "+15% gold and +2 industry", {"gold%": 15, "prod": 2}], ["Emporium", "+8 gold and +4 influence steps", {"gold": 8, "cult": 4}]]]}

static func list(f):
 if not f.has("governors"): f.governors = []
 return f.governors

## One for the first government and one more for every two ages a government is newer. Lost offices are not refilled.
static func seats(sim, f):
 # Nobody governs for others before there is such a thing as government. Whoever already serves stays.
 if FIRST not in f.tech: return f.get("gov_seats", 0)
 if not sim.GOVS.has(f.gov): return f.get("gov_seats", 0)
 var n = 1 + int(maxi(0, sim.address(sim.GOVS[f.gov][0])[0] - 3) / 2.0) + int(sim.GOVS[f.gov][1] >= 3)
 f.gov_seats = maxi(f.get("gov_seats", 0), mini(n, POOL.size()))
 return f.gov_seats

static func none(sim, f): return "Your first government brings your first governor" if FIRST in f.tech else "Learn %s to appoint your first governor" % FIRST

static func vacant(sim, f): return maxi(0, seats(sim, f) - list(f).size())

static func level(g):
 var n = 1
 for x in LEVELS: if g.xp >= x: n += 1
 return n

## Promotions earned but not chosen yet.
static func due(g): return level(g) - g.traits.size()

## A trait is [line, step]. The first choice is among three opening steps; later ones follow what the governor knows.
static func offers(sim, g):
 if due(g) <= 0: return []
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, g.name, g.traits.size(), "governor"])
 var open = []
 for k in LINES:
  var step = g.traits.filter(func(t): return t[0] == k).size()
  if step < 3 and (step == 0 or level(g) > step): open.append([k, step])
 var known = open.filter(func(t): return t[1] > 0)
 var out = known.slice(0, 2)
 while out.size() < 3 and out.size() < open.size():
  var pick = open[rng.randi() % open.size()]
  if pick not in out: out.append(pick)
 return out

static func trait_row(t): return LINES[t[0]][1][t[1]]

static func recruit(sim, f):
 if vacant(sim, f) <= 0: return "A newer government keeps more governors" if FIRST in f.tech else "Learn %s to appoint your first governor" % FIRST
 var free = POOL.keys().filter(func(k): return not list(f).any(func(g): return g.name == k) and (POOL.keys().find(k) < 10 or f.age >= LATER and (not sim.Heavens.KIN.has(k) or f.has("stars") and not sim.ties.contacts(f).is_empty())))
 if free.is_empty(): return "Everyone fit to govern already serves"
 var name = free[absi(hash([sim.world.world_seed, f.id, list(f).size()])) % free.size()]
 list(f).append({"name": name, "city": -1, "ready": 0, "xp": 0, "traits": []})
 sim.log_event(f.id, "Governor %s entered your service" % name)
 return ""

static func promote(sim, g, t):
 if t not in offers(sim, g): return "Not offered"
 g.traits.append(t)
 sim.work_cache.clear()
 return ""

static func post(sim, f, g, c):
 if c and (c.owner != f.id or sim.Siege.puppet(c)): return "Governors serve in cities you rule directly"
 for x in list(f): if c and x != g and x.city == c.at: x.city = -1
 if c and g.city == c.at: return ""
 g.city = c.at if c else -1
 g.erase("place")
 g.ready = sim.turn + SETTLE
 sim.work_cache.clear()
 sim.Stewards.settle(sim, f)
 if c: sim.log_event(f.id, "Governor %s left for %s   ·   in office on turn %d" % [g.name, c.name, g.ready])
 return ""

## The same for a world, a star or a galaxy. The way there takes as long as it takes to haul goods.
static func away(sim, g): return SETTLE + (sim.Realms.haul(sim, sim.system.bodies[2].name, g) if g else 0)
## The home world. Whoever is posted there governs every city on it that has no governor of its own.
static func world(sim): return sim.system.bodies[2].name
const WORLD_AGE = 12
## Everywhere beyond a single city that can take a governor: the home world as a whole from the Planetary Age on, each world,
## star and galaxy where people of yours live, and each station, whether over a world, by a star or between the galaxies.
static func posts(sim, f):
 var out = [world(sim)] if f.age >= WORLD_AGE and sim.towns(f.id) else []
 if f.has("space") and f.has("stars"):
  for k in sim.Heavens.places(sim, f) + sim.Realms.stations(f).keys(): if k not in out: out.append(k)
 return out
static func folk(sim, f, place): return sim.towns(f.id).reduce(func(n, c): return n + c.pop, 0) if place == world(sim) else int(sim.Heavens.folk(sim, f, place))
## What a post is called: "All cities of Home", "Orbital station   ·   Rust" or the bare name of a settled place.
static func post_label(sim, f, place):
 if place == world(sim): return "All cities of " + place
 return place if not sim.Realms.station_at(f, place) or sim.Heavens.folk(sim, f, place) >= 1.0 else "%s   ·   %s" % [place, sim.Realms.station_name(sim, sim.Heavens.scale_of(sim, place), place).to_lower()]
## The governor in office over the home world, or null.
static func warden(sim, f):
 var g = of_place(f, world(sim))
 return g if g != null and seated(sim, g) else null
## The governor whose word counts at a place: its own, else the one of its star, else the one of its galaxy.
static func over(sim, f, place):
 var g = of_place(f, place)
 if g != null or not f.get("governors", []).any(func(x): return x.has("place")): return g
 if place == world(sim): return null
 var star = place
 if sim.cosmos.find(place) >= 0: return null
 if sim.galaxy.find(place) < 0:
  star = sim.star_of(place)
  g = of_place(f, star)
  if g != null: return g
 return of_place(f, sim.galaxy.place_of(star))
static func post_far(sim, f, g, place):
 if place not in posts(sim, f): return "Governors serve where your people live or a station of yours stands"
 if g.get("place", "") == place: return ""
 for x in list(f): if x != g and x.get("place", "") == place: x.erase("place")
 g.city = -1
 g.place = place
 g.ready = sim.turn + (SETTLE if place == world(sim) else away(sim, place))
 # To send somebody is to hand the place over to them.
 if f.has("realm"): f.realm.get("kept", {}).erase(place)
 sim.work_cache.clear()
 sim.Stewards.settle(sim, f)
 sim.log_event(f.id, "Governor %s left for %s   ·   in office on turn %d" % [g.name, post_label(sim, f, place), g.ready])
 return ""
static func of_place(f, place):
 for g in f.get("governors", []): if g.get("place", "") == place: return g
 return null
static func post_name(sim, g): return sim.city_at(g.city).name if g.city >= 0 and sim.city_at(g.city) else g.get("place", "")
## What a governor in office does for a place, in the words of a city: garrisons and walls become its defense.
static func at(sim, f, place, key):
 var g = over(sim, f, place)
 if g == null or g.ready > sim.turn: return 0
 return g.traits.reduce(func(n, t): return n + trait_row(t)[2].get(key, 0), sim.Gifts.flat("GOVERNORS", g.name, key))

static func of(sim, c):
 if c.owner >= sim.players.size(): return null
 for g in sim.players[c.owner].get("governors", []): if g.city == c.at: return g
 return null

static func seated(sim, g): return (g.city >= 0 or g.has("place")) and g.ready <= sim.turn

## Whose crafts help a city: the governor who sits in it, or the one who governs the whole world.
static func helper(sim, c):
 var g = of(sim, c)
 return g if g != null or c.owner >= sim.players.size() else warden(sim, sim.players[c.owner])

static func sum(sim, c, key):
 var g = helper(sim, c)
 var n = sim.Boons.sum(sim, c, key)
 if g == null or not seated(sim, g): return n
 for t in g.traits: n += trait_row(t)[2].get(key, 0)
 return n

## [food, industry, science, gold, influence] with a governor in office.
static func yields(sim, c, v):
 v = sim.Boons.yields(sim, c, v)
 var g = helper(sim, c)
 if g == null or not seated(sim, g): return v
 for t in g.traits:
  var e = trait_row(t)[2]
  for j in 5:
   var k = ["food", "prod", "sci", "gold", "cult"][j]
   v[j] += e.get(k, 0) + int(v[j] * e.get(k + "%", 0) / 100.0)
 return v

static func play(sim, f):
 for g in list(f):
  if g.city >= 0 and (sim.city_at(g.city) == null or sim.city_at(g.city).owner != f.id or sim.Siege.puppet(sim.city_at(g.city))):
   sim.log_event(f.id, "Governor %s returned without a city" % g.name)
   g.city = -1
  if g.has("place") and g.place not in posts(sim, f):
   sim.log_event(f.id, "Governor %s came home. %s is no longer yours to govern" % [g.name, g.place])
   g.erase("place")
  if not seated(sim, g): continue
  if g.ready == sim.turn: sim.log_event(f.id, "Governor %s took office in %s" % [g.name, post_name(sim, g)])
  var was = level(g)
  g.xp += 1 + int((sim.city_at(g.city).pop if g.city >= 0 else mini(40, folk(sim, f, g.place))) / 8.0)
  if level(g) > was: sim.log_event(f.id, "Governor %s has earned a promotion%s" % [g.name, "   ·   can run %d cities joined by road or trade" % level(g) if f.id < sim.humans and g.city >= 0 else ""])
 if f.id >= sim.humans: ai(sim, f)

static func ai(sim, f):
 while vacant(sim, f) > 0 and recruit(sim, f) == "": pass
 for g in list(f):
  while due(g) > 0 and offers(sim, g): promote(sim, g, offers(sim, g)[0])
  if g.city >= 0 or g.has("place"): continue
  var free = sim.towns(f.id).filter(func(c): return of(sim, c) == null and not sim.Siege.puppet(c))
  free.sort_custom(func(a, b): return a.pop > b.pop)
  if free: post(sim, f, g, free[0])
  elif sim.Heavens.away(sim, f):
   var far = sim.Heavens.places(sim, f).filter(func(k): return of_place(f, k) == null)
   far.sort_custom(func(a, b): return sim.Heavens.folk(sim, f, a) > sim.Heavens.folk(sim, f, b))
   if far: post_far(sim, f, g, far[0])

## Anything a player should look at: an empty office, an unchosen promotion or a governor without a city.
static func waiting(sim, f):
 return vacant(sim, f) > 0 or list(f).any(func(g): return due(g) > 0 or g.city < 0 and not g.has("place"))
