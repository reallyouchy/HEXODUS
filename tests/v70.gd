extends SceneTree
## 0.70: the unit lines, the three new classes, and what replaces what.
const Sim = preload("res://src/simulation.gd")
var bad = []
func check(ok, what): if not ok: bad.append(what)
func _initialize(): call_deferred("run")
func run():
	ground()
	space()
	traders()
	poor()
	prizes()
	lines_of_supply()
	for x in bad: print("FAIL ", x)
	print("PASS v70" if bad.is_empty() else "FAILED %d" % bad.size())
	quit(int(bad.size() > 0))

func ground():
	var sim = Sim.new()
	sim.setup(78, 0, 2, 1, {"minors": 0})
	var W = sim.Warfare
	var L = sim.Lines
	for k in L.GONE: check(not sim.UNITS.has(k) and sim.UNITS.has(L.GONE[k]), k + " lingers")
	for c in sim.CIVS: check(sim.UNITS.has(c[4]), c[4] + " is nobody's unit")
	var Troops = preload("res://src/troops.gd")
	var Emblems = preload("res://src/emblems.gd")
	for k in sim.UNITS:
		check(sim.Gifts.Data.UNITS.has(k) or k in sim.CIVIL or sim.Faiths.UNITS.has(k) or sim.Instead.MATCH.has(k), k + ": no bonus")
		check(Emblems.ICONS.has(k), k + ": no icon")
		check(preload("res://src/lore.gd").UNITS.has(k) or sim.Faiths.UNITS.has(k), k + ": no history")
	var p = sim.players[0]
	var foe = sim.players[1]
	var sea = -1
	for i in sim.world.tiles.size():
		if sim.world.tiles[i].kind == "Ocean" and sim.world.tiles[i].adj.all(func(j): return sim.world.tiles[j].water): sea = i; break
	if sea < 0: for i in sim.world.tiles.size(): if sim.world.tiles[i].water and sim.world.tiles[i].kind != "Lake" and sim.world.tiles[i].adj.all(func(j): return sim.world.tiles[j].water): sea = i; break
	p.war = [1]
	foe.war = [0]
	p.vision[sea] = true
	var near = sim.world.tiles[sea].adj[0]
	var far = sim.world.patch(sea, 3).filter(func(j): return sim.world.near(sea, j) > 2.2 and sim.world.tiles[j].water)[0]
	# Submarines hide until somebody comes close, or they strike.
	var sub = sim.spawn(1, "Submarine", sea)
	var ship = sim.spawn(0, "Destroyer", far)
	check(W.unseen(sim, p, sub) and sim.prey(ship, sea) == null, "the submarine is seen from afar")
	ship.at = near
	check(not W.unseen(sim, p, sub) and sim.prey(ship, sea) == sub, "a destroyer beside it does not find the submarine")
	ship.at = far
	sub.struck_at = sim.turn
	check(not W.unseen(sim, p, sub), "it struck and is still unseen")
	sub.erase("struck_at")
	var hulk = sim.spawn(0, "Battleship", far)
	check(W.matchup(sim, sub, hulk, false)[0] >= 1.4 and W.matchup(sim, ship, sub, false)[0] >= 1.5, "submarine match-ups")
	sim.units.erase(hulk)
	sim.units.erase(sub)
	# Aircraft fly from a deck and go down with it.
	var deck = sim.spawn(0, "Aircraft carrier", sea)
	var wing = []
	for k in 3: wing.append(sim.spawn(0, "Air wing", sim.towns(0)[0].at if sim.towns(0) else far))
	for w in wing: w.at = far
	check(sea in sim.bases(wing[0]), "no landing on the carrier")
	check(sim.rebase(wing[0], sea) == "" and sim.rebase(wing[1], sea) == "" and wing[0].aboard == deck.uid, "could not land")
	check(sea not in sim.bases(wing[2]), "three on a deck for two")
	deck.at = near
	sim.Strike.settle(sim)
	check(wing[0].at == near and sim.unit_at(near, 0) == deck, "the wing stayed behind")
	wing[0].mp = 2
	check(not sim.Strike.platform(sim, wing[0]).has("why"), "the wing cannot fly")
	sim.units.erase(deck)
	sim.Strike.settle(sim)
	check(wing[0] not in sim.units and wing[1] not in sim.units, "the wing outlived its ship")
	# Those who mend.
	var land = sim.world.tiles.find_custom(func(t): return t.kind == "Plains" and sim.city_at(sim.world.tiles.find(t)) == null)
	var beside = sim.world.tiles[land].adj[0]
	var hurt = sim.spawn(0, "Infantry", land)
	var medic = sim.spawn(0, "Combat medics", beside)
	check(W.tending(sim, hurt) == 12 and W.tending(sim, medic) == 0, "care: %d" % W.tending(sim, hurt))
	check(sim.attack(medic, hurt, false) != "" and not sim.storms("Combat medics"), "medics attack")
	var enemy = sim.spawn(1, "Infantry", sim.world.tiles[land].adj[2])
	check(W.matchup(sim, hurt, enemy, false)[0] > 1.05, "no help in the fight")
	# Newer replaces older at once, even where its material is missing, and retraining goes to the newest known.
	p.tech.append_array(["Bronze", "Banking"])
	check(sim.obsolete("Axemen", p) and sim.heir("Axemen", p) == "Greatswordsmen", "heir of axemen: " + sim.heir("Axemen", p))
	check(sim.now_called("War galley", 0) == "Trireme" and sim.now_called("Hussars", 0) == "Cuirassiers", "old names")

