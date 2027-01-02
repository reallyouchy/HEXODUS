extends "res://tests/v51_shots.gd"
## The birds over the Amazon and the page where the length of a game is chosen. OUT=/tmp/shots SHOTS=setup,amazon,near
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1152, 648)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await wait(5)
	app.show_title()
	if want("setup"):
		app.open("Setup")
		app.setup_tab = 3
		app.rebuild()
		await wait(40)
		await shot("setup")
	if not want("amazon") and not want("near") and not want("fog"):
		quit()
		return
	RenderingServer.render_loop_enabled = false
	app.wonders_drawn = false
	app.wanted = [42]
	await begin({"map_size": 1, "seats": [0, 1, 2, 3], "reveal": not want("fog")})
	var g = app.g
	var w = app.sim.world
	var all = w.tiles.size()
	var found = range(all).filter(func(i): return w.tiles[i].get("natural_id", -1) == 42 or w.tiles[i].has("amazon"))
	print("amazon tiles ", found.size())
	app.hud.visible = false
	for n in 6000:
		if want("fog") or g.shown.size() >= all: break
		await process_frame
	print("shown ", g.shown.size(), " of ", all)
	await wait(40)
	var at = found[found.size() / 2]
	for e in [["amazon", 4.6, 0.8, 0.4], ["near", 2.6, 1.0, 2.6], ["fog", 4.2, 0.9, 0.4]]:
		if not want(e[0]): continue
		g.focus(at, true)
		g.distance = e[1]
		g.range_now = e[1]
		g.tilt_override = e[2]
		g.heading = e[3]
		g.orbit_return = false
		g.night_override = 0.0
		await wait(20)
		await shot(e[0])
	quit()
