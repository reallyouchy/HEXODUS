extends SceneTree
## Rivers flood their own tiles, levees and floodwalls hold them, waves drown the shore, and healed ground is fertile.
var bad = 0
func check(ok, what):
	if not ok:
		bad += 1
		print("FAIL ", what)
func _initialize(): call_deferred("run")
func run():
	create_timer(100).timeout.connect(func(): quit(1))
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(78, 0, 2, 1, {})
	var w = sim.world
	var hz = sim.hazards
	var D = preload("res://src/dykes.gd")
	var rng = RandomNumberGenerator.new()
	rng.seed = 4
	# A small river fills only its own tiles, more of them the worse the flood. A great one takes its banks too.
	var small = 0
	var great = 0
	for i in w.tiles.size():
		var t = w.tiles[i]
		if t.water or t.river < 0 or t.kind != "Plains": continue
		var sizes = []
		for g in 3:
			var wet = D.spread(w, i, g)
			sizes.append(wet.size())
			check(wet[0] == i, "it starts where it breaks out")
			for j in wet:
				var q = w.tiles[j]
				check(q.kind == "Plains" and not q.water and (q.river >= 0 or q.adj.any(func(a): return w.tiles[a].get("navigable", false))), "only the river, or the banks of a navigable one")
		check(sizes[0] <= sizes[1] and sizes[1] <= sizes[2] and sizes[2] > 0, "it grows with the grade %s" % [sizes])
		if t.get("navigable", false): great += 1
		else: small += 1
	check(small > 5 and great > 5, "both kinds of river were seen")
	sim.p.tech.append("Fire")
	# A city on a river banks the whole of it that lies in its land.
	var spot = -1
	for i in w.tiles.size():
		var t = w.tiles[i]
		if t.get("navigable", false) and t.kind == "Plains" and not t.has("natural_id") and not t.adj.any(func(a): return w.tiles[a].water): spot = i
	sim.units[0].at = w.tiles[spot].adj.filter(func(a): return w.tiles[a].kind == "Plains" and w.tiles[a].river < 0)[0]
	print("town ", sim.found(sim.units[0]))
	var c = sim.cities[0]
	sim.p.tech.append_array(["Construction"])
	var where = sim.improve_sites(c, "Levee")
	check(where.size() > 0 and where.all(func(i): return D.on_river(w.tiles[i]) and i in sim.territory(c)), "river tiles to choose from")
	var id = where[0]
	var key = "Levee@%d" % id
	var run_ = D.missing(sim, c, "Levee", id)
	check(sim.city_cost(c, key) == run_.size() * sim.item_cost("Levee"), "a price for each tile")
	check(sim.allowed(key, c) and sim.enqueue(key, c), "it can be ordered")
	c.prod = sim.city_cost(c, key)
	check(sim.Highways.lay(sim, c, "Levee", id) and run_.all(func(i): return D.rank(w.tiles[i]) == 1), "the whole river is banked")
	check(sim.improve_check(c, "Levee", id) != "", "once is enough")
	var flat = run_.filter(func(i): return w.tiles[i].kind == "Plains")
	var wet = D.spread(w, flat[0], 0)
	check(range(3).map(func(g): return D.leak(w, wet, g)[flat[0]]) == [0.5, 0.75, 1.0], "a levee takes a half and a quarter off the first two grades")
	if w.tiles[flat[0]].get("navigable", false):
		var bank = w.tiles[flat[0]].adj.filter(func(a): return w.tiles[a].river < 0 and not w.tiles[a].water)
		check(bank.all(func(a): return D.guard(w, a) >= 1), "the ground beside it is kept too")
	# The floodwall takes its place at half the price.
	sim.p.tech.append("Steel")
	c.stock["Stone"] = 99
	check(not sim.allowed("Levee", c), "levees give way to floodwalls")
	check(absi(sim.city_cost(c, "Floodwall@%d" % id) - run_.size() * roundi(sim.item_cost("Floodwall") * 0.5)) <= 1, "half price on a levee")
	c.prod = 9999
	check(sim.Highways.lay(sim, c, "Floodwall", id) and D.rank(w.tiles[id]) == 2 and not w.tiles[id].has("levee"), "walls in place of banks")
	check(range(3).map(func(g): return D.leak(w, wet, g)[flat[0]]) == [0.0, 0.5, 0.75], "a wall stops the first grade and weakens the others")
	check(flat[0] not in D.breached(w, wet, 0) and flat[0] in D.breached(w, wet, 1), "nothing gets through at the first")
	hz.strike(sim, "Flood", c, flat[0], 0, rng)
	check(w.tiles[flat[0]].get("flooded", -1) != sim.turn, "dry behind the wall")
	preload("res://src/perils.gd").flood(sim, [flat[0]])
	check(w.tiles[flat[0]].get("banked", false), "banks keep half of the mud away")
	var copy = preload("res://src/simulation.gd").new()
	check(copy.from_bytes(sim.to_bytes()) and D.rank(copy.world.tiles[id]) == 2, "saved")
	# A wave: every low shore in reach, and never far inland or uphill.
	var tried = 0
	for i in w.tiles.size():
		if tried > 30 or not hz.risk(w, i).has("Tsunami"): continue
		tried += 1
		for sev in [1, 2, 3]:
			var low = D.shore(w, i, sev)
			var salt = func(a): return w.tiles[a].water and w.tiles[a].kind != "Lake"
			for j in w.patch(i, 1 + sev):
				if w.tiles[j].kind == "Plains" and not w.tiles[j].water and not w.tiles[j].has("natural_id") and w.tiles[j].adj.any(salt): check(j in low, "every low coast in reach")
			for j in low: check(w.tiles[j].kind == "Plains" and (w.tiles[j].adj.any(salt) or sev > 1 and w.tiles[j].adj.any(func(a): return w.tiles[a].adj.any(salt))), "no farther than two tiles in")
	check(tried > 3, "coasts to try")
	# Healed ground gives more for a while.
	var P = sim.Perils
	for row in [["flooded", "Flooded", 1, 2], ["burnt", "burnt", 1, P.SCAR + 2], ["ashfall", "ash", 2, P.ASH + 2]]:
		var i = range(w.tiles.size()).filter(func(j): return w.tiles[j].kind == "Plains" and not w.tiles[j].water and w.tiles[j].bio == "Grassland" and not w.tiles[j].has("natural_id") and not w.tiles[j].has("flooded"))[7]
		var t = w.tiles[i]
		match row[0]:
			"flooded": P.flood(sim, [i])
			"burnt": P.burn(sim, [i])
			"ashfall": P.ashen(sim, [i])
		var sound = sim.sound_food(t)
		var was = sim.turn
		check(sim.ground_food(t) < sound or sound == 0, "less at first " + row[0])
		sim.turn = was + row[3]
		check(sim.ground_food(t) == sound + row[2] and "+%d food" % row[2] in P.scars(t, sim.turn), "more once healed %s: %d of %d" % [row[0], sim.ground_food(t), sound])
		sim.turn = was + 40
		check(sim.ground_food(t) == sound and P.scars(t, sim.turn) == "", "and then as before " + row[0])
		sim.turn = was
		t.erase(row[0])
		t.erase("ill")
	# A drought leaves the mountains alone, and no shader of a disaster reads the picture back.
	for f in ["omenpuff", "omen", "omenair", "cyclone"]:
		var code = load("res://art/%s.gdshader" % f).code
		check(not "hint_depth_texture" in code and not "hint_screen_texture" in code, f + " reads nothing back")
	check(not "OmniLight3D" in load("res://src/calamity.gd").source_code, "no lamps over the land")
	print("OK v53_weather" if bad == 0 else "FAILED %d" % bad)
	quit(mini(bad, 1))
