extends "res://tests/pr22.gd"
## One city in each of the fifteen ages, and the menus of this pass:
## OUT=/tmp/ages PART=ages xvfb-run -a -s "-screen 0 1440x810x24" godot --rendering-driver opengl3 --path . --script tests/ages_shots.gd
func settled_view(globe, n = 260):
	for k in n:
		await process_frame
		if is_same(globe.built_tiles, globe.w.tiles) and k > 120: break
func begin(seed_ = 78):
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.open("Setup")
	app.world_seed = seed_
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.guided = false
func know(p, age):
	p.tech = app.sim.lore.order.filter(func(t): return app.sim.lore.nodes[t].age <= age)
	p.age = age
	p.target = ""
## A grown city on flat green land beside water.
func city(pop):
	var sim = app.sim
	var w = sim.world
	know(sim.p, 4)
	var spots = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].owner < 0 and w.tiles[i].river < 0 and w.tiles[i].bio in ["Grassland", "Forest"] and absf(w.tiles[i].p.y) < 0.7 and not sim.crowded(i) and not sim.unit_at(i) and not sim.beast_at(i) and not sim.post_at(i))
	spots.sort_custom(func(a, b): return level_land(w, a) > level_land(w, b))
	for spot in spots.slice(0, 30):
		sim.spawn(0, "Settler", spot)
		sim.found(sim.unit_at(spot))
		var c = sim.city_at(spot)
		if c == null: continue
		c.pop = pop
		c.people = float(pop)
		c.census = pop
		c.roving = false
		c.first_age = 0
		c.built += ["Library", "Market", "Granary"]
		c.land = w.patch(c.at, 2)
		sim.claim_land()
		sim.refresh_vision(sim.p)
		return c
	return null
func level_land(w, i): return w.patch(i, 1).filter(func(j): return w.tiles[j].kind == "Plains" and not w.tiles[j].water and w.tiles[j].river < 0).size() * 10 + w.patch(i, 2).filter(func(j): return w.tiles[j].water).size()
func run():
	if OS.get_environment("PART") == "borders":
		await frontier()
		return
	if OS.get_environment("PART") == "ui":
		await screens()
		return
	await begin()
	var sim = app.sim
	var c = city(int(OS.get_environment("POP")) if OS.get_environment("POP") else 12)
	check(c != null, "a city stands")
	app.g.cycle = false
	var ages = range(15)
	if OS.get_environment("AGES"): ages = Array(OS.get_environment("AGES").split(",")).map(func(t): return int(t))
	for a in ages:
		know(sim.p, a)
		sim.refresh_vision(sim.p)
		app.update_map(true)
		app.select(-1, false)
		app.hud.visible = false
		app.atlas.visible = false
		app.g.focus(c.at, true)
		app.g.distance = float(OS.get_environment("FAR")) if OS.get_environment("FAR") else 4.0
		app.g.range_now = app.g.distance
		await settled_view(app.g)
		app.hud.visible = false
		app.atlas.visible = false
		await shot("age-%02d" % a, 20)
	quit(0)
func screens():
	await begin()
	var sim = app.sim
	var c = city(9)
	var w = sim.world
	know(sim.p, 6)
	c.job = "Temple"
	# A second people next door, and a crowd of units about the town.
	var far = w.patch(c.at, 5).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind == "Plains" and i not in w.patch(c.at, 4) and not sim.crowded(i))
	if far:
		sim.spawn(1, "Settler", far[0])
		sim.active = 1
		sim.found(sim.unit_at(far[0]))
		sim.active = 0
		var d = sim.city_at(far[0])
		if d:
			d.pop = 7
			d.land = w.patch(d.at, 2)
			d.owner = 1
	sim.spawn(0, "Spearmen", c.at)
	sim.spawn(0, "Settler", c.at)
	sim.spawn(0, "Archers", c.at)
	var ring = w.tiles[c.at].adj.filter(func(i): return not w.tiles[i].water)
	for n in ring.size(): sim.spawn(0, ["Hunter-gatherer", "Spearmen", "Merchant"][n % 3], ring[n])
	sim.claim_land()
	sim.refresh_vision(sim.p)
	app.update_map(true)
	app.g.focus(c.at, true)
	app.g.distance = 4.4
	app.g.range_now = 4.4
	await settled_view(app.g)
	app.select(-1, false)
	await shot("ui-1-units-and-borders", 20)
	app.g.distance = 9.0
	app.g.range_now = 9.0
	await settled_view(app.g)
	await shot("ui-2-borders-far", 20)
	app.g.distance = 4.0
	app.g.range_now = 4.0
	app.select(c.at)
	app.city_tab = "Population"
	app.rebuild()
	await settled_view(app.g)
	await shot("ui-3-population", 20)
	app.select(-1, false)
	know(sim.p, 7)
	sim.p.tech = sim.p.tech.filter(func(t): return t != sim.p.tech[-1] and t != sim.p.tech[-3])
	app.open("Knowledge")
	app.select_tech("Newspapers")
	await shot("ui-4-tree", 30)
	app.close()
	for part in ["Controls", "Taxes", "Saves"]:
		if part == "Saves":
			sim.save_game(app.Shelf.Saves.fresh(sim) if false else sim.Saves.fresh(sim), "Before the war with Rome")
			sim.save_game(sim.Saves.fresh(sim), "")
		app.open(part)
		await shot("ui-5-" + part.to_lower(), 20)
		app.close()
	quit(0)
func frontier():
	await begin()
	var sim = app.sim
	var c = city(8)
	var w = sim.world
	know(sim.p, 6)
	know(sim.players[1], 6)
	var far = w.patch(c.at, 5).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind in ["Plains", "Hills"] and i not in w.patch(c.at, 3) and not sim.crowded(i))
	far.sort_custom(func(a, b): return w.near(a, c.at) < w.near(b, c.at))
	sim.spawn(1, "Settler", far[0])
	sim.active = 1
	sim.found(sim.unit_at(far[0]))
	sim.active = 0
	var d = sim.city_at(far[0])
	d.owner = 1
	d.pop = 8
	d.land = w.patch(d.at, 2)
	for i in w.patch(c.at, 9): sim.p.seen[i] = 1
	sim.claim_land()
	sim.refresh_vision(sim.p)
	app.update_map(true)
	app.g.focus(w.tiles[c.at].adj.reduce(func(m, i): return i if w.near(i, d.at) < w.near(m, d.at) else m), true)
	for far_ in [5.5, 10.0]:
		app.g.distance = far_
		app.g.range_now = far_
		await settled_view(app.g)
		app.select(-1, false)
		await shot("frontier-%d" % int(far_), 20)
	quit(0)
