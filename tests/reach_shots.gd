extends SceneTree
## The fence round what a unit can reach, the route to the mouse, and proof that both keep to the rules.
func _initialize(): call_deferred("run")
func run():
	root.size = Vector2i(1440, 810) if DisplayServer.get_name() == "headless" else Vector2i(1120, 630)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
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
	var goal = sim.world.patch(u.at, 6).filter(func(i): return sim.find_path(u, i).size() > 5)[0]
	var way = sim.find_path(u, goal)
	var t3 = Time.get_ticks_usec()
	app.g.ribbons.weave([u.at] + way)
	print("tiles ", area.size(), " search ", (t1 - t0) / 1000.0, " ms, fence ", (t2 - t1) / 1000.0, " ms, route of ", way.size(), " ", (Time.get_ticks_usec() - t3) / 1000.0, " ms")
	# Every fenced tile can be walked to this turn; every tile on a route that the plan calls turn one is fenced.
	for i in sim.world.patch(u.at, 6):
		if i == u.at: continue
		var path = sim.find_path(u, i)
		if path and sim.path_turns(u, path)[-1] == 1 and not sim.unit_at(i) and not sim.city_at(i) and not sim.post_at(i) and not sim.beast_at(i): assert(area.has(i), "reachable but not fenced: %s %s" % [path, sim.world.tiles[i].kind])
	for i in area: if i != u.at: assert(sim.find_path(u, i).size() > 0, "fenced but out of reach")
	u.path = way
	for n in 24: await process_frame
	assert(app.g.ribbons.fence != null and app.g.ribbons.live.has("walk"))
	app.g.distance = 4.2
	app.g.range_now = 4.2
	for n in 6: await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("user://reach.jpg", 0.93)
	u.path = []
	app.skip_unit()
	app.actor = null
	app.rebuild()
	for n in 8: await process_frame
	assert(app.g.ribbons.fence == null and not app.g.ribbons.live.has("walk"), "and both go when the unit is let go")
	print("PASS • reach and route")
	quit()
