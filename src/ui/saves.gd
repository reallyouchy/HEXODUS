extends RefCounted
## The shelf of saved games: every one there is, the newest first, and a line to name a new one while a game is on.
static var sure = ""
static var at = 0

static func when(unix):
 var zone = Time.get_time_zone_from_system().get("bias", 0) * 60
 var now = Time.get_datetime_dict_from_system()
 var d = Time.get_datetime_dict_from_unix_time(unix + zone)
 var clock = "%d:%02d %s" % [(d.hour + 11) % 12 + 1, d.minute, "AM" if d.hour < 12 else "PM"]
 var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
 if d.day == now.day and d.month == now.month and d.year == now.year: return "Today, " + clock
 return "%s %d, %d, %s" % [months[d.month - 1], d.day, d.year, clock]

static func show(app):
 var ui = app.ui
 var Saves = app.sim.Saves
 var playing = app.mode == "play"
 var list = Saves.all()
 var d = app.frame("Save and load" if playing else "Load game", 900, 660)
 var top = 88
 if playing:
  ui.txt(d, "Save this game", 40, 92, 180, 34, 18, ui.GOLD, true)
  var line = ui.put(d, LineEdit.new(), 214, 90, 452, 40, true)
  line.placeholder_text = "A name, if you like"
  line.max_length = 40
  line.add_theme_font_override("font", ui.BODY)
  line.add_theme_font_size_override("font_size", 17)
  var keep = func(_t = ""): app.keep_save(line.text.strip_edges())
  line.text_submitted.connect(keep)
  ui.btn(d, "Save", 680, 90, 180, 40, keep, 1, "Makes a new save. Older ones stay", 18, true)
  ui.rule(d, 40, 142, 820)
  top = 152
 if list.is_empty():
  ui.txt(d, "No saved games yet", 40, 300, 820, 40, 22, ui.MUTED, true, 1)
  return
 var a = ui.scroll(d, 32, top, 836, 640 - top, list.size() * 80 + 4)
 var mine = app.sim.options.get("campaign", "") if playing else ""
 for j in list.size():
  var slot = list[j][0]
  var i = list[j][1]
  var row = app.sim.CIVS[clampi(i.civ, 0, app.sim.CIVS.size() - 1)]
  var b = ui.panel(a, 4, j * 80, 808, 74, ui.BLUE, ui.GOLD if mine and i.id == mine else ui.LINE, 4, false)
  ui.icon(b, "../civilizations/" + row[6], 12, 13, 48, Color(row[7]).lightened(0.25))
  ui.fit(ui.txt(b, i.name if i.name else row[0], 76, 8, 420, 32, 20, ui.PALE, true), 420)
  var kind = "Autosave" if not Saves.by_hand(slot) else "Saved by you"
  ui.txt(b, ("%s   ·   " % row[0] if i.name else "") + "Turn %d   ·   %s Age   ·   %s%s" % [i.turn, app.sim.AGES[clampi(i.age, 0, app.sim.AGES.size() - 1)], i.length + "   ·   " if i.get("length", "") else "", kind], 76, 40, 440, 24, 14, ui.TEXT)
  ui.txt(b, when(i.when), 440, 10, 150, 24, 13, ui.MUTED, false, 2)
  ui.btn(b, "Load", 604, 17, 96, 40, app.load_slot.bind(slot), 1, "The game you are in keeps its last autosave" if playing else "", 17)
  var drop = func():
   at = a.get_parent().scroll_vertical
   if sure == slot:
    Saves.forget(slot)
    sure = ""
   else: sure = slot
   app.rebuild()
  ui.btn(b, "Sure?" if sure == slot else "Delete", 708, 17, 88, 40, drop, 4 if sure == slot else 0, "Removes this save for good" if sure == slot else "", 15)
 var sc = a.get_parent()
 (func(): if is_instance_valid(sc): sc.scroll_vertical = at).call_deferred()
