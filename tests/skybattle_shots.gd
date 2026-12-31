extends SceneTree
## Battles beyond the planet, photographed on the real maps.
## OUT=/tmp/shots WHICH=0,1,2 AT=0.9,2.4,4.3 xvfb-run -a godot --path . --fixed-fps 30 --script tests/skybattle_shots.gd
var out = OS.get_environment("OUT")
func _initialize():
	call_deferred("run")
	create_timer(300.0).timeout.connect(func(): quit(1))
func side(name, tone, kind, role, was, now, more = {}):
	var d = {"name": name, "tone": Color(tone), "kind": kind, "role": role, "was": was, "now": now, "force": 1}
	d.merge(more, true)
	return d
func run():
	root.size = Vector2i(1280, 720) if OS.get_environment("BIG") else Vector2i(960, 540)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(1440, 810)
	var sim = load("res://src/simulation.gd").new()
	sim.setup(3, 0, 2, 1, {})
	sim.p.tech = sim.lore.order.duplicate()
	sim.Realms.state(sim.p)
	var sets = [
		["planetary", sim.system.bodies[3].name, side("Rail destroyer", "3f8fd8", "Rail destroyer", "Heavy", 100, 82), side("Boarding sloop", "d8543f", "Boarding sloop", "Raider", 100, 0), "The enemy is destroyed"],
		["stellar", "", side("Escort corvette", "3f8fd8", "Escort corvette", "Light", 100, 100), side("Drift of the Sable Choir", "c05ad0", "Warp frigate", "Heavy", 90, 0, {"base": "Cephalid"}), "The enemy is destroyed"],
		["galactic", "", side("Void dreadnought", "3f8fd8", "Void dreadnought", "Siege", 100, 100), side("Heavy line ship", "e0a03f", "Heavy line ship", "Heavy", 100, 0), "The enemy is destroyed"],
		["planetary", sim.system.bodies[3].name, side("Drone carrier", "3f8fd8", "Drone carrier", "Carrier", 100, 74), side("Orbital station", "d8543f", "Orbital station", "Heavy", 60, 0, {"town": true}), "The station has fallen"]]
	for n in (OS.get_environment("WHICH") if OS.get_environment("WHICH") else "0,1,2").split(","):
		var s = sets[int(n)]
		var v = load("res://src/%s.gd" % {"planetary": "orrery", "stellar": "starmap", "galactic": "webmap"}[s[0]]).new()
		root.add_child(v)
		match s[0]:
			"planetary": v.build(sim.system, sim)
			"stellar": v.build(sim.galaxy, sim)
			_: v.build_web(sim.cosmos, sim)
		v.cam.current = true
		if s[1] == "": s[1] = sim.galaxy.systems[sim.galaxy.home].name if s[0] == "stellar" else "Home galaxy"
		v.selected = s[1]
		for k in 3: await process_frame
		var b = load("res://src/skybattle.gd").new()
		v.distance = 9.0 if s[0] == "stellar" else (26.0 if s[0] == "galactic" else 1.6)
		v.eased = v.distance
		await process_frame
		if not b.setup(v, {"place": s[1], "scale": s[0], "ours": s[2], "theirs": s[3], "words": s[4], "sound": Callable()}): print("NO STAGE")
		for at in (OS.get_environment("AT") if OS.get_environment("AT") else "0.9,2.6,4.35").split(","):
			while is_instance_valid(b) and b.t < float(at): await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(out.path_join("battle%s_%s.jpg" % [n, at]), 0.88)
			print("SHOT ", n, " ", at)
		if is_instance_valid(b): b.finish()
		v.queue_free()
		await process_frame
	quit()
