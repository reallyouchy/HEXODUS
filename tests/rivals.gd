extends SceneTree
## How the rivals fare at one difficulty: LEVEL=0..3 SEED=.. TURNS=..
func _initialize():
	var S = load("res://src/simulation.gd")
	var level = int(OS.get_environment("LEVEL") if OS.get_environment("LEVEL") else "1")
	var turns = int(OS.get_environment("TURNS") if OS.get_environment("TURNS") else "100")
	var start = Time.get_ticks_msec()
	var sum_ = [0, 0, 0, 0]
	for sd in (Array(OS.get_environment("SEEDS").split(",")).map(func(x): return int(x)) if OS.get_environment("SEEDS") else [5, 9, 21]):
		var sim = S.new()
		sim.setup(sd, 0, 1, 1, {"difficulty": level})
		for i in turns:
			sim.next_turn()
			if Time.get_ticks_msec() - start > 80000: break
			if i % 80 == 79 or i == turns - 1: print("L", level, " seed ", sd, " t", sim.turn, " ", sim.players.slice(1).map(func(q): return "age %d tech %d pop %s army %d gold %d" % [q.age, q.tech.size(), sim.towns(q.id).map(func(c): return c.pop), sim.troops(q.id).filter(func(u): return sim.Warfare.fights(sim, u)).size(), q.stock.Gold]))
		for q in sim.players.slice(1):
			sum_[0] += sim.towns(q.id).reduce(func(a, c): return a + c.pop, 0)
			sum_[1] += sim.towns(q.id).size()
			sum_[2] += q.tech.size()
			sum_[3] += sim.units.filter(func(u): return u.owner == q.id).size()
		print("AVG L", level, " t", sim.turn, " residents %.1f cities %.1f discoveries %.1f units %.1f" % [sum_[0] / 9.0, sum_[1] / 9.0, sum_[2] / 9.0, sum_[3] / 9.0])
	quit()
