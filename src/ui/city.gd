extends RefCounted
## The settlement's panels. On the left: production, purchases or the people. While the people are open,
## a matching panel on the right lists the jobs inside buildings, and the map shows a figure on every tile
## the city can work.

## The panels reach down to the minimap, and stop short of it when the button for joining cities needs the room.
static func depth(app):
 var c = app.settle
 var join = app.sim.Works.partner(app.sim, c) or app.sim.Works.planet_check(app.sim, c) == ""
 return (746 if app.mini_shut else 620) - 76 - (44 if join else 0)

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var c = app.settle
 var v = sim.income(c)
 var tall = depth(app)
 var d = ui.panel(app.hud, 18, 76, 340, tall, ui.INK, ui.LINE, 4)
 ui.block(d, 1, 1, 338, 66, Color("1a5053"))
 var seat = sim.is_capital(c)
 ui.icon(d, "../production/capital" if seat else "Home", 14, 15, 34).tooltip_text = "Capital" if seat else ""
 ui.txt(d, c.name, 60, 5, 240, 31, 21, ui.PALE, true)
 ui.txt(d, sim.CITIES[sim.stage(c)] + "   /   " + ("%.2fk people" % c.get("people", float(c.pop)) if sim.camp_left(c) < 0 and not c.has("holy") else "%.2fk" % c.get("people", float(c.pop))), 61, 34, 250, 24, 15, ui.MUTED)
 var left = sim.camp_left(c)
 if left >= 0:
  var note = ui.txt(d, "Breaks up in %d turn%s" % [left, "" if left == 1 else "s"], 170, 34, 158, 24, 14, Color("ff9783") if left < 4 else ui.GOLD, false, 2)
  note.mouse_filter = Control.MOUSE_FILTER_STOP
  note.tooltip_text = "Camps follow the herds. Discover Shelter to stay for good."
 elif c.has("holy"): 
  ui.txt(d, "Holy city", 200, 34, 104, 24, 14, ui.GOLD, false, 2).tooltip_text = "Holy city of the " + sim.players[c.holy].faith
  ui.icon(d, sim.Emblems.of(sim.players[c.holy].mark) if sim.players[c.holy].get("mark", "") else "Religion", 308, 37, 22)
 if c.owner == sim.active and sim.bombard_targets(c): ui.glyph(d, "Bomb", 262, 4, 35, 33, app.aim_for.bind("bombard"), "Bombard enemy troops within %d tiles, once a turn" % sim.TOWN_RANGE, 5, 21)
 ui.glyph(d, "Close", 302, 4, 33, 35, app.select.bind(-1), "Deselect", 2, 18)
 if sim.stage(c) == 0: ui.glyph(d, "Delete", 266, 4, 33, 35, app.strike_camp, "Disband this camp. Its people scatter and no unit returns.", 5 if app.confirming == -10 - c.at else 2, 18)
 ui.rule(d, 1, 66, 338)
 var minted = sim.has("Coinage")
 if not minted and app.city_tab == "Buy": app.city_tab = "Production"
 ui.txt(d, "Food %+d   Industry +%d   " % [v[0], v[1]] + ("Gold +%d   " % v[3] if minted else "") + "Influence %d" % roundi(sim.city_influence(c, v)), 4, 72, 332, 24, 13, ui.TEXT, false, 1)
 ui.meter(d, 16, 98, 308, float(c.food) / (sim.Life.DATA.reserve * c.pop), Color("aed776"))
 var pair = sim.Works.partner(sim, c)
 var whole = sim.Works.planet_check(sim, c) == ""
 if pair or whole:
  var join = ui.panel(app.hud, 18, 76 + tall + 6, 340, 38, ui.INK, ui.GOLD, 4)
  if whole: ui.btn(join, "Raise the ecumenopolis", 3, 3, 334, 32, app.planet_city, 1, "Join every city on the planet into one", 16)
  else: ui.btn(join, "Join with " + pair.name, 3, 3, 334, 32, app.merge_cities, 1, "The two cities have grown into each other. Together they become a megalopolis", 16)
 # The stockpile stays in view on every tab. What the tabs hold hangs below it.
 var strip = stockpile(app, d, c, v)
 d = ui.put(d, Control.new(), 0, strip, 340, tall - strip)
 d.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var tabs = ["Production", "Buy", "Population"]
 if app.city_tab not in tabs: app.city_tab = "Production"
 for j in 3:
  var k = tabs[j]
  var locked = k == "Buy" and not minted
  var swap = func():
   app.city_tab = k
   app.placing = ""
   app.city_scroll = 0
   if k == "Population": app.g.focus(c.at)
   app.rebuild()
  ui.btn(d, k, 14 + j * 106, 108, 102, 32, Callable() if locked else swap, 3 if app.city_tab == k else 0, "Research Coinage to use the treasury" if locked else "", 14)
 if app.city_tab == "Buy": app.city_buy(d, c)
 elif app.city_tab == "Production": app.city_production(d, c, v)
 else:
  population(app, d, c, v)
  jobs(app, c)

