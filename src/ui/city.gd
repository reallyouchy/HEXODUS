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
 ui.txt(d, ("Colony" if sim.Stewards.colony(sim, c) else sim.CITIES[sim.stage(c)]) + "   /   " + ("%.2fk people" % c.get("people", float(c.pop)) if sim.camp_left(c) < 0 and not c.has("holy") and not sim.Colonies.young(c) else "%.2fk" % c.get("people", float(c.pop))), 61, 34, 250, 24, 15, ui.MUTED)
 var left = sim.camp_left(c)
 if left >= 0:
  var note = ui.txt(d, "Breaks up in %d turn%s" % [left, "" if left == 1 else "s"], 170, 34, 158, 24, 14, Color("ff9783") if left < 4 else ui.GOLD, false, 2)
  note.mouse_filter = Control.MOUSE_FILTER_STOP
  note.tooltip_text = "Two things make this camp a village for good:\n1.  a farm of its own, once you know Agriculture\n2.  a trade route to a village or anything larger\nIt stays one even if the farm or the route is lost later.\n\nCamps follow the herds. When one breaks up half of its people reach your other settlements. From your last camp one band sets out again.\nWhatever it builds from before Agriculture keeps it here longer, once for each kind.\nIt waits up to %d turns for a band of hunter-gatherers that is nearly ready." % sim.LAST_CALL
 elif sim.Colonies.young(c):
  # What the colony has and what it lacks, as small marks that say more when pointed at.
  var days = sim.Colonies.left(sim, c)
  var need = sim.Colonies.needs(sim, c)
  var note = ui.txt(d, "%d of %d   ·   %d turn%s" % [need.filter(func(r): return r[2]).size(), need.size(), days, "" if days == 1 else "s"], 170, 34, 158, 24, 14, Color("ff9783") if days < 4 else ui.GOLD, false, 2)
  note.mouse_filter = Control.MOUSE_FILTER_STOP
  note.tooltip_text = "To become a town before its time is up, this colony needs\n" + "\n".join(need.map(func(r): return "%s  %s   ·   %s" % ["✓" if r[2] else "✗", r[0], r[1]]))
 elif sim.Siege.besieged(sim, c) or sim.Siege.revolting(sim, c) or sim.Siege.puppet(c) or c.has("razing"):
  var state = "Razing" if c.has("razing") else ("Besieged" if sim.Siege.besieged(sim, c) else ("Revolt until %d" % c.revolt if sim.Siege.revolting(sim, c) else "Puppet state"))
  ui.txt(d, state, 170, 34, 158, 24, 14, ui.SEA if state == "Puppet state" else Color("ff9783"), false, 2)
 elif sim.Stewards.run(c):
  var own = sim.Stewards.run(c) == "Colony"
  var who = ui.txt(d, "Runs itself" if own else sim.Stewards.run(c), 236, 34, 92, 24, 14, ui.SEA if own else preload("res://src/holdings.gd").GOVERNOR, false, 2)
  ui.fit(who, 92)
 elif c.has("holy"): 
  var holy = ui.icon(d, "../production/holycity", 306, 36, 24)
  holy.mouse_filter = Control.MOUSE_FILTER_STOP
  holy.tooltip_text = "Holy city of " + sim.players[c.holy].faith
  ui.txt(d, "Holy city", 200, 36, 100, 24, 14, ui.GOLD, false, 2)
 if c.owner == sim.active and sim.bombard_targets(c): ui.glyph(d, "Bomb", 262, 4, 35, 33, app.aim_for.bind("bombard"), "Bombard enemy troops within %d tiles, once a turn" % sim.town_range(c), 5, 21)
 ui.glyph(d, "Close", 302, 4, 33, 35, app.select.bind(-1), "Deselect", 2, 18)
 if c.owner == sim.active and sim.stage(c) > 0 and not sim.is_capital(c) and not c.get("planetary", false):
  var no = sim.Loyalty.bars(sim, c)
  var why = "Set it free. It becomes a free city that thinks well of you" + ("\n" + no if no else "") + "\n" + "\n".join(sim.Loyalty.grounds(sim, c).map(func(r): return "%s  %s" % ["✓" if r[1] else "✗", r[0]]))
  ui.glyph(d, "../production/free", 226 if sim.bombard_targets(c) else 266, 4, 33, 35, app.free_town if no == "" else Callable(), why, 5 if app.confirming == -20 - c.at else 2, 20)
 if sim.stage(c) == 0 and c.owner == sim.active: ui.glyph(d, "Delete", 266, 4, 33, 35, app.strike_camp, "Disband this camp. " + ("Its people move to your other settlements." if sim.towns(c.owner).size() > 1 else "One band of hunter-gatherers sets out. Anyone else moves to other peoples."), 5 if app.confirming == -10 - c.at else 2, 18)
 ui.rule(d, 1, 66, 338)
 var minted = sim.has("Currency")
 ui.txt(d, "Food %+d   Industry +%d   " % [v[0], v[1]] + ("Gold +%d   " % v[3] if minted else "") + "Influence %d" % roundi(sim.city_influence(c, v)), 4, 72, 332, 24, 13, ui.TEXT, false, 1)
 # Food is not stored. The bar shows how near the next resident is at the present surplus.
 var grow = sim.Life.growth(sim, c, v[0])
 ui.meter(d, 16, 98, 308, grow[0], Color("aed776") if grow[1] >= 0 else Color("ff9783"))
 var last = sim.last_days(c)
 ui.txt(d, "Empty in %d turn%s without more food" % [last, "" if last == 1 else "s"] if last > 0 else sim.Life.ahead(grow[1]), 16, 107, 220, 22, 13, ui.SEA if grow[1] >= 0 and last < 0 else Color("ff9783"))
 var taught = ui.txt(d, "Science %+d" % v[2], 170, 107, 154, 22, 13, ui.PALE, false, 2)
 taught.mouse_filter = Control.MOUSE_FILTER_STOP
 taught.tooltip_text = "Science this city makes each turn: %d from its residents, the rest from buildings, specialists, gifts and trade" % c.pop
 var pair = sim.Works.partner(sim, c)
 var whole = sim.Works.planet_check(sim, c) == ""
 if pair or whole or widens(app, c) and (app.ordering or app.placing == "City centre" or not sim.Stewards.run(c)):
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
  elif k == "Trade" and sim.Economy.Bank.here(c) and sim.Economy.Bank.full(sim, sim.p):
   ui.alert(tab, 98, 5)
   tab.tooltip_text = "The bank is full"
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
 if minted: ui.btn(d, "Economy", 228, 143, 100, 28, app.open.bind("Economy"), 0, "Taxes, prices, savings and every trade route", 13)
 var tall = rows.size() * 138 + free.size() * 44 + (54 if not rows else 0) + (preload("res://src/ui/economy.gd").BANK_TALL + 14 if banked else 0)
 var a = ui.scroll(d, 8, 174, 330, d.size.y - 182, tall)
 app.keep_scroll(a)
 var y = 0
 if banked: y = preload("res://src/ui/economy.gd").deposit_box(app, a, 4, 0, 304) + 14
 for u in free:
  var b = ui.btn(a, "Merchant ready   ·   choose a route", 4, y, 304, 38, app.focus_unit.bind(u), 1, "Selects this merchant. In a settlement of yours, click a marked city to send it", 14)
  b.name = "Idle%d" % u.uid
  y += 44
 if not rows:
  ui.txt(a, "No route begins or ends here. Train a Merchant and send it to another settlement." if sim.has("Trade") else "Learn Trade to train merchants.", 6, y, 300, 48, 14, ui.MUTED, false, 1, true)
  y += 54
 for r in rows:
  lane_card(app, a, r, 4, y)
  y += 138

