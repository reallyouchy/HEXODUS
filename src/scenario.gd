extends RefCounted
## Scenarios: a moment of history to begin from. One JSON file holds the map, the date, every people with its cities, armies,
## treaties and grudges, and, for the story, goals and events written as "when, then". docs/SCENARIO-FILE.md lists every field.
## The built-in ones lie in res://scenarios. Leaders of one date can share a world: the scenario names it and says only what is
## different. The maker writes the same file, whole, into user://scenarios, and that single file is what players share.
const FORMAT = 1
const Charts = preload("res://src/charts.gd")
const DIR = "res://scenarios/"
const WORLDS = "res://scenarios/worlds/"
const MINE = "user://scenarios/"
const MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
const NEVER = 99999

## Every kind of goal, condition and action: what it is called, and its fields as [name, sort, label]. The maker draws its
## forms from these tables and the reader checks files against them.
const GOALS = {
 "hold": ["Hold cities", [["cities", "cities", "Cities"], ["until", "date", "Hold them until"]]],
 "survive": ["Survive until a date", [["until", "date", "Until"]]],
 "population": ["Reach a population", [["amount", "number", "Residents"]]],
 "towns": ["Hold a number of settlements", [["amount", "number", "Settlements"]]],
 "technology": ["Learn a technology", [["tech", "tech", "Technology"]]],
 "gold": ["Reach a sum of gold", [["amount", "number", "Gold"]]],
 "ally": ["Ally with a people", [["who", "people", "People"]]],
 "peace": ["Make peace with a people", [["who", "people", "People"]]],
 "destroy": ["Destroy a people", [["who", "people", "People"]]],
 "wonder": ["Build a wonder", [["wonder", "wonder", "Wonder"]]]}
const WHEN = {
 "date": ["A date comes", [["date", "date", "Date"]]],
 "city": ["A city falls", [["city", "city", "City"], ["who", "people?", "To"]]],
 "war": ["A war starts", [["who", "people", "Between"], ["with", "people", "And"]]],
 "peace": ["A war ends", [["who", "people", "Between"], ["with", "people", "And"]]],
 "allied": ["Two peoples ally", [["who", "people", "Between"], ["with", "people", "And"]]],
 "destroyed": ["A people is destroyed", [["who", "people", "People"]]],
 "opinion": ["Relations grow warm", [["who", "people", "People"], ["with", "people", "Toward"], ["amount", "number", "At least"]]],
 "loyalty": ["A city grows disloyal", [["city", "city", "City"], ["amount", "number", "Loyalty below"]]],
 "goal": ["A goal is met", [["goal", "goal", "Goal"]]],
 "event": ["Another event has happened", [["event", "event", "Event"], ["turns", "number", "Turns after"]]],
 "treasure": ["A relic or a work is found", [["item", "item", "Which"], ["who", "people?", "By"]]],
 "great": ["A great person joins a people", [["person", "person", "Who"], ["who", "people?", "Joins"]]],
 "chance": ["By chance each turn", [["amount", "number", "Percent"]]]}
const THEN = {
 "message": ["Show a message", [["title", "line", "Title"], ["text", "text", "Words"], ["who", "people?", "From"]]],
 "war": ["Declare war", [["who", "people", "People"], ["with", "people", "On"]]],
 "peace": ["Make peace", [["who", "people", "Between"], ["with", "people", "And"]]],
 "offer": ["Offer you peace", [["who", "people", "From"]]],
 "ally": ["Form an alliance", [["who", "people", "Between"], ["with", "people", "And"]]],
 "opinion": ["Change relations", [["who", "people", "People"], ["with", "people", "Toward"], ["amount", "number", "By"]]],
 "arrive": ["Bring in a people", [["who", "people", "People"]]],
 "army": ["Bring in an army", [["who", "people", "For"], ["unit", "unit", "Troops"], ["count", "number", "How many"], ["at", "place", "Where"]]],
 "revolt": ["Make a city revolt", [["city", "city", "City"], ["who", "people?", "And join"]]],
 "loyalty": ["Change a city's loyalty", [["city", "city", "City"], ["amount", "number", "By"]]],
 "gold": ["Give gold", [["who", "people", "To"], ["amount", "number", "Gold"]]],
 "tech": ["Give a technology", [["who", "people", "To"], ["tech", "tech", "Technology"]]],
 "great": ["Bring a great person", [["person", "person", "Who"], ["who", "people", "Joins"]]],
 "treasure": ["Give a relic or a work", [["item", "item", "Which"], ["who", "people", "To"]]],
 "disaster": ["Start a disaster", [["disaster", "disaster", "Kind"], ["at", "place", "Where"]]]}

# ---- files
static func read(path):
 if not FileAccess.file_exists(path): return null
 var j = JSON.new()
 if j.parse(FileAccess.get_file_as_string(path)) != OK or not j.data is Dictionary: return null
 return j.data

## Later rows win. Tables merge field by field, a null takes a field away, and lists replace, but events follow one another.
static func lay(under, over):
 var out = under.duplicate(true)
 for k in over:
  if over[k] == null: out.erase(k)
  elif k == "events" and out.get(k) is Array: out[k] = out[k] + over[k].duplicate(true)
  elif over[k] is Dictionary and out.get(k) is Dictionary: out[k] = lay(out[k], over[k])
  else: out[k] = over[k].duplicate(true) if over[k] is Dictionary or over[k] is Array else over[k]
 return out

## A whole scenario, with the world it shares laid under it, or null.
static func open(path):
 var s = read(path)
 if s == null or int(s.get("format", 0)) > FORMAT: return null
 if s.get("world", ""):
  var under = read(WORLDS + str(s.world).get_file() + ".json")
  if under == null: return null
  s = lay(under, s)
  s.erase("world")
 modern(s)
 return s

## Scenarios people made before a unit was renamed or dropped name it still. It comes as what took its place.
static func modern(x):
 if x is Dictionary and x.get("unit") is String: x.unit = preload("res://src/lines.gd").GONE.get(x.unit, x.unit)
 if x is Dictionary or x is Array: for v in (x.values() if x is Dictionary else x): modern(v)

## The list for the menu: [path, name, leader key, year, about], the oldest moment first.
static func shelf(dir):
 var out = []
 var under = {}
 if not DirAccess.dir_exists_absolute(dir): return out
 for f in DirAccess.get_files_at(dir):
  if not f.ends_with(".json"): continue
  var s = read(dir + f)
  if s == null: continue
  if not s.has("start") and s.get("world", ""):
   if not under.has(s.world): under[s.world] = read(WORLDS + str(s.world).get_file() + ".json")
   if under[s.world]: s.start = under[s.world].get("start", {})
  var look = s.get("look", "")
  if not look and s.get("peoples", {}).has(s.get("you", "")): look = s.peoples[s.you].get("look", "")
  out.append({"path": dir + f, "name": str(s.get("name", f)), "look": look, "start": s.get("start", {}), "about": str(s.get("about", "")), "by": str(s.get("by", ""))})
 out.sort_custom(func(a, b): return a.start.get("year", 0) < b.start.get("year", 0) if a.start.get("year", 0) != b.start.get("year", 0) else a.name < b.name)
 return out

static func keep(s, name = ""):
 DirAccess.make_dir_recursive_absolute(MINE)
 var file = (name if name else str(s.get("name", "scenario"))).to_lower().validate_filename().replace(" ", "-").left(60)
 var f = FileAccess.open(MINE + file + ".json", FileAccess.WRITE)
 if f == null: return ""
 f.store_string(JSON.stringify(s, " ", false))
 return MINE + file + ".json"

## What is wrong with a scenario, in words, or [] when it can be played.
static func faults(s, sim):
 var out = []
 if not s is Dictionary: return ["This is not a scenario"]
 var folk = s.get("peoples", {})
 if folk.is_empty(): return ["It has no peoples"]
 if not folk.has(s.get("you", "")): out.append("Nobody is chosen for the player")
 var looks = {}
 var towns = {}
 # There is one of each great person and each great piece.
 var used = {}
 var use = func(where, k, alive):
  if not (sim.PEOPLE.has(k) if alive else sim.Treasures.ITEMS.has(k)): out.append("%s: %s" % [where, ("nobody" if alive else "no great piece") + " is called %s" % k if k else "a great person is not chosen"])
  elif used.has(k): out.append("%s stands in two places" % k)
  used[k] = true
 for q in s.get("hidden", []): use.call("Hidden finds", q.get("name", ""), false)
 for id in folk:
  var f = folk[id]
  if look_of(sim, f) < 0: out.append("%s needs a ruler to look like" % f.get("name", id))
  looks[f.get("look", "")] = f.get("name", id)
  for c in f.get("cities", []):
   if towns.has(c.name): out.append("Two cities are called %s" % c.name)
   towns[c.name] = true
   for b in c.get("built", []): if not sim.BUILD.has(b) and b not in sim.WONDERS: out.append("%s: no building is called %s" % [c.name, b])
  for u in f.get("units", []): if u.get("unit", "") == "Great person": use.call(f.get("name", id), u.get("person", ""), true)
  for c in f.get("cities", []): for k in c.get("treasures", []): use.call(c.name, k, false)
  for k in f.get("treasures", []): use.call(f.get("name", id), k, false)
  for k in f.get("deeds", {}): if not sim.PEOPLE.has(k) and not sim.Treasures.RELICS.has(k): out.append("%s: nobody can earn %s" % [f.get("name", id), k])
  for u in f.get("units", []): if not sim.UNITS.has(u.get("unit", "")): out.append("%s: no troops are called %s" % [f.get("name", id), u.get("unit", "")])
  for k in f.get("tech", []): if not sim.lore.nodes.has(str(k).trim_prefix("-")): out.append("%s: no technology is called %s" % [f.get("name", id), k])
  if f.get("government", "") and not sim.GOVS.has(f.government): out.append("%s: no government is called %s" % [f.get("name", id), f.government])
  for k in f.get("policies", []): if not sim.POLICIES.has(k): out.append("%s: no policy is called %s" % [f.get("name", id), k])
  for k in ["war", "allies"]: for o in f.get(k, []): if not folk.has(o): out.append("%s: %s is not a people here" % [f.get("name", id), o])
 # A city state can be a goal too. Whoever takes it holds a city of that name.
 for q in s.get("states", []): towns[q.get("name", "")] = true
 var ids = {"goal": s.get("goals", []).map(func(g): return g.get("id", "")), "event": s.get("events", []).map(func(e): return e.get("id", ""))}
 var check = func(where, table, row):
  if not table.has(row.get("kind", "")):
   out.append("%s: unknown kind %s" % [where, row.get("kind", "")])
   return
  for part in table[row.kind][1]:
   var v = row.get(part[0])
   if v == null or v is String and v == "":
    if part[1] in ["people", "city", "cities", "tech", "wonder", "goal", "event", "unit", "disaster", "place", "person", "item"] or part[1] == "date" and part[0] != "until" or row.kind == "survive": out.append("%s: %s is not chosen" % [where, part[2].to_lower()])
    continue
   var bad = false
   match part[1]:
    "people", "people?": bad = not folk.has(v)
    "city": bad = not towns.has(v)
    "cities": bad = v.is_empty() or v.any(func(k): return not towns.has(k))
    "tech": bad = not sim.lore.nodes.has(v)
    "wonder": bad = v not in sim.WONDERS
    "person": bad = not sim.PEOPLE.has(v)
    "item": bad = not sim.Treasures.ITEMS.has(v)
    "unit": bad = not sim.UNITS.has(v)
    "goal", "event": bad = v not in ids[part[1]]
    "disaster": bad = not sim.hazards.GRADES.has(v)
   if bad: out.append("%s: there is no %s" % [where, v])
 for g in s.get("goals", []): check.call("Goal", GOALS, g)
 for e in s.get("events", []):
  for row in e.get("when", []): check.call("Event " + e.get("id", ""), WHEN, row)
  for row in e.get("then", []): check.call("Event " + e.get("id", ""), THEN, row)
 return out

