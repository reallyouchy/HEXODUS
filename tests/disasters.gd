extends SceneTree
## Every kind of disaster must do harm, leave a gift, and mark only what it may. Craters must reach the land.
func _initialize(): call_deferred("run")
func run():
	create_timer(100).timeout.connect(func(): quit(1))
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(78, 0, 2, 1, {})
	var w = sim.world
	var hz = sim.hazards
	var rng = RandomNumberGenerator.new()
	rng.seed = 9
	sim.p.tech.append("Fire")
	var why = sim.found(sim.units[0])
	print("town: ", why)
	if sim.cities.is_empty(): quit(1)
	var c = null
	c = sim.cities[0]
	for kind in hz.KINDS:
		for sev in range(3):
			c.pop = 9
			c.hp = 100
			c.prod = 60
			c.erase("drought")
			for i in w.patch(c.at, 2):
				if not w.tiles[i].water and i != c.at and not w.tiles[i].improvement: w.tiles[i].improvement = "Farm"
			hz.recent = []
			var before = c.pop * 10 + c.hp + c.prod
			hz.strike(sim, kind, c, c.at, sev, rng)
			assert(hz.recent.size() == 1)
			var ev = hz.recent[0]
			assert(ev.path.size() >= 1 and ev.kind == kind and not ev.msg.is_empty())
			for i in ev.path: assert(not w.tiles[i].water)
			assert(c.pop >= 1 and c.hp >= 10 and c.prod >= 0)
			assert(c.shock_end > sim.turn)
			if sev == 2:
				assert(ev.grade == 2 and hz.grade_name(kind, 2) in ev.msg)
				print(kind, " ", before, " -> ", c.pop * 10 + c.hp + c.prod, "  ", ev.msg)
				if kind not in ["Earthquake", "Tsunami"] and hz.KINDS[kind].gift != "none": assert("   ·   " in ev.msg)
		assert(hz.KINDS[kind].harm and hz.KINDS[kind].gift)
	# A crater is a real hollow with a raised rim.
	var pits = range(w.tiles.size()).filter(func(i): return w.tiles[i].has("crater"))
	assert(pits.size() > 0)
	for i in pits:
		var p = w.tiles[i].p
		var rim = -1.0
		var side = p.cross(Vector3.UP).normalized()
		for a in 12: rim = maxf(rim, w.landscape((p + side.rotated(p, a * TAU / 12) * w.spacing * 0.27).normalized(), i)[0])
		print("crater ", i, " floor ", snappedf(w.landscape(p, i)[0], 0.001), " rim ", snappedf(rim, 0.001))
		assert(rim > w.landscape(p, i)[0])
		assert(w.tiles[i].res == "Meteorite")
	# Long play: events come, none too often, and no wild one falls on a town.
	var tally = {}
	for n in 400:
		sim.turn += 1
		for ev in hz.play_round(sim):
			tally[ev.kind] = tally.get(ev.kind, 0) + 1
			if ev.owner < 0 and ev.kind != "Eruption": assert(not sim.city_at(ev.at))
	print("400 rounds: ", tally)
	assert(tally.get("Meteorite", 0) <= 12)
	# What is chosen is what appears.
	for pick in [[], [0, 5, 22]]:
		var s2 = preload("res://src/simulation.gd").new()
		s2.setup(12, 0, 1, 1, {"map": {"wonders": pick}})
		for t in s2.world.tiles: assert(not t.has("natural_id") or t.natural_id in pick)
	print("disasters ok")
	quit()
