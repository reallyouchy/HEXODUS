extends SceneTree
## How many tiles each wonder could stand on, over several worlds: every wonder must have a home on most of them,
## and none may be so easy that its land means nothing. WORLDS=78,5,...
const Works = preload("res://src/works.gd")
func _initialize(): call_deferred("run")
func run():
	var seeds = (OS.get_environment("WORLDS") if OS.get_environment("WORLDS") else "78,5,11,23").split(",")
	var rows = {}
	for s in seeds:
		var sim = preload("res://src/simulation.gd").new()
		sim.setup(int(s), 0, 1)
		var land = sim.world.tiles.filter(func(t): return not t.water).size()
		for k in Works.SITES:
			var n = 0
			for i in sim.world.tiles.size(): if not sim.world.tiles[i].has("natural_id") and Works.suits(sim, i, Works.SITES[k]) == "": n += 1
			if not rows.has(k): rows[k] = []
			rows[k].append(n)
		print("world ", s, " tiles ", sim.world.tiles.size(), " land ", land)
	var bad = 0
	for k in rows:
		var rule = Works.SITES[k]
		var narrow = rule.get("water", false) or rule.has("kinds") and rule.has("bios") and rule.bios.size() <= 3 and rule.kinds.size() <= 2
		var none = rows[k].filter(func(n): return n < 3).size()
		if none * 4 > rows[k].size() or not narrow:
			bad += 1
			print("WRONG ", k, " ", rows[k], "" if narrow else " asks for no land in particular")
		elif OS.get_environment("LIST"): print(k, " ", rows[k])
	print("lands: %d wonders, %d wrong" % [rows.size(), bad])
	quit(1 if bad else 0)
