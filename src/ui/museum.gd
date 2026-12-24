extends RefCounted
## The museum: one work on its stand in a dark hall, every other work on a shelf below, and the places in your
## cities where the one on show could hang. All of a people's works, relics and artifacts are kept from here.

static func all(sim, f):
 var out = []
 for w in f.works: out.append([w, null])
 for c in sim.towns(f.id): for w in c.works: out.append([w, c])
 out.sort_custom(func(a, b): return [sim.Treasures.kind(a[0]), a[0]] < [sim.Treasures.kind(b[0]), b[0]])
 return out

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var T = sim.Treasures
 var p = sim.p
 var list = all(sim, p)
 var d = ui.panel(app.hud, 0, 0, 1440, 810, Color("0b1214"), ui.CLEAR, 0)
 app.cover_world(d)
 ui.glyph(d, "Close", 1366, 26, 48, 46, app.close, "Leave the museum", 2)
 ui.txt(d, "Museum", 48, 26, 400, 52, 36, ui.PALE, true)
 ui.txt(d, "%d in the collection   ·   %d in storage" % [list.size(), p.works.size()], 50, 76, 500, 26, 15, ui.MUTED)
 if not list:
  ui.icon(d, "Legends", 672, 270, 96, Color(ui.GOLD, 0.7))
  ui.txt(d, "The halls are empty", 320, 384, 800, 50, 30, ui.PALE, true, 1)
  ui.txt(d, "Artists make great works. Relics are earned in three steps each, listed in the Religion menu. Archeologists and paleontologists dig up artifacts at sites marked on the map.", 380, 440, 680, 80, 16, ui.MUTED, false, 1, true)
  return
 var names = list.map(func(r): return r[0])
 if app.legend_pick not in names: app.legend_pick = names[0]
 var pick = app.legend_pick
 var home = list[names.find(pick)][1]
 # The work itself, turning slowly on its stand.
 var hall = ui.put(d, Control.new(), 0, 0, 1440, 620)
 hall.mouse_filter = Control.MOUSE_FILTER_IGNORE
 d.move_child(hall, 1)
 var vp = SubViewport.new()
 vp.size = Vector2i(1440, 620)
 vp.own_world_3d = true
 vp.msaa_3d = Viewport.MSAA_2X
 vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 hall.add_child(vp)
 var stand = app.Pedestal.new(T.slug(pick), T.kind(pick), load(T.shown(pick)))
 vp.add_child(stand)
 stand.compose(false)
 var pic = ui.put(hall, TextureRect.new(), 0, 0, 1440, 620, true)
 pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 pic.texture = vp.get_texture()
 pic.gui_input.connect(func(e):
  if e is InputEventMouseMotion and e.button_mask & 1: stand.drag(e.relative.x)
  elif e is InputEventMouseButton and not e.pressed: stand.release())
 # What it is, on the left.
 ui.txt(d, pick, 50, 150, 380, 84, 28 if pick.length() < 24 else 22, ui.GOLD, true, 0, true)
 ui.txt(d, "%s   ·   %s" % [T.kind(pick), T.maker(pick)], 50, 236, 380, 26, 15, ui.SEA)
 ui.txt(d, "   ·   ".join([T.dated(pick), T.size(pick)].filter(func(x): return x != "")), 50, 262, 380, 44, 13, ui.MUTED, false, 0, true)
 ui.txt(d, T.about(pick), 50, 310, 340, 120, 15, ui.TEXT, false, 0, true).vertical_alignment = VERTICAL_ALIGNMENT_TOP
 ui.btn(d, "Listen" if T.SONGS.has(pick) else "View in full", 50, 446, 170, 38, app.show_work.bind(pick), 0, "", 16)
 # Where it hangs, and where else it could, on the right.
 ui.txt(d, "ON SHOW IN " + home.name.to_upper() if home else "IN STORAGE   ·   CHOOSE A PLACE", 1070, 150, 330, 24, 13, ui.GOLD)
 var y = 180
 if home:
  ui.btn(d, "Move to storage", 1070, y, 320, 36, func(): app.store_work(pick), 0, "", 15)
  y += 46
 var towns = sim.towns(p.id).filter(func(c): return c != home)
 var open = towns.filter(func(c): return T.fits(c, pick))
 var full = towns.filter(func(c): return c not in open)
 var rows = open + full
 var a = ui.scroll(d, 1070, y, 340, 600 - y, maxi(1, rows.size()) * 44)
 for j in rows.size():
  var c = rows[j]
  var free = T.slots(c).filter(func(s): return s.item == "" and T.kind(pick) in s.takes)
  var b = ui.btn(a, "", 0, j * 44, 318, 38, app.house_work.bind(c) if free else Callable(), 0, "" if free else "No empty place that accepts this. Libraries, theaters, temples and museums hold works")
  ui.txt(b, c.name, 12, 4, 160, 30, 16, ui.PALE, true)
  ui.txt(b, free[0].building if free else "No place", 170, 4, 136, 30, 13, ui.SEA if free else ui.MUTED, false, 2)
 # The shelf.
 ui.block(d, 0, 628, 1440, 182, Color("0a1c1fe0"))
 ui.rule(d, 0, 628, 1440)
 var shelf = ui.strip(d, 40, 646, 1360, 148, maxi(1360, list.size() * 104))
 for j in list.size():
  var w = list[j][0]
  var b = preload("res://src/ui/legends.gd").tile(app, shelf, w, j * 104, 4, app.show_piece.bind(w), "%s   ·   %s" % [w, list[j][1].name if list[j][1] else "in storage"], w == pick)
  ui.fit(ui.txt(shelf, w, j * 104 - 10, 80, 96, 20, 12, ui.PALE if w == pick else ui.TEXT, false, 1), 94)
  ui.fit(ui.txt(shelf, list[j][1].name if list[j][1] else "In storage", j * 104 - 10, 98, 96, 18, 11, ui.SEA if list[j][1] else ui.GOLD, false, 1), 94)
