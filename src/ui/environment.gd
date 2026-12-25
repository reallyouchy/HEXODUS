extends RefCounted
## The state of the planet: how warm it has become, who warmed it, what it does to the weather, and what can be done.
const HOT = Color("ff7a4a")

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var C = sim.Climate
 var S = sim.society
 var d = app.frame("Environment", 1240, 700)
 var full = C.meter(sim)
 var tone = Color("67d87a").lerp(Color("f0c040"), clampf(full * 2.0, 0.0, 1.0)).lerp(Color("e23a2a"), clampf(full * 2.0 - 1.0, 0.0, 1.0))
 # The meter.
 ui.icon(d, "Environment", 34, 86, 44, tone)
 ui.txt(d, "Global warming", 90, 84, 300, 34, 23, ui.PALE, true)
 ui.txt(d, "%d%%" % roundi(full * 100), 1090, 80, 116, 40, 30, tone, true, 2)
 var bar = ui.put(d, Control.new(), 90, 120, 1116, 18)
 bar.draw.connect(func():
  bar.draw_rect(Rect2(0, 0, 1116, 18), Color("0a2b30"))
  bar.draw_rect(Rect2(0, 0, 1116 * full, 18), tone)
  bar.draw_line(Vector2(1116 * C.START / C.MOST, -3), Vector2(1116 * C.START / C.MOST, 21), ui.PALE, 2.0))
 ui.txt(d, "The white mark is where the sea starts to take low coasts", 90, 140, 600, 22, 13, ui.MUTED)
 # Figures.
 var tiles = sim.world.tiles
 var drowned = 0
 var soon = 0
 var low = 0
 for i in tiles.size():
  var t = tiles[i]
  drowned += int(t.has("dry"))
  if t.owner == p.id:
   soon += int(t.has("sinking"))
   low += int(C.at_risk(sim, i, 1.0))
 var mine = p.get("carbon", 0.0)
 var world = 0.0
 for f in sim.players: world += f.get("carbon", 0.0)
 var cards = [["Average temperature", "%.1f °C" % (C.BASE + S.warming), "%+.2f° since the first fires" % S.warming], ["Sea level", "+%.1f m" % C.sea_level(sim), "%d tiles under water" % drowned],
  ["Your carbon footprint", "%d Mt" % roundi(mine * 10), "%d%% of the world's   ·   each turn" % roundi(100.0 * mine / maxf(0.01, world))], ["World emissions", "%d Mt" % roundi(world * 10), "The planet absorbs 160 Mt a turn"],
  ["Weather disasters", "%.1f×" % C.fury(sim), "as often as on a cool world"], ["Your coast", "%d at risk" % low, "%d will flood within turns" % soon if soon else "nothing floods soon"]]
 for j in cards.size():
  var b = ui.panel(d, 34 + j * 196, 170, 188, 104, ui.BLUE, HOT if j == 5 and soon else ui.LINE, 4, false)
  ui.txt(b, cards[j][0], 10, 8, 168, 22, 13, ui.GOLD)
  ui.txt(b, cards[j][1], 10, 30, 168, 38, 25, ui.PALE, true)
  ui.fit(ui.txt(b, cards[j][2], 10, 72, 170, 22, 12, ui.MUTED), 170)
 # Temperature so far.
 ui.txt(d, "WARMING SO FAR", 34, 288, 380, 22, 13, ui.GOLD)
 var past = sim.options.get("heat_log", []) + [S.warming]
 var plot = ui.put(d, Control.new(), 34, 312, 384, 150)
 plot.draw.connect(func():
  plot.draw_rect(Rect2(0, 0, 384, 150), Color("0a2b3090"))
  var top = maxf(1.5, past.max() * 1.2)
  for k in range(1, int(top * 0.88) + 1):
   plot.draw_line(Vector2(0, 150 - 150 * k / top), Vector2(384, 150 - 150 * k / top), Color(ui.MUTED, 0.25), 1.0)
   plot.draw_string(ui.BODY, Vector2(5, 146 - 150 * k / top), "+%d°" % k, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, ui.MUTED)
  if past.size() > 1: plot.draw_polyline(PackedVector2Array(range(past.size()).map(func(i): return Vector2(384.0 * i / (past.size() - 1), 149.0 - 148.0 * past[i] / top))), HOT, 2.0, true))
 # Who warms the world.
 ui.txt(d, "CARBON BY PEOPLE", 34, 472, 380, 22, 13, ui.GOLD)
 var known = sim.players.filter(func(f): return f.id == p.id or sim.met(p, f))
 known.sort_custom(func(a, b): return a.get("carbon", 0.0) > b.get("carbon", 0.0))
 var a = ui.scroll(d, 34, 496, 384, 180, known.size() * 30)
 var most = maxf(0.1, known[0].get("carbon", 0.0))
 for j in known.size():
  var f = known[j]
  ui.icon(a, "../civilizations/" + sim.CIVS[f.civ][6], 0, j * 30 + 2, 22, Color(sim.CIVS[f.civ][7]))
  ui.fit(ui.txt(a, sim.CIVS[f.civ][0], 30, j * 30, 110, 26, 14, ui.PALE if f.id == p.id else ui.TEXT), 110)
  ui.meter(a, 146, j * 30 + 11, 150, f.get("carbon", 0.0) / most, Color(sim.CIVS[f.civ][7]))
  ui.txt(a, "%d Mt" % roundi(f.get("carbon", 0.0) * 10), 300, j * 30, 64, 26, 13, ui.MUTED, false, 2)
 # What can be done about it.
 ui.txt(d, "CLIMATE WORKS", 440, 288, 380, 22, 13, ui.GOLD)
 var y = 312
 for k in C.WORKS:
  var row = C.WORKS[k]
  var on = C.running(sim, p, k)
  var open = sim.has(row[1])
  var b = ui.panel(d, 440, y, 376, 116, ui.BLUE, ui.GOLD if on else ui.LINE, 4, false)
  ui.txt(b, row[0], 12, 8, 230, 28, 18, ui.PALE, true)
  ui.txt(b, row[3], 12, 40, 352, 70, 14, ui.TEXT if open else ui.MUTED, false, 0, true)
  ui.btn(b, ("Stop" if on else "Start  ·  %d gold" % row[2]) if open else "Climate Control", 232, 8, 134, 30, toggle.bind(app, k) if open else Callable(), 4 if on else (1 if open else 0), "%d gold each turn" % row[2], 14)
  y += 124
 var steps = [["Engineering", "Sea walls save their tile and all beside it"], ["Ecology", "A quarter less carbon, and Rewilding"], ["Carbon Capture", "Half the carbon, and Clean skies cools by 0.2°"], ["Fusion Power", "Cuts carbon by three fifths"]]
 for j in steps.size():
  var got = sim.has(steps[j][0])
  ui.icon(d, "Check" if ResourceLoader.exists("res://art/icons/Check.svg") and got else "Knowledge", 442, y + 4 + j * 28, 16, ui.SEA if got else ui.MUTED)
  ui.fit(ui.txt(d, "%s   ·   %s" % [steps[j][0], steps[j][1]], 466, y + j * 28, 350, 24, 13, ui.TEXT if got else ui.MUTED), 350)
 # The grades of every disaster, on its own scale.
 ui.txt(d, "DISASTER GRADES", 838, 288, 370, 22, 13, ui.GOLD)
 var kinds = sim.hazards.GRADES.keys()
 var s = ui.scroll(d, 838, 312, 370, 364, kinds.size() * 34)
 for j in kinds.size():
  ui.txt(s, kinds[j], 0, j * 34, 86, 26, 13, HOT if kinds[j] in C.FED else ui.TEXT)
  for n in 3:
   ui.block(s, 88 + n * 89, j * 34 + 22, 84, 3, Color(sim.hazards.SHADES[n]))
   ui.fit(ui.txt(s, sim.hazards.grade_name(kinds[j], n), 88 + n * 89, j * 34, 84, 22, 12, ui.MUTED, false, 1), 84)

static func toggle(app, k):
 var why = app.sim.Climate.toggle(app.sim, app.sim.p, k)
 if why: app.toast(why)
 else: app.sfx("discover")
 app.rebuild()
