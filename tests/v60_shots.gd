extends "res://tests/food_names_shots.gd"
## Pictures of what 0.60 changed. OUT is the folder, ONLY a few of: rivers, forts, dam, space. SEED the world, TILES river tiles.
func want(n): return OS.get_environment("ONLY") == "" or n in OS.get_environment("ONLY").split(",")
func grown(i):
	for n in 1500:
		await process_frame
		var ring = [i]
		for j in app.sim.world.tiles[i].adj: ring.append_array(app.sim.world.tiles[j].adj)
		if ring.all(func(j): return app.g.shown.has(j) and (app.g.scatter.has(j) or app.sim.world.tiles[j].water)): break
	for n in 90: await process_frame
func see(i, far, name):
	await look(i, far)
	await grown(i)
	await snap(name)
func run():
	RenderingServer.render_loop_enabled = false # needs --fixed-fps 60
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.landscape_quality = 1
	app.g.set_quality(1)
	app.unpicked = false
	app.open("Setup")
	app.world_seed = int(OS.get_environment("SEED")) if OS.get_environment("SEED") else 78
	if want("rivers"): app.wanted = [1, 24, 25]
	app.launch()
	await ready_()
	app.close()
	var sim = app.sim
	var w = sim.world
	var home = app.actor.at
	sim.beasts.clear()
	for i in w.tiles.size():
		sim.p.seen[i] = true
		sim.p.vision[i] = true
	app.actor = null
	app.update_map(true)
	if want("rivers"):
		# Rivers beside the great falls and canyons, where the ground drops away under them.
		var spots = Array(OS.get_environment("TILES").split(",", false)).map(func(x): return int(x))
		if spots.is_empty():
			for i in w.tiles.size():
				var t = w.tiles[i]
				if t.get("natural_id", -1) in w.FALLS and t.get("wonder_center", -1) == i: spots.append(i)
		print("FALLS ", spots)
		for i in spots: await see(i, 2.6, "river_%s_%s" % [OS.get_environment("SEED"), i])
	if want("forts"):
		var free = range(w.tiles.size()).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind in ["Plains", "Flat"] and w.tiles[i].river < 0 and w.tiles[i].get("natural_id", 0) <= 0)
		for i in free:
			var near = w.tiles[i].adj.filter(func(j): return j in free)
			if near.size() < 4: continue
			var spots = [i] + near.slice(0, 4)
			for e in 5:
				w.tiles[spots[e]].owner = sim.p.id
				w.tiles[spots[e]].improvement = "Fort"
			# Each stands as if its people lived in another era.
			for e in 5: app.g.scape.set_meta("era%d" % spots[e], e)
			for e in 5:
				sim.p.age = [0, 3, 6, 9, 12][e]
				w.tiles[spots[e]].erase("seen_fort")
			sim.p.age = 6
			app.update_map(true)
			await see(i, 5.0, "forts_middle")
			sim.p.age = 1
			app.g.scape.cache.clear()
			app.update_map(true)
			await see(i, 5.0, "forts_stone")
			sim.p.age = 12
			app.g.scape.cache.clear()
			app.update_map(true)
			await see(i, 5.0, "forts_space")
			break
	if want("dam"):
		var n = 0
		for i in w.tiles.size():
			var t = w.tiles[i]
			if t.water or t.river < 0 or t.get("natural_id", 0) > 0 or t.get("navigable", false) or t.kind not in (["Hills"] if n % 2 else ["Plains", "Flat"]): continue
			t.owner = sim.p.id
			t.levee = true
			t.improvement = "Hydro dam"
			for j in t.adj: if w.tiles[j].river >= 0 and not w.tiles[j].water:
				w.tiles[j].owner = sim.p.id
				w.tiles[j].levee = true
			sim.p.age = 11
			app.update_map(true)
			await see(i, 3.0, "dam_%d" % n)
			n += 1
			if n == 4: break
	quit()
