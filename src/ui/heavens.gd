extends RefCounted
## The space side of Government, Culture, Religion, Knowledge, Great People and the Museum. The same buttons open them:
## over the home world they show the ground, over a space map they show this, and a switch in the heading goes across.
const PAGES = ["Government", "Culture", "Religion", "Knowledge", "Legends", "Museum"]
const State = preload("res://src/ui/state.gd")
const Figures = preload("res://src/ui/realms.gd")
const Troupe = preload("res://src/cast.gd")
const Legates = preload("res://src/ui/legates.gd")
const ERA = {"planetary": "Planetary", "stellar": "Stellar", "galactic": "Galactic"}
static var era = 0
static var chosen = ""

static func aloft(app): return app.mode in ["solar", "galaxy", "cosmos", "surface"]
static func here(app): return app.modal in PAGES and app.sim.Heavens.open(app.sim, app.sim.p) and (app.sky_side == "space" or app.sky_side == "" and aloft(app))

## Draws the space side if that is the one to show.
static func show(app):
 if not here(app): return false
 match app.modal:
  "Government": government(app)
  "Culture": culture(app)
  "Religion": religion(app)
  "Knowledge": science(app)
  "Legends": people(app)
  "Museum": works(app)
 return true

## The switch between the two sides, in the heading of either.
static func cross(app, d, w):
 if app.modal not in PAGES or app.sim == null or not app.sim.Heavens.open(app.sim, app.sim.p): return
 var up = here(app)
 # The knowledge tree keeps its zoom beside the cross, so there the switch stands nearer the middle.
 var x = w - 510 if app.modal == "Knowledge" and not up else w - 272
 for j in 2:
  var side = ["home", "space"][j]
  var b = app.ui.btn(d, ["Home world", "Space"][j], x + j * 104, 18, 100, 34, func(): app.sky_side = side; app.rebuild(), 3 if up == (j == 1) else 0, ["What your people do on the home world", "What they do on other worlds and among the stars"][j], 14)
  if j == 1 and app.sim.Heavens.news(app.sim, app.sim.p, app.modal): app.ui.alert(b, 92, 4)

static func done(app, why, said = ""):
 if why: app.toast(why)
 else:
  app.sfx("discover")
  if said: app.toast(said)
 if aloft(app): app.redraw_realm()
 app.rebuild()

static func debug(app, d, x, y, rows):
 if not app.debug_on: return
 for j in rows.size(): app.ui.btn(d, rows[j][0], x + j * 154, y, 150, 28, func(): rows[j][1].call(); app.rebuild(), 5, "Debug", 12)

static func eras(app, d, x, y):
 for j in 3: app.ui.btn(d, ERA.values()[j] + " age", x + j * 144, y, 138, 32, func(): era = j; app.rebuild(), 3 if era == j else 0, "", 14)

static func note(ui, d, s, x, y, w, h = 24, col = null, size = 13, align = 0): return ui.txt(d, s, x, y, w, h, size, col if col else ui.TEXT, false, align, h > 26)
static func percent(n): return "%d%%" % int(n)

# ---- government

static var office = "Government"
static func offices(app, d):
 for j in 2:
  var k = ["Government", "Governors"][j]
  var b = app.ui.btn(d, k, 28 + j * 132, 18, 126, 34, func(): office = k; app.rebuild(), 3 if office == k else 0, "", 15)
  if j == 1 and app.sim.Legates.waiting(app.sim, app.sim.p): app.ui.alert(b, 116, 6)

