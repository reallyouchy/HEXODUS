extends SceneTree
## Everything that can be built, dug or grown has a shape of its own on the map.
var bad = 0
func _initialize(): call_deferred("run")
func run():
	create_timer(100).timeout.connect(func(): quit(1))
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.launch()
	for n in 3000:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	var sim = app.sim
	var s = app.g.scape
	var miss = func(kind, k, why):
		bad += 1
		print("FAIL ", kind, " ", k, ": ", why)
	for age in [0, 3, 6, 8, 10, 12, 13, 14]:
		sim.p.age = age
		for k in sim.BUILD:
			if k in sim.WONDERS or k in ["Upgrade walls", "City walls", "Aqueduct"]: continue
			if not s.meshes.has(s.model_for(k, 0)): miss.call("building", k, "no model %s in age %d" % [s.model_for(k, 0), age])
		for n in 5: for part in ["Bulwark_%d" % n, "Turret_%d" % n, "Fort_%d" % n]: if age == 0 and not s.meshes.has(part): miss.call("walls", part, "no model")
	var land = range(sim.world.tiles.size()).filter(func(i): return sim.world.tiles[i].kind == "Plains" and not sim.world.tiles[i].water and not sim.city_at(i))[0]
	var sea = range(sim.world.tiles.size()).filter(func(i): return sim.world.tiles[i].water)[0]
	# Every kind of ore and stone is told apart, and the look of the land and the town moves on with the ages.
	for k in sim.Works.GEMS: if not s.meshes.has(k): miss.call("resource", k, "no stone of its own")
	for k in ["Temple", "School", "University", "Hospital", "Courthouse", "Harbor", "Theater", "Market", "Library", "Barn", "Ranch", "Adit", "Headframe", "Lodge cabin", "Sawmill shed", "Quarry pit"]:
		for look in ["_c", "_d", "_e"]: if not s.meshes.has(k + look): miss.call("age", k, "no look " + look)
	for n in 15: for k in ["Yard_%d", "Gear_%d"]: if not s.meshes.has(k % n): miss.call("age", k % n, "no model")
	for k in sim.Works.INFRA:
		if sim.Highways.link(k) or k == "Sea wall": continue
		# Works in a river and earthworks are carved out of the land itself, once a map is laid out round them.
		if k in ["Canal garden", "Earth mound", "Hydro dam", "Gold dredge"]: continue
		var i = sea if sim.Works.INFRA[k].get("water", false) else land
		var t = sim.world.tiles[i]
		t.improvement = k
		var out = []
		s.infrastructure(i, t, "", out)
		if out.is_empty(): miss.call("work", k, "nothing drawn")
		for e in out: if not s.meshes.has(e[0]): miss.call("work", k, "no model " + str(e[0]))
		t.improvement = ""
	for res in sim.Works.RES:
		var k = sim.Works.RES[res][6]
		if k == "" or k == "Fishing boats": continue
		var out = []
		sim.world.tiles[land].improvement = k
		s.infrastructure(land, sim.world.tiles[land], res, out)
		sim.world.tiles[land].improvement = ""
		for e in out: if not s.meshes.has(e[0]): miss.call("work", k + " on " + res, "no model " + str(e[0]))
	for k in sim.Works.RES.keys() + sim.Works.WILD:
		var row = sim.Works.RES.get(k, [])
		var i = sea if row and row[6] == "Fishing boats" else land
		var t = sim.world.tiles[i]
		var out = []
		s.deposit(i, t, k, out)
		if out.is_empty() and k not in ["Wood", "Oil", "Steel"]: miss.call("resource", k, "nothing drawn")
		for e in out: if not s.meshes.has(e[0]): miss.call("resource", k, "no model " + str(e[0]))
	for k in sim.UNITS:
		if sim.UNITS[k][7] == "Space": continue
		for r in app.g.troops.ranks(k, 100): if app.g.troops.meshes.get(r[0], null) == null: miss.call("unit", k, "no model " + str(r[0]))
	# The greatest works have scenes of their own (megaworks.gd, spacescape.gd).
	for k in sim.Realms.STRUCTURES: if k not in ["Dreadmoon", "Dyson sphere", "Dyson swarm", "Planet ring", "Ringworld", "Space elevator", "Stellar engine"] and not load("res://src/spaceworks.gd").has(k) and not load("res://src/shipwright.gd").WORKS.has(k) and not load("res://src/shipwright.gd").PARTS.has(k): miss.call("space", k, "no shape")
	print("PASS models" if bad == 0 else "FAILED %d" % bad)
	quit(bad)
