extends SceneTree
## The other powers of space, its disasters and discoveries, gates, other galaxies, shared worlds and the space starts.
## OUT=/tmp/shots xvfb-run -a godot --path . --fixed-fps 60 --script tests/frontier.gd   RULES=1 skips the pictures.
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
var quick = OS.get_environment("RULES") != ""
func _initialize():
	call_deferred("run")
	create_timer(170.0 if quick else 500.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, n = 20):
	await rest(n if not quick else 2)
	if quick or DisplayServer.get_name() == "headless": return
	if is_instance_valid(app.notice): app.notice.queue_free()
	RenderingServer.render_loop_enabled = true
	await rest(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.88)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func check(ok, what):
	if not ok:
		print("ERROR: failed ", what)
		quit(1)
	assert(ok)
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.setup_tab = 4
	app.space = {"outset": 3, "spread": 1, "home_look": 1, "ports": 2, "corsairs": 2}
	app.rebuild()
	await shot("setup_space")
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	var sim = app.sim
	var p = sim.p
	app.calm = true
	app.debug_on = false
	var R = sim.Realms
	var A = sim.Armada
	var F = sim.Starfolk
	var D = app.SpaceDebug
	print("turn ", sim.turn, " ", sim.date())
	check(sim.age_at(sim.turn) == 14, "calendar")
	check(p.age == 14 and p.age == 14 and R.open(sim, p, "galactic"), "galactic start")
	check(sim.towns(0).size() == 1 and p.realm.fleet.size() >= 6, "capital and fleet %d %d" % [sim.towns(0).size(), p.realm.fleet.size()])
	var seats = sim.players.map(func(f): return f.stars.colonies.keys()[0])
	check(seats[0] != seats[1] and seats[1] != seats[2], "own stars " + str(seats))
	var stats = {}
	for n in F.all(sim): stats[F.row(sim, n).kind] = stats.get(F.row(sim, n).kind, 0) + 1
	print("powers ", stats)
	check(stats.get("empire", 0) >= 8 and stats.get("port", 0) >= 4 and stats.get("corsair", 0) >= 4, "powers mustered")
	await shot("alien_home", 40)
	# Two peoples share a world, and war closes it.
	var foe = sim.players[1]
	var world_ = p.space.sites.keys()[0]
	D.spawn(app, 0, "Settler", "planetary", world_)
	check(sim.settle_world(p.realm.fleet.back(), 5) == "", "a town there")
	sim.active = 1; sim.p = foe
	D.spawn(app, 1, "Settler", "planetary", world_)
	check(sim.settle_check(foe.realm.fleet.back(), 5) != "", "same ground refused")
	check(sim.settle_world(foe.realm.fleet.back(), 9) == "", "a second people on that world " + sim.settle_check(foe.realm.fleet.back(), 9))
	sim.active = 0; sim.p = p
	D.own(sim, foe, "planetary", world_)
	check(A.holds(sim, p, "planetary", world_) and A.holds(sim, foe, "planetary", world_), "both live there")
	# Diplomacy.
	var port = F.ours(sim, "stellar").filter(func(n): return F.row(sim, n).kind == "port")[0]
	var gang = F.ours(sim, "stellar").filter(func(n): return F.row(sim, n).kind == "corsair")[0]
	var realm = F.ours(sim, "stellar").filter(func(n): return F.row(sim, n).kind == "empire" and sim.Aliens.starfaring(sim, sim.galaxy.polity(n)))[0]
	for n in [port, gang, realm]: D.meet(sim, p, n)
	p.stock.Gold = 5000
	# A free port and a corsair clan are small powers like any other, and an empire is a people like any other.
	var C = sim.Clans
	var harbor = F.post(sim, port)
	var clan = F.post(sim, gang)
	check(harbor.type == "Envoy" and clan.type == "Warden" and sim.label(harbor.id) == port and p.opinion.size() > clan.id, "in the list of small powers")
	for n in 4:
		check(sim.diplomacy(harbor.id, "Offer gift") == "", "gift")
		# One gift a turn is the rule, so the note of it is taken away between them.
		p.gifted.erase(harbor.id)
	check(C.standing(sim, p, harbor) == 1 and sim.diplomacy(harbor.id, "Become suzerain") == "" and harbor.overlord == 0 and harbor.id in p.allies, "suzerain")
	C.quests(sim, p)
	check(C.quest(harbor, 0) != null and C.quest(harbor, 0).text != "", "asks a favor")
	var purse = p.stock.Gold
	C.income(sim, p)
	check(p.stock.Gold > purse or C.row(harbor)[3].get("gold", 0) == 0, "pays its suzerain")
	check(F.hostile(sim, p, gang) and sim.diplomacy(clan.id, "Pay tribute") == "" and not F.hostile(sim, p, gang), "tribute")
	var before_ = p.realm.fleet.size()
	check(sim.diplomacy(clan.id, "Hire mercenaries") == "" and p.realm.fleet.size() == before_ + 1, "hired ship")
	check(sim.diplomacy(clan.id, "Incite raid") == "" and F.row(sim, gang).prey > 0, "raid")
	F.row(sim, gang).erase("prey")
	clan.scheme = {0: sim.turn}
	C.betray(sim, clan)
	check(F.hostile(sim, p, gang) and F.row(sim, gang).prey == 0, "a clan can break its word")
	F.row(sim, gang).erase("prey")
	clan.truce.clear()
	p.opinion[clan.id] = -10
	var court = F.id_of(sim, realm)
	check(court >= sim.statecraft.FAR and sim.label(court) == realm, "number of an empire")
	for n in 5:
		check(sim.diplomacy(court, "Offer gift") == "", "gift to an empire")
		p.gifted.erase(court)
	check(sim.diplomacy(court, "Embassy") == "" and sim.diplomacy(court, "Embassy") != "" and sim.diplomacy(court, "Alliance") != "", "embassy first")
	app.audience_for(court)
	await shot("audience_empire", 40)
	app.audience_for(harbor.id)
	await shot("audience_port", 40)
	app.audience_for(clan.id)
	await shot("audience_clan", 40)
	app.close()
	await spying(sim, p, port, gang, realm, foe)
	check(sim.diplomacy(court, "Declare war") == "" and F.hostile(sim, p, realm), "war with an empire")
	for n in 3: F.launch(sim, realm)
	app.open_galaxy()
	app.city_tab = "Trade"
	app.fly_to("stellar", F.row(sim, port).seat)
	await shot("port", 60)
	# A merchant starts a route from a settlement with one click, and nowhere else.
	var dock = F.row(sim, port).seat
	D.spawn(app, 0, "Merchant", "stellar", dock)
	check(app.trade_ends().is_empty() and R.route_check(sim, p, p.realm.fleet.back(), seats[0]) != "", "not outside a settlement")
	p.realm.fleet.pop_back()
	D.spawn(app, 0, "Merchant", "stellar", seats[0])
	var trader = p.realm.fleet.back()
	app.pick_fleet(trader.unit.uid)
	check(dock in app.trade_ends(), "a free port trades")
	app.starmap.distance = 26.0
	app.pick_place(dock)
	await rest(50 if not quick else 2)
	app.space_hover = ""
	app.weigh_course(app.starmap, dock)
	check(is_instance_valid(app.deal_box), "box over the destination")
	await shot("route", 10)
	app.route_to(dock)
	check(trader.has("route") and app.fleet_sel < 0, "route started and let go")
	# A fight with a corsair, then its den.
	D.spawn(app, 0, "Star cruiser", "stellar", F.row(sim, gang).seat)
	var ship = p.realm.fleet.back()
	F.launch(sim, gang)
	check(A.strike_check(sim, p, ship, ship.at) == "", "can strike " + A.strike_check(sim, p, ship, ship.at))
	print(A.odds(sim, p, ship, ship.at))
	for n in 40:
		if not F.live(sim, gang): break
		ship.erase("spent"); ship.unit.hp = 100; ship.tank = 3
		A.strike(sim, p, ship, ship.at)
	check(not F.live(sim, gang) and p.realm.get("sunk", 0) > 0, "den burned")
	app.fly_to("stellar", F.row(sim, realm).seat)
	app.starmap.distance = 14.0
	await shot("empire", 90)
	# Craft classes.
	check(A.edge("Orbital interceptor", "Boarding sloop") > 1.0 and A.edge("Boarding sloop", "Orbital interceptor") == 1.0, "classes")
	# Another galaxy, with stars and peoples of its own, reached by ship and by gate.
	var near = sim.cosmos.galaxies.filter(func(g): return g.name != "Home galaxy")
	near.sort_custom(func(a, b): return a.pos.length() < b.pos.length())
	for e in [["Spiral", "spiral"], ["Elliptical", "elliptical"], ["Irregular", "irregular"]]:
		var all = near.filter(func(g): return g.kind == e[0])
		if all.is_empty(): continue
		app.open_galaxy(all[0].name)
		app.starmap.distance = 80.0
		await shot("galaxy_" + e[1], 60)
	var gal = near[0].name
	var before = sim.galaxy.polities.size()
	app.open_galaxy(gal)
	check(sim.galaxy.inside(gal).size() > 20 and app.starmap.gal == gal and app.starmap.nodes.size() > 20, "inside " + gal)
	D.spawn(app, 0, "Star cruiser", "galactic", gal)
	var scout = p.realm.fleet.back()
	scout.scale = "galactic"
	check(A.shift(sim, p, scout, false) == "" and scout.scale == "stellar" and sim.galaxy.place_of(scout.at) == gal, "into " + gal)
	var home_star = sim.galaxy.systems[sim.galaxy.home].name
	D.raise(sim, p, home_star, "Star gate")
	D.raise(sim, p, scout.at, "Star gate")
	var hop = A.way(sim, p, scout, home_star)
	check(hop.size() == 1 and hop[0][1] == 1, "gate " + str(hop))
	app.pick_fleet(scout.unit.uid)
	app.gate_step()
	app.redraw_realm()
	app.starmap.distance = 7.0
	await shot("gate", 90)
	# Sky: every disaster runs its course, and every marvel has a place.
	print("marvels ", sim.Finds.marvels(sim))
	for k in sim.Tempests.KINDS:
		var row = sim.Tempests.KINDS[k]
		var spots = A.places(sim, row[0], {"planetary": sim.system.bodies[2].name, "stellar": home_star, "galactic": "Home galaxy"}[row[0]]).filter(func(n): return R.kind(sim, row[0], n) in row[1] and not R.home(sim, n))
		if k == "Supernova": spots = spots.filter(func(n): return sim.galaxy.systems[sim.galaxy.find(n)].kind == "Star" and F.at(sim, n) == "")
		if spots.is_empty(): continue
		D.own(sim, p, row[0], spots[0])
		var e = sim.Tempests.brew(sim, k, spots[0])
		e.due = sim.turn + 2
		e.until = e.due + row[3]
		check(sim.hazards.GRADES[k].size() == 3 and sim.hazards.catalog()[k].harm, "in the list of disasters")
		check(sim.hazards.grade_name(k, 1) in sim.Tempests.words(sim, e), "graded")
	var blows = {}
	for n in 11:
		sim.next_turn()
		for e in sim.hazards.recent: if e.has("place"): blows[e.kind] = e.msg
	print(blows)
	check(blows.size() > 8, "they stand among the disasters of the turn")
	check(sim.turn == 482 and sim.winner < 0 and sim.p == p, "nobody wins at once")
	check(sim.Doom.ruins(sim).values().any(func(r): return r.kind == "Neutron star"), "supernova leaves an ember")
	var finds = A.places(sim, "stellar", home_star).filter(func(k): return sim.Finds.at(sim, "stellar", k) != "")
	check(finds.size() > 5, "discoveries")
	for k in finds.slice(0, 12):
		ship.at = k; ship.to = ""; ship.unit.hp = 100
		sim.Finds.open(sim, p, ship)
	for row in sim.Tempests.KINDS.values(): check(ResourceLoader.exists("res://art/production/%s.svg" % row[9]), "sign " + row[9])
	for row in sim.Finds.MARVELS.values(): check(ResourceLoader.exists("res://art/production/%s.svg" % row[3]), "sign " + row[3])
	# Every work and craft, side by side.
	for k in R.STRUCTURES: check(sim.Emblems.ICONS.has(R.STRUCTURES[k][7]) or ResourceLoader.exists("res://art/icons/%s.svg" % R.STRUCTURES[k][7]), "sign of " + k)
	app.open_galaxy()
	app.pick_fleet(-1)
	for tab in 8:
		app.debug_on = true
		D.tab = tab
		app.rebuild()
		await rest(1)
	app.debug_on = false
	sim.Tempests.brew(sim, "Ion storm", seats[0]).due = sim.turn + 1
	app.fly_to("stellar", seats[0])
	check(preload("res://src/ui/notes.gd").threats(sim, p).any(func(t): return t.place == seats[0]), "warned")
	var stands = func(n): return app.hud.get_children().any(func(c): return str(c.name).begins_with(n) and not c.is_queued_for_deletion())
	check(stands.call("PlacePanel") and stands.call("PlaceStores") and not stands.call("Notice"), "notices keep out from behind the stockpile")
	app.shut_place()
	check(not stands.call("PlacePanel") and not stands.call("PlaceStores") and stands.call("Notice"), "menus put away, notices back")
	await shot("menus_away", 60)
	if not quick:
		# The mouse beside a star: four pointers circle it, and nothing else does.
		var map = app.starmap
		var where = func(k): return map.cam.unproject_position(map.nodes[k].global_position)
		var other = map.nodes.keys().filter(func(k): return k != seats[0] and not k.begins_with("_") and not map.cam.is_position_behind(map.nodes[k].global_position) and Rect2(300, 200, 800, 380).has_point(where.call(k)))[0]
		Input.warp_mouse(where.call(other) + Vector2(16, 12))
		await shot("star_pointer", 10)
		# Without a window there is no pointer to move.
		if DisplayServer.get_name() != "headless": check(map.plates.pointed != "", "the pointers find a star")
	app.pick_place(seats[0])
	check(stands.call("PlacePanel"), "and back again")
	await shot("alarms", 60)
	if not quick:
		for k in ["Star gate", "Library of suns", "Star shield"]: D.raise(sim, p, seats[0], k)
		app.fly_to("stellar", seats[0])
		app.redraw_realm()
		app.starmap.distance = 6.0
		await shot("star_works", 60)
		var far = near[1].name
		D.own(sim, p, "galactic", far)
		for k in ["Filament gate", "Crown of stars", "Cosmic loom", "Void shield"]: D.raise(sim, p, far, k)
		sim.Tempests.brew(sim, "Quasar flare", far).due = sim.turn
		app.fly_to("galactic", far)
		app.redraw_realm()
		app.webmap.distance = 34.0
		await shot("web_works", 60)
		var hub = sim.system.bodies[2].name
		for k in ["World gate", "Freeport", "Deflector array", "Fleet academy"]: D.raise(sim, p, hub, k)
		for k in ["Survey cutter", "Drone carrier", "Rail destroyer", "Boarding sloop"]: D.spawn(app, 0, k, "planetary", hub)
		app.open_solar()
		app.fly_to("planetary", hub)
		app.orrery.distance = 2.2
		await shot("solar_works", 60)
	await gallery()
	# The rest of them go on playing, and it all comes back from a file.
	for n in 25:
		sim.next_turn()
		if sim.winner >= 0: break
	print("news ", p.events.slice(-14))
	print("fleets ", F.all(sim).keys().map(func(n): return [n, F.row(sim, n).fleet.size(), F.row(sim, n).stars.size()]))
	var kept = sim.to_bytes()
	var again = sim.get_script().new()
	check(again.from_bytes(kept), "loads")
	check(again.galaxy.entered == sim.galaxy.entered and again.galaxy.systems.size() == sim.galaxy.systems.size() and again.galaxy.find(scout.at) == sim.galaxy.find(scout.at), "galaxies come back")
	print("PASS • frontier")
	quit()