static func government(app):
 if office == "Governors": return Legates.show(app)
 var ui = app.ui
 var sim = app.sim
 var H = sim.Heavens
 var f = sim.p
 var s = H.state(f)
 var d = app.frame("Government among the stars", 1300, 740)
 offices(app, d)
 ui.txt(d, "ORDER OF THE REALM", 28, 82, 300, 26, 14, ui.GOLD)
 var seat = ui.panel(d, 28, 112, 604, 104, ui.BLUE, ui.SEA if s.order else ui.LINE, 5, false)
 if s.order:
  var row = H.ORDERS[s.order]
  ui.icon(seat, row[4], 18, 20, 62, ui.GOLD)
  ui.txt(seat, s.order, 98, 8, 490, 36, 24, ui.PALE, true)
  note(ui, seat, H.words(row[3], false), 98, 42, 490, 26)
  note(ui, seat, "It can be changed freely" if H.reform_free(sim, f) else "Settled until turn %d. Changing sooner costs %d gold and 20 loyalty in every place" % [s.since + H.TENURE, H.reform_price(f)], 98, 68, 490, 26, ui.MUTED)
 else: ui.txt(seat, "Choose how your worlds are governed", 10, 32, 584, 40, 22, ui.PALE, true, 1)
 var keys = H.ORDERS.keys()
 for i in keys.size():
  var k = keys[i]
  var row = H.ORDERS[k]
  var why = H.order_check(sim, f, k)
  var on = s.order == k
  var b = ui.btn(d, "", 28 + i % 2 * 305, 226 + int(i / 2) * 60, 299, 55, (func(): done(app, H.set_order(sim, f, k))) if why == "" else Callable(), 3 if on else 0, "%s\n%s\n%d laws%s" % [k, H.words(row[3], false), row[2], "\n" + why if why else ""])
  if on: b.modulate = Color.WHITE
  ui.icon(b, row[4], 9, 11, 32, ui.GOLD if on else ui.PALE)
  ui.fit(ui.txt(b, k, 50, 2, 170, 26, 15, ui.PALE, true), 168)
  ui.fit(ui.txt(b, why if why and not on else H.words(row[3]), 50, 27, 242, 22, 12, ui.MUTED if why and not on else ui.TEXT), 240)
  ui.txt(b, "In force" if on else "%d law%s" % [row[2], "" if row[2] == 1 else "s"], 218, 3, 74, 24, 12, ui.SEA, false, 2)
 # Every place and how far it trusts those who rule.
 ui.txt(d, "LOYALTY OF YOUR PLACES", 28, 532, 400, 26, 14, ui.GOLD)
 var all = H.places(sim, f)
 all.sort_custom(func(a, b): return H.loyal(f, a) < H.loyal(f, b))
 var l = ui.scroll(d, 28, 560, 612, 164, maxi(40, all.size() * 30))
 if all.is_empty(): note(ui, l, "Nobody lives beyond the home world yet. Land settlers on another world.", 0, 4, 590, 26, ui.MUTED, 14)
 for i in all.size():
  var k = all[i]
  var n = H.loyal(f, k)
  var why = H.loyalty(sim, f, k)
  var move = why.reduce(func(a, e): return a + e[1], 0.0)
  var r = ui.btn(l, "", 0, i * 30, 590, 27, go.bind(app, k), 0, "\n".join(why.map(func(e): return "%+.1f   %s" % [e[1], e[0]])))
  ui.fit(ui.txt(r, k, 8, 1, 180, 24, 14, ui.PALE), 178)
  ui.meter(r, 200, 12, 220, n / 100.0, Color("ff8a70") if n < H.UNREST else (Color("f0cd4a") if n < 50 else Color("5fcf74")))
  ui.txt(r, "%d   ·   %+.1f a turn%s" % [n, move, "   ·   on strike" if n < H.UNREST else ""], 430, 1, 152, 24, 12, ui.TEXT, false, 2)
 ui.block(d, 650, 84, 1, 640, Color(ui.LINE, 0.7))
 var slots = H.slots(f)
 ui.txt(d, "LAWS   ·   %d OF %d IN FORCE" % [s.laws.size(), slots], 668, 82, 400, 26, 14, ui.GOLD)
 for j in 5:
  var x = 668 + j * 121
  if j < s.laws.size():
   var k = s.laws.keys()[j]
   var b = State.card(app, d, x, 112, 113, 150, H.LAWS[k][3], k, H.words(H.LAWS[k][2]), 1, func(): done(app, H.law(sim, f, k)))
   b.tooltip_text = "Click to repeal" + ("" if sim.turn - s.laws[k] >= H.TERM or s.laws[k] == sim.turn else ". Costs %d gold before turn %d" % [H.REPEAL, s.laws[k] + H.TERM])
  else:
   var e = State.card(app, d, x, 112, 113, 150, "" if j < slots else "Lock", "Empty slot" if j < slots else "Locked", "Drop a law here" if j < slots else "More with other orders", 3, Callable())
   if j < slots: ui.welcome(e, func(what): return what is Array and what[0] == "law", func(what): done(app, H.law(sim, f, what[1])))
 ui.rule(d, 668, 274, 606)
 ui.txt(d, "AVAILABLE LAWS   ·   DRAG INTO A SLOT, OR CLICK", 668, 280, 600, 26, 14, ui.GOLD)
 var free = H.LAWS.keys().filter(func(k): return not s.laws.has(k))
 for j in free.size():
  var k = free[j]
  var why = H.law_check(sim, f, k)
  var known = sim.has(H.LAWS[k][1], f)
  var b = State.card(app, d, 668 + j % 5 * 121, 310 + int(j / 5) * 138, 113, 132, H.LAWS[k][3], k, H.words(H.LAWS[k][2]) if known else H.LAWS[k][1], 0 if known else 2, (func(): done(app, H.law(sim, f, k))) if why == "" else Callable())
  if why == "": ui.carry(b, ["law", k], k)
  else: b.tooltip_text = "%s\n%s\n%s" % [k, H.words(H.LAWS[k][2], false), why]

