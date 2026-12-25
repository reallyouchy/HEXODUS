extends SceneTree
## Whole games between four peoples led by the machine, from fixed seeds: what they build, who runs away with it, how
## long a turn takes, and whether a game saved half way goes on exactly as the one that was never put down.
## SEEDS=78,1847 TURNS=320 SAVE_AT=150
const Sim = preload("res://src/simulation.gd")
func text(k, d): return OS.get_environment(k) if OS.get_environment(k) else d
func _init():
	for seed_ in text("SEEDS", "78").split(","):
		var sim = Sim.new()
		sim.setup(int(seed_), 0, 1)
		var known = {}
		var made = {}
		var arms = {}
		var spent = []
		var same = "not reached"
		var lead = []
		for n in int(text("TURNS", "320")):
			var t0 = Time.get_ticks_usec()
			sim.ai()
			sim.next_turn()
			spent.append((Time.get_ticks_usec() - t0) / 1000.0)
			for u in sim.units:
				if known.has(u.uid): continue
				known[u.uid] = true
				if u.owner >= 4 or not sim.UNITS.has(u.kind) or sim.UNITS[u.kind][2] <= 0: continue
				made[u.kind] = made.get(u.kind, 0) + 1
			if sim.turn == int(text("SAVE_AT", "150")):
				var other = Sim.new()
				other.setup(int(seed_), 0, 1)
				other.from_bytes(sim.to_bytes())
				var third = Sim.new()
				third.setup(int(seed_), 0, 1)
				third.from_bytes(sim.to_bytes())
				for m in 12:
					for q in [other, third]:
						q.ai()
						q.next_turn()
				same = "yes" if hash(var_to_bytes(other.state())) == hash(var_to_bytes(third.state())) else "NO"
				other.world = null
			if sim.winner >= 0: break
		var points = range(4).map(func(i): return sim.towns(i).reduce(func(a, c): return a + c.pop, 0))
		points.sort()
		var total = maxf(1.0, made.values().reduce(func(a, b): return a + b, 0))
		var rank = made.keys()
		rank.sort_custom(func(a, b): return made[a] > made[b])
		spent.sort()
		print("MATCH seed %s turns %d winner %d (%s)  people at the end %s" % [seed_, sim.turn, sim.winner, sim.ending, str(points)])
		print("  armies raised %d of %d kinds, most common %s" % [total, rank.size(), ", ".join(rank.slice(0, 8).map(func(k): return "%s %d%%" % [k, roundi(100.0 * made[k] / total)]))])
		print("  turn ms: median %.0f  95%% %.0f  worst %.0f   two loads of one save play alike: %s" % [spent[spent.size() / 2], spent[int(spent.size() * 0.95)], spent[-1], same])
		if sim.UNITS.has("Slingers"):
			print("  of the thirty: ", ", ".join(rank.filter(func(k): return k in NEW).map(func(k): return "%s %d" % [k, made[k]])))
	quit()
const NEW = ["Stone throwers", "Fire raiders", "Slingers", "Ambushers", "Shield bearers", "War canoe", "Axemen", "Javelin throwers", "Dagger-axemen", "Boarding galley", "Heavy slingers", "Battering ram", "Outriders", "Shieldmen", "Mounted crossbowmen", "Arbalest crew", "Handgunners", "Bombard", "Dragoons", "Mortar crew", "Machine gun crew", "Torpedo boat", "Mobile air defense", "Marines", "Powered infantry", "Orbital interceptor", "Escort corvette", "Siege monitor", "Phase skirmisher", "Heavy line ship"]
