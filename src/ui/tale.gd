extends RefCounted
## The story side of the maker: forms for the scenario, its peoples, cities, goals and events. Every form is a list of fields,
## each [name, sort, label], drawn by `field`. The goals and events take theirs from the tables in src/scenario.gd.
const Scenario = preload("res://src/scenario.gd")
const TABS = ["Scenario", "Peoples", "Cities", "Goals", "Events"]
const ABOUT = [["name", "line", "Name"], ["about", "line", "In one line"], ["by", "line", "Made by"], ["start", "date", "It begins"], ["step", "number", "Months a turn"], ["you", "people", "You lead"], ["calm", "number", "Turns without other wars"],
 ["limit", "number", "Last turn, 0 for none"], ["disasters", "disasters", "Disasters"], ["clans", "flag", "Barbarian clans"], ["later", "flag", "Later peoples come in their year"], ["absent", "no people", "No great person"], ["absent", "no items", "No such work"], ["brief", "text", "Briefing"], ["won", "text", "When it is won"], ["lost", "text", "When it is lost"]]
const PEOPLE = [["name", "line", "Name"], ["ruler", "line", "Ruler"], ["look", "look", "Plays like"], ["face", "face", "Looks like"], ["color", "color", "Colour"], ["age", "age", "Age"], ["tech", "techs", "Also knows"], ["government", "government", "Government"], ["policies", "policies", "Policies"],
 ["character", "character", "Character"], ["gold", "number", "Gold"], ["stock", "stock", "In store"], ["capital", "mine", "Capital"], ["faith", "faith", "Faith"], ["faith", "beliefs", "Its beliefs"], ["known", "known", "Knows the map"], ["arrives", "date", "Arrives later"], ["overlord", "people?", "Vassal of"], ["treasures", "items", "Relics and works"], ["deeds", "deeds", "Deeds done for"]]
const CITY = [["name", "city name", "Name"], ["pop", "number", "Residents"], ["loyalty", "number", "Loyalty, 1 to 100"], ["hp", "number", "Health, 1 to 100"], ["built", "buildings", "Buildings and wonders"], ["bare", "flag", "Only these buildings"], ["treasures", "items", "Relics and works"], ["colony", "flag", "A colony overseas"], ["anger", "decimal", "Anger each turn"], ["grievance", "line", "What angers them"], ["hearts", "hearts", "Hearts with"], ["faiths", "faiths", "Faith of"]]
const UNIT = [["unit", "unit", "Troops"], ["count", "number", "How many"], ["force", "force", "Size"], ["xp", "number", "Experience"], ["hp", "number", "Health, 1 to 100"], ["guard", "flag", "Dug in"], ["name", "line", "Name"]]
const STATE = [["look", "state", "City state"], ["name", "line", "Name"], ["archetype", "archetype", "Archetype"], ["pop", "number", "Residents"], ["built", "buildings", "Buildings"], ["bare", "flag", "Only these buildings"], ["overlord", "people?", "Sworn to"], ["opinion", "regard", "Liked by"]]
const CAMP = [["clan", "clan", "Clan"]]
const FIND = [["name", "item", "What"], ["first", "flag", "First to arrive"]]
const GREAT = [["person", "person", "Who"]]
const GOAL = [["text", "line", "In your words"], ["optional", "flag", "Not needed to win"], ["by", "date", "No later than"], ["count", "number", "How many of them"]]
const EVENT = [["id", "event name", "Name"], ["again", "flag", "Can happen again"]]
const CHARACTERS = ["Historic", "Conqueror", "Raider", "Schemer", "Opportunist", "Merchant", "Builder", "Scholar", "Zealot", "Guardian", "Diplomat", "Peacemaker", "Isolationist"]
const PACTS = ["Trade pact", "Open borders", "Non-aggression", "Defensive pact", "Embassy", "Research pact"]
const W = 448
static var scrolls = {}

