extends "res://tests/ages_shots.gd"
## However many rulers you have met, their row at the top right stays on the screen and slides when it is full.
## N=24 OUT=/tmp/row xvfb-run ... also saves a picture.
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.world_seed = 78
	app.map_size = 4
	var n_ = int(OS.get_environment("N")) if OS.has_environment("N") else 40

	app.set_count(n_)
	app.launch()
	for n in 2500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.guided = false
	var sim = app.sim
	var free = range(sim.world.tiles.size()).filter(func(i): return sim.world.tiles[i].kind == "Plains" and not sim.world.tiles[i].water)
	for f in sim.players:
		f.erase("dormant")
		while sim.towns(f.id).is_empty() and free:
			var at = free.pop_at((f.id * 97) % free.size())
			sim.spawn(f.id, "Settler", at)
			sim.active = f.id
			sim.p = f
			sim.found(sim.unit_at(at))
			sim.active = 0
			sim.p = sim.players[0]
	for f in sim.players: for c in sim.towns(f.id): sim.p.seen[c.at] = true
	print("PEOPLES ", app.sim.players.size(), " ", app.sim.players.filter(func(f): return app.sim.met(app.sim.p, f)).size())
	know(sim.p, 12)
	app.rebuild()
	for n in 6: await process_frame
	var slide = app.hud.get_node_or_null("Rulers")
	var shown = app.find_children("Ruler*", "Button", true, false).filter(func(b): return b.name != "Rulers")
	var slides = slide != null
	var good = shown.size() == n_ - 1
	if slide:
		good = good and slide.get_global_rect().position.x >= app.hud.get_child(0).get_global_rect().position.x and slide.get_global_rect().end.x <= app.hud.get_global_transform().origin.x + 1440.0 * app.hud.get_global_transform().get_scale().x
		slide.scroll_horizontal = 200
		await process_frame
		app.rebuild()
		for n in 6: await process_frame
		good = good and app.hud.get_node("Rulers").scroll_horizontal == 200
	else:
		for b in shown: good = good and b.position.x >= app.row_end and b.position.x + b.size.x <= 1424.0
	if OS.has_environment("OUT"):
		RenderingServer.render_loop_enabled = true
		for n in 12: await process_frame
		DirAccess.make_dir_recursive_absolute(OS.get_environment("OUT"))
		root.get_texture().get_image().save_jpg(OS.get_environment("OUT") + "/row.jpg")
	print(("PASS" if good else "FAIL"), " • ", shown.size(), " rulers in the row, ", "sliding" if slides else "all in sight")
	quit(0 if good else 1)
