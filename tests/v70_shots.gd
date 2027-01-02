extends SceneTree
## Pictures of 0.70. OUT=/tmp/shots SHOTS=star,planet,galaxy,border,ring,next,menu,list xvfb-run -a godot --path . --fixed-fps 60 --script tests/v70_shots.gd
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var want = OS.get_environment("SHOTS").split(",")
var app
func _initialize():
	call_deferred("run")
	create_timer(400.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, wait = 10):
	await rest(wait)
	RenderingServer.render_loop_enabled = true
	for k in 3: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func run():
	seed(7)
	root.size = Vector2i(1152, 648)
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
	var sim = app.sim
	app.calm = true
	app.guided = false
	sim.p.tech.append_array(["Agriculture", "Domestication", "Masonry", "Bronze"])
	if sim.towns(0).is_empty():
		var u = sim.units.filter(func(x): return x.owner == 0)[0]
		u.kind = "Settler"
		for i in [u.at] + sim.world.patch(u.at, 4):
			u.at = i
			u.mp = 3
			if sim.towns(0).is_empty() and not sim.world.tiles[i].water: print("FOUND ", sim.found(u))
			if sim.towns(0): break
	for c in sim.towns(0): c.born = 9999
	app.dbg_rich()
	if want.has("menu"):
		app.open("Settings")
		await shot("menu", 70)
		app.close()
	if want.has("next"): await cycle()
	sim.p.tech = sim.lore.order.duplicate()
	sim.p.age = 14
	if want.has("list"): await lists()
	for k in ["Satellite", "Moon landing", "Orbital station"]: if k not in sim.p.projects: sim.p.projects.append(k)
	var R = sim.Realms
	var D = app.SpaceDebug
	var home = sim.system.home_body()
	var r = R.state(sim.p)
	if want.has("planet") or want.has("border"):
		for b in [1, 3]: sim.p.space.sites[sim.system.bodies[b].name] = "Colony"
		for m in sim.system.bodies: sim.p.space.probed[m.name] = true
		R.stations(sim.p)[sim.system.bodies[3].name] = 1
		for k in ["Orbital fleet", "Rail destroyer"]: D.spawn(app, 0, k, "planetary", sim.system.bodies[3].name)
		app.open_solar()
		var o = app.orrery
		app.pick_place(sim.system.bodies[3].name)
		await rest(40)
		if want.has("planet"):
			await shot("planet")
			app.open_station(sim.system.bodies[3].name)
			o.distance = 0.01
			await rest(60)
			await shot("planet_station")
		if want.has("border"):
			app.pick_place(o.system.key)
			o.distance = 26.0
			o.eased = 26.0
			await rest(20)
			await shot("border_0")
			var last = []
			var worst = 0.0
			var jumps = 0
			var nodes0 = o.realm.rafts.map(func(e): return e[0])
			for n in 240:
				await process_frame
				var now = o.realm.rafts.map(func(e): return e[0].position)
				if last.size() == now.size(): for j in now.size(): worst = maxf(worst, now[j].distance_to(last[j]))
				else: jumps += 1
				last = now
			print("BORDER largest step in one frame %.4f of a cell of %.2f, sheets %d, cut anew %d" % [worst, o.realm.cell, last.size(), o.realm.rafts.filter(func(e): return e[0] not in nodes0).size()])
			sim.turn += 3
			await rest(200)
			await shot("border_1")
	if want.has("star") or want.has("ring"):
		var star = sim.galaxy.systems[sim.galaxy.home].name
		R.stations(sim.p)[star] = 1
		r.built[star] = ["Stellar shipyard", "Star gate"]
		for k in ["Star cruiser", "Escort corvette", "Star carrier", "Fleet tender"]: D.spawn(app, 0, k, "stellar", star)
		app.open_galaxy()
		app.pick_place(star)
		var m = app.starmap
		m.refresh()
		m.distance = 6.0
		m.eased = 6.0
		await rest(50)
		if want.has("star"):
			await shot("star_after")
			m.distance = 0.01
			await rest(80)
			await shot("star_close")
			# The same scene at the sizes of 0.69.
			m.distance = 6.0
			for c in m.crew.values(): c.scale = Vector3.ONE * 0.42
			for h in m.plates.hubs.values(): if h: h.scale = Vector3.ONE * 0.5
			for j in m.orbiters.size():
				var e = m.orbiters[j]
				if e[0] in m.crew.values(): e[2] = 0.62 + 0.09 * (j % 4)
				elif e[0] in m.plates.hubs.values(): e[2] = 0.8
				else:
					e[0].scale = Vector3.ONE * (0.32 if e[0].get_meta("wonder", "") == "Star gate" else 0.2)
					e[2] = 0.95
			await rest(60)
			await shot("star_before")
			m.refresh()
		if want.has("ring"):
			m.distance = m.bounds[0]
			await rest(60)
			for n in 36:
				app.scale_wheel(false, true)
				await process_frame
			print("RING ", app.push_time, " mode ", app.mode)
			RenderingServer.render_loop_enabled = true
			for k in 3:
				app.scale_wheel(false, true)
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out.path_join("ring.png"))
			RenderingServer.render_loop_enabled = false
			for n in 200:
				app.scale_wheel(false, true)
				await process_frame
				if app.mode != "galaxy": break
			print("ENTERED ", app.mode)
	if want.has("win"):
		sim.options.win_age = 12
		for b in [1, 3]: sim.p.space.sites[sim.system.bodies[b].name] = "Colony"
		for o in sim.players.slice(1):
			R.state(o)
			for m in sim.Expanse.lands(sim, "planetary").slice(0, o.id + 1): o.space.sites[m] = "Colony"
			sim.p.seen[o.home] = true
			if sim.towns(o.id).is_empty():
				var u = sim.units.filter(func(x): return x.owner == o.id)[0]
				u.kind = "Settler"
				o.tech.append("Agriculture")
				sim.p = o
				sim.active = o.id
				sim.found(u)
				sim.p = sim.players[0]
				sim.active = 0
			for c in sim.towns(o.id): sim.p.seen[c.at] = true
		app.victory_tab = 1
		app.open("Chronicle")
		await shot("victory", 70)
		app.victory_tab = 0
		app.rebuild()
		await shot("victory_2", 20)
	if want.has("galaxy"):
		sim.p.stars.charted = sim.p.stars.get("charted", {})
		var g = sim.cosmos.galaxies[3].name
		sim.p.stars.charted[g] = 1
		R.stations(sim.p)[g] = 1
		for k in ["Heavy line ship", "Void dreadnought", "Rift carrier"]: D.spawn(app, 0, k, "galactic", g)
		app.open_cosmos()
		app.pick_place(g)
		app.webmap.refresh_marks()
		await rest(40)
		app.webmap.distance = 0.01
		await rest(90)
		await shot("galaxy_close")
	quit()

