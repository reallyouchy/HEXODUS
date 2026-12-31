extends SceneTree
## Pictures of icons, panels, dotted borders and hover boxes. OUT is the folder. Run with --fixed-fps 60.
## ONLY picks some of: map, near, city, hover, menus, options, vassal.
var app
var out = OS.get_environment("OUT")
var only = Array(OS.get_environment("ONLY").split(",", false))
func _initialize(): call_deferred("run")
func wants(k): return only.is_empty() or k in only
func snap(name, wait = 20, at = Vector2(1436, 600)):
	var e = InputEventMouseMotion.new()
	e.position = at * Vector2(root.size) / Vector2(1440, 810)
	e.global_position = e.position
	for i in mini(wait, 9):
		Input.warp_mouse(e.position)
		root.push_input(e)
		await process_frame
	RenderingServer.render_loop_enabled = true
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])
	RenderingServer.render_loop_enabled = false
	print("SNAP ", name, " ", Time.get_ticks_msec() / 1000)
func look(i, far):
	var g = app.g
	var v = app.sim.world.tiles[i].p
	g.auto_orbit = false
	g.zooming = false
	g.lat = asin(v.y)
	g.lon = atan2(v.x, v.z)
	g.range_now = far
	g.distance = far
	for n in 8: await process_frame
func laid(i, r):
	for n in 900:
		await process_frame
		if app.sim.world.patch(i, r).all(func(j): return app.g.laid(j)): return
func run():
	RenderingServer.render_loop_enabled = false
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.landscape_quality = 1
	app.g.set_quality(1)
	app.unpicked = false
	app.play_scenario("res://scenarios/%s.json" % (OS.get_environment("TALE") if OS.get_environment("TALE") else "lincoln"), "sandbox", true)
	for n in 900:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	if app.cine: app.end_cinematic()
	app.close()
	for n in 30: await process_frame
	var sim = app.sim
	var mine = sim.towns(sim.p.id).filter(func(c): return not sim.is_capital(c))
	var seat = sim.capital(sim.p.id)
	mine.sort_custom(func(a, b): return sim.world.near(a.at, seat.at) < sim.world.near(b.at, seat.at))
	print("TOWNS ", mine.map(func(c): return c.name), " capital ", seat.name)
	# One of each kind, set by hand.
	mine[0].run = [sim.p.id, "Amara"]
	mine[1].puppet = true
	if mine.size() > 2: mine[2].overseas = sim.p.id
	for u in sim.troops(sim.p.id): if u.at == mine[0].at: u.steward = mine[0].at
	var spot = mine[0].at
	var guard = sim.troops(sim.p.id).filter(func(u): return sim.UNITS[u.kind][2] > 0)
	if guard:
		guard[0].at = spot
		guard[0].steward = spot
	for i in sim.world.patch(spot, 9):
		sim.p.seen[i] = true
		sim.p.vision[i] = true
	app.actor = null
	app.settle = null
	app.guided = false
	app.update_map(true)
	await look(spot, 6.0)
	await laid(spot, 5)
	if wants("map"): await snap("map", 40)
	await look(spot, 3.6)
	if wants("near"): await snap("near", 40)
	if wants("hover"):
		await snap("hover_science", 40, Vector2(400, 25))
		await snap("hover_gold", 30, Vector2(260, 25))
	if wants("options"):
		app.map_opts = true
		app.rebuild()
		await snap("options")
		if "bordered" in app.g.ribbons:
			app.g.ribbons.show_borders(false)
			app.rebuild()
			await snap("borders_off")
			app.g.ribbons.show_borders(true)
		app.map_opts = false
	if wants("city"):
		app.focus_city(seat)
		await look(seat.at, 5.0)
		await snap("city", 50)
		var row = sim.UNITS.keys().filter(func(k): return sim.can_queue(k, seat))
		if row:
			app.queue_job(row[0])
			print("OPEN AFTER + ", app.settle == seat)
		app.close()
		app.settle = null
	if wants("vassal"):
		var other = sim.players.filter(func(f): return f.id != sim.p.id and sim.towns(f.id).size() > 1 and not f.has("dormant"))
		other.sort_custom(func(a, b): return sim.world.near(sim.capital(a.id).at, seat.at) < sim.world.near(sim.capital(b.id).at, seat.at))
		var them = other[0]
		them.overlord = sim.p.id
		var town = sim.capital(them.id).at
		for i in sim.world.patch(town, 9):
			sim.p.seen[i] = true
			sim.p.vision[i] = true
		app.update_map(true)
		await look(town, 6.0)
		await laid(town, 5)
		await snap("vassal", 40)
	if wants("menus"):
		for k in ["Government", "Economy", "Knowledge"]:
			app.open(k)
			await snap(k.to_lower())
			app.close()
	quit()
