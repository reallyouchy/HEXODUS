extends SceneTree
## Layers of the past, played through the real controller: what stands goes into the ground, archeologists take it out
## again, and the four things a find can become. OUT=/tmp/shots xvfb-run -a godot --fixed-fps 60 --script tests/strata.gd
var app
var out = OS.get_environment("OUT")
func _initialize():
	call_deferred("run")
	create_timer(240.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, n = 8):
	await rest(n)
	if out == "" or DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true   # only what is kept is drawn; needs --fixed-fps
	await rest(6)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func check(ok, what):
	if not ok:
		print("ERROR: failed ", what)
		quit(1)
	assert(ok)
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.open("Setup")
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	var sim = app.sim
	var p = sim.p
	var S = sim.Strata
	var w = sim.world
	if "Fire" not in p.tech: p.tech.append("Fire")
	if sim.towns(0).is_empty():
		var good = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].owner < 0 and not w.waterway(i) and not sim.crowded(i) and not sim.post_at(i) and w.tiles[i].adj.all(func(k): return not w.tiles[k].water))
		var first = sim.spawn(0, "Settler", good[0])
		first.mp = 5
		check(sim.found(first) == "", "first town")
	var c = sim.towns(0)[0]
	if sim.towns(1).is_empty():
		var far = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.near(c.at, i) > 9.0 and not sim.post_at(i) and w.tiles[i].owner < 0)[0]
		var town = c.duplicate(true)
		town.at = far
		town.owner = 1
		town.name = "Farhaven"
		town.works = []
		sim.cities.append(town)
		w.tiles[far].owner = 1
	var free = w.tiles[c.at].adj.filter(func(i): return not w.tiles[i].water and w.tiles[i].kind not in ["Mountains", "Volcano"] and not w.tiles[i].has("natural_id"))
	check(free.size() >= 2, "open land by the first town")
	for i in w.tiles.size(): p.seen[i] = true

	# One improvement on top of another leaves two layers, oldest first, each knowing how it ended.
	var a = free[0]
	w.tiles[a].improvement = "Farm"
	S.survey(sim)
	sim.turn += 5
	w.tiles[a].improvement = "Mine"
	S.survey(sim)
	sim.turn += 5
	S.blame(sim, a, "burned by raiders")
	w.tiles[a].improvement = ""
	S.survey(sim)
	var list = w.tiles[a].strata
	check(list.size() == 2 and list[0].what == "Farm" and list[1].what == "Mine", "two layers")
	check(list[0].how.begins_with("built over") and list[1].how == "burned by raiders", "how they ended: %s" % [list])
	# Too young to open, then old enough.
	if not sim.has("Archeology"): p.tech.append("Archeology")
	var digger = sim.spawn(0, "Archeologist", a)
	digger.mp = 2
	check(sim.Treasures.excavate(sim, digger) != "", "young layers stay shut")
	sim.turn += 40
	check(a in sim.Treasures.sites(sim, p), "known site")

	# A destroyed city leaves itself and what was in it.
	var there = free[1]
	var lost = c.duplicate(true)
	lost.name = "Oldtown"
	lost.at = there
	lost.born = 1
	lost.owner = 1
	lost.built = ["Market", "Library"]
	lost.urban = []
	lost.pop = 8
	for k in ["Agriculture", "Writing", "Bronze", "Masonry"]: for f in [p, sim.players[1]]: if k not in f.tech: f.tech.append(k)
	sim.players[1].age = 4
	S.town_fell(sim, lost, "razed in war")
	sim.turn += 30
	var l = S.top(sim, there)
	check(l and l.what == "Oldtown" and l.size == 3 and "Library" in l.held, "city layer")

	# The four fates.
	for k in ["keep", "study", "return", "leave"]:
		S.town_fell(sim, lost, "razed in war")
		w.tiles[there].strata.back().turn -= 30
		w.tiles[there].improvement = ""
		digger = sim.spawn(0, "Archeologist", there)
		digger.mp = 2
		app.actor = digger
		app.excavate()
		check(app.modal == "Find" and S.pending(p).size() == 1, "a find to decide")
		var e = S.pending(p)[0]
		check(ResourceLoader.exists(sim.Treasures.picture(e.name)), "picture of " + e.name)
		check(S.why_not(sim, p, e, k) == "", "%s: %s" % [k, S.why_not(sim, p, e, k)])
		var warm = sim.players[1].opinion[0]
		if k == "keep": await shot("find")
		app.decide_find(e, k)
		check(S.pending(p).is_empty(), k)
		if k == "keep": check(e.name in p.works or c.works.any(func(x): return x == e.name), "kept")
		if k == "return": check(sim.players[1].opinion[0] > warm and e.name not in p.works, "returned")
		if k == "leave": check(w.tiles[there].has("heritage"), "preserved")
		sim.units.erase(digger)
	var culture = p.tourism
	S.keepers(sim)
	w.tiles[there].owner = 0
	S.keepers(sim)
	check(p.tourism > culture, "a preserved site draws visitors")

	# Each age is remembered.
	p.acts = {"farm": 0, "battle": 40}
	S.mark_age(sim, p, 1)
	check(p.marks[1].kind == "battle" and S.legacy(sim, sim.capital(0), "prod") == 2, "age mark")
	S.new_age(sim, p, 2)
	check(w.tiles[c.at].get("strata", []).size() > 0 or sim.stage(c) == 0, "a city stands on its own past")
	# Every kind of remains, at every age, makes a find with a picture.
	for trade in S.FINDS: for age in 15:
		var e = S.layer(sim, "Test", -9 if trade == "elder" else 0, 1, "left", 0, age, trade)
		var n = S.make(sim, e, "Here", age)
		check(ResourceLoader.exists(sim.Treasures.picture(n)), n)
		sim.Treasures.gives(n)
		sim.Treasures.finds.erase(n)

	# The collection is even, and no age is without a piece of its own.
	var T = sim.Treasures
	check((T.RUINS + T.STONE_AGE).size() == 48 and T.FOSSILS.size() == 48 and T.RELICS.size() == 48, "48 of each: %s" % [[(T.RUINS + T.STONE_AGE).size(), T.FOSSILS.size(), T.RELICS.size()]])
	for age in sim.AGES.size(): check(age in T.ERA.values(), "an artifact of the %s age" % sim.AGES[age])
	for n in T.RUINS + T.STONE_AGE: check(T.ERA.has(n), "age of " + n)

	# Other worlds: what a colony built, and what somebody left before us.
	app.dbg_space()
	p.age = 12
	var R = sim.Realms
	R.state(p)
	var hub = sim.system.bodies[2].name
	var body = sim.system.bodies.filter(func(b): return b.name != hub)[0].name
	p.space.probed[body] = true
	R.state(p).built[body] = ["Hub"]
	S.sky_survey(sim)
	R.state(p).built[body] = []
	S.sky_survey(sim)
	check(S.sky(sim, body).size() == 1, "a lost base in space: %s" % [sim.options.get("sky_strata")])
	sim.turn += 20
	var u = sim.spawn(0, "Archeologist", c.at)
	sim.units.erase(u)
	R.state(p).fleet.append({"unit": u, "at": body, "to": "", "since": sim.turn, "due": sim.turn, "scale": "planetary"})
	var s = R.state(p).fleet.back()
	check(S.sky_check(sim, p, s) == "", "dig in space: " + S.sky_check(sim, p, s))
	var ruins = sim.galaxy.systems.filter(func(q): return S.elder(sim, q.name) != null).size()
	print("alien ruins at ", ruins, " of ", sim.galaxy.systems.size(), " stars")
	check(ruins > 0 or not sim.galaxy.aliens, "alien ruins")
	sim.unveiled.clear()
	app.cine_then = Callable()
	if app.cine: app.end_cinematic()
	app.open_solar()
	await rest(20)
	S.sky_lay(sim, body, S.layer(sim, "Colony of " + body, 1, 3, "abandoned to the dark", 40, 11, "home"))
	S.sky(sim, body).back().turn -= 40
	app.pick_fleet(u.uid)
	await shot("space", 30)
	check(S.sky_dig(sim, p, s) == "" and S.pending(p).size() == 1, "found in space")
	app.open("Find")
	await shot("space_find")
	app.close()
	S.decide(sim, p, S.pending(p)[0], "leave")
	check(sim.options.sky_kept.has(body), "preserved in space")

	# Three fights at one place in the dark leave a battlefield, as they do on the ground, and other peoples dig there.
	for k in 3: S.sky_blood(sim, body, 0, 1)
	check(S.sky(sim, body).back().what == "Battlefield", "battlefield in space")
	sim.turn += 25
	var other = sim.players[1]
	R.state(other).fleet.append({"unit": u.duplicate(true), "at": body, "to": "", "since": sim.turn, "due": sim.turn, "scale": "planetary"})
	other.war.clear()
	S.sky_think(sim, other, R.state(other).fleet.back())
	check(not S.sky(sim, body).any(func(q): return q.what == "Battlefield" and not q.has("kept")), "other peoples dig in space")

	# It all comes back from a save.
	var copy = load("res://src/simulation.gd").new()
	check(copy.from_bytes(sim.to_bytes()) and copy.world.tiles[there].strata.size() == w.tiles[there].strata.size(), "saved")
	sim.Strata.bind(sim)

	# Pictures: the page of the past, and the museum.
	if out:
		app.close()
		if app.mode != "play": app.go_home()
		if app.cine: app.end_cinematic()
		p.age = 8
		c.built.append_array(["Museum", "Library", "Market", "Temple"])
		c.pop = 9
		var ring = w.tiles[c.at].adj.duplicate()
		for i in w.tiles[c.at].adj: for k in w.tiles[i].adj: if k not in ring and k != c.at: ring.append(k)
		ring = ring.filter(func(i): return not w.tiles[i].water and w.tiles[i].kind not in ["Mountains", "Volcano"] and not sim.city_at(i))
		var row = [["Stone circle", 0], ["Nineveh", 3], ["Castle", 5], ["Foundry", 8], ["Nuclear plant", 10], ["Orbital yard", 13]]
		for k in ring.size():
			w.tiles[ring[k]].strata = [S.layer(sim, row[k % 6][0], 1, 3, "abandoned", 1, row[k % 6][1], "home")]
			w.tiles[ring[k]].strata[0].turn = 1
			w.tiles[ring[k]].improvement = ""
			w.tiles[ring[k]].owner = 0
			w.tiles[ring[k]].erase("heritage")
		p.marks = {}
		for q in [[0, "gather"], [1, "farm"], [2, "worship"], [3, "wonder"], [4, "battle"], [5, "voyage"]]: p.marks[q[0]] = {"kind": q[1], "turn": 20 + q[0] * 30, "gov": "", "faith": ""}
		for n in ["Sutton Hoo Helmet", "Enigma machine", "Sputnik 1", "Book of Kells", "Dimetrodon"]: for x in sim.Treasures.ITEMS: if x.to_lower() == n.to_lower() and x not in p.works and x not in c.works: p.works.append(x)
		sim.Treasures.house_all(sim, p)
		sim.unveiled.clear()
		app.update_map(true)
		p.space.probed[body] = true
		S.sky_lay(sim, body, S.layer(sim, "Orbital yard", 1, 1, "lost to raiders", 40, 11, "craft"))
		S.sky(sim, body).back().turn -= 60
		app.open("Past")
		await shot("past")
		app.open("Museum")
		await shot("museum")
	print("PASS • layers, digs, finds, age marks, space ruins and saves")
	quit()