## One route: how far its merchant has come, and what each side sends and earns.
static func lane_card(app, a, r, x, y):
 var ui = app.ui
 var sim = app.sim
 var b = ui.btn(a, "", x, y, 304, 132, app.show_lane.bind(r.unit.uid) if not r.guest else Callable(), 5 if r.held else 0, "" if r.guest else "Follow this merchant")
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
  ui.fit(b.get_child(b.get_child_count() - 1), 192)
  ui.txt(b, "Earns %d gold a trip" % pay if pay else ("Paid in goods" if (r.got if side == 0 else r.sent) else "Earns friendship"), 104, 80 + side * 32, 192, 17, 12, ui.SEA)
  ui.fit(b.get_child(b.get_child_count() - 1), 192)

const Reasons = preload("res://src/ui/reasons.gd")
const FOCUS_ICONS = {"Balanced": "Government", "Food": "Food", "Production": "Mine", "Gold": "Gold", "Science": "Knowledge", "Culture": "Culture"}

static func population(app, d, c, v):
 var ui = app.ui
 var sim = app.sim
 for i in sim.FOCUS.size():
  var k = sim.FOCUS[i]
  var open = not (k == "Gold" and not sim.has("Currency"))
  ui.glyph(d, FOCUS_ICONS[k], 14 + i * 53, 146, 48, 34, app.set_focus.bind(k) if open and not sim.Stewards.run(c) else Callable(), k + ("   ·   %s decide%s this   ·   change the aim under Production" % [sim.Stewards.title(sim, c), "" if sim.Stewards.run(c) == "Colony" else "s"] if sim.Stewards.run(c) else "   ·   residents who are not pinned follow this"), 3 if c.focus == k else 0, 20)
 var roles = sim.assign(c)
 ui.txt(d, "%d residents   ·   %d pinned   ·   %s" % [c.pop, sim.pins(c), c.focus.to_lower()], 14, 182, 230, 24, 13, ui.MUTED)
 if sim.pins(c): ui.btn(d, "Release all", 244, 184, 82, 24, app.unpin_all, 0, "Let every resident follow the focus", 12)
 var staffed = roles.desks.values().reduce(func(a, b): return a + b, 0)
 var a = ui.scroll(d, 8, 212, 330, d.size.y - 218, 10)
 app.keep_scroll(a)
 var y = 0
 for e in figures(app, c, roles, staffed): y = figure(app, a, e, y)
 a.custom_minimum_size.y = y + 8

