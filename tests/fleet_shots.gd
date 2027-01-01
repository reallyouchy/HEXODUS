extends SceneTree
## Every craft, work and ship of another people side by side, for looking at.
## ONLY="Star cruiser,Probe" keeps to those, for a closer look.
## OUT=/tmp/shots SHOTS=craft,works,aliens xvfb-run -a godot --path . --fixed-fps 60 --script tests/fleet_shots.gd
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var want = OS.get_environment("SHOTS").split(",") if OS.get_environment("SHOTS") else ["craft", "works", "aliens"]
func _initialize():
	call_deferred("run")
	create_timer(170.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func shot(name):
	for k in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	print("SHOT ", name)
func run():
	root.size = Vector2i(1200, 750)
	var sc = load("res://src/spacescape.gd").new()
	var sim = load("res://src/simulation.gd").new()
	sim.setup(3, 0, 1, 1, {})
	var stage = Node3D.new()
	root.add_child(stage)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("0b0f1a")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("8fa6d0")
	env.environment.ambient_light_energy = 0.32
	stage.add_child(env)
	var sun = DirectionalLight3D.new()
	sun.rotation = Vector3(-0.75, 0.9, 0)
	sun.light_energy = 1.7
	stage.add_child(sun)
	var cam = Camera3D.new()
	cam.fov = 24
	stage.add_child(cam)
	cam.current = true
	var R = sim.Realms
	var sets = {
		"craft": (sim.Armada.AGES.keys() + sim.Armada.CRAFT.keys() + sim.Doom.ARMS.keys() + ["Merchant", "Settler", "Belt privateer", "Star corsair", "Void condottiere", "Rail missile", "Nova torpedo", "Void torpedo"]).map(func(k): return [k, func(): return sc.craft(sc.craft_kind(k), Color("3f8fd8"))]),
		"stations": range(9).map(func(k): return ["Station %d %d" % [k / 3, k % 3], func(): return sc.craft("Station %d %d" % [k / 3, k % 3], Color("3f8fd8"))]),
		"works": R.STRUCTURES.keys().filter(func(k): return k not in ["Space elevator", "Planet ring", "Dreadmoon", "Dyson sphere", "Dyson swarm", "Ringworld", "Stellar engine"]).map(func(k): return [k, func(): return sc.craft(sc.work_kind(k), Color("d8643f"))]),
		"towns": sim.Starfolk.ALL_BASES.map(func(k): return [k, func(): return sc.craft("Town %s %d" % [k, absi(hash(k)) % 3], Color("3fae9a").lerp(Color("c05ad0"), absi(hash(k)) % 100 / 100.0))]),
		"ports": (["Den 0", "Den 1", "Den 2", "Den 3"] + sim.Starfolk.ALL_BASES.slice(0, 8).map(func(k): return "Port " + k) + sim.Starfolk.ALL_BASES.slice(8).map(func(k): return "Seat " + k)).map(func(k): return [k, func(): return sc.craft(k, Color("e08a3a").lerp(Color("5a8af0"), absi(hash(k)) % 100 / 100.0))]),
		"aliens": ["Crystalline", "Swarm", "Floater", "Cephalid", "Radial", "Rooted", "Fungal", "Myriapod", "Serpent", "Machine", "Shelled", "Colossus", "Saurian", "Strider", "Winged", "Mantid"].map(func(k): return [k, func(): return sc.Shipwright.alien(sc, k, Color("3fae9a").lerp(Color("c05ad0"), absi(hash(k)) % 100 / 100.0))])}
	for set_ in want:
		var list = sets[set_]
		if OS.get_environment("ONLY"): list = list.filter(func(e): return e[0] in OS.get_environment("ONLY").split(","))
		var across = 3 if list.size() < 10 else (10 if list.size() > 50 else 7) if list.size() > 18 else 4
		var hold = Node3D.new()
		stage.add_child(hold)
		for j in list.size():
			var m = list[j][1].call()
			hold.add_child(m)
			m.position = Vector3((j % across - (across - 1) / 2.0) * 1.5, -1.12 * int(j / across), 0)
			m.rotation = Vector3(0.42, 0.75, 0) if set_ != "works" else Vector3(0.45, 0.5, 0)
			var l = Label3D.new()
			l.text = list[j][0]
			l.font_size = 22
			l.position = m.position + Vector3(0, -0.52, 0.4)
			hold.add_child(l)
		var rows = ceili(list.size() / float(across))
		var tall = 1.12 * rows
		cam.position = Vector3(0, 0.56 - tall / 2.0, maxf(tall, across * 1.5 * 0.625) * 2.42)
		await shot("fleet_" + set_)
		hold.free()
	quit()
