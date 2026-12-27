extends SceneTree
## Great people, works, governors, government, faith and culture carried on into space by the ordinary systems.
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
	await rest(12)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.9)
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
	app.dbg_space()
	app.dbg_rich()
	if sim.towns(0).is_empty():
		var u = sim.units.filter(func(x): return x.owner == 0)[0]
		u.kind = "Settler"
		check(sim.found(u) == "", "a first city " + sim.found(u))
	sim.towns(0)[0].pop = 12
	sim.towns(0)[0].built = ["Temple", "Theater", "Library", "Museum"]
	app.calm = true
	app.debug_on = false
	var H = sim.Heavens
	var R = sim.Realms
	var G = sim.Governors
	var T = sim.Treasures
	var D = app.SpaceDebug
	var s = H.state(p)
	R.state(p)
	p.stock.Gold = 9000
	for b in sim.system.bodies: for o in [b] + b.moons:
		D.survey(sim, p, "planetary", o.name)
		if R.kind(sim, "planetary", o.name) in ["Terrestrial", "Moon"] and H.places(sim, p).size() < 3: D.own(sim, p, "planetary", o.name)
	for q in sim.galaxy.polities: D.survey(sim, p, "stellar", sim.galaxy.systems[q.home].name)
	sim.ties.discover(sim, p)
	check(not sim.ties.contacts(p).is_empty(), "someone to meet")
	var at = H.places(sim, p)[0]
	for k in H.places(sim, p): sim.Townships.folk(p)[k] = {"n": 9.0, "focus": "Balanced"}
	for k in ["Orbital sanctum", "World academy", "Gallery of worlds", "Colonial court"]: D.raise(sim, p, at, k)
	# One government: what it gives a city it gives a world.
	p.policies = []
	p.gov = ""
	var before = H.makes(sim, p, at, "prod")
	p.gov = "Commonwealth"
	check(H.makes(sim, p, at, "prod") == before + 15, "government reaches worlds")
	p.policies = ["Machine planning", "Oxygen rights", "The common dream"]
	check(H.makes(sim, p, at, "prod") == before + 23, "policies too")
	sim.Townships.folk(p)[at].n = 1.0
	check(H.makes(sim, p, at, "prod") == before, "not in a camp")
	sim.Townships.folk(p)[at].n = 9.0
	# One line of great people, earned and used by the same rules.
	p.age = 14
	for k in sim.Greats.PATH:
		if sim.Greats.age(k) < 12: continue
		for code in sim.Greats.codes(sim, k):
			check(sim.Greats.words(code) != code, code)
			if code.begins_with("sky:"): check(H.deed_words(code.substr(4)) != code.substr(4) and H.measure(sim, p, code.substr(4)) >= 0, code)
			if code.begins_with("sky:kind:"): check(R.STRUCTURES.has(code.substr(9)), code)
			if code.begins_with("build:"): check(sim.BUILD.has(code.substr(6)), code)
			if code.begins_with("tech:"): check(sim.lore.nodes.has(code.substr(5)), code)
		check(sim.BORN.has(k) and sim.Gifts.words("PEOPLE", k) != "", "row of " + k)
		check(load("res://src/ui/legends.gd").portrait(k) != "", "portrait of " + k)
		check(H.KIN.has(k) or app.Stages.has(app.Troupe.of_person(k)), "stage of " + k)
	for k in G.POOL: check(app.sim.Gifts.words("GOVERNORS", k) != "" and (not H.KIN.has(k) or ResourceLoader.exists("res://art/people/governor_%s.webp" % k.to_lower().replace(" ", "_"))), "governor " + k)
	for t in [sim.GOVS, sim.POLICIES]: for k in t: check(sim.lore.nodes.has(t[k][0]) and sim.Gifts.words("GOVS" if t == sim.GOVS else "POLICIES", k) != "", "row " + k)
	check(H.earned(sim, p, "places:3") and not H.earned(sim, p, "places:300"), "deeds count")
	# One prophet founds the faith; the era brings no second belief.
	for k in ["Brother Anselm Oyelaran"]:
		sim.Greats.claim(sim, p, k)
		check(sim.units.any(func(u): return u.get("person", "") == k), "stands on the map " + k)
		check(sim.use_person(k) == "", "prophet acts")
	check(p.faith != "" and p.belief.size() == 1 and sim.Faiths.closed(sim, p) != "", "one faith and one belief this era")
	s.souls[at] = 100.0
	check(H.faithful(p, at) and H.followers(sim, p) >= 9, "worlds follow it")
	# One museum: an artist's works fill cities first, then halls on other worlds.
	sim.Greats.claim(sim, p, "Tomas Reyk")
	sim.use_person("Tomas Reyk")
	check(app.work_home("Dawn Without Air") != null or "Dawn Without Air" in p.works, "a great work")
	for w in ["Mona Lisa", "Helmet Songs", "The Long Lens", "Eclipse in Seven Parts", "Letters to the Blue", "The Slow Mural"]: T.acquire(sim, p, w, "Great work")
	var hall = H.hall(sim, p, at)
	check(not hall.works.is_empty() and T.homes(sim, p).size() > sim.towns(0).size(), "worlds keep works")
	for w in T.ITEMS: check(ResourceLoader.exists(T.picture(w)), "picture of " + w)
	app.store_work(hall.works[0])
	check(p.works.size() > 0, "back to storage")
	T.house_all(sim, p)
	# One set of governors.
	p.governors = []
	p.gov_seats = 0
	check(G.recruit(sim, p) == "", "recruit")
	p.governors = ["Sower Mott", "Amara", "Halima Voss", "Facet Nine", "Lucan"].map(func(k): return {"name": k, "city": -1, "ready": 0, "xp": 0, "traits": []})
	var g = p.governors[0]
	g.traits = [["Industry", 0], ["Faith", 0]]
	g.xp = 60
	check(G.post_far(sim, p, g, at) == "" and not G.seated(sim, g), "on the way")
	g.ready = sim.turn
	check(G.seated(sim, g) and G.at(sim, p, at, "food") == 8 and G.at(sim, p, at, "prod%") == 15, "in office")
	G.post(sim, p, p.governors[1], sim.towns(0)[0])
	G.play(sim, p)
	check(g.xp > 60, "learns")
	# Loyalty, culture and a people that joins.
	for n in 3: H.turn(sim, p)
	check(H.loyal(p, at) > 0.0 and s.sway.size() > 0, "a turn passes")
	print("LOYAL ", H.factors(sim, p, at), " INFLUENCE ", sim.influence(p, true), " MAKES ", ["food", "prod", "sch", "gold", "cult"].map(func(k): return H.makes(sim, p, at, k)))
	var t0 = Time.get_ticks_usec()
	for k in 20: H.yields(sim, p, "prod")
	print("COST ms ", (Time.get_ticks_usec() - t0) / 20000.0)
	var who = sim.ties.contacts(p).keys()[0]
	s.sway[who] = 100.0
	sim.ties.contacts(p)[who].rel = 30
	s.flock[who] = 70.0
	if OS.get_environment("PART") not in ["2", "3"]: await people(sim)
	if OS.get_environment("PART") not in ["1", "3"]: await windows(p)
	if OS.get_environment("PART") not in ["1", "2"]: await others()
	app.focus_place(at)
	await rest(30)
	await shot("world")
	var star = sim.galaxy.systems[sim.galaxy.polity(who).home].name
	check(H.invite(sim, p, who) == "" and R.held(sim, p, star), "joins")
	s.loyal[star] = 0.0
	H.rebel(sim, p, star)
	check(not R.held(sim, p, star), "breaks away")
	# What a lost world kept comes home.
	p.realm.built.erase(at)
	H.turn(sim, p)
	check(not s.halls.has(at), "works come home")
	for n in 3: sim.next_turn()
	# Great people are earned only in their own era.
	p.deeds = {}
	p.passed = []
	for k in ["Homer", "Rumi", "Vast Tamsin"]:
		sim.legends.erase(k)
		p.people.erase(k)
	p.claims = []
	for row in [[1, []], [3, ["Homer"]], [7, ["Rumi"]], [12, ["Vast Tamsin"]]]:
		p.age = row[0]
		p.claims = []
		for k in ["Homer", "Rumi", "Vast Tamsin"]:
			sim.legends.erase(k)
			p.deeds[k] = [true, true, true]
		sim.great_people()
		check(["Homer", "Rumi", "Vast Tamsin"].filter(func(k): return k in p.claims) == row[1], "era of age %d" % row[0])
	print("HEAVENS PASS")
	quit()

