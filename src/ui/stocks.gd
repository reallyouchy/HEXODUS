extends RefCounted
## The stock market: every company there is, what a share costs, what you hold and what it pays.
const LOT = [1, 10]

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var S = sim.Stocks
 var d = app.frame("Stock market", 1080, 660)
 var b = S.board(sim)
 var top = ui.panel(d, 24, 82, 1032, 66, ui.BLUE, ui.LINE, 5, false)
 for j in 3:
  ui.txt(top, ["TREASURY", "YOUR SHARES ARE WORTH", "DIVIDENDS"][j], 20 + j * 344, 8, 320, 20, 13, ui.GOLD)
  ui.txt(top, ["%s gold" % app.big(p.stock.Gold), "%s gold" % app.big(S.worth(sim, p)), "+%d gold a turn" % S.dividends(sim, p)][j], 20 + j * 344, 27, 320, 32, 21, ui.PALE, true)
 var shut = "Discover Stocks first" if not sim.has(S.NEED) else ("" if S.open(sim, p) else "Build a Stock exchange in one of your cities to buy and sell")
 ui.txt(d, shut if shut else "A share pays a little every turn. Its price follows the trade behind it. War and hard times pull it down.", 28, 154, 1024, 24, 14, Color("ffc27a") if shut else ui.MUTED)
 # What you hold comes first, then your own companies, then everyone you have met.
 var list = b.keys().filter(func(k): return S.home(k) == p.id or S.held(p, k) or S.home(k) in p.met)
 list.sort_custom(func(x, y): return [S.held(p, x) * S.price(sim, x), int(S.home(x) == p.id), b[x].price, x] > [S.held(p, y) * S.price(sim, y), int(S.home(y) == p.id), b[y].price, y])
 if not list:
  ui.txt(d, "No company has gone public yet. Harbors, mines, railroads and factories bring them once a people has a Stock exchange.", 190, 340, 700, 60, 17, ui.MUTED, false, 1, true)
  return
 var a = ui.scroll(d, 24, 184, 1032, 456, list.size() * 70)
 app.keep_scroll(a)
 for j in list.size():
  var k = list[j]
  var e = b[k]
  var now = S.price(sim, k)
  var row = ui.panel(a, 0, j * 70, 1014, 64, Color(ui.BLUE, 0.6), ui.LINE, 4)
  row.tooltip_text = "Lives on the %s of %s. %d of %d shares are for sale" % [S.TRADES[S.line(k)][2], sim.label(S.home(k)), S.SHARES - S.sold(sim, k), S.SHARES]
  ui.icon(row, sim.Emblems.of(S.TRADES[S.line(k)][1]), 14, 14, 36, ui.GOLD)
  ui.fit(ui.txt(row, S.label(sim, k), 64, 8, 250, 26, 17, ui.PALE, true), 248)
  ui.fit(ui.txt(row, S.TRADES[S.line(k)][2].capitalize().left(1) + S.TRADES[S.line(k)][2].substr(1), 64, 34, 250, 20, 13, ui.MUTED), 248)
  var was = e.past[maxi(0, e.past.size() - 6)]
  var up = e.price >= was
  var plot = ui.put(row, Control.new(), 326, 10, 170, 44)
  plot.mouse_filter = Control.MOUSE_FILTER_IGNORE
  plot.draw.connect(func():
   var lo = e.past.min() * 0.95
   var hi = maxf(lo + 1.0, e.past.max() * 1.05)
   plot.draw_rect(Rect2(0, 0, 170, 44), ui.well())
   if e.past.size() > 1: plot.draw_polyline(PackedVector2Array(range(e.past.size()).map(func(i): return Vector2(170.0 * i / (e.past.size() - 1), 42.0 - 40.0 * (e.past[i] - lo) / (hi - lo)))), ui.word(ui.SEA) if up else ui.word(Color("ff9783")), 2.0, true))
  ui.txt(row, "%d gold" % now, 508, 8, 100, 26, 17, ui.PALE, true, 2)
  ui.txt(row, "%+d%%" % roundi(100.0 * (e.price / maxf(0.01, was) - 1.0)), 508, 34, 100, 20, 13, ui.SEA if up else Color("ff9783"), false, 2)
  var mine = S.held(p, k)
  ui.txt(row, "%d held" % mine if mine else "None held", 622, 8, 120, 26, 15, ui.TEXT if mine else ui.MUTED)
  if mine: ui.txt(row, "+%.1f a turn" % S.pays(sim, p, k), 622, 34, 120, 20, 13, ui.SEA)
  for i in 4:
   var n = LOT[i % 2] * (1 if i < 2 else -1)
   var why = S.check(sim, p, k, n)
   ui.btn(row, "%s %d" % ["Buy" if n > 0 else "Sell", absi(n)], 744 + i * 67, 14, 62, 36, act.bind(app, func(): return S.trade(sim, p, k, n)) if why == "" else Callable(), 1 if n > 0 and why == "" else 0, why if why else "%d gold" % (now * absi(n)), 14)

static func act(app, what):
 var why = what.call()
 if why: app.toast(why)
 else: app.sfx("trade")
 app.rebuild()
