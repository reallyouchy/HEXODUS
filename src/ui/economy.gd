extends RefCounted
## Everything about money in one place: how far the economy has come, what drives prices, what the bank does and what may go wrong.

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var E = sim.Economy
 var d = app.frame("Economy", 1240, 736)
 var at = E.stage(sim, p)
 var rise = p.get("inflation", 0.0)
 # The road from barter to the stars.
 for i in E.STAGES.size():
  var s = E.STAGES[i]
  var open = i <= at
  var b = ui.panel(d, 24 + i * 171, 82, 165, 84, Color("e6bb4ce0") if i == at else ui.BLUE, ui.GOLD if i == at else ui.LINE, 5)
  b.tooltip_text = "%s\n%s" % [s[3], "Opened by " + s[1] if s[1] else "Where every people begins"]
  b.modulate.a = 1.0 if open else 0.55
  ui.icon(b, s[2], 10, 12, 32, ui.GOLD if open else ui.MUTED)
  ui.txt(b, s[0], 48, 5, 114, 46, 14, ui.PALE, true, 0, true)
  ui.txt(b, "Now" if i == at else ("Passed" if open else s[1]), 10, 56, 150, 22, 12, ui.SEA if i == at else ui.MUTED)
 # Prices.
 var left = ui.panel(d, 24, 180, 392, 532, ui.BLUE, ui.LINE, 5, false)
 ui.txt(left, "PRICES", 16, 8, 200, 22, 13, ui.GOLD)
 ui.txt(left, "%+.1f%%" % rise, 16, 28, 200, 50, 36, Color("ff9783") if rise > 8.0 else (ui.SEA if rise < 3.0 else ui.PALE), true)
 ui.txt(left, "inflation   ·   heading for %+.1f%%" % E.goal(sim, p), 16, 76, 360, 22, 14, ui.MUTED)
 var past = p.get("inflation_log", [])
 var plot = ui.put(left, Control.new(), 16, 104, 360, 96)
 plot.draw.connect(func():
  plot.draw_rect(Rect2(0, 0, 360, 96), ui.well())
  var top = maxf(12.0, past.max() * 1.15) if past else 12.0
  for v in [0.0, 5.0, 10.0]: plot.draw_line(Vector2(0, 92 - 88 * v / top), Vector2(360, 92 - 88 * v / top), Color(ui.word(ui.MUTED), 0.3), 1.0)
  if past.size() > 1: plot.draw_polyline(PackedVector2Array(range(past.size()).map(func(i): return Vector2(360.0 * i / (past.size() - 1), 92 - 88 * maxf(0.0, past[i]) / top))), ui.word(ui.GOLD), 2.0, true))
 ui.txt(left, "WHAT MOVES THEM", 16, 210, 300, 22, 13, ui.GOLD)
 var y = 236
 var list = E.drivers(sim, p)
 for r in list:
  ui.fit(ui.txt(left, r[0], 16, y, 270, 22, 14, ui.TEXT), 268)
  ui.txt(left, "%+.1f%%" % r[1], 290, y, 86, 22, 14, Color("ff9783") if r[1] > 0 else ui.SEA, false, 2)
  y += 24
 if list.is_empty(): ui.txt(left, "Discover Currency, and prices begin to move.", 16, y, 360, 22, 14, ui.MUTED)
 ui.txt(left, "Whatever you buy in gold costs %d%% of its first price. Work paid in industry is not touched." % roundi(100.0 * sim.Money.dear(p, 1000) / 1000.0), 16, 480, 360, 44, 13, ui.MUTED, false, 0, true)
 # The bank.
 var mid = ui.panel(d, 428, 180, 392, 532, ui.BLUE, ui.LINE, 5, false)
 ui.txt(mid, "TREASURY", 16, 8, 200, 22, 13, ui.GOLD)
 ui.txt(mid, "%d gold" % p.stock.Gold, 16, 28, 200, 36, 25, ui.PALE, true)
 ui.txt(mid, "%+d a turn" % (E.income(sim, p) + int(sim.Money.flow(sim, p))), 220, 34, 156, 26, 16, ui.SEA, false, 2)
 ui.rule(mid, 16, 74, 360)
 y = 82
 if sim.has("Banking"): y = deposit_box(app, mid, 16, y, 360) + 12
 else:
  ui.txt(mid, "Discover Banking to save at interest and to steer prices.", 16, y, 360, 44, 14, ui.MUTED, false, 0, true)
  y += 56
 ui.rule(mid, 16, y, 360)
 ui.txt(mid, "THE BANK LEANS TOWARD", 16, y + 8, 300, 22, 13, ui.GOLD)
 y += 34
 for k in E.STANCES:
  var on = p.get("stance", "Steady") == k
  var b = ui.btn(mid, "", 16, y, 360, 46, func(): E.lean(sim, p, k); app.sfx("gavel"); app.rebuild(), 3 if on else 0, "")
  if not sim.has("Banking"): b.disabled = true
  ui.txt(b, k, 12, 2, 336, 24, 16, ui.PALE, true)
  ui.txt(b, E.STANCES[k][2], 12, 23, 336, 20, 12, ui.MUTED)
  y += 51
 ui.rule(mid, 16, y + 4, 360)
 y += 14
 var coin = sim.has("Fiat Currency")
 ui.btn(mid, p.coin.name if sim.Money.issued(p) else "National currency", 16, y, 176, 40, app.open.bind("Currency") if coin else Callable(), 1 if sim.Money.ready(sim, p) else 0, "Name it, watch who uses it and what it is worth" if coin else "Discover Fiat Currency", 15)
 var web = sim.Ledger.live(sim) or sim.has(sim.Ledger.NEED)
 ui.btn(mid, "World coin", 200, y, 176, 40, app.open.bind("World coin") if web else Callable(), 1 if sim.Ledger.ready(sim, p) else 0, "A coin for every people" if web else "Discover " + sim.Ledger.NEED, 15)
 # What may go wrong.
 var right = ui.panel(d, 832, 180, 384, 532, ui.BLUE, ui.LINE, 5, false)
 ui.txt(right, "ECONOMIC DISASTERS", 16, 8, 300, 22, 13, ui.GOLD)
 y = 34
 if p.get("crisis", {}):
  var now = ui.panel(right, 12, y, 360, 66, Color("f4bfa8e0"), Color("ff8a70"), 4, false)
  ui.icon(now, "Economy", 12, 16, 34, Color("ffb09a"))
  ui.txt(now, p.crisis.kind, 56, 6, 290, 28, 18, ui.PALE, true)
  ui.txt(now, "%d more turns   ·   income %d%% lower" % [maxi(1, p.crisis.until - sim.turn), int(100 * E.DISASTERS[p.crisis.kind][3])], 56, 34, 296, 22, 13, Color("ffc9ba"))
  y += 74
 for k in E.DISASTERS:
  var row = E.DISASTERS[k]
  var known = sim.has(row[0])
  var odds = E.risk(sim, p, k)
  var b = ui.panel(right, 12, y, 360, 66, Color(ui.BLUE, 0.6), ui.LINE, 4)
  b.tooltip_text = "%s. Income falls by %d%% for %d turns" % [row[4], int(row[3] * 100), row[2]]
  b.modulate.a = 1.0 if known else 0.5
  ui.txt(b, k, 12, 4, 200, 24, 16, ui.PALE, true)
  ui.txt(b, ("%.1f%% a turn" % (odds * 100.0)) if known else "from " + row[0], 190, 4, 158, 24, 13, ui.MUTED if not known else (Color("ff9783") if odds >= 0.015 else ui.SEA), false, 2)
  ui.meter(b, 12, 32, 336, minf(1.0, odds * 20.0), Color("ff9783") if odds >= 0.015 else ui.SEA)
  ui.txt(b, row[5], 12, 40, 336, 22, 12, ui.MUTED)
  y += 71

