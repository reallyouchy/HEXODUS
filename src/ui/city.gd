extends RefCounted


static func show(app):
 var ui = app.ui
 var sim = app.sim
 var c = app.settle
 var v = sim.income(c)
 var d = ui.panel(app.hud, 18, 140, 340, 482, ui.INK, ui.LINE, 4)
 ui.block(d, 1, 1, 338, 66, Color("102838"))
 ui.icon(d, "Government", 14, 15, 34)
 ui.txt(d, c.name, 60, 5, 240, 31, 21, ui.PALE, true)
 ui.txt(d, sim.CITIES[sim.stage(c)] + "   /   " + "%.2fk people" % c.get("people", float(c.pop)), 61, 34, 250, 24, 15, ui.MUTED)
 ui.glyph(d, "Close", 302, 4, 33, 35, app.select.bind(-1), "Deselect", 2, 18)
 if sim.stage(c) == 0: ui.glyph(d, "Delete", 266, 4, 33, 35, app.strike_camp, "Disband this camp. Its people scatter and no unit returns.", 5 if app.confirming == -10 - c.at else 2, 18)
 ui.rule(d, 1, 66, 338)
 var minted = sim.has("Coinage")
 if not minted and app.city_tab == "Buy": app.city_tab = "Production"
 ui.txt(d, "Food %+d    Industry +%d    " % [v[0], v[1]] + ("Gold +%d    " % v[3] if minted else "") + "Influence %.1f" % sim.city_influence(c, v), 8, 72, 324, 24, 14, ui.TEXT, false, 1)
 ui.meter(d, 16, 98, 308, float(c.food) / (sim.Life.DATA.reserve * c.pop), Color("aed776"))
 var pair = sim.Works.partner(sim, c)
 var whole = sim.Works.planet_check(sim, c) == ""
 if pair or whole:
  var join = ui.panel(app.hud, 18, 630 if app.mini_shut else 100, 340, 38, ui.INK, ui.GOLD, 4)
  if whole: ui.btn(join, "Raise the ecumenopolis", 3, 3, 334, 32, app.planet_city, 1, "Join every city on the planet into one", 16)
  else: ui.btn(join, "Join with " + pair.name, 3, 3, 334, 32, app.merge_cities, 1, "The two cities have grown into each other. Together they become a megalopolis", 16)
 var tabs = ["Production", "Buy", "Population"]
 if sim.has("Agriculture"): tabs.append("Fields")
 if app.city_tab not in tabs: app.city_tab = "Production"
 var widths = [91, 53, 88, 68] if tabs.size() == 4 else [102, 102, 102]
 var x = 14
 for j in tabs.size():
  var k = tabs[j]
  var locked = k == "Buy" and not minted
  var swap = func(): app.city_tab = k; app.city_scroll = 0; app.rebuild()
  ui.btn(d, k, x, 108, widths[j], 32, Callable() if locked else swap, 3 if app.city_tab == k else 0, "Research Coinage to use the treasury" if locked else "", 14)
  x += widths[j] + 4
 if app.city_tab == "Buy": app.city_buy(d, c)
 elif app.city_tab == "Production": app.city_production(d, c, v)
 elif app.city_tab == "Fields": fields(app, d, c)
 else: population(app, d, c)

static func _power(sim, c):
 var luxury = sim.Works.luxuries(sim, c)
 var core = sim.Works.cores(c).size()
 var text = "%d %s   ·   centre covers %d %s" % [luxury, "luxury" if luxury == 1 else "luxuries", core, "tile" if core == 1 else "tiles"]
 if sim.has("Electricity"):
  var e = sim.Works.energy(sim, c)
  var met = c.get("energy", [0, 0, 0.0])[2]
  text = "Energy %d of %d MW   ·   %.0f%% met   ·   %d luxuries" % [e[0], e[1], met * 100.0, luxury]
 return text

