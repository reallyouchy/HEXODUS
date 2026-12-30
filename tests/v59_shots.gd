extends "res://tests/food_names_shots.gd"
## Pictures of what 0.59 changed. OUT is the folder, ONLY a few letters of the names wanted.
func want(n): return OS.get_environment("ONLY") == "" or n in OS.get_environment("ONLY").split(",")
func fresh():
	app.g.sync(true) if app.g.has_method("sync") else app.rebuild()
	app.update_map(true)
	for n in 10: await process_frame
## Waits until a tile and those round it have been planted.
func grown(i):
	for n in 2500:
		await process_frame
		if ([i] + app.sim.world.tiles[i].adj).all(func(j): return app.g.scatter.has(j) or not app.g.laid(j)): break
	for n in 60: await process_frame
	print("grown ", app.g.scatter.has(i), " laid ", app.g.laid(i))
func run():
	RenderingServer.render_loop_enabled = false
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.landscape_quality = 1
	app.g.set_quality(1)
	if want("setup"):
		app.unpicked = true
		app.open("Setup")
		for n in 40: await process_frame
		await snap("setup")
	app.unpicked = false
	app.open("Setup")
	app.world_seed = 78
	app.launch()
	await ready_()
	app.close()
	var sim = app.sim
	var w = sim.world
	var home = app.actor.at
	if want("fog"):
		await look(home, 5.5)
		await snap("fog")
	sim.beasts.clear()
	for i in w.tiles.size(): sim.p.seen[i] = true
	var free = range(w.tiles.size()).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind in ["Plains", "Flat", "Hills"] and not w.tiles[i].get("navigable", false) and w.tiles[i].river < 0)
	free.sort_custom(func(a, b): return w.tiles[a].p.dot(w.tiles[home].p) > w.tiles[b].p.dot(w.tiles[home].p))
	print("kinds ", w.tiles[home].kind, " ", free.size())
	if want("stones"):
		var bare = free.filter(func(i): return w.tiles[i].feature == "" if "feature" in w.tiles[i] else true)
		var mid = -1
		for i in bare:
			var near = w.tiles[i].adj.filter(func(j): return j in bare)
			if near.size() >= 3 and i != home:
				mid = i
				var ks = ["Standing stone", "Stone circle", "Stone alignment", "Earth tomb"]
				for j in 4:
					if j == 1: w.tiles[([i] + near)[j]].oasis = true
					var t = w.tiles[([i] + near)[j]]
					if j == 3: t.bio = "Grassland"
					t.improvement = ks[j]
					t.res = ""
				break
		await fresh()
		await look(mid, 2.3)
		await grown(mid)
		await snap("stones")
		var tomb = range(w.tiles.size()).filter(func(i): return w.tiles[i].improvement == "Earth tomb")[0]
		app.actor = null
		await look(tomb, 1.6)
		await grown(tomb)
		await snap("stones_tomb")
	if want("town"):
		for k in sim.lore.order: if sim.lore.nodes[k].age <= 6 and not sim.has(k): sim.p.tech.append(k)
		var hilly = -1
		for i in [home] + w.tiles[home].adj: if w.tiles[i].kind == "Hills": hilly = i
		print("hilly ", hilly)
		app.actor = sim.troops(0)[0]
		app.found()
		await process_frame
		var c = sim.towns(0)[0]
		c.erase("camp")
		c.roving = false
		c.pop = 9
		for k in ["Library", "Monument", "Temple", "Market", "Granary", "Workshop", "Amphitheater", "Barracks", "University", "Baths"]: if sim.BUILD.has(k): c.built.append(k)
		app.actor = null
		await fresh()
		await look(c.at, 2.0)
		await grown(c.at)
		await snap("town")
	if want("canoe"):
		var sea = range(w.tiles.size()).filter(func(i): return w.tiles[i].water and w.tiles[i].adj.any(func(j): return not w.tiles[j].water))
		sea.sort_custom(func(a, b): return w.tiles[a].p.dot(w.tiles[home].p) > w.tiles[b].p.dot(w.tiles[home].p))
		if not sim.has("Seafaring"): sim.p.tech.append("Seafaring")
		sim.units[0].at = sea[0]
		sim.refresh_vision(sim.p)
		await fresh()
		await look(sea[0], 1.6)
		await grown(sea[0])
		await snap("canoe")
		for j in sim.CIVS.size(): if sim.CIVS[j][6] == "Kamehameha": sim.p.civ = j
		app.g.troops.refresh()
		await look(sea[0], 1.6)
		await snap("canoe_double")
		sim.units[0].at = home
	if want("fish"):
		var run_ = range(w.tiles.size()).filter(func(i): return w.tiles[i].get("navigable", false) and not w.tiles[i].water)
		print("navigable ", run_.size(), " with fish ", run_.filter(func(i): return w.tiles[i].res == "Fish").size(), " sea fish ", w.tiles.filter(func(t): return t.water and t.res == "Fish").size())
		run_.sort_custom(func(a, b): return w.tiles[a].p.dot(w.tiles[home].p) > w.tiles[b].p.dot(w.tiles[home].p))
		w.tiles[run_[0]].res = "Fish"
		if not sim.has("Fishing"): sim.p.tech.append("Fishing")
		await fresh()
		sim.units[0].at = w.tiles[run_[0]].adj.filter(func(j): return not w.waterway(j))[0]
		sim.refresh_vision(sim.p)
		await fresh()
		await look(run_[0], 1.6)
		app.g.scape.refresh()
		await grown(run_[0])
		for n in 200:
			app.g.scape.refresh()
			await process_frame
		var sc = app.g.scape
		print("cache ", sc.cache.has(run_[0]), " ", sc.cache.get(run_[0], ["", []])[0])
		for e in sc.cache.get(run_[0], ["", []])[1]: if "Fish" in str(e[0]): print(e[0], " up ", (e[1].origin.length() - app.g.R) , " surface ", app.g.surface_heights[run_[0]], " size ", e[1].basis.x.length(), " px off ", e[1].origin.normalized().angle_to(w.tiles[run_[0]].p) / w.spacing)
		for e in app.g.river_lines(run_[0], {run_[0]: true})[0]: print("line ", e[1], " ", e[2])
		await snap("fish")
	if want("autumn"):
		for i in [home] + w.tiles[home].adj:
			var t = w.tiles[i]
			if not t.water and t.kind in ["Plains", "Hills"]:
				t.bio = "Forest"
				t.res = ""
		app.actor = null
		app.g.fixed_year = PI if w.tiles[home].p.y > 0 else 0.0
		await fresh()
		app.g.rebuild() if app.g.has_method("rebuild") else null
		await look(home, 3.0)
		await grown(home)
		await snap("autumn")
	for i in w.tiles.size(): sim.p.seen[i] = true
	if want("council"):
		app.open("Diplomacy")
		for n in 20: await process_frame
		await snap("council_closed")
		for k in sim.lore.order: if sim.lore.nodes[k].age <= 9 and not sim.has(k): sim.p.tech.append(k)
		app.open("Diplomacy")
		for n in 20: await process_frame
		await snap("council")
		app.close()
	var who = 1
	if want("leader"):
		for f in sim.players: if f.id == who: for q in [f, sim.p]: q.seen = sim.p.seen
		for row in [["neutral", 0], ["friendly", 60], ["hostile", -60], ["war", -90]]:
			sim.p.opinion[who] = row[1]
			if row[0] == "war" and who not in sim.p.war:
				sim.p.war.append(who)
				sim.players[who].war.append(0)
			app.audience_for(who)
			for n in 640: await process_frame
			print(row[0], " clips ", app.court_anim.current_animation, " ", app.court_anim.get_animation_list().size())
			await snap("leader_%s_idle" % row[0])
			app.court_answers("Pleased")
			for n in 45: await process_frame
			await snap("leader_%s_yes" % row[0])
			app.court_answers("Angry")
			for n in 60: await process_frame
			await snap("leader_%s_no" % row[0])
			for n in 500: await process_frame
			print("after ", app.court_anim.current_animation)
			app.close()
			for n in 100: await process_frame
			app.audience_for(who)
			for n in 5: await process_frame
			print("again ", app.court_anim.current_animation, " stage_time ", app.stage_time)
			app.close()
	if want("city") or want("unit"):
		for k in ["Fire", "Stone Tools", "Shelter", "Language", "Agriculture", "Construction", "Hierarchy", "Metallurgy", "Government", "Masonry", "Currency", "Trade", "Religion", "Bronze"]: if not sim.has(k): sim.p.tech.append(k)
		app.actor = sim.troops(sim.p.id)[0]
		app.found()
		await process_frame
		var c = sim.towns(sim.p.id)[0]
		if want("unit"):
			for k in ["Scout", "Swordsmen"]:
				sim.spawn(sim.p.id, k, w.tiles[c.at].adj.filter(func(i): return not w.tiles[i].water)[0] if k == "Scout" else c.at)
				app.actor = sim.units.back()
				await fresh()
				app.rebuild()
				await look(app.actor.at, 4.0)
				await snap("unit_" + k)
		c.pop = 6
		c.built.append("Farm")
		app.city_scroll = 0
		app.actor = null
		sim.p.stock.Gold = 400
		app.focus_city(c)
		c.erase("camp")
		c.roving = false
		w.tiles[w.tiles[c.at].adj[0]].improvement = "Farm"
		w.tiles[w.tiles[c.at].adj[0]].owner = 0
		app.city_tab = "Production"
		app.rebuild()
		await look(c.at, 6.0)
		app.prod_tab = "Project"
		app.rebuild()
		for n in 40: await process_frame
		await snap("city_production")
		app.prod_tab = "All"
		for n in 40: await process_frame
		sim.p.gov = "Chiefdom" if sim.p.get("gov", "") == "" else sim.p.gov
		print("recruit ", sim.Governors.recruit(sim, sim.p), " ", sim.p.get("governors", []))
		if not sim.p.get("governors", []): sim.p.governors = [{"name": sim.Governors.POOL.keys()[0], "city": -1, "ready": 0, "xp": 0, "traits": []}]
		sim.p.governors[0].city = c.at
		sim.p.governors[0].ready = 0
		app.rebuild()
		for n in 40: await process_frame
		await snap("city_offer")
		sim.Stewards.hand_over(sim, c)
		for tab in ["Production", "Governor", "Trade"]:
			app.city_tab = tab
			app.rebuild()
			for n in 40: await process_frame
			await snap("city_governed_" + tab)
		app.close()
	if want("map"):
		app.open("Map")
		for n in 20: await process_frame
		await snap("map")
		app.close()
		await look(home, 9.0)
		await snap("hud")
	if want("tree"):
		app.open("Knowledge")
		for n in 20: await process_frame
		await snap("tree")
	quit()
