extends SceneTree
## The rules of 0.51: barter, colonists after the compass, roads as long as trade routes, buying without materials,
## conquerors who enter, boats that cannot shoot, faiths named by their symbol, new relic steps, leaner land.
const G = preload("res://src/greats.gd")
func _initialize():
	var sim = load("res://src/simulation.gd").new()
	sim.setup(9, 0, 1, 1, {"rivals": 2, "minors": 3})
	for i in 30: sim.next_turn()
	var p = sim.players[0]
	var q = sim.players[1]
	for f in [p, q]:
		if sim.towns(f.id).is_empty():
			sim.active = f.id
			sim.p = f
			for i in sim.world.tiles.size():
				var u = sim.spawn(f.id, "Settler", i) if sim.unit_at(i) == null and not sim.world.tiles[i].water else null
				if u and sim.found(u) == "": break
				if u: sim.units.erase(u)
	sim.active = 0
	sim.p = p
	p.tech.erase("Currency")
	var a = sim.towns(0)[0]
	var b = sim.towns(1)[0]
	# Relic steps
	var seen = {}
	for k in sim.Treasures.RELICS:
		var kinds = {}
		for code in sim.Treasures.RELICS[k]:
			seen[code] = seen.get(code, 0) + 1
			kinds[G.kind(code)] = true
			var what = code.get_slice(":", 1).substr(G.kind(code).length() + 1)
			assert(G.words(code) != code, code)
			match G.kind(code):
				"raise": assert(sim.BUILD.has(what), code)
				"lay": assert(sim.Works.INFRA.has(what), code)
				"arm": assert(sim.UNITS.keys().any(func(u): return sim.Warfare.arm(u) == what), code)
				"reach": assert(G.PLACES.has(what), code)
			G.open(sim, p, code)
		assert(kinds.size() == 3, k)
	for way in G.PATHS: for w in G.PATHS[way]: G.open(sim, p, "acts:" + w); assert(G.words("acts:" + w) != "acts:" + w, w)
	var top = seen.keys()
	top.sort_custom(func(x, y): return seen[x] > seen[y])
	print("relic steps: %d different, most used %s" % [seen.size(), top.slice(0, 5).map(func(x): return "%s x%d" % [x, seen[x]])])
	p.faith = "Order"
	p.quest = {}
	for k in sim.Treasures.RELICS:
		var steps = G.plan(sim, p, "relic_deeds", k)
		assert(steps.size() == 3 and steps[0] != steps[1] and steps[1] != steps[2], str(steps))
	sim.holy_city(0)
	p.quest = {"relic_deeds": {"k": "Trundholm sun chariot", "turn": sim.turn, "base": {}, "steps": ["acts:peace:2", "acts:reach forest:1", "acts:vigil:2"]}}
	p.war = []
	G.witness(sim, p, p.quest.relic_deeds, "acts:peace:2")
	assert(p.acts.peace == 1)
	var wood = range(sim.world.tiles.size()).filter(func(i): return sim.world.tiles[i].bio == "Forest" and not sim.world.tiles[i].water and sim.world.tiles[i].owner < 0 and sim.unit_at(i) == null)[0]
	var walker = sim.spawn(0, "Scout", wood)
	G.witness(sim, p, p.quest.relic_deeds, "acts:reach forest:1")
	G.witness(sim, p, p.quest.relic_deeds, "acts:reach forest:1")
	assert(p.acts["reach forest"] == 1)
	p.faith = ""
	p.quest = {}
	# Barter
	var T = sim.Trade
	b.stock = {"Wood": 40, "Stone": 40, "Copper": 20}
	a.stock = {}
	var d = T.stop(sim, b.at)
	assert(T.offer(sim, p, d, a, {}) == {})
	var got = T.offer(sim, p, d, a, {"Wood": 3})
	assert(T.pieces(got) == 3 and not got.has("Wood"), str(got))
	b.stock = {}
	assert(T.offer(sim, p, d, a, {"Wood": 3}) == {})
	q.stock.Wood = 0
	var cart = {"uid": 0, "owner": 0, "trade": {"cargo": {"Wood": 3}}}
	T.barter(sim, p, cart, a, d)
	assert(cart.trade.cargo == {"Wood": 3}, str(cart.trade.cargo))
	for post in sim.posts: if post.at >= 0: print("camp gives ", T.offer(sim, p, T.stop(sim, post.at), a, {"Horses": 4}))
	# Compass
	assert(sim.UNITS.Colonist[0] == "Compass")
	# Buying
	p.tech.append("Currency")
	p.tech.append_array(["Bronze", "Metallurgy", "Hunting & Gathering"])
	p.stock.Gold = 9000
	a.stock = {}
	for k in p.stock: if k != "Gold": p.stock[k] = 0
	a.pop = 8
	var bought = 0
	for k in ["Spearmen", "Archers", "Granary", "Barracks"]:
		if not sim.allowed(k, a) or k in a.built: continue
		assert(sim.buy_check(a, k) == "", k + sim.buy_check(a, k))
		var n = sim.units.size() + a.built.size()
		assert(sim.buy(a, k) and sim.units.size() + a.built.size() == n + 1, k)
		print("bought ", k, " needing ", sim.bill(k))
		bought += 1
	assert(bought > 1)
	# Roads
	for i in sim.world.tiles.size(): p.seen[i] = true
	var far = T.reach(sim, p)
	var long_ = 0
	for i in sim.world.tiles.size():
		var way = sim.Highways.path(sim, a, "Road" if sim.Works.INFRA.has("Road") else "Path", i)
		assert(way.size() - 1 <= far)
		long_ = maxi(long_, way.size() - 1)
	print("longest road ", long_, " of ", far)
	# Boats
	var wet = range(sim.world.tiles.size()).filter(func(i): return sim.world.waterway(i) and sim.city_at(i) == null and sim.world.tiles[i].kind != "Lake")
	for i in [wet[0]] + wet.filter(func(i): return not sim.world.tiles[i].water).slice(0, 1):
		var bow = sim.spawn(0, "Archers", i)
		assert(sim.Warfare.boatbound(sim, bow) and sim.Warfare.reach(sim, bow) == 0)
		sim.units.erase(bow)
	# Conquest
	p.war = [1]
	q.war = [0]
	for target in [b] + sim.posts.filter(func(x): return x.at >= 0 and x.type == "Envoy").slice(0, 1):
		var by = sim.world.tiles[target.at].adj.filter(func(i): return not sim.world.waterway(i) and sim.city_at(i) == null and sim.world.tiles[i].kind in ["Plains", "Hills"])
		if by.is_empty(): continue
		for v in sim.units.duplicate(): if v.at in [by[0], target.at]: sim.units.erase(v)
		var u = sim.spawn(0, "Swordsmen" if sim.UNITS.has("Swordsmen") else "Spearmen", by[0])
		u.mp = 3
		u.hp = 100
		if target.has("label"): p.war.append(target.id)
		var at = target.at
		target.hp = 1
		if target.has("city"): target.city.armor = 0
		target.armor = 0
		var why = sim.attack(u, target, true)
		print("taking ", at, " '", why, "' ", u.at == at)
		assert(u.at == at and sim.city_at(at).owner == 0)
	# Yields for land count only what is worked, and a settlement of one works its own ground
	var small = sim.towns(0)[0]
	small.pop = 1
	small.locked = []
	sim.work_cache.clear()
	sim.shifts.clear()
	assert(sim.work(small) == [small.at])
	var tilled = sim.Gifts.census(sim, small, true)
	var all_ = sim.Gifts.census(sim, small)
	for k in ["river", "forest", "woods", "desert", "grass", "hills", "sea", "herd", "game", "fish", "peaks"]: assert(tilled.get(k, 0) <= 1 and tilled.get(k, 0) <= all_.get(k, 0), k)
	# The bonuses told tile by tile add up to what the city gets from its land
	for size in [1, 3, 6]:
		for town in sim.cities.filter(func(x): return x.owner < sim.players.size()):
			town.pop = size
			sim.work_cache.clear()
			sim.shifts.clear()
			sim.Gifts.kept.clear()
			var told = 0
			for i in sim.Gifts.hands(sim, town):
				for e in sim.Gifts.parts(sim, town, i): if e[2] != "Settlement" and e[2] != sim.world.tiles[i].get("natural", "Natural wonder"): told += e[1]
			var held = 0
			var n = sim.Gifts.census(sim, town, true)
			for r in sim.Gifts.laws(sim, sim.players[town.owner], town): held += r[2] * (int(n.get(r[1], 0) / 3.0) if r[3] else n.get(r[1], 0))
			assert(told == held, "%s %d: %d told, %d held" % [town.name, size, told, held])
	# Faith
	var F = sim.Faiths
	var mark = F.MARKS.keys().filter(func(k): return not F.MARKS[k][1] and F.holder(sim, k) < 0)[0]
	var rite = F.default_rite(sim, p)
	rite.mark = mark
	rite.name = "  "
	assert(F.found(sim, p, rite) == "" and p.faith == mark)
	# Food
	var w = sim.world
	assert(w.tile_food({"bio": "Tundra", "kind": "Hills", "river": 5, "res": "", "improvement": "", "water": false, "adj": []}) == 2)
	# Two tiles that look alike feed alike, in every season
	var alike = {}
	for s in 4:
		sim.turn = s * 32 + 4
		for t in w.tiles:
			if t.get("natural_id", 0) > 0 or t.get("ill", -1) >= sim.turn: continue
			var key = [t.kind, t.bio, t.river >= 0, w.riverside(t), t.get("oasis", false), sim.shown_res(t), t.improvement]
			var n = sim.food_yield(t)
			assert(alike.get(key, n) == n, str(key))
			alike[key] = n
	var sum = {}
	for t in w.tiles:
		if t.water or t.kind in ["Mountains", "Volcano"]: continue
		var n = w.tile_food(t) if not t.improvement else -1
		sum[n] = sum.get(n, 0) + 1
	print("land by food ", sum)
	# A dome keeps the air of its city clean, and health follows from that alone
	var hub = sim.cities.filter(func(x): return x.owner < sim.players.size())[0]
	var rng = RandomNumberGenerator.new()
	hub.built.append("Factory")
	hub.pollution = 40.0
	var sick = sim.health(hub)
	var plot = sim.territory(hub).filter(func(i): return i != hub.at and not sim.world.tiles[i].water)[0]
	sim.world.tiles[plot].improvement = "Sky dome"
	sim.Terraform.mark(sim)
	assert(sim.world.tiles[hub.at].domed)
	for i in 8: sim.society.play_round(sim, rng)
	print("under a dome: pollution %.1f, health %d to %d, emissions %.2f" % [hub.pollution, sick, sim.health(hub), sim.society.emissions])
	assert(hub.pollution == 0.0 and sim.society.emissions > 0.0)
	print("PASS51 OK")
	quit()