static func population(app, d, c):
 var ui = app.ui
 var sim = app.sim
 for i in 3:
  var k = ["Balanced", "Food", "Industry"][i]
  ui.btn(d, "Materials" if k == "Industry" else k, 14 + i * 104, 148, 100, 32, app.set_focus.bind(k), 3 if c.focus == k else 0, "Residents not pinned follow this focus", 14)
 var jobs = sim.occupations(c)
 var soc = sim.society
 var rate = sim.border_rate(c)
 var grow = max(0.0, sim.border_cost(c) - c.get("border", 0.0))
 var rates = soc.vital(sim, c)
 var prices = sim.p.get("prices", sim.Life.DATA.price)
 var info = [
  "Births %.1f   ·   Deaths %.1f per 1,000" % rates,
  "%s   ·   Health %d   ·   Education %d" % ["Fresh water" if sim.Life.fresh(sim, c) else "No fresh water", sim.health(c), soc.education(sim, c)],
  "Housing %d / %d   ·   Migration %+d   ·   Food %+.2f / k" % [c.pop, sim.housing(c), c.get("migration", 0), float(sim.income(c)[0]) / c.pop],
  _power(sim, c),
  "%d farmers   ·   %d laborers   ·   %d specialists" % [jobs.Farmers, jobs.Laborers, jobs.Specialists],
  "Wages %.1f   ·   Buildings %.1f   ·   Weariness %.0f%%" % [c.get("wages", 0.0), c.get("maintenance", 0.0), sim.p.get("weariness", 0.0)],
  "National costs %d   ·   Freight %.1f   ·   Units %.1f" % [sim.p.get("expenses", 0), sim.p.get("freight", 0.0), sim.troops(c.owner).size() * sim.Life.DATA.unit],
  "Network prices   /   stock against demand",
  "Food %d   ·   Wood %d   ·   Stone %d" % [prices.Food, prices.Wood, prices.Stone],
  "Metals %d   ·   Fuel %d   ·   Goods %d" % [prices.Metals, prices.Fuel, prices.Goods],
  "Living %d   ·   Crime %d   ·   Happiness %d" % [soc.living(sim, c), soc.crime(sim, c), soc.happiness(sim, c)],
  "%s   ·   Loyalty %d   ·   Border in %s" % [sim.identity(c), c.get("loyalty", 100), app.turns_left(grow, rate)],
  "Tap to pin a tile. Hover for yield factors."
 ]
 var tiles = sim.territory(c)
 var worked = sim.work(c)
 var offset = info.size() * 21
 var a = ui.scroll(d, 8, 186, 330, 242, offset + tiles.size() * 34)
 for j in info.size():
  ui.txt(a, info[j], 6, j * 21, 300, 21, 13, ui.GOLD if j in [0, 7, 12] else ui.TEXT)
 app.keep_scroll(a)
 for j in tiles.size():
  var id = tiles[j]
  var t = sim.world.tiles[id]
  var out = sim.food_yield(t)
  var resting = sim.Life.plan(t, sim.turn) == "Fallow"
  var b = ui.btn(a, "", 4, offset + j * 34, 300, 30, Callable() if resting else app.toggle_tile.bind(id), 3 if id in worked else 0)
  var tip = "Rain %.0f%%   ·   Erosion %.0f%%   ·   Flood %.2f%%" % [100.0 * sim.Almanac.rain(sim.turn, t), 100.0 * t.get("erosion", 0.0), 100.0 * sim.hazards.risk(sim.world, id).get("Flood", 0.0)]
  if not t.water:
   tip += "\nSoil %.0f%%   ·   Warm %.2f days   ·   %s" % [100.0 * sim.Life.fertility(t, sim.turn), sim.Life.warm_days(t), "Irrigated" if sim.Life.watered(t) else "Rain-fed"]
  if t.res in sim.Planet.ANIMALS or t.res == "Fish": tip += "\nStock %.0f%%" % [sim.Life.stock(t, sim.turn) * 100.0]
  b.tooltip_text = tip
  var built = t.get("wonder", "") if t.get("wonder", "") else (t.get("building", "") if t.get("building", "") else t.improvement)
  ui.txt(b, (sim.title(built) if built else t.bio) + ("   " + sim.shown_res(t) if sim.shown_res(t) else ""), 8, 3, 150, 24, 13, ui.TEXT)
  ui.txt(b, "%d food" % out, 150, 3, 90, 24, 12, ui.GOLD)
  ui.txt(b, "Fallow" if resting else "Pinned" if id in c.locked else ("Work" if id in worked else ""), 232, 3, 62, 24, 12, ui.SEA, false, 2)
 var u = sim.unit_at(c.at, c.owner)
 if u: ui.btn(d, "Select " + u.kind, 14, 434, 312, 38, app.focus_unit.bind(u))
 else: ui.btn(d, "House a work   /   %d slots" % sim.slots(c), 14, 434, 312, 38, app.house_work if sim.p.works and sim.slots(c) > c.works.size() else Callable())

