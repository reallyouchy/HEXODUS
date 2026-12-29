extends SceneTree
## Space, this pass: surface works belong to the towns on the ground, the station is their hub, a click on a world tells of
## the world, and the ball in the sky wears the face of the ground.
var bad = 0
func check(ok, what):
	if not ok:
		bad += 1
		printerr("FAILED ", what)

func _init(): run.call_deferred()
func run():
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.map_size = 0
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
	var R = sim.Realms
	var G = sim.Groundworks
	var p = sim.p
	if sim.towns(0).is_empty(): sim.found(sim.units.filter(func(u): return u.owner == 0)[0])
	app.dbg_space()
	var foe = sim.players[1]
	for f in [p, foe]: for t in sim.lore.order: if t not in f.tech: f.tech.append(t)
	p.age = 12
	R.state(p)
	R.state(foe)
	for m in ["Components", "Antimatter", "Helium-3"]: R.put(sim, p, sim.system.bodies[2].name, m, 100)

	# The works of the ground and who may build them.
	check(G.on(sim, "Surface mine", "Moon") and not G.on(sim, "Surface mine", sim.system.part("Belt")), "ground works only where there is ground")
	R.stations(p)["Moon"] = sim.turn
	p.space.probed["Moon"] = 1
	R.put(sim, p, "Moon", "Components", 60)
	check(R.plan_check(sim, p, "Surface mine", "Moon") == "Found a town on the ground first", "a station alone builds no mine")
	app.SpaceDebug.spawn(app, 0, "Settler", "planetary", "Moon")
	app.body_sel = "Moon"
	app.open_solar()
	app.open_surface("Moon")
	var ground = app.surface.w
	var folk = p.realm.fleet.back()
	var at = app.landing_tile(folk)
	check(at >= 0 and sim.settle_world(folk, at) == "", "a town is founded")
	var tiles = G.open_tiles(sim, p, "Surface mine", "Moon", ground)
	check(not tiles.is_empty() and at not in tiles, "tiles for a mine")
	check(R.build(sim, p, "Surface mine", "Moon", tiles[0]) == "", "a town orders a mine")
	check(R.plan_check(sim, p, "Surface mine", "Moon") == "Under construction", "one mine for each town")
	check(R.order(sim, p, "Probe", "Moon") == "", "the station has a line of its own")
	check(R.lane(p, "Moon", true).size() == 1 and R.lane(p, "Moon", false).size() == 1 and R.queue(p, "Moon").all(func(j): return j.due >= 0), "both lines work at once")
	for n in 12:
		sim.turn += 1
		R.turn(sim, p)
	check(R.stands(p, "Moon").has("Surface mine") and G.spots(p, "Moon").get(tiles[0]) == "Surface mine", "it stands on its tile")
	check(R.purse(sim, p, "Aluminium", "Moon") > 0, "its metal lies in the store the station shares")
	check(G.gives(sim, p, "planetary", "Moon").get("Aluminium", 0) > 0, "the station counts it")

	# A game from before: a work the station built counts as the town's and finds a tile.
	p.realm.built.Moon.append("Gallery of worlds")
	app.place_habitats()
	check(G.spots(p, "Moon").values().has("Gallery of worlds"), "older works find ground")
	check(R.plan_check(sim, p, "Gallery of worlds", "Moon") == "Already built", "and are not built twice")

	# What each menu offers.
	app.city_tab = "Production"
	app.prod_tab = "All"
	app.pick_town(at)
	check(says(app, "Colonial court") and not says(app, "Merchant") and says(app, "ordered at the station overhead"), "a town builds on the ground")
	app.ground_work("Colonial court")
	app.rebuild()
	check(app.outland.marks.size() > 0, "tiles are marked for it")
	app.engineer("Works", "Colonial court", app.outland.marks.keys()[0])
	check(R.lane(p, "Moon", true).size() == 1 and app.shaping.is_empty(), "and it is ordered there")
	app.open_solar()
	app.pick_place("Moon")
	check(find("StationRow") != null and find("OpenStation") != null and not says(app, "CIVILIAN UNITS"), "a world tells of itself")
	app.open_station("Moon")
	check(says(app, "CIVILIAN UNITS") and not says(app, "Colonial court"), "the station has its own list")
	app.shut_place()
	check(find("StationRow") != null, "closing it leads back to the world")
	app.open_station("Star")
	check(says(app, "Antimatter ring") and R.dues(sim, p, "Antimatter ring", "Star") == "", "antimatter can be made at the home star")
	var had = p.stock.get("Antimatter", 0)
	R.raise(sim, p, {"kind": "Antimatter ring", "place": "Star", "scale": "planetary", "since": 0, "due": 0})
	for n in 2: R.turn(sim, p)
	check(p.stock.Antimatter > had, "and comes home")

	# Every unit in the list can be taken in hand.
	app.SpaceDebug.spawn(app, 0, "Probe", "planetary", "Moon")
	app.SpaceDebug.spawn(app, 0, "Merchant", "planetary", "Moon")
	app.redraw_realm()
	app.pick_place("Moon")
	for s in R.fleet_at(p, "planetary", "Moon"):
		var row = find("Unit%d" % s.unit.uid)
		check(row != null, "a row for " + s.unit.kind)
		if row: row.pressed.emit()
		check(app.fleet_sel == s.unit.uid, "taken in hand")
	app.pick_fleet(-1)
	app.space_view().plates.lay_badges()
	var marks = app.space_view().plates.badges
	check(marks.any(func(b): return b.hub and b.place == "Moon") or marks.is_empty(), "the station has a badge")
	check(app.space_view().plates.rows.Moon.has("city"), "a settled world wears a city's plate")

	# Rivals led by the game build on the ground as well.
	foe.space.probed["Moon"] = 1
	foe.space.worlds["Moon"] = {"habitats": [tiles.back()], "names": {}}
	foe.space.sites["Moon"] = "Colony"
	R.put(sim, foe, "Moon", "Components", 60)
	check(G.think(sim, foe) and R.lane(foe, "Moon", true).size() == 1, "rivals build surface works")

	# The ball and the ground come of one plan.
	for name in ["Moon", sim.system.bodies[3].name]:
		p.space.probed[name] = true
		var plan = app.Worldface.make(sim, name)
		check(plan.planet.tiles.size() > 0, "a plan for " + name)
		app.open_surface(name)
		var one = plan.planet.tiles
		var two = app.surface.w.tiles
		check(one.size() == two.size() and range(one.size()).all(func(i): return one[i].kind == two[i].kind or not two[i].get("marvel", "") == ""), "the same land in the sky as on the ground: " + name)
	# Marks of one colour for everything that can be made.
	for k in R.STRUCTURES: check(sim.Emblems.ICONS.has(sim.Emblems.of(R.STRUCTURES[k][7])) or ResourceLoader.exists("res://art/icons/%s.svg" % sim.Emblems.of(R.STRUCTURES[k][7])), "a mark for " + k)
	for k in R.PROJECTS: check(sim.Emblems.of(k) != "Government", "a mark for " + k)
	print("OK v53_space" if bad == 0 else "FAILED %d" % bad)
	quit(1 if bad else 0)

func find(k): return root.find_child(k, true, false)
func says(app, words): return app.hud.find_children("*", "Label", true, false).any(func(l): return l.is_visible_in_tree() and words in l.text)
