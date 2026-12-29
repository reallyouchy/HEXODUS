extends SceneTree
## Farms, ruins, buried ore and wrecks: what is laid out on a tile, and what may be dug where.
var bad = 0
func check(ok, what):
	if not ok:
		bad += 1
		printerr("FAIL ", what)
func _initialize(): call_deferred("run")
func run():
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(4242, 0, 1, 1, {"minors": 0})
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.set_fronts(sim.skies.packed_empty())
	var w = sim.world
	var W = sim.Works
	var s = g.scape
	var c = sim.cities[0] if sim.cities else null
	# Nothing to dig lies in wet ground, and the world is no poorer for it.
	var ores = {}
	var wet = 0
	for i in w.tiles.size():
		var t = w.tiles[i]
		var has_ = t.get("vein", "") != "" or t.get("well", "") != "" and not t.water or t.res in W.ORES + ["Salt", "Marble"] and not t.water
		if W.sodden(t):
			wet += 1
			check(not has_, "ore in wet ground %d %s %s" % [i, t.res, t.get("vein", "")])
		elif has_: ores[i] = true
	print("wet tiles %d, dry deposits %d" % [wet, ores.size()])
	check(wet > 20 and ores.size() > 40, "deposits")
	for k in sim.lore.order: if k not in sim.p.tech: sim.p.tech.append(k)
	# Rules.
	var free = func(t): return not t.water and t.kind in ["Plains", "Hills"] and not t.has("natural_id") and not t.get("navigable", false) and not t.improvement
	var river = range(w.tiles.size()).filter(func(i): return free.call(w.tiles[i]) and w.tiles[i].river >= 0)
	var dry = range(w.tiles.size()).filter(func(i): return free.call(w.tiles[i]) and not W.sodden(w.tiles[i]) and w.tiles[i].adj.all(func(j): return not w.tiles[j].water))
	for k in ["Mine", "Quarry", "Oil well"]: check(W.improve_check(sim, river[0], k) != "", k + " on a river")
	check(W.improve_check(sim, dry[0], "Quarry") == "", "quarry on dry ground")
	w.tiles[river[0]].broken = "Quarry"
	check(W.improve_check(sim, river[0], "Quarry") == "", "an old quarry can be mended")
	w.tiles[river[0]].erase("broken")
	# A farm over ore does not hide it.
	var ore = dry.filter(func(i): return w.tiles[i].get("vein", "") == "Copper" or w.tiles[i].get("vein", "") == "Iron")[0]
	w.tiles[ore].improvement = "Farm"
	check(w.tiles[ore].vein in W.buried(sim, ore), "ore under a farm is named")
	var was = [sim.p.tech, w.tiles[ore].vein]
	sim.p.tech = []
	check(W.buried(sim, ore).is_empty(), "unknown ore stays unknown")
	sim.p.tech = was[0]
	var lay = func(i):
		s.streams.clear()
		s.reshape(i, w.tiles[i])
		var got = []
		s.compose(i, got, {}, {})
		return got
	var names = func(list): return list.map(func(e): return e[0])
	check(was[1] in names.call(lay.call(ore)), "ore under a farm is drawn")
	# One look for each country, whatever its warmth and moisture.
	for kind in ["Plains", "Hills"]:
		var i = dry.filter(func(j): return w.tiles[j].kind == kind and w.tiles[j].res == "" and w.tiles[j].get("vein", "") == "")[1]
		var t = w.tiles[i]
		var keep = [t.bio, t.heat, t.wet]
		t.improvement = "Farm"
		for bio in ["Grassland", "Savannah", "Desert", "Forest", "Taiga", "Tundra", "Jungle"]:
			t.bio = bio
			var seen = {}
			for e in [[0.5, 0.3], [0.9, 0.9]]:
				t.heat = e[0]
				t.wet = e[1]
				var n = names.call(lay.call(i))
				check(("Rice" in n) == (bio == "Jungle"), "%s %s farm %s" % [bio, kind, e])
				seen[n.has("Wheat")] = true
			check(seen.size() == 1, bio + " farms differ")
		t.bio = "Grassland"
		for k in ["Wheat", "Rice", "Corn", "Cotton", "Sugar", "Potatoes"]:
			t.res = k
			var n = names.call(lay.call(i))
			check(k in n and not n.has("Barley"), "a farm on %s grows it" % k)
		t.res = ""
		# Built over: a mound and an old mine stay, with the fields around them.
		t.strata = [{"what": "Earth mound", "trade": "faith", "age": 0, "from": 1, "turn": 2, "who": 0, "how": "built over with a farm", "size": 2}]
		var got = lay.call(i)
		check(w.carve[i].kind == "Earth mound" and "Wheat" in names.call(got), "farm round a mound")
		for e in got: if e[0] == "Wheat": check(e[1].origin.normalized().distance_to(t.p) > 0.21 * w.spacing, "wheat on the mound")
		t.strata = [{"what": "Mine", "trade": "craft", "age": 0, "from": 1, "turn": 2, "who": 0, "how": "built over with a farm", "size": 0}]
		check(names.call(lay.call(i)).any(func(m): return m.begins_with("Headframe!")), "old mine under a farm")
		t.erase("strata")
		t.improvement = ""
		# Damaged and destroyed works look like what they were.
		for k in ["Farm", "Mine", "Quarry", "Fort", "Windmill", "Lumber mill", "Coal plant", "Solar farm"]:
			t.broken = k
			var n = names.call(lay.call(i))
			check(n.any(func(m): return m.ends_with("!1")) and not n.any(func(m): return m.begins_with("Remains")), "damaged " + k)
			t.erase("broken")
			t.strata = [{"what": k, "trade": "", "age": 5, "from": 1, "turn": sim.turn, "who": 0, "how": "burned", "size": 0}]
			n = names.call(lay.call(i))
			check(n.any(func(m): return m.ends_with("!2")) and not n.any(func(m): return m.begins_with("Remains")), "destroyed %s %s" % [k, n])
			t.erase("strata")
		t.bio = keep[0]
		t.heat = keep[1]
		t.wet = keep[2]
	# Ruins stand clear of the river, one to a tile, no larger than other buildings.
	var shown = 0
	for i in river.slice(0, 40):
		var t = w.tiles[i]
		t.strata = [{"what": "Ur", "trade": "home", "age": 6, "from": 1, "turn": 2, "who": 0, "how": "razed", "size": 3}, {"what": "Uruk", "trade": "home", "age": 6, "from": 1, "turn": 2, "who": 0, "how": "razed", "size": 3}]
		var ruins = lay.call(i).filter(func(e): return e[0].begins_with("Remains"))
		check(ruins.size() <= 1, "ruins stacked")
		for e in ruins:
			shown += 1
			var wide = s.meshes[e[0]].get_aabb().size.x * e[1].basis.x.length() / s.width()
			check(wide < 0.23, "ruin too big")
			check(s.dry(e[1].origin.normalized(), i, wide * 0.3), "ruin in the river")
		t.erase("strata")
	print("ruins on river tiles ", shown, " of 40")
	check(shown > 25, "ruins missing")
	print("OK v53 town" if bad == 0 else "FAILED %d" % bad)
	quit(int(bad > 0))
