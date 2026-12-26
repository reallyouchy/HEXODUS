extends RefCounted
## The mint: name a currency, choose its sign and its strength, then watch where it is used and what it is worth.
static var draft = {}

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var d = app.frame("Currency", 1100, 660)
 if sim.Ledger.live(sim) or sim.has(sim.Ledger.NEED): ui.btn(d, "World coin", 24, 16, 160, 38, app.open.bind("World coin"), 1, "A coin for every people")
 if not sim.Money.issued(p): return make(app, d)
 var coin = p.coin
 var tone = Color(sim.CIVS[p.civ][7]).lightened(0.2)
 var left = ui.panel(d, 32, 92, 400, 534, ui.BLUE, ui.LINE, 5, false)
 ui.txt(left, coin.sign, 20, 14, 90, 90, 64, ui.GOLD, true, 1)
 ui.txt(left, coin.name, 120, 20, 260, 40, 28, ui.PALE, true)
 ui.txt(left, "%s   ·   since turn %d" % [coin.boon, coin.since], 120, 60, 260, 24, 14, ui.GOLD)
 ui.txt(left, sim.Money.BOONS[coin.boon][0], 20, 108, 360, 26, 15, ui.TEXT)
 ui.rule(left, 20, 142, 360)
 ui.txt(left, "Exchange rate   %.2f" % coin.rate, 20, 150, 360, 30, 19, ui.SEA if coin.rate >= 1.0 else Color("ff9783"), true)
 ui.txt(left, "1.00 is the average of every currency in the world", 20, 178, 360, 20, 13, ui.MUTED)
 var plot = ui.put(left, Control.new(), 20, 206, 360, 110)
 plot.draw.connect(func():
  plot.draw_rect(Rect2(0, 0, 360, 110), ui.well())
  var at = func(i, v): return Vector2(360.0 * i / maxf(1.0, coin.past.size() - 1), 105.0 - clampf((v - 0.4) / 2.1, 0.0, 1.0) * 100.0)
  plot.draw_line(at.call(0, 1.0), Vector2(360, at.call(0, 1.0).y), Color(ui.word(ui.MUTED), 0.5), 1.0)
  if coin.past.size() > 1: plot.draw_polyline(PackedVector2Array(range(coin.past.size()).map(func(i): return at.call(i, coin.past[i]))), ui.word(ui.GOLD), 2.0, true))
 var y = 330
 for r in [["Settlements that save in it", str(sim.Money.users(sim, p).size())], ["Gained or lost to foreign money", "%+d a turn" % sim.Money.flow(sim, p)], ["What you buy costs", "%d%% of the gold price" % roundi(100.0 * sim.Money.dear(p, 1000) / 1000.0)], ["Reserves", "%d" % (p.stock.Gold + p.bank)]]:
  ui.txt(left, r[0], 20, y, 240, 26, 15, ui.MUTED)
  ui.txt(left, r[1], 200, y, 180, 26, 15, ui.PALE, false, 2)
  y += 30
 ui.txt(left, "The rate follows your people, your buildings, your reserves, open trade routes and how many cities use the coin. War and weariness pull it down.", 20, 456, 360, 66, 13, ui.MUTED, false, 0, true)
 ui.txt(d, "EXCHANGE", 452, 92, 300, 24, 13, ui.GOLD)
 var all = sim.players.filter(func(o): return o.id != p.id and sim.Money.issued(o) and sim.towns(o.id))
 var a = ui.scroll(d, 452, 120, 620, 220, maxi(1, all.size()) * 40)
 for j in all.size():
  var o = all[j]
  app.face(a, sim.CIVS[o.civ][6], 0, j * 40, 34)
  ui.txt(a, "%s   ·   %s" % [o.coin.name, sim.label(o.id)], 46, j * 40 + 3, 300, 28, 15, ui.TEXT)
  ui.txt(a, "1 %s = %.2f %s" % [coin.sign, sim.Money.cross(p, o), o.coin.sign], 350, j * 40 + 3, 150, 28, 16, ui.PALE, false, 2)
  ui.txt(a, "%d cities" % sim.Money.users(sim, o).size(), 510, j * 40 + 3, 86, 28, 14, ui.MUTED, false, 2)
 if not all: ui.txt(a, "No other people prints its own money yet. Everyone else still trusts gold.", 0, 10, 600, 26, 15, ui.MUTED)
 ui.txt(d, "WHERE IT IS USED", 452, 352, 300, 24, 13, ui.GOLD)
 var where = sim.cities.filter(func(c): return c.get("coin", {}).get(p.id, 0) > 0 and c.at in p.seen)
 var b = ui.scroll(d, 452, 380, 620, 246, maxi(1, where.size()) * 34)
 for j in where.size():
  var c = where[j]
  var part = float(c.coin[p.id]) / maxf(1.0, c.pop)
  ui.txt(b, c.name, 0, j * 34, 200, 26, 15, ui.PALE if c.owner == p.id else Color(sim.CIVS[sim.players[c.owner].civ][7]).lightened(0.3) if c.owner < sim.players.size() else ui.TEXT)
  ui.meter(b, 210, j * 34 + 11, 300, part, tone)
  ui.txt(b, "%d%%" % roundi(part * 100), 520, j * 34, 76, 26, 15, ui.TEXT, false, 2)

