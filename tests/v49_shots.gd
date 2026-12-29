extends SceneTree
## Stills of what 0.49 changed. SHOTS picks some of the scenes below; without it all are taken.
## OUT=/tmp/shots SHOTS=label xvfb-run -a godot --path . --fixed-fps 60 --script tests/v49_shots.gd
var app
var sim
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var want = OS.get_environment("SHOTS").split(",") if OS.get_environment("SHOTS") else []
func _initialize():
	call_deferred("run")
	create_timer(6000.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
# Waiting frames are not drawn. This needs --fixed-fps, and has to go if a scene comes to depend on GPU particles.
func rest(n):
	RenderingServer.render_loop_enabled = false
	for k in n: await process_frame
	RenderingServer.render_loop_enabled = true
func shot(name, n = 30):
	await rest(n)
	for k in 4: await process_frame
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.9)
	print("SHOT ", name)
func on(k): return want.is_empty() or k in want
func start(tech = 30, age = 4):
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.launch()
	RenderingServer.render_loop_enabled = false
	for n in 3000:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	sim = app.sim
	app.dbg_rich()
	sim.p.tech = sim.lore.order.slice(0, tech)
	sim.p.age = age
	if sim.towns(0).is_empty(): sim.found(sim.units.filter(func(u): return u.owner == 0)[0])
	app.dbg_meet()
	sim.refresh_vision(sim.p)
	app.update_map(true)
## The land with the fewest mountains and least forest round it, so that nothing stands before the camera.
func open_ground():
	var T = sim.world.tiles
	var best = -1
	var least = 999
	for i in T.size():
		if T[i].kind != "Plains" or T[i].bio in ["Forest", "Jungle", "Taiga", "Tundra"] or T[i].res or sim.city_at(i) or T[i].river >= 0 or absf(T[i].p.y) > 0.6: continue
		var bad = 0
		for j in sim.world.patch(i, 3): bad += 9 if T[j].kind in ["Mountains", "Volcano"] else int(T[j].water or T[j].bio in ["Forest", "Jungle", "Taiga"])
		if bad < least:
			least = bad
			best = i
	return best
