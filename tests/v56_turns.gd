extends SceneTree
## 0.56: the row that shows whose turn it is, quick turns, and the signs of city states and barbarians.
## OUT=/tmp/shots xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --rendering-driver opengl3 --script tests/v56_turns.gd
var bad = 0
var app
var out = OS.get_environment("OUT")
func check(ok, words):
	if ok: return
	bad += 1
	print("FAIL ", words)
func _initialize(): call_deferred("run")
func rest(n): for k in n: await process_frame
func shot(name, n = 8):
	if out == "" or DisplayServer.get_name() == "headless": return
	await rest(n)
	RenderingServer.render_loop_enabled = true
	await rest(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
func mark(sim): return hash([sim.turn, sim.units.map(func(u): return [u.uid, u.at, u.hp]), sim.cities.map(func(c): return [c.at, c.owner, c.pop]), sim.beasts.map(func(b): return [b.uid, b.at, b.hp])])
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.choose(0)
	app.open("Setup")
	app.world_seed = 78
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.quick = false
	app.quick_fight = false
	app.quick_turns = false
	app.cine_then = Callable()
	if app.cine: app.end_cinematic()
	var sim = app.sim
	var w = sim.world
	app.staged_turns = false
	for i in 16: await app.next_turn()
	quiet()
	app.g.cycle = false
	for k in ["Fire", "Shelter"]: if k not in sim.p.tech: sim.p.tech.append(k)
	sim.stash(sim.p, "Stone", 9)
	sim.stash(sim.p, "Wood", 9)
	check(sim.found(sim.troops(0)[0]) == "", "camp")
	var home = sim.towns(0)[0].at
	# The same round, once in one go and once with the row, ends in the same world.
	var twin = sim.get_script().new()
	twin.from_bytes(sim.to_bytes())
	var other = sim.get_script().new()
	other.from_bytes(sim.to_bytes())
	twin.next_turn()
	other.next_turn()
	if mark(twin) != mark(other): print("NOTE rounds are not repeatable by themselves")
	app.staged_turns = true
	quiet()
	var was = sim.turn
	app.next_turn()
	check(app.off_turn != null, "the row is up")
	app.next_turn()
	await until_over()
	check(sim.turn == was + 1 and sim.p.id == 0 and sim.active == 0 and not sim.turn_watch.is_valid(), "one round, and it is the player's turn again")
	if mark(twin) == mark(other): check(mark(sim) == mark(twin), "the row changes nothing in the round")
	# A city state with a camp of barbarians beside it, and rivals who have been met.
	var state = sim.posts.filter(func(q): return q.type == "Envoy" and q.has("city") and not w.waterway(q.at))[0]
	var near = range(w.tiles.size()).filter(func(i): return w.near(i, state.at) < 8.0)
	for i in near:
		sim.p.seen[i] = true
		sim.p.vision[i] = true
	for c in sim.cities: sim.p.seen[c.at] = true
	var open = near.filter(func(i): return w.near(i, state.at) < 3.2 and w.near(i, state.at) > 1.9 and not w.tiles[i].water and w.tiles[i].kind in ["Plains", "Hills"])
	var b = sim.Wildlife.add(sim, "Barbarian camp", open[0])
	b.merge({"tribe": "Ash people", "level": 1, "max": 90, "hp": 90, "force": 1.0, "born": sim.turn, "loot": 0, "next": sim.turn + 3}, true)
	# Two of a rival's stand at the player's camp with orders to fight.
	if 1 not in sim.p.war: sim.p.war.append(1)
	if 0 not in sim.players[1].war: sim.players[1].war.append(0)
	var by = range(w.tiles.size()).filter(func(i): return w.near(i, home) < 2.4 and i != home and not w.tiles[i].water and w.tiles[i].kind in ["Plains", "Hills"])
	for i in by.slice(0, 2): sim.spawn(1, "Stone warrior", i)
	var raids = app.raid_run
	app.calm = false
	app.camera_shake = false
	app.settle = null
	app.actor = null
	app.chosen = -1
	quiet()
	app.g.streaming = false
	app.g.distance = 4.0
	app.g.range_now = 4.0
	app.g.focus(state.at, true)
	app.update_map(true)
	await shot("1_labels", 30)
	app.g.focus(open[0], true)
	if is_instance_valid(app.notice): app.notice.queue_free()
	await shot("2_camp", 30)
	quiet()
	# Stop at each kind of side for a picture.
	app.next_turn()
	var had = {}
	for n in 4000:
		if app.off_turn == null: break
		var now = app.off_turn.now
		var kind = now if now is String else ("rival" if now != null and now != 0 else "")
		if kind and not had.has(kind) and app.off_turn.bar:
			had[kind] = true
			await shot("3_" + kind, 1)
		await process_frame
	check(app.raid_run > raids, "their attack is shown in their turn")
	check(app.off_turn == null and had.size() >= 2, "sides seen: %s" % str(had.keys()))
	# Quick turns show no walk and no fight.
	quiet()
	app.quick_turns = true
	raids = app.raid_run
	var t = Time.get_ticks_msec()
	await app.next_turn()
	check(app.raid_run == raids, "a quick turn shows no attack")
	print("quick turn ", Time.get_ticks_msec() - t, " ms")
	quiet()
	app.quick_turns = false
	t = Time.get_ticks_msec()
	await app.next_turn()
	print("full turn ", Time.get_ticks_msec() - t, " ms")
	quiet()
	app.quick_turns = true
	app.open("Menu")
	await shot("4_menu")
	print("PASS • 0.56 turns" if bad == 0 else "FAILED %d" % bad)
	quit(0 if bad == 0 else 1)
func until_over():
	for n in 4000:
		if app.off_turn == null: return
		await process_frame
	check(false, "the round never ends")
## Whoever has just been met waits outside.
func quiet():
	app.sim.p.hailed = app.sim.players.map(func(f): return f.id)
	while app.cine:
		app.cine_then = Callable()
		app.end_cinematic()
	app.modal = ""
	app.rebuild()