static func make(app, d):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 if draft.get("who", -1) != p.id: draft = {"who": p.id, "name": sim.Money.suggest(sim, p), "sign": sim.Money.SIGNS[p.civ % sim.Money.SIGNS.size()], "boon": "Trade coin"}
 var open = sim.Money.ready(sim, p)
 ui.txt(d, "Gold has served every people until now. Your own money buys more when your country is strong, and spreads from city to city like a faith." if open else "Discover Fiat Currency to print money of your own. Until then every people pays in gold.", 32, 84, 1036, 28, 16, ui.TEXT)
 ui.txt(d, "NAME", 32, 126, 200, 24, 13, ui.GOLD)
 var field = ui.put(d, LineEdit.new(), 32, 152, 320, 42, true)
 field.text = draft.name
 ui.ink(field)
 field.max_length = 14
 field.add_theme_font_override("font", ui.BODY)
 field.add_theme_font_size_override("font_size", 19)
 field.text_changed.connect(func(t): draft.name = t)
 ui.txt(d, "SIGN", 380, 126, 200, 24, 13, ui.GOLD)
 for i in sim.Money.SIGNS.size():
  var s = sim.Money.SIGNS[i]
  ui.btn(d, s, 380 + i * 58, 150, 52, 46, func(): draft.sign = s; app.rebuild(), 3 if draft.sign == s else 0, "", 24)
 ui.txt(d, "STRENGTH", 32, 216, 200, 24, 13, ui.GOLD)
 var keys = sim.Money.BOONS.keys()
 for i in keys.size():
  var k = keys[i]
  var b = ui.btn(d, "", 32 + i * 209, 246, 200, 290, func(): draft.boon = k; app.rebuild(), 3 if draft.boon == k else 0)
  ui.icon(b, sim.Money.BOONS[k][1] if ResourceLoader.exists("res://art/icons/%s.svg" % sim.Money.BOONS[k][1]) else "Gold", 68, 30, 64, ui.PALE if draft.boon == k else ui.GOLD)
  ui.txt(b, k, 6, 112, 188, 34, 20, ui.PALE, true, 1)
  ui.txt(b, sim.Money.BOONS[k][0], 14, 152, 172, 100, 16, ui.TEXT, false, 1, true)
 if open: ui.btn(d, "Issue the currency", 380, 566, 340, 56, func():
  var why = sim.Money.mint(sim, p, draft.name, draft.sign, draft.boon)
  if why:
   app.toast(why)
   return app.rebuild()
  app.sfx("discover")
  app.decided(), 1, "", 22, true)
 else: ui.btn(d, "Needs Fiat Currency", 380, 566, 340, 56, Callable(), 0, "", 20)