func space():
	var sim = Sim.new()
	sim.setup(78, 0, 2, 1, {"minors": 0})
	var A = sim.Armada
	var p = sim.p
	for c in A.CLASSES:
		for i in 3:
			var k = A.CLASSES[c][i]
			check(k in ["Merchant", "Settler"] or sim.UNITS.has(k) or A.CRAFT.has(k), k + " does not exist")
			if i and A.spec(sim, k)[2] > 0: check(A.spec(sim, k)[2] > A.spec(sim, A.CLASSES[c][i - 1])[2], k + " is no stronger than what it replaces")
	for i in 3:
		var w = ["Light", "Medium", "Heavy"].map(func(c): return A.spec(sim, A.CLASSES[c][i])[2])
		check(w[0] < w[1] and w[1] < w[2] and absf(w[0] / float(w[1]) - 0.667) < 0.03, "weights of age %d: %s" % [i, w])
		for n in [2, 3, 4]: check(A.spec(sim, A.CLASSES.Mercenary[i])[n] == A.spec(sim, A.CLASSES.Raider[i])[n], "hired ship %d is not a raider" % i)
	for k in A.RENAMED: check(not A.CRAFT.has(k) and not sim.UNITS.has(k) and (A.CRAFT.has(A.RENAMED[k]) or sim.UNITS.has(A.RENAMED[k])), k + " lingers")
	p.tech.append_array(["Rocketry", "Global Positioning", "Artificial Gravity", "Reusable Heavy-Lift Spacecraft"])
	check("Probe" in A.roster(sim, p, "planetary") and "Merchant" in A.roster(sim, p, "planetary"), "the first craft")
	p.tech.append("Interstellar Propulsion")
	var now = A.roster(sim, p, "planetary")
	check("Star probe" in now and "Probe" not in now and "Interstellar merchant" in now and "Merchant" not in now and "Patrol cutter" not in now and "Pathfinder" in now, "older craft still offered: %s" % [now])
	check(sim.obsolete("Orbital interceptor", p) == sim.has(sim.UNITS["Escort corvette"][0], p), "the interceptor and its heir")
	for k in sim.lore.nodes: if k not in p.tech: p.tech.append(k)
	for map in A.ORDER: for k in A.roster(sim, p, map): check(A.CLASSES[A.class_of(k)][2] == k, "%s is offered in the last age on the %s map" % [k, map])
	# The newest do the work of every smaller map.
	var body = sim.system.bodies[3].name
	sim.Realms.state(p)
	var make = func(k): sim.Realms.raise(sim, p, {"kind": k, "place": body, "since": 0, "due": 0, "scale": "planetary"}); return p.realm.fleet.back()
	p.space.probed.erase(body)
	check(sim.Realms.survey(sim, p, make.call("Void probe")) == "" and p.space.probed.has(body), "a void probe cannot survey a world")
	check(sim.Realms.establish(sim, p, make.call("Intergalactic station")) == "" and sim.Realms.station_at(p, body), "an intergalactic station cannot settle over a world")
	var ark = make.call("Intergalactic settler")
	check(sim.settle_check(ark) == sim.settle_check({"at": body, "to": "", "scale": "planetary"}), "a galactic settler cannot land: " + sim.settle_check(ark))
	var old = make.call("Orbital fleet")
	p.stock.Gold = 9000
	check(A.refit(sim, p, old) == "" and old.unit.kind == "Heavy line ship", "refit: " + A.refit_check(sim, p, old))
	for c in ["Medium", "Heavy", "Raider", "Siege"]: check(sim.Descent.ship(sim, {"kind": A.CLASSES[c][2]}), "%s cannot come down" % A.CLASSES[c][2])
	# Hired companies on the ground and at sea are the ordinary unit of their class.
	for k in sim.Instead.MATCH:
		var u = sim.spawn(0, k, sim.towns(0)[0].at if sim.towns(0) else 5)
		check(u.kind in sim.Lines.ROWS[sim.Instead.MATCH[k]][2] and sim.unit_name(u) == k and sim.Warfare.arm(u.kind) == sim.Warfare.arm(k), k + " came as " + u.kind)
		check(sim.Intrigue.hired(u) == (k in sim.Intrigue.FLAGLESS), k + ": hired or not")
		check(sim.power(u) == sim.power(sim.spawn(0, u.kind, u.at)), k + " has a strength of its own")