## The missions known from the ground, against every kind of power, a caught agent, and those who spy back.
func spying(sim, p, port, gang, realm, foe):
	var S = sim.Shadows
	var F = sim.Starfolk
	var sc = sim.statecraft
	var rng = RandomNumberGenerator.new()
	rng.seed = 5
	var free = sc.free_agents(sim, p)
	check(free >= 5, "agents %d" % free)
	for n in 2: F.launch(sim, gang)
	F.row(sim, gang).loot = 60
	F.row(sim, realm).stars = ["One", "Two", "Three"]
	F.launch(sim, realm)
	F.post(sim, port).overlord = foe.id
	foe.opinion[F.id_of(sim, port)] = 30
	foe.realm.claims["Far post"] = sim.turn
	var bare = p.tech.duplicate()
	p.tech.erase("Galactic Charter")
	for name in [port, gang, realm]:
		var id = F.id_of(sim, name)
		check(id in S.marks(sim, p), "a mark")
		for k in ["Gather intelligence", "Sabotage", "Incite unrest"] + (["Steal knowledge"] if name == realm and S.check(sim, p, id, "Steal knowledge") == "" else []):
			check(sc.assign(sim, p, id, k) == "" and S.tip(sim, id, k) != "", "%s: %s" % [name, k])
			sc.ops(p).pop_back()
			S.succeed(sim, p, id, k, rng)
	p.tech = bare
	for n in 12: S.beyond(sim, p, foe, "Incite unrest", rng); S.beyond(sim, p, foe, "Sabotage", rng)
	check(foe.realm.raid.has("Far post") and S.watching(sim, p, F.id_of(sim, realm)) and F.row(sim, realm).stars.size() == 2 and F.post(sim, port).overlord == -1, "missions done")
	check(p.realm.fleet.any(func(s): return s.unit.kind in F.kinds(sim, F.row(sim, gang), 14) and s.unit.owner == p.id and not s.has("folk")), "a captain came over")
	foe.realm.raid.erase("Far post")
	foe.realm.claims.erase("Far post")
	F.row(sim, realm).stars = []
	# Caught, held and bought free.
	var far = F.id_of(sim, realm)
	sc.assign(sim, p, far, "Gather intelligence")
	check(S.caught(sim, p, sc.ops(p).back()) and sc.free_agents(sim, p) == free - 1, "held")
	check(sim.diplomacy(far, "Free our agent") == "" and sc.free_agents(sim, p) == free, "bought free")
	for n in 40: S.strike(sim, p, realm, rng)
	check(realm in p.realm.captives and sim.diplomacy(far, "Question their spy") == "" and realm not in p.realm.captives, "their spy")
	check(sim.diplomacy(far, "Sanctions") == "" and sim.diplomacy(far, "Trade pact") != "" and sim.diplomacy(far, "Lift sanctions") == "", "sanctions")
	check(sim.diplomacy(far, "Denounce") == "" and F.cause(sim, p, realm) == 1, "denounced")
	p.realm.cried[realm] = sim.turn - 6
	check(F.cause(sim, p, realm) == 2, "a formal war")
	for s in p.realm.fleet: s.unit.hp = 100
	p.realm.raid.clear()
	p.stock.Gold = 5000
	sc.assign(sim, p, far, "Gather intelligence")
	sc.assign(sim, p, p.id, "Counter-intelligence")
	app.SpaceDebug.meet(sim, foe, realm)
	for n in 12: sc.ai_spy(sim, foe, rng)
	check(sc.ops(foe).any(func(o): return o.target >= sim.players.size()), "a computer ruler sends one")
	app.spy_target = far
	app.open("Intelligence")
	await shot("intelligence", 10)
	app.close()
	F.post(sim, port).overlord = p.id
	app.open("Diplomacy")
	await shot("council", 40)
	app.close()

