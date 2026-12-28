extends RefCounted
## The panels round the map maker: the bar along the top, the brushes on the left, and the windows for a new map and for saved ones.
const Paint = preload("res://src/paint.gd")
const Story = preload("res://src/ui/tale.gd")
const LAND = [["Land", "Plains"], ["Coast", "Shallow ocean"], ["Deep sea", "Deep ocean"], ["Lake", "Lake"]]
const HEIGHT = [["Raise", "Raise"], ["Lower", "Lower"], ["Lowland", "Plains"], ["Hills", "Hills"], ["Mountains", "Mountains"], ["Volcano", "Volcano"]]
const TOOLS = ["Land", "Height", "Biome", "Coasts", "Rivers", "Resources", "Wonders", "Move"]
const BRUSH = [["1", 1], ["7", 2], ["19", 3], ["61", 5], ["Fill", -1]]
const HELP = {"Land": "New land takes the biome of its latitude.", "Height": "Raise and lower go one step a stroke, from deep sea to mountains.", "Biome": "Goes on any ground. Hills and mountains keep their shape, and water becomes a plain. Reefs and kelp stay in the sea.",
 "Coasts": "Nobody can embark or land at a cliff. A beach lets them. Coasts you leave alone fall as the game likes.", "Rivers": "Drag from the spring to the sea, or from the sea inland. Navigable rivers are at least 3 tiles long. Orange has no end yet and would run dry.",
 "Resources": "Click a tile to place it. Sea life and oil go in coastal water.", "Wonders": "Click a tile. There is one of each, so placing it again moves it.", "Move": "Drag to move the map. The right button does so with any brush."}

static func names(tool):
 match tool:
  "Land": return LAND
  "Height": return HEIGHT
  "Biome": return [["By latitude", "By latitude"]] + (Paint.LAND_BIOS + Paint.SEA_BIOS).map(func(k): return [k, k])
  "Coasts": return [["Cliffs", "Cliffs"], ["Beaches", "Beaches"], ["As it falls", "As it falls"]]
  "Rivers": return [["River", "Draw"], ["Navigable", "Ships"], ["Erase", "Erase"]]
  "Wonders":
   var all = Paint.Works.Planet.NATURALS.map(func(r): return r[1])
   all.sort()
   return [["Erase", "Erase"]] + all.map(func(k): return [k, k])
  "Resources": return [["Erase", "Erase"]] + goods().map(func(k): return [k, k])
 return []

static func goods():
 var R = Paint.Works.RES
 var out = R.keys().filter(func(k): return k not in ["Wood", "Stone"] + Paint.Works.WILD)
 out.sort()
 return out

