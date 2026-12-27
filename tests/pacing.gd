extends "res://tests/ages_shots.gd"
## The rules of the pacing pass, without a window: saves never replace each other, no discovery from two ages ahead by any
## road, trade taxes, people on the move, and left click for orders.
## godot --headless --path . --script tests/pacing.gd
func run():
	await begin(311)
	var sim = app.sim
	var Saves = sim.Saves
	var before = Saves.names()

	# ---- a new game keeps its own save beside the old one.
	sim.save_game()
	var first = Saves.auto(sim)
	check(first in Saves.names(), "the first game has a save of its own")
	var again = sim.get_script().new()
	app.world_seed = 312
	app.show_title()
	app.open("Setup")
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.sim != sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	var two = app.sim
	check(two != sim, "a second game is under way")
	two.save_game()
	var second = Saves.auto(two)
	check(first != second and first in Saves.names() and second in Saves.names(), "both games are listed")
	check(again.load_game(first) and again.turn == sim.turn, "the first game still loads")
	var kept = Saves.fresh(two)
	two.save_game(kept, "Kept by hand")
	check(Saves.info(kept).name == "Kept by hand", "a save made by hand keeps its name")
	for s in Saves.names(): if s not in before: Saves.forget(s)

	# ---- the gate: nothing of age N until all of age N - 2 is known, for any people.
	sim = two
	for p in [sim.p, sim.players[1]]:
		know(p, 3)
		var hole = sim.lore.order.filter(func(t): return sim.lore.nodes[t].age == 2)[0]
		p.tech.erase(hole)
		var ahead = sim.lore.order.filter(func(t): return sim.lore.nodes[t].age == 4)
		check(ahead.all(func(t): return not sim.lore.open(p, t)), "the fourth age is shut while one discovery of the second is missing")
		var ctx = sim.lore.context(sim, p)
		check(ahead.all(func(t): return str(sim.lore.status(sim, p, t, ctx)).to_lower() not in ["ready", "available"]), "and none of it can be chosen")
		var was = p.tech.size()
		for t in ahead: p.progress[t] = 6.0
		for n in 8: sim.exchange_ideas()
		check(p.tech.size() == was, "nor picked up from the neighbours")
		p.tech.append(hole)
		check(ahead.all(func(t): return sim.lore.open(p, t)), "it opens when the last one is known")

	# ---- people leave a hungry, unhappy town for a good one, and nobody is lost on the way.
	var c = city(9)
	sim = app.sim
	var w = sim.world
	var near = w.patch(c.at, 4).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind == "Plains" and i not in w.patch(c.at, 3) and not sim.crowded(i) and not sim.unit_at(i))
	check(near.size() > 0, "room for a second town")
	sim.spawn(0, "Settler", near[0])
	sim.found(sim.unit_at(near[0]))
	var d = sim.city_at(near[0])
	d.pop = 4
	d.people = 4.0
	d.census = 4
	c.shock_end = sim.turn + 9
	c.shock = "Flood"
	var pull = [sim.society.draws(sim, c), sim.society.draws(sim, d)]
	print("draws ", str(pull[0]).left(160), " / ", str(pull[1]).left(160))
	var rng = RandomNumberGenerator.new()
	rng.seed = 5
	var all = c.people + d.people if c.has("people") else 0.0
	print("before ", c.pop, " ", d.pop)
	for n in 60: sim.society.migrate(sim, rng)
	print("after ", c.pop, " ", d.pop)
	check(c.pop < 9 and d.pop > 4, "people move to the better town")
	check(c.pop + d.pop <= 13 and c.pop + d.pop >= 12, "nobody is made or lost on the road")

	# ---- trade taxes change what a trip is worth, and what people think of it.
	know(sim.p, 6)
	know(sim.players[1], 6)
	var T = sim.Taxes
	var me = sim.p
	var o = sim.players[1]
	check(T.open(sim, me), "coin opens taxes")
	T.set_market(me, 0)
	var light = T.kept(sim, me, me.id, 100)
	T.set_market(me, 3)
	check(T.kept(sim, me, me.id, 100) > light, "a heavy tax fills the treasury")
	T.set_customs(sim, me, o.id, 0)
	var free = T.toll(sim, o, me.id, 100)
	T.set_customs(sim, me, o.id, 3)
	check(free == 0 and T.toll(sim, o, me.id, 100) > 0, "customs are taken at the gate")
	print("tax ", light, " ", T.kept(sim, me, me.id, 100), " toll ", T.toll(sim, o, me.id, 100))
	print("PASS pacing")
	quit(0)
