extends SceneTree
## How fast a first camp grows and sends out its band, on every kind of ground. No graphics needed:
## godot --headless --script tests/camp_growth.gd
## SECOND, MORE, SPARE, ORDER and BAND (in percent) try other figures than those of the game (Sim.CAMP). HEARTH=1 lights a hearth first.
const Sim = preload("res://src/simulation.gd")
func env(k, d): return int(OS.get_environment(k)) if OS.get_environment(k) else d
func _init():
	for k in ["order", "second", "more", "spare"]: Sim.CAMP[k] = env(k.to_upper(), Sim.CAMP[k])
	Sim.CAMP.band = env("BAND", int(Sim.CAMP.band * 100)) / 100.0
	var hearth = env("HEARTH", 0)
	var bad = 0
	var start = Sim.new()
	start.setup(env("SEED", 78), 0, 1, 1, {"victories": []})
	start.p.tech.append("Fire")
	if env("SHELTER", 0): start.p.tech.append("Shelter")
	if hearth: start.stash(start.p, "Wood", 1)
	var kept = start.to_bytes()
	var rows = {}
	var spots = range(start.world.tiles.size()).filter(func(i): return not start.world.tiles[i].water and start.world.near(i, start.p.home) < env("REACH", 9))
	for n in mini(env("SPOTS", 60), spots.size()):
		var sim = Sim.new()
		sim.from_bytes(kept)
		var band = sim.troops(0)[0]
		band.at = spots[n * spots.size() / mini(env("SPOTS", 60), spots.size())]
		band.mp = 2
		if sim.found(band): continue
		var c = sim.towns(0)[0]
		var spare = sim.income(c)[0]
		var work = sim.income(c)[1]
		if env("LOOK", 0): print(spare, " ", sim.world.tiles[c.at].bio, " ", sim.world.tiles[c.at].kind, " food ", sim.food_yield(sim.world.tiles[c.at]), " works ", sim.work(c).map(func(i): return [i == c.at, sim.food_yield(sim.world.tiles[i])]), " land ", sim.land_of(c).map(func(i): return sim.food_yield(sim.world.tiles[i])))
		var second = 0
		var left = 0
		var end = 0
		for t in range(1, 14):
			if hearth and t == 1: sim.enqueue("Hearth", c)
			if not left and c.job != "Hunter-gatherer" and "Hunter-gatherer" not in c.get("queue", []) and sim.allowed("Hunter-gatherer", c): sim.enqueue("Hunter-gatherer", c)
			sim.next_turn()
			if sim.troops(0) and not left and sim.p.get("sent", {}): left = t
			if not second and (c.pop > 1 or left): second = t
			if c not in sim.cities:
				end = t
				break
		if not rows.has(spare): rows[spare] = []
		rows[spare].append([second, left, end, work])
	var keys = rows.keys()
	keys.sort()
	print(Sim.CAMP, " hearth ", hearth)
	for k in keys:
		var r = rows[k]
		print("spare food %+d   camps %d   work %s   second %s   band %s   ended %s" % [k, r.size(), r.map(func(x): return x[3]), r.map(func(x): return x[0]), r.map(func(x): return x[1]), r.map(func(x): return x[2])])
	quit()
