extends SceneTree
## 0.56: the hearth, what each age may build, two columns to every age but the first in the tree, and the figures along the top.
## OUT=/tmp/shots xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --rendering-driver opengl3 --script tests/v56_unlocks.gd
const Sim = preload("res://src/simulation.gd")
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
func run():
	rules()
	await screens()
	print("PASS • 0.56 unlocks" if bad == 0 else "FAILED %d" % bad)
	quit(int(bad > 0))
func rules():
	var sim = Sim.new()
	sim.setup(78, 0, 2)
	var L = sim.lore
	for lane in L.layout().lanes: check(lane[2] >= L.COLUMN * 2.0, "the %s Age is one column wide" % sim.AGES[lane[0]])
	for k in L.order: for d in L.nodes[k].needs: check(L.order.find(d) < L.order.find(k), "%s is listed before %s" % [k, d])
	check(sim.Works.INFRA.Fort.tech == "Masonry" and sim.BUILD.Courthouse[0] == "Laws" and L.nodes[sim.BUILD.Manor[0]].age == 6, "forts, courthouses and manors")
	var p = sim.p
	for k in ["Earth mound", "Earth tomb"]:
		p.age = 3
		check(not sim.obsolete(k), k + " in the Copper Age")
		p.age = 4
		check(sim.obsolete(k), k + " is over in the Bronze Age")
	check(sim.bill("Hearth") == {"Wood": 1}, "a hearth takes one wood: %s" % sim.bill("Hearth"))
func screens():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.choose(0)
	app.open("Setup")
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = true
	app.cine_then = Callable()
	if app.cine: app.end_cinematic()
	var sim = app.sim
	var p = sim.p
	var w = sim.world
	var cells = func(): return app.hud.find_children("Realm*", "Control", true, false).map(func(n): return str(n.name).trim_prefix("Realm"))
	check(cells.call() == ["Knowledge", "Home"], "the first turn shows %s" % [cells.call()])
	for k in ["Stone Tools", "Fire", "Shelter"]: if k not in p.tech: p.tech.append(k)
	for i in w.tiles.size(): p.seen[i] = true
	var good = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].bio == "Grassland" and w.tiles[i].owner < 0 and not w.waterway(i) and w.tiles[i].river < 0 and not sim.crowded(i) and not sim.post_at(i))
	var u = sim.troops(0)[0]
	u.at = good[0]
	u.mp = 3
	check(sim.found(u) == "", "camp")
	var c = sim.towns(0)[0]
	c.pop = 3
	c.people = 3.0
	sim.stash(p, "Wood", 5)
	check(sim.allowed("Hearth", c), "a camp may build a hearth")
	app.g.full_sight = true
	app.actor = null
	app.settle = null
	Input.warp_mouse(Vector2(720, 800))
	var look = func(far):
		app.update_map(true)
		app.g.focus(c.at, true)
		app.g.distance = far
		app.g.range_now = far
	look.call(1.7)
	await shot("camp_before", 30)
	var wood = sim.at_hand(c, "Wood")
	check(sim.enqueue("Hearth", c), "ordered")
	check(sim.at_hand(c, "Wood") == wood - 1, "for one wood")
	c.prod = 999
	sim.produce(c)
	# A camp of one has nobody to move from the fields to other work.
	c.pop = 1
	var tiles = sim.work(c)
	var fed = sim.earn(c, tiles)[0]
	check("Hearth" in c.built, "it stands")
	c.built.erase("Hearth")
	check(sim.earn(c, tiles)[0] == fed - 1, "+1 food: %d then %d" % [sim.earn(c, tiles)[0], fed])
	c.built.append("Hearth")
	c.pop = 3
	check(not sim.allowed("Hearth", c), "one is enough")
	look.call(1.7)
	await shot("camp_hearth", 30)
	app.select(c.at)
	await shot("camp_panel", 10)
	app.settle = null
	# Every road to victory open.
	for k in sim.lore.order: if sim.lore.nodes[k].age <= 8 and k not in p.tech: p.tech.append(k)
	p.age = 10
	p.faith = "Sun way"
	c.faith[p.id] = 3
	p.stock.Gold = 1240
	check(not sim.allowed("Hearth", c) and sim.obsolete("Earth mound"), "late")
	Input.warp_mouse(Vector2(720, 700))
	app.realm_key = ""
	app.rebuild()
	check(cells.call().size() == 7, "all figures: %s" % [cells.call()])
	await shot("top_bar", 10)
	app.open("Knowledge")
	await shot("tree", 40)
	app.tree_focus("")
	for k in [["Animism", "tree_stone"], ["Scholasticism", "tree_middle"], ["Interstellar Propulsion", "tree_space"]]:
		app.find_tech(k[0])
		await rest(3)
		app.tree_zoom = 0.5
		app.tree_pan = Vector2(510, app.TREE_TALL * 0.5) - Vector2(app.tree_map.pos[k[0]].x + 90, app.tree_map.size.y * 0.5) * 0.5
		app.tree_canvas.scale = Vector2.ONE * 0.5
		app.tree_canvas.position = app.tree_pan
		app.place_heads()
		await shot(k[1], 10)
	# Beyond the planet more figures share the same bar.
	app.close()
	for k in sim.lore.order: if k not in p.tech: p.tech.append(k)
	p.age = 14
	p.projects.append_array(["Orbital station", "Moon landing"])
	app.realm_key = ""
	app.open_solar()
	await rest(30)
	check(cells.call().size() >= 9, "in space: %s" % [cells.call()])
	await shot("top_bar_space", 10)