static func go(app, place):
 app.close()
 match app.sim.Heavens.scale_of(app.sim, place):
  "galactic": app.open_cosmos()
  "stellar": app.open_galaxy()
  _:
   if app.sim.sky_of(place).own: app.open_solar()
   else:
    app.open_galaxy()
    place = app.sim.star_of(place)
 app.pick_place(place)

# ---- culture

static func culture(app):
 var ui = app.ui
 var sim = app.sim
 var H = sim.Heavens
 var f = sim.p
 var s = H.state(f)
 var d = app.frame("Culture among the stars", 1240, 720)
 ui.txt(d, "WAYS OF LIFE   ·   ONE FOR EACH AGE IN SPACE", 28, 82, 600, 26, 14, ui.GOLD)
 ui.txt(d, "%d culture a turn from beyond the home world" % H.yields(sim, f, "cult"), 700, 82, 512, 26, 16, ui.GOLD, false, 2)
 for i in 3:
  var age = H.AGES[i]
  var held = s.ways.get(age, "")
  var ready = sim.Realms.open(sim, f, age)
  var y = 114 + i * 104
  ui.txt(d, ERA[age].to_upper(), 28, y + 34, 100, 26, 13, ui.SEA if ready else ui.MUTED)
  var keys = H.WAYS.keys()
  for j in keys.size():
   var k = keys[j]
   var row = H.WAYS[k]
   var why = H.way_check(sim, f, age, k)
   var on = held == k
   var b = ui.btn(d, "", 128 + j * 181, y, 175, 98, (func(): done(app, H.adopt(sim, f, age, k))) if why == "" else Callable(), 3 if on else 0, "%s\n%s\nEarned by %s" % [row[1][i], H.words(row[2], false, i + 1), row[0]] + ("" if on or why == "" else "\n" + why))
   if on: b.modulate = Color.WHITE
   ui.icon(b, row[3], 8, 8, 26, ui.GOLD if on or why == "" else ui.MUTED)
   ui.txt(b, k, 42, 6, 126, 28, 12, ui.GOLD)
   note(ui, b, row[1][i], 8, 34, 160, 34, ui.PALE, 13)
   ui.fit(note(ui, b, H.words(row[2], true, i + 1), 8, 70, 160, 22, ui.SEA if on else ui.TEXT, 12), 158)
 ui.rule(d, 28, 430, 1184)
 ui.txt(d, "PEOPLES WHO HEAR OF YOU", 28, 438, 500, 26, 14, ui.GOLD)
 note(ui, d, "At 100 influence, and relations of +20, a people may join yours of its own will.", 420, 438, 792, 26, ui.MUTED, 13, 2)
 var c = sim.ties.contacts(f)
 var a = ui.scroll(d, 28, 468, 1184, 236, maxi(60, ceili(c.size() / 2.0) * 66))
 if c.is_empty(): note(ui, a, "You have met nobody yet. Survey star systems with warp probes.", 0, 10, 1160, 30, ui.MUTED, 15, 1)
 var n = 0
 for name in c:
  var q = sim.galaxy.polity(name)
  var r = ui.panel(a, n % 2 * 586, int(n / 2) * 66, 578, 60, ui.BLUE, ui.LINE, 4, false)
  ui.fit(ui.txt(r, name, 12, 3, 200, 26, 16, Color(q.color) if q else ui.PALE, true), 198)
  note(ui, r, "Relations %+d%s" % [c[name].rel, "   ·   %s Age" % sim.AGES[sim.Aliens.age(sim, q)] if q else ""], 12, 30, 220, 24, ui.MUTED, 12)
  ui.meter(r, 236, 20, 180, s.sway.get(name, 0.0) / 100.0, ui.GOLD)
  note(ui, r, "%d influence   ·   %+.1f a turn" % [s.sway.get(name, 0.0), H.pull(sim, f, name)], 236, 30, 190, 24, ui.TEXT, 12)
  var why = H.invite_check(sim, f, name)
  ui.btn(r, "Welcome them", 438, 14, 128, 32, (func(): done(app, H.invite(sim, f, name))) if why == "" else Callable(), 1 if why == "" else 0, why if why else "They and their home star become yours", 13)
  n += 1
 debug(app, d, 28, 24, [["+50 influence", func(): for k in c: s.sway[k] = minf(100.0, s.sway.get(k, 0.0) + 50.0); c[k].rel = maxi(c[k].rel, 25)]])

