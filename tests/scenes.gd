extends SceneTree
## Every disaster scene, started and played inside the real game.
func _initialize(): call_deferred("run")
func run():
	root.size = Vector2i(1280, 720)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.wonders_drawn = false
	app.wanted = [1, 6, 8]
	app.launch()
	for n in 600:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	await process_frame
	for t in app.sim.world.tiles: assert(not t.has("natural_id") or t.natural_id in [1, 6, 8])
	app.sim.p.tech.append("Fire")
	assert(app.sim.found(app.sim.units[0]) == "")
	app.calm = false
	for kind in app.sim.hazards.KINDS:
		app.dbg_strike(kind, app.sim.cities[0].at)
		assert(app.cine_mode == "disaster" or app.cine_kind == kind, kind)
		for n in 130: await process_frame
		assert(app.g.calamity.live.size() > 0, kind)
		app.end_cinematic()
		app.g.calamity.clear()
	print("PASS • all ", app.sim.hazards.KINDS.size(), " disaster scenes play in the game")
	quit()
