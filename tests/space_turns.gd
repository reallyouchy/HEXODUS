extends SceneTree
## A dozen turns of a campaign that begins among the stars, with everybody at war, saved and opened again half way.
func _initialize():
	call_deferred("run")
func run():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	sim.setup(int(OS.get_environment("SEED")) if OS.get_environment("SEED") else 5, 0, 3, 1, {"outset": int(OS.get_environment("SPAN")) if OS.get_environment("SPAN") else 1})
	print("AGE ", sim.p.age, " fleets ", sim.players.map(func(f): return f.realm.fleet.size() if f.has("realm") else -1))
	for f in sim.players.slice(1): sim.Armada.wage(sim, sim.p, f, "a test")
	if sim.p.has("realm"): for s in sim.p.realm.fleet: s.hunt = true
	var fights = 0
	var t0 = Time.get_ticks_msec()
	for n in 12:
		sim.sky_fights.clear()
		await sim.next_turn()
		fights += sim.sky_fights.size()
		if n == 5:
			var again = S.new()
			again.from_bytes(sim.to_bytes())
			sim = again
		if Time.get_ticks_msec() - t0 > 50000: print("stopped at turn ", n); break
	print("OK turns ", sim.turn, " shown ", fights, " fleets ", sim.players.map(func(f): return f.realm.fleet.size() if f.has("realm") else -1))
	quit()
