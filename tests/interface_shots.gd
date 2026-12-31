extends SceneTree
## Pictures of the panels and of the marks on the map. OUT is the folder, SET "early" (a new game), "map" or "late" (a full scenario).
## Run with --fixed-fps 60.
var app
var out = OS.get_environment("OUT")
func _initialize(): call_deferred("run")
func snap(name, wait = 25):
	Input.warp_mouse(Vector2(1436, 600))
	for i in wait: await process_frame
	# Frames nobody sees are not drawn. Remove this if the pictures come to depend on particles.
	RenderingServer.render_loop_enabled = true
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s/%s.jpg" % [out, name], 0.9)
	RenderingServer.render_loop_enabled = false
	print("SNAP ", name, " ", Time.get_ticks_msec() / 1000)
func look(i, far):
	var g = app.g
	var v = app.sim.world.tiles[i].p
	g.auto_orbit = false
	g.zooming = false
	g.lat = asin(v.y)
	g.lon = atan2(v.x, v.z)
	g.range_now = far
	g.distance = far
	for n in 8: await process_frame
func begin():
	for n in 900:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	if app.cine: app.end_cinematic()
	app.close()
	for n in 30: await process_frame
func run():
	RenderingServer.render_loop_enabled = false
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.landscape_quality = 1
	app.g.set_quality(1)
	app.unpicked = false
	if OS.get_environment("SET") == "early":
		app.open("Setup")
		app.world_seed = 78
		app.launch()
		await begin()
		await look(app.actor.at, 6.5)
		await snap("early_gatherer")
		app.open("Knowledge")
		await snap("research")
		app.close()
		quit()
		return
	app.play_scenario("res://scenarios/lincoln.json", "sandbox", true)
	await begin()
	var sim = app.sim
	if OS.get_environment("SET") == "map":
		var paris = sim.cities.filter(func(c): return c.name == "Paris")[0]
		for i in sim.world.patch(paris.at, 8):
			sim.p.seen[i] = true
			sim.p.vision[i] = true
		app.actor = null
		app.settle = null
		app.update_map(true)
		await look(paris.at, 8.5)
		for n in 900:
			await process_frame
			if sim.world.patch(paris.at, 6).all(func(i): return app.g.laid(i)): break
		for far in [5.5, 8.5, 12.0]:
			await look(paris.at, far)
			await snap("map_%d" % far, 40 if far < 6 else 10)
		quit()
		return
	var home = sim.towns(sim.p.id)[0]
	app.focus_city(home)
	await look(home.at, 5.5)
	await snap("city_production", 60)
	app.city_tab = "Population"
	app.rebuild()
	await snap("city_people")
	app.close()
	app.settle = null
	for k in ["Settings", "Government"]:
		app.open(k)
		await snap(k.to_lower())
		app.close()
	quit()