static func show(app):
 var ui = app.ui
 var t = app.maker.tale
 var d = ui.panel(app.hud, 16, 72, W, 722)
 for j in TABS.size(): ui.btn(d, TABS[j], 10 + j * 86, 10, 83, 36, func(): t.tab = TABS[j]; t.hold = ""; app.rebuild(), 3 if t.tab == TABS[j] else 0, "", 14)
 var a = ui.scroll(d, 10, 54, W - 14, 660, 2000)
 var y = {"Scenario": about, "Peoples": peoples, "Cities": cities, "Goals": goals, "Events": events}[t.tab].call(app, a)
 a.custom_minimum_size.y = y + 12
 var sc = a.get_parent()
 var tab = t.tab
 sc.get_v_scroll_bar().value_changed.connect(func(v): if is_instance_valid(sc) and not sc.is_queued_for_deletion() and sc.is_inside_tree(): scrolls[tab] = v)
 (func(): if is_instance_valid(sc): sc.scroll_vertical = scrolls.get(tab, 0)).call_deferred()
 if t.picking.is_valid(): app.ui.txt(app.ui.panel(app.hud, 560, 72, 420, 40), "Click the place on the map", 0, 4, 420, 32, 17, ui.GOLD, true, 1)

static func head(app, a, y, words):
 app.ui.txt(a, words, 4, y, 400, 26, 15, app.ui.GOLD, true)
 return y + 30

static func form(app, a, y, row, fields):
 for f in fields: y = field(app, a, y, row, f[0], f[1], f[2])
 return y

static func summary(app, a, y, words): 
 var l = app.ui.txt(a, words, 4, y, 410, 84, 14, app.ui.MUTED, false, 0, true)
 l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
 return y + 90

static func ids(app): return app.maker.tale.s.peoples.keys()
static func name_of(app, id): return str(app.maker.tale.s.peoples.get(id, {}).get("name", id))

