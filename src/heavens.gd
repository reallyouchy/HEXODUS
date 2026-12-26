extends RefCounted
## Great people, great works, faith, culture, science and government beyond the home world. Each follows the rules of the
## same thing on the ground, one scale up: a world, a star system or a galaxy stands where a city stood.
const Data = preload("res://src/heavens_data.gd")
const PEOPLE = Data.PEOPLE
const KINDS = Data.KINDS
const WORKS = Data.WORKS
const FINDS = Data.FINDS
const SLOTS = Data.SLOTS
const HOUSES = Data.HOUSES
const ORDERS = Data.ORDERS
const LAWS = Data.LAWS
const CREEDS = Data.CREEDS
const WAYS = Data.WAYS
const QUESTIONS = Data.QUESTIONS
const AGES = ["planetary", "stellar", "galactic"]
## An order rules undisturbed this long, and a law this long, before either can be changed for nothing.
const TENURE = 20
const TERM = 10
const UNREST = 25.0

static func state(f):
 if not f.has("sky"): f.sky = {"deeds": {}, "passed": [], "claims": [], "people": {}, "served": [], "works": {}, "order": "", "since": -99, "laws": {}, "creeds": [], "holy": "", "souls": {}, "flock": {}, "missions": [], "sway": {}, "loyal": {}, "ways": {}, "study": "", "done": [], "progress": {}, "surveys": 0}
 return f.sky

static func rank(scale): return AGES.find(scale) + 1
static func hub(sim): return sim.system.bodies[2].name
static func scale_of(sim, place):
 if sim.cosmos.find(place) >= 0: return "galactic"
 return "stellar" if sim.galaxy.find(place) >= 0 else "planetary"
static func open(sim, f): return f.has("space") and f.has("stars") and sim.Projects.spacefaring(f)
static func gold(f): return f.stock.get("Gold", 0)

## Every place where people of yours live, the home world aside.
static func places(sim, f): return sim.Townships.places(sim, f).map(func(e): return e[1])
## The same, with every place where something of yours stands.
static func seats(sim, f):
 var out = [hub(sim)]
 for k in places(sim, f) + sim.Realms.state(f).built.keys(): if k not in out and not sim.Realms.home(sim, k): out.append(k)
 return out
## What stands in a place. The home world goes by more than one name.
static func stands(sim, f, place):
 if not sim.Realms.home(sim, place): return sim.Realms.stands(f, place)
 var out = []
 for k in f.realm.built: if sim.Realms.home(sim, k): out.append_array(f.realm.built[k])
 return out

# ---- what every choice adds

## Bonuses of the order, its laws, the ways of life and the questions answered, everywhere alike.
static func base(f, key):
 var s = state(f)
 var n = 0.0
 if ORDERS.has(s.order): n += ORDERS[s.order][3].get(key, 0)
 for k in s.laws: n += LAWS[k][2].get(key, 0)
 for k in s.done: n += QUESTIONS[k][4].get(key, 0)
 for age in s.ways: n += WAYS[s.ways[age]][2].get(key, 0) * rank(age)
 return n
static func creed(f, key):
 var n = 0.0
 for k in state(f).creeds: n += CREEDS[k][1].get(key, 0)
 return n
static func faithful(f, place): return f.faith != "" and state(f).souls.get(place, 0.0) >= 50.0

## A bonus as one place feels it. Creeds speak only to those who keep them.
static func rule(f, key, place): return base(f, key) + (creed(f, key) if faithful(f, place) else 0.0)
## A bonus for the whole realm. Creeds count by the share of places that keep them.
static func wide(sim, f, key):
 if not f.has("sky"): return 0.0
 var c = creed(f, key)
 if c == 0.0: return base(f, key)
 var all = places(sim, f)
 return base(f, key) + c * (float(all.filter(func(k): return faithful(f, k)).size()) / all.size() if all else 0.0)

static func houses(sim, f, place, key):
 var n = 0.0
 for k in stands(sim, f, place): n += HOUSES.get(k, {}).get(key, 0)
 return n

## Those who live in a place right now, not under way.
static func residents(f, place): return state(f).people.keys().filter(func(k): return state(f).people[k].at == place and state(f).people[k].to == "")
static func presence(f, place, key):
 var n = 0
 for k in residents(f, place): if KINDS[PEOPLE[k][0]][0] == key: n += KINDS[PEOPLE[k][0]][1] * rank(PEOPLE[k][1])
 return n

