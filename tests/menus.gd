extends SceneTree
## The menu flows, driven by real clicks: governments and policies from the turn button, capital and governors chosen on
## the map, the knowledge tree, what lies behind the figures of the population tab, and the diplomacy window.
## OUT=folder keeps pictures: OUT=/tmp/shots xvfb-run -a godot --path . --fixed-fps 60 --rendering-driver opengl3 --script tests/menus.gd
var app
var faults = 0
var out = OS.get_environment("OUT")
func _initialize():
	call_deferred("run")
	create_timer(400.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func expect(ok, what):
	if not ok:
		faults += 1
		print("FAULT ", what)
func shot(name, n = 6):
	await rest(n)
	if DisplayServer.get_name() == "headless" or not out: return
	# Frames are drawn only for pictures, which needs --fixed-fps. To be dropped if the game gets GPU particles.
	RenderingServer.render_loop_enabled = true
	await rest(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func click(at):
	for down in [true, false]:
		var e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		root.push_input(e, true)
func todo(what): return app.pending().filter(func(t): return t[0] == what)
func city_click(c):
	for k in 400:
		await process_frame
		if app.g.pick(app.g.screen(c.at, 0.0)) == c.at and k > 60: break
	click(app.g.screen(c.at, 0.0))
	await rest(3)
func adds_up(rows, total, what): expect(absf(rows.reduce(func(s, r): return s + r[1], 0.0) - total) < 0.6, what + " does not add up: %s against %s" % [rows, total])

func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.world_seed = 78
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.dbg_rich()
	var sim = app.sim
	var p = sim.p
	p.tech = sim.lore.order.filter(func(k): return sim.lore.nodes[k].age <= 4)
	p.age = 4
	if sim.towns(0).is_empty(): sim.found(sim.units.filter(func(u): return u.owner == 0)[0])
	var first = sim.towns(0)[0]
	for i in range(sim.world.tiles.size()):
		if sim.towns(0).size() >= 3: break
		var d = sim.world.near(first.at, i)
		if d < 3.5 or d > 7.0 or sim.world.tiles[i].water or sim.towns(0).any(func(c): return sim.world.near(c.at, i) < 3.5): continue
		var u = sim.spawn(0, "Settler", i)
		if u == null: continue
		u.at = i
		if sim.found(u): sim.units.erase(u)
	var towns = sim.towns(0)
	expect(towns.size() == 3, "three towns, not %d" % towns.size())
	for j in towns.size():
		towns[j].pop = 9 - 2 * j
		towns[j].people = float(towns[j].pop)
		towns[j].census = towns[j].pop
		towns[j].born = -20
		towns[j].built.append_array(["Market", "Library", "City walls"].slice(j))
	sim.units = sim.units.filter(func(u): return u.owner != 0)
	sim.refresh_vision(p)
	app.close()
	app.select(-1)
	# A new government waits for the turn button and never opens a window by itself.
	p.gov = "Oligarchy"
	p.lock = 0
	p.gov_offer = ["Monarchy"]
	p.gov_free = sim.turn + 1
	p.policy_free = sim.turn + 1
	app.rebuild()
	expect(app.modal == "" and todo("Government and policies").size() == 1, "the turn button asks for a government")
	expect(not todo("New government") and not todo("Choose government") and not todo("Review policies"), "no other prompt for it")
	app.gov_tab = "Governors"
	todo("Government and policies")[0][2].call()
	expect(app.modal == "Government" and app.gov_tab == "Government", "it opens the Government tab")
	await shot("1_choose_government")
	# Policies open on that tab too, at the top of the list.
	app.city_scroll = 300
	app.close()
	app.gov_tab = "Governors"
	todo("Government and policies")[0][2].call()
	await rest(4)
	expect(app.modal == "Government" and app.gov_tab == "Government" and app.city_scroll == 0, "policies open at the top, not at %s" % app.city_scroll)
	app.keep_government()
	expect(not todo("Choose government") and not todo("Government and policies") and p.gov == "Oligarchy", "keeping it ends the question")
	# A change of government offers a new capital with a red mark, and leads to the map only when asked.
	p.gov_offer = ["Monarchy"]
	if "Stirrup" not in p.tech: p.tech.append("Stirrup")
	app.set_gov("Monarchy")
	expect(p.gov == "Monarchy" and not app.seating is String, "nothing asks for a capital unasked")
	expect(app.capital_waits() and app.news("Government"), "the red mark shows that the capital may move")
	app.pick_seat("capital")
	expect(app.modal == "" and app.seating is String, "the button leads to the map")
	await shot("2_choose_capital", 90)
	await city_click(towns[1])
	expect(sim.is_capital(towns[1]) and app.seating == null, "a click moves the capital")
	expect(not app.capital_waits(), "the mark goes once the capital is chosen")
	# Governors as well.
	if p.governors.is_empty(): sim.Governors.recruit(sim, p)
	app.governor_pick = 0
	app.to_government("Governors")
	await shot("3_governors", 60)
	var who = p.governors[0]
	var pick = app.hud.find_child("PickCity", true, false)
	click(pick.get_global_rect().get_center())
	await rest(3)
	expect(app.seating == who and app.modal == "", "the map asks for a city")
	await shot("4_place_governor", 90)
	await city_click(towns[2])
	expect(who.city == towns[2].at and app.seating == null, "a click posts the governor")
	app.pick_seat(who)
	app.leave_seat()
	expect(app.modal == "Government" and app.gov_tab == "Governors" and who.city == towns[2].at, "cancel changes nothing")
	app.close()
	# The population tab.
	var c = towns[0]
	var R = load("res://src/ui/reasons.gd")
	for bad in [false, true]:
		if bad:
			c.pollution = 30.0
			c.agitated = sim.turn + 5
			c.plague = sim.turn + 4
			c.hp = 60
		var g = R.growth(sim, c)
		adds_up(g.born, g.births, "births")
		adds_up(g.dead, g.deaths, "deaths")
		adds_up(R.health(sim, c), sim.health(c), "health")
		adds_up(R.happiness(sim, c), sim.society.happiness(sim, c), "happiness")
		adds_up(R.crime(sim, c), sim.society.crime(sim, c), "crime")
		adds_up(R.defense(sim, c), sim.Siege.strength(sim, c), "defense")
		adds_up(R.armor(sim, c), sim.armor_of(c), "armor")
		adds_up(R.border(sim, c), sim.border_rate(c), "border")
		for e in [["health", R.health(sim, c)], ["happiness", R.happiness(sim, c)], ["crime", R.crime(sim, c)], ["births", g.born], ["deaths", g.dead], ["defense", R.defense(sim, c)]]: expect(not e[1].any(func(r): return r[0] == "Other"), e[0] + " has a part without a name: %s" % [e[1]])
	for k in ["pollution", "agitated", "plague"]: c.erase(k)
	c.hp = 100
	app.focus_city(c)
	app.city_tab = "Population"
	app.city_scroll = 0
	app.rebuild()
	await shot("5_population", 60)
	app.folk_open["Population growth"] = false
	app.rebuild()
	await rest(3)
	var row = app.hud.find_child("Happiness", true, false)
	click(row.get_global_rect().get_center())
	await rest(3)
	expect(app.folk_open.get("Happiness", false), "a click unfolds a figure")
	await shot("6_population_happiness")
	p.tech = sim.lore.order.duplicate()
	for name in ["Loyalty", "Health", "Crime", "Attraction", "Migration", "Culture", "Religion", "At work", "Water", "Defence", "Governor", "Border", "Upkeep", "Energy", "Grid"]: app.folk_open[name] = true
	app.rebuild()
	await rest(3)
	for k in 2:
		app.city_scroll = k * 900
		app.rebuild()
		await shot("7_population_all%d" % k)
	app.folk_open = {"Population growth": true}
	p.tech = sim.lore.order.filter(func(k): return sim.lore.nodes[k].age <= 4)
	app.select(-1)
	# The tree: one click brings a card to the middle, two researches it.
	app.open("Knowledge")
	await rest(3)
	var pane = Rect2(app.tree_canvas.get_parent().get_global_rect())
	# Every card used here is first brought near a corner of the window.
	var corner = func(k):
		app.slide_tree(Vector2(260, 180) - (app.tree_map.pos[k] + Vector2.ONE * sim.lore.CARD * 0.5) * app.tree_zoom)
		return app.tree_cards[k][0].get_global_rect().get_center()
	var ready = app.ready_techs().filter(func(k): return k != p.target and k != app.tree_sel)
	var t = ready[0]
	var at = corner.call(t)
	var from = app.tree_pan
	click(at)
	await process_frame
	expect(app.modal == "Knowledge" and app.tree_sel == t and app.tree_pan.distance_to(from) < 200.0, "it starts to slide")
	var limit = Time.get_ticks_msec() + 10000
	while app.tree_slide.is_valid() and Time.get_ticks_msec() < limit: await process_frame
	expect(app.tree_cards[t][0].get_global_rect().get_center().distance_to(pane.get_center()) < 3.0, "the card is in the middle, not at %s" % app.tree_cards[t][0].get_global_rect().get_center())
	await shot("8_tree")
	click(pane.get_center())
	await rest(2)
	expect(p.target == t and app.modal == "", "a second click researches it")
	# Two quick clicks in one place, while the card slides off.
	app.open("Knowledge")
	await rest(3)
	t = ready[1]
	at = corner.call(t)
	click(at)
	await rest(4)
	click(at)
	await rest(2)
	expect(p.target == t, "a double click researches it")
	# One click on the card that is already chosen only brings it to the middle.
	app.tree_sel = ""
	app.open("Knowledge")
	await rest(3)
	var held = app.tree_sel
	click(corner.call(held))
	await rest(2)
	expect(app.modal == "Knowledge", "one click never researches")
	app.close()
	# Diplomacy before the council sits, the intelligence tab, and the council in session.
	for u in sim.units.duplicate(): if u.owner > 0 and sim.towns(u.owner).is_empty() and u.kind in ["Settler", "Founder", "Hunter-gatherer"]:
		sim.active = u.owner
		sim.p = sim.players[u.owner]
		sim.found(u)
	sim.active = 0
	sim.p = p
	for q in sim.posts: p.seen[q.at] = true
	app.dbg_meet()
	app.city_scroll = 300
	app.open("Diplomacy")
	await shot("9_diplomacy", 30)
	var words = app.hud.find_children("*", "Label", true, false).map(func(l): return l.text)
	expect(not words.any(func(w): return "Click a face" in w or "not yet in session" in w or "Industrial age" in w), "the old lines are gone")
	click(Vector2(80 + 28 + 142 + 68, 13 + 18 + 17))
	await rest(3)
	expect(app.modal == "Intelligence", "the tab opens intelligence, not " + app.modal)
	await shot("10_intelligence", 30)
	for f in sim.players: f.age = sim.statecraft.COUNCIL_AGE
	p.tech = sim.lore.order.duplicate()
	app.open("Diplomacy")
	expect(sim.statecraft.congress_open(sim), "the council sits")
	expect(app.hud.find_children("*", "Label", true, false).any(func(l): return l.text.begins_with("Next session")), "its votes stand under the hall")
	await shot("11_council", 30)
	app.city_scroll = 420
	app.rebuild()
	await shot("12_council_votes", 30)
	print("%s • menus, %d faults" % ["PASS" if faults == 0 else "FAILED", faults])
	RenderingServer.render_loop_enabled = true
	app.queue_free()
	await rest(6)
	quit(mini(1, faults))