## One field of a form: its label on the left and whatever sets it on the right. Returns where the next one starts.
static func field(app, a, y, row, k, sort, label):
 var ui = app.ui
 var t = app.maker.tale
 var sim = app.sim
 if sort == "beliefs" and not row.get("faith"): return y
 ui.fit(ui.txt(a, label, 4, y, 128, 34, 14, ui.TEXT), 128)
 var x = 136
 var wide = 280
 var set_ = func(v):
  if v == null or v is String and v == "" and sort != "line": row.erase(k)
  else: row[k] = v
  t.done()
 var pick = func(values, names, tip = ""):
  var now = values.find(row.get(k, ""))
  if now < 0:
   values = [null] + values
   names = ["Choose"] + names
   now = 0
  ui.choose(a, x, y, wide, 34, names, now, func(i): set_.call(values[i]), tip)
 match sort:
  "line", "city name", "event name":
   var e = line(app, a, x, y, wide, str(row.get(k, "")))
   e.text_changed.connect(func(v):
    if sort == "city name":
     if v and v not in t.all_cities(): t.rename_city(row, v)
    elif sort == "event name":
     if v and not t.s.events.any(func(o): return o.id == v): t.rename_event(row, v)
    else: row[k] = v
    t.maker.marks.queue_redraw())
  "text":
   var e = ui.put(a, TextEdit.new(), 4, y + 32, 412, 110, true)
   e.text = str(row.get(k, ""))
   e.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
   e.add_theme_font_override("font", ui.BODY)
   e.add_theme_font_size_override("font_size", 14)
   e.text_changed.connect(func(): row[k] = e.text)
   return y + 150
  "number", "decimal":
   var e = line(app, a, x, y, 90, "" if not row.has(k) else str(row[k] if sort == "decimal" and float(row[k]) != int(row[k]) else int(row[k])))
   e.placeholder_text = "Usual"
   var put = func(v = ""):
    v = e.text.strip_edges()
    if v == "": row.erase(k)
    elif v.is_valid_float(): row[k] = float(v) if sort == "decimal" else int(float(v))
    t.measure()
    t.maker.marks.queue_redraw()
   e.text_changed.connect(put)
  "flag":
   var usual = k == "clans"
   ui.btn(a, "Yes" if row.get(k, usual) else "No", x, y, 90, 34, func(): set_.call(not row.get(k, usual)), 3 if row.get(k, usual) else 0, "", 14)
  "date":
   var on = row.get(k) != null
   if on and not row[k] is Dictionary: row[k] = Scenario.date_at(t.s, int(row[k]))
   if on:
    var e = line(app, a, x, y, 80, str(int(row[k].get("year", 0))))
    e.tooltip_text = "Years before the common era are written with a minus"
    e.text_changed.connect(func(v): if v.is_valid_int(): row[k].year = int(v))
    ui.choose(a, x + 86, y, 126, 34, Scenario.MONTHS, clampi(int(row[k].get("month", 1)) - 1, 0, 11), func(i): row[k].month = i + 1)
   if k != "start": ui.btn(a, "Clear" if on else "Set a date", x + (218 if on else 0), y, 62 if on else 120, 34, func(): set_.call(null if on else t.s.start.duplicate()), 0, "", 13)
  "people": pick.call(ids(app), ids(app).map(func(i): return name_of(app, i)))
  "people?":
   var all = [""] + ids(app)
   ui.choose(a, x, y, wide, 34, ["Anybody" if row.get("kind", "") in ["city", "treasure", "great"] else "Nobody"] + ids(app).map(func(i): return name_of(app, i)), maxi(0, all.find(row.get(k, ""))), func(i): set_.call(all[i]))
  "city": pick.call(t.all_cities(), t.all_cities())
  "mine": pick.call(t.me().cities.map(func(c): return c.name), t.me().cities.map(func(c): return c.name))
  "tech": pick.call(sim.lore.order.duplicate(), sim.lore.order.duplicate())
  "wonder": pick.call(sim.WONDERS.duplicate(), sim.WONDERS.duplicate())
  "disaster": pick.call(sim.hazards.GRADES.keys(), sim.hazards.GRADES.keys())
  "unit":
   var all = arms(sim)
   pick.call(all, all)
  "state":
   var all = sim.Clans.STATES.map(func(r): return r[0])
   if not row.has("look"): row.look = row.name
   ui.choose(a, x, y, wide, 34, all, maxi(0, all.find(row.look)), func(i): row.name = all[i]; set_.call(all[i]))
  "archetype":
   var kinds = sim.Heraldry.Archetypes.ALL.keys()
   ui.choose(a, x, y, wide, 34, ["As history has it"] + kinds, kinds.find(row.get(k, "")) + 1, func(i): set_.call(kinds[i - 1] if i else null), "What it is about, and so its colour on the map")
  "person":
   var all = t.free_people()
   if row.get(k, ""): all = [row[k]] + all
   pick.call(all, all.map(func(n): return person(n, sim)))
  "item":
   var all = t.free_items()
   if row.get(k, ""): all = [row[k]] + all
   pick.call(all, all.map(func(n): return item(n, sim)))
  "items": return chips(app, a, y, row, k, row.get(k, []) + t.free_items(), item.bind(sim))
  "no people", "no items":
   # One list in the file, two on the page.
   var folk_ = sort == "no people"
   var mine = {"now": row.get(k, []).filter(func(n): return sim.PEOPLE.has(n) == folk_)}
   var rest = row.get(k, []).filter(func(n): return sim.PEOPLE.has(n) != folk_)
   var free = t.free_people(0) if folk_ else t.free_items()
   return chips(app, a, y, mine, "now", mine.now + free, (person if folk_ else item).bind(sim), func():
    var all = rest + mine.now if not folk_ else mine.now + rest
    if all: row[k] = all
    else: row.erase(k))
  "government": pick.call(sim.GOVS.keys(), sim.GOVS.keys())
  "character": ui.choose(a, x, y, wide, 34, CHARACTERS, maxi(0, CHARACTERS.find(row.get(k, "Historic"))), func(i): set_.call(CHARACTERS[i]))
  "disasters": ui.choose(a, x, y, wide, 34, ["Off", "Normal", "Frequent"], clampi(int(row.get(k, 1)), 0, 2), func(i): set_.call(i))
  "clan":
   var all = sim.Clans.CLANS.map(func(r): return r[0])
   ui.choose(a, x, y, wide, 34, all, maxi(0, all.find(row.get(k, ""))), func(i): set_.call(all[i]))
  "force": ui.choose(a, x, y, wide, 34, ["One unit", "Division", "Corps", "Army"], clampi(int(row.get(k, 1)) - 1, 0, 3), func(i): set_.call(i + 1))
  "age": ui.choose(a, x, y, wide, 34, sim.AGES, clampi(int(row.get(k, 5)), 0, sim.AGES.size() - 1), func(i): set_.call(i), "They know everything of the ages before it")
  "look", "face":
   var keys = t.free_looks(row.get("look", "")) if sort == "look" else sim.RULERS.map(func(r): return r[6])
   var names = keys.map(func(i): return called(sim, i))
   if sort == "face":
    keys = [""] + keys
    names = ["The same"] + names
   ui.choose(a, x, y, wide, 34, names, maxi(0, keys.find(row.get(k, ""))), func(i): set_.call(keys[i]), "Whose bonuses, troops and emblem they have" if sort == "look" else "Whose face the ruler wears")
  "color":
   var c = ui.put(a, ColorPickerButton.new(), x, y, 90, 34, true)
   c.color = t.colour(t.who)
   c.edit_alpha = false
   c.color_changed.connect(func(v): row[k] = v.to_html(false); t.maker.marks.queue_redraw())
  "known": ui.choose(a, x, y, wide, 34, ["As its age would", "All of it", "Near home", "Its continent"], {"all": 1, 20: 2, 45: 3}.get(row[k] if row.get(k) is String else int(row.get(k, 0)), 0), func(i): set_.call([null, "all", 20, 45][i]))
  "faith":
   var all = sim.Faiths.HOMES.values().map(func(r): return r[0])
   var kinds = []
   for r in all: if r not in kinds: kinds.append(r)
   kinds.sort()
   ui.choose(a, x, y, wide, 34, ["None yet"] + kinds, maxi(0, kinds.find(row.get(k, {}).get("name", "")) + 1), func(i):
    if i == 0: return set_.call(null)
    var home = sim.Faiths.HOMES.values().filter(func(r): return r[0] == kinds[i - 1])[0]
    set_.call({"name": kinds[i - 1], "mark": home[0], "site": home[1], "unit": home[2]}))
  "place":
   var now = row.get(k)
   ui.btn(a, now if now is String and now else ("%.1f, %.1f" % [now[0], now[1]] if now is Array else "Click the map"), x, y, 150, 34, func(): t.picking = func(at): row[k] = at; app.rebuild(), 3 if t.picking.is_valid() else 0, "Choose the place on the map", 14)
   var all = t.all_cities()
   ui.choose(a, x + 156, y, 124, 34, ["At a city"] + all, all.find(now) + 1 if now is String else 0, func(i): if i: set_.call(all[i - 1]))
  "goal", "event":
   var list = t.s[sort + "s"].filter(func(o): return o != row)
   pick.call(list.map(func(o): return o.id), list.map(func(o): return o.id if sort == "event" else Scenario.words(Fake.new(t.s), o)))
  "beliefs":
   return chips(app, a, y, row.faith, "beliefs", sim.Faiths.BELIEFS.keys() if row.faith.get("beliefs", []).size() < sim.Faiths.LIMIT else row.faith.beliefs)
  "cities": return chips(app, a, y, row, k, t.all_cities())
  "techs": return chips(app, a, y, row, k, sim.lore.order.filter(func(n): return sim.lore.nodes[n].age >= int(row.get("age", 5))) + sim.lore.order.filter(func(n): return sim.lore.nodes[n].age < int(row.get("age", 5))).map(func(n): return "-" + n))
  "policies": return chips(app, a, y, row, k, sim.POLICIES.keys())
  "buildings": return chips(app, a, y, row, k, sim.BUILD.keys().filter(func(b): return b != "Palace") + sim.WONDERS.filter(func(b): return not sim.BUILD.has(b)))
  "stock", "hearts", "faiths", "regard", "deeds":
   var some = row.get(k, {})
   var n = 0
   for i in some.keys():
    ui.fit(ui.txt(a, i if sort in ["stock", "deeds"] else name_of(app, i), x, y + n * 38, 120, 34, 14, ui.PALE), 120)
    var e = line(app, a, x + 126, y + n * 38, 70, str(int(some[i])))
    e.tooltip_text = {"stock": "How many", "regard": "From -100 to 100", "deeds": "Of the three they ask for, 0 to 2"}.get(sort, "Out of every hundred residents")
    e.text_changed.connect(func(v): if v.is_valid_int(): some[i] = int(v))
    ui.btn(a, "Remove", x + 202, y + n * 38, 78, 34, func(): some.erase(i); set_.call(some if some else null), 0, "", 13)
    n += 1
   var all = (sim.p.stock.keys() if sort == "stock" else soon(app, row) if sort == "deeds" else ids(app).filter(func(i): return sort != "hearts" or i != t.who)).filter(func(i): return i != "Gold" and not some.has(i))
   ui.choose(a, x, y + n * 38, wide, 34, ["Add"] + all.map(func(i): return i if sort == "stock" else person(i, sim) if sim.PEOPLE.has(i) else item(i, sim) if sort == "deeds" else name_of(app, i)), 0, func(i):
    if i == 0: return
    some[all[i - 1]] = {"stock": 10, "deeds": 2}.get(sort, 40)
    set_.call(some))
   return y + 38 * (n + 1) + 2
 return y + 40

