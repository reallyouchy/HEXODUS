extends SceneTree
## Stills of menus and maps from one rich campaign, and a check that every menu opens. SHOTS picks some of: title, menus, land, space.
## OUT=/tmp/shots SHOTS=space xvfb-run -a godot --path . --script tests/pass_shots.gd
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var want = OS.get_environment("SHOTS").split(",") if OS.get_environment("SHOTS") else ["title", "menus", "land", "space"]
func _initialize():
	call_deferred("run")
	# Whatever goes wrong, never hang.
	create_timer(150.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, n = 4):
	await rest(n)
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.88)
	print("SHOT ", name)
func run():
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	if "title" in want: await shot("title", 20)
	app.unpicked = false
	app.open("Setup")
	if "title" in want:
		for k in 5:
			app.setup_tab = k
			app.rebuild()
			await shot("setup%d" % k)
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.dbg_rich()
	var sim = app.sim
	var p = sim.p
	p.tech = sim.lore.order.duplicate()
	if sim.towns(0).is_empty(): sim.found(sim.units.filter(func(u): return u.owner == 0)[0])
	if sim.towns(0).is_empty():
		print("no town; mode ", app.mode, " modal ", app.modal, " units ", sim.units.map(func(u): return [u.owner, u.kind]).slice(0, 12), " cities ", sim.cities.size())
		quit(1)
		return
	var town = sim.towns(0)[0]
	p.tech = sim.lore.order.duplicate()
	p.age = 12
	app.dbg_meet()
	p.stock.Gold = 420
	p.bank = 60
	town.pop = 9
	sim.refresh_vision(p)
	app.update_map(true)
	app.select(town.at)
	if "menus" in want:
		for k in ["Economy", "Knowledge", "Government", "Culture", "Religion", "Diplomacy", "Environment", "Military", "Legends", "Chronicle", "Intelligence", "Currency", "World coin", "Settings", "Field Guide", "Paths", "Congress", "Council", "Self"]:
			app.open(k)
			await shot("menu_" + k.replace(" ", "_"))
			app.close()
		p.tech = p.tech.slice(0, 40)
		p.age = 4
		app.open("Knowledge")
		await shot("menu_Knowledge_early")
		app.close()
	if "land" in want:
		app.settle = town
		town.job = ""
		sim.enqueue("Spearmen", town)
		app.select(town.at)
		await shot("city", 12)
		app.city_tab = "Trade"
		app.rebuild()
		await shot("city_trade")
		app.study_open = true
		app.rebuild()
		await shot("study")
		app.study_open = false
		app.settle = null
		var free = sim.world.patch(town.at, 4).filter(func(i): return not sim.world.tiles[i].water and sim.unit_at(i) == null and sim.world.tiles[i].kind not in ["Mountains", "Volcano"])
		p.war.append(1)
		sim.players[1].war.append(0)
		var at = free[-1]
		var by = free.filter(func(i): return sim.world.near(i, at) > 1.5 and sim.world.near(i, at) < 2.4)[0]
		var bow = sim.spawn(0, "Archers", at)
		var u = sim.spawn(1, "Swordsmen", by)
		bow.mp = 2
		sim.refresh_vision(p)
		app.update_map(true)
		app.select(at)
		assert(app.actor == bow)
		app.g.focus(by, true)
		app.g.distance = 6.0
		app.g.range_now = 6.0
		# The pointer rests on the enemy.
		for k in 8:
			app.atlas.hovered = by
			app.atlas.last_mouse = app.g.screen(by, 0.0)
			app.atlas.queue_redraw()
			await process_frame
		print("path of fire ", app.atlas.firing([by]), " reach ", sim.Warfare.reach(sim, bow))
		await shot("shot_arc", 1)
		app.play_raids([{"victim": 0, "from": by, "to": at, "uid": u.uid, "kind": "Swordsmen", "text": "Swordsmen of Rome struck your archers for 12"}, {"victim": 0, "from": by, "to": at, "uid": -1, "kind": "Archers", "text": "Archers"}], [])
		for k in 60:
			await process_frame
			if app.g.troops.squads.has(u.uid) and app.g.troops.squads[u.uid].has("act") and app.g.troops.squads[u.uid].act.f > 0.35: break
		await shot("raid", 1)
		app.skip_raids()
		await rest(5)
		for k in sim.UNITS:
			if sim.UNITS[k][7] == "Space": continue
			for f in [0.1, 0.4, 0.7]: assert(app.g.clash.pose(app.g.clash.row(sim, k)[0], f, 2, 4.0).size() == 5)
			if sim.UNITS[k][2] > 0 and sim.UNITS[k][7] not in ["Air", "Missile"] and not app.g.clash.STYLE.has(k): print("no style of its own: ", k)
	if "space" in want:
		if sim.p.projects is Array: for k in sim.Projects.ROAD: if k not in p.projects: p.projects.append(k)
		app.open_solar()
		await shot("solar", 12)
		var rock = app.orrery.system.bodies.filter(func(b): return b.kind == "Terrestrial" and not b.home)[0].name
		app.pick_place(rock)
		app.orrery.distance = app.orrery.size_of(rock) * 3.0
		app.orrery.eased = app.orrery.distance
		await shot("rock", 60)
		var home_ = app.orrery.system.home_body()
		app.pick_place(home_)
		app.orrery.eased = app.orrery.size_of(home_) * 3.0
		app.orrery.distance = app.orrery.eased
		await shot("home", 60)
		# The works and ships of space side by side, held up in front of the camera.
		var rack = Node3D.new()
		app.orrery.cam.add_child(rack)
		var n = 0
		for k in ["station", "collector", "gate", "probe", "ship", "warship", "battery", "mine", "scoop", "synchrotron"]:
			var c = app.orrery.craft(k, Color("e0503a"))
			c.position = Vector3((n % 5 - 2) * 0.33, 0.14 - (n / 5) * 0.34, -1.4)
			c.scale = Vector3.ONE * 0.26
			c.rotation = Vector3(0.45, 0.7, 0)
			rack.add_child(c)
			n += 1
		app.hud.visible = false
		await shot("craft", 4)
		app.hud.visible = true
		rack.queue_free()
		app.open_galaxy()
		app.starmap.eased = 46.0
		await shot("galaxy", 30)
		app.open_cosmos()
		app.webmap.distance = 70.0
		app.webmap.eased = 70.0
		await shot("web", 30)
		app.travel()
		app.webmap.eased = 24.0
		await shot("web_near", 5)
		app.go_home()
		await rest(3)
	print("OK pass_shots")
	quit()
