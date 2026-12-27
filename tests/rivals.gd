extends SceneTree
## How the rivals fare at one difficulty: LEVEL=0..3 SEED=.. TURNS=..
func _initialize():
	var S = load("res://src/simulation.gd")
	var level = int(OS.get_environment("LEVEL") if OS.get_environment("LEVEL") else "1")
	var turns = int(OS.get_environment("TURNS") if OS.get_environment("TURNS") else "160")
	var start = Time.get_ticks_msec()
	for sd in [5, 9]:
		var sim = S.new()
		sim.setup(sd, 0, 1, 1, {"difficulty": level})
		for i in turns:
			sim.next_turn()
			if Time.get_ticks_msec() - start > 80000: break
			if i % 80 == 79 or i == turns - 1: print("L", level, " seed ", sd, " t", sim.turn, " ", sim.players.slice(1).map(func(q): return "age %d tech %d pop %s army %d gold %d" % [q.age, q.tech.size(), sim.towns(q.id).map(func(c): return c.pop), sim.troops(q.id).filter(func(u): return sim.Warfare.fights(sim, u)).size(), q.stock.Gold]))
	quit()
