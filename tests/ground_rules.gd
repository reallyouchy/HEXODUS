extends SceneTree
## The road a ship is shown is the road it sails, the deep ocean waits for the Compass, a forecast is what a fight
## brings, weapons start wars, and nobody earns a fourth prophet.
const Sim = preload("res://src/simulation.gd")
const W = preload("res://src/warfare.gd")
var bad = 0
func check(ok, what):
	if ok: return
	bad += 1
	print("FAIL ", what)

func _init():
	var sim = Sim.new()
	sim.setup(78, 0, 2, 1, {"minors": 2})
	var p = sim.p
	var foe = sim.players[1]
	var t = sim.world.tiles
	p.war.clear()
	foe.war.clear()
	for i in t.size(): p.seen[i] = true
	p.tech.append_array(["Seafaring", "Sailing"])
	sim.beasts.clear()
	sim.cities.clear()
	sim.units.clear()
	# Ships and boats: every way that is shown is sailed to its end.
	var rivers = range(t.size()).filter(func(i): return t[i].get("navigable", false) and sim.passable({"kind": "Galley", "owner": 0, "at": i}, t[i].river))
	var shores = range(t.size()).filter(func(i): return t[i].kind == "Shallow ocean" and t[i].bio != "Sea ice")
	var sailed = 0
	for n in 40:
		var from = (rivers if n % 2 else shores)[(n * 977) % (rivers if n % 2 else shores).size()]
		for kind in ["Galley", "Spearmen"]:
			var near = sim.world.patch(from, 7).filter(func(i): return sim.world.waterway(i) and i != from)
			if near.is_empty(): continue
			var goal = near[(n * 31) % near.size()]
			var u = sim.spawn(0, kind, from)
			var path = sim.find_path(u, goal)
			check(not path.any(func(i): return t[i].kind == "Deep ocean"), "a way over the deep ocean before the Compass")
			if path:
				u.path = path.duplicate()
				for turn_ in 60:
					if not u.has("path"): break
					u.mp = maxi(0, sim.pace(u) - u.get("travel_debt", 0))
					u.travel_debt = 0
					sim.refresh_vision(p)
					sim.follow(u)
				check(u.at == goal, "%s stopped at %d on the way from %d to %d: %s" % [kind, u.at, from, goal, sim.halted])
				sailed += 1
			sim.units.erase(u)
	check(sailed > 20, "only %d voyages" % sailed)
	# The open ocean.
	var deep = shores.filter(func(i): return t[i].adj.any(func(a): return t[a].kind == "Deep ocean"))[0]
	var out = t[deep].adj.filter(func(a): return t[a].kind == "Deep ocean")[0]
	var ship = sim.spawn(0, "Galley", deep)
	check(not sim.can_move(ship, out), "the deep ocean is open without the Compass")
	p.tech.append("Compass")
	check(sim.can_move(ship, out), "the Compass opens nothing")
	ship.at = out
	check(sim.in_deep(ship), "no danger at sea")
	# What the forecast says is what happens.
	var spot = range(t.size()).filter(func(i): return t[i].kind == "Plains" and not t[i].water and t[i].owner < 0 and t[i].river < 0 and t[i].adj.all(func(a): return t[a].kind == "Plains" and t[a].river < 0))[0]
	var mine = sim.spawn(0, "Swordsmen", spot)
	var other = sim.spawn(1, "Spearmen", t[spot].adj[0])
	sim.refresh_vision(p)
	check("An act of war" in str(W.outlook(sim, mine, other.at)), "no warning of war")
	sim.provoke(1)
	check(1 in p.war and 0 in foe.war, "no war")
	var said = W.outlook(sim, mine, other.at)
	for side in said[2]: check(side[7].reduce(func(n, r): return n + r[1], 0) == side[6], "the parts of a strength do not make the whole: %s" % str(side))
	print(said)
	var guess = W.forecast(sim, mine, other, false)
	check(sim.step(mine, other.at) == "" and other.hp == 100 - guess[0] and mine.hp == 100 - guess[1], "the forecast was wrong")
	# A missile needs no war and starts one.
	p.war.clear()
	foe.war.clear()
	other.hp = 100
	var rocket = sim.spawn(0, "Cruise missile", spot)
	check(other.at in sim.Strike.targets(sim, rocket) and sim.Strike.wronged(sim, rocket, other.at) == [1], "a missile finds nothing in peace")
	check(sim.Strike.launch(sim, rocket, other.at) == "" and 1 in p.war and 0 in foe.war, "a missile started no war")
	# One prophet an era, five in all.
	for k in ["Enheduanna", "Abraham", "Zoroaster"]: sim.Greats.claim(sim, p, k)
	check(sim.Faiths.sated(sim, p, "Laozi") == (sim.legends.keys().any(func(o): return sim.legends[o] == p.id and sim.PEOPLE.get(o, [""])[0] == "Prophet" and sim.era_of(sim.Greats.age(o)) == sim.era_of(p.age))) and not sim.Faiths.sated(sim, p, "Imhotep") and not sim.Faiths.sated(sim, foe, "Laozi"), "prophets are not counted")
	# Tribute in goods before there is coin.
	p.tech.erase("Currency")
	sim.stash(p, "Wood", 12)
	var camp = {"uid": 3, "tribe": "Test", "level": 1, "loot": 0, "at": spot, "kind": sim.Hordes.CAMP, "hp": 50, "max": 50}
	check(sim.Hordes.act(sim, p, camp, "Pay tribute") == "" and p.stock.Wood < 12 and camp.paid[0] > sim.turn, "no tribute in goods")
	# A trade route starts in a settlement of one's own and nowhere else.
	sim.p = p
	p.tech.append_array(["Trade", "Wheel", "Currency"])
	var plains = range(t.size()).filter(func(i): return t[i].kind == "Plains" and t[i].bio != "Ice")
	var here = plains.filter(func(i): return plains.any(func(j): return sim.world.near(i, j) > 2.5 and sim.world.near(i, j) < 5.0 and sim.find_path({"uid": -9, "kind": "Merchant", "owner": 0, "at": i, "hp": 100, "mp": 2}, j)))[0]
	var there = plains.filter(func(j): return sim.world.near(here, j) > 2.5 and sim.world.near(here, j) < 5.0 and sim.find_path({"uid": -9, "kind": "Merchant", "owner": 0, "at": here, "hp": 100, "mp": 2}, j))[0]
	for i in [here, there]:
		var band = sim.spawn(0, "Settler", i)
		check(sim.found(band) == "", "no settlement at %d" % i)
	var cart = sim.spawn(0, "Merchant", sim.world.tiles[here].adj.filter(func(i): return not t[i].water)[0])
	check(sim.Trade.targets(sim, cart).is_empty() and sim.Trade.establish(sim, cart, there) != "", "a route from open country")
	cart.at = here
	check(sim.Trade.targets(sim, cart).any(func(d): return d.at == there), "no market in reach")
	var why = sim.Trade.establish(sim, cart, there)
	check(why == "" and cart.trade.from == here and cart.trade.leg[0] == here, "no route from a settlement: " + why)
	# Tribute buys a short truce, and some warlords break it.
	var broken = 0
	for n in 60:
		var lord = {"uid": 900 + n, "tribe": "Test", "level": 1, "loot": 0, "at": spot, "kind": sim.Hordes.CAMP, "hp": 50, "max": 50, "paid": {}}
		sim.Hordes.strike_bargain(sim, p, lord)
		check(lord.paid[0] == sim.turn + 10 and sim.Hordes.spares(sim, lord, 0), "no truce of ten turns")
		var was_turn = sim.turn
		for k in 9:
			sim.turn += 1
			sim.Hordes.betray(sim, lord)
		if not sim.Hordes.spares(sim, lord, 0): broken += 1
		sim.turn = was_turn
	check(broken > 8 and broken < 35, "%d of 60 warlords broke their word" % broken)
	# The capital moves for free with a new government and for a price at any other time.
	for c in sim.towns(0): c.roving = false
	var old = sim.capital(0)
	var next = sim.towns(0).filter(func(c): return c != old)[0]
	for c in sim.towns(0): c.loyalty = 90.0
	p.tech.append_array(["Government", "Laws", "Agriculture", "Stirrup"])
	p.stock.Gold = 500
	check(sim.change_gov("Oligarchy") == "" and sim.capital_free() and p.get("choose_capital", false), "a new government offers no capital")
	check(sim.move_capital(next) == "" and sim.capital(0) == next and p.stock.Gold == 500 and old.loyalty == 90.0, "the free move cost something")
	check(not sim.capital_free() and sim.move_capital(old) == "" and sim.capital(0) == old and p.stock.Gold < 500 and next.loyalty == 70.0, "the late move cost nothing")
	p.lock = sim.turn
	check(sim.change_gov("Monarchy") == "" and sim.capital_free(), "the next government offers no capital")
	print("PASS • ground rules, %d voyages" % sailed if bad == 0 else "%d faults" % bad)
	quit(int(bad > 0))
