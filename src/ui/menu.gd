extends RefCounted

static func settings(app):
 var ui = app.ui
 var play = app.mode == "play"
 var d = app.frame("Game menu" if play else "Settings", 760, 690)
 var on = func(v): return "   ·   " + ("On" if v else "Off")
 var flip = func(name, v, i, x, y, w, tip = ""): ui.btn(d, name + on.call(v), x, y, w, 42, app.toggle.bind(i), 3 if v else 0, tip, 15)
 var head = func(name, y):
  ui.txt(d, name, 48, y, 300, 26, 15, ui.GOLD, true)
  ui.rule(d, 48, y + 28, 664)
 # Four columns, then three, then four again, each row on its own line.
 head.call("Play", 80)
 flip.call("Turn guide", app.guided, 3, 48, 116, 160, "Advice through the first turns")
 flip.call("Quick turns", app.quick_turns, 8, 216, 116, 160, "The others move and fight at once while you wait. Your own moves and fights are still shown")
 flip.call("Quick moves", app.quick, 5, 384, 116, 160, "Units arrive at once, with no walk to watch")
 flip.call("Quick combat", app.quick_fight, 7, 552, 116, 160, "Fights are settled at once, and attacks on you are not shown one by one")
 ui.btn(d, "Select next unit automatically" + on.call(app.auto_next), 48, 164, 250, 42, app.toggle.bind(9), 3 if app.auto_next else 0, "When a unit has moved, been skipped or been given orders, the next one with moves left is taken in hand. The same for craft in space", 13)
 ui.btn(d, "Reduce motion" + on.call(app.calm), 306, 164, 150, 42, app.toggle.bind(4), 3 if app.calm else 0, "Skip cinematics and steady the camera", 13)
 ui.btn(d, "Camera shake" + on.call(app.camera_shake), 464, 164, 146, 42, app.toggle.bind(6), 3 if app.camera_shake else 0, "Whether quakes, storms and explosions shake the view", 13)
 ui.btn(d, "Controls", 618, 164, 94, 42, app.open.bind("Controls"), 0, "Mouse buttons and keys", 15)
 head.call("Picture", 214)
 flip.call("Day and night", app.g.cycle, 1, 48, 250, 160)
 flip.call("Weather", app.weather_on, 2, 216, 250, 160)
 ui.btn(d, "Graphics   ·   " + (["Low", "Medium", "High", "Ultra"][app.landscape_quality] if app.on_preset() else "Custom"), 384, 250, 160, 42, app.cycle_quality, 0, "Next preset: detail, plants, shadows, sharpness and effects", 14)
 ui.btn(d, "Advanced visuals", 552, 250, 160, 42, app.open.bind("Visuals"), 0, "Shadows, ground detail, plants, clouds, sharpness, light and colour", 14)
 head.call("Sound", 300)
 ui.btn(d, "Sound" + on.call(not app.muted), 552, 296, 160, 28, app.toggle.bind(0), 3 if not app.muted else 0, "", 14)
 var y = 338
 for row in [["Music", "vol_music"], ["Effects", "vol_fx"], ["Ambience", "vol_amb"]]:
  ui.txt(d, row[0], 48, y + 1, 130, 28, 17, ui.PALE)
  ui.slider(d, 180, y, 532, 0.0, 1.0, 0.01, app.get(row[1]), app.hear_volume.bind(row[1]), app.set_volume.bind(row[1]))
  y += 36
 ui.rule(d, 48, 454, 664)
 var version = "HEXODUS     /     " + str(ProjectSettings.get_setting("application/config/version", ""))
 if play:
  ui.btn(d, "Save game", 48, 468, 214, 44, app.open.bind("Saves"))
  ui.btn(d, "Load game", 273, 468, 214, 44, app.open.bind("Saves"))
  ui.btn(d, "Report", 498, 468, 214, 44, app.open.bind("Report"))
  ui.btn(d, "Encyclopedia", 48, 520, 664, 44, app.open.bind("Field Guide"), 0, "Every rule, unit, place and people")
  ui.txt(d, version + "   ·   World seed   " + str(app.sim.world.world_seed), 48, 572, 664, 24, 14, ui.MUTED, false, 1)
  ui.btn(d, "Return", 48, 612, 326, 52, app.close, 1, "", 20, true)
  ui.btn(d, "Save and leave", 386, 612, 326, 52, app.leave_game)
 else:
  ui.btn(d, "Encyclopedia", 48, 468, 664, 44, app.open.bind("Field Guide"), 0, "Every rule, unit, place and people")
  ui.txt(d, version, 48, 524, 664, 40, 24, ui.GOLD, true, 1)
  ui.txt(d, "Built with Godot and Blender", 48, 566, 664, 28, 16, ui.MUTED, false, 1)
  ui.btn(d, "Return", 48, 612, 664, 52, app.close, 1, "", 20, true)

