extends RefCounted
## Great people on one tab, and every city's great works, relics and artifacts on the other.

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var d = app.frame("Great People and Works", 1060, 690)
 var tabs = ["Great people", "Works by city"]
 for j in 2: ui.btn(d, tabs[j], 34 + j * 206, 82, 198, 38, func(): app.legend_tab = j; app.rebuild(), 3 if app.legend_tab == j else 0, "", 17)
 if app.legend_tab == 0: people(app, d)
 else: works(app, d)

static func portrait(k): return "res://art/people/%s.webp" % k.to_snake_case().validate_filename().replace(" ", "_")

static func years(sim, k):
 var y = sim.BORN[k]
 if y < 1300: return "c. %d %s" % [absi(y), "BCE" if y < 0 else "CE"]
 return "born %d" % y

const CARD = 236
## One long row, from the first of them to the last.
static func people(app, d):
 var ui = app.ui
 var sim = app.sim
 ui.txt(d, "The first people to meet a requirement earns the great person", 460, 86, 566, 30, 15, ui.MUTED, false, 2)
 var keys = sim.PEOPLE.keys()
 keys.sort_custom(func(a, b): return sim.BORN[a] < sim.BORN[b])
 var a = ui.strip(d, 34, 132, 992, 536, keys.size() * CARD - 12)
 var first = -1
 for j in keys.size():
  var k = keys[j]
  var item = sim.PEOPLE[k]
  var mine = k in sim.p.people
  var owner = sim.legends.get(k, -1)
  if mine and first < 0: first = j
  var b = ui.panel(a, j * CARD, 0, CARD - 12, 514, ui.BLUE if mine else ui.INK, ui.GOLD if mine else ui.LINE, 3, false)
  b.mouse_filter = Control.MOUSE_FILTER_PASS
  var pic = ui.put(b, TextureRect.new(), 7, 7, CARD - 26, CARD - 26)
  pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
  pic.texture = load(portrait(k))
  if owner >= 0 and not mine: pic.modulate = Color(0.5, 0.55, 0.6)
  ui.txt(b, k, 6, 222, CARD - 24, 30, 16 if k.length() < 19 else 14, ui.PALE if owner < 0 or mine else ui.MUTED, true, 1)
  ui.txt(b, "%s   ·   %s" % [item[0], years(sim, k)], 6, 252, CARD - 24, 24, 14, ui.SEA, false, 1)
  ui.rule(b, 14, 282, CARD - 40)
  ui.txt(b, item[1], 12, 292, CARD - 36, 46, 16, ui.PALE, false, 1, true)
  var made = sim.Treasures.by(k) if item[0] == "Artist" else ""
  ui.txt(b, ("Creates %s" % made) if made else item[2], 12, 344, CARD - 36, 90, 14, ui.MUTED, false, 1, true)
  if mine and not sim.troops(sim.active).any(func(u): return u.get("person", "") == k): ui.btn(b, "Use", 14, 460, CARD - 40, 40, app.use_person.bind(k), 1)
  else: ui.txt(b, "On the map" if mine else (sim.label(owner) if owner >= 0 else "Unclaimed"), 12, 464, CARD - 36, 30, 15, ui.SEA if mine else ui.MUTED, false, 1)
 if first > 1: a.get_parent().set_deferred("scroll_horizontal", first * CARD - CARD)

const SIZE = 74
static func tile(app, parent, w, x, y, action, tip, chosen = false):
 var ui = app.ui
 var b = ui.btn(parent, "", x, y, SIZE, SIZE, action, 3 if chosen else 0, tip)
 if w:
  var pic = ui.put(b, TextureRect.new(), 4, 4, SIZE - 8, SIZE - 8)
  pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
  var path = app.sim.Treasures.picture(w)
  pic.texture = load(path if ResourceLoader.exists(path) else "res://art/works/stone_mask.png")
 return b

static func works(app, d):
 var ui = app.ui
 var sim = app.sim
 var T = sim.Treasures
 var p = sim.p
 var pick = app.legend_pick
 ui.txt(d, "Choose a work, then an empty slot that accepts it", 460, 86, 566, 30, 15, ui.MUTED, false, 2)
 # What is waiting for a home, and a closer look at the chosen work.
 var side = ui.panel(d, 34, 132, 252, 536, ui.BLUE, ui.LINE, 3, false)
 ui.txt(side, "IN STORAGE", 12, 6, 220, 24, 13, ui.GOLD)
 for j in mini(9, p.works.size()):
  var w = p.works[j]
  tile(app, side, w, 10 + j % 3 * 79, 34 + int(j / 3) * 79, app.pick_work.bind(w), "%s   ·   %s" % [w, T.kind(w)], pick == w)
 if not p.works: ui.txt(side, "Nothing in storage", 12, 34, 220, 28, 15, ui.MUTED)
 ui.rule(side, 8, 278, 236)
 if pick:
  ui.txt(side, pick, 12, 286, 228, 30, 18, ui.PALE, true, 0)
  ui.txt(side, "%s   ·   %s" % [T.kind(pick), T.maker(pick)], 12, 316, 228, 24, 14, ui.SEA)
  ui.txt(side, T.about(pick), 12, 342, 228, 62, 14, ui.TEXT, false, 0, true)
  ui.btn(side, "Listen" if T.SONGS.has(pick) else "View", 12, 412, 228, 36, app.show_work.bind(pick), 1)
  if pick not in p.works: ui.btn(side, "Move to storage", 12, 454, 228, 34, app.store_work.bind(pick), 0, "", 15)
 else: ui.txt(side, "Artists make great works. Relics are earned in the Religion menu. Archeologists and paleontologists dig up artifacts at sites marked on the map.", 12, 288, 228, 130, 14, ui.MUTED, false, 0, true)
 var towns = sim.towns(p.id)
 var rows = towns.map(func(c): return [c, T.slots(c)])
 rows.sort_custom(func(a, b): return a[1].size() > b[1].size())
 var high = 0
 for r in rows: high += 44 + maxi(1, ceili(r[1].size() / 8.0)) * 104 if r[1] else 44
 var a = ui.scroll(d, 298, 132, 732, 536, high)
 var y = 0
 for r in rows:
  ui.txt(a, r[0].name, 6, y, 300, 34, 19, ui.PALE, true)
  ui.txt(a, "%d of %d slots filled" % [r[1].filter(func(s): return s.item != "").size(), r[1].size()] if r[1] else "No slots. Libraries, theaters, temples and museums hold works", 250, y + 3, 456, 28, 14, ui.MUTED, false, 2)
  y += 38
  for j in r[1].size():
   var s = r[1][j]
   var x = 4 + j % 8 * 88
   var yy = y + int(j / 8) * 104
   var fits = pick != "" and s.item == "" and T.kind(pick) in s.takes
   var act = app.pick_work.bind(s.item) if s.item else (app.house_work.bind(r[0]) if fits else Callable())
   var b = tile(app, a, s.item, x, yy, act, "%s   ·   %s" % [s.building, s.item if s.item else "accepts " + ", ".join(s.takes).to_lower()], fits or (s.item != "" and s.item == pick))
   if s.item == "": ui.txt(b, "\n".join(s.takes) if s.takes.size() < 4 else "Any work", 2, 6, SIZE - 4, SIZE - 12, 12, ui.SEA if fits else ui.MUTED, false, 1)
   ui.txt(a, s.building, x - 4, yy + SIZE, SIZE + 8, 22, 11, ui.MUTED, false, 1)
  if r[1]: y += ceili(r[1].size() / 8.0) * 104
  y += 6
