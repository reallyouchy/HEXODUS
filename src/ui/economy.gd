extends RefCounted
## Everything about money in one place: how far the economy has come, what drives prices, what the bank does and what may go wrong.

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var E = sim.Economy
 var at = E.stage(sim, p)
 if app.econ_routes: return routes(app)
 if at == 0: return barter(app)
 # The window is only as tall as this kind of economy needs.
 var bank = sim.has("Banking")
 var tall = 580 if bank else 420
 var d = app.frame("Economy", 1240, 204 + tall)
 var rise = p.get("inflation", 0.0)
 now_and_next(app, d, at, 1192)
 tabs(app, d)
 # Prices.
 var left = ui.panel(d, 24, 180, 392, tall, ui.BLUE, ui.LINE, 5, false)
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
 ui.txt(left, "Whatever you buy in gold costs %d%% of its first price. Work paid in industry is not touched." % roundi(100.0 * sim.Money.dear(p, 1000) / 1000.0), 16, tall - 52, 360, 44, 13, ui.MUTED, false, 0, true)
 # The bank.
 var mid = ui.panel(d, 428, 180, 392, tall, ui.BLUE, ui.LINE, 5, false)
 ui.txt(mid, "TREASURY", 16, 8, 200, 22, 13, ui.GOLD)
 ui.txt(mid, "%d gold" % p.stock.Gold, 16, 24, 200, 34, 25, ui.PALE, true)
 var bills = p.get("bills", {})
 var costs = int(bills.values().reduce(func(n, x): return n + x, 0.0))
 var net = E.income(sim, p) + int(sim.Money.flow(sim, p)) - costs
 ui.txt(mid, "%+d a turn" % net, 220, 26, 156, 26, 16, ui.SEA if net >= 0 else Color("ff9783"), false, 2)
 # Where the money goes, the largest bill first.
 var rows = bills.keys().filter(func(k): return bills[k] >= 1.0)
 rows.sort_custom(func(a, b): return bills[a] > bills[b])
 var spent = ui.txt(mid, "   ".join(rows.map(func(k): return "%s %d" % [k, bills[k]])), 16, 54, 360, 18, 11, ui.MUTED)
 ui.fit(spent, 360)
 spent.mouse_filter = Control.MOUSE_FILTER_STOP
 spent.tooltip_text = "%d earned, %d spent a turn\nEverything kept grows dearer with every age.\nCourt: %d%% of what you earn, more with every city.\nPatronage: %d%% of the gold above %d that lies outside a bank. It becomes culture." % [net + costs, costs, roundi(100 * sim.Life.court(sim, p)), int(100 * sim.Life.DATA.patronage), sim.Life.reserve(p)]
 ui.rule(mid, 16, 74, 360)
 # Two taxes, each with a rate for the homeland and one for the colonies: what residents pay, and what foreign merchants pay.
 var T = sim.Taxes
 var far_off = sim.Colonies.held(sim, p).size()
 for j in 2:
  var home = j == 0
  var ty = 80 + j * 74
  ui.txt(mid, "DOMESTIC TAX" if home else "FOREIGN TAX", 16, ty, 200, 22, 13, ui.GOLD)
  var sums = func(): return "%+d home   ·   %+d colonies" % [T.total(sim, p) - T.colonial(sim, p), T.colonial(sim, p)] if home else "%+d gold last turn" % p.get("duties_last", 0)
  var gain = ui.txt(mid, sums.call(), 176, ty, 200, 22, 13, ui.SEA, false, 2)
  for far in [false, true]:
   var share = (T.colony_rate(p) if home else T.colony_duty(p)) if far else (T.rate(p) if home else T.duty(p))
   var wide = 174
   var x = 16 + 186 * int(far)
   var say = func(v): return T.brief(v, far) if home else T.duty_brief(v)
   var note = ui.txt(mid, say.call(share), x, ty + 49, wide, 20, 12, ui.MUTED)
   ui.fit(note, wide)
   ui.txt(mid, ("Colonies" if far_off else "Colonies   ·   none yet") if far else "Homeland", x, ty + 17, wide, 18, 12, ui.TEXT if far_off or not far else ui.MUTED)
   var put = func(v):
    if home and far: T.set_colony_rate(p, v)
    elif home:
     # A people that never told its colonies apart starts to do so now, and leaves them as they were.
     if not p.has("colony_tax"): T.set_colony_rate(p, T.rate(p))
     T.set_rate(p, v)
    elif far: T.set_colony_duty(p, v)
    else:
     if not p.has("colony_duty"): T.set_colony_duty(p, T.duty(p))
     T.set_duty(p, v)
   var live = func(v):
    put.call(v)
    note.text = say.call(v)
    if home: gain.text = sums.call()
   var done = func(v):
    put.call(v)
    app.sfx("gavel")
    app.rebuild()
   var tip = "What residents of your colonies pay. Above 10% they lose loyalty every turn, below it they gain some" if home and far else ("What merchants of other peoples pay in your colonies" if far else ("What residents pay. High rates cost happiness, births and order" if home else "What merchants of other peoples pay in your cities. High rates cost goodwill and keep them away. A trade pact holds it to 10%"))
   ui.slider(mid, x, ty + 28, wide, 0.0, T.MOST, 0.01, share, live, done, tip).name = ("Tax%d" % j) + ("Colony" if far else "")
 ui.rule(mid, 16, 230, 360)
 y = 238
 if bank:
  y = deposit_box(app, mid, 16, y, 360) + 12
  ui.rule(mid, 16, y, 360)
  ui.txt(mid, "THE BANK LEANS TOWARD", 16, y + 8, 300, 22, 13, ui.GOLD)
  y += 34
  var lean = p.get("stance", "Steady")
  for j in E.STANCES.size():
   var k = E.STANCES.keys()[j]
   ui.btn(mid, k, 16 + j * 121, y, 117, 34, func(): E.lean(sim, p, k); app.sfx("gavel"); app.rebuild(), 3 if lean == k else 0, E.STANCES[k][2], 14)
  ui.txt(mid, E.STANCES[lean][2], 16, y + 37, 360, 20, 12, ui.MUTED)
  y += 58
  y += 14
 # The coins this people can deal in, once they are known.
 var coins = []
 if sim.has(sim.Stocks.NEED): coins.append(["Stock market", "Stock market", false, "Shares of companies, yours and other peoples'"])
 if sim.has("Fiat Currency"): coins.append([p.coin.name if sim.Money.issued(p) else "National currency", "Currency", sim.Money.ready(sim, p), "Name it, watch who uses it and what it is worth"])
 if sim.Ledger.live(sim) or sim.has(sim.Ledger.NEED): coins.append(["World coin", "World coin", sim.Ledger.ready(sim, p), "A coin for every people"])
 if coins: ui.rule(mid, 16, y - 10, 360)
 for j in coins.size():
  var c = coins[j]
  var wide = (360 - 8 * (coins.size() - 1)) / float(coins.size())
  ui.fit(ui.btn(mid, c[0], 16 + j * (wide + 8), y, wide, 40, app.open.bind(c[1]), 1 if c[2] else 0, c[3], 15 if coins.size() < 3 else 13), wide - 8)
 # What may go wrong.
 var right = ui.panel(d, 832, 180, 384, tall, ui.BLUE, ui.LINE, 5, false)
 ui.txt(right, "ECONOMIC DISASTERS", 16, 8, 300, 22, 13, ui.GOLD)
 y = 34
 if p.get("crisis", {}):
  var now = ui.panel(right, 12, y, 360, 66, Color("5a2219d8"), Color("ff8a70"), 4, false)
  ui.icon(now, "Economy", 12, 16, 34, Color("ffb09a"))
  ui.txt(now, p.crisis.kind, 56, 6, 290, 28, 18, ui.PALE, true)
  ui.txt(now, "%d more turns   ·   income %d%% lower" % [maxi(1, p.crisis.until - sim.turn), int(100 * E.DISASTERS[p.crisis.kind][3])], 56, 34, 296, 22, 13, Color("ffc9ba"))
  y += 74
 # Only what can strike this people as things stand.
 var perils = E.DISASTERS.keys().filter(func(k): return E.risk(sim, p, k) > 0.0)
 if perils.is_empty() and not p.get("crisis", {}): ui.txt(right, "Nothing threatens your money now.", 16, y, 352, 24, 14, ui.MUTED)
 for k in perils:
  var row = E.DISASTERS[k]
  var odds = E.risk(sim, p, k)
  var b = ui.panel(right, 12, y, 360, 66, Color(ui.BLUE, 0.6), ui.LINE, 4)
  b.tooltip_text = "%s. Income falls by %d%% for %d turns" % [row[4], int(row[3] * 100), row[2]]
  ui.txt(b, k, 12, 4, 200, 24, 16, ui.PALE, true)
  ui.txt(b, "%.1f%% a turn" % (odds * 100.0), 190, 4, 158, 24, 13, Color("ff9783") if odds >= 0.015 else ui.SEA, false, 2)
  ui.meter(b, 12, 32, 336, minf(1.0, odds * 20.0), Color("ff9783") if odds >= 0.015 else ui.SEA)
  ui.txt(b, row[5], 12, 40, 336, 22, 12, ui.MUTED)
  y += 71

