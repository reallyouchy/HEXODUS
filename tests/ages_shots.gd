extends "res://tests/pr22.gd"
## One city in each of the fifteen ages, and the menus of this pass:
## OUT=/tmp/ages PART=ages xvfb-run -a -s "-screen 0 1440x810x24" godot --rendering-driver opengl3 --path . --script tests/ages_shots.gd
func settled_view(globe, n = 260):
	for k in n:
		await process_frame
		if is_same(globe.built_tiles, globe.w.tiles) and k > 120: break
func begin(seed_ = 78):
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.world_seed = seed_
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.guided = false
func know(p, age):
	p.tech = app.sim.lore.order.filter(func(t): return app.sim.lore.nodes[t].age <= age)
	p.age = age
	p.target = ""
## A grown city on flat green land beside water.
func city(pop):
	var sim = app.sim
	var w = sim.world
	know(sim.p, 4)
	var spots = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].owner < 0 and w.tiles[i].river < 0 and w.tiles[i].bio in ["Grassland", "Forest"] and absf(w.tiles[i].p.y) < 0.7 and not sim.crowded(i) and not sim.unit_at(i) and not sim.beast_at(i) and not sim.post_at(i))
	spots.sort_custom(func(a, b): return level_land(w, a) > level_land(w, b))
	for spot in spots.slice(0, 30):
		sim.spawn(0, "Settler", spot)
		sim.found(sim.unit_at(spot))
		var c = sim.city_at(spot)
		if c == null: continue
		c.pop = pop
		c.people = float(pop)
		c.census = pop
		c.roving = false
		c.first_age = 0
		c.built += ["Library", "Market", "Granary"] + (Array(OS.get_environment("BUILT").split(",")) if OS.get_environment("BUILT") else [])
		c.land = w.patch(c.at, 2)
		sim.claim_land()
		# WORKS="Pasture,Mine,Quarry" lays those on the land about the city.
		var free = w.patch(c.at, 2).filter(func(j): return j != c.at and not w.tiles[j].water and w.tiles[j].river < 0 and w.tiles[j].kind != "Mountains")
		free.reverse()
		if OS.get_environment("WORKS"): for k in OS.get_environment("WORKS").split(","): if free: w.tiles[free.pop_back()].improvement = k
		sim.refresh_vision(sim.p)
		return c
	return null
func level_land(w, i): return w.patch(i, 1).filter(func(j): return w.tiles[j].kind == "Plains" and not w.tiles[j].water and w.tiles[j].river < 0).size() * 10 + w.patch(i, 2).filter(func(j): return w.tiles[j].water).size()
func run():
	if OS.get_environment("PART") == "borders":
		await frontier()
		return
	if OS.get_environment("PART") == "systems":
		await systems()
		return
	if OS.get_environment("PART") == "edges":
		await edges()
		return
	if OS.get_environment("PART") == "second":
		await second()
		return
	if OS.get_environment("PART") == "pass":
		await passing()
		return
	if OS.get_environment("PART") == "ui":
		await screens()
		return
	await begin()
	var sim = app.sim
	var c = city(int(OS.get_environment("POP")) if OS.get_environment("POP") else 12)
	check(c != null, "a city stands")
	app.g.cycle = false
	var ages = range(15)
	if OS.get_environment("AGES"): ages = Array(OS.get_environment("AGES").split(",")).map(func(t): return int(t))
	for a in ages:
		know(sim.p, a)
		sim.refresh_vision(sim.p)
		app.update_map(true)
		app.select(-1, false)
		app.hud.visible = false
		app.atlas.visible = false
		app.g.focus(c.at, true)
		app.g.distance = float(OS.get_environment("FAR")) if OS.get_environment("FAR") else 4.0
		app.g.range_now = app.g.distance
		if OS.get_environment("NIGHT"): app.g.night_override = float(OS.get_environment("NIGHT"))
		await settled_view(app.g)
		app.hud.visible = false
		app.atlas.visible = false
		await shot("age-%02d" % a, 20)
	quit(0)
