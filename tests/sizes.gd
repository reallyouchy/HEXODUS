extends SceneTree
## Every building at the size it is drawn: height and longest side in thousandths of a tile width, and against a house.
## Civic buildings and country works come from real towns, one for each people, with everything built.
const Sim = preload("res://src/simulation.gd")
const HOMES = ["House_", "Hut_"]
func _initialize(): call_deferred("run")
func run():
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = Sim.new()
	sim.setup(78, 0, 1, 1, {"minors": 0})
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.rebuild()
	var s = g.scape
	var W = s.width()
	var w = sim.world
	var land = range(w.tiles.size()).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind == "Plains" and w.tiles[i].river < 0 and absf(w.tiles[i].p.y) < 0.7 and w.tiles[i].get("natural_id", 0) <= 0)
	var size = {}
	var see = func(list):
		for e in list:
			if not s.meshes.has(e[0]): continue
			var box = s.meshes[e[0]].get_aabb()
			var k = [box.end.y * e[1].basis.y.length() / W * 1000.0, maxf(box.size.x * e[1].basis.x.length(), box.size.z * e[1].basis.z.length()) / W * 1000.0]
			if not size.has(e[0]) or size[e[0]][0] < k[0]: size[e[0]] = k
	for n in ["Farm", "Plantation", "Mulberry grove", "Platform mound", "Pasture", "Mine", "Quarry", "Lumber mill", "Hunting lodge", "Windmill", "Fort", "Launch pad", "Missile silo", "Oil well", "Coal plant", "Nuclear plant", "Geothermal plant", "Oil plant", "Wind farm", "Solar farm", "Power lines"]:
		var out = []
		var i = land[n.length() * 7]
		w.tiles[i].improvement = n
		s.infrastructure(i, w.tiles[i], "", out)
		see.call(out)
		w.tiles[i].improvement = ""
	for civ in 24:
		if civ >= sim.CIVS.size(): break
		sim.players[0].civ = civ
		for k in preload("res://src/rules.gd").BUILD:
			var m = s.model_for(k, 0)
			if s.meshes.has(m) and k not in sim.WONDERS: 
				var one_ = []
				s.put(one_, m, s.spot(w.tiles[land[0]].p, land[0], 0.0, 2.3 if k == "Palace" else s.stature(m, k)))
				see.call(one_)
	for a in 3: for climate in ["wood", "dry", "wet", "cold"]: see.call([["House_%s_%d" % [climate, a], s.spot(w.tiles[land[0]].p, land[0], 0.0, 1.0), 0]])
	var homes = size.keys().filter(func(k): return k.begins_with("House_"))
	var house = homes.map(func(k): return size[k][0])
	house.sort()
	var one = house[house.size() / 2]
	var rows = size.keys()
	rows.sort_custom(func(a, b): return size[a][0] > size[b][0])
	print("a house is %.0f high" % one)
	for k in rows: print("%-26s high %4.0f  = %4.1f houses   long %4.0f" % [k, size[k][0], size[k][0] / one, size[k][1]])
	# Towers of steel and glass may stand between four and six houses high, and a palace nearly four. The rest keeps to about three.
	var over = rows.filter(func(k): return size[k][0] > one * (5.7 if k in ["Arc_0", "Turbine", "Broadcast tower"] else (3.9 if k.begins_with("Palace") or k == "Coal plant" else 3.2)))
	assert(over.is_empty(), "too big: %s" % [over])
	assert(rows.size() > 90)
	print("SIZES PASS ", rows.size(), " kinds of building")
	quit()
