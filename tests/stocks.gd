extends SceneTree
## Companies grow out of what a people makes, their shares pay, prices follow the trade, and a crash halves them.
var bad = 0
func check(ok, msg):
	if not ok:
		bad += 1
		print("FAIL ", msg)
func settle(sim, id):
	if sim.towns(id): return
	for k in ["Fire", "Domestication", "Agriculture"]: if k not in sim.players[id].tech: sim.players[id].tech.append(k)
	var u = sim.units.filter(func(x): return x.owner == id)[0]
	u.mp = 2
	sim.active = id
	sim.p = sim.players[id]
	var why = sim.found(u)
	if why: print("cannot settle: ", why)
	sim.active = 0
	sim.p = sim.players[0]
func _initialize():
	var sim = load("res://src/simulation.gd").new()
	sim.setup(78, 0, 2, 1, {"disasters": 0})
	var S = sim.Stocks
	var p = sim.p
	var rng = RandomNumberGenerator.new()
	rng.seed = 5
	for id in 2: settle(sim, id)
	var c = sim.towns(0)[0]
	c.pop = 8
	c.built.append_array(["Bank", "Harbor"])
	S.round_(sim, rng)
	check(S.board(sim).is_empty(), "no companies before Stocks")
	p.tech = sim.lore.order.slice(0, 40)
	for k in ["Currency", "Banking", "Stocks"]: if k not in p.tech: p.tech.append(k)
	S.round_(sim, rng)
	check(S.board(sim).is_empty(), "no companies without an exchange")
	check(S.check(sim, p, "0:Bank", 1) == "Build a Stock exchange first", "shares need an exchange")
	c.built.append("Stock exchange")
	S.round_(sim, rng)
	check(S.board(sim).has("0:Bank") and S.board(sim).has("0:Shipping"), "a bank and a shipping company: %s" % [S.board(sim).keys()])
	check(not S.board(sim).has("0:Airlines"), "no airline without airports")
	p.stock.Gold = 5000
	var cost = S.price(sim, "0:Bank")
	check(S.trade(sim, p, "0:Bank", 100) == "" and p.stock.Gold == 5000 - 100 * cost, "buy")
	check(S.trade(sim, p, "0:Bank", 1) != "", "a hundred shares and no more")
	check(S.trade(sim, p, "0:Bank", -101) != "", "nobody sells what they do not hold")
	var pays = S.dividends(sim, p)
	check(pays > 0, "dividends")
	var before = p.stock.Gold
	S.turn(sim, p)
	check(p.stock.Gold == before + pays, "dividends are paid")
	# A greater trade is worth more.
	c.built.append("National bank")
	for k in 12: S.round_(sim, rng)
	check(S.price(sim, "0:Bank") > cost, "the price follows the trade: %d from %d" % [S.price(sim, "0:Bank"), cost])
	var high = S.price(sim, "0:Bank")
	sim.Economy.strike(sim, p, "Market crash")
	check(absi(S.price(sim, "0:Bank") * 2 - high) <= 2, "a crash halves it")
	check(S.trade(sim, p, "0:Bank", -40) == "" and S.held(p, "0:Bank") == 60, "sell")
	# The trade ends, and the company with it.
	for k in ["Bank", "National bank"]: c.built.erase(k)
	p.bank = 0
	S.round_(sim, rng)
	check(not S.board(sim).has("0:Bank") and S.held(p, "0:Bank") == 0, "a company without a trade fails")
	# War closes the market between two peoples.
	S.board(sim)["1:Mining"] = {"price": 20.0, "past": [20.0]}
	check(S.check(sim, p, "1:Mining", 1) == "", "foreign shares can be bought")
	p.war.append(1)
	check(S.check(sim, p, "1:Mining", 1) != "", "but not in war")
	p.war.clear()
	for k in 4: sim.next_turn()
	# Aircraft need an airport on the land of their city.
	for k in ["Aviation", "Internal Combustion"]: if k not in p.tech: p.tech.append(k)
	sim.active = 0
	sim.p = p
	check(not sim.allowed("Bomber", c), "no aircraft without an airport")
	var land = sim.territory(c).filter(func(i): return i != c.at and not sim.world.tiles[i].water)
	sim.world.tiles[land[0]].improvement = "Airport"
	check(sim.airfield(c) and sim.allowed("Bomber", c), "aircraft with one")
	sim.world.tiles[land[0]].improvement = ""
	c.built.append("Airport")
	print("PASS stocks" if bad == 0 else "FAILED %d" % bad)
	quit(bad)
