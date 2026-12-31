extends SceneTree
## The climate of the ages: the ice comes and goes, every spell is heard once, industry warms and keepers steer.
func _initialize():
	var Sim = load("res://src/simulation.gd")
	var sim = Sim.new()
	sim.setup(78, 0, 1)
	var E = sim.Climate.Epochs
	var count = func(b): return sim.world.tiles.filter(func(t): return t.bio == b).size()
	print("OK dawn ", E.total(sim), " ice ", E.iced(sim), "% tundra ", count.call("Tundra"), " sea ice ", count.call("Sea ice"), " held ", sim.world.tiles.filter(func(t): return t.has("clime")).size(), " of ", sim.world.tiles.size())
	assert(E.icy(sim))
	var bridges = E.shelf(sim)
	var dry = sim.world.tiles.filter(func(t): return not t.water).size()
	print("OK shelf ", bridges, " of ", dry)
	sim.units[0].at = range(sim.world.tiles.size()).filter(func(i): return sim.world.tiles[i].has("shelf"))[0]
	var told = {}
	for age in 12:
		for f in sim.players: f.age = age
		for n in 40:
			sim.turn += 1
			E.play_round(sim)
			if E.spell(sim): told[E.spell(sim)[0]] = told.get(E.spell(sim)[0], 0) + 1
		print("OK age ", age, " total %.2f" % E.total(sim), " ice ", E.iced(sim), "% changed tiles ", sim.world.tiles.filter(func(t): return t.has("clime")).size())
	print("OK spells ", told)
	assert(E.shelf(sim) == 0 and sim.world.tiles.filter(func(t): return not t.water).size() == dry - bridges and not sim.world.tiles[sim.units[0].at].water)
	assert(told.size() == 11 and not E.icy(sim))
	assert(E.melted(sim) < 0.05)
	for heat in [1.0, 2.0]:
		sim.society.warming = heat
		for n in 40:
			sim.turn += 1
			E.play_round(sim)
		print("OK at +%d caps melted %.2f sea %.1f m" % [heat, E.melted(sim), sim.Climate.sea_level(sim)])
	sim.society.warming = 3.0
	for n in 60:
		sim.turn += 1
		E.play_round(sim)
	print("OK caps melted %.2f sea %.1f m" % [E.melted(sim), sim.Climate.sea_level(sim)])
	print("OK warm world: desert ", count.call("Desert"), " tundra ", count.call("Tundra"), " ice ", E.iced(sim), "%")
	var p = sim.players[0]
	p.projects.append_array(["Atmospheric cooling", "Weather control"])
	E.set_aim(p, -1.0)
	for n in 160: sim.Climate.cool(sim, p)
	assert(is_equal_approx(E.total(sim), -1.0))
	for n in 60:
		sim.turn += 1
		E.play_round(sim)
	print("OK cooled: caps melted %.2f" % E.melted(sim))
	assert(E.melted(sim) < 0.05)
	E.set_sky(sim, p, "rain")
	assert(E.sky(sim, p) == "rain")
	var kept = Sim.new()
	kept.from_bytes(sim.to_bytes()) if kept.has_method("from_bytes") else null
	print("OK epochs")
	quit(0)
