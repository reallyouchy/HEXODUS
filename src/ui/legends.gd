extends RefCounted
## Great people on one tab, and every city's great works, relics and artifacts on the other.

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var hall = app.legend_tab == 1
 var d = app.frame("The National Museum" if hall else "Great People and Works", 1380 if hall else 1060, 770 if hall else 690)
 var tabs = ["Great people", "Museum", "Homes for works"]
 for j in 3: ui.btn(d, tabs[j], 34 + j * 206, 82, 198, 38, func(): app.legend_tab = j; app.rebuild(), 3 if app.legend_tab == j else 0, "", 17)
 if app.legend_tab == 0: people(app, d)
 elif hall:
  var m = preload("res://src/ui/museum.gd").new()
  ui.put(d, m, 0, 0, 1380, 770, false)
  m.setup(app)
 else: works(app, d)

static func portrait(k):
 var path = "res://art/people/%s.webp" % k.to_snake_case().validate_filename().replace(" ", "_")
 return path if ResourceLoader.exists(path) else ""

static func years(sim, k):
 var y = sim.BORN[k]
 if y < 1300: return "c. %d %s" % [absi(y), "BCE" if y < 0 else "CE"]
 return "born %d" % y

const CARD = 236
const FILTERS = ["All", "Within reach", "Waiting", "Yours", "Prophet", "Artist"]
## One long row, from the first of them to the last. Each asks for three deeds, and none comes before their time.
static func people(app, d):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var claims = p.get("claims", [])
 var keys = sim.PEOPLE.keys()
 var steps = {}
 for k in keys: steps[k] = sim.Greats.peek(p, "deeds", k).count(true)
 keys.sort_custom(func(a, b): return sim.BORN[a] < sim.BORN[b])
 match app.legend_filter:
  1: keys = keys.filter(func(k): return not sim.legends.has(k) and sim.Greats.age(k) <= p.age + 1)
  2: keys = claims.duplicate()
  3: keys = keys.filter(func(k): return k in p.people)
  4, 5: keys = keys.filter(func(k): return sim.PEOPLE[k][0] == FILTERS[app.legend_filter])
 if app.legend_filter == 1: keys.sort_custom(func(a, b): return steps[a] > steps[b] or (steps[a] == steps[b] and sim.Greats.age(a) < sim.Greats.age(b)))
 for j in FILTERS.size(): ui.btn(d, FILTERS[j] + ("  %d" % claims.size() if j == 2 and claims else ""), 656 + j * 62, 84, 60, 34, func(): app.legend_filter = j; app.rebuild(), 3 if app.legend_filter == j else 0, "", 11)
 # Whoever waits for an answer stands first.
 keys = keys.filter(func(k): return k in claims) + keys.filter(func(k): return k not in claims)
 var a = ui.strip(d, 34, 132, 992, 536, maxi(1, keys.size()) * CARD - 12)
 if not keys: ui.txt(a, "Nobody here yet", 0, 200, 980, 40, 20, ui.MUTED, true, 1)
 var first = -1
 for j in keys.size():
  var k = keys[j]
  var item = sim.PEOPLE[k]
  var mine = k in p.people
  var asks = k in claims
  var owner = sim.legends.get(k, -1)
  if mine and first < 0: first = j
  var b = ui.panel(a, j * CARD, 0, CARD - 12, 514, ui.BLUE if mine or asks else ui.INK, ui.GOLD if mine or asks else ui.LINE, 3, false)
  b.mouse_filter = Control.MOUSE_FILTER_PASS
  var pic = ui.put(b, TextureRect.new(), 7, 7, CARD - 26, CARD - 26)
  pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
  if portrait(k): pic.texture = load(portrait(k))
  else: ui.icon(b, sim.Emblems.of(sim.Treasures.kind(sim.Treasures.works_of(k)[0]) + " work") if sim.Treasures.works_of(k) else "Legends", 47, 47, 130, ui.GOLD)
  if owner >= 0 and not mine and not asks: pic.modulate = Color(0.5, 0.55, 0.6)
  ui.txt(b, k, 6, 218, CARD - 24, 28, 16 if k.length() < 19 else 14, ui.PALE if owner < 0 or mine or asks else ui.MUTED, true, 1)
  ui.txt(b, "%s   ·   %s" % [item[0], years(sim, k)], 6, 244, CARD - 24, 22, 13, ui.SEA, false, 1)
  ui.rule(b, 14, 270, CARD - 40)
  var early = sim.Greats.age(k) > p.age
  ui.txt(b, "From the %s Age" % sim.AGES[sim.Greats.age(k)], 6, 274, CARD - 24, 22, 13, ui.MUTED if not early else Color("ecac78"), false, 1)
  var got = sim.Greats.peek(p, "deeds", k)
  var codes = sim.Greats.codes(sim, k)
  for s in 3:
   var done = got[s] or mine or asks
   ui.txt(b, "✓" if done else str(s + 1), 10, 300 + s * 34, 18, 32, 14, ui.SEA if done else ui.GOLD)
   ui.txt(b, sim.Greats.words(codes[s]), 28, 300 + s * 34, CARD - 50, 32, 13, ui.SEA if done else ui.TEXT, false, 0, true)
  var made = sim.Treasures.works_of(k)
  ui.txt(b, ("Creates " + ", ".join(made)) if made and item[0] == "Artist" else item[2], 10, 404, CARD - 32, 52, 13, ui.MUTED, false, 1, true)
  if asks:
   var gold = sim.Greats.gift(p) if sim.has("Currency") else 0
   ui.btn(b, "Claim", 12, 462, 98, 40, app.welcome_person.bind(k), 1, k + " joins your people")
   ui.btn(b, "Pass" + (" +%d" % gold if gold else ""), 114, 462, 98, 40, app.pass_person.bind(k), 0, "Let them go. Any other people may earn them" + ("  ·  +%d gold" % gold if gold else ""), 15)
  elif mine and not sim.troops(sim.active).any(func(u): return u.get("person", "") == k): ui.btn(b, "Use", 14, 462, CARD - 40, 40, app.use_person.bind(k), 1)
  else: ui.txt(b, "On the map" if mine else (sim.label(owner) if owner >= 0 else ("Passed on" if k in p.get("passed", []) else "Unclaimed")), 12, 466, CARD - 36, 30, 15, ui.SEA if mine else ui.MUTED, false, 1)
 if first > 1 and app.legend_filter == 0 and not claims: a.get_parent().set_deferred("scroll_horizontal", first * CARD - CARD)

