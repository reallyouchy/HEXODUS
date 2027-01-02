extends SceneTree
## The ages of ice and heat in an ordinary game, from the same view. OUT=/tmp/shots SEED=11 WHEN=ice,mid,hot
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
func env(k, d): return OS.get_environment(k) if OS.get_environment(k) else d
var app
func _initialize():
	call_deferred("run")
	create_timer(600.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, wait = 10):
	await rest(wait)
	RenderingServer.render_loop_enabled = true
	for k in 3: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func run():
	seed(7)
	root.size = Vector2i(1280, 720)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.world_seed = int(env("SEED", "11"))
	app.last_seed = -1
	app.start_campaign()
	for n in 6000:
		await process_frame
		if app.gate: app.gate = false
		if app.mode == "zoom": app.clock = 9.0
		if app.mode == "play": break
	var sim = app.sim
	app.calm = true
	app.guided = false
	var E = sim.Climate.Epochs
	for f in sim.players: for i in sim.world.tiles.size(): f.seen[i] = true
	app.g.full_sight = true
	# Where the great ice meets open country, at the edge of a sea if there is one.
	var W = sim.world
	var best = -1
	var most = -1.0
	for i in W.tiles.size():
		var t = W.tiles[i]
		if not W.capped(t): continue
		var near = W.patch(i, 2)
		var ice = near.filter(func(a): return W.capped(W.tiles[a])).size()
		var open = near.filter(func(a): return not W.tiles[a].water and not W.capped(W.tiles[a])).size()
		var sea = near.filter(func(a): return W.tiles[a].water or W.tiles[a].has("shelf")).size()
		var v = minf(ice, 9) + minf(open, 6) + minf(sea, 4) - 0.01 * absf(t.p.y) * 90
		if v > most:
			most = v
			best = i
	print("SPOT ", best, " lat ", rad_to_deg(asin(W.tiles[best].p.y)), " iced ", E.iced(sim))
	for when in env("WHEN", "ice").split(","):
		if when != "ice":
			# The same book-keeping as a game goes through, only without the years between.
			for f in sim.players: f.age = {"mid": 4, "hot": 12}[when]
			for n in 60 if when == "mid" else 130:
				if when == "hot": sim.society.warming = minf(float(env("HEAT", "2.6")), sim.society.warming + 0.04)
				sim.turn += 1
				sim.Climate.play_round(sim)
			sim.p.notes = []
			print(when, " iced ", E.iced(sim), " sea ", sim.Climate.sea_level(sim), " drowned ", W.tiles.filter(func(t): return t.has("dry")).size())
		app.redraw_land()
		app.close()
		app.update_map(true)
		app.hud.visible = false
		for v in env("VIEWS", "low,mid,globe").split(","):
			var g = app.g
			var e = {"close": [3.2, 1.05, 0.5], "low": [5.0, 1.0, 0.5], "mid": [9.0, 0.6, 0.0], "globe": [20.0, -1.0, 0.0]}[v]
			g.focus(best, true)
			g.distance = e[0]
			g.range_now = e[0]
			g.tilt_override = e[1]
			g.heading = e[2]
			g.orbit_return = false
			g.night_override = 0.0
			await rest(int(env("WAIT", "90")))
			await shot("%s_%s" % [when, v], 5)
	quit()
