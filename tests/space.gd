extends SceneTree
## The maps beyond the planet, played through the real controller: units, reach, ways, fights, sieges, weapons, people,
## purchases, trade and every button of the debug panel. OUT=/tmp/shots xvfb-run -a godot --path . --script tests/space.gd
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
func _initialize():
	call_deferred("run")
	create_timer(400.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, n = 12):
	await rest(n)
	if DisplayServer.get_name() == "headless": return
	# Only what is kept is drawn. Run with --fixed-fps 60, so that waits still count as time.
	RenderingServer.render_loop_enabled = true
	await rest(3)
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
	# The first camp breaks up after some turns and its goods go with the band, so this one is young for good.
	for c in sim.towns(0): c.born = 9999
	app.dbg_space()
	app.dbg_rich()
	p.age = 12
	app.calm = true
	app.debug_on = false
	var R = sim.Realms
	var A = sim.Armada
	var T = sim.Townships
	var D = app.SpaceDebug
	var foe = sim.players[1]
	R.state(p)
	R.state(foe)
	var hub = sim.system.bodies[2].name
	for m in ["Aluminium", "Energy", "Helium-3", "Antimatter"]: R.put(sim, p, hub, m, 400)
	var ring_ = {"planetary": hub, "stellar": sim.galaxy.systems[sim.galaxy.home].name, "galactic": "Home galaxy"}
	var opens = {"planetary": app.open_solar, "stellar": app.open_galaxy, "galactic": app.open_cosmos}
	var weapon = {"planetary": "World breaker", "stellar": "Nova bomb", "galactic": "Galaxy breaker"}
	for map in A.ORDER:
		opens[map].call()
		var at = ring_[map]
		check(app.scale_now() == map, map + " map open")
		# Every craft of the age can be had, and every one has a look and a sign.
		var kinds = A.roster(sim, p, map)
		check(kinds.filter(func(k): return A.spec(sim, k)[2] > 0).size() >= 3, map + " warships " + str(kinds))
		for k in kinds + A.arsenal(sim, map): check(sim.Emblems.ICONS.has(k) and app.orrery.craft(app.orrery.craft_kind(k), Color.RED).get_child_count() > 0, k)
		check(R.build(sim, p, A.YARD[map], at) == "", "yard")
		D.finish(sim, p, at)
		check(A.YARD[map] in R.stands(p, at), "yard stands")
		var many = p.realm.fleet.size()
		p.stock.Gold = 5000
		check(R.buy(sim, p, kinds.back(), at, map) == "" and p.realm.fleet.size() == many + 1, "buy a ship " + R.buy_check(sim, p, kinds.back(), at, map))
		# The longest-legged warship goes to the farthest place there is a way to, stop by stop.
		var ship = p.realm.fleet.back()
		check(ship.scale == map, "scale")
		app.pick_fleet(ship.unit.uid)
		app.rebuild()
		var near = A.within(sim, ship)
		check(near.size() > 0, "within " + map)
		var began = Time.get_ticks_msec()
		var goal = ""
		var stops = []
		for k in A.places(sim, map, at):
			var w = A.way(sim, p, ship, k)
			if w.size() > stops.size() and w.size() < 5: stops = w; goal = k
		print(map, " reach ", near.size(), " of ", A.places(sim, map, at).size(), "   far ", goal, " ", stops, "  ", (Time.get_ticks_msec() - began) / A.places(sim, map, at).size(), " ms a way")
		app.weigh_course(app.space_view(), goal)
		await shot("reach_" + map, 40)
		# A storm that happens to rage holds every ship back.
		sim.options.tempests = []
		# What was bought waits a turn.
		check(A.send(sim, p, ship, goal) != "", "a bought craft waits")
		ship.berth = -1
		check(A.send(sim, p, ship, goal) == "", "send " + A.send_check(sim, p, ship, goal))
		app.redraw_realm()
		app.rebuild()
		await shot("under_way_" + map)
		for n in 120:
			if not ship.to: break
			sim.turn += 1
			if sim.turn >= ship.due: A.arrive(sim, p, ship)
		check(ship.at == goal, "arrived")
		# People: a settled place grows, is worked and pays.
		var spot = near.filter(func(k): return not R.home(sim, k) and sim.Starfolk.at(sim, k) == "" and R.kind(sim, map, k) in (["Terrestrial", "Moon"] if map == "planetary" else ["Star", "Binary", "Galaxy"]) and (map != "stellar" or sim.galaxy.systems[sim.galaxy.find(k)].habitable > 0))
		if spot.is_empty(): spot = A.places(sim, map, at).filter(func(k): return not R.home(sim, k) and sim.Starfolk.at(sim, k) == "" and R.kind(sim, map, k) in (["Terrestrial", "Moon"] if map == "planetary" else ["Star", "Binary", "Galaxy"]) and (map != "stellar" or sim.galaxy.systems[sim.galaxy.find(k)].habitable > 0 and R.natives(sim, p, k) == null))
		D.survey(sim, p, map, spot[0])
		D.spawn(app, 0, "Settler", map, spot[0])
		var folk = p.realm.fleet.back()
		if map == "planetary": check(sim.settle_world(folk, 5) == "", "settle world")
		else: check(A.found(sim, p, folk) == "", "found " + map)
		check(T.lived(sim, p, map, spot[0]), "lived")
		var was = T.people(sim, p, map, spot[0])
		T.set_focus(sim, p, map, spot[0], "Mining")
		T.turn(sim, p)
		check(T.people(sim, p, map, spot[0]) > was, "grows")
		if map == "galactic": check(T.makes(sim, p, map, spot[0]).get("Dark energy", 0.0) > 0.0, "gathers dark energy")
		else: check(not R.lying(sim, p, spot[0]).is_empty() or R.state(p).stores.has(spot[0]), "pays")
		app.fleet_sel = -1
		app.pick_place(spot[0])
		for tab in ["Production", "Population", "Trade"]:
			app.city_tab = tab
			app.rebuild()
			await shot("place_%s_%s" % [map, tab.to_lower()], 5)
		app.city_tab = "Production"
		# Trade between two places of the same map.
		D.spawn(app, 0, "Merchant", map, at)
		var trader = p.realm.fleet.back()
		R.put(sim, p, spot[0], "Iron", 20)
		check(R.open_route(sim, p, trader, spot[0]) == "", "route " + R.route_check(sim, p, trader, spot[0]))
		# War: their fleet, their works, their people, and the place is ours.
		var theirs = near.filter(func(k): return k != spot[0] and not R.home(sim, k) and R.kind(sim, map, k) not in ["Star" if map == "planetary" else "-", ""] and (map != "stellar" or R.natives(sim, p, k) == null and sim.sky(k).bodies))[0]
		p.war.clear()
		foe.war.clear()
		D.own(sim, foe, map, theirs)
		D.survey(sim, p, map, theirs)
		D.raise(sim, foe, theirs, A.GUARDS.keys()[A.ORDER.find(map)])
		D.spawn(app, 1, "Orbital fleet", map, theirs)
		D.spawn(app, 0, {"planetary": "Mass driver barge", "stellar": "Battle station", "galactic": "Void dreadnought"}[map], map, at)
		ship = p.realm.fleet.back()
		check(A.foes(sim, p, ship, theirs).is_empty(), "peace")
		A.wage(sim, p, foe, "test")
		app.pick_fleet(ship.unit.uid)
		app.pick_place(at)
		app.weigh_course(app.space_view(), theirs)
		await shot("attack_" + map, 40)
		ship.at = theirs
		for n in 40:
			if A.holds(sim, p, map, theirs): break
			ship.erase("spent")
			ship.unit.hp = 100
			var why = A.strike(sim, p, ship, theirs)
			check(why == "", "strike " + why)
		check(A.holds(sim, p, map, theirs) and not A.holds(sim, foe, map, theirs), "captured")
		# The great weapon: no yard, no platform, no shot. Beside a warship it fires, once.
		D.spawn(app, 0, weapon[map], map, at)
		var arm = p.realm.fleet.back()
		arm.at = theirs
		ship.at = at
		p.realm.built.erase(theirs)
		check(sim.Doom.ready(sim, p, arm) != "", "needs a platform")
		ship.at = theirs
		var mark = (A.within(sim, arm) + [arm.at]).filter(func(k): return k != spot[0] and k not in [at])
		for k in mark: D.survey(sim, p, map, k)
		mark = sim.Doom.prey(sim, p, arm).filter(func(k): return k != spot[0] and k != theirs)
		check(mark.size() > 0, "weapon has prey on " + map)
		app.pick_fleet(arm.unit.uid)
		app.pick_place(theirs)
		app.doom_aiming()
		await shot("weapon_" + map, 30)
		app.doom_aim = false
		check(sim.Doom.fire(sim, p, arm, mark[0]) == "" and arm not in p.realm.fleet, "fired")
		sim.dooms.clear()
		app.fleet_sel = -1
		# Every debug button, on every map.
		opens[map].call()
		app.pick_place(spot[0])
		app.debug_on = true
		app.rebuild()
		await shot("debug_" + map, 5)
		for tab in 6:
			D.tab = tab
			app.rebuild()
			var n = 0
			while true:
				var panel = app.hud.find_child("SpaceDebug", true, false)
				if panel == null: break
				var buttons = panel.find_children("*", "Button", true, false).slice(6).filter(func(b): return b.text not in ["Home world", "+20 turns", "+5 turns"])
				if n >= buttons.size(): break
				var label = buttons[n].text
				if not label.ends_with("▾"): buttons[n].pressed.emit()
				await process_frame
				n += 1
				if app.modal: app.close()
				if app.mode not in ["solar", "galaxy", "cosmos"] or app.scale_now() != map: opens[map].call()
		app.debug_on = false
		D.tab = 0
		opens[map].call()
	# A city below, struck without a war, which starts one.
	app.open_solar()
	p.war.clear()
	foe.war.clear()
	app.dbg_reveal()
	if sim.towns(1).is_empty():
		var stood = sim.units.filter(func(u): return u.owner == 1)[0].at
		var settler = sim.spawn(1, "Settler", stood)
		sim.active = 1
		sim.p = foe
		for i in sim.world.tiles.size():
			settler.at = i
			settler.mp = 2
			sim.found(settler)
			if sim.towns(1): break
			settler.at = stood
		sim.active = 0
		sim.p = p
		check(sim.towns(1).size() == 1, "a town to aim at")
	for c in sim.towns(1): p.seen[c.at] = true
	D.spawn(app, 0, "Space laser", "planetary", hub)
	var beam = p.realm.fleet.back()
	D.spawn(app, 0, "Orbital fleet", "planetary", hub)
	app.pick_fleet(beam.unit.uid)
	await shot("laser", 20)
	var town = sim.towns(1)[0]
	check(sim.Doom.fire(sim, p, beam, hub, town) == "" and 1 in p.war and beam in p.realm.fleet, "laser " + sim.Doom.check(sim, p, beam, hub, town))
	sim.dooms.clear()
	# The others live out here too, for a while.
	foe.projects = p.projects.duplicate()
	foe.tech = p.tech.duplicate()
	for m in ["Aluminium", "Energy", "Antimatter"]: R.put(sim, foe, hub, m, 200)
	for n in 12:
		sim.next_turn()
		if sim.winner >= 0: break
	print("their fleet ", foe.realm.fleet.map(func(s): return [s.unit.kind, s.scale, s.at]), " works ", foe.realm.built.keys())
	# Kept and brought back.
	var again = sim.to_bytes()
	check(again.size() > 0, "saves")
	print("PASS • space maps")
	quit()
