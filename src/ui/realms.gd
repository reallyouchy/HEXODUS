extends RefCounted
## The screens of the three ages beyond the planet. They are laid out like a city's: the chosen place on the left with
## what it is and what stands there, the work it can take on at the right, the fleet in hand at the bottom, a small map
## in the corner and the same bar and menus along the top as on the ground.
const Stores = preload("res://src/ui/stores.gd")
const VIEWS = {"planetary": "solar", "stellar": "galaxy", "galactic": "cosmos"}

static func turns(n): return "%d turn%s" % [n, "" if n == 1 else "s"]

static func top(app, scale):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 app.top_bar()
 # One button takes you to whatever is chosen on the map.
 var goal = app.place_now()
 if goal: ui.btn(app.hud, "Travel to %s   ›" % goal, 580, 100, 280, 42, app.travel, 1, app.travel_words(), 17, true)
 ui.btn(app.hud, "End turn", 1186, 722, 236, 70, app.space_turn, 1, "Space or Enter", 24, true)
 corner(app)
 if app.route_draft: route(app)
 if not app.debug_on and not app.route_draft: alarms(app, scale)
 fleet(app, scale)

## The four maps, from the ground to the web, let down from the Space button.
static func views(app, x):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var ways = [["Home world", "Home", app.go_home, "", app.mode in ["play", "map"]],
  ["Solar system", "Space", app.open_solar, "" if sim.Projects.spacefaring(f) else "Complete the Moon landing", app.mode == "solar" and app.orrery.system.own],
  ["Galaxy", "Star", app.open_galaxy, "" if R.open(sim, f, "stellar") else "Requires Interstellar Propulsion", app.mode == "galaxy"],
  ["Cosmic web", "Atlas", app.open_cosmos, "" if R.open(sim, f, "galactic") else "Requires Black Hole Singularity or Space Navigation", app.mode == "cosmos"]]
 var d = ui.panel(app.hud, x, 111, 250, 16 + 44 * 4, ui.INK, ui.GOLD, 4)
 d.name = "Views"
 d.z_index = 20
 for j in 4:
  var e = ways[j]
  var go = func():
   app.views_open = false
   if e[4] and j > 0: app.rebuild()
   else: e[2].call()
  var b = ui.btn(d, "", 8, 8 + 44 * j, 234, 40, go if e[3] == "" else Callable(), 3 if e[4] else 0, e[3])
  ui.icon(b, e[1], 9, 8, 24, ui.PALE if e[3] == "" else ui.MUTED)
  ui.fit(ui.txt(b, e[0], 42, 2 if e[3] else 8, 186, 24, 15, ui.PALE if e[3] == "" else ui.MUTED), 184)
  if e[3]: ui.fit(ui.txt(b, e[3], 42, 21, 186, 18, 11, Color("ff9783")), 184)

## Standing over the ground of another world: what can be done to it on the left, who lives there and what lies there on the right.
static func ground(app):
 var ui = app.ui
 var sim = app.sim
 var f = sim.p
 var place = app.body_sel
 var m = sim.made(f, place)
 var wd = sim.worlds(f).get(place, {"habitats": []})
 var tasks = wd.get("tasks", [])
 var spot = app.surf_tile
 var local = app.reach_pick == 0
 var domes = not sim.breathable(f, place)
 var d = ui.panel(app.hud, 18, 76, 344, 636, ui.INK, ui.LINE, 4)
 ui.txt(d, "World engineering", 16, 8, 310, 32, 19, ui.PALE, true)
 for j in 2: ui.btn(d, ["One region", "Whole world"][j], 12 + 162 * j, 44, 156, 32, func(): app.reach_pick = j; app.rebuild(), 3 if app.reach_pick == j else 0, ["The planetary age works on one region at a time", "The stellar age turns a whole world. Stars and planets themselves are remade from the star maps"][j], 14)
 var sky = "Open sky   ·   people can breathe" if not domes else ("Thin air" if m.Air > 0 else "No air") + "   ·   cities need domes"
 if local: sky = "Chosen: " + app.surface.w.tiles[spot].bio if spot >= 0 else "Click the ground to choose a region"
 ui.txt(d, sky, 16, 80, 310, 22, 13, ui.SEA)
 var a = ui.scroll(d, 8, 106, 330, 522, 10)
 app.keep_scroll(a)
 var y = 0
 for k in sim.ENGINES:
  var row = sim.ENGINES[k]
  var needs = row[1] if local else sim.WHOLE[k]
  var open_ = sim.has(needs, f)
  ui.icon(a, row[5], 6, y + 4, 24, ui.GOLD if open_ else ui.MUTED)
  ui.txt(a, row[0], 38, y, 170, 28, 15, ui.PALE if open_ else ui.MUTED)
  if not local:
   var now = str(m[k]) if m[k] is String else ("%+d" % m[k] if m[k] else "")
   ui.txt(a, now if now else "As found", 190, y + 2, 118, 24, 13, ui.SEA, false, 2)
  y += 28
  ui.txt(a, sim.LOCAL[k][0] if local else row[6], 38, y, 270, 34, 11, ui.MUTED, false, 0, true)
  y += 36
  if not open_:
   ui.txt(a, "Requires " + needs, 38, y, 270, 22, 12, Color("ff9783"))
   y += 32
   continue
  var job = tasks.filter(func(t): return t.kind == k and (t.get("tile", -1) == spot if local else not t.has("tile")) and not (local and spot < 0))
  if job:
   ui.txt(a, "%s   ·   %s" % [job[0].pick, turns(maxi(1, job[0].due - sim.turn))], 38, y, 270, 24, 13, ui.GOLD)
   y += 34
   continue
  var price = "%d components, %d energy   ·   %s" % ([ceili(row[2] / 2.0), ceili(row[3] / 3.0), turns(ceili(row[4] / 2.0))] if local else [row[2], row[3], turns(row[4])])
  var picks = sim.LOCAL[k][1] if local else row[7]
  var per = mini(3, picks.size())
  var wide = [270, 132, 88][per - 1]
  for j in picks.size():
   var pick = picks[j]
   var why = sim.region_check(place, k, pick, spot) if local else sim.engineer_check(place, k, pick)
   ui.btn(a, pick, 38 + (j % per) * (wide + 4), y + 32 * (j / per), wide, 28, app.engineer.bind(k, pick) if why == "" else Callable(), 3 if not local and m[k] is String and m[k] == pick else 0, why if why else price, 12)
  y += 32 * ceili(picks.size() / float(per)) + 12
 a.custom_minimum_size.y = y
 var e = ui.panel(app.hud, 1092, 76, 330, 636, ui.INK, ui.LINE, 4)
 ui.fit(ui.txt(e, place, 16, 8, 298, 32, 20, ui.PALE, true), 298)
 var site = f.space.sites.get(place, "")
 ui.txt(e, "%d of 6 %s   ·   %d residents" % [wd.habitats.size(), "dome cities" if domes else "towns", wd.habitats.size() * 3] if wd.habitats else (site if site else "Nobody has settled here"), 16, 42, 298, 24, 14, ui.TEXT)
 var b = ui.scroll(e, 8, 72, 316, 556, 10)
 y = 0
 var here = sim.Realms.state(f).fleet.filter(func(s): return sim.Realms.settler(s) and s.at == place and not s.to)
 ui.txt(b, "SETTLERS IN ORBIT", 8, y, 280, 24, 13, ui.GOLD)
 if here:
  var no = sim.settle_check(here[0], spot)
  if spot < 0 and no == "": no = "Click the ground to choose where"
  ui.txt(b, "%d ready to land%s" % [here.size(), "   ·   " + app.surface.w.tiles[spot].bio if spot >= 0 else ""], 8, y + 24, 288, 24, 14)
  ui.btn(b, "Settle here", 8, y + 52, 288, 40, app.settle_here if no == "" else Callable(), 1 if no == "" else 4, no)
  if no: ui.txt(b, no, 8, y + 94, 288, 36, 12, Color("ff9783"), false, 0, true)
  y += 134
 else:
  ui.txt(b, "None. Put a settler in the production list of a world where your people live, send it here and land it.", 8, y + 24, 288, 58, 13, ui.MUTED, false, 0, true)
  y += 90
 if wd.habitats:
  ui.txt(b, "Each %s adds 2 production and 1 science%s to your capital." % ["dome city" if domes else "town", ", and 2 food in a colony" if site in ["Colony", ""] else ""], 8, y, 288, 40, 12, ui.MUTED, false, 0, true)
  y += 48
 y = lies_here(app, b, place, y)
 b.custom_minimum_size.y = y

static func lies_here(app, a, place, y):
 var ui = app.ui
 var lies = app.sim.Realms.lying(app.sim, app.sim.p, place)
 ui.txt(a, "IN STORE HERE", 8, y, 280, 24, 13, ui.GOLD)
 y += 28
 if lies.is_empty(): ui.txt(a, "Nothing yet. A merchant's trade route brings supplies.", 8, y, 288, 40, 13, ui.MUTED, false, 0, true)
 y = squares(app, a, lies, y, place)
 return y + 44

