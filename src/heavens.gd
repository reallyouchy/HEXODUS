extends RefCounted
## How the ordinary rules of a people reach the places it holds beyond the home world. There is one government, one faith,
## one culture, one line of great people and one museum. A world, a star system or a galaxy where people live is one more
## settlement to all of them: policies count there, governors serve there, believers live there and works hang there.
##
## f.sky: loyal {place: 0-100}, souls {place: share who keep the faith}, flock and sway {alien people: 0-100}, halls {place: [works]}

## A camp of one or two is not yet a settlement that policies count for.
const VILLAGE = 3.0
const START = 70.0
## What buildings do for influence (steps of 10%), faith (share won in a turn) and loyalty where they stand.
const HOUSES = {
"Orbital sanctum": {"faith": 2, "cult": 1}, "Star cathedral": {"faith": 4, "cult": 3}, "Void temple": {"faith": 6, "cult": 6},
"Gallery of worlds": {"cult": 3}, "Star theater": {"cult": 6}, "Galactic memory": {"cult": 12},
"Colonial court": {"loyal": 2}, "Regional capital": {"loyal": 4}, "Moon ring": {"cult": 4}, "Planet ring": {"cult": 4}, "Ringworld": {"cult": 6}, "Space elevator": {"cult": 4}, "Stellar engine": {"cult": 6}, "Dyson sphere": {"cult": 6}}
## The peoples that great people and governors of the later ages were born to. Whoever is not named here is human.
const KIN = {"Oru-of-the-Ninth-Tide": "Cephalid", "Hask Tel Vennor": "Strider", "Quill": "Winged", "Architect Dorn Uluru": "Colossus", "Zhi Marrow": "Mantid", "Seer Amaranth": "Crystalline", "Fleetmother Krax": "Saurian",
"The Archivist": "Fungal", "Sorrel of Two Suns": "Strider", "Echo Nine": "Crystalline", "Vast Tamsin": "Colossus", "The Quiet One": "Fungal", "Lord Admiral Thessaly": "Mantid",
"Ix of the Long Count": "Mantid", "Tidewife Ulloo": "Cephalid", "Warden Skarr": "Saurian", "Sower Mott": "Fungal", "Facet Nine": "Crystalline"}

## What each of them says: on meeting you, when pleased, when angry.
const SAYS = {
"Oru-of-the-Ninth-Tide": ["Eight arms, eight notebooks, one question. Hold this for me.", "Yes! Write that down. I have run out of arms.", "You drained the pool I was thinking in."],
"Hask Tel Vennor": ["I carve with starlight and a very long lens. Stand still.", "It will be finished after we are all gone. Good.", "You asked for it smaller. Leave."],
"Quill": ["I write for the wind, on worlds that have none. Listen anyway.", "You hummed it! Nobody hums it.", "They clapped between the movements. All of them."],
"Architect Dorn Uluru": ["A bridge between two stars? A small job.", "It holds. Of course it holds.", "You took out one stone to see what would happen."],
"Zhi Marrow": ["I count in sixes, and I always come out ahead.", "A fair price. How unusual. I shall frame it.", "You paid me in tens."],
"Seer Amaranth": ["I have thought about one star for four thousand years. It is a good star.", "You waited for the answer. Few do.", "You blinked, and missed a century."],
"Fleetmother Krax": ["I have retired twice. The raiders remember both times.", "Clean flying. No holes. I am almost proud.", "You left ships behind. I count them every night."],
"The Archivist": ["We are a forest that reads. Come under the branches.", "A new book. We felt it in every root.", "You brought fire. Into a library."],
"Sorrel of Two Suns": ["Look at it for a century. Then tell me what you see.", "You looked twice. That is once more than most.", "You hung it upside down, under one sun."],
"Echo Nine": ["Only galaxies hear the low notes. You may feel them in your feet.", "They answered. It took nine hundred years.", "Something in this room is flat. It is you."],
"Vast Tamsin": ["I measure in light years, and I round up.", "The map is right and the stars were wrong. We moved them.", "You folded my chart."],
"The Quiet One": ["Yes. I am well, thank you. Now ask.", "I knew you would be kind. I am glad all the same.", "I heard what you decided not to say."],
"Lord Admiral Thessaly": ["I turned back the dark once, with nine ships. I kept one seat empty since.", "Nine ships were enough. You brought ten. Thank you.", "You signed peace with it?"],
"Ix of the Long Count": ["Six sixes of sixes, and not one coin astray.", "The books close. Hear that click?", "Someone rounded down."],
"Tidewife Ulloo": ["Eight books open, and I am at the good part of every one.", "The young ones swam to school early today.", "You let the ink get dry."],
"Warden Skarr": ["Nobody has crossed this wall. Two have asked nicely.", "Quiet night. I like them quiet.", "You left the gate open for a parade."],
"Sower Mott": ["Mind where you step. That is also me.", "Rain, and good company. We grew a finger's width today.", "You paved a part of me."],
"Facet Nine": ["Stand there. You are in the light, and the light is singing.", "You heard the ninth voice. That is the shy one.", "You closed the shutters in the middle of a verse."]}
static func lines(k): return SAYS[k]
## They look the same in every campaign, as every great person does.
static func look(k):
 var r = RandomNumberGenerator.new()
 r.seed = hash(k)
 var h = r.randf()
 return {"base": KIN[k], "skin": Color.from_hsv(h, r.randf_range(0.25, 0.5), r.randf_range(0.5, 0.74)), "trim": Color.from_hsv(fposmod(h + r.randf_range(0.36, 0.62), 1.0), r.randf_range(0.42, 0.66), r.randf_range(0.45, 0.7)),
  "tall": r.randf_range(0.9, 1.15), "wide": r.randf_range(0.9, 1.2), "eye": Color.from_hsv(r.randf(), 0.7, 1.0), "seed": r.randi() % 1000}