static func kept(f, place): return state(f).works.keys().filter(func(w): return state(f).works[w] == place)
static func work_kind(w): return WORKS[w][1] if WORKS.has(w) else "Find"
static func work_words(w): return WORKS[w][2] if WORKS.has(w) else FINDS[w][1]
static func work_gift(w): return words(gift_of(w))
static func gift_of(w): return Data.GIFTS[work_kind(w)]
static func room(sim, f, place): return stands(sim, f, place).reduce(func(n, k): return n + SLOTS.get(k, 0), 0)

static func quiet(sim, f, place): return sim.Realms.home(sim, place) or loyal(f, place) >= UNREST and not f.realm.raid.has(place)

## What one place adds, over what its residents make by their own work.
static func makes(sim, f, place, key):
 if not quiet(sim, f, place): return 0.0
 var n = houses(sim, f, place, key) + presence(f, place, key) + sim.Legates.sum(sim, f, place, key)
 for w in kept(f, place): n += gift_of(w).get(key, 0)
 if not sim.Realms.home(sim, place):
  if sim.Townships.lived(sim, f, scale_of(sim, place), place):
   n += rule(f, key, place)
   if key == "cult": n += 0.25 * sim.Townships.people(sim, f, scale_of(sim, place), place)
 return n

static func yields(sim, f, key):
 if not f.has("sky"): return 0
 if key == "Energy": return int(base(f, "energy"))
 if key not in ["food", "prod", "sch", "gold", "cult"]: return 0
 var n = 0.0
 for k in seats(sim, f): n += makes(sim, f, k, key)
 return int(n)

const LABELS = {"food": "+%d food a place", "prod": "+%d production a place", "sch": "+%d science a place", "gold": "+%d gold a place", "cult": "+%d culture a place", "energy": "+%d energy a turn", "mood": "+%d contentment", "loyal": "+%d loyalty a turn",
 "growth": "+%d%% growth", "might": "+%d%% fleet strength", "preach": "+%d%% faith spread", "sway": "+%d%% influence on alien peoples", "study": "+%d%% to great questions"}
static func words(r, plain = true, mult = 1):
 var out = []
 for k in r:
  var t = LABELS[k] % (r[k] * mult)
  out.append(t.trim_suffix(" a place") if plain else t)
 var s = ", ".join(out)
 return s.left(1).to_upper() + s.substr(1)

# ---- great people

static func deed_words(code):
 var n = code.get_slice(":", 1)
 match code.get_slice(":", 0):
  "probed": return "Survey %s worlds" % n
  "stars": return "Survey %s star systems" % n
  "charted": return "Chart %s galax%s" % [n, "y" if n == "1" else "ies"]
  "built": return "Raise %s works in space" % n
  "kind": return "Build a%s %s" % ["n" if n.left(1) in "AEIOU" else "", n.to_lower()]
  "places": return "Settle %s place%s" % [n, "" if n == "1" else "s"]
  "folk": return "%s residents off the home world" % n
  "fleet": return "Keep %s craft in space" % n
  "routes": return "Run %s space trade route%s" % [n, "" if n == "1" else "s"]
  "claims": return "Hold %s star systems" % n
  "contacts": return "Meet %s alien people%s" % [n, "" if n == "1" else "s"]
  "gold": return "Hold %s gold" % n
  "energy": return "Store %s energy at home" % n
  "souls": return "%s place%s that keep%s your faith" % [n, "" if n == "1" else "s", "s" if n == "1" else ""]
  "flock": return "%s alien people%s won to your faith" % [n, "" if n == "1" else "s"]
  "creeds": return "Hold %s creed%s of the stars" % [n, "" if n == "1" else "s"]
  "works": return "Keep %s great works" % n
  "inquiries": return "Answer %s great questions" % n
  "sway": return "%s influence over an alien people" % n
  "order": return "Give your realm an order"
  "laws": return "Hold %s law%s of the realm" % [n, "" if n == "1" else "s"]
  "ways": return "Take up %s way%s of life" % [n, "" if n == "1" else "s"]
 return code

static func measure(sim, f, code):
 var s = state(f)
 var arg = code.get_slice(":", 1)
 match code.get_slice(":", 0):
  "probed": return f.space.get("probed", {}).size()
  "stars": return f.stars.get("probed", {}).size()
  "charted": return f.stars.get("charted", {}).size()
  "built": return f.realm.built.values().reduce(func(n, a): return n + a.size(), 0)
  "kind": return int(sim.Realms.has(f, arg))
  "places": return places(sim, f).size()
  "folk": return int(sim.Townships.places(sim, f).reduce(func(n, e): return n + sim.Townships.people(sim, f, e[0], e[1]), 0.0))
  "fleet": return f.realm.fleet.size()
  "routes": return f.realm.fleet.filter(func(x): return x.has("route")).size()
  "claims": return f.realm.claims.size()
  "contacts": return sim.ties.contacts(f).size()
  "gold": return gold(f)
  "energy": return int(sim.Realms.purse(sim, f, "Energy"))
  "souls": return places(sim, f).filter(func(k): return faithful(f, k)).size()
  "flock": return s.flock.values().filter(func(n): return n >= 60.0).size()
  "creeds": return s.creeds.size()
  "works": return s.works.size()
  "inquiries": return s.done.size()
  "sway": return int(s.sway.values().max()) if s.sway else 0
  "order": return int(s.order != "")
  "laws": return s.laws.size()
  "ways": return s.ways.size()
 return 0
