extends RefCounted
## What every age leaves in the ground. Whatever a people raises stays under its tile when it is built over, burned,
## pillaged, abandoned or drowned, one layer on another, and so do the quarters of a city that has outgrown an age and the
## fields where armies met. Other worlds keep their remains the same way, and some were lived on long before us.
## Archeologists open the ground from the top down. What they find carries the story of the layer it lay in, and whoever
## finds it chooses what becomes of it. That choice leaves a mark of its own.

const Treasures = preload("res://src/treasures.gd")
## A layer holds {what, trade, age, from, turn, who, how, size, gov, faith}. Size runs from 0, a field, to 3, a city or a wonder.
const BURIAL = 20
const DEEP = 7

const TRADES = {
"farm": ["Farm", "Pasture", "Hunting lodge", "Plantation", "Fishing boats", "Windmill", "Canal garden", "Mulberry grove", "Garden", "Watermill", "Terrace farm", "Chinampa", "Polder mill", "Hacienda", "Reef islet"],
"craft": ["Mine", "Quarry", "Lumber mill", "Tin dredge", "Workshop", "Sawmill", "Factory", "Foundry", "Refinery", "Electronics plant", "Iron forge", "Murex dye works", "Guild hall", "Recycling center", "Oil well", "Orbital shipyard", "Stellar shipyard", "Galactic shipyard"],
"war": ["Fort", "Missile silo", "Barracks", "Stable", "City walls", "Trelleborg", "Motte and bailey", "Svan tower", "Ispán castle", "Ikanda", "Syssitia", "Wagon ring", "Exerzierhaus", "Orbital battery", "Bastion", "Void bastion", "Dreadmoon", "Battlefield"],
"faith": ["Temple", "Sacred site", "Moai", "Standing stone", "Stone alignment", "Stone circle", "Earth mound", "Earth tomb", "Platform mound", "Monument", "Ziggurat", "Stupa", "Wat", "Mortuary temple", "Nemeton", "Kurgan", "Marae", "Heiau", "Gopuram", "Mahavihara", "Stele field", "Candi bentar"],
"trade": ["Market", "Harbor", "Bank", "Caravanserai", "Feitoria", "Cothon", "Pearl bank", "Coffee house", "Sukiennice", "Registan", "Stock exchange", "Star exchange", "Spaceport"],
"lore": ["Library", "School", "University", "Research lab", "Laboratory", "Observatory", "Quantum lab", "Tablet house", "Edubba", "Royal library", "House of Wisdom", "Madrasa", "Scriptorium", "Imperial academy", "Sankore hall", "Palatine school", "Imperial observatory", "Papyrus house", "Galactic archive"],
"power": ["Oil plant", "Coal plant", "Hydro dam", "Geothermal plant", "Wind farm", "Solar farm", "Nuclear plant", "Launch pad", "Power lines", "Water main", "Train station", "Fusion plant", "Antimatter reactor", "Solar collector", "Dyson sphere", "Void well"]}
static func trade_of(what):
 for k in TRADES: if what in TRADES[k]: return k
 return "home"

## What turns up, by trade and by how old the layer is: [name, model].
const FINDS = {
"home": [["Bone needle", "needle"], ["Painted bowl", "bowl"], ["Pewter jug", "jar"], ["Porcelain cup", "bowl"], ["Pocket telephone", "slab"], ["Memory crystal", "crystal"]],
"farm": [["Grinding stone", "bowl"], ["Bronze sickle", "sickle"], ["Iron plowshare", "blade"], ["Threshing gear", "gear"], ["Seed vault jar", "jar"], ["Growth lamp", "lamp"]],
"craft": [["Flint core", "stone"], ["Casting mold", "slab"], ["Smith's hammer", "hammer"], ["Flywheel", "gear"], ["Circuit board", "slab"], ["Assembler core", "crystal"]],
"war": [["Spear point", "blade"], ["Bronze spearhead", "blade"], ["Broken sword", "sword"], ["Officer's medal", "coin"], ["Drone rotor", "gear"], ["Shield emitter", "lamp"]],
"faith": [["Carved idol", "idol"], ["Votive figurine", "idol"], ["Pilgrim's badge", "coin"], ["Chapel bell", "bell"], ["Shrine lantern", "lamp"], ["Singing stone", "crystal"]],
"trade": [["Shell necklace", "beads"], ["Stamped seal", "coin"], ["Merchant's weight", "bell"], ["Trading token", "coin"], ["Payment card", "slab"], ["Star chart plate", "slab"]],
"lore": [["Notched tally bone", "needle"], ["Clay tablet", "slab"], ["Sealed inkwell", "jar"], ["Brass orrery wheel", "gear"], ["Data disc", "coin"], ["Thought lattice", "crystal"]],
"power": [["Hearth stone", "stone"], ["Oil lamp", "lamp"], ["Mill wheel cog", "gear"], ["Steam valve", "gear"], ["Reactor gauge", "coin"], ["Fusion igniter", "lamp"]],
"elder": [["Humming sphere", "sphere"], ["Folded key", "needle"], ["Glass seed", "crystal"], ["Black mirror", "slab"], ["Star compass", "coin"], ["Silent choir", "idol"]]}
static func band(age): return 0 if age < 3 else (1 if age < 6 else (2 if age < 9 else (3 if age < 11 else (4 if age < 13 else 5))))
## What a find does for the city that shows it, first of each trade. Older layers and greater works are worth more.
const WORTH = {"home": ["happy", "tour"], "farm": ["food", "sci"], "craft": ["prod", "sci"], "war": ["prod", "tour"], "faith": ["faith", "cult"], "trade": ["gold", "tour"], "lore": ["sci", "cult"], "power": ["prod", "sci"], "elder": ["sci", "cult"]}

