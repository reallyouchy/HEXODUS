extends "res://tests/food_names_shots.gd"
## Pictures of the council halls from the Information age on. OUT is the folder, AGES a few of 0 to 14. FULL=1 keeps the seats of the world's
## peoples in every hall, so that only the halls differ.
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
	var full = OS.get_environment("FULL") == "1"
	for f in sim.players: for i in sim.world.tiles.size(): f.seen[i] = true
	var ages = Array(OS.get_environment("AGES").split(",", false)).map(func(x): return int(x))
	for age in ages if ages else [11, 12, 13, 14]:
		for k in sim.lore.order: if sim.lore.nodes[k].age <= (mini(age, 11) if full else age) and not sim.has(k): sim.p.tech.append(k)
		sim.p.age = age
		app.open("Diplomacy")
		for n in 90: await process_frame
		await snap("%s_%d" % ["full" if full else "hall", age])
	app.close()
	print("OK v63_halls")
	quit()
