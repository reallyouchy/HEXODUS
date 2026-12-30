extends SceneTree
## Nothing built stands in a river. Every wonder is seated on river tiles all over the world, the ones the rules allow and
## the ones an older game may hold, and its footprint measured against the water. In thousandths of a tile width.
## Towns and countryside are measured in tests/contact.gd. WORLDS=78,5
func _initialize(): call_deferred("run")
func run():
	var Works = preload("res://src/works.gd")
	var Estates = preload("res://src/estates.gd")
	var bad = 0
	var share = []
	var seats = 0
	var joined = 0
	var apart = 0
	var allowed = {}
	for world in (OS.get_environment("WORLDS") if OS.get_environment("WORLDS") else "78").split(","):
		var g = preload("res://src/globe.gd").new()
		root.add_child(g)
		var sim = preload("res://src/simulation.gd").new()
		sim.setup(int(world), 0, 1, 1, {"minors": 0})
		g.sim = sim
		g.w = sim.world
		g.title = false
		g.rebuild()
		var s = g.scape
		var wet = range(sim.world.tiles.size()).filter(func(i): return not sim.world.tiles[i].water and sim.world.tiles[i].river >= 0 and not sim.world.tiles[i].get("navigable", false))
		var turn = 0
		for k in Works.SITES:
			var ok = range(sim.world.tiles.size()).filter(func(i): return sim.world.tiles[i].river >= 0 and Works.suits(sim, i, Works.SITES[k]) == "")
			if ok.size(): allowed[k] = allowed.get(k, 0) + ok.size()
			if k in ["Great Wall", "Machu Picchu", "Petra", "Hoover Dam"] or Works.SITES[k].get("water", false) or not s.meshes.has(k): continue
			var tiles = []
			for n in 6:
				tiles.append(wet[(turn * 37) % wet.size()])
				turn += 1
			for i in tiles + ok.slice(0, 6):
				var e = Estates.seat(s, i, k)
				seats += 1
				share.append(e.k / Estates.fit(k, s.meshes[k].get_aabb()))
				var worst = 9.0
				for p in s.stream(i):
					var o = (p[0] - e.at) / sim.world.spacing
					var x = absf(o.dot(e.ex) - e.foot[0] * e.k) - e.foot[2] * e.k
					var z = absf(o.dot(e.ez) - e.foot[1] * e.k) - e.foot[3] * e.k
					worst = minf(worst, maxf(x, z) - p[1])
				if worst < 0.0:
					bad += 1
					print("IN THE RIVER ", k, " at ", i, " by ", int(-worst * 1000.0))
		# And what lives by the river is joined to it: led water meets the stream, and the work meets the water.
		for k in ["Varanasi ghats", "Hydro dam", "Gold dredge", "Canal garden"]:
			var rule = Works.SITES.get(k, Works.INFRA.get(k, {}))
			var spots = range(sim.world.tiles.size()).filter(func(i): return not sim.world.hallowed(i) and Works.suits(sim, i, rule) == "")
			for n in mini(8, spots.size()):
				var i = spots[n * spots.size() / mini(8, spots.size())]
				var t = sim.world.tiles[i]
				if k in Works.SITES: t.wonder = k
				else: t.improvement = k
				s.streams.clear()
				var e = s.carving(i, t)
				t.wonder = ""
				t.improvement = ""
				joined += 1
				if e == null or not e.has("runs"):
					apart += 1
					print("NO WATER LED ", k, " at ", i)
					continue
				var gap = 9.0
				var step = 0.0
				for p in e.runs[0]:
					var q = s.Waters.nearest(s, i, p[0])
					var d = (p[0].distance_to(q[0]) - p[1] - q[1]) / sim.world.spacing
					if d < gap:
						gap = d
						step = absf(p[2] - q[2]) / s.width()
				if gap > 0.0 or step > 0.03:
					apart += 1
					print("APART FROM THE RIVER ", k, " at ", i, " gap ", int(gap * 1000.0), " step ", int(step * 1000.0))
		g.queue_free()
	share.sort()
	print("river tiles a wonder may still choose: ", allowed)
	print("%d seats beside a river, %d in the water. Size kept: least %d%%, median %d%%" % [seats, bad, share[0] * 100.0, share[share.size() / 2] * 100.0])
	print("%d works that live by the river, %d apart from it" % [joined, apart])
	print("RIVERS ", "FAIL" if bad + apart else "PASS")
	quit(int(bad + apart > 0))