# ---- the calendar
static func on(sim): return sim.options.get("scenario") is Dictionary and not sim.options.scenario.is_empty()
static func story(sim): return on(sim) and sim.options.scenario.get("mode", "") == "story"
static func months(d): return int(d.get("year", 0)) * 12 + int(d.get("month", 1)) - 1
static func step(s): return maxi(1, int(s.get("step", 1)))
## The turn on which a date comes. A date can also be given as a turn.
static func turn_of(s, d):
 if d == null: return NEVER
 if not d is Dictionary: return int(d)
 if flows(s): return maxi(1, ceili(s.flow.turn + part(d.year) - part(s.flow.year)))
 return maxi(1, ceili(float(months(d) - months(s.get("start", {}))) / step(s)) + 1)
static func date_at(s, turn):
 if flows(s): return {"year": year_at(part(s.flow.year) + turn - s.flow.turn), "month": 1}
 var m = months(s.get("start", {})) + (turn - 1) * step(s)
 var y = floori(m / 12.0)
 return {"year": y, "month": m - y * 12 + 1}
## A sandbox keeps the calendar of an ordinary game from its first day on, so that whoever comes later in history does come.
static func flows(s): return s.has("flow") and not s.has("pace")
const SPAN = 480.0  # the turns of an ordinary game
static func part(y):
 var cal = load("res://src/simulation.gd").CALENDAR
 for k in range(1, cal.size()): if y <= cal[k][1] or k == cal.size() - 1: return SPAN * lerpf(cal[k - 1][0], cal[k][0], float(y - cal[k - 1][1]) / (cal[k][1] - cal[k - 1][1]))
static func year_at(at):
 var cal = load("res://src/simulation.gd").CALENDAR
 for k in range(1, cal.size()): if at / SPAN <= cal[k][0] or k == cal.size() - 1: return roundi(lerpf(cal[k - 1][1], cal[k][1], (at / SPAN - cal[k - 1][0]) / (cal[k][0] - cal[k - 1][0])))
static func say(s, d):
 if not d is Dictionary: d = date_at(s, int(d))
 var y = int(d.get("year", 0))
 var words = "%d BCE" % -y if y < 0 else ("%d CE" % maxi(1, y) if y < 1000 else str(y))
 return words if step(s) >= 12 or flows(s) else "%s %s" % [MONTHS[clampi(int(d.get("month", 1)) - 1, 0, 11)], words]

## For the first turns of a scenario the peoples start no wars but those of the story, so that history gets under way.
static func calm(sim): return on(sim) and sim.turn <= int(sim.options.scenario.get("calm", 24))

# ---- setting out
static func look_of(sim, f):
 for i in sim.RULERS.size(): if sim.RULERS[i][6] == f.get("look", ""): return i
 return -1
## The seat in sim.CIVS of every people: {id: index}. A look that serves several peoples is lent again behind the table of rules.gd.
static func masks(sim, s):
 var out = {}
 var used = {}
 var spare = sim.RULERS.size()
 for id in seats(s):
  var k = maxi(0, look_of(sim, s.peoples[id]))
  if used.has(k):
   out[id] = spare
   spare += 1
  else: out[id] = k
  used[k] = true
 return out
## The ids of the peoples in the order of their seats. The player sits first.
static func seats(s):
 var ids = s.peoples.keys()
 ids.erase(s.you)
 return [s.you] + ids

## The names a scenario gives its peoples and their rulers, worn over the table in rules.gd.
static func rename(sim):
 sim.CIVS = sim.RULERS
 sim.faces = {}
 sim.lent = []
 if not on(sim): return
 sim.CIVS = sim.RULERS.duplicate(true)
 var s = sim.options.scenario
 var worn = masks(sim, s)
 for id in worn:
  var f = s.peoples[id]
  var k = worn[id]
  if k >= sim.RULERS.size():
   # A lent look has the face of its own ruler, or of the one it names, in every picture and theme.
   var from = maxi(0, look_of(sim, f))
   sim.lent.append(from)
   sim.CIVS.append(sim.RULERS[from].duplicate(true))
   if f.get("face", ""): sim.CIVS[k][6] = f.face
  var row = sim.CIVS[k]
  if f.get("face", "") and k < sim.RULERS.size(): sim.faces[row[6]] = f.face
  row[0] = f.get("name", row[0])
  row[1] = f.get("ruler", row[1])
  row[2] = f.get("capital", f.cities[0].name if f.get("cities", []) else row[2])
  if f.get("color", ""): row[7] = f.color

# ---- a sandbox may be led by anyone: those on the map at its date, and those whose time comes later
## The year every ruler steps into history, which is the year of their own story.
const HOUR = {"Gilgamesh": -2700, "Sargon": -2334, "Hammurabi": -1764, "Ramses": -1274, "David": -1005, "Dido": -814, "Ashurbanipal": -652, "Nebuchadnezzar": -605, "Cyrus": -550, "Tomyris": -530, "Darius": -522, "Leonidas": -480, "Pericles": -431, "Alexander": -334, "Ashoka": -265, "QinShiHuang": -230, "Julius": -58, "Cleopatra": -48, "Augustus": -31, "Amanirenas": -27, "Boudicca": 60, "Ezana": 330,
"Samudragupta": 350, "Attila": 447, "Justinian": 533, "Pakal": 615, "WuZetian": 690, "Charlemagne": 772, "Harun": 786, "Kupe": 950, "Otto": 951, "Rajaraja": 994, "Stephen": 997, "Cnut": 1015, "Harald": 1066, "Conqueror": 1066, "Jayavarman": 1181, "Saladin": 1187, "Tamar": 1194, "Genghis": 1206, "Ram": 1279, "Mansa": 1324, "Casimir": 1333, "Gajah": 1334, "Timur": 1381, "Sejong": 1419, "Pachacuti": 1438,
"Hiawatha": 1450, "JohnII": 1481, "Isabella": 1482, "Askia": 1493, "Moctezuma": 1519, "Suleyman": 1526, "Akbar": 1556, "Nobunaga": 1560, "William": 1572, "Mansur": 1578, "Elizabeth": 1585, "Nzinga": 1626, "Gustavus": 1630, "MariaTheresa": 1740, "Frederick": 1756, "Catherine": 1768, "Washington": 1775, "Kamehameha": 1790, "Napoleon": 1805, "Bolivar": 1813, "Shaka": 1816, "Lincoln": 1861, "PedroII": 1864, "Quanah": 1874}
## The age a year belongs to, as the files count them: whoever lives in it knows everything of the ages before.
static func age_of(year): return [-3300, -1200, 500, 1000, 1300, 1600, 1800].filter(func(y): return year >= y).size() + 3

## Names under which the people of a ruler went before that ruler's day. Only a people of one's own is ever taken over.
const KIN = {"Amanirenas": ["Kerma"], "Ashurbanipal": ["Assur"], "Ashoka": ["Magadha"], "Casimir": ["Polans"], "Catherine": ["Muscovy", "Moscow", "Vladimir-Suzdal", "Kievan Rus", "Rus"], "Cleopatra": ["Old Kingdom Egypt", "Ptolemaic Egypt"], "Ramses": ["Old Kingdom Egypt"], "Cnut": ["Danes"], "Conqueror": ["Normandy"], "Cyrus": ["Persians"], "Darius": ["Persians"], "Frederick": ["Brandenburg"], "Gustavus": ["Svear"],
"Harald": ["Norway"], "Isabella": ["Leon and Castile", "Castile and Aragon"], "Justinian": ["Eastern Rome"], "Lincoln": ["Virginia", "Thirteen Colonies", "United Colonies"], "Washington": ["Thirteen Colonies", "Virginia"], "Mansur": ["Marinids", "Almohads"], "Moctezuma": ["Mexica"], "Nobunaga": ["Yamato", "Wa"], "Sejong": ["Goryeo", "Silla"], "Stephen": ["Magyars"], "Tomyris": ["Massagetae"], "William": ["Burgundian Netherlands"],
"Bolivar": ["New Granada"], "Askia": ["Gao"], "Kupe": ["Maori"]}
## Those still to come, the nearest first: [{key, year, host}]. The host is the people on the map that such a ruler will
## lead, or "" for one that has a free place of its own to go to. Whoever has neither is not in this world.
static func coming(sim, s):
 var now = int(s.get("start", {}).get("year", 0))
 var out = []
 var towns = []
 for id in s.peoples:
  for c in s.peoples[id].get("cities", []): if c.at is Array: towns.append(c.at)
  if s.peoples[id].has("at"): towns.append(s.peoples[id].at)
 for q in s.get("states", []): towns.append(q.at if q.get("at") is Array else sim.Planet.Earth.STATE_HOMES.get(q.get("look", q.get("name", "")), [90, 0]))
 for k in HOUR:
  if HOUR[k] <= now: continue
  var row = sim.RULERS.filter(func(r): return r[6] == k)[0]
  var homes = [sim.HOMELANDS[sim.RULERS.find(row)]] + sim.Planet.Earth.SECOND.get(k, [])
  # Whoever leads a people already is not still to come.
  if s.peoples.values().any(func(f): return f.get("face", "") == k and f.get("name", "") == row[0] or f.get("ruler", "") == row[1]): continue
  var host = ""
  for id in s.peoples:
   var f = s.peoples[id]
   if f.get("arrives") != null and not (f.arrives is Dictionary and f.has("at") and f.arrives.year <= HOUR[k]): continue
   # A look can be lent to a people of quite another country, so the land has to be right as well.
   if not (f.get("cities", []).map(func(c): return c.at) + ([f.at] if f.has("at") else [])).any(func(at): return at is Array and homes.any(func(h): return degrees(h, at) < 4.5)): continue
   if f.get("name", row[0]) == row[0] or f.name in KIN.get(k, []): host = id
  if host == "" and not homes.any(func(h): return towns.all(func(t): return degrees(h, t) > 2.9)): continue
  out.append({"key": k, "year": HOUR[k], "host": host})
 out.sort_custom(func(a, b): return a.year < b.year)
 return out