## Every visual setting, the world on the left and the picture on the right. "Auto" follows the preset at the top.
static func visuals(app):
 var ui = app.ui
 var d = app.frame("Advanced visuals", 1240, 704)
 var v = app.g.visuals
 var auto = ["Low", "Medium", "High", "Ultra"]
 var columns = [["World", [
  ["Scenery", "scenery", ["Less", "Standard", "Extra"], [0, 1, 2], "Trees, plants, rocks, resources and ground texture. Less shows half as many, Extra half as many again"],
  ["Trees and plants", "plants", auto, [0, 1, 2, 3], "How thickly woods and meadows grow"],
  ["Ground detail", "ground", auto, [0, 1, 2, 3], "How finely the land is cut close to the camera. Ultra doubles it again underfoot"],
  ["Render distance", "view", ["Auto", "Near", "Mid", "Far", "Whole"], [-1, 0, 1, 2, 3], "How far woods, towns, herds, fine ground and shadows are drawn. Nearer is much faster on large or late maps"],
  ["Shadows", "shadows", ["Off", "Soft", "High", "Ultra"], [0, 1, 2, 3], "Ultra keeps shadows crisp from the grass to the horizon"],
  ["Clouds", "clouds", ["Off", "Few", "Normal", "Heavy"], [0, 1, 2, 3], "Fair weather cloud. Storms always show"],
  ["Zoom distance", "zoom", ["Near", "Standard", "Far", "Farthest"], [0, 1, 2, 3], "Zoom render distance: how far you can zoom out before woods, towns, herds, units and icons grow simple and disappear. Farther asks more of the computer"],
  ["Unit size", "units", ["Tiny", "Small", "Medium", "Large"], [0, 1, 2, 3], "How large units and wild animals stand beside buildings and trees"],
  ["Rulers", "rulers", auto, [0, 1, 2, 3], "How finely rulers and their halls are drawn: sharpness, smooth edges, shadows, moving cloth and drifting motes"],
  ["Living cards", "cards", ["Still", "On hover", "Always"], [0, 1, 2], "Great people move on their cards. Reduce motion keeps them still"]]],
 ["Picture", [
  ["Sharpness", "scale", [0.6, 1.5], [], "Resolution of the 3D view. Lower is much faster, higher is crisper"],
  ["Brightness", "light", [0.8, 1.25], [], ""],
  ["Contrast", "contrast", [0.8, 1.2], [], ""],
  ["Colour", "colour", [0.6, 1.3], [], ""],
  ["Smooth edges", "aa", ["Off", "2x", "4x", "8x"], [0, 1, 2, 3], "Multisample anti-aliasing"],
  ["Bloom", "bloom", ["Off", "On"], [0, 1], "Glow around bright light, lava and city lamps"],
  ["Light effects", "glory", ["Auto", "Off", "On"], [-1, 0, 1], "Sunbeams through cloud and trees, bright cloud edges, a path of sunlight on the sea and light playing over shallow water. Auto turns them on from High"],
  ["Ruler lens", "lens", ["Sharp", "Soft", "Portrait"], [0, 1, 2], "How far the hall behind a ruler falls out of focus. Sharp is fastest"],
  ["Frame limit", "fps", ["None", "30", "60", "120"], [0, 30, 60, 120], "A limit keeps laptops cool and quiet"]]]]
 ui.txt(d, "Preset", 44, 96, 120, 34, 18, ui.GOLD, true)
 for j in 4: ui.btn(d, auto[j], 190 + j * 150, 92, 144, 42, app.set_preset.bind(j), 3 if app.landscape_quality == j and app.on_preset() else 0, "Sets everything from shadows to bloom", 17)
 if not app.on_preset(): ui.txt(d, "Custom settings", 800, 98, 390, 30, 16, ui.MUTED, false, 2)
 for c in 2:
  var x = 44 + c * 594
  ui.txt(d, columns[c][0], x, 150, 300, 28, 17, ui.GOLD, true)
  ui.rule(d, x, 180, 558)
  var y = 192
  for row in columns[c][1]:
   ui.txt(d, row[0], x, y + 3, 146, 28, 16, ui.PALE).tooltip_text = row[4]
   if row[3].is_empty(): ui.slider(d, x + 146, y + 2, 412, row[2][0], row[2][1], 0.01 if row[1] != "scale" else 0.05, float(v[row[1]]), Callable(), func(n): app.set_visual(row[1], n), row[4])
   else:
    var w = 412.0 / row[2].size()
    for j in row[2].size():
     var on = absf(float(v[row[1]]) - float(row[3][j])) < 0.01
     ui.btn(d, row[2][j], x + 146 + j * w, y, w - 4, 34, app.set_visual.bind(row[1], row[3][j]), 3 if on else 0, row[4], 15)
   y += 44
 ui.btn(d, "Back", 449, 640, 342, 48, app.open.bind("Settings"), 1, "", 18, true)

