extends SceneTree
## Colonial law and the movement of people: taxes, Mercantilism, border policies, migration, luxuries by region, and
## whether every bonus in the game speaks of something the game really has.
const Sim = preload("res://src/simulation.gd")
const G = preload("res://src/gifts.gd")
var bad = 0
func check(ok, what):
	if not ok:
		bad += 1
		print("FAIL ", what)

func town(sim, who, at, n):
	var u = sim.spawn(who, "Settler", at)
	var was = sim.active
	var held = sim.p
	sim.active = who
	sim.p = sim.players[who]
	sim.world.tiles[at].owner = -1
	var why = sim.found(u)
	sim.active = was
	sim.p = held
	check(why == "", "no town at %d: %s" % [at, why])
	var c = sim.city_at(at)
	c.pop = n
	c.people = float(n)
	c.census = n
	c.culture = {who: n}
	c.roving = false
	return c

func _init():
	var sim = Sim.new()
	sim.setup(78, 0, 1, 1, {"rivals": 2, "minors": 0})
	var p = sim.p
	var o = sim.players[1]
	for f in [p, o]:
		for k in sim.lore.order: if sim.lore.nodes[k].age <= 9 and k not in f.tech: f.tech.append(k)
		f.age = 8
		for i in sim.world.tiles.size(): f.seen[i] = true
	p.gov = "Oligarchy"
	o.gov = "Oligarchy"
	p.policies = []
	o.policies = []
	var spots = []
	for i in sim.world.tiles.size():
		if sim.site_why(i, "Settler", 0) or spots.any(func(j): return sim.world.near(i, j) < 4.0): continue
		if spots and sim.world.near(i, spots[0]) > 9.0: continue
		spots.append(i)
	var a = town(sim, 0, spots[0], 6)
	var b = town(sim, 0, spots[1], 4)
	var d = town(sim, 1, spots[2], 6)
	b.overseas = 0
	p.stock.Gold = 500
	o.stock.Gold = 500

	# ---- taxes of their own
	var T = sim.Taxes
	T.set_rate(p, 0.1)
	T.set_colony_rate(p, 0.4)
	check(T.here(sim, a) == 0.1 and T.here(sim, b) == 0.4, "one tax for all")
	check(T.grudge(sim, a) == 0.0 and T.grudge(sim, b) < -3.0, "a colony does not mind its tax")
	check(T.colonial(sim, p) == T.yields(sim, b) and T.colonial(sim, p) > 0, "colonies pay nothing")
	T.set_colony_rate(p, 0.0)
	check(T.grudge(sim, b) > 0.0, "a colony left alone is not grateful")
	T.set_duty(p, 0.1)
	T.set_colony_duty(p, 0.5)
	check(T.toll_rate(sim, p, 1, a) == 0.1 and T.toll_rate(sim, p, 1, b) == 0.5, "one foreign tax for all")

	# ---- Mercantilism
	var u = sim.spawn(0, "Merchant", b.at)
	var home = sim.Trade.value(sim, p, b, sim.Trade.stop(sim, a.at), range(9))
	check(sim.Trade.barred(sim, p, b, 1, d) == "", "a colony is barred without a law")
	p.policy_free = sim.turn + 1
	check(sim.policy("Free trade") == "" and "Free trade" in p.policies, "Free trade refused")
	check(sim.policy("Mercantilism") == "" and p.policies == ["Mercantilism"], "Mercantilism stands beside Free trade")
	check(sim.Trade.value(sim, p, b, sim.Trade.stop(sim, a.at), range(9)) >= 2.5 * home, "a colony sends no more home")
	check(sim.Trade.barred(sim, p, b, 1, d) != "" and sim.Trade.barred(sim, p, a, 1, d) == "", "the wrong gates are shut")
	check(sim.Trade.barred(sim, o, d, 0, b) != "", "foreigners still trade in a colony")
	check(not sim.Trade.targets(sim, u).any(func(t): return t.owner == 1), "a colony can still trade abroad")
	check(sim.Trade.establish(sim, u, a.at) == "", "no route home")

	# ---- who may move, and why
	var S = sim.society
	p.policies = []
	var far = 20.0
	check(S.openness(sim, a, b, far) == 1.0 and S.openness(sim, a, b, far, true) > 1.0, "a route home does not help families move")
	check(S.ways(sim).has(Vector2i(a.at, b.at)), "the route is not a way")
	check(S.openness(sim, a, d, far) == 0.0 and S.openness(sim, a, d, far, true) > 0.6, "a foreign route opens nothing")
	check(S.openness(sim, a, d, 12.0, false, true) > 0.0, "nobody can flee")
	var near = S.openness(sim, a, d, 6.0)
	o.policies = ["Guest right"]
	check(is_equal_approx(S.openness(sim, a, d, 6.0), near * 2.0), "Guest right changes nothing")
	o.policies = ["Closed gates"]
	check(S.openness(sim, a, d, 6.0, true, true) == 0.0, "shut gates let people in")
	o.policies = []
	p.gov = "Fascism"
	check(S.openness(sim, a, d, 6.0) < near, "a hard ruler holds nobody back")
	p.gov = "Oligarchy"
	var row = func(c, what): return S.draws(sim, c).filter(func(r): return r[0] == what).reduce(func(s, r): return s + r[1], 0.0)
	check(row.call(b, "Room in the colonies") > 0.0 and row.call(a, "Room in the colonies") == 0.0, "colonies draw nobody")
	a.pollution = 40.0
	a.loyalty = 20.0
	a.stand = {}
	check(row.call(a, "Foul air") < -5.0 and row.call(a, "No trust in the rulers") < -5.0, "bad air and mistrust drive nobody off")
	p.war = [1]
	o.war = [0]
	check(row.call(a, "War") < 0.0, "war drives nobody off")
	var foe = sim.spawn(1, sim.UNITS.keys().filter(func(k): return k not in sim.CIVIL and sim.UNITS[k].size() > 3)[0], sim.world.tiles[a.at].adj[0])
	check(S.beset(sim, a) and S.fleeing(sim, a), "an army at the gates frightens nobody")
	sim.units.erase(foe)
	p.war = []
	o.war = []
	G.forget()
	var before = sim.Governors.sum(sim, a, "draw")
	p.gov = "Republic"
	G.forget()
	check(sim.Governors.sum(sim, a, "draw") > before, "a free government draws nobody")

	# ---- bonuses that speak of the newer parts of the game
	for k in ["hear%", "hold%", "lend%", "lane%", "carry"]: check(G.RULES.has(k), "no words for " + k)
	p.policies = ["Resident embassies", "Bookkeeping", "Free trade"]
	G.forget()
	check(sim.Boons.rule(sim, p, "hear%") >= 40 and sim.Boons.rule(sim, p, "hold%") >= 20 and sim.Boons.rule(sim, p, "routes") >= 1, "policies do not reach the newer rules")
	# Every word in every line is one the game knows.
	var D: Script = load("res://src/gifts_data.gd")
	var tables = D.get_script_constant_map()
	var lines = 0
	for name in tables:
		var table = tables[name]
		if name in ["STAGES"] or not (table is Dictionary or table is Array): continue
		for raw in (table.values() if table is Dictionary else table):
			if not raw is String: continue
			lines += 1
			var e = G.parse(G.line_of(raw))
			for r in e.sum:
				check(G.WORDS.has(r[0]), "%s: unknown yield %s" % [name, r[0]])
				check(r[4] == "" or G.CONDS.has(r[4]), "%s: unknown condition %s" % [name, r[4]])
				check(r[5] == "" or G.COUNTS.has(r[5].trim_suffix("3")), "%s: unknown count %s" % [name, r[5]])
			for r in e.rule: check(G.RULES.has(r), "%s: unknown rule %s" % [name, r])
			for r in e.can: check(G.CANS.has(r), "%s: unknown leave %s" % [name, r])
			for r in e.on:
				check(G.EVENTS.has(r), "%s: unknown event %s" % [name, r])
				for g in e.on[r]: check(G.GIVES.has(g[0]), "%s: unknown gift %s" % [name, g[0]])
			for r in e.cost + e.move: check(G.GROUPS.has(r[0]), "%s: unknown group %s" % [name, r[0]])
	print(lines, " bonus lines read")
	for pair in sim.POLICY_FOES: for k in pair: check(sim.POLICIES.has(k), "no policy " + k)
	for k in sim.POLICIES: check(k in tables.POLICIES or sim.POLICIES[k][2] and k in ["Code of law", "Public schools", "Space mobilization"], "no gift for " + k)

	# ---- luxuries of their own
	for seed_ in [5, 12, 78]:
		var w = Sim.new()
		w.setup(seed_, 0, 1, 1, {"rivals": 3, "minors": 2})
		var where = {}
		var all = 0
		for t in w.world.tiles:
			if t.water or not t.has("lode") or not (t.res in w.world.GROWN or t.res in w.world.DUG): continue
			all += 1
			if not where.has(t.res): where[t.res] = []
			where[t.res].append(t.p)
		# Deposits of one kind huddle together: two of the same lie far nearer than two of any.
		var kin = 0
		for k in where: for q in where[k]: kin += int(where[k].any(func(r): return r != q and r.distance_to(q) < 9.0 * w.world.spacing))
		print("seed ", seed_, "  ", all, " luxuries of ", where.size(), " kinds, ", kin, " with their like nearby")
		check(where.size() >= 9 and kin >= all * 0.6, "luxuries lie scattered on %d" % seed_)
	print("PASS realms_law" if bad == 0 else "FAILED realms_law: %d" % bad)
	quit(int(bad > 0))
