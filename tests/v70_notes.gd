extends SceneTree
## The stack of notices: alike ones share a square, a click opens it, the cross clears it. OUT=/tmp/shots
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
	for u in sim.troops(0): if u.kind in sim.Bands.FOUNDERS: u.mp = 2; sim.found(u); break
	var home = sim.towns(0)[0].at if sim.towns(0) else sim.troops(0)[0].at
	for i in 3: sim.ai(); sim.next_turn()
	while sim.active != 0: sim.next_turn()
	sim.p.notes = []
	var spot = Array(sim.world.patch(home, 4))
	var t = sim.turn
	var k = 0
	for row in [[2, "Memphis completed Granary"], [1, "Thebes completed Workshop"], [1, "Memphis finished a farm"], [0, "Giza finished a mine"], [0, "Thebes completed Spear thrower"],
		[1, "Learned Pottery"], [0, "Learned Animism"], [2, "Discovery: fire-hardened spears"],
		[1, "A merchant arrives from Uruk   ·   +12 gold"], [0, "A merchant arrives from Susa   ·   +9 gold"],
		[2, "First contact with the Māori"], [1, "Hawaii and Denmark signed a pact"], [0, "Sumer denounced Denmark"], [0, "Denmark declined your pact"],
		[1, "Spear thrower of Denmark struck your stone warrior for 22"], [0, "Hunting was good near Giza"], [0, "The herd moved north of Thebes"], [1, "Denmark declared war on you"]]:
		sim.p.notes.append([t - row[0], row[1], spot[(k * 5) % spot.size()]])
		k += 1
	sim.p.put_away = []
	app.close()
	app.update_map(true)
	await shot("notes_stack", 50)
	if "--old" in OS.get_cmdline_user_args(): quit(); return
	var N = load("res://src/ui/notes.gd")
	var both = N.stack(app)
	print("TOP ", both[0].map(func(r): return [r.items.size(), r.items[0].text]), "\nREST ", both[1].map(func(r): return [r.items.size(), r.title]))
	var squares = func(): return app.hud.get_children().filter(func(c): return str(c.name).begins_with("Notice") and str(c.name) != "NoticeList" and not c.is_queued_for_deletion())
	check(both[0].size() >= 2 and both[0].all(func(r): return r.items.size() == 1), "attacks stand alone on top")
	var built = both[1].filter(func(r): return "finished building" in r.title)
	check(built.size() == 1 and built[0].items.size() == 5, "what was built shares a square")
	var at = (both[0] + both[1]).find(built[0])
	squares.call()[at].pressed.emit()
	await shot("notes_open", 20)
	var list = app.hud.find_child("NoticeList", true, false)
	check(list != null, "a click opens the list")
	var before = sim.p.notes.size()
	built[0].items[0].go.call()
	check(sim.p.notes.size() == before - 1, "one item leads to its place and is gone")
	both = N.stack(app)
	built = both[1].filter(func(r): return "finished building" in r.title)[0]
	for e in built.items: e.drop.call()
	app.rebuild()
	await rest(5)
	check(not N.stack(app)[1].any(func(r): return "finished building" in r.title) and sim.p.notes.size() == before - 5, "all of it put away")
	print("v70_notes ", "PASS" if bad == 0 else "FAILED")
	quit()
