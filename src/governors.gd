extends RefCounted
## Governors are officials posted to a city. Each makes its city better at what they know, and learns more
## the longer they serve. Newer governments keep more of them. A new posting takes a few turns to settle in.
##
## f.governors: [{name, city (tile or -1), ready (turn), xp, traits, offer}]
const SETTLE = 3
const LEVELS = [10, 26, 50, 82, 122]
## name: [face, calling]. The order in which they enter service.
const POOL = {
"Amara": ["Quartermaster", "Quartermaster of the old granaries"], "Baldric": ["Marshal", "Marshal of the border forts"], "Chiyo": ["Architect", "Architect of bridges and halls"],
"Dario": ["Financier", "Financier who never lost a ledger"], "Esi": ["Scholar", "Scholar of three academies"], "Farouk": ["Envoy", "Envoy with a friend in every port"],
"Ingrid": ["Magistrate", "Magistrate feared by smugglers"], "Joaquin": ["Impresario", "Impresario of the great festivals"], "Kamala": ["Physician", "Physician to the crowded quarters"],
"Lucan": ["Prelate", "Prelate of the open doors"]}
## line: three steps, each [name, text, effects]. Shares are percentages; the rest are plain amounts.
const LINES = {
"Industry": ["factory", [["Foreman", "+15% industry", {"prod%": 15}], ["Master builder", "Wonders and buildings cost 15% less here", {"build%": 15}], ["Captain of industry", "+30% industry", {"prod%": 30}]]],
"Harvest": ["granary", [["Steward of fields", "+4 food", {"food": 4}], ["Irrigator", "+20% food and +6 health", {"food%": 20, "health": 6}], ["Breadbasket", "+8 food and +10 health", {"food": 8, "health": 10}]]],
"Commerce": ["bank", [["Tax reform", "+20% gold", {"gold%": 20}], ["Guild ties", "+6 gold", {"gold": 6}], ["Free port", "+35% gold", {"gold%": 35}]]],
"Learning": ["school", [["Librarian", "+15% scholarship", {"sci%": 15}], ["Grants", "+5 scholarship", {"sci": 5}], ["Rector", "+30% scholarship", {"sci%": 30}]]],
"Arts": ["theater", [["Patron", "+20% influence", {"cult": 2}], ["Curator", "+4 tourism and +10% influence", {"tour": 4, "cult": 1}], ["Muse", "+60% influence", {"cult": 6}]]],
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
 if not sim.GOVS.has(f.gov): return f.get("gov_seats", 0)
 var n = 1 + int(maxi(0, sim.address(sim.GOVS[f.gov][0])[0] - 3) / 2.0) + int(sim.GOVS[f.gov][1] >= 3)
 f.gov_seats = maxi(f.get("gov_seats", 0), mini(n, POOL.size()))
 return f.gov_seats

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
 if vacant(sim, f) <= 0: return "A newer government keeps more governors"
 var free = POOL.keys().filter(func(k): return not list(f).any(func(g): return g.name == k))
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
 g.ready = sim.turn + SETTLE
 sim.work_cache.clear()
 if c: sim.log_event(f.id, "Governor %s left for %s   ·   in office on turn %d" % [g.name, c.name, g.ready])
 return ""

static func of(sim, c):
 if c.owner >= sim.players.size(): return null
 for g in sim.players[c.owner].get("governors", []): if g.city == c.at: return g
 return null

static func seated(sim, g): return g.city >= 0 and g.ready <= sim.turn

static func sum(sim, c, key):
 var g = of(sim, c)
 var n = sim.Boons.sum(sim, c, key)
 if g == null or not seated(sim, g): return n
 for t in g.traits: n += trait_row(t)[2].get(key, 0)
 return n

## [food, industry, scholarship, gold, influence] with a governor in office.
static func yields(sim, c, v):
 v = sim.Boons.yields(sim, c, v)
 var g = of(sim, c)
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
  if not seated(sim, g): continue
  if g.ready == sim.turn: sim.log_event(f.id, "Governor %s took office in %s" % [g.name, sim.city_at(g.city).name])
  var was = level(g)
  g.xp += 1 + int(sim.city_at(g.city).pop / 8.0)
  if level(g) > was: sim.log_event(f.id, "Governor %s has earned a promotion" % g.name)
 if f.id >= sim.humans: ai(sim, f)

static func ai(sim, f):
 while vacant(sim, f) > 0 and recruit(sim, f) == "": pass
 for g in list(f):
  while due(g) > 0 and offers(sim, g): promote(sim, g, offers(sim, g)[0])
  if g.city >= 0: continue
  var free = sim.towns(f.id).filter(func(c): return of(sim, c) == null and not sim.Siege.puppet(c))
  free.sort_custom(func(a, b): return a.pop > b.pop)
  if free: post(sim, f, g, free[0])

## Anything a player should look at: an empty office, an unchosen promotion or a governor without a city.
static func waiting(sim, f):
 return vacant(sim, f) > 0 or list(f).any(func(g): return due(g) > 0 or g.city < 0)
