extends "res://tests/wonders_shots.gd"
## Photographs of disasters in full cry. KINDS=Tornado,Meteorite  TIMES=2,4  (seconds into each)
func run():
	var series = OS.get_environment("SERIES") if OS.get_environment("SERIES") else "calamity"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://" + series))
	root.size = Vector2i(int(env("W", 640)), int(env("H", 360)))
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(int(env("WORLD", 78)), 0, 1, 1, {})
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.cycle = false
	g.set_fronts(sim.skies.packed_empty())
	sim.turn = 3
	g.set_quality(2)
	g.clouds.visible = false
	var w = sim.world
	var views = []
	for kind in OS.get_environment("KINDS").split(","):
		var best = -1
		var most = -1.0
		for i in w.tiles.size():
			var t = w.tiles[i]
			if t.water or t.has("natural_id") or absf(t.p.y) > 0.8: continue
			var r = 0.001 if kind == "Meteorite" and t.kind == "Plains" and t.river < 0 and t.bio == "Grassland" else sim.hazards.risk(w, i).get(kind, 0.0)
			if kind == "Tsunami" and w.seas(t) not in [2, 3] or kind == "Wildfire" and t.bio != "Forest" or kind == "Tornado" and t.bio != "Grassland": continue
			if r > 0.0 and fmod(i * 0.618, 1.0) > most:
				most = fmod(i * 0.618, 1.0)
				best = i
		if best >= 0: views.append([kind, best])
		else: print("nowhere for ", kind)
	for e in views:
		for i in w.patch(e[1], 7):
			sim.p.seen[i] = true
			sim.p.vision[i] = true
	g.rebuild()
	g.fixed_hour = 0.7
	var rng = RandomNumberGenerator.new()
	rng.seed = 5
	for e in views:
		var lost = []
		var path = sim.hazards.mark(sim, e[0], e[1], e[1], 2, rng, lost)
		if e[0] == "Meteorite": g.reground([path[0]])
		g.focus(path[int(path.size() / 2.0)], true)
		g.range_now = env("RANGE", 3.4)
		g.distance = g.range_now
		g.tilt_override = env("TILT", 0.95)
		for n in 90:
			await process_frame
			if (g.shell.basis.inverse() * Vector3.BACK).distance_to(w.tiles[path[int(path.size() / 2.0)]].p) < 0.05: break
		g.calamity.clear()
		g.calamity.play({"kind": e[0], "at": path[0], "path": path, "sev": 2, "grade": int(env("GRADE", 1))})
		var clock = 0.0
		for stop in OS.get_environment("TIMES").split(",") if OS.get_environment("TIMES") else PackedStringArray(["2.6", "5"]):
			# Run with --fixed-fps 15: nothing needs drawing between the moments that are kept.
			RenderingServer.render_loop_enabled = false
			while clock < float(stop):
				clock += 1.0 / 15.0
				await process_frame
			RenderingServer.render_loop_enabled = true
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://%s/%s_%s.jpg" % [series, e[0] + str(int(env("GRADE", 1))), stop], 0.92)
		print(e[0], " ", e[1], " ", w.tiles[e[1]].bio, " path ", path)
	quit()