static func state(f):
 if not f.has("sky"): f.sky = {}
 if not f.sky.has("halls"): f.sky.merge({"loyal": {}, "souls": {}, "flock": {}, "sway": {}, "halls": {}})
 return f.sky

static func scale_of(sim, place):
 if sim.cosmos.find(place) >= 0: return "galactic"
 return "stellar" if sim.galaxy.find(place) >= 0 else "planetary"
static func away(sim, f): return f.has("space") and f.has("stars") and sim.Projects.spacefaring(f)
## Every place beyond the home world where people of yours live.
static func places(sim, f): return sim.Townships.places(sim, f).map(func(e): return e[1])
static func folk(sim, f, place): return sim.Townships.people(sim, f, scale_of(sim, place), place)
static func settled(sim, f, place): return folk(sim, f, place) >= VILLAGE
static func houses(sim, f, place, key): return sim.Realms.stands(f, place).reduce(func(n, k): return n + HOUSES.get(k, {}).get(key, 0), 0)

# ---- what the choices of a people add in one place

## Government, policies, great people and traditions, as in any city. Beliefs speak only where the faith is kept.
static func rule(sim, f, key, place):
 if not settled(sim, f, place): return 0
 var n = sim.rule_bonus(f, key) + sim.trad_bonus(f, key) + belief(sim, f, key, place)
 var word = {"sch": "sci", "health": "happy"}.get(key, key)
 if f.gov: n += sim.Gifts.flat("GOVS", f.gov, word)
 for k in f.policies: n += sim.Gifts.flat("POLICIES", k, word)
 return n
static func belief(sim, f, key, place):
 if not faithful(f, place): return 0
 var n = 0
 var i = ["food", "prod", "gold", "sch", "cult"].find(key)
 for k in f.belief:
  if not sim.Faiths.BELIEFS.has(k): continue
  var row = sim.Faiths.BELIEFS[k][1]
  if key == "health": n += row.get("health", 0) + row.get("content", 0)
  if i < 0: continue
  for part in ["all", "peace" if f.war.is_empty() else "war"] + (["big"] if folk(sim, f, place) >= 8 else []): n += row.get(part, [0, 0, 0, 0, 0])[i]
  if row.has("per") and row.per[0] == i: n += int(folk(sim, f, place) * state(f).souls[place] / 100.0 / row.per[1])
 return n

## The works that hang in one place.
static func works(sim, f, place, key):
 var n = 0
 for w in state(f).halls.get(place, []): n += sim.Treasures.bonus(w).get(key, 0) + (sim.Gifts.flat("WORKS", w, key) if sim.Gifts.Data.WORKS.has(w) else 0)
 return n

## Everything a place adds beyond what its residents make by hand: food, prod, sch, gold or cult (steps of 10% influence).
static func makes(sim, f, place, key):
 if f.realm.raid.has(place) or loyal(f, place) < sim.Loyalty.REVOLT: return 0
 var as_city = "sci" if key == "sch" else key
 return rule(sim, f, key, place) + works(sim, f, place, as_city) + sim.Governors.at(sim, f, place, as_city) + (houses(sim, f, place, "cult") if key == "cult" else 0)

static func yields(sim, f, key):
 if key not in ["food", "prod", "sch", "gold"] or not away(sim, f): return 0
 return places(sim, f).reduce(func(n, k): return n + makes(sim, f, k, key), 0)

