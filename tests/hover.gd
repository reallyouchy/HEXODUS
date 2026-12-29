extends SceneTree
## What the pointer says of a tile is what is drawn under it, and stays so when a turn, not the pointer, changes things.
## godot --headless --path . --fixed-fps 60 --script tests/hover.gd
var app
func _initialize():
	call_deferred("run")
	create_timer(100.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func check(ok, what):
	if not ok:
		print("ERROR: failed ", what)
		quit(1)
	assert(ok)
func rest(n): for k in n: await process_frame
func aim(i, far):
	var c = app.g.w.tiles[i].p
	app.g.lat = asin(c.y)
	app.g.lon = atan2(c.x, c.z)
	app.g.distance = far
	app.g.range_now = far
	await rest(40)
## The same look down in steps too fine to pass through a ridge.
func truth(g, pt):
	var o = g.shell.to_local(g.cam.project_ray_origin(pt))
	var dir = g.shell.global_basis.inverse() * g.cam.project_ray_normal(pt)
	var d = o.dot(dir)
	var disc = d * d - o.length_squared() + pow(g.R + g.SKYLINE, 2)
	if disc < 0: return -1
	var t = -d - sqrt(disc)
	var i = maxi(0, g.center_id)
	while t < 0.4 - d:
		i = g.w.locate((o + dir * t).normalized(), i)
		if g.clearance(o + dir * t, i) <= 0.0: return i
		t += 0.005
	return -1
func run():
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	root.size = Vector2i(1440, 810)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.world_seed = 78
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.close()
	app.guided = false
	var g = app.g
	var sim = app.sim
	check(g.w.tiles.map(func(t): return t.height).max() < g.SKYLINE, "the look starts above every peak")
	# Close to mountains, where the ground hides what lies behind it.
	var tall = range(g.w.tiles.size()).filter(func(i): return g.w.tiles[i].kind in ["Mountains", "Volcano"])
	var rng = RandomNumberGenerator.new()
	rng.seed = 5
	var wrong = 0
	for k in 8:
		await aim(tall[rng.randi() % tall.size()], [3.0, 5.0, 9.0, 16.0][k % 4])
		for j in 25:
			var pt = Vector2(rng.randf_range(40, 1400), rng.randf_range(60, 780))
			wrong += int(truth(g, pt) != g.pick(pt))
	print("picked wrong: ", wrong, " of 200")
	check(wrong <= 4, "the pointer picks the tile that is seen")
	# The pointer lies still while the view and the ground change.
	var band = sim.troops(0)[0]
	await aim(band.at, 6.0)
	var atlas = app.atlas
	# There is no mouse without a screen, so the map is told where it is and does not look by itself.
	atlas.set_process(false)
	atlas.point(Vector2(760, 330))
	check(atlas.hovered == g.pick(Vector2(760, 330)) and atlas.hovered >= 0, "the map knows what it points at")
	var before = atlas.hovered
	atlas.hovered = -1
	for k in 6:
		atlas.wind += 1
		atlas.point(Vector2(760, 330))
	check(atlas.hovered == before, "it looks again without a move of the pointer")
	atlas.point(Vector2(720, 12))
	check(atlas.hovered == -1, "over the top bar it points at nothing")
	atlas.point(Vector2(100, 760))
	check(atlas.hovered == -1, "over the small map it points at nothing")
	# Hunters see no settling lens of their own accord; settlers do.
	check("Hunter-gatherer" not in atlas.SETTLERS and "Settler" in atlas.SETTLERS and app.LENSES[atlas.SETTLING] == "Settling", "the settling lens is a lens of the small map")
	# A unit that has spent its last move is let go.
	app.select(band.at, false)
	app.actor = band
	band.mp = 1
	check(not app.let_go() and app.actor == band, "one with moves left stays in hand")
	band.mp = 0
	check(app.let_go() and app.actor == null, "one without is let go")
	print("hover PASS")
	quit(0)
