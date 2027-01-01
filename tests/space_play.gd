extends SceneTree
## The space ages through the real screens. SHOTS picks from: drop, fight, solar, galaxy, cosmos, world. OUT=/tmp/shots
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var want = OS.get_environment("SHOTS").split(",") if OS.get_environment("SHOTS") else ["drop", "fight"]
func _initialize():
	call_deferred("run")
	create_timer(200.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, n = 4):
	await rest(n)
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.88)
	print("SHOT ", name)
func run():
	root.size = Vector2i(1280, 720) if OS.get_environment("BIG") else Vector2i(960, 540)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.landscape_quality = 0
	app.open("Setup")
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.dbg_rich()
	var sim = app.sim
	var p = sim.p
	p.tech = sim.lore.order.duplicate()
	if sim.towns(0).is_empty(): sim.found(sim.units.filter(func(u): return u.owner == 0)[0])
	var town = sim.towns(0)[0]
	p.age = 13
	for k in sim.Projects.ROAD: if k not in p.projects: p.projects.append(k)
	p.tech = sim.lore.order.duplicate()
	town.pop = 14
	var foe = sim.players[1]
	foe.tech = sim.lore.order.duplicate()
	sim.Realms.state(p)
	sim.Realms.state(foe)
	sim.Armada.wage(sim, p, foe, "a test")
	for i in sim.world.tiles.size(): p.seen[i] = true
	sim.refresh_vision(p)
	print("SETUP ", town.name, " ", app.mode)
	var home = sim.system.bodies[2].name
	var raise = func(f, k, at, scale):
		sim.Realms.raise(sim, f, {"kind": k, "place": at, "scale": scale})
		return f.realm.fleet.back()
	app.open_solar()
	if "drop" in want:
		var s = raise.call(p, "Star cruiser", home, "planetary")
		var spots = sim.world.patch(town.at, 4).filter(func(i): return sim.world.near(i, town.at) > 1.9 and not sim.world.tiles[i].water and sim.units.all(func(u): return u.at != i) and sim.city_at(i) == null)
		var at = spots[0]
		var row = sim.world.tiles[at].adj.filter(func(i): return i in spots)
		for k in mini(3, row.size()):
			sim.uid += 1
			sim.units.append({"owner": 1, "kind": ["Star marines", "Mobile air defense", "Fusion walker"][k], "at": row[k], "hp": 100, "mp": 2, "xp": 0, "rank": 0, "uid": sim.uid, "supply": 9, "morale": 70.0, "job": ""})
		sim.gain(foe, "Steel", 9) if sim.has_method("gain") and sim.towns(1) else foe.stock.set("Steel", 9)
		sim.refresh_vision(p)
		app.pick_fleet(s.unit.uid)
		await shot("drop0", 6)
		app.fleet_descend()
		app.g.focus(at, true)
		app.g.distance = 3.6
		await rest(10)
		app.drop_at(at)
		app.drop_at(at)
		await shot("drop1", 12)
		await rest(24)
		app.focus_unit(s.unit)
		s.unit.mp = 1
		app.g.distance = 3.4
		await shot("drop2", 10)
		app.order(row[0])
		await shot("drop3", 7)
		print("HP ", s.unit.hp, " ", sim.p.events.slice(0, 3))
	if "raid" in want:
		var rust = sim.system.bodies[3].name
		p.space.probed[rust] = true
		app.open_solar()
		app.open_surface(rust)
		await rest(3)
		var dry = range(app.surface.w.tiles.size()).filter(func(i): return not app.surface.w.tiles[i].water)[40]
		app.close_surface()
		sim.worlds(foe)[rust] = {"habitats": [dry, app.surface.w.tiles[dry].adj[0]]}
		sim.Townships.folk(foe)[rust] = {"n": 12.0}
		var s = raise.call(p, "Star cruiser", rust, "planetary")
		app.redraw_realm()
		app.pick_fleet(s.unit.uid)
		await shot("raid0", 3)
		app.fleet_raid()
		await shot("raid1", int(1.0 * Engine.max_fps) if Engine.max_fps else 14)
		await shot("raid2", 14)
		await rest(45)
		await shot("raid3", 3)
	if "domes" in want:
		var rust = sim.system.bodies[3].name
		p.space.probed[rust] = true
		app.open_solar()
		app.open_surface(rust)
		await rest(3)
		var tiles = app.surface.w.tiles
		var dry = range(tiles.size()).filter(func(i): return not tiles[i].water and tiles[i].kind == "Plains")[60]
		app.close_surface()
		sim.worlds(p)[rust] = {"habitats": [dry, tiles[dry].adj[0], tiles[dry].adj[1]]}
		sim.Townships.folk(p)[rust] = {"n": 24.0}
		app.open_surface(rust)
		await rest(2)
		app.surface.focus(dry, true)
		app.surface.distance = 2.4
		await shot("domes", 24)
	if "city" in want:
		app.leave_solar() if app.has_method("leave_solar") else app.open_ground()
		town.roving = false
		town.stand = {"who": 0, "rank": 2, "wait": -2, "since": sim.turn, "shock": -15.0, "last": 27.0}
		town.loyalty = 27.0
		town.culture = {0: 8, 1: 6}
		p.war = [1]
		app.focus_city(town)
		app.city_tab = "Population"
		app.folk_open = {"Loyalty": true, "Population growth": false}
		app.rebuild()
		root.disable_3d = true
		await rest(40)
		root.disable_3d = false
		await shot("city", 2)
		p.tech.erase("Agriculture")
		town.roving = true
		town.pop = 2
		town.born = sim.turn - 2
		var near_ = sim.world.patch(town.at, 2).filter(func(i): return not sim.world.tiles[i].water)
		var other = town.duplicate(true)
		p.war = []
		other.merge({"owner": 0, "at": near_[-1], "name": "Gordion", "pop": 6, "roving": false, "land": [near_[-1], sim.world.tiles[near_[-1]].adj[0]]}, true)
		sim.cities.append(other)
		for i in other.land: sim.world.tiles[i].owner = 0
		sim.world.tiles[other.land[1]].improvement = "Farm"
		sim.territory_cache.clear()
		p.war = []
		foe.war = []
		print("FED ", sim.fed_by(town) != null)
		app.rebuild()
		root.disable_3d = true
		await rest(40)
		root.disable_3d = false
		await shot("camp", 2)
	if "flow" in want:
		# Orders one after another: a click, and on to the next.
		p.war.clear()
		foe.war.clear()
		var S = sim.Stewards
		var near = sim.system.bodies.filter(func(b): return b.kind == "Terrestrial" and not b.home)[0].name
		p.space.probed[near] = true
		app.open_solar()
		var st = raise.call(p, "Orbital station", near, "planetary")
		sim.Realms.establish(sim, p, st)
		print("SELF ", S.far_self(sim, p, near), "  bar: ", S.hold_bar(sim, p, near))
		sim.Realms.put(sim, p, near, "Components", 60)
		sim.Realms.put(sim, p, near, "Steel", 60)
		S.oversee(sim, p)
		print("COLONISTS ", sim.Realms.lane(p, near, false), sim.Realms.lane(p, near, true))
		var a = raise.call(p, "Rail destroyer", home, "planetary")
		var b2 = raise.call(p, "Orbital fleet", home, "planetary")
		app.redraw_realm()
		app.rebuild()
		print("TODO ", app.space_todo()[0], " idle ", app.idle_fleets().size())
		app.pick_place(near)
		await shot("flow0", 4)
		app.space_next()
		print("HAND ", app.fleet_now().unit.kind)
		app.fleet_guard()
		print("AFTER ", app.fleet_sel, " idle ", app.idle_fleets().size())
		app.space_next()
		app.send_fleet_to(near)
		print("SENT ", b2.to, " ", app.fleet_sel, " todo ", app.space_todo().slice(0, 2))
		S.far_hold(sim, p, near, true)
		p.gov = p.gov if p.gov else sim.GOVS.keys()[0]
		sim.Realms.stands(p, near)
		p.realm.built[near] = ["Regional capital"]
		print("HOLD ", S.far_hold(sim, p, near, true), S.far_self(sim, p, near))
		sim.Armada.wage(sim, p, foe, "a test")
		var x = raise.call(foe, "Orbital interceptor", home, "planetary")
		x.unit.hp = 20
		a.guard = false
		a.hunt = true
		S.hunt(sim, p)
		print("HUNT foe hp ", x.unit.hp, " fleets ", foe.realm.fleet.size())
	if "tree" in want:
		app.open("Knowledge")
		await rest(20)
		app.find_tech("Sailing")
		await rest(20)
		await shot("tree", 20)
	if "fight" in want:
		var place = sim.system.bodies[3].name
		app.open_solar()
		var s = raise.call(p, "Rail destroyer", place, "planetary")
		var x = raise.call(foe, "Orbital fleet", place, "planetary")
		x.unit.hp = 30
		app.redraw_realm()
		app.pick_fleet(s.unit.uid)
		await shot("fight0", 8)
		# A left click on the enemy ship itself gives the order.
		var ship = app.orrery.crew[x.unit.uid]
		for down in [true, false]:
			var e = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = down
			var mark = app.orrery.plates.badges.filter(func(b): return b.uid == x.unit.uid)
			e.position = mark[0].at if mark else app.orrery.cam.unproject_position(ship.global_position)
			app.solar_input(e)
		print("SENT by click: ", is_instance_valid(app.skyfight), " spent ", s.get("spent", -1))
		while is_instance_valid(app.skyfight) and app.skyfight.t < 2.6: await process_frame
		await shot("fight1", 1)
		while is_instance_valid(app.skyfight) and app.skyfight.t < 4.4: await process_frame
		await shot("fight1b", 1)
		while is_instance_valid(app.skyfight): await process_frame
		await shot("fight2", 6)
	if "solar" in want or "galaxy" in want or "cosmos" in want:
		app.quick_fight = true
		var R = sim.Realms
		for e in [["solar", "planetary", [sim.system.bodies[3].name, sim.system.bodies[1].name], ["Rail destroyer", "Orbital fleet", "Merchant", "Settler", "Orbital station"]], ["galaxy", "stellar", [sim.galaxy.systems[1].name, sim.galaxy.systems[2].name], ["Star cruiser", "Warp frigate", "Interstellar merchant", "Interstellar settler", "Interstellar station"]], ["cosmos", "galactic", [sim.cosmos.galaxies[2].name, sim.cosmos.galaxies[4].name], ["Heavy line ship", "Void dreadnought", "Intergalactic merchant", "Intergalactic settler", "Intergalactic station"]]]:
			if e[0] not in want: continue
			match e[1]:
				"planetary": app.open_solar()
				"stellar": app.open_galaxy()
				_: app.open_cosmos()
			var v = app.space_view()
			var a = {"planetary": home, "stellar": sim.galaxy.systems[sim.galaxy.home].name, "galactic": "Home galaxy"}[e[1]]
			var b = e[2][0]
			for k in e[2]:
				p.space.probed[k] = true
				p.stars.probed[k] = true
				p.stars.get_or_add("charted", {})[k] = true
			R.state(p).built[b] = R.STRUCTURES.keys().filter(func(k): return R.STRUCTURES[k][0] == e[1]).slice(0, 5)
			var st = raise.call(p, e[3][4], b, e[1])
			print("EST ", R.establish(sim, p, st))
			sim.Townships.folk(p)[b] = {"n": 12.0}
			for k in e[3].slice(1, 4): raise.call(p, k, b, e[1])
			var s = raise.call(p, e[3][0], a, e[1])
			app.redraw_realm()
			app.pick_place(b)
			await rest(4)
			v.distance = v.size_of(b) * 5.0 if v.has_method("size_of") else 9.0
			v.eased = v.distance
			await shot(e[0] + "0", 6)
			app.pick_fleet(s.unit.uid)
			s.tank = 9
			app.send_fleet_to(b)
			print("SENT ", s.to, " ", p.events[0] if p.events else "")
			v.distance = {"planetary": 9.0, "stellar": 12.0, "galactic": 34.0}[e[1]]
			v.eased = v.distance
			await shot(e[0] + "1", 5)
			sim.turn += 1
			app.redraw_realm()
			await shot(e[0] + "2", 9)
			sim.turn = s.due
			s.at = s.to
			s.to = ""
			s.path = []
			app.redraw_realm()
			await shot(e[0] + "3", 9)
	if "alien" in want:
		print("PEOPLES ", sim.galaxy.systems.filter(func(q): return sim.Aliens.of(sim, q.name) != null).size(), " of ", sim.galaxy.systems.size(), "  starfolk ", sim.Starfolk.all(sim).size(), "  living ", sim.galaxy.systems.filter(func(q): return q.get("habitable", 0) > 0).size())
		# Living worlds of other stars: the whole of one, and the country close by.
		var gx = sim.galaxy
		var seen = 0
		var skip = int(OS.get_environment("WORLD"))
		var tally = {}
		for q in gx.systems:
			if q.name == gx.systems[gx.home].name or q.get("habitable", 0) < 1: continue
			var sys = sim.sky(q.name)
			for b in sys.bodies:
				if not b.get("living", false): continue
				var n = sim.nature_of(p, b.name)
				tally[n.climes.size()] = tally.get(n.climes.size(), 0) + 1
				if seen > skip or OS.get_environment("CLIME") and OS.get_environment("CLIME") not in n.climes or OS.get_environment("FULL") and n.climes.size() < int(OS.get_environment("FULL")): continue
				seen += 1
				if seen <= skip: continue
				p.space.probed[b.name] = true
				p.stars.probed[q.name] = true
				app.enter_system(q.name)
				if "orbit" in want:
					app.pick_place(b.name)
					app.hud.visible = false
					app.orrery.distance = app.orrery.size_of(b.name) * 3.3
					app.orrery.eased = app.orrery.distance
					app.orrery.face_light()
					app.orrery.bare = true
					await shot("orbit%d" % skip, 45)
					break
				app.open_surface(b.name)
				var kinds = {}
				for t in app.surface.w.tiles: if not t.water: kinds[t.bio] = kinds.get(t.bio, 0) + 1
				print("WORLD ", b.name, " ", n.climes, " ", kinds)
				app.hud.visible = false
				var land = app.surface.w.tiles.filter(func(t): return not t.water and absf(t.p.y) < 0.5)
				# Where most kinds of country meet.
				var mix = func(t):
					var k = {}
					for i in t.adj:
						for q2 in app.surface.w.tiles[i].adj: k[app.surface.w.tiles[q2].bio] = true
					return k.size()
				var best = land.reduce(func(a, c): return a if mix.call(a) >= mix.call(c) else c)
				app.surface.focus(app.surface.w.tiles.find(best))
				app.surface.distance = 6.0
				RenderingServer.render_loop_enabled = false
				await rest(60)
				RenderingServer.render_loop_enabled = true
				await shot("alien%d_near" % skip, 2)
				break
			if seen > skip: break
		print("CLIMES ", tally)
	print("DONE")
	quit()
