extends SceneTree
## 0.57: the population tab of a camp, a town and a late city, with births, deaths, migration and the jobs list.
## OUT=/tmp/shots xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --rendering-driver opengl3 --script tests/growth_shots.gd
var app
var out = OS.get_environment("OUT")
func _initialize(): call_deferred("run")
func rest(n): for k in n: await process_frame
func quiet():
	app.sim.p.hailed = app.sim.players.map(func(f): return f.id)
	while app.cine:
		app.cine_then = Callable()
		app.end_cinematic()
	app.modal = ""
	app.rebuild()
func shot(name):
	RenderingServer.render_loop_enabled = true
	await rest(45)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func look(c, name, open, down = 0):
	quiet()
	app.folk_open = open
	app.focus_city(c)
	app.city_tab = "Population"
	app.update_map(true)
	app.rebuild()
	var g = app.sim.Life.parts(app.sim.Life.facts(app.sim, c, app.sim.income(c)[0]))
	print(name, " pop ", c.pop, " ", g.map(app.sim.Life.total), " ", g, " flow ", c.get("flow", 0.0))
	for box in app.find_children("CityJobs", "", true, false): for a in box.get_children(): if a is ScrollContainer: a.set_deferred("scroll_vertical", down)
	await shot(name)
func both(c, name):
	await look(c, name + "1", {"Births": true})
	await look(c, name + "2", {"Population growth": true, "Deaths": true})
	if name == "late": await look(c, "late3", {"Migration": true}, 1080)
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.choose(0)
	app.open("Setup")
	app.world_seed = 78
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.quick = true
	app.quick_fight = true
	app.quick_turns = true
	if app.cine: app.end_cinematic()
	var sim = app.sim
	app.g.cycle = false
	if not sim.has("Fire"): sim.p.tech.append("Fire")
	app.select(sim.troops(0)[0].at)
	sim.found(sim.troops(0)[0])
	var c = sim.towns(0)[0]
	for t in 2: await app.next_turn()
	if OS.get_environment("ONLY") == "": await both(c, "camp")
	for step in [["town", 7, 10], ["late", 12, 18]]:
		for k in sim.lore.nodes: if sim.lore.nodes[k].age < step[1] and k not in sim.p.tech: sim.p.tech.append(k)
		sim.p.age = step[1]
		c.roving = false
		c.born = sim.turn - 40
		sim.p.target = ""
		for k in sim.BUILD: if k not in sim.WONDERS and k not in c.built and k != "Palace" and sim.has(sim.BUILD[k][0]) and not sim.CIVS.any(func(x): return x[5] == k) and sim.Clans.teacher(k) < 0 and k not in ["Hearth", "National bank"] and sim.allowed(k, c): c.built.append(k)
		c.pop = step[2]
		c.people = step[2] + 0.1
		c.census = step[2]
		for i in sim.world.patch(c.at, 2 if step[1] < 8 else 3): if sim.world.tiles[i].owner < 0: sim.world.tiles[i].owner = 0
		sim.claim_land()
		sim.shifts.clear()
		sim.work_cache.clear()
		if sim.towns(0).size() == 1:
			var far = sim.world.patch(c.at, 5).filter(func(i): return sim.world.near(i, c.at) > 3.5 and not sim.world.tiles[i].water and sim.world.tiles[i].kind == "Plains")[0]
			var s = sim.spawn(0, "Settler", far)
			s.mp = 2
			print("second town ", sim.found(s))
			sim.towns(0)[-1].pop = 6
		for t in 3:
			sim.next_turn()
			quiet()
		if step[1] > 8: c.focus = "Food"
		if OS.get_environment("ONLY") in ["", step[0]]: await both(c, step[0])
	print("DONE")
	quit()
