extends SceneTree
## Watches a campaign load in small bites: the bar moves, the ruler stays on screen, the gate opens.
## With a display it also photographs the loading screen and the visual settings.
func _initialize(): call_deferred("run")
func shot(name):
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://%s.jpg" % name, 0.92)
func run():
	root.size = Vector2i(1440, 810)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.open("Settings")
	await process_frame
	app.open("Visuals")
	await process_frame
	await shot("visuals")
	app.set_visual("clouds", 1)
	app.set_visual("scale", 0.8)
	assert(app.g.clouds.amount < 1.0 and is_equal_approx(root.scaling_3d_scale, 0.8))
	app.set_visual("scale", 1.0)
	app.set_visual("clouds", 2)
	app.close()
	app.map_size = 0
	app.world_seed = 78
	app.embark()
	assert(app.mode == "loading")
	var frames = 0
	var seen = []
	var longest = 0
	var last = Time.get_ticks_msec()
	while app.mode == "loading" and not app.gate:
		await process_frame
		frames += 1
		longest = maxi(longest, Time.get_ticks_msec() - last)
		last = Time.get_ticks_msec()
		if seen.is_empty() or app.Pace.progress > seen.back(): seen.append(app.Pace.progress)
		if frames == 60: await shot("loading")
	print("frames while loading ", frames, " steps ", seen.size(), " longest ms ", longest)
	assert(frames > 10 and seen.size() > 10 and app.gate and not app.Pace.on)
	await shot("gate")
	app.gate = false
	for i in 4: await process_frame
	assert(app.mode == "zoom" and app.g.visible and app.sim.world.tiles.size() == app.cell_count())
	app.arrive()
	for i in 3: await process_frame
	await shot("arrived")
	# Each preset sets every row it owns, in a small known world and in a well explored one.
	for explored in [false, true]:
		if explored:
			for i in app.sim.world.tiles.size():
				if app.sim.world.tiles[i].p.dot(app.sim.world.tiles[app.home()].p) > 0.5:
					app.sim.p.seen[i] = true
			app.g.streaming = false
			app.g.rebuild()
			app.g.streaming = true
			assert(app.g.shown.size() > 150)
		for level in [0, 3, 1, 2]:
			var kept = app.g.shown.size()
			app.set_preset(level)
			await process_frame
			assert(app.on_preset() and app.g.quality == level and app.g.fineness == level and app.g.lush == level)
			assert(app.g.sun.shadow_enabled == (level > 1) and is_equal_approx(root.scaling_3d_scale, 0.6 if level == 0 else 1.0))
			assert(app.g.shown.size() == kept)
	app.set_visual("shadows", 0)
	assert(not app.on_preset() and not app.g.sun.shadow_enabled)
	print("loading passed")
	quit()
