extends "res://tests/food_names_shots.gd"
## Pictures of what 0.63 changed: the council halls of the three space ages and the page of a structure that goes out of use. OUT is the folder.
## OUT=/tmp/shots xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --rendering-driver opengl3 --script tests/v63_halls.gd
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
	app.open("Setup")
	app.world_seed = 78
	app.launch()
	await ready_()
	app.close()
	var sim = app.sim
	for f in sim.players:
		for i in sim.world.tiles.size(): f.seen[i] = true
	var ages = Array(OS.get_environment("AGES").split(",", false)).map(func(x): return int(x))
	for age in ages if ages else [12, 13, 14]:
		for k in sim.lore.order: if sim.lore.nodes[k].age <= age and not sim.has(k): sim.p.tech.append(k)
		sim.p.age = age
		app.open("Diplomacy")
		for n in 90: await process_frame
		await snap("hall_%d" % age)
	app.close()
	print("OK v63_halls")
	quit()