static func degrees(a, b):
 var at = func(h): return Vector3(cos(deg_to_rad(h[0])) * sin(deg_to_rad(h[1])), sin(deg_to_rad(h[0])), cos(deg_to_rad(h[0])) * cos(deg_to_rad(h[1])))
 return rad_to_deg(at.call(a).angle_to(at.call(b)))

## Turns a sandbox over to whoever was picked: the id of a people on its map, or "later:" and the key of a ruler to come.
const WAIT = 60       # the most turns a player looks on before their own ruler's hour
const LATER = 12      # how many rulers may at least still enter on their own
const FULL = 80       # peoples in one world, those to come included
const FREE = 70       # city states in one world, those to come included
const FAR = 2.9       # degrees between the seats of two peoples or city states
## Everyone history brings after the first day, where the map still has room for them: scenarios/worlds/later.json. They wait
## in the lists of the scenario and enter in their own year. `keep` is a place that stays free. A story takes those of its own time.
static func enlist(sim, s, last, keep = null):
 if not s.get("later", false): return
 s.erase("later")
 var now = int(s.start.year)
 var all = JSON.parse_string(FileAccess.get_file_as_string(WORLDS + "later.json"))
 var held = []
 for id in s.peoples: for c in s.peoples[id].get("cities", []): if c.at is Array: held.append(c.at)
 for q in s.get("states", []): if q.get("at") is Array: held.append(q.at)
 var names = s.peoples.values().map(func(f): return f.get("name", "")) + s.get("states", []).map(func(q): return q.name)
 var own = {}   # the peoples of the game itself, under the names they went by, and their places
 var homes = []
 for k in sim.RULERS.size():
  var row = sim.RULERS[k]
  for n in [row[0]] + KIN.get(row[6], []): own.get_or_add(n, []).append([row[0], HOUR.get(row[6], now)])
  if HOUR.get(row[6], now) > now: homes.append([sim.HOMELANDS[k], [row[0]] + KIN.get(row[6], [])])
 var done = {}  # the nations that somebody here stands for
 for n in names: for o in own.get(n, []): done[o[0]] = true
 var free = func(at): return held.all(func(h): return degrees(h, at) > FAR)
 for first in [true, false]:
  # Seats are kept for the rulers of the game who bring a people of their own.
  var full = FULL - (0 if first else homes.filter(func(h): return not h[1].any(func(n): return n in names)).size())
  for q in all.peoples:
   if s.peoples.size() >= full or q.year <= now or q.year > last or own.has(q.name) != first or q.name in names or not free.call(q.at): continue
   if not first and homes.any(func(h): return degrees(h[0], q.at) <= FAR): continue
   # One people stands for each nation, and it is there by the hour of its ruler.
   if first and own[q.name].all(func(o): return o[1] < q.year or done.has(o[0])): continue
   if keep and q.name not in keep[1] and degrees(keep[0], q.at) <= FAR: continue
   held.append(q.at)
   names.append(q.name)
   if first: for o in own[q.name]: done[o[0]] = true
   var f = q.duplicate(true)
   f.merge({"arrives": {"year": int(q.year)}, "late": true, "cities": [], "gold": 40 * int(q.age), "units": guard(sim, look_of(sim, q))})
   s.peoples["to_" + q.name.to_snake_case()] = f
 for first in [true, false]:
  for q in all.states:
   if s.get("states", []).size() >= FREE or q.year <= now or q.year > last or sim.Clans.FOUNDED.has(q.name) != first or q.name in names or not free.call(q.at) or homes.any(func(h): return degrees(h[0], q.at) <= FAR): continue
   held.append(q.at)
   names.append(q.name)
   var f = q.duplicate(true)
   f.arrives = {"year": int(q.year)}
   s.get_or_add("states", []).append(f)
static func guard(sim, k): return [{"unit": sim.RULERS[k][4] if sim.UNITS.has(sim.RULERS[k][4]) else "Spearmen", "count": 3}, {"unit": "Settler", "count": 2}, {"unit": "Merchant"}]
static func cast(sim, s, who):
 var pick = who.trim_prefix("later:") if who.begins_with("later:") else ""
 s.flow = {"year": int(s.start.year), "turn": 1}
 for k in sim.RULERS.size(): if sim.RULERS[k][6] == pick: enlist(sim, s, 9999, [sim.HOMELANDS[k], [sim.RULERS[k][0]] + KIN.get(pick, [])])
 enlist(sim, s, 9999)
 var later = coming(sim, s)
 var mine = null
 s.heirs = []
 if s.peoples.has(who): s.you = who
 for r in later: if "later:" + r.key == who: mine = r
 if pick and mine == null:
  # The ruler comes with the people that history brings, or finds a place of their own.
  mine = {"key": pick, "year": HOUR[pick], "host": ""}
  for id in s.peoples: if s.peoples[id].has("arrives") and s.peoples[id].get("ruler", "") == sim.RULERS.filter(func(x): return x[6] == pick)[0][1]: mine.merge({"id": id, "year": int(s.peoples[id].arrives.year)}, true)
  if not mine.has("id"): later.append(mine)
 if mine:
  # Whoever waits for centuries sees them pass in long strides, and gets the calendar of the scenario back on arrival.
  s.pace = step(s)
  s.step = maxi(step(s), ceili((mine.year * 12 - months(s.start)) / float(WAIT)))
 var n = 0
 for r in later:
  # Of two rulers of one people, the later follows the earlier.
  if r.host == "":
   for q in later:
    if q == r: break
    if q.get("stands", false) and nation(sim, q.key) == nation(sim, r.key): r.host = "late_" + q.key
  if r.host:
   if r != mine: s.heirs.append({"key": r.key, "year": r.year, "id": r.host})
   continue
  if r != mine and s.peoples.size() >= FULL and n >= LATER: continue
  n += 1
  r.stands = true
  var k = 0
  for j in sim.RULERS.size(): if sim.RULERS[j][6] == r.key: k = j
  var age = age_of(r.year)
  s.peoples["late_" + r.key] = {"look": r.key, "name": sim.RULERS[k][0], "ruler": sim.RULERS[k][1], "capital": sim.RULERS[k][2], "arrives": {"year": r.year}, "late": true, "at": sim.HOMELANDS[k], "cities": [], "age": age, "gold": 40 * age, "units": guard(sim, k)}
 if mine == null: return
 s.heirs = s.heirs.filter(func(h): return h.year != mine.year or h.key != mine.key)
 if mine.has("id"): s.you = mine.id
 elif mine.host:
  s.you = mine.host
  s.await = {"key": mine.key, "turn": turn_of(s, {"year": mine.year})}
 else: s.you = "late_" + mine.key

static func nation(sim, key): return sim.RULERS.filter(func(r): return r[6] == key)[0][0]

## A ruler takes over the people that history gave them.
static func succeed(sim, id, key):
 var row = sim.RULERS.filter(func(r): return r[6] == key)[0]
 var f = sim.options.scenario.peoples[id]
 var was = sim.CIVS[sim.players[sim.options.scenario.ids[id]].civ][1]
 f.ruler = row[1]
 f.face = key
 var before = f.get("name", row[0])
 f.name = row[0]
 rename(sim)
 if was != row[1]: for o in sim.players: if not o.has("dormant"): sim.log_event(o.id, "%s now leads %s" % [row[1], row[0] if before == row[0] else "%s, which was %s" % [row[0], before]])

## A later people starts on its right spot or another it truly held. The player's own finds the nearest open country when
## all of them are taken; any other then never comes.
static func berth(sim, f, row):
 var k = sim.root(f.civ)
 # Many a people wears the look of another: only the ruler's own nation has more places to go to than its own seat.
 var others = [sim.HOMELANDS[k]] + sim.Planet.Earth.SECOND.get(sim.RULERS[k][6], []) if row.name in [sim.RULERS[k][0]] + KIN.get(sim.RULERS[k][6], []) else []
 for h in [row.at] + others:
  var i = ground(sim, h, f.id, 1, APART)
  if i >= 0: return i
 if f.id >= maxi(1, sim.humans): return -1
 for reach in [6, 14, 40]:
  var low = INF
  var best = -1
  for i in sim.world.rings(spot(sim, row.at), reach):
   var t = sim.world.tiles[i]
   if t.water or t.owner >= 0 or sim.world.waterway(i) or sim.world.hallowed(i) or t.kind in ["Mountains", "Volcano"] or t.bio in ["Ice", "Sea ice"] or sim.crowded(i): continue
   var d = sim.world.near(i, spot(sim, row.at))
   if d < low:
    low = d
    best = i
  if best >= 0: return best
 return -1

## The world keeps learning while a player looks on, so that nobody arrives among peoples who stood still for centuries.
static func keep_up(sim):
 var s = sim.options.scenario
 var due = age_of(date_at(s, sim.turn).year)
 for f in sim.players:
  if f.has("dormant") or not sim.towns(f.id): continue
  if not f.has("lag"): f.lag = maxi(0, age_of(int(s.start.year)) - f.age)
  var n = 0
  for k in sim.lore.order:
   if n >= 4: break
   if k in f.tech or k in f.get("lacks", []) or sim.lore.nodes[k].age >= due - f.lag or not sim.lore.nodes[k].needs.all(func(x): return x in f.tech): continue
   f.tech.append(k)
   n += 1
  f.age = maxi(f.age, mini(due - f.lag, sim.lore.age_of(sim, f)))

## After every round of a sandbox: heirs come to their thrones, and the player's own hour strikes.
static func hours(sim):
 var s = sim.options.scenario
 for h in s.get("heirs", []).duplicate():
  if sim.turn < turn_of(s, {"year": h.year}): continue
  s.heirs.erase(h)
  # A people led by a player keeps its ruler for as long as it lives.
  if s.ids[h.id] < sim.humans: continue
  if sim.towns(s.ids[h.id]): succeed(sim, h.id, h.key)
 if s.has("pace"): keep_up(sim)
 if s.has("await") and sim.turn >= s.await.turn:
  succeed(sim, s.you, s.await.key)
  s.erase("await")
  sim.options.observe = false
  sim.humans = 1
  take_up(sim)
 elif s.has("pace") and not s.has("await") and not sim.players[0].has("dormant"): take_up(sim)