func run():
	await start()
	var p = sim.p
	var town = sim.towns(0)[0]
	town.pop = 6
	if on("label"):
		town.built.append("City walls")
		town.hp = 40
		sim.enqueue("Spearmen", town)
		app.select(town.at)
		for k in ["Production", "Population", "Trade"]:
			app.city_tab = k
			app.rebuild()
			await shot("label_" + k, 40)
		app.select(-1)
	# The tiles a city may take over from its neighbour.
	if on("swap"):
		var spot = -1
		for i in sim.world.patch(town.at, 4): if spot < 0 and sim.world.near(town.at, i) > 2.6 and sim.settle_why(i, 0) == "": spot = i
		var u = sim.spawn(0, "Settler", spot)
		u.mp = 2
		print("second town: ", sim.found(u))
		var other = sim.towns(0).filter(func(c): return c != town)[0]
		other.pop = 9
		for c in [town, other]: for i in sim.world.patch(c.at, 2): if sim.world.tiles[i].owner < 0 and sim.world.tiles[i].adj.any(func(j): return j in sim.land_of(c)): sim.annex(c, i)
		app.g.rebuild()
		app.city_tab = "Production"
		app.select(town.at)
		app.rebuild()
		print("may take ", app.atlas.swap_marks)
		app.g.focus(town.at, true)
		app.g.distance = 6.0
		await shot("swap", 60)
		app.select(-1)
	# A disaster standing on the map for its turn, and what it leaves the turn after.
	for kind in sim.hazards.HARM:
		if want.is_empty() or "peril_" + kind not in want: continue
		var best = town.at
		for i in sim.world.patch(town.at, 7):
			if i != town.at and not sim.world.tiles[i].water and sim.hazards.risk(sim.world, i).has(kind): best = i
		if best == town.at and kind != "Plague":
			for i in sim.world.tiles.size():
				if sim.hazards.risk(sim.world, i).has(kind) and not sim.world.tiles[i].has("natural_id") and absf(sim.world.tiles[i].p.y) < 0.8: best = i
		for i in sim.world.patch(best, 8):
			p.seen[i] = true
			p.vision[i] = true
		var rng = RandomNumberGenerator.new()
		rng.seed = 3
		sim.hazards.strike(sim, kind, sim.hazards.nearest(sim, best), best, 1, rng)
		app.g.focus(best, true)
		app.g.distance = 6.0
		app.g.fixed_hour = 0.7
		app.staged = sim.hazards.recent.back()
		app.scene("disaster", app.stage_spot(app.staged), kind, app.staged.msg, "sting", kind)
		await shot("strike_" + kind, 260)
		app.end_cinematic()
		app.g.calamity.clear()
		app.update_map(true)
		app.g.rebuild()
		await shot("stands_" + kind, 240)
		sim.turn += 1
		sim.options.disasters = 0
		sim.hazards.play_round(sim)
		app.g.rebuild()
		await shot("after_" + kind, 200)
	for what in ["meet", "war"]:
		if not on(what): continue
		app.close()
		app.play_scenes([[what, 1, "", "", "", ""]])
		if what == "war": await shot(what + "_banners", 150)
		RenderingServer.render_loop_enabled = false
		for n in 6000:
			await process_frame
			if not app.cine or app.cine_t > 9.0: break
		RenderingServer.render_loop_enabled = true
		await shot(what + "_ruler", 1)
		app.end_cinematic()
	if on("tree"):
		app.open("Knowledge")
		app.queue_tech("Astronomy")
		app.open("Knowledge")
		app.find_tech("Paper")
		await shot("tree")
		app.fit_tree()
		await shot("tree_all")
		app.close()
		app.rebuild()
		await shot("tree_box")
	# What a technology's discovery looks like: on the tree, in the list, in the box, and when it is made.
	if on("colony"):
		p.tech.append_array(["Sailing", "Celestial Navigation", "Compass"].filter(func(k): return k not in p.tech))
		for i in sim.world.tiles.size(): if sim.world.near(i, p.home) < 22.0: p.seen[i] = true
		var home = sim.capital(0)
		home.pop = 6
		var far = -1
		for i in p.seen:
			if sim.site_why(i, "Colonist", 0) or far >= 0: continue
			var way = sim.lane_path(home, {"at": i})
			if way.size() > 1 and sim.Trade.span(sim, way) <= sim.Trade.reach(sim, p): far = i
		var band = sim.spawn(0, "Colonist", far)
		app.update_map(true)
		app.focus_unit(band)
		app.g.focus(far, true)
		app.g.distance = 7.0
		app.g.range_now = 7.0
		await shot("colony_unit", 90)
		app.g.distance = 3.4
		app.g.range_now = 3.4
		await shot("colony_band", 90)
		sim.units.erase(band)
		var walker = sim.spawn(0, "Settler", far)
		app.update_map(true)
		app.focus_unit(walker)
		app.g.focus(far, true)
		app.g.distance = 9.0
		app.g.range_now = 9.0
		await shot("colony_settler", 90)
		sim.units.erase(walker)
		sim.found(sim.spawn(0, "Colonist", far))
		sim.Trade.establish(sim, sim.spawn(0, "Merchant", home.at), far)
		sim.turn += 3
		app.actor = null
		app.update_map(true)
		app.focus_city(sim.city_at(far))
		await shot("colony_city", 90)
	if on("wet"):
		var seen_ = {}
		for i in sim.world.tiles.size():
			var t = sim.world.tiles[i]
			if t.water or t.kind == "Lake": continue
			var name_ = t.bio + " " + t.kind + " " + t.form
			if t.bio in ["Marsh", "Swamp", "Mangroves", "Wetland", "Bog", "Peatland"] and (not seen_.has(t.bio) or t.adj.filter(func(a): return sim.world.tiles[a].bio in ["Marsh", "Swamp", "Bog"]).size() > sim.world.tiles[seen_[t.bio]].adj.filter(func(a): return sim.world.tiles[a].bio in ["Marsh", "Swamp", "Bog"]).size()): seen_[t.bio] = i
		print("WET ", seen_, " forms ", seen_.values().map(func(i): return [sim.world.tiles[i].kind, sim.world.tiles[i].form]))
		for i in sim.world.tiles.size(): if seen_.values().any(func(j): return sim.world.near(i, j) < 7.0): p.seen[i] = true
		for i in p.seen: p.vision[i] = true
		app.actor = null
		app.select(-1, false)
		print("WET near ", sim.world.tiles[seen_.get("Marsh", 0)].adj.map(func(i): return [i, sim.world.tiles[i].bio, sim.world.tiles[i].kind, sim.world.tiles[i].get("natural_id", 0), sim.world.tiles[i].get("islet", false)]))
		for k in seen_:
			if OS.has_environment("ONLY") and OS.get_environment("ONLY") != k: continue
			for l in [0, 11]:
				app.g.lens = l
				app.update_map(true)
				app.g.focus(seen_[k], true)
				for far in ([3.0, 7.0] if l == 0 else [7.0]):
					app.g.distance = far
					app.g.range_now = far
					await shot("wet_%s_%d_%d" % [k, l, far], 70)
	if on("lens"):
		var seat = sim.towns(p.id)[0]
		for i in sim.world.patch(seat.at, 9): p.seen[i] = 1
		for k in [0, 2, 0]:
			app.g.lens = k
			app.update_map(true)
			app.g.focus(seat.at, true)
			app.g.distance = 11.0
			app.g.range_now = 11.0
			await shot("lens_%d" % k, 90)
	if on("sparks"):
		var early = sim.lore.order.filter(func(k): return sim.lore.nodes[k].age < 2)
		p.tech = early.filter(func(k): return k not in ["Domestication", "Animism"])
		p.age = 1
		p.found = {}
		p.progress = {}
		p.contact = {"Animism": 3.6}
		p.target = "Animism"
		sim.players[1].tech = early.duplicate()
		var away = sim.towns(p.id)[0].duplicate(true)
		away.merge({"at": sim.world.starts[1], "owner": 1, "name": "Away"}, true)
		sim.cities.append(away)
		sim.sign_accord(p, sim.players[1], "Open borders")
		sim.sign_accord(p, sim.players[1], "Embassy")
		app.open("Knowledge")
		app.select_tech("Animism")
		await shot("sparks_flow")
		for l in app.find_children("*", "Label", true, false): if l.text.begins_with("Transmission"): print("TIP ", l.tooltip_text)
		sim.cities.erase(away)
		p.target = "Domestication"
		app.sim.lore.begin(sim, p, "Domestication")
		p.study.Domestication = 6.0
		sim.Sparks.make(sim, p, "Construction", "trade", sim.Sparks.VIA.trade % sim.label(1))
		sim.sparked.clear()
		for row in [["Animism", "sparks_tree"], ["Construction", "sparks_made"], ["Agriculture", "sparks_zero"]]:
			app.open("Knowledge")
			app.select_tech(row[0])
			await shot(row[1])
		app.close()
		app.rebuild()
		sim.Sparks.make(sim, p, "Animism")
		app.rebuild()
		await shot("sparks_box", 90)
		app.study_open = true
		app.rebuild()
		await shot("sparks_list")
	if on("gov"):
		p.gov = "Oligarchy"
		app.open("Government")
		await shot("gov")
		app.close()
	if on("realms"):
		# Every people, city states and clans in sight, with coins and badges close together.
		for i in sim.world.tiles.size(): sim.see(p, i, 0)
		sim.p.vision = {}
		for i in sim.world.tiles.size(): sim.p.vision[i] = true
		for c in sim.cities: c.pop = 8
		app.sim.claim_land()
		app.update_map(true)
		app.rebuild()
		for k in 2:
			var c = [town, sim.cities.filter(func(q): return q.owner == 1)[0]][k] if sim.cities.any(func(q): return q.owner == 1) else town
			app.g.focus(c.at, true)
			app.g.range_now = 7.0
			app.g.distance = 7.0
			await shot("realm_%d" % k, 60)
		for q in sim.posts:
			if q.type != "Envoy": continue
			app.g.focus(q.at, true)
			await shot("state", 60)
			break
		for b in sim.beasts:
			if not b.has("tribe"): continue
			app.g.focus(b.at, true)
			await shot("camp", 60)
			break
	if on("fight"):
		var spot = sim.world.tiles[town.at].adj.filter(func(j): return not sim.world.tiles[j].water and sim.unit_at(j) == null)
		var mine = sim.spawn(0, "Swordsmen", spot[0])
		var other = sim.spawn(1, "Spearmen", spot[1])
		mine.at = spot[0]
		other.at = spot[1]
		other.hp = 80
		mine.hp = 90
		other.fortified = true
		p.war.append(1)
		sim.players[1].war.append(0)
		sim.refresh_vision(p)
		app.update_map(true)
		app.g.focus(other.at, true)
		app.select(mine.at)
		await rest(40)
		root.warp_mouse(app.g.screen(other.at, 0.1))
		await shot("fight", 40)
		app.select(-1)
	if on("roads"):
		# One spoke of each kind of road, out from the town.
		var kinds = ["Path", "Stone road", "Road", "Highway", "Railroad"]
		var n = 0
		for a in sim.world.tiles[town.at].adj:
			if sim.world.tiles[a].water or n > 4: continue
			var at = a
			var from = town.at
			for k in 3:
				sim.world.tiles[at].road = kinds[n]
				var on_ = sim.world.tiles[at].adj.filter(func(j): return not sim.world.tiles[j].water and j != from and sim.world.tiles[j].get("road", "") == "" and j not in sim.world.tiles[from].adj)
				if on_.is_empty(): break
				from = at
				at = on_[0]
			n += 1
		for i in sim.world.patch(town.at, 5): sim.see(p, i, 0)
		app.update_map(true)
		app.g.focus(town.at, true)
		app.g.distance = 5.0
		app.g.range_now = 5.0
		await shot("roads", 90)
		var far = sim.world.tiles.find(sim.world.tiles.filter(func(t): return t.get("road", "") == "Highway")[0])
		app.g.focus(far, true)
		app.g.distance = 2.6
		await shot("roads_near", 90)
	if on("far"):
		for d in [7.0, 10.0, 14.0]:
			app.g.focus(town.at, true)
			app.g.distance = d
			app.g.range_now = d
			await shot("far_%d" % int(d), 60)
	# The three maps beyond the planet, with a people well under way on each.
	for map in ["solar", "home", "galaxy", "web"]:
		if not on(map): continue
		app.dbg_space()
		var R = sim.Realms
		var hub = sim.system.home_body()
		var rival = sim.players[1]
		for f in [p, rival]:
			f.tech = sim.lore.order.duplicate()
			for k in p.projects: if k not in f.projects: f.projects.append(k)
		var seats = {"planetary": [hub, "Moon", sim.system.bodies[3].name], "stellar": [sim.galaxy.systems[sim.galaxy.home].name], "galactic": ["Home galaxy"]}
		for s in sim.galaxy.systems: if seats.stellar.size() < 6 and s.name not in seats.stellar and s.kind == "Star" and s.pos.distance_to(sim.galaxy.systems[sim.galaxy.home].pos) < 16000.0: seats.stellar.append(s.name)
		for g in sim.cosmos.galaxies: if seats.galactic.size() < 7 and g.name not in seats.galactic: seats.galactic.append(g.name)
		for scale in seats: for j in seats[scale].size():
			var k = seats[scale][j]
			var f = rival if j == 3 or j > 4 else p
			match scale:
				"planetary": p.space.probed[k] = true
				"stellar":
					p.stars.probed[k] = true
					if j: f.stars.colonies[k] = 1
				_:
					if not p.stars.has("charted"): p.stars.charted = {}
					p.stars.charted[k] = 1
					if j: sim.Armada.galaxies(f)[k] = 1
			R.stations(f)[k] = 1
			R.state(f).built[k] = {"planetary": ["Orbital shipyard", "Orbital habitat", "Solar collector", "Fleet academy"], "stellar": ["Relay", "Stellar shipyard", "Star exchange"], "galactic": ["Filament gate", "Galactic shipyard", "Beacon"]}[scale]
			for u in [["Orbital fleet", "Merchant"], ["Warp frigate", "Lance cruiser"], ["Rift scout", "World ship"]][sim.Armada.ORDER.find(scale)]: R.raise(sim, f, {"kind": u, "place": k, "since": 1, "due": 1, "scale": scale})
		if map in ["solar", "home"]: app.open_solar()
		elif map == "galaxy": app.open_galaxy()
		else: app.open_cosmos()
		if map == "home": app.orrery.distance = app.orrery.size_of(hub) * 7.0
		await shot(map, 80)
		if map == "home":
			sim.turn += 1
			await shot("home2", 80)
		if map == "web":
			app.webmap.distance = 60.0
			await shot("web_near", 80)
			app.webmap.drag(Vector2(400, 160))
			await shot("web_side", 80)
	if on("bank"):
		p.tech = sim.lore.order.slice(0, 95)
		p.age = 9
		town.built.append_array(["Bank", "Market"])
		p.bank = 300
		sim.gain(p, "Gold", 400)
		sim.Economy.Bank.borrow(sim, p, 60)
		app.select(town.at)
		app.city_tab = "Trade"
		app.rebuild()
		await shot("bank_city", 40)
		app.open("Economy")
		await shot("bank_window", 40)
		app.close()
	if on("empire"):
		p.tech = sim.lore.order.slice(0, 100)
		p.age = 9
		town.overseas = 0
		sim.Taxes.set_colony_rate(p, 0.24)
		sim.Taxes.set_colony_duty(p, 0.3)
		p.policies = ["Mercantilism"]
		app.open("Economy")
		await shot("empire_taxes", 40)
		app.close()
		app.open("Government")
		await shot("empire_laws", 40)
		app.close()
	if on("title"):
		app.show_title()
		await shot("title", 90)
		app.launch()
	# The same walled town and its fort in each era, with an airport beside it.
	if on("eras") or on("eras_late"):
		town.pop = 9
		town.built.append_array(["City walls", "Market", "Bank", "National bank"])
		for i in sim.territory(town): sim.world.tiles[i].improvement = ""
		var dry = sim.world.tiles[town.at].adj.filter(func(i): return not sim.world.tiles[i].water and sim.world.tiles[i].kind in ["Plains", "Hills"])
		dry.sort_custom(func(a, b): return sim.world.tiles[a].adj.filter(func(i): return sim.world.tiles[i].kind == "Mountains").size() < sim.world.tiles[b].adj.filter(func(i): return sim.world.tiles[i].kind == "Mountains").size())
		var plain = open_ground()
		for n in ([0, 1, 2] if on("eras") else [3, 4]):
			p.age = [1, 4, 7, 10, 13][n]
			town.wall = n
			sim.world.tiles[dry[0]].improvement = "Fort"
			if n > 2: sim.world.tiles[dry[1]].improvement = "Airport"
			if n > 2: sim.world.tiles[dry[-1]].improvement = "Oil plant" if n == 3 else ""
			app.update_map(true)
			app.g.focus(town.at, true)
			app.g.distance = 2.3
			app.g.range_now = 2.3
			app.g.fixed_hour = 0.42
			await shot("era_%d" % n, 60)
			# Close views on open ground, clear of the mountains round the capital.
			sim.world.tiles[plain].improvement = "Airport" if n == 4 else "Fort"
			sim.world.tiles[plain].owner = 0
			for at in sim.world.patch(plain, 4): p.seen[at] = true
			app.update_map(true)
			app.g.focus(plain, true)
			app.g.distance = 1.5
			app.g.range_now = 1.5
			await shot("era_%d_near" % n, 60)
	if on("reach"):
		var spot = open_ground()
		var u = sim.spawn(0, "Swordsmen", spot)
		u.mp = 2
		for at in sim.world.patch(spot, 6): p.seen[at] = true
		sim.refresh_vision(p)
		app.update_map(true)
		app.focus_unit(u)
		app.g.distance = 3.0
		app.g.range_now = 3.0
		app.update_map(true)
		app.g.ribbons.select(sim.world.tiles[spot].adj[0])
		await shot("reach", 60)
	if on("stocks"):
		p.tech = sim.lore.order.slice(0, 110)
		p.age = 10
		town.built.append_array(["Bank", "Market", "Harbor", "Stock exchange", "Factory", "Foundry", "Train station"])
		var other = sim.towns(1)[0] if sim.towns(1) else null
		if other: other.built.append_array(["Bank", "Harbor", "Stock exchange", "Factory"])
		sim.players[1].tech = p.tech.duplicate()
		sim.gain(p, "Gold", 900)
		var rng = RandomNumberGenerator.new()
		rng.seed = 4
		for n in 14: sim.Stocks.round_(sim, rng)
		for k in sim.Stocks.board(sim).keys().slice(0, 2): sim.Stocks.trade(sim, p, k, 10)
		for n in 6: sim.Stocks.round_(sim, rng)
		app.open("Stock market")
		await shot("stocks", 40)
		app.open("Economy")
		await shot("stocks_economy", 40)
		app.close()
	if on("players"):
		app.unpicked = false
		app.open("Setup")
		app.setup_tab = 1
		app.set_count(8)
		await shot("players8")
		app.set_count(4)
		app.tint_seat(1)
		await shot("players")
	print("DONE")
	quit()