static func person(k, sim = null): return "%s   ·   %s, %s" % [k, sim.PEOPLE[k][0], sim.AGES[sim.Greats.age(k)]]
static func item(k, sim = null): return "%s   ·   %s" % [k, sim.Treasures.kind(k)]
## Whom a people could be on its way to earning when the game begins, and every relic.
static func soon(app, row):
 var G = app.sim.Greats
 var age = int(row.get("age", 5))
 var had = app.maker.tale.given()
 return (app.sim.PEOPLE.keys().filter(func(k): return G.age(k) in [age, age - 1]) + app.sim.Treasures.RELICS.keys()).filter(func(k): return not had.has(k))

## Enough of a game for a goal to be put in words.
class Fake extends RefCounted:
 var options = {}
 func _init(s): options.scenario = s

static func arms(sim): return sim.UNITS.keys().filter(func(k): return sim.UNITS[k][7] not in ["Space"] and k != "Great person")
static func called(sim, look):
 var r = sim.RULERS.filter(func(x): return x[6] == look)[0]
 return "%s   ·   %s" % [r[1], r[0]]

static func line(app, a, x, y, w, words):
 var e = app.ui.put(a, LineEdit.new(), x, y, w, 34, true)
 e.text = words
 e.add_theme_font_override("font", app.ui.BODY)
 e.add_theme_font_size_override("font_size", 14)
 return e

