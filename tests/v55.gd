extends SceneTree
## 0.55: the queue of technologies, orders by hand, supply, seas and deserts, layers of the past and the screens that show them.
## OUT=/tmp/shots xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --rendering-driver opengl3 --script tests/v55.gd
const Sim = preload("res://src/simulation.gd")
var bad = 0
var app
var out = OS.get_environment("OUT")
func check(ok, words):
	if ok: return
	bad += 1
	print("FAIL ", words)
func _initialize(): call_deferred("run")
func rest(n): for k in n: await process_frame
func look(at, far):
	app.g.full_sight = true
	app.update_map(true)
	app.g.focus(at, true)
	app.g.distance = far
	app.g.range_now = far
func shot(name, n = 8):
	if out == "" or DisplayServer.get_name() == "headless": return
	await rest(n)
	RenderingServer.render_loop_enabled = true
	await rest(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func run():
	var sim = Sim.new()
	sim.setup(78, 0, 2)
	rules(sim)
	await screens()
	print("PASS • 0.55" if bad == 0 else "FAILED %d" % bad)
	quit(0 if bad == 0 else 1)
func rules(sim):
	var p = sim.p
	var lore = sim.lore
	var w = sim.world
	# Every card stands right of all that it requires.
	var chart = lore.layout()
	for k in lore.order:
		for d in lore.nodes[k].needs: check(chart.pos[d].x < chart.pos[k].x - 1.0, "%s is not left of %s" % [d, k])
		check(ResourceLoader.exists("res://art/knowledge/%s.svg" % lore.nodes[k].icon) or ResourceLoader.exists("res://art/knowledge/%s.webp" % lore.nodes[k].icon), "icon of " + k)
	# The road can be followed, and always takes the cheapest that is open.
	for goal in ["Bronze", "Writing", "Steel"]:
		var road = lore.road_to(p, goal)
		check(road.back() == goal, goal + " comes last")
		var known = {}
		for t in p.tech: known[t] = true
		for i in road.size():
			check(lore.nodes[road[i]].needs.all(func(d): return known.has(d)), road[i] + " comes too early")
			known[road[i]] = true
			if i + 1 < road.size() and road[i] not in lore.nodes[road[i + 1]].needs and lore.gate_age(road[i + 1]) < lore.nodes[road[i]].age: check(lore.price(road[i]) <= lore.price(road[i + 1]), "%s before the cheaper %s" % [road[i], road[i + 1]])
	sim.queue_study("Writing")
	sim.queue_study("Bronze", true)
	check(p.ahead == ["Bronze"], "a new goal replaces the queue: %s" % str(p.ahead))
	# Deserts are bare away from water.
	for i in w.tiles.size(): check(w.tiles[i].res not in w.FLORA or not w.parched(w.tiles[i]), "%s in open desert" % w.tiles[i].res)
	# Camps.
	for k in ["Fire", "Seafaring", "Fishing"]: if k not in p.tech: p.tech.append(k)
	if sim.towns(0).is_empty():
		var u = sim.troops(0)[0]
		u.at = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].bio != "Ice" and w.tiles[i].owner < 0 and not w.waterway(i) and not sim.crowded(i) and not sim.post_at(i) and w.tiles[i].get("natural_id", 0) <= 0 and not sim.beside_camp(i) and w.tiles[i].adj.any(func(a): return w.tiles[a].kind == "Shallow ocean" and w.tiles[a].bio != "Sea ice" and w.tiles[a].res == ""))[0]
		u.mp = 3
		check(sim.found(u) == "", "a camp is founded")
	var c = sim.towns(0)[0]
	c.pop = 1
	check(not sim.allowed("Hunter-gatherer", c), "a camp of one sends nobody")
	c.pop = 2
	check(sim.allowed("Hunter-gatherer", c), "a camp of two does")
	c.job = "Hunter-gatherer"
	c.prod = 999
	sim.produce(c)
	check(c.pop == 1, "and has one resident less")
	check(sim.bill("Settler").is_empty(), "settlers need no materials")
	var shoal = w.tiles[c.at].adj.filter(func(a): return w.tiles[a].kind == "Shallow ocean" and w.tiles[a].bio != "Sea ice")
	for a in shoal: w.tiles[a].owner = 0
	check(not shoal.is_empty(), "a camp by the sea")
	if shoal:
		w.tiles[shoal[0]].res = ""
		var sites = sim.improve_sites(c, "Fish trap")
		check(shoal[0] in sites and sim.allowed("Fish trap", c), "a fish trap")
		check(shoal[0] in sim.improve_sites(c, "Fishing boats"), "boats on open shallows")
		check(sim.Works.yields(sim, {"kind": "Shallow ocean", "improvement": "Fish trap", "res": "", "water": true, "road": ""}, p)[0] == 1, "+1 food")
	# Orders by hand.
	c.job = ""
	c.queue = []
	sim.stash(p, "Wood", 60)
	sim.stash(p, "Stone", 60)
	c.pop = 9
	c.roving = false
	for k in ["Agriculture", "Construction", "Pottery", "Domestication"]: if k not in p.tech: p.tech.append(k)
	var can = (sim.UNITS.keys() + sim.BUILD.keys()).filter(func(k): return k not in sim.WONDERS and sim.can_queue(k, c)).slice(0, 3)
	check(can.size() == 3, "three things to make: %s" % str(can))
	for k in can: sim.enqueue(k, c)
	sim.move_order(c, 2, 0)
	check([c.job] + c.queue == [can[2], can[0], can[1]], "dragged to the front: %s" % str([c.job] + c.queue))
	sim.move_order(c, 0, 1)
	check([c.job] + c.queue == can.slice(0, 1) + [can[2], can[1]], "and back one: %s" % str([c.job] + c.queue))
	var wood = sim.held(p, "Wood")
	check(sim.order_only(can[1], c) and c.job == can[1] and c.queue.is_empty(), "one order in place of all")
	check(sim.held(p, "Wood") >= wood and c.paid.values().reduce(func(a, b): return a + b, 0) == 1, "the others are paid back: %s" % str(c.paid))
	# Supply travels three movement a turn and starts on the turn it is asked for.
	check(sim.SUPPLY_PACE == 3, "pace")
	for i in w.rings(c.at, 4):
		if w.tiles[i].owner >= 0 or w.tiles[i].water: continue
		var u = sim.spawn(0, "Scout", i)
		if sim.establish(u) == "":
			var way = sim.supply_path(u)
			var toil = 0
			for k in range(1, way.size()): toil += sim.move_cost(u, way[k - 1], way[k])
			check(sim.supply_wait(u) == ceili(toil / 3.0) - 1, "%d movement in %d turns" % [toil, sim.supply_wait(u)])
			check(sim.supplied(u) == (toil <= 3), "supplied when it arrives")
		sim.units.erase(u)
	# Every layer is kept, and every one adds to the odds.
	var S = sim.Strata
	var id = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].owner < 0 and w.tiles[i].improvement == "" and not w.tiles[i].has("strata"))[0]
	var last = 0.0
	sim.turn += 200
	for n in 12:
		S.lay(sim, id, S.layer(sim, "Farm" if n % 2 else "Mine", 0, n % 2, "abandoned", 1, n))
		w.tiles[id].strata.back().turn = 1
		var odds = S.chance(sim, w.tiles[id].strata)
		check(odds > last, "layer %d adds nothing" % n)
		last = odds
	check(w.tiles[id].strata.size() == 12 and S.pile(sim, id).size() == 12, "all twelve are there")

