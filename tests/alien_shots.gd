extends SceneTree
## Stills of the life of other stars, of star systems and of the wonders of space, and a check that no worlds touch.
## OUT=/tmp/shots SHOTS=life,worlds,skies,feats,turn,map,home WORLD=1 xvfb-run -a godot --path . --script tests/alien_shots.gd
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var want = OS.get_environment("SHOTS").split(",") if OS.get_environment("SHOTS") else ["life", "worlds", "skies", "feats"]
func _initialize():
	call_deferred("run")
	create_timer(170.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
# Frames that nobody looks at are not drawn. Run with --fixed-fps 60, as they are then very short.
func shot(name, n = 3):
	await rest(n)
	if DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true
	for k in 3: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.9)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)

## Every model side by side in the light of a portrait.
func gallery():
	var A = load("res://src/aliens.gd")
	var stage = Node3D.new()
	root.add_child(stage)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("2a3644")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("c8d2e4")
	env.environment.ambient_light_energy = 0.5
	stage.add_child(env)
	var sun = DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.6, 0)
	sun.light_energy = 1.3
	stage.add_child(sun)
	var cam = Camera3D.new()
	stage.add_child(cam)
	cam.fov = 24
	cam.current = true
	var sp = {"skin": Color("7d8f9a"), "trim": Color("a2543c"), "bone": Color("dcc48c"), "wide": 1.0, "tall": 1.0}
	A.figure({"base": "Strider", "skin": sp.skin, "trim": sp.trim, "wide": 1.0, "tall": 1.0})
	for set_ in ["beasts", "folk", "plants"]:
		var hold = Node3D.new()
		stage.add_child(hold)
		var keys = A.BEASTS if set_ == "beasts" else (A.BASES if set_ == "folk" else range(A.TREES + A.BLOOMS))
		var across = 4 if set_ == "folk" else (6 if set_ == "beasts" else 8)
		for j in keys.size():
			var m
			if set_ == "folk":
				sp.base = keys[j]
				m = A.figure(sp)
			else:
				m = MeshInstance3D.new()
				var row = A.SCHEMES[(j * 5) % A.SCHEMES.size()].map(func(c): return Color(c))
				m.mesh = A.dress(keys[j], row[8], row[2], row[5]) if set_ == "beasts" else A.dress("Xeno %d" % j if j < A.TREES else "Bloom %d" % (j - A.TREES), row[0], row[2], row[3])
				m.material_override = A.paint
				m.scale = Vector3.ONE * (15.0 if set_ == "beasts" else 0.75)
			hold.add_child(m)
			m.position = Vector3((j % across - (across - 1) / 2.0) * 1.35, -1.25 * int(j / across), 0)
			m.rotation.y = 0.6
		var tall = 1.25 * ceil(keys.size() / float(across))
		cam.position = Vector3(0, 1.3 - tall / 2.0 + 0.6, maxf(tall, across * 1.35 * 0.5625) * 2.55)
		cam.look_at(Vector3(0, 1.0 - tall / 2.0, 0))
		await shot("life_" + set_)
		hold.free()
	stage.free()

## Down over the country that is most of one kind.
func look(globe, kinds):
	var best = -1.0
	for t in globe.w.tiles:
		if t.water or t.kind != "Plains" or absf(t.p.y) > 0.6: continue
		var n = float(t.bio in kinds) * 3.0
		for j in t.adj: n += float(globe.w.tiles[j].bio in kinds and not globe.w.tiles[j].water)
		if n > best:
			best = n
			globe.lat = asin(t.p.y) - 0.02
			globe.lon = atan2(t.p.x, t.p.z)
	globe.distance = 2.4
	globe.range_now = 2.4
	await rest(3)
	globe.reveal_now(9000)

## In every star system, with and without a ringworld, nothing that moves ever touches anything else.
func lanes(sim):
	var hits = 0
	var least = INF
	var skies = [sim.system]
	var real = sim.system.get_script().new()
	real.generate(1, true)
	skies.append(real)
	for row in sim.galaxy.systems: if sim.galaxy.find(row.name) != sim.galaxy.home: skies.append(sim.sky(row.name))
	for sky in skies:
		for ring in [false, true]:
			sky.lay_out(ring)
			for turn in range(0, 400 if sky.own else 60, 1 if sky.own else 3):
				var all = [[sky.key, Vector3.ZERO, 1.7, ""]]
				for b in sky.bodies:
					if b.kind == "Belt": continue
					var at = sky.spot(b, turn)
					all.append([b.name, at, sky.wide_of(b) * sky.rings_of(b), ""])
					for m in b.moons:
						var t = m.phase + TAU * turn / m.period
						all.append([m.name, at + Vector3(cos(t), 0.06 * sin(t), sin(t)) * m.r, maxf(0.075, m.radius), b.name])
					if ring and absf(at.y) < 1.8 and absf(Vector2(at.x, at.z).length() - sky.ring_at) < 0.3: hits += 1
				for j in all.size(): for k in j:
					var gap = all[j][1].distance_to(all[k][1]) - all[j][2] - all[k][2]
					least = minf(least, gap)
					if gap <= 0.0:
						hits += 1
						if hits < 6: print("OVERLAP ", all[j][0], " and ", all[k][0], " in turn ", turn)
	print("SHOT %d systems, %d touches, least gap %.3f" % [skies.size(), hits, least])
	if hits: push_error("worlds touch")