## A list of names, each a button that takes it off, and a choice of what can still be added.
static func chips(app, a, y, row, k, all, say = Callable(), then = Callable()):
 var ui = app.ui
 var some = row.get(k, [])
 var free = all.filter(func(n): return n not in some)
 ui.choose(a, 136, y, 280, 34, ["Add"] + free.map(func(n): return say.call(n) if say.is_valid() else "Not " + n.trim_prefix("-") if n.begins_with("-") else n), 0, func(i):
  if i == 0: return
  if not row.has(k): row[k] = []
  row[k].append(free[i - 1])
  if then.is_valid(): then.call()
  app.maker.tale.done())
 y += 38
 for j in some.size():
  var n = some[j]
  ui.btn(a, "Not " + n.trim_prefix("-") if n.begins_with("-") else n, 4 + (j % 2) * 208, y + int(j / 2.0) * 32, 204, 28, func():
   some.erase(n)
   if then.is_valid(): then.call()
   app.maker.tale.done(), 0, "Take it off", 13)
 return y + ceili(some.size() / 2.0) * 32 + 4

# ---- the pages
static func about(app, a):
 var t = app.maker.tale
 return form(app, a, 0, t.s, ABOUT)

## The peoples in a row of their colours, to choose who is in hand.
static func folk(app, a, y):
 var ui = app.ui
 var t = app.maker.tale
 var all = ids(app)
 for j in all.size():
  var id = all[j]
  var b = ui.btn(a, "", 2 + (j % 2) * 209, y + int(j / 2.0) * 36, 206, 32, func(): t.who = id; t.city = null; t.army = null; t.done(), 3 if t.who == id else 0, "You lead them" if t.s.you == id else "")
  var dot = ui.put(b, ColorRect.new(), 8, 9, 14, 14)
  dot.color = t.colour(id)
  ui.fit(ui.txt(b, name_of(app, id) + ("   ·   you" if t.s.you == id else ""), 30, 1, 170, 29, 14, ui.PALE), 170)
 return y + ceili(all.size() / 2.0) * 36 + 6

