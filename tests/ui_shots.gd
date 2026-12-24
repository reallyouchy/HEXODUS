extends SceneTree
## Stills of the windows. SHOTS lists which: state, clan, civ, council, governors, city, verdict, war, guide, setup, visuals, map.
func _initialize(): call_deferred("run")
func shot(n, wait = 6):
	for k in wait: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://ui_%s.jpg" % n, 0.9)
	print("SHOT ", n)
func run():
	root.size = Vector2i(1440, 810)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	if "title" in OS.get_environment("SHOTS").split(","): await shot("title", 30)
	var want = OS.get_environment("SHOTS").split(",")
	app.open("Setup")
	if "setup" in want: await shot("setup")
	if "seats" in want:
		app.setup_tab = 1
		app.rebuild()
		await shot("seats")
	app.launch()
	for n in 900:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	var sim = app.sim
	app.dbg_rich()
	for k in ["Currency", "Writing", "Bronze", "Agriculture", "Fire", "Language", "Hierarchy"]: if k not in sim.p.tech: sim.p.tech.append(k)
	if sim.towns(0).is_empty():
		var s = sim.units.filter(func(u): return u.owner == 0 and u.kind in ["Settler", "Founder", "Hunter-gatherer"])
		if s: sim.found(s[0])
	for i in 9: sim.p.opinion[sim.players.size()] = 34
	for w in want:
		app.modal = ""
		match w:
			"visuals": app.open("Visuals")
			"state", "clan":
				var q = sim.posts.filter(func(x): return x.type == ("Envoy" if w == "state" else "Warden"))[0]
				app.partner = q.id
				app.response = ""
				app.open("Audience")
				for k in 90: await process_frame
			"civ":
				app.partner = 1
				app.open("Audience")
				for k in 90: await process_frame
			"council": app.open("Congress")
			"governors":
				app.gov_tab = "Governors"
				app.open("Government")
				app.gov_tab = "Governors"
				app.rebuild()
			"guide": app.open("Guide")
			"ency":
				for k in ["Satellite", "Sue the Tyrannosaurus", "Winged hussar", "Chichen Itza", "Mosque", "Farm", "Iron", "Wolves", "Hannibal", "Savannah", "Bronze", "Buddhism", "Durban"]:
					print("seek ", k, " ", app.Encyclopedia.seek(app, k))
					app.open("Field Guide")
					for n in 20: await process_frame
					await shot("ency_" + k.replace(" ", "_"))
			"map", "setup", "seats", "title": pass
			"galaxy":
				app.close()
				app.open_galaxy()
				for k in 30: await process_frame
			"city":
				app.close()
				if sim.towns(0): app.select(sim.towns(0)[0].at)
			"Production":
				app.settle = sim.towns(0)[0]
				app.open(w)
			_: app.open(w)
		if w not in ["setup", "seats", "title"]: await shot(w)
	quit()