func screens():
	await begin()
	var sim = app.sim
	var c = city(9)
	var w = sim.world
	know(sim.p, 6)
	c.job = "Temple"
	# A second people next door, and a crowd of units about the town.
	var far = w.patch(c.at, 5).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind == "Plains" and i not in w.patch(c.at, 4) and not sim.crowded(i))
	if far:
		sim.spawn(1, "Settler", far[0])
		sim.active = 1
		sim.found(sim.unit_at(far[0]))
		sim.active = 0
		var d = sim.city_at(far[0])
		if d:
			d.pop = 7
			d.land = w.patch(d.at, 2)
			d.owner = 1
	sim.spawn(0, "Spearmen", c.at)
	sim.spawn(0, "Settler", c.at)
	sim.spawn(0, "Archers", c.at)
	var ring = w.tiles[c.at].adj.filter(func(i): return not w.tiles[i].water)
	for n in ring.size(): sim.spawn(0, ["Hunter-gatherer", "Spearmen", "Merchant"][n % 3], ring[n])
	sim.claim_land()
	sim.refresh_vision(sim.p)
	app.update_map(true)
	app.g.focus(c.at, true)
	app.g.distance = 4.4
	app.g.range_now = 4.4
	await settled_view(app.g)
	app.select(-1, false)
	await shot("ui-1-units-and-borders", 20)
	app.g.distance = 9.0
	app.g.range_now = 9.0
	await settled_view(app.g)
	await shot("ui-2-borders-far", 20)
	app.g.distance = 4.0
	app.g.range_now = 4.0
	app.select(c.at)
	app.city_tab = "Population"
	app.rebuild()
	await settled_view(app.g)
	await shot("ui-3-population", 20)
	app.select(-1, false)
	know(sim.p, 7)
	sim.p.tech = sim.p.tech.filter(func(t): return t != sim.p.tech[-1] and t != sim.p.tech[-3])
	app.open("Knowledge")
	app.select_tech("Newspapers")
	await shot("ui-4-tree", 30)
	app.close()
	for part in ["Controls", "Taxes", "Saves"]:
		if part == "Saves":
			sim.save_game(app.Shelf.Saves.fresh(sim) if false else sim.Saves.fresh(sim), "Before the war with Rome")
			sim.save_game(sim.Saves.fresh(sim), "")
		app.open(part)
		await shot("ui-5-" + part.to_lower(), 20)
		app.close()
	quit(0)
func frontier():
	await begin()
	var sim = app.sim
	var c = city(8)
	var w = sim.world
	know(sim.p, 6)
	know(sim.players[1], 6)
	var far = w.patch(c.at, 5).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind in ["Plains", "Hills"] and i not in w.patch(c.at, 3) and not sim.crowded(i))
	far.sort_custom(func(a, b): return w.near(a, c.at) < w.near(b, c.at))
	sim.spawn(1, "Settler", far[0])
	sim.active = 1
	sim.found(sim.unit_at(far[0]))
	sim.active = 0
	var d = sim.city_at(far[0])
	d.owner = 1
	d.pop = 8
	d.land = w.patch(d.at, 2)
	for i in w.patch(c.at, 9): sim.p.seen[i] = 1
	sim.claim_land()
	sim.refresh_vision(sim.p)
	app.update_map(true)
	app.g.focus(w.tiles[c.at].adj.reduce(func(m, i): return i if w.near(i, d.at) < w.near(m, d.at) else m), true)
	for far_ in [5.5, 10.0]:
		app.g.distance = far_
		app.g.range_now = far_
		await settled_view(app.g)
		app.select(-1, false)
		await shot("frontier-%d" % int(far_), 20)
	quit(0)