static func peoples(app, a):
 var ui = app.ui
 var t = app.maker.tale
 var y = folk(app, a, 0)
 ui.btn(a, "Add a people", 2, y, 206, 36, func(): t.add_people(); t.done(), 1, "", 15)
 if t.me() == null: return summary(app, a, y + 48, "Each people plays like one of the rulers of the game and can have any name you like.")
 ui.btn(a, "Remove " + name_of(app, t.who), 211, y, 206, 36, func(): t.drop_people(); t.done(), 0, "Takes them and all they hold out of the scenario", 14)
 y = form(app, a, head(app, a, y + 48, name_of(app, t.who)), t.me(), PEOPLE)
 var others = ids(app).filter(func(i): return i != t.who)
 if others: y = head(app, a, y + 6, "Toward the others")
 for o in others:
  ui.fit(ui.txt(a, name_of(app, o), 4, y, 128, 34, 14, t.colour(o).lightened(0.4)), 128)
  var ways = ["peace", "war", "allied"]
  ui.choose(a, 136, y, 100, 34, ["At peace", "At war", "Allied"], ways.find(t.terms(t.who, o)), func(i): t.set_terms(t.who, o, ways[i]); t.done(), "Holds for both sides")
  var had = t.me().get("opinion", {})
  var e = line(app, a, 242, y, 58, str(int(had.get(o, 0))))
  e.tooltip_text = "What they think of them, from -100 to 100"
  e.text_changed.connect(func(v): if v.is_valid_int():
   if not t.me().has("opinion"): t.me().opinion = {}
   t.me().opinion[o] = clampi(int(v), -100, 100))
  var signed = t.pacts(t.who, o)
  ui.choose(a, 306, y, 110, 34, ["%d treaties" % signed.size() if signed.size() != 1 else "1 treaty"] + PACTS.map(func(k): return ("Signed: " if k in signed else "Sign: ") + k), 0, func(i): if i: t.set_pact(t.who, o, PACTS[i - 1], PACTS[i - 1] not in signed); t.done(), "Treaties already signed. Choose one to sign it or tear it up")
  y += 38
 return y

static func cities(app, a):
 var ui = app.ui
 var t = app.maker.tale
 var y = folk(app, a, 0)
 var tools = [["", "Select", "Click a town or troops to change them"], ["city", "Place cities", "Click open ground for the people in hand"], ["army", "Place troops", "Click a city or open ground"], ["state", "City states", "Click open ground for a city state"], ["camp", "Camps", "Click open ground for a barbarian camp"], ["hidden", "Hidden finds", "Click open ground to hide a relic or an artifact there"], ["ground", "Borders", "Paint the land of the people or city state in hand"], ["sight", "Sight", "Paint what the people in hand has found of the world"], ["work", "Build on land", "Fields, mines, roads, buildings and wonders"], ["undo", "Undo", "Takes back the last change on the map. Ctrl+Z"]]
 for j in tools.size():
  var k = tools[j][0]
  ui.btn(a, tools[j][1], 2 + (j % 3) * 139, y + int(j / 3.0) * 40, 136, 36, func():
   if k == "undo": return t.undo()
   if k == "ground" and t.city != null and (t.city.has("clan") or t.hides(t.city)): t.city = null
   t.hold = k
   t.done(), 3 if t.hold == k and k != "undo" else 0, tools[j][2], 14)
 y += ceili(tools.size() / 3.0) * 40 + 8
 if t.hold in ["ground", "sight", "work"]: return brushes(app, a, y)
 if t.hold == "army":
  var all = ["Great person"] + arms(app.sim)
  ui.txt(a, "Next to place", 4, y, 128, 34, 14, ui.TEXT)
  ui.choose(a, 136, y, 280, 34, all, maxi(0, all.find(t.kind)), func(i): t.kind = all[i])
  y += 42
 if t.city != null or t.army != null:
  if t.city != null:
   ui.btn(a, "Move", 2, y, 136, 34, func(): t.hold = "move"; t.done(), 3 if t.hold == "move" else 0, "Then click where it should stand", 14)
   if not t.city.has("clan") and not t.hides(t.city): ui.btn(a, "Paint its borders", 141, y, 136, 34, func(): t.hold = "ground"; t.done(), 0, "", 14)
  ui.btn(a, "Remove", 280, y, 136, 34, func(): t.erase(); t.done(), 0, "Takes it off the map", 14)
  y += 42
 if t.city != null and t.city.has("clan"): return form(app, a, head(app, a, y, "Barbarian camp"), t.city, CAMP)
 if t.hides(t.city): return summary(app, a, form(app, a, head(app, a, y, "Hidden find"), t.city, FIND), "Yes gives it to whoever reaches the tile first. No leaves it in the ground, for archeologists to dig up, or paleontologists if it is a fossil.")
 if t.city != null and t.city in t.s.states: return form(app, a, head(app, a, y, "City state   ·   " + str(t.city.name)), t.city, STATE)
 if t.city != null: return form(app, a, head(app, a, y, t.city.name + "   ·   " + name_of(app, t.who)), t.city, CITY)
 if t.army != null and t.army.unit == "Great person": return form(app, a, head(app, a, y, "Great person   ·   " + name_of(app, t.who)), t.army, GREAT)
 if t.army != null: return form(app, a, head(app, a, y, "Troops   ·   " + name_of(app, t.who)), t.army, UNIT)
 return summary(app, a, y, "Nothing is in hand. Click a city on the map to change it.")