## The calendar goes back to its own stride, from the day the player takes over.
static func take_up(sim):
 var s = sim.options.scenario
 var today = months(date_at(s, sim.turn))
 s.step = s.pace
 s.erase("pace")
 s.flow = {"year": floori(today / 12.0), "turn": sim.turn}
 for id in s.ids:
  var f = sim.players[s.ids[id]]
  if f.has("dormant") and s.peoples[id].get("arrives") != null: f.dormant = turn_of(s, s.peoples[id].arrives)
 for q in sim.posts: if q.has("due") and q.has("comes"): q.due = turn_of(s, q.comes)

## What sim.setup needs to raise the world of a scenario: [seed, first seat, humans, pace, options].
static func terms(s, mode, sim, difficulty = 1, who = ""):
 s = s.duplicate(true)
 if mode == "sandbox": cast(sim, s, who)
 else:
  # A story ends some time after its last date. Who comes later than that is not waited for.
  var by = s.get("goals", []).map(func(g): return int(g.by.year) if g.get("by") is Dictionary else int(s.start.year)) + [int(s.start.year)]
  enlist(sim, s, maxi(by.max() + 20, date_at(s, 150).year))
 s.mode = mode
 s.met = {}
 s.done = {}
 s.mail = []
 var map = s.get("map", {}).duplicate(true)
 var ids = seats(s)
 var hue = {}
 var worn = masks(sim, s)
 for id in ids: if s.peoples[id].get("color", ""): hue[worn[id]] = [s.peoples[id].color, sim.Heraldry.SECOND[worn[id] % sim.Heraldry.SECOND.size()]]
 if map.has("paint"):
  # A drawn map brings its own size.
  map.merge(sim.Planet.Paint.settings(map.paint), true)
 elif not map.has("type"): map.type = "terra"
 if ids.all(func(id): return s.peoples[id].get("cities", []).all(func(c): return c.at is Array)):
  map.tsl = true
  map.homes = ids.map(func(id): return seat_place(s.peoples[id]))
  # The ground under every city is kept clear of the ranges.
  map.sites = []
  for id in ids:
   for c in s.peoples[id].get("cities", []): if c.at is Array: map.sites.append(c.at)
   if s.peoples[id].get("at") is Array: map.sites.append(s.peoples[id].at)
  for q in s.get("states", []): if q.get("at") is Array: map.sites.append(q.at)
 for k in ["freq", "depth", "seed"]: if map.has(k): map[k] = int(map[k])
 if not map.has("freq") and not map.has("depth"): map.depth = 5
 # A drawn map holds its own natural wonders.
 if not map.has("paint"): map.wonders = range(sim.Planet.NATURALS.size()).filter(func(k): return not map.get("omit", []).any(func(o): return int(o) == k)) if map.get("wonders", true) else []
 var over = {"observe": s.has("await"), "scenario": s, "civs": ids.map(func(id): return worn[id]), "characters": ids.map(func(id): return s.peoples[id].get("character", "Historic")), "hues": hue, "difficulty": difficulty, "map": map, "minors": 0, "turn_limit": int(s.get("limit", 0)), "years": 480, "disasters": int(s.get("disasters", 1)), "aliens": true, "true_time": false, "corsairs": 1}
 if mode == "story": over.victories = []
 return [int(map.get("seed", 1775)), over.civs[0], 1, 1, over]
static func seat_place(f):
 for c in f.get("cities", []): if c.get("name", "") == f.get("capital", "") and c.at is Array: return c.at
 if f.get("cities", []) and f.cities[0].at is Array: return f.cities[0].at
 return f.get("at", [0, 0]) if f.get("at", [0, 0]) is Array else [0, 0]

static func spot(sim, at): return clampi(int(at), 0, sim.world.tiles.size() - 1) if not at is Array else sim.world.nearest(sim.world.from_latlon(float(at[0]), float(at[1])))
const APART = 3   # tiles between the towns of two peoples, as for any new settlement
const BESIDE = 2  # tiles between two towns of one people
## Dry, open ground for a town as near to its true place as can be, on the same shore and the same land. It keeps clear of
## the land of others: `who` is the people or city state that will live there. -1 when nothing lies within `reach` tiles.
static func ground(sim, at, who = -1, reach = 4, apart = APART):
 var w = sim.world
 var here = spot(sim, at)
 var port = w.waterway(here) or w.tiles[here].adj.any(func(j): return w.tiles[j].water)
 var aim = w.from_latlon(float(at[0]), float(at[1])) if at is Array else w.tiles[here].p
 var home = here
 if w.tiles[here].water:
  for i in w.rings(here, 3): if w.tiles[home].water and not w.tiles[i].water: home = i
 # Land that can be walked to from there. An island is no place for a town of the mainland.
 var walk = {home: true}
 var edge = [home]
 for r in reach + 2:
  var next = []
  for i in edge: for j in w.tiles[i].adj: if not walk.has(j) and not w.tiles[j].water:
   walk[j] = true
   next.append(j)
  edge = next
 var best = -1
 var low = INF
 for i in w.rings(here, reach):
  var t = w.tiles[i]
  if w.waterway(i) or w.hallowed(i) or t.kind in ["Mountains", "Volcano"] or t.bio in ["Ice", "Sea ice"]: continue
  var near = INF
  for c in sim.cities: near = minf(near, w.near(i, c.at) - (BESIDE if c.owner == who else apart))
  for q in sim.posts: near = minf(near, w.near(i, q.at) - apart)
  if near < -0.45: continue
  var d = t.p.angle_to(aim) / w.spacing + (0.0 if not port or t.adj.any(func(j): return w.waterway(j)) else 0.7) + (0.0 if walk.has(i) else 2.5)
  if d < low:
   low = d
   best = i
 return best

## Every town of the file on its ground. The seat of the player and the capitals take theirs first, then the larger before
## the smaller, so where history is too crowded for the map it is the lesser town that moves aside, or stays out.
static func found(sim, s, ids):
 var list = []
 var asked = {}
 for g in s.get("goals", []): for k in g.get("cities", []): asked[k] = true
 for e in s.get("events", []): for part in ["when", "then"]: for r in e.get(part, []): if r.has("city"): asked[r.city] = true
 for f in sim.players:
  if f.has("dormant"): continue
  var row = s.peoples[ids[f.id]]
  for c in row.get("cities", []):
   var seat = c.get("name", "") == row.get("capital", row.cities[0].get("name", ""))
   list.append([float(c.get("pop", 3)) + 40.0 * int(seat) + 1000.0 * int(seat and f.id == 0) + 30.0 * int(asked.has(c.get("name", ""))), f, c, seat or asked.has(c.get("name", ""))])
 for q in s.get("states", []): list.append([float(q.get("pop", 5)), null, q, false])
 list.sort_custom(func(a, b): return a[0] > b[0])
 s.moved = {}
 for r in list:
  var at = r[2].get("at", null)
  if r[1] == null and at == null: at = sim.Planet.Earth.STATE_HOMES.get(r[2].get("look", r[2].get("name", "")))
  if at == null: continue
  var who = r[1].id if r[1] else -2
  # A town put on its tile by hand stays there.
  var i = spot(sim, at) if r[2].get("fixed", false) else -1
  if i >= 0 and (sim.world.waterway(i) or sim.world.hallowed(i) or sim.world.tiles[i].kind in ["Mountains", "Volcano"] or sim.city_at(i) or sim.post_at(i)): i = -1
  if i < 0:
   # Three tiles apart is the rule. Two will do where the next free ground lies much farther from its true place.
   i = ground(sim, at, who)
   var near = ground(sim, at, who, 4, 2)
   var off = func(j): return 99.0 if j < 0 else sim.world.tiles[j].p.angle_to(sim.world.tiles[spot(sim, at)].p) / sim.world.spacing
   if near >= 0 and off.call(near) + (0.8 if r[3] else 1.4) < off.call(i): i = near
  if i < 0 and r[3]: i = ground(sim, at, who, 5, 2)
  if i < 0 and r[3]: i = ground(sim, at, who, 9, 2)
  s.moved[r[2].get("name", "")] = -1.0 if i < 0 else snappedf(sim.world.tiles[i].p.angle_to(sim.world.from_latlon(at[0], at[1])) / sim.world.spacing, 0.1) if at is Array else 0.0
  if i < 0: continue
  if r[1]: city(sim, r[1], r[2], i)
  else: state(sim, r[2], i)

## The land of every town, grown outward from all of them at once, a ring at a time. Each tile goes to the town that gets
## there first, which is the nearest, and only from a tile that town already holds, so no land lies apart from its town.
static func parcel(sim, s, ids):
 var w = sim.world
 var seats_ = []
 var held = {}
 for c in sim.cities:
  var row = s.peoples[ids[c.owner]]
  var wide = 0
  for r in row.get("cities", []): if r.name == c.name: wide = int(r.get("land", row.get("land", 0)))
  seats_.append([c, c.owner, wide if wide else (1 if c.pop < 4 else (2 if c.pop < 9 else 3))])
 for q in sim.posts:
  var c = sim.Clans.seat(sim, q)
  if c: seats_.append([c, q.id, clampi(int(q.get("land", 1)), 1, 4)])
 for r in seats_:
  r[0].land = [r[0].at]
  held[r[0].at] = true
 for ring in range(1, 6):
  for r in seats_:
   if ring > r[2]: continue
   for i in r[0].land.duplicate():
    for j in w.tiles[i].adj:
     if held.has(j) or w.near(r[0].at, j) > ring + 0.45 or w.tiles[j].water and w.near(r[0].at, j) > 1.6: continue
     held[j] = true
     r[0].land.append(j)
 # Claims reach farther, along ground that touches what a town already has.
 for f in sim.players:
  var mine = sim.cities.filter(func(c): return c.owner == f.id)
  if mine.is_empty(): continue
  for q in s.peoples[ids[f.id]].get("claims", []):
   var want = {}
   for i in w.patch(spot(sim, [q[0], q[1]]), int(q[2]) if q.size() > 2 else 1): if not held.has(i) and not w.tiles[i].water: want[i] = true
   var more = true
   while more:
    more = false
    for i in want.keys():
     var by = null
     for c in mine: if w.tiles[i].adj.any(func(j): return j in c.land) and (by == null or w.near(c.at, i) < w.near(by.at, i)): by = c
     if by == null: continue
     by.land.append(i)
     held[i] = true
     want.erase(i)
     more = true