## The pictures of the systems pass: settling lens, attack preview, broken works, repairs, taxes and traditions.
func systems():
	await begin()
	var sim = app.sim
	var c = city(9)
	var w = sim.world
	know(sim.p, 5)
	c.built += ["City walls", "Workshop", "Barracks"]
	c.armor = sim.armor_max(c)
	sim.p.stock.Gold = 400
	var open_ = w.patch(c.at, 2).filter(func(i): return i != c.at and not w.tiles[i].water and w.tiles[i].kind == "Plains" and not w.tiles[i].has("urban"))
	for n in mini(5, open_.size()): w.tiles[open_[n]].improvement = ["Farm", "Farm", "Quarry", "Farm", "Pasture"][n]
	var band = open_[-1]
	sim.spawn(0, "Settler", band)
	sim.refresh_vision(sim.p)
	for i in w.patch(c.at, 9): sim.p.seen[i] = true
	sim.claim_land()
	app.update_map(true)
	app.g.focus(band, true)
	var view = func(far):
		app.g.distance = far
		app.g.range_now = far
	view.call(8.5)
	await settled_view(app.g)
	app.focus_unit(sim.unit_at(band)) if app.has_method("focus_unit") else null
	view.call(8.5)
	app.rebuild()
	await shot("sys-1-settle", 40)
	# A foe's walled city.
	var foe = sim.players[1]
	c.owner = 1
	foe.age = 5
	sim.p.war.append(1)
	foe.war.append(0)
	sim.units.clear()
	sim.beasts.clear()
	var from = open_[0]
	for i in w.tiles[c.at].adj: if i in open_: from = i
	var u = sim.spawn(0, "Catapult", from)
	sim.spawn(0, "Spearmen", from)
	sim.spawn(0, "Archers", from)
	u.mp = 2
	sim.claim_land()
	sim.refresh_vision(sim.p)
	app.update_map(true)
	app.focus_unit(u)
	app.g.focus(from, true)
	view.call(4.2)
	await settled_view(app.g)
	for n in 90: await process_frame
	var e = InputEventMouseMotion.new()
	e.position = app.g.screen(c.at, 0.02)
	e.global_position = e.position
	root.push_input(e, true)
	await shot("sys-2-attack", 12)
	# Struck by disaster, then the orders to mend it.
	c.owner = 0
	sim.p.war.clear()
	sim.units.clear()
	for n in mini(4, open_.size()): sim.Instead.wreck(sim, open_[n])
	for k in ["City walls", "Library", "Workshop"]: sim.Instead.damage(sim, c, k)
	c.armor = 0
	sim.p.stock.Wood = 60
	sim.p.stock.Stone = 60
	sim.claim_land()
	sim.refresh_vision(sim.p)
	app.update_map(true)
	app.select(-1, false)
	app.g.focus(c.at, true)
	view.call(3.6)
	await settled_view(app.g)
	await shot("sys-3-broken", 20)
	app.select(c.at)
	app.city_tab = "Production"
	app.rebuild()
	await shot("sys-4-repair", 20)
	app.select(-1, false)
	know(sim.p, 8)
	app.open("Economy")
	await shot("sys-5-economy", 20)
	app.open("Culture")
	await shot("sys-6-traditions", 20)
	quit(0)

## What this pass changed: quests, faith, lines of units, city states, bananas and a natural wonder's one box.
func passing():
	await begin()
	var sim = app.sim
	var c = city(9)
	var w = sim.world
	know(sim.p, 7)
	sim.p.stock.Gold = 900
	c.built += ["City walls", "Barracks", "Stable", "Workshop"]
	c.wall = 2
	c.armor = sim.armor_max(c)
	var free = sim.posts.filter(func(q): return q.type == "Envoy" and q.has("city"))
	for q in free:
		for n in 150: sim.Clans.prosper(sim, q)
	sim.dbg_reveal() if sim.has_method("dbg_reveal") else app.dbg_reveal()
	sim.claim_land()
	sim.refresh_vision(sim.p)
	app.update_map(true)
	var view = func(at, far):
		app.g.focus(at, true)
		app.g.distance = far
		app.g.range_now = far
	sim.units = sim.units.filter(func(u): return u.owner != 0)
	app.select(-1, false)
	if OS.get_environment("ONLY") == "":
		view.call(free[0].at, 6.0)
		await settled_view(app.g)
		await shot("pass-1-city-state", 20)
	view.call(free[0].at, 3.0)
	await settled_view(app.g)
	await shot("pass-2-city-state-near", 20)
	var fruit = range(w.tiles.size()).filter(func(i): return w.tiles[i].res == "Bananas")
	print("bananas ", fruit.size())
	if fruit:
		view.call(fruit[0], 2.6)
		await settled_view(app.g)
		await shot("pass-3-bananas", 20)
	var netted = range(w.tiles.size()).filter(func(i): return w.tiles[i].res == "Fish" and not w.tiles[i].water)
	print("river fish ", netted.size())
	if netted:
		w.tiles[netted[0]].improvement = "Fishing boats"
		app.update_map(true)
		app.focus_unit(null) if false else app.select(-1, false)
		print("wet ", w.patch(netted[0], 3).filter(func(i): return w.tiles[i].res and not w.tiles[i].water).map(func(i): return [i, w.tiles[i].res, w.tiles[i].get("navigable", false), w.tiles[i].river, w.tiles[i].kind]))
		print("size ", app.scape.width() if app.get("scape") else app.g.scape.width(), app.g.river_lines(netted[0], {netted[0]: true})[0][18].slice(1, 3))
		view.call(netted[0], 1.6)
		await settled_view(app.g)
		await shot("pass-8-river-fish", 20)
		if OS.get_environment("ONLY") == "river":
			quit(0)
			return
	var sight = range(w.tiles.size()).filter(func(i): return w.tiles[i].has("natural_id") and w.tiles[i].natural_id != 0)
	if sight:
		view.call(sight[0], 4.5)
		await settled_view(app.g)
		app.atlas.hovered = sight[0]
		var e = InputEventMouseMotion.new()
		e.position = app.g.screen(sight[0], 0.0)
		e.global_position = e.position
		root.push_input(e, true)
		await shot("pass-4-natural-wonder", 12)
	view.call(c.at, 4.0)
	app.select(c.at)
	app.city_tab = "Production"
	app.rebuild()
	await settled_view(app.g)
	await shot("pass-5-production", 20)
	app.select(-1, false)
	c.holy = 0
	c.faith[0] = 9
	sim.p.faith = sim.p.faith if sim.p.faith else "Sun"
	app.open("Legends")
	await shot("pass-6-great-people", 20)
	app.close()
	app.open("Religion")
	await shot("pass-7-religion", 20)
	app.faith_tab = 1
	app.rebuild()
	await shot("pass-9-relics", 20)
	app.close()
	for part in ["Government", "Diplomacy"]:
		app.open(part)
		await shot("pass-m-" + part.to_lower(), 20)
		app.close()
	app.select(c.at)
	app.city_tab = "Population"
	app.rebuild()
	await shot("pass-m-population", 20)
	quit(0)