# ---- dates and names

static func when(sim, turn):
 var y = sim.year(turn)
 var step = 100 if y < -3000 else (10 if y < 1500 else 1)
 y = int(y / float(step)) * step
 return "%s BCE" % sim.spaced(-y) if y < 0 else ("%d CE" % maxi(1, y) if y < 1000 else str(y))

static func maker(sim, who):
 if who == -9: return "a people nobody remembers"
 return sim.label(who) if who >= 0 and who < sim.players.size() + sim.posts.size() else "a people nobody remembers"

## The name of a layer in the middle of a sentence: things are lowered and given an article, names of places stay as they are.
static func the(what):
 if what.begins_with("Quarter of "): return "the old quarter of " + what.trim_prefix("Quarter of ")
 var R = load("res://src/rules.gd")
 var thing = trade_of(what) != "home" or R.BUILD.has(what) or what in ELDER or what in ["Battlefield", "Forgotten camp", "Lost town"]
 return ("the " + (what if R.WONDERS.has(what) else what.to_lower())).replace("the The ", "The ") if thing else what

static func article(what):
 if load("res://src/rules.gd").WONDERS.has(what): return "the " + what
 return ("an " if what[0].to_lower() in ["a", "e", "i", "o", "u"] else "a ") + what.to_lower()

# ---- laying down

static func layer(sim, what, who, size, how, from = -1, age = -1, trade = ""):
 var f = sim.players[who] if who >= 0 and who < sim.players.size() else null
 return {"what": what, "trade": trade if trade else trade_of(what), "age": age if age >= 0 else (f.age if f else sim.age_at(sim.turn)), "from": from if from >= 0 else sim.turn, "turn": sim.turn,
  "who": who, "how": how, "size": size, "gov": f.gov if f else "", "faith": f.faith if f and f.faith else ""}

static func add(list, e):
 # The same thing raised twice by the same hands is one layer, that lasted longer.
 if list and list.back().what == e.what and list.back().who == e.who and list.back().age == e.age:
  list.back().turn = e.turn
  list.back().how = e.how
  return
 list.append(e)
 if list.size() > DEEP:
  var least = 0
  for k in list.size() - 1: if list[k].size < list[least].size: least = k
  list.remove_at(least)

static func lay(sim, id, e):
 var t = sim.world.tiles[id]
 if not t.has("strata"): t.strata = []
 add(t.strata, e)

## Whoever brings something down says so here, so that the layer knows how it ended.
static func blame(sim, id, how): sim.world.tiles[id].fell = [sim.turn, how]

static func ending(sim, id, t, next):
 if t.has("fell") and sim.turn - t.fell[0] <= 1: return t.fell[1]
 if next: return "built over with %s" % article(next)
 var c = sim.city_at(id)
 if c: return "buried under the streets of %s" % c.name
 if t.water: return "drowned by the sea"
 if t.get("fallout", 0) > sim.turn: return "burned in nuclear fire"
 if t.has("ashfall"): return "buried in ash"
 return "abandoned"