static func goal(code): return 1 if code.begins_with("kind:") else int(code.get_slice(":", 1))
static func deeds(f, k): return state(f).deeds.get(k, [false, false, false])

## Whoever has this person, or had them once.
static func keeper(sim, k):
 for f in sim.players: if f.has("sky") and (f.sky.people.has(k) or k in f.sky.served or k in f.sky.claims): return f.id
 return -1
static func prophets(f):
 var s = state(f)
 return (s.people.keys() + s.served + s.claims).filter(func(k): return PEOPLE[k][0] == "Prophet").size()

static func earn(sim, f):
 var s = state(f)
 for k in PEOPLE:
  if k in s.passed or s.people.has(k) or k in s.served or k in s.claims or not sim.Realms.open(sim, f, PEOPLE[k][1]) or keeper(sim, k) >= 0: continue
  if not s.deeds.has(k): s.deeds[k] = [false, false, false]
  for i in 3: if not s.deeds[k][i] and measure(sim, f, PEOPLE[k][3][i]) >= goal(PEOPLE[k][3][i]): s.deeds[k][i] = true
  if false in s.deeds[k] or PEOPLE[k][0] == "Prophet" and prophets(f) >= 3: continue
  s.claims.append(k)
  sim.log_event(f.id, "%s would join your people in space   ·   claim or pass" % k)

static func claim(sim, f, k):
 var s = state(f)
 if k not in s.claims: return
 s.claims.erase(k)
 s.people[k] = {"at": hub(sim), "to": "", "due": 0}
 sim.log_event(f.id, "%s, %s, joins your people" % [k, PEOPLE[k][0].to_lower()])

static func pass_gift(k): return 150 * rank(PEOPLE[k][1])
static func pass_on(sim, f, k):
 var s = state(f)
 if k not in s.claims: return
 s.claims.erase(k)
 s.passed.append(k)
 sim.gain(f, "Gold", pass_gift(k))

## Anywhere they could be sent: what you hold, and for a navigator whatever has been surveyed as well.
static func journeys(sim, f, k): return sim.Realms.depots(sim, f).filter(func(x): return x != state(f).people[k].at)
static func travel(sim, f, k, place):
 var e = state(f).people.get(k)
 if e == null: return "Not one of your people"
 if e.to: return "Already under way"
 if place not in journeys(sim, f, k): return "No way there"
 e.to = place
 e.due = sim.turn + sim.Realms.haul(sim, e.at, place)
 return ""

## Why they cannot act where they are, or "". Each needs the same kind of ground as their like on the planet.
static func act_check(sim, f, k):
 var e = state(f).people.get(k)
 if e == null: return "Not one of your people"
 if e.to: return "Under way for %d more turns" % maxi(1, e.due - sim.turn)
 var here = stands(sim, f, e.at)
 match PEOPLE[k][0]:
  "Scientist":
   if state(f).study == "": return "Choose a great question first"
   if not here.any(func(b): return sim.Realms.STRUCTURES[b][5].get("sch", 0) > 0): return "Must stand where there is a house of science"
  "Artist": if room(sim, f, e.at) == 0: return "Must stand where great works can be kept, such as a gallery"
  "Engineer":
   var line = order_here(sim, f, e.at)
   if line == null: return "Must stand where an order is under way"
  "Prophet":
   if f.faith and state(f).creeds.size() >= 3: return "Your faith holds all three creeds. Let them live where faith should spread"
   if sim.Realms.home(sim, e.at): return "Must stand on another world"
  "Statesman":
   if not sim.Realms.home(sim, e.at): return "Must stand on the home world"
   if sim.ties.contacts(f).is_empty(): return "Meet an alien people first"
  "Admiral": if not here.any(func(b): return b in sim.Armada.YARD.values()): return "Must stand at a shipyard"
  "Merchant": if sim.Realms.home(sim, e.at): return "Must stand on another world, or among the stars"
  "Navigator": if sim.Realms.home(sim, e.at): return "Must stand away from the home world"
 return ""