static func begin(sim):
 if not on(sim): return
 var s = sim.options.scenario
 var ids = seats(s)
 sim.turn = 1
 sim.units.clear()
 sim.cities.clear()
 var camps = sim.posts.filter(func(q): return q.type == "Warden") if s.get("clans", true) else []
 sim.posts.clear()
 s.ids = {}
 for i in ids.size(): s.ids[ids[i]] = i
 reserve(sim, s)
 for f in sim.players: people(sim, f, s.peoples[ids[f.id]])
 found(sim, s, ids)
 # Camps placed by hand stand where they were put. Otherwise the clans that history forgot keep to land nobody holds.
 if s.has("camps"):
  camps = []
  for q in s.camps: camp(sim, q)
 for q in camps:
  if sim.cities.any(func(c): return sim.world.near(c.at, q.at) < 4.5) or sim.posts.any(func(o): return sim.world.near(o.at, q.at) < 4.5): continue
  q.id = sim.players.size() + sim.posts.size()
  sim.posts.append(q)
  for f in sim.players: while f.opinion.size() <= q.id: f.opinion.append(0)
 parcel(sim, s, ids)
 sim.claim_land()
 for f in sim.players: if not f.has("dormant"): grounds(sim, sim.towns(f.id), f.id, s.peoples[ids[f.id]])
 for q in sim.posts: if q.has("drawn"):
  grounds(sim, [q.city], q.id, {"ground": q.drawn})
  q.erase("drawn")
 for f in sim.players: if not f.has("dormant"): settle(sim, f, s.peoples[ids[f.id]])
 works(sim, s)
 bonds(sim, s)
 for f in sim.players: if not f.has("dormant"): followers(sim, f, s.peoples[ids[f.id]])
 sim.seat()
 for f in sim.players: if not f.has("dormant"): treasures(sim, f, s.peoples[ids[f.id]])
 for q in s.get("hidden", []): hide(sim, q)
 finish(sim)
 for f in sim.players:
  if f.has("dormant"): continue
  see(sim, f, s.peoples[ids[f.id]])
  sim.refresh_vision(f)
  f.hailed = range(sim.players.size()).filter(func(i): return i != f.id)

## What a people knows and owns before its cities are set down.
static func people(sim, f, row):
 var age = clampi(int(row.get("age", 5)), 0, sim.AGES.size() - 1)
 f.tech = sim.lore.order.filter(func(k): return sim.lore.nodes[k].age < age)
 for k in row.get("tech", []):
  if str(k).begins_with("-"): f.tech.erase(str(k).trim_prefix("-"))
  elif k not in f.tech: f.tech.append(k)
 if f.tech.is_empty(): f.tech = ["Hunting & Gathering"]
 f.age = age
 # What its neighbours never brought it does not come by itself either: it has to be learned.
 f.lacks = row.get("tech", []).filter(func(k): return str(k).begins_with("-")).map(func(k): return str(k).trim_prefix("-"))
 f.target = ""
 f.stock.Gold = int(row.get("gold", 20 + 25 * age))
 var gov = row.get("government", "")
 if not gov: gov = ["", "", "Council of elders", "Autocracy", "Autocracy", "Autocracy", "Monarchy", "Monarchy", "Monarchy", "Monarchy", "Republic"][mini(age, 10)]
 f.gov = gov if sim.GOVS.has(gov) else ""
 f.gov_offer = []
 f.lock = sim.turn + sim.TENURE if f.gov else 0
 f.policies = row.get("policies", []).duplicate()
 if row.get("policies", []).is_empty(): f.policies = sim.POLICIES.keys().filter(func(k): return sim.POLICIES[k][0] in f.tech and not sim.policy_past(k, f) and k in ["Tithes", "Standing army", "Code of law", "Patronage", "Granaries", "Conscription", "Free press", "Free trade"]).slice(0, sim.policy_slots(f))
 f.wars_done = {}
 if row.has("arrives"): f.dormant = turn_of(sim.options.scenario, row.arrives)
 if row.get("faith", {}) is Dictionary and row.get("faith", {}): f.creed = row.faith

static func city(sim, f, row, at = -1):
 if at < 0: at = ground(sim, row.at, f.id, 6, 2)
 if at < 0: return null
 var pop = maxi(1, int(row.get("pop", 3)))
 var c = {"at": at, "owner": f.id, "name": row.name, "pop": pop, "people": float(pop), "census": pop, "food": 0, "desks": {}, "prod": 0, "job": "", "built": [], "culture": {f.id: pop}, "faith": {}, "works": [], "focus": "Balanced", "hp": 100, "locked": [], "born": sim.turn - 40, "first_age": maxi(0, f.age - 2), "roving": false, "loyalty": float(row.get("loyalty", 80))}
 if row.get("anger", 0): c.anger = [f.id, float(row.anger), str(row.get("grievance", "Anger at %s" % sim.CIVS[f.civ][1]))]
 if row.get("colony", false): c.overseas = f.id
 else: c.bound = f.id
 # Those who feel for another people: {people: how many in a hundred}
 for id in row.get("hearts", {}):
  if not sim.options.scenario.ids.has(id): continue
  var n = roundi(pop * float(row.hearts[id]) / 100.0)
  c.culture[int(sim.options.scenario.ids[id])] = n
  c.culture[f.id] = maxi(0, c.culture[f.id] - n)
 c.land = sim.share_land(at, f.id)
 sim.cities.append(c)
 sim.world.tiles[at].improvement = ""
 for j in sim.world.tiles[at].adj: if sim.world.tiles[j].owner < 0: sim.world.tiles[j].owner = f.id
 return c

static func state(sim, row, at = -1):
 var j = -1
 for k in sim.Clans.STATES.size(): if sim.Clans.STATES[k][0] == row.get("look", row.get("name", "")): j = k
 if j < 0: return
 if at < 0: at = ground(sim, row.at if row.has("at") else sim.Planet.Earth.STATE_HOMES[sim.Clans.STATES[j][0]], -2)
 if at < 0: return
 sim.posts.append({"at": at, "type": "Envoy", "label": row.get("name", sim.Clans.STATES[j][0]), "id": sim.players.size() + sim.posts.size(), "trait": j, "overlord": -1, "hp": 100, "truce": {}, "hired": -99, "target": -1})
 if row.has("land"): sim.posts.back().land = row.land
 if row.has("archetype"): sim.posts.back().archetype = str(row.archetype)
 var post = sim.posts.back()
 if row.has("age"):
  post.since = sim.Hordes.times(sim)
  post.age = clampi(int(row.age), 0, sim.AGES.size() - 1)
  post.tech = sim.lore.order.filter(func(k): return sim.lore.nodes[k].age < post.age)
  for k in row.get("tech", []):
   if str(k).begins_with("-"): post.tech.erase(str(k).trim_prefix("-"))
   elif k not in post.tech: post.tech.append(k)
  post.lacks = row.get("tech", []).filter(func(k): return str(k).begins_with("-")).map(func(k): return str(k).trim_prefix("-"))
 for f in sim.players: while f.opinion.size() <= post.id: f.opinion.append(0)
 if row.has("arrives"):
  if row.has("pop"): post.weight = clampf(int(row.pop) / (2.0 + 2.0 * sim.Clans.era(sim, post)), 0.2, 1.2)
  post.comes = row.arrives
  sim.Clans.sleep(post, turn_of(sim.options.scenario, row.arrives))
  return
 # It grows to the size its age allows unless the file says otherwise.
 var c = sim.Clans.seat(sim, post)
 if row.has("pop"):
  c.pop = maxi(1, int(row.pop))
  post.weight = clampf(c.pop / (2.0 + 2.0 * sim.Clans.era(sim, post)), 0.2, 1.2)
  if c.pop < 5: c.built = c.built.filter(func(k): return k in ["Granary", "Monument"])
  c.people = float(c.pop)
  c.census = c.pop
 if row.get("bare", false): c.built = []
 for k in row.get("built", []): if k not in c.built and sim.BUILD.has(k): c.built.append(k)
 if "City walls" in c.built: c.wall = sim.era_of(sim.Clans.era(sim, post))
 if row.has("ground"): post.drawn = row.ground
 var ids = sim.options.scenario.ids
 if ids.has(row.get("overlord", "")): post.overlord = ids[row.overlord]
 for id in row.get("opinion", {}): if ids.has(id): sim.players[ids[id]].opinion[post.id] = clampi(int(row.opinion[id]), -100, 100)

static func camp(sim, row):
 var j = sim.Clans.CLANS.map(func(r): return r[0]).find(row.get("clan", ""))
 var at = ground(sim, row.at) if j >= 0 else -1
 if at < 0: return
 sim.posts.append({"at": at, "type": "Warden", "label": row.get("name", row.clan), "id": sim.players.size() + sim.posts.size(), "trait": j, "overlord": -1, "hp": 100, "truce": {}, "hired": -99, "target": -1})
 for f in sim.players: while f.opinion.size() <= sim.posts.back().id: f.opinion.append(0)

## Land painted tile by tile: these cities hold exactly it and the ground they stand on, each tile going to the nearest of them.
## No people's own city ever stands on another's land.
static func grounds(sim, mine, who, row):
 if not row.has("ground") or mine.is_empty(): return
 var w = sim.world
 var held = {}
 var towns_ = sim.cities + sim.posts.filter(func(q): return q.has("city")).map(func(q): return q.city)
 for c in towns_: for i in c.get("land", []): held[i] = c
 for c in mine:
  for i in c.land: held.erase(i)
  c.land = [c.at]
  held[c.at] = c
 for i in sim.Planet.Paint.unruns(row.ground, w.tiles.size()):
  if towns_.any(func(c): return c.at == i): continue
  if held.has(i): held[i].land.erase(i)
  var near = mine.reduce(func(a, b): return a if w.near(a.at, i) <= w.near(b.at, i) else b)
  near.land.append(i)
  held[i] = near
 sim.claim_land()

## What was built on the land by hand: fields, mines, forts, roads and lines, as {name: tiles}.
static func works(sim, s):
 var W = sim.Works
 for k in s.get("works", {}):
  if not W.INFRA.has(k): continue
  for i in sim.Planet.Paint.unruns(s.works[k], sim.world.tiles.size()):
   var t = sim.world.tiles[i]
   if t.water != W.INFRA[k].get("water", false) and not t.get("navigable", false) or t.kind in ["Mountains", "Volcano"]: continue
   if sim.Highways.link(k):
    if sim.Highways.slot(k) == "road": t.road = k
    elif k in sim.Highways.Dykes.KINDS: sim.Highways.Dykes.raise(t, k)
    else: t[sim.Highways.slot(k)] = true
    continue
   if sim.city_at(i) or t.has("urban") or t.get("wonder", "") or sim.world.hallowed(i): continue
   if k in ["Farm", "Pasture", "Plantation", "Solar farm", "Coal plant", "Nuclear plant"]: sim.Life.clear_forest(sim, i)
   t.improvement = k
   if k in ["Mine", "Oil well"]:
    var was = sim.p
    if t.owner >= 0 and t.owner < sim.players.size(): sim.p = sim.players[t.owner]
    W.strike(sim, i, k)
    sim.p = was