## A trade route before it is agreed: where to, what each way, and what it would come to.
static func route(app):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var s = app.fleet_now()
 var q = app.route_draft
 if s == null or not R.trader(s): return
 var ends = R.markets(sim, f, s)
 var d = ui.panel(app.hud, 366, 420, 718, 224, ui.INK, ui.GOLD, 6)
 d.name = "RouteDraft"
 ui.txt(d, "Trade route", 16, 8, 200, 32, 20, ui.PALE, true)
 ui.glyph(d, "Close", 677, 7, 33, 31, func(): app.route_draft = {}; app.rebuild(), "Leave it", 2, 16)
 if ends.is_empty():
  ui.txt(d, "Nowhere to trade with yet. Build on another world, settle one, or meet someone who lives there.", 16, 52, 680, 60, 15, ui.MUTED, false, 0, true)
  return
 if q.b not in ends: q.b = ends[0]
 ui.txt(d, "%s   to" % s.at, 16, 47, 190, 30, 15, ui.TEXT)
 ui.choose(d, 206, 44, 240, 34, ends, ends.find(q.b), func(i): q.b = ends[i]; q.out = ""; q.back = ""; app.rebuild(), "Choose here, or click a place on the map")
 var plan = R.forecast(sim, f, s, q.b, q.out, q.back)
 for j in 2:
  var from = [s.at, q.b][j]
  var key = ["out", "back"][j]
  ui.txt(d, ["OUTWARD", "HOMEWARD"][j], 16 + 350 * j, 88, 120, 22, 13, ui.GOLD)
  if j == 1 and plan.with:
   ui.txt(d, "The %s pay in gold and knowledge" % plan.with, 366, 112, 330, 24, 14, ui.TEXT)
   continue
  var goods = R.lying(sim, f, from).keys()
  ui.choose(d, 116 + 350 * j, 84, 214, 30, ["Whatever is spare"] + goods, goods.find(q[key]) + 1, func(i): q[key] = "" if i == 0 else goods[i - 1]; app.rebuild(), "What to carry this way")
  var x = 16 + 350 * j
  if plan[key].is_empty(): ui.txt(d, "Nothing to carry yet. It sails, and loads when there is.", x, 120, 330, 24, 13, ui.MUTED)
  for m in plan[key]:
   ui.icon(d, {"Energy": "Power", "Components": "Workshop", "Dark energy": "Star"}.get(m, "res/" + m), x, 121, 24)
   ui.txt(d, "%d %s" % [plan[key][m], m.to_lower()], x + 30, 121, 134, 26, 14, ui.PALE)
   x += 164
 ui.block(d, 16, 158, 686, 1, ui.LINE)
 var sum = "Every %d turns" % plan.turns + "   ·   +%d gold" % plan.gold + ("   ·   +%d science   ·   their goods reach your cities" % plan.science if plan.science else "")
 ui.txt(d, "PROJECTED", 16, 164, 100, 22, 13, ui.GOLD)
 ui.fit(ui.txt(d, sum, 16, 184, 490, 28, 15, ui.SEA), 488)
 var why = R.route_check(sim, f, s, q.b)
 ui.btn(d, "Open route", 530, 172, 172, 40, app.route_start if why == "" else Callable(), 1 if why == "" else 4, why, 17)

## The small map, where the planet's own small map stands.
static func corner(app):
 var ui = app.ui
 var shut = app.mini_shut
 var m = ui.panel(app.hud, 18, 628 if not shut else 754, 256, 164 if not shut else 38, ui.INK, ui.LINE)
 ui.txt(m, {"solar": "Star system", "galaxy": "Galaxy", "cosmos": "Cosmic web"}.get(app.mode, ""), 14, 5, 150, 28, 16, ui.TEXT)
 ui.glyph(m, "Target", 164, 2, 39, 32, app.space_home, "Go to your home", 2, 20)
 ui.glyph(m, "Atlas", 209, 2, 39, 32, func(): app.mini_shut = not app.mini_shut; app.rebuild(), "Collapse or expand the small map", 2, 21)
 if shut: return
 var map = ui.put(m, preload("res://src/spacemap.gd").new(), 10, 38, 236, 118, true)
 map.app = app
 map.clip_contents = true

## The left side, laid out as a city's: its name and people, how it grows, and the tabs for production, population and trade.
## A world, a star system and a galaxy all use this one panel.
static func left(app, scale, place, heading, under, missions, facts):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var T = sim.Townships
 var f = sim.p
 var tall = (746 if app.mini_shut and app.fleet_here() == null else 620) - 116
 var d = ui.panel(app.hud, 18, 116, 340, tall, ui.INK, ui.LINE, 4)
 d.name = "PlacePanel"
 var near = R.home(sim, place)
 var live = near or T.lived(sim, f, scale, place)
 ui.block(d, 1, 1, 338, 66, Color("2f9a955c"))
 ui.icon(d, "../production/capital" if near else ("Star" if scale == "stellar" else ("Atlas" if scale == "planetary" else "Space")), 14, 15, 34)
 ui.fit(ui.txt(d, heading, 60, 5, 270, 31, 21, ui.PALE, true), 268)
 ui.fit(ui.txt(d, under, 61, 34, 270, 24, 14, ui.MUTED), 268)
 ui.rule(d, 1, 66, 338)
 var n = T.people(sim, f, scale, place)
 if near:
  var towns = sim.towns(f.id).size()
  ui.txt(d, "%d residents in %d cit%s" % [n, towns, "y" if towns == 1 else "ies"], 4, 72, 332, 24, 13, ui.TEXT, false, 1)
  ui.txt(d, "Its cities grow on the ground", 4, 98, 332, 22, 13, ui.MUTED, false, 1)
 elif live:
  var got = T.makes(sim, f, scale, place)
  ui.fit(ui.txt(d, "   ".join(got.keys().map(func(k): return "%s +%.1f" % [NAMES.get(k, k), got[k]])) if got else "Nobody is at work", 4, 72, 332, 24, 13, ui.TEXT, false, 1), 330)
  var more = T.growth(sim, f, scale, place)
  ui.meter(d, 16, 98, 308, n - floorf(n), Color("aed776"))
  ui.txt(d, "Grows in %s" % turns(maxi(1, ceili((floorf(n) + 1.0 - n) / more))) if more > 0.001 else "Full", 16, 107, 150, 22, 13, ui.SEA)
  ui.txt(d, "%d of %d residents" % [n, T.room(sim, f, scale, place)], 170, 107, 154, 22, 13, ui.PALE, false, 2)
 else:
  ui.txt(d, "Nobody of yours lives here", 4, 76, 332, 24, 14, ui.MUTED, false, 1)
  ui.txt(d, "Send settlers, or build from afar", 4, 98, 332, 22, 13, ui.MUTED, false, 1)
 var tabs = ["Production", "Population", "Trade"]
 if app.city_tab not in tabs: app.city_tab = "Production"
 for j in 3:
  var k = tabs[j]
  var swap = func():
   app.city_tab = k
   app.city_scroll = 0
   app.rebuild()
  ui.btn(d, k, 12 + j * 107, 132, 102, 32, swap, 3 if app.city_tab == k else 0, ["What is made here, by work or for money", "What this place is, who lives here and in all your realm", "Routes, merchants and the peoples you deal with"][j], 14)
 match app.city_tab:
  "Production": produce(app, d, scale, place, missions, tall)
  "Population":
   var top_ = 172
   if live and not near: top_ = focus(app, d, scale, place)
   var a = ui.scroll(d, 8, top_, 330, tall - 6 - top_, 10)
   app.keep_scroll(a)
   var y = spot(app, a, scale, place, facts, 0)
   y = realm(app, a, scale, y + 8)
   a.custom_minimum_size.y = y + 10
  _:
   var a = ui.scroll(d, 8, 172, 330, tall - 178, 10)
   app.keep_scroll(a)
   var y = trade(app, a, scale, place)
   if scale != "galactic": y = contacts(app, a, y + 8, scale)
   a.custom_minimum_size.y = y + 10

const NAMES = {"prod": "Industry", "food": "Food", "sch": "Science"}

static func focus(app, d, scale, place):
 var ui = app.ui
 var sim = app.sim
 var T = sim.Townships
 var f = sim.p
 var now = T.focus(f, place)
 var i = 0
 for k in T.FOCUS:
  var tip = k + "   ·   " + ("brings up %s" % T.lode(sim, scale, place)[0].to_lower() if k == "Mining" else "each resident makes " + ", ".join(T.MAKES[k].keys().map(func(m): return "%.1f %s" % [T.MAKES[k][m], NAMES.get(m, m).to_lower()])))
  ui.glyph(d, T.FOCUS[k], 14 + i * 53, 170, 48, 34, func(): T.set_focus(sim, f, scale, place, k); app.rebuild(), tip, 3 if now == k else 0, 20)
  i += 1
 var many = T.sectors(sim, scale, place)
 var busy = mini(int(T.people(sim, f, scale, place)), many)
 ui.txt(d, "%d of %d sectors worked   ·   %s" % [busy, many, now.to_lower()], 14, 206, 312, 22, 13, ui.MUTED)
 var wide = 312.0 / many
 for k in many: ui.block(d, 14 + k * wide, 230, maxf(2.0, wide - 3.0), 7, ui.GOLD if k < busy else Color("24505a"))
 return 244

