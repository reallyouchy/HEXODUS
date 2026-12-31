extends SceneTree
## The chosen tile, the borders of two peoples, and the ways of march, attack, trade and shot.
## PART=1 or 2 takes half of them, PART=clouds the unexplored edge alone. Drawing is off while it waits, which needs --fixed-fps.
## OUT=/tmp/shots xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --rendering-driver opengl3 --script tests/glow_shots.gd
var app
var out = OS.get_environment("OUT")
var part = OS.get_environment("PART")
func _initialize():
	call_deferred("run")
	create_timer(400.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, far):
	app.sim.p.hailed = app.sim.players.map(func(f): return f.id)
	app.modal = ""
	app.g.distance = far
	app.g.range_now = far
	Input.warp_mouse(Vector2(950, 25))
	await rest(60)
	app.g.distance = far
	app.g.range_now = far
	if is_instance_valid(app.notice): app.notice.queue_free()
	RenderingServer.render_loop_enabled = true
	await rest(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.9)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name, " ", Time.get_ticks_msec() / 1000)
func town(who, at, pop):
	var sim = app.sim
	sim.p = sim.players[who]
	sim.active = who
	for k in sim.lore.nodes: if sim.lore.nodes[k].age < 4 and k not in sim.p.tech: sim.p.tech.append(k)
	sim.p.age = 4
	var s = sim.spawn(who, "Settler", at)
	s.mp = 2
	print("found ", who, " ", sim.found(s))
	sim.active = 0
	sim.p = sim.players[0]
	var c = sim.city_at(at)
	c.roving = false
	c.pop = pop
	c.people = pop + 0.1
	return c
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.choose(0)
	app.open("Setup")
	app.world_seed = 78
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.quick = true
	if app.cine: app.end_cinematic()
	app.g.cycle = false
	var sim = app.sim
	var w = sim.world
	var home = sim.troops(0)[0].at
	var c = town(0, home, 9)
	var land = func(i): return not w.tiles[i].water and w.tiles[i].kind != "Lake" and not w.barred(i) and sim.city_at(i) == null
	var spots = w.patch(home, 6).filter(func(i): return land.call(i) and w.near(i, home) > 3.6 and w.near(i, home) < 4.6)
	var next = spots[0]
	var d = town(1, next, 7)
	# All the land between them belongs to one or the other, so the borders meet.
	for i in w.patch(home, 6): if w.near(i, home) < 3.4 or w.near(i, next) < 2.4: w.tiles[i].owner = 0 if w.near(i, home) <= w.near(i, next) else 1
	for i in w.patch(home, 11): sim.p.seen[i] = true
	for i in w.patch(home, 7): sim.p.vision[i] = true
	app.update_map(true)
	print("READY ", Time.get_ticks_msec() / 1000)
	if part == "clouds": await edge(home)
	elif part != "2": await towns(c, home)
	if part not in ["1", "clouds"]: await ways(home, next, land)
	print("PASS • glow shots")
	quit()
func towns(c, home):
	app.focus_city(c)
	app.g.focus(home, true)
	await shot("1_selected_city", 3.4)
	# The tile a city grows into next has an outline of its own. All land here is taken, so a neighbour stands in.
	app.city_tab = "Population"
	app.rebuild()
	app.g.glow(app.sim.world.tiles[home].adj[0])
	await shot("7_next_tile", 4.6)
	app.g.glow(-1)
	app.settle = null
	app.g.focus(home, true)
	app.g.mark(-1)
	app.rebuild()
	await shot("2_borders", 6.5)
	await shot("3_borders_far", 12.0)
	await edge(home)
func edge(home):
	app.g.mark(-1)
	var rim = app.sim.world.patch(home, 11).filter(func(i): return app.sim.world.near(i, home) > 9.5 and not app.sim.world.tiles[i].water)
	app.g.focus(rim[0] if rim else home, true)
	await shot("8_cloud_edge", 5.0)
	await shot("9_cloud_wide", 8.5)
	app.g.night_override = 1.0
	await shot("10_cloud_night", 8.5)
	app.g.night_override = -1.0
func ways(home, next, land):
	var sim = app.sim
	var w = sim.world
	var u = sim.spawn(0, "Horsemen", w.patch(home, 2).filter(func(i): return land.call(i) and i != home and sim.unit_at(i) == null)[0])
	u.mp = 4
	if 1 not in sim.p.war: sim.p.war.append(1)
	var goal = w.patch(u.at, 6).filter(func(i): return land.call(i) and w.near(i, home) < 3.2 and sim.find_path(u, i).size() > 3 and not sim.fights_at(u, i))
	u.path = sim.find_path(u, goal[0])
	app.update_map(true)
	app.focus_unit(u)
	app.g.focus(home, true)
	await shot("4_move_arrow", 4.6)
	var foe = u.path[2]
	sim.beasts[0].at = foe
	u.path = u.path.slice(0, 3)
	app.atlas.route_key = []
	await shot("5_attack_arrow", 4.6)
	app.actor = null
	app.g.mark(-1)
	app.rebuild()
	await rest(4)
	# A trade road and a shot, held on the ground by themselves.
	app.atlas.set_process(false)
	var a = sim.world.patch(home, 5).filter(func(i): return land.call(i) and w.near(i, home) < 3.4 and sim.find_path(u, i).size() > 3 and not sim.fights_at(u, i))[-1]
	app.g.ribbons.sync({"trade": [[u.at] + sim.find_path(u, a), Color(1.0, 0.76, 0.16)], "shot": [[home, next], app.atlas.ATTACK, false]})
	app.g.focus(home, true)
	await shot("6_trade_and_shot", 6.0)