## How many in a hundred of a city's residents follow each people's faith.
static func followers(sim, f, row):
 for q in row.get("cities", []):
  var c = town(sim, q.name)
  if c == null or c.owner != f.id or not q.has("faiths"): continue
  c.faith = {}
  for id in q.faiths: if sim.options.scenario.ids.has(id): c.faith[int(sim.options.scenario.ids[id])] = roundi(c.pop * clampf(float(q.faiths[id]), 0.0, 100.0) / 100.0)

# ---- great people and great pieces
const ABSENT = -1  # what this scenario leaves out, as `sim.legends` has it
const KEPT = -2    # what it keeps for somebody, for a hiding place or for an event
static func reserve(sim, s):
 for k in s.get("absent", []): sim.legends[k] = ABSENT
 var keep = func(k): if sim.PEOPLE.has(k) or sim.Treasures.ITEMS.has(k): sim.legends[k] = KEPT
 for f in s.peoples.values():
  for u in f.get("units", []): keep.call(u.get("person", ""))
  for c in f.get("cities", []): for k in c.get("treasures", []): keep.call(k)
  for k in f.get("treasures", []): keep.call(k)
 for q in s.get("hidden", []): keep.call(q.get("name", ""))
 if s.get("mode", "") == "story": for e in s.get("events", []): for a in e.get("then", []):
  if a.get("kind", "") in ["great", "treasure"]: keep.call(a.get("person", a.get("item", "")))

## What a people has at the start: works, relics and artifacts in the halls of its cities, and deeds already done for a great
## person or a relic. A piece its city has no room for goes to another, or waits in store.
static func treasures(sim, f, row):
 for q in row.get("cities", []):
  var c = town(sim, q.name)
  for k in q.get("treasures", []): bestow(sim, f, k, c if c and c.owner == f.id else null)
 for k in row.get("treasures", []): bestow(sim, f, k)
 for k in row.get("deeds", {}):
  if sim.legends.has(k): continue
  var got = sim.Greats.progress(f, "deeds" if sim.PEOPLE.has(k) else "relic_deeds", k)
  for i in 3: got[i] = i < clampi(int(row.deeds[k]), 0, 2)
static func bestow(sim, f, k, c = null):
 var T = sim.Treasures
 if not T.ITEMS.has(k) or sim.legends.get(k, KEPT) >= 0: return false
 f.works.append(k)
 sim.legends[k] = f.id
 if T.RELICS.has(k): T.finished(f).append(k)
 if c == null or not T.place(sim, f, c, k): for o in sim.towns(f.id): if T.place(sim, f, o, k): break
 return true

## A piece lies hidden on a tile: in the ground for scholars to dig up, or for whoever comes `first`.
static func hide(sim, q):
 var k = q.get("name", "")
 if sim.legends.get(k, 0) != KEPT: return
 var i = spot(sim, q.at)
 var t = sim.world.tiles[i]
 if q.get("first", false): t.hoard = k
 elif k in sim.Treasures.FOSSILS: t.fossil = k
 else:
  var e = sim.Strata.layer(sim, "Earth tomb", -1, 3, "sealed up and forgotten", 0, sim.Treasures.ERA.get(k, 3))
  e.turn = -9999
  e.item = k
  sim.Strata.lay(sim, i, e)
static func pick_up(sim, f, i):
 var k = sim.world.tiles[i].hoard
 sim.world.tiles[i].erase("hoard")
 if sim.legends.get(k, KEPT) >= 0: return
 sim.Treasures.acquire(sim, f, k, "%s found" % sim.Treasures.kind(k))

## Borders, buildings, worked land and troops, once every city of the world stands.
static func settle(sim, f, row):
 var was = sim.p
 var seat = sim.active
 sim.p = f
 sim.active = f.id
 var mine = sim.towns(f.id)
 for c in row.get("cities", []):
  var town = null
  for x in mine: if x.name == c.name: town = x
  if town == null or row.has("ground"): continue
  borders(sim, town, c)
 sim.redraw_borders()
 for c in mine: if c.name == row.get("capital", ""): f.capital = c.at
 if mine and not f.has("capital"): f.capital = mine[0].at
 if mine: f.home = sim.capital(f.id).at
 elif row.has("at"): f.home = ground(sim, row.at)
 for c in row.get("cities", []): for x in mine: if x.name == c.name: furnish(sim, f, x, c)
 # What lies in store at the capital.
 var stock = {"Wood": 6 + 2 * f.age, "Stone": 6 + 2 * f.age}
 if f.age > 3:
  for r in [["Metallurgy", "Copper", 6], ["Iron", "Iron", 4 + f.age], ["Horseriding", "Horses", 4], ["Wheel", "Horses", 4]]: if r[0] in f.tech: stock[r[1]] = r[2]
 stock.merge(row.get("stock", {}), true)
 if mine: for k in stock: sim.gain(f, k, int(stock[k]), sim.capital(f.id))
 if f.has("creed"):
  var home = sim.Faiths.HOMES.get(sim.RULERS[sim.root(f.civ)][0], ["", "", ""])
  f.faith = str(f.creed.get("name", home[0])).left(28)
  f.mark = f.creed.get("mark", home[0])
  f.site = f.creed.get("site", home[1])
  f.holy = f.creed.get("unit", home[2])
  f.belief = f.creed.get("beliefs", []).duplicate()
  f.belief_era = sim.era_of(f.age)
  for c in mine: c.faith[f.id] = ceili(c.pop * 0.7)
  f.erase("creed")
 # Customs of the ages gone by are long settled.
 for a in f.age: if not f.trad.has(a):
  var open = sim.trad_options(f)
  if open: f.trad[a] = open[0]
 for u in row.get("units", []): troops(sim, f, u.unit, int(u.get("count", 1)), u.get("at", row.get("capital", "")), u)
 if mine.is_empty() and not sim.founders(f.id): sim.spawn(f.id, "Settler" if f.age > 1 else "Hunter-gatherer", f.home)
 sim.p = was
 sim.active = seat

## What is still free around one town, taken ring by ring so that it all hangs together.
static func borders(sim, c, row):
 var w = sim.world
 for ring in range(1, int(row.get("land", 1 if c.pop < 4 else 2)) + 1):
  for i in c.land.duplicate():
   for j in w.tiles[i].adj:
    if w.tiles[j].owner >= 0 or w.near(c.at, j) > ring + 0.45 or w.tiles[j].water and w.near(j, c.at) > 1.6: continue
    c.land.append(j)
    w.tiles[j].owner = c.owner
 for i in c.land: if w.tiles[i].owner < 0: w.tiles[i].owner = c.owner

const USUAL = [["Monument", 1, 4], ["Granary", 2, 2], ["Library", 3, 4], ["Market", 3, 4], ["Temple", 4, 4], ["Barracks", 5, 4], ["Workshop", 6, 5], ["Harbor", 3, 4], ["Aqueduct", 7, 5], ["School", 6, 8], ["Courthouse", 7, 4], ["Theater", 8, 7], ["Bank", 9, 8]]
static func furnish(sim, f, c, row):
 var list = row.get("built", []).duplicate()
 # A grown town has what towns of its age and size had. A file that lists buildings itself with "bare" is taken at its word.
 if not row.get("bare", false):
  for r in USUAL: if c.pop >= r[1] and f.age >= r[2] and r[0] not in list and sim.BUILD.has(r[0]) and sim.BUILD[r[0]][0] in f.tech and not (r[0] == "Harbor" and sim.shore(c) < 0): list.append(r[0])
 if not row.get("bare", false) and "City walls" not in list and f.age >= 4 and (c.at == f.get("capital", -1) or c.pop >= 9) and "Masonry" in f.tech: list.append("City walls")
 for k in list:
  if k in c.built or k == "Palace": continue
  var site = plot(sim, c, k, row.get("sites", {}).get(k, -1))
  if k in sim.WONDERS:
   if sim.wonders.has(k) or site < 0 and sim.place_choice(c, k) < 0: continue
   sim.wonders[k] = f.id
  c.built.append(k)
  if k == "City walls": c.wall = sim.era_of(f.age)
  if site < 0: sim.raise_work(c, k)
  else:
   c.sites[k] = site
   sim.Life.clear_forest(sim, site)
   sim.world.tiles[site].improvement = ""
   sim.world.tiles[site]["wonder" if k in sim.WONDERS else "building"] = k
 if row.has("hp"): c.hp = clampi(int(row.hp), 1, sim.city_max(c))
 # Fields, herds and mines round it, one for each resident, unless its land was laid out by hand.
 var tended = {}
 for k in sim.options.scenario.get("works", {}): if not sim.Highways.link(k): for i in sim.Planet.Paint.unruns(sim.options.scenario.works[k], sim.world.tiles.size()): tended[i] = true
 var left = c.pop if not c.land.any(func(i): return tended.has(i)) else 0
 for i in c.land.duplicate():
  if left <= 0: break
  var t = sim.world.tiles[i]
  if i == c.at or t.improvement or t.has("urban") or t.has("building") or t.get("wonder", ""): continue
  var pick = ""
  var need = sim.Works.RES.get(sim.shown_res(t, f), ["", 0, 0, 0, 0, 0, ""])[6]
  for k in [need, "Farm", "Lumber mill", "Mine"]:
   if k and sim.Works.INFRA.has(k) and not (k == "Mine" and t.kind != "Hills") and sim.improve_check(c, k, i) == "":
    pick = k
    break
  if not pick: continue
  t.improvement = pick
  if pick == "Mine": sim.Works.strike(sim, i, pick)
  left -= 1

## The tile chosen by hand for a building or a wonder. A wonder that was given none, and has no ground of its own kind here, takes
## the nearest that is free. Returns -1 where the game should choose.
static func plot(sim, c, k, at):
 if not c.has("sites"): c.sites = {}
 var W = sim.Works
 var sea = W.SITES.get(k, {}).get("water", false)
 var open = func(i):
  var t = sim.world.tiles[i]
  return i in c.land and i != c.at and t.water == sea and not t.has("urban") and not t.get("wonder", "") and not t.get("building", "") and not sim.world.hallowed(i) and sim.city_at(i) == null
 at = int(at)
 if at >= 0 and at < sim.world.tiles.size() and open.call(at): return at
 if k not in sim.WONDERS or k in W.HEART or sim.place_choice(c, k) >= 0: return -1
 var free = c.land.filter(func(i): return open.call(i) and sim.world.tiles[i].kind != "Volcano" and not sim.world.waterway(i) if not sea else open.call(i))
 free.sort_custom(func(a, b): return sim.world.near(c.at, a) < sim.world.near(c.at, b))
 return free[0] if free else -1

