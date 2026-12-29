extends SceneTree
## Moving never adds anybody: what arrives in one place has left another. Also ships to a young colony, the Statue of Liberty, refugees, and city states.
## godot --headless --script tests/moving.gd
const Sim = preload("res://src/simulation.gd")
func total(s): return s.cities.reduce(func(n, c): return n + s.Life.folk(c), 0.0)
func _init():
	var bad = 0
	var s = Sim.new()
	s.setup(78, 0, 1, 1, {"rivals": 4, "minors": 6})
	for f in s.players:
		s.active = f.id
		s.p = f
		f.age = 5
		for k in s.lore.order: if s.lore.nodes[k].age <= 4: f.tech.append(k)
		for u in s.troops(f.id): if s.towns(f.id).is_empty() and u.kind in ["Hunter-gatherer", "Settler"]: s.found(u)
	s.active = 0
	s.p = s.players[0]
	for i in s.world.tiles.size(): s.p.seen[i] = true
	for c in s.cities: c.roving = false
	var n = 0
	for c in s.cities:
		c.pop = [9, 1, 14, 3, 2][n % 5]
		c.people = c.pop + [0.3, 0.0, -0.4, 0.2, -0.5][n % 5]
		c.census = c.pop
		n += 1
	var home = s.towns(0)[0]
	var far = -1
	for i in s.world.tiles.size(): if far < 0 and s.site_why(i, "Colonist", 0) == "": far = i
	print("colony: ", s.found(s.spawn(0, "Colonist", far)))
	var colony = s.city_at(far)
	s.units.append({"owner": 0, "kind": "Merchant", "at": home.at, "trade": {"owner": 0, "held": false, "from": home.at, "to": far}})
	for r in 40:
		var before = total(s)
		s.society.migrate(s, null)
		var least = s.cities.reduce(func(m, c): return minf(m, s.Life.folk(c)), 99.0)
		if absf(total(s) - before) > 0.0001 or least < 0.99:
			bad += 1
			print("FAIL round %d: %.4f became %.4f, least %.3f" % [r, before, total(s), least])
		if r in [0, 39]: print("round %d  world %.3f  home %.2f (%+.2f)  colony %.2f (%+.2f)" % [r, total(s), s.Life.folk(home), home.flow, s.Life.folk(colony), colony.flow])
	print(s.society.traffic(s, colony).map(func(m): return [m[0].name, m[1], m[2]]))
	var before = total(s)
	for k in ["everyone", "migrants"]: print(s.Boons.give(s, s.players[0], home, [k, 1], "Statue of Liberty"), "  ", total(s) - before)
	s.Siege.flee(s, s.towns(1)[0], 3)
	print("after refugees ", total(s) - before)
	if total(s) - before > 0.0001: bad += 1
	for c in s.cities: if c.owner == 0: c.people = 1.0; c.pop = 1; c.census = 1
	if s.Colonies.homeland(s, colony) != null: bad += 1
	print("moving: ", "PASS" if bad == 0 else "FAIL %d" % bad)
	quit()
