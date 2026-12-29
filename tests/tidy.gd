extends SceneTree
## Notices put away with a right click, a shake that ends, a scene for every disaster, and a skipped unit let go.
func _initialize(): call_deferred("run")
func right_click(at):
	for down in [true, false]:
		var e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_RIGHT
		e.pressed = down
		e.position = at
		e.global_position = at
		root.push_input(e, true)
	for n in 3: await process_frame
func notices(app): return app.hud.get_children().filter(func(c): return str(c.name).begins_with("Notice") and not c.is_queued_for_deletion())
func wait(seconds):
	var t = 0.0
	while t < seconds:
		await process_frame
		t += root.get_process_delta_time()
func run():
	root.size = Vector2i(1440, 810)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.launch()
	for n in 900:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = false
	app.camera_shake = true
	if app.cine: app.end_cinematic()
	var sim = app.sim
	var p = sim.p
	# Notices of every sort.
	p.notes = [[sim.turn, "Wildfire near home", -1], [sim.turn, "Crime is rising", -1]]
	sim.offers.append({"from": 1, "to": p.id, "kind": "Peace", "turn": sim.turn})
	app.rebuild()
	await process_frame
	var had = notices(app).size()
	assert(had >= 3, str(had))
	var spot = app.actor.at if app.actor else -1
	while notices(app).size():
		var before = notices(app).size()
		await right_click(notices(app)[0].get_global_rect().get_center())
		assert(notices(app).size() == before - 1, "a right click puts one notice away")
	app.rebuild()
	assert(notices(app).is_empty(), "and it stays away")
	assert(sim.offers.size() == 1, "the offer itself still stands")
	sim.offers.clear()
	# Skipping lets go of the unit once nobody else is waiting.
	app.focus_unit(sim.troops(p.id)[0])
	for n in 20:
		if not app.actor: break
		var u = app.actor
		app.skip_unit()
		assert(app.actor != u, "a skipped unit is no longer selected")
	assert(app.actor == null)
	await process_frame
	# Three disasters in one turn: three scenes, one after another.
	var home = sim.towns(p.id)[0].at if sim.towns(p.id) else sim.troops(p.id)[0].at
	var queue = []
	for k in ["Tornado", "Flood", "Meteorite"]:
		var ev = {"kind": k, "at": home, "city": "", "owner": -1, "sev": 1, "path": [home], "msg": k}
		queue.append(["disaster", home, k, k, "gale", k, ev])
	app.play_scenes(queue)
	for k in ["Tornado", "Flood", "Meteorite"]:
		assert(app.cine_mode == "disaster" and app.cine_kind == k, k)
		await wait(1.6)
		assert(app.g.calamity.live.size() == 1, k)
		if k != "Meteorite": app.end_cinematic()
	app.end_cinematic()
	# Played on the open map, a tornado leaves the camera still.
	app.g.calamity.play(queue[0][6] if queue else {"kind": "Tornado", "at": home, "sev": 1, "path": [home]})
	var most = 0.0
	while app.g.calamity.live.size():
		await process_frame
		most = maxf(most, app.g.shake)
	await wait(0.6)
	assert(most > 0.05)
	assert(app.g.shake == 0.0, "the shaking ends with the storm")
	app.camera_shake = false
	app.g.calamity.play({"kind": "Earthquake", "at": home, "sev": 1, "path": [home]})
	for n in 40:
		await process_frame
		var still = app.g.cam.position
		if n > 3: assert(absf(still.x) < 0.0001 or app.g.heading != 0.0, "no jolt with the setting off")
	print("PASS • notices, skipping, disaster scenes, camera shake")
	quit()
