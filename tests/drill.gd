extends SceneTree
## Companies on real ground under the real camera: standing, marching, fighting and falling.
## OUT=/tmp/shots [WHO=Swordsmen,Archers] [NEAR=3.2] xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 30 --rendering-driver opengl3 --script tests/drill.gd
var app
var out = OS.get_environment("OUT")
func env(k, d): return OS.get_environment(k) if OS.get_environment(k) else d
func _initialize(): call_deferred("run")
func rest(n): for k in n: await process_frame
func shot(name, n = 3):
	RenderingServer.render_loop_enabled = true
	await rest(n)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	RenderingServer.render_loop_enabled = false
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.choose(0)
	app.open("Setup")
	app.world_seed = int(env("SEED", "78"))
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = false
	app.quick = false
	app.quick_fight = false
	app.cine_then = Callable()
	if app.cine: app.end_cinematic()
	app.close()
	var sim = app.sim
	var g = app.g
	g.motion = true
	g.quick = false
	g.quick_fight = false
	g.cycle = false
	var w = sim.world
	sim.beasts.clear()
	# Open ground near home, ring after ring.
	var home = sim.troops(0)[0].at
	var land = w.patch(home, 9).filter(func(i): var t = w.tiles[i]; return not t.water and t.kind in ["Plains", "Hills"] and t.bio not in ["Forest", "Jungle", "Taiga"] and t.get("river", -1) < 0 and not sim.city_at(i))
	var sea = env("SEA", "") != ""
	if sea:
		# Fleets gather in the nearest wide water.
		for r in range(3, 26):
			land = w.patch(home, r).filter(func(i): return w.tiles[i].water and w.tiles[i].adj.all(func(j): return w.tiles[j].water))
			if land.size() > 24: break
	var at = home
	var most = -1
	for i in land:
		var n = w.patch(i, 2).filter(func(j): return j in land).size()
		if n > most: most = n; at = i
	for u in sim.units.duplicate(): if u.at in w.patch(at, 3): sim.units.erase(u)
	var spots = w.patch(at, 2).filter(func(j): return j in land)
	print("ground ", spots.size())
	var who = Array(env("WHO", "Spearmen,Swordsmen,Archers,Horsemen,Knights,Legion,Musketeers,Hunter-gatherer,Settler").split(","))
	for t in w.patch(at, 6):
		if t not in sim.p.seen: sim.p.seen.append(t) if sim.p.seen is Array else null
	var ours = []
	var ring = [at] + spots.filter(func(j): return j != at and j not in w.tiles[at].adj) if env("TIGHT", "") == "" else spots
	for j in mini(who.size(), ring.size()): ours.append(sim.spawn(0, who[j], ring[j]))
	sim.refresh_vision(sim.p)
	app.update_map(true)
	app.select(at, false)
	app.chosen = -1
	g.focus(at)
	g.distance = float(env("NEAR", "3.2"))
	await rest(90)
	app.close()
	g.mark(-1)
	for c in app.get_children(): if (c is CanvasLayer or c is Control) and env("HUD", "") == "": c.visible = false
	await shot("stand")
	print("standing ", g.height(), " prims ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	if env("STAND", "") != "": quit(); return
	# A march and an attack on the first two.
	var u = ours[0]
	var foe_at = w.tiles[u.at].adj.filter(func(j): return j in land and not sim.unit_at(j))
	var from = u.at
	if foe_at:
		u.at = foe_at[0]
		sim.refresh_vision(sim.p)
		g.refresh_units()
		g.focus(foe_at[0])
		g.walk(u, from)
		for k in 6:
			await rest(4)
			await shot("march%d" % k, 1)
		await rest(30)
	for k in [1, 2, 3]:
		if k >= ours.size(): break
		var a = ours[k]
		var free = w.tiles[a.at].adj.filter(func(j): return j in land and not sim.unit_at(j))
		if free.is_empty(): continue
		g.focus(a.at)
		await rest(40)
		var foe = sim.spawn(1, env("FOE", "Galley" if sea else "Spearmen"), free[0])
		sim.refresh_vision(sim.p)
		g.refresh_units()
		await rest(3)
		foe.hp = 40 if k < 3 else 0
		if foe.hp <= 0: sim.units.erase(foe)
		g.refresh_units()
		g.clash.fight(a.uid, a.at, free[0], a.kind, app.atlas.battle.bind(free[0]))
		for f in 8:
			await rest(5)
			await shot("fight%d_%d" % [k, f], 1)
		await rest(60)
	print("done")
	OS.kill(OS.get_process_id())