static func order_here(sim, f, place):
 for j in f.realm.get("yard", []): if j.due > sim.turn and (j.place == place or sim.Realms.home(sim, place) and sim.Realms.home(sim, j.place)): return j
 return null

static func act(sim, f, k, pick = ""):
 var why = act_check(sim, f, k)
 if why: return why
 var s = state(f)
 var at = s.people[k].at
 var size = rank(PEOPLE[k][1])
 var said = ""
 match PEOPLE[k][0]:
  "Scientist":
   var q = s.study
   s.progress[q] = s.progress.get(q, 0.0) + QUESTIONS[q][3] * 0.5
   said = "brought \"%s\" half way nearer" % q
  "Artist":
   var left = WORKS.keys().filter(func(w): return WORKS[w][0] == k and not s.works.has(w))
   if left:
    s.works[left[0]] = ""
    sim.log_event(f.id, "Great work   ·   %s, by %s" % [left[0], k])
    house(sim, f, left[0], at)
   # The first work leaves them with one more to give.
   if left.size() > 1: return ""
  "Engineer":
   var j = order_here(sim, f, at)
   j.due = sim.turn
   said = "finished the %s" % j.kind.to_lower()
  "Merchant":
   sim.gain(f, "Gold", 400 * size)
   said = "closed a deal worth %d gold" % (400 * size)
  "Prophet":
   if not f.faith:
    why = sim.Faiths.found(sim, f, sim.Faiths.default_rite(sim, f))
    if why: return why
    s.holy = at
    s.souls[at] = 100.0
    said = "founded %s at %s" % [f.faith, at]
   else:
    if pick == "": pick = offered(f)[0]
    why = profess(sim, f, pick)
    if why: return why
    if s.holy == "": s.holy = at
    s.souls[at] = 100.0
    said = "gave your faith a creed: %s" % pick
  "Statesman":
   for n in sim.ties.contacts(f):
    s.sway[n] = minf(100.0, s.sway.get(n, 0.0) + 12.0 * size)
    sim.ties.contacts(f)[n].rel = mini(80, sim.ties.contacts(f)[n].rel + 10)
   said = "was heard by every people you know"
  "Admiral":
   for x in f.realm.fleet:
    x.unit.hp = 100
    if sim.Armada.warship(sim, x): x.unit.rank = mini(5, x.unit.get("rank", 0) + 1)
   said = "made your fleets whole and better trained"
  "Navigator": said = chart(sim, f, at, size)
 s.people.erase(k)
 s.served.append(k)
 sim.log_event(f.id, "%s %s" % [k, said])
 return ""

## A navigator surveys what lies around: the worlds of this star, the nearest stars, or the nearest galaxy.
static func chart(sim, f, at, size):
 for b in sim.system.bodies: for o in [b] + b.moons: f.space.probed[o.name] = true
 if size == 1: return "surveyed every world of your star"
 var gx = sim.galaxy
 var i = gx.find(at)
 if i < 0: i = maxi(0, gx.find(sim.star_of(at))) if sim.cosmos.find(at) < 0 else gx.home
 var near = range(gx.systems.size()).filter(func(j): return not f.stars.probed.has(gx.systems[j].name))
 near.sort_custom(func(a, b): return gx.systems[a].pos.distance_to(gx.systems[i].pos) < gx.systems[b].pos.distance_to(gx.systems[i].pos))
 for j in near.slice(0, 12): f.stars.probed[gx.systems[j].name] = true
 if size < 3: return "surveyed the %d nearest stars" % mini(12, near.size())
 if not f.stars.has("charted"): f.stars.charted = {}
 for g in sim.cosmos.galaxies.slice(1):
  if f.stars.charted.has(g.name): continue
  f.stars.charted[g.name] = sim.turn
  return "charted %s and the 12 nearest stars" % g.name
 return "surveyed the nearest stars"

# ---- great works

static func house_check(sim, f, w, place):
 if not state(f).works.has(w): return "Not yours"
 if room(sim, f, place) <= kept(f, place).filter(func(x): return x != w).size(): return "No room there"
 return ""
## Hung in the place asked for if there is room, or in the first that has any.
static func house(sim, f, w, place = ""):
 var spots = ([place] if place else []) + seats(sim, f)
 for k in spots: if house_check(sim, f, w, k) == "":
  state(f).works[w] = k
  return k
 return ""
static func homeless(f): return state(f).works.keys().filter(func(w): return state(f).works[w] == "")

