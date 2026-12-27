extends SceneTree
## Supply and demand: mixed loads by what is short, prices that climb with buying and ease again, and the two taxes.
func _initialize():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	sim.setup(9, 0, 1, 1, {})
	for i in 40: sim.next_turn()
	var p = sim.players[0]
	var q = sim.players[1]
	for f in [p, q]:
		f.tech = sim.lore.order.filter(func(t): return sim.lore.nodes[t].age <= 5)
		f.age = 5
		if sim.towns(f.id).is_empty():
			sim.active = f.id
			sim.p = f
			for i in sim.world.tiles.size():
				var u = sim.spawn(f.id, "Settler", i) if sim.unit_at(i) == null and not sim.world.tiles[i].water else null
				if u and sim.found(u) == "": break
				if u: sim.units.erase(u)
	sim.active = 0
	sim.p = p
	var a = sim.towns(0)[0]
	var b = sim.towns(1)[0]
	a.stock = {"Wood": 20, "Stone": 18, "Copper": 12, "Iron": 0}
	b.stock = {"Wood": 0, "Stone": 1, "Copper": 2, "Iron": 25, "Coal": 14}
	var room = sim.Trade.hold(sim, p)
	var out = sim.Market.load(sim, a, b, room)
	var back = sim.Market.load(sim, b, a, room)
	print("out ", out, " back ", back, " of ", room)
	assert(out.size() >= 3 and back.size() >= 2 and not out.has("Iron"))
	assert(out.values().reduce(func(x, y): return x + y, 0) <= room)
	b.stock.Wood = 30
	assert(not sim.Market.load(sim, a, b, room).has("Wood"))
	# Prices.
	a.stock = {"Wood": 90, "Stone": 90, "Copper": 90, "Iron": 90, "Horses": 90, "Bronze": 90, "Tin": 90}
	p.stock.Gold = 90000
	var k = "Archers" if sim.allowed("Archers", a) else sim.UNITS.keys().filter(func(x): return sim.allowed(x, a) and sim.buy_check(a, x) == "")[0]
	var first = sim.gold_cost(k, a)
	var worth = sim.Trade.value(sim, p, a, sim.Trade.stop(sim, b.at), [a.at, b.at])
	var prices = [first]
	for n in 3:
		assert(sim.buy_check(a, k) == "", sim.buy_check(a, k))
		sim.buy(a, k)
		prices.append(sim.gold_cost(k, a))
	print(k, " ", prices, " ", sim.Market.words(sim, p, k))
	assert(prices[1] > prices[0] and prices[2] > prices[1] and prices[3] > prices[2])
	assert(sim.Trade.value(sim, p, a, sim.Trade.stop(sim, b.at), [a.at, b.at]) == worth)
	for n in 40: sim.Market.ease(p)
	print("eased ", sim.gold_cost(k, a), " of ", first, " ", p.demand)
	assert(absi(sim.gold_cost(k, a) - first) <= 1)
	# Taxes.
	sim.Taxes.set_duty(q, 0.0)
	var free = sim.Trade.net(sim, p, sim.Trade.stop(sim, b.at), 100)
	sim.Taxes.set_duty(q, 0.4)
	assert(free == 100 and sim.Trade.net(sim, p, sim.Trade.stop(sim, b.at), 100) == 60)
	a.pop = 10
	sim.Taxes.set_rate(p, 0.0)
	var none = [sim.Taxes.total(sim, p), sim.Taxes.mood(sim, a)]
	sim.Taxes.set_rate(p, 0.37)
	print("tax ", none, " ", sim.Taxes.total(sim, p), " ", sim.Taxes.words(0.37), " | ", sim.Taxes.duty_words(0.4))
	assert(none[0] == 0 and sim.Taxes.total(sim, p) > 0 and sim.Taxes.mood(sim, a) < none[1])
	for i in 30: sim.next_turn()
	var loads = sim.units.filter(func(u): return u.has("trade")).map(func(u): return u.trade.get("sent", {}))
	print("rival loads ", loads.slice(0, 6))
	print("PASS market")
	quit()
