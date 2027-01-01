extends SceneTree
## The maps of space as they are played, with fleets, works, neighbours and a fight on them.
## OUT=/tmp/shots SHOTS=belt,home,fight,folk xvfb-run -a godot --path . --fixed-fps 60 --script tests/realm_shots.gd
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var want = OS.get_environment("SHOTS").split(",") if OS.get_environment("SHOTS") else ["belt", "home", "fight", "folk"]
var app
func _initialize():
	call_deferred("run")
	create_timer(170.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, wait = 10):
	await rest(wait)
	RenderingServer.render_loop_enabled = true
	for k in 3: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func aim(m, name, far, pitch = 0.4, off = Vector3.ZERO):
	m.set_process(false)
	var at = m.nodes[name].global_position + off if name is String else name
	# From the side the light comes from.
	var turn = atan2(-at.x, -at.z) + 0.7 if at.length() > 1.0 else 0.6
	m.cam.global_position = at + Vector3(sin(turn) * cos(pitch), sin(pitch), cos(turn) * cos(pitch)) * far
	m.cam.look_at(at)
	if m.get("marker"): m.marker.visible = false
func run():
	seed(7)
	root.size = Vector2i(1200, 675)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.dbg_rich()
	var sim = app.sim
	sim.p.tech = sim.lore.order.duplicate()
	for k in ["Satellite", "Moon landing", "Orbital station"]: if k not in sim.p.projects: sim.p.projects.append(k)
	var home = sim.system.home_body()
	app.open_solar()
	app.hud.visible = false
	var o = app.orrery
	if "belt" in want:
		var hub = o.nodes[sim.system.part("Belt")]
		aim(o, hub.global_position, 2.2, 0.25)
		await shot("realm_belt", 20)
		aim(o, hub.global_position, 9.0, 0.3)
		await shot("realm_belt_far", 4)
		o.set_process(true)
	if "home" in want or "fight" in want:
		for k in ["Orbital fleet", "Siege monitor", "Belt privateer", "Patrol cutter", "Rail missile"]: app.SpaceDebug.spawn(app, 0, k, "planetary", home)
		o.furnish()
		await rest(10)
	if "home" in want:
		o.selected = home
		aim(o, home, o.size_of(home) * 5.0, 0.35)
		await shot("realm_home", 20)
	if "fight" in want:
		var j = 0
		for kind in ["Light", "Medium", "Heavy", "Siege", "Ballistic", "Raider"]:
			o.arms = {"mine": kind, "theirs": "Heavy"} if o.get("arms") is Dictionary else kind
			aim(o, home, o.size_of(home) * 5.0, 0.35)
			o.strike(home)
			await rest(28)
			await shot("realm_fight_" + kind, 8)
			await rest(120)
	if "folk" in want:
		app.open_galaxy()
		app.hud.visible = false
		var m = app.starmap
		var F = sim.Starfolk
		if F.all(sim).is_empty(): F.muster(sim)
		print(F.all(sim).keys())
		for name in F.all(sim):
			var e = F.row(sim, name)
			F.contact(sim, sim.p, name)
			for k in [e.seat] + e.stars: sim.p.stars.probed[k] = true
		app.rebuild()
		m.refresh()
		await rest(10)
		var done = {}
		for name in F.all(sim):
			var e = F.row(sim, name)
			if e.scale != "stellar" or done.get(e.kind, 0) > 1 or not m.nodes.has(e.seat): continue
			done[e.kind] = done.get(e.kind, 0) + 1
			aim(m, e.seat, 3.6, 0.35, Vector3(0, 0, 0.6))
			await shot("realm_folk_%s%d" % [e.kind, done[e.kind]], 6)
	quit()