## A trader needs a route of its own, whether it stands, walks or is only ordered, in any city.
func traders():
	var sim = Sim.new()
	sim.setup(78, 0, 2, 1, {"minors": 0})
	var p = sim.p
	p.tech = sim.lore.order.filter(func(k): return sim.lore.nodes[k].age < 6)
	var c = sim.cities[0] if sim.cities else null
	if c == null:
		for u in sim.troops(0): if c == null:
			u.kind = "Settler"
			sim.found(u)
			c = sim.cities[0] if sim.cities else null
	c.pop = 6
	p.stock.Gold = 9999
	var n = sim.Trade.capacity(sim, p)
	check(n >= 1 and not sim.Trade.full(sim, p) and sim.buy_check(c, "Merchant") == "", "room for a trader " + sim.buy_check(c, "Merchant"))
	for j in n: c.queue = c.get("queue", []) + ["Merchant"]
	check(sim.Trade.full(sim, p) and not sim.can_queue("Merchant", c) and sim.buy_check(c, "Merchant") == sim.Trade.FULL, "one too many")
	c.queue = []
	for j in n: sim.spawn(0, "Merchant", c.at)
	check(not sim.can_queue("Merchant", c), "those that stand count too")

## A village on ice dies by the ordinary numbers, a fed one lives, and a capital never empties.
func poor():
	var sim = Sim.new()
	sim.setup(78, 0, 2, 1, {"minors": 0, "turn_limit": 0})
	var p = sim.p
	p.tech.append_array(["Agriculture", "Fire", "Shelter"])
	var spots = range(sim.world.tiles.size()).filter(func(i): return not sim.world.tiles[i].water and sim.world.tiles[i].owner < 0 and sim.unit_at(i) == null)
	var food = func(i): return ([i] + Array(sim.world.tiles[i].adj)).reduce(func(n, j): return n + sim.world.tile_food(sim.world.tiles[j]), 0.0)
	spots.sort_custom(func(a, b): return food.call(a) < food.call(b))
	var made = []
	var rich = spots.duplicate()
	rich.reverse()
	for list in [rich, spots, rich]: for want in list:
		if made.any(func(c): return sim.world.near(c.at, want) < 6.0): continue
		var u = sim.spawn(0, "Settler", want)
		u.mp = 2
		if sim.found(u) == "":
			made.append(sim.city_at(want))
			break
		sim.units.erase(u)
	check(made.size() == 3 and sim.is_capital(made[0]), "three villages")
	if made.size() < 3: return
	made[1].pop = 3
	# Bare rock and ice all round, so that no later learning makes it a good place.
	for i in sim.world.patch(made[1].at, 4):
		var t = sim.world.tiles[i]
		if t.water: t.ill = 999
		t.merge({"bio": "Ice", "kind": "Plains", "res": "", "river": -1, "water": false, "improvement": ""}, true)
	var told = {}
	for n in 130:
		for u in sim.units.duplicate(): if u.owner != 0: sim.units.erase(u)
		sim.beasts.clear()
		for c in made: c.loyalty = 90.0
		sim.next_turn()
		for e in p.events: for w in ["cannot feed", "shrinking", "deserted"]: if w in str(e): told[w] = told.get(w, sim.turn)
		if made[1] not in sim.cities: break
	print("poor: fed ", made[0].pop, "/", made[2].pop if made[2] in sim.cities else 0, " food ", made.map(func(c): return c.get("food")), " gone ", made[1] not in sim.cities, " at ", sim.turn, " ", told)
	check(made[1] not in sim.cities and made[0] in sim.cities, "the barren village empties")
	check(made[2] in sim.cities, "a fed one stays")
	check(told.size() == 3, "and the player is told")
	made[0].food = -4
	made[0].pop = 1
	made[0].people = 0.1
	made[0].census = 1
	sim.lean_years()
	check(made[0] in sim.cities, "a capital stays")

