extends SceneTree
## Colonies: who may found one and where, the ten turns, the three things it needs, and what becomes of it.
const Sim = preload("res://src/simulation.gd")
const C = preload("res://src/colonies.gd")
var bad = 0
func check(ok, what):
	if not ok:
		bad += 1
		print("FAIL ", what)

func fresh(seed_):
	var sim = Sim.new()
	sim.setup(seed_, 0, 1, 1, {"rivals": 1, "minors": 0})
	var p = sim.p
	for k in sim.lore.order: if sim.lore.nodes[k].age <= 3: p.tech.append(k)
	p.tech.append_array(["Sailing", "Celestial Navigation"])
	p.age = 4
	for u in sim.troops(0): if sim.towns(0).is_empty() and u.kind in ["Hunter-gatherer", "Settler"]: sim.found(u)
	for i in sim.world.tiles.size(): p.seen[i] = true
	var home = sim.towns(0)[0]
	home.roving = false
	home.pop = 6
	home.people = 6.0
	home.census = 6
	return sim

## Far ground that a merchant can reach, as a player would choose it.
func ground(sim):
	var home = sim.capital(0)
	var best = -1
	var top = -1.0
	for i in sim.world.tiles.size():
		if sim.site_why(i, "Colonist", 0) or C.beyond(sim, sim.p, i) > 5.0: continue
		var path = sim.lane_path(home, {"at": i})
		if path.size() < 2 or sim.Trade.span(sim, path) > sim.Trade.reach(sim, sim.p): continue
		var n = 0.0
		for j in [i] + sim.world.tiles[i].adj: n += sim.food_yield(sim.world.tiles[j])
		if n > top:
			top = n
			best = i
	return best

func play(sim, c, turns, show):
	for n in turns:
		if c not in sim.cities or not C.young(c): break
		sim.next_turn()
		if sim.active != 0:
			sim.ai()
			sim.next_turn()
		if show: print("  turn %d  people %.2f  loyalty %.0f  %+.1f a turn  home %s  %s" % [n + 1, c.people, c.loyalty, sim.Loyalty.change(sim, c), C.supplied(sim, c), sim.units.filter(func(u): return u.kind == "Merchant").map(func(u): return [u.owner, u.hp, u.get("trade", {}).get("held"), u.get("trade", {}).get("trips")])])

func _init():
	var won = 0
	var tried = 0
	for seed_ in [78, 41, 12, 5, 33]:
		for route in [true, false]:
			var sim = fresh(seed_)
			var at = ground(sim)
			if at < 0:
				print("no far ground on ", seed_)
				break
			var home = sim.capital(0)
			var near = sim.spawn(0, "Colonist", home.at)
			check(sim.found(near) != "", "a colony stands on top of home")
			sim.units.erase(near)
			var u = sim.spawn(0, "Colonist", at)
			check(sim.found(u) == "", "no colony at %d" % at)
			var c = sim.city_at(at)
			check(C.young(c) and C.left(sim, c) == 10 and C.lacks(sim, c).size() == 3, "a colony does not start as one")
			check(not sim.allowed("Colonist", c), "a colony sends out colonies")
			if route:
				var m = sim.spawn(0, "Merchant", home.at)
				var why = sim.Trade.establish(sim, m, at)
				check(why == "" and C.supplied(sim, c), "no route home: " + why)
			var show = OS.has_environment("SHOW")
			if show: print("seed ", seed_, " route ", route, " ", sim.world.tiles[at].bio, " ", sim.Loyalty.factors(sim, c).map(func(r): return "%s %.1f" % r))
			play(sim, c, 12, show)
			if route:
				tried += 1
				won += int(c in sim.cities)
				check(absf(C.drift(sim, c) - 0.25 * C.cost(sim, sim.players[c.owner], c.at)) < 0.001 and C.drift(sim, c) > 0.0, "a colony does not carry a quarter of the distance")
				if c in sim.cities: check(not C.young(c) and c.pop >= 3 and c.loyalty >= 60.0, "it became a town too soon")
			else: check(c not in sim.cities, "a colony with no way home lives on")
	print("with a route home %d of %d became towns" % [won, tried])
	check(won > 0, "no colony ever makes it")

	# The same ground under an ordinary settlement drains loyalty; a colony keeps the light share.
	var sim = fresh(78)
	var at = ground(sim)
	sim.world.tiles[at].owner = -1
	check(sim.found(sim.spawn(0, "Settler", at)) == "", "a settler cannot settle far away")
	var c = sim.city_at(at)
	var far = C.drift(sim, c)
	c.erase("bound")
	check(far > C.drift(sim, c) and C.drift(sim, c) <= 2.0, "distance weighs the same on a captured town")
	c.overseas = 0
	check(absf(C.drift(sim, c) - 0.25 * far) < 0.001, "a former colony does not carry a quarter of the distance")
	var band = sim.spawn(0, "Settler", sim.capital(0).at)
	check(sim.settle_lens(band).values().any(func(g): return g[0] == "far"), "the lens shows no far ground")
	c.colony = sim.turn
	var back = Sim.new()
	check(back.from_bytes(sim.to_bytes()) and C.young(back.city_at(at)), "a save forgets the colony")
	print("PASS colonies" if bad == 0 else "FAILED colonies: %d" % bad)
	quit(int(bad > 0))