static func fields(app, d, c):
 var ui = app.ui
 var sim = app.sim
 var life = sim.Life
 var turn = sim.turn
 var plots = sim.territory(c).filter(func(i): return life.field(sim.world.tiles[i]))
 if plots.is_empty():
  ui.icon(d, "Food", 146, 207, 48)
  ui.txt(d, "No fields yet", 14, 263, 312, 32, 20, ui.PALE, true, 1)
  ui.txt(d, "Build a farm away from wildlife or claim wheat, rice or corn.", 24, 301, 292, 68, 16, ui.TEXT, false, 1, true)
  return
 var worked = sim.work(c)
 ui.txt(d, "Food per worker   ·   %d-turn plans" % sim.Almanac.SEASON, 14, 146, 312, 23, 15, ui.GOLD)
 ui.txt(d, "Intensive drains soil faster. Fallow frees a worker.", 14, 170, 312, 21, 13, ui.MUTED)
 var body = ui.scroll(d, 10, 198, 326, 272, plots.size() * 136)
 app.keep_scroll(body)
 for j in plots.size():
  var id = plots[j]
  var t = sim.world.tiles[id]
  var order = life.plan(t, turn)
  var resting = order == "Fallow"
  var soil = life.fertility(t, turn)
  var card = ui.panel(body, 3, 136 * j, 302, 130, Color("102838"), ui.LINE, 4, false)
  var label = t.res if t.res in sim.Planet.PLANTS else "Farm"
  ui.btn(card, "%s  ·  %d" % [label, id], 6, 5, 113, 27, app.g.focus.bind(id), 2, "Locate this field", 14)
  var status = "Resting" if resting else "Worked" if id in worked else "Idle"
  ui.txt(card, status, 123, 5, 78, 27, 14, ui.SEA if id in worked else ui.MUTED, false, 1)
  ui.btn(card, "Unpin" if id in c.locked else "Pin", 215, 5, 80, 27, Callable() if resting else app.toggle_tile.bind(id), 0, "Reserve a worker for this field", 14)
  var supply = "Irrigated" if life.watered(t) else "Rain-fed"
  ui.txt(card, "Soil %.0f%%   ·   Rain %.0f%%   ·   %s" % [100.0 * soil, 100.0 * sim.Almanac.rain(turn, t), supply], 10, 34, 282, 21, 14, ui.TEXT)
  ui.meter(card, 10, 57, 282, soil, Color("aed776"))
  var tips = ["A recovery crop every %d seasons." % life.DATA.rotation_cycle, "Up to %.0f%% more food on fertile soil. Soil loss ×%.1f." % [100.0 * life.DATA.intensive_gain, life.DATA.intensive_cost], "Stop production and recover up to %.1f soil points per turn." % (100.0 * life.DATA.fallow)]
  for k in life.PLANS.size():
   var plan = life.PLANS[k]
   var text = "%s  %d" % [plan, sim.food_yield(t, plan)]
   ui.btn(card, text, 7 + k * 97, 69, 94, 31, app.plan_field.bind(id, plan), 3 if plan == order else 0, tips[k], 13)
  var recovery = sim.rotating(id, sim.p) and order == "Rotation"
  var after = life.soil_after(t, turn, recovery, order == "Intensive") if id in worked else life.fertility(t, turn + 1)
  var note = "Recovery crop" if recovery else "Normal crop"
  if order != "Rotation": note = "Rotation in %d turns" % (t.plan_end - turn)
  elif id not in worked: note = "Unworked"
  ui.txt(card, "Next soil %.1f%%   ·   %s" % [100.0 * after, note], 10, 102, 282, 22, 13, ui.GOLD if after < soil else ui.SEA)

static func territory(app):
 var c = app.settle
 var ui = app.ui
 var sim = app.sim
 var d = app.frame("Territory   /   " + c.name, 790, 636)
 for i in 3:
  var k = ["Balanced", "Food", "Industry"][i]
  ui.btn(d, "Materials" if k == "Industry" else k, 34 + i * 242, 94, 231, 42, app.set_focus.bind(k), 3 if c.focus == k else 0)
 ui.txt(d, "Pin priority tiles. Remaining residents follow the chosen focus.", 34, 149, 728, 36, 17, ui.MUTED)
 var tiles = sim.territory(c)
 var worked = sim.work(c)
 var a = ui.scroll(d, 34, 196, 730, 361, tiles.size() * 49)
 for j in tiles.size():
  var id = tiles[j]
  var t = sim.world.tiles[id]
  var out = sim.food_yield(t)
  var resting = sim.Life.plan(t, sim.turn) == "Fallow"
  var b = ui.btn(a, "", 0, j * 49, 695, 43, Callable() if resting else app.toggle_tile.bind(id), 3 if id in worked else 0)
  ui.txt(b, ("%02d    " % j) + t.bio + "   " + sim.shown_res(t), 13, 6, 306, 30, 17, ui.TEXT)
  ui.txt(b, "%d food" % out, 317, 6, 199, 30, 16, ui.GOLD)
  ui.txt(b, "Fallow" if resting else "Pinned" if id in c.locked else ("Working" if id in worked else "Idle"), 530, 6, 147, 30, 16, ui.SEA, false, 2)
 ui.btn(d, "Store next artifact   /   %d free slots" % (sim.slots(c) - c.works.size()), 35, 574, 438, 39, app.house_work if sim.p.works and sim.slots(c) > c.works.size() else Callable())
 ui.btn(d, "Done", 568, 574, 183, 39, app.close, 1)
