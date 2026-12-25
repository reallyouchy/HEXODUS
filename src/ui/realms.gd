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
 var w = 122
 # What lies in the store of the chosen place. Nothing is held in common out here.
 var at = app.place_now()
 var lies = R.lying(sim, f, at)
 var cells = []
 for e in [["Energy", "Power", "Moves fleets between worlds and raises the works there"], ["Helium-3", "res/Helium-3", "Fuel. One lets a crossing leave without waiting for a launch window, three bombard a city, and fusion plants burn it"],
  ["Antimatter", "res/Antimatter", "Moves fleets between stars, claims systems, feeds reactors and arms the heaviest bombardment"], ["Dark energy", "Star", "Flows home along open filaments"], ["Components", "Workshop", "Made in spaceports, orbital shipyards and by the space elevator"]]:
  if e[0] == "Antimatter" and not R.open(sim, f, "stellar") and not lies.has(e[0]) or e[0] == "Dark energy" and not R.open(sim, f, "galactic"): continue
  cells.append([e[0], e[1], str(lies.get(e[0], 0)), "", "In store at %s. %s" % ["home" if R.home(sim, at) else at, e[2]]])
 var bar = ui.panel(app.hud, 720 - cells.size() * 61, 101, cells.size() * 122, 32, ui.INK, ui.LINE, 4)
 for j in cells.size():
  var c = cells[j]
  var b = ui.btn(bar, "", j * 122 + 2, 2, 118, 28, func(): pass, 2, c[0] + "\n" + c[4])
  ui.icon(b, c[1], 8, 5, 18)
  ui.txt(b, c[2], 32, 2, 42, 24, 15, ui.PALE)
  ui.txt(b, c[3], 68, 3, 44, 22, 12, ui.SEA, false, 2)
 ui.btn(app.hud, "End turn", 1186, 722, 236, 70, app.space_turn, 1, "Space or Enter", 24, true)
 corner(app)
 if app.route_draft: route(app)
 fleet(app, scale)

