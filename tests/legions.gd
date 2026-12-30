extends SceneTree
## Every alien body plan in every work and age, and the animals of several worlds. With OUT set and a screen, draws them.
var bad = 0
func check(ok, what):
	if not ok:
		bad += 1
		print("ERROR: failed ", what)
func _init(): call_deferred("run")
func run():
	var L = load("res://src/legions.gd")
	var Sim = load("res://src/simulation.gd")
	var sim = Sim.new()
	sim.setup(3, 0, 1, 1, {})
	var seen = {}
	var bases = L.Xeno.BODY.keys()
	var most = 0
	for n in bases.size():
		var sp = sim.Aliens.species(sim, {"name": "Test " + bases[n], "base": bases[n]})
		for r in L.ROLES: for age in 15:
			# Each plan is tried with every work, and each work with every age, a third of all pairs in a run.
			if (n + age + L.ROLES.keys().find(r)) % 3: continue
			var m = L.unit(sp, r, age)
			var a = m.surface_get_arrays(0)
			most = maxi(most, a[Mesh.ARRAY_VERTEX].size())
			var key = hash([a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_COLOR]])
			check(not seen.has(key), "%s %s %d is like %s" % [bases[n], r, age, seen.get(key)])
			seen[key] = [bases[n], r, age]
			var box = m.get_aabb()
			check(box.size.length() < 0.35 and box.size.y > 0.006 and box.position.y > -0.03, "%s %s %d stands badly: %s" % [bases[n], r, age, box])
	for k in sim.UNITS: check(L.ROLES.has(L.role(sim, k)), k)
	for name in ["A", "B", "C"]:
		var w = sim.Aliens.wild(sim, name)
		w.stage = maxi(1, w.stage)
		var one = L.fauna(w)
		check(one.size() == L.FAUNA.size() and L.fauna(w, true)[0].mesh.get_aabb() != null, "fauna")
	print("models ", seen.size(), ", most corners ", most)
	print("PASS • alien units and animals" if bad == 0 else "FAILED %d" % bad)
	if OS.get_environment("OUT"): await draw(L, sim, bases)
	quit(int(bad > 0))
func draw(L, sim, bases):
	root.size = Vector2i(1600, 900)
	var world = WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("5a6470")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("c8d2e4")
	world.environment.ambient_light_energy = 0.6
	root.add_child(world)
	var sun = DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.6, 0)
	sun.light_energy = 1.4
	root.add_child(sun)
	var cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 9.0
	cam.position = Vector3(7.5, 4.5, 20)
	root.add_child(cam)
	var roles = L.ROLES.keys()
	for page in 4:
		var rows = []
		if page < 3:
			for y in 5: for x in 10:
				var b = bases[(x + y * 3 + page * 5) % 16] if page else bases[y * 3]
				var age = y * 3 + x % 3 if page else [1, 4, 7, 10, 13][y]
				rows.append([L.unit(sim.Aliens.species(sim, {"name": "Test " + b, "base": b}), roles[x], age), 1.35, x * 1.6, 7.1 - y * 1.72])
		else:
			for y in 5:
				var w = sim.Aliens.wild(sim, "World %d" % (y / 2 * 3))
				w.stage = 3
				var all = L.fauna(w, y == 4)
				for x in 9: rows.append([all[(x + (y % 2) * 9) % all.size()].mesh, 1.3, x * 1.75, 7.1 - y * 1.72])
		var node = L.line_up(rows)
		root.add_child(node)
		for n in 4: await process_frame
		root.get_texture().get_image().save_png(OS.get_environment("OUT") + "/legions%d.png" % page)
		node.free()