## The row of great people, era by era. PART=1, 2 or 3 takes a third of the pictures.
func people(sim):
	var now = sim.p.age
	for j in [[1, 0, "great-people-stone"], [3, 0, "great-people-ancient"], [7, 0, "great-people-middle"], [12, 0, "great-people-space"], [12, 3, "great-people-yours"]]:
		sim.p.age = j[0]
		app.open("Legends")
		app.legend_filter = j[1]
		app.rebuild()
		await rest(3)
		var row = find(app.hud, "ScrollContainer")
		if row and j[2] == "great-people-space": row.set_deferred("scroll_horizontal", 9 * 236)
		await shot(j[2])
	sim.p.age = now
	app.visiting = "Quill"
	app.open("Person")
	await shot("arrival-alien")
func windows(p):
	var T = app.sim.Treasures
	for w in ["The Slow Mural", "Eclipse in Seven Parts"]:
		app.legend_pick = w
		app.open("Museum")
		await rest(60)
		await shot("museum-" + T.slug(w))
	app.governor_pick = 0
	app.gov_tab = "Governors"
	app.open("Government")
	await shot("governors")
	app.gov_tab = "Government"
	app.open("Government")
	await shot("government")
func others():
	app.open("Religion")
	await shot("religion")
	app.culture_tab = 1
	app.open("Culture")
	await rest(3)
	await shot("culture")
	var list = find(app.hud, "ScrollContainer")
	list.set_deferred("scroll_vertical", 9999)
	await shot("culture-peoples")
	app.culture_tab = 0
	app.open("Knowledge")
	await shot("knowledge")
func find(at_, kind):
	var got = null
	for c in at_.get_children():
		if c.is_class(kind) and c.is_visible_in_tree(): got = c
		var deep = find(c, kind)
		if deep: got = deep
	return got
