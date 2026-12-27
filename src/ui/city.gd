extends RefCounted
## The settlement's panels. On the left: production, purchases or the people. While the people are open,
## a matching panel on the right lists the jobs inside buildings, and the map shows a figure on every tile
## the city can work.

## The panels reach down to the minimap, and stop short of it when the button for joining cities needs the room.
static func depth(app):
 var c = app.settle
 var join = app.sim.Works.partner(app.sim, c) or app.sim.Works.planet_check(app.sim, c) == "" or widens(app, c)
 return (746 if app.mini_shut else 620) - 116 - (44 if join else 0)

static func widens(app, c): return c.owner == app.sim.active and not app.sim.Works.core_tiles(app.sim, c).is_empty()

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var c = app.settle
 var v = sim.income(c)
 var tall = depth(app)
 var d = ui.panel(app.hud, 18, 116, 340, tall, ui.INK, ui.LINE, 4)
 ui.block(d, 1, 1, 338, 66, Color("2f9a955c"))
 var seat = sim.is_capital(c)
 if seat or c.owner != sim.active or sim.stage(c) == 0: ui.icon(d, "../production/capital" if seat else "Home", 14, 15, 34).tooltip_text = "Capital" if seat else ""
 else:
  var no = sim.capital_check(c)
  ui.glyph(d, "../production/capital", 12, 13, 38, 38, app.settle_capital.bind(c.at) if no == "" else Callable(), "Make this city the capital   ·   " + (no if no else sim.capital_terms()), 1 if sim.capital_free() else 2, 24)
 if app.renaming == -2 - c.at:
  var field = ui.put(d, LineEdit.new(), 56, 3, 196, 32, true)
  field.text = c.name
  field.max_length = 18
  field.add_theme_font_override("font", ui.BODY)
  field.add_theme_font_size_override("font_size", 16)
  field.text_submitted.connect(app.name_city.bind(c))
  (func():
   if is_instance_valid(field):
    field.grab_focus()
    field.select_all()).call_deferred()
 else:
  var wide = minf(188, ui.ROMAN.get_string_size(c.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x)
  ui.txt(d, c.name, 60, 5, 190, 31, 21, ui.PALE, true)
  if c.owner == sim.active: ui.glyph(d, "Rename", 64 + wide, 8, 26, 26, func(): app.renaming = -2 - c.at; app.rebuild(), "Rename this city", 2, 15)
 ui.txt(d, sim.CITIES[sim.stage(c)] + "   /   " + ("%.2fk people" % c.get("people", float(c.pop)) if sim.camp_left(c) < 0 and not c.has("holy") else "%.2fk" % c.get("people", float(c.pop))), 61, 34, 250, 24, 15, ui.MUTED)
 var left = sim.camp_left(c)
 if left >= 0:
  var note = ui.txt(d, "Breaks up in %d turn%s" % [left, "" if left == 1 else "s"], 170, 34, 158, 24, 14, Color("ff9783") if left < 4 else ui.GOLD, false, 2)
  note.mouse_filter = Control.MOUSE_FILTER_STOP
  note.tooltip_text = "Camps follow the herds. " + ("Build a farm on its land to make it a village that stays for good." if sim.has("Agriculture") else "Discover Agriculture and build a farm to stay for good.")
 elif sim.Siege.besieged(sim, c) or sim.Siege.revolting(sim, c) or sim.Siege.puppet(c) or c.has("razing"):
  var state = "Razing" if c.has("razing") else ("Besieged" if sim.Siege.besieged(sim, c) else ("Revolt until %d" % c.revolt if sim.Siege.revolting(sim, c) else "Puppet state"))
  ui.txt(d, state, 170, 34, 158, 24, 14, ui.SEA if state == "Puppet state" else Color("ff9783"), false, 2)
 elif c.has("holy"): 
  var holy = ui.icon(d, "../production/holycity", 306, 36, 24)
  holy.mouse_filter = Control.MOUSE_FILTER_STOP
  holy.tooltip_text = "Holy city of " + sim.players[c.holy].faith
  ui.txt(d, "Holy city", 200, 36, 100, 24, 14, ui.GOLD, false, 2)
 if c.owner == sim.active and sim.bombard_targets(c): ui.glyph(d, "Bomb", 262, 4, 35, 33, app.aim_for.bind("bombard"), "Bombard enemy troops within %d tiles, once a turn" % sim.town_range(c), 5, 21)
 ui.glyph(d, "Close", 302, 4, 33, 35, app.select.bind(-1), "Deselect", 2, 18)
 if sim.stage(c) == 0: ui.glyph(d, "Delete", 266, 4, 33, 35, app.strike_camp, "Disband this camp. Its people scatter and no unit returns.", 5 if app.confirming == -10 - c.at else 2, 18)
 ui.rule(d, 1, 66, 338)
 var minted = sim.has("Currency")
 ui.txt(d, "Food %+d   Industry +%d   " % [v[0], v[1]] + ("Gold +%d   " % v[3] if minted else "") + "Influence %d" % roundi(sim.city_influence(c, v)), 4, 72, 332, 24, 13, ui.TEXT, false, 1)
 # Food is not stored. The bar shows how near the next resident is at the present surplus.
 var grow = sim.Life.growth(sim, c, v[0])
 var word = "next resident in %d turn%s" % [grow[1], "" if grow[1] == 1 else "s"] if grow[1] > 0 else ("steady" if grow[1] == 0 else "shrinking")
 ui.meter(d, 16, 98, 308, grow[0], Color("aed776") if grow[1] >= 0 else Color("ff9783"))
 ui.txt(d, word.capitalize() if grow[1] <= 0 else "Grows in %d turn%s" % [grow[1], "" if grow[1] == 1 else "s"], 16, 107, 150, 22, 13, ui.SEA if grow[1] >= 0 else Color("ff9783"))
 var taught = ui.txt(d, "Science %+d" % v[2], 170, 107, 154, 22, 13, ui.PALE, false, 2)
 taught.mouse_filter = Control.MOUSE_FILTER_STOP
 taught.tooltip_text = "Science this city makes each turn: %d from its residents, the rest from buildings, specialists, gifts and trade" % c.pop
 var pair = sim.Works.partner(sim, c)
 var whole = sim.Works.planet_check(sim, c) == ""
 if pair or whole or widens(app, c):
  var join = ui.panel(app.hud, 18, 116 + tall + 6, 340, 38, ui.INK, ui.GOLD, 4)
  if whole: ui.btn(join, "Raise the ecumenopolis", 3, 3, 334, 32, app.planet_city, 1, "All your cities on this planet have grown into one", 16)
  elif not pair or app.placing == "City centre": ui.btn(join, "Choose where the city centre spreads" if app.placing != "City centre" else "Cancel", 3, 3, 334, 32, app.widen_city, 1, "A megacity can grow over a neighbouring tile, up to three in all", 15)
  else: ui.btn(join, "Join with " + pair.name, 3, 3, 334, 32, app.merge_cities, 1, "The two cities have grown into each other. Together they become a megalopolis", 16)
 var strip = 24
 d = ui.put(d, Control.new(), 0, strip, 340, tall - strip)
 d.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var tabs = ["Production", "Population", "Trade"]
 if app.city_tab not in tabs: app.city_tab = "Production"
 for j in 3:
  var k = tabs[j]
  var swap = func():
   app.city_tab = k
   app.placing = ""
   app.city_scroll = 0
   if k == "Population": app.g.focus(c.at)
   if k == "Trade": app.survey_trade(c)
   app.rebuild()
  var tab = ui.btn(d, k, 12 + j * 107, 108, 102, 32, swap, 3 if app.city_tab == k else 0, "", 14)
  if k == "Trade" and idle(app).size() and sim.Trade.running(sim, sim.p).size() < sim.Trade.capacity(sim, sim.p): ui.alert(tab, 98, 5)
 if app.city_tab != "Population": preload("res://src/ui/stores.gd").show(app, c)
 if app.city_tab == "Production": app.city_production(d, c, v)
 elif app.city_tab == "Trade": trade(app, d, c)
 else:
  population(app, d, c, v)
  jobs(app, c)

static func idle(app): return app.sim.troops(app.sim.active).filter(func(u): return u.kind == "Merchant" and not u.has("trade"))

static func goods(cargo): return ", ".join(cargo.keys().map(func(k): return "%d %s" % [cargo[k], k.to_lower()]))

## The routes of this city as gold arrows on the map and as cards here, then the bank.
static func trade(app, d, c):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var minted = sim.has("Currency")
 var rows = sim.Trade.calls(sim, c)
 var free = idle(app) if sim.Trade.running(sim, p).size() < sim.Trade.capacity(sim, p) else []
 var banked = sim.has("Banking") and minted
 ui.txt(d, "%d of %d routes in use" % [sim.Trade.running(sim, p).size(), sim.Trade.capacity(sim, p)], 10, 146, 176 if minted else 320, 24, 15, ui.PALE, false, 1).mouse_filter = Control.MOUSE_FILTER_IGNORE
 if minted: ui.btn(d, "Economy", 228, 143, 100, 28, app.open.bind("Economy"), 0, "Taxes, prices and savings", 13)
 var tall = rows.size() * 138 + free.size() * 44 + (54 if not rows else 0) + (80 if banked else 0)
 var a = ui.scroll(d, 8, 174, 330, d.size.y - 182, tall)
 app.keep_scroll(a)
 var y = 0
 if banked: y = preload("res://src/ui/economy.gd").deposit_box(app, a, 4, 0, 304) + 14
 for u in free:
  var b = ui.btn(a, "Merchant ready   ·   choose a route", 4, y, 304, 38, app.focus_unit.bind(u), 1, "Selects this merchant. In a settlement of yours, click a marked city to send it", 14)
  b.name = "Idle%d" % u.uid
  y += 44
 if not rows:
  ui.txt(a, "No routes yet. Train a Merchant and send it to another settlement." if sim.has("Trade") else "Discover Trade to train merchants.", 6, y, 300, 48, 14, ui.MUTED, false, 1, true)
  y += 54
 for r in rows:
  var b = ui.btn(a, "", 4, y, 304, 132, app.show_lane.bind(r.unit.uid) if not r.guest else Callable(), 5 if r.held else 0, "" if r.guest else "Follow this merchant")
  if r.guest: b.modulate = Color.WHITE
  if r.guest: b.add_theme_stylebox_override("disabled", ui.box(ui.BLUE, ui.LINE))
  ui.txt(b, "%s   →   %s" % [r.a, r.b], 10, 4, 284, 26, 16 if r.a.length() + r.b.length() < 24 else 13, ui.PALE, true)
  var bar = ui.block(b, 10, 34, 284, 6, Color("0a2b30b0"))
  bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
  ui.block(b, 10, 34, 284 * r.part, 6, Color("9d93ad") if r.held else ui.GOLD).mouse_filter = Control.MOUSE_FILTER_IGNORE
  ui.block(b, 151, 31, 2, 12, ui.MUTED).mouse_filter = Control.MOUSE_FILTER_IGNORE
  var state = ("Waits for the border to open" if sim.Trade.closed(sim, r.unit.owner, r.unit.trade.owner) else "Road barred by raiders") if r.held else ("%s   ·   %d turn%s to %s" % ["Outbound" if r.out else "Returning", r.turns, "" if r.turns == 1 else "s", r.b if r.out else r.a])
  ui.txt(b, state, 10, 44, 220, 20, 12, Color("ff9783") if r.held else ui.SEA)
  ui.txt(b, "%d%%" % roundi(r.part * 100), 236, 44, 58, 20, 12, ui.MUTED, false, 2)
  for side in 2:
   var gives = r.sent if side == 0 else r.got
   var pay = r.gold if side == 0 else r.share
   ui.txt(b, r.a if side == 0 else r.b, 10, 66 + side * 32, 92, 30, 12, ui.GOLD, false, 0, true)
   ui.txt(b, "Sends " + (goods(gives) if gives else ("contacts and goodwill" if side == 0 or not r.out or r.unit.trade.trips else "its goods after the first visit")), 104, 65 + side * 32, 192, 17, 12, ui.TEXT)
   ui.txt(b, "Earns " + ", ".join([("%d gold a trip" % pay) if pay else "", goods(r.got if side == 0 else r.sent)].filter(func(x): return x != "")) if pay or (r.got if side == 0 else r.sent) else "Earns friendship", 104, 80 + side * 32, 192, 17, 12, ui.SEA)
  y += 138

const FOCUS_ICONS = {"Balanced": "Government", "Food": "Food", "Production": "Mine", "Gold": "Gold", "Science": "Knowledge", "Culture": "Culture"}

static func population(app, d, c, v):
 var ui = app.ui
 var sim = app.sim
 for i in sim.FOCUS.size():
  var k = sim.FOCUS[i]
  var open = not (k == "Gold" and not sim.has("Currency"))
  ui.glyph(d, FOCUS_ICONS[k], 14 + i * 53, 146, 48, 34, app.set_focus.bind(k) if open else Callable(), k + "   ·   residents who are not pinned follow this", 3 if c.focus == k else 0, 20)
 var roles = sim.assign(c)
 ui.txt(d, "%d residents   ·   %d pinned   ·   %s" % [c.pop, sim.pins(c), c.focus.to_lower()], 14, 182, 230, 24, 13, ui.MUTED)
 if sim.pins(c): ui.btn(d, "Release all", 244, 184, 82, 24, app.unpin_all, 0, "Let every resident follow the focus", 12)
 var staffed = roles.desks.values().reduce(func(a, b): return a + b, 0)
 var soc = sim.society
 var rates = soc.vital(sim, c)
 var left = maxf(0.0, sim.border_cost(c) - c.get("border", 0.0))
 var loyal = c.get("loyalty", 100.0)
 var bars = [["Loyalty", loyal, "%d   ·   %s" % [loyal, sim.Loyalty.mood(loyal)], true], ["Happiness", soc.happiness(sim, c), "", true], ["Health", sim.health(c), "", true], ["Crime", soc.crime(sim, c), "", false]]
 var why = sim.Loyalty.factors(sim, c)
 var rows = [
  ["At work", "%d land   ·   %d buildings   ·   %d center" % [roles.tiles.size() + roles.crew.values().reduce(func(a, b): return a + b, 0), staffed, roles.idle]],
  ["Growth", "Births %.1f   ·   Deaths %.1f per 1,000" % rates],
  ["Water", ("Fresh water, piped in" if not sim.Life.spring(sim, c) else "Fresh water") if sim.Life.fresh(sim, c) else "No fresh water"],
  ["Defence", "%d   ·   %s   ·   Health %d of %d" % [sim.Siege.strength(sim, c), ("Walls %d of %d" % [sim.armor_of(c), sim.armor_max(c)]) if sim.armor_max(c) else ("Walls broken" if "City walls" in c.get("broken", []) else "No walls"), c.hp, sim.city_max(c)]],
  ["Governor", sim.Governors.of(sim, c).name if sim.Governors.of(sim, c) else "None posted"],
  ["Border", "Next tile in %s" % app.turns_left(left, sim.border_rate(c))],
  ["Upkeep", "Wages %.1f   ·   Buildings %.1f" % [c.get("wages", 0.0), c.get("maintenance", 0.0)]]]
 if sim.has("Electricity"):
  var e = sim.Works.energy(sim, c)
  rows.append(["Energy", "%d of %d MW   ·   %.0f%% met" % [e[0], e[1], c.get("energy", [0, 0, 0.0])[2] * 100.0]])
  rows.append(["Grid", "Joined to %d other cit%s" % [c.wired, "y" if c.wired == 1 else "ies"] if c.get("wired", 0) else "Alone. Power lines join it to others"])
 if c.get("plague", 0) > sim.turn: rows.push_front(["Plague", "%d more turns" % (c.plague - sim.turn)])
 var splits = [["CULTURE", "culture"], ["RELIGION", "faith"]]
 var folk = splits.map(func(s): return app.Arms.shares(sim, c, s[1]))
 var draw = soc.draws(sim, c)
 var moved = soc.traffic(sim, c)
 var tall = bars.size() * 30 + 30 + mini(6, why.size()) * 20 + rows.size() * 23 + 20 + 62 + mini(6, draw.size()) * 20 + maxi(1, mini(4, moved.size())) * 22
 for s in folk: tall += 34 + maxi(1, s.size()) * 28 + 6
 var a = ui.scroll(d, 8, 212, 330, d.size.y - 218, tall)
 app.keep_scroll(a)
 var y = 0
 for r in bars:
  var good = r[1] / 100.0 if r[3] else 1.0 - r[1] / 100.0
  ui.txt(a, r[0], 6, y, 90, 22, 13, ui.MUTED)
  ui.txt(a, r[2] if r[2] else "%d" % r[1], 102, y, 206, 22, 13, ui.TEXT, false, 2)
  ui.meter(a, 6, y + 22, 302, r[1] / 100.0, Color("5fcf74") if good >= 0.6 else (Color("f0cd4a") if good >= 0.35 else Color("e2574c")))
  y += 30
 ui.txt(a, "WHAT MOVES LOYALTY   ·   %+.1f A TURN" % sim.Loyalty.change(sim, c), 6, y + 4, 302, 22, 12, ui.GOLD)
 y += 28
 for r in why.slice(0, 6):
  ui.txt(a, r[0], 6, y, 220, 20, 13, ui.TEXT)
  ui.txt(a, "%+.1f" % r[1], 230, y, 78, 20, 13, ui.SEA if r[1] > 0 else Color("ff9783"), false, 2)
  y += 20
 var net = moved.reduce(func(t, m): return t + m[1], 0)
 ui.txt(a, "MIGRATION   ·   %+d IN TEN TURNS" % net, 6, y + 4, 302, 22, 12, ui.GOLD)
 y += 28
 if not moved:
  ui.txt(a, "Nobody has come or gone", 6, y, 302, 20, 13, ui.MUTED)
  y += 22
 for m in moved.slice(0, 4):
  var there = ui.txt(a, "%s %s" % ["From" if m[1] > 0 else "To", m[0].name], 6, y, 210, 20, 13, app.Arms.main(sim, m[0].owner).lightened(0.3))
  there.mouse_filter = Control.MOUSE_FILTER_STOP
  there.tooltip_text = m[2]
  ui.txt(a, "%+d" % m[1], 230, y, 78, 20, 13, ui.SEA if m[1] > 0 else Color("ff9783"), false, 2)
  y += 22
 ui.txt(a, "WHAT DRAWS PEOPLE HERE   ·   %+d" % roundi(draw.reduce(func(t, r): return t + r[1], 0.0)), 6, y + 4, 302, 22, 12, ui.GOLD)
 y += 28
 for r in draw.slice(0, 6):
  ui.txt(a, r[0], 6, y, 220, 20, 13, ui.TEXT)
  ui.txt(a, "%+d" % roundi(r[1]), 230, y, 78, 20, 13, ui.SEA if r[1] > 0 else Color("ff9783"), false, 2)
  y += 20
 for j in 2:
  ui.txt(a, splits[j][0], 6, y + 8, 300, 22, 12, ui.GOLD)
  y += 32
  var rest = 100.0
  for r in folk[j]:
   var tone = app.Arms.main(sim, r[0])
   ui.icon(a, app.Arms.crest(sim, r[0]) if j == 0 else app.Arms.faith_sign(sim, r[0]), 6, y, 20, tone.lightened(0.25))
   ui.txt(a, sim.label(r[0]) if j == 0 else sim.players[r[0]].faith, 34, y - 1, 200, 22, 13, ui.TEXT)
   ui.txt(a, "%d%%" % roundi(r[1]), 240, y - 1, 68, 22, 13, ui.PALE, false, 2)
   ui.meter(a, 34, y + 20, 274, r[1] / 100.0, tone)
   rest -= r[1]
   y += 28
  if not folk[j]:
   ui.txt(a, "Nobody here follows a faith yet" if j else "No culture has taken root yet", 6, y, 300, 22, 13, ui.MUTED)
   y += 28
  y += 6
 for r in rows:
  ui.txt(a, r[0], 6, y, 96, 22, 13, ui.MUTED)
  ui.txt(a, r[1], 102, y, 208, 22, 12 if r[1].length() > 34 else 13, ui.TEXT)
  y += 23

const MADE = ["food", "industry", "gold", "science", "influence"]
static func jobs(app, c):
 var ui = app.ui
 var sim = app.sim
 var d = ui.panel(app.hud, 1082, 114, 340, 482 if app.net.active() else 520, ui.INK, ui.LINE, 4)
 d.name = "CityJobs"
 ui.block(d, 1, 1, 338, 66, Color("2f9a955c"))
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