const GOOD_ICONS = {"Food": "Food", "Wood": "Wood", "Stone": "Stone", "Hides": "res/Furs", "Tools": "Workshop", "Bronze": "../production/shield", "Steel": "../production/forge", "Machinery": "Options", "Fuel": "../production/refinery", "Electronics": "../production/chip"}

## Everything this city holds, as icons with amounts. Returns how much room it took.
static func stockpile(app, d, c, v):
 var ui = app.ui
 var sim = app.sim
 var held = sim.stores(c)
 var list = [["Food", int(c.food), v[0]], ["Wood", held.get("Wood", 0), 0], ["Stone", held.get("Stone", 0), 0]]
 for k in held: if held[k] > 0 and k not in ["Food", "Wood", "Stone"]: list.append([k, held[k], 0])
 var rows = mini(4, ceili(list.size() / 5.0))
 var tall = 28 + rows * 30
 var b = ui.panel(d, 10, 108, 320, tall, Color("123f42"), ui.GOLD, 4, false)
 ui.txt(b, "STOCKPILE", 0, 2, 320, 22, 14, ui.GOLD, true, 1)
 for j in mini(20, list.size()):
  var e = list[j]
  var cell = ui.put(b, Control.new(), 6 + j % 5 * 62, 25 + int(j / 5) * 30, 61, 28)
  cell.mouse_filter = Control.MOUSE_FILTER_STOP
  cell.tooltip_text = "%s   ·   %d%s" % [e[0], e[1], "   ·   %+d each turn" % e[2] if e[2] else ""]
  var file = GOOD_ICONS.get(e[0], "res/" + e[0])
  var art = ui.icon(cell, file if ResourceLoader.exists("res://art/icons/%s.svg" % file) else "Economy", 0, 1, 25, Color.WHITE if file.begins_with("res/") else ui.GOLD)
  art.mouse_filter = Control.MOUSE_FILTER_IGNORE
  ui.txt(cell, str(e[1]), 28, 1, 33, 25, 17 if e[1] < 1000 else 13, ui.PALE if e[1] else ui.MUTED)
 return tall + 8

static func _power(sim, c):
 var luxury = sim.Works.luxuries(sim, c)
 if sim.has("Electricity"):
  var e = sim.Works.energy(sim, c)
  return "%d of %d MW   ·   %.0f%% met" % [e[0], e[1], c.get("energy", [0, 0, 0.0])[2] * 100.0]
 return "%d" % luxury

const FOCUS_ICONS = {"Balanced": "Government", "Food": "Food", "Production": "Mine", "Gold": "Gold", "Science": "Knowledge", "Culture": "Culture"}

static func population(app, d, c, v):
 var ui = app.ui
 var sim = app.sim
 for i in sim.FOCUS.size():
  var k = sim.FOCUS[i]
  var open = not (k == "Gold" and not sim.has("Coinage"))
  ui.glyph(d, FOCUS_ICONS[k], 14 + i * 53, 146, 48, 34, app.set_focus.bind(k) if open else Callable(), k + "   ·   residents who are not pinned follow this", 3 if c.focus == k else 0, 20)
 var roles = sim.assign(c)
 ui.txt(d, "%s focus   ·   %d of %d pinned" % [c.focus, sim.pins(c), c.pop], 14, 182, 230, 24, 13, ui.MUTED)
 if sim.pins(c): ui.btn(d, "Release all", 244, 184, 82, 24, app.unpin_all, 0, "Let every resident follow the focus", 12)
 var staffed = roles.desks.values().reduce(func(a, b): return a + b, 0)
 var soc = sim.society
 var rates = soc.vital(sim, c)
 var left = maxf(0.0, sim.border_cost(c) - c.get("border", 0.0))
 var rows = [
  ["Residents", "%d of %d housed" % [c.pop, sim.housing(c)]],
  ["At work", "%d land   ·   %d buildings   ·   %d center" % [roles.tiles.size(), staffed, roles.idle]],
  ["Growth", "Births %.1f   ·   Deaths %.1f per 1,000" % rates],
  ["Migration", "%+d" % c.get("migration", 0)],
  ["Health", "%d   ·   %s" % [sim.health(c), "fresh water" if sim.Life.fresh(sim, c) else "no fresh water"]],
  ["Education", "%d" % soc.education(sim, c)],
  ["Living standard", "%d   ·   Crime %d   ·   Happiness %d" % [soc.living(sim, c), soc.crime(sim, c), soc.happiness(sim, c)]],
  ["Culture", "%s   ·   Loyalty %d" % [sim.identity(c), c.get("loyalty", 100)]],
  ["Border", "Next tile in %s" % app.turns_left(left, sim.border_rate(c))],
  ["Upkeep", "Wages %.1f   ·   Buildings %.1f" % [c.get("wages", 0.0), c.get("maintenance", 0.0)]],
  ["Energy" if sim.has("Electricity") else "Luxuries", _power(sim, c)]]
 var a = ui.scroll(d, 8, 212, 330, d.size.y - 218, rows.size() * 24)
 app.keep_scroll(a)
 var y = 0
 for r in rows:
  ui.txt(a, r[0], 6, y, 96, 22, 13, ui.MUTED)
  ui.txt(a, r[1], 102, y, 208, 22, 12 if r[1].length() > 34 else 13, ui.TEXT)
  y += 24