static func surveyed(f): return f.space.get("probed", {}).size() + f.stars.get("probed", {}).size() + 4 * f.stars.get("charted", {}).size()
const FIND_EVERY = 10
## For every so many places surveyed, explorers bring home something left by whoever came before.
static func finds(sim, f):
 var s = state(f)
 var had = s.works.keys().filter(func(w): return FINDS.has(w)).size()
 if surveyed(f) < FIND_EVERY * (had + 1): return
 var left = FINDS.keys().filter(func(w): return not sim.players.any(func(o): return o.has("sky") and o.sky.works.has(w)))
 if left.is_empty(): return
 var w = left[absi(hash([sim.world.world_seed, f.id, had])) % left.size()]
 s.works[w] = ""
 house(sim, f, w)
 sim.log_event(f.id, "Explorers found %s, %s" % [w, FINDS[w][0]])

# ---- government

static func slots(f): return ORDERS[state(f).order][2] if ORDERS.has(state(f).order) else 0
static func reform_price(f): return 0 if state(f).order == "" else 150 * rank(ORDERS[state(f).order][0])
static func reform_free(sim, f): return state(f).order == "" or sim.turn - state(f).since >= TENURE
static func order_check(sim, f, k):
 if not sim.has(ORDERS[k][1], f): return "Requires " + ORDERS[k][1]
 if state(f).order == k: return "In force"
 return "Needs %d gold to change so soon" % reform_price(f) if not reform_free(sim, f) and gold(f) < reform_price(f) else ""
static func set_order(sim, f, k):
 var why = order_check(sim, f, k)
 if why: return why
 var s = state(f)
 if not reform_free(sim, f):
  f.stock.Gold -= reform_price(f)
  for x in places(sim, f): s.loyal[x] = maxf(5.0, loyal(f, x) - 20.0)
 s.order = k
 s.since = sim.turn
 while s.laws.size() > slots(f): s.laws.erase(s.laws.keys().back())
 sim.log_event(f.id, "%s now governs your realm in space" % k)
 return ""

const REPEAL = 60
static func law_check(sim, f, k):
 var s = state(f)
 if s.laws.has(k): return "" if sim.turn - s.laws[k] >= TERM or s.laws[k] == sim.turn or gold(f) >= REPEAL else "Needs %d gold to repeal before turn %d" % [REPEAL, s.laws[k] + TERM]
 if not sim.has(LAWS[k][1], f): return "Requires " + LAWS[k][1]
 if s.order == "": return "Choose an order first"
 return "Every slot is in use. Repeal a law first" if s.laws.size() >= slots(f) else ""
## Passed if it is not in force, repealed if it is.
static func law(sim, f, k):
 var why = law_check(sim, f, k)
 if why: return why
 var s = state(f)
 if s.laws.has(k):
  if sim.turn - s.laws[k] < TERM and s.laws[k] != sim.turn: f.stock.Gold -= REPEAL
  s.laws.erase(k)
 else: s.laws[k] = sim.turn
 return ""

static func loyal(f, place): return f.get("sky", {}).get("loyal", {}).get(place, 70.0)
## The people whose sphere a place lies in, unless you have an understanding with them.
static func shadow(sim, f, place):
 var i = sim.galaxy.find(place)
 var q = sim.galaxy.polity_of(i) if i >= 0 else null
 if q == null or sim.galaxy.systems[q.home].name == place or sim.Realms.held(sim, f, sim.galaxy.systems[q.home].name): return null
 return q
## How loyalty changes in a turn: [words, points] for each reason.
static func loyalty(sim, f, place):
 var out = [["Self-rule in small things", 1.0]]
 var far = {"planetary": 0.5, "stellar": 1.5, "galactic": 2.5}[scale_of(sim, place)]
 out.append(["Distance from home", -far])
 var n = rule(f, "loyal", place)
 if n: out.append(["Order, laws and creeds", n])
 n = houses(sim, f, place, "loyal")
 if n: out.append(["Courts", n])
 n = presence(f, place, "loyal")
 if n: out.append(["A great statesman lives here", float(n)])
 n = sim.Legates.sum(sim, f, place, "loyal")
 if n: out.append([sim.Legates.of(f, place).name + " governs here", n])
 if faithful(f, place): out.append(["They keep your faith", 1.0])
 if place in f.stars.get("charters", []): out.append(["A charter of their own", 2.0])
 var q = shadow(sim, f, place)
 if q and "Non-aggression" not in sim.ties.contacts(f).get(q.name, {}).get("treaties", []): out.append(["The %s are nearer than you" % q.name, -1.5])
 if f.realm.raid.has(place): out.append(["Raiders", -3.0])
 if sim.Townships.mood(sim, f, scale_of(sim, place), place) < 45: out.append(["Hardship", -1.5])
 return out

