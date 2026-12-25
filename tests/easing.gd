extends SceneTree
## Ground under towns: how much smoother it lies than the wild, how far it was moved, and that shores, river banks and the
## country beyond the last gardens stay exactly as they were. In thousandths of a tile width.
func _initialize(): call_deferred("run")
func run():
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(78, 0, 1, 1, {"minors": 0})
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.rebuild()
	var w = sim.world
	var W = g.scape.width()
	var land = range(w.tiles.size()).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind == "Hills" and absf(w.tiles[i].p.y) < 0.8 and w.tiles[i].get("natural_id", 0) <= 0)
	var moved = []
	var before = []
	var after = []
	var took = []
	for n in 12:
		var at = land[n * land.size() / 12]
		var t0 = Time.get_ticks_usec()
		var f = w.Easing.field(w, [at], 0.8, 3)
		took.append((Time.get_ticks_usec() - t0) / 1000.0)
		for j in 90:
			var q = 1.1 * sqrt(j / 90.0)
			var v = g.scape.offset(at, sin(j * 2.39996) * q, cos(j * 2.39996) * q)
			var id = w.locate(v, at)
			var h = w.sample(v, id, true)[0]
			var e = w.Easing.ease_(w, f, v, h)
			assert(is_finite(e))
			if q > 0.95 or w.tiles[id].water or w.tiles[id].kind == "Mountains": assert(absf(e - h) < 0.02 * W, "%s %s %s" % [q, w.tiles[id].kind, (e - h) / W])
			if q > 0.45: continue
			moved.append(absf(e - h) / W * 1000.0)
			var u = g.scape.offset(at, sin(j * 2.39996) * q + 0.05, cos(j * 2.39996) * q)
			var k = w.locate(u, at)
			var h2 = w.sample(u, k, true)[0]
			before.append(absf(h2 - h) / W / 0.05)
			after.append(absf(w.Easing.ease_(w, f, u, h2) - e) / W / 0.05)
	for list in [moved, before, after, took]: list.sort()
	print("moved: median %.0f  95%% %.0f  worst %.0f" % [moved[moved.size() / 2], moved[int(moved.size() * 0.95)], moved[-1]])
	print("grade between doorsteps: median %.0f%% -> %.0f%%   steepest twentieth %.0f%% -> %.0f%%" % [before[before.size() / 2] * 100, after[after.size() / 2] * 100, before[int(before.size() * 0.95)] * 100, after[int(after.size() * 0.95)] * 100])
	print("a town takes %.0f ms to work out, at worst %.0f" % [took[took.size() / 2], took[-1]])
	print("EASING PASS")
	quit()
