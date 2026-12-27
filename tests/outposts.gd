extends SceneTree
## Every settlement changes its look in each of the fifteen ages, at home and on rock, ice and gas.
## SHOTS_OUT=/tmp/x.jpg KIND=ice xvfb-run -a godot --path . --script tests/outposts.gd draws all fifteen side by side.
func _initialize(): call_deferred("run")
func run():
	root.size = Vector2i(1800, 1000)
	var O = load("res://src/outposts.gd")
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.launch()
	for n in 3000:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	var scape = app.g.scape
	var bad = 0
	for kind in ["rock", "ice", "gas"]:
		var seen = {}
		for age in 15:
			var parts = O.plan(scape, age, kind, 6, 5).map(func(e): return e[0])
			parts.sort()
			if parts.size() < 15:
				bad += 1
				print("FAIL ", kind, " ", age, ": only ", parts.size(), " buildings")
			if seen.has(str(parts)):
				bad += 1
				print("FAIL ", kind, " looks the same in ages ", age, " and ", seen[str(parts)])
			seen[str(parts)] = age
	# At home the houses and the landmark change with every age too.
	for age in 15:
		if not scape.meshes.has("Mark_%d_0" % age) or not scape.meshes.keys().any(func(k): return k.begins_with("Home_%d_" % age)):
			bad += 1
			print("FAIL no houses of age ", age)
	print("PASS outposts" if bad == 0 else "FAILED %d" % bad)
	if OS.get_environment("SHOTS_OUT"):
		var kind = OS.get_environment("KIND")
		var stage = SubViewport.new()
		stage.size = Vector2i(1800, 1000)
		stage.own_world_3d = true
		stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(stage)
		var sun = DirectionalLight3D.new()
		stage.add_child(sun)
		sun.rotation = Vector3(-0.8, -0.7, 0)
		var air = WorldEnvironment.new()
		air.environment = Environment.new()
		air.environment.background_mode = Environment.BG_COLOR
		air.environment.background_color = Color("39434d")
		air.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		air.environment.ambient_light_color = Color("c8d2e4")
		air.environment.ambient_light_energy = 0.5
		stage.add_child(air)
		var cam = Camera3D.new()
		stage.add_child(cam)
		for age in 15:
			var hub = Node3D.new()
			stage.add_child(hub)
			hub.position = Vector3((age % 5 - 2) * 0.95, 0, (int(age / 5.0) - 1) * 1.0)
			O.raise(scape, hub, age, kind, Color("3f7fd0"), 7, 5 + age)
			if kind == "gas": O.afloat(hub, age)
			else: if kind == "rock": O.roof(hub, 0.3, age)
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 2.5
		cam.position = Vector3(0, 4, 4.6)
		cam.look_at(Vector3(0, 0.03, 0))
		for n in 6: await process_frame
		await RenderingServer.frame_post_draw
		stage.get_texture().get_image().save_jpg(OS.get_environment("SHOTS_OUT"), 0.92)
		print("DONE")
	quit(bad)