# ---- faith

static func religion(app):
 var ui = app.ui
 var sim = app.sim
 var H = sim.Heavens
 var f = sim.p
 var s = H.state(f)
 var d = app.frame("Faith among the stars", 1240, 720)
 var who = H.voice(sim, f)
 var lead = ("%s   ·   holy world: %s" % [f.faith, s.holy if s.holy else "none until a prophet of the stars speaks"]) if f.faith else "Your people keep no faith. A prophet of the stars, or one on the ground, can found one."
 ui.txt(d, lead, 28, 80, 1184, 32, 18, ui.PALE, true)
 for t in 3:
  var y = 118 + t * 100
  ui.txt(d, "CREED %d" % (t + 1), 28, y + 30, 90, 26, 13, ui.GOLD if t < s.creeds.size() else ui.MUTED)
  var row = H.CREEDS.keys().filter(func(k): return H.CREEDS[k][0] == t + 1)
  for j in row.size():
   var k = row[j]
   var on = k in s.creeds
   var can = who != "" and f.faith != "" and k in H.offered(f)
   var b = ui.btn(d, "", 118 + j * 219, y, 212, 93, (func(): done(app, H.act(sim, f, who, k))) if can else Callable(), 3 if on else 0, "%s\n%s" % [k, H.words(H.CREEDS[k][1], false)] + ("" if on else ("\n%s will teach this" % who if can else "\nA prophet of the stars adds a creed, standing on another world")))
   if on: b.modulate = Color.WHITE
   ui.icon(b, H.CREEDS[k][2], 10, 10, 30, ui.GOLD if on or can else ui.MUTED)
   note(ui, b, k, 48, 6, 158, 40, ui.PALE, 14)
   note(ui, b, H.words(H.CREEDS[k][1]), 10, 50, 194, 38, ui.SEA if on else ui.TEXT, 12)
 note(ui, d, "%s is ready to speak. Choose a creed." % who if who and f.faith else "Creeds count in places where at least half of the people keep your faith.", 28, 418, 1184, 24, ui.SEA if who else ui.MUTED, 14, 1)
 if who and not f.faith: ui.btn(d, "Let %s found a faith" % who, 470, 416, 300, 32, func(): done(app, H.act(sim, f, who)), 1, "", 15)
 ui.rule(d, 28, 452, 1184)
 ui.txt(d, "YOUR PLACES", 28, 460, 300, 26, 14, ui.GOLD)
 var all = H.places(sim, f)
 var a = ui.scroll(d, 28, 490, 584, 214, maxi(40, all.size() * 32))
 if all.is_empty(): note(ui, a, "Nobody lives beyond the home world yet.", 0, 6, 560, 26, ui.MUTED, 14)
 for i in all.size():
  var k = all[i]
  var n = s.souls.get(k, 0.0)
  var r = ui.btn(a, "", 0, i * 32, 562, 28, go.bind(app, k), 0, "Go there. An orbital sanctum, a star cathedral or a prophet who lives there spreads the faith faster")
  ui.fit(ui.txt(r, k + ("   ·   holy world" if k == s.holy else ""), 8, 2, 210, 24, 14, ui.PALE), 208)
  ui.meter(r, 226, 13, 170, n / 100.0, ui.GOLD if n >= 50 else ui.SEA)
  ui.txt(r, "%s   ·   %+.1f a turn" % [percent(n), H.preaching(sim, f, k)], 404, 2, 150, 24, 12, ui.TEXT, false, 2)
 ui.txt(d, "ALIEN PEOPLES", 628, 460, 300, 26, 14, ui.GOLD)
 if H.pilgrims(f): note(ui, d, "Pilgrims bring %d gold a turn" % H.pilgrims(f), 900, 460, 312, 26, ui.SEA, 13, 2)
 var c = sim.ties.contacts(f)
 var b = ui.scroll(d, 628, 490, 584, 214, maxi(40, c.size() * 38))
 if c.is_empty(): note(ui, b, "You have met nobody yet.", 0, 6, 560, 26, ui.MUTED, 14)
 var i = 0
 for name in c:
  var n = s.flock.get(name, 0.0)
  var r = ui.panel(b, 0, i * 38, 562, 34, ui.BLUE, ui.LINE, 4, false)
  ui.fit(ui.txt(r, name, 10, 4, 170, 26, 14, ui.PALE), 168)
  ui.meter(r, 186, 15, 130, n / 100.0, ui.GOLD if n >= 60 else ui.SEA)
  ui.txt(r, percent(n), 322, 4, 50, 26, 13, ui.TEXT)
  var why = H.mission_check(sim, f, name)
  ui.btn(r, "Send missionaries   ·   %d gold" % H.MISSION, 378, 3, 178, 28, (func(): done(app, H.mission(sim, f, name), "Missionaries set out for the " + name)) if why == "" else Callable(), 0, why if why else "At 60% they send pilgrims to your holy world, and like you better", 12)
  i += 1

