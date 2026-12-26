extends RefCounted
## The governors' side of the government window beyond the home world. It is laid out as the ground's own.
const Heights = preload("res://src/ui/heavens.gd")
const Troupe = preload("res://src/cast.gd")
static var pick = 0

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var f = sim.p
 var L = sim.Legates
 var d = app.frame("Government among the stars", 1300, 740)
 Heights.offices(app, d)
 var all = L.list(f)
 var free = L.vacant(sim, f)
 ui.txt(d, "%d of %d governors   ·   an order keeps as many as it keeps laws" % [all.size(), L.seats(sim, f)] if L.seats(sim, f) else "Your first order in space will bring your first governor", 30, 78, 700, 30, 16, ui.MUTED)
 ui.btn(d, "Appoint a governor", 988, 74, 284, 36, act.bind(app, recruit.bind(app)) if free else Callable(), 1 if free else 0, "%d more can serve" % free if free else "No open office", 16)
 Heights.debug(app, d, 640, 78, [["Full experience", func(): for g in all: g.xp = 200], ["Arrive now", func(): for g in all: g.wait = 0]])
 if all.is_empty():
  ui.txt(d, "A governor makes one world, star or galaxy better at a craft: docks for a shipyard, gardens for a hungry moon, shields for a frontier. They learn the longer they serve. The peoples you meet have governors of their own to offer.", 330, 300, 640, 140, 18, ui.TEXT, false, 1, true)
  return
 pick = clampi(pick, 0, all.size() - 1)
 var body = ui.scroll(d, 28, 122, 372, 604, all.size() * 98)
 for j in all.size():
  var g = all[j]
  var b = ui.btn(body, "", 2, j * 98, 348, 90, func(): pick = j; app.rebuild(), 3 if j == pick else 0)
  Heights.bust(app, b, g.name, 6, 6, 78, 78)
  ui.fit(ui.txt(b, g.name, 94, 6, 220, 30, 19, ui.PALE, true), 220)
  ui.txt(b, "%s   ·   level %d" % [L.POOL[g.name][1], L.level(g)], 94, 34, 240, 22, 14, ui.GOLD)
  ui.fit(ui.txt(b, whereabouts(g), 94, 58, 240, 22, 14, ui.SEA if g.place else Color("ff9783")), 240)
  if L.due(g) > 0: ui.alert(b, 332, 14)
 card(app, d, all[pick])

static func recruit(app):
 var why = app.sim.Legates.recruit(app.sim, app.sim.p)
 if why == "": pick = app.sim.Legates.list(app.sim.p).size() - 1
 return why

static func whereabouts(g): return "Waiting for a place" if g.place == "" else (g.place if g.wait <= 0 else "%s   ·   in office in %d" % [g.place, g.wait])

