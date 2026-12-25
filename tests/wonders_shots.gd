extends SceneTree
## Close photographs of the natural wonders, laying only the country around each one.
## VIEWS=8,9 (natural ids, or a kind: Mountains, Hills, River) WORLD, RANGE, TILT, HEAD, HOUR, SERIES, EARTH, NTH
func _initialize(): call_deferred("run")
func env(k, d): return float(OS.get_environment(k)) if OS.get_environment(k) else d
func run():
	var series = OS.get_environment("SERIES") if OS.get_environment("SERIES") else "wonders"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://" + series))
	root.size = Vector2i(int(env("W", 800)), int(env("H", 450)))
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = preload("res://src/simulation.gd").new()
	var map = {"type": "terra"} if OS.get_environment("EARTH") else {}
	if OS.get_environment("FREQ"): map.freq = int(env("FREQ", 11))
	if OS.get_environment("DEPTH"): map.depth = int(env("DEPTH", 5))
	sim.setup(int(env("WORLD", 78)), 0, 1, 1, {"map": map, "minors": int(env("MINORS", 0))})
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.cycle = false
	g.set_fronts(sim.skies.packed_empty())
	sim.turn = int(env("TURN", 3))
	g.set_quality(int(env("QUALITY", 2)))
	g.clouds.amount = 0.0
	g.clouds.visible = false
	var cells = sim.world.tiles
	var views = []
	for k in OS.get_environment("VIEWS").split(","):
		if k.is_valid_int():
			for i in sim.world.naturals: if cells[i].natural_id == int(k): views.append([cells[i].natural.replace(" ", "_"), i])
		elif k in ["State", "Camp"]:
			var held = sim.posts.filter(func(q): return q.type == ("Envoy" if k == "State" else "Warden"))
			if held: views.append([k, held[int(env("NTH", 0)) % held.size()].at])
		else:
			var list = range(cells.size()).filter(func(i): return (cells[i].get(k.to_lower(), false) and cells[i].get("natural_id", -1) < 0 if k in ["Falls", "Rapids"] else cells[i].river >= 0 and cells[i].flow < 2.0 and cells[i].kind == "Hills" and cells[i].bio in ["Savannah", "Grassland", "Steppe"] and cells[cells[i].river].kind == "Plains" if k == "Spring" else cells[i].kind == "Plains" and cells[i].get("navigable", false) if k == "River" else cells[i].has("amazon") and cells[i].get("outlet", "") == "Delta" if k == "Mouth" else cells[i].kind == "Mountains" and sim.world.seas(cells[i]) > 1 if k == "Shoremount" else (cells[i].kind == k or cells[i].bio == k and (cells[i].water or cells[i].kind == "Plains" or k == "Ice")) and not cells[i].has("natural_id")) and absf(cells[i].p.y) < env("LAT", 0.75) and (k != "Plains" or cells[i].bio == "Grassland"))
			if list: views.append([k, list[int(env("NTH", 0)) * 13 % list.size()]])
	sim.p.seen.clear()
	sim.p.vision.clear()
	for e in views:
		for i in sim.world.patch(e[1], 7):
			sim.p.seen[i] = true
			sim.p.vision[i] = true
	if OS.get_environment("TURN"): sim.turn = int(env("TURN", 1))
	var t0 = Time.get_ticks_msec()
	g.rebuild()
	print("build ms ", Time.get_ticks_msec() - t0)
	g.fixed_hour = env("HOUR", 0.7)
	for e in views:
		# PART looks at another tile of the same wonder.
		var part = sim.world.Landmarks.table(sim.world, e[1]) if cells[e[1]].has("natural_id") and cells[e[1]].natural_id > 0 and e[0] != "Mouth" else [e[1]]
		var aim = part[mini(int(env("PART", 0)), part.size() - 1)]
		var source = aim
		if e[0] in ["Falls", "Rapids", "Spring"]: aim = cells[aim].river
		g.focus(aim, true)
		g.range_now = env("RANGE", 2.6)
		g.distance = g.range_now
		g.tilt_override = env("TILT", 0.95)
		g.heading = env("HEAD", 0.0)
		if OS.get_environment("FRONT") and sim.world.Landmarks.REACH.has(cells[e[1]].get("natural_id", -1)):
			var look = g.pose(cells[e[1]].p).inverse() * sim.world.facet(e[1], cells[e[1]].natural_id)[0]
			g.heading = atan2(look.x, look.z) + env("HEAD", 0.0)
		if e[0] in ["Falls", "Rapids", "Spring"]:
			# From downstream, looking up at it.
			var down = g.pose(cells[aim].p).inverse() * (cells[aim].p - cells[source].p)
			g.heading = atan2(down.x, down.z) + env("HEAD", 0.0)
			print(e[0], " drop ", cells[source].bed - sim.world.channel_floor(cells[aim]), " of ", cells.filter(func(o): return o.get(e[0].to_lower(), false)).size())
		for n in 90:
			await process_frame
			if (g.shell.basis.inverse() * Vector3.BACK).distance_to(cells[aim].p) < 0.25: break
		var until = Time.get_ticks_msec() + int(1000 * env("SECS", 40))
		# Done once a whole pass finds nothing left to cut more finely.
		if OS.get_environment("LIVE"):
			# As a player sees it: only what the game itself has cut after so many frames.
			var from = Time.get_ticks_msec()
			for n in int(env("LIVE", 30)): await process_frame
			print("live ms ", Time.get_ticks_msec() - from, " fine ", g.fine_grade.size())
			until = 0
		while Time.get_ticks_msec() < until:
			g.refine(400000)
			if g.fine_job == null:
				g.refine(1)
				if g.fine_job == null: break
		for n in 4:
			await process_frame
			if g.wood_job: g.woods_step(0)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("user://%s/%s.jpg" % [series, e[0]], 0.92)
		print(e[0], " ", e[1], " ", cells[e[1]].bio, "  cut ", g.fine_grade.get(e[1], 0), " of ", g.fine_grade.size(), "  ", Time.get_ticks_msec() - t0)
	quit()
