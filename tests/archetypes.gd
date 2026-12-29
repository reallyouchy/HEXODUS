extends SceneTree
## City states and traditions share one table of archetypes, and diplomacy wears its green.
## OUT=/tmp/shots xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --rendering-driver opengl3 --script tests/archetypes.gd
const Sim = preload("res://src/simulation.gd")
const A = preload("res://src/archetypes.gd")
var bad = 0
var app
var out = OS.get_environment("OUT")
func check(ok, words):
	if ok: return
	bad += 1
	print("FAIL ", words)
func _initialize(): call_deferred("run")
func shot(name, n = 8):
	if out == "" or DisplayServer.get_name() == "headless": return
	for k in n: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	print("SHOT ", name)
func run():
	rules()
	if DisplayServer.get_name() != "headless": await screens()
	print("PASS • archetypes" if bad == 0 else "FAILED %d" % bad)
	quit(int(bad > 0))
func rules():
	var sim = Sim.new()
	check(Sim.TRAD_KINDS.keys() == A.ALL.keys(), "traditions follow the archetypes")
	for k in A.ALL:
		check(ResourceLoader.exists("res://art/icons/%s.svg" % A.sign(k)), "sign of " + k)
		check(Sim.TRAD_NAMES[k].size() == Sim.AGES.size(), "names of " + k)
		for age in Sim.AGES.size(): for set_ in ["TRADS", "TRADS_NOW"]: check(sim.Gifts.words(set_, "%s %d" % [k, age]) != "", "%s %s %d" % [set_, k, age])
	for list in [sim.Clans.STATES, sim.Clans.STARS]: for r in list: check(A.named(r[0]) != "", r[0])
	# Every city state of the scenarios is named in the table too.
	for dir in ["res://scenarios/", "res://scenarios/worlds/"]: for f in DirAccess.get_files_at(dir): if f.ends_with(".json"):
		for q in JSON.parse_string(FileAccess.get_file_as_string(dir + f)).get("states", []): check(q.has("archetype") or A.named(q.name) != "", "%s in %s" % [q.name, f])
	sim.setup(78, 0, 2)
	for q in sim.posts: if q.type == "Envoy":
		check(sim.Heraldry.main(sim, q.id) == A.hue(A.of(q)) and sim.tone(q.id) == A.hue(A.of(q)), "colour of " + q.label)
		check(sim.Heraldry.second(sim, q.id) == sim.Heraldry.BLACK, "ground of " + q.label)
		check(ResourceLoader.exists("res://art/icons/%s.svg" % A.emblem(q)), "icon of " + q.label)
	for k in A.TOWNS: for name in A.TOWNS[k].split("; "): check(ResourceLoader.exists("res://art/icons/%s.svg" % A.icon(name)), "icon of " + name)
	# Gold: half to the suzerain, none to a friend. Votes: two for a diplomatic one.
	var paid = func(name, how):
		var q = sim.posts.filter(func(x): return x.type == "Envoy")[0]
		q.trait = sim.Clans.STATES.map(func(r): return r[0]).find(name)
		q.label = name
		q.overlord = 0 if how == "suzerain" else -1
		sim.p.opinion[q.id] = 30
		var had = sim.p.stock.Gold
		for n in 2:
			sim.turn += 1
			sim.Clans.income(sim, sim.p)
		return sim.p.stock.Gold - had
	check(paid.call("Doha", "suzerain") == 5 and paid.call("Doha", "friend") == 0, "gold of Doha")
	check(sim.Clans.words(sim.Clans.STATES[17]) == "+2.5 gold each turn", sim.Clans.words(sim.Clans.STATES[17]))
	paid.call("Geneva", "friend")
	var geneva = sim.posts.filter(func(x): return x.label == "Geneva")[0]
	for b in sim.statecraft.benches(sim): if b.id >= sim.players.size(): check(b.votes == (2 if A.of(sim.posts[b.id - sim.players.size()]) == "Diplomatic" else 1), "votes of " + b.name)
	check(sim.statecraft.state_votes(sim, geneva) == 2, "votes of Geneva")
	# Older saves hold the families' former names.
	check(sim.trad_kind("Scholarly") == "Scientific" and sim.trad_kind(1) == "Scientific" and sim.trad_kind("Agrarian") == "Agrarian", "old names")
	check(sim.trad_options(sim.p).size() > 0, "options")
func screens():
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.world_seed = 78
	app.minors = 20
	app.setup_tab = 1
	app.gathering = true
	app.rebuild()
	await shot("setup", 10)
	app.gathering = false
	app.launch()
	for n in 900:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	root.warp_mouse(Vector2(1108, 6))
	var sim = app.sim
	var p = sim.p
	for k in ["Currency", "Writing", "Bronze", "Agriculture", "Fire", "Language", "Hierarchy"]: if k not in p.tech: p.tech.append(k)
	p.age = 4
	for i in 3: p.trad[i] = ["Agrarian", "Pastoral", "Cultural"][i]
	var states = sim.posts.filter(func(q): return q.type == "Envoy" and not q.get("fallen", false) and q.at >= 0)
	for q in states: 
		p.seen[q.at] = true
		p.opinion[q.id] = 26
		print(q.label, " ", A.of(q))
	# The two that stand closest together, for one picture.
	var best = [99.0, states[0], states[0]]
	for a in states: for b in states: if a != b and A.of(a) != A.of(b):
		var d = sim.world.near(a.at, b.at)
		if d < best[0]: best = [d, a, b]
	print("near ", best[0], " ", best[1].label, " ", best[2].label)
	for i in sim.world.tiles.size(): p.seen[i] = true
	app.g.full_sight = true
	app.update_map(true)
	app.g.focus(best[1].at, true)
	app.g.distance = 12.0
	app.g.range_now = 12.0
	app.rebuild()
	app.g.focus(sim.world.tiles[best[1].at].adj[0], true)
	await shot("map", 40)
	app.g.lens = 1
	app.g.distance = 40.0
	app.g.range_now = 40.0
	app.update_map(true)
	await shot("lens", 40)
	app.open("Culture")
	await shot("culture")
	app.open("Diplomacy")
	await shot("diplomacy", 30)
	app.close()
	for q in [best[1], best[2]]:
		app.audience_for(q.id)
		await shot("state_" + A.of(q), 60)
		app.close()
