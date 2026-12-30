extends RefCounted
## What a player sees of a city that runs itself, and how they give a city away or take it back.
const Realm = preload("res://src/ui/realm.gd")

## The seven aims as a row of icons.
static func aims(app, d, x, y, wide, now, choose):
 var S = app.sim.Stewards
 var step = wide / float(S.FOCI.size())
 for j in S.FOCI.size():
  var k = S.FOCI.keys()[j]
  app.ui.glyph(d, S.FOCI[k][0], x + j * step, y, step - 4, 34, choose.bind(k), "%s   ·   %s" % [k, S.FOCI[k][3]], 3 if k == now else 0, 20)

## Takes the place of the production list in a city that runs itself.
static func show(app, d, c, v):
 var sim = app.sim
 var ui = app.ui
 var S = sim.Stewards
 var g = S.chief(sim, c)
 var aim = S.focus(sim, c)
 if g: Realm.portrait(app, d, g, 14, 146, 66)
 else: ui.icon(d, "Citizen", 18, 150, 56, ui.GOLD)
 ui.fit(ui.txt(d, "Governor %s" % g.name if g else "A colony of its own", 90, 146, 236, 28, 19, ui.PALE, true), 236)
 ui.txt(d, "Runs this city" if g else "Its colonists run it", 90, 172, 236, 20, 14, ui.SEA)
 ui.txt(d, "Level %d   ·   runs %d cities, the whole world" % [sim.Governors.level(g), S.cities(sim, sim.p, g).size()] if g and S.worldly(sim, g) else "Level %d   ·   runs %d of %d cities" % [sim.Governors.level(g), S.cities(sim, sim.p, g).size(), S.reach(sim, g)] if g else "It is yours, with all it makes", 90, 192, 236, 20, 13, ui.MUTED)
 ui.txt(d, "AIM   ·   " + aim.to_upper(), 14, 222, 312, 20, 13, ui.GOLD)
 aims(app, d, 14, 244, 316, aim, func(k): S.set_focus(sim, c, k); app.sfx("select"); app.update_map(true))
 ui.txt(d, S.FOCI[aim][3], 14, 280, 312, 20, 13, ui.MUTED)
 var y = 300
 var now = ui.panel(d, 14, y, 312, 52, ui.BLUE, ui.SEA)
 if c.job:
  var doing = sim.order_name(c.job)
  app.emblem(now, doing, 8, 3, 28)
  ui.fit(ui.txt(now, ("Repair " if sim.Instead.repairs(sim, c, c.job) else "") + sim.title(doing), 42, 3, 170, 26, 17, ui.PALE, true), 170)
  if c.job in sim.Projects.STEADY: ui.txt(now, "Steady work", 190, 5, 112, 24, 13, ui.SEA, false, 2)
  else:
   ui.meter(now, 10, 36, 292, float(sim.progress(c)) / maxf(1.0, sim.city_cost(c, c.job)))
   ui.txt(now, app.turns_left(sim.city_cost(c, c.job) - sim.progress(c), max(1, v[1])) + " left", 204, 5, 98, 24, 14, ui.SEA, false, 2)
 else: ui.txt(now, "Chooses its next work this turn", 12, 12, 290, 28, 15, ui.TEXT)
 y += 56
 var waiting = c.get("queue", [])
 if waiting:
  ui.fit(ui.txt(d, "Then: " + ", ".join(waiting.map(func(k): return sim.title(sim.order_name(k)))), 14, y - 4, 312, 22, 13, ui.MUTED), 310)
  y += 18
 var men = S.guards(sim, c)
 ui.txt(d, "%s under %s command" % ["No troops" if men.is_empty() else ("1 unit" if men.size() == 1 else "%d units" % men.size()), "its governor's" if g else "its own"], 14, y, 312, 22, 14, ui.TEXT)
 y += 22
 var pays = sim.has("Currency")
 ui.btn(d, "Queue", 14, y, 92 if pays else 142, 34, func(): app.ordering = true; app.paying = false; app.rebuild(), 0, "Add anything this city can make. Your orders come first, and %s goes on when they are done" % S.title(sim, c), 14)
 if pays:
  ui.btn(d, "Buy", 110, y, 72, 34, func(): app.paying = true; app.ordering = false; app.rebuild(), 0, "Pay for anything this city can make and have it at once. %s goes on with its work" % S.title(sim, c), 14)
 var side = 186 if pays else 160
 if g:
  ui.btn(d, "Run it yourself", side, y, 326 - side, 34, func(): S.recall(sim, c); app.sfx("select"); app.update_map(true), 1, "You choose its work and lead its troops again. The governor's crafts go on helping their seat", 16)
 else:
  var no = S.charter_bar(sim, c)
  ui.btn(d, "Make it a full city", side, y, 326 - side, 34, (func(): S.ripen(sim, c); app.sfx("dawn"); app.update_map(true)) if not no else Callable(), 1 if not no else 0, no if no else "It stops being a colony and takes its orders from you", 16)
 y += 46
 if d.size.y - y > 36: ui.txt(d, "Works the land, spreads the city and raises wonders. Sends out settlers only when you order them.", 14, y, 312, 36, 13, ui.MUTED, false, 0, true)

## A button in the production list of a city the player runs, when somebody else could. Returns the room it takes.
static func offer(app, d, c, y):
 var sim = app.sim
 var S = sim.Stewards
 var who = S.taker(sim, c)
 if who:
  ui_btn(app, d, "Let Governor %s run it" % who, y, func(): S.hand_over(sim, c); app.toast("%s runs %s now" % [S.title(sim, c), c.name] if S.run(c) else "The next governor with room for it will run %s" % c.name), "Its governor chooses its work, leads the troops you leave there and sends out its merchants. You can still buy things in it and take it back at any time")
  return 34
 if sim.Colonies.overseas(c) and not sim.is_capital(c):
  ui_btn(app, d, "Let it run itself as a colony", y, func(): S.charter(sim, c), "A colony chooses its own work and leads its own troops, and stays yours. You can take it back at any time")
  return 34
 return 0
static func ui_btn(app, d, text, y, act, tip):
 app.ui.btn(d, text, 14, y, 312, 28, func(): act.call(); app.sfx("select"); app.update_map(true), 0, tip, 14)
