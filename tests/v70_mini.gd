extends SceneTree
## The small maps: drawn in and out with the wheel, dragged, clicked. OUT=/tmp/shots, on the ground and in space.
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var app
var bad = 0
func _initialize():
	call_deferred("run")
	create_timer(400.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, wait = 10):
	await rest(wait)
	RenderingServer.render_loop_enabled = true
	for k in 3: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func check(ok, what):
	if not ok:
		bad += 1
		print("FAIL ", what)
func find(script):
	for n in app.hud.find_children("*", "Control", true, false): if n.get_script() and n.get_script().resource_path == script and not n.is_queued_for_deletion(): return n
	return null
func mouse(at, button = MOUSE_BUTTON_LEFT, down = true):
	var e = InputEventMouseButton.new()
	e.button_index = button
	e.pressed = down
	e.position = at
	e.global_position = at
	e.button_mask = 1 if down and button == MOUSE_BUTTON_LEFT else 0
	root.push_input(e)
func move(at, rel):
	var e = InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	e.relative = rel
	e.button_mask = 1
	Input.warp_mouse(at)
	root.push_input(e)
func run():
	seed(7)
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.world_seed = 11
	app.last_seed = -1
	app.start_campaign()
	for n in 4000:
		await process_frame
		if app.gate: app.gate = false
		if app.mode == "zoom": app.clock = 9.0
		if app.mode == "play": break
	var sim = app.sim
	app.calm = true
	app.guided = false
	var g = app.g
	sim.p.tech.append_array(["Agriculture", "Domestication", "Masonry", "Bronze"])
	for o in sim.players:
		sim.p = o
		sim.active = o.id
		var u = sim.units.filter(func(x): return x.owner == o.id)
		if u:
			u[0].kind = "Settler"
			sim.found(u[0])
	sim.p = sim.players[0]
	sim.active = 0
	var home = sim.towns(0)[0].at if sim.towns(0) else sim.p.home
	for i in sim.world.patch(home, 9): if (i * 7) % 11 < 10: sim.p.seen[i] = true
	for c in sim.cities: for i in sim.world.patch(c.at, 3): sim.p.seen[i] = true
	for i in sim.world.patch(home, 4): sim.p.vision[i] = true
	for j in 3: sim.spawn(0, ["Spearmen", "Archers", "Horsemen"][j], sim.world.patch(home, 3).filter(func(i): return not sim.world.tiles[i].water and sim.unit_at(i) == null)[j * 3])
	g.reveal_now()
	app.update_map(true)
	g.focus(home, true)
	await shot("mini_ground", 60)
	var mini = find("res://src/minimap.gd")
	if not mini.has_method("zoom"): await space(); quit(); return
	var mid = mini.get_global_rect().get_center()
	var far = g.distance
	for k in 5: mouse(mid, MOUSE_BUTTON_WHEEL_UP)
	await rest(60)
	check(mini.frame().zoom > 2.5, "the wheel draws the small map in")
	check(g.distance == far, "and leaves the large one alone")
	await shot("mini_ground_in", 5)
	var was = Vector2(g.lon, g.lat)
	mouse(mid)
	for k in 30:
		move(mid + Vector2(2, 1) * k, Vector2(2, 1))
		await process_frame
	mouse(mid + Vector2(58, 29), MOUSE_BUTTON_LEFT, false)
	await rest(50)
	check(Vector2(g.lon, g.lat).distance_to(was) > 0.05, "dragging moves the view")
	mini = find("res://src/minimap.gd")
	for k in 9: mouse(mid, MOUSE_BUTTON_WHEEL_DOWN)
	await rest(70)
	check(mini.frame().zoom == 1.0, "and out again")
	mouse(mid + Vector2(40, -10))
	mouse(mid + Vector2(40, -10), MOUSE_BUTTON_LEFT, false)
	await rest(200)
	check(mini.place(Vector3(sin(g.lon) * cos(g.lat), sin(g.lat), cos(g.lon) * cos(g.lat))).distance_to(mini.size / 2 + Vector2(40, -10)) < 6.0, "a click goes there")
	app.open("Map")
	await shot("mini_big", 60)
	app.close()
	await space()
	print("PASS mini" if bad == 0 else "FAILED %d" % bad)
	quit()
func space():
	var sim = app.sim
	app.dbg_rich()
	sim.p.tech = sim.lore.order.duplicate()
	sim.p.age = 14
	for k in ["Satellite", "Moon landing", "Orbital station"]: if k not in sim.p.projects: sim.p.projects.append(k)
	for b in [1, 3]: sim.p.space.sites[sim.system.bodies[b].name] = "Colony"
	for e in [["solar", app.open_solar], ["galaxy", app.open_galaxy]]:
		e[1].call()
		await shot("mini_" + e[0], 50)
		var map = find("res://src/spacemap.gd")
		if not map.has_method("zoom"): continue
		var mid = map.get_global_rect().get_center()
		var far = app.space_view().distance
		for k in 5: mouse(mid + Vector2(20, 5), MOUSE_BUTTON_WHEEL_UP)
		await rest(60)
		check(map.frame().zoom > 2.5 and app.space_view().distance == far, e[0] + " drawn in")
		var was = app.space_view().middle
		mouse(mid)
		for k in 20:
			move(mid + Vector2(2, 1) * k, Vector2(2, 1))
			await process_frame
		mouse(mid + Vector2(38, 19), MOUSE_BUTTON_LEFT, false)
		await rest(60)
		check(app.space_view().middle.distance_to(was) > 0.05, e[0] + " dragged")
		await shot("mini_" + e[0] + "_in", 5)
