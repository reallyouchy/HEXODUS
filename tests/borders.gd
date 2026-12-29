extends SceneTree
## Territory on every map: worlds, stars, galaxies and the ground of a settled alien world.
## OUT=/tmp/shots xvfb-run -a godot --path . --fixed-fps 60 --script tests/borders.gd   Headless checks the rules only.
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var quick = OS.get_environment("RULES") != ""
func _initialize():
	call_deferred("run")
	create_timer(170.0 if quick else 500.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, n = 20):
	await rest(n if not quick else 2)
	if quick or DisplayServer.get_name() == "headless": return
	if is_instance_valid(app.notice): app.notice.queue_free()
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
func far(view, d, pitch = 1.0):
	view.distance = d
	view.eased = d
	view.pitch = pitch
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.space = {"outset": 3, "spread": 1, "home_look": 1, "ports": 2, "corsairs": 2}
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.debug_on = false
	var sim = app.sim
	var p = sim.p
	var D = app.SpaceDebug
	var foe = sim.players[1]
	var seat = p.stars.colonies.keys()[0]
	var gx = sim.galaxy
	# Each takes the stars nearest to their own, and all is seen.
	for f in [p, foe]:
		var own = gx.systems[gx.find(f.stars.colonies.keys()[0])]
		var free = gx.systems.filter(func(s): return not s.has("in") and gx.find(s.name) != gx.home and gx.polity_of(gx.find(s.name)) == null and not sim.Realms.held(sim, p, s.name) and not sim.Realms.held(sim, foe, s.name))
		free.sort_custom(func(a, b): return a.pos.distance_to(own.pos) < b.pos.distance_to(own.pos))
		for s in free.slice(0, 5): D.own(sim, f, "stellar", s.name)
	for s in gx.systems: if not s.has("in"): p.stars.probed[s.name] = sim.turn
	for n in sim.Starfolk.ours(sim, "stellar"): D.meet(sim, p, n)
	for f in [p, foe]:
		var near = sim.cosmos.galaxies.slice(1)
		near.sort_custom(func(a, b): return a.pos.length() < b.pos.length())
		for j in 3: D.own(sim, f, "galactic", near[j * 2 + f.id].name)
		for j in 3: D.survey(sim, p, "galactic", near[j * 2 + 1].name)
	app.fly_to("stellar", seat)
	app.shut_place()
	var map = app.starmap
	await rest(3)
	var S = map.realm
	var who = {}
	for s in S.asked: who[s[1]] = true
	print("holders of stars ", who.size())
	check(who.has(0) and who.has(1) and who.size() > 8, "everyone has land among the stars")
	var held = S.divide(S.was)
	var count = {}
	for c in held: count[held[c]] = count.get(held[c], 0) + 1
	check(who.keys().all(func(w): return count.get(w, 0) > 0), "each has cells")
	far(map, 26.0)
	map.yaw += 0.01
	await rest(90)
	# The mouse comes close to a star, and four pointers circle it.
	var where = func(k): return map.cam.unproject_position(map.nodes[k].global_position)
	var shown = map.nodes.keys().filter(func(k): return not k.begins_with("_") and Rect2(420, 160, 600, 430).has_point(where.call(k)))
	var lone = func(k): return shown.filter(func(o): return o != k).map(func(o): return where.call(o).distance_to(where.call(k))).min()
	shown.sort_custom(func(a, b): return lone.call(a) > lone.call(b))
	Input.warp_mouse(where.call(shown[0]) + Vector2(12, 14))
	await shot("borders_stars", 8)
	far(map, 80.0, 1.2)
	await shot("borders_galaxy", 30)
	app.fly_to("galactic", "Home galaxy")
	app.shut_place()
	check(app.webmap.realm.asked.any(func(s): return s[1] == 0 and s[0] != "Home galaxy"), "land between the galaxies")
	far(app.webmap, 60.0)
	await shot("borders_web", 30)
	# A world of another star that two peoples share.
	var world_ = p.space.sites.keys()[0]
	app.fly_to("planetary", world_)
	app.open_surface(world_)
	var planet = app.surface.w
	app.close_surface()
	var dry = range(planet.tiles.size()).filter(func(i): return absf(planet.tiles[i].p.y) < 0.3 and planet.tiles[i].p.z > 0.8 and not planet.tiles[i].water)
	var one = dry[0]
	dry.sort_custom(func(a, b): return absf(planet.tiles[a].p.distance_to(planet.tiles[one].p) - 0.5) < absf(planet.tiles[b].p.distance_to(planet.tiles[one].p) - 0.5))
	var two = dry[0]
	D.spawn(app, 0, "Settler", "planetary", world_)
	check(sim.settle_world(p.realm.fleet.back(), one) == "", "a town")
	sim.active = 1; sim.p = foe
	D.spawn(app, 1, "Settler", "planetary", world_)
	check(sim.settle_world(foe.realm.fleet.back(), two) == "", "another")
	sim.active = 0; sim.p = p
	D.own(sim, foe, "planetary", world_)
	app.fly_to("planetary", world_)
	app.redraw_realm()
	app.shut_place()
	await rest(3)
	check(app.orrery.plates.rows[world_].hues.size() == 2, "two peoples on one world")
	far(app.orrery, 12.0)
	await shot("borders_worlds", 30)
	far(app.orrery, 1.6)
	await shot("borders_shared", 30)
	app.open_surface(world_)
	check(app.surface.ribbons.realms.size() >= 2, "land on the ground there")
	app.surface.focus(one, true)
	app.surface.distance = 10.0
	app.surface.range_now = 10.0
	await shot("borders_ground", 400)
	app.close_surface()
	app.open_solar()
	app.shut_place()
	check(app.orrery.plates.rows[sim.system.bodies[2].name].hues.size() > 1, "the home world")
	far(app.orrery, 14.0)
	await shot("borders_home", 30)
	print("PASS • borders")
	quit()
