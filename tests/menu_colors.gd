extends SceneTree
## Every menu of the top row wears its own colour, and its words can be read on it. OUT=dir also saves each as a picture; ONLY=a,b picks some.
const WANT = {"Knowledge": "Knowledge", "Culture": "Culture", "Economy": "Economy", "Religion": "Religion", "Space": "Space", "Environment": "Environment", "Chronicle": "Victory", "Diplomacy": "Diplomacy", "Government": "Government", "Legends": "Legends"}
func _initialize(): call_deferred("run")
func light(c):
	var l = [c.r, c.g, c.b].map(func(v): return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4))
	return 0.2126 * l[0] + 0.7152 * l[1] + 0.0722 * l[2]
func contrast(a, b):
	var x = light(a)
	var y = light(b)
	return (maxf(x, y) + 0.05) / (minf(x, y) + 0.05)
func run():
	root.size = Vector2i(1440, 810)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.launch()
	app.arrive()
	var out = OS.get_environment("OUT")
	var p = app.sim.p
	p.tech = app.sim.lore.order.duplicate()
	p.age = 11
	p.projects.append_array(["Moon landing", "Orbital station"])
	var bad = 0
	var only = OS.get_environment("ONLY").split(",", false)
	for k in WANT:
		if only and k not in only: continue
		if k == "Space":
			app.open_solar()
		else: app.open(k)
		await process_frame
		if app.ui.tone != WANT[k]:
			bad += 1
			print("FAIL ", k, " wears ", app.ui.tone)
		if app.ui.tone:
			var ground = Color(app.ui.TONES[app.ui.tone][1])
			for c in [app.ui.GOLD, app.ui.PALE, app.ui.TEXT, app.ui.MUTED, app.ui.SEA]:
				var got = contrast(app.ui.word(c), ground)
				if got < 3.0:
					bad += 1
					print("FAIL ", k, " words at ", snappedf(got, 0.01))
		if out:
			for i in 3: await process_frame
			root.get_texture().get_image().save_jpg(out + "/menu_" + k + ".jpg", 0.9)
		if k == "Space": app.mode = "play"
		else: app.close()
	await process_frame
	if app.ui.tone != "":
		bad += 1
		print("FAIL the map keeps a menu's colour")
	print("PASS • nine menu colours" if bad == 0 else "FAILED %d" % bad)
	app.queue_free()
	for i in 4: await process_frame
	quit(bad)