static func show(app):
 var ui = app.ui
 var m = app.maker
 # An open window stands alone, as it does over the game.
 if app.modal: return
 var bar = ui.panel(app.hud, 0, 0, 1440, 56)
 ui.fit(ui.txt(bar, m.tale.s.name if m.tale.open else m.title, 20, 8, 300, 40, 22, ui.PALE, true), 300)
 for j in 2: ui.btn(bar, ["Map", "Scenario"][j], 330 + j * 104, 9, 98, 38, func(): turn_to(app, j == 1), 3 if m.tale.open == (j == 1) else 0, ["Paint the land", "Peoples, cities, armies, goals and events"][j])
 for j in 2: ui.btn(bar, ["Flat map", "Globe"][j], 560 + j * 108, 9, 102, 38, func(): m.globe_on = j == 1; m.look(); app.rebuild(), 3 if m.globe_on == (j == 1) else 0, "Both show and change the same world")
 var x = 906
 if m.tale.open:
  for b in [["New", func(): app.open("New scenario"), "Start from an empty scenario"], ["Open", func(): app.open("Tales"), "Open one of yours, or a copy of one from history"], ["Save", app.save_tale, "Keep it under Yours in the list of scenarios"], ["Play", app.play_tale, "Save it and go to its page"]]:
   ui.btn(bar, b[0], x + 90, 9, 84, 38, b[1], 1 if b[0] == "Play" else 0, b[2])
   x += 90
 else: for b in [["Undo", m.undo, "Ctrl+Z"], ["Redo", m.redo, "Ctrl+Y"], ["New", func(): app.open("New map"), "Start from an ocean, the Earth or a generated world"], ["Maps", func(): app.open("Maps"), "Save this map or open another"], ["Play", app.play_map, "Begin a new civilization on this map"]]:
  ui.btn(bar, b[0], x, 9, 84, 38, b[1], 1 if b[0] == "Play" else 0, b[2])
  x += 90
 ui.glyph(bar, "Close", 1384, 9, 42, 38, app.leave_maker, "Back to the title", 2)
 if m.tale.open: return Story.show(app)
 var d = ui.panel(app.hud, 16, 72, 268, 722)
 for j in TOOLS.size():
  var k = TOOLS[j]
  ui.btn(d, k, 14 + (j % 2) * 122, 14 + int(j / 2.0) * 44, 116, 38, func(): pick(app, k), 3 if m.tool == k else 0)
 var y = 200
 if m.tool not in ["Move", "Wonders"] and (m.tool not in ["Resources", "Rivers"] or m.erasing()):
  ui.txt(d, "Brush, in tiles", 16, y - 4, 200, 26, 15, ui.GOLD, true)
  for j in BRUSH.size(): ui.btn(d, BRUSH[j][0], 14 + j * 48, y + 24, 44, 34, func(): m.reach = BRUSH[j][1]; app.rebuild(), 3 if m.reach == BRUSH[j][1] else 0, "All joined tiles of the same kind" if BRUSH[j][1] < 0 else "", 14)
  y += 70
 var all = names(m.tool)
 var room = 620 - y
 # The names of wonders are long, so each has a line of its own.
 var cols = 1 if m.tool == "Wonders" else 2
 var rows = ceili(all.size() / float(cols))
 var a = ui.scroll(d, 14, y, 246, room, rows * 40) if rows * 40 > room else ui.put(d, Control.new(), 14, y, 246, room)
 for j in all.size():
  var k = all[j][1]
  var wide = (111 if rows * 40 > room else 116) if cols == 2 else 228
  var b = ui.btn(a, "", (j % cols) * (wide + 6), int(j / float(cols)) * 40, wide, 35, func(): m.choice = k; m.keep_scroll = scrolled(a); app.rebuild(), 3 if m.choice == k else 0)
  var ink = ui.PALE
  var left = 8
  if m.tool == "Resources" and k != "Erase":
   var pic = ui.put(b, TextureRect.new(), 6, 7, 21, 21)
   pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
   pic.texture = m.icon(k)
   left = 31
  elif m.tool in ["Land", "Biome"] and k != "By latitude":
   var dot = ui.put(b, ColorRect.new(), 8, 10, 15, 15)
   dot.color = Color(m.Planet.PALETTE.get("Grassland" if k == "Plains" else k, "86893c"))
   left = 29
  ui.fit(ui.txt(b, all[j][0], left, 3, wide - left - 4, 29, 15, ink), wide - left - 4)
 if a.get_parent() is ScrollContainer: a.get_parent().set_deferred("scroll_vertical", m.keep_scroll)
 ui.txt(d, HELP[m.tool], 16, 632, 238, 88, 13, ui.MUTED, false, 0, true)

static func turn_to(app, story):
 var m = app.maker
 m.tale.open = story
 m.on_tile = m.tale.click if story else Callable()
 m.tale.hold = ""
 m.tale.measure()
 m.marks.queue_redraw()
 app.rebuild()

## Scenarios to open: those made here, and copies of those from history.
static func tales(app):
 var ui = app.ui
 var S = Story.Scenario
 var list = S.shelf(S.MINE) + S.shelf(S.DIR)
 var d = app.frame("Open a scenario", 760, 620)
 var a = ui.scroll(d, 40, 92, 690, 500, list.size() * 48)
 for j in list.size():
  var r = list[j]
  var mine = r.path.begins_with("user://")
  var b = ui.btn(a, "", 0, j * 48, 664, 43, func():
   app.modal = ""
   app.rebuild()
   app.toast("Drawing the world")
   for k in 3: await app.get_tree().process_frame
   if not app.maker.tale.take(r.path): return app.toast("This file cannot be read")
   turn_to(app, true), 0, r.about)
  ui.fit(ui.txt(b, r.name, 14, 2, 420, 38, 18, ui.PALE, true), 420)
  ui.txt(b, "%s   ·   %s" % [S.say({"step": 12}, r.start), "Yours" if mine else "A copy"], 440, 2, 210, 38, 14, ui.MUTED, false, 2)

