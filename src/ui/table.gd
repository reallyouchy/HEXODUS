extends RefCounted
## The bargaining table in a ruler's court. Your side stands on the left and theirs on the right, with the ruler
## in clear view between them. A tap puts one more of a thing on the table; the small minus takes it back.

## Whoever sits across from you: a ruler of this world, or one from another star.
static func them_(app): return app.sim.players[app.partner] if app.partner < app.sim.players.size() else app.sim.Parley.Envoys.seat(app.sim, app.partner)
static func tint(sim, f): return Color(sim.Starfolk.row(sim, f.folk).color) if f.has("folk") else sim.hue(f)

static func state(app):
 if app.table == null or app.table.with != app.partner: app.table = {"with": app.partner, "deal": app.sim.Parley.blank(), "theirs": false, "ask": null, "note": "", "scroll": [0, 0]}
 return app.table

static func step(k):
 var n = 5 if k == "Gold" else 1
 if Input.is_key_pressed(KEY_SHIFT): n *= 10
 return n

static func edit(app, act):
 var t = state(app)
 act.call(t.deal)
 t.theirs = false
 t.note = ""
 app.rebuild()

static func change(app, side, k, n, most):
 edit(app, func(deal):
  var now = clampi(deal[side].goods.get(k, 0) + n, 0, most)
  if now: deal[side].goods[k] = now
  else: deal[side].goods.erase(k))

static func flick(app, list_of, k):
 edit(app, func(deal):
  var list = list_of.call(deal)
  if k in list: list.erase(k)
  else: list.append(k))

const ICONS = {"Make peace": "Diplomacy", "Embassy": "Home", "Trade pact": "Gold", "Open borders": "Road", "Non-aggression": "Fortify", "Research pact": "Knowledge", "Migration accord": "Citizen", "Defensive pact": "Fortify", "Alliance": "Star"}

## What one side has laid on the table. A tap takes a little of it back.
static func laid(app, box, side, x, f, g, deal):
 var ui = app.ui
 var sim = app.sim
 var mine = side == "give"
 ui.txt(box, "You give" if mine else "They give", x + 8, 6, 330, 22, 14, tint(sim, f).lightened(0.35), true)
 var goods = deal[side].goods.keys()
 var terms = deal[side].terms
 if goods.is_empty() and terms.is_empty(): ui.txt(box, "Nothing yet", x + 8, 60, 326, 26, 14, ui.MUTED, false, 1)
 var most = {}
 for e in sim.Parley.goods(sim, f, g): most[e[0]] = e[1]
 var a = ui.scroll(box, x + 6, 30, 332, 126, ceili(goods.size() / 5.0) * 62 + terms.size() * 28)
 for i in goods.size():
  var k = goods[i]
  var c = ui.btn(a, "", i % 5 * 63, int(i / 5.0) * 62, 60, 58, change.bind(app, side, k, -step(k), most.get(k, 999)), 3, "%s   ·   tap to take some back" % k)
  ui.icon(c, art(k), 15, 3, 30, Color.WHITE)
  ui.txt(c, str(deal[side].goods[k]), 2, 34, 56, 22, 16, ui.PALE, true, 1)
 var y = ceili(goods.size() / 5.0) * 62
 for k in terms:
  ui.fit(ui.txt(a, "•  " + sim.Parley.word(sim, k), 4, y, 310, 26, 14, ui.PALE), 306)
  y += 28

static func art(k): return "res/" + k if ResourceLoader.exists("res://art/icons/res/%s.svg" % k) else "Workshop"