## Troops at a city, by its name, or at a place. More of them than fit spread out over the ground about it.
static func troops(sim, f, kind, count, at, row = {}):
 if kind == "Great person":
  if not sim.PEOPLE.has(row.get("person", "")) or sim.legends.get(row.person, KEPT) >= 0: return []
  count = 1
 var where = -1
 for c in sim.cities: if c.name == str(at): where = c.at
 if where < 0: where = spot(sim, at) if not at is String else f.home
 var sea = sim.UNITS[kind][7] == "Sea"
 if sea and not sim.world.waterway(where):
  var town = sim.city_at(where)
  var dock = sim.shore(town) if town else -1
  if dock < 0: for j in sim.world.rings(where, 5): if dock < 0 and sim.world.tiles[j].water and sim.world.tiles[j].kind != "Lake": dock = j
  if dock >= 0: where = dock
 elif not sea and sim.world.waterway(where) and sim.UNITS[kind][7] not in ["Air", "Space"]:
  for j in sim.world.rings(where, 4): if sim.world.waterway(where) and not sim.world.waterway(j): where = j
 var out = []
 for n in count:
  var u = sim.spawn(f.id, kind, sim.Siege.berth(sim, f.id, kind, where))
  if kind == "Great person":
   u.person = row.person
   sim.legends[u.person] = f.id
   f.people.append(u.person)
   out.append(u)
   break
  u.force = clampi(int(row.get("force", 1)), 1, 4)
  u.xp = int(row.get("xp", 0))
  if row.get("name", ""): u.name = row.name
  if row.get("guard", false): u.defend = true
  if row.has("hp"): u.hp = clampi(int(row.hp), 1, 100)
  if sim.world.tiles[u.at].owner != f.id: sim.establish(u)
  if u.supply != -1: u.supply_due = sim.turn
  out.append(u)
 return out

static func bonds(sim, s):
 for id in s.peoples:
  var row = s.peoples[id]
  var f = sim.players[s.ids[id]]
  for k in row.get("opinion", {}): if s.ids.has(k): f.opinion[s.ids[k]] = int(row.opinion[k])
  for k in row.get("war", []): if s.ids.has(k): fight(sim, f, sim.players[s.ids[k]])
  for k in row.get("allies", []): if s.ids.has(k): befriend(sim, f, sim.players[s.ids[k]])
  for k in row.get("pacts", {}): if s.ids.has(k): for kind in row.pacts[k]:
   for pair in [[f, sim.players[s.ids[k]]], [sim.players[s.ids[k]], f]]:
    var had = sim.accords(pair[0]).get(pair[1].id, [])
    if kind not in had: had.append(kind)
    sim.accords(pair[0])[pair[1].id] = had
  if row.has("overlord") and s.ids.has(row.overlord): f.overlord = s.ids[row.overlord]
static func fight(sim, a, b):
 if a == b: return
 for pair in [[a, b], [b, a]]:
  if pair[1].id not in pair[0].war: pair[0].war.append(pair[1].id)
  pair[0].allies.erase(pair[1].id)
  pair[0].routes.erase(pair[1].id)
  pair[0].opinion[pair[1].id] = mini(pair[0].opinion[pair[1].id], -40)
  if not pair[0].has("war_since"): pair[0].war_since = {}
  pair[0].war_since[pair[1].id] = sim.turn
static func befriend(sim, a, b):
 if a == b: return
 for pair in [[a, b], [b, a]]:
  pair[0].war.erase(pair[1].id)
  if pair[1].id not in pair[0].allies: pair[0].allies.append(pair[1].id)
  pair[0].opinion[pair[1].id] = maxi(pair[0].opinion[pair[1].id], 40)
static func pacify(sim, a, b):
 for pair in [[a, b], [b, a]]:
  pair[0].war.erase(pair[1].id)
  pair[0].opinion[pair[1].id] = maxi(pair[0].opinion[pair[1].id], -10)
 sim.truce(a, b)

## Charts at the start: "all", or as many degrees round the capital. Unset, a people knows what its own time had heard of
## (src/charts.gd), and on a drawn map as many degrees as its age suggests.
static func see(sim, f, row):
 # What was painted tile by tile is all they know. Their towns and troops look out from there as in any game.
 if row.has("sight"):
  f.seen = {}
  for i in sim.Planet.Paint.unruns(row.sight, sim.world.tiles.size()): f.seen[i] = true
  return
 var how = row.get("known", 12 if f.age < 6 else (16 if f.age < 9 else (28 if f.age < 11 else 50)))
 if f.id > 0 and how is String: how = 20
 if how is String:
  for i in sim.world.tiles.size(): f.seen[i] = true
  return
 var at = sim.world.tiles[f.home].p
 var edge = cos(deg_to_rad(float(how)))
 var s = sim.options.scenario
 var id = s.ids.find_key(f.id) if s.has("ids") else null
 if not row.has("known") and id != null and s.peoples.has(id) and Charts.fits(s):
  # What the travellers of its own time had told it, country by country.
  f.seen.merge(Charts.seen(sim.world, s, id))
  for c in sim.towns(f.id): for j in sim.world.patch(c.at, 3): f.seen[j] = true
  for c in sim.cities: if c.owner in f.war + f.allies: for j in sim.world.patch(c.at, 1): f.seen[j] = true
  return
 for i in sim.world.tiles.size(): if sim.world.tiles[i].p.dot(at) > edge: f.seen[i] = true
 for c in sim.cities: if sim.world.tiles[c.at].p.dot(at) > edge or c.owner in f.war + f.allies: for j in sim.world.patch(c.at, 1): f.seen[j] = true

static func finish(sim):
 sim.claim_land()
 sim.reset_routes()
 sim.work_cache.clear()
 sim.shifts.clear()
 sim.seat()
 sim.Siege.sort_out(sim)
 sim.tally_all()

# ---- the story
static func id_of(sim, who): return int(sim.options.scenario.get("ids", {}).get(who, -1))
static func name_of(sim, who): return sim.label(id_of(sim, who)) if id_of(sim, who) >= 0 else str(who)
## Whoever holds a city now: its owner, -1 for a free city, -2 when it is gone.
static func holder(sim, name):
 for c in sim.cities: if c.name == name: return c.owner
 for q in sim.posts: if q.type in ["Free", "Envoy"] and q.label == name and not q.get("fallen", false): return -1
 return -2
static func town(sim, name):
 for c in sim.cities: if c.name == name: return c
 return null
static func first_holder(sim, name):
 var s = sim.options.scenario
 for id in s.peoples: for c in s.peoples[id].get("cities", []): if c.name == name: return id_of(sim, id)
 return -1

static func reached(sim, w):
 var s = sim.options.scenario
 match w.kind:
  "date": return sim.turn >= turn_of(s, w.date)
  "city":
   var now = holder(sim, w.city)
   return now == id_of(sim, w.who) if w.get("who", "") else now != first_holder(sim, w.city)
  "war": return id_of(sim, w.with) in sim.players[id_of(sim, w.who)].war
  "peace": return s.fought.has("%s %s" % [w.who, w.with]) and id_of(sim, w.with) not in sim.players[id_of(sim, w.who)].war if s.has("fought") else false
  "allied": return id_of(sim, w.with) in sim.players[id_of(sim, w.who)].allies
  "destroyed": return gone(sim, id_of(sim, w.who))
  "opinion": return sim.players[id_of(sim, w.who)].opinion[id_of(sim, w.with)] >= int(w.get("amount", 0))
  "loyalty":
   var c = town(sim, w.city)
   return c == null or c.get("loyalty", 100.0) < float(w.get("amount", 40))
  "goal": return s.met.has(w.goal)
  "event": return s.done.has(w.event) and sim.turn >= int(s.done[w.event]) + int(w.get("turns", 0))
  "treasure", "great":
   var has = sim.legends.get(w.get("item", w.get("person", "")), KEPT)
   return has == id_of(sim, w.who) if w.get("who", "") else has >= 0
  "chance": return randf_from(sim, hash(w)) * 100.0 < float(w.get("amount", 10))
 return false
static func randf_from(sim, salt):
 var r = RandomNumberGenerator.new()
 r.seed = hash([sim.world.world_seed, sim.turn, salt])
 return r.randf()
static func gone(sim, i): return i >= 0 and not sim.players[i].has("dormant") and sim.towns(i).is_empty() and (sim.troops(i).is_empty() or not sim.founders(i))

static func perform(sim, a):
 var s = sim.options.scenario
 var f = sim.players[id_of(sim, a.who)] if a.get("who", "") and id_of(sim, a.who) >= 0 else null
 var g = sim.players[id_of(sim, a.with)] if a.get("with", "") and id_of(sim, a.with) >= 0 else null
 match a.kind:
  "message": s.mail.append({"title": a.get("title", ""), "text": a.get("text", ""), "who": f.id if f else -1, "turn": sim.turn})
  "war":
   if f and g and g.id not in f.war:
    fight(sim, f, g)
    sim.herald(f, g.id)
    for o in sim.players: sim.log_event(o.id, "%s declares war on %s" % [sim.label(f.id), sim.label(g.id)])
  "peace":
   if f and g and g.id in f.war:
    pacify(sim, f, g)
    for o in sim.players: sim.log_event(o.id, "%s and %s make peace" % [sim.label(f.id), sim.label(g.id)])
  "offer":
   if f and 0 in f.war and not sim.offers.any(func(o): return o.from == f.id and o.to == 0): sim.offers.append({"from": f.id, "to": 0, "kind": "Make peace", "turn": sim.turn})
  "ally":
   if f and g:
    befriend(sim, f, g)
    for o in sim.players: sim.log_event(o.id, "%s and %s are allies" % [sim.label(f.id), sim.label(g.id)])
  "opinion": if f and g: f.opinion[g.id] = clampi(f.opinion[g.id] + int(a.get("amount", 0)), -100, 100)
  "arrive": if f and f.has("dormant"): arrive(sim, f)
  "army":
   if f and not f.has("dormant"):
    var came = troops(sim, f, a.unit, int(a.get("count", 1)), a.at, a)
    if came: sim.log_event(f.id, "%d %s arrived" % [came.size(), a.unit.to_lower()], came[0].at)
  "revolt":
   var c = town(sim, a.city)
   if c and not (f and c.owner == f.id):
    if sim.is_capital(c) and sim.towns(c.owner).size() < 2: return
    sim.Loyalty.secede(sim, c)
    if f:
     for q in sim.posts: if q.type == "Free" and not q.get("fallen", false) and q.label == a.city:
      sim.Loyalty.join(sim, q, f.id)
      break
  "loyalty":
   var c = town(sim, a.city)
   if c: c.loyalty = clampf(c.get("loyalty", 100.0) + float(a.get("amount", 0)), 1.0, 100.0)
  "gold": if f: f.stock.Gold = maxi(0, f.stock.Gold + int(a.get("amount", 0)))
  "tech": if f and a.tech not in f.tech: f.tech.append(a.tech)
  "great": if f and not f.has("dormant") and sim.legends.get(a.person, KEPT) < 0: sim.Greats.claim(sim, f, a.person)
  "treasure":
   if f and not f.has("dormant") and sim.legends.get(a.item, KEPT) < 0:
    sim.Treasures.acquire(sim, f, a.item, "%s found" % sim.Treasures.kind(a.item))
  "disaster":
   var at = spot(sim, a.at)
   for c in sim.cities: if c.name == str(a.at): at = c.at
   var near = null
   for c in sim.cities: if near == null or sim.world.near(c.at, at) < sim.world.near(near.at, at): near = c
   var r = RandomNumberGenerator.new()
   r.seed = hash([sim.world.world_seed, sim.turn, a])
   sim.hazards.strike(sim, a.disaster, near, at, clampi(int(a.get("grade", 1)), 0, 2), r)

