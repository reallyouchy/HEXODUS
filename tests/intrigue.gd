extends SceneTree
## Personalities, the ladder from sanctions to war, hired swords, closed trade routes, and the council's sessions.
func _initialize(): call_deferred("run")
func run():
	var Sim = preload("res://src/simulation.gd")
	var sim = Sim.new()
	var T = sim.Temperament
	var I = sim.Intrigue
	assert(T.HISTORY.size() == sim.CIVS.size() and sim.TEMPER.size() == sim.CIVS.size())
	for row in T.HISTORY: assert(T.KINDS.has(row[0]) and T.VALUES.has(row[1]))
	sim.setup(78, 0, 1, 1, {"civs": [0, 1, 2, 3], "characters": ["Historic", "Historic", "Random", "Peacemaker"]})
	assert(T.kind(sim.players[1]) == "Conqueror" and T.kind(sim.players[3]) == "Peacemaker" and T.KINDS.has(sim.players[2].persona))
	assert(T.warmth(sim, sim.players[1]) == sim.TEMPER[1] and T.warmth(sim, sim.players[3]) == 11)
	# Everybody settles and knows everybody.
	for f in sim.players:
		sim.p = f
		f.tech.append_array(["Fire", "Agriculture", "Trade", "Currency", "Writing", "Sailing", "Bronze", "Wheel"])
		f.stock.Gold = 400
		var u = sim.troops(f.id)[0]
		if not sim.towns(f.id): print("found ", sim.found(u))
	for f in sim.players: for i in sim.world.tiles.size(): f.seen[i] = true
	sim.p = sim.players[0]
	var g = sim.players[1]
	var h = sim.players[3]
	# A surprise war is worse than one that has gone up the ladder.
	assert(I.cause(sim, sim.p, g) == 0)
	assert(sim.diplomacy(1, "Sanctions") == "" and I.imposed(sim, sim.p, g) and not I.imposed(sim, g, sim.p))
	sim.turn += 5
	var before = sim.p.opinion[1]
	assert(sim.diplomacy(1, "Denounce") == "" and before - sim.p.opinion[1] == 5)
	assert(I.cause(sim, sim.p, g) == 1)
	assert(sim.diplomacy(3, "Denounce") == "" and sim.p.opinion[3] <= -14)
	sim.turn += 5
	assert(I.cause(sim, sim.p, g) == 2)
	# Lifting sanctions is something to sell.
	assert("Lift sanctions" in sim.Parley.terms(sim, sim.p, g))
	var worth = sim.Parley.term_price(sim, g, sim.p, "Lift sanctions", false)
	print("open roads are worth ", worth)
	assert(worth > 5.0)
	var plea = sim.Parley.blank()
	plea.give.terms.append("Lift sanctions")
	g.opinion[0] = 0
	g.grudges = {}
	plea = sim.Parley.answer(sim, sim.p, g, plea)
	assert(plea.take.goods and sim.Parley.seal(sim, sim.p, g, plea) == "" and not sim.has_accord(0, 1, "Sanctions"))
	# Hired men strike without a war, but not a city, and it is remembered.
	assert(I.hire(sim, sim.p, "Mercenaries", 3) == "")
	var m = sim.troops(0).filter(I.hired)[0]
	var foe = sim.spawn(3, "Spearmen", h.home)
	var spot = sim.world.tiles[m.at].adj.filter(func(i): return sim.unit_at(i) == null and sim.city_at(i) == null and not sim.world.tiles[i].water)[0]
	foe.at = spot
	sim.refresh_vision(sim.p)
	var plain = sim.spawn(0, "Spearmen", m.at)
	assert(sim.prey(plain, spot) == null and sim.prey(m, spot) == foe)
	var was = sim.p.opinion[3]
	assert(sim.attack(m, foe, false) == "" and sim.p.opinion[3] < was and h.wronged[0] == sim.turn)
	assert(sim.attack(m, sim.towns(3)[0], true) != "")
	# A soldier on the road closes it.
	sim.units.erase(foe)
	var cart = sim.spawn(3, "Merchant", spot)
	var path = [spot, m.at]
	cart.trade = {"from": sim.towns(3)[0].at, "to": sim.towns(2)[0].at, "owner": 2, "a": "a", "b": "b", "path": path, "leg": path, "step": 0, "out": true, "cargo": {"Wood": 2}, "purse": 9, "trips": 0, "held": false}
	sim.update_lanes()
	if 0 in h.war: sim.diplomacy(3, "Make peace")
	plain.mp = 2
	assert(I.blockade(sim, plain) == "" and plain.blockade == 3)
	assert(I.closed_by(sim, cart, m.at) == plain)
	sim.Trade.advance(sim, cart)
	assert(cart.trade.held and cart.at == spot)
	plain.mp = 2
	var gold = sim.p.stock.Gold
	assert(I.rob(sim, plain) == "" and sim.p.stock.Gold > gold and not cart.has("trade"))
	# The council: two resolutions a session from two peoples, officers in rotation.
	for f in sim.players: f.age = 10
	var sc = sim.statecraft
	var rng = RandomNumberGenerator.new()
	sc.congress_round(sim, rng)
	var c = sim.congress
	var seen = {}
	var held = {}
	var chair = []
	for n in 9:
		assert(c.drafts.size() == 2 and c.drafts[0].by == c.president and c.drafts[1].by == c.vice and c.drafts[0].kind != c.drafts[1].kind)
		assert(c.slots.size() == (0 if n == 0 else 2))
		var next = c.drafts.map(func(x): return x.kind)
		for x in c.slots: seen[x.by] = seen.get(x.by, 0) + 1
		# The chair passes to the vice president every second session, and goes round everybody.
		if n % 2 == 1: assert(c.president == chair[0] and c.vice == chair[1])
		elif n: assert(c.president == chair[1])
		chair = [c.president, c.vice]
		held[c.president] = true
		if n == 1:
			c.calm = 0
			sc.lay(sim, 0, sc.ELECTION)
			for f in sim.players: f.opinion[c.drafts[0].by] = 60
			assert(c.drafts[0].kind == sc.ELECTION)
			next[0] = sc.ELECTION
		if n == 3: assert(c.election.field.size() == 3 or c.results.vetoed == sc.ELECTION)
		sim.turn = c.next
		sc.congress_round(sim, rng)
		assert(c.slots.all(func(x): return x.kind in next))
		assert(c.president >= 0 and c.vice >= 0 and c.president != c.vice)
	print("floor ", seen, " in force ", c.active, " waiting ", c.waiting.size())
	for line in c.history: print(line)
	assert(held.size() == 4)
	# A president may strike down one result, and only one.
	sc.enact(sim, c, {"kind": "World's fair", "target": -1})
	sc.enact(sim, c, {"kind": "Trade standards", "target": -1})
	c.results = {"chair": 0, "passed": ["World's fair", "Trade standards"], "vetoed": ""}
	assert(sc.veto_list(sim, 1).is_empty() and sc.veto_list(sim, 0).size() == 2)
	assert(sc.veto(sim, 0, "World's fair") == "" and "World's fair" not in c.active and "Trade standards" in c.active)
	assert(sc.veto(sim, 0, "Trade standards") != "")
	assert(seen.size() == 4 and not c.active.is_empty())
	# Computer rulers go up the ladder by themselves.
	sim.congress = {}
	for f in sim.players:
		f.war = []
		f.accords = {}
		f.design = {"id": 0, "turn": sim.turn}
	sim.p = sim.players[1]
	sim.p.erase("grudges")
	for f in ["sanctioned", "denounced", "wronged"]:
		sim.p.erase(f)
		sim.players[0].erase(f)
	for n in 3: sim.spawn(1, "Swordsmen" if sim.UNITS.has("Swordsmen") else "Spearmen", sim.p.home)
	sim.p.opinion[0] = -5
	var steps = []
	for n in 14:
		I.climb(sim, sim.p)
		var now = "war" if 0 in sim.p.war else ("denounced" if I.denounced(sim, sim.p, sim.players[0]) else ("sanctions" if I.imposed(sim, sim.p, sim.players[0]) else "peace"))
		if not steps or steps.back() != now: steps.append(now)
		sim.turn += 1
	print("ladder ", steps)
	assert(steps == ["sanctions", "denounced", "war"])
	print("INTRIGUE OK")
	quit()
