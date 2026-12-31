extends SceneTree
## Companies, herds and engines beside a town, under the real camera: do they fit the houses and the land?
## OUT=/tmp/shots [ERA=5,8,12] [SEED=78] xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 30 --rendering-driver opengl3 --script tests/stature.gd
const ERAS = {5: [9, ["Spearmen", "Archers", "Horsemen", "Settler", "Swordsmen", "Chariot"], ["Deer", "Wolves"]], 8: [16, ["Knights", "Pikemen", "Crossbowmen", "Merchant", "Swordsmen", "Trebuchet"], ["Wild horses", "Bear"]], 12: [24, ["Infantry", "Tank", "Artillery", "Helicopter", "Riflemen", "Air wing"], ["Deer", "Wolves"]]}
var app
var out = OS.get_environment("OUT")
func env(k, d): return OS.get_environment(k) if OS.get_environment(k) else d
func _initialize(): call_deferred("run")
func rest(n): for k in n: await process_frame
func shot(name, n = 3):
	RenderingServer.render_loop_enabled = true
	await rest(n)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.93)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name, " height ", snappedf(app.g.height(), 0.01), " prims ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
func quiet():
	app.sim.p.hailed = app.sim.players.map(func(f): return f.id)
	while app.cine:
		app.cine_then = Callable()
		app.end_cinematic()
	app.modal = ""
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.choose(0)
	app.open("Setup")
	app.world_seed = int(env("SEED", "78"))
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	quiet()
	var sim = app.sim
	var g = app.g
	var w = sim.world
	g.cycle = false
	if not sim.has("Fire"): sim.p.tech.append("Fire")
	app.select(sim.troops(0)[0].at)
	sim.found(sim.troops(0)[0])
	var c = sim.towns(0)[0]
	for id in Array(env("ERA", "5,8,12").split(",")).map(func(x): return int(x)):
		var era = ERAS[id]
		for k in sim.lore.nodes: if sim.lore.nodes[k].age < id and k not in sim.p.tech: sim.p.tech.append(k)
		sim.p.age = id
		c.roving = false
		c.born = sim.turn - 40
		sim.p.target = ""
		for k in sim.BUILD: if k not in sim.WONDERS and k not in c.built and k != "Palace" and sim.has(sim.BUILD[k][0]) and not sim.CIVS.any(func(x): return x[5] == k) and sim.Clans.teacher(k) < 0 and k not in ["Hearth", "National bank"] and sim.allowed(k, c): c.built.append(k)
		c.pop = era[0]
		c.people = era[0] + 0.1
		c.census = era[0]
		for i in w.patch(c.at, 2): if w.tiles[i].owner < 0: w.tiles[i].owner = 0
		sim.claim_land()
		sim.shifts.clear()
		sim.work_cache.clear()
		sim.units.clear()
		sim.beasts.clear()
		var near = w.tiles[c.at].adj.filter(func(i): return not w.tiles[i].water and w.tiles[i].kind != "Mountains")
		var far = w.patch(c.at, 2).filter(func(i): return i != c.at and i not in near and not w.tiles[i].water and w.tiles[i].kind != "Mountains")
		var spots = near + far
		for j in mini(era[1].size(), spots.size()): sim.spawn(0, era[1][j], spots[j])
		var left = spots.slice(era[1].size())
		for j in mini(era[2].size(), left.size()): preload("res://src/wildlife.gd").add(sim, era[2][j], left[j])
		sim.refresh_vision(sim.p)
		quiet()
		app.update_map(true)
		app.select(c.at, false)
		app.chosen = -1
		app.close()
		g.focus(c.at)
		g.distance = float(env("FAR", "4.6"))
		await rest(260)
		app.close()
		g.mark(-1)
		for n in app.get_children(): if n is CanvasLayer or n is Control: n.visible = false
		await shot("era%d_far" % id)
		g.distance = float(env("NEAR", "2.4"))
		g.focus(near[0])
		await rest(120)
		await shot("era%d_near" % id)
		for e in [["a", near[0]], ["b", near[1]], ["c", near[2 % near.size()]]]:
			g.distance = float(env("CLOSE", "1.5"))
			g.focus(e[1])
			await rest(110)
			await shot("era%d_%s" % [id, e[0]])
	print("DONE")
	OS.kill(OS.get_process_id())
