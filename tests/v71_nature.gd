extends "res://tests/v51_shots.gd"
## Small life, nature's health and the light effects, in pictures.
## OUT=/tmp/shots SHOTS=all,wonders,country,lush,poor,dead,desert,rays,norays,panel
const Small = preload("res://src/small_life.gd")
func look(at, far, tilt, head, night = 0.0):
	var g = app.g
	g.focus(at, true)
	g.distance = far
	g.range_now = far
	g.tilt_override = tilt
	g.heading = head
	g.orbit_return = false
	g.night_override = night
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1152, 648)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await wait(5)
	RenderingServer.render_loop_enabled = false
	app.wonders_drawn = false
	app.wanted = [27, 42, 23, 38, 45, 8, 10, 55]
	await begin({"map_size": 1, "seats": [0, 1, 2, 3], "reveal": true})
	var g = app.g
	var w = app.sim.world
	g.quality = 2
	g.apply_visuals()
	app.hud.visible = false
	g.visuals.clouds = 1
	g.apply_visuals()
	app.set_process_input(false)
	app.set_process_unhandled_input(false)
	root.warp_mouse(Vector2(1150, 2))
	for n in 9000:
		if g.shown.size() >= w.tiles.size(): break
		await process_frame
	await wait(30)
	if want("panel"):
		app.hud.visible = true
		for i in w.tiles.size(): if w.tiles[i].owner == 0: w.tiles[i].life = 0.4
		app.open("Environment")
		await wait(20)
		await shot("panel")
		app.open("Visuals")
		await wait(20)
		await shot("menu")
		quit()
		return
	# Where each kind of small thing lies.
	var spots = {}
	for i in w.tiles.size():
		for e in Small.strew(g, i, []):
			if not spots.has(e[0]): spots[e[0]] = []
			spots[e[0]].append([i, e[1].origin.normalized()])
	for k in spots: print(k, " ", spots[k].size())
	for k in OS.get_environment("KINDS").split(",", false):
		var list = spots.get(k.replace("_", " "), [])
		for n in mini(list.size(), 1):
			look(list[n][0], float(OS.get_environment("FAR")) if OS.get_environment("FAR") else 1.5, 0.75, 0.4)
			g.focus_lat = asin(list[n][1].y)
			g.focus_lon = atan2(list[n][1].x, list[n][1].z)
			g.lat = asin(list[n][1].y)
			g.lon = atan2(list[n][1].x, list[n][1].z)
			await wait(700)
			var id = list[n][0]
			print(k, " ", id, " in scatter ", g.scatter.get(id, []).filter(func(e): return e[0] == k.replace("_", " ")).size(), " band ", g.wood_cache.get(id, {}).keys(), " on screen ", g.cam.unproject_position(g.shell.to_global(list[n][1] * (g.R + w.landscape(list[n][1], id)[0]))))
			for s in g.wood_cache.get(id, {}): print("  ", s, " ", g.wood_cache[id][s][0].keys().filter(func(q): return q.begins_with(k.replace("_", " "))), " marvel ", w.marvels.has(id), " heights ", g.scatter[id].filter(func(e): return e[0] == k.replace("_", " ")).map(func(e): return e[1].origin.length() - g.R), " shown ", g.cam.global_position.length() - g.R)
			await shot("k_" + k)
	var plain = range(w.tiles.size()).filter(func(i): return w.tiles[i].bio == "Savannah" and w.tiles[i].kind == "Plains" and w.tiles[i].adj.filter(func(a): return w.tiles[a].bio in ["Savannah", "Grassland", "Jungle", "Forest"]).size() >= 5)
	if plain.is_empty(): plain = range(w.tiles.size()).filter(func(i): return w.tiles[i].bio == "Savannah")
	var at = plain[plain.size() / 2]
	for e in [["lush", 1.0], ["poor", 0.5], ["dead", 0.12], ["desert", 0.12], ["healed", 0.95]]:
		if not want(e[0]): continue
		for i in w.tiles.size():
			if w.tiles[i].p.distance_to(w.tiles[at].p) > 0.5: continue
			w.tiles[i].life = e[1]
			if e[0] == "desert": for n in 3: app.sim.Nature.dry_out(app.sim, i, 0.1)
			if e[0] == "healed": app.sim.Nature.dry_out(app.sim, i, 0.9)
		app.redraw_land()
		g.show_life()
		look(at, 3.4, 0.85, 0.5)
		await wait(90)
		await shot(e[0])
	var coast = range(w.tiles.size()).filter(func(i): return not w.tiles[i].water and w.tiles[i].adj.filter(func(a): return w.tiles[a].water).size() in [2, 3] and w.tiles[i].bio in ["Forest", "Jungle", "Grassland"])
	var c = coast[coast.size() / 3]
	for e in [["rays", 1, 4.6, 1.02, PI * 0.5], ["norays", 0, 4.6, 1.02, PI * 0.5], ["day", 1, 4.6, 1.02, 0.0], ["dayoff", 0, 4.6, 1.02, 0.0], ["wood", 1, 2.4, 1.1, PI * 0.5]]:
		if not want(e[0]): continue
		g.visuals.glory = e[1]
		g.fixed_hour = e[4]
		look(c, e[2], e[3], 0.9, -1.0)
		await wait(40)
		await shot(e[0])
	quit()