## What is being made, what waits behind it, and everything this place could take on.
static func produce(app, d, scale, place, missions, tall):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var minted = sim.has("Currency")
 var cash = minted and app.paying
 var y = 172
 if minted:
  ui.btn(d, "Work", 14, 168, 154, 28, func(): app.paying = false; app.rebuild(), 3 if not cash else 0, "Orders take turns and join the queue", 14)
  ui.btn(d, "Buy   ·   " + sim.Money.sum(f, f.stock.Gold), 172, 168, 154, 28, func(): app.paying = true; app.rebuild(), 3 if cash else 0, "Pay with money and have it at once. What it is built of must lie here", 14)
  y = 202
 var line = R.queue(f, place)
 # Probes and ships on their way here are this place's projects under way.
 var bound = []
 if scale == "planetary": for m in f.space.missions: if m.target == place: bound.append([m.kind, m.launched, m.arrive])
 if scale == "stellar": for v in f.stars.get("voyages", []): if v.target == place: bound.append([v.kind, v.launched, v.arrive])
 if scale == "galactic": for e in f.stars.get("expeditions", []): if e.target == place: bound.append(["Wormhole expedition", e.launched, e.arrive])
 for m in bound:
  var now = ui.panel(d, 14, y, 312, 44, ui.BLUE, ui.GOLD)
  ui.icon(now, "../production/satellite", 8, 6, 26)
  ui.fit(ui.txt(now, m[0], 42, 2, 160, 24, 15, ui.PALE, true), 158)
  ui.txt(now, turns(maxi(1, m[2] - sim.turn)), 204, 3, 98, 22, 13, ui.SEA, false, 2)
  ui.meter(now, 42, 30, 260, float(sim.turn - m[1]) / maxf(1.0, m[2] - m[1]), ui.GOLD)
  y += 49
 if line.is_empty() and bound.is_empty():
  ui.txt(d, "Nothing under way. Choose an order.", 14, y, 312, 24, 14, ui.MUTED)
  y += 28
 elif line:
  var j = line[0]
  var now = ui.panel(d, 14, y, 312, 52, ui.BLUE, ui.SEA)
  ui.icon(now, mark(sim, j.kind), 8, 3, 28)
  ui.fit(ui.txt(now, title(sim, j.kind), 42, 3, 140, 26, 16, ui.PALE, true), 138)
  if j.due >= 0:
   if cash and j.kind not in R.WONDERS and not R.PROJECTS.has(j.kind):
    var cost = R.rush_price(sim, f, j)
    ui.btn(now, "%d gold" % cost, 184, 4, 90, 24, app.realm_rush.bind(j) if f.stock.Gold >= cost else Callable(), 1, "Pay for the turns that are left", 12)
   else: ui.txt(now, turns(maxi(1, j.due - sim.turn)), 184, 4, 90, 24, 14, ui.SEA, false, 2)
   ui.meter(now, 10, 34, 292, float(sim.turn - j.since) / maxf(1.0, j.due - j.since))
  else: ui.fit(ui.txt(now, R.dues(sim, f, j.kind, place), 10, 28, 292, 20, 12, Color("ff9783")), 290)
  ui.glyph(now, "Close", 278, 4, 28, 24, func(): R.cancel(sim, f, j); app.redraw_realm(); app.rebuild(), "Cancel this order   ·   what was paid comes back", 2, 14)
  y += 58
 if line.size() > 1:
  var h = mini(78, (line.size() - 1) * 26)
  var list = ui.scroll(d, 8, y, 330, h, (line.size() - 1) * 26)
  for n in range(1, line.size()):
   var j = line[n]
   var at = (n - 1) * 26
   ui.txt(list, "%d." % (n + 1), 14, at, 24, 24, 14, ui.MUTED)
   ui.icon(list, mark(sim, j.kind), 38, at + 1, 22)
   ui.fit(ui.txt(list, title(sim, j.kind), 68, at, 176, 24, 14, ui.TEXT), 174)
   if n > 1: ui.glyph(list, "Next", 248, at, 26, 24, func(): R.sooner(f, j); app.redraw_realm(); app.rebuild(), "Do this sooner", 2, 14)
   ui.glyph(list, "Close", 278, at, 26, 24, func(): R.cancel(sim, f, j); app.redraw_realm(); app.rebuild(), "Remove from queue", 2, 14)
  y += h
 var A = sim.Armada
 var kind = R.kind(sim, scale, place)
 var works = R.STRUCTURES.keys().filter(func(k): return R.STRUCTURES[k][0] == scale and kind in R.STRUCTURES[k][4] and k not in R.stands(f, place))
 var yard = A.YARD[scale] in R.stands(f, place)
 var ships = R.ships(sim, f, scale).filter(func(k): return yard or R.ship_check(sim, f, k, place, scale) == "")
 var arms = A.arsenal(sim, scale) if yard else []
 var groups = [["Units", ships, false], ["Weapons", arms, false], ["Works", works.filter(func(k): return k not in R.WONDERS), false], ["Projects", [] if cash else R.PROJECTS.keys().filter(func(k): return R.PROJECTS[k][0] == scale and kind in R.PROJECTS[k][4]), true], ["Wonders", [] if cash else works.filter(func(k): return k in R.WONDERS), false]]
 var a = ui.scroll(d, 8, y + 4, 330, tall - 12 - y, 10)
 app.keep_scroll(a)
 var ry = 0
 for g in groups:
  if g[1].is_empty() and not (g[2] and missions and not cash): continue
  ui.txt(a, g[0].to_upper(), 8, ry + 6, 280, 24, 13, ui.GOLD)
  ry += 34
  if g[2]: for m in missions:
   var b = ui.btn(a, "", 4, ry, 302, 44, m[4] if m[3] == "" else Callable(), 0, m[0] + "\n" + m[2] + ("\n" + m[3] if m[3] else ""))
   ui.icon(b, m[1], 6, 8, 28, ui.GOLD if m[3] == "" else ui.MUTED)
   ui.fit(ui.txt(b, m[0], 42, 1, 250, 24, 14, ui.PALE), 248)
   ui.fit(ui.txt(b, m[3] if m[3] else m[2], 42, 23, 254, 18, 11, Color("ff9783") if m[3] else ui.MUTED), 252)
   ry += 48
  for k in g[1]:
   var row = R.costs(sim, k)
   var due = R.bill(sim, k)
   var why = R.buy_check(sim, f, k, place, scale) if cash else R.any_check(sim, f, k, place, scale)
   var poor = R.dues(sim, f, k, place) if why == "" else ""
   var spec = A.spec(sim, k) if not R.STRUCTURES.has(k) and not R.PROJECTS.has(k) else []
   var gives = row[6] if R.STRUCTURES.has(k) else (row[7] if R.PROJECTS.has(k) else ({"Merchant": "Trades between places", "Settler": "Founds a town on another world, or settles a star"}[k] if k in ["Merchant", "Settler"] else (("Strength %d · range %d · speed %d" % [spec[2], spec[3], spec[4]] if spec[2] else "") + (("   ·   " if spec[2] else "") + spec[9] if spec.size() > 9 else ""))))
   if A.weapon(sim, k): gives += ". Fires beside a warship or a battery" + ("" if sim.Doom.ARMS[k][4] else ", and is used up")
   var act = Callable() if why else (app.realm_buy if cash else (app.realm_build if R.STRUCTURES.has(k) else (app.realm_begin if R.PROJECTS.has(k) else app.realm_ship))).bind(k)
   var tip = title(sim, k) + "\n" + gives + ("\n" + why if why else ("\n" + poor + ". It waits in the queue until a merchant brings the rest" if poor else ""))
   var count = line.filter(func(j): return j.kind == k).size()
   var price = "%d gold" % R.gold(sim, f, k) if cash else "   ·   ".join(due.keys().map(func(m): return "%d %s" % [due[m], m.to_lower()]))
   var b = ui.btn(a, "", 4, ry, 258, 44, act, 3 if count else 0, tip)
   ui.icon(b, mark(sim, k), 6, 8, 28, ui.GOLD if why == "" or count else ui.MUTED)
   ui.fit(ui.txt(b, title(sim, k), 42, 1, 140, 24, 14, ui.PALE), 138)
   ui.fit(ui.txt(b, why if why and not count else price + "   ·   " + gives, 42, 23, 210, 18, 11, Color("ff9783") if why and not count or poor else ui.MUTED), 208)
   ui.txt(b, "At once" if cash else ("Queued" if count else turns(R.term(k))), 182, 1, 70, 22, 11, ui.SEA, false, 2)
   ui.btn(a, "+" if act.is_valid() else "–", 266, ry, 40, 44, act, 0, ("Buy" if cash else "Add to queue") if act.is_valid() else why, 18)
   ry += 48
 if not yard and kind in R.STRUCTURES[A.YARD[scale]][4]:
  ui.txt(a, "Raise a%s %s here to lay down warships and great weapons." % ["n" if scale == "planetary" else "", A.YARD[scale].to_lower()], 8, ry + 4, 290, 40, 13, ui.MUTED, false, 0, true)
  ry += 46
 if ry == 0: ui.txt(a, "Nothing can be made here. Look at another place.", 8, 6, 290, 40, 14, ui.MUTED, false, 0, true)
 a.custom_minimum_size.y = ry + 8

static func title(sim, k): return sim.title(k) if sim.UNITS.has(k) else k
const SIGNS = {"Energy": "Power", "Components": "Workshop", "Dark energy": "Star"}
static func mark(sim, k): return sim.Emblems.of(sim.Realms.STRUCTURES[k][7] if sim.Realms.STRUCTURES.has(k) else title(sim, k))