## Mouse and keys, each with what it does. A click on a key waits for a new one.
static func controls(app):
 var ui = app.ui
 var C = app.Controls
 var d = app.frame("Controls", 900, 664)
 ui.txt(d, "Mouse", 44, 84, 200, 28, 17, ui.GOLD, true)
 ui.rule(d, 44, 114, 812)
 var other = "Right" if C.order == "Left" else "Left"
 var rows = [["Give orders", "Sends the unit in hand, attacks and hunts", ["Left", "Right"], "order"], ["Turn and tilt the camera", "Hold and drag", ["Middle", "Right"], "turn"]]
 for j in rows.size():
  var y = 124 + j * 46
  ui.txt(d, rows[j][0], 44, y + 4, 260, 30, 17, ui.PALE)
  ui.txt(d, rows[j][1], 300, y + 6, 300, 26, 14, ui.MUTED)
  for k in 2:
   var v = rows[j][2][k]
   ui.btn(d, v + (" click" if j == 0 else " button"), 604 + k * 128, y, 124, 38, app.set_control.bind(rows[j][3], v), 3 if (C.order if j == 0 else C.turn) == v else 0, "", 15)
 ui.txt(d, "The %s button looks at a tile without giving an order%s. Drag with the left button to move the map, and turn the wheel to zoom." % [other.to_lower(), "" if other == "Right" else ", unless something to attack stands there"], 44, 216, 812, 26, 14, ui.TEXT)
 ui.txt(d, "Keys", 44, 254, 200, 28, 17, ui.GOLD, true)
 ui.rule(d, 44, 284, 812)
 for j in C.KEYS.size():
  var k = C.KEYS[j]
  var x = 44 + (j % 2) * 416
  var y = 296 + int(j / 2) * 50
  ui.txt(d, k[1], x, y + 5, 220, 30, 16, ui.PALE)
  var waits = C.asking == k[0]
  ui.btn(d, "Press a key" if waits else C.name_of(k[0]), x + 226, y, 170, 40, func(): C.asking = "" if waits else k[0]; app.rebuild(), 3 if waits else 0, k[3] if k[3] else "Click, then press the new key", 16)
 ui.txt(d, "A key can do one thing. Give it to another action and the two trade places. Esc closes windows and puts a unit down.", 44, 552, 812, 26, 14, ui.MUTED)
 ui.btn(d, "Reset to defaults", 44, 592, 260, 48, func(): C.reset(); app.save_settings(); app.rebuild(), 0, "Orders on the left button, and every key as it was", 17)
 ui.btn(d, "Back", 596, 592, 260, 48, func(): C.asking = ""; app.open("Menu" if app.mode == "play" else "Settings"), 1, "", 18, true)

static func report(app):
 var d = app.frame("Report   /   Last 50 log lines", 1100, 680)
 var box = app.ui.put(d, TextEdit.new(), 24, 86, 1052, 570, true)
 box.editable = false
 box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
 box.text = app.get_node("/root/Log").recent()
 box.set_caret_line(box.get_line_count() - 1)