## Influence is population times its bonuses, here as in a city.
static func influence(sim, f, place): return folk(sim, f, place) * (1.0 + makes(sim, f, place, "cult") * 0.1)
static func influence_all(sim, f): return places(sim, f).reduce(func(n, k): return n + influence(sim, f, k), 0.0) if away(sim, f) else 0.0
## [works, wonders, influence, visitors] of one place, counted the way a city's are.
static func drawn(sim, f, place):
 var shown = state(f).halls.get(place, []).size()
 var grand = sim.Realms.stands(f, place).filter(func(k): return k in sim.Realms.WONDERS).size()
 var sway = int(influence(sim, f, place) / 8.0)
 return [shown, grand, sway, 3 * shown + 2 * grand + sway + works(sim, f, place, "tour") + sim.Governors.at(sim, f, place, "tour")]

# ---- great works

## A place that can keep works, in the shape of a city, so the museum treats it as one.
static func hall(sim, f, place):
 var kept = state(f).halls
 if not kept.has(place): kept[place] = []
 return {"name": place, "place": place, "owner": f.id, "at": -1, "built": sim.Realms.stands(f, place), "works": kept[place]}
static func halls(sim, f):
 if not f.has("realm") or not away(sim, f): return []
 return f.realm.built.keys().filter(func(k): return f.realm.built[k].any(func(b): return sim.Treasures.SLOTS.has(b))).map(func(k): return hall(sim, f, k))

# ---- deeds of the later great people

static func deed_words(code):
 var n = code.get_slice(":", 1)
 var s = "" if n == "1" else "s"
 match code.get_slice(":", 0):
  "probed": return "Survey %s worlds" % n
  "stars": return "Survey %s star systems" % n
  "charted": return "Chart %s galax%s" % [n, "y" if n == "1" else "ies"]
  "raised": return "Raise %s works in space" % n
  "kind": return "Build a%s %s" % ["n" if n.left(1) in "AEIOU" else "", n.to_lower()]
  "places": return "Settle %s place%s in space" % [n, s]
  "folk": return "Lead %s residents in space" % n
  "fleet": return "Keep %s craft in space" % n
  "lanes": return "Run %s space trade route%s" % [n, s]
  "claims": return "Hold %s star systems" % n
  "contacts": return "Meet %s alien people%s" % [n, s]
  "energy": return "Have %s spare electricity a turn" % n
  "souls": return "%s place%s in space of your faith" % [n, s]
  "flock": return "%s alien people%s of your faith" % [n, s]
  "works": return "Own %s great works" % n
  "sway": return "%s%% influence over an alien people" % n
 return code

static func measure(sim, f, code):
 if not away(sim, f): return 0
 var s = state(f)
 var r = sim.Realms.state(f)
 match code.get_slice(":", 0):
  "probed": return f.space.get("probed", {}).size()
  "stars": return f.stars.get("probed", {}).size()
  "charted": return f.stars.get("charted", {}).size()
  "raised": return r.built.values().reduce(func(n, a): return n + a.size(), 0)
  "kind": return int(sim.Realms.has(f, code.get_slice(":", 1)))
  "places": return places(sim, f).size()
  "folk": return int(places(sim, f).reduce(func(n, k): return n + folk(sim, f, k), 0.0))
  "fleet": return r.fleet.size()
  "lanes": return r.fleet.filter(func(x): return x.has("route")).size()
  "claims": return r.claims.size()
  "contacts": return sim.ties.contacts(f).size()
  "energy": return int(sim.Realms.purse(sim, f, "Energy"))
  "souls": return places(sim, f).filter(func(k): return faithful(f, k)).size()
  "flock": return s.flock.values().filter(func(n): return n >= 50.0).size()
  "works": return f.works.size() + sim.Treasures.homes(sim, f).reduce(func(n, c): return n + c.works.size(), 0)
  "sway": return int(s.sway.values().max()) if s.sway else 0
 return 0
static func earned(sim, f, code): return measure(sim, f, code) >= (1 if code.begins_with("kind:") else int(code.get_slice(":", 1)))

