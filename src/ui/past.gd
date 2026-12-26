extends RefCounted
## What came out of the ground, and what is still in it.

## A find on the table: what it is, whose it was, and the four things that can be done with it.
static func find(app):
 var sim = app.sim
 var ui = app.ui
 var S = sim.Strata
 var list = S.pending(sim.p)
 if list.is_empty():
  app.close.call_deferred()
  return
 var e = list[0]
 var T = sim.Treasures
 var d = app.frame(e.name, 1100, 640)
 var pic = ui.put(d, TextureRect.new(), 34, 90, 250, 250, false)
 pic.texture = load(T.shown(e.name))
 pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 ui.txt(d, "%s   ·   %s" % [T.maker(e.name), T.dated(e.name)], 310, 92, 756, 30, 18, ui.SEA)
 ui.txt(d, T.about(e.name), 310, 126, 756, 74, 17, ui.TEXT, false, 0, true)
 var l = e.layer
 ui.txt(d, "THE LAYER", 310, 210, 300, 22, 13, ui.GOLD)
 ui.txt(d, "%s   ·   %s age   ·   %s" % [l.what, sim.AGES[l.age], l.how], 310, 232, 756, 26, 16, ui.PALE)
 var more = S.deep(sim, e.at) if e.at >= 0 else S.sky(sim, e.place).size()
 ui.txt(d, "%d more layer%s below" % [more, "" if more == 1 else "s"] if more else "Nothing lies deeper", 310, 260, 756, 24, 14, ui.MUTED)
 ui.txt(d, "On show it gives " + T.gives(e.name), 310, 296, 756, 40, 15, ui.SEA, false, 0, true)
 var j = 0
 for k in S.CHOICES:
  var no = S.why_not(sim, sim.p, e, k)
  var card = ui.panel(d, 34 + j * 260, 356, 250, 262, ui.BLUE, ui.LINE)
  ui.icon(card, S.CHOICES[k][1], 101, 12, 48, ui.GOLD if not no else ui.MUTED)
  ui.txt(card, S.CHOICES[k][0], 8, 66, 234, 32, 19, ui.PALE, true, 1)
  ui.txt(card, no if no else S.words(sim, sim.p, e, k), 14, 98, 222, 106, 14, ui.MUTED if no else ui.TEXT, false, 1, true)
  ui.btn(card, "Choose", 45, 212, 160, 38, app.decide_find.bind(e, k) if not no else Callable(), 1 if j == 0 else 0, no)
  j += 1

## The long memory: what each age is remembered for, and every place worth a dig.
static func show(app):
 var sim = app.sim
 var ui = app.ui
 var S = sim.Strata
 var p = sim.p
 var d = app.frame("What the Past Left", 1100, 700)
 ui.btn(d, "People", 34, 84, 96, 34, app.open.bind("Legends"), 0, "Great people", 15)
 ui.btn(d, "Museum", 134, 84, 96, 34, app.open.bind("Museum"), 0, "Every great work, relic and artifact you hold", 15)
 ui.btn(d, "Past", 234, 84, 96, 34, func(): pass, 3, "", 15)
 ui.txt(d, "WHAT YOUR AGES ARE REMEMBERED FOR", 34, 132, 480, 24, 13, ui.GOLD)
 var marks = p.get("marks", {})
 var a = ui.scroll(d, 34, 160, 500, 510, maxi(1, marks.size()) * 84)
 if marks.is_empty(): ui.txt(a, "Every age you leave is remembered for what you did most in it: farming, building, trade, war, faith or burning cities. Its gift stays with your capital for good.", 6, 4, 470, 90, 15, ui.MUTED, false, 0, true)
 var y = 0
 for age in marks:
  var m = marks[age]
  var row = S.MARKS[m.kind]
  var b = ui.panel(a, 0, y, 480, 78, ui.BLUE, ui.LINE, 4)
  ui.txt(b, "%s   ·   until %s" % [sim.AGES[age], S.when(sim, m.turn)], 14, 6, 300, 22, 13, ui.MUTED)
  ui.txt(b, sim.Treasures.GIFT_WORDS[row[1]] % row[2], 310, 6, 156, 22, 14, ui.SEA, false, 2)
  ui.txt(b, row[0], 14, 26, 450, 26, 18, ui.PALE, true)
  ui.txt(b, row[3], 14, 51, 450, 22, 13, ui.TEXT)
  y += 84
 var fates = p.get("fates", {})
 ui.txt(d, "WHERE TO DIG", 562, 132, 240, 24, 13, ui.GOLD)
 ui.txt(d, "Finds: %d kept, %d studied, %d given back, %d left in place" % [fates.get("keep", 0), fates.get("study", 0), fates.get("return", 0), fates.get("leave", 0)], 720, 132, 346, 24, 13, ui.MUTED, false, 2)
 if not sim.has("Archeology"):
  ui.txt(d, "Discover Archeology to read the ground. Everything built, burned, fought over or left behind until then is already waiting in it.", 562, 164, 500, 70, 15, ui.MUTED, false, 0, true)
  return
 var home = p.home
 var rows = sim.Treasures.sites(sim, p).map(func(id): return {"at": id, "l": S.top(sim, id), "deep": S.deep(sim, id)})
 rows.sort_custom(func(x, z): return x.l.size * 6 + x.deep - sim.world.near(home, x.at) * 0.3 > z.l.size * 6 + z.deep - sim.world.near(home, z.at) * 0.3)
 # One list, however far away the ground is.
 var above = []
 if sim.Projects.spacefaring(p): for scale in ["planetary", "stellar", "galactic"]:
  if sim.Realms.open(sim, p, scale): for k in S.sky_sites(sim, p, scale, {"planetary": sim.system.bodies[2].name, "stellar": sim.galaxy.systems[sim.galaxy.home].name, "galactic": "Home galaxy"}[scale]): above.append({"at": -1, "place": k, "scale": scale, "l": S.sky_top(sim, k), "deep": S.sky(sim, k).size()})
 rows = above.slice(0, 20) + rows.slice(0, 40)
 var c = ui.scroll(d, 562, 160, 508, 510, maxi(1, rows.size()) * 50)
 if not rows: ui.txt(c, "Nothing you know of has lain long enough. Layers can be opened %d turns after they were laid down." % S.BURIAL, 6, 4, 480, 60, 15, ui.MUTED, false, 0, true)
 y = 0
 for e in rows:
  var b = ui.btn(c, "", 0, y, 488, 45, go.bind(app, e), 0, "Show it on the map")
  ui.fit(ui.txt(b, e.l.what + ("   ·   %d layers" % e.deep if e.deep > 1 else ""), 12, 2, 320, 24, 15, ui.PALE), 318)
  ui.fit(ui.txt(b, "%s age   ·   %s" % [sim.AGES[e.l.age], e.l.how], 12, 22, 320, 20, 12, ui.MUTED), 318)
  ui.txt(b, "%d tiles" % int(sim.world.near(home, e.at)) if e.at >= 0 else e.place, 336, 10, 140, 24, 13, ui.SEA, false, 2)
  y += 50

static func go(app, e):
 app.close()
 if e.at >= 0: app.g.focus(e.at)
 else: {"planetary": app.open_solar, "stellar": app.open_galaxy, "galactic": app.open_cosmos}[e.scale].call()
