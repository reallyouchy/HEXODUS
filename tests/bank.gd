extends SceneTree
## Savings stop at what the vaults hold, loans cut what comes in until they are paid, and a debt too heavy ends in ruin.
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
	var B = sim.Economy.Bank
	var p = sim.p
	settle(sim, 0)
	var c = sim.towns(0)[0]
	c.pop = 8
	p.tech = sim.lore.order.slice(0, 40)
	for k in ["Currency", "Banking", "Stocks", "Fiat Currency"]: if k not in p.tech: p.tech.append(k)
	p.stock.Gold = 1000
	check(B.move(sim, p, 50) == "Build a Bank first", "savings need a bank")
	check(B.loan_check(sim, p, 10) == "Build a Bank first", "loans need a bank")
	check(not sim.allowed("National bank", c), "a national bank needs a bank under it")
	c.built.append("Bank")
	check(sim.allowed("National bank", c), "a national bank can follow a bank")
	check(B.room(sim, p) == 300, "a bank holds 300")
	check(B.move(sim, p, 301) != "", "no more than the vault holds")
	check(B.move(sim, p, 295) == "" and p.bank == 295 and p.stock.Gold == 705, "deposit")
	check(B.growth(sim, p) == 5, "interest stops at the limit")
	B.turn(sim, p, 20.0)
	check(B.full(sim, p) and p.has("bank_told"), "full and told")
	c.built.append("National bank")
	check(B.room(sim, p) == 2800 and not B.full(sim, p), "the national bank holds far more")
	check(not sim.allowed("National bank", c), "only one national bank")
	# A loan and what it takes.
	var most = B.loan_most(sim, p)
	check(most > 0 and B.borrow(sim, p, most + 1) != "", "no more than the banks would lend")
	var before = p.stock.Gold
	check(B.borrow(sim, p, 100) == "" and p.stock.Gold == before + 100 and B.owed(p) == 110, "a loan with its fee")
	B.turn(sim, p, 50.0)
	check(p.stock.Gold == before + 85, "a cut of what comes in goes to the banks")
	check(B.owed(p) < 110, "the debt falls")
	B.repay(sim, p, 9999)
	check(B.owed(p) == 0, "paid back")
	# Banks in space hold far more, and mint the world coin.
	sim.Realms.state(p).built["Moon"] = ["Orbital bank"]
	check(B.room(sim, p) == 10800 and B.space_here(p, "Moon"), "a bank in space holds 8,000")
	p.bank = 9000
	check(B.growth(sim, p) == 142, "interest has a ceiling: %d" % B.growth(sim, p))
	for k in ["Internet", "Cryptocurrency"]: if k not in p.tech: p.tech.append(k)
	sim.Ledger.launch(sim, p, "Test")
	var coins = p.coins
	B.turn(sim, p, 0.0)
	check(p.coins == coins + 1, "an orbital bank mints a coin")
	sim.Realms.state(p).built.erase("Moon")
	# Ruin.
	p.debt = 90000.0
	for k in B.PATIENCE:
		check(p.get("crisis", {}).is_empty(), "patience first")
		B.turn(sim, p, 0.0)
	check(p.crisis.kind == "Bankruptcy" and B.owed(p) == 0 and p.bank == 0, "bankrupt")
	check(B.loan_check(sim, p, 10).begins_with("Nobody lends"), "shunned")
	var o = sim.players[1]
	o.tech.append_array(["Currency", "Stocks"])
	settle(sim, 1)
	sim.Economy.strike(sim, p, "Great depression")
	check(p.crisis.kind == "Great depression" and o.get("crisis", {}).get("kind", "") == "Great depression", "a depression strikes everyone")
	for k in 6: sim.next_turn()
	print("PASS bank" if bad == 0 else "FAILED %d" % bad)
	quit(bad)