## What this place is, how its people live, what stands here and who lies overhead.
static func spot(app, a, scale, place, facts, y):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var T = sim.Townships
 if T.lived(sim, sim.p, scale, place):
  var glad = T.mood(sim, sim.p, scale, place)
  for e in [["Contentment", glad / 100.0, "%d" % glad], ["Room", T.people(sim, sim.p, scale, place) / maxf(1.0, T.room(sim, sim.p, scale, place)), "%d of %d" % [T.people(sim, sim.p, scale, place), T.room(sim, sim.p, scale, place)]]]:
   ui.txt(a, e[0], 6, y, 110, 22, 13, ui.MUTED)
   ui.txt(a, e[2], 102, y, 206, 22, 13, ui.TEXT, false, 2)
   ui.meter(a, 6, y + 22, 302, minf(1.0, e[1]), Color("5fcf74") if e[1] > 0.5 else Color("f0cd4a"))
   y += 32
  ui.txt(a, "Defense", 6, y, 96, 22, 13, ui.MUTED)
  ui.txt(a, "People %d   ·   Guns %d" % [T.people(sim, sim.p, scale, place) * 9 + 30, sim.Armada.shield(sim, sim.p, place)], 102, y, 206, 22, 13, ui.TEXT, false, 2)
  y += 28
 ui.txt(a, "THIS PLACE", 8, y, 288, 22, 13, ui.GOLD)
 y += 26
 var q = sim.Aliens.of(sim, place if scale == "stellar" else sim.star_of(place)) if scale != "galactic" else null
 var seen = q and (sim.p.stars.probed.has(sim.galaxy.systems[q.home].name) or sim.ties.contacts(sim.p).has(q.name))
 if seen and (scale == "stellar" or sim.sky_of(place).find(place) and sim.sky_of(place).find(place).get("living", false)):
  portrait(ui, a, 8, y, 110, 130, sim.Aliens.figure(sim.Aliens.species(sim, q)))
  var sp = sim.Aliens.species(sim, q)
  ui.fit(ui.txt(a, q.name, 126, y, 170, 26, 17, Color(q.color), true), 168)
  ui.txt(a, "%s Age\n%s\nStrength %d" % [sim.AGES[sim.Aliens.age(sim, q)], sim.Aliens.TRAITS[sp.base].capitalize().left(1) + sim.Aliens.TRAITS[sp.base].substr(1), R.garrison(sim, sim.p, q)], 126, y + 26, 170, 100, 13, ui.TEXT, false, 0, true)
  y += 138
 var who = sim.Starfolk.at(sim, place)
 if who and sim.Starfolk.known(sim, sim.p, who) and not seen:
  var e = sim.Starfolk.row(sim, who)
  portrait(ui, a, 8, y, 110, 130, sim.Aliens.figure(sim.Starfolk.body(sim, who)))
  ui.fit(ui.txt(a, who, 126, y, 170, 26, 17, Color(e.color), true), 168)
  ui.txt(a, "%s\n%s\nStrength %d" % [{"empire": "Their star", "port": "Free port", "corsair": "Corsair den"}[e.kind], e.leader, sim.Starfolk.walls(sim, e, place)], 126, y + 26, 170, 100, 13, ui.TEXT, false, 0, true)
  y += 138
 var wonder = sim.Finds.marvel(sim, place)
 if wonder and (sim.p.stars.probed.has(place) or sim.p.space.probed.has(place) or sim.p.stars.get("charted", {}).has(place)):
  var row = sim.Finds.MARVELS[wonder]
  ui.icon(a, "../production/" + row[3], 8, y + 4, 34, Color(row[4]))
  ui.fit(ui.txt(a, wonder, 52, y, 244, 26, 17, Color(row[4]), true), 242)
  ui.txt(a, "%s. %s a turn for whoever holds it" % [row[5], ", ".join(row[2].keys().map(func(m): return "+%d %s" % [row[2][m], {"sch": "science", "culture": "influence"}.get(m, m.to_lower())]))], 52, y + 26, 244, 66, 13, ui.TEXT, false, 0, true)
  y += 98
 for e in sim.Tempests.here(sim, place): if sim.Tempests.seen(sim, sim.p, e): facts = [sim.Tempests.words(sim, e) + ". " + sim.Tempests.KINDS[e.kind][11]] + facts
 var others = sim.players.filter(func(o): return o.id != sim.p.id and o.has("realm") and sim.Armada.holds(sim, o, scale, place))
 if others and not R.home(sim, place): facts = ["Shared with " + ", ".join(others.map(func(o): return sim.label(o.id)))] + facts
 for w in facts:
  var h = 21 * ceili(w.length() / 41.0) + 3
  ui.txt(a, w, 8, y, 288, h, 14, ui.TEXT, false, 0, true)
  y += h
 var works = []
 for f in sim.players:
  if f.id != sim.p.id and not f.has("realm"): continue
  for k in R.stands(f, place): works.append([k, f])
 if works:
  ui.txt(a, "WHAT STANDS HERE", 8, y + 6, 288, 22, 13, ui.GOLD)
  y += 32
  for e in works:
   var b = ui.btn(a, "", 4, y, 292, 34, func(): pass, 2, R.STRUCTURES[e[0]][6])
   ui.icon(b, sim.Emblems.of(R.STRUCTURES[e[0]][7]), 6, 5, 24, Color(sim.CIVS[e[1].civ][7]))
   ui.fit(ui.txt(b, e[0], 38, 5, 150, 24, 15, ui.PALE), 150)
   ui.txt(b, "" if e[1].id == sim.p.id else sim.label(e[1].id), 186, 6, 100, 22, 12, Color("ff8a70") if e[1].id in sim.p.war else ui.MUTED, false, 2)
   y += 37
 var ships = []
 for f in sim.players: if f.has("realm"): for s in R.fleet_at(f, scale, place): ships.append([s, f])
 if ships:
  ui.txt(a, "FLEETS HERE", 8, y + 6, 288, 22, 13, ui.GOLD)
  y += 32
  for e in ships:
   var s = e[0]
   var mine = e[1].id == sim.p.id
   var b = ui.btn(a, "", 4, y, 292, 38, func(): if mine: app.pick_fleet(s.unit.uid), 3 if mine and app.fleet_sel == s.unit.uid else 0, "Take this fleet in hand" if mine else "Belongs to " + sim.label(e[1].id))
   ui.icon(b, sim.Emblems.of(sim.title(s.unit.kind)), 6, 7, 24, Color(sim.CIVS[e[1].civ][7]))
   ui.fit(ui.txt(b, sim.unit_name(s.unit), 38, 3, 160, 22, 14, ui.PALE), 160)
   ui.txt(b, "%d HP" % s.unit.hp, 206, 4, 78, 22, 12, Color("ff8a70") if e[1].id in sim.p.war else ui.MUTED, false, 2)
   ui.meter(b, 38, 28, 244, s.unit.hp * 0.01, Color("93c487"))
   y += 42
 return y

## A small stage with one figure on it, turning slowly.
static func portrait(ui, parent, x, y, w, h, figure):
 var hold = ui.put(parent, SubViewportContainer.new(), x, y, w, h)
 hold.stretch = true
 var vp = SubViewport.new()
 vp.own_world_3d = true
 vp.msaa_3d = Viewport.MSAA_4X
 vp.size = Vector2i(w, h)
 hold.add_child(vp)
 for l in [[Vector3(-0.6, 0.6, 0), "fff0d8", 1.4], [Vector3(-0.4, -2.4, 0), "8fb4ff", 0.9]]:
  var sun = DirectionalLight3D.new()
  vp.add_child(sun)
  sun.rotation = l[0]
  sun.light_color = Color(l[1])
  sun.light_energy = l[2]
 var world = WorldEnvironment.new()
 world.environment = Environment.new()
 world.environment.background_mode = Environment.BG_COLOR
 world.environment.background_color = Color("16202e")
 world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 world.environment.ambient_light_color = Color("c8d2e4")
 world.environment.ambient_light_energy = 0.45
 vp.add_child(world)
 vp.add_child(figure)
 figure.rotation.y = -0.4
 var tw = figure.create_tween().set_loops()
 tw.tween_property(figure, "rotation:y", 0.5, 3.5).set_trans(Tween.TRANS_SINE)
 tw.tween_property(figure, "rotation:y", -0.4, 3.5).set_trans(Tween.TRANS_SINE)
 var cam = Camera3D.new()
 vp.add_child(cam)
 cam.fov = 30
 cam.position = Vector3(0, 0.62, 2.35)
 cam.look_at_from_position(cam.position, Vector3(0, 0.5, 0))