## An explorer aboard a craft surveys the nearest stars, and the next galaxy once the way there is open.
static func chart(sim, f, n):
 if not away(sim, f): return
 for b in sim.system.bodies: for o in [b] + b.moons: f.space.probed[o.name] = true
 var gx = sim.galaxy
 var near = range(gx.systems.size()).filter(func(j): return not f.stars.probed.has(gx.systems[j].name))
 near.sort_custom(func(a, b): return gx.systems[a].pos.distance_to(gx.systems[gx.home].pos) < gx.systems[b].pos.distance_to(gx.systems[gx.home].pos))
 if sim.Realms.open(sim, f, "stellar"): for j in near.slice(0, n): f.stars.probed[gx.systems[j].name] = true
 if not sim.Realms.open(sim, f, "galactic"): return
 if not f.stars.has("charted"): f.stars.charted = {}
 for g in sim.cosmos.galaxies.slice(1):
  if f.stars.charted.has(g.name): continue
  f.stars.charted[g.name] = sim.turn
  return

# ---- loyalty, by the same measure as in a city

static func loyal(f, place): return f.get("sky", {}).get("loyal", {}).get(place, START)
## The people whose sphere a place lies in, unless you have an understanding with them.
static func shadow(sim, f, place):
 var i = sim.galaxy.find(place)
 var q = sim.galaxy.polity_of(i) if i >= 0 else null
 if q == null or sim.galaxy.systems[q.home].name == place or sim.Realms.held(sim, f, sim.galaxy.systems[q.home].name): return null
 return q
static func factors(sim, f, place):
 var out = [["Shared culture", 1.0]]
 if faithful(f, place): out.append(["Shared faith", 1.0])
 out.append(["Happiness", clampf((sim.Townships.mood(sim, f, scale_of(sim, place), place) - 45) / 14.0, -3.0, 3.0)])
 out.append(["Distance from the capital", -{"planetary": 0.5, "stellar": 1.5, "galactic": 2.0}[scale_of(sim, place)]])
 var n = houses(sim, f, place, "loyal")
 if n: out.append(["Public buildings", float(n)])
 n = rule(sim, f, "loyal", place)
 if n: out.append(["Policy", float(n)])
 n = sim.Governors.at(sim, f, place, "loyal")
 if n: out.append(["Governor", float(n)])
 if place in f.stars.get("charters", []): out.append(["A charter of their own", 2.0])
 var q = shadow(sim, f, place)
 if q and "Non-aggression" not in sim.ties.contacts(f).get(q.name, {}).get("treaties", []): out.append(["Foreign culture", -1.5])
 if f.realm.raid.has(place): out.append(["Raiders", -3.0])
 if sim.turmoil(f): out.append(["Turmoil", -4.0])
 elif sim.strained(f): out.append(["Strained rule", -1.5])
 out.sort_custom(func(a, b): return absf(a[1]) > absf(b[1]))
 return out
static func change(sim, f, place): return clampf(factors(sim, f, place).reduce(func(n, e): return n + e[1], 0.0), -8.0, 6.0)

static func rebel(sim, f, place):
 state(f).loyal[place] = 10.0
 if scale_of(sim, place) != "stellar" or sim.statecraft.active(sim, "Colonial rights"): return
 state(f).loyal.erase(place)
 f.stars.colonies.erase(place)
 f.realm.claims.erase(place)
 sim.ties.contacts(f)["Free " + place] = {"met": sim.turn, "rel": -5, "treaties": [], "pending": [], "temper": 2, "system": place}
 sim.log_event(f.id, "%s threw off your rule and became a free people" % place)

# ---- faith

static func faithful(f, place): return f.get("faith", "") != "" and f.get("sky", {}).get("souls", {}).get(place, 0.0) >= 50.0
static func followers(sim, f): return int(places(sim, f).reduce(func(n, k): return n + folk(sim, f, k) * state(f).souls.get(k, 0.0) / 100.0, 0.0)) if away(sim, f) else 0

static func preach(sim, f):
 var s = state(f)
 var zeal = sim.Faiths.wide(f, "spread")
 for k in places(sim, f): s.souls[k] = minf(100.0, s.souls.get(k, 10.0) + 1.0 + zeal + houses(sim, f, k, "faith") + works(sim, f, k, "faith") + sim.Governors.at(sim, f, k, "faith"))
 # The faith travels with trade, and with every preacher who has flown there.
 for n in sim.ties.contacts(f):
  win(sim, f, n, (1.0 if "Trade compact" in sim.ties.contacts(f)[n].treaties else 0.0) * (0.4 + 0.3 * zeal))
 for x in f.realm.fleet.duplicate():
  if x.to or not sim.Faiths.preacher(sim, x.unit): continue
  var q = sim.galaxy.polity_of(sim.galaxy.find(x.at)) if sim.galaxy.find(x.at) >= 0 else null
  var power = 5.0 * sim.Faiths.strength(sim, x.unit, f)
  if x.at in places(sim, f) and s.souls[x.at] < 100.0: s.souls[x.at] = minf(100.0, s.souls[x.at] + power)
  elif q and sim.ties.contacts(f).has(q.name) and s.flock.get(q.name, 0.0) < 100.0: win(sim, f, q.name, power)
  else: continue
  x.unit.charges = sim.Faiths.charges(sim, x.unit) - 1
  sim.log_event(f.id, "%s spread your faith at %s" % [x.unit.get("person", sim.title(x.unit.kind)), x.at])
  if x.unit.charges > 0: continue
  f.realm.fleet.erase(x)
  if x.unit.has("person"): f.people.erase(x.unit.person)