const STOOD = {"wonder": 3, "building": 1, "improvement": 0}
const LASTING = ["Fort", "Moai", "Standing stone", "Stone alignment", "Stone circle", "Earth mound", "Earth tomb", "Platform mound", "Hydro dam", "Nuclear plant", "Launch pad", "Missile silo"]
## Once a round the whole world is looked over. What stood last time and is gone now went into the ground.
static func survey(sim):
 for id in sim.world.tiles.size():
  var t: Dictionary = sim.world.tiles[id]
  var stood = t.get("stood")
  if stood == null and t.improvement == "" and not t.get("wonder", "") and not t.get("building", ""): continue
  if stood == null:
   stood = {}
   t.stood = stood
  for slot in STOOD:
   var now = t.get(slot, "")
   var was = stood[slot][0] if stood.has(slot) else ""
   if now == was: continue
   if was: lay(sim, id, layer(sim, was, stood[slot][2], 2 if was in LASTING else STOOD[slot], ending(sim, id, t, now), stood[slot][1], stood[slot][3]))
   if now:
    var owner = t.owner
    stood[slot] = [now, sim.turn, owner, sim.players[owner].age if owner >= 0 and owner < sim.players.size() else sim.age_at(sim.turn)]
    if t.has("heritage"): spoil(sim, id, article(now))
   else: stood.erase(slot)
  if stood.is_empty(): t.erase("stood")
 keepers(sim)
 sky_survey(sim)

## A preserved site is worth a visit for as long as nobody builds on it.
static func keepers(sim):
 for id in sim.world.tiles.size():
  var t: Dictionary = sim.world.tiles[id]
  if not t.has("heritage"): continue
  if t.water or sim.city_at(id) and not t.heritage.get("town", false):
   spoil(sim, id, "the sea" if t.water else "a city")
   continue
  if t.owner < 0 or t.owner >= sim.players.size(): continue
  sim.players[t.owner].tourism += 1 + t.heritage.size
  sim.honor(sim.players[t.owner], 1)
 var sky = sim.options.get("sky_kept", {})
 for place in sky:
  if sky[place].by >= sim.players.size(): continue
  sim.players[sky[place].by].tourism += 1 + sky[place].size
  sim.honor(sim.players[sky[place].by], 1)

static func spoil(sim, id, by):
 var t = sim.world.tiles[id]
 var e = t.heritage
 t.erase("heritage")
 for l in t.get("strata", []): l.erase("kept")
 if t.owner >= 0 and t.owner < sim.players.size(): sim.log_event(t.owner, "The preserved remains of %s were lost to %s" % [the(e.what), by], id)

## A settlement goes into the ground whole, with all that was built inside it.
static func town_fell(sim, c, how):
 var camp = sim.stage(c) == 0
 var e = layer(sim, c.name + (" camp" if camp else ""), c.owner, 1 if camp else 3, how, c.get("born", -1), -1, "home")
 e.held = c.built.filter(func(k): return k != "Palace" and k not in sim.WONDERS).slice(0, 8)
 lay(sim, c.at, e)
 for i in c.get("urban", []): if i != c.at: lay(sim, i, layer(sim, "Quarter of " + c.name, c.owner, 2, how, c.get("born", -1), -1, "home"))

## A city builds its new age on top of the last one.
static func new_age(sim, f, was):
 for c in sim.towns(f.id):
  if sim.stage(c) == 0: continue
  for i in [c.at] + c.get("urban", []): lay(sim, i, layer(sim, "Quarter of " + c.name, f.id, 2 if sim.is_capital(c) else 1, "built over as the %s age began" % sim.AGES[f.age].to_lower(), c.get("born", -1), was, "home"))
 for place in f.get("space", {}).get("sites", {}).keys() + f.get("stars", {}).get("colonies", {}).keys():
  if not sim.Realms.home(sim, place): sky_lay(sim, place, layer(sim, "Quarter of " + place, f.id, 1, "built over as the %s age began" % sim.AGES[f.age].to_lower(), -1, was, "home"))
 mark_age(sim, f, was)

## Three fights on one tile within a few turns make a battlefield.
static func blood(sim, id, one, two):
 var t = sim.world.tiles[id]
 var e = t.get("blood", [0, 0])
 e = [sim.turn, e[1] + 1 if sim.turn - e[0] <= 5 else 1]
 t.blood = e
 if e[1] != 3 or t.water: return
 var l = layer(sim, "Battlefield", one, 1, "left to the crows after %s fought %s" % [maker(sim, one), maker(sim, two)])
 l.foe = two
 lay(sim, id, l)

static func sky_blood(sim, place, one, two):
 if not sim.options.has("sky_blood"): sim.options.sky_blood = {}
 var e = sim.options.sky_blood.get(place, [0, 0])
 e = [sim.turn, e[1] + 1 if sim.turn - e[0] <= 5 else 1]
 sim.options.sky_blood[place] = e
 if e[1] != 3: return
 var l = layer(sim, "Battlefield", one, 1, "left drifting after %s fought %s" % [maker(sim, one), maker(sim, two)])
 l.foe = two
 sky_lay(sim, place, l)