## Your people on every map, and what this one yields.
static func realm(app, a, scale, from):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var r = R.state(f)
 var at = [from]
 var say = func(words, col = ui.TEXT, h = 24, size = 14):
  ui.txt(a, words, 10, at[0], 290, h, size, col, false, 0, true)
  at[0] += h
 var alarms = []
 if scale == "planetary" and sim.turn - r.storm < 3: alarms.append("Solar storm: no energy for %s" % turns(3 - sim.turn + r.storm))
 if scale == "stellar": for k in r.raid: alarms.append("Raiders hold %s   ·   strength %d" % [k, r.raid[k]])
 if scale == "galactic" and r.hush: alarms.append("The Hush holds %d of %d clusters" % [r.hush.size(), sim.cosmos.nodes.size()])
 for e in alarms:
  ui.btn(a, e, 8, at[0], 292, 32, func():
   if scale == "stellar": for k in r.raid: if k in e: app.pick_place(k), 5, "Send a fleet there or raise a bastion" if scale == "stellar" else "", 13)
  at[0] += 38
 var c = sim.Townships.census(sim, f)
 say.call("ALL YOUR PEOPLE", ui.GOLD, 24, 13)
 for e in [["Home world", c.home], ["Other worlds", c.planetary], ["Among the stars", c.stellar], ["Other galaxies", c.galactic]]:
  if e[1] < 1.0 and e[0] != "Home world": continue
  ui.txt(a, e[0], 10, at[0], 160, 22, 14, ui.TEXT)
  ui.txt(a, "%d residents" % e[1], 170, at[0], 130, 22, 14, ui.PALE, false, 2)
  at[0] += 22
 at[0] += 4
 say.call(R.SCALES[scale][0] + ". " + R.SCALES[scale][3], ui.SEA, 44, 13)
 say.call("WHAT IT YIELDS", ui.GOLD, 24, 13)
 match scale:
  "planetary": say.call("%d works   ·   %d worlds surveyed   ·   %+d energy a turn" % [r.built.values().reduce(func(s, e): return s + e.size(), 0), f.space.probed.size(), R.income(sim, f).Energy], ui.TEXT, 40)
  "stellar": say.call("%d systems claimed   ·   the next costs %d antimatter   ·   %+.1f a turn" % [r.claims.size(), R.claim_cost(f), R.income(sim, f).Antimatter], ui.TEXT, 40)
  "galactic": say.call("%d of %d clusters joined to home by open filaments   ·   %+d dark energy a turn" % [R.network(sim, f).size(), sim.cosmos.nodes.size(), R.income(sim, f)["Dark energy"]], ui.TEXT, 40)
 say.call("At home:  +%d food,  +%d production,  +%d science" % [R.yields(sim, f, "food"), R.yields(sim, f, "prod"), R.yields(sim, f, "sch")], ui.SEA, 24, 13)
 var far = sim.Aliens.exotics(sim, f)
 if far: say.call("Goods from other worlds: %s. Each brings 2 gold a turn and a little happiness to every city" % ", ".join(far), ui.SEA, 20 + 18 * ceili(far.size() / 2.0), 13)
 at[0] += 6
 say.call("UNDER WAY", ui.GOLD, 24, 13)
 var jobs = []
 for w in r.work: if R.PROJECTS[w.kind][0] == scale: jobs.append([w.kind, w.place, w.get("since", w.due - R.PROJECTS[w.kind][5]), w.due])
 for j in r.get("yard", []): if j.due >= 0 and R.costs(sim, j.kind)[0] == scale: jobs.append([j.kind, j.place, j.since, j.due])
 if scale == "planetary": for m in f.space.missions: jobs.append([m.kind, m.target, m.launched, m.arrive])
 if scale == "stellar": for v in f.stars.get("voyages", []): jobs.append([v.get("kind", "Voyage"), v.target, v.get("launched", sim.turn), v.get("arrive", sim.turn + 1)])
 if scale == "galactic": for e in f.stars.get("expeditions", []): jobs.append(["Expedition", e.target, e.get("launched", sim.turn), e.get("arrive", sim.turn + 1)])
 if not jobs: say.call("Nothing. Choose a place and give it work under Production.", ui.MUTED, 24, 13)
 for j in jobs:
  var b = ui.btn(a, "", 6, at[0], 294, 42, app.pick_place.bind(j[1]), 0, "Look at " + j[1])
  ui.icon(b, sim.Emblems.of(R.STRUCTURES[j[0]][7] if R.STRUCTURES.has(j[0]) else sim.title(j[0])), 8, 7, 26)
  ui.fit(ui.txt(b, "%s   ·   %s" % [j[0], j[1]], 42, 1, 176, 24, 14, ui.PALE), 176)
  ui.txt(b, turns(maxi(1, j[3] - sim.turn)), 212, 1, 76, 24, 13, ui.SEA, false, 2)
  ui.meter(b, 42, 30, 244, float(sim.turn - j[2]) / maxf(1.0, j[3] - j[2]), ui.GOLD)
  at[0] += 47
 at[0] += 6
 if scale == "galactic":
  say.call("HOW IT WORKS", ui.GOLD, 24, 13)
  say.call("Chart galaxies, then raise filament gates. A gate opens its cluster and the filaments leading from it. Charted galaxies joined to home send dark energy. The Hush closes clusters one by one: beacons hold it off, the Lantern drives it back and the Rekindling ends it.", ui.TEXT, 150, 14)
 if true:
  say.call("YOUR FLEETS", ui.GOLD, 24, 13)
  var ships = r.fleet.filter(func(s): return s.scale == scale)
  if not ships: say.call("Select any unit on the planet and choose Send to orbit, or build ships at an orbital shipyard." if scale == "planetary" else "None yet. Build ships at a shipyard here, or bring them up from the map below.", ui.MUTED, 44, 13)
  for s in ships:
   var b = ui.btn(a, "", 6, at[0], 294, 45, app.pick_fleet.bind(s.unit.uid), 3 if app.fleet_sel == s.unit.uid else 0, "Take this fleet in hand")
   ui.icon(b, sim.Emblems.of(sim.title(s.unit.kind)), 8, 8, 28)
   ui.fit(ui.txt(b, sim.unit_name(s.unit), 44, 2, 170, 22, 14, ui.PALE), 170)
   ui.txt(b, ("To %s   ·   %s" % [sim.Armada.goal_of(s), turns(maxi(1, sim.Armada.due_of(s) - sim.turn))]) if s.to else "At " + s.at, 44, 22, 240, 20, 12, ui.SEA if s.to else ui.MUTED)
   ui.txt(b, "%d HP" % s.unit.hp, 212, 2, 74, 22, 12, ui.MUTED, false, 2)
   at[0] += 49
 return at[0]

## Interstellar neighbours: who they are, relations, treaties and messages in flight at light speed.
## Everyone met out here, with their ruler, how they stand with you and what can be said to them.
static func contacts(app, a, y, scale = "stellar"):
 var ui = app.ui
 var sim = app.sim
 var F = sim.Starfolk
 var f = sim.p
 var c = sim.ties.contacts(f)
 var all = {"empire": [], "port": [], "corsair": [], "": []}
 for name in c.keys() + F.all(sim).keys().filter(func(n): return not c.has(n) and F.live(sim, n) and F.known(sim, f, n)):
  var e = F.row(sim, name)
  if e and (e.get("fallen", false) or scale == "planetary" and e.scale != scale): continue
  if scale != "planetary" or e: all[e.kind if e else ""].append(name)
 if scale != "planetary" and all.values().all(func(v): return v.is_empty()):
  ui.txt(a, "PEOPLES AMONG THE STARS", 8, y, 288, 24, 13, ui.GOLD)
  ui.txt(a, "Survey systems with warp probes to meet whoever lives among the stars." if sim.galaxy.polities else "This campaign has no other life among the stars.", 8, y + 28, 290, 60, 14, ui.MUTED, false, 0, true)
  return y + 88
 for kind in ["empire", "port", "corsair", ""]:
  if all[kind].is_empty(): continue
  ui.txt(a, {"empire": "PEOPLES AMONG THE STARS", "port": "FREE PORTS", "corsair": "CORSAIRS", "": "FREE COLONIES"}[kind], 8, y, 288, 24, 13, ui.GOLD)
  y += 28
  for name in all[kind]: y = folk_card(app, a, y, name, kind)
 return y

