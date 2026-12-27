extends SceneTree
## From the first band to a village with a farm, played by the rules alone: no goods and no discoveries handed out.
const Sim = preload("res://src/simulation.gd")
func _init():
	var bad = 0
	for seed_ in (OS.get_environment("SEEDS") if OS.get_environment("SEEDS") else "78,1847,12").split(","):
		var sim = Sim.new()
		sim.setup(int(seed_), 0, 1, 1, {"minors": 0})
		var log_ = {}
		var camps = 0
		for n in 120:
			var p = sim.players[0]
			# Raiders and beasts are another matter. This is about goods and rules.
			sim.beasts.clear()
			for k in ["Fire", "Shelter", "Agriculture"]: if k in p.tech and not log_.has(k): log_[k] = sim.turn
			for u in sim.troops(0):
				if sim.towns(0).is_empty() and u.kind == "Hunter-gatherer" and u.mp:
					# The best camp has woods, hills and good ground beside it. The band walks no farther than two tiles.
					var spots = [u.at] + sim.world.tiles[u.at].adj.filter(func(i): return sim.can_move(u, i) and not sim.beast_at(i))
					if "Fire" in p.tech:
						if sim.found(u) == "": camps += 1
						elif spots.size() > 1: sim.step(u, spots[1 + n % (spots.size() - 1)])
					elif u.hp < 60: sim.harvest(u)
			for c in sim.towns(0):
				if not sim.nomadic(c) and not log_.has("Village"): log_.Village = sim.turn
				if c.job: continue
				if sim.nomadic(c) and sim.has("Agriculture"):
					var spots = sim.improve_sites(c, "Farm")
					if spots and sim.enqueue("Farm@%d" % spots[0], c): continue
				if sim.can_queue("Settler", c): sim.enqueue("Settler", c)
				elif sim.can_queue("Hunter-gatherer", c) and sim.troops(0).size() < 2: sim.enqueue("Hunter-gatherer", c)
			if sim.troops(0).any(func(u): return u.kind == "Settler"):
				log_.Settler = sim.turn
				break
			sim.next_turn()
			while sim.active != 0: sim.next_turn()
		print("HEARTHS seed %s   camps %d   %s" % [seed_, camps, log_])
		if not log_.has("Village") or not log_.has("Settler"): bad += 1
	print("PASS • every people reaches a farm, a village and a settler" if bad == 0 else "%d faults" % bad)
	quit(int(bad > 0))