func screens():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.choose(0)
	app.open("Setup")
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.cine_then = Callable()
	if app.cine: app.end_cinematic()
	var sim = app.sim
	var p = sim.p
	var w = sim.world
	app.open("Knowledge")
	await rest(3)
	app.tree_focus("Agriculture")
	check(is_instance_valid(app.tree_tip) and app.tree_tip.find_children("*", "Label", true, false).size() >= 5, "a box beside the card")
	await shot("tree", 40)
	app.click_tech("Bronze", Vector2(500, 300))
	check(p.get("ahead", []).is_empty() and app.modal == "Knowledge", "one click only chooses a card")
	app.click_tech("Bronze", Vector2(500, 300))
	check(p.get("ahead", []) == ["Bronze"] and app.modal == "Knowledge", "a second click queues what is far off")
	await rest(3)
	app.tree_focus("Bronze")
	await shot("tree_far", 40)
	app.tree_focus("")
	check(app.tree_tip == null, "and the box goes")
	app.close()
	for k in ["Fire", "Seafaring", "Agriculture", "Shelter", "Pottery", "Domestication", "Construction"]: if k not in p.tech: p.tech.append(k)
	for i in w.tiles.size(): p.seen[i] = true
	var good = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].bio == "Grassland" and w.tiles[i].owner < 0 and not w.waterway(i) and w.tiles[i].river < 0 and not sim.crowded(i) and not sim.post_at(i) and not sim.beside_camp(i) and w.tiles[i].get("natural_id", 0) <= 0 and w.tiles[i].adj.any(func(a): return w.tiles[a].kind == "Shallow ocean") and w.tiles[i].adj.filter(func(a): return w.tiles[a].kind == "Plains" and w.tiles[a].river < 0).size() >= 3)
	var u = sim.troops(0)[0]
	u.at = good[0]
	u.mp = 3
	check(sim.found(u) == "", "camp")
	var c = sim.towns(0)[0]
	c.pop = 4
	c.people = 4.0
	sim.stash(p, "Wood", 40)
	sim.stash(p, "Stone", 40)
	var can = (sim.UNITS.keys() + sim.BUILD.keys()).filter(func(k): return k not in sim.WONDERS and sim.can_queue(k, c)).slice(0, 3)
	for k in can: sim.enqueue(k, c)
	app.update_map(true)
	look(c.at, 4.4)
	app.select(c.at)
	await rest(4)
	check(app.order_rows.size() == [c.job].size() + c.queue.size(), "every order can be taken by hand: %d" % app.order_rows.size())
	if app.order_rows.size() > 2:
		var line = [c.job] + c.queue
		var y = app.order_rows[2].get_global_rect().get_center().y
		var grab = InputEventMouseButton.new()
		grab.button_index = MOUSE_BUTTON_LEFT
		app.order_grip = {"row": app.order_rows[2], "from": 2, "y": y, "ghost": null, "city": c}
		var move = InputEventMouseMotion.new()
		move.button_mask = MOUSE_BUTTON_MASK_LEFT
		move.position = Vector2(100, app.order_rows[0].get_global_rect().position.y - 4)
		app.drag_order(move)
		await shot("drag")
		grab.position = move.position
		app.drag_order(grab)
		check([c.job] + c.queue == [line[2], line[0], line[1]], "dragged: %s" % str([c.job] + c.queue))
	app.make_only(can[0])
	check(c.job == can[0] and c.queue.is_empty(), "a click makes one thing only")
	app.select(-1)
	# The colours of the ring.
	check(app.atlas.hunger(c).size() == 2, "ring")
	await shot("ring", 30)
	if out == "": return
	# Ruins, new and old, and farms through the ages.
	var S = sim.Strata
	var land = w.rings(c.at, 3).keys().filter(func(i): return i != c.at and not w.tiles[i].water and w.tiles[i].kind == "Plains" and w.tiles[i].get("natural_id", 0) <= 0 and not sim.city_at(i))
	var row = [["Oldtown", 5, 3, "home"], ["Farm", 4, 0, "farm"], ["Library", 6, 1, "lore"], ["Battlefield", 4, 1, "war"], ["Fort", 6, 2, "war"], ["Mine", 7, 0, "craft"], ["Reed camp", 0, 1, "home"], ["Temple", 3, 1, "faith"], ["Factory", 9, 1, "craft"], ["Lumber mill", 6, 0, "craft"]]
	sim.turn += 100
	for fresh in [true, false]:
		for k in land.size():
			var e = row[k % row.size()]
			var t = w.tiles[land[k]]
			t.improvement = ""
			t.strata = [S.layer(sim, e[0], 1, e[2], "burned by raiders", 1, e[1], e[3])]
			if not fresh: t.strata[0].turn = 2
		app.update_map(true)
		look(land[0], 2.6)
		await shot("ruins_%s" % ("new" if fresh else "old"), 60)
		look(land[3], 1.7)
		await shot("ruins_%s_near" % ("new" if fresh else "old"), 60)
	u = sim.spawn(0, "Archeologist", land[0])
	for n in 5: w.tiles[land[0]].strata.push_front(S.layer(sim, "Quarter of Oldtown", 1, 1, "built over", 1, n, "home"))
	look(land[0], 3.4)
	app.select(land[0])
	await shot("layers", 20)
	sim.units.erase(u)
	app.select(-1)
	for age in [1, 5, 8, 12]:
		look(land[0], 3.0)
		p.age = age
		for i in land:
			w.tiles[i].erase("strata")
			w.tiles[i].owner = 0
			w.tiles[i].improvement = "Farm" if i != land[1] else "Pasture"
		app.update_map(true)
		await shot("farm_%d" % age, 90)
	for a in w.tiles[c.at].adj: if w.tiles[a].kind == "Shallow ocean": w.tiles[a].improvement = "Fish trap"
	app.update_map(true)
	look(w.tiles[c.at].adj.filter(func(a): return w.tiles[a].kind == "Shallow ocean")[0], 2.8)
	await shot("trap", 90)