static func rebel(sim, f, place):
 state(f).loyal.erase(place)
 var where = scale_of(sim, place)
 if where != "stellar" or sim.statecraft.active(sim, "Colonial rights"):
  state(f).loyal[place] = 10.0
  sim.log_event(f.id, "%s refuses to work until it is heard" % place)
  return
 f.stars.colonies.erase(place)
 f.realm.claims.erase(place)
 sim.ties.contacts(f)["Free " + place] = {"met": sim.turn, "rel": -5, "treaties": [], "pending": [], "temper": 2, "system": place}
 sim.log_event(f.id, "%s threw off your rule and became a polity of its own" % place)

# ---- faith

static func tier(f): return mini(3, state(f).creeds.size() + 1)
static func offered(f): return CREEDS.keys().filter(func(k): return CREEDS[k][0] == tier(f) and k not in state(f).creeds)
static func profess(sim, f, k):
 if not f.faith: return "Found a faith first"
 if state(f).creeds.size() >= 3: return "Your faith holds all three creeds"
 if k not in offered(f): return "Choose a creed of tier %d" % tier(f)
 state(f).creeds.append(k)
 sim.log_event(f.id, "%s now holds %s" % [f.faith, k])
 return ""
## A prophet who could add a creed where they stand.
static func voice(sim, f):
 for k in state(f).people: if PEOPLE[k][0] == "Prophet" and act_check(sim, f, k) == "": return k
 return ""

static func preaching(sim, f, place):
 if not f.faith: return 0.0
 var n = 0.4 + houses(sim, f, place, "preach") + presence(f, place, "preach") + sim.Legates.sum(sim, f, place, "preach") + 5.0 * int(place == state(f).holy)
 n *= 1.0 + wide(sim, f, "preach") / 100.0
 var q = shadow(sim, f, place)
 return n - (1.2 * (1.0 - state(f).flock.get(q.name, 0.0) / 100.0) if q else 0.0)

const MISSION = 150
static func mission_check(sim, f, name):
 if not f.faith: return "Found a faith first"
 if not sim.ties.contacts(f).has(name): return "No contact"
 if state(f).missions.any(func(m): return m.to == name): return "Missionaries are on their way"
 if state(f).flock.get(name, 0.0) >= 100.0: return "All of them share your faith"
 return "" if gold(f) >= MISSION else "Needs %d gold" % MISSION
static func mission(sim, f, name):
 var why = mission_check(sim, f, name)
 if why: return why
 f.stock.Gold -= MISSION
 var q = sim.galaxy.polity(name)
 state(f).missions.append({"to": name, "due": sim.turn + (sim.Realms.haul(sim, hub(sim), sim.galaxy.systems[q.home].name) if q else 3)})
 return ""

## How ready a people is to listen, from 0.6 to 1.4.
static func ear(sim, name): return 0.6 + 0.8 * (absi(hash([sim.world.world_seed, name, "ear"])) % 100) / 100.0

static func faith(sim, f):
 var s = state(f)
 if not f.faith: return
 for k in places(sim, f): s.souls[k] = clampf(s.souls.get(k, 20.0) + preaching(sim, f, k), 0.0, 100.0)
 for m in s.missions.duplicate():
  if sim.turn < m.due: continue
  s.missions.erase(m)
  if not sim.ties.contacts(f).has(m.to): continue
  var was = s.flock.get(m.to, 0.0)
  s.flock[m.to] = minf(100.0, was + 22.0 * ear(sim, m.to) * (1.0 + wide(sim, f, "preach") / 100.0))
  # Two faiths cannot both have the same hearts.
  for o in sim.players: if o.id != f.id and o.has("sky") and o.sky.flock.has(m.to): o.sky.flock[m.to] = minf(o.sky.flock[m.to], 100.0 - s.flock[m.to])
  sim.log_event(f.id, "Your missionaries reached the %s   ·   %d%% now share your faith" % [m.to, s.flock[m.to]])
  if was < 60.0 and s.flock[m.to] >= 60.0: sim.ties.contacts(f)[m.to].rel = mini(80, sim.ties.contacts(f)[m.to].rel + 15)
 var paid = pilgrims(f)
 if paid: sim.gain(f, "Gold", paid)
static func pilgrims(f): return 6 * state(f).flock.values().filter(func(n): return n >= 60.0).size() if state(f).holy else 0

# ---- culture