const RED = Color("ff9783")
## Every figure of the tab: its name, what it stands at, and a list that unfolds to show what it is made of.
## A row is [what, how much], with a color and a note under the pointer where it has them. A row with one part is a heading.
static func figures(app, c, roles, staffed):
 var ui = app.ui
 var sim = app.sim
 var soc = sim.society
 var out = []
 # Parts that add up, green where they help and red where they harm.
 var parts = func(rows, good = 1.0, form = "%+d"): return rows.map(func(r): return [r[0], form % (roundi(r[1]) if form == "%+d" else r[1]), ui.SEA if r[1] * good > 0.0 else RED] if not r[1] is String else [r[0], r[1], ui.TEXT])
 var add = func(name, value, rows, more = {}): out.append({"name": name, "value": value, "rows": rows}.merged(more))
 var g = Reasons.growth(sim, c)
 var n = g.next[1]
 var rate = g.births - g.deaths
 var tone = func(v): return ui.SEA if v > 0.0 else (RED if v < 0.0 else ui.TEXT)
 add.call("Population growth", "%+.1f%% a turn" % rate, [[sim.Life.ahead(n), ""], ["Births", "%+.1f%%" % g.births, ui.SEA], ["Deaths", "%+.1f%%" % -g.deaths, RED], ["Change each turn", "%+.2fk people" % g.gain, tone.call(g.gain)], ["Food to spare", "%+d" % g.net, tone.call(g.net)], ["Fields in " + sim.Seasons.season_name(sim, c), "%d%%" % roundi(sim.Seasons.season_share(sim, c) * 100.0), tone.call(sim.Seasons.season_share(sim, c) - 1.0)]] + ([["Nature failing in your land", "-%d food" % c.worn, RED]] if c.get("worn", 0) > 0 else []),
  {"meter": g.next[0], "tone": Color("aed776") if n >= 0 else RED})
 add.call("Births", "%.1f%% a turn" % g.births, parts.call(g.born, 1.0, "%+.1f%%"))
 add.call("Deaths", "%.1f%% a turn" % g.deaths, parts.call(g.dead, -1.0, "%+.1f%%"))
 # Whoever moves in or out is no birth and no death.
 var flow = c.get("flow", 0.0)
 var moved = soc.traffic(sim, c)
 add.call("Migration", "%+.2fk a turn" % flow, ([["LAST TEN TURNS"]] + moved.map(func(m): return ["%s %s   ·   %s" % ["From" if m[1] > 0 else "To", m[0].name, m[2].to_lower()], "%+.1fk" % m[1], ui.SEA if m[1] > 0 else RED]) if moved else [["Nobody has come or gone", ""]]) + [["WHAT DRAWS PEOPLE HERE, OR DRIVES THEM OFF"]] + parts.call(soc.draws(sim, c)))
 var loyal = sim.Loyalty.share(sim, c)
 var level = func(name, v, rows, good = true, word = ""):
  var fine = v / 100.0 if good else 1.0 - v / 100.0
  add.call(name, word if word else "%d" % v, rows, {"meter": v / 100.0, "tone": Color("5fcf74") if fine >= 0.6 else (Color("f0cd4a") if fine >= 0.35 else Color("e2574c"))})
 # No store that empties: the share the reasons add up to, and the step it leads to.
 var stands = sim.Loyalty.outlook(sim, c)
 var tint = Color(["e2574c", "ee8a4a", "f0cd4a", "d9e0c4", "5fcf74"][sim.Loyalty.standing(c)])
 var shock = c.get("stand", {}).get("shock", 0.0)
 add.call("Loyalty", "%d%%   ·   %s" % [loyal, stands[0]], [[stands[1], "", ui.PALE], ["What people start from", "50%", ui.TEXT]] + parts.call(sim.Loyalty.factors(sim, c).map(func(r): return [r[0], r[1] * sim.Loyalty.SHARE]), 1.0, "%+.0f%%") + ([["Lately, fading", "%+.0f%%" % shock, ui.SEA if shock > 0.0 else RED]] if absf(shock) >= 0.5 else []), {"tint": tint})
 if not c.get("planetary", false):
  var alive = 100.0 * sim.Nature.city(sim, c)
  level.call("Nature", alive, [["Land, herds and waters about the city", sim.Nature.word(alive / 100.0), ui.TEXT], ["Food lost to worn land", "-%d" % c.worn if c.get("worn", 0) > 0 else "None", RED if c.get("worn", 0) > 0 else ui.TEXT]], true, "%d%%   ·   %s" % [roundi(alive), sim.Nature.word(alive / 100.0)])
 level.call("Happiness", soc.happiness(sim, c), parts.call(Reasons.happiness(sim, c)))
 level.call("Health", sim.health(c), parts.call(Reasons.health(sim, c)))
 level.call("Crime", soc.crime(sim, c), parts.call(Reasons.crime(sim, c), -1.0), false)
 if c.get("plague", 0) > sim.turn: add.call("Plague", "%d more turns" % (c.plague - sim.turn), [["Health", "-20", RED], ["Pull on newcomers", "-25", RED]])
 for s in [["Culture", "culture"], ["Religion", "faith"]]:
  var folk = app.Arms.shares(sim, c, s[1])
  var sway = Reasons.sway(sim, c, s[1])
  add.call(s[0], ("%s %d%%" % [sim.label(folk[0][0]) if s[1] == "culture" else sim.players[folk[0][0]].faith, roundi(folk[0][1])]) if folk else "None yet", ([["WHO WINS PEOPLE OVER"]] + parts.call(sway)) if sway else [["Nobody spreads one here", ""]], {"shares": folk, "aspect": s[1]})
 add.call("At work", "%d land   ·   %d buildings   ·   %d center" % [roles.tiles.size() + roles.crew.values().reduce(func(a, b): return a + b, 0), staffed, roles.idle], Reasons.work(sim, c, roles).map(func(r): return [r[0], "%d" % r[1], ui.TEXT]))
 add.call("Water", "Fresh water" if sim.Life.fresh(sim, c) else "No fresh water", [[Reasons.water(sim, c), ""]])
 var wall = Reasons.armor(sim, c)
 var bare = "Walls broken" if "City walls" in c.get("broken", []) else "No walls"
 add.call("Defence", "%d   ·   %s   ·   Health %d of %d" % [sim.Siege.strength(sim, c), bare if not wall else "Walls %d" % sim.armor_of(c), c.hp, sim.city_max(c)], [["STRENGTH"]] + parts.call(Reasons.defense(sim, c)) + [["WALLS"]] + (parts.call(wall) if wall else [[bare, ""]]))
 var chief = sim.Governors.of(sim, c)
 var craft = []
 if chief:
  craft = [["Level %d" % sim.Governors.level(chief), "In office" if sim.Governors.seated(sim, chief) else "Arrives in %d" % (chief.ready - sim.turn), ui.SEA], ["Runs the city" if sim.Stewards.run(c) == chief.name else "You run the city", "", ui.SEA]]
  for t in chief.traits: craft.append([sim.Governors.trait_row(t)[0], sim.Governors.trait_row(t)[1], ui.TEXT])
 add.call("Governor", chief.name if chief else (sim.Stewards.run(c) + ("   ·   over all the world" if sim.Stewards.worldly(sim, sim.Stewards.chief(sim, c)) else "   ·   from their seat") if sim.Stewards.chief(sim, c) else "None posted"), craft if craft else [["Nobody governs here", ""]])
 var left = maxf(0.0, sim.border_cost(c) - c.get("border", 0.0))
 add.call("Border", "Next tile in %s" % app.turns_left(left, sim.border_rate(c)), [["Saved for the next tile", "%d of %d" % [c.get("border", 0.0), sim.border_cost(c)], ui.TEXT], ["GROWTH EACH TURN"]] + parts.call(Reasons.border(sim, c), 1.0, "%+.1f"))
 add.call("Upkeep", "%.1f gold" % (c.get("wages", 0.0) + c.get("maintenance", 0.0)), [["Wages of those who staff buildings", "%.1f" % c.get("wages", 0.0), ui.TEXT], ["Care of %d buildings" % c.built.size(), "%.1f" % c.get("maintenance", 0.0), ui.TEXT]])
 if sim.has("Electricity"):
  var e = sim.Works.energy(sim, c)
  add.call("Energy", "%d of %d MW   ·   %.0f%% met" % [e[0], e[1], c.get("energy", [0, 0, 0.0])[2] * 100.0], parts.call(Reasons.energy(sim, c)))
  add.call("Grid", "Joined to %d other cit%s" % [c.wired, "y" if c.wired == 1 else "ies"] if c.get("wired", 0) else "Alone", [["Power lines share what is left over", ""]])
 return out