## The four maps, from the ground to the web, let down from the Space button.
static func views(app, x):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var ways = [[sim.system.bodies[2].name if sim.system.bodies[2].name == "Earth" else "Planet", "Atlas", app.leave_solar, "", app.mode in ["play", "map"]],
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
   if e[4]: app.rebuild()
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

## The left side, as in a city: the name of the place, what it is working on, what waits behind that, and all it could take on.
static func left(app, scale, place, heading, under):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var tall = (746 if app.mini_shut else 620) - 116
 var d = ui.panel(app.hud, 18, 116, 340, tall, ui.INK, ui.LINE, 4)
 ui.block(d, 1, 1, 338, 60, Color("2f9a955c"))
 ui.icon(d, "Star" if scale == "stellar" else ("Home" if R.home(sim, place) else ("Atlas" if scale == "planetary" else "Space")), 14, 14, 32)
 ui.fit(ui.txt(d, heading, 58, 4, 270, 31, 21, ui.PALE, true), 268)
 ui.fit(ui.txt(d, under, 59, 34, 270, 22, 13, ui.MUTED), 268)
 ui.rule(d, 1, 61, 338)
 var line = R.queue(f, place)
 var y = 70
 if line.is_empty():
  ui.txt(d, "Nothing under way. Choose an order.", 14, y, 312, 24, 14, ui.MUTED)
  y += 28
 else:
  var j = line[0]
  var now = ui.panel(d, 14, y, 312, 52, ui.BLUE, ui.SEA)
  ui.icon(now, mark(sim, j.kind), 8, 3, 28)
  ui.fit(ui.txt(now, title(sim, j.kind), 42, 3, 150, 26, 16, ui.PALE, true), 148)
  if j.due >= 0:
   ui.txt(now, turns(maxi(1, j.due - sim.turn)), 184, 4, 90, 24, 14, ui.SEA, false, 2)
   ui.meter(now, 10, 34, 292, float(sim.turn - j.since) / maxf(1.0, j.due - j.since))
  else: ui.fit(ui.txt(now, R.dues(sim, f, R.costs(sim, j.kind), place), 10, 28, 292, 20, 12, Color("ff9783")), 290)
  ui.glyph(now, "Close", 278, 4, 28, 24, func(): R.cancel(sim, f, j); app.redraw_realm(), "Cancel this order   ·   what was paid comes back", 2, 14)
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
   if n > 1: ui.glyph(list, "Next", 248, at, 26, 24, func(): R.sooner(f, j); app.redraw_realm(), "Do this sooner", 2, 14)
   ui.glyph(list, "Close", 278, at, 26, 24, func(): R.cancel(sim, f, j); app.redraw_realm(), "Remove from queue", 2, 14)
  y += h
 var kind = R.kind(sim, scale, place)
 var works = R.STRUCTURES.keys().filter(func(k): return R.STRUCTURES[k][0] == scale and kind in R.STRUCTURES[k][4] and k not in R.stands(f, place))
 var groups = [["Works", works.filter(func(k): return k not in R.WONDERS)], ["Projects", R.PROJECTS.keys().filter(func(k): return R.PROJECTS[k][0] == scale and kind in R.PROJECTS[k][4])],
  ["Ships", R.ships(sim, f).filter(func(k): return R.ship_check(sim, f, k, place) == "") if scale == "planetary" else []], ["Wonders", works.filter(func(k): return k in R.WONDERS)]]
 var a = ui.scroll(d, 8, y + 4, 330, tall - 12 - y, 10)
 app.keep_scroll(a)
 var ry = 0
 for g in groups:
  if g[1].is_empty(): continue
  ui.txt(a, g[0].to_upper(), 8, ry + 6, 280, 24, 13, ui.GOLD)
  ry += 34
  for k in g[1]:
   var row = R.costs(sim, k)
   var why = R.plan_check(sim, f, k, place) if R.STRUCTURES.has(k) else (R.task_check(sim, f, k, place) if R.PROJECTS.has(k) else R.ship_check(sim, f, k, place))
   var poor = R.dues(sim, f, row, place) if why == "" else ""
   var gives = row[6] if R.STRUCTURES.has(k) else (row[7] if R.PROJECTS.has(k) else {"Merchant": "Trades between worlds", "Settler": "Founds a town on another world"}[k] if k in ["Merchant", "Settler"] else "Strength %d   ·   speed %d" % [sim.UNITS[k][2], sim.UNITS[k][4]])
   var act = Callable() if why else (app.realm_build if R.STRUCTURES.has(k) else (app.realm_begin if R.PROJECTS.has(k) else app.realm_ship)).bind(k)
   var tip = title(sim, k) + "\n" + gives + ("\n" + why if why else ("\n" + poor + ". It waits in the queue until a merchant brings the rest" if poor else ""))
   var count = line.filter(func(j): return j.kind == k).size()
   var b = ui.btn(a, "", 4, ry, 258, 44, act, 3 if count else 0, tip)
   ui.icon(b, mark(sim, k), 6, 8, 28, ui.GOLD if why == "" or count else ui.MUTED)
   ui.fit(ui.txt(b, title(sim, k), 42, 1, 140, 24, 14, ui.PALE), 138)
   ui.fit(ui.txt(b, why if why and not count else "%d components%s   ·   %s" % [row[2], "   ·   %d %s" % [row[3], R.money(scale).to_lower()] if row[3] else "", gives], 42, 23, 210, 18, 11, Color("ff9783") if why and not count or poor else ui.MUTED), 208)
   ui.txt(b, "Queued" if count else turns(R.term(k)), 182, 1, 70, 22, 11, ui.SEA, false, 2)
   ui.btn(a, "+" if act.is_valid() else "–", 266, ry, 40, 44, act, 0, "Add to queue" if act.is_valid() else why, 18)
   ry += 48
 if ry == 0: ui.txt(a, "Nothing can be made here. Look at another place.", 8, 6, 290, 40, 14, ui.MUTED, false, 0, true)
 a.custom_minimum_size.y = ry + 8

static func title(sim, k): return sim.title(k) if sim.UNITS.has(k) else k
static func mark(sim, k): return sim.Emblems.of(sim.Realms.STRUCTURES[k][7] if sim.Realms.STRUCTURES.has(k) else title(sim, k))

static func spot(app, d, scale, place, facts, tall):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var a = ui.scroll(d, 8, 50, 318, tall - 58, 10)
 var y = 4
 var q = sim.Aliens.of(sim, place if scale == "stellar" else sim.star_of(place)) if scale != "galactic" else null
 var seen = q and (sim.p.stars.probed.has(sim.galaxy.systems[q.home].name) or sim.ties.contacts(sim.p).has(q.name))
 if seen and (scale == "stellar" or sim.sky_of(place).find(place) and sim.sky_of(place).find(place).get("living", false)):
  portrait(ui, a, 8, y, 110, 130, sim.Aliens.figure(sim.Aliens.species(sim, q)))
  var sp = sim.Aliens.species(sim, q)
  ui.fit(ui.txt(a, q.name, 126, y, 170, 26, 17, Color(q.color), true), 168)
  ui.txt(a, "%s Age\n%s\nStrength %d" % [sim.AGES[sim.Aliens.age(sim, q)], sim.Aliens.TRAITS[sp.base].capitalize().left(1) + sim.Aliens.TRAITS[sp.base].substr(1), R.garrison(sim, sim.p, q)], 126, y + 26, 170, 100, 13, ui.TEXT, false, 0, true)
  y += 138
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
 a.custom_minimum_size.y = y + 10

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

static func realm(app, d, scale, tall):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var r = R.state(f)
 var a = ui.scroll(d, 4, 44, 322, tall - 52, 10)
 var at = [4]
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
 if not jobs: say.call("Nothing. Choose a place and give it work on the right.", ui.MUTED, 24, 13)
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
 else:
  say.call("YOUR FLEETS", ui.GOLD, 24, 13)
  var ships = r.fleet.filter(func(s): return s.scale == scale)
  if not ships: say.call("Select any unit on the planet and choose Send to orbit, or build ships at an orbital shipyard." if scale == "planetary" else "Fleets around any of your worlds can leave for the stars.", ui.MUTED, 44, 13)
  for s in ships:
   var b = ui.btn(a, "", 6, at[0], 294, 45, app.pick_fleet.bind(s.unit.uid), 3 if app.fleet_sel == s.unit.uid else 0, "Take this fleet in hand")
   ui.icon(b, sim.Emblems.of(sim.title(s.unit.kind)), 8, 8, 28)
   ui.fit(ui.txt(b, sim.unit_name(s.unit), 44, 2, 170, 22, 14, ui.PALE), 170)
   ui.txt(b, ("To %s   ·   %s" % [s.to, turns(maxi(1, s.due - sim.turn))]) if s.to else "At " + s.at, 44, 22, 240, 20, 12, ui.SEA if s.to else ui.MUTED)
   ui.txt(b, "%d HP" % s.unit.hp, 212, 2, 74, 22, 12, ui.MUTED, false, 2)
   at[0] += 49
 a.custom_minimum_size.y = at[0] + 8

## Interstellar neighbours: who they are, relations, treaties and messages in flight at light speed.
static func contacts(app, d, tall):
 var ui = app.ui
 var sim = app.sim
 var c = sim.ties.contacts(sim.p)
 if c.is_empty(): return ui.txt(d, "Survey systems with warp probes to meet whoever lives among the stars." if sim.galaxy.polities else "This campaign has no other life among the stars.", 14, 56, 302, 60, 15, ui.MUTED, false, 0, true)
 var a = ui.scroll(d, 10, 48, 314, tall - 56, 10)
 var y = 0
 for name in c:
  a.custom_minimum_size.y = y + 230
  var row = c[name]
  var q = sim.galaxy.polity(name)
  if q: portrait(ui, a, 2, y, 84, 96, sim.Aliens.figure(sim.Aliens.species(sim, q)))
  var x = 94 if q else 6
  ui.fit(ui.txt(a, name, x, y, 296 - x, 26, 17, Color(q.color) if q else ui.GOLD, true), 294 - x)
  ui.txt(a, "Relations %+d%s\n%s\nReplies take %s" % [row.rel, "   ·   %s Age" % sim.AGES[sim.Aliens.age(sim, q)] if q else "", ", ".join(row.treaties) if row.treaties else "No treaties", turns(sim.ties.reply_turns(sim, sim.p, q) if q else 2)], x, y + 26, 296 - x, 70, 13, ui.TEXT, false, 0, true)
  if q: ui.btn(a, "Go to " + sim.galaxy.systems[q.home].name, 4, y + 102, 287, 30, app.pick_place.bind(sim.galaxy.systems[q.home].name), 0, "", 13)
  var k = 0
  for kind in sim.ties.PROPOSALS:
   if kind in row.treaties or (kind == "Greetings" and row.rel > q.temper if q else false): continue
   if q and not sim.Aliens.radio(sim, q) and kind not in ["Greetings", "Trade compact"]: continue
   var waiting = row.pending.any(func(e): return e.kind == kind)
   ui.btn(a, kind + ("  ·  sent" if waiting else ""), 4 + (k % 2) * 146, y + 138 + int(k / 2) * 38, 141, 32, app.send_proposal.bind(name, kind) if not waiting else Callable(), 0, sim.ties.PROPOSALS[kind].tip, 13)
   k += 1
   if k >= 4: break
  y += 146 + 38 * ceili(k / 2.0)

const INFO = {"Ruins": "Rubble where a world used to be. In time it can be gathered into a new one.", "Void": "Nothing. A galaxy was here.", "Star": "Everything here lives by its light. Collectors turn it into energy.", "Terrestrial": "Rocky world. Surface sites can host outposts and later colonies.", "Gas giant": "Hydrogen giant. Fuel can be skimmed from its atmosphere.", "Ice giant": "Cold giant of water and methane ices.", "Dwarf": "Small icy world at the edge of the system.",
 "Belt": "Thousands of metal and stone fragments. Rich ground for foundries.", "Comet": "An icy wanderer on a long ellipse.", "Moon": "Natural satellite. Low gravity makes it a stepping stone.", "Home": "Your world. Stations and fleets circle it.",
 "Black hole": "A collapsed star. Its spin can be tapped, and its pull bends every lane nearby.", "Nebula": "A cloud of gas and dust where stars are born.", "Neutron star": "The dense ember of an exploded star, ticking like a clock.", "Star cluster": "Hundreds of young stars packed close together.", "Binary": "Two stars orbit one another."}

## The right side: the stockpile first, then what can be sent, the place itself, the realm and the neighbours.
static func right(app, scale, place, missions, facts):
 var ui = app.ui
 var d = ui.panel(app.hud, 1092, 72, 330, 640, ui.INK, ui.LINE, 4)
 var tabs = ["Stockpile", "Send", "Place", "Arms", "Realm"] + (["Contacts"] if scale == "stellar" else [])
 app.realm_tab = mini(app.realm_tab, tabs.size() - 1)
 var x = 8
 for j in tabs.size():
  var w = (314 - 4 * tabs.size()) * (tabs[j].length() + 3.0) / (tabs.reduce(func(n, t): return n + t.length() + 3, 0))
  ui.btn(d, tabs[j], x, 8, w, 34, func(): app.realm_tab = j; app.rebuild(), 3 if app.realm_tab == j else 0, ["What lies here, and the trade routes that touch it", "Missions and voyages to this place", "What this place is and what stands here", "The great weapons, and what they can be turned on", "Everything you hold on this map", "Peoples among the stars"][j], 12)
  x += w + 4
 match app.realm_tab:
  2: return spot(app, d, scale, place, facts, 640)
  3: return arsenal(app, d, scale, place, 640)
  4: return realm(app, d, scale, 640)
  5: return contacts(app, d, 640)
 var a = ui.scroll(d, 8, 50, 318, 582, 10)
 var y = 0
 if app.realm_tab == 0: y = stores(app, a, place)
 else:
  for m in missions: y = row(app, a, y, m[0], m[1], m[2], m[3], m[4])
  if not missions: ui.txt(a, "Nothing can be sent here.", 8, 4, 288, 44, 14, ui.MUTED)
 a.custom_minimum_size.y = y + 10

## The great weapons this map can use, what each is fed, and what it would fall on.
static func arsenal(app, d, scale, place, tall):
 var ui = app.ui
 var sim = app.sim
 var D = sim.Doom
 var f = sim.p
 var a = ui.scroll(d, 8, 50, 318, tall - 58, 10)
 app.keep_scroll(a)
 var y = 0
 var prey = D.targets(sim, f)
 if scale == "planetary":
  ui.txt(a, "ENEMY CITY", 8, y, 280, 22, 13, ui.GOLD)
  if prey:
   app.doom_pick = mini(app.doom_pick, prey.size() - 1)
   ui.choose(a, 4, y + 24, 294, 32, prey.map(func(c): return "%s   ·   %s" % [c.name, sim.label(c.owner)]), app.doom_pick, func(i): app.doom_pick = i; app.rebuild(), "What the weapons over your world are turned on")
   y += 64
  else:
   ui.txt(a, "None in sight. These weapons need a war.", 8, y + 22, 288, 24, 13, ui.MUTED)
   y += 52
 else:
  ui.fit(ui.txt(a, "Aimed at " + place, 8, y, 288, 24, 14, ui.GOLD), 288)
  y += 30
 for k in D.ARMS:
  var e = D.ARMS[k]
  if e[0] != scale: continue
  var why = D.check(sim, f, k, place)
  var fed = D.price(sim, f, k)
  var words = e[5] + "\n" + ", ".join(fed.keys().map(func(m): return "%d %s" % [fed[m], m.to_lower()]))
  if e[3] == "World": words = "Aimed at %s. " % place + words
  if k == "Disaster engine" and why == "":
   ui.choose(a, 4, y, 294, 30, D.STORMS, app.storm_pick, func(i): app.storm_pick = i; app.rebuild(), "Which disaster to loose")
   y += 34
  var armed = app.doom_armed == k
  y = row(app, a, y, ("Press again to fire: " if armed else "") + k, sim.Emblems.of(e[6]) if e[6] not in ["Star", "Bomb", "Environment"] else e[6], words, why, app.doom_fire.bind(k))
 ui.txt(a, "The worse the weapon, the more every people holds it against you. Your seat in the council may go to a vote.", 8, y + 4, 288, 52, 12, ui.MUTED, false, 0, true)
 a.custom_minimum_size.y = y + 64

## One thing to do: icon, name, price or reason, and a button over all of it.
static func row(app, a, y, name, sign, words, why, act):
 var ui = app.ui
 # A long account gets the room it needs.
 var tall = 0
 for part in words.split("\n"): tall += 17 * ceili(part.length() / 40.0)
 var h = maxi(66, 32 + tall + (18 if why else 0))
 var b = ui.btn(a, "", 2, y, 298, h, act if why == "" else Callable(), 0, words + ("\n" + why if why else ""))
 ui.icon(b, sign, 10, 20, 36, ui.GOLD if why == "" else ui.MUTED)
 ui.fit(ui.txt(b, name, 56, 2, 236, 24, 16, ui.PALE if why == "" else ui.MUTED), 234)
 ui.txt(b, words, 56, 25, 236, tall, 12, ui.TEXT, false, 0, true)
 if why: ui.fit(ui.txt(b, why, 56, h - 23, 236, 20, 12, Color("ecac78")), 234)
 return y + h + 5

## The store of a place, and the freight that comes and goes.
static func stores(app, a, place):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var y = 4
 var near = R.home(sim, place)
 var lists = [["ALL CITIES TOGETHER" if near else "IN STORE HERE", place]]
 if not near: lists.append(["AT HOME", sim.system.bodies[2].name])
 for e in lists:
  ui.txt(a, e[0], 8, y, 280, 24, 13, ui.GOLD)
  y += 28
  var lies = R.lying(sim, f, e[1])
  if e[1] != place: for m in lies.keys(): if m not in ["Energy", "Components", "Helium-3", "Antimatter", "Dark energy"]: lies.erase(m)
  if lies.is_empty():
   ui.txt(a, "Nothing yet", 8, y, 288, 24, 13, ui.MUTED)
   y += 28
  y = squares(app, a, lies, y, e[1]) + 8
 ui.txt(a, "TRADE ROUTES", 8, y, 288, 24, 13, ui.GOLD)
 y += 28
 var runs = R.state(f).fleet.filter(func(s): return s.has("route") and (s.route.a == place or s.route.b == place or near and (R.home(sim, s.route.a) or R.home(sim, s.route.b))))
 for s in runs:
  var d = ui.btn(a, "", 2, y, 298, 50, app.pick_fleet.bind(s.unit.uid), 0, "Go to this merchant")
  ui.icon(d, sim.Emblems.of("Merchant"), 9, 11, 26)
  ui.fit(ui.txt(d, "%s   ↔   %s" % [s.route.a, s.route.b], 44, 3, 244, 24, 14, ui.PALE), 244)
  ui.fit(ui.txt(d, "Held up by the enemy" if R.shut(sim, f, s) else "%s   ·   %s in %s" % [aboard(s), s.to, turns(maxi(1, s.due - sim.turn))], 44, 25, 244, 20, 12, ui.SEA), 244)
  y += 55
 if runs.is_empty():
  ui.txt(a, "None. Send up a merchant, take it in hand and open a route. What lies here stays here until one carries it.", 8, y, 288, 66, 13, ui.MUTED, false, 0, true)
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
 if s == null or s.scale != scale: return
 var sim = app.sim
 var ui = app.ui
 var R = sim.Realms
 var f = sim.p
 var acts = []
 var goal = app.place_now()
 var why = R.send_check(sim, f, s, goal)
 var words = "Right-click a place to send this fleet there, or choose a place and press the arrow."
 if app.fleet_aim: words = "Click the place this fleet should go to."
 if s.to: words = "Bound for %s   ·   %s left" % [s.to, turns(maxi(1, s.due - sim.turn))]
 elif why == "": words = "%s   ·   %s   ·   %d %s%s" % [goal, turns(R.trip(sim, f, s, goal)), R.fare(s), R.money(scale).to_lower(), "   ·   burns 1 helium-3" if scale == "planetary" and R.purse(sim, f, "Helium-3", s.at) >= 1 else ""]
 acts.append(["Next", "Send to " + goal if why == "" else "Send somewhere", app.fleet_send if why == "" else (app.fleet_aiming if not s.to else Callable()), 3 if app.fleet_aim else 1, words if why == "" else (why if s.to else "Then click a place on the map")])
 var trader = R.trader(s)
 if trader:
  if s.has("route"):
   words = "%s   ↔   %s   ·   %s   ·   %s in %s" % [s.route.a, s.route.b, aboard(s), s.to, turns(maxi(1, s.due - sim.turn))]
   acts = [["Close", "End the trade route", app.route_stop, 0, "The cargo is put down and the merchant is free again."]]
  else: acts.append(["res/Gold" if ResourceLoader.exists("res://art/icons/res/Gold.svg") else "Trade", "Open a trade route", app.route_begin if not s.to else Callable(), 3 if app.route_draft else 1, "Choose where to trade, what to carry, and see what it would earn."])
 var folk = R.settler(s)
 if folk:
  words = "Settlers. Send them to a world, then land them and choose where their town will stand." if not s.to else words
  if scale == "planetary":
   var bar = sim.settle_check(s) if not R.home(sim, s.at) else "Send them to another world first"
   acts.append(["Home", "Land and settle", app.settle_down.bind(s) if bar == "" else Callable(), 1, bar if bar else "Goes down to %s, where you choose the ground for the town." % s.at])
 var no = R.strike_check(sim, f, s)
 var them = R.foes(sim, f, s)
 if not trader and not folk: acts.append(["Bomb", "Attack", app.fleet_strike if no == "" else Callable(), 5 if no == "" else 0, no if no else ("Fight the fleet of " + sim.label(them[0].who) if them and them[0].has("fleet") else ("Destroy the works of " + sim.label(them[0].who) if them else "Assault the people who live here. They will not forgive it"))])
 if scale == "planetary":
  var below = R.marks(sim, f, s) if not trader and not folk else []
  if below:
   app.bomb_pick = mini(app.bomb_pick, below.size() - 1)
   var c = below[app.bomb_pick]
   no = R.bombard_check(sim, f, s, c)
   var e = R.fuel(f)
   ui.choose(app.hud, 873, 612, 211, 34, below.map(func(q): return q.name), app.bomb_pick, func(i): app.bomb_pick = i; app.rebuild(), "The city to fire on")
   acts.append(["Target", "Bombard " + c.name, app.fleet_bombard.bind(c) if no == "" else Callable(), 5 if no == "" else 0, no if no else "Fires on the city below%s. A battery or planetary defense blunts it and fires back." % (" for %d %s" % [e[1], e[0].to_lower()] if e[1] else "")])
  no = R.land_check(sim, f, s) if not s.has("route") else "Close its trade route first"
  acts.append(["Skip" if folk else "Home", "Return to the planet", app.fleet_land if no == "" else Callable(), 0, no if no else "Lands beside one of your cities."])
  no = "Requires Interstellar Propulsion" if not R.open(sim, f, "stellar") else ("Only spacecraft can cross between stars" if sim.UNITS[s.unit.kind][7] != "Space" and not trader and not folk else ("Still under way" if s.to else ""))
  acts.append(["Space", "Leave for the stars", app.fleet_shift if no == "" else Callable(), 0, no if no else "Rises out of this system and joins your fleets in the galaxy."])
 else:
  no = "Still under way" if s.to else ("No worlds here to circle" if sim.sky(s.at).bodies.is_empty() else "")
  acts.append(["Space", "Enter the star system", app.fleet_shift if no == "" else Callable(), 0, no if no else "Goes in among the worlds of " + s.at])
 acts.append(["Pin", "Go to it", func(): app.pick_place(s.at), 0, "Centers the map on this fleet."])
 var d = ui.panel(app.hud, 366, 652, 718, 140, ui.INK, ui.LINE, 6)
 d.name = "FleetCommands"
 ui.block(d, 1, 1, 260, 138, Color("2f9a955c"))
 ui.block(d, 260, 12, 1, 116, ui.LINE)
 ui.icon(d, sim.Emblems.of(sim.title(s.unit.kind)), 15, 13, 31)
 ui.fit(ui.txt(d, sim.unit_name(s.unit), 56, 8, 194, 36, 18, ui.PALE, true), 192)
 ui.txt(d, "HP  %d" % s.unit.hp, 16, 48, 85, 23, 15, ui.TEXT)
 ui.txt(d, "Under way" if s.to else ("Acted" if s.get("spent", -1) == sim.turn else "Ready"), 85, 48, 157, 23, 14, ui.SEA, false, 2)
 ui.meter(d, 16, 76, 226, s.unit.hp * 0.01, Color("93c487"))
 ui.txt(d, "Holds  %d of %d goods" % [R.LOAD, R.HOLD] if trader else "Strength  %d" % R.might(sim, f, s), 16, 88, 136, 25, 15)
 ui.txt(d, "Tank  %d" % s.get("tank", 0), 141, 88, 101, 25, 15, ui.TEXT, false, 2)
 if s.to: ui.meter(d, 16, 120, 226, float(sim.turn - s.since) / maxf(1.0, s.due - s.since), ui.GOLD)
 ui.glyph(d, "Close", 677, 7, 33, 31, app.pick_fleet.bind(-1), "Deselect", 2, 16)
 ui.fit(ui.txt(d, words, 276, 7, 394, 30, 14, ui.MUTED), 394)
 var info = ui.panel(app.hud, 366, 552, 330, 92, ui.INK, ui.GOLD, 4, false)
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
   info.position.x = clampf(366 + x + 33 - 165.0, 366.0, 754.0)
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
  missions.append([k, sim.Emblems.of({"Probe": "Satellite", "Mining station": "Mine", "Colony": "Settler", "Outpost": "Lunar port"}.get(k, "Orbital station")), "%d component%s   ·   %s" % [m[1], "" if m[1] == 1 else "s", m[2]], sim.mission_check(k, place), app.send_mission.bind(k)])
 var under = {"Home": "Terrestrial", "Star": "Class %s star" % sys.star["class"]}.get(kind, kind) + ("   ·   moon of " + host.name if host else ("   ·   %.2f AU" % b.a if b.has("a") else ""))
 left(app, "planetary", place, "Home world" if kind == "Home" else (sys.star.name if place == sys.key else place), under)
 right(app, "planetary", place, missions, facts)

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
 if i != gx.home: facts.append("%d light years from home   ·   messages take %s" % [int(gx.distance(i)), turns(gx.voyage(i, "Warp probe")[1])])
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
 if i != gx.home:
  missions.append(["Claim this system", "Pin", "%d antimatter   ·   +0.5 antimatter a turn and room to build" % sim.Realms.claim_cost(f), sim.Realms.claim_check(sim, f, sys.name), app.claim_system])
  for k in gx.VOYAGES:
   var v = gx.VOYAGES[k]
   # People go out as settlers, built and flown like any other ship.
   if k != "Warp probe": continue
   missions.append([k, sim.Emblems.of({"Warp probe": "Satellite", "Generation ship": "Star ark"}.get(k, "Settler")), "%d components   ·   %s   ·   %s" % [v[1], turns(gx.voyage(i, k)[0]), v[3]], sim.voyage_check(k, sys.name), app.send_voyage.bind(k)])
 if st.colonies.has(sys.name) and sim.colony_state(f, sys.name).autonomous and sys.name not in st.get("charters", []): missions.push_front(["Grant a charter", "Government", "20 gold   ·   an autonomous colony without one may declare independence", "", app.grant_charter.bind(sys.name)])
 left(app, "stellar", sys.name, sys.name if i != gx.home else "Home system", sys.kind if sys.kind != "Star" else "Class %s star" % sys.cls)
 right(app, "stellar", sys.name, missions, facts)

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
 var missions = [["Wormhole expedition", "Space", "%d components   ·   %s   ·   charts this galaxy, +3 science" % [cs.EXPEDITION.components, turns(cs.turns_to(i))], cs.check(sim, f, g.name), app.launch_expedition]] if i and not chart.has(g.name) else []
 left(app, "galactic", g.name, g.name if known or i == 0 or chart.has(g.name) else "Unnamed galaxy", g.kind + (" galaxy in a cluster" if g.cluster else " galaxy on a filament"))
 right(app, "galactic", g.name, missions, facts)
