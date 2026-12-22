extends RefCounted

static func settings(app):
 var ui = app.ui
 var play = app.mode == "play"
 var d = app.frame("Game menu" if play else "Settings", 680, 700)
 var opts = ["Sound", "Day and night", "Weather", "First turns guide", "Reduce motion", "Quick moves"]
 var vals = [not app.muted, app.g.cycle, app.weather_on, app.guided, app.calm, app.quick]
 for i in opts.size():
  ui.btn(d, opts[i] + "   ·   " + ("On" if vals[i] else "Off"), 48 + (i % 2) * 296, 92 + 52 * int(i / 2), 288, 44, app.toggle.bind(i), 3 if vals[i] else 0, ["", "", "", "", "Skip cinematics and steady the camera", "Units travel and fight at once, with no animation"][i], 16)
 ui.btn(d, "Landscape   ·   " + ["Low", "Medium", "High", "Ultra"][app.landscape_quality], 48, 248, 584, 44, app.cycle_quality, 2, "Cycle detail, foliage, shadows and effects. Rebuilds the current terrain.", 16)
 var levels = [0.0, 0.25, 0.5, 0.75, 1.0]
 var y = 302
 for row in [["Music", "vol_music"], ["Effects", "vol_fx"], ["Ambience", "vol_amb"]]:
  ui.txt(d, row[0], 52, y + 8, 140, 28, 17, ui.GOLD, true)
  for j in levels.size():
   var cur = absf(app.get(row[1]) - levels[j]) < 0.01
   ui.btn(d, "%d%%" % int(levels[j] * 100), 200 + j * 88, y, 80, 34, app.set_volume.bind(row[1], levels[j]), 3 if cur else 0, "", 15)
  y += 40
 if play:
  ui.btn(d, "Report", 344, 610, 288, 52, app.open.bind("Report"))
  ui.btn(d, "Save game", 48, 424, 288, 44, app.open.bind("Saves"))
  ui.btn(d, "Load game", 344, 424, 288, 44, app.open.bind("Saves"))
  ui.btn(d, "Encyclopedia", 48, 478, 288, 44, app.open.bind("Field Guide"))
  ui.btn(d, "Save and leave", 344, 478, 288, 44, app.leave_game)
  ui.txt(d, "World seed   /   " + str(app.sim.world.world_seed), 51, 530, 578, 26, 16, ui.MUTED, false, 1)
  ui.btn(d, "Photo mode   ·   P", 48, 560, 288, 40, func(): app.close(); app.set_photo(true), 2, "P to exit, Q/E rotate, R/F tilt, T time, G grid", 16)
  ui.btn(d, "Debug mode   ·   " + ("On" if app.debug_on else "Off"), 344, 560, 288, 40, func(): app.debug_on = not app.debug_on; app.close(), 3 if app.debug_on else 0, "Testing tools   ·   F12", 16)
 else:
  ui.txt(d, "HEXODUS     /     " + str(ProjectSettings.get_setting("application/config/version", "")), 50, 440, 580, 46, 24, ui.GOLD, true, 1)
  ui.txt(d, "Built with Godot and Blender", 50, 492, 580, 35, 17, ui.MUTED, false, 1)
 ui.btn(d, "Return", 48, 610, 288 if play else 584, 52, app.close, 1, "", 20, true)

static func report(app):
 var d = app.frame("Report   /   Last 50 log lines", 1100, 680)
 var box = app.ui.put(d, TextEdit.new(), 24, 86, 1052, 570, true)
 box.editable = false
 box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
 box.text = app.get_node("/root/Log").recent()
 box.set_caret_line(box.get_line_count() - 1)