static func folk_card(app, a, y, name, kind):
 var ui = app.ui
 var sim = app.sim
 var F = sim.Starfolk
 var f = sim.p
 var e = F.row(sim, name)
 var row = sim.ties.contacts(f).get(name, {"rel": 0, "treaties": [], "pending": []})
 var q = sim.galaxy.polity(name)
 var x = 94 if e else 6
 var tone = Color(e.color) if e else (Color(q.color) if q else ui.GOLD)
 if e: portrait(ui, a, 2, y, 84, 104, sim.Aliens.figure(F.body(sim, name)))
 ui.fit(ui.txt(a, name, x, y, 296 - x, 26, 17, tone, true), 294 - x)
 var said = ""
 var words = ""
 match kind:
  "empire":
   var mood = F.TEMPERS[e.temper]
   ui.fit(ui.txt(a, "%s   ·   %s" % [e.leader, mood[0]], x, y + 24, 296 - x, 20, 12, ui.SEA), 294 - x)
   words = "%s   ·   %+d\n%s Age   ·   %d star%s\n%s" % ["At war" if e.war.has(f.id) else ("Friendly" if row.rel >= 30 else ("Wary" if row.rel <= -20 else "Neutral")), row.rel, sim.AGES[sim.Aliens.age(sim, q)], e.stars.size() + 1, "s" if e.stars else "", ", ".join(row.treaties) if row.treaties else "No treaties"]
   said = "“%s”  %s." % [mood[4 if e.war.has(f.id) or row.rel <= -30 else (3 if row.rel >= 30 else 2)], F.CARES[mood[1]]]
  "port":
   var lord = F.patron(sim, name)
   ui.fit(ui.txt(a, "%s   ·   %s" % [e.leader, e.trade], x, y + 24, 296 - x, 20, 12, ui.SEA), 294 - x)
   words = "%s\n%d envoys of yours\n%s" % ["At war" if e.war.has(f.id) else ("You are its patron" if lord == f.id else ("Patron: " + sim.label(lord) if lord >= 0 else "No patron yet")), e.envoys.get(f.id, 0), F.PORTS[e.trade][1] + " for its patron"]
   if F.want_words(sim, f, name): said = "Asks of you: %s. Two envoys and 20 gold in return." % F.want_words(sim, f, name)
  "corsair":
   ui.fit(ui.txt(a, e.leader, x, y + 24, 296 - x, 20, 12, ui.SEA), 294 - x)
   var calm = e.truce.get(f.id, -1) - sim.turn
   words = "%s\nShips %d   ·   %d gold in the hold\n%s" % ["Leaves you alone for %s" % turns(calm) if calm > 0 else "Raids your lanes", e.fleet.size(), e.loot, "Den at " + e.seat if f.stars.probed.has(e.seat) or f.space.probed.has(e.seat) else "Its den has not been found"]
  _: words = "Relations %+d\n%s" % [row.rel, ", ".join(row.treaties) if row.treaties else "No treaties"]
 ui.txt(a, words, x, y + (44 if e else 26), 296 - x, 62, 12, ui.TEXT, false, 0, true)
 y += 108 if e else 76
 if said:
  var h = 18 * ceili(said.length() / 44.0) + 4
  ui.txt(a, said, 6, y, 292, h, 13, ui.MUTED, false, 0, true)
  y += h + 2
 var seat = e.seat if e else row.get("system", "")
 if e and kind != "corsair" or seat and f.stars.probed.has(seat) or e and f.space.probed.has(seat):
  ui.btn(a, "Go to " + seat, 4, y, 291, 30, app.fly_to.bind(e.scale if e else "stellar", seat), 0, "", 13)
  y += 36
 var k = 0
 var button = func(label, tip, bar, act, tone_ = 0):
  var b = ui.btn(a, label, 4 + (k % 2) * 147, y + int(k / 2) * 38, 143, 32, act if bar == "" else Callable(), tone_, bar if bar else tip, 12)
  b.clip_text = true
 for t in sim.ties.PROPOSALS if kind in ["empire", ""] and not (e and e.war.has(f.id)) else {}:
  if t in row.treaties or q and t == "Greetings" and row.rel > q.temper: continue
  if q and not sim.Aliens.radio(sim, q) and t not in ["Greetings", "Trade compact"]: continue
  var waiting = row.pending.any(func(m): return m.kind == t)
  button.call(t + ("  ·  sent" if waiting else ""), "%s. The reply takes %s" % [sim.ties.PROPOSALS[t].tip, turns(sim.ties.reply_turns(sim, f, q) if q else 2)], "Awaiting their reply" if waiting else "", app.send_proposal.bind(name, t))
  k += 1
 for t in F.acts(sim, f, name) if e else []:
  button.call(t[1], t[2], t[3], app.starfolk_act.bind(name, t[0]), 5 if t[0] == "war" else 0)
  k += 1
 return y + 38 * ceili(k / 2.0) + 12

## What threatens you out here: storms on their way, places under siege, dens nearby. A click goes there.
static func alarms(app, scale):
 var ui = app.ui
 var sim = app.sim
 var f = sim.p
 var list = []
 for e in sim.Tempests.all(sim): if sim.Tempests.seen(sim, f, e):
  var row = sim.Tempests.KINDS[e.kind]
  list.append(["../production/" + row[9], Color(row[10]), sim.Tempests.words(sim, e), row[11], e.scale, e.place])
 for k in sim.Realms.state(f).raid:
  var on = "planetary" if sim.sky_of(k).find(k) else ("galactic" if sim.cosmos.find(k) >= 0 else "stellar")
  var who = f.realm.get("raid_by", {}).get(k, ["Raiders", 0])[0]
  list.append(["../production/rebel", Color("ff7a5a"), "%s hold %s" % [who, k], "Nothing is made there until a warship of yours drives them off", on, k])
 if list.is_empty(): return
 var many = mini(4, list.size())
 var d = ui.panel(app.hud, 380, 150, 680, 8 + 30 * many, Color("0c1622d8"), Color(1.0, 0.55, 0.35, 0.7), 4)
 d.name = "SpaceAlarms"
 for j in many:
  var e = list[j]
  var b = ui.btn(d, "", 5, 5 + 30 * j, 670, 27, app.fly_to.bind(e[4], e[5]), 2, e[3])
  ui.icon(b, e[0], 7, 3, 20, e[1])
  ui.fit(ui.txt(b, e[2] + ("   ·   and %d more" % (list.size() - many) if j == many - 1 and list.size() > many else ""), 36, 3, 626, 21, 13, ui.PALE), 624)

const INFO = {"Ruins": "Rubble where a world used to be. In time it can be gathered into a new one.", "Void": "Nothing. A galaxy was here.", "Star": "Everything here lives by its light. Collectors turn it into energy.", "Terrestrial": "Rocky world. Surface sites can host outposts and later colonies.", "Gas giant": "Hydrogen giant. Fuel can be skimmed from its atmosphere.", "Ice giant": "Cold giant of water and methane ices.", "Dwarf": "Small icy world at the edge of the system.",
 "Belt": "Thousands of metal and stone fragments. Rich ground for foundries.", "Comet": "An icy wanderer on a long ellipse.", "Moon": "Natural satellite. Low gravity makes it a stepping stone.", "Home": "Your world. Stations and fleets circle it.",
 "Black hole": "A collapsed star. Its spin can be tapped, and its pull bends every lane nearby.", "Nebula": "A cloud of gas and dust where stars are born.", "Neutron star": "The dense ember of an exploded star, ticking like a clock.", "Star cluster": "Hundreds of young stars packed close together.", "Binary": "Two stars orbit one another."}

## The right side: what lies in the stores of this place, as beside a city.
static func right(app, place):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var near = R.home(sim, place)
 var d = ui.panel(app.hud, 1082, 114, 340, 520, ui.INK, ui.LINE, 4)
 d.name = "PlaceStores"
 ui.fit(ui.txt(d, "Stockpile of " + place, 14, 6, 312, 30, 18, ui.PALE, true), 310)
 var a = ui.scroll(d, 8, 40, 330, 472, 10)
 var y = 0
 for e in [["ALL CITIES TOGETHER" if near else "IN STORE HERE", place]] + ([] if near else [["AT HOME", sim.system.bodies[2].name]]):
  ui.txt(a, e[0], 4, y, 306, 20, 11, ui.GOLD)
  y += 24
  var lies = R.lying(sim, f, e[1])
  if e[1] != place: for m in lies.keys(): if m not in ["Energy", "Components", "Helium-3", "Antimatter", "Dark energy"]: lies.erase(m)
  if lies.is_empty():
   ui.txt(a, "Nothing yet. A merchant's route brings supplies.", 4, y, 306, 24, 13, ui.MUTED)
   y += 30
  y = squares(app, a, lies, y, e[1]) + 10
 a.custom_minimum_size.y = y + 10

## The freight that comes and goes, and merchants waiting for a route.
static func trade(app, a, scale, place):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var y = 0
 var near = R.home(sim, place)
 var fleet_ = R.state(f).fleet
 for s in fleet_.filter(func(s): return R.trader(s) and not s.has("route") and not s.to and s.scale == scale):
  ui.btn(a, "Merchant at %s   ·   choose a route" % s.at, 4, y, 304, 38, func(): app.pick_fleet(s.unit.uid); app.route_begin(), 1, "Take this merchant in hand and weigh a route", 13)
  y += 44
 ui.txt(a, "TRADE ROUTES", 8, y, 288, 24, 13, ui.GOLD)
 y += 28
 var runs = fleet_.filter(func(s): return s.has("route") and (s.route.a == place or s.route.b == place or near and (R.home(sim, s.route.a) or R.home(sim, s.route.b))))
 for s in runs:
  var d = ui.btn(a, "", 4, y, 304, 62, app.pick_fleet.bind(s.unit.uid), 0, "Go to this merchant")
  ui.icon(d, sim.Emblems.of("Merchant"), 9, 11, 26)
  ui.fit(ui.txt(d, "%s   ↔   %s" % [s.route.a, s.route.b], 44, 3, 250, 24, 14, ui.PALE), 248)
  ui.fit(ui.txt(d, "Held up by the enemy" if R.shut(sim, f, s) else "%s   ·   %s in %s" % [aboard(s), s.to, turns(maxi(1, s.due - sim.turn))], 44, 25, 250, 20, 12, ui.SEA), 248)
  ui.meter(d, 44, 50, 250, float(sim.turn - s.since) / maxf(1.0, s.due - s.since), ui.GOLD)
  y += 67
 if runs.is_empty():
  ui.txt(a, "None here. Build a merchant under Production, take it in hand and open a route. What lies in a place stays there until one carries it.", 8, y, 292, 66, 13, ui.MUTED, false, 0, true)
  y += 70
 return y

