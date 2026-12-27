extends RefCounted
## A city's own stores, on the right while you plan its work or its trade: a square for every good it holds, the
## fine things it works, and the money its people keep.

static func show(app, c):
 var ui = app.ui
 var sim = app.sim
 var f = sim.players[c.owner]
 var yours = c.owner == sim.active
 var d = ui.panel(app.hud, 1082, 114, 340, 482 if app.net.active() else 520, ui.INK, ui.LINE, 4)
 d.name = "CityStores"
 ui.txt(d, "Stores of " + c.name, 14, 6, 250, 30, 18, ui.PALE, true)
 var goods = sim.industry.LEDGER.slice(1) + ["Components"]
 for k in c.get("stock", {}): if k not in goods and k != "Gold": goods.append(k)
 var wants = c.get("calls", {})
 goods = goods.filter(func(k): return sim.at_hand(c, k) > 0 or wants.has(k) or sim.held(f, k) > 0)
 var fine = sim.luxuries(c)
 var brought = sim.Trade.fineries(sim, c).filter(func(k): return k not in fine)
 var coins = c.get("coin", {}).keys().filter(func(id): return c.coin[id] > 0)
 coins.sort_custom(func(a, b): return c.coin[a] > c.coin[b])
 var many = sim.towns(c.owner).size() > 1
 var h = 26 + ceili(maxi(1, goods.size()) / 5.0) * 66 + 34 + (ceili((fine.size() + brought.size()) / 5.0) * 66 if fine or brought else 44) + (34 + coins.size() * 30 if coins else 0) + 8
 var a = ui.scroll(d, 8, 40, 330, d.size.y - 48, h)
 ui.txt(a, "TAP A GOOD TO CALL FOR MORE FROM OTHER CITIES" if many and yours else "GOODS IN STORE", 4, 0, 306, 20, 11, ui.MUTED)
 var y = 24
 for i in goods.size():
  var k = goods[i]
  var n = sim.at_hand(c, k)
  var came = c.get("came", {}).get(k, [])
  var tip = "%s   ·   %d here, %d in all your cities" % [k, n, sim.held(f, k)]
  if came and sim.turn - came[2] <= 2: tip += "\n%d came from %s" % [came[0], came[1]]
  if many: tip += "\nCalled for: sister cities send what they can spare" if wants.has(k) else ""
  var b = square(app, a, i, y, "res/" + k, str(n), tip, func():
   if not c.has("calls"): c.calls = {}
   if c.calls.has(k): c.calls.erase(k)
   else: c.calls[k] = true
   app.rebuild(), wants.has(k))
  b.disabled = not (yours and many)
  if n == 0: b.modulate.a = 0.5
  if wants.has(k): ui.icon(b, "Supply", 40, 3, 16, ui.PALE)
 if not goods: ui.txt(a, "Nothing yet. Work the land to fill them.", 4, y + 14, 306, 30, 14, ui.MUTED, false, 1)
 y += ceili(maxi(1, goods.size()) / 5.0) * 66 + 6
 ui.txt(a, "LUXURIES   ·   +%d HAPPINESS, RICHER ROUTES" % (sim.society.FINE * mini(10, fine.size() + brought.size())) if fine or brought else "LUXURIES", 4, y, 306, 20, 11, ui.GOLD)
 y += 24
 for i in fine.size(): square(app, a, i, y, "res/" + fine[i], "", fine[i] + "   ·   worked and improved here\n+3 happiness, +2 gold and +1 culture each turn, and every trade route from here is worth more", Callable(), false).modulate = Color.WHITE
 for i in brought.size(): square(app, a, fine.size() + i, y, "res/" + brought[i], "", brought[i] + "   ·   comes along your trade routes\n+%d happiness" % sim.society.FINE, Callable(), false).modulate = Color(0.8, 0.92, 1.0)
 if not fine and not brought: ui.txt(a, "Improve and work gems, silver, silk or spice nearby", 4, y, 306, 20, 13, ui.MUTED)
 y += ceili(fine.size() / 5.0) * 66 + 8 if fine else 34
 if coins:
  ui.txt(a, "MONEY PEOPLE KEEP", 4, y, 306, 20, 11, ui.GOLD)
  y += 24
  for id in coins:
   var o = sim.players[id]
   if not sim.Money.issued(o): continue
   var share = 100.0 * c.coin[id] / maxf(1.0, c.pop)
   ui.txt(a, o.coin.sign, 4, y, 22, 24, 17, Color(sim.CIVS[o.civ][7]).lightened(0.25), true, 1)
   ui.txt(a, "%s of %s" % [o.coin.name, sim.label(id)], 32, y, 200, 22, 13, ui.TEXT)
   ui.txt(a, "%d%%" % roundi(share), 240, y, 66, 22, 13, ui.PALE, false, 2)
   ui.meter(a, 32, y + 22, 274, share / 100.0, Color(sim.CIVS[o.civ][7]).lightened(0.2))
   y += 30

static func square(app, a, i, y, art, text, tip, act, on):
 var ui = app.ui
 var b = ui.btn(a, "", i % 5 * 62, y + int(i / 5) * 66, 58, 60, act, 3 if on else 0, tip)
 b.modulate = Color.WHITE
 ui.icon(b, art if ResourceLoader.exists("res://art/icons/%s.svg" % art) else "Workshop", 12, 4 if text else 13, 34, Color.WHITE)
 if text: ui.txt(b, text, 2, 38, 54, 20, 14, ui.PALE, false, 1)
 return b
