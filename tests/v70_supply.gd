extends SceneTree
## A unit that has run out of supply, on the map and in its bar. OUT=/tmp/shots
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
	var u = sim.troops(0)[0]
	var land = Array(sim.world.patch(u.at, 2)).filter(func(i): return not sim.world.tiles[i].water and sim.world.tiles[i].owner < 0 and sim.unit_at(i) == null)
	sim.beasts.clear()
	var a = sim.spawn(0, "Spearmen", land[0])
	var b = sim.spawn(0, "Archers", land[-1])
	a.larder = 0
	b.larder = 1
	a.mp = 2
	sim.refresh_vision(sim.p)
	app.close()
	app.focus_unit(a)
	app.update_map(true)
	await shot("supply", 60)
	quit()
