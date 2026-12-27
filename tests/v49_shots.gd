extends SceneTree
## Stills of what 0.49 changed. SHOTS picks some of the scenes below; without it all are taken.
## OUT=/tmp/shots SHOTS=label xvfb-run -a godot --path . --fixed-fps 60 --script tests/v49_shots.gd
var app
var sim
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var want = OS.get_environment("SHOTS").split(",") if OS.get_environment("SHOTS") else []
func _initialize():
	call_deferred("run")
	create_timer(6000.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
# Waiting frames are not drawn. This needs --fixed-fps, and has to go if a scene comes to depend on GPU particles.
func rest(n):
	RenderingServer.render_loop_enabled = false
	for k in n: await process_frame
	RenderingServer.render_loop_enabled = true
func shot(name, n = 30):
	await rest(n)
	for k in 4: await process_frame
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.9)
	print("SHOT ", name)
func on(k): return want.is_empty() or k in want
func start(tech = 30, age = 4):
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.launch()
	RenderingServer.render_loop_enabled = false
	for n in 3000:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	sim = app.sim
	app.dbg_rich()
	sim.p.tech = sim.lore.order.slice(0, tech)
	sim.p.age = age
	if sim.towns(0).is_empty(): sim.found(sim.units.filter(func(u): return u.owner == 0)[0])
	app.dbg_meet()
	sim.refresh_vision(sim.p)
	app.update_map(true)
func run():
	await start()
	var p = sim.p
	var town = sim.towns(0)[0]
	town.pop = 6
	if on("label"):
		town.built.append("City walls")
		town.hp = 40
		sim.enqueue("Spearmen", town)
		app.select(town.at)
		for k in ["Production", "Population", "Trade"]:
			app.city_tab = k
			app.rebuild()
			await shot("label_" + k, 40)
		app.select(-1)
	if on("tree"):
		app.open("Knowledge")
		app.queue_tech("Astronomy")
		app.open("Knowledge")
		app.find_tech("Paper")
		await shot("tree")
		app.fit_tree()
		await shot("tree_all")
		app.close()
		app.rebuild()
		await shot("tree_box")
	if on("gov"):
		p.gov = "Oligarchy"
		app.open("Government")
		await shot("gov")
		app.close()
	print("DONE")
	quit()