# ---- science

static func science(app):
 var ui = app.ui
 var sim = app.sim
 var H = sim.Heavens
 var f = sim.p
 var s = H.state(f)
 var d = app.frame("Great questions", 1240, 700)
 var pace = H.insight(sim, f)
 var head = ui.panel(d, 28, 84, 1184, 84, ui.BLUE, ui.SEA if s.study else ui.LINE, 5, false)
 if s.study:
  var row = H.QUESTIONS[s.study]
  var got = s.progress.get(s.study, 0.0)
  ui.icon(head, row[6], 16, 16, 50, ui.GOLD)
  ui.txt(head, s.study, 84, 6, 600, 34, 22, ui.PALE, true)
  ui.txt(head, "%d of %d   ·   %d turns" % [got, row[3], maxi(1, ceili((row[3] - got) / maxf(0.1, pace)))], 800, 8, 366, 30, 16, ui.SEA, false, 2)
  ui.meter(head, 84, 46, 1082, got / row[3], ui.GOLD)
  note(ui, head, "%d insight a turn, from science made beyond the home world. It takes nothing from the knowledge tree." % pace, 84, 54, 1082, 24, ui.MUTED)
 else: ui.txt(head, "Choose a question for the minds you have in space   ·   %d insight a turn" % pace, 10, 22, 1164, 40, 20, ui.PALE, true, 1)
 var keys = H.QUESTIONS.keys()
 for i in 3:
  ui.txt(d, ERA[H.AGES[i]].to_upper(), 28, 184 + i * 168, 200, 24, 13, ui.GOLD)
  for j in 4:
   var k = keys[i * 4 + j]
   var row = H.QUESTIONS[k]
   var why = H.question_check(sim, f, k)
   var got = k in s.done
   var on = s.study == k
   var b = ui.btn(d, "", 28 + j * 298, 210 + i * 168, 290, 134, (func(): done(app, H.ask(sim, f, k))) if why == "" and not on else Callable(), 3 if on or got else 0, "%s\n%s" % [row[5], H.words(row[4], false)] + ("\n" + why if why else ""))
   if on or got: b.modulate = Color.WHITE
   ui.icon(b, row[6], 12, 12, 34, ui.GOLD if got or on or why == "" else ui.MUTED)
   note(ui, b, k, 56, 8, 226, 42, ui.PALE, 16)
   note(ui, b, row[5], 12, 50, 268, 34, ui.TEXT, 12)
   ui.fit(note(ui, b, H.words(row[4]), 12, 84, 268, 22, ui.SEA, 12), 266)
   ui.fit(ui.txt(b, "Answered" if got else ("In hand" if on else (why if why else "%d insight" % row[3])), 12, 106, 268, 22, 12, ui.GOLD if got or on else (Color("ff9783") if why else ui.MUTED)), 266)
   if s.progress.has(k): ui.meter(b, 12, 127, 266, s.progress[k] / row[3], ui.GOLD)
 debug(app, d, 28, 24, [["Answer it now", func(): if s.study: s.progress[s.study] = 99999.0; H.inquire(sim, f)]])

