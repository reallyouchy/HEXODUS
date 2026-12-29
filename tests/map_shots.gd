extends SceneTree
## The minimap, small and large, and the replay at the end of a game.
func _initialize(): call_deferred("run")
func shot(n):
	for k in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://maps_%s.jpg" % n, 0.92)
func run():
	root.size = Vector2i(1440, 810)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.launch()
	for n in 600:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	for i in app.sim.world.tiles.size(): app.sim.p.seen[i] = true
	app.atlas.smooth_minimap()
	app.rebuild()
	await shot("small")
	# Peoples spread out from their first tiles.
	var sim = app.sim
	sim.history = []
	var lands = sim.players.map(func(f): return [sim.troops(f.id)[0].at] if sim.troops(f.id) else [0])
	for k in 30:
		for f in sim.players.size():
			for i in sim.world.patch(lands[f][0], k / 4): if sim.world.tiles[i].owner < 0 and not sim.world.tiles[i].water: sim.world.tiles[i].owner = f
		sim.turn += 1
		sim.record()
	app.dbg_lose(false)
	for k in 200:
		await process_frame
		if app.cine: app.end_cinematic()
		if app.modal == "Victory": break
	for c in app.find_children("*", "Control", true, false): if c.get_script() == app.Replay:
		c.playing = false
		c.frame = 28.0
	await shot("replay")
	quit()
