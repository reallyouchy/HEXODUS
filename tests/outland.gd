extends SceneTree
## The ground of another world played with the interface of home: landing settlers, founding, the city menu, changing the
## land, the turn button and the way back.
## OUT=/tmp/shots xvfb-run -a godot --path . --fixed-fps 60 --script tests/outland.gd   Headless checks the rules only.
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
func _initialize():
	call_deferred("run")
	create_timer(500.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, n = 20):
	await rest(n if DisplayServer.get_name() != "headless" else 2)
	if DisplayServer.get_name() == "headless": return
	if is_instance_valid(app.notice): app.notice.queue_free()
	RenderingServer.render_loop_enabled = true
	await rest(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.9)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func check(ok, what):
	if not ok:
		print("ERROR: failed ", what)
		quit(1)
	assert(ok)
func named(n, from = null):
	for c in (from if from else app.hud).get_children():
		if c.name == n and not c.is_queued_for_deletion(): return c
		var got = named(n, c)
		if got: return got
	return null
func says(words, from = null):
	for c in (from if from else app.hud).get_children():
		if c.is_queued_for_deletion(): continue
		if (c is Button or c is Label) and words in c.text or says(words, c): return true
	return false
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.space = {"outset": 3, "spread": 1, "home_look": 1, "ports": 2, "corsairs": 2}
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.debug_on = false
	var sim = app.sim
	var p = sim.p
	var D = app.SpaceDebug
	for t in sim.lore.order: if t not in p.tech: p.tech.append(t)
	var place = "Ember"
	D.spawn(app, 0, "Settler", "planetary", place)
	D.spawn(app, 0, "Settler", "planetary", place)
	for m in ["Aluminium", "Components", "Energy"]: sim.Realms.put(sim, p, place, m, 300)
	# Electricity is made each turn, not stored: a swarm round the sun powers the work on the land.
	sim.Realms.state(p).built["Star"] = ["Dyson swarm"]
	var s = p.realm.fleet.back()
	app.fly_to("planetary", place)
	app.settle_down(s)
	check(app.mode == "surface" and app.fleet_here() == s and app.surf_tile >= 0, "settlers stand on the ground")
	check(not says("World engineering"), "no panel of its own")
	check(named("FleetCommands") != null and named("Clock") != null and says("Unit needs orders"), "the bar, the unit and the turn button")
	app.surface.distance = 9.0
	app.surface.range_now = 9.0
	await shot("ground_settlers", 400)
	var at = app.surf_tile
	app.settle_here()
	check(sim.outposts(p, place) == [at] and app.town_sel == at, "the town stands and its menu is open")
	check(sim.worlds(p)[place].names.has(at), "it has a name")
	check(named("PlacePanel") != null and named("PlaceStores") != null, "city menu and stores")
	app.surface.focus(at, true)
	await shot("ground_town", 60)
	app.city_scroll = 0
	check(says("Sky dome") and not says("Raise hills") and not says("Thicken the air"), "the town can raise a sky dome, and whole worlds are left to the station")
	app.shape_land("Air", "Raise a sky dome")
	check(app.outland.marks.has(at), "a dome can stand on the town")
	app.engineer("Air", "Raise a sky dome", at)
	sim.turn += 4
	sim.engineer_turn(p)
	app.place_habitats()
	app.pick_town(at)
	check(says("Raise hills") and says("Plant forest"), "the land under the dome is the town's to shape")
	app.city_scroll = 1150
	app.shape_land("Land", "Raise mountains")
	check(app.outland.marks.size() > 5, "tiles are marked")
	await shot("ground_marks", 20)
	var spot = app.outland.marks.keys()[1]
	app.engineer("Land", "Raise mountains", spot)
	check(sim.worlds(p)[place].tasks.any(func(t): return t.get("tile", -1) == spot) and app.shaping == [], "the work is laid on the tile")
	sim.Realms.state(p).built[place] = sim.Realms.stands(p, place) + ["Atmosphere plant"]
	check(sim.engineer(place, "Air", "Thicken") == "", "the station begins on the air " + sim.engineer_check(place, "Air", "Thicken"))
	check(sim.worlds(p)[place].tasks.any(func(t): return t.kind == "Air" and not t.has("tile")), "the whole world")
	await shot("ground_working", 20)
	# The turn passes without leaving the ground. The other settlers still want orders first.
	check(app.ground_todo()[0] == "Unit needs orders", "the second settlers wait")
	app.ground_next()
	check(app.fleet_here() != null, "they are taken in hand")
	while app.waiting_settlers(): app.ground_skip()
	app.fleet_sel = -1
	check(app.ground_todo() == [] , "nothing more to do")
	var turn = sim.turn
	app.ground_next()
	check(sim.turn == turn + 1 and app.mode == "surface", "a turn on the ground")
	for k in 7:
		app.modal = ""
		app.space_turn()
	check(sim.worlds(p)[place].get("patch", {}).get(spot, {}).get("land", "") == "Raise mountains" and app.surface.w.tiles[spot].kind == "Mountains", "the land has changed")
	check(app.mode == "surface", "still there")
	app.modal = ""
	app.pick_town(at)
	app.city_tab = "Population"
	app.rebuild()
	await shot("ground_people", 420)
	# Every way out leaves the ground behind.
	app.open_galaxy()
	check(not app.surface.visible and app.mode == "galaxy", "out by the maps")
	app.fly_to("planetary", place)
	app.open_surface(place)
	app.go_home()
	check(not app.surface.visible and app.mode == "play" and app.g.visible, "home")
	app.fly_to("planetary", place)
	app.open_surface(place)
	app.close_surface()
	check(app.mode == "solar" and app.body_sel == place, "back in orbit")
	print("PASS • outland")
	quit()