const MADE = ["food", "industry", "gold", "scholarship", "influence"]
static func jobs(app, c):
 var ui = app.ui
 var sim = app.sim
 var d = ui.panel(app.hud, 1082, 76, 340, 520 if app.net.active() else 544, ui.INK, ui.LINE, 4)
 d.name = "CityJobs"
 ui.block(d, 1, 1, 338, 66, Color("1a5053"))
 ui.icon(d, "Workshop", 14, 15, 34)
 ui.txt(d, "Buildings", 60, 5, 240, 31, 21, ui.PALE, true)
 ui.txt(d, "Click a figure to pin a resident there", 61, 34, 270, 24, 14, ui.MUTED)
 ui.rule(d, 1, 66, 338)
 var roles = sim.assign(c)
 var staffed = c.built.filter(func(k): return sim.desk(k))
 var rest = c.built.filter(func(k): return not sim.desk(k))
 var a = ui.scroll(d, 8, 76, 330, d.size.y - 82, 56 + staffed.size() * 56 + (34 + rest.size() * 40 if rest else 0) + (60 if not c.built else 0))
 var y = 0
 var hall = ui.panel(a, 4, y, 302, 50, ui.BLUE, ui.LINE, 3, false)
 ui.txt(hall, "City center", 10, 2, 180, 24, 16, ui.PALE)
 ui.txt(hall, "+1 industry each", 10, 25, 180, 20, 12, ui.MUTED)
 for n in mini(5, roles.idle): ui.icon(hall, "Citizen", 266 - n * 26, 12, 26, ui.SEA)
 if roles.idle > 5: ui.txt(hall, "%d" % roles.idle, 112, 12, 40, 26, 15, ui.SEA, false, 2)
 y += 56
 for k in staffed:
  var job = sim.desk(k)
  var here = roles.desks.get(k, 0)
  var held = mini(here, c.get("desks", {}).get(k, 0))
  var b = ui.panel(a, 4, y, 302, 50, ui.BLUE, ui.SEA if here else ui.LINE, 3, false)
  ui.txt(b, k, 10, 2, 184, 24, 16 if k.length() < 18 else 13, ui.PALE)
  ui.txt(b, "+%d %s each" % [job[2], MADE[job[1]]] if c.pop > 1 else "Opens at two residents", 10, 25, 190, 20, 12, ui.MUTED)
  for n in job[0]:
   var pinned = n < held
   var tip = "Pinned here. Click to release" if pinned else ("Works here now. Click to pin" if n < here else "Free place. Click to pin a resident here")
   var at = 262 - (job[0] - 1 - n) * 36
   var e = ui.btn(b, "", at, 7, 34, 36, app.toggle_desk.bind(k, not pinned) if c.pop > 1 else Callable(), 0, tip)
   ui.icon(e, "Citizen", 4, 5, 26, ui.GOLD if pinned else (ui.SEA if n < here else Color("4a6070")))
   if pinned: ui.icon(e, "Lock", 20, 22, 13, ui.PALE)
  y += 56
 if rest:
  ui.txt(a, "WITHOUT JOBS", 8, y + 6, 290, 24, 13, ui.GOLD)
  y += 34
  for k in rest:
   var b = ui.panel(a, 4, y, 302, 36, Color("18494c"), ui.LINE, 3, false)
   ui.txt(b, k, 10, 4, 130, 28, 14, ui.TEXT)
   ui.txt(b, sim.BUILD[k][2] if sim.BUILD.has(k) else "", 136, 4, 158, 28, 11, ui.MUTED, false, 2)
   y += 40
 if not c.built: ui.txt(a, "Build a library, market or workshop to give residents work in town.", 10, y, 290, 50, 14, ui.MUTED, false, 1, true)

static func territory(app): show(app)
