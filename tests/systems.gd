extends SceneTree
## The rules of the systems pass: walls and siege, camp companies, mercenaries, repairs, taxes, luxuries and workplaces.
const Sim = preload("res://src/simulation.gd")
const I = preload("res://src/instead.gd")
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
	for i in sim.world.tiles.size(): p.seen[i] = true
	for k in ["Bronze", "Construction", "Iron", "Currency", "Engineering", "Writing", "Trade", "Agriculture", "Pottery", "Metallurgy"]: if k not in p.tech: p.tech.append(k)
	var u = sim.troops(p.id).filter(func(v): return v.kind in ["Hunter-gatherer", "Settler"])[0]
	var ground = sim.settle_lens(u)
	check(ground.values().any(func(r): return r[0] == "best") and ground.values().any(func(r): return r[0] == "no"), "the settling lens shows nothing")
	if sim.towns(p.id).is_empty():
		var at = ground.keys().filter(func(i): return ground[i][0] == "best")[0]
		u.at = at
		u.mp = 2
		if "Fire" not in p.tech: p.tech.append("Fire")
		check(sim.found(u) == "", "could not settle where the lens says")
	var c = sim.towns(p.id)[0]
	c.pop = 8
	c.people = 8.0
	c.census = 8
	# Walls.
	var bare = sim.Siege.strength(sim, c)
	check(sim.armor_max(c) == 0, "a city without walls has walls")
	c.built.append("City walls")
	c.wall = 3
	c.armor = sim.armor_max(c)
	check(sim.armor_max(c) >= 50 and sim.Siege.strength(sim, c) > bare, "walls give nothing")
	check(sim.Siege.strength(sim, c, "Trebuchet") == bare or sim.Siege.OVER.size() > 0, "nothing shoots over a wall")
	var plain = sim.Siege.batter(sim, c, 40, "Spearmen")
	var ram = sim.Siege.batter(sim, c, 40, "Battering ram")
	var over = sim.Siege.batter(sim, c, 40, "Trebuchet")
	check(plain[0] > plain[1] and ram[0] >= 2 * plain[0] and over[0] == 0 and over[1] >= 40, "walls take %s, %s, %s" % [plain, ram, over])
	sim.Siege.breach(sim, c, 999)
	check("City walls" in I.broken(c) and sim.armor_max(c) == 0 and sim.Siege.strength(sim, c) == bare, "fallen walls still defend")
	check(I.repairs(sim, c, "City walls"), "no repair is offered")
	var half = sim.city_cost(c, "City walls")
	check(absi(half * 2 - sim.item_cost("City walls")) <= 2 or half * 2 < sim.item_cost("City walls"), "a repair costs %d of %d" % [half, sim.item_cost("City walls")])
	I.mended(sim, c, "City walls")
	# Camps and mercenaries.
	for k in I.CAMPS: check(sim.UNITS.has(k) and not sim.allowed(k, c), "%s can be trained" % k)
	check(I.CAMPS.size() == 6 and "Dagger-axemen" in I.CAMPS, "camps lack their companies")
	for k in sim.UNITS: if I.for_hire(sim, k): check(not sim.can_queue(k, c) and sim.bill(k).is_empty(), "%s can be queued" % k)
	# A leader's own unit in place of the common one.
	for x in sim.CIVS: check(sim.UNITS.has(x[4]) and sim.BUILD.has(x[5]), "%s has no own unit or building" % x[1])
	check(I.UNITS.size() >= 20 and I.WORKS.size() >= 20, "few common ones are replaced")
	# Taxes.
	var glad = sim.society.happiness(sim, c)
	var born = sim.Life.rates(sim, c, 0)[0]
	var gold = sim.income(c)[3]
	sim.Taxes.set_rate(p, 0.36)
	check(sim.society.happiness(sim, c) < glad and sim.income(c)[3] > gold and sim.Life.rates(sim, c, 0)[0] < born, "a heavy tax changes nothing")
	sim.Taxes.set_rate(p, 0.1)
	# Workplaces.
	var spot = sim.territory(c).filter(func(i): return i != c.at and not sim.world.tiles[i].water and sim.world.tiles[i].kind == "Plains")[0]
	sim.world.tiles[spot].improvement = "Farm"
	c.locked = []
	sim.pin_tile(c, spot)
	sim.pin_tile(c, spot)
	var roles = sim.assign(c)
	check(spot in roles.tiles and roles.crew.get(spot, 0) == 1, "a farm holds one family only")
	var busy = roles.tiles.size() + roles.idle + roles.crew.values().reduce(func(a, b): return a + b, 0) + roles.desks.values().reduce(func(a, b): return a + b, 0)
	check(busy == c.pop, "%d of %d residents have a place" % [busy, c.pop])
	sim.pin_tile(c, spot)
	check(spot not in c.locked, "the third click frees nobody")
	# An improvement broken and mended.
	I.wreck(sim, spot)
	check(sim.world.tiles[spot].improvement == "" and I.repairs(sim, c, "Farm@%d" % spot), "a wrecked farm offers no repair")
	# Luxuries travel.
	var lux = sim.territory(c).filter(func(i): return i not in [c.at, spot] and not sim.world.tiles[i].water)[0]
	sim.world.tiles[lux].res = "Silk"
	sim.world.tiles[lux].improvement = "Plantation"
	sim.world.tiles[lux].kind = "Plains"
	for k in ["Herblism", "Domestication"] + [sim.REVEAL.get("Silk", "")]: if k: p.tech.append(k)
	sim.pin_tile(c, lux)
	check("Silk" in sim.Trade.fineries(sim, c), "silk is no luxury")
	check("Crabs" not in sim.luxuries(c) and sim.Works.RES.Lobsters[7] and not sim.Works.RES.Crabs[7], "crabs are still a luxury")
	check(not sim.industry.RECIPES.has("Workshop") and sim.industry.RECIPES.has("Smelter"), "the smelter makes nothing")
	# Deposits.
	var count = {}
	for t in sim.world.tiles: if t.res: count[t.res] = count.get(t.res, 0) + 1
	print("deposits ", count)
	print("growth ", sim.Life.rates(sim, c, 6), " loyal ", sim.Loyalty.factors(sim, c))
	var began = Time.get_ticks_msec()
	for n in 20: sim.next_turn()
	print("ms a turn ", (Time.get_ticks_msec() - began) / 20)
	print("pop ", sim.cities.map(func(v): return v.pop))
	print("BAD " if bad else "OK systems ", bad if bad else "")
	quit(bad)
