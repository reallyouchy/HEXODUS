extends SceneTree
## 0.56: a camp's food bar before and after a band gathers, ground already gathered, and what the next band costs.
## OUT=/tmp/shots xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --rendering-driver opengl3 --script tests/camp_shots.gd
var app
var bad = 0
var out = OS.get_environment("OUT")
func check(ok, words):
	if ok: return
	bad += 1
	print("FAIL ", words)
func _initialize(): call_deferred("run")
func rest(n): for k in n: await process_frame
func quiet():
	app.sim.p.hailed = app.sim.players.map(func(f): return f.id)
	while app.cine:
		app.cine_then = Callable()
		app.end_cinematic()
	app.modal = ""
	app.rebuild()
func shot(name):
	if out == "" or DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true
	await rest(40)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false
	print("SHOT ", name)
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
	app.quick = true
	app.quick_fight = true
	app.quick_turns = true
	if app.cine: app.end_cinematic()
	var sim = app.sim
	app.g.cycle = false
	if not sim.has("Fire"): sim.p.tech.append("Fire")
	app.select(sim.troops(0)[0].at)
	check(sim.found(sim.troops(0)[0]) == "", "camp")
	var c = sim.towns(0)[0]
	check(not sim.allowed("Hunter-gatherer", c), "one resident cannot send a band")
	var gone = 0
	for t in 5:
		if sim.allowed("Hunter-gatherer", c) and not c.job: sim.enqueue("Hunter-gatherer", c)
		await app.next_turn()
		print("turn ", sim.turn, " pop ", c.pop, " basket ", sim.Life.basket(sim, c), " units ", sim.troops(0).size())
		if sim.troops(0): break
	check(sim.troops(0).size() == 1 and c in sim.cities, "a band is out while the camp stands")
	var u = sim.troops(0)[0]
	var fields = sim.land_of(c).filter(func(i): return i != c.at and not sim.world.tiles[i].water and sim.food_yield(sim.world.tiles[i]) in [2, 3, 4] and not sim.unit_at(i) and not sim.beast_at(i))
	fields.sort_custom(func(a, b): return sim.food_yield(sim.world.tiles[a]) > sim.food_yield(sim.world.tiles[b]))
	u.at = fields[0]
	u.hp = 100
	u.mp = 2
	quiet()
	app.focus_city(c)
	app.city_tab = "Population"
	app.update_map(true)
	app.rebuild()
	await shot("1-before")
	var was = sim.Life.basket(sim, c)
	var pop = c.pop
	app.select(-1)
	app.actor = u
	app.harvest()
	print(was, " -> ", sim.Life.basket(sim, c), " pop ", pop, " -> ", c.pop, "   ", sim.p.events[0])
	check(c.pop > pop or sim.Life.basket(sim, c)[0] > was[0], "gathered food shows at once")
	check(sim.harvest(u) != "", "no second time")
	quiet()
	app.focus_city(c)
	app.city_tab = "Population"
	app.update_map(true)
	app.rebuild()
	await shot("2-after")
	u.mp = 2
	check(sim.harvest(u) == "Already gathered here", "the ground rests")
	check(sim.Bands.plan(sim, u)[0] == "Already gathered here" and not sim.Bands.plan(sim, u)[1], "the button says so")
	app.select(-1)
	app.actor = u
	app.settle = null
	app.rebuild()
	await shot("3-gathered")
	app.actor = null
	var again = sim.turn + sim.FALLOW
	sim.turn = again
	check(sim.harvest(u) == "", "after a while it gives again")
	check(sim.item_cost("Hunter-gatherer") > sim.UNITS["Hunter-gatherer"][1], "the next band is dearer")
	sim.turn = again - sim.FALLOW
	var days = sim.camp_left(c)
	c.job = "Stone circle@%d" % fields[-1]
	c.paid = {c.job: 1}
	sim.complete_item(c, c.job)
	check(sim.camp_left(c) == days + 3, "a stone circle keeps the camp 3 turns longer")
	c.paid = {"Hearth": 1}
	sim.complete_item(c, "Hearth")
	check(sim.camp_left(c) == days + 4, "a hearth keeps it 1 turn longer")
	c.job = ""
	print("keeps ", (sim.BUILD.keys() + sim.Works.INFRA.keys()).filter(func(k): return sim.keeps(k)).map(func(k): return [k, sim.keeps(k)]))
	print("next band ", sim.item_cost("Hunter-gatherer"), "  sent ", sim.p.sent)
	print("DONE ", bad, " bad")
	quit(int(bad > 0))