static func card(app, d, g):
 var ui = app.ui
 var sim = app.sim
 var f = sim.p
 var L = sim.Legates
 var row = L.POOL[g.name]
 var x = 416
 var key = Troupe.of_sky(g.name)
 var edge = ui.panel(d, x, 122, 856, 244, Color.BLACK, ui.LINE, 4)
 edge.clip_contents = true
 # The governor at work, with room beside them for what they know.
 if key:
  app.stage_view(edge, 856, 244, key)
  var dim = ui.put(edge, TextureRect.new(), 380, 0, 476, 244)
  dim.texture = GradientTexture2D.new()
  dim.texture.gradient = Gradient.new()
  dim.texture.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.02, 0.07, 0.08, 0.88)])
  dim.texture.gradient.offsets = PackedFloat32Array([0.0, 0.3])
  dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
 else:
  ui.put(edge, ColorRect.new(), 0, 0, 856, 244).color = Color("16202e")
  Heights.bust(app, edge, g.name, 0, 0, 480, 244)
 var line = ui.put(edge, Panel.new(), 0, 0, 856, 244)
 var rim = StyleBoxFlat.new()
 rim.draw_center = false
 rim.border_color = ui.GOLD
 rim.set_border_width_all(2)
 rim.set_corner_radius_all(4)
 line.add_theme_stylebox_override("panel", rim)
 ui.fit(ui.txt(edge, g.name, 520, 10, 322, 42, 28, ui.PALE, true), 322)
 ui.txt(edge, "%s   ·   %s" % [row[2], row[0] if row[0] else "Human"], 520, 52, 322, 22, 13, ui.GOLD)
 var own = row[3]
 ui.txt(edge, "%s: %s when posted to a %s" % [own[2], L.words(own[1], sim.Heavens.rank(own[0])), {"planetary": "world", "stellar": "star system", "galactic": "galaxy"}[own[0]]], 520, 76, 322, 42, 13, ui.TEXT, false, 0, true)
 ui.fit(ui.txt(edge, whereabouts(g), 520, 120, 322, 22, 14, ui.SEA if g.place else Color("ff9783")), 322)
 var goal = L.LEVELS[L.level(g) - 1] if L.level(g) <= L.LEVELS.size() else 0
 ui.txt(edge, "Level %d   ·   %s" % [L.level(g), "%d of %d experience" % [g.xp, goal] if goal else "mastered"], 520, 144, 322, 24, 14, ui.GOLD)
 if goal: ui.meter(edge, 520, 170, 310, float(g.xp) / goal)
 if key: ui.txt(edge, "“" + app.Stages.line(key, "greet") + "”", 520, 188, 322, 46, 14, ui.TEXT, false, 0, true)
 var y = 378
 var size = sim.Heavens.rank(sim.Heavens.scale_of(sim, g.place)) if g.place else 1
 var offers = L.offers(sim, g)
 ui.txt(d, ("Choose a promotion" if g.traits else "Choose what %s knows best" % g.name) if offers else "Known crafts", x, y, 500, 30, 19, ui.PALE, true)
 ui.txt(d, "Goods and defense count twice at a star and three times in a galaxy", x + 356, y + 4, 500, 24, 13, ui.MUTED, false, 2)
 if offers:
  for j in offers.size():
   var t = offers[j]
   var b = ui.btn(d, "", x + j * 288, y + 34, 280, 96, act.bind(app, func(): return L.promote(sim, g, t)), 3)
   ui.icon(b, "../production/" + L.LINES[t[0]][0], 10, 10, 30, ui.PALE)
   ui.txt(b, L.row(t)[0], 48, 10, 226, 30, 17, ui.PALE, true)
   ui.txt(b, L.words(L.row(t)[1], size), 12, 44, 260, 24, 14, ui.TEXT)
   ui.txt(b, "%s   ·   step %d of 3" % [t[0], t[1] + 1], 12, 68, 260, 20, 12, ui.GOLD)
 else:
  if g.traits.is_empty(): ui.txt(d, "Their first craft comes with their first office", x, y + 40, 600, 26, 14, ui.MUTED)
  for j in g.traits.size():
   var e = ui.panel(d, x + (j % 3) * 288, y + 34 + int(j / 3) * 54, 280, 48, ui.BLUE, ui.LINE)
   ui.icon(e, "../production/" + L.LINES[g.traits[j][0]][0], 8, 9, 28, ui.GOLD)
   ui.txt(e, L.row(g.traits[j])[0], 44, 2, 230, 22, 14, ui.PALE, true)
   ui.fit(ui.txt(e, L.words(L.row(g.traits[j])[1], size), 44, 23, 230, 22, 12, ui.TEXT), 230)
 y += 148
 ui.txt(d, "Post to a place   ·   the journey, and %d turns to settle in" % L.SETTLE, x, y, 640, 28, 18, ui.PALE, true)
 var spots = sim.Heavens.places(sim, f)
 var a = ui.scroll(d, x - 2, y + 32, 860, 726 - y - 32, ceili(spots.size() / 3.0) * 48)
 if spots.is_empty(): ui.txt(a, "Nobody lives beyond the home world yet. Land settlers on another world", 4, 4, 700, 26, 14, ui.MUTED)
 for j in spots.size():
  var k = spots[j]
  var who = L.of(f, k)
  var scale = sim.Heavens.scale_of(sim, k)
  var b = ui.btn(a, "", (j % 3) * 284, int(j / 3) * 48, 278, 42, act.bind(app, func(): return L.post(sim, f, g, k)), 3 if who == g else 0, "%s   ·   loyalty %d%s" % [{"planetary": "World", "stellar": "Star system", "galactic": "Galaxy"}[scale], sim.Heavens.loyal(f, k), "\nHeld by %s, who would wait for a new post" % who.name if who and who != g else ("" if who == g else "\nIn office in %d turns" % L.journey(sim, g, k))])
  ui.fit(ui.txt(b, k, 10, 1, 150, 40, 15, ui.PALE), 150)
  ui.fit(ui.txt(b, who.name if who and who != g else "%d living there" % int(sim.Townships.people(sim, f, scale, k)), 164, 1, 104, 40, 13, ui.MUTED, false, 2), 104)
 if g.place: ui.btn(d, "Call home", 1152, y, 120, 28, act.bind(app, func(): return L.post(sim, f, g, "")), 0, "They wait at home for a new post", 13)

static func act(app, what): Heights.done(app, what.call())