# ---- what each age is remembered for

## What a people did most in an age stays with its capital for good: [name, yield, how much, words].
const MARKS = {
"farm": ["Tillers of the land", "food", 2, "The fields cleared then are sown to this day"], "gather": ["Children of the wild", "food", 2, "Old paths to berries and game are still walked"],
"hunt": ["Followers of the herds", "food", 2, "Songs of the hunt are still sung"], "build": ["Builders", "prod", 2, "What the masons learned was never forgotten"], "trade": ["Traders", "gold", 3, "Old partners still ask after them"],
"worship": ["Believers", "cult", 1, "The feast days they set are still kept"], "battle": ["Warriors", "prod", 2, "The drill yards never closed"], "voyage": ["Seafarers", "gold", 3, "Their charts still hang in every harbor"],
"lore": ["Thinkers", "sci", 2, "Their questions are still being answered"], "raze": ["Burners of cities", "gold", 4, "The plunder is spent, and nobody has forgotten where it came from"],
"wonder": ["Raisers of wonders", "cult", 2, "People still come to see what they made"], "return": ["Keepers of memory", "cult", 2, "They gave back what was not theirs"]}
static func mark_age(sim, f, age):
 if not f.has("marks"): f.marks = {}
 var acts = f.get("acts", {})
 var had = f.get("acts_at", {})
 var score = {"lore": 6.0}
 for k in ["farm", "gather", "hunt", "build", "trade", "worship", "battle", "voyage"]: score[k] = (acts.get(k, 0) - had.get(k, 0)) * {"farm": 2.0, "build": 1.6, "trade": 2.0, "worship": 5.0, "battle": 2.5, "voyage": 0.8, "gather": 0.6, "hunt": 1.0}[k]
 var held = sim.wonders.values().count(f.id)
 score.wonder = 14.0 * maxi(0, held - had.get("wonder", 0))
 score.raze = 25.0 * (f.get("sacked", []).size() + f.get("razed", 0) - had.get("raze", 0))
 score.return = 12.0 * (f.get("returned", 0) - had.get("return", 0))
 var best = "lore"
 for k in score: if score[k] > score[best]: best = k
 f.marks[age] = {"kind": best, "turn": sim.turn, "gov": f.gov, "faith": f.faith if f.faith else ""}
 f.acts_at = acts.duplicate()
 f.acts_at.merge({"wonder": held, "raze": f.get("sacked", []).size() + f.get("razed", 0), "return": f.get("returned", 0)}, true)
 sim.log_event(f.id, "The %s age is remembered   ·   %s   ·   %s" % [sim.AGES[age].to_lower(), MARKS[best][0], Treasures.GIFT_WORDS[MARKS[best][1]] % MARKS[best][2]])

static func legacy(sim, c, key):
 if c.owner >= sim.players.size() or not sim.players[c.owner].has("marks") or not sim.is_capital(c): return 0
 var n = 0
 for m in sim.players[c.owner].marks.values(): if MARKS[m.kind][1] == key: n += MARKS[m.kind][2]
 return n

# ---- finding

static func ripe(sim, l, burial = BURIAL): return not l.has("kept") and sim.turn - l.turn >= burial
## The layer a dig would reach here first, or null. Old stones and old wonders can be dug around while they still stand.
static func top(sim, id):
 var t: Dictionary = sim.world.tiles[id]
 var list = t.get("strata", [])
 for k in range(list.size() - 1, -1, -1): if ripe(sim, list[k]): return list[k]
 for slot in ["wonder", "improvement"]:
  if not t.get("stood", {}).has(slot): continue
  var s = t.stood[slot]
  if t.get(slot, "") != s[0] or s[0] in t.get("sounded", []) or s[3] > 8 or sim.turn - s[1] < BURIAL or not Treasures.ancient(s[0]): continue
  return {"what": s[0], "trade": trade_of(s[0]), "age": s[3], "from": s[1], "turn": s[1], "who": s[2], "how": "still standing", "size": 3 if slot == "wonder" else 2, "gov": "", "faith": "", "standing": true}
 return null
static func deep(sim, id): return sim.world.tiles[id].get("strata", []).filter(func(l): return not l.has("kept")).size()

static func lift(sim, id):
 var t = sim.world.tiles[id]
 var l = top(sim, id)
 if l == null: return null
 if l.has("standing"): t.sounded = t.get("sounded", []) + [l.what]
 else: t.strata.erase(l)
 t.digs = t.get("digs", 0) + 1
 return l