## The kind of economy a people has, what it brings, and the discovery that opens the next.
static func now_and_next(app, d, at, w):
 var ui = app.ui
 var s = app.sim.Economy.STAGES[at]
 var b = ui.panel(d, 24, 82, w, 84, ui.BLUE, ui.GOLD, 5)
 ui.icon(b, s[2], 20, 17, 50, ui.GOLD)
 ui.txt(b, s[0], 88, 10, 420, 38, 26, ui.PALE, true)
 ui.txt(b, s[3], 88, 48, w * 0.55, 24, 15, ui.TEXT)
 if at + 1 >= app.sim.Economy.STAGES.size(): return
 var next = app.sim.Economy.STAGES[at + 1]
 ui.txt(b, "NEXT", w - 330, 10, 310, 22, 13, ui.GOLD, false, 2)
 ui.txt(b, next[0], w - 330, 30, 310, 24, 17, ui.PALE, true, 2)
 ui.txt(b, "Research " + next[1], w - 330, 54, 310, 20, 13, ui.MUTED, false, 2)

## Before money there are only goods and the merchants who carry them.
static func barter(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var d = app.frame("Economy", 860, 500)
 now_and_next(app, d, 0, 812)
 var left = ui.panel(d, 24, 180, 400, 296, ui.BLUE, ui.LINE, 5, false)
 ui.txt(left, "GOODS TO BARTER WITH", 16, 8, 360, 22, 13, ui.GOLD)
 var goods = (sim.industry.LEDGER.slice(1) + ["Components"]).filter(func(k): return k != "Gold" and sim.held(p, k) > 0)
 var a = ui.scroll(left, 16, 38, 376, 246, maxi(1, ceili(goods.size() / 2.0)) * 40)
 for j in goods.size():
  var art = "res/" + goods[j]
  ui.icon(a, art if ResourceLoader.exists("res://art/icons/%s.svg" % art) else "Workshop", j % 2 * 180, int(j / 2.0) * 40 + 3, 28).modulate = Color.WHITE
  ui.txt(a, goods[j], j % 2 * 180 + 38, int(j / 2.0) * 40 + 4, 90, 26, 15, ui.TEXT)
  ui.txt(a, str(sim.held(p, goods[j])), j % 2 * 180 + 116, int(j / 2.0) * 40 + 4, 44, 26, 15, ui.PALE, false, 2)
 if not goods: ui.txt(a, "Nothing yet. Work the land to fill your stores.", 0, 2, 350, 26, 14, ui.MUTED)
 var right = ui.panel(d, 436, 180, 400, 296, ui.BLUE, ui.LINE, 5, false)
 var lanes = sim.Trade.calls(sim)
 ui.txt(right, "TRADE ROUTES   ·   %d OF %d IN USE" % [sim.Trade.running(sim, p).size(), sim.Trade.capacity(sim, p)], 16, 8, 360, 22, 13, ui.GOLD)
 var b = ui.scroll(right, 10, 36, 384, 252, maxi(1, lanes.size()) * 138)
 for j in lanes.size(): preload("res://src/ui/city.gd").lane_card(app, b, lanes[j], 32, j * 138)
 if not lanes: ui.txt(right, "No merchant is on the road. Train one in a settlement and pick a city to trade with.", 16, 40, 368, 48, 14, ui.MUTED, false, 0, true)

static func tabs(app, d):
 var ui = app.ui
 var sim = app.sim
 var turn = func(v):
  app.econ_routes = v
  app.rebuild()
 ui.btn(d, "Money", 24, 34, 100, 34, turn.bind(false), 0 if app.econ_routes else 3, "Taxes, prices, savings and what may go wrong", 15)
 ui.btn(d, "Trade routes", 130, 34, 130, 34, turn.bind(true), 3 if app.econ_routes else 0, "Every route of your people, and those that end in your cities", 15)

## Every route of the empire, and the foreign ones that call at its cities, as the same cards that a city shows.
static func routes(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var d = app.frame("Economy", 1240, 784)
 tabs(app, d)
 var lanes = sim.Trade.calls(sim)
 var paid = lanes.filter(func(r): return not r.guest).reduce(func(n, r): return n + r.gold, 0)
 ui.txt(d, "%d of %d routes in use%s" % [sim.Trade.running(sim, p).size(), sim.Trade.capacity(sim, p), "   ·   %d gold a round of trips" % paid if paid else ""], 24, 86, 800, 28, 17, ui.PALE)
 var a = ui.scroll(d, 24, 124, 1196, 640, ceili(lanes.size() / 3.0) * 142)
 for j in lanes.size(): preload("res://src/ui/city.gd").lane_card(app, a, lanes[j], (j % 3) * 396 + 36, int(j / 3.0) * 142)
 if not lanes: ui.txt(d, "No merchant is on the road. Train a Merchant in a settlement and pick a city to trade with.", 24, 130, 900, 28, 16, ui.MUTED)

## Savings: any amount in as far as the vaults go, any amount out. Loans stand under them.
const BANK_TALL = 170
static func deposit_box(app, parent, x, y, w):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var B = sim.Economy.Bank
 var room = B.room(sim, p)
 var full = B.full(sim, p)
 ui.txt(parent, "SAVINGS   ·   %s OF %s" % [app.big(p.bank), app.big(room)] if room else "SAVINGS   ·   NO BANK YET", x, y, w * 0.7, 22, 13, ui.GOLD)
 ui.txt(parent, "Full" if full else "+%d a turn" % B.growth(sim, p), x + w * 0.6, y, w * 0.4, 22, 13, Color("ff9783") if full else ui.MUTED, false, 2)
 ui.meter(parent, x, y + 23, w, clampf(p.bank / maxf(1.0, room), 0.0, 1.0), Color("ff9783") if full else ui.SEA)
 var field = ui.put(parent, LineEdit.new(), x, y + 34, w * 0.3, 34, true)
 field.text = str(app.bank_sum)
 ui.ink(field)
 field.placeholder_text = "Amount"
 field.max_length = 7
 field.alignment = HORIZONTAL_ALIGNMENT_CENTER
 field.add_theme_font_override("font", ui.BODY)
 field.add_theme_font_size_override("font_size", 16)
 field.tooltip_text = "How much gold to save, take out, borrow or pay back"
 field.text_changed.connect(func(t): app.bank_sum = maxi(0, int(t)))
 var most = mini(p.stock.Gold, maxi(0, room - p.bank))
 field.text_submitted.connect(func(_t): app.bank(mini(app.bank_sum, most)))
 ui.btn(parent, "Deposit", x + w * 0.31, y + 34, w * 0.34, 34, (func(): app.bank(mini(app.bank_sum, most))) if most > 0 else Callable(), 1, "Up to %d gold. Savings grow by 4%% a turn while there is room. A Bank holds 300, the National bank 2,500 and a bank in space far more" % most if most > 0 else ("Build a Bank to keep savings" if not room else ("Your banks are full. Another Bank or a National bank would hold more" if full else "You have no gold")), 15)
 ui.btn(parent, "Withdraw", x + w * 0.66, y + 34, w * 0.34, 34, (func(): app.bank(-mini(app.bank_sum, p.bank))) if p.bank > 0 else Callable(), 0, "Up to %d gold" % p.bank, 15)
 var owed = B.owed(p)
 var lend = B.loan_most(sim, p)
 var why = B.loan_check(sim, p, mini(maxi(1, app.bank_sum), lend))
 ui.txt(parent, "LOANS   ·   %s OWED" % app.big(owed) if owed else "LOANS   ·   NOTHING OWED", x, y + 80, w * 0.6, 22, 13, Color("ff9783") if owed else ui.GOLD)
 ui.txt(parent, "-%d a turn" % B.due(p, sim.Economy.income(sim, p)) if owed else "up to %s" % app.big(lend), x + w * 0.5, y + 80, w * 0.5, 22, 13, Color("ff9783") if owed else ui.MUTED, false, 2)
 ui.btn(parent, "Borrow", x, y + 104, w * 0.48, 34, (func(): app.loan(mini(app.bank_sum, lend))) if why == "" else Callable(), 1 if why == "" else 0, "Up to %d gold more, with a tenth on top. %d%% of the gold you make goes to the banks until it is paid, and what is left grows by %.1f%% a turn" % [lend, int(B.CUT * 100), B.INTEREST * 100.0] if why == "" else why, 15)
 var back = mini(owed, p.stock.Gold)
 ui.btn(parent, "Pay back", x + w * 0.52, y + 104, w * 0.48, 34, (func(): app.loan(-mini(app.bank_sum, back))) if back > 0 else Callable(), 0, "Up to %d gold" % back if back > 0 else ("You owe nothing" if not owed else "You have no gold"), 15)
 if B.strained(sim, p): ui.txt(parent, "More is owed than you can carry. Bankrupt in %d turns" % maxi(1, B.PATIENCE - p.get("strain", 0)), x, y + 142, w, 20, 12, Color("ff9783"))
 return y + (BANK_TALL if B.strained(sim, p) else BANK_TALL - 24)