## Each wonder of space at four moments of its scene.
func feats(sim):
	app.g.motion = true
	app.calm = false
	var home = sim.galaxy.systems[sim.galaxy.home].name
	var spots = {"Space elevator": sim.system.home_body(), "Moon ring": sim.system.bodies[2].moons[0].name, "Dreadmoon": sim.system.part("Titanus"), "Dyson sphere": "Star", "Ringworld": home, "Stellar engine": home}
	var pick = int(OS.get_environment("WORLD")) if OS.get_environment("WORLD") else -1
	for j in spots.size():
		if pick >= 0 and j / 2 != pick: continue
		var k = spots.keys()[j]
		sim.Realms.state(sim.p).built[spots[k]] = [k]
		app.megawork_scene(spots[k], k)
		assert(app.megawork != null)
		for at in [2.5, 5.0, 9.0, 13.5]:
			while app.cine and app.cine_t < at: await process_frame
			await shot("feat_%s_%d" % [k.replace(" ", "_"), int(at)], 0)
		app.end_cinematic()
		assert(app.mode == "play" and app.orrery.film == null)
		sim.Realms.state(sim.p).built.erase(spots[k])

func run():
	seed(7)
	root.size = Vector2i(1200, 675)
	RenderingServer.render_loop_enabled = false
	if "life" in want: await gallery()
	if want.size() == 1 and "life" in want:
		quit()
		return
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.open("Setup")
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.dbg_rich()
	var sim = app.sim
	sim.p.tech = sim.lore.order.duplicate()
	for k in ["Satellite", "Moon landing"]: if k not in sim.p.projects: sim.p.projects.append(k)
	print("ms spacefaring ", sim.Projects.spacefaring(sim.p))
	var alive = []
	for row in sim.galaxy.systems:
		if row.habitable < 1 or sim.galaxy.find(row.name) == sim.galaxy.home: continue
		for b in sim.sky(row.name).bodies: if b.get("living", false): alive.append([row.name, b.name])
	print("living worlds ", alive.size())
	if "skies" in want: lanes(sim)
	if "turn" in want:
		# A wonder that is finished in the ordinary way, at the end of a turn, brings its scene and leads back to the ground.
		var moon = sim.system.bodies[2].moons[0].name
		sim.Realms.state(sim.p).yard = [{"kind": "Moon ring", "place": moon, "since": sim.turn - 5, "due": sim.turn}]
		app.next_turn()
		for n in 4000:
			await process_frame
			if is_instance_valid(app.megawork): break
			if app.cine and n % 20 == 0: app.end_cinematic()
		print("SHOT turn scene ", is_instance_valid(app.megawork), " built ", sim.Realms.wonders(sim.p))
		app.end_cinematic()
		print("SHOT back on the ground ", app.mode, " ", app.g.visible, " ", app.hud.visible)
	if "map" in want:
		# The same from the map of the solar system, with a fleet in hand. The scene must outlast the redrawing of the map.
		app.open_solar()
		app.SpaceDebug.spawn(app, 0, "Orbital fleet", "planetary", sim.system.bodies[2].name)
		app.pick_fleet(sim.p.realm.fleet.back().unit.uid)
		await shot("map_before", 40)
		sim.p.realm.yard = [{"kind": "Ringworld", "place": sim.galaxy.systems[sim.galaxy.home].name, "since": sim.turn - 5, "due": sim.turn, "scale": "stellar"}]
		app.space_turn()
		for n in 4000:
			if is_instance_valid(app.megawork): break
			if app.cine and n % 20 == 0: app.end_cinematic()
			await process_frame
		assert(is_instance_valid(app.megawork))
		await rest(3)
		assert(is_instance_valid(app.megawork.work) and app.orrery.marks.is_empty())
		while app.cine and app.cine_t < 4.0: await process_frame
		await shot("map_scene", 0)
		app.end_cinematic()
		assert(app.mode == "solar" and app.orrery.marks.size() > 0)
		await shot("map_after", 40)
		print("PASS • a wonder shown from the map")
	if "feats" in want: await feats(sim)
	if "worlds" in want:
		for j in (range(3) if OS.get_environment("WORLD") == "" else [int(OS.get_environment("WORLD"))]):
			var at = alive[int(alive.size() * (0.1 + 0.127 * j)) % alive.size()]
			sim.p.stars.probed[at[0]] = true
			app.enter_system(at[0])
			var t0 = Time.get_ticks_msec()
			app.open_surface(at[1])
			print(at, " opened in ms ", Time.get_ticks_msec() - t0, " ", sim.sky(at[0]).find(at[1]).nature.words)
			await rest(90)
			app.hud.visible = false
			await shot("world%d_far" % j)
			for near in 2:
				await look(app.surface, ["Forest", "Jungle", "Taiga", "Swamp"] if near == 0 else ["Grassland", "Savannah", "Desert", "Tundra"])
				await rest(40)
				await shot("world%d_near%d" % [j, near])
	if "home" in want:
		app.hud.visible = false
		for i in sim.world.tiles.size():
			sim.p.seen[i] = true
		sim.p.vision = sim.p.seen.duplicate()
		app.update_map(true)
		await look(app.g, ["Forest", "Jungle", "Taiga"])
		await rest(40)
		await shot("home_near")
	quit()