## Divers can work the shallows once there is gear for it.
const DIVE = "Oceanography"
static func dive(sim): return DIVE if sim.lore.nodes.has(DIVE) else "Mechanization"
static func check(sim, f, id):
 var t: Dictionary = sim.world.tiles[id]
 if t.water:
  if t.kind != "Shallow ocean" or not t.has("strata"): return "Nothing lies on this sea floor"
  if not sim.has(dive(sim), f): return "Diving here requires " + dive(sim)
 if t.get("fallout", 0) > sim.turn: return "Radioactive ash covers this ground"
 if t.owner >= 0 and t.owner in f.war: return "Not on enemy ground"
 if sim.post_at(id): return "Another people lives here"
 var c = sim.city_at(id)
 if c and c.owner != f.id: return "Another people lives here"
 if top(sim, id): return ""
 return "What lies here is too recent. Come back in %d turns" % (BURIAL - (sim.turn - sim.world.tiles[id].strata.map(func(l): return l.turn).min())) if deep(sim, id) else "Nobody has left anything here. Ground where people built, fought or settled is marked on the map"

## A find: one of the great pieces when the layer is rich and one of its age is still in the ground, or else something of its own.
static func unearth(sim, l, where, salt):
 var h = absi(hash([sim.world.world_seed, sim.turn, salt, l.what]))
 if l.who != -9 and h % 100 < [15, 35, 60, 100][l.size]:
  var pool = Treasures.ERA.keys().filter(func(k): return absi(Treasures.ERA[k] - l.age) <= 1 and not sim.legends.has(k))
  if pool: return pool[(h / 100) % pool.size()]
 return make(sim, l, where, h)

static func make(sim, l, where, h):
 var trade = l.trade
 # A city holds something of everything that was built in it.
 if l.get("held", []): trade = trade_of(l.held[h % l.held.size()])
 var row = FINDS[trade][h % 6 if trade == "elder" else band(l.age)]
 var name = "%s of %s" % [row[0], where]
 var n = 2
 while Treasures.finds.has(name):
  name = "%s of %s, %s" % [row[0], where, "no. %d" % n]
  n += 1
 var worth = 1 + int(l.size > 1) + mini(2, int((sim.turn - l.from) / 80.0)) + int(l.who == -9)
 var gives = {WORTH[trade][0]: worth * (2 if WORTH[trade][0] in ["happy", "gold"] else 1)}
 if l.size > 1 or worth > 2: gives[WORTH[trade][1]] = 1 + int(worth > 3)
 var story = "Found in the remains of %s. Made by %s%s%s, %s" % [the(l.what), maker(sim, l.who), " under " + l.gov.to_lower() if l.gov else "", ", who followed " + l.faith if l.faith else "", l.how]
 if l.who == -9: story = "Found in the %s. Whoever made it was gone before anyone here looked up" % l.what
 Treasures.finds[name] = {"from": maker(sim, l.who).capitalize() if l.who == -9 else maker(sim, l.who), "about": story, "date": "Older than us" if l.who == -9 else "%s – %s" % [when(sim, l.from), when(sim, l.turn)], "gives": gives, "model": "find_" + row[1], "age": l.age}
 return name

# ---- what becomes of it

static func pending(f): return f.get("trove", [])
const CHOICES = {
"keep": ["Bring it home", "Museum", "Shown in one of your cities for as long as you hold it."],
"study": ["Take it apart", "Knowledge", "Nothing is left of it, but it teaches: a third of a discovery, more from great sites, and %d culture."],
"return": ["Give it back", "Diplomacy", "It goes to %s, who will remember it: better relations and %d culture."],
"leave": ["Leave it where it lies", "Stone", "The site is preserved. Whoever holds the ground gains %d tourism and 1 culture every turn, until someone builds here."]}

## Whose it is, by blood or by the ground it lay in, as an id, or -1.
static func heir(sim, f, e):
 var alive = func(id): return id >= 0 and id != f.id and (id < sim.players.size() and not sim.players[id].has("dormant") and not sim.towns(id).is_empty())
 if alive.call(e.layer.who): return e.layer.who
 if e.at >= 0 and alive.call(sim.world.tiles[e.at].owner): return sim.world.tiles[e.at].owner
 return -1
## The people of another star whose sky it was found under, or null.
static func native(sim, f, e):
 if e.place == "": return null
 var star = e.place if sim.galaxy.find(e.place) >= 0 else sim.star_of(e.place)
 var q = sim.Aliens.of(sim, star)
 return q if q and sim.ties.contacts(f).has(q.name) else null

