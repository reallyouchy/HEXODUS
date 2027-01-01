extends SceneTree
## Stills of the life of other stars, of star systems and of the wonders of space, and a check that no worlds touch.
## OUT=/tmp/shots SHOTS=life,worlds,skies,feats,turn,map,home WORLD=1 xvfb-run -a godot --path . --script tests/alien_shots.gd
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var want = OS.get_environment("SHOTS").split(",") if OS.get_environment("SHOTS") else ["life", "worlds", "skies", "feats"]
func _initialize():
	call_deferred("run")
	create_timer(float(OS.get_environment("WAIT")) if OS.get_environment("WAIT") else 280.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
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

## The ground of one lifeless world of each look, and what its panel says.
func dead(sim):
	var seen = {}
	for row in sim.galaxy.systems:
		if sim.galaxy.find(row.name) == sim.galaxy.home: continue
		for b in sim.sky(row.name).bodies:
			if b.kind == "Terrestrial" and b.has("sort") and not seen.has(b.sort[1]): seen[b.sort[1]] = [row.name, b.name]
	var pick = OS.get_environment("WORLD")
	for k in seen:
		if pick and k % 3 != int(pick): continue
		sim.p.stars.probed[seen[k][0]] = true
		app.enter_system(seen[k][0])
		app.body_sel = seen[k][1]
		app.rebuild()
		if k == 0: await shot("panel_dead", 40)
		sim.p.space.probed[seen[k][1]] = true
		app.open_surface(seen[k][1])
		app.surface.lat = 0.1
		app.surface.distance = 3.4
		app.surface.range_now = 3.4
		await rest(4)
		app.surface.reveal_now(9000)
		await rest(60)
		if k == 0: await shot("panel_ground")
		app.hud.visible = false
		await shot("dead%d" % k)
		app.hud.visible = true
		app.close_surface()

## Things in space from close by: rings, a comet, and one system of each kind on the map of the galaxy.
func near(sim):
	app.open_solar()
	app.hud.visible = false
	var o = app.orrery
	for e in [["ring", sim.system.part("Ochre"), 0.9, 0.06], ["saturn", sim.system.part("Ochre"), 6.0, 0.35], ["comet", "Comet Ilar", 40.0, 0.4]]:
		o.selected = e[1]
		o.bounds[0] = 0.1
		o.distance = o.size_of(e[1]) * e[2]
		o.middle = o.nodes[e[1]].global_position
		o.pitch = e[3]
		o.face_light()
		o.yaw = o.turn_to
		o.eased = o.distance
		# The camera is set by hand: the map itself never goes this near.
		o.set_process(false)
		var way = Vector3(cos(o.yaw) * cos(e[3]), sin(e[3]), sin(o.yaw) * cos(e[3]))
		if e[0] == "ring":
			o.cam.global_position = o.middle + o.dress[e[1]].axis.global_basis * Vector3(1.75, 0.12, 0.7) * o.size_of(e[1])
			o.cam.look_at(o.middle + o.dress[e[1]].axis.global_basis * Vector3(1.5, 0.0, -0.4) * o.size_of(e[1]))
		else:
			o.cam.global_position = o.middle + way * o.distance
			o.cam.look_at(o.middle)
		o.marker.visible = false
		await shot("near_" + e[0], 3)
		o.set_process(true)
	app.open_galaxy()
	app.hud.visible = false
	var m = app.starmap
	await shot("map_all", 12)
	m.marker.mesh.size = Vector2.ZERO
	var seen = {}
	for row in sim.galaxy.systems: if not seen.has(sim.Starkinds.sort(row)[0]): seen[sim.Starkinds.sort(row)[0]] = row.name
	var j = 0
	for k in seen:
		m.selected = seen[k]
		m.middle = m.nodes[seen[k]].position
		m.distance = 5.0
		m.eased = 5.0
		m.pitch = 0.5
		await shot("map%02d" % j, 3)
		j += 1
	print("SHOT on the map ", seen.keys())

## The web of galaxies, and one of each kind close by.
func web(sim):
	app.open_cosmos()
	app.hud.visible = false
	await shot("web_all", 20)
	var seen = {}
	for g in sim.cosmos.galaxies:
		var e = sim.cosmos.sort(g)
		if not seen.has(e[0]): seen[e[0]] = g.name
	# Each alone, from above and from its side.
	app.webmap.marker.material_override.albedo_texture = null
	app.webmap.marker.mesh.size = Vector2.ZERO
	var j = 0
	for k in seen:
		if OS.get_environment("WORLD") and j % 3 != int(OS.get_environment("WORLD")):
			j += 1
			continue
		var m = app.webmap
		for n in m.get_children(): if n is Node3D and n != m.cam: n.visible = n == m.nodes[seen[k]]
		m.selected = seen[k]
		m.middle = m.nodes[seen[k]].global_position
		m.nodes[seen[k]].get_child(0).rotation = Vector3(0.0, 0.0, 0.0)
		m.distance = m.nodes[seen[k]].get_meta("wide") * 3.4
		m.eased = m.distance
		for up in [1.05, 0.1]:
			m.pitch = up
			await shot("web%02d_%s" % [j, "top" if up > 1.0 else "side"], 3)
		j += 1
	print("SHOT kinds of galaxies ", seen.size(), " ", seen.keys())

## A system of every kind, with the worlds and objects round it.
func skies(sim):
	var made = []
	for kind in sim.Starkinds.SORTS:
		for e in sim.Starkinds.SORTS[kind]:
			for n in 4000:
				var row = {"name": "Try%d" % n, "kind": kind, "cls": ["O", "B", "A", "F", "G", "K", "M"][n % 7], "worlds": 7, "habitable": 0}
				if sim.Starkinds.sort(row) != e: continue
				made.append([e[0], row])
				break
	var pick = OS.get_environment("WORLD")
	app.open_solar()
	app.hud.visible = false
	for j in made.size():
		if pick and j % 3 != int(pick): continue
		var sys = sim.system.get_script().new()
		sys.foreign(made[j][1], 5)
		app.orrery.build(sys, sim)
		app.orrery.selected = ""
		app.orrery.middle = Vector3.ZERO
		app.orrery.distance = 21.0
		app.orrery.eased = 21.0
		app.orrery.pitch = 0.42
		app.orrery.face_light()
		for k in app.orrery.labels: app.orrery.labels[k].modulate.a = 0.0
		await shot("sun%02d" % j, 6)
		if j < 9:
			for b in sys.bodies.slice(0, 7):
				if b.kind in ["Belt", "Comet"]: continue
				app.orrery.selected = b.name
				app.orrery.distance = app.orrery.size_of(b.name) * 5.0
				app.orrery.eased = app.orrery.distance
				app.orrery.middle = app.orrery.nodes[b.name].global_position
				app.orrery.face_light()
				app.orrery.yaw = app.orrery.turn_to
				await shot("odd%d_%s" % [j, b.get("sort", ["none"])[0].replace(" ", "_")], 4)
		print("SORT ", j, " ", made[j][0], " ", made[j][1].cls)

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
				var all = [[sky.key, Vector3.ZERO, 1.7 * sky.Starkinds.girth(sky.star), ""]]
				for b in sky.bodies:
					if b.kind == "Belt": continue
					var at = sky.spot(b, turn)
					all.append([b.name, at, sky.wide_of(b) * sky.rings_of(b), ""])
					for m in b.moons:
						all.append([m.name, at + sky.moon_way(b, m, turn), maxf(0.075, m.radius), b.name])
					if ring and absf(at.y) < 1.0 and absf(Vector2(at.x, at.z).length() - sky.ring_at) < 0.3: hits += 1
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
	var spots = {"Space elevator": sim.system.home_body(), "Planet ring": sim.system.home_body(), "Dreadmoon": sim.system.part("Titanus"), "Dyson sphere": "Star", "Ringworld": home, "Stellar engine": home}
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
	# WIDE=1 for pictures that are to be shown to someone.
	root.size = Vector2i(1920, 1080) if OS.get_environment("WIDE") else Vector2i(960, 540)
	RenderingServer.render_loop_enabled = false
	if "life" in want: await gallery()
	if "kin" in want: await kindred()
	if want.size() == 1 and want[0] in ["life", "kin"]:
		quit()
		return
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	if OS.get_environment("LOW"): app.landscape_quality = 0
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
	print("ms spacefaring ", sim.Projects.spacefaring(sim.p))
	var alive = []
	for row in sim.galaxy.systems:
		if row.habitable < 1 or sim.galaxy.find(row.name) == sim.galaxy.home: continue
		for b in sim.sky(row.name).bodies: if b.get("living", false) and (OS.get_environment("CLIME") == "" or OS.get_environment("CLIME") in b.nature.climes): alive.append([row.name, b.name])
	print("living worlds ", alive.size())
	if "skies" in want: lanes(sim)
	if "suns" in want: await skies(sim)
	if "dead" in want: await dead(sim)
	if "near" in want: await near(sim)
	if "web" in want: await web(sim)
	if "turn" in want:
		# A wonder that is finished in the ordinary way, at the end of a turn, brings its scene and leads back to the ground.
		var world = sim.system.home_body()
		sim.Realms.state(sim.p).yard = [{"kind": "Planet ring", "place": world, "since": sim.turn - 5, "due": sim.turn}]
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
			sim.p.space.probed[at[1]] = true
			app.open_surface(at[1])
			print(at, " opened in ms ", Time.get_ticks_msec() - t0, " ", sim.sky(at[0]).find(at[1]).nature.words)
			await rest(30)
			app.surface.reveal_now(9000)
			await rest(60)
			app.hud.visible = false
			var pal = app.surface.w.palette
			print("PAL ", ["Sea", "Shoal", "Glow", "Strand", "Bank"].map(func(k): return k + " " + pal[k].to_html(false)), " water ", app.surface.w.wild.water)
			await shot("world%d_far" % j)
			# LOOK=Swamp goes to the first tile of that country.
			if OS.get_environment("LOOK"):
				var S = app.surface
				for i in S.w.tiles.size():
					if S.w.tiles[i].bio != OS.get_environment("LOOK") and S.w.tiles[i].kind != OS.get_environment("LOOK"): continue
					S.turning = null
					S.lat = asin(S.w.tiles[i].p.y)
					S.lon = atan2(S.w.tiles[i].p.x, S.w.tiles[i].p.z)
					S.distance = 1.7
					S.range_now = 1.7
					await rest(3)
					S.reveal_now(9000)
					await rest(30)
					await shot("world%d_look%s" % [j, OS.get_environment("LOOK")])
					break
				continue
			for near in 2:
				await look(app.surface, ["Forest", "Jungle", "Taiga", "Swamp"] if near == 0 else ["Grassland", "Savannah", "Desert", "Tundra"])
				await rest(40)
				await shot("world%d_near%d" % [j, near])
			var S = app.surface
			print("SHOT notes ", sim.Aliens.notes(S.w.wild), " ", S.w.marvels.values().map(func(k): return sim.Marvels.ALL[k][0]), " ", sim.Starkinds.spin_words(S.turning))
			S.turning = null
			for i in S.w.marvels:
				S.lat = asin(S.w.tiles[i].p.y) - 0.05
				S.lon = atan2(S.w.tiles[i].p.x, S.w.tiles[i].p.z)
				S.distance = 1.9
				S.range_now = 1.9
				await rest(3)
				S.reveal_now(9000)
				await rest(30)
				await shot("world%d_marvel" % j)
				break
	if "eden" in want:
		# LOOK=Jungle,Grassland: one living world from close by, over each of these. FOLK=1 picks a world with a people, over its first town.
		if OS.get_environment("FOLK"): alive = alive.filter(func(e): return sim.Aliens.of(sim, e[0]) != null)
		var at = alive[int(OS.get_environment("WORLD")) % alive.size()]
		sim.p.stars.probed[at[0]] = true
		app.enter_system(at[0])
		sim.p.space.probed[at[1]] = true
		app.open_surface(at[1])
		var S = app.surface
		S.turning = null
		print(at, " ", sim.Aliens.notes(S.w.wild), " ", S.w.tiles.size())
		app.hud.visible = OS.get_environment("HUD") != ""
		var go = []
		if OS.get_environment("FOLK"):
			for m in app.life.get_children(): if m.has_meta("company") and m.get_meta("company")[0] not in ["Fleet"] and go.size() < 1: go.append(m.get_meta("company")[1])
			go.append(app.lands[app.lands.keys().filter(func(k): return k is String)[0]][3][0])
		for bio in OS.get_environment("LOOK").split(",", false):
			var best = -1
			var most = -1
			for i in S.w.tiles.size():
				var t = S.w.tiles[i]
				if t.water or absf(t.p.y) > 0.7: continue
				var n = (3 if t.bio == bio else 0) + t.adj.filter(func(j): return S.w.tiles[j].bio == bio and S.w.tiles[j].kind == "Plains").size()
				if n > most:
					most = n
					best = i
			go.append(best)
		for k in go.size():
			S.lat = asin(S.w.tiles[go[k]].p.y) - 0.03
			S.lon = atan2(S.w.tiles[go[k]].p.x, S.w.tiles[go[k]].p.z)
			S.distance = 2.0
			S.range_now = 2.0
			await rest(3)
			S.reveal_now(6000)
			await rest(50)
			print("stands ", app.biota.tiles.size(), " bands ", app.biota.bands.size(), " waiting ", app.biota.queue.size())
			await shot("eden%s_%d" % [OS.get_environment("WORLD"), k])
		# Then the nearest band of beasts, from as close as the camera goes.
		var herd = app.biota.bands.filter(func(b): return b.hub.visible and not b.wet and b.walk.size() > 3)
		if herd:
			var i = herd[0].at
			print("band ", herd[0].hub.get_meta("who"), " ", herd[0].walk[0], " ", herd[0].mm.mesh.get_aabb(), " ", herd[0].mm.get_instance_transform(0).origin.length(), " R ", S.R, " level ", S.scape.level(S.w.tiles[i].p, i))
			S.lat = asin(S.w.tiles[i].p.y)
			S.lon = atan2(S.w.tiles[i].p.x, S.w.tiles[i].p.z)
			S.distance = 1.2
			S.range_now = 1.2
			await rest(50)
			await shot("eden%s_herd" % OS.get_environment("WORLD"))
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

## Beasts and plants put together from parts: lines of beasts on a row each, from their first step to their last.
func kindred():
	var K = load("res://src/kindred.gd")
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
	A.figure({"base": "Strider", "skin": Color.GRAY, "trim": Color.GRAY, "wide": 1.0, "tall": 1.0})
	var most = 0
	for set_ in ["lines", "beasts", "flora", "marvels"]:
		var hold = Node3D.new()
		stage.add_child(hold)
		var across = {"lines": 8, "beasts": 8, "flora": 8, "marvels": 4}[set_]
		for j in {"lines": 32, "beasts": 32, "flora": 32, "marvels": 12}[set_]:
			var row = A.SCHEMES[(j / (4 if set_ == "lines" else 1) * 5) % A.SCHEMES.size()].map(func(c): return Color(c))
			var m = MeshInstance3D.new()
			var k = 15.0
			if set_ == "lines":
				var g = K.step(K.line(100 + j / 8, j / 4), j % 4)
				m.mesh = K.beast(g, row[8], row[2], row[5])
				k *= lerpf(0.5, 1.0, (j % 4) / 3.0)
			elif set_ == "beasts": m.mesh = K.beast(K.line(500 + j, j), row[8], row[2], row[5])
			elif set_ == "flora":
				m.mesh = K.flora(j + 40, row[0], row[2], row[3]) if j < 26 else K.dawn(j - 26, row[0], row[2], row[3])
				k = 0.75
			else:
				m.mesh = load("res://src/marvels.gd").model(j, {"rock": row[6], "leaf": row[0], "bloom": row[2], "bark": row[3], "sand": row[5]})
				k = 1.2
			most = maxi(most, m.mesh.surface_get_array_index_len(0) / 3)
			m.material_override = A.paint
			m.scale = Vector3.ONE * k
			hold.add_child(m)
			m.position = Vector3((j % across - (across - 1) / 2.0) * 1.35, -1.25 * int(j / across), 0)
			m.rotation.y = 0.75
		var tall = 1.25 * ceil((12 if set_ == "marvels" else 32) / float(across))
		cam.position = Vector3(0, 1.3 - tall / 2.0 + 0.6, maxf(tall, across * 1.35 * 0.5625) * 2.55)
		cam.look_at(Vector3(0, 1.0 - tall / 2.0, 0))
		await shot("kin_" + set_)
		hold.free()
	print("SHOT most triangles ", most)
	stage.free()
