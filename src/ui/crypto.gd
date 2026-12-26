extends RefCounted
## The world coin: launch it, trade it, mine it.
static var draft = ""

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var L = sim.Ledger
 var d = app.frame("World coin", 1000, 620)
 ui.btn(d, "National currency", 32, 86, 200, 36, app.open.bind("Currency"))
 ui.btn(d, "World coin", 240, 86, 160, 36, func(): pass, 3)
 if not L.live(sim):
  ui.txt(d, "One coin for every people, kept by everyone and owned by no country. Whoever launches it first gives it its name, starts with 20 coins and earns a fee from every other city that uses it.", 100, 170, 800, 90, 20, ui.TEXT, false, 1, true)
  if not L.ready(sim, p):
   ui.txt(d, "Discover Cryptocurrency to launch it. After that, any people with the Internet can use it.", 100, 300, 800, 60, 18, ui.MUTED, false, 1, true)
   return
  if draft == "": draft = L.NAMES[(p.civ + sim.world.world_seed) % L.NAMES.size()]
  ui.txt(d, "NAME", 340, 300, 320, 24, 13, ui.GOLD, false, 1)
  var field = ui.put(d, LineEdit.new(), 340, 328, 320, 44, true)
  field.text = draft
  ui.ink(field)
  field.max_length = 14
  field.alignment = HORIZONTAL_ALIGNMENT_CENTER
  field.add_theme_font_override("font", ui.BODY)
  field.add_theme_font_size_override("font_size", 20)
  field.text_changed.connect(func(t): draft = t)
  ui.btn(d, "Launch it to the world", 330, 420, 340, 56, act.bind(app, func(): return L.launch(sim, p, draft), true), 1, "", 21, true)
  return
 var c = L.coin(sim)
 var now = L.price(sim)
 var left = ui.panel(d, 32, 138, 560, 450, ui.BLUE, ui.LINE, 5, false)
 ui.icon(left, "Crypto", 18, 14, 58, ui.GOLD)
 ui.txt(left, c.name, 90, 14, 280, 40, 28, ui.PALE, true)
 ui.txt(left, "Launched by %s on turn %d" % [sim.label(c.founder), c.since], 90, 52, 440, 24, 14, ui.MUTED)
 var before = c.past[maxi(0, c.past.size() - 2)]
 ui.txt(left, "%d gold" % now, 370, 12, 170, 40, 26, ui.PALE, true, 2)
 var plot = ui.put(left, Control.new(), 20, 92, 520, 250)
 plot.draw.connect(func():
  plot.draw_rect(Rect2(0, 0, 520, 250), ui.well())
  var top = maxf(20.0, c.past.max() * 1.15)
  for k in [0.25, 0.5, 0.75]: plot.draw_line(Vector2(0, 250 * k), Vector2(520, 250 * k), Color(ui.word(ui.MUTED), 0.2), 1.0)
  if c.past.size() > 1: plot.draw_polyline(PackedVector2Array(range(c.past.size()).map(func(i): return Vector2(520.0 * i / (c.past.size() - 1), 250.0 - 250.0 * c.past[i] / top))), ui.word(ui.GOLD), 2.0, true)
  plot.draw_string(ui.BODY, Vector2(6, 16), "%d" % int(top), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ui.word(ui.MUTED)))
 ui.txt(left, "%+.1f%% since last turn   ·   used by %d of %d peoples" % [100.0 * (c.price / maxf(0.01, before) - 1.0), L.members(sim).size(), sim.players.size()], 20, 350, 520, 26, 15, ui.SEA if c.price >= before else Color("ff9783"))
 ui.txt(left, "The price rises as more peoples use it and swings every turn. Between its users, trade routes earn a tenth more, and nobody loses gold to foreign money.", 20, 382, 520, 56, 14, ui.MUTED, false, 0, true)
 var right = ui.panel(d, 612, 138, 356, 450, ui.BLUE, ui.LINE, 5, false)
 if not L.member(sim, p):
  ui.txt(right, "Discover the Internet to buy, mine and trade in %s." % c.name, 24, 160, 308, 80, 18, ui.MUTED, false, 1, true)
  return
 ui.txt(right, "YOU HOLD", 20, 14, 316, 22, 13, ui.GOLD)
 ui.txt(right, "%d %s" % [L.held(p), c.name], 20, 36, 316, 38, 26, ui.PALE, true)
 ui.txt(right, "Worth %d gold   ·   treasury %d" % [L.held(p) * now, p.stock.Gold], 20, 74, 316, 24, 14, ui.MUTED)
 for j in 3:
  var n = [1, 10, 50][j]
  ui.btn(right, "Buy %d" % n, 20 + j * 107, 112, 102, 42, act.bind(app, func(): return L.trade(sim, p, n)) if p.stock.Gold >= now * n else Callable(), 0, "%d gold" % (now * n))
  ui.btn(right, "Sell %d" % n, 20 + j * 107, 162, 102, 42, act.bind(app, func(): return L.trade(sim, p, -n)) if L.held(p) >= n else Callable(), 0, "%d gold" % (now * n))
 ui.rule(right, 20, 224, 316)
 var on = L.mining(sim, p)
 ui.txt(right, "MINING", 20, 238, 316, 22, 13, ui.GOLD)
 ui.txt(right, "+%d coins a turn from %d cities of six residents or more. The machines add carbon in each of them." % [maxi(1, int(L.rigs(sim, p) / 2.0)), L.rigs(sim, p)], 20, 262, 316, 70, 14, ui.TEXT, false, 0, true)
 ui.btn(right, "Stop mining" if on else "Start mining", 20, 336, 316, 44, act.bind(app, func(): p.mining = not on; return ""), 4 if on else 1)
 if c.founder == p.id: ui.txt(right, "Founder's fees   ·   +%d gold a turn" % L.fees(sim, p), 20, 396, 316, 26, 15, ui.SEA)

static func act(app, what, last = false):
 var why = what.call()
 if why: app.toast(why)
 else: app.sfx("trade")
 if last and not why: app.decided()
 else: app.rebuild()
