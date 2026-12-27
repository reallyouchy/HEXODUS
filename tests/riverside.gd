extends SceneTree
## Land beside a navigable river has fresh water and more food than the same land without one.
const Sim = preload("res://src/simulation.gd")
func _initialize():
	var sim = Sim.new()
	sim.setup(78, 0, 1, {"minors": 0})
	var T = sim.world.tiles
	var bad = 0
	var seen = 0
	var more = 0
	for i in T.size():
		var t = T[i]
		if not sim.world.riverside(t): continue
		seen += 1
		if t.water or t.get("navigable", false): bad += 1
		if not sim.Life.spring(sim, {"at": i}): bad += 1
		if t.kind not in ["Plains", "Hills"] or t.res or t.get("natural_id", 0) > 0: continue
		var with_ = sim.food_yield(t)
		var near = t.adj.filter(func(j): return T[j].get("navigable", false))
		for j in near: T[j].navigable = false
		var without = sim.food_yield(t)
		for j in near: T[j].navigable = true
		if with_ < without: bad += 1
		more += int(with_ > without)
	print("riverside tiles ", seen, ", richer ", more, ", wrong ", bad)
	print("PASS riverside" if bad == 0 and seen > 0 and more > seen / 3 else "FAILED riverside")
	quit(int(bad > 0 or more == 0))
