extends SceneTree
## Agents as people: who they are, their way to a city, what they do there, and every way it can end.
## OUT=/tmp/shots xvfb-run -a godot --path . --fixed-fps 60 --script tests/agents.gd   Headless checks the rules only.
var app
var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
func _initialize():
	call_deferred("run")
	create_timer(200.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func rest(n): for k in n: await process_frame
func shot(name, n = 60):
	if DisplayServer.get_name() == "headless": return await rest(2)
	await rest(n)
	RenderingServer.render_loop_enabled = true
	await rest(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.9)
	RenderingServer.render_loop_enabled = false
func check(ok, what):
	if not ok:
		print("ERROR: failed ", what)
		quit(1)
	assert(ok)
func seeded(test):
	for s in 4000:
		var r = RandomNumberGenerator.new()
		r.seed = s
		if test.call(r.randf()):
			r.seed = s
			return r
func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	var sim = app.sim
	for list in [sim.players, sim.posts, sim.units, sim.cities]: list.clear()
	sim.setup(78, 0, 2, 1, {"civs": [0, 1, 2]})
	app.arrive() if app.has_method("arrive") else null
	app.calm = true
	var A = sim.Agents
	var sc = sim.statecraft
	for f in sim.players:
		sim.p = f
		for i in sim.world.tiles.size(): f.seen[i] = true
		f.tech.append_array(["Fire", "Agriculture", "Writing", "Currency", "Guilds", "Banking", "Trade"])
		f.stock.Gold = 500
		f.age = 7
		if not sim.towns(f.id): for u in sim.troops(f.id): if u.kind == "Hunter-gatherer":
			for i in range(f.id * 60, sim.world.tiles.size()):
				u.at = i
				if sim.found(u) == "": break
			break
	sim.p = sim.players[0]
	var p = sim.p
	var g = sim.players[1]
	sc.AGENT_TECH.map(func(t): if t not in p.tech: p.tech.append(t))
	var men = A.roster(sim, p)
	check(men.size() == sc.agents(sim, p) and men.size() >= 4, "a roster of %d" % men.size())
	var looks = {}
	for a in men:
		looks[a.look] = true
		check(ResourceLoader.exists("res://art/court/%s.glb" % A.key(a.look, 7)) and app.Stages.has(A.key(a.look, 14)), "a figure and a scene")
	check(looks.size() == mini(12, men.size()), "no two alike")
	var a = men[0]
	var there = sim.towns(1)[0].at
	# Missions wait for the road, and are worked in one city.
	check(A.assign(sim, p, 1, "Rob the treasury", there, a.id) == "", "sent")
	var o = A.task(sim, p, a)
	var way = o.way
	print("journey ", way)
	check(way >= 1 and a.host == 0, "on the road")
	var never = seeded(func(x): return x < 0.01)
	for n in way: sc.run(sim, p, never)
	check(a.at == there and a.host == 1 and sc.ops(p).size() == 1, "arrived")
	check(A.hidden(p, 1, there), "a sign for the owner")
	var gold = [p.stock.Gold, g.stock.Gold]
	o.left = 1
	sc.run(sim, p, seeded(func(x): return x < 0.05))
	check(p.stock.Gold > gold[0] and g.stock.Gold < gold[1] and a.wins == 1 and a.host == 1 and sc.ops(p).is_empty(), "robbed, and still there")
	# A guard in the same city makes it harder.
	A.roster(sim, g)
	var before = A.odds(sim, p, 1, "Sabotage", there, a)
	check(A.assign(sim, g, 1, "Counter-intelligence", there) == "", "a guard")
	A.task(sim, g, g.agents.filter(func(x): return A.task(sim, g, x) != null)[0]).way = 0
	check(A.odds(sim, p, 1, "Sabotage", there, a) < before - 0.2, "guarded")
	sc.ops(g).clear()
	# Caught: a cell, a ransom, an exchange, a break.
	var cell = func(f, who, target, at):
		check(A.assign(sim, f, target, "Sabotage", at, who.id) == "", "again")
		var t = A.task(sim, f, who)
		t.way = 0
		A.fail(sim, f, t, who, seeded(func(x): return x > 0.4 and x < 0.7))
		check(t.kind == A.HELD and who.host == target, "held")
		return t
	o = cell.call(p, a, 1, there)
	check(A.cells(g).size() == 1 and A.cells(g)[0].name == a.name, "in their cells")
	app.start_view() if app.has_method("start_view") else null
	A.assign(sim, p, 1, "Gather intelligence", there, men[1].id)
	A.assign(sim, p, 0, "Counter-intelligence", -1, men[2].id)
	var b = g.agents[0]
	cell.call(g, b, 0, sim.towns(0)[0].at)
	app.spy_who = ["agent", a]
	app.open("Intelligence")
	await shot("agents_held")
	app.spy_who = ["prisoner", A.cells(p)[0]]
	app.rebuild()
	await shot("agents_prisoner")
	check(A.judge(sim, p, A.cells(p)[0], "Question") == "" and A.judge(sim, p, A.cells(p)[0], "Question") != "", "questioned once")
	check(A.swap(sim, p, o) == "" and A.cells(g).is_empty() and A.cells(p).is_empty() and a.host == 0 and b.host == 1, "exchanged")
	o = cell.call(p, a, 1, there)
	check(A.ransom(sim, p, o) == "" and A.cells(g).is_empty() and A.task(sim, p, a) == null, "bought free")
	o = cell.call(p, a, 1, there)
	check(A.assign(sim, p, 1, "Break out", there, men[3].id) == "", "to the cells")
	A.done(sim, p, A.task(sim, p, men[3]), men[3], never)
	check(A.cells(g).is_empty() and A.task(sim, p, a) == null, "broken out")
	sc.ops(p).erase(A.task(sim, p, men[3]))
	# A city state.
	var state = sim.posts.filter(func(q): return q.type == "Envoy" and not q.has("star"))[0]
	for k in A.SMALL: if k != "Break out":
		var t = {"agent": a.id, "target": state.id, "at": state.at, "kind": k, "way": 0, "left": 0, "since": sim.turn}
		A.done(sim, p, t, a, never)
	check(state.overlord == 0, "a coup")
	# The windows.
	a.at = there
	a.host = 1
	app.spy_who = ["agent", a]
	app.spy_target = 1
	app.rebuild()
	await shot("agents")
	app.spy_who = ["agent", men[1]]
	app.rebuild()
	await shot("agents_busy")
	app.spy_who = ["agent", a]
	app.spy_target = state.id
	app.rebuild()
	await shot("agents_state")
	# Death, and a successor.
	var n = men.size()
	A.assign(sim, p, 1, "Sabotage", there, a.id)
	A.fail(sim, p, A.task(sim, p, a), a, seeded(func(x): return x > 0.97))
	check(p.agents.size() == n - 1 and p.fallen_agents[0].name == a.name and sc.agents(sim, p) == n - 1, "killed")
	app.spy_who = ["dead", p.fallen_agents[0]]
	app.rebuild()
	await shot("agents_dead")
	app.close()
	sim.turn += A.TRAIN
	check(A.roster(sim, p).size() == n, "a successor")
	# Kept in a save, and rulers of the computer use theirs.
	check(sim.save_game("agents_test"), "saved")
	var c = load("res://src/simulation.gd").new()
	check(c.load_game("agents_test") and c.players[0].agents.map(func(x): return x.name) == p.agents.map(func(x): return x.name), "loaded")
	var rng = RandomNumberGenerator.new()
	rng.seed = 3
	for k in 60:
		sim.turn += 1
		for f in [g, sim.players[2]]:
			sim.p = f
			sc.ai_spy(sim, f, rng)
			sc.run(sim, f, rng)
			check(sc.free_agents(sim, f) >= 0 and f.agents.size() == sc.agents(sim, f), "kept in step")
	sim.p = p
	print("lost ", g.get("fallen_agents", []).size(), " held here ", A.cells(p).size(), " log ", p.events.filter(func(e): return "agent" in str(e)).slice(-4))
	print("PASS • agents")
	quit()
