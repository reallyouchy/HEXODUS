extends SceneTree
## The health of nature: how it goes in games that begin in several ages, and what it does to food and herds.
## FROM=0 the age it begins in, TURNS=60. Without FROM the rules alone are checked.
var bad = 0
func _initialize(): call_deferred("run")
func check(ok, what):
	if not ok:
		bad += 1
		push_error("failed " + what)
func show(sim):
	var N = sim.Nature
	var e = []
	for f in sim.players:
		var worn = 0
		var food = 0
		var air = 0.0
		for c in sim.towns(f.id):
			worn += c.get("worn", 0)
			food += sim.income(c)[0] if sim.income(c) is Array else sim.income(c).food
			air = maxf(air, c.get("pollution", 0.0))
		e.append("%d%% (%d towns, food %d, lost %d, air %d)" % [roundi(N.land(sim, f.id) * 100), sim.towns(f.id).size(), food, worn, air])
	print("TURN %d world %d%% warm %.1f herds %d  | " % [sim.turn, roundi(N.world(sim) * 100), sim.society.warming, sim.Wildlife.wild(sim).size()], "  ".join(e))
func run():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	if OS.has_environment("FROM"):
		sim.setup(int(OS.get_environment("SEED")) if OS.get_environment("SEED") else 5, 0, 1, 1, {"begin": int(OS.get_environment("FROM")), "win_age": 14, "civs": [0, 1, 2, 3, 4], "turn_limit": 0, "observe": true})
		var t0 = Time.get_ticks_msec()
		for n in int(OS.get_environment("TURNS")) if OS.get_environment("TURNS") else 60:
			if n % 10 == 0: show(sim)
			await sim.next_turn()
			if Time.get_ticks_msec() - t0 > 88000: break
		show(sim)
		print("WHY ", sim.Nature.reasons(sim), "\nWHY ", sim.Nature.reasons(sim, 1))
		quit()
		return
	sim.setup(5, 0, 1, 1, {"civs": [0, 1, 2]})
	var N = sim.Nature
	check(N.world(sim) == 1.0 and N.cut(sim.world.tiles[0]) == 0.0, "whole at first")
	# A city among mines under foul air wears its country down, and its fields give less.
	var band = sim.troops(0).filter(sim.Bands.founder)[0]
	sim.p.tech.append("Fire")
	check(sim.found(band) == "", "a camp")
	var c = sim.towns(0)[0]
	c.pop = 6
	for i in sim.territory(c): if i != c.at and not sim.world.tiles[i].water: sim.world.tiles[i].improvement = "Farm" if i % 2 else "Mine"
	c.pollution = 60.0
	sim.society.warming = 3.0
	for n in 40:
		sim.turn += 1
		c.pollution = 60.0
		N.play_round(sim)
	var low = N.city(sim, c)
	var all = N.world(sim)
	print("worn ", low, " world ", all, " ", N.reasons(sim, 0))
	check(low < 0.3 and all > 0.5, "worn by people")
	var poor = sim.income(c)
	check(c.worn > 0, "food is lost")
	for i in sim.territory(c): sim.world.tiles[i].erase("life")
	var rich = sim.income(c)
	check(c.worn == 0, "and none where the land is whole")
	print("income ", poor, " -> ", rich)
	# Bioengineering brings it back with every mine in its place.
	for i in sim.territory(c): sim.world.tiles[i].life = 0.1
	for k in ["Ecology", "Genetic Engineering", "Engineered Biospheres"]: sim.p.tech.append(k)
	c.pollution = 5.0
	sim.society.warming = 0.5
	for n in 80:
		sim.turn += 1
		N.play_round(sim)
	print("healed ", N.city(sim, c))
	check(N.city(sim, c) > 0.85, "lush again")
	print("PASS nature" if bad == 0 else "FAIL %d" % bad)
	quit()
