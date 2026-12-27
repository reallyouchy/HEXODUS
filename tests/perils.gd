extends SceneTree
## How disasters last: a fire and a flood for a turn, an eruption with its build-up and its ash, storms that travel,
## and a sickness that goes from town to town.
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
	var rng = RandomNumberGenerator.new()
	rng.seed = 4
	sim.p.tech.append_array(["Fire", "Domestication", "Agriculture"])
	sim.found(sim.units[0])
	var c = sim.cities[0]
	sim.options.disasters = 0
	var step = func():
		sim.turn += 1
		hz.play_round(sim)
	# Fire: one turn of flame, then a scar that fades.
	var i = -1
	for k in w.tiles.size(): if w.tiles[k].bio == "Grassland" and w.tiles[k].kind == "Plains" and w.tiles[k].river < 0 and not w.tiles[k].has("natural_id") and sim.sound_food(w.tiles[k]) >= 2: i = k
	var t = w.tiles[i]
	var before = sim.sound_food(t)
	hz.strike(sim, "Wildfire", null, i, 1, rng)
	check(t.get("burning", -1) == sim.turn and sim.ground_food(t) == 0, "it burns")
	check(hz.live.any(func(e): return e.kind == "Wildfire"), "the fire stands")
	step.call()
	check(not hz.live.any(func(e): return e.kind == "Wildfire") and sim.Perils.barred(t, sim.turn) == "", "out after a turn")
	var first = sim.Perils.bounty(t, sim.turn)
	check(first < 0.7, "a scar is left %s" % first)
	for n in 7: step.call()
	check(sim.Perils.bounty(t, sim.turn) == 1.0 and before > 0, "the scar has healed")
	# Flood: nothing is built or mended until it drains.
	var r = -1
	for k in w.tiles.size(): if w.tiles[k].river >= 0 and not w.tiles[k].water and not w.tiles[k].get("navigable", false) and not w.tiles[k].has("natural_id"): r = k
	hz.strike(sim, "Flood", null, r, 2, rng)
	check(sim.Perils.barred(w.tiles[r], sim.turn) != "", "under water")
	w.tiles[r].owner = 0
	check("water" in sim.improve_check(c, "Farm", r) or r not in sim.territory(c), "no work under water")
	step.call()
	check(sim.Perils.barred(w.tiles[r], sim.turn) == "", "drained")
	# Eruption: it stirs, it blows, and ash goes on spreading.
	var v = range(w.tiles.size()).filter(func(k): return w.tiles[k].kind == "Volcano")
	check(v.size() > 0, "a volcano")
	if v:
		var at = v[0]
		sim.Perils.stir(sim, at, rng)
		check(w.vent_state(at, sim.turn) == 1, "it smokes first")
		var n = 0
		while w.tiles[at].has("waking") and n < 6:
			step.call()
			n += 1
		check(n >= 2 and w.vent_state(at, sim.turn) == 2, "it erupts after some turns: %d" % n)
		var fallen = func(): return w.tiles.filter(func(q): return q.has("ashfall")).size()
		var had = fallen.call()
		step.call()
		check(w.vent_state(at, sim.turn) == 1, "one turn of fire")
		step.call()
		check(fallen.call() > had, "ash spreads %d > %d" % [fallen.call(), had])
		for k in 14: step.call()
		check(w.tiles.all(func(q): return sim.Perils.bounty(q, sim.turn) == 1.0), "all of it has turned to soil")
	# A hurricane starts at sea, moves each turn and ends.
	var coasts = range(w.tiles.size()).filter(func(k): return hz.risk(w, k).has("Hurricane"))
	var seen = 0
	for k in coasts.slice(0, 6):
		hz.live = []
		if not sim.Perils.spawn_at_sea(sim, k, 2, rng): continue
		var e = hz.live[0]
		check(w.tiles[e.at].water, "born at sea")
		var trail = [e.at]
		while hz.live.any(func(x): return x.kind == "Hurricane") and trail.size() < 30:
			step.call()
			if hz.live.any(func(x): return x.kind == "Hurricane"): trail.append(e.at)
		check(trail.size() < 14, "it ends")
		for j in range(1, trail.size()): check(trail[j] != trail[j - 1], "it moves")
		if trail.any(func(q): return not w.tiles[q].water): seen += 1
	print("landfalls ", seen, " of ", mini(6, coasts.size()), "   pace ", sim.Perils.pace(sim, "Hurricane"))
	# The others travel over land.
	for kind in ["Blizzard", "Sandstorm", "Tornado", "Locusts"]:
		var spots = range(w.tiles.size()).filter(func(k): return hz.risk(w, k).has(kind) and w.tiles[k].adj.all(func(a): return not w.tiles[a].water))
		if spots.is_empty(): continue
		hz.live = []
		hz.strike(sim, kind, null, spots[spots.size() / 2], 2, rng)
		var e = hz.live[0]
		var trail = [e.at]
		while not hz.live.is_empty() and trail.size() < 20:
			step.call()
			trail.append(e.at)
		print(kind, " ", trail)
		check(trail.size() > 1 and trail[0] != trail[1] and trail.size() < 12, kind + " moves and ends")
	# Drought lasts, then fades.
	hz.live = []
	hz.strike(sim, "Drought", null, i, 1, rng)
	step.call()
	check(sim.Perils.dryness(t, sim.turn) == 1.0, "still dry")
	for n in 10: step.call()
	check(sim.Perils.dryness(t, sim.turn) == 0.0, "rain has come")
	# Sickness goes along a trade route.
	var other = null
	for k in w.tiles.size():
		if sim.city_at(k) or w.tiles[k].water or w.near(k, c.at) < 9.0 or w.tiles[k].kind == "Mountains": continue
		other = c.duplicate(true)
		other.at = k
		other.name = "Farther"
		other.pop = 9
		sim.cities.append(other)
		break
	c.pop = 9
	c.plague = sim.turn + 6
	other.erase("plague")
	sim.players[0].lanes = [{"path": [c.at, other.at]}]
	var caught = false
	for n in 60:
		c.plague = sim.turn + 6
		sim.Perils.contagion(sim, 1.0, rng)
		if other.get("plague", 0) > sim.turn: caught = true
	check(caught and hz.recent[-1].msg.contains("merchants"), "caravans carry it")
	# What is under way survives a save.
	hz.live = []
	hz.strike(sim, "Blizzard", null, i, 1, rng)
	var copy = preload("res://src/simulation.gd").new()
	sim.players[0].lanes = []
	check(copy.from_bytes(sim.to_bytes()) and copy.hazards.live.size() == 1, "saved")
	print("PASS • perils" if bad == 0 else "FAILED %d" % bad)
	quit(bad)
