extends RefCounted
## The audience with a barbarian warlord at the fire of their own camp: who they are, what they field, what they will take.
const Troupe = preload("res://src/cast.gd")

static func key(app, b):
 var sim = app.sim
 return Troupe.of_post(sim, {"type": "Warden", "trait": sim.Hordes.KIN.get(b.get("tribe", ""), b.uid % sim.Clans.CLANS.size())})

static func draw(app):
 var sim = app.sim
 var ui = app.ui
 var me = sim.p
 var H = sim.Hordes
 var w = 1440
 var h = 810
 var d = ui.panel(app.hud, 0, 0, w, h, Color.BLACK, Color(0, 0, 0, 0), 0)
 app.cover_world(d)
 var b = app.warlord
 if b == null or b not in sim.beasts:
  ui.txt(d, "The camp is gone", 0, 380, w, 40, 28, ui.PALE, true, 1)
  ui.glyph(d, "Close", w - 74, 58, 46, 46, app.close, "Leave   ·   Esc", 2)
  return
 var who = key(app, b)
 app.stage_view(d, w, h, who, Color("ff8a70"))
 var shade = GradientTexture2D.new()
 shade.fill_to = Vector2(0, 1)
 shade.gradient = Gradient.new()
 shade.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.02, 0.05, 0.08, 0.93)])
 var low = ui.put(d, TextureRect.new(), 0, h - 330, w, 330)
 low.texture = shade
 low.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 low.mouse_filter = Control.MOUSE_FILTER_IGNORE
 ui.glyph(d, "Close", w - 74, 58, 46, 46, app.close, "Leave   ·   Esc", 2)
 var truce = b.get("paid", {}).get(me.id, -99) - sim.turn
 var side = ui.panel(d, 56, 62, 430, 300, Color(0.14, 0.05, 0.04, 0.86), Color("ff8a70") if truce <= 0 else ui.SEA, 6)
 ui.txt(side, H.chief(b).to_upper(), 22, 12, 390, 42, 28, ui.PALE, true, 0)
 ui.txt(side, "Warlord of the " + b.tribe, 24, 54, 240, 24, 16, ui.GOLD)
 ui.txt(side, "Truce for %d turns" % truce if truce > 0 else "At war with you", 230, 54, 180, 24, 15, ui.SEA if truce > 0 else Color("f0a48c"), false, 2)
 ui.rule(side, 22, 84, 386)
 var out = H.bands(sim, b)
 var rows = [
  ["Home", ["A camp of huts", "A stockade", "A stronghold of earth and timber"][b.level - 1], "%d of %d health   ·   they never build anything more" % [b.hp, b.max]],
  ["Military", "%d of %d bands in the field" % [out.size(), b.level + int(H.hard(sim) > 1)], ", ".join(out.map(func(q): return q.get("unit", "Raiders").to_lower())) if out else "The next one gathers soon"],
  ["Promote", "Fields " + ", ".join(H.roster(sim).map(func(k): return k.to_lower())), "They arm themselves as the world does"],
  ["Gold", "%d in loot" % b.loot, "Yours if the camp falls"]]
 for i in rows.size():
  ui.icon(side, rows[i][0], 24, 98 + i * 48, 28, Color("ffb09a"))
  ui.fit(ui.txt(side, rows[i][1], 66, 92 + i * 48, 346, 24, 15, ui.PALE), 344)
  ui.fit(ui.txt(side, rows[i][2], 66, 114 + i * 48, 346, 20, 13, ui.MUTED), 344)
 var said = app.response if app.response else (app.Stages.line(who, "greet") if app.Stages.has(who) else "You stand at our fire. Say what you came to say, or bleed.")
 ui.txt(d, "“" + said + "”", 60, h - 262, 1320, 40, 24, ui.TEXT, true, 0)
 var asks = H.choices(sim, me, b)
 var each = 1328.0 / asks.size()
 for i in asks.size():
  var a = asks[i]
  var open = a[3] == ""
  var q = ui.btn(d, "", 56 + i * each, h - 168, each - 10, 106, app.deal_warlord.bind(a[0]) if open else Callable(), 5 if a[0] == "Order them to leave" else 0, a[2] if open else a[3])
  q.disabled = not open
  q.modulate.a = 1.0 if open else 0.72
  ui.icon(q, a[4], 12, 12, 30, ui.GOLD if open else ui.MUTED)
  ui.fit(ui.txt(q, a[0], 50, 12, each - 68, 28, 17, ui.PALE if open else ui.MUTED), each - 72)
  ui.txt(q, a[2], 14, 41, each - 32, 34, 12, ui.MUTED, false, 0, true)
  ui.txt(q, a[1] if open else a[3], 14, 76, each - 36, 22, 14, ui.GOLD if open else Color("f0a48c"), false, 0)
