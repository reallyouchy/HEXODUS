extends SceneTree
## One fighting unit to a tile. Two of a kind make a division, two divisions a corps, two corps an army.
func _initialize():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	sim.setup(9, 0, 1, 1, {"difficulty": 2})
	for f in sim.players: f.tech.append("Hierarchy")
	var w = sim.world
	var p = sim.players[0]
	var at = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and not w.tiles[i].water and sim.unit_at(i) == null and sim.beast_at(i) == null and not sim.post_at(i) and w.tiles[i].adj.all(func(j): return w.tiles[j].kind == "Plains" and not w.tiles[j].water and not w.tiles[j].get("navigable", false) and not w.tiles[i].get("navigable", false) and w.tiles[j].owner < 0 and not w.edge_cliff(i, j) and sim.unit_at(j) == null and sim.beast_at(j) == null and not sim.post_at(j)))[0]
	var near = w.tiles[at].adj
	var make = func(k, i):
		var u = sim.spawn(0, k, i)
		u.mp = 3
		return u
	var a = make.call("Archers", at)
	var one = sim.power(a)
	var b = make.call("Archers", near[0])
	var went = sim.step(b, at)
	print(went, " ", b.force, " ", sim.unit_name(b), " ", sim.unit_at(at) == b)
	assert(went == "" and b.force == 2 and a not in sim.units and sim.unit_name(b) == "Archers division")
	var c = make.call("Archers", near[1])
	assert(sim.merge(c) != "", "a lone unit joined a division")
	c.force = 2
	c.mp = 3
	assert(sim.merge(c) == "" and c.force == 3 and sim.unit_name(c) == "Archers corps")
	var d = make.call("Archers", near[2])
	d.force = 3
	sim.units.erase(b)
	c.at = near[1]
	d.at = at
	assert(sim.merge(d) == "" and d.force == 4 and sim.unit_name(d) == "Archers army")
	print("strength ", one, " to ", sim.power(d))
	# Another kind may not share, though it can change places.
	var e = make.call("Spearmen", near[3])
	d.mp = 0
	assert(sim.step(e, at) != "" and e.at == near[3])
	# An older save with a pile of troops on one tile.
	for k in ["Spearmen", "Spearmen", "Archers", "Horsemen", "Catapult"]: make.call(k, at)
	var twin = S.new()
	assert(twin.from_bytes(sim.to_bytes()))
	var check = func(s):
		var seen = {}
		for u in s.units:
			var slot = s.Siege.slot(s, u)
			if slot == "": continue
			var key = [u.at, u.owner, slot]
			if seen.has(key): return "%s and %s share %d" % [s.unit_name(seen[key]), s.unit_name(u), u.at]
			seen[key] = u
		return ""
	assert(check.call(twin) == "", str(check.call(twin)))
	print("spread ", twin.units.filter(func(u): return u.owner == 0 and w.near(u.at, at) < 6).map(func(u): return "%s@%d" % [twin.unit_name(u), u.at]))
	# Rivals live by it too, for a hundred turns.
	var most = 0
	var start = Time.get_ticks_msec()
	for i in 110:
		twin.next_turn()
		assert(check.call(twin) == "", str(check.call(twin)))
		most = maxi(most, twin.units.reduce(func(m, u): return maxi(m, u.force) if u.owner > 0 else m, 1))
		if Time.get_ticks_msec() - start > 60000: break
	print("turn ", twin.turn, "  largest rival group ", most, "  rivals ", twin.players.slice(1).map(func(f): return "%d cities %d troops" % [twin.towns(f.id).size(), twin.troops(f.id).size()]))
	print("PASS groups")
	quit()