const SIZE = 74
static func tile(app, parent, w, x, y, action, tip, chosen = false):
 var ui = app.ui
 var b = ui.btn(parent, "", x, y, SIZE, SIZE, action, 3 if chosen else 0, tip)
 if w:
  var glow = ui.put(b, ColorRect.new(), 3, 3, SIZE - 6, SIZE - 6)
  glow.color = preload("res://src/pedestal.gd").hue(app.sim.Treasures.kind(w)).lerp(Color(0.34, 0.34, 0.36), 0.6)
  glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
  var pic = ui.put(b, TextureRect.new(), 6, 6, SIZE - 12, SIZE - 12)
  pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
  pic.texture = load(app.sim.Treasures.shown(w))
 return b

static func works(app, d):
 var ui = app.ui
 var sim = app.sim
 var T = sim.Treasures
 var p = sim.p
 var pick = app.legend_pick
 ui.txt(d, "Choose a work, then an empty slot for it", 660, 86, 366, 30, 15, ui.MUTED, false, 2)
 # What is waiting for a home, and a closer look at the chosen work.
 var side = ui.panel(d, 34, 132, 252, 536, ui.BLUE, ui.LINE, 3, false)
 ui.txt(side, "IN STORAGE", 12, 6, 220, 24, 13, ui.GOLD)
 # As many as there are: the wheel runs through them all.
 var shelf = ui.scroll(side, 6, 34, 244, 238, ceili(p.works.size() / 3.0) * 78)
 ui.txt(side, str(p.works.size()), 180, 6, 58, 24, 13, ui.MUTED, false, 2)
 for j in p.works.size():
  var w = p.works[j]
  tile(app, shelf, w, 1 + j % 3 * 76, int(j / 3) * 78, app.pick_work.bind(w), "%s   ·   %s" % [w, T.kind(w)], pick == w)
 if not p.works: ui.txt(side, "Nothing in storage", 12, 34, 220, 28, 15, ui.MUTED)
 ui.rule(side, 8, 278, 236)
 if pick:
  ui.txt(side, pick, 12, 286, 228, 30, 18, ui.PALE, true, 0)
  ui.txt(side, "%s   ·   %s" % [T.kind(pick), T.maker(pick)], 12, 316, 228, 24, 14, ui.SEA)
  ui.txt(side, T.about(pick), 12, 342, 228, 62, 14, ui.TEXT, false, 0, true)
  ui.btn(side, "Listen" if T.SONGS.has(pick) else "View", 12, 412, 228, 36, app.show_work.bind(pick), 1)
  if pick not in p.works: ui.btn(side, "Move to storage", 12, 454, 228, 34, app.store_work.bind(pick), 0, "", 15)
 else: ui.txt(side, "Artists make great works. Relics are earned in three steps each, listed in the Religion menu. Archeologists and paleontologists dig up artifacts at sites marked on the map.", 12, 288, 228, 130, 14, ui.MUTED, false, 0, true)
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
