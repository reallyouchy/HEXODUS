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
	if want("realm"):
		var p = sim.p
		var F = sim.Starfolk
		var home = sim.galaxy.systems[sim.galaxy.home]
		# Six stars nearest to home are ours, and one of them stands under a shield.
		var near = sim.galaxy.inside(home.get("in", "Home galaxy")).duplicate()
		near.sort_custom(func(a, b): return a.pos.distance_to(home.pos) < b.pos.distance_to(home.pos))
		for k in 7: p.realm.claims[near[k].name] = sim.turn; p.stars.probed[near[k].name] = sim.turn
		for b in sim.system.bodies: if b.name in ["Mars", "Venus", "Jupiter"]: p.realm.claims[b.name] = sim.turn
		p.realm.built[near[1].name] = ["Star shield"]
		p.realm.built[sim.system.home_body()] = ["Deflector array"]
		F.muster(sim)
		var who = ""
		for n in F.ours(sim, "stellar"):
			var e = F.row(sim, n)
			if e.kind == "empire" and F.age(sim, n) >= 12 and (who == "" or e.stars.size() > F.row(sim, who).stars.size()): who = n
		var e = F.row(sim, who)
		F.contact(sim, p, who)
		var seat = sim.galaxy.systems.filter(func(x): return x.name == e.seat)[0]
		var theirs = sim.galaxy.inside(seat.get("in", "Home galaxy")).duplicate()
		theirs.sort_custom(func(a, b): return a.pos.distance_to(seat.pos) < b.pos.distance_to(seat.pos))
		e.stars = theirs.slice(0, 6).map(func(x): return x.name)
		for k in e.stars + [e.seat]: p.stars.probed[k] = sim.turn
		for d in ["Escort corvette", "Star cruiser", "Star carrier"]: F.launch(sim, who, d)
		print("EMPIRE ", who, " ", e.stars.size(), " ", F.body(sim, who).base)
		app.open_solar()
		await wait(60)
		await snap("realm_solar")
		app.orrery.strike(sim.system.home_body())
		await wait(14)
		await snap("realm_solar_struck")
		p.realm.built[sim.system.home_body()] = ["Solar array"]
		app.open_solar()
		await wait(40)
		await snap("realm_array")
		app.orrery.distance = 60.0
		await wait(50)
		await snap("realm_wide")
		app.open_galaxy()
		await wait(60)
		await snap("realm_galaxy")
		app.pick_place(near[1].name)
		await wait(60)
		app.starmap.strike(near[1].name)
		await wait(14)
		await snap("realm_galaxy_struck")
		app.pick_place(e.seat)
		await wait(80)
		await snap("realm_empire")
		app.audience_for(F.id_of(sim, who))
		await wait(150)
		await snap("realm_leader")
		app.Foreign.sit(app)
		await wait(20)
		await snap("realm_table")
	if want("twilight"):
		for sys in sim.galaxy.systems:
			var sky = sim.sky(sys.name)
			if sky == null: continue
			var ring = sky.bodies.filter(func(b): return b.get("nature", {}).get("ring", false))
			if ring.is_empty(): continue
			print("RING ", ring[0].name, " at ", sys.name, " ", ring[0].nature.words)
			sim.p.stars.probed[sys.name] = sim.turn
			sim.p.space.probed[ring[0].name] = sim.turn
			app.enter_system(sys.name)
			app.pick_place(ring[0].name)
			await wait(80)
			await snap("twilight_orbit")
			app.open_surface(ring[0].name)
			await wait(60)
			await snap("twilight_ground")
			break
	if want("banks"):
		# Rivers through a desert at home, from close by.
		app.dbg_full()
		app.hud.visible = false
		var many = sim.world.tiles.filter(func(t): return t.bio == "Desert" and t.river >= 0 and not t.has("natural_id"))
		print("DESERT RIVERS ", many.size())
		for k in mini(2, many.size()):
			var t = many[(k * 7) % many.size()]
			app.g.focus(sim.world.tiles.find(t), true)
			app.g.distance = 2.6
			app.g.range_now = 2.6
			await wait(50)
			await snap("bank_%d" % k)
	if want("rise"):
		# Every wonder of space goes up before the eye of whoever built it.
		app.calm = false
		var ks = Array(OS.get_environment("KINDS").split(",", false))
		if ks.is_empty(): ks = sim.Realms.WONDERS
		for k in ks:
			var scale = sim.Realms.STRUCTURES[k][0]
			var place = sim.system.home_body() if scale == "planetary" else (sim.galaxy.systems[sim.galaxy.home].name if scale == "stellar" else "Home galaxy")
			if k in load("res://src/grandworks.gd").AROUND: place = "Core"
			if not sim.p.realm.built.has(place): sim.p.realm.built[place] = []
			sim.p.realm.built[place].append(k)
			app.megawork_scene(place, k)
			var n = 0
			for at in [120, 330]:
				await wait(at - n)
				n = at
				await snap("rise_%s_%d" % [k.replace(" ", "_").to_lower(), at])
			app.end_cinematic()
			await wait(4)
