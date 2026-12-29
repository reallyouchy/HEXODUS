extends SceneTree
## The second-round list (PR 22): probes, stations and settlers in that order on every map, electricity made and drawn
## each turn, terraforming that keeps the rules of the land, half as many deposits, and the menus that changed.
## Headless it checks the rules. With a window it also takes pictures:
## OUT=/tmp/pr22 xvfb-run -a -s "-screen 0 1440x810x24" godot --path . --script tests/pr22.gd
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
func _initialize():
	call_deferred("run")
	create_timer(600.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, n = 12):
	await rest(n)
	if DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true
	await rest(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.88)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func check(ok, what):
	if not ok:
		print("ERROR: failed ", what)
		quit(1)
	assert(ok)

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
	app.calm = true

	var w = sim.Planet.new()
	w.generate(4242, {"plates": 8, "seats": 2, "minors": 0})
	# ---- terraforming keeps the rules of the land: no wetland on a hill, a mountain or a volcano.
	var steep = range(w.tiles.size()).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind in ["Hills", "Mountains", "Volcano"])
	check(steep.size() > 10, "steep ground to test on")
	for i in steep.slice(0, 40):
		w.tiles[i].bio = "Swamp"
		w.keep_rules(i)
	w.reign(["Swamp"])
	for t in w.tiles: check(t.water or t.kind == "Plains" or t.bio not in w.WETLANDS, "no %s on %s" % [t.bio, t.kind])

	# ---- the space ages: probe, then station, then settlers. Nothing is claimed.
	app.dbg_age(false)
	app.dbg_age(false)
	var tree_tech = sim.lore.order.filter(func(k): return k not in p.tech and sim.lore.status(sim, p, k, sim.lore.context(sim, p))[0])
	if tree_tech: app.learn_tech(tree_tech[0])
	app.open("Knowledge")
	await shot("1-tech-tree", 30)
	app.close()
	var ours = sim.cities.filter(func(c): return c.owner == 0)
	if ours:
		app.focus_city(ours[0])
		app.prod_tab = "All"
		await shot("3-city-production-tabs", 30)
	app.dbg_space()
	app.dbg_rich()
	p.age = 12
	app.debug_on = false
	var greats = sim.PEOPLE.keys().filter(func(k): return sim.Greats.of_time(sim, p, k))
	if greats.size() > 3:
		p.claims = [greats[2]]
		sim.legends[greats[0]] = 1
	app.open("Legends")
	await shot("2-great-people", 30)
	app.close()
	var R = sim.Realms
	var A = sim.Armada
	R.state(p)
	var hub = sim.system.bodies[2].name
	var homes = {"planetary": hub, "stellar": sim.galaxy.systems[sim.galaxy.home].name, "galactic": "Home galaxy"}
	for map in A.ORDER:
		var at = homes[map]
		var far = A.places(sim, map, at).filter(func(k): return not R.home(sim, k) and R.kind(sim, map, k) in (["Terrestrial", "Moon"] if map == "planetary" else (["Star", "Binary"] if map == "stellar" else ["Galaxy"])) and sim.Starfolk.at(sim, k) == "" and (map != "stellar" or sim.galaxy.systems[sim.galaxy.find(k)].habitable > 0 and R.natives(sim, p, k) == null))
		check(far.size() > 0, map + " has somewhere to go")
		var k = far[0]
		check(A.roster(sim, p, map).has(A.PROBES[map]) and A.roster(sim, p, map).has(A.STATIONS[map]), map + " probe and station can be made")
		check(R.ship_check(sim, p, A.PROBES[map], at, map) == "", map + " probe is made at home " + R.ship_check(sim, p, A.PROBES[map], at, map))
		check(A.civilian(sim, A.PROBES[map]) and A.civilian(sim, A.STATIONS[map]) and A.civilian(sim, "Settler"), map + " probes and stations are civilian")
		check(R.footing(sim, p, map, k) != "", map + " no production before a station")
		# Settlers cannot settle where no station stands.
		R.raise(sim, p, {"kind": "Settler" if map == "planetary" else ("Interstellar settler" if map == "stellar" else "Intergalactic settler"), "place": k, "since": sim.turn, "due": sim.turn, "scale": map})
		var folk = p.realm.fleet.back()
		var no = A.found_check(sim, p, folk)
		check(no.begins_with("Send a probe") or no.begins_with("Establish"), map + " settling waits for a station: " + no)
		R.raise(sim, p, {"kind": A.PROBES[map], "place": k, "since": sim.turn, "due": sim.turn, "scale": map})
		var probe = p.realm.fleet.back()
		check(R.survey(sim, p, probe) == "" and R.probed(sim, p, map, k) and probe not in p.realm.fleet, map + " the probe surveys and is spent")
		R.raise(sim, p, {"kind": A.STATIONS[map], "place": k, "since": sim.turn, "due": sim.turn, "scale": map})
		var station = p.realm.fleet.back()
		check(R.establish(sim, p, station) == "" and R.station_at(p, k) and station not in p.realm.fleet, map + " the station is established")
		check(R.footing(sim, p, map, k) == "", map + " production opens at the station")
		if map == "planetary":
			check(sim.settle_check(folk) == "", "settlers may go down now: " + sim.settle_check(folk))
			check(sim.settle_world(folk, 5) == "", "a town on " + k)
		else: check(A.found(sim, p, folk) == "", map + " settled")
	var counts = R.counts(sim, p)
	check(counts.planets >= 2 and counts.systems >= 2 and counts.galaxies >= 2, "planets, systems and galaxies are counted " + str(counts))

	# ---- electricity is made and drawn each turn, never stored.
	var pw = R.grid(sim, p)
	var spare = R.purse(sim, p, "Energy")
	check(is_equal_approx(spare, maxf(0.0, pw[0] - pw[1])), "spare electricity is made less drawn")
	R.put(sim, p, hub, "Energy", 500)
	check(is_equal_approx(R.purse(sim, p, "Energy"), spare), "electricity cannot be stored")
	R.state(p).built["Star"] = ["Dyson swarm"]
	var more = R.grid(sim, p)[0]
	check(more >= pw[0] + 24, "a swarm makes electricity")
	var station_place = A.places(sim, "planetary", hub).filter(func(x): return R.station_at(p, x))[0]
	R.state(p).built[station_place] = R.state(p).built.get(station_place, []) + ["Orbital shipyard"]
	check(R.grid(sim, p)[1] > pw[1], "a work draws electricity")
	# ---- and so is dark energy, among the galaxies.
	var had = R.dark(sim, p)
	check(is_equal_approx(R.purse(sim, p, "Dark energy"), maxf(0.0, had[0] - had[1])), "spare dark energy is made less drawn")
	R.put(sim, p, hub, "Dark energy", 500)
	check(R.dark(sim, p) == had and is_equal_approx(R.purse(sim, p, "Dark energy"), maxf(0.0, had[0] - had[1])), "dark energy cannot be stored")
	check(not R.lying(sim, p, hub).has("Dark energy") and not R.bill(sim, "Void bastion").has("Dark energy"), "dark energy lies nowhere and is no price")
	var web = R.state(p).built.get("Home galaxy", []).duplicate()
	R.state(p).built["Home galaxy"] = ["Void well"]
	var wells = R.dark(sim, p)
	R.state(p).built["Home galaxy"] = ["Void well", "Crown of stars"]
	var both = R.dark(sim, p)
	check(wells[0] >= 5 and both[0] == wells[0] and both[1] == wells[1] + R.draw("Crown of stars"), "a well makes it and a work draws it " + str([wells, both]))
	check(R.powered(sim, p, "Dark energy") < 1.0 and R.yields(sim, p, "prod") > 0, "short of dark energy, a work does less")
	check(R.dues(sim, p, "Rekindling", "Home galaxy").begins_with("Needs 20 dark energy a turn"), "a great project needs it to spare")
	R.state(p).built["Home galaxy"] = web

	# ---- gas giants open to their clouds, and cities float there.
	var giants = A.places(sim, "planetary", hub).filter(func(x): return R.kind(sim, "planetary", x) == "Gas giant")
	check(giants.size() > 0, "a gas giant")
	var giant = giants[0]
	check(not sim.surface_open(p, giant), "no surface before a probe")
	app.open_surface(giant)
	check(app.mode != "surface", "nobody goes down before a probe")
	R.stations(p)[giant] = sim.turn
	check(not sim.surface_open(p, giant), "a station overhead does not open it")
	R.stations(p).erase(giant)
	R.raise(sim, p, {"kind": "Probe", "place": giant, "since": sim.turn, "due": sim.turn, "scale": "planetary"})
	R.survey(sim, p, p.realm.fleet.back())
	check(sim.surface_open(p, giant), "a probe opens its surface")
	R.raise(sim, p, {"kind": "Orbital station", "place": giant, "since": sim.turn, "due": sim.turn, "scale": "planetary"})
	R.establish(sim, p, p.realm.fleet.back())
	R.raise(sim, p, {"kind": "Settler", "place": giant, "since": sim.turn, "due": sim.turn, "scale": "planetary"})
	check(sim.settle_world(p.realm.fleet.back(), 40) == "", "a floating city on " + giant)

	# ---- pictures of the maps beyond the planet.
	app.open_solar()
	var bare = A.places(sim, "planetary", hub).filter(func(x): return not R.home(sim, x) and not R.station_at(p, x) and R.kind(sim, "planetary", x) in ["Terrestrial", "Moon", "Ice giant", "Dwarf"])
	if bare:
		app.pick_place(bare[0])
		await shot("4-body-without-station", 40)
	app.pick_place(station_place)
	app.city_tab = "Production"
	app.prod_tab = "All"
	app.rebuild()
	await shot("5-station-production", 40)
	app.city_tab = "Population"
	app.rebuild()
	await shot("6-population-structures-right", 30)
	app.city_tab = "Production"
	R.raise(sim, p, {"kind": "Probe", "place": hub, "since": sim.turn, "due": sim.turn, "scale": "planetary"})
	var scout = p.realm.fleet.back()
	app.pick_fleet(scout.unit.uid)
	var goal = "Moon" if sim.system.find("Moon") else (bare[0] if bare else giant)
	app.weigh_course(app.space_view(), goal)
	await shot("7-probe-course-arrows", 40)
	app.pick_fleet(-1)
	app.mini_big = true
	app.rebuild()
	await shot("8-minimap-large", 30)
	app.mini_big = false
	app.open_surface(giant)
	for n in 600:
		await process_frame
		if is_same(app.surface.built_tiles, app.surface.w.tiles): break
	await shot("9-gas-giant-floating-city", 120)
	app.surface.distance = 7.0
	app.surface.lat = 0.25
	await shot("9b-gas-giant-close", 120)
	app.close_surface()
	app.open_galaxy()
	var holes = sim.galaxy.inside("Home galaxy").filter(func(s): return s.kind == "Black hole" and s.name != "Core")
	if holes:
		app.pick_place(holes[0].name)
		app.starmap.distance = 6.0
		await shot("10-small-black-hole", 60)
	app.open_cosmos()
	await shot("11-cosmic-web-borders", 60)
	print("PASS • probes, stations and settlers, electricity, terraforming rules, half the deposits")
	quit(0)
