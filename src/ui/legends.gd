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

static func age_of(sim, code):
 var arg = code.get_slice(":", 1)
 match code.get_slice(":", 0):
  "tech": return sim.address(arg)[0]
  "build", "wonder": if sim.BUILD.has(arg): return sim.address(sim.BUILD[arg][0])[0]
  "unit": if sim.UNITS.has(arg): return sim.address(sim.UNITS[arg][0])[0]
 return -1

static func people(app, d):
 var ui = app.ui
 var sim = app.sim
 ui.txt(d, "The first people to meet a requirement earns the great person", 460, 86, 566, 30, 15, ui.MUTED, false, 2)
 var keys = sim.PEOPLE.keys()
 keys.sort_custom(func(a, b): return [int(a not in sim.p.people), age_of(sim, sim.PEOPLE[a][3]), a] < [int(b not in sim.p.people), age_of(sim, sim.PEOPLE[b][3]), b])
 var a = ui.scroll(d, 34, 132, 996, 536, keys.size() * 62)
 for j in keys.size():
  var k = keys[j]
  var item = sim.PEOPLE[k]
  var mine = k in sim.p.people
  var owner = sim.legends.get(k, -1)
  var b = ui.panel(a, 0, j * 62, 970, 56, ui.BLUE if mine else ui.INK, ui.GOLD if mine else ui.LINE, 3, false)
  ui.txt(b, k, 14, 3, 250, 28, 17, ui.PALE if owner < 0 or mine else ui.MUTED, true)
  ui.txt(b, item[0], 15, 29, 120, 22, 14, ui.SEA)
  var age = age_of(sim, item[3])
  ui.txt(b, sim.AGES[age] + " Age" if age >= 0 else "Any age", 270, 14, 150, 28, 15, ui.GOLD if age <= sim.p.age else ui.MUTED)
  ui.txt(b, item[1], 424, 3, 380, 26, 15)
  var made = sim.Treasures.by(k) if item[0] == "Artist" else ""
  ui.txt(b, ("Creates %s" % made) if made else item[2], 424, 28, 380, 22, 14, ui.MUTED)
  if mine and not sim.troops(sim.active).any(func(u): return u.get("person", "") == k): ui.btn(b, "Use", 826, 9, 130, 38, app.use_person.bind(k), 1)
  else: ui.txt(b, "On the map" if mine else (sim.label(owner) if owner >= 0 else "Unclaimed"), 816, 14, 140, 28, 15, ui.SEA if mine else ui.MUTED, false, 2)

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
 else: ui.txt(side, "Artists make great works. A religion earns relics by finishing tasks in order. Archeologists and paleontologists dig up artifacts at sites marked on the map.", 12, 288, 228, 130, 14, ui.MUTED, false, 0, true)
 var towns = sim.towns(p.id)
 var rows = towns.map(func(c): return [c, T.slots(c)])
 rows.sort_custom(func(a, b): return a[1].size() > b[1].size())
 var high = 0
 for r in rows: high += 44 + maxi(1, ceili(r[1].size() / 8.0)) * 104 if r[1] else 44
 var quest = T.RELICS.size() * 26 + 40
 var a = ui.scroll(d, 298, 132, 732, 536, high + quest)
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
 var now = T.quest(p)
 ui.txt(a, "THE PATH OF THE FAITHFUL", 6, y + 4, 230, 24, 13, ui.GOLD)
 ui.txt(a, "Tasks count in this order" if p.faith else "Found a religion to begin", 236, y + 4, 470, 24, 13, ui.MUTED, false, 2)
 y += 32
 var step = 0
 for k in T.RELICS:
  var owner = sim.legends.get(k, -1)
  var done = step < p.get("pilgrimage", 0)
  if k == now: ui.panel(a, 2, y, 706, 25, ui.BLUE, ui.GOLD, 3, false)
  ui.txt(a, "%d.  %s" % [step + 1, k], 8, y, 200, 24, 14, ui.PALE if done or k == now else ui.MUTED)
  ui.txt(a, T.RELICS[k][0], 212, y, 330, 24, 14, ui.TEXT if k == now else ui.MUTED)
  ui.txt(a, ("✓  " if done else "") + (sim.label(owner) if owner >= 0 else ("Current task" if k == now else "Unclaimed")), 540, y, 160, 24, 14, ui.SEA if done or k == now else ui.MUTED, false, 2)
  y += 26
  step += 1
