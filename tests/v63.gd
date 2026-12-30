extends SceneTree
## The rules of 0.63: farms in the desert, lakes beside it, structures and wonders out of use, colors for one game only.
var bad = 0
func _init(): call_deferred("run")
func check(ok, what):
	if not ok:
		bad += 1
		print("ERROR: failed ", what)
func run():
	var Sim = load("res://src/simulation.gd")
	var s = Sim.new()
	s.setup(9, 0, 1, 1, {"minors": 2, "civs": [0, 3], "hues": {0: ["112233", "445566"]}})
	var p = s.p
	var w = s.world
	var W = s.Works
	check(s.hue(p) == Color("112233"), "the chosen color is worn")
	# Desert: on a river from the start, beside other water with Machines, away from water with Genetic Engineering.
	p.tech = ["Hunting & Gathering", "Agriculture"]
	var land = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and not w.tiles[i].water and w.tiles[i].get("natural_id", 0) <= 0 and not w.tiles[i].get("navigable", false))
	var dry = land.filter(func(i): return not W.by_water(w, w.tiles[i]))[0]
	var t = w.tiles[dry]
	t.merge({"bio": "Desert", "res": "", "improvement": ""}, true)
	check(W.farm_lacks(s, dry) == ["Genetic Engineering"], "dry desert waits: %s" % [W.farm_lacks(s, dry)])
	check("away from water" in W.improve_check(s, dry, "Farm"), "and says why: " + W.improve_check(s, dry, "Farm"))
	p.tech.append("Machines")
	check(W.farm_lacks(s, dry) == ["Genetic Engineering"], "Machines are not enough")
	p.tech.append("Genetic Engineering")
	check(W.farm_lacks(s, dry).is_empty(), "late crops grow there")
	p.tech.erase("Genetic Engineering")
	check(w.tile_food(t) == 0, "bare desert feeds nobody")
	# A lake beside it.
	var lake = w.tiles[t.adj[0]]
	lake.merge({"water": true, "kind": "Lake", "bio": "Lake", "river": -1}, true)
	check(w.tile_food(t) == 1 and ["lake", 1] in w.food_parts(t), "a lake feeds the desert beside it: %s" % [w.food_parts(t)])
	check(W.farm_lacks(s, dry).is_empty(), "a farm beside a lake")
	p.tech.erase("Machines")
	check(W.farm_lacks(s, dry) == ["Machines"], "but not before Machines")
	t.bio = "Grassland"
	check(w.tile_food(t) == 2, "only the desert gains")
	# Out of use.
	for k in s.OBSOLETE:
		check(s.lore.nodes.has(s.OBSOLETE[k][0]), "%s ends with something real" % k)
		if k not in s.UNITS and s.OBSOLETE[k][1]: check(s.BUILD.has(s.OBSOLETE[k][1]) or W.INFRA.has(s.OBSOLETE[k][1]), "%s gives way to something real" % k)
	p.age = 7
	check(not s.obsolete("Pyramids"), "pyramids up to the High Middle Ages")
	p.age = 8
	check(s.obsolete("Pyramids") and not s.obsolete("Notre-Dame"), "and not after")
	for k in s.WONDERS:
		p.age = s.lore.nodes[s.BUILD[k][0]].age
		check(not s.obsolete(k), k + " in its own age")
		p.age = 14
		check(s.obsolete(k), k + " in the Galactic age")
	p.age = 10
	check(not s.obsolete("Library") and not s.obsolete("Nilometer"), "still built")
	p.tech.append_array(["Pottery", "Writing", "Electricity"])
	check(s.obsolete("Granary") and s.obsolete("Nilometer"), "a leader's own granary goes with the common one")
	# What is paid for is finished, and what is broken is mended.
	var c = {"built": [], "paid": {}, "owner": 0}
	check(s.outdated("Granary", c), "none begun")
	c.paid.Granary = 1
	check(not s.outdated("Granary", c), "one begun is finished")
	c.paid.clear()
	c.broken = ["Granary"]
	check(not s.outdated("Granary", c), "one in ruins is mended")
	# A goal keeps its wonder open.
	p.age = 14
	s.options.scenario = {"goals": [{"kind": "wonder", "wonder": "Pyramids"}]}
	check(not s.obsolete("Pyramids") and s.obsolete("Colossus"), "a wonder that a goal asks for")
	s.options.erase("scenario")
	# Pages, tooltips and the setup screen.
	root.size = Vector2i(1440, 810)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.open("Setup")
	app.paint(app.seats[0], 0, "112233")
	var k = app.seats[0]
	check(app.hues_of(k)[0] == "112233", "a color is chosen")
	app.launch()
	for n in 1200:
		await process_frame
		if app.mode == "play": break
	check(app.sim.hue(app.sim.players[0]) == Color("112233"), "this game wears it")
	check(app.hues.is_empty() and app.hues_of(k)[0] != "112233", "the next one does not")
	check("Until the end of the High Middle Age" in app.about("Pyramids") and "factory takes its place" in app.about("Watermill"), "the list says until when: " + app.about("Watermill"))
	var book = load("res://src/ui/encyclopedia.gd").book(app)
	check(book.any(func(e): return e.k == "Watermill" and ["Replaced by", "Factory"] in e.facts), "so does the encyclopedia")
	print("PASS v63" if bad == 0 else "FAILED %d" % bad)
	quit(int(bad > 0))