## A people that comes late takes the cities and the troops the file gives it, where the ground is still free.
static func arrive(sim, f):
 var row = null
 for id in sim.options.scenario.ids: if id_of(sim, id) == f.id: row = sim.options.scenario.peoples[id]
 if row.get("late", false):
  var i = berth(sim, f, row)
  if i < 0:
   f.dormant = NEVER
   return
  # The nearest neighbor is three tiles away. What it held here goes to the newcomers.
  for c in sim.cities + sim.posts.filter(func(q): return q.has("city")).map(func(q): return q.city):
   for j in [i] + Array(sim.world.tiles[i].adj): c.land.erase(j)
  for j in [i] + Array(sim.world.tiles[i].adj): sim.world.tiles[j].owner = -1
  var g = sim.world.latlon(sim.world.tiles[i].p)
  var name = row.capital if town(sim, row.capital) == null else sim.CIVS[f.civ][0]
  row.cities = [{"name": name, "at": [g[0], g[1]], "pop": 5, "land": 2}]
  row.capital = name
  for u in row.units: u.at = name
 f.erase("dormant")
 # The world may have learned faster than it did in our own history. Nobody enters it as a relic.
 if row.get("late", false) and sim.options.scenario.mode == "sandbox":
  var due = sim.Hordes.times(sim)
  for k in sim.lore.order: if sim.lore.nodes[k].age < due and k not in f.tech: f.tech.append(k)
  f.age = maxi(f.age, due)
 for c in row.get("cities", []): if town(sim, c.name) == null: city(sim, f, c)
 sim.claim_land()
 grounds(sim, sim.towns(f.id), f.id, row)
 settle(sim, f, row)
 followers(sim, f, row)
 sim.seat()
 treasures(sim, f, row)
 finish(sim)
 see(sim, f, row)
 sim.refresh_vision(f)
 for o in sim.players: if o != f and not o.has("dormant"): sim.log_event(o.id, "%s enters the war of nations" % sim.label(f.id) if f.war else "%s enters history" % sim.label(f.id))

## How a goal stands: ["met", "open" or "lost", its progress in words].
static func standing(sim, g):
 var s = sim.options.scenario
 var me = sim.players[0]
 var late = g.has("by") and g.by != null and sim.turn > turn_of(s, g.by)
 var state = "open"
 var words = ""
 match g.kind:
  "hold":
   var held = g.cities.filter(func(k): return holder(sim, k) == 0)
   words = "%d of %d" % [held.size(), g.cities.size()]
   var full = held.size() >= int(g.get("count", g.cities.size()))
   if g.get("until") != null:
    if sim.turn >= turn_of(s, g.until): state = "met" if full else "lost"
   elif full: state = "met"
  "survive":
   words = say(s, g.until)
   if sim.turn >= turn_of(s, g.until): state = "met"
  "population":
   var n = sim.population(0)
   words = "%d of %d" % [n, int(g.amount)]
   if n >= int(g.amount): state = "met"
  "towns":
   words = "%d of %d" % [sim.towns(0).size(), int(g.amount)]
   if sim.towns(0).size() >= int(g.amount): state = "met"
  "technology": if g.tech in me.tech: state = "met"
  "gold":
   words = "%d of %d" % [me.stock.Gold, int(g.amount)]
   if me.stock.Gold >= int(g.amount): state = "met"
  "ally": if id_of(sim, g.who) in me.allies: state = "met"
  # A peace nobody has broken yet is met on its date, or when the rest is done.
  "peace": if calm_with(sim, g.who) and (late or s.get("fought", {}).has("%s %s" % [s.you, g.who])): state = "met"
  "destroy": if gone(sim, id_of(sim, g.who)): state = "met"
  "wonder": if sim.wonders.get(g.wonder, -1) == 0: state = "met"
 # What has once been done stays done. Cities have to be held.
 if state == "open" and s.met.has(g.get("id", "")) and (g.kind not in ["hold", "peace", "ally"] or g.get("until") != null): state = "met"
 if state == "open" and late: state = "lost"
 return [state, words]

## What a map-maker should look at again: towns far from their place or left out, land apart from its town, and wide country
## where people lived with nobody in it.
static func survey(sim):
 var w = sim.world
 var s = sim.options.scenario
 var out = []
 for k in s.get("moved", {}): if s.moved[k] < 0.0 or s.moved[k] > 1.9: out.append("%s %s" % [k, "has no room" if s.moved[k] < 0.0 else "is %.1f tiles from its place" % s.moved[k]])
 var towns = sim.cities + sim.posts.filter(func(q): return q.has("city")).map(func(q): return q.city)
 for c in towns:
  if w.tiles[c.at].owner != c.owner: out.append("%s stands on the land of another" % c.name)
  var got = {c.at: true}
  var edge = [c.at]
  while edge:
   var i = edge.pop_back()
   for j in w.tiles[i].adj: if j in c.land and not got.has(j):
    got[j] = true
    edge.append(j)
  if got.size() < c.land.size(): out.append("%s has %d tiles apart from it" % [c.name, c.land.size() - got.size()])
  for o in towns: if o.owner < c.owner and w.near(o.at, c.at) < 2.55: out.append("%s and %s are %.1f tiles apart" % [c.name, o.name, w.near(o.at, c.at)])
 # Country that could be lived in, more than eight tiles from any town.
 var full = {}
 var edge = towns.map(func(c): return c.at)
 for i in edge: full[i] = true
 for r in 6:
  var next = []
  for i in edge: for j in w.tiles[i].adj: if not full.has(j):
   full[j] = true
   next.append(j)
  edge = next
 var bare = {}
 for i in w.tiles.size():
  var t = w.tiles[i]
  if full.has(i) or t.water or t.bio in ["Ice", "Sea ice", "Ice sheet", "Tundra"] or absf(asin(t.p.y)) > 1.12: continue
  var g = w.latlon(t.p)
  var key = "%d/%d" % [snappedi(int(g[0]), 10), snappedi(int(g[1]), 10)]
  bare[key] = bare.get(key, 0) + 1
 var wide = bare.keys().filter(func(k): return bare[k] >= 12)
 wide.sort_custom(func(a, b): return bare[a] > bare[b])
 if wide: out.append("Empty country round %s" % ", ".join(wide.map(func(k): return "%s (%d)" % [k, bare[k]])))
 return out

static func calm_with(sim, who): return id_of(sim, who) not in sim.players[0].war
## A wonder the story asks for is left to the player.
## A wonder that a goal asks for can be begun in any age.
static func wants(sim, k): return on(sim) and sim.options.scenario.get("goals", []).any(func(g): return g.get("wonder", "") == k)
static func reserved(sim, k): return on(sim) and sim.p.id != 0 and sim.options.scenario.get("mode", "") == "story" and sim.options.scenario.get("goals", []).any(func(g): return g.get("wonder", "") == k)

## A goal in words. The file's own words come first.
static func words(sim, g):
 var s = sim.options.scenario if on(sim) else {}
 if g.get("text", ""): return g.text
 var out = {"hold": "Hold %s" % ", ".join(g.get("cities", [])), "survive": "Survive", "population": "Reach a population of %d" % int(g.get("amount", 0)), "towns": "Hold %d settlements" % int(g.get("amount", 0)), "technology": "Learn %s" % g.get("tech", ""), "gold": "Gather %d gold" % int(g.get("amount", 0)), "ally": "Ally with %s" % called(s, g.get("who", "")), "peace": "Make peace with %s" % called(s, g.get("who", "")), "destroy": "Destroy %s" % called(s, g.get("who", "")), "wonder": "Build the %s" % g.get("wonder", "")}[g.kind]
 if g.get("until") != null: out += " until %s" % say(s, g.until)
 if g.get("by") != null: out += " by %s" % say(s, g.by)
 return out
static func called(s, id): return s.get("peoples", {}).get(id, {}).get("name", id)

## Once a round, after everyone has moved. Events may set off others, so they are read a few times over.
static func play_round(sim):
 if not on(sim): return
 var s = sim.options.scenario
 if not s.has("fought"): s.fought = {}
 for a in s.ids: for b in s.ids: if int(s.ids[b]) in sim.players[s.ids[a]].war: s.fought["%s %s" % [a, b]] = true
 if s.mode != "story": return hours(sim)
 if sim.winner >= 0: return
 var changed = false
 for pass_ in 4:
  var again = false
  for g in s.get("goals", []):
   if s.met.has(g.id) or standing(sim, g)[0] != "met": continue
   s.met[g.id] = sim.turn
   again = true
   sim.log_event(0, "Goal met   ·   %s" % words(sim, g))
  for e in s.get("events", []):
   if s.done.has(e.id) and not (e.get("again", false) and sim.turn > int(s.done[e.id])) or not e.get("when", []).all(func(w): return reached(sim, w)): continue
   s.done[e.id] = sim.turn
   again = true
   changed = true
   for a in e.get("then", []): perform(sim, a)
  if not again: break
 if changed: finish(sim)
 if changed: sim.refresh_vision(sim.players[0])
 judge(sim)

## The story is won once every goal that counts is met, and lost with the first of them that no longer can be.
static func judge(sim):
 var s = sim.options.scenario
 var need = s.get("goals", []).filter(func(g): return not g.get("optional", false))
 if need.is_empty() or s.get("over", false): return
 var stand = need.map(func(g): return "met" if g.kind == "peace" and calm_with(sim, g.who) else standing(sim, g)[0])
 if stand.all(func(k): return k == "met"):
  sim.winner = 0
  sim.win_path = "Story"
  sim.ending = s.get("won", "Every goal is met")
  s.over = true
 elif "lost" in stand:
  # Whoever stood against the player takes the day.
  var foe = sim.players[0].war.filter(func(i): return i < sim.players.size())
  sim.winner = foe[0] if foe else (1 if sim.players.size() > 1 else 0)
  sim.win_path = "Story"
  sim.ending = s.get("lost", "%s is out of reach" % words(sim, need[stand.find("lost")]))
  s.over = true
