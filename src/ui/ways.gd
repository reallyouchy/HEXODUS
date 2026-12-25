extends RefCounted
## Your way of life: what everything you hold adds up to. Twelve ways, the paths where two of them meet, and every bonus with its source.
const KINDS = {"CIVS": "Your ruler", "WAYS": "Ways of life", "PAIRS": "Named paths", "GOVS": "Government", "POLICIES": "Policies", "TRADS": "Traditions", "BELIEFS": "Beliefs", "STATES": "City states", "RESOLUTIONS": "Resolutions", "SKY": "Omens", "PEOPLE": "Great people", "GOVERNORS": "Governors", "WONDERS": "Wonders", "NATURALS": "Natural wonders", "WORKS": "Works, relics and finds", "BUILD": "Buildings", "INFRA": "Improvements", "TECHS": "Discoveries"}
const TABS = ["Twelve ways", "Named paths", "All your bonuses"]

static func window(app):
 var ui = app.ui
 var sim = app.sim
 var G = sim.Gifts
 var d = app.frame("Way of Life", 1340, 750)
 for i in 3: ui.btn(d, TABS[i], 20 + i * 156, 20, 150, 38, turn_to.bind(app, i), 3 if app.ways_tab == i else 0, "", 14)
 if app.ways_tab == 0: _ways(app, d, G)
 elif app.ways_tab == 1: _paths(app, d, G)
 else: _all(app, d, G)

static func turn_to(app, i):
 app.ways_tab = i
 app.rebuild()

static func _ways(app, d, G):
 var ui = app.ui
 ui.txt(d, "Whatever you gather leans to one or two ways: your ruler, wonders, beliefs, buildings, works, friends. Enough of one kind opens its gifts.", 30, 76, 1280, 26, 16, ui.TEXT, false, 1)
 var list = G.ways(app.sim, app.sim.p)
 for i in list.size():
  var name = list[i][0]
  var row = G.WAYS[name]
  var ink = Color(row[0])
  var c = ui.panel(d, 26 + (i % 4) * 323, 110 + int(i / 4) * 208, 316, 200, Color(ink.darkened(0.78), 0.92), Color(ink, 0.9 if list[i][2] else 0.35), 6)
  ui.txt(c, name, 14, 6, 150, 32, 23, ink.lightened(0.35), true)
  ui.txt(c, "%.0f" % floorf(list[i][1]), 246, 8, 56, 28, 20, ui.GOLD if list[i][2] else ui.MUTED, true, 2)
  ui.txt(c, row[1], 14, 36, 290, 20, 12, ui.MUTED)
  ui.meter(c, 14, 61, 288, clampf(list[i][1] / G.TIERS[2], 0.0, 1.0), ink)
  for j in 3:
   var on = list[i][2] > j
   if j < 2: ui.block(c, 14 + 288.0 * G.TIERS[j] / G.TIERS[2], 57, 2, 14, ui.PALE)
   var line = ui.txt(c, "%d   %s: %s" % [G.TIERS[j], G.title(row[2 + j]), G.say(row[2 + j])], 14, 74 + j * 37, 292, 36 if j < 2 else 50, 11, ui.PALE if on else Color(ui.MUTED, 0.75), false, 0, true)
   line.vertical_alignment = VERTICAL_ALIGNMENT_TOP

static func _paths(app, d, G):
 var ui = app.ui
 var lean = G.whole(app.sim, app.sim.p).lean
 ui.txt(d, "Walk two ways to their second step, %d points in each, and the path between them opens." % G.TIERS[1], 30, 76, 1280, 26, 16, ui.TEXT, false, 1)
 var keys = G.Data.PAIRS.keys()
 var score = func(k): return minf(lean.get(k.get_slice("+", 0), 0.0), 10.0) + minf(lean.get(k.get_slice("+", 1), 0.0), 10.0)
 keys.sort_custom(func(a, b): return score.call(a) > score.call(b))
 var a = ui.scroll(d, 26, 112, 1290, 616, ceili(keys.size() / 3.0) * 96)
 for i in keys.size():
  var two = keys[i].split("+")
  var on = score.call(keys[i]) >= 20.0
  var c = ui.panel(a, (i % 3) * 424, int(i / 3) * 96, 416, 90, Color("2f918ad0") if on else ui.BLUE, ui.SEA if on else ui.LINE)
  ui.txt(c, G.title(G.Data.PAIRS[keys[i]]), 12, 4, 230, 26, 17, ui.PALE, true)
  ui.txt(c, "%s %d   ·   %s %d" % [two[0], int(lean.get(two[0], 0.0)), two[1], int(lean.get(two[1], 0.0))], 216, 7, 190, 22, 13, ui.GOLD, false, 2)
  ui.txt(c, G.say(G.Data.PAIRS[keys[i]]), 12, 33, 392, 52, 13, ui.TEXT if on else ui.MUTED, false, 0, true).vertical_alignment = VERTICAL_ALIGNMENT_TOP

static func _all(app, d, G):
 var ui = app.ui
 var rows = G.rows(app.sim, app.sim.p)
 var by = {}
 for r in rows:
  if not by.has(r[3]): by[r[3]] = []
  by[r[3]].append(r)
 var n = 0
 for k in by: n += 1 + by[k].size()
 ui.txt(d, "%d bonuses at work. City bonuses count where they stand unless they say otherwise." % rows.size(), 30, 76, 1280, 26, 16, ui.TEXT, false, 1)
 var tall = 0
 var plan = []
 for k in KINDS:
  if not by.has(k): continue
  plan.append([tall, KINDS[k], "", true])
  tall += 34
  for r in by[k]:
   var text = ". ".join(r[0].says)
   var h = 24 + 18 * int(text.length() / 128.0)
   plan.append([tall, r[2] + (", " + r[1].name if r[1] else ""), text, false, h])
   tall += h + 4
 var a = ui.scroll(d, 26, 110, 1290, 620, tall)
 for e in plan:
  if e[3]: ui.txt(a, e[1].to_upper(), 4, e[0] + 8, 500, 24, 14, ui.GOLD, true)
  else:
   ui.fit(ui.txt(a, e[1], 12, e[0], 290, 22, 14, ui.PALE), 288)
   ui.txt(a, e[2], 312, e[0], 940, e[4], 14, ui.TEXT, false, 0, true).vertical_alignment = VERTICAL_ALIGNMENT_TOP
