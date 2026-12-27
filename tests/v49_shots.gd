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
	# A disaster standing on the map for its turn, and what it leaves the turn after.
	for kind in sim.hazards.HARM:
		if want.is_empty() or "peril_" + kind not in want: continue
		var best = town.at
		for i in sim.world.patch(town.at, 7):
			if i != town.at and not sim.world.tiles[i].water and sim.hazards.risk(sim.world, i).has(kind): best = i
		if best == town.at and kind != "Plague":
			for i in sim.world.tiles.size():
				if sim.hazards.risk(sim.world, i).has(kind) and not sim.world.tiles[i].has("natural_id") and absf(sim.world.tiles[i].p.y) < 0.8: best = i
		for i in sim.world.patch(best, 8):
			p.seen[i] = true
			p.vision[i] = true
		var rng = RandomNumberGenerator.new()
		rng.seed = 3
		sim.hazards.strike(sim, kind, sim.hazards.nearest(sim, best), best, 1, rng)
		app.g.focus(best, true)
		app.g.distance = 6.0
		app.g.fixed_hour = 0.7
		app.staged = sim.hazards.recent.back()
		app.scene("disaster", app.stage_spot(app.staged), kind, app.staged.msg, "sting", kind)
		await shot("strike_" + kind, 260)
		app.end_cinematic()
		app.g.calamity.clear()
		app.update_map(true)
		app.g.rebuild()
		await shot("stands_" + kind, 240)
		sim.turn += 1
		sim.options.disasters = 0
		sim.hazards.play_round(sim)
		app.g.rebuild()
		await shot("after_" + kind, 200)
	for what in ["meet", "war"]:
		if not on(what): continue
		app.close()
		app.play_scenes([[what, 1, "", "", "", ""]])
		if what == "war": await shot(what + "_banners", 150)
		RenderingServer.render_loop_enabled = false
		for n in 6000:
			await process_frame
			if not app.cine or app.cine_t > 9.0: break
		RenderingServer.render_loop_enabled = true
		await shot(what + "_ruler", 1)
		app.end_cinematic()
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
	if on("realms"):
		# Every people, city states and clans in sight, with coins and badges close together.
		for i in sim.world.tiles.size(): sim.see(p, i, 0)
		sim.p.vision = {}
		for i in sim.world.tiles.size(): sim.p.vision[i] = true
		for c in sim.cities: c.pop = 8
		app.sim.claim_land()
		app.update_map(true)
		app.rebuild()
		for k in 2:
			var c = [town, sim.cities.filter(func(q): return q.owner == 1)[0]][k] if sim.cities.any(func(q): return q.owner == 1) else town
			app.g.focus(c.at, true)
			app.g.range_now = 7.0
			app.g.distance = 7.0
			await shot("realm_%d" % k, 60)
		for q in sim.posts:
			if q.type != "Envoy": continue
			app.g.focus(q.at, true)
			await shot("state", 60)
			break
		for b in sim.beasts:
			if not b.has("tribe"): continue
			app.g.focus(b.at, true)
			await shot("camp", 60)
			break
	if on("fight"):
		var spot = sim.world.tiles[town.at].adj.filter(func(j): return not sim.world.tiles[j].water and sim.unit_at(j) == null)
		var mine = sim.spawn(0, "Swordsmen", spot[0])
		var other = sim.spawn(1, "Spearmen", spot[1])
		mine.at = spot[0]
		other.at = spot[1]
		other.hp = 80
		mine.hp = 90
		other.fortified = true
		p.war.append(1)
		sim.players[1].war.append(0)
		sim.refresh_vision(p)
		app.update_map(true)
		app.g.focus(other.at, true)
		app.select(mine.at)
		await rest(40)
		root.warp_mouse(app.g.screen(other.at, 0.1))
		await shot("fight", 40)
		app.select(-1)
	if on("roads"):
		# One spoke of each kind of road, out from the town.
		var kinds = ["Path", "Stone road", "Road", "Highway", "Railroad"]
		var n = 0
		for a in sim.world.tiles[town.at].adj:
			if sim.world.tiles[a].water or n > 4: continue
			var at = a
			var from = town.at
			for k in 3:
				sim.world.tiles[at].road = kinds[n]
				var on_ = sim.world.tiles[at].adj.filter(func(j): return not sim.world.tiles[j].water and j != from and sim.world.tiles[j].get("road", "") == "" and j not in sim.world.tiles[from].adj)
				if on_.is_empty(): break
				from = at
				at = on_[0]
			n += 1
		for i in sim.world.patch(town.at, 5): sim.see(p, i, 0)
		app.update_map(true)
		app.g.focus(town.at, true)
		app.g.distance = 5.0
		app.g.range_now = 5.0
		await shot("roads", 90)
		var far = sim.world.tiles.find(sim.world.tiles.filter(func(t): return t.get("road", "") == "Highway")[0])
		app.g.focus(far, true)
		app.g.distance = 2.6
		await shot("roads_near", 90)
	if on("players"):
		app.open("Setup")
		app.setup_tab = 1
		app.set_count(8)
		await shot("players8")
		app.set_count(4)
		app.tint_seat(1)
		await shot("players")
	print("DONE")
	quit()
