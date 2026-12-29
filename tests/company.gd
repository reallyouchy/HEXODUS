extends SceneTree
## The company in the running game: quick changes of partner, the great people's row and visits, a governor through
## every age, save and load, silence and reduced motion. OUT=dir also keeps pictures; SIZE sets the window; ONLY picks parts.
const Troupe = preload("res://src/cast.gd")
var app
var wrong = []
func expect(ok, words):
	if not ok:
		wrong.append(words)
		print("  FAULT ", words)
func _initialize(): call_deferred("run")
func snap(n):
	if not OS.has_environment("OUT"): return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("OUT").path_join(n + ".png"))
func frames(n): for i in n: await process_frame
func settle(key):
	var till = Time.get_ticks_msec() + 25000
	while Time.get_ticks_msec() < till and not (app.stages.has(key) and is_instance_valid(app.court) and app.stages[key].court == app.court): await process_frame
	return app.stages.has(key) and app.stages[key].court == app.court
func part(n): return not OS.has_environment("ONLY") or n in OS.get_environment("ONLY").split(",")

func run():
	var size = OS.get_environment("SIZE") if OS.has_environment("SIZE") else "1440x810"
	root.size = Vector2i(int(size.get_slice("x", 0)), int(size.get_slice("x", 1)))
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	# The world outside is drawn plainly, so the time goes to the halls.
	app.set_preset(0)
	app.set_visual("rulers", 1)
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.start_campaign()
	while app.mode != "play": await process_frame
	await frames(20)
	var sim = app.sim
	var me = sim.p
	if part("switch"): await switching(sim)
	if part("people"): await greats(sim, me)
	if part("governor"): await posted(sim, me)
	if part("quiet"): await quiet(sim)
	print("COMPANY ", "PASS" if wrong.is_empty() else "%d faults" % wrong.size())
	quit(0 if wrong.is_empty() else 1)

## Tyre, Byblos, a clan and a ruler asked for faster than any of them can load: only the last may appear.
func switching(sim):
	var n = sim.players.size()
	var row = func(type, name): return (sim.Clans.STATES if type == "Envoy" else sim.Clans.CLANS).map(func(r): return r[0]).find(name)
	var asked = []
	for want in [["Envoy", "Tyre"], ["Envoy", "Byblos"], ["Warden", "Sea wolves"]]:
		var i = sim.posts.find_custom(func(q): return q.type == want[0] and not q.get("fallen", false) and not asked.has(q))
		if i < 0:
			expect(false, "The world has no " + want[0])
			continue
		sim.posts[i].trait = row.call(want[0], want[1])
		asked.append(sim.posts[i])
	for q in asked:
		app.audience_for(n + sim.posts.find(q))
		await frames(3)
	app.audience_for(1)
	var key = sim.CIVS[sim.players[1].civ][6]
	expect(await settle(key), "The ruler asked for last never came")
	expect(app.stage_want == key, "The hall waits for " + app.stage_want)
	await frames(90)
	expect(app.stage_host.get_children().filter(func(c): return c is SubViewportContainer).size() == 1, "Two scenes stand in one hall")
	for q in asked:
		var own = Troupe.of_post(sim, q)
		app.audience_for(n + sim.posts.find(q))
		expect(await settle(own), own + " never came")
		expect(app.director.key == own, own + " was drawn as " + str(app.director.key))
		expect(app.court_mood == "", own + " took on another's mood")
		app.court_mood = "Angry"
		await create_timer(2.0).timeout
		await snap(own)
	expect(app.stages.size() <= 4, "%d halls are kept" % app.stages.size())
	app.close()
	await frames(2)
	expect(app.Foley.on == "", "The sounds of a hall go on after it is left")