static func why_not(sim, f, e, k):
 if k == "return": return "" if heir(sim, f, e) >= 0 or native(sim, f, e) else "Nobody is left to give it to"
 if k == "leave" and e.at >= 0:
  var t = sim.world.tiles[e.at]
  if t.water: return "Nobody can visit the sea floor"
  if sim.city_at(e.at) or t.improvement or t.get("building", "") and not e.layer.has("standing"): return "The ground is in use"
 return ""
static func words(sim, f, e, k):
 var text = CHOICES[k][2]
 match k:
  "study": return text % (4 + 4 * e.layer.size)
  "return":
   var q = heir(sim, f, e)
   var who = sim.label(q) if q >= 0 else ("the " + native(sim, f, e).name if native(sim, f, e) else "its people")
   return text % [who, 8 + 4 * e.layer.size]
  "leave": return text % (1 + e.layer.size)
 var q = heir(sim, f, e)
 return text + ("" if q < 0 or e.layer.who != q else " %s will not like it." % sim.label(q))

static func decide(sim, f, e, k):
 if e not in pending(f): return "Already decided"
 var why = why_not(sim, f, e, k)
 if why: return why
 f.trove.erase(e)
 if not f.has("fates"): f.fates = {}
 f.fates[k] = f.fates.get(k, 0) + 1
 var where = the(e.layer.what)
 match k:
  "keep":
   Treasures.acquire(sim, f, e.name, "Found in the remains of %s" % where)
   if e.layer.who == heir(sim, f, e) and e.layer.who >= 0:
    var o = sim.players[e.layer.who]
    o.opinion[f.id] -= 5
    sim.remember(o, f.id, 1.0, "%s keeps the %s" % [sim.label(f.id), e.name])
  "study":
   sim.legends[e.name] = f.id
   var c = sim.capital(f.id)
   if c: sim.Gifts.give(sim, f, c, ["third", 1 + int(e.layer.size > 1) + int(e.layer.who == -9)])
   sim.honor(f, 4 + 4 * e.layer.size)
   sim.log_event(f.id, "The %s gave up its secrets" % e.name)
  "return":
   var id = heir(sim, f, e)
   if id >= 0:
    var o = sim.players[id]
    o.opinion[f.id] += 12 + 3 * e.layer.size
    Treasures.acquire(sim, o, e.name, "Returned by %s" % sim.label(f.id))
   else:
    var q = native(sim, f, e)
    sim.ties.contacts(f)[q.name].rel += 15
    sim.legends[e.name] = -9
   f.returned = f.get("returned", 0) + 1
   sim.honor(f, 8 + 4 * e.layer.size)
   sim.log_event(f.id, "The %s went home" % e.name)
  "leave":
   if e.at >= 0:
    var t = sim.world.tiles[e.at]
    if not t.has("strata"): t.strata = []
    e.layer.kept = true
    e.layer.erase("standing")
    t.strata.append(e.layer)
    t.heritage = {"what": e.layer.what, "size": maxi(e.layer.size, t.get("heritage", {}).get("size", 0)), "by": f.id, "turn": sim.turn}
   else:
    if not sim.options.has("sky_kept"): sim.options.sky_kept = {}
    sim.options.sky_kept[e.place] = {"what": e.layer.what, "size": e.layer.size, "by": f.id, "turn": sim.turn}
   sim.log_event(f.id, "The remains of %s are preserved" % where)
 # What was made for this site alone and never came to a museum need not be remembered.
 if Treasures.finds.has(e.name) and k in ["study", "leave"]:
  Treasures.finds.erase(e.name)
  sim.legends.erase(e.name)
 return ""

static func turned_up(sim, f, name, l, at, place):
 var e = {"name": name, "layer": l, "at": at, "place": place}
 if not f.has("trove"): f.trove = []
 f.trove.append(e)
 if f.id < sim.humans: return
 var warm = sim.Temperament.warmth(sim, f)
 var pick = "keep"
 if warm >= 6 and why_not(sim, f, e, "return") == "": pick = "return"
 elif l.size >= 2 and why_not(sim, f, e, "leave") == "" and at >= 0 and sim.world.tiles[at].owner == f.id and (sim.turn + f.id) % 2: pick = "leave"
 elif not sim.towns(f.id).any(func(c): return Treasures.fits(c, name)): pick = "study"
 decide(sim, f, e, pick)

## A find nobody chose for goes home with the archeologists.
static func overdue(sim, f): for e in pending(f).duplicate(): decide(sim, f, e, "keep")

