extends "res://tests/v51_shots.gd"
## The fog of war beside the clouds of the sky, from several heights. OUT=/tmp/shots SHOTS=low,mid,far,night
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
	var home = app.sim.troops(p.id)[0].at
	app.quick = false
	for i in w.patch(home, 7): if (i * 7) % 11 < 9 or w.near(home, i) < 5: p.seen[i] = true
	g.reveal_now()
	g.refresh_fog()
	app.hud.visible = false
	g.clouds.amount = 1.6
	g.clouds.wait = 0.0
	g.clouds.choose()
	await wait(40)
	var rim = w.patch(home, 7).filter(func(i): return p.seen.has(i) and w.near(home, i) >= 5)[4]
	for e in [["low", 5.5, 1.12, 0.6, rim, -1.0], ["mid", 9.0, -1.0, 0.0, rim, -1.0], ["far", 20.0, -1.0, 0.0, home, -1.0], ["night", 7.0, 0.9, 0.6, rim, 1.0], ["dusk", 6.0, 1.0, -0.6, rim, 0.5]]:
		if not want(e[0]): continue
		g.focus(e[4], true)
		g.distance = e[1]
		g.range_now = e[1]
		g.tilt_override = e[2]
		g.heading = e[3]
		g.orbit_return = false
		g.night_override = e[5]
		await wait(20)
		await shot(e[0])
	quit()