# ---- great people

## Anyone met among the stars, great or governing: a photograph of a human, a live figure of an alien.
static func bust(app, b, k, x, y, w, h):
 var kin = app.sim.Heavens.PEOPLE[k][2] if app.sim.Heavens.PEOPLE.has(k) else app.sim.Legates.POOL[k][0]
 if kin == "":
  var face = app.ui.put(b, TextureRect.new(), x, y, w, h)
  face.texture = load(Troupe.portrait(Troupe.of_sky(k)))
  face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
  return
 var sp = app.sim.Aliens.species(app.sim, {"name": k})
 sp.base = kin
 Figures.portrait(app.ui, b, x, y, w, h, app.sim.Aliens.figure(sp))

## Their own scene across the whole screen, as with the great people of the ground.
static func meet(app, k):
 app.visiting = k
 app.open("Person")
static func welcome(app, k):
 app.sim.Heavens.claim(app.sim, app.sim.p, k)
 app.sfx("discover")
 meet(app, k)

static func people(app):
 var ui = app.ui
 var sim = app.sim
 var H = sim.Heavens
 var f = sim.p
 var s = H.state(f)
 var d = app.frame("Great people of the stars", 1240, 740)
 tabs(app, d)
 eras(app, d, 400, 84)
 note(ui, d, "Each asks for three deeds. Whoever finishes them first may keep them.", 840, 84, 372, 34, ui.MUTED, 12, 2)
 var keys = H.PEOPLE.keys().filter(func(k): return H.PEOPLE[k][1] == H.AGES[era])
 for i in keys.size():
  var k = keys[i]
  var row = H.PEOPLE[k]
  var mine = s.people.has(k)
  var waits = k in s.claims
  var who = H.keeper(sim, k)
  var b = ui.panel(d, 28 + i % 5 * 239, 126 + int(i / 5) * 304, 232, 298, ui.BLUE, ui.GOLD if mine or waits else ui.LINE, 4)
  bust(app, b, k, 6, 6, 76, 92)
  var face = ui.btn(b, "", 6, 6, 76, 92, meet.bind(app, k), 0, "Meet " + k)
  face.self_modulate.a = 0.0
  note(ui, b, k, 88, 4, 140, 42, ui.PALE, 15)
  note(ui, b, "%s   ·   %s" % [row[0], row[2] if row[2] else "Human"], 88, 46, 140, 22, ui.GOLD, 12)
  note(ui, b, row[4], 88, 66, 140, 36, ui.MUTED, 10)
  var gives = {H.KINDS[row[0]][0]: H.KINDS[row[0]][1] * H.rank(row[1])}
  var lives = "+%d defense" % (60 * gives.guard) if gives.has("guard") else ("+%d%% faith a turn" % gives.preach if gives.has("preach") else H.words(gives))
  note(ui, b, "Where they live:  " + lives, 8, 100, 218, 20, ui.SEA, 11)
  note(ui, b, "When they act:  " + H.KINDS[row[0]][2], 8, 120, 218, 32, ui.TEXT, 11)
  if mine:
   var e = s.people[k]
   note(ui, b, "Bound for %s, %d turns" % [e.to, maxi(1, e.due - sim.turn)] if e.to else "At " + e.at, 8, 156, 218, 24, ui.PALE, 13)
   var ways = H.journeys(sim, f, k)
   if e.to == "" and ways: ui.choose(b, 8, 182, 216, 30, ["Send them to..."] + ways.map(func(w): return "%s   (%d turns)" % [w, sim.Realms.haul(sim, e.at, w)]), 0, func(n): if n > 0: done(app, H.travel(sim, f, k, ways[n - 1])))
   var why = H.act_check(sim, f, k)
   # A prophet's creed is chosen in the window of the faith.
   var go_ = (func(): app.open("Religion")) if row[0] == "Prophet" and f.faith else (func(): done(app, H.act(sim, f, k)))
   ui.btn(b, "Choose a creed" if row[0] == "Prophet" and f.faith else "Act now", 8, 218, 216, 34, go_ if why == "" else Callable(), 1 if why == "" else 0, why, 14)
   note(ui, b, why, 8, 254, 218, 40, Color("ff9783"), 11)
  elif waits:
   note(ui, b, "Would join your people", 8, 164, 218, 26, ui.GOLD, 14, 1)
   ui.btn(b, "Welcome them", 8, 200, 216, 36, welcome.bind(app, k), 1, "", 14)
   ui.btn(b, "Let them go   ·   +%d gold" % H.pass_gift(k), 8, 242, 216, 32, func(): H.pass_on(sim, f, k); app.rebuild(), 0, "Any other people may earn them then", 13)
  elif who >= 0 or k in s.passed: note(ui, b, "Served your people" if who == f.id else ("Let go" if who < 0 else "Lives among " + sim.label(who)), 8, 190, 218, 26, ui.MUTED, 14, 1)
  else:
   var got = H.deeds(f, k)
   for j in 3:
    var code = row[3][j]
    var have = mini(H.measure(sim, f, code), H.goal(code))
    note(ui, b, ("✓  " if got[j] else "·   ") + H.deed_words(code), 8, 158 + j * 42, 218, 22, ui.SEA if got[j] else ui.TEXT, 12)
    ui.meter(b, 8, 182 + j * 42, 216, 1.0 if got[j] else float(have) / H.goal(code), ui.SEA if got[j] else ui.GOLD)
 debug(app, d, 28, 24, [["All of this age", func(): for k in keys: if H.keeper(sim, k) < 0: s.claims.append(k)]])