static func draw(app, d):
 var ui = app.ui
 var sim = app.sim
 var me = sim.p
 var them = them_(app)
 var t = state(app)
 var deal = t.deal
 for side in ["give", "take"]: half(app, d, side, me if side == "give" else them, them if side == "give" else me)
 # What is sworn over the table, in the middle and low, clear of the ruler's face.
 var words = t.note if t.note else ("What will you put on the table?" if sim.Parley.empty(deal) else "And what do you say to this?")
 var deep = 164 + 26 * int(not deal.pacts.is_empty()) + 50
 ui.txt(d, "“" + words + "”", 372, 752 - deep - 54, 696, 50, 20, ui.PALE, true, 1, true)
 var mid = ui.panel(d, 372, 752 - deep, 696, deep, Color(0.03, 0.12, 0.14, 0.72), Color(ui.LINE, 0.6), 6)
 laid(app, mid, "give", 0, me, them, deal)
 laid(app, mid, "take", 348, them, me, deal)
 ui.block(mid, 347, 10, 1, 146, Color(ui.LINE, 0.6))
 var foot = 160
 if deal.pacts:
  ui.fit(ui.txt(mid, "Both swear   ·   " + ", ".join(deal.pacts), 10, foot, 676, 24, 15, ui.GOLD, false, 1), 670)
  foot += 26
 var short_ = sim.Parley.check(sim, me, them, deal)
 var live = not sim.Parley.empty(deal)
 var human = them.id < sim.humans
 var main = "Accept" if t.theirs else ("Send offer" if human else "Propose")
 var go = settle.bind(app) if t.theirs else propose.bind(app)
 var y = foot + 4
 ui.btn(mid, main, 8, y, 200, 36, go if live and short_ == "" else Callable(), 1, short_, 17)
 ui.btn(mid, "What would you offer?", 214, y, 200, 36, ask.bind(app) if not human else Callable(), 0, "They fill in their own side for what you have put down, or name a bargain of their own", 15)
 ui.btn(mid, "Refuse" if t.theirs else "Clear", 420, y, 130, 36, refuse.bind(app) if t.theirs else clear.bind(app) if live else Callable(), 0, "", 15)
 ui.btn(mid, "Back", 556, y, 132, 36, leave.bind(app), 0, "Rise from the table", 15)

const TIPS = {"Make peace": "The fighting ends", "Embassy": "Envoys in each capital. Other treaties rest on it", "Trade pact": "Merchants earn half as much again between you", "Open borders": "Armies may cross", "Non-aggression": "Breaking it costs loyalty at home", "Research pact": "Each side learns what the other knows", "Migration accord": "People may move freely", "Defensive pact": "If one is attacked, both fight", "Alliance": "Allies in all things"}

## The box under a good where its amount is typed. The table follows every key, and the caret stays where it was.
static func amount(app, a, side, k, n, most, x, y):
 var ui = app.ui
 var t = state(app)
 var line = ui.put(a, LineEdit.new(), x, y, 52, 22, true)
 line.name = "Amount_%s_%s" % [side, k.replace(" ", "_").replace("-", "_")]
 line.text = str(n) if n else ""
 line.placeholder_text = "0"
 line.max_length = 6
 line.editable = most > 0
 line.context_menu_enabled = false
 line.alignment = HORIZONTAL_ALIGNMENT_CENTER
 line.tooltip_text = "Type how much, up to %d" % most
 line.add_theme_font_override("font", ui.BODY)
 line.add_theme_font_size_override("font_size", 15)
 line.add_theme_constant_override("minimum_character_width", 0)
 for look in [["normal", ui.LINE], ["focus", ui.GOLD], ["read_only", Color(ui.LINE, 0.3)]]:
  var box = StyleBoxFlat.new()
  box.bg_color = Color(0.01, 0.06, 0.08, 0.85)
  box.border_color = look[1]
  box.set_border_width_all(1)
  box.set_corner_radius_all(3)
  box.content_margin_left = 2
  box.content_margin_right = 2
  line.add_theme_stylebox_override(look[0], box)
 line.size = Vector2(52, 22)
 line.text_changed.connect(func(word): typed(app, side, k, word, most, line.caret_column))
 line.focus_entered.connect(func(): if not line.has_meta("kept"): line.select_all.call_deferred())
 if t.get("typing", []).slice(0, 2) == [side, k]:
  var at = t.typing[2]
  t.typing = []
  line.set_meta("kept", true)
  (func():
   if is_instance_valid(line) and line.is_inside_tree():
    line.grab_focus()
    line.deselect()
    line.caret_column = at).call_deferred()