## Savings: any amount in, any amount out.
static func deposit_box(app, parent, x, y, w):
 var ui = app.ui
 var p = app.sim.p
 ui.txt(parent, "BANK   ·   %d SAVED   ·   +%d A TURN" % [p.bank, maxi(1, int(p.bank * 0.04)) if p.bank else 0], x, y, w, 22, 13, ui.GOLD)
 var field = ui.put(parent, LineEdit.new(), x, y + 26, w * 0.3, 36, true)
 field.text = str(app.bank_sum)
 ui.ink(field)
 field.placeholder_text = "Amount"
 field.max_length = 7
 field.alignment = HORIZONTAL_ALIGNMENT_CENTER
 field.add_theme_font_override("font", ui.BODY)
 field.add_theme_font_size_override("font_size", 16)
 field.tooltip_text = "How much gold to move"
 field.text_changed.connect(func(t): app.bank_sum = maxi(0, int(t)))
 field.text_submitted.connect(func(_t): app.bank(mini(app.bank_sum, p.stock.Gold)))
 ui.btn(parent, "Deposit", x + w * 0.31, y + 26, w * 0.34, 36, func(): app.bank(mini(app.bank_sum, p.stock.Gold)), 1, "Up to %d gold. Savings grow by 4%% a turn" % p.stock.Gold, 15)
 ui.btn(parent, "Withdraw", x + w * 0.66, y + 26, w * 0.34, 36, func(): app.bank(-mini(app.bank_sum, p.bank)), 0, "Up to %d gold" % p.bank, 15)
 return y + 66
