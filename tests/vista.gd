extends SceneTree
## Photographs of chosen country for judging the look of the land.
## EARTH=1 uses the map of the Earth, where a view may also be a place, as latitude_longitude.
## VIEWS=River,Coast,... RANGE, TILT, HOUR (radians, 0 is noon), QUALITY, WORLD, TURN, NIGHT, FOG=1 (only what one camp has seen).
func _initialize(): call_deferred("run")
func env(k, d): return float(OS.get_environment(k)) if OS.get_environment(k) else d
func run():
	var name = OS.get_environment("SERIES") if OS.get_environment("SERIES") else "vista"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://" + name))
	root.size = Vector2i(int(env("W", 960)), int(env("H", 540)))
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = preload("res://src/simulation.gd").new()
	if OS.get_environment("EARTH"): sim.setup(int(env("WORLD", 78)), 0, 1, 1, {"map": {"type": "terra"}})
	else: sim.setup(int(env("WORLD", 78)), 0, 1)
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.cycle = false
	g.set_fronts(sim.skies.packed_empty())
	sim.turn = int(env("TURN", 3))
	sim.p.tech.append("Fire")
	sim.found(sim.units[0])
	g.set_quality(int(env("QUALITY", 2)))
	var cells = sim.world.tiles
	if not OS.get_environment("FOG"):
		# NEAR=1 lays only the country round the first view, which is much quicker.
		var mid = cells[maxi(0, pick(cells, sim, OS.get_environment("VIEWS").split(",")[0], int(env("NTH", 0))))].p
		for i in cells.size():
			if OS.get_environment("NEAR") and cells[i].p.dot(mid) < 0.8: continue
			sim.p.seen[i] = true
			sim.p.vision[i] = true
	var t0 = Time.get_ticks_msec()
	g.rebuild()
	print("build ms ", Time.get_ticks_msec() - t0)
	g.fixed_hour = env("HOUR", 0.7)
	g.night_override = env("NIGHT", -1.0)
	for k in OS.get_environment("VIEWS").split(","):
		var nth = int(env("NTH", 0))
		var at = pick(cells, sim, k, nth)
		if at < 0:
			print("none ", k)
			continue
		g.focus(at, true)
		g.range_now = 26.0 if k == "World" else env("RANGE", 4.0)
		g.distance = g.range_now
		g.tilt_override = env("TILT", -1.0)
		g.heading = env("HEAD", 0.0)
		await process_frame
		var until = Time.get_ticks_msec() + int(env("FINE", 6000))
		var laid = -1
		while g.quality > 0 and Time.get_ticks_msec() < until:
			g.refine(400000)
			if g.fine_job == null and g.fine_tiles.size() == laid: break
			laid = g.fine_tiles.size()
		print("fine tiles ", g.fine_tiles.size())
		for n in 5:
			await process_frame
			if g.wood_job: g.woods_step(0)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("user://%s/%s.jpg" % [name, k], 0.92)
		print(k, " ", at, " ", cells[at].kind, " ", cells[at].bio, " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " prims ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
func pick(cells, sim, k, nth):
	if k.is_valid_int(): return int(k)
	if k.contains("_") and k.get_slice("_", 0).is_valid_float() and k.get_slice("_", 1).is_valid_float(): return sim.world.nearest(sim.world.from_latlon(k.get_slice("_", 0).to_float(), k.get_slice("_", 1).to_float()))
	if k in ["Home", "World"]: return sim.p.home
	var out = []
	for i in cells.size():
		var t = cells[i]
		var v = -1.0
		match k:
			"River": if t.river >= 0 and not t.get("navigable", false): v = t.flow
			"Navigable": if t.get("navigable", false): v = t.flow
			"Falls": if t.get("falls", false): v = t.width
			"Cliff": if t.get("cliff", false): v = t.height
			"Coast": if t.form == "Coast": v = t.height
			"Shelf": if t.water and t.kind != "Lake" and t.adj.any(func(a): return not cells[a].water): v = t.heat + 0.5 * absf(sin(i * 7.3))
			"Island": if not t.water and t.adj.all(func(a): return cells[a].water): v = t.heat
			"Sea": if t.water and t.kind != "Lake": v = 1.0 + 0.5 * absf(sin(i * 7.3)) if t.adj.all(func(a): return cells[a].water and cells[a].kind != "Lake") else -1.0
			"Lake": if t.kind == "Lake": v = 1.0 + t.adj.filter(func(a): return not cells[a].water).size()
			"Mountains", "Hills", "Volcano": if t.kind == k: v = t.height
			_:
				if t.get("natural", "") == k.replace("_", " "): v = 9.0
				elif t.bio == k: v = t.adj.filter(func(a): return cells[a].bio == k).size() + 0.4 * absf(sin(i * 3.1))
				elif k.contains("-") and t.kind == k.get_slice("-", 0) and t.bio == k.get_slice("-", 1): v = t.height
		if v > -1.0: out.append([v, i])
	out.sort_custom(func(a, b): return a[0] > b[0])
	return out[mini(nth * 9, out.size() - 1)][1] if out else -1
