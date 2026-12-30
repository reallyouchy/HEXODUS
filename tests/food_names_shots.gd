extends SceneTree
## Pictures of the food marks and of the city names. OUT is the folder, SET "field" (a new game) or "world" (a full scenario).
var app
var out = OS.get_environment("OUT")
func _initialize(): call_deferred("run")
func snap(name):
	Input.warp_mouse(Vector2(1436, 500))
	for i in 4: await process_frame
	RenderingServer.render_loop_enabled = true
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s/%s.jpg" % [out, name], 0.88)
	RenderingServer.render_loop_enabled = false
	print("SNAP ", name, " ", Time.get_ticks_msec() / 1000)
func ready_():
	for n in 900:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.g.auto_orbit = false
	for n in 10: await process_frame
func look(i, far):
	var g = app.g
	var v = app.sim.world.tiles[i].p
	g.auto_orbit = false
	g.zooming = false
	g.lat = asin(v.y)
	g.lon = atan2(v.x, v.z)
	for k in ["range_now", "range_to", "distance", "zoom_to"]: if k in g: g.set(k, far)
	for n in 8: await process_frame
func run():
	# Frames nobody sees are not drawn. Needs --fixed-fps 60. Remove it if the pictures come to depend on particles.
	RenderingServer.render_loop_enabled = false
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.landscape_quality = 1
	app.g.set_quality(1)
	app.unpicked = false
	if OS.get_environment("SET") == "field":
		app.open("Setup")
		app.world_seed = 78
		app.launch()
		await ready_()
		app.close()
		var sim = app.sim
		var at = app.actor.at
		for i in sim.world.patch(at, 7): sim.p.seen[i] = true
		app.g.sync(true) if app.g.has_method("sync") else app.rebuild()
		app.update_map(true)
		var band = app.actor
		await look(at, 7.0)
		await snap("band")
		app.actor = null
		app.rebuild()
		await look(at, 7.0)
		await snap("nothing_in_hand")
		await look(at, 11.0)
		await snap("further_out")
		if app.atlas.has_method("food_spots"):
			app.atlas.show.yield = 2
			app.map_opts = true
			app.rebuild()
			await snap("food_always")
			app.atlas.show.yield = 1
			app.map_opts = false
		app.actor = band
		for k in ["Fire", "Stone Tools", "Shelter", "Language"]: if not sim.has(k): sim.p.tech.append(k)
		app.found()
		await process_frame
		app.actor = null
		app.focus_city(sim.towns(sim.p.id)[0])
		app.city_tab = "Production"
		app.rebuild()
		await look(at, 6.0)
		await snap("city_open")
	else:
		app.play_scenario("res://scenarios/lincoln.json", "sandbox", true)
		await ready_()
		app.close()
		if app.cine: app.end_cinematic()
		app.actor = null
		app.settle = null
		app.rebuild()
		var sim = app.sim
		print("cities ", sim.cities.size(), " seen ", sim.cities.filter(func(c): return c.at in sim.p.seen).size())
		for c in sim.cities: sim.p.seen[c.at] = true
		app.open("Map")
		await snap("world_map")
		app.close()
		for c in sim.cities:
			if c.name in ["Paris", "Delhi"]:
				for i in sim.world.patch(c.at, 9): sim.p.seen[i] = true
		app.update_map(true)
		for c in sim.cities:
			if c.name in ["Paris", "Delhi"]:
				await look(c.at, 13.0)
				# The ground is uncovered over some moments, and the cloud drifts off after it.
				var near = sim.world.patch(c.at, 7)
				for n in 1500:
					await process_frame
					if near.all(func(i): return app.g.laid(i)): break
				print("laid ", near.filter(func(i): return app.g.laid(i)).size(), " of ", near.size())
				for n in 200: await process_frame
				await look(c.at, 13.0)
				await snap("globe_" + c.name.to_lower())
				if c.name == "Paris":
					await look(c.at, 8.5)
					await snap("coast_and_sea")
	quit()