## One figure, and its list where it has been unfolded.
static func figure(app, a, e, y):
 var ui = app.ui
 var sim = app.sim
 var open = app.folk_open.get(e.name, false)
 var flip = func(): app.folk_open[e.name] = not open; app.rebuild()
 var b = ui.btn(a, "", 2, y, 308, 24, flip, 2)
 b.name = e.name.replace(" ", "")
 b.mouse_filter = Control.MOUSE_FILTER_PASS
 ui.txt(b, "▴" if open else "▾", 2, 0, 16, 24, 14, ui.GOLD)
 ui.txt(b, e.name, 20, 0, 130, 24, 13, ui.PALE if open else ui.MUTED)
 var from = 24 + ceilf(ui.BODY.get_string_size(e.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x) + 6
 ui.fit(ui.txt(b, e.value, from, 0, 304 - from, 24, 13, e.get("tint", ui.TEXT), false, 2), 304 - from)
 y += 24
 if e.has("meter"):
  ui.meter(a, 6, y, 302, e.meter, e.tone)
  y += 9
 if not open: return y + 3
 for r in e.get("shares", []):
  var tone = app.Arms.main(sim, r[0])
  ui.icon(a, app.Arms.crest(sim, r[0]) if e.aspect == "culture" else app.Arms.faith_sign(sim, r[0]), 20, y + 2, 20, tone.lightened(0.25))
  ui.txt(a, sim.label(r[0]) if e.aspect == "culture" else sim.players[r[0]].faith, 48, y, 190, 22, 13, ui.TEXT)
  ui.txt(a, "%d%%" % roundi(r[1]), 240, y, 64, 22, 13, ui.PALE, false, 2)
  ui.meter(a, 48, y + 21, 256, r[1] / 100.0, tone)
  y += 29
 for r in e.rows:
  if r.size() == 1:
   ui.txt(a, r[0], 20, y + 3, 284, 20, 11, ui.GOLD)
   y += 23
   continue
  var wide = ceilf(ui.BODY.get_string_size(r[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x) + 4 if r[1] else 0.0
  # Long words on both sides take a line each.
  if wide > 150:
   ui.txt(a, r[0], 20, y, 284, 20, 13, ui.TEXT)
   ui.fit(ui.txt(a, r[1], 32, y + 18, 272, 20, 12, r[2]), 272)
   y += 40
   continue
  ui.fit(ui.txt(a, r[0], 20, y, 278 - wide, 20, 13, ui.TEXT), 278 - wide)
  if r[1]: ui.txt(a, r[1], 304 - wide, y, wide, 20, 13, r[2], false, 2)
  y += 20
 return y + 8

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
  var by = sim.schooled(k)
  var room = sim.places(c, k)
  ui.txt(b, "+%d %s each%s" % [job[2], MADE[job[1]], "  ·  schooled" if by else ""] if c.pop > 1 else "Opens at two residents", 10, 25, 190, 20, 12, ui.MUTED)
  if by:
   b.mouse_filter = Control.MOUSE_FILTER_STOP
   b.tooltip_text = "Work for people with schooling. One place, and one more for each of these in the city: %s" % ", ".join(by.map(func(o): return o.to_lower()))
  for n in room:
   var pinned = n < held
   var tip = "Pinned here. Click to release" if pinned else ("Works here now. Click to pin" if n < here else "Free place. Click to pin a resident here")
   var at = 262 - (room - 1 - n) * 36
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
