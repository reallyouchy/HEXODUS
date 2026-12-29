extends SceneTree
## Pictures of what 0.50 changed.
## OUT=/tmp/shots SHOTS=title,setup xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --path . --rendering-driver opengl3 --script tests/v50_shots.gd
var app
var out = OS.get_environment("OUT")
func _initialize(): run()
func wait(n): for i in n: await process_frame
## Nothing is drawn between pictures. This needs --fixed-fps 60, and must go if the game gets GPU particles.
func shot(name):
	RenderingServer.render_loop_enabled = true
	await wait(5)
	root.get_texture().get_image().save_png(out + "/" + name + ".png")
	print("shot ", name)
	RenderingServer.render_loop_enabled = false
func hover(at):
	var e = InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	Input.warp_mouse(at)
	root.push_input(e)
func start(opts = {}):
	app.world_seed = 1847
	app.last_seed = -1
	for k in opts: app.set(k, opts[k])
	app.unpicked = false
	app.open("Setup")
	app.start_campaign()
	for i in 4000:
		await process_frame
		if app.gate: app.gate = false
		if app.mode == "zoom": app.clock = 9.0
		if app.mode == "play": break
	app.quick = true
	app.calm = true
	await wait(20)
func want(k): return k in OS.get_environment("SHOTS").split(",")
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await wait(5)
	app.show_title()
	RenderingServer.render_loop_enabled = false
	await wait(30)
	if want("title"): await shot("title")
	if want("setup"):
		app.open("Controls")
		await shot("controls")
		app.open("Setup")
		for t in 4:
			app.setup_tab = t
			app.rebuild()
			await shot("setup%d" % t)
		app.setup_tab = 2
		app.map_world = 1
		app.rebuild()
		await shot("setup_earth")
		app.map_world = 0
	if want("observe"):
		await start({"observing": true, "map_size": 1, "seats": [0, 1, 2, 3, 4, 5, 6, 7]})
		for i in 12: app.watch_once()
		await wait(20)
		await shot("observe")
		print("watching ", app.watching(), " turn ", app.sim.turn, " humans ", app.sim.humans)
	if want("tree"):
		await start({"map_size": 1, "seats": [0, 1, 2, 3]})
		var q = app.sim.p
		for k in app.sim.lore.order: if app.sim.lore.nodes[k].age <= 1 and k not in q.tech: q.tech.append(k)
		app.open("Knowledge")
		await wait(5)
		var next = app.sim.lore.order.filter(func(k): return k not in q.tech and app.sim.lore.nodes[k].needs.all(func(n): return n in q.tech))
		app.open("Knowledge")
		for k in ["Agriculture", "Stone Tools"]:
			app.tree_sel = k
			app.tree_zoom = 1.0
			app.tree_pan = null
			app.rebuild()
			await wait(20)
			await shot("tree_" + k.left(5))
	if want("play"):
		await start({"map_size": 1, "seats": [0, 1, 2, 3]})
		var sim = app.sim
		var p = sim.p
		for k in sim.lore.order: if sim.lore.nodes[k].age <= 6 and k not in p.tech: p.tech.append(k)
		print("found: ", sim.found(sim.troops(0)[0]))
		p.age = 6
		for k in ["Wood", "Stone", "Copper", "Iron", "Gold"]: sim.gain(p, k, 60)
		p.stock.Gold = 300
		var c = sim.towns(0)[0]
		c.pop = 6
		c.people = 6.0
		app.update_map(true)
		app.g.focus(c.at, true)
		await wait(60)
		hover(app.g.screen(c.at, 0.0) + Vector2(60, -40))
		await wait(20)
		await shot("tile")
		app.focus_city(c)
		await wait(30)
		await shot("city")
		var hit = null
		for b in app.hud.find_children("*", "Button", true, false): if "Placement bonus" in b.tooltip_text: hit = b
		if hit:
			print(hit.tooltip_text)
			app.card.tell(hit.tooltip_text)
			app.card.set_process(false)
			app.card.visible = true
			app.card.settle_by(Vector2(500, 300))
			await shot("tip")
			for b in app.hud.find_children("*", "Button", true, false): if "Class\t" in b.tooltip_text: hit = b
			app.card.tell(hit.tooltip_text)
			app.card.settle_by(Vector2(500, 300))
			await shot("tip_unit")
			app.card.set_process(true)
		app.card.visible = false
		app.select(-1, false)
		for m in ["Economy", "Culture", "Government", "Legends", "Knowledge", "Visuals", "Diplomacy"]:
			app.open(m)
			await wait(8)
			await shot("menu_" + m)
		app.econ_routes = true
		app.open("Economy")
		await shot("menu_routes")
	quit()
