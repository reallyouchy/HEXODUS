extends SceneTree
## 0.65.0: one rule for each people, policies that pull in different directions, and gold that has to be spent.
var bad = 0
func check(ok, what):
	if not ok:
		bad += 1
		printerr("ERROR: ", what)
func game(civs, seed_ = 5):
	var s = load("res://src/simulation.gd").new()
	s.setup(seed_, 0, 1, 1, {"civs": civs, "turn_limit": 480})
	return s
func town(s, f, at = -1):
	var spot = at
	for t in s.world.tiles.size():
		if spot >= 0: break
		var x = s.world.tiles[t]
		if not x.water and x.kind not in ["Mountains", "Volcano", "Lake"] and x.owner == -1 and x.get("natural_id", 0) <= 0 and not s.crowded(t) and not s.beside_camp(t) and s.post_at(t) == null and s.cities.all(func(c): return s.world.near(c.at, t) > 6): spot = t
	s.p = s.players[f]
	s.active = f
	var u = s.spawn(f, "Settler", spot)
	check(s.found(u) == "", "no town: " + s.found(u))
	var c = s.cities[-1]
	c.pop = 6
	return c
func _init(): call_deferred("run")
func run():
	var C = load("res://src/creeds.gd")
	var R = load("res://src/rules.gd")
	check(C.ROWS.size() == R.RULERS.size(), "a creed for every people")
	for i in 3:
		var seen = {}
		for r in C.ROWS: seen[r[i]] = true
		check(seen.size() == C.ROWS.size(), "every creed is its own, column %d" % i)
	for i in R.RULERS.size(): check(R.RULERS[i][3].begins_with(C.text(i)), "%s shows the creed first" % R.RULERS[i][1])
	for r in C.ROWS: check("up to" not in r[2], r[1] + " has a cap")
	# No two policies do the same.
	var laws = {}
	for k in R.POLICIES:
		if R.POLICIES[k][2].is_empty(): continue
		check(not laws.has(str(R.POLICIES[k][2])), "%s repeats %s" % [k, laws.get(str(R.POLICIES[k][2]), "")])
		laws[str(R.POLICIES[k][2])] = k
	var idx = func(key): return range(C.ROWS.size()).filter(func(i): return C.ROWS[i][0] == key)[0]
	# Yields: Leonidas with few cities, Cnut with none of it.
	var s = game([idx.call("agoge"), idx.call("danegeld"), idx.call("dharma"), idx.call("friend")])
	var f = s.players[0]
	var a = town(s, 0)
	var got = C.yields(s, a, s.work(a), [10, 10, 10, 10, 10])
	check(got == [14, 14, 14, 14, 14], "few cities make 40%% more: %s" % str(got))
	f.policies = ["Granaries"]
	got = C.yields(s, a, s.work(a), [10, 10, 10, 10, 10])
	check(got[0] == 16 and got[3] == 13, "a policy counts in percent: %s" % str(got))
	f.policies = []
	town(s, 1)
	s.players[0].stock.Gold = 400
	C.peace(s, s.players[0], s.players[1])
	check(s.players[0].stock.Gold == 300 and s.players[1].stock.Gold >= 100, "peace with Cnut costs a quarter")
	town(s, 2)
	s.diplomacy(1, "Declare war")
	check(1 not in s.players[2].war, "Ashoka never declares war")
	town(s, 3)
	var g = s.spawn(3, "Spearmen", s.capital(3).at)
	for u in s.units.duplicate(): if u.owner == 3 and u != g: s.units.erase(u)
	g.hp = 0
	s.bury()
	check(s.troops(3).size() == 1 and s.troops(3)[0].uid == g.uid, "Enkidu comes back")
	# Other laws.
	s = game([idx.call("stele"), idx.call("corvee"), idx.call("measure"), idx.call("satrapy")])
	for i in 4: town(s, i)
	s.p = s.players[1]
	s.active = 1
	check(s.lacking(s.capital(1), "Pyramids").is_empty(), "Ramses needs no materials")
	s.p = s.players[2]
	var dear = s.Civics.price(s, s.p, "Granary")
	s.capital(2).built.append("Granary")
	check(s.Civics.price(s, s.p, "Granary") < dear * 0.6, "one measure halves the work")
	check(s.stretch(s.players[3]) == 0 and s.reach_of_rule(s.players[3]) > 900, "Darius rules without limit")
	# Gold: idle gold drains for everyone, and the court grows with the realm.
	f = s.players[0]
	s.p = f
	if "Currency" not in f.tech: f.tech.append("Currency")
	f.stock.Gold = 20000
	f.lanes = []
	s.Life.pay(s)
	check(f.stock.Gold < 18700 and f.stock.Gold > 18000, "idle gold drains: %d" % f.stock.Gold)
	check(s.Life.court(s, f) == 0.0, "one city needs no court")
	check(s.Life.fortune(s) >= 530, "a fortune")
	# Every people plays forty turns without a fault.
	for i in range(0, C.ROWS.size(), 12):
		s = game(range(i, i + 12).map(func(x): return x % C.ROWS.size()), 40 + i)
		while s.turn < 40:
			await s.ai()
			await s.next_turn()
	print("v65 ", "ok" if not bad else "%d wrong" % bad)
	quit(int(bad > 0))