static func typed(app, side, k, word, most, caret):
 var t = state(app)
 var digits = ""
 for c in word: if c >= "0" and c <= "9": digits += c
 var n = clampi(int(digits), 0, most)
 t.typing = [side, k, caret]
 change(app, side, k, n - t.deal[side].goods.get(k, 0), most)

static func half(app, d, side, f, g):
 var ui = app.ui
 var sim = app.sim
 var t = state(app)
 var deal = t.deal
 var mine = side == "give"
 var x = 24 if mine else 1086
 var col = tint(sim, f)
 var box = ui.panel(d, x, 116, 330, 636, Color(0.03, 0.12, 0.14, 0.72), Color(ui.LINE, 0.6), 6)
 ui.block(box, 0, 0, 330, 3, col)
 if f.has("folk"): ui.icon(box, sim.Starfolk.sigil(sim, sim.Starfolk.called(sim, f.id)), 12, 14, 36, col.lightened(0.3))
 else: app.face(box, sim.CIVS[f.civ][6], 10, 12, 40)
 ui.txt(box, "You give" if mine else "They give", 60, 8, 180, 26, 18, ui.PALE, true)
 ui.txt(box, sim.label(f.id), 60, 32, 200, 20, 13, col.lightened(0.3))
 var goods = sim.Parley.goods(sim, f, g)
 var terms = sim.Parley.terms(sim, f, g)
 for k in deal[side].terms: if k not in terms: terms.append(k)
 var rows = ceili(goods.size() / 4.0)
 # Treaties bind both sides. Half of them hang under each list.
 var pacts = sim.Parley.pacts(sim, f, g).filter(func(k): return k != "Make peace" or g.id in f.war or f.id in g.war)
 var cut = ceili(pacts.size() / 2.0)
 pacts = pacts.slice(0, cut) if mine else pacts.slice(cut)
 var a = ui.scroll(box, 8, 60, 318, 568, rows * 82 + 72 + (terms.size() + pacts.size()) * 36 + 6)
 var index = 0 if mine else 1
 var sc = a.get_parent()
 sc.get_v_scroll_bar().value_changed.connect(func(v): t.scroll[index] = v)
 (func(): if is_instance_valid(sc): sc.scroll_vertical = t.scroll[index]).call_deferred()
 for i in goods.size():
  var k = goods[i][0]
  var most = goods[i][1]
  var n = deal[side].goods.get(k, 0)
  var cell = ui.btn(a, "", i % 4 * 74, int(i / 4) * 82, 70, 78, change.bind(app, side, k, step(k), most) if most > n else Callable(), 3 if n else 0, "%s   ·   %d held%s" % [k, most, "   ·   Click to add, or type an amount. Shift adds ten at a time"])
  if n: cell.modulate = Color.WHITE
  cell.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == 2 and n: change(app, side, k, -step(k), most))
  ui.icon(cell, "res/" + k if ResourceLoader.exists("res://art/icons/res/%s.svg" % k) else "Workshop", 20, 6, 30, Color.WHITE)
  amount(app, a, side, k, n, most, i % 4 * 74 + 9, int(i / 4) * 82 + 35)
  if n:
   ui.btn(a, "−", i % 4 * 74 + 3, int(i / 4) * 82 + 3, 20, 20, change.bind(app, side, k, -step(k), most), 0, "Take some back", 14)
  ui.txt(cell, "of %d" % most if n else str(most), 2, 56, 66, 18, 12, ui.MUTED, false, 1)
 var y = rows * 82 + 4
 ui.txt(a, "PROMISES", 4, y, 280, 22, 12, ui.GOLD)
 y += 26
 for k in terms:
  var on = k in deal[side].terms
  var text = sim.Parley.word(sim, k).replace("Your maps", "Maps" if not mine else "Your maps")
  var b = ui.btn(a, "", 0, y, 292, 32, flick.bind(app, func(x_): return x_[side].terms, k), 3 if on else 0, "")
  ui.icon(b, "Atlas" if k == "Maps" else ("Gold" if k == "Lift sanctions" else ("Military" if k.begins_with("War") else ("Diplomacy" if k.begins_with("Peace") else ("Home" if k.begins_with("City") else "Legends")))), 7, 6, 20, ui.PALE if on else ui.GOLD)
  ui.fit(ui.txt(b, text, 34, 1, 252, 29, 14, ui.PALE if on else ui.TEXT), 246)
  y += 36
 ui.txt(a, "TREATIES   ·   both sides swear", 4, y + 4, 280, 22, 12, ui.GOLD)
 y += 30
 for k in pacts:
  var on = k in deal.pacts
  var me = sim.p
  var them = them_(app)
  var why = sim.Parley.bar(sim, me, them, k, deal.pacts)
  var held = k in sim.Parley.Envoys.sworn(sim, them) if them.has("folk") else k in sim.accords(me).get(them.id, []) or (k == "Alliance" and them.id in me.allies)
  var b = ui.btn(a, "", 0, y, 292, 32, flick.bind(app, func(x_): return x_.pacts, k) if on or why == "" else Callable(), 3 if on else 0, "In force" if held else (why if why else TIPS.get(k, "")))
  ui.icon(b, ICONS.get(k, "Diplomacy"), 7, 6, 20, ui.PALE if on else ui.GOLD)
  ui.txt(b, k, 34, 1, 160, 29, 14, ui.PALE if on else ui.TEXT)
  if held: ui.txt(b, "in force", 196, 1, 88, 29, 12, ui.SEA, false, 2)
  y += 36

