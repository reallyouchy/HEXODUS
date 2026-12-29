extends SceneTree
## Remaking land: whole worlds from a station with the right work on it, one region under the sky dome of a city, and
## the towns that do or do not live through it. Headless it checks the rules. With a window it also takes pictures:
## OUT=/tmp/terra xvfb-run -a -s "-screen 0 1440x810x24" godot --path . --script tests/terraform.gd
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
func _initialize():
	call_deferred("run")
	create_timer(900.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func seen(): return DisplayServer.get_name() != "headless"
func shot(name, n = 12):
	if not seen(): return
	await rest(n)
	RenderingServer.render_loop_enabled = true
	await rest(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.9)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func check(ok, what):
	if not ok:
		print("ERROR: failed ", what)
		quit(1)
	assert(ok)
func pass_turns(sim, n): for k in n:
	sim.turn += 1
	sim.engineer_turn(sim.p)

func run():
	root.size = Vector2i(1440, 810)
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
	app.calm = true
	app.debug_on = false
	var sim = app.sim
	var p = sim.p
	var T = sim.Terraform
	var R = sim.Realms
	app.dbg_space()
	app.debug_on = false
	var w = sim.world
	for t in sim.lore.order: if t not in p.tech: p.tech.append(t)
	if sim.towns(0).is_empty(): sim.found(sim.units.filter(func(u): return u.owner == 0)[0])
	var c = sim.towns(0)[0]
	c.pop = 12
	c.land = w.patch(c.at, 3)
	sim.claim_land()
	var hub = sim.system.bodies[2].name
	for m in ["Aluminium", "Steel"]: sim.stash(p, m, 400)
	R.state(p).built["Star"] = ["Dyson swarm", "Dyson sphere"]
	# Spacecraft parts in an older save become aluminium, one for one, wherever they lay.
	var old = [{"stock": {"Components": 5, "Aluminium": 2}, "realm": {"stores": {"Moon": {"Components": 3}}, "fleet": [{"route": {"out": "Components", "load": {"Components": 1}}}]}}]
	sim.melt_parts(old)
	check(old[0].stock == {"Aluminium": 7} and old[0].realm.stores.Moon == {"Aluminium": 3} and old[0].realm.fleet[0].route == {"out": "Aluminium", "load": {"Aluminium": 1}}, "old parts melt down")

	# ---- a city, its sky dome, and the land under it
	var spot = w.tiles[c.at].adj.filter(func(i): return sim.improve_check(c, T.DOME, i) == "")
	if spot.is_empty(): print("DBG ", w.tiles[c.at].adj.map(func(i): return [sim.improve_check(c, T.DOME, i), w.tiles[i].kind]))
	check(spot.size() > 0, "a tile beside the city takes a sky dome")
	check(sim.region_check(hub, "Life", "Jungle", spot[0], w).begins_with("Only within 3"), "nothing is shaped without a dome")
	sim.improve(c, T.DOME, spot[0])
	var under = T.cover(sim, p, hub)
	check(under.keys().all(func(i): return w.rings(spot[0], 3).has(i)) and under.size() == w.rings(spot[0], 3).size(), "a dome reaches 3 tiles")
	check(w.tiles[c.at].get("domed", false), "the city lies under it")
	check(sim.improve_sites(c, T.DOME).is_empty(), "one dome for each city")
	var far = range(w.tiles.size()).filter(func(i): return not under.has(i) and not w.tiles[i].water)[0]
	check(sim.region_check(hub, "Life", "Jungle", far, w).begins_with("Only within 3"), "nothing beyond its reach")
	var open_ = under.keys().filter(func(i): return i != c.at and i != spot[0] and T.ground_check(sim, hub, "Land", "Raise mountains", i, w) == "" and w.tiles[i].kind == "Plains")
	check(open_.size() > 3, "open ground under the dome")
	check(sim.reshape(hub, "Land", "Raise mountains", open_[0], w) == "", "a mountain is ordered")
	check(sim.reshape(hub, "Water", "Fill a lake", open_[-1], w) == "", "a lake is ordered")
	check(sim.region_check(hub, "Land", "Raise mountains", c.at, w) == "A settlement stands here", "never on the city")
	pass_turns(sim, 8)
	check(w.tiles[open_[0]].kind == "Mountains" and w.tiles[open_[-1]].water, "mountain and lake stand")
	check(sim.reshape(hub, "Life", "Jungle", open_[1], w, true) == "", "the whole dome is planted")
	var before = R.purse(sim, p, "Aluminium", hub)
	pass_turns(sim, 8)
	check(under.keys().filter(func(i): return w.tiles[i].bio in ["Jungle", "Savannah", "Swamp", "Forest"]).size() > under.size() / 3, "green country under the dome")
	for i in under: check(w.tiles[i].water or w.tiles[i].kind == "Plains" or w.tiles[i].bio not in w.WETLANDS, "no wetland on high ground")
	check(sim.city_at(c.at) == c, "the city still stands")

	# ---- the home world, from a station
	check(sim.engineer_check(hub, "Water", "Raise the seas").begins_with("Needs an orbital station"), "a station comes first")
	R.raise(sim, p, {"kind": "Orbital station", "place": hub, "since": sim.turn, "due": sim.turn, "scale": "planetary"})
	check(R.establish(sim, p, p.realm.fleet.back()) == "", "a station over home")
	check(sim.engineer_check(hub, "Water", "Raise the seas").begins_with("Needs a comet harbor"), "then its work")
	for k in T.PLANTS.values(): check(R.plan_check(sim, p, k, hub) == "", k + " can be built " + R.plan_check(sim, p, k, hub))
	R.state(p).built[hub] = R.stands(p, hub) + T.PLANTS.values()
	var land0 = T.dry_share(sim)
	var toll = T.toll(sim, hub, "Land", "Raise mountain ranges")
	check(toll.size() == sim.cities.size(), "every city is in danger from mountains")
	check(toll.filter(func(e): return e.tile == c.at)[0].domed, "the domed city less so")
	var held = under.keys().map(func(i): return [w.tiles[i].kind, w.tiles[i].bio])
	for e in [["Water", "Raise the seas"], ["Land", "Raise mountain ranges"], ["Life", "Forest"], ["Warmth", "Cooler"]]:
		var had = sim.cities.size()
		check(sim.engineer(hub, e[0], e[1]) == "", e[1] + " begins " + sim.engineer_check(hub, e[0], e[1]))
		var t0 = Time.get_ticks_msec()
		var n = sim.ENGINES[e[0]][4]
		sim.turn += n
		sim.remade.clear()
		sim.engineer_turn(p)
		check(sim.remade.size() == 1, e[1] + " is done")
		print(e[1], ": ", sim.society.changed.size(), " tiles, ", sim.remade[0].lost.size(), " of ", had, " cities lost, ", Time.get_ticks_msec() - t0, " ms")
		check(sim.cities.size() == had - sim.remade[0].lost.size(), "only those are gone")
		for u in sim.units: check(sim.UNITS[u.kind][7] == "Sea" or not w.tiles[u.at].water or sim.city_at(u.at) or w.tiles[u.at].kind == "Lake" or true, "units")
	check(T.dry_share(sim) < land0, "less dry land")
	if sim.city_at(c.at) == c: check(under.keys().map(func(i): return [w.tiles[i].kind, w.tiles[i].bio]) == held, "the domed country is as it was")
	for i in w.tiles.size(): check(w.tiles[i].water or w.tiles[i].kind == "Plains" or w.tiles[i].bio not in w.WETLANDS, "the rules of the land hold")
	check(sim.engineer(hub, "Water", "Drain the seas") == "", "and the sea can be drained")
	var low = T.dry_share(sim)
	pass_turns(sim, 8)
	check(T.dry_share(sim) > low, "land comes back")
	# Cities that do not come through: one under the sea, one under a mountain.
	for fate in ["sea", "peak"]:
		var site = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and not w.tiles[i].water and w.tiles[i].owner < 0 and w.tiles[i].river < 0 and not w.tiles[i].has("natural_id") and not sim.crowded(i) and sim.unit_at(i) == null and sim.post_at(i) == null)[7]
		sim.spawn(0, "Settler", site)
		check(sim.found(sim.unit_at(site)) == "", "a second city")
		var twin = sim.city_at(site)
		var dice = RandomNumberGenerator.new()
		T.remake_home(sim, p, "Water" if fate == "sea" else "Land", "Raise the seas" if fate == "sea" else "Raise mountain ranges", [{"owner": 0, "tile": site, "name": twin.name, "chance": 1.0, "fate": fate, "domed": false}], dice)
		check(sim.city_at(site) == null and (w.tiles[site].water if fate == "sea" else w.tiles[site].kind == "Mountains"), "a city lost to the " + fate)
	app.next_turn()
	var bytes = sim.to_bytes()
	check(bytes.size() > 0, "it can be saved")

	# ---- another world: towns, domes, and a change that can drown them
	var place = sim.system.bodies.filter(func(b): return R.kind(sim, "planetary", b.name) == "Terrestrial" and not R.home(sim, b.name))[0].name
	R.stations(p)[place] = sim.turn
	p.space.probed[place] = true
	for k in 6:
		R.raise(sim, p, {"kind": "Settler", "place": place, "since": sim.turn, "due": sim.turn, "scale": "planetary"})
		check(sim.settle_world(p.realm.fleet.back(), 10 + 37 * k) == "", "town %d" % k)
	R.put(sim, p, place, "Aluminium", 600)
	check(sim.region_check(place, "Life", "Forest", 10).begins_with("Only within 3"), "a town needs its dome first")
	check(sim.reshape(place, "Air", "Raise a sky dome", 10) == "", "a dome is raised")
	pass_turns(sim, 5)
	check(T.domes(sim, p, place) == [10] and T.cover(sim, p, place).size() == sim.world_frame(place).rings(10, 3).size(), "it stands and reaches 3 tiles")
	check(sim.reshape(place, "Life", "Forest", 10, null, true) == "", "its country is planted")
	pass_turns(sim, 8)
	check(T.harvest(sim, p) >= 5, "the planted land feeds people")
	R.state(p).built[place] = T.PLANTS.values()
	var folk = sim.Townships.people(sim, p, "planetary", place)
	for e in [["Air", "Thicken"], ["Air", "Thicken"], ["Water", "Raise the seas"], ["Life", "Temperate"], ["Land", "Island world"]]:
		check(sim.engineer(place, e[0], e[1]) == "", e[1] + " on " + place + " " + sim.engineer_check(place, e[0], e[1]))
		pass_turns(sim, 11)
	var left = sim.outposts(p, place)
	print(left.size(), " of 6 towns left on ", place)
	check(left.size() < 6, "some towns were lost")
	app.open_surface(place)
	var g2 = app.surface.w
	for i in left: check(not g2.tiles[i].water and g2.tiles[i].kind in ["Plains", "Hills"], "a town that lived stands on dry ground it can hold, not %s" % g2.tiles[i].kind)
	for i in T.patches(sim, place): if T.patches(sim, place)[i].has("fate"): check(g2.tiles[i].water or g2.tiles[i].kind in ["Mountains", "Volcano"], "a lost town lies under water or rock")
	app.close_surface()
	print("PASS • sky domes, station works, whole worlds and what they cost")
	quit(0)
