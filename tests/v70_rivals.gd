extends SceneTree
## How far rivals get among the worlds, stars and galaxies. SPAN=1..3 (the space age it begins in) TURNS=60 LEVEL=1
func _initialize(): call_deferred("run")
func env(k, n): return int(OS.get_environment(k)) if OS.get_environment(k) else n
func run():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	var far = env("SPAN", 1)
	sim.setup(env("SEED", 5), 0, 1, 1, {"outset": far, "win_age": 11 + far, "even": true, "difficulty": env("LEVEL", 1), "civs": [0, 1, 2, 3, 4], "turn_limit": 0})
	var show = func():
		var out = []
		for f in sim.players.slice(1):
			var n = {"planetary": 0, "stellar": 0, "galactic": 0}
			for e in sim.Townships.places(sim, f): n[e[0]] += 1
			out.append("%d/%d/%d st%d fl%d c%d g%d w%d%s" % [n.planetary, n.stellar, n.galactic, sim.Realms.stations(f).size() if f.has("realm") else 0, f.realm.fleet.size() if f.has("realm") else 0, f.stock.get("Components", 0), f.stock.Gold, f.realm.fleet.filter(func(x): return sim.Armada.warship(sim, x)).size(), f.war])
		print("TURN ", sim.turn, "  ", "  |  ".join(out))
	if OS.get_environment("WAR"): sim.Armada.wage(sim, sim.players[1], sim.players[2], "a test")
	show.call()
	var t0 = Time.get_ticks_msec()
	var worst = 0
	var knew = {}
	var keys = sim.Rival.SKY + ["Stellar Engineering Science", "Space Navigation", "Galactic Charter"]
	print("AGES ", keys.map(func(k): return [k, sim.lore.nodes[k].age if sim.lore.nodes.has(k) else -1, k in sim.players[1].tech]), " claim from ", sim.claim_turn(), " age length ", sim.age_length())
	for n in env("TURNS", 60):
		var t = Time.get_ticks_msec()
		await sim.next_turn()
		worst = maxi(worst, Time.get_ticks_msec() - t)
		for k in keys: if not knew.has(k) and k in sim.players[1].tech: knew[k] = sim.turn
		if n % 10 == 9 and OS.get_environment("WHY"):
			var f = sim.players[1]
			sim.p = f
			sim.active = 1
			var E = sim.Expanse
			for scale in E.SCALES.filter(func(k): return sim.Realms.open(sim, f, k)):
				var all = E.sites(sim, scale)
				print("TURN WHY ", scale, " goal ", E.goal(sim, f, scale), " have ", E.mine(sim, f, scale), " sites ", all.size(), " seen ", all.filter(func(k): return sim.Realms.probed(sim, f, scale, k)).size(), " ready ", all.filter(func(k): return E.ready(sim, f, scale, k)).size(), " fleet ", f.realm.fleet.filter(func(x): return x.scale == scale).map(func(x): return [x.unit.kind, x.at, x.to, sim.Armada.due_of(x) if x.to else 0]), " yard ", f.realm.get("yard", []).filter(func(j): return j.get("scale", "") == scale or j.place == sim.Realms.home_of(sim, scale)).map(func(j): return [j.kind, j.place, j.due]))
			sim.p = sim.players[0]
			sim.active = 0
		if n % 10 == 9: show.call()
		if sim.winner >= 0:
			print("WON by ", sim.winner, " ", sim.win_path, " turn ", sim.turn)
			break
		if Time.get_ticks_msec() - t0 > 85000: break
	show.call()
	for f in sim.players.slice(1): print("NEWS ", f.id, " ", f.events.filter(func(e): return ["is yours", "took ", "destroyed", "Siege", "was lost", "prize", "began a war"].any(func(w): return w in str(e))).slice(0, 7))
	print("TURN learned ", knew)
	print("TIME %.2f s a turn, slowest %.2f" % [(Time.get_ticks_msec() - t0) / 1000.0 / maxi(1, env("TURNS", 60)), worst / 1000.0])
	if sim.has_method("hold"): print("HOLD ", sim.players.map(func(f): return sim.hold(f)), " need ", sim.hold_needed())
	quit()