static func pull(sim, f, name):
 var row = sim.ties.contacts(f)[name]
 var q = sim.galaxy.polity(name)
 var n = 0.35 * sqrt(maxf(0.0, yields(sim, f, "cult"))) * (1.0 + wide(sim, f, "sway") / 100.0) * (1.5 if "Trade compact" in row.treaties else 1.0) * (1.25 if state(f).flock.get(name, 0.0) >= 60.0 else 1.0)
 return n - 0.3 - (0.05 * sim.Aliens.age(sim, q) if q else 0.0) - (1.0 if row.rel < -20 else 0.0)

## Whoever loves your culture above their own may ask to be part of it.
static func invite_check(sim, f, name):
 var row = sim.ties.contacts(f).get(name)
 if row == null: return "No contact"
 var q = sim.galaxy.polity(name)
 if not (q and q.has("home")) and not row.has("system"): return "They have no star of their own"
 if q and sim.Realms.held(sim, f, sim.galaxy.systems[q.home].name): return "They already live under your rule"
 if q: for o in sim.players: if o.id != f.id and o.has("realm") and sim.Realms.held(sim, o, sim.galaxy.systems[q.home].name): return "They live under " + sim.label(o.id)
 if state(f).sway.get(name, 0.0) < 100.0: return "Needs 100 influence over them"
 return "" if row.rel >= 20 else "Needs relations of +20"
static func invite(sim, f, name):
 var why = invite_check(sim, f, name)
 if why: return why
 var row = sim.ties.contacts(f)[name]
 var q = sim.galaxy.polity(name)
 var home = sim.galaxy.systems[q.home].name if q else row.system
 f.stars.colonies[home] = sim.turn
 f.realm.claims[home] = sim.turn
 f.stars.probed[home] = true
 state(f).loyal[home] = 90.0
 state(f).sway.erase(name)
 if q == null: sim.ties.contacts(f).erase(name)
 sim.honor(f, 60)
 sim.log_event(f.id, "The %s joined your people of their own will   ·   %s is yours" % [name, home])
 return ""

static func way_score(sim, f, k):
 match k:
  "Settling": return measure(sim, f, "places:0")
  "Learning": return 2 * state(f).done.size()
  "Trading": return 2 * measure(sim, f, "routes:0")
  "Guarding": return f.realm.fleet.filter(func(x): return sim.Armada.warship(sim, x)).size()
  "Making": return state(f).works.size()
  "Believing": return measure(sim, f, "souls:0") + 2 * state(f).creeds.size()
 return 0
## The two ways of life that a people's own record supports best.
static func way_offers(sim, f):
 var all = WAYS.keys().filter(func(k): return way_score(sim, f, k) > 0)
 all.sort_custom(func(a, b): return way_score(sim, f, a) > way_score(sim, f, b))
 return all.slice(0, 2)
static func way_check(sim, f, age, k):
 if state(f).ways.has(age): return "Chosen for good"
 if not sim.Realms.open(sim, f, age): return "This age has not come yet"
 return "" if k in way_offers(sim, f) else "Not yet part of how your people live"
static func adopt(sim, f, age, k):
 var why = way_check(sim, f, age, k)
 if why: return why
 state(f).ways[age] = k
 sim.log_event(f.id, "Your people are now %s" % WAYS[k][1][AGES.find(age)].to_lower())
 return ""

# ---- science

static func seen_kind(sim, f, scale, kind):
 if kind == "contact": return not sim.ties.contacts(f).is_empty()
 match scale:
  "planetary": return f.space.get("probed", {}).keys().any(func(k): return sim.Realms.kind(sim, "planetary", k) == kind)
  "stellar": return f.stars.get("probed", {}).keys().any(func(k): return sim.Realms.kind(sim, "stellar", k) == kind)
 return f.stars.get("charted", {}).size() >= int(kind)
static func needs(k):
 var q = QUESTIONS[k]
 if q[0] == "galactic": return "chart %s galax%s" % [q[2][0], "y" if q[2][0] == "1" else "ies"]
 return "meet an alien people" if q[2] == ["contact"] else "survey a " + " or ".join(q[2].map(func(x): return x.to_lower()))
static func question_check(sim, f, k):
 if k in state(f).done: return "Answered"
 if not sim.has(QUESTIONS[k][1], f): return "Requires " + QUESTIONS[k][1]
 return "" if QUESTIONS[k][2].any(func(x): return seen_kind(sim, f, QUESTIONS[k][0], x)) else needs(k).left(1).to_upper() + needs(k).substr(1)
static func ask(sim, f, k):
 var why = question_check(sim, f, k)
 if why: return why
 state(f).study = k
 return ""