static func scrolled(a): return a.get_parent().scroll_vertical if a.get_parent() is ScrollContainer else 0

static func pick(app, k):
 var m = app.maker
 m.tool = k
 m.keep_scroll = 0
 var all = names(k)
 m.choice = all[1 if k in ["Resources", "Wonders"] else 0][1] if all else ""
 app.rebuild()

## A new map: how large, and what lies on it at first.
static var size_at = 4
## The largest is fine enough for the cities of one country, and is what the scenarios from history use.
static func sizes(app): return app.SIZE_OPTS + [["Grand · 23,042", {"freq": 48}]]
static func start(app):
 var ui = app.ui
 var d = app.frame("A new map", 1000, 330)
 app.option_row(d, 96, "World size", sizes(app).map(func(x): return x[0]), size_at, func(j): size_at = j; app.rebuild(), "A tile is about 450 km across on Standard and 240 km on Huge")
 var size = sizes(app)[size_at][1]
 var go = func(how, title):
  app.modal = ""
  app.rebuild()
  app.toast("Drawing the world")
  for k in 3: await app.get_tree().process_frame
  if how == "Ocean": app.maker.blank(size)
  else: app.maker.grown(size, randi_range(1, 999999), how == "Earth")
  app.maker.title = title
  app.rebuild()
 for j in 3:
  var k = [["Ocean", "Open ocean", "Nothing but deep sea"], ["Earth", "The Earth", "Real coasts, ranges, rivers and climates"], ["World", "A generated world", "Land from plates, wind and water"]][j]
  ui.btn(d, k[1], 44 + j * 306, 176, 298, 52, func(): go.call(k[0], "The Earth" if k[0] == "Earth" else "New map"), 1 if j == 0 else 0, k[2], 19)
 ui.txt(d, "This replaces the map you are drawing. Save it first if you want to keep it.", 44, 250, 900, 30, 15, ui.MUTED)

static func files(app):
 var ui = app.ui
 var m = app.maker
 var d = app.frame("Maps", 760, 600)
 ui.txt(d, "Name", 40, 92, 90, 40, 18, ui.GOLD, true)
 var field = ui.put(d, LineEdit.new(), 130, 90, 420, 44, true)
 field.text = m.title
 field.max_length = 40
 field.add_theme_font_override("font", ui.BODY)
 field.add_theme_font_size_override("font_size", 18)
 field.text_changed.connect(func(t): m.title = t)
 var save = func():
  if m.title.strip_edges() == "" or not Paint.save(m.title, m.map()): app.toast("This name cannot be used")
  else:
   app.toast("Map saved")
   app.rebuild()
 ui.btn(d, "Save", 562, 90, 158, 44, save, 1, "A map of the same name is replaced")
 var all = Paint.list()
 var a = ui.scroll(d, 40, 152, 684, 370, maxi(1, all.size()) * 50)
 if all.is_empty(): ui.txt(a, "No maps saved yet", 0, 10, 600, 30, 17, ui.MUTED)
 for j in all.size():
  ui.btn(a, all[j].get_basename(), 0, j * 50, 660, 43, func():
   var got = Paint.open(Paint.DIR.path_join(all[j]))
   if got == null: return app.toast("This file is not a map")
   m.load_map(got.map)
   m.title = str(got.get("name", all[j].get_basename()))
   app.modal = ""
   app.rebuild(), 0, "Open this map")
 if not OS.has_feature("web"): ui.btn(d, "Show the folder", 40, 536, 220, 42, func(): DirAccess.make_dir_recursive_absolute(Paint.DIR); OS.shell_open(ProjectSettings.globalize_path(Paint.DIR)), 0, "Each file is one map. Send it to anyone, or put theirs here")
