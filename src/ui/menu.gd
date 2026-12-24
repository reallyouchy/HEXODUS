extends RefCounted

static func settings(app):
 var ui = app.ui
 var play = app.mode == "play"
 var d = app.frame("Game menu" if play else "Settings", 680, 700)
 var opts = ["Sound", "Day and night", "Weather", "First turns guide", "Reduce motion", "Quick moves"]
 var vals = [not app.muted, app.g.cycle, app.weather_on, app.guided, app.calm, app.quick]
 for i in opts.size():
  ui.btn(d, opts[i] + "   ·   " + ("On" if vals[i] else "Off"), 48 + (i % 2) * 296, 92 + 52 * int(i / 2), 288, 44, app.toggle.bind(i), 3 if vals[i] else 0, ["", "", "", "", "Skip cinematics and steady the camera", "Units travel and fight at once, with no animation"][i], 16)
 ui.btn(d, "Graphics   ·   " + (["Low", "Medium", "High", "Ultra"][app.landscape_quality] if app.on_preset() else "Custom"), 48, 248, 190, 44, app.cycle_quality, 2, "Next preset: detail, plants, shadows, sharpness and effects", 16)
 ui.btn(d, "Advanced visuals", 246, 248, 188, 44, app.open.bind("Visuals"), 2, "Shadows, ground detail, plants, clouds, sharpness, light and colour", 16)
 ui.btn(d, "Camera shake   ·   " + ("On" if app.camera_shake else "Off"), 442, 248, 190, 44, app.toggle.bind(6), 3 if app.camera_shake else 0, "Whether quakes, storms and explosions shake the view", 16)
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

## Every visual setting on its own row. "Auto" follows the preset at the top.
static func visuals(app):
 var ui = app.ui
 var d = app.frame("Advanced visuals", 860, 726)
 var v = app.g.visuals
 var auto = ["Low", "Medium", "High", "Ultra"]
 var rows = [
  ["Unit size", "units", ["Small", "Standard", "Large"], [0, 1, 2], "How large units stand beside buildings and trees"],
  ["Scenery", "scenery", ["Less", "Standard", "Extra"], [0, 1, 2], "Trees, plants, rocks, resources and ground texture. Less shows half as many, Extra half as many again"],
  ["Render distance", "view", ["Auto", "Near", "Medium", "Far", "Whole"], [-1, 0, 1, 2, 3], "How far woods, towns, herds, fine ground and shadows are drawn. Nearer is much faster on large or late maps"],
  ["Shadows", "shadows", ["Off", "Soft", "High", "Ultra"], [0, 1, 2, 3], "Ultra keeps shadows crisp from the grass to the horizon"],
  ["Ground detail", "ground", auto, [0, 1, 2, 3], "How finely the land is cut close to the camera. Ultra doubles it again underfoot"],
  ["Trees and plants", "plants", auto, [0, 1, 2, 3], "How thickly woods and meadows grow"],
  ["Clouds", "clouds", ["Off", "Few", "Normal", "Heavy"], [0, 1, 2, 3], "Fair weather cloud. Storms always show"],
  ["Smooth edges", "aa", ["Off", "2x", "4x", "8x"], [0, 1, 2, 3], "Multisample anti-aliasing"],
  ["Sharpness", "scale", ["60%", "80%", "100%", "125%", "150%"], [0.6, 0.8, 1.0, 1.25, 1.5], "Resolution of the 3D view. Lower is much faster, higher is crisper"],
  ["Rulers", "rulers", auto, [0, 1, 2, 3], "How finely rulers and their halls are drawn: sharpness, smooth edges, shadows, moving cloth and drifting motes"],
  ["Ruler lens", "lens", ["Sharp", "Soft", "Portrait"], [0, 1, 2], "How far the hall behind a ruler falls out of focus. Sharp is fastest"],
  ["Bloom", "bloom", ["Off", "On"], [0, 1], "Glow around bright light, lava and city lamps"],
  ["Brightness", "light", ["Dim", "Low", "Normal", "Bright", "Vivid"], [0.8, 0.9, 1.0, 1.12, 1.25], ""],
  ["Contrast", "contrast", ["Flat", "Soft", "Normal", "Strong"], [0.86, 0.93, 1.0, 1.08], ""],
  ["Colour", "colour", ["Muted", "Soft", "Normal", "Rich"], [0.7, 0.86, 1.0, 1.15], ""],
  ["Frame limit", "fps", ["None", "30", "60", "120"], [0, 30, 60, 120], "A limit keeps laptops cool and quiet"]]
 ui.txt(d, "Preset", 44, 90, 190, 30, 17, ui.GOLD, true)
 if not app.on_preset(): ui.txt(d, "Custom", 710, 94, 110, 26, 15, ui.MUTED)
 for j in 4: ui.btn(d, ["Low", "Medium", "High", "Ultra"][j], 240 + j * 116, 86, 110, 38, app.set_preset.bind(j), 3 if app.landscape_quality == j and app.on_preset() else 0, "Sets the rows from shadows to bloom", 16)
 var y = 136
 for row in rows:
  ui.txt(d, row[0], 44, y + 2, 190, 28, 16, ui.PALE, true)
  for j in row[2].size():
   var on = absf(float(v[row[1]]) - float(row[3][j])) < 0.01
   ui.btn(d, row[2][j], 240 + j * 116, y, 110, 28, app.set_visual.bind(row[1], row[3][j]), 3 if on else 0, row[4], 15)
  y += 32
 ui.btn(d, "Back", 240, 662, 342, 46, app.open.bind("Settings"), 1, "", 18, true)

static func report(app):
 var d = app.frame("Report   /   Last 50 log lines", 1100, 680)
 var box = app.ui.put(d, TextEdit.new(), 24, 86, 1052, 570, true)
 box.editable = false
 box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
 box.text = app.get_node("/root/Log").recent()
 box.set_caret_line(box.get_line_count() - 1)