static func region(sim, id):
 var c = sim.city_at(id)
 if c: return c.name
 var near = null
 for o in sim.cities: if near == null or sim.world.near(o.at, id) < sim.world.near(near.at, id): near = o
 return near.name if near and sim.world.near(near.at, id) < 9.0 else sim.world.tiles[id].get("natural", "the open country")
static func dig(sim, f, id):
 var l = lift(sim, id)
 var place = l.what.trim_prefix("Quarter of ").trim_suffix(" camp") if l.trade == "home" and l.size > 0 else (region(sim, id))
 turned_up(sim, f, unearth(sim, l, place, id), l, id, "")

# ---- other worlds

static func sky(sim, place): return sim.options.get("sky_strata", {}).get(place, [])
static func sky_lay(sim, place, e):
 if not sim.options.has("sky_strata"): sim.options.sky_strata = {}
 if not sim.options.sky_strata.has(place): sim.options.sky_strata[place] = []
 add(sim.options.sky_strata[place], e)
static func sky_standing(sim):
 var out = {}
 for f in sim.players:
  var built = f.get("realm", {}).get("built", {})
  for place in built: for k in built[place]:
   var key = [f.id, place, k]
   out[key] = out.get(key, 0) + 1
  for place in f.get("stars", {}).get("colonies", {}): out[[f.id, place, "Colony of " + place]] = 1
  for place in f.get("space", {}).get("sites", {}): if f.space.sites[place] == "Colony": out[[f.id, place, "Colony of " + place]] = 1
 return out
static func sky_survey(sim):
 var now = sky_standing(sim)
 var was = sim.options.get("sky_stood", {})
 if now.is_empty() and was.is_empty(): return
 var stood = {}
 for key in now: stood[key] = was.get(key, [sim.turn, sim.players[key[0]].age, 0]).slice(0, 2) + [now[key]]
 for key in was:
  if now.get(key, 0) >= was[key][2]: continue
  # What only changed hands is not a ruin.
  if range(sim.players.size()).any(func(g): return g != key[0] and now.has([g, key[1], key[2]]) and not was.has([g, key[1], key[2]])): continue
  var fate = sim.Doom.ruin(sim, key[1])
  var how = "lost when %s was destroyed" % key[1] if fate else "abandoned to the dark"
  if key[2] in sim.Realms.stands(sim.players[key[0]], key[1]): how = "taken down and built again"
  var great = key[2] in sim.Realms.WONDERS or key[2].begins_with("Colony")
  sky_lay(sim, key[1], layer(sim, key[2], key[0], 3 if great else 1, how, was[key][0], was[key][1], "home" if key[2].begins_with("Colony") else ""))
 sim.options.sky_stood = stood

## Somebody was here before us. A few worlds, stars and galaxies still hold what they left.
const ELDER = ["Buried vault", "Drowned stair", "Hall of doors", "Fallen spire", "Glass road", "Silent engine", "Tomb of a star", "Empty hive"]
static func elder(sim, place):
 if not sim.galaxy.aliens or sim.Realms.home(sim, place) or place in sim.options.get("sky_dug", []): return null
 var h = absi(hash([sim.world.world_seed, place, "elder"]))
 if h % 100 >= 12: return null
 return {"what": ELDER[(h / 100) % ELDER.size()], "trade": "elder", "age": 14, "from": -400, "turn": -200, "who": -9, "how": "left behind", "size": 3, "gov": "", "faith": ""}
static func sky_top(sim, place):
 var list = sky(sim, place)
 for k in range(list.size() - 1, -1, -1): if ripe(sim, list[k]): return list[k]
 return elder(sim, place)

## Places on this map where a people knows of something in the ground.
static func sky_sites(sim, f, scale, near):
 return sim.Armada.places(sim, scale, near).filter(func(k): return known(sim, f, scale, k) and sky_top(sim, k) != null)
static func known(sim, f, scale, place):
 match scale:
  "planetary": return f.space.probed.has(place) or not sim.sky_of(place).own
  "stellar": return f.stars.probed.has(place) or sim.Realms.held(sim, f, place)
 return f.stars.get("charted", {}).has(place)

const Beasts = preload("res://src/aliens.gd").BEASTS
static func sky_check(sim, f, s):
 if s.to: return "Still under way"
 if s.get("spent", -1) == sim.turn: return "Resting until next turn"
 if sim.Realms.home(sim, s.at): return "Land first. The digs of your own world are on its surface"
 if s.unit.kind == "Paleontologist":
  if s.at in sim.options.get("sky_searched", []): return "The rocks here have been searched"
  return "" if living(sim, s) else "Nothing ever lived here"
 if not sky_top(sim, s.at): return "Nothing here is old enough to dig for" if sky(sim, s.at) else "Nobody was ever here"
 for g in f.war: if g < sim.players.size() and sim.Realms.stands(sim.players[g], s.at): return "Not on enemy ground"
 return ""