## Science made beyond the home world works on the question in hand. The home world's own discoveries lose nothing by it.
static func insight(sim, f): return (2.0 + sim.Realms.yields(sim, f, "sch")) * (1.0 + wide(sim, f, "study") / 100.0)
static func inquire(sim, f):
 var s = state(f)
 if s.study == "": return
 var k = s.study
 s.progress[k] = s.progress.get(k, 0.0) + insight(sim, f)
 if s.progress[k] < QUESTIONS[k][3]: return
 s.done.append(k)
 s.progress.erase(k)
 s.study = ""
 sim.honor(f, 15 * rank(QUESTIONS[k][0]))
 sim.log_event(f.id, "\"%s\" is answered   ·   %s" % [k, words(QUESTIONS[k][4], false)])

# ---- turns

static func turn(sim, f):
 if not open(sim, f): return
 var s = state(f)
 for k in s.people:
  var e = s.people[k]
  if e.to and sim.turn >= e.due:
   e.at = e.to
   e.to = ""
 sim.Legates.turn(sim, f)
 earn(sim, f)
 inquire(sim, f)
 faith(sim, f)
 finds(sim, f)
 for w in homeless(f): house(sim, f, w)
 # A work goes back to storage when the place that kept it is lost.
 for w in s.works: if s.works[w] and room(sim, f, s.works[w]) == 0: s.works[w] = ""
 var here = places(sim, f)
 for k in here:
  var n = loyal(f, k) + loyalty(sim, f, k).reduce(func(a, e): return a + e[1], 0.0)
  s.loyal[k] = clampf(n, 0.0, 100.0)
  if n <= 0.0: rebel(sim, f, k)
 for k in s.loyal.keys(): if k not in here: s.loyal.erase(k)
 for k in s.souls.keys(): if k not in here: s.souls.erase(k)
 for n in sim.ties.contacts(f): s.sway[n] = clampf(s.sway.get(n, 0.0) + pull(sim, f, n), 0.0, 100.0)
 var made = yields(sim, f, "cult")
 if made: sim.honor(f, made)
 var paid = yields(sim, f, "gold")
 if paid: sim.gain(f, "Gold", paid)
 if base(f, "energy"): sim.Realms.put(sim, f, hub(sim), "Energy", base(f, "energy"))
 if f.id >= sim.humans or f.get("autopilot", false): think(sim, f)

## Something here waits for the player: used for the red marks on the buttons of the menus.
static func news(sim, f, page):
 if not open(sim, f): return false
 var s = state(f)
 match page:
  "Legends": return not s.claims.is_empty() or s.people.keys().any(func(k): return act_check(sim, f, k) == "")
  "Museum": return not homeless(f).is_empty() and seats(sim, f).any(func(k): return room(sim, f, k) > kept(f, k).size())
  "Government": return sim.Legates.waiting(sim, f) or s.order == "" and ORDERS.keys().any(func(k): return order_check(sim, f, k) == "") or s.laws.size() < slots(f) and LAWS.keys().any(func(k): return not s.laws.has(k) and law_check(sim, f, k) == "")
  "Religion": return voice(sim, f) != ""
  "Culture": return AGES.any(func(a): return WAYS.keys().any(func(k): return way_check(sim, f, a, k) == "")) or s.sway.keys().any(func(n): return invite_check(sim, f, n) == "")
  "Knowledge": return s.study == "" and QUESTIONS.keys().any(func(k): return question_check(sim, f, k) == "")
 return false

## The computer peoples use all of it too.
static func think(sim, f):
 var s = state(f)
 for k in s.claims.duplicate(): claim(sim, f, k)
 if s.study == "":
  for k in QUESTIONS: if ask(sim, f, k) == "": break
 if reform_free(sim, f):
  var better = ORDERS.keys().slice(ORDERS.keys().find(s.order) + 1)
  better.reverse()
  for k in better:
   if order_check(sim, f, k) == "" and (s.order == "" or ORDERS[k][2] > slots(f)):
    set_order(sim, f, k)
    break
 for k in LAWS: if not s.laws.has(k): law(sim, f, k)
 sim.Legates.think(sim, f)
 for a in AGES: for k in way_offers(sim, f): adopt(sim, f, a, k)
 for n in s.sway.keys(): invite(sim, f, n)
 if (sim.turn + f.id) % 8 == 0 and gold(f) > 600:
  for n in sim.ties.contacts(f): if mission(sim, f, n) == "": break
 for k in s.people.keys():
  if s.people[k].to or act(sim, f, k) == "": continue
  # They stay and serve where they are, or go where their work is.
  for place in journeys(sim, f, k):
   var from = s.people[k].at
   s.people[k].at = place
   var fits = act_check(sim, f, k) == ""
   s.people[k].at = from
   if fits:
    travel(sim, f, k, place)
    break