## The brushes for borders, for sight and for what is built on the land.
static var shelf = 0
static func brushes(app, a, y):
 var ui = app.ui
 var t = app.maker.tale
 var m = app.maker
 var W = t.Paint.Works
 var words = {"ground": ["Give land", "Take land"], "sight": ["Found", "Unknown"], "work": ["Build", "Clear"]}[t.hold]
 for j in 2: ui.btn(a, words[j], 2 + j * 209, y, 206, 34, func(): t.give = j == 0; app.rebuild(), 3 if t.give == (j == 0) else 0, "", 15)
 y += 42
 if t.brushing():
  if m.reach < 1: m.reach = 1
  ui.txt(a, "Brush, in tiles", 4, y, 128, 34, 14, ui.TEXT)
  var all = [["1", 1], ["7", 2], ["19", 3], ["61", 5]]
  for j in 4: ui.btn(a, all[j][0], 136 + j * 71, y, 67, 34, func(): m.reach = all[j][1]; app.rebuild(), 3 if m.reach == all[j][1] else 0, "", 14)
  y += 42
 match t.hold:
  "ground":
   var key = t.hand()
   if key == "": return summary(app, a, y, "Add a people first.")
   var row = t.holder(key)
   if row.has("ground"): ui.btn(a, "Back to the usual borders", 2, y, 414, 34, func(): t.mark(); row.erase("ground"); t.done(), 0, "Forgets what was painted for %s" % row.get("name", ""), 14)
   return summary(app, a, y + (42 if row.has("ground") else 0), "You paint for %s. A city always stands on its own people's land, so its tile cannot be painted over." % row.get("name", ""))
  "sight":
   if t.me() == null: return summary(app, a, y, "Add a people first.")
   var put = func(v):
    t.mark()
    if v == null: t.me().erase("sight")
    else: t.me().sight = v
    t.done()
   ui.btn(a, "All of it", 2, y, 136, 34, func(): put.call([0, m.w.tiles.size()]), 0, "They have charts of the whole world", 14)
   ui.btn(a, "Nothing", 141, y, 136, 34, func(): put.call([]), 0, "They know only what their towns and troops can see", 14)
   ui.btn(a, "As usual", 280, y, 136, 34, func(): put.call(null), 3 if not t.me().has("sight") else 0, "What their age would know", 14)
   return summary(app, a, y + 42, "Dark tiles are unknown to %s when the game begins. Towns and troops still see what lies around them, and find more as they move." % name_of(app, t.who))
 var shelves = [["Fields and works", W.INFRA.keys().filter(func(k): return not W.INFRA[k].get("link", false))], ["Roads and lines", W.INFRA.keys().filter(func(k): return W.INFRA[k].get("link", false))], ["Buildings", W.PAIRS.keys()], ["Wonders", app.sim.WONDERS.filter(func(k): return k not in W.HEART and W.SITES.has(k))]]
 for j in 4: ui.btn(a, shelves[j][0], 2 + (j % 2) * 209, y + int(j / 2.0) * 38, 206, 34, func():
  shelf = j
  t.work = shelves[j][1][0]
  t.done(), 3 if shelf == j else 0, "", 14)
 y += 82
 var list = shelves[shelf][1]
 for j in list.size():
  var k = list[j]
  var b = ui.btn(a, "", 2 + (j % 2) * 209, y + int(j / 2.0) * 36, 206, 32, func(): t.work = k; t.done(), 3 if t.work == k else 0, W.SITES[k].get("text", "").capitalize() if W.SITES.has(k) else str(W.INFRA.get(k, {}).get("note", "")))
  ui.icon(b, app.sim.Emblems.of(k), 7, 6, 20)
  ui.fit(ui.txt(b, k, 34, 1, 168, 29, 14, ui.PALE), 168)
 return summary(app, a, y + ceili(list.size() / 2.0) * 36 + 6, "Drag to lay it." if shelf < 2 else "Click a tile. It belongs to the nearest city that holds the land, and clearing it takes it away again.")

