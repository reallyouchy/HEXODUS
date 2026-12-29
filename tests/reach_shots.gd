extends SceneTree
## The fence round what a unit can reach, the route to the mouse, and proof that both keep to the rules.
func _initialize(): call_deferred("run")
## The outline is one or more closed loops: every point along its foot joins exactly two pieces.
func closed(mesh):
	var pts = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var ends = {}
	for k in range(0, pts.size(), 6):
		for v in [pts[k], pts[k + 5]]: ends[v] = ends.get(v, 0) + 1
	assert(ends.size() > 20)
	for v in ends: assert(ends[v] % 2 == 0, "a gap in the outline")
func run():
	root.size = Vector2i(1440, 810) if DisplayServer.get_name() == "headless" else Vector2i(1120, 630)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.launch()
	for n in 600:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	if app.cine: app.end_cinematic()
	var sim = app.sim
	var u = sim.troops(sim.p.id)[0]
	for i in sim.world.patch(u.at, 7): sim.p.seen[i] = true
	u.mp = 4
	app.g.show_seen() if app.g.has_method("show_seen") else null
	app.update_map(true)
	app.focus_unit(u)
	var t0 = Time.get_ticks_usec()
	var area = sim.within(u)
	var t1 = Time.get_ticks_usec()
	app.g.ribbons.enclose(area)
	var t2 = Time.get_ticks_usec()
	var far = area.keys().filter(func(i): return i != u.at)
	far.sort_custom(func(a, b): return sim.world.near(a, u.at) > sim.world.near(b, u.at))
	var goal = sim.world.patch(u.at, 6).filter(func(i): return sim.find_path(u, i).size() > 5 and not sim.fights_at(u, i))[0]
	var way = sim.find_path(u, goal)
	var t3 = Time.get_ticks_usec()
	app.g.ribbons.weave([u.at] + way)
	print("tiles ", area.size(), " search ", (t1 - t0) / 1000.0, " ms, fence ", (t2 - t1) / 1000.0, " ms, route of ", way.size(), " ", (Time.get_ticks_usec() - t3) / 1000.0, " ms")
	# Every fenced tile can be walked to this turn; every tile on a route that the plan calls turn one is fenced.
	for i in sim.world.patch(u.at, 6):
		if i == u.at: continue
		var path = sim.find_path(u, i)
		if path and sim.path_turns(u, path)[-1] == 1 and not sim.unit_at(i) and not sim.city_at(i) and not sim.post_at(i) and not sim.beast_at(i): assert(area.has(i), "reachable but not fenced: %s %s" % [path, sim.world.tiles[i].kind])
	for i in area: if i != u.at and i in sim.p.seen: assert(sim.find_path(u, i).size() > 0, "fenced but out of reach")
	closed(app.g.ribbons.enclose(area))
	# Walk it: step by step from the start, everything a unit can really do and nothing else.
	var stood = [u.at, u.mp]
	for i in sim.world.tiles[u.at].adj:
		var why = "" if sim.beast_at(i) else sim.step(u, i)
		assert((why == "") == area.has(i) or sim.beast_at(i), "%s: %s" % [sim.world.tiles[i].kind, why])
		u.at = stood[0]
		u.mp = stood[1]
	u.path = way
	for n in 24: await process_frame
	assert(app.g.ribbons.fence != null and app.g.ribbons.live.has("walk"))
	app.g.distance = 4.2
	app.g.range_now = 4.2
	for n in 6: await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("user://reach.jpg", 0.93)
	# The way to a fight is red, any other is teal.
	# The steps above can uncover an animal where the route ends, and then red is right.
	assert(app.g.ribbons.live.walk[0][1] == (app.atlas.ATTACK if sim.fights_at(u, way.back()) else app.atlas.WALK))
	var foe = way[2]
	sim.p.vision[foe] = true
	sim.beasts.append({"kind": sim.Wildlife.KINDS.keys()[0], "at": foe, "hp": 10})
	u.path = way.slice(0, 3)
	app.atlas.route_key = []
	for n in 6: await process_frame
	assert(app.g.ribbons.live.walk[0][1] == app.atlas.ATTACK, "a hunt is marked red")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("user://reach_red.jpg", 0.93)
	sim.beasts.pop_back()
	u.path = []
	app.skip_unit()
	app.actor = null
	app.rebuild()
	for n in 8: await process_frame
	assert(app.g.ribbons.fence == null and not app.g.ribbons.live.has("walk"), "and both go when the unit is let go")
	# Nobody walks, sails or settles on a natural wonder, and every one can still be gone round.
	var w = sim.world
	var barred = 0
	for i in w.tiles.size():
		if not w.barred(i): continue
		barred += 1
		assert(not sim.beast_at(i) and not sim.post_at(i) and not sim.city_at(i) and i not in w.starts)
		for k in ["Hunter-gatherer", "Settler"]:
			for j in w.tiles[i].adj: assert(not sim.passable({"owner": 0, "kind": k}, i, j))
	assert(barred >= 5, str(barred))  # seven wonders, and a few of them can be walked
	for i in w.polar_cells: assert(not w.barred(i))
	print("PASS • reach and route")
	quit()