func greats(sim, me):
	me.age = 6
	app.open("Legends")
	await frames(5)
	var bars_ = app.hud.find_children("*", "ScrollContainer", true, false)
	var slider = bars_[-1]
	slider.scroll_horizontal = 4000
	await frames(4)
	var at = slider.scroll_horizontal
	expect(at > 3000, "The row of great people does not scroll")
	await snap("legends")
	# Cards in sight move, those out of sight hold nothing, and the setting and reduced motion are kept.
	var moving = func(): return app.hud.find_children("*", "TextureRect", true, false).filter(func(n): return "sheet" in n and n.sheet != null).size()
	app.g.visuals.cards = 2
	app.rebuild()
	await create_timer(4.0).timeout
	expect(moving.call() in range(3, 8), "%d cards move" % moving.call())
	expect(app.hud.find_children("*", "TextureRect", true, false).all(func(n): return not ("sheet" in n) or n.sheet == null or n.stretch_mode == TextureRect.STRETCH_SCALE), "A moving card is cropped twice")
	await snap("legends_live")
	app.g.visuals.cards = 0
	app.rebuild()
	await create_timer(1.0).timeout
	expect(moving.call() == 0, "Cards move though they are set to be still")
	app.g.visuals.cards = 2
	app.calm = true
	app.rebuild()
	await create_timer(1.0).timeout
	expect(moving.call() == 0, "Cards move under reduced motion")
	app.calm = false
	expect(app.stage_want == "" or not app.stage_want.begins_with("Gp"), "The cards already call for a scene")
	# Pass answers on the card. Each one claimed arrives in a scene of their own, and the cards come back after it.
	var hopes = ["Homer", "Sappho", "Leonardo da Vinci", "Mae Jemison"]
	me.claims = hopes.duplicate()
	app.pass_person("Homer")
	expect("Homer" not in me.claims and app.modal == "Legends", "Pass did not answer on the card")
	for k in hopes.slice(1):
		app.open("Legends")
		app.welcome_person(k)
		expect(k in me.people, "Claim did nothing for " + k)
		expect(app.modal == "Person", k + " did not get a scene")
		var key = Troupe.of_person(k)
		expect(await settle(key), k + " never came")
		await create_timer(3.4).timeout
		await snap("claimed_" + key)
		var on = app.hud.find_children("*", "Button", true, false).filter(func(b): return b.text == "Continue")
		expect(on.size() == 1, "No way on from the scene of " + k)
		if on: on[0].pressed.emit()
		await frames(4)
		expect(app.modal == "Legends", "The cards did not come back after " + k)
	app.close()

func posted(sim, me):
	if me.gov == "": me.gov = sim.GOVS.keys()[0]
	me.gov_seats = 3
	while sim.Governors.list(me).size() < 3:
		var msg = sim.Governors.recruit(sim, me)
		if msg:
			expect(false, "No governor: " + msg)
			break
	var names = me.governors.map(func(g): return g.name)
	app.gov_tab = "Governors"
	app.governor_pick = 0
	for a in 15:
		me.age = a
		app.open("Government")
		var key = Troupe.of_governor(names[0], a)
		expect(app.stage_want == key, "In age %d the hall waits for %s" % [a, app.stage_want])
		expect(await settle(key), key + " never came")
		await create_timer(0.7).timeout
		if a % 3 == 1: await snap("gov_%02d" % a)
	expect(app.stages.size() <= 4, "%d halls are kept" % app.stages.size())
	me.age = 4
	# A posting, another governor, a save, and back.
	var town = sim.towns(me.id)
	if town: sim.Governors.post(sim, me, me.governors[1], town[0])
	app.governor_pick = 1
	app.rebuild()
	expect(await settle(Troupe.of_governor(names[1], 4)), "The second governor never came")
	await snap("gov_posted")
	app.close()
	sim.save_game("company_test")
	me.age = 9
	sim.load_game("company_test")
	expect(sim.p.age == 4 and sim.p.governors[0].name == names[0], "The save lost a governor or an age")
	app.open("Government")
	expect(app.stage_want == Troupe.of_governor(sim.p.governors[app.governor_pick].name, 4), "After loading, the hall waits for " + app.stage_want)
	# Another player's screen shows their own age.
	var other = sim.players[1]
	other.age = 2
	other.governors = me.governors.duplicate(true)
	var was = sim.active
	sim.active = 1
	sim.p = other
	app.rebuild()
	expect(app.stage_want == Troupe.of_governor(other.governors[app.governor_pick].name, 2), "A change of player kept " + app.stage_want)
	sim.active = was
	sim.p = sim.players[was]
	app.close()

func quiet(sim):
	app.vol_amb = 0.0
	app.vol_fx = 0.0
	app.calm = true
	app.audience_for(1)
	var key = sim.CIVS[sim.players[1].civ][6]
	expect(await settle(key), key + " never came")
	await frames(10)
	var F = app.Foley
	expect(not (is_instance_valid(F.bed) and F.bed.playing) and not (is_instance_valid(F.hand) and F.hand.playing), "Muted, and still something sounds")
	expect(app.opening <= 0.0, "Reduced motion still opens on the work")
	var a = app.stage_cam.global_transform
	await create_timer(1.0).timeout
	expect(a.origin.distance_to(app.stage_cam.global_position) < 0.004, "The camera drifts under reduced motion")
	app.calm = false
	app.close()