## What a place holds, in the same squares a city's stores are kept in.
static func squares(app, a, lies, y, place):
 var keys = lies.keys()
 for i in keys.size():
  var m = keys[i]
  Stores.square(app, a, i, y, {"Energy": "Power", "Components": "Workshop", "Dark energy": "Star"}.get(m, "res/" + m), str(int(lies[m])), "%s   ·   %d on %s" % [m, lies[m], place], Callable(), false).modulate = Color.WHITE
 return y + ceili(keys.size() / 5.0) * 66

static func aboard(s):
 var out = []
 for m in s.route.load: out.append("%d %s" % [s.route.load[m], m.to_lower()])
 return ", ".join(out) if out else "Empty"

## The fleet in hand, in the same box at the bottom as any unit on the ground.
static func fleet(app, scale):
 var s = app.fleet_now()
 if s == null or app.fleet_here() == null: return
 var sim = app.sim
 var ui = app.ui
 var R = sim.Realms
 var A = sim.Armada
 var arm = A.weapon(sim, s.unit.kind)
 var f = sim.p
 var acts = []
 var words = "Right-click a place to move there, or an enemy to attack. Point at it first to see the way."
 if arm: words = "%s   ·   %s" % [sim.Doom.ARMS[s.unit.kind][5], sim.Doom.platform(sim, f, s) + " will aim it" if sim.Doom.platform(sim, f, s) else "needs a warship or battery beside it"]
 if app.fleet_aim: words = "Click the place it should go to. Rings mark what one leg can reach."
 if app.doom_aim: words = "Click what it should destroy. Red rings mark what it can reach."
 if s.to: words = "Bound for %s   ·   %s left" % [A.goal_of(s), turns(maxi(1, A.due_of(s) - sim.turn))]
 if s.to and s.get("path", []): acts.append(["Close", "Stop at " + s.to, app.fleet_halt, 0, "Breaks off the voyage at the next stop."])
 acts.append(["Move", "Move", app.fleet_aiming if not s.to else Callable(), 3 if app.fleet_aim else 1, "Then click a place on the map. A right click does the same." if not s.to else "Still under way"])
 var trader = R.trader(s)
 if trader:
  if s.has("route"):
   words = "%s   ↔   %s   ·   %s   ·   %s in %s" % [s.route.a, s.route.b, aboard(s), s.to, turns(maxi(1, s.due - sim.turn))]
   acts = [["Close", "End the trade route", app.route_stop, 0, "The cargo is put down and the merchant is free again."]]
  else: acts.append(["res/Gold" if ResourceLoader.exists("res://art/icons/res/Gold.svg") else "Trade", "Open a trade route", app.route_begin if not s.to else Callable(), 3 if app.route_draft else 1, "Choose where to trade, what to carry, and see what it would earn."])
 var folk = R.settler(s)
 if folk:
  if not s.to: words = "Settlers. Send them to a world, a star or a galaxy where nobody lives, and settle it."
  var bar = A.found_check(sim, f, s)
  acts.append(["Home", "Land and settle" if scale == "planetary" else "Settle here", (app.settle_down.bind(s) if scale == "planetary" else app.fleet_found) if bar == "" else Callable(), 1, bar if bar else ("Goes down to %s, where you choose the ground for the town." % s.at if scale == "planetary" else "Your people make %s their own." % s.at)])
 if arm:
  var bar = sim.Doom.ready(sim, f, s)
  var row = sim.Doom.ARMS[s.unit.kind]
  if row[3] == "City":
   var prey = sim.Doom.targets(sim, f)
   app.doom_pick = clampi(app.doom_pick, 0, maxi(0, prey.size() - 1))
   var c = prey[app.doom_pick] if prey else null
   if bar == "": bar = sim.Doom.check(sim, f, s, s.at, c)
   if prey: ui.choose(app.hud, 772, 612, 300, 34, prey.map(func(q): return "%s   ·   %s" % [q.name, sim.label(q.owner)]), app.doom_pick, func(i): app.doom_pick = i; app.rebuild(), "The city to fire on")
   if s.unit.kind == "Disaster engine": ui.choose(app.hud, 555, 612, 211, 34, sim.Doom.STORMS, app.storm_pick, func(i): app.storm_pick = i; app.rebuild(), "Which disaster to loose")
   acts.append(["Bomb", "Fire on " + c.name if c else "Fire", app.doom_fire if bar == "" else Callable(), 5 if bar == "" else 0, bar if bar else row[5] + (". An act of war" if c.owner not in f.war else "") + "."])
  else: acts.append(["Bomb", "Choose a target", app.doom_aiming if bar == "" else Callable(), 5 if bar == "" else 0, bar if bar else row[5] + ". An act of war against whoever is there."])
 elif A.warship(sim, s):
  var here = app.place_now()
  if A.strike_check(sim, f, s, here): here = s.at
  var no = A.strike_check(sim, f, s, here)
  acts.append(["Bomb", "Attack" + (" at " + here if no == "" else ""), app.fleet_strike.bind(here) if no == "" else Callable(), 5 if no == "" else 0, no if no else A.odds(sim, f, s, here)])
  acts.append(["Guard", "On guard" if s.get("guard", false) else "Guard", app.fleet_guard if not s.to else Callable(), 3 if s.get("guard", false) else 0, "+30% strength in defense until it moves or attacks."])
  var below = R.marks(sim, f, s)
  if below:
   app.bomb_pick = mini(app.bomb_pick, below.size() - 1)
   var c = below[app.bomb_pick]
   no = R.bombard_check(sim, f, s, c)
   var e = R.fuel(f)
   ui.choose(app.hud, 861, 612, 211, 34, below.map(func(q): return q.name), app.bomb_pick, func(i): app.bomb_pick = i; app.rebuild(), "The city to fire on")
   acts.append(["Target", "Bombard " + c.name, app.fleet_bombard.bind(c) if no == "" else Callable(), 5 if no == "" else 0, no if no else "Fires on the city below%s. A battery or planetary defense blunts it and fires back." % (" for %d %s" % [e[1], e[0].to_lower()] if e[1] else "")])
 var doors = A.beyond(sim, f, s)
 if doors: acts.append(["../production/splitgate", "Step through the gate", app.gate_step, 3 if app.gate_open else 1, "Any other gate of yours is one turn away: " + ", ".join(doors.slice(0, 4))])
 if doors and app.gate_open:
  var g = ui.panel(app.hud, 780, 606 - 38 * mini(8, doors.size()), 290, 8 + 38 * mini(8, doors.size()), ui.INK, ui.GOLD, 4)
  for j in mini(8, doors.size()): ui.fit(ui.btn(g, doors[j] + ("   ·   " + sim.galaxy.place_of(doors[j]) if scale == "stellar" and sim.galaxy.place_of(doors[j]) != sim.galaxy.place_of(s.at) else ""), 6, 6 + 38 * j, 278, 34, app.gate_to.bind(doors[j]), 0, "", 13), 278)
 if scale == "planetary" and sim.UNITS.has(s.unit.kind):
  var no = R.land_check(sim, f, s) if not s.has("route") else "Close its trade route first"
  acts.append(["Skip" if folk else "Home", "Return to the planet", app.fleet_land if no == "" else Callable(), 0, no if no else "Lands beside one of your cities."])
 for up in [true, false]:
  if up and scale == "galactic" or not up and scale == "planetary": continue
  var no = A.shift_check(sim, f, s, up)
  acts.append(["Star" if up else "Space", ("Leave for the stars" if scale == "planetary" else "Leave the galaxy") if up else ("Enter the star system" if scale == "stellar" else "Enter " + s.at), app.fleet_shift.bind(up) if no == "" else Callable(), 0, no if no else ("Rises to the next map." if up else "Goes down to the map below.")])
 acts.append(["Pin", "Go to it", func(): app.pick_place(s.at), 0, "Centers the map on this fleet."])
 acts.append(["Delete", "Press again to disband" if app.confirming == s.unit.uid else "Disband", app.fleet_disband, 5, "Removes this unit for good. Nothing is refunded."])
 var d = ui.panel(app.hud, 289, 652, 862, 140, ui.INK, ui.LINE, 6)
 d.name = "FleetCommands"
 ui.block(d, 1, 1, 260, 138, Color("2f9a955c"))
 ui.block(d, 260, 12, 1, 116, ui.LINE)
 ui.icon(d, sim.Emblems.of(sim.title(s.unit.kind)), 15, 13, 31)
 ui.fit(ui.txt(d, sim.unit_name(s.unit), 56, 8, 194, 36, 18, ui.PALE, true), 192)
 ui.txt(d, "HP  %d" % s.unit.hp, 16, 48, 85, 23, 15, ui.TEXT)
 ui.txt(d, "Under way" if s.to else ("Acted" if s.get("spent", -1) == sim.turn else ("On guard" if s.get("guard", false) else "Ready")), 85, 48, 157, 23, 14, ui.SEA, false, 2)
 ui.meter(d, 16, 76, 226, s.unit.hp * 0.01, Color("93c487"))
 ui.txt(d, "Holds  %d of %d goods" % [R.LOAD, R.HOLD] if trader else ("One use" if arm and not sim.Doom.ARMS[s.unit.kind][4] else "Strength  %d" % R.might(sim, f, s)), 16, 88, 136, 25, 15)
 ui.txt(d, "Tank  %d" % s.get("tank", 0), 141, 88, 101, 25, 15, ui.TEXT, false, 2)
 if s.to: ui.meter(d, 16, 120, 226, float(sim.turn - s.since) / maxf(1.0, s.due - s.since), ui.GOLD)
 ui.glyph(d, "Close", 821, 7, 33, 31, app.pick_fleet.bind(-1), "Deselect", 2, 16)
 ui.fit(ui.txt(d, words, 276, 7, 540, 30, 14, ui.MUTED), 540)
 var info = ui.panel(app.hud, 289, 552, 330, 92, ui.INK, ui.GOLD, 4, false)
 info.visible = false
 var name = ui.txt(info, "", 14, 7, 302, 25, 17, ui.PALE, true)
 var text = ui.txt(info, "", 14, 33, 302, 54, 14, ui.TEXT, false, 0, true)
 text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
 for k in acts.size():
  var a = acts[k]
  var x = 276 + 74 * k
  var b = ui.glyph(d, a[0], x, 48, 66, 66, a[2], "", a[3] if a[2].is_valid() or a[3] != 1 else 0, 34)
  if b.disabled: b.modulate.a = 0.48
  b.mouse_entered.connect(func():
   name.text = a[1]
   text.text = a[4]
   info.position.x = clampf(289 + x + 33 - 165.0, 289.0, 821.0)
   info.visible = true)
  b.mouse_exited.connect(func(): info.visible = false)

