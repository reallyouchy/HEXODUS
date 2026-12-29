extends SceneTree
## 0.54: who comes first at a true start, peoples that wait for room, secret leaders, wonders drawn at the start, what a scenario's
## peoples know of the world, and a small map that follows the world.
const Sim = preload("res://src/simulation.gd")
const Charts = preload("res://src/charts.gd")
var bad = 0
func check(ok, words):
	if ok: return
	bad += 1
	print("FAIL ", words)
func _initialize(): call_deferred("run")
func who(key): return Sim.new().RULERS.find(Sim.new().RULERS.filter(func(r): return r[6] == key)[0])
func run():
	for k in Charts.KNOWN: for j in Charts.open(Charts.KNOWN[k]): check(Charts.LANDS.has(j) or Charts.WAYS.has(j), "%s knows an unknown place: %s" % [k, j])
	var ask = Sim.new()
	check(ask.RULERS.all(func(r): return Charts.KNOWN.has(r[6])), "a leader without charts: %s" % str(ask.RULERS.filter(func(r): return not Charts.KNOWN.has(r[6])).map(func(r): return r[6])))
	# Everybody at the table, the oldest last: it still takes its own ground.
	var sumer = who("Gilgamesh")
	var all = range(ask.RULERS.size())
	all.erase(sumer)
	all.append(sumer)
	for size in [{"depth": 4}, {"depth": 5}]:
		var b = Sim.Clans.berths(ask, 5, all, size, 12, 1, true, [])
		check(b.civs == all and b.homes.size() == all.size() + b.names.size(), "every seat has a place")
		check(sumer not in b.waiting and sumer not in b.moved, "Sumer comes first")
		print(size, " waiting: ", b.waiting.map(func(k): return ask.RULERS[k][6]), " moved: ", b.moved.size())
	var sim = Sim.new()
	sim.setup(5, all[0], 1, 1, {"civs": all, "true_time": true, "minors": 12, "map": {"type": "terra", "tsl": true, "depth": 4}})
	check(sim.players.size() == all.size(), "nobody is left out")
	var f = sim.players[-1]
	while f.has("dormant") and sim.turn < 90: sim.next_turn()
	check(f.has("dormant") == false and sim.troops(f.id).size() > 0, "Sumer is there first, turn %d" % sim.turn)
	check(sim.players.filter(func(o): return not o.has("dormant")).size() <= 2, "before the others: %d" % sim.players.filter(func(o): return not o.has("dormant")).size())
	var home = sim.world.home_tile(sim.HOMELANDS[sumer])
	check(sim.world.near(f.home, home) < 1.0, "and in Sumer")
	# A people without room takes an unloyal city of its old lands, and no loyal one.
	var small = Sim.new()
	small.setup(5, 0, 1, 1, {"civs": [0, sumer, who("Hammurabi")], "minors": 0, "map": {"type": "terra", "tsl": true, "depth": 4}})
	var late = small.players[2]
	var host = small.players[1]
	small.units = small.units.filter(func(u): return u.owner != late.id)
	late.dormant = 1
	var near = range(small.world.tiles.size()).filter(func(i):
		var t = small.world.tiles[i]
		return not t.water and t.kind not in ["Mountains", "Volcano"] and t.get("natural_id", 0) == 0 and not small.world.waterway(i) and t.p.dot(small.world.tiles[late.home].p) > cos(deg_to_rad(11)) and small.world.near(i, host.home) > 3.2)
	for spot in [host.home, near[0]]:
		small.p = host
		small.active = host.id
		small.spawn(host.id, "Settler", spot)
		var u = small.units.back()
		u.at = spot
		u.mp = 9
		var why = small.found(u)
		if why is String and why: print(why)
	check(small.towns(host.id).size() == 2, "two towns: %d" % small.towns(host.id).size())
	if small.towns(host.id).size() == 2:
		for h in small.old_lands(late): for i in small.world.patch(small.world.home_tile(h), 2): if small.world.tiles[i].owner < 0: small.world.tiles[i].owner = host.id
		var c = small.towns(host.id)[1]
		c.loyalty = 90.0
		small.turn = 9
		small.awaken(late)
		check(late.has("dormant") and late.dormant > small.turn, "it waits while the town is loyal")
		c.loyalty = 20.0
		small.awaken(late)
		check(not late.has("dormant") and c.owner == late.id and small.towns(late.id) == [c], "it takes the unloyal town")
		check(small.towns(host.id).size() == 1, "and the capital stays")
		for i in 6: small.next_turn()
	await screens()
	print("PASS • 0.54" if bad == 0 else "FAILED %d" % bad)
	quit(0 if bad == 0 else 1)

func screens():
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	var drawn = {}
	for i in 5:
		app.open("Setup")
		check(app.hidden(0) and app.seats.count(app.seats[0]) == 1, "the first leader is a surprise")
		drawn[app.seats[0]] = 1
	check(drawn.size() > 1, "a new one each time")
	for tab in 5:
		app.setup_tab = tab
		app.rebuild()
	var secret = app.seats[0]
	app.seat_civ(2, secret)
	check(app.seats[2] == secret and app.seats[0] != secret and app.hidden(0) and not app.hidden(2), "naming a secret people gives the surprise to another")
	app.select_civ(3)
	check(app.seats[0] == 3 and not app.hidden(0), "a leader by name")
	app.open("Setup")
	check(app.seats[0] == 3, "which stays")
	app.set_minors(app.minors + 1)
	app.set_minors(-4)
	check(app.minors == 0, "no fewer than none")
	app.wonders_drawn = true
	app.wanted = []
	app.toggle_wonder(4)
	check(app.wonders_drawn and app.wanted == [4], "a pick among the random")
	var got = app.draw_wonders()
	check(got.size() == 7 and got[0] == 4 and got == app.draw_wonders(), "seven, the pick among them, and the same again")
	# Two worlds of which the same number of tiles is known.
	app.g.sim = app.sim
	app.atlas.game = app.sim
	app.atlas.rebuild()
	var other = Sim.new()
	other.setup(9, 0, 1, 1, {"civs": [0, 1], "map": {"type": "terra", "tsl": true, "freq": 8}})
	other.p.seen = {}
	for i in app.sim.p.seen.size(): other.p.seen[i] = true
	app.g.w = other.world
	app.atlas.game = other
	app.atlas.rebuild()
	check(app.atlas.mini_world == other.world, "the small map shows the world in play")
	# Each flight ends where it should.
	app.show_title()
	check(app.starmap.film == null and app.starmap.distance == 72.0, "the title has its galaxy back")
	app.queue_free()
	for i in 4: await process_frame
