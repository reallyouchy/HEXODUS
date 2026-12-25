extends SceneTree
## The sea takes low coasts as the world warms, sea walls hold it, and cooling gives the land back. One coin for the world.
func _initialize(): call_deferred("run")
func run():
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(78, 0, 2, 1, {})
	var w = sim.world
	var C = sim.Climate
	sim.p.tech.append_array(["Fire", "Engineering"])
	# A town on a low coast with a farm beside it.
	var at = range(w.tiles.size()).filter(func(i): return C.need(sim, i) < 2.0 and w.tiles[i].adj.any(func(a): return C.need(sim, a) < 2.0) and w.tiles[i].adj.any(func(a): return not w.tiles[a].water and C.need(sim, a) == INF and w.tiles[a].kind == "Plains"))
	at = at.filter(func(i): return sim.posts.all(func(q): return w.near(i, q.at) > 4.0) and sim.units.all(func(u): return w.near(i, u.at) > 4.0))[0]
	sim.units[0].at = at
	print("found ", sim.found(sim.units[0]))
	var c = sim.towns(0)[0]
	c.pop = 6
	assert(c.at == at)
	var shore = w.tiles[at].adj.filter(func(a): return C.need(sim, a) < 2.0)[0]
	w.tiles[shore].improvement = "Farm"
	sim.society.warming = 0.0
	assert(not C.at_risk(sim, at))
	sim.society.warming = 2.5
	assert(C.at_risk(sim, at) and C.at_risk(sim, shore))
	w.tiles[shore].improvement = C.WALL
	assert(not C.at_risk(sim, at) and not C.at_risk(sim, shore))
	w.tiles[shore].improvement = "Farm"
	C.drown(sim, shore)
	C.settle(sim)
	assert(w.tiles[shore].water and w.tiles[shore].improvement == "" and w.waterway(shore))
	w.tiles[at].sinking = sim.turn + 2
	for n in 40:
		sim.turn += 1
		sim.society.warming = 3.6
		C.play_round(sim)
	var under = w.tiles.filter(func(t): return t.has("dry")).size()
	print("under water ", under)
	assert(under > 5 and sim.city_at(at) == null and w.tiles[at].water)
	assert(sim.towns(0).size() + sim.troops(0).size() > 0)
	# Saved and loaded alike, then given back.
	sim.from_bytes(sim.to_bytes())
	for n in 120:
		sim.turn += 1
		sim.society.warming = 0.0
		sim.Climate.play_round(sim)
	print("still under ", w.tiles.filter(func(t): return t.has("dry")).size())
	assert(not w.tiles.any(func(t): return t.has("dry")) and not w.tiles[at].water and w.tiles[at].kind == "Plains")
	var p = sim.p
	p.tech.append_array(["Climate Control", "Internet"])
	p.stock.Gold = 500
	sim.society.warming = 2.0
	# Cooling and weather control are projects a city finishes once, and then they work for good.
	var hall = {}  # the sea has taken every city by now, and these two ask nothing of the place
	assert(not C.running(sim, p, "cooling") and sim.Projects.check(sim, p, hall, "Atmospheric cooling") == "")
	sim.Projects.finish(sim, p, hall, "Atmospheric cooling")
	assert(C.running(sim, p, "cooling") and sim.Projects.check(sim, p, hall, "Atmospheric cooling") != "")
	C.play_round(sim)
	assert(sim.society.warming < 2.0 and p.stock.Gold == 500)
	# Someone who had weather control running in an older save keeps it.
	p.climate = {"shield": true}
	C.play_round(sim)
	assert("Weather control" in p.projects and C.running(sim, p, "shield") and p.stock.Gold == 500)
	var L = sim.Ledger
	assert(L.launch(sim, p, "Hexcoin") != "" and L.trade(sim, p, 1) != "")
	p.tech.append("Cryptocurrency")
	assert(L.launch(sim, p, "Hexcoin") == "" and L.launch(sim, sim.players[1], "Other") != "")
	assert(L.trade(sim, p, 10) == "" and L.held(p) == 30 and p.stock.Gold == 400)
	assert(L.trade(sim, p, -31) != "" and L.trade(sim, p, -30) == "")
	var rng = RandomNumberGenerator.new()
	for n in 60: L.round_(sim, rng)
	assert(L.price(sim) >= 1 and L.coin(sim).past.size() == 40)
	print("climate ok")
	quit()
