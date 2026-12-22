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
	assert(app.mode == "zoom" and app.g.visible and app.sim.world.tiles.size() == 1212)
	app.arrive()
	for i in 3: await process_frame
	await shot("arrived")
	print("loading passed")
	quit()
