extends "res://tests/food_names_shots.gd"
## Pictures of what 0.61 changed. OUT is the folder, ONLY a few of: wonders, edge, maps, shield, hazards, dooms, leaders, folk, web, worlds.
func want(n): return OS.get_environment("ONLY") == "" or n in OS.get_environment("ONLY").split(",")
func wait(n): for k in n: await process_frame
func run():
	RenderingServer.render_loop_enabled = false # needs --fixed-fps 60
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.landscape_quality = 1
	app.g.set_quality(1)
	app.unpicked = false
	app.open("Setup")
	app.world_seed = int(OS.get_environment("SEED")) if OS.get_environment("SEED") else 78
	app.launch()
	await ready_()
	app.close()
	var sim = app.sim
	sim.found(app.actor)
	app.dbg_space()
	app.dbg_rich()
	sim.p.age = 12
	app.calm = true
	app.actor = null
	await more(sim)
	print("OK v61_shots")
	quit()
func more(sim):
	if want("wonders"):
		app.open_galaxy()
		await wait(10)
		var sc = app.starmap
		for c in sc.get_children(): if c is Node3D and not c is Camera3D and not c is Light3D and not c is WorldEnvironment: c.visible = false
		app.hud.visible = false
		var stage = Node3D.new()
		sc.add_child(stage)
		var ks = Array(OS.get_environment("KINDS").split(",", false))
		if ks.is_empty(): ks = sim.Realms.WONDERS
		for part in ceili(ks.size() / 8.0):
			for c in stage.get_children(): c.free()
			for j in mini(8, ks.size() - part * 8):
				var k = ks[part * 8 + j]
				var m = sc.craft(sc.work_kind(k), sim.hue(sim.p))
				var hold = Node3D.new()
				stage.add_child(hold)
				hold.add_child(m)
				var box = AABB()
				for q in m.find_children("*", "VisualInstance3D", true, false):
					if q.name.begins_with("Flare"): continue
					box = box.merge(m.global_transform.affine_inverse() * q.global_transform * q.get_aabb())
				hold.scale = Vector3.ONE * 5.2 / maxf(0.01, minf(box.size.length(), 6.0))
				hold.position = Vector3((j % 4 - 1.5) * 5.0, 2.4 - 5.0 * (j / 4), 0)
				print(k, " ", box.size)
				var tag = Label3D.new()
				tag.text = k
				tag.position = hold.position + Vector3(0, -2.4, 1.5)
				tag.pixel_size = 0.012
				tag.no_depth_test = true
				stage.add_child(tag)
			await wait(3)
			var cam = Camera3D.new()
			root.add_child(cam)
			cam.look_at_from_position(Vector3(0, 9, 19), Vector3(0, -0.2, 0))
			cam.fov = 38
			cam.current = true
			await snap("wonders_%d" % part)
			cam.free()
			sc.cam.current = true
		stage.free()
		app.hud.visible = true
		app.open_galaxy()
	if want("edge"):
		app.open_galaxy()
		await wait(20)
		var v = app.starmap
		v.pitch = 0.02
		await wait(10)
		await snap("edge_side")
		v.pitch = 0.6
		await wait(10)
		await snap("edge_tilt")
	if want("maps"):
		app.open_solar()
		await wait(60)
		await snap("map_solar")
		app.open_galaxy()
		await wait(60)
		await snap("map_galaxy")
		app.open_cosmos()
		await wait(60)
		await snap("map_cosmos")
	if want("hazards"):
		app.calm = false
		var ks = Array(OS.get_environment("KINDS").split(",", false))
		if ks.is_empty(): ks = sim.Tempests.KINDS.keys()
		for k in ks:
			var row = sim.Tempests.KINDS[k]
			var place = {"planetary": "Mars", "stellar": sim.galaxy.systems[(sim.galaxy.home + 3) % sim.galaxy.systems.size()].name, "galactic": sim.cosmos.galaxies[2].name}[row[0]]
			if row[0] == "planetary":
				for b in sim.system.bodies: if b.get("kind", "") in row[1]: place = b.name
			app.sky_scene({"kind": k, "scale": row[0], "place": place, "msg": k + " struck " + place, "at": -1})
			var n = 0
			for at in [170, 270, 380]:
				await wait(at - n)
				n = at
				await snap("hazard_%s_%d" % [k.replace(" ", "_").to_lower(), at])
			app.end_cinematic()
			await wait(4)
		app.calm = true
	if want("leaders"):
		var ks = Array(OS.get_environment("KINDS").split(",", false))
		if ks.is_empty(): ks = sim.Aliens.BASES
		for b in ks:
			var folk = sim.Aliens.species(sim, {"name": "Test " + b, "base": b})
			var key = app.Xeno.cast("Test " + b, folk)
			var box = Control.new()
			box.size = Vector2(640, 360)
			app.layer.add_child(box)
			app.calm = false
			app.stage_view(box, 640, 360, key)
			print("STAGE ", key, " ", Time.get_ticks_msec())
			for n in 400:
				await process_frame
				if app.stages.has(key) or n > 200 and not is_instance_valid(app.stage_curtain): break
			await wait(150)
			await snap("leader_%s_a" % b)
			await wait(90)
			await snap("leader_%s_b" % b)
			box.free()
			await wait(3)