## Before Government and Laws a prize can only be razed, and a people whose last town burns is out of the game.
func prizes():
	var sim = Sim.new()
	sim.setup(78, 0, 1, 1, {"minors": 0, "turn_limit": 0})
	for i in 75: sim.ai(); sim.next_turn()
	var foe = sim.players.filter(func(f): return f.id > 0 and sim.towns(f.id))[0]
	var p = sim.p
	for k in ["Government", "Laws"]: p.tech.erase(k)
	var c = sim.towns(foe.id)[0]
	for o in sim.towns(foe.id): if o != c: sim.cities.erase(o)
	for u in sim.troops(foe.id): sim.units.erase(u)
	sim.Siege.seized(sim, c, foe.id)
	c.owner = 0
	sim.recount()
	check(sim.Siege.decide(sim, c, "annex") != "" and sim.Siege.decide(sim, c, "puppet") != "" and c.has("fell"), "only razing in the stone age")
	check(sim.Siege.usual(sim, c) == "raze", "and it burns by itself")
	p.tech.append("Government")
	check(sim.Siege.lacks(sim, c, "puppet") == "" and sim.Siege.lacks(sim, c, "annex") == "Laws", "Government opens puppets")
	p.tech.append("Laws")
	check(sim.Siege.lacks(sim, c, "annex") == "", "Laws open annexing")
	for k in ["Government", "Laws"]: p.tech.erase(k)
	c.pop = 1
	for i in 3: sim.ai(); sim.next_turn()
	check(c not in sim.cities and not sim.Bands.alive(sim, foe), "razed, and its people are out")
	print("prizes: ", c in sim.cities, " ", p.events.slice(0, 3))

## Cut off from supply: a fifth weaker, a tenth more hurt, no mending and no slow death. No unit keeps any morale.
func lines_of_supply():
	var sim = Sim.new()
	sim.setup(78, 0, 1, 1, {"minors": 0, "turn_limit": 0})
	for i in 40: sim.ai(); sim.next_turn()
	var far = range(sim.world.tiles.size()).filter(func(i): return sim.world.tiles[i].owner < 0 and sim.world.tiles[i].kind == "Plains" and not sim.world.tiles[i].water and sim.unit_at(i) == null and sim.beast_at(i) == null)
	far.sort_custom(func(a, b): return sim.world.near(a, sim.p.home) > sim.world.near(b, sim.p.home))
	var u = sim.spawn(0, "Spearmen", far[0])
	u.larder = 3
	var whole = sim.power(u)
	check(sim.fed(u) and sim.wound(u, 50) == 50, "stores keep it whole")
	u.larder = 0
	check(absf(sim.power(u) - whole * 0.8) <= 1.0 and sim.wound(u, 50) == 55 and sim.stranded(u), "cut off: 80% and 110%")
	u.hp = 60
	var foe = sim.spawn(1, "Stone warrior", sim.world.tiles[far[0]].adj[0])
	sim.p.war = [1]
	sim.p.vision[foe.at] = true
	var look = sim.Warfare.outlook(sim, u, foe.at)
	check(str(look).contains("Out of supply: 20% weaker"), "the preview says so")
	print(look[0])
	print(look[2][0][7] if look.size() > 2 else "")
	sim.units.erase(foe)
	sim.beasts.clear()
	u.supply = -1
	var gold = sim.p.stock.Gold
	for i in 2: sim.next_turn()
	check(u.hp == 60 or u not in sim.units or sim.fed(u), "no mending, no wasting: %d" % u.hp)
	check(not sim.units.any(func(v): return v.has("morale")), "no morale anywhere")
