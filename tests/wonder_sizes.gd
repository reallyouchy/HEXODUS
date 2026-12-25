extends SceneTree
## How large every wonder is drawn, in thousandths of a tile width: width, depth, height above its floor, and the size
## the eye takes it for: the root of the area it covers seen from a slant. Fails when the largest is over twice the smallest.
func _initialize(): call_deferred("run")
func run():
	var Works = preload("res://src/works.gd")
	var Estates = preload("res://src/estates.gd")
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(78, 0, 1, 1, {"minors": 0})
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.rebuild()
	var rows = []
	for k in Works.SITES:
		if k in ["Great Wall", "Machu Picchu", "Hoover Dam", "Petra"] or not g.scape.meshes.has(k): continue
		var box = g.scape.meshes[k].get_aabb()
		var f = Estates.fit(k, box) * 1000.0
		var top = box.end.y
		rows.append([Estates.look(box) * f, k, box.size.x * f, box.size.z * f, top * f, box.position.y * f])
	rows.sort_custom(func(a, b): return a[0] < b[0])
	for r in rows: print("%4d  %-32s w %4d  d %4d  h %4d  below %4d" % [r[0], r[1], r[2], r[3], r[4], r[5]])
	var ok = rows[-1][0] < rows[0][0] * 2.0
	print("WONDER SIZES ", "PASS" if ok else "FAIL", " smallest ", int(rows[0][0]), " largest ", int(rows[-1][0]))
	quit(0 if ok else 1)
