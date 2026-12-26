extends SceneTree
## All thirty companies in the field at once: saved, loaded twice, given the same orders in both copies, and played on by
## the computer. The two must stay the same to the byte, and nothing about a company may be lost by saving it.
const Sim = preload("res://src/simulation.gd")
func _initialize(): call_deferred("run")
func copy(b):
	var s = Sim.new()
	s.setup(78, 0, 1, 1, {"minors": 0})
	assert(s.from_bytes(b) != false)
	return s
func run():
	var sim = Sim.new()
	sim.setup(78, 0, 1, 1, {"minors": 0})
	var names = sim.Warfare.COUNSEL.keys()
	var w = sim.world
	var spots = {}
	for k in names:
		var wet = sim.UNITS[k][7] in ["Sea", "Naval", "Ship"] if sim.UNITS[k].size() > 7 else false
		for i in w.tiles.size():
			var t = w.tiles[i]
			if t.kind in ["Mountains", "Volcano"] or t.get("natural_id", 0) > 0 or spots.has(i) or t.adj.any(func(a): return spots.has(a)) or sim.units.any(func(q): return q.at == i): continue
			if t.water != wet or wet and t.kind == "Lake" or t.adj.any(func(a): return w.tiles[a].water != wet): continue
			spots[i] = k
			break
	assert(spots.size() == names.size(), str(names.filter(func(k): return k not in spots.values())))
	for i in spots:
		var u = sim.spawn(0, spots[i], i)
		u.xp = 7
		sim.spawn(1, spots[i], w.tiles[i].adj[0])
	for q in [[0, 1], [1, 0]]: if q[1] not in sim.players[q[0]].war: sim.players[q[0]].war.append(q[1])
	var bytes = sim.to_bytes()
	var a = copy(bytes)
	var b = copy(bytes)
	assert(a.units.size() == sim.units.size())
	for n in sim.units.size(): for k in sim.units[n]: assert(a.units[n].get(k) == sim.units[n][k], "%s lost its %s in the save" % [sim.units[n].kind, k])
	for k in names: assert(a.units.any(func(u): return u.kind == k and u.owner == 0 and u.xp == 7), k)
	var fought = 0
	for i in spots:
		var said = []
		for s in [a, b]:
			var u = s.units.filter(func(q): return q.owner == 0 and q.at == i and q.kind == spots[i])
			var foe = s.units.filter(func(q): return q.owner == 1 and q.at == s.world.tiles[i].adj[0])
			if u.is_empty() or foe.is_empty(): continue
			u[0].mp = maxf(u[0].mp, 2)
			var hp = [u[0].hp, foe[0].hp]
			said.append(str(s.attack(u[0], foe[0], false)))
			if s == a and (u[0].hp != hp[0] or foe[0].hp != hp[1]): fought += 1
		if said.size() == 2: assert(said[0] == said[1], spots[i])
	assert(hash(var_to_bytes(a.state())) == hash(var_to_bytes(b.state())), "the same fights ended differently")
	for m in 6:
		for s in [a, b]:
			s.ai()
			s.next_turn()
	assert(hash(var_to_bytes(a.state())) == hash(var_to_bytes(b.state())), "the two games drifted apart")
	print("COMPANIES REPLAY PASS ", fought, " of ", names.size(), " fought, 6 turns played on alike")
	assert(fought >= names.size() - 2)
	quit()