## The second round: borders, taxes, prices, routes, groups, quests in order, the settling lens and the government window.
func second():
	await begin()
	var sim = app.sim
	var c = city(12)
	var w = sim.world
	know(sim.p, 7)
	sim.p.stock.Gold = 900
	for k in ["Barracks", "Workshop", "City walls"]: if k not in c.built: c.built.append(k)
	c.stock = {"Wood": 30, "Stone": 24, "Copper": 9, "Iron": 9, "Horses": 6, "Tin": 6}
	for i in w.patch(c.at, 14): sim.p.seen[i] = true
	sim.units = sim.units.filter(func(u): return u.owner != 0)
	var view = func(at, far):
		app.g.focus(at, true)
		app.g.distance = far
		app.g.range_now = far
	var land = w.patch(c.at, 6).filter(func(i): return w.tiles[i].kind == "Plains" and not w.tiles[i].water and w.near(i, c.at) > 3.5 and sim.settle_why(i, 0) == "")
	var band = sim.spawn(0, "Settler", land[0] if land else c.at)
	sim.claim_land()
	sim.refresh_vision(sim.p)
	app.update_map(true)
	app.focus_unit(band)
	view.call(band.at, 7.5)
	await settled_view(app.g)
	await shot("two-1-settler", 20)
	if OS.get_environment("ONLY") == "route":
		var foe = sim.players[1]
		know(foe, 7)
		var there = land.filter(func(i): return w.near(i, c.at) > 3.9 and not sim.crowded(i))[0]
		sim.units.erase(band)
		sim.active = 1
		sim.p = foe
		sim.found(sim.spawn(1, "Settler", there))
		sim.active = 0
		sim.p = sim.players[0]
		var d = sim.city_at(there)
		d.pop = 9
		d.stock = {"Coal": 14, "Wood": 1, "Stone": 1, "Iron": 26, "Horses": 15}
		var u = sim.spawn(0, "Merchant", c.at)
		u.mp = 2
		sim.refresh_vision(sim.p)
		print("route: ", sim.Trade.establish(sim, u, there))
		if u.has("trade"): sim.Trade.arrive(sim, sim.p, u, c, sim.Trade.stop(sim, there))
		sim.claim_land()
		app.update_map(true)
		view.call(c.at, 6.0)
		app.select(c.at)
		app.city_tab = "Trade"
		app.rebuild()
		await settled_view(app.g)
		await shot("two-7-route", 20)
		quit(0)
		return
	# Groups of each size, and one lone unit.
	sim.units.erase(band)
	var ring = w.tiles[c.at].adj.filter(func(i): return w.tiles[i].kind == "Plains" and not w.tiles[i].water)
	var men = []
	for n in mini(4, ring.size()):
		var u = sim.spawn(0, ["Archers", "Knights", "Swordsmen", "Swordsmen"][n], ring[n])
		u.force = [2, 3, 1, 1][n]
		u.mp = 2
		men.append(u)
	var chief = sim.spawn(0, "Swordsmen", c.at)
	chief.force = 4
	sim.refresh_vision(sim.p)
	app.update_map(true)
	app.focus_unit(men[2])
	view.call(c.at, 3.6)
	await settled_view(app.g)
	await shot("two-2-groups", 20)
	app.select(c.at)
	app.city_tab = "Production"
	app.paying = true
	for n in 2: if sim.buy_check(c, "Halberdiers") == "": sim.buy(c, "Halberdiers")
	sim.Siege.sort_out(sim)
	app.rebuild()
	await shot("two-3-prices", 20)
	app.paying = false
	app.select(-1, false)
	know(sim.p, 9)
	sim.p.home_tax = 0.17
	sim.p.duty = 0.22
	sim.p.duties_last = 14
	app.open("Economy")
	await shot("two-4-taxes", 20)
	app.close()
	know(sim.p, 7)
	sim.p.tech = sim.p.tech.filter(func(t): return sim.lore.nodes[t].age < 6)
	sim.p.age = 6
	sim.Greats.choose(sim, sim.p, "deeds", "Muhammad")
	app.open("Legends")
	await shot("two-5-quests", 20)
	app.close()
	know(sim.p, 9)
	sim.p.gov = "Republic"
	app.open("Government")
	await shot("two-6-government", 20)
	quit(0)

