extends "res://tests/terraform.gd"
## Pictures of sky domes and remade worlds:
## OUT=/tmp/terra PART=home xvfb-run -a -s "-screen 0 1440x810x24" godot --rendering-driver opengl3 --path . --script tests/terraform_shots.gd
func settled_view(globe, n = 900):
	for k in n:
		await process_frame
		if is_same(globe.built_tiles, globe.w.tiles) and k > 200: break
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
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	var sim = app.sim
	var p = sim.p
	if OS.get_environment("PART") == "tree":
		# The knowledge tree in the second age, with one discovery under way.
		for t in sim.lore.order: if sim.lore.nodes[t].age < 2 and t not in p.tech and p.tech.size() < 14: p.tech.append(t)
		p.target = sim.lore.order.filter(func(t): return t not in p.tech and sim.lore.nodes[t].needs.all(func(n): return n in p.tech))[2]
		sim.lore.begin(sim, p, p.target)
		p.study[p.target] = sim.lore.price(p.target) * 0.4
		app.modal = "Knowledge"
		app.rebuild()
		await shot("t-tree", 60)
		quit(0)
		return
	var T = sim.Terraform
	var R = sim.Realms
	var w = sim.world
	for t in sim.lore.order: if t not in p.tech: p.tech.append(t)
	app.dbg_space()
	app.debug_on = false
	var hub = sim.system.bodies[2].name
	R.state(p).built["Star"] = ["Dyson swarm", "Dyson sphere"]
	for m in ["Aluminium", "Steel"]: sim.stash(p, m, 400)
	if OS.get_environment("PART") == "home":
		# A city in dry country, so that what the dome does can be seen.
		var dry = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].owner < 0 and absf(w.tiles[i].p.y) < 0.6 and not sim.crowded(i) and w.patch(i, 3).filter(func(j): return not w.tiles[j].water).size() > 32)
		dry.sort_custom(func(a, b): return w.patch(a, 4).filter(func(j): return w.tiles[j].bio == "Desert").size() > w.patch(b, 4).filter(func(j): return w.tiles[j].bio == "Desert").size())
		print("DBG dry sites ", dry.size())
		var c = null
		for spot in dry:
			if sim.unit_at(spot) or sim.beast_at(spot) or sim.post_at(spot): continue
			sim.spawn(0, "Settler", spot)
			var why = sim.found(sim.unit_at(spot))
			c = sim.city_at(spot)
			if c: break
			print("DBG ", why)
		c.pop = 14
		c.roving = false
		c.people = 14.0
		c.built += ["Library", "Market", "University", "Factory", "Spaceport", "Laboratory"]
		c.land = w.patch(c.at, 3)
		sim.claim_land()
		sim.refresh_vision(p)
		var at = w.tiles[c.at].adj.filter(func(i): return sim.improve_check(c, T.DOME, i) == "" and not w.tiles[i].get("oasis", false))[0]
		sim.improve(c, T.DOME, at)
		app.update_map(true)
		app.focus_city(c)
		app.g.distance = 11.0
		print("DBG city stands")
		await settled_view(app.g, 300)
		print("DBG drawn")
		await shot("a-before", 60)
		var ring = T.cover(sim, p, hub).keys()
		var give = func(k, pick, i, wide): print("DBG ", pick, " ", T.begin_local(sim, p, hub, k, pick, i, w, wide))
		give.call("Life", "Forest", at, true)
		sim.turn += 9
		sim.engineer_turn(p)
		var flat = ring.filter(func(i): return i != at and i != c.at and w.tiles[i].kind == "Plains" and w.tiles[i].river < 0 and not w.rings(c.at, 1).has(i))
		for e in [["Water", "Fill a lake", 0], ["Land", "Raise mountains", -1]]:
			var can = flat.filter(func(i): return sim.region_check(hub, e[0], e[1], i, w) == "")
			if can.is_empty(): continue
			var one = can[e[2]]
			give.call(e[0], e[1], one, false)
			for i in w.tiles[one].adj.filter(func(i): return i in can).slice(0, 2): give.call(e[0], e[1], i, false)
		sim.turn += 9
		sim.engineer_turn(p)
		while sim.turn % 4 != 1: sim.turn += 1
		app.redraw_land()
		app.atlas.show.res = false
		app.atlas.show.yield = false
		app.update_map(true)
		app.focus_city(c)
		app.select(-1, false)
		app.g.distance = 8.5
		while app.g.renewing or app.g.renew_job: await process_frame
		await shot("1-city-sky-dome", 200)
		app.g.focus(at, true)
		app.g.distance = 4.6
		app.hud.visible = false
		app.atlas.visible = false
		await shot("1b-dome-building", 500)
		app.hud.visible = true
		app.atlas.visible = true
		app.g.distance = 8.5
		app.focus_city(c)
		app.prod_tab = "Land"
		app.city_tab = "Production"
		app.shape_land("Life", "Jungle")
		await shot("2-city-shaping-menu", 60)
		if OS.get_environment("QUICK"):
			quit(0)
			return
		app.shaping = []
		R.stations(p)[hub] = sim.turn
		R.state(p).built[hub] = T.PLANTS.values()
		app.settle = null
		app.select(-1, false)
		app.g.distance = 20.0
		app.close_city() if app.has_method("close_city") else app.select(-1, false)
		app.g.full_sight = true
		app.dbg_reveal()
		await shot("h1-home-before", 200)
		for e in [["Water", "Raise the seas"], ["Land", "Raise mountain ranges"]]: print("DBG ", sim.engineer(hub, e[0], e[1]))
		sim.turn += 12
		sim.engineer_turn(p)
		while sim.turn % 4 != 1: sim.turn += 1
		var t0 = Time.get_ticks_msec()
		var many = sim.society.changed.size()
		app.redraw_land()
		print("DBG redraw of ", many, " tiles took ", Time.get_ticks_msec() - t0)
		t0 = Time.get_ticks_msec()
		app.update_map(true)
		print("DBG full map took ", Time.get_ticks_msec() - t0)
		var frames = 0
		var worst = 0
		while app.g.renewing or app.g.renew_job:
			var t1 = Time.get_ticks_msec()
			await process_frame
			worst = maxi(worst, Time.get_ticks_msec() - t1)
			frames += 1
		print("DBG land renewed over ", frames, " frames, longest ", worst, " ms, in all ", Time.get_ticks_msec() - t0)
		await shot("h2-home-after", 200)
	else:
		var place = sim.system.bodies.filter(func(b): return R.kind(sim, "planetary", b.name) == "Terrestrial" and not R.home(sim, b.name))[-1].name
		R.stations(p)[place] = sim.turn
		p.space.probed[place] = true
		R.put(sim, p, place, "Aluminium", 600)
		R.state(p).built[place] = T.PLANTS.values()
		app.open_surface(place)
		await settled_view(app.surface)
		var g2 = app.surface.w
		var flat = range(g2.tiles.size()).filter(func(i): return not g2.tiles[i].water and g2.tiles[i].kind == "Plains" and absf(g2.tiles[i].p.y) < 0.5)
		var first = flat[flat.size() / 2]
		var towns = [first]
		for i in flat: if towns.size() < 5 and towns.all(func(j): return g2.near(i, j) > 5.0): towns.append(i)
		for i in towns:
			R.raise(sim, p, {"kind": "Settler", "place": place, "since": sim.turn, "due": sim.turn, "scale": "planetary"})
			print("DBG ", sim.settle_world(p.realm.fleet.back(), i))
		sim.reshape(place, "Air", "Raise a sky dome", first, g2)
		pass_turns(sim, 5)
		sim.reshape(place, "Life", "Forest", first, g2, true)
		pass_turns(sim, 8)
		var by = T.cover(sim, p, place).keys().filter(func(i): return g2.rings(first, 1).has(i) == false and g2.tiles[i].kind == "Plains")
		for i in by.slice(0, 2): sim.reshape(place, "Water", "Fill a lake", i, g2)
		pass_turns(sim, 6)
		app.renew_ground()
		app.surface.focus(first, true)
		app.surface.distance = 9.0
		app.surface.range_now = 9.0
		await settled_view(app.surface)
		await shot("3-sky-dome-on-" + place.to_lower(), 200)
		app.pick_town(first)
		app.city_tab = "Production"
		await shot("4-town-menu", 60)
		app.close_surface()
		for e in [["Air", "Thicken"], ["Air", "Thicken"], ["Water", "Raise the seas"], ["Life", "Temperate"]]:
			sim.engineer(place, e[0], e[1])
			pass_turns(sim, 11)
		app.pick_place(place)
		app.city_tab = "Production"
		app.prod_tab = "Project"
		app.rebuild()
		await shot("5-station-menu", 60)
		app.prod_tab = "Units"
		app.rebuild()
		await shot("5b-station-craft", 30)
		app.engineer_ask("Land", "Archipelago")
		await shot("6-risk", 30)
		app.modal = ""
		app.open_surface(place)
		app.surface.focus(first, true)
		app.surface.distance = 17.0
		app.surface.range_now = 17.0
		await settled_view(app.surface)
		await shot("7-world-before", 200)
		app.close_surface()
		sim.engineer(place, "Land", "Archipelago")
		pass_turns(sim, 11)
		app.open_surface(place)
		app.surface.focus(first, true)
		app.surface.distance = 17.0
		app.surface.range_now = 17.0
		await settled_view(app.surface)
		await shot("8-world-after", 200)
		print("DBG towns left ", sim.outposts(p, place).size())
	print("PASS • pictures")
	quit(0)
