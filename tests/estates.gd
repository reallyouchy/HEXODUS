extends SceneTree
## Photographs of finished wonders in their estates. NAMES=a,b WORLD RANGE TILT HOUR HEAD SECS W H
func env(k, d): return float(OS.get_environment(k)) if OS.get_environment(k) else d
func _initialize(): call_deferred("run")
func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://estates"))
	root.size = Vector2i(int(env("W", 640)), int(env("H", 480)))
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(int(env("WORLD", 78)), 0, 1, 1, {})
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.cycle = false
	g.set_fronts(sim.skies.packed_empty())
	g.set_quality(int(env("QUALITY", 1)))
	g.clouds.amount = 0.0
	g.clouds.visible = false
	var Works = preload("res://src/works.gd")
	var names = OS.get_environment("NAMES").split(",") if OS.get_environment("NAMES") else PackedStringArray(preload("res://src/estates.gd").DATA.keys())
	sim.p.seen.clear()
	sim.p.vision.clear()
	var at = {}
	var counts = {}
	# TOWNS=age:wonder,age:wonder builds cities with a wonder in their middle.
	for e in OS.get_environment("TOWNS").split(",", false):
		var row = e.split(":")
		sim.p.age = int(row[0])
		var c = null
		for i in sim.world.tiles.size():
			var t = sim.world.tiles[i]
			if t.water or t.kind != "Plains" or t.river >= 0 or at.values().any(func(j): return sim.world.near(i, j) < 5.0) or Works.suits(sim, i, Works.SITES[row[1]]) != "" or t.adj.any(func(j): return sim.world.tiles[j].water): continue
			c = {"at": i, "owner": 0, "name": row[1], "pop": 4 + int(row[0]) * 2, "people": 9.0, "census": 9, "food": 2, "desks": {}, "prod": 0, "job": "", "built": Array(OS.get_environment("BUILT").split(",", false)) + ["Palace", "Market", "Library", "Temple", "Granary", row[1]], "culture": {}, "faith": {}, "works": [], "focus": "Balanced", "hp": 100, "locked": [], "born": 0, "sites": {row[1]: i}}
			break
		if c == null: continue
		sim.cities.append(c)
		sim.wonders[row[1]] = 0
		at[row[1]] = c.at
		counts[row[1]] = 0
		for i in sim.world.patch(c.at, 3):
			sim.p.seen[i] = true
			sim.p.vision[i] = true
	if OS.get_environment("CAMP"):
		var j = 0
		for i in sim.world.tiles.size():
			if j < 4 and sim.world.tiles[i].kind == "Plains" and sim.world.tiles[i].bio in ["Grassland", "Savannah", "Tundra"] and not at.values().any(func(q): return sim.world.near(i, q) < 6.0):
				var kind = ["Barbarian camp", "Raiders", "Sabertooth", "Woolly rhino"][j]
				var b = sim.Wildlife.add(sim, kind, i)
				b.level = 3
				b.max = 100
				if j < 2: b.tribe = "Test"
				at[kind] = i
				counts[kind] = 0
				for q in sim.world.patch(i, 2):
					sim.p.seen[q] = true
					sim.p.vision[q] = true
				j += 1
	for k in (names if not OS.get_environment("TOWNS") and not OS.get_environment("CAMP") else []):
		var fit = range(sim.world.tiles.size()).filter(func(i): return Works.suits(sim, i, Works.SITES[k]) == "" and not sim.posts.any(func(q): return q.at == i) and not at.values().any(func(j): return sim.world.near(i, j) < 3.0) and not sim.world.tiles[i].get("natural_id", 0) > 0)
		if fit.is_empty():
			print("NO SITE ", k)
			continue
		counts[k] = fit.size()
		at[k] = fit[int(env("NTH", 0.5) * (fit.size() - 1))]
		var t = sim.world.tiles[at[k]]
		for i in sim.world.patch(at[k], 3):
			sim.p.seen[i] = true
			sim.p.vision[i] = true
		t.wonder = k
		t.improvement = ""
		sim.Life.clear_forest(sim, at[k])
	g.rebuild()
	g.fixed_hour = env("HOUR", 0.62)
	# YEAR turns the seasons, in radians: 0 spring, 1.57 summer, 3.14 autumn, 4.71 winter. ALIVE=1 adds birds, mist and lights.
	g.fixed_year = env("YEAR", -99.0)
	var alive = preload("res://src/presence.gd").new()
	g.land.add_child(alive)
	for k in at:
		g.focus(at[k], true)
		g.range_now = env("RANGE", 1.5)
		g.distance = g.range_now
		g.tilt_override = env("TILT", 0.85)
		g.heading = env("HEAD", 0.0)
		for n in 60:
			await process_frame
			if (g.shell.basis.inverse() * Vector3.BACK).distance_to(sim.world.tiles[at[k]].p) < 0.05: break
		var until = Time.get_ticks_msec() + int(1000 * env("SECS", 8))
		while Time.get_ticks_msec() < until:
			g.refine(400000)
			if g.fine_job == null:
				g.refine(1)
				if g.fine_job == null: break
		# RAISE=0.5 stops the building scene half way.
		if OS.get_environment("RAISE"):
			var r = preload("res://src/raising.gd").new()
			g.land.add_child(r)
			r.setup(g, at[k], k)
			for n in 20:
				r.progress(env("RAISE", 0.5))
				await process_frame
		if OS.get_environment("ALIVE"):
			g.motion = true
			for n in 40:
				alive.update(g, sim, 0.1)
				await process_frame
		for n in 5:
			await process_frame
			if g.wood_job: g.woods_step(0)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("user://estates/%s.jpg" % k.replace(" ", "_"), 0.9)
		var e = sim.world.carve.get(at[k])
		if OS.get_environment("LIST"):
			print("CITY ", sim.city_at(at[k]), " WONDER ", sim.world.tiles[at[k]].get("wonder", ""), " has ", g.scape.meshes.has(k))
			for q in g.scape.cache.get(at[k], ["", []])[1].slice(0, 6): print("PUT ", str(q).left(300))
		print(k, " ", at[k], " ", sim.world.tiles[at[k]].kind, " of ", counts[k], " k ", e.k if e else 0, " fine ", g.fine_grade.get(at[k], 0), " base ", e.base if e else 0, " ground ", sim.world.landscape(e.at, at[k])[0] if e else 0)
	quit()
