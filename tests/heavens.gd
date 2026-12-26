extends SceneTree
## Great people, works, faith, culture, science and government in space, played through the real controller.
## OUT=/tmp/shots xvfb-run -a godot --path . --script tests/heavens.gd saves a picture of each window.
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
func _initialize():
	call_deferred("run")
	create_timer(240.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name):
	await rest(4)
	if DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true
	await rest(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.88)
	RenderingServer.render_loop_enabled = false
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
	var sim = app.sim
	var p = sim.p
	if sim.towns(0).is_empty(): sim.found(sim.units.filter(func(u): return u.owner == 0)[0])
	app.dbg_space()
	app.dbg_rich()
	p.age = 12
	app.calm = true
	app.debug_on = false
	var H = sim.Heavens
	var R = sim.Realms
	var D = app.SpaceDebug
	var s = H.state(p)
	R.state(p)
	p.stock.Gold = 9000
	var hub = H.hub(sim)
	# Worlds, stars and a galaxy to live in.
	var worlds = p.space.probed.keys()
	for b in sim.system.bodies: for o in [b] + b.moons:
		D.survey(sim, p, "planetary", o.name)
		if R.kind(sim, "planetary", o.name) in ["Terrestrial", "Moon"] and H.places(sim, p).size() < 3: D.own(sim, p, "planetary", o.name)
	for q in sim.galaxy.polities: D.survey(sim, p, "stellar", sim.galaxy.systems[q.home].name)
	sim.ties.discover(sim, p)
	check(not sim.ties.contacts(p).is_empty(), "someone to meet")
	var at = H.places(sim, p)[0]
	for k in ["Orbital sanctum", "World academy", "Gallery of worlds", "Colonial court"]:
		check(R.kind(sim, "planetary", at) in R.STRUCTURES[k][4], "stands " + k)
		D.raise(sim, p, at, k)
	# Government.
	check(H.law_check(sim, p, "Homestead grants") != "", "no laws without an order")
	check(H.set_order(sim, p, "Colonial compact") == "" and H.slots(p) == 2, "order")
	check(H.law(sim, p, "Homestead grants") == "" and H.law(sim, p, "Oxygen rights") == "" and H.law(sim, p, "Free ports") != "", "laws fill their slots")
	check(H.wide(sim, p, "growth") == 40.0, "growth adds up")
	var paid = p.stock.Gold
	check(H.set_order(sim, p, "Interstellar commonwealth") == "" and p.stock.Gold < paid, "early reform costs")
	# Faith: a prophet founds it, two more add to it.
	for k in ["Brother Anselm Oyelaran", "Seer Amaranth", "Last Prophet Ilhan"]:
		s.claims.append(k)
		H.claim(sim, p, k)
		check(H.act_check(sim, p, k) != "", "not from home")
		check(H.travel(sim, p, k, at) == "", "travel")
		sim.turn = s.people[k].due
		H.turn(sim, p)
		check(s.people[k].at == at and s.people[k].to == "", "arrived")
		check(H.act(sim, p, k) == "", "prophet acts")
	check(p.faith != "" and s.holy == at and H.faithful(p, at), "faith founded " + p.faith)
	var who = sim.ties.contacts(p).keys()[0]
	check(H.mission(sim, p, who) == "" and H.mission_check(sim, p, who) != "", "mission")
	sim.turn += 60
	H.turn(sim, p)
	check(s.flock.get(who, 0.0) > 0.0, "converts")
	# Great works.
	s.claims.append("Tomas Reyk")
	H.claim(sim, p, "Tomas Reyk")
	s.people["Tomas Reyk"].at = at
	check(H.act(sim, p, "Tomas Reyk") == "" and s.people.has("Tomas Reyk") and H.act(sim, p, "Tomas Reyk") == "" and not s.people.has("Tomas Reyk"), "two works")
	check(H.kept(p, at).size() >= 2, "hung")
	# Science.
	check(H.ask(sim, p, "How worlds are made") == "", "ask " + H.question_check(sim, p, "How worlds are made"))
	for n in 60: if s.study: H.inquire(sim, p)
	check("How worlds are made" in s.done, "answered")
	# Culture: a way of life, and a people that joins.
	check(H.way_offers(sim, p).size() == 2 and H.adopt(sim, p, "planetary", H.way_offers(sim, p)[0]) == "", "way")
	check(H.invite_check(sim, p, who) != "", "not yet")
	s.sway[who] = 100.0
	sim.ties.contacts(p)[who].rel = 30
	var star = sim.galaxy.systems[sim.galaxy.polity(who).home].name
	check(H.invite(sim, p, who) == "" and R.held(sim, p, star), "joins " + H.invite_check(sim, p, who))
	# Yields reach home, and a place that hates you leaves.
	for k in ["food", "prod", "sch", "cult"]: check(H.yields(sim, p, k) > 0, "yields " + k)
	s.loyal[star] = 0.1
	s.laws.clear()
	s.order = ""
	s.souls[star] = 0.0
	H.rebel(sim, p, star)
	check(not R.held(sim, p, star) and sim.ties.contacts(p).has("Free " + star), "breaks away")
	# Every one of them can be earned and used by the rules alone.
	for k in H.PEOPLE: for code in H.PEOPLE[k][3]:
		check(H.deed_words(code) != code and H.measure(sim, p, code) >= 0, code)
		if code.begins_with("kind:"): check(R.STRUCTURES.has(code.get_slice(":", 1)), code)
	for t in [H.ORDERS, H.LAWS, H.QUESTIONS]: for k in t: check(sim.lore.nodes.has(t[k][1]), "discovery " + t[k][1])
	for k in H.PEOPLE: check(H.PEOPLE[k][2] != "" or app.Stages.has(app.Beyond.Troupe.of_sky(k)) and app.Beyond.Troupe.portrait(app.Beyond.Troupe.of_sky(k)) != "", "face of " + k)
	for k in H.SLOTS.keys() + H.HOUSES.keys(): check(R.STRUCTURES.has(k), k)
	for k in ["Orbital sanctum", "World academy", "Gallery of worlds", "Colonial court", "Star cathedral", "Stellar university", "Star theater", "Regional capital", "Void temple", "Galactic memory"]: check(sim.lore.nodes.has(R.STRUCTURES[k][1]), "discovery of " + k)
	# Governors: found, posted, settled in, promoted, and felt where they serve.
	var L = sim.Legates
	H.set_order(sim, p, "Interstellar commonwealth")
	check(L.seats(sim, p) == 3 and L.vacant(sim, p) == 3, "offices")
	for n in 3: check(L.recruit(sim, p) == "", "recruit")
	check(L.recruit(sim, p) != "" and L.waiting(sim, p), "no more offices")
	var g = L.list(p)[0]
	check(L.post(sim, p, g, hub) != "" and L.post(sim, p, g, at) == "" and not L.seated(g), "posted")
	for n in g.wait: L.turn(sim, p)
	check(L.seated(g), "in office")
	g.xp = 200
	while L.offers(sim, g): check(L.promote(sim, g, L.offers(sim, g)[0]) == "", "promoted")
	check(g.traits.size() == 6 and L.promote(sim, g, ["Order", 0]) != "", "six crafts")
	for key in L.SAYS: check(L.sum(sim, p, at, key) == L.sum(sim, p, at, key) and L.sum(sim, p, H.places(sim, p)[1], key) == 0.0, "sums " + key)
	g.traits = [["Industry", 0], ["Industry", 1], ["Defense", 0], ["Order", 0], ["Order", 1]]
	var held = [H.makes(sim, p, at, "prod"), sim.Armada.shield(sim, p, at), sim.Townships.mood(sim, p, "planetary", at)]
	g.wait = 5
	var bare = [H.makes(sim, p, at, "prod"), sim.Armada.shield(sim, p, at), sim.Townships.mood(sim, p, "planetary", at)]
	for j in 3: check(held[j] > bare[j], "a governor is felt %d: %s, %s" % [j, held[j], bare[j]])
	g.wait = 0
	g.traits.pop_back()
	# The windows, on both sides.
	H.set_order(sim, p, "Colonial compact")
	H.law(sim, p, "Homestead grants")
	s.claims.append("Suri Vale")
	s.people["Leila Haddad"] = {"at": hub, "to": "", "due": 0}
	H.ask(sim, p, "Living without weight")
	app.open_solar()
	await shot("solar")
	for w in app.Beyond.PAGES:
		app.open(w)
		check(app.Beyond.here(app), w + " opens on space")
		await shot("space_" + w.to_lower())
		app.sky_side = "home"
		app.rebuild()
		check(not app.Beyond.here(app), w + " goes home")
		await shot("home_" + w.to_lower())
		app.close()
	app.Beyond.office = "Governors"
	for j in 3:
		app.Beyond.Legates.pick = j
		app.open("Government")
		await rest(70)
		await shot("space_governors_%d" % j)
	app.Beyond.office = "Government"
	app.close()
	app.Beyond.meet(app, "Leila Haddad")
	await rest(160)
	await shot("meet_human")
	app.close()
	app.Beyond.meet(app, "Quill")
	await shot("meet_alien")
	app.close()
	app.Beyond.era = 1
	app.open("Legends")
	await shot("space_legends_stellar")
	app.close()
	# The others use it too, and it is kept in a save.
	var foe = sim.players[1]
	foe.projects = p.projects.duplicate()
	foe.tech = p.tech.duplicate()
	foe.stock.Gold = 2000
	R.state(foe)
	for b in sim.system.bodies: if H.places(sim, foe).is_empty() and not R.home(sim, b.name) and b.name not in H.places(sim, p) and R.kind(sim, "planetary", b.name) == "Terrestrial": D.own(sim, foe, "planetary", b.name)
	foe.space.probed = p.space.probed.duplicate()
	for n in 6:
		sim.next_turn()
		if sim.winner >= 0: break
	check(foe.has("sky") and foe.sky.order != "" and foe.sky.study != "" and L.list(foe).any(func(x): return x.place != ""), "the others govern and ask " + str(foe.get("sky", {}).get("order")))
	var again = load("res://src/simulation.gd").new()
	check(again.from_bytes(sim.to_bytes()) != false and again.players[0].sky.creeds.size() == 2, "saved")
	print("PASS • culture and society in space")
	quit()
