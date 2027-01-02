extends "res://tests/v51_shots.gd"
## Sea ice: how much of the sea it covers in a cold, a mild and a warm age, and how it looks beside the caps on land. OUT SHOTS=low,mid,globe
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1152, 648)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await wait(5)
	RenderingServer.render_loop_enabled = false
	app.wonders_drawn = false
	await begin({"map_size": 1, "seats": [0, 1, 2, 3], "reveal": true})
	var sim = app.sim
	var w = sim.world
	var g = app.g
	root.warp_mouse(Vector2(1150, 2))
	app.hud.visible = false
	g.visuals.clouds = 0
	g.apply_visuals()
	var count = func(): return [w.tiles.filter(func(t): return t.bio == "Sea ice").size(), w.tiles.filter(func(t): return t.water).size(), w.tiles.filter(func(t): return t.bio == "Ice").size()]
	print("ICE start ", count.call(), " by ", sim.Climate.Epochs.shift(sim))
	var best = -1
	var most = -1
	for i in w.tiles.size():
		if w.tiles[i].bio != "Sea ice": continue
		var near = w.patch(i, 2)
		var v = mini(6, near.filter(func(a): return w.tiles[a].bio == "Ice").size()) + mini(6, near.filter(func(a): return w.tiles[a].water and w.tiles[a].bio != "Sea ice").size())
		if v > most:
			most = v
			best = i
	for e in [["near", 2.4, 0.95, 0.4], ["low", 4.6, 1.0, 0.4], ["globe", 20.0, -1.0, 0.0]]:
		if not want(e[0]): continue
		g.focus(best, true)
		g.distance = e[1]
		g.range_now = e[1]
		g.tilt_override = e[2]
		g.heading = e[3]
		g.orbit_return = false
		g.night_override = 0.0
		for n in 3000:
			if g.shown.size() >= w.tiles.size(): break
			await process_frame
		await wait(500)
		await shot(e[0])
	if not want("count"):
		quit()
		return
	print("ICE cold water ", [0.05, 0.1, 0.15, 0.2, 0.25].map(func(h): return w.tiles.filter(func(t): return t.water and t.kind != "Lake" and t.heat < h).size()), " by ", sim.Climate.Epochs.shift(sim))
	for f in sim.players: f.age = 4
	for n in 60:
		sim.turn += 1
		sim.Climate.play_round(sim)
	print("ICE mild ", count.call(), " by ", sim.Climate.Epochs.shift(sim))
	sim.society.warming = 2.5
	for n in 80:
		sim.turn += 1
		sim.Climate.play_round(sim)
	print("ICE warm ", count.call())
	quit()