## Borders close up where the land is hardest on them: two peoples meeting, a mountain, a river and a coast.
func edges():
	await begin()
	var sim = app.sim
	var c = city(8)
	var w = sim.world
	know(sim.p, 6)
	know(sim.players[1], 6)
	var far = w.patch(c.at, 5).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind in ["Plains", "Hills"] and i not in w.patch(c.at, 3) and not sim.crowded(i))
	far.sort_custom(func(a, b): return w.near(a, c.at) < w.near(b, c.at))
	sim.spawn(1, "Settler", far[0])
	sim.active = 1
	sim.found(sim.unit_at(far[0]))
	sim.active = 0
	var d = sim.city_at(far[0])
	d.owner = 1
	d.pop = 8
	d.land = w.patch(d.at, 2)
	# Towns whose land ends on a mountain and across a river.
	var spots = {}
	for i in w.tiles.size():
		if spots.size() == 2: break
		if w.tiles[i].water or w.tiles[i].kind != "Plains" or w.near(i, c.at) < 11.0 or spots.values().any(func(s): return w.near(s[0], i) < 8.0): continue
		var rim = w.patch(i, 2).filter(func(j): return j not in w.patch(i, 1))
		var peaks = rim.filter(func(j): return w.tiles[j].kind == "Mountains" and not w.tiles[j].has("natural_id") and w.patch(j, 2).all(func(q): return not w.tiles[q].water))
		var wet = rim.filter(func(j): return w.tiles[j].river >= 0 and not w.tiles[j].water)
		var kind = "mountain" if peaks.size() >= 2 and not spots.has("mountain") else ("river" if wet.size() >= 2 and not spots.has("river") else "")
		if kind == "" or sim.settle_why(i, 0) != "": continue
		spots[kind] = [i, (peaks if kind == "mountain" else wet)[0]]
	for k in spots:
		sim.found(sim.spawn(0, "Settler", spots[k][0]))
		var town = sim.city_at(spots[k][0])
		if town: town.land = w.patch(town.at, 2)
		for i in w.patch(spots[k][0], 8): sim.p.seen[i] = 1
	for i in w.patch(c.at, 9): sim.p.seen[i] = 1
	sim.claim_land()
	sim.refresh_vision(sim.p)
	app.update_map(true)
	spots["meet"] = [c.at, w.tiles[c.at].adj.reduce(func(m, i): return i if w.near(i, d.at) < w.near(m, d.at) else m)]
	var shore = w.patch(c.at, 2).filter(func(i): return w.tiles[i].form == "Coast" and not w.tiles[i].water)
	if shore: spots["coast"] = [c.at, shore[-1]]
	sim.units = sim.units.filter(func(u): return u.owner != 0)
	app.actor = null
	app.rebuild()
	for k in spots:
		app.g.focus(spots[k][1], true)
		app.g.distance = 3.6
		app.g.range_now = 3.6
		await settled_view(app.g)
		app.select(-1, false)
		await shot("edge-" + k, 20)
	var band = sim.spawn(0, "Settler", w.tiles[c.at].adj.filter(func(i): return not w.tiles[i].water)[0])
	# Looking where there is open ground beside the towns.
	var open_ = w.patch(c.at, 6).filter(func(i): return sim.settle_why(i, 0) == "")
	open_.sort_custom(func(m, n): return w.patch(m, 3).filter(func(i): return sim.settle_why(i, 0) == "").size() > w.patch(n, 3).filter(func(i): return sim.settle_why(i, 0) == "").size())
	var spot = open_[0]
	app.g.focus(spot, true)
	app.g.distance = 8.0
	app.g.range_now = 8.0
	app.g.lens = 2
	app.update_map(true)
	await settled_view(app.g)
	await shot("lens-climate", 20)
	app.g.lens = 0
	app.update_map(true)
	app.focus_unit(band)
	app.g.focus(spot, true)
	app.g.distance = 8.0
	app.g.range_now = 8.0
	await settled_view(app.g)
	await shot("lens-settling", 20)
	quit(0)
