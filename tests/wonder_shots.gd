extends SceneTree
## Every wonder on real ground, seen as the player sees it: from above and from low on the downhill side.
## The place for each is one the rules of the game allow. SERIES, PART, PARTS, ONLY (a comma list, which may name infrastructure too), HEART=1 for those inside towns too, VIEWS.
const Works = preload("res://src/works.gd")
func _initialize(): call_deferred("run")
func text(k, d): return OS.get_environment(k) if OS.get_environment(k) else d
func run():
	var name = text("SERIES", "wonders")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://" + name))
	root.size = Vector2i(560, 340)
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(int(text("WORLD", "78")), 0, 1)
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.cycle = false
	g.set_fronts(sim.skies.packed_empty())
	sim.turn = 3
	var w = sim.world
	var all = preload("res://src/estates.gd").DATA.keys()
	var used = {}
	var list = []
	var only = text("ONLY", "").split(",", false)
	if only.size(): all = Array(only)
	for n in all.size():
		var k = all[n]
		if n % int(text("PARTS", "1")) != int(text("PART", "0")): continue
		var at = -1
		var rule = Works.SITES.get(k, Works.INFRA.get(k, {}))
		for step in w.tiles.size() * 2:
			var i = (n * 197 + step * 7) % w.tiles.size()
			var t = w.tiles[i]
			if used.has(i) or t.has("natural_id") or absf(t.p.y) > 0.85 or t.kind in ["Mountains", "Volcano"] and not rule.get("steep", false) or t.get("navigable", false): continue
			if t.adj.any(func(a): return used.has(a) or w.tiles[a].has("natural_id")): continue
			# The land the rules ask for, or at least dry land.
			if t.water != rule.get("water", false) or step < w.tiles.size() and Works.suits(sim, i, rule) != "": continue
			at = i
			break
		if text("AT", ""): at = int(text("AT", ""))
		if at < 0: continue
		used[at] = true
		if Works.INFRA.has(k): w.tiles[at].improvement = k
		else: w.tiles[at].wonder = k
		w.tiles[at].owner = 0
		if w.tiles[at].adj.size() and text("ROADS", "1") == "1":
			for a in [at] + w.tiles[at].adj: if not w.tiles[a].water and not w.tiles[a].has("natural_id"): w.tiles[a].road = "Road"
		list.append([k, at])
	for q in list: for i in w.tiles.size(): if w.tiles[i].p.dot(w.tiles[q[1]].p) > 0.985:
		sim.p.seen[i] = true
		sim.p.vision[i] = true
	g.set_quality(2)
	g.rebuild()
	g.fixed_hour = 0.85
	g.night_override = -1.0
	for q in list:
		var here = w.tiles[q[1]]
		for view in text("VIEWS", "high,low").split(","):
			var set_ = {"high": [1.7, 0.55], "low": [1.0, 1.05], "far": [4.0, 0.5]}[view]
			g.focus(q[1], true)
			g.orbit_return = false
			g.range_now = set_[0]
			g.distance = set_[0]
			g.tilt_override = set_[1]
			g.heading = float(text("HEAD", "0.4"))
			await process_frame
			var until = Time.get_ticks_msec() + int(text("FINE", "2500"))
			while Time.get_ticks_msec() < until: g.refine(200000)
			for n in 2:
				await process_frame
				if g.wood_job: g.woods_step(0)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://%s/%s_%s.jpg" % [name, q[0].replace(" ", "_").replace("'", ""), view], 0.9)
		print(q[0], " at ", q[1], " ms ", Time.get_ticks_msec())
	print("done ", list.size())
	quit()