static func speak(app, note, mood):
 state(app).note = note
 app.court_says(mood)
 app.rebuild()

static func propose(app):
 var sim = app.sim
 var t = state(app)
 var g = them_(app)
 if g.id < sim.humans:
  sim.send_deal(g.id, t.deal.duplicate(true))
  t.deal = sim.Parley.blank()
  return speak(app, "Your offer waits for their reply.", "Pleased")
 var r = sim.Parley.weigh(sim, sim.p, g, t.deal)
 match r[0]:
  "yes": close(app, r[1])
  "counter":
   t.deal = r[2]
   t.theirs = true
   app.sfx("select")
   speak(app, r[1], "Stern")
  _:
   app.sfx("tap")
   speak(app, r[1], "Angry")

static func ask(app):
 var sim = app.sim
 var t = state(app)
 var c = sim.Parley.answer(sim, sim.p, them_(app), t.deal)
 if c == null: return speak(app, "I want nothing you have today.", "Stern")
 var same = str(c) == str(t.deal)
 t.deal = c
 t.theirs = not same
 speak(app, "For that alone? I could give you nothing back." if same else ("This is what I would put against it." if not sim.Parley.empty(c) else "I want nothing you have today."), "Stern")

## Both sides have agreed to what lies on the table.
static func settle(app): close(app, "Done. Let it be written down.")

static func close(app, words):
 var sim = app.sim
 var t = state(app)
 var why = ""
 if t.ask:
  # An offer they brought, taken as it stands or as you both changed it.
  sim.offers.erase(t.ask)
 why = sim.Parley.seal(sim, sim.p, them_(app), t.deal)
 if why: return speak(app, why, "Stern")
 t.deal = sim.Parley.blank()
 t.theirs = false
 t.ask = null
 sim.update_lanes()
 app.sfx("trade")
 # They are standing here: no need to call them back to say it again.
 sim.p.get("peace_news", []).erase(app.partner)
 t.note = words
 app.court_says("Pleased")
 app.update_map(true)

static func refuse(app):
 var t = state(app)
 if t.ask: app.sim.answer(t.ask, false)
 t.ask = null
 t.deal = app.sim.Parley.blank()
 t.theirs = false
 speak(app, "As you like. The door stays open.", "Stern")

static func clear(app):
 var t = state(app)
 t.deal = app.sim.Parley.blank()
 t.theirs = false
 t.note = ""
 app.rebuild()

static func leave(app):
 app.table = null
 app.bargaining = false
 app.rebuild()

## Open the table on an offer a ruler has brought.
static func open_ask(app, o):
 app.bargaining = true
 app.table = null
 var t = state(app)
 t.deal = app.sim.Parley.flip(o.deal)
 t.theirs = true
 t.ask = o
 t.note = "I have a bargain for you. Look it over."
 app.rebuild()
