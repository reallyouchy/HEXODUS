extends SceneTree
## Shores, deltas, springs, mounds and hulls of 0.53: what the pictures show, checked by number.
var bad = 0
func need(ok, what):
	if ok: return
	bad += 1
	printerr("FAIL ", what)
func _initialize(): run()
func run():
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.map_size = 1
	app.world_seed = 77
	app.last_seed = -1
	app.unpicked = false
	app.open("Setup")
	app.start_campaign()
	for i in 3000:
		await process_frame
		if app.gate: app.gate = false
		if app.mode == "zoom": app.clock = 9.0
		if app.mode == "play": break
	need(app.mode == "play", "the game starts")
	var g = app.g
	var w = g.w
	var T = w.tiles
	var some = func(f, n): return range(T.size()).filter(f).slice(0, n)
	# Hulls stand on the water they sail.
	for i in some.call(func(j): return T[j].kind == "Lake", 6):
		need(absf(g.water_top(T[i].p, i) - maxf(0.0, g.vis_h(T[i].level))) < 1e-5, "a lake has its own level, tile %d" % i)
		need(g.troops.float_at(T[i].p, i) > g.R + g.vis_h(T[i].level), "a hull floats on lake %d" % i)
	for i in some.call(func(j): return T[j].get("navigable", false) and T[j].river >= 0 and not T[j].water, 12):
		var v = g.troops.post(i, true) if not g.sim.city_at(i) else w.river_at(i, 0.0)[0]
		var at = g.river_lines(i, g.feeders)[0][0]
		need(g.water_top(v, i) >= at[2] - 0.004, "a hull floats on river %d: %f under %f" % [i, g.water_top(v, i), at[2]])
		need(g.troops.float_at(v, i) - g.R > w.landscape(v, i)[0], "a hull clears the bed of river %d" % i)
	for i in some.call(func(j): return T[j].kind == "Shallow ocean", 3): need(g.troops.float_at(T[i].p, i) > g.R, "a hull floats at sea")
	# A delta leaves room for its land, and a spring starts as a trickle.
	for i in some.call(func(j): return T[j].get("outlet", "") == "Delta" and not T[j].has("amazon"), 12):
		var wide = w.Geology.channel_width(T[i], T[T[i].river], 0.7)
		need(wide + 0.02 < w.Geology.fan(0.7), "river %d is narrower than its delta" % i)
	for i in some.call(func(j): return T[j].river >= 0 and w.rises(j), 12):
		var line = g.river_lines(i, g.feeders)[0]
		need(line[0][1] < 0.3 * line[18][1], "river %d tapers to its spring" % i)
	# Mounds: dry, and without a rim.
	var Works = g.scape.Earthworks
	var kinds = {"dry": func(j): return T[j].kind == "Plains" and T[j].river < 0 and not T[j].get("oasis", false), "river": func(j): return T[j].kind == "Plains" and T[j].river >= 0 and not T[j].get("navigable", false), "oasis": func(j): return T[j].get("oasis", false)}
	for k in kinds:
		for i in some.call(func(j): return kinds[k].call(j) and not g.sim.city_at(j) and T[j].get("natural_id", 0) <= 0, 8):
			var was = T[i].improvement
			T[i].improvement = "Earth mound"
			var e = g.scape.carving(i, T[i])
			var r = 0.24 * e.fit * w.spacing
			if k == "dry" and g.scape.stream(i).is_empty(): need(e.at.distance_to(T[i].p) < 0.32 * w.spacing, "a mound stays in its tile")
			for p in g.scape.stream(i): need(e.at.distance_to(p[0]) / w.spacing > p[1], "the mound on %d keeps off the river" % i)
			if k == "oasis": need(e.at.distance_to(T[i].p) > 0.2 * w.spacing, "the mound on %d keeps off the pool" % i)
			var side = g.pose(e.at)
			for a in 8:
				var v = (e.at + (side.x * cos(a * TAU / 8.0) + side.z * sin(a * TAU / 8.0)) * r * 1.1).normalized()
				var plain = w.sample(v, i, true)
				var h = plain[0]
				var col = plain[1]
				var made = Works.shape(w, e, v, i, plain)
				need(absf(made[0] - h) < 1e-5 and made[1] == col, "no edge round the mound on %d" % i)
			T[i].improvement = was
			w.carve.erase(i)
	# The shore of a lake tells the shader what it is, and only there.
	for i in some.call(func(j): return T[j].kind == "Lake", 6):
		need(w.landscape(T[i].p, i)[4].x > 1.5, "the bed of lake %d is marked" % i)
	for i in some.call(func(j): return not T[j].water and T[j].adj.all(func(q): return T[q].kind != "Lake"), 40):
		need(w.landscape(T[i].p, i)[4].x <= 1.01, "dry tile %d is not" % i)
	print("OK v53 terrain" if bad == 0 else "FAILED %d" % bad)
	quit(bad)