func cycle():
	var sim = app.sim
	var p = sim.p
	var at = sim.towns(0)[0].at
	var spots = sim.world.patch(at, 3).filter(func(i): return not sim.world.tiles[i].water and sim.world.tiles[i].kind in ["Plains", "Hills"] and sim.unit_at(i) == null and sim.city_at(i) == null)
	sim.units = sim.units.filter(func(u): return u.owner != 0)
	for j in 3: sim.spawn(0, ["Spearmen", "Archers", "Horsemen"][j], spots[j * 2])
	sim.refresh_vision(p)
	app.update_map(true)
	app.auto_next = true
	app.focus_unit(sim.troops(0)[0])
	await rest(30)
	await shot("next_1")
	app.fortify_unit()
	await rest(90)
	print("NEXT after fortify: ", app.actor.kind if app.actor else "nobody")
	await shot("next_2")
	app.skip_unit()
	await rest(90)
	print("NEXT after skip: ", app.actor.kind if app.actor else "nobody")
	var u = sim.troops(0).filter(func(v): return v.kind == "Horsemen")[0]
	app.focus_unit(u)
	for v in sim.troops(0):
		v.erase("fortified")
		v.erase("skip")
		v.erase("sentry")
	u.mp = 1
	for i in sim.world.tiles[u.at].adj:
		if not sim.can_move(u, i) or sim.unit_at(i) or sim.city_at(i) or sim.world.tiles[i].water: continue
		app.order(i)
		if u.mp < 1: break
		print("MOVED no: ", sim.step(u, i), " actor ", app.actor == u, " path ", u.get("path"))
	print("MOVED ", u.kind, " left ", u.mp)
	await rest(260)
	print("NEXT after the last move: ", app.actor.kind if app.actor else "nobody", " idle ", app.idle_units().map(func(v): return v.kind))
	app.auto_next = false
	for v in sim.troops(0):
		v.erase("fortified")
		v.erase("skip")
		v.mp = 2
	app.focus_unit(sim.troops(0)[0])
	await rest(5)
	app.fortify_unit()
	await rest(90)
	print("NEXT when switched off: ", app.actor.kind if app.actor else "nobody")
	app.auto_next = true

func lists():
	var sim = app.sim
	var c = sim.towns(0)[0]
	c.pop = 14
	c.born = 9999
	app.update_map(true)
	app.focus_city(c)
	for tab in ["Land", "Army"]:
		app.prod_tab = tab
		app.city_scroll = 0
		app.rebuild()
		await shot("list_" + tab, 30)
		app.city_scroll = 330
		app.rebuild()
		await shot("list_%s_2" % tab, 10)