static func tabs(app, d):
 app.ui.btn(d, "People", 28, 84, 110, 32, app.open.bind("Legends"), 3 if app.modal == "Legends" else 0, "", 14)
 app.ui.btn(d, "Great works", 142, 84, 110, 32, app.open.bind("Museum"), 3 if app.modal == "Museum" else 0, "", 14)

# ---- great works

static func works(app):
 var ui = app.ui
 var sim = app.sim
 var H = sim.Heavens
 var f = sim.p
 var s = H.state(f)
 var d = app.frame("Great works of the stars", 1240, 740)
 tabs(app, d)
 var spots = H.seats(sim, f).filter(func(k): return H.room(sim, f, k) > 0)
 var space = spots.reduce(func(n, k): return n + H.room(sim, f, k), 0)
 note(ui, d, "%d works kept, room for %d. Explorers find something left by others for every %d places surveyed: %d so far." % [s.works.size(), space, H.FIND_EVERY, H.surveyed(f)], 270, 84, 942, 32, ui.MUTED, 14, 2)
 var keys = s.works.keys() + H.WORKS.keys().filter(func(w): return not s.works.has(w))
 var a = ui.scroll(d, 28, 126, 1200, 598, ceili(keys.size() / 4.0) * 306)
 app.keep_scroll(a)
 for i in keys.size():
  var w = keys[i]
  var mine = s.works.has(w)
  var b = ui.panel(a, i % 4 * 296, int(i / 4) * 306, 288, 298, ui.BLUE, ui.GOLD if mine else ui.LINE, 4, false)
  if mine: picture(ui, b, w, H.work_kind(w), 6, 6, 276, 130)
  else:
   ui.block(b, 6, 6, 276, 130, Color("0b1420"))
   ui.icon(b, "Lock", 126, 50, 36, ui.MUTED)
  ui.fit(ui.txt(b, w, 10, 138, 268, 28, 16, ui.PALE if mine else ui.MUTED, true), 266)
  note(ui, b, "%s   ·   %s" % [H.work_kind(w), H.WORKS[w][0] if H.WORKS.has(w) else "found " + H.FINDS[w][0]], 10, 164, 268, 20, ui.GOLD, 11)
  note(ui, b, H.work_words(w), 10, 184, 268, 36, ui.TEXT, 12)
  note(ui, b, H.work_gift(w), 10, 220, 268, 22, ui.SEA, 12)
  if not mine:
   note(ui, b, "Not made yet", 10, 254, 268, 26, ui.MUTED, 13, 1)
   continue
  var free = spots.filter(func(k): return k == s.works[w] or H.house_check(sim, f, w, k) == "")
  if free.is_empty(): note(ui, b, "In storage. Raise a gallery of worlds or a star theater to show it", 10, 248, 268, 40, Color("ff9783"), 12)
  else: ui.choose(b, 10, 252, 268, 32, (["In storage"] if s.works[w] == "" else []) + free, 0 if s.works[w] == "" else free.find(s.works[w]), func(n): var k = n - int(s.works[w] == ""); if k >= 0: H.house(sim, f, w, free[k]); app.rebuild(), "Where it is kept")

