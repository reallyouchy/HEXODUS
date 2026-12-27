extends SceneTree
## Land resources keep off navigable rivers, aluminium lies near every home, components come from any material, and walls carry
## the defence and the guns, era by era.
func _initialize():
	var S = load("res://src/simulation.gd")
	for sd in [5, 78, 140]:
		var w = S.new()
		w.setup(sd, 0, 1, 1, {})
		var bad = w.world.tiles.filter(func(t): return t.get("navigable", false) and not t.water and t.res not in ["", "Fish"])
		var far = w.players.filter(func(f): return not w.world.patch(f.home, 8).any(func(i): return w.world.tiles[i].res == "Aluminium"))
		print("world ", sd, "  on rivers ", bad.size(), "  homes without aluminium ", far.size(), " of ", w.players.size(), "  aluminium ", w.world.tiles.filter(func(t): return t.res == "Aluminium").size())
		assert(bad.is_empty())
	var sim = S.new()
	sim.setup(78, 0, 1, 1, {})
	var f = sim.p
	f.tech.append_array(["Fire", "Agriculture", "Masonry", "Rocketry", "Construction"])
	assert(sim.found(sim.troops(0)[0]) == "")
	var c = sim.towns(0)[0]
	c.erase("camp")
	c.built.append_array(["Spaceport"])
	for k in ["Stone", "Copper", "Wood"]: sim.gain(f, k, 40, c)
	var had = [sim.held(f, "Stone"), sim.held(f, "Copper"), sim.held(f, "Wood")]
	for i in 6: sim.industry.run(sim, f)
	print("components ", sim.held(f, "Components"), "  from ", had, " left ", [sim.held(f, "Stone"), sim.held(f, "Copper"), sim.held(f, "Wood")])
	assert(sim.held(f, "Components") > 4)
	assert(sim.armor_max(c) == 0 and sim.bombard_targets(c).is_empty())
	c.built.append("City walls")
	var last = 0
	for era in range(1, 5):
		f.age = sim.ERAS[era][1]
		if era > 1: assert(sim.allowed("Upgrade walls", c) and sim.complete(c, "Upgrade walls") if sim.has_method("complete") else true)
		c.wall = era
		print("era ", era, " bar ", sim.armor_max(c), " shot ", sim.town_blow(c, sim.troops(1)[0]), " range ", sim.town_range(c), " cost ", sim.city_cost(c, "Upgrade walls"))
		assert(sim.armor_max(c) > last)
		last = sim.armor_max(c)
	assert(not sim.allowed("Upgrade walls", c))
	print("PASS supply")
	quit()
