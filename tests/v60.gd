extends "res://tests/space.gd"
## 0.60: governors over worlds and stations, settlers without a station, bought units, towns under domes, docked buildings,
## the head of the small map in space and orders in a governed city.
## OUT=/tmp/shots xvfb-run -a godot --path . --fixed-fps 60 --rendering-method gl_compatibility --script tests/v60.gd
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	var sim = app.sim
	var p = sim.p
	if sim.towns(0).is_empty(): sim.found(sim.units.filter(func(u): return u.owner == 0)[0])
	for c in sim.towns(0): c.born = 9999
	app.dbg_space()
	app.dbg_rich()
	p.age = 12
	app.calm = true
	app.debug_on = false
	var R = sim.Realms
	var G = sim.Governors
	var S = sim.Stewards
	R.state(p)
	var home = G.world(sim)
	if sim.towns(0).is_empty():
		var u = sim.troops(0)[0]
		u.at = range(sim.world.tiles.size()).filter(func(i): return sim.world.tiles[i].kind == "Plains" and sim.world.tiles[i].bio != "Ice" and sim.world.tiles[i].owner < 0 and not sim.world.waterway(i) and not sim.crowded(i) and not sim.post_at(i) and sim.world.tiles[i].get("natural_id", 0) <= 0 and not sim.beside_camp(i))[0]
		u.mp = 3
		check(sim.found(u) == "", "a camp is founded")
		sim.towns(0)[0].born = 9999
	var c = sim.towns(0)[0]
	c.camp = false
	c.roving = false
	c.pop = maxi(c.pop, 14)
	p.stock.Gold = 100000
	for m in ["Aluminium", "Energy", "Helium-3", "Antimatter", "Components"]: R.put(sim, p, home, m, 400)
	# Bought units wait a turn. Hired swords do not.
	var kinds = sim.UNITS.keys().filter(func(k): return sim.UNITS[k][7] == "Land" and sim.UNITS[k][2] > 0 and k not in sim.Intrigue.FLAGLESS and sim.buy_check(c, k) == "")
	check(kinds.size() > 0, "something to buy")
	check(sim.buy(c, kinds[0]) and sim.units.back().mp == 0, "a bought unit has no movement")
	var hired = sim.Intrigue.FLAGLESS.filter(func(k): return sim.buy_check(c, k) == "")
	if hired: check(sim.buy(c, hired[0]) and sim.units.back().mp > 0, "a mercenary marches at once")
	# A settler needs no station, neither at home nor where it is bound.
	p.projects.erase("Orbital station")
	p.realm.stations.clear()
	var moon = sim.system.bodies[2].moons[0].name
	p.space.probed[moon] = true
	check(R.buy(sim, p, "Settler", home, "planetary") == "", "a settler is bought")
	var ship = p.realm.fleet.back()
	check(R.send(sim, p, ship, moon).begins_with("Bought"), "it waits its turn")
	ship.berth = -1
	check(R.send(sim, p, ship, moon) == "", "it sets out without a station: " + sim.Armada.send_check(sim, p, ship, moon))
	ship.at = moon
	ship.to = ""
	check("station" not in sim.settle_check(ship), "nobody asks for a station")
	p.projects.append("Orbital station")
	# Governors: the whole home world, a station with nobody on it.
	for k in 2: if G.vacant(sim, p) > 0: G.recruit(sim, p)
	while p.governors.size() < 2: p.governors.append({"name": G.POOL.keys().filter(func(k): return not p.governors.any(func(g): return g.name == k))[0], "city": -1, "ready": 0, "xp": 0, "traits": []})
	p.age = 11
	check(home not in G.posts(sim, p), "the world is governed from the Planetary Age on")
	p.age = 12
	check(home in G.posts(sim, p), "the home world is a post")
	R.stations(p)[moon] = sim.turn
	check(moon in G.posts(sim, p), "a bare station is a post")
	var top = p.governors[0]
	check(G.post_far(sim, p, top, home) == "", "posted to the world")
	top.ready = sim.turn
	S.settle(sim, p)
	check(sim.towns(0).all(func(o): return S.run(o) == top.name or not S.fit(sim, o)), "runs every city")
	check(G.helper(sim, c) == top, "their crafts help every city")
	S.recall(sim, c)
	check(S.run(c) == "", "the player takes one back")
	S.hand_over(sim, c)
	check(S.run(c) == top.name, "and gives it again")
	# Orders of the player in a governed city.
	c.job = ""
	c.queue = []
	S.tend(sim, c)
	var theirs = c.job
	var k = sim.UNITS.keys().filter(func(u): return sim.UNITS[u][7] == "Land" and sim.can_queue(u, c) and u != theirs)[0]
	check(sim.enqueue(k, c) and (c.job == k or k in c.queue), "the player can queue there")
	for k2 in ["Settler", "Colonist"]: check(sim.allowed(k2, c) == ordinary(sim, c, k2), "%s as in any other city" % k2)
	var at_ = c.job
	S.tend(sim, c)
	check(c.job == at_, "the governor leaves the order alone")
	var far = p.governors[1]
	check(G.post_far(sim, p, far, moon) == "", "posted to a station")
	far.ready = sim.turn
	far.focus = "Industry"
	for m in ["Aluminium", "Components", "Energy", "Steel"]: R.put(sim, p, moon, m, 60)
	for n in 3: S.act(sim, p)
	check(R.queue(p, moon).size() > 0, "the governor of a station gives it work")
	var held = R.queue(p, moon).duplicate()
	S.far_keep(sim, p, moon, true)
	p.realm.yard.clear()
	S.act(sim, p)
	check(R.queue(p, moon).is_empty(), "nothing once the player keeps it")
	S.far_keep(sim, p, moon, false)
	# No bank beside a dam.
	var t = {"improvement": "Hydro dam", "levee": true, "river": 1, "water": false}
	check(sim.Highways.Dykes.rank(t) == 0, "a dam needs no levee")
	# The screens.
	app.select(c.at)
	await rest(60)
	app.settle = c
	app.city_tab = "Production"
	app.rebuild()
	await shot("governed", 60)
	app.ordering = true
	app.rebuild()
	await shot("governed_queue", 60)
	app.ordering = false
	app.to_government("Governors")
	await shot("governors")
	app.close()
	p.space.worlds[moon] = {"habitats": [], "names": {}} if not p.space.worlds.has(moon) else p.space.worlds[moon]
	R.state(p).built[moon] = ["Orbital shipyard", "Orbital bank", "World academy", "Orbital habitat", "Orbital battery", "Deflector array", "Solar collector"]
	app.open_solar()
	app.orrery.distance = 1.6
	app.pick_place(moon)
	app.orrery.distance = 1.2
	await shot("station", 120)
	var L = app.RealmUI.Lens
	for j in L.LENSES.size():
		L.pick(app, j)
		await rest(2)
	L.pick(app, 5)
	app.orrery.distance = 9.0
	await shot("lens", 60)
	app.lens_open = true
	app.rebuild()
	await shot("lens_menu")
	app.lens_open = false
	app.map_opts = true
	app.rebuild()
	await shot("options")
	app.map_opts = false
	L.pick(app, 0)
	# The camera keeps to a craft under way.
	ship.at = home
	ship.to = system_far(sim)
	ship.since = sim.turn - 1
	ship.due = sim.turn + 3
	app.orrery.furnish()
	app.pick_fleet(ship.unit.uid)
	await rest(200)
	check(app.orrery.chase and app.orrery.middle.distance_to(app.orrery.crew[ship.unit.uid].global_position) < 0.4, "the craft stays in the middle")
	await shot("transit")
	app.pick_fleet(-1)
	app.open_galaxy()
	for j in L.LENSES.size():
		L.pick(app, j)
		await rest(2)
	await shot("galaxy_lens")
	L.pick(app, 0)
	app.open_cosmos()
	for j in L.LENSES.size():
		L.pick(app, j)
		await rest(2)
	L.pick(app, 0)
	# Towns on another world stand on its ground.
	var rust = sim.system.part("Rust")
	p.space.probed[rust] = true
	p.space.sites[rust] = "Colony"
	app.open_solar()
	await rest(5)
	app.open_surface(rust)
	await rest(5)
	var w = app.surface.w
	var spots = range(w.tiles.size()).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind in ["Plains", "Flat", "Hills"])
	p.space.worlds[rust] = {"habitats": [spots[spots.size() / 2]], "names": {}}
	sim.Townships.folk(p)[rust] = {"n": 9.0, "focus": "Balanced"}
	app.place_habitats()
	check(app.surface.actors.get_children().any(func(n): return n is MultiMeshInstance3D and n.has_meta("town")), "a town is built as at home")
	app.surface.focus(spots[spots.size() / 2])
	app.surface.distance = 3.2
	app.surface.range_now = 3.2
	await shot("space_town", 400)
	L.next(app)
	await shot("space_ground_lens", 60)
	print("PASS • 0.60")
	quit(0)
func ordinary(sim, c, k):
	var was = c.get("run", [])
	c.erase("run")
	var can = sim.allowed(k, c)
	if was: c.run = was
	return can
func system_far(sim): return sim.system.part("Titanus")