## Every work has a picture of its own, painted from its name.
static func picture(ui, parent, w, kind, x, y, wide, tall):
 var c = ui.put(parent, Control.new(), x, y, wide, tall)
 c.clip_contents = true
 c.mouse_filter = Control.MOUSE_FILTER_IGNORE
 c.draw.connect(func(): paint(c, w, kind, wide, tall))

static func paint(c, w, kind, wide, tall):
 var r = RandomNumberGenerator.new()
 r.seed = hash(w)
 var hue = r.randf()
 var dark = Color.from_hsv(hue, 0.6, 0.13)
 var glow = Color.from_hsv(fposmod(hue + 0.08, 1.0), 0.55, 0.5)
 var spark = Color.from_hsv(fposmod(hue + r.randf_range(0.4, 0.6), 1.0), 0.5, 1.0)
 c.draw_polygon([Vector2.ZERO, Vector2(wide, 0), Vector2(wide, tall), Vector2(0, tall)], [dark, dark, glow, glow.darkened(0.35)])
 for k in 60: c.draw_circle(Vector2(r.randf() * wide, r.randf() * tall), r.randf_range(0.4, 1.3), Color(1, 1, 1, r.randf_range(0.2, 0.8)))
 var mid = Vector2(wide * r.randf_range(0.35, 0.65), tall * r.randf_range(0.4, 0.55))
 match kind:
  "Painting":
   for k in range(9, 0, -1): c.draw_circle(mid, k * 5.0, Color(spark, 0.05 + 0.02 * (9 - k)))
   c.draw_circle(mid, 14, spark)
   for k in 4:
    var line = PackedVector2Array()
    var h = tall * (0.62 + 0.11 * k)
    var a = r.randf() * TAU
    for j in 25: line.append(Vector2(wide * j / 24.0, minf(tall - 1.0, h + sin(a + j * 0.5) * 6.0 + sin(a * 3.0 + j * 1.3) * 3.0)))
    line.append(Vector2(wide, tall))
    line.append(Vector2(0, tall))
    c.draw_colored_polygon(line, glow.lerp(dark, 0.3 + 0.2 * k))
  "Music":
   for k in 7:
    var line = PackedVector2Array()
    var a = r.randf() * TAU
    var e = r.randf_range(0.1, 0.34)
    for j in 60: line.append(Vector2(wide * j / 59.0, tall * 0.5 + sin(a + j * e) * tall * 0.36 * sin(PI * j / 59.0)))
    c.draw_polyline(line, Color(spark if k % 2 else glow.lightened(0.5), 0.75), 1.6, true)
  "Writing":
   # A script that nobody can read, in rows.
   for row in 5: for j in 15:
    var p = Vector2(22 + j * (wide - 44) / 14.0, 20 + row * (tall - 34) / 4.0)
    var a = r.randf() * TAU
    if r.randf() < 0.18: continue
    c.draw_arc(p, 5.5, a, a + r.randf_range(1.5, 5.0), 10, spark, 1.6, true)
    if r.randf() < 0.6: c.draw_line(p - Vector2.from_angle(a) * 6.0, p + Vector2.from_angle(a) * 3.0, spark, 1.4, true)
  _:
   var n = r.randi_range(5, 9)
   for k in 4:
    var line = PackedVector2Array()
    for j in n + 1: line.append(mid + Vector2.from_angle(TAU * j / n + k * 0.35) * (tall * (0.42 - 0.09 * k)))
    c.draw_polyline(line, spark.lerp(glow, k * 0.22), 2.2, true)
   c.draw_circle(mid, 5, Color.WHITE)
