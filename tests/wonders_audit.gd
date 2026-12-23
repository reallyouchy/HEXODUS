extends SceneTree
## Which natural wonders each kind of world gets. SEEDS=78,12 CASES=0,1,...
const CASES = [
	["standard", {}], ["small", {"freq": 11}], ["large", {"freq": 24}], ["archipelago small", {"freq": 11, "land": 0.26}],
	["ice age", {"heat": -0.12}], ["hothouse arid", {"heat": 0.1, "wet": -0.12}], ["lush pangaea", {"wet": 0.12, "land": 0.52}], ["earth", {"type": "terra"}]]
func _init():
	var Planet = load("res://src/planet.gd")
	var seeds = OS.get_environment("SEEDS").split(",") if OS.get_environment("SEEDS") else PackedStringArray(["78", "12", "1847"])
	var which = OS.get_environment("CASES").split(",") if OS.get_environment("CASES") else PackedStringArray(range(CASES.size()).map(func(x): return str(x)))
	for c in which:
		var case = CASES[int(c)]
		for s in seeds:
			var w = Planet.new()
			var t0 = Time.get_ticks_msec()
			w.generate(int(s), case[1].duplicate())
			var got = {}
			for i in w.naturals: got[w.tiles[i].natural_id] = true
			var missing = range(Planet.NATURALS.size()).filter(func(k): return not got.has(k)).map(func(k): return Planet.NATURALS[k][1])
			print(case[0], " seed ", s, ": ", got.size(), "/", Planet.NATURALS.size(), " missing ", missing, "  ", Time.get_ticks_msec() - t0, " ms")
	quit()