static func win(sim, f, name, n):
 if n <= 0.0: return
 var flock = state(f).flock
 var was = flock.get(name, 0.0)
 flock[name] = minf(100.0, was + n)
 # Two faiths cannot both have the same hearts.
 for o in sim.players: if o.id != f.id and o.get("sky", {}).get("flock", {}).has(name): o.sky.flock[name] = minf(o.sky.flock[name], 100.0 - flock[name])
 if was < 50.0 and flock[name] >= 50.0:
  sim.ties.contacts(f)[name].rel = mini(80, sim.ties.contacts(f)[name].rel + 15)
  sim.log_event(f.id, "Your faith now leads among the %s" % name)

# ---- culture

## How far your influence carries among an alien people in a turn.
static func pull(sim, f, name):
 var row = sim.ties.contacts(f)[name]
 var q = sim.galaxy.polity(name)
 return 0.12 * sqrt(maxf(0.0, sim.influence(f))) * (1.5 if "Trade compact" in row.treaties else 1.0) * (1.25 if state(f).flock.get(name, 0.0) >= 50.0 else 1.0) - 0.3 - (0.05 * sim.Aliens.age(sim, q) if q else 0.0) - (1.0 if row.rel < -20 else 0.0)

static func invite_check(sim, f, name):
 var row = sim.ties.contacts(f).get(name)
 if row == null: return "No contact"
 var q = sim.galaxy.polity(name)
 if not (q and q.has("home")) and not row.has("system"): return "They have no star of their own"
 if q: for o in sim.players: if o.has("realm") and sim.Realms.held(sim, o, sim.galaxy.systems[q.home].name): return "They live under your rule" if o.id == f.id else "They live under " + sim.label(o.id)
 if state(f).sway.get(name, 0.0) < 100.0: return "They join at 100% influence"
 return "" if row.rel >= 20 else "Needs relations of +20"
static func invite(sim, f, name):
 var why = invite_check(sim, f, name)
 if why: return why
 var q = sim.galaxy.polity(name)
 var star = sim.galaxy.systems[q.home].name if q else sim.ties.contacts(f)[name].system
 f.stars.colonies[star] = sim.turn
 f.realm.claims[star] = sim.turn
 f.stars.probed[star] = true
 state(f).loyal[star] = 90.0
 state(f).sway.erase(name)
 if q == null: sim.ties.contacts(f).erase(name)
 sim.honor(f, 60)
 sim.log_event(f.id, "The %s joined your people of their own will   ·   %s is yours" % [name, star])
 return ""

# ---- turns

static func turn(sim, f):
 if not away(sim, f): return
 var s = state(f)
 var here = places(sim, f)
 for k in here:
  var was = loyal(f, k)
  s.loyal[k] = clampf(was + change(sim, f, k), 0.0, 100.0)
  if was >= sim.Loyalty.UNREST and s.loyal[k] < sim.Loyalty.UNREST: sim.log_event(f.id, "%s is growing disloyal" % k)
  if was >= sim.Loyalty.REVOLT and s.loyal[k] < sim.Loyalty.REVOLT: sim.log_event(f.id, "%s is on the edge of revolt   ·   nobody works there" % k)
  if s.loyal[k] <= 0.0: rebel(sim, f, k)
  if sim.has("Aviation", f): f.tourism += drawn(sim, f, k)[3]
 for t in [s.loyal, s.souls]: for k in t.keys(): if k not in here: t.erase(k)
 if f.faith: preach(sim, f)
 if sim.has("Language", f): for n in sim.ties.contacts(f): s.sway[n] = clampf(s.sway.get(n, 0.0) + pull(sim, f, n), 0.0, 100.0)
 # What hung in a place that is lost comes back to storage, to wait for another home.
 for k in s.halls.keys():
  if s.halls[k] and not sim.Realms.stands(f, k).any(func(b): return sim.Treasures.SLOTS.has(b)):
   f.works.append_array(s.halls[k])
   s.halls.erase(k)
 if f.id >= sim.humans: for n in s.sway.keys(): invite(sim, f, n)