static func living(sim, s):
 var star = s.at if s.scale == "stellar" else sim.star_of(s.at)
 if s.scale == "galactic": return false
 var i = sim.galaxy.find(star)
 return i >= 0 and sim.galaxy.systems[i].habitable > 0 and sim.Realms.kind(sim, s.scale, s.at) in ["Terrestrial", "Moon", "Star", "Binary"]

static func sky_dig(sim, f, s):
 var why = sky_check(sim, f, s)
 if why: return why
 s.spent = sim.turn
 if s.unit.kind == "Paleontologist":
  sim.options.sky_searched = sim.options.get("sky_searched", []) + [s.at]
  var h = absi(hash([sim.world.world_seed, s.at, "bones"]))
  if h % 100 >= 45: sim.log_event(f.id, "Only old lava and dust on %s   ·   the search goes on" % s.at)
  else:
   var name = "Petrified %s of %s" % [Beasts[h / 100 % Beasts.size()].to_lower(), s.at]
   Treasures.finds[name] = {"from": s.at, "about": "Something lived here under another sun, and lay down in the mud", "date": "%d million years old" % (20 + h / 1000 % 900), "gives": {"sci": 4, "tour": 2}, "model": "find_fossil", "age": 14, "fossil": true}
   Treasures.acquire(sim, f, name, "Fossil found")
 else:
  var l = sky_top(sim, s.at)
  if l.who == -9: sim.options.sky_dug = sim.options.get("sky_dug", []) + [s.at]
  else: sim.options.sky_strata[s.at].erase(l)
  turned_up(sim, f, unearth(sim, l, s.at, s.at), l, -1, s.at)
 s.unit.finds = s.unit.get("finds", 0) + 1
 if s.unit.finds >= Treasures.digs(s.unit.kind):
  sim.Realms.state(f).fleet.erase(s)
  sim.log_event(f.id, "The %s retires with a great name" % s.unit.kind.to_lower())
 return ""

## Archeologists of the other peoples go on to the next site as they do on the ground.
static func sky_think(sim, f, s):
 if sky_dig(sim, f, s) == "" or s.to: return
 var goals = sim.Armada.places(sim, s.scale, s.at)
 if s.unit.kind == "Archeologist": goals = sky_sites(sim, f, s.scale, s.at)
 for k in goals: if k != s.at and sky_check(sim, f, {"unit": s.unit, "at": k, "to": "", "scale": s.scale}) == "" and sim.Armada.send(sim, f, s, k) == "": return
## Whether anything is left for them up there.
static func sky_calls(sim, f): return sim.Projects.spacefaring(f) and not sky_sites(sim, f, "planetary", sim.system.bodies[2].name).is_empty()

# ---- on the map

## The remains that still show above the ground, by model, or "". Only what was more than a field or a hut does.
const LOOKS = ["Remains stones", "Remains columns", "Remains walls", "Remains slabs", "Remains slabs", "Remains ribs"]
static func look(t):
 var list = t.get("strata", [])
 for k in range(list.size() - 1, -1, -1):
  if list[k].size > 1 or list[k].size == 1 and not (list[k].what.ends_with(" camp") or list[k].what == "Battlefield") and not list[k].how.begins_with("built over"): return LOOKS[band(list[k].age)]
 return ""

static func caption(sim, f, id):
 var t = sim.world.tiles[id]
 if t.has("heritage"): return "Preserved: " + t.heritage.what
 var list = t.get("strata", []).filter(func(l): return not l.has("kept"))
 if list.is_empty(): return ""
 if sim.has("Archeology", f): return "Below: %s%s" % [list.back().what, ", %d older" % (list.size() - 1) if list.size() > 1 else ""]
 return "Remains of " + list.back().what if list.back().size > 1 else ""

## Campaigns begun before layers were kept had one.
static func migrate(sim):
 for t in sim.world.tiles:
  if t.has("past") and not t.has("dug"):
   if not t.has("strata"): t.strata = []
   t.strata.push_front({"what": t.past.what, "trade": trade_of(t.past.what), "age": t.past.age, "from": t.past.turn, "turn": t.past.turn, "who": -1, "how": "abandoned", "size": 2 if Treasures.ancient(t.past.what) else 1, "gov": "", "faith": ""})
  for k in ["past", "dug", "ruins"]: t.erase(k)
 bind(sim)
static func bind(sim):
 if not sim.options.has("finds"): sim.options.finds = {}
 Treasures.finds = sim.options.finds