# ---- the three maps

static func solar(app):
 var sim = app.sim
 var sys = app.orrery.system
 top(app, "planetary")
 var place = app.body_sel
 if place != sys.key and sys.find(place) == null: return
 var kind = sim.Realms.kind(sim, "planetary", place)
 var f = sim.p
 var b = sys.find(place) if place != sys.key else {}
 var host = sys.parent_of(place) if place != sys.key else null
 var facts = [INFO.get(kind, "")]
 if b.get("living", false):
  facts = [b.nature.words + ".", "A living world. Its seas, plants and beasts are like nothing at home."]
  var goods = sim.Aliens.goods(sim, sys.star.name)
  if goods: facts.append("Goods: " + ", ".join(goods.map(func(g): return "%s (like %s)" % [g.name, g.like.to_lower()])))
  if goods: facts.append("Country: " + ", ".join(goods.map(func(g): return g.biome)))
 if b.has("period"): facts.append("Year: %.1f turns" % b.period)
 if kind not in ["Home", "Star"]:
  var plan = sys.transfer(place, sim.turn)
  facts.append("Transfer: %s" % turns(plan[0]) + ("   ·   window opens in %d" % plan[1] if plan[1] else "   ·   window open"))
 if f.space.probed.has(place): facts.append("Surveyed")
 if f.space.sites.has(place): facts.append("Site: " + f.space.sites[place])
 var missions = []
 if kind in ["Terrestrial", "Moon", "Dwarf"]: missions.append(["Go to the surface", "Atlas", "Look around, raise cities and remake the world", "", app.open_surface.bind(place)])
 for k in sys.MISSIONS:
  var m = sys.MISSIONS[k]
  if kind not in m[3] or k == "Colony": continue
  if f.space.missions.any(func(e): return e.target == place and e.kind == k) or k == "Probe" and f.space.probed.has(place) or f.space.sites.get(place, "") == k: continue
  missions.append([k, sim.Emblems.of({"Probe": "Satellite", "Mining station": "Mine", "Colony": "Settler", "Outpost": "Lunar port"}.get(k, "Orbital station")), "%d component%s   ·   %s" % [m[1], "" if m[1] == 1 else "s", m[2]], sim.mission_check(k, place), app.send_mission.bind(k)])
 var under = {"Home": "Terrestrial", "Star": "Class %s star" % sys.star["class"]}.get(kind, kind) + ("   ·   moon of " + host.name if host else ("   ·   %.2f AU" % b.a if b.has("a") else ""))
 left(app, "planetary", place, "Home world" if kind == "Home" else (sys.star.name if place == sys.key else place), under, missions, facts)
 right(app, place)

static func galaxy(app):
 var sim = app.sim
 var gx = sim.galaxy
 var f = sim.p
 var st = f.stars
 top(app, "stellar")
 var i = gx.find(app.star_sel)
 if i < 0: return
 var sys = gx.systems[i]
 var seen = st.probed.has(sys.name) or i == gx.home
 var facts = [INFO[sys.kind]] if INFO.has(sys.kind) and sys.kind != "Star" else []
 if sys.has("in"): facts.append("In %s, another galaxy" % sys["in"])
 elif i != gx.home: facts.append("%d light years from home   ·   messages take %s" % [int(gx.distance(i)), turns(gx.voyage(i, "Warp probe")[1])])
 facts.append(("%d worlds, %d living" % [sys.worlds, sys.habitable]) if seen else "Nobody has looked at it yet")
 if seen and i != gx.home:
  var goods = sim.Aliens.goods(sim, sys.name)
  if goods: facts.append("Goods: " + ", ".join(goods.map(func(g): return g.name)))
 if st.colonies.has(sys.name):
  var cs = sim.colony_state(f, sys.name)
  facts.append("Colony, %s old%s" % [turns(cs.age), "   ·   autonomous: its culture has drifted from home" if cs.autonomous else ""])
 var q = gx.polity_of(i)
 if q: facts.append(("Sphere of the " + q.name) if sim.ties.contacts(f).has(q.name) else "Inside a foreign sphere, not yet contacted")
 if sim.Realms.state(f).claims.has(sys.name): facts.append("Claimed by your people")
 var missions = []
 missions.append(["Enter the star system", "Space", "See its worlds, build there and send missions", "" if seen and sim.sky(sys.name).bodies else ("Survey it first" if not seen else "No worlds circle it"), app.enter_system.bind(sys.name)])
 if sys.has("in"): missions.append(["Back to the cosmic web", "Atlas", "Leave %s" % sys["in"], "", app.open_cosmos])
 if i != gx.home:
  missions.append(["Claim this system", "Pin", "%d antimatter   ·   +0.5 antimatter a turn and room to build" % sim.Realms.claim_cost(f), sim.Realms.claim_check(sim, f, sys.name), app.claim_system])
  for k in gx.VOYAGES:
   var v = gx.VOYAGES[k]
   # People go out as settlers, built and flown like any other ship.
   if k != "Warp probe" or seen or sys.has("in") or st.voyages.any(func(e): return e.target == sys.name): continue
   missions.append([k, sim.Emblems.of({"Warp probe": "Satellite", "Generation ship": "Star ark"}.get(k, "Settler")), "%d components   ·   %s   ·   %s" % [v[1], turns(gx.voyage(i, k)[0]), v[3]], sim.voyage_check(k, sys.name), app.send_voyage.bind(k)])
 if st.colonies.has(sys.name) and sim.colony_state(f, sys.name).autonomous and sys.name not in st.get("charters", []): missions.push_front(["Grant a charter", "Government", "20 gold   ·   an autonomous colony without one may declare independence", "", app.grant_charter.bind(sys.name)])
 left(app, "stellar", sys.name, sys.name if i != gx.home else "Home system", sys.kind if sys.kind != "Star" else "Class %s star" % sys.cls, missions, facts)
 right(app, sys.name)

static func cosmos(app):
 var sim = app.sim
 var cs = sim.cosmos
 var f = sim.p
 var known = sim.has("Space Navigation")
 top(app, "galactic")
 var i = cs.find(app.web_sel)
 if i < 0: return
 var g = cs.galaxies[i]
 var R = sim.Realms
 var node = R.node_of(sim, g.name)
 var chart = f.stars.get("charted", {})
 var facts = ["Home. Filaments of galaxies run out from here between vast empty voids."] if i == 0 else ["%d million light years away" % int(g.pos.length() * 3.26)]
 if chart.has(g.name): facts.append("Charted on turn %d   ·   +3 science" % chart[g.name])
 facts.append("The Hush holds this cluster" if node in R.state(f).hush else ("This cluster is joined to home" if R.network(sim, f).has(node) else "No open filament leads here yet"))
 facts.append("%s" % {"Spiral": "Arms of young blue suns wind round an old yellow heart.", "Elliptical": "A vast ball of old stars, with hardly any gas left to make new ones.", "Lenticular": "A smooth disc whose arms faded long ago.", "Irregular": "Torn out of shape by its neighbours, and full of newborn suns.", "Dwarf": "Small and faint, with a few tens of systems worth the trip."}.get(g.kind, ""))
 var stars_ = sim.galaxy.inside(g.name)
 if i and g.name in sim.galaxy.entered: facts.append("%d systems, %d of them seen" % [stars_.size(), stars_.filter(func(x): return f.stars.probed.has(x.name)).size()])
 var missions = [["Go in among its stars", "Star", "Every galaxy has suns, worlds and peoples of its own", "" if app.galaxy_way() else "Chart it with an expedition, or send a craft", app.open_galaxy.bind(g.name)]] + ([["Wormhole expedition", "Space", "%d components   ·   %s   ·   charts this galaxy, +3 science" % [cs.EXPEDITION.components, turns(cs.turns_to(i))], cs.check(sim, f, g.name), app.launch_expedition]] if i and not chart.has(g.name) else [])
 left(app, "galactic", g.name, g.name if known or i == 0 or chart.has(g.name) else "Unnamed galaxy", g.kind + (" galaxy in a cluster" if g.cluster else " galaxy on a filament"), missions, facts)
 right(app, g.name)
