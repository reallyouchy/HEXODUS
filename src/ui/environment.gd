extends RefCounted
## The state of the planet: the climate of the age, how far people have warmed it, what that does to the weather and the
## fields, and, once they can, the levers by which its makers set it.
const HOT = Color("ff7a4a")
const COLD = Color("8fc8f2")

static func shade(d): return Color("e8ecd8").lerp(COLD, clampf(-d / 2.5, 0.0, 1.0)) if d < 0.0 else Color("e8ecd8").lerp(Color("f0c040"), clampf(d, 0.0, 1.0)).lerp(Color("e8402c"), clampf((d - 1.0) / 3.0, 0.0, 1.0))
static func signed(d): return "%s%.1f°" % ["+" if d > 0.049 else "−" if d < -0.049 else "±", absf(d)]

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var C = sim.Climate
 var E = C.Epochs
 var S = sim.society
 var d = app.frame("Environment", 1240, 720)
 var total = E.total(sim)
 var spell = E.spell(sim)
 var tone = shade(total)
 # What the weather of the world is now.
 var name = "Settled climate"
 var note = "The seasons keep their time. Ice stays at the poles and rain falls where it always did"
 var tail = ""
 if not E.keepers(sim).is_empty():
  name = "A climate in hand"
  note = "%s can set the warmth of the whole world. It has no more moods of its own" % ("You" if E.commands(sim, p) else sim.label(E.keepers(sim)[0].id))
 elif S.warming >= 0.5:
  name = "Global warming"
  note = "Factories and furnaces have filled the sky with carbon. Ice melts, dry land spreads, and storms, floods and fires come %.1f times as often" % C.fury(sim)
 if E.icy(sim):
  name = E.ICE_AGE[0]
  note = E.ICE_AGE[1]
 if spell:
  # A spell goes on over whatever else the climate does.
  tail = "%s: %s" % [name, "still %s" % signed(sim.options.clime.nature + S.warming)] if name != "Settled climate" else ""
  name = spell[0]
  note = spell[1] + ". " + spell[6]
 var top = ui.panel(d, 34, 80, 800, 118, ui.BLUE, ui.LINE, 4, false)
 ui.icon(top, "Environment", 16, 14, 42, tone)
 ui.txt(top, name, 72, 10, 560, 36, 25, ui.PALE, true)
 if spell: ui.txt(top, "%d more turns" % E.spell_left(sim), 620, 16, 164, 26, 16, ui.GOLD, false, 2)
 var words = ui.txt(top, note, 72, 48, 712, 44, 15, ui.TEXT)
 words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 words.vertical_alignment = VERTICAL_ALIGNMENT_TOP
 if tail: ui.txt(top, tail, 72, 92, 712, 20, 13, ui.MUTED)
 var side = ui.panel(d, 846, 80, 360, 118, ui.BLUE, ui.LINE, 4, false)
 ui.txt(side, "Average temperature", 16, 10, 200, 22, 13, ui.GOLD)
 ui.txt(side, "%.1f °C" % (C.BASE + total), 16, 32, 200, 50, 34, ui.PALE, true)
 var parts = [["By nature", E.natural(sim)], ["From industry", S.warming]]
 if absf(E.tuned(sim)) > 0.01: parts.append(["By design", E.tuned(sim)])
 for j in parts.size():
  ui.txt(side, parts[j][0], 200, 14 + j * 30, 90, 26, 13, ui.MUTED)
  ui.txt(side, signed(parts[j][1]), 284, 14 + j * 30, 60, 26, 17, shade(parts[j][1]), false, 2)
 ui.txt(side, "The world's usual warmth is %d °C" % int(C.BASE), 16, 88, 330, 22, 13, ui.MUTED)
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
 var yields = 0
 for c in sim.towns(p.id): for i in sim.territory(c): yields += E.harvest(sim, tiles[i])
 var wild = C.fury(sim) * (1.0 if not spell else maxf(1.0, spell[4].values().max() if spell[4] else 1.0)) * (2.0 if E.icy(sim) else 1.0)
 var cards = [["Ice caps", "%d%% melted" % roundi(E.melted(sim) * 100), "their water lifts the sea"] if E.melted(sim) >= 0.01 and not E.icy(sim) else ["Ice", "%d%%" % E.iced(sim), "of all land lies under it"], ["Sea level", "%+.1f m" % C.sea_level(sim) if absf(C.sea_level(sim)) < 10 else "%+d m" % roundi(C.sea_level(sim)), "%d tiles of sea floor lie dry" % E.shelf(sim) if E.shelf(sim) else "%d tiles under water" % drowned],
  ["Your fields", "%+d food" % yields, "a turn, from the climate"], ["Your carbon footprint", "%d Mt" % roundi(mine * 10), "of the world's %d Mt a turn" % roundi(world * 10)],
  ["Worst weather", "%.1f×" % wild, "as likely as usual"], ["Your coast", "%d at risk" % low, "%d will flood within turns" % soon if soon else "nothing floods soon"]]
 var N = sim.Nature
 var alive = N.land(sim, p.id)
 cards.append(["Nature's health", "%d%%" % roundi(alive * 100.0), "in your land, %d%% in the world" % roundi(N.world(sim) * 100.0)])
 for j in cards.size():
  var b = ui.panel(d, 34 + j * 168, 208, 161, 88, ui.BLUE, HOT if j == 5 and soon or j == 6 and alive < N.POOR else ui.LINE, 4, false)
  ui.txt(b, cards[j][0], 9, 5, 146, 22, 13, ui.GOLD)
  ui.txt(b, cards[j][1], 9, 24, 146, 36, 22, N.tone(alive) if j == 6 else ui.PALE, true)
  ui.fit(ui.txt(b, cards[j][2], 9, 60, 146, 22, 12, ui.MUTED), 146)
 # The clear glass of the menu lets the land through, so what is written small stands on a ground of its own.
 ui.panel(d, 24, 300, 1192, 408, ui.BLUE, ui.CLEAR, 4, false)
 # One field for each age, in the colour of its weather.
 ui.txt(d, "THE CLIMATE OF THE AGES", 34, 304, 380, 22, 13, ui.GOLD)
 var at = clampi(int(E.mean_age(sim)), 0, 14)
 for a in 15:
  var row = E.SPELLS.get(a, [])
  var deg = E.GLACIAL if a == 0 else (E.GLACIAL * (1.0 - smoothstep(E.THAW[0], E.THAW[1], a + 0.5)) + row[2] if row else 0.0)
  var cell = ui.panel(d, 34 + a * 78.2, 326, 75, 50, Color(shade(deg).darkened(0.35), 0.95 if a <= at else 0.32), ui.PALE if a == at else ui.LINE, 3, true)
  ui.fit(ui.txt(cell, sim.AGES[a], 3, 4, 69, 18, 12, ui.PALE, false, 1), 69)
  # What is still to come is not told.
  ui.fit(ui.txt(cell, (E.ICE_AGE[0] if a == 0 else row[0] if row else "Yours to set") if a <= at or a > 11 else "?", 3, 24, 69, 20, 11, ui.TEXT if a <= at else ui.MUTED, false, 1), 69)
  cell.tooltip_text = "%s Age   ·   %s" % [sim.AGES[a], (E.ICE_AGE[1] if a == 0 else "%s. %s.\n%s" % [row[0], row[1], row[6]] if row else "Whoever finishes %s sets the warmth of the world" % C.WORKS.cooling[0]) if a <= at or a > 11 else "Nobody knows yet"]
 # Temperature so far.
 ui.txt(d, "TEMPERATURE SO FAR", 34, 384, 200, 22, 13, ui.GOLD)
 ui.txt(d, "White: nature   ·   orange: with industry", 300, 384, 300, 22, 12, ui.MUTED, false, 2)
 var past = sim.options.clime.log + [[total, S.warming]]
 var plot = ui.put(d, Control.new(), 34, 408, 566, 134)
 plot.draw.connect(func():
  plot.draw_rect(Rect2(0, 0, 566, 134), Color("0a2b3090"))
  var hi = 1.5
  var lo = -1.5
  for e in past:
   hi = maxf(hi, maxf(e[0], e[0] - e[1]) + 0.4)
   lo = minf(lo, minf(e[0], e[0] - e[1]) - 0.4)
  var y = func(v): return 134.0 * (hi - v) / (hi - lo)
  for k in range(ceili(lo), int(hi) + 1):
   if hi - lo > 5.0 and k % 2: continue
   plot.draw_line(Vector2(0, y.call(k)), Vector2(566, y.call(k)), Color(ui.MUTED, 0.5 if k == 0 else 0.16), 1.0)
   plot.draw_string(ui.BODY, Vector2(5, y.call(k) - 2), signed(k) if k else "Usual", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, ui.MUTED)
  if past.size() > 1:
   for w in [[1, HOT], [0, Color("eef4f0")]]: plot.draw_polyline(PackedVector2Array(range(past.size()).map(func(i): return Vector2(566.0 * i / (past.size() - 1), y.call(past[i][0] - (0.0 if w[0] else past[i][1]))))), w[1], 2.0, true))
 # Who warms the world.
 ui.txt(d, "CARBON BY PEOPLE", 34, 550, 250, 22, 13, ui.GOLD)
 var known = sim.players.filter(func(f): return f.id == p.id or sim.met(p, f))
 known.sort_custom(func(a, b): return a.get("carbon", 0.0) > b.get("carbon", 0.0))
 var a = ui.scroll(d, 34, 574, 276, 124, known.size() * 30)
 var most = maxf(0.1, known[0].get("carbon", 0.0))
 for j in known.size():
  var f = known[j]
  ui.icon(a, "../civilizations/" + sim.CIVS[f.civ][6], 0, j * 30 + 2, 22, sim.hue(f))
  ui.fit(ui.txt(a, sim.CIVS[f.civ][0], 30, j * 30, 110, 26, 14, ui.PALE if f.id == p.id else ui.TEXT), 110)
  ui.meter(a, 140, j * 30 + 11, 54, f.get("carbon", 0.0) / most, sim.hue(f))
  ui.txt(a, "%d Mt" % roundi(f.get("carbon", 0.0) * 10), 198, j * 30, 60, 26, 13, ui.MUTED, false, 2)
 # What wears the land, and what spares it.
 ui.txt(d, "NATURE IN YOUR LAND", 326, 550, 190, 22, 13, ui.GOLD)
 ui.txt(d, N.word(alive), 500, 550, 100, 22, 13, N.tone(alive), false, 2)
 var why = N.reasons(sim, p.id)
 var hurt = 0
 for c in sim.towns(p.id): hurt += c.get("worn", 0)
 var rows = [["Food lost to worn land", "-%d" % hurt, HOT]] if hurt else []
 rows += why.map(func(r): return [r[0], "%+d%%" % roundi(r[1] * 100.0), Color("7fd88a") if r[1] > 0.0 else Color("f0a070")])
 if rows.is_empty(): rows = [["Nothing wears it yet", "", ui.MUTED]]
 var q = ui.scroll(d, 326, 574, 274, 124, rows.size() * 24)
 for j in rows.size():
  ui.fit(ui.txt(q, rows[j][0], 0, j * 24, 200, 22, 13, ui.TEXT), 200)
  ui.txt(q, rows[j][1], 200, j * 24, 54, 22, 13, rows[j][2], false, 2)
 # The levers of the climate.
 var y0 = 384
 if sim.has(C.WORKS.cooling[1], p):
  ui.txt(d, "THE CLIMATE IN HAND", 636, y0, 370, 22, 13, ui.GOLD)
  var held = E.commands(sim, p)
  for j in E.AIMS.size():
   var row = E.AIMS[j]
   ui.btn(d, row[1], 636 + j * 191, y0 + 24, 186, 38, (func():
    E.set_aim(p, row[0])
    app.rebuild()) if held else null, 3 if held and is_equal_approx(E.aim(p), row[0]) else 0, row[2])
  ui.fit(ui.txt(d, E.AIMS.filter(func(r): return is_equal_approx(E.aim(p), r[0]))[0][2] if held else "Finish %s in one of your cities to set the warmth of the world" % C.WORKS.cooling[0], 636, y0 + 64, 570, 22, 13, ui.MUTED), 570)
  var shield = E.sky(sim, p) != ""
  for j in E.SKIES.size():
   var row = E.SKIES[j]
   ui.btn(d, row[1], 636 + j * 287, y0 + 92, 282, 38, (func():
    E.set_sky(sim, p, row[0])
    app.rebuild()) if shield else null, 3 if shield and E.sky(sim, p) == row[0] else 0, row[2])
  ui.fit(ui.txt(d, E.SKIES.filter(func(r): return r[0] == E.sky(sim, p))[0][2] if shield else "Finish %s to choose the weather over your own land" % C.WORKS.shield[0], 636, y0 + 132, 570, 22, 13, ui.MUTED), 570)
  y0 += 166
 # The grades of every disaster, on its own scale.
 ui.txt(d, "DISASTER GRADES", 636, y0, 370, 22, 13, ui.GOLD)
 var kinds = sim.hazards.GRADES.keys()
 var s = ui.scroll(d, 636, y0 + 24, 570, 698 - y0 - 24, kinds.size() * 34)
 for j in kinds.size():
  var k = E.odds(sim, kinds[j]) * (C.fury(sim) if kinds[j] in C.FED else 1.0)
  ui.txt(s, kinds[j], 0, j * 34, 104, 26, 14, HOT if k > 1.25 else COLD if k < 0.8 else ui.TEXT).tooltip_text = "%.1f× as likely as in a settled climate" % k
  for n in 3:
   ui.block(s, 110 + n * 146, j * 34 + 22, 138, 3, Color(sim.hazards.SHADES[n]))
   ui.fit(ui.txt(s, sim.hazards.grade_name(kinds[j], n), 110 + n * 146, j * 34, 138, 22, 13, ui.MUTED, false, 1), 138)
