extends "res://tests/v51_shots.gd"
## The edge of the known sea from a low camera, looking several ways, by day and at sunset. OUT=/tmp/shots SHOTS=a,b,c,d
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1152, 648)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await wait(5)
	app.show_title()
	RenderingServer.render_loop_enabled = false
	await begin({"map_size": 1, "seats": [0, 1, 2, 3]})
	var g = app.g
	var w = app.sim.world
	var p = app.sim.p
	app.quick = false
	# A shore with open water before it, known for three tiles round and a ragged way beyond.
	var best = -1
	var most = -1
	for i in w.tiles.size():
		if w.tiles[i].water or absf(w.tiles[i].p.y) > 0.6: continue
		var near = w.patch(i, 5).filter(func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake").size()
		if near > most:
			most = near
			best = i
	p.seen.clear()
	for i in w.patch(best, 5): if w.near(best, i) < 3.3 or (i * 7) % 11 < 5: p.seen[i] = true
	g.reveal_now()
	g.refresh_fog()
	app.hud.visible = false
	g.clouds.amount = 1.2
	g.clouds.wait = 0.0
	g.clouds.choose()
	await wait(40)
	for e in [["a", 4.5, 1.3, 0.0, 0.5], ["b", 4.5, 1.3, 1.7, 0.0], ["c", 4.5, 1.3, 3.3, 0.5], ["d", 6.0, 1.15, 4.8, 0.0], ["n", 5.0, 1.25, 0.8, 1.0], ["c4", 4.5, 1.3, 3.3, 0.5], ["c5", 4.5, 1.2, 3.3, 0.5], ["c6", 4.5, 1.1, 3.3, 0.5], ["c2", 5.5, 1.05, 3.3, 0.0], ["c3", 7.0, 0.7, 3.3, 0.0], ["top", 9.0, -1.0, 0.0, 0.0]]:
		if not want(e[0]): continue
		g.focus(best, true)
		g.distance = e[1]
		g.range_now = e[1]
		g.tilt_override = e[2]
		g.heading = e[3]
		g.orbit_return = false
		g.night_override = e[4]
		await wait(20)
		await shot(e[0])
	quit()
