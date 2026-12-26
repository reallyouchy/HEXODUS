extends RefCounted
## What a band of hunter-gatherers carries, on the right like the stores of a city, and what the ground under it may give.
const Stores = preload("res://src/ui/stores.gd")

static func show(app, u):
 var ui = app.ui
 var sim = app.sim
 var pack = u.get("pack", {})
 var goods = pack.keys()
 var odds = sim.forage_odds(sim.world.tiles[u.at])
 var kinds = odds.keys()
 kinds.sort_custom(func(a, b): return odds[a] > odds[b])
 var tall = 96 + ceili(maxi(1, goods.size()) / 5.0) * 66 + 34 + maxi(1, kinds.size()) * 26 + 62
 var d = ui.panel(app.hud, 1082, 114, 340, tall, ui.INK, ui.LINE, 4)
 d.name = "BandStores"
 ui.txt(d, "Carried by the band", 14, 6, 300, 30, 18, ui.PALE, true)
 ui.txt(d, "GOODS IN THE PACKS", 14, 40, 306, 20, 11, ui.MUTED)
 var a = ui.put(d, Control.new(), 14, 64, 312, 66)
 a.mouse_filter = Control.MOUSE_FILTER_IGNORE
 for i in goods.size(): Stores.square(app, a, i, 0, "Food" if goods[i] == "Food" else "res/" + goods[i], str(pack[goods[i]]), "%s   ·   %d carried" % [goods[i], pack[goods[i]]], Callable(), false)
 if goods.is_empty(): ui.txt(d, "Nothing yet. Hunt and gather outside your territory.", 14, 82, 312, 26, 14, ui.MUTED, false, 1)
 var y = 64 + ceili(maxi(1, goods.size()) / 5.0) * 66 + 4
 var why = sim.deposit_check(u)
 var town = sim.nearest(sim.p, u.at)
 ui.btn(d, "Move all to " + town.name if town and not why else "Move all to a settlement", 14, y, 312, 38, app.deposit if not why else Callable(), 1 if not why else 0, why if why else "Takes no movement", 15).disabled = why != ""
 y += 48
 ui.txt(d, "WHAT THIS GROUND MAY GIVE", 14, y, 306, 20, 11, ui.MUTED)
 y += 24
 for k in kinds:
  ui.txt(d, k, 14, y, 120, 22, 14, ui.TEXT)
  ui.meter(d, 136, y + 9, 130, odds[k], Color("93c487") if sim.edible(k) else ui.GOLD)
  ui.txt(d, "%d%%" % roundi(100 * odds[k]), 272, y, 54, 22, 14, ui.PALE, false, 2)
  y += 26
 if kinds.is_empty(): ui.txt(d, "Nothing to hunt or gather here", 14, y, 312, 22, 14, ui.MUTED)