static func kinds(app, a, y, words, table, add):
 app.ui.choose(a, 2, y, 414, 34, [words] + table.keys().map(func(k): return table[k][0]), 0, func(i): if i:
  add.call({"kind": table.keys()[i - 1]})
  app.maker.tale.done())
 return y + 42

static func goals(app, a):
 var ui = app.ui
 var t = app.maker.tale
 var list = t.s.goals
 var y = 0
 for j in list.size():
  var b = ui.btn(a, "", 2, y, 414, 34, func(): t.goal = j; app.rebuild(), 3 if t.goal == j else 0)
  ui.fit(ui.txt(b, Scenario.words(Fake.new(t.s), list[j]), 12, 2, 390, 29, 14, ui.PALE), 390)
  y += 38
 y = kinds(app, a, y + 4, "Add a goal", Scenario.GOALS, func(r):
  r.id = t.fresh_id(list.map(func(g): return g.id), "goal")
  list.append(r)
  t.goal = list.size() - 1)
 if t.goal >= list.size(): return summary(app, a, y, "The story is won when every goal that is needed is met.")
 var g = list[t.goal]
 y = head(app, a, y + 4, Scenario.GOALS[g.kind][0])
 y = form(app, a, y, g, Scenario.GOALS[g.kind][1].map(func(f): return ["until", "date", f[2]] if f[0] == "until" else f))
 y = form(app, a, y, g, GOAL.filter(func(f): return f[0] != "count" or g.kind == "hold"))
 ui.btn(a, "Remove this goal", 2, y + 6, 206, 34, func(): list.remove_at(t.goal); t.goal = 0; t.done(), 0, "", 14)
 return y + 46

static func events(app, a):
 var ui = app.ui
 var t = app.maker.tale
 var list = t.s.events
 var y = 0
 for j in list.size():
  var b = ui.btn(a, "", 2 + (j % 2) * 209, y + int(j / 2.0) * 34, 206, 30, func(): t.event = j; app.rebuild(), 3 if t.event == j else 0)
  ui.fit(ui.txt(b, list[j].id, 10, 1, 188, 27, 13, ui.PALE), 188)
 y += ceili(list.size() / 2.0) * 34 + 4
 ui.btn(a, "Add an event", 2, y, 206, 34, func():
  list.append({"id": t.fresh_id(list.map(func(e): return e.id), "event "), "when": [], "then": []})
  t.event = list.size() - 1
  t.done(), 1, "", 15)
 if t.event >= list.size(): return summary(app, a, y + 46, "An event waits until everything under When is true, and then does everything under Then.")
 var e = list[t.event]
 ui.btn(a, "Remove this event", 211, y, 206, 34, func(): list.remove_at(t.event); t.event = 0; t.done(), 0, "", 14)
 y = form(app, a, y + 46, e, EVENT)
 for part in [["when", "When", Scenario.WHEN, "Add a condition"], ["then", "Then", Scenario.THEN, "Add what happens"]]:
  y = head(app, a, y + 4, part[1])
  for j in e[part[0]].size():
   var r = e[part[0]][j]
   ui.block(a, 2, y, 412, 1, ui.LINE)
   ui.txt(a, part[2][r.kind][0], 4, y + 4, 300, 28, 15, ui.PALE)
   ui.btn(a, "Remove", 338, y + 4, 78, 28, func(): e[part[0]].remove_at(j); t.done(), 0, "", 13)
   y = form(app, a, y + 38, r, part[2][r.kind][1])
   if r.kind == "army": y = form(app, a, y, r, UNIT.slice(2))
  y = kinds(app, a, y, part[3], part[2], func(r): e[part[0]].append(r))
 return y