## All the new shapes in rows, to be looked at.
func gallery():
	if quick: return
	app.open_galaxy()
	var S = load("res://src/shipwright.gd")
	for set_ in [S.LOOKS.values() + S.WORKS.values(), ["Crystalline", "Swarm", "Cephalid", "Radial", "Rooted", "Serpent", "Myriapod", "Machine", "Shelled", "Winged"]]:
		app.starmap.plates.clear()
		app.starmap.wipe()
		app.starmap.lamps_out()
		var seen = []
		for k in set_: if k not in seen: seen.append(k)
		for j in seen.size():
			var n = S.build(app.starmap, seen[j], Color("5fb8ff")) if S.build(app.starmap, seen[j], Color.RED) else S.alien(app.starmap, seen[j], Color.from_hsv(j * 0.1, 0.6, 0.95))
			var hold = Node3D.new()
			hold.add_child(n)
			n.rotation = Vector3(0.35, 0.7, 0)
			hold.position = Vector3((j % 7 - 3) * 1.6, 0, (int(j / 7.0) - (seen.size() / 14.0) + 0.5) * 1.9)
			app.starmap.add_child(hold)
		app.starmap.selected = ""
		app.starmap.middle = Vector3.ZERO
		app.starmap.yaw = PI / 2
		app.starmap.pitch = 1.1
		app.starmap.distance = 12.0
		app.starmap.eased = 12.0
		app.starmap.last_at = Vector3.ZERO
		app.starmap.last_key = ""
		app.hud.visible = false
		await shot("gallery_%d" % seen.size(), 30)
		app.hud.visible = true
	app.open_galaxy()
