extends SceneTree
## The demographic transition: births and deaths of a plain city and of a well-run one in every age.
## godot --headless --script tests/transition.gd
const Sim = preload("res://src/simulation.gd")
func _init():
	var s = Sim.new()
	s.setup(78, 0, 1, 1, {})
	var L = s.Life
	for kind in ["plain", "well run"]:
		for age in 15:
			var tech = s.lore.nodes.keys().filter(func(k): return s.lore.nodes[k].age <= age)
			var built = s.BUILD.keys().filter(func(k): return k not in s.WONDERS and s.BUILD[k][0] in tech and not s.CIVS.any(func(x): return x[5] == k) and s.Clans.teacher(k) < 0) if kind == "well run" else []
			var pop = [2, 2, 3, 5, 7, 9, 11, 13, 15, 18, 22, 26, 28, 30, 30][age]
			var q = {"pop": pop, "net": pop * 0.6, "health": 70 if kind == "plain" else mini(100, 72 + 4 * age), "water": true, "happy": 60 if kind == "plain" else 80, "idle": 0, "room": 16 + 6 * int("Aqueduct" in built) + 3 * int("Bathhouse" in built) + 3 * int("Park" in built), "weary": 0.0, "taxes": 0.0, "plague": false, "siege": false}.merged(L.works(s, {"built": built})).merged(L.learning(tech))
			var v = L.parts(q).map(L.total)
			print("%s  %s age  pop %d  births %.1f  deaths %.1f  growth %+.1f" % [kind, s.AGES[age], pop, v[0], v[1], v[0] - v[1]])
	quit()
