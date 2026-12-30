extends SceneTree
## Attacks on a garrisoned settlement, hunter-gatherers as civilians, losing the last founder, moves at the start of a turn,
## new camps, gathering for a city and the names of joined units.
const Sim = preload("res://src/simulation.gd")
var bad = 0
func check(ok, what):
	if ok: return
	bad += 1
	print("ERROR failed: ", what)
func plain(sim):
	var w = sim.world
	return range(w.tiles.size()).filter(func(i): return ([i] + w.tiles[i].adj).all(func(j):
		var t = w.tiles[j]
		return t.kind == "Plains" and not t.water and not t.get("navigable", false) and t.owner < 0 and sim.unit_at(j) == null and not w.edge_cliff(i, j) and not sim.post_at(j)) and not sim.crowded(i))
func _initialize():
	call_deferred("run")
	create_timer(170.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func run():
	siege()
	bands()
	last()
	turns()
	names()
	await screen()
	print("OK v53 combat" if bad == 0 else "%d faults" % bad)
	quit(int(bad > 0))

func siege():
	var sim = Sim.new()
	sim.setup(9, 0, 1, 2, {"difficulty": 2})
	sim.beasts.clear()
	var at = plain(sim)[0]
	sim.p = sim.players[1]
	sim.active = 1
	sim.p.tech.append("Fire")
	var band = sim.troops(1)[0]
	band.at = at
	check(sim.found(band) == "", "a camp is founded")
	var c = sim.city_at(at)
	var bare = sim.Siege.strength(sim, c)
	var guard = sim.spawn(1, "Spearmen", at)
	var folk = sim.spawn(1, "Settler", at)
	check(sim.Siege.strength(sim, c) > bare, "a garrison adds defence")
	sim.p = sim.players[0]
	sim.active = 0
	sim.p.war.append(1)
	sim.players[1].war.append(0)
	for kind in ["Swordsmen", "Archers", "Bomber"]:
		var u = sim.spawn(0, kind, sim.world.tiles[at].adj[["Swordsmen", "Archers", "Bomber"].find(kind)])
		sim.refresh_vision(sim.p)
		c.hp = 100
		check(is_same(sim.prey(u, at) if kind != "Bomber" else sim.Strike.enemy_at(sim, u, at), c), kind + " aims at the settlement")
		# Even an order to strike the soldier falls on the settlement.
		check(sim.attack(u, guard, false) == "" or kind == "Bomber", kind + " may attack")
		check(guard.hp == 100 and folk.hp == 100, kind + " spares the garrison")
		if kind != "Bomber": check(c.hp < 100, kind + " hurts the settlement")
		sim.units.erase(u)
	c.hp = 1
	var u = sim.spawn(0, "Swordsmen", sim.world.tiles[at].adj[0])
	sim.step(u, at)
	check(c.owner == 0 and guard not in sim.units and folk.owner == 0, "a fallen city loses its garrison and its civilians are taken")

func bands():
	var sim = Sim.new()
	sim.setup(9, 0, 1, 1, {"difficulty": 2})
	sim.beasts.clear()
	var p = sim.p
	var at = plain(sim)[0]
	var ring = sim.world.tiles[at].adj
	var a = sim.troops(0)[0]
	a.at = at
	check(sim.population(0) == 1, "a band is one of the people")
	var s = sim.spawn(0, "Spearmen", ring[0])
	check(sim.step(s, at) == "" and s.at == at and a.at == at, "a soldier shares the tile of a band")
	check(sim.Siege.link(sim, a) == "" and sim.Siege.partner(sim, a) == s, "and can be linked to it")
	sim.Siege.link(sim, a)
	var b = sim.spawn(0, "Settler", ring[1])
	a.mp = 0
	check(sim.step(b, at) != "" and b.at != at, "two civilians do not share a tile")
	b.at = ring[1]
	check(sim.population(0) == 2, "settlers count too")
	# A camp starts with one resident, whatever came before.
	p.tech.append("Fire")
	a.mp = 2
	a.folk = 4
	check(sim.found(a) == "", "camp")
	var c = sim.city_at(at)
	check(c.pop == 1 and c.people == 1.0 and sim.population(0) == 2, "a new camp has one resident")
	# In full health the band gathers for the city.
	var h = sim.spawn(0, "Hunter-gatherer", ring[2])
	var t = sim.world.tiles[ring[2]]
	t.bio = "Forest"
	t.res = ""
	sim.claim_land()
	var wood = p.stock.Wood
	check(sim.Bands.plan(sim, h)[0].begins_with("Gather for"), "the button names the city")
	check(sim.harvest(h) == "" and h.mp == 0 and p.stock.Wood == wood + 1, "a forest gives wood")
	t.erase("gathered")
	t.bio = "Grassland"
	t.kind = "Hills"
	h.mp = 2
	var stone = p.stock.Stone
	check(sim.harvest(h) == "" and p.stock.Stone == stone + 1, "hills give stone")
	t.erase("gathered")
	t.kind = "Plains"
	h.mp = 2
	var fed = c.people
	check(sim.harvest(h) == "" and c.people > fed, "grassland gives food")
	h.mp = 2
	h.hp = 50
	t.erase("gathered")
	check(sim.Bands.plan(sim, h)[0].ends_with("heal") and sim.harvest(h) == "" and h.hp > 50, "a hurt band heals")

func last():
	var sim = Sim.new()
	sim.setup(9, 0, 1, 2, {"difficulty": 2})
	sim.beasts.clear()
	sim.turn = 9
	for k in 2:
		var band = sim.troops(k).filter(func(u): return u.kind == "Hunter-gatherer")[0]
		var s = sim.spawn(k, "Spearmen", sim.Siege.berth(sim, k, "Spearmen", band.at))
		check(not sim.eliminated(sim.players[k]), "a band keeps a people alive")
		sim.p = sim.players[k]
		sim.active = k
		check(sim.disband(band) != "" and sim.disband(s) == "", "the last band cannot be sent away, a soldier can")
		s = sim.spawn(k, "Spearmen", band.at)
		sim.units.erase(band)
		check(sim.eliminated(sim.players[k]), "soldiers alone are no people")
		band.kind = "Colonist"
		sim.units.append(band)
		check(not sim.eliminated(sim.players[k]), "colonists can go on")
		sim.units.erase(band)
	check(sim.over(), "the player has lost")
	sim.Bands.bury(sim)
	check(sim.troops(1).is_empty() and not sim.troops(0).is_empty(), "a lost computer people leaves the map")

func turns():
	for seed_ in [5, 78]:
		var sim = Sim.new()
		sim.setup(seed_, 0, 1, 3, {"difficulty": 2})
		for k in ["Fire", "Shelter"]: sim.p.tech.append(k)
		sim.found(sim.troops(0)[0])
		var home = sim.troops(0)[0].at if sim.troops(0) else sim.towns(0)[0].at
		for k in ["Hunter-gatherer", "Spearmen", "Scout", "Archers"]: sim.spawn(0, k, sim.Siege.berth(sim, 0, k, home))
		var rng = RandomNumberGenerator.new()
		rng.seed = seed_
		for n in (18 if OS.get_environment("LONG") == "" else 60):
			for u in sim.troops(0):
				var way = sim.world.patch(u.at, 4)
				var to = way[rng.randi() % way.size()]
				var path = sim.find_path(u, to)
				if path:
					u.path = path
					sim.follow(u)
			if n == 9: sim.from_bytes(sim.to_bytes())
			sim.next_turn()
			for u in sim.troops(0):
				u.hp = 100
				check(u.mp >= sim.moves(0, u.kind) and u.mp > 0, "%s starts turn %d with %d moves (seed %d)" % [u.kind, sim.turn, u.mp, seed_])
			for c in sim.cities: if c.owner < 3 and c.get("born", 0) == sim.turn: check(c.pop == 1, "a new camp has one resident")
		check(sim.players.filter(func(f): return not sim.eliminated(f)).size() >= 2, "the peoples of the computer live through the first years")

func names():
	var sim = Sim.new()
	sim.setup(9, 0, 1, 1, {})
	for row in [["Spearmen", "a division"], ["Galley", "a squadron"], ["Bomber", "a flight"], ["Orbital fleet", "a detachment"], ["Warp frigate", "a detachment"]]: check(sim.Siege.grown({"kind": row[0], "force": 1}) == row[1], row[0])
	var a = sim.spawn(0, "Galley", 0)
	a.force = 4
	check(sim.unit_name(a) == "Galley fleet", sim.unit_name(a))
	if "Hierarchy" not in sim.p.tech: sim.p.tech.append("Hierarchy")
	var b = sim.spawn(0, "Archers", 5)
	var d = sim.spawn(0, "Archers", 9)
	check(sim.Bands.merger(sim, b, d)[1].contains("a division") and sim.Bands.merger(sim, b, a).is_empty(), "what joining up would make")
	var hub = sim.system.bodies[2].name
	for n in 2: sim.Realms.raise(sim, sim.p, {"kind": "Orbital fleet", "place": hub, "since": 0, "due": 0, "scale": "planetary"})
	var ships = sim.Realms.state(sim.p).fleet
	var one = sim.Realms.power(sim, ships[0])
	check(sim.Bands.convoy(sim, sim.p, ships[0]) == "" and ships.size() == 1 and sim.unit_name(ships[0].unit) == "Orbital fleet detachment" and is_equal_approx(sim.Realms.power(sim, ships[0]), one * 1.7), "two ships in orbit join")
	check(sim.Bands.card(sim, [d], b).rows.size() >= 5, "a unit's hover box")

## The turn button, the hover box and clicks on the tile in hand, in the running game.
func screen():
	var app = load("res://Main.tscn").instantiate()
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
	var sim = app.sim
	var u = sim.troops(0)[0]
	app.focus_unit(u)
	app.pick_again(u.at)
	check(app.actor == null and app.chosen == -1, "a second click lets the unit go")
	sim.p.tech.append_array(["Fire", "Agriculture", "Metallurgy", "Government"])
	sim.beasts.clear()
	u.mp = 2
	var spot = plain(sim).filter(func(i): return true)[0]
	u.at = spot
	check(sim.found(u) == "", "a camp")
	var c = sim.towns(0)[0]
	var a = sim.spawn(0, "Archers", c.at)
	var h = sim.spawn(0, "Hunter-gatherer", c.at)
	app.pick_again(c.at)
	check(app.settle == c, "first the settlement")
	app.pick_again(c.at)
	check(app.actor == a, "then the soldier")
	app.pick_again(c.at)
	check(app.actor == h, "then the band")
	app.pick_again(c.at)
	check(app.actor == null and app.settle == null, "then nothing")
	# A walled town with an enemy at the gate asks for its guns.
	c.pop = 6
	c.people = 6.0
	c.built.append("City walls")
	c.erase("roving")
	c.armor = 60
	sim.p.war.append(1)
	sim.players[1].war.append(0)
	var foe = sim.spawn(1, "Spearmen", sim.world.tiles[c.at].adj[0])
	sim.refresh_vision(sim.p)
	check(not sim.bombard_targets(c).is_empty(), "the walls reach the enemy")
	var todo = app.pending()
	var ask = todo.filter(func(e): return e[0].ends_with("can bombard"))
	check(ask.size() == 1, "the turn button asks to bombard")
	if ask:
		for n in todo.size():
			if app.pending()[0][0].ends_with("can bombard"): break
			app.skip_todo(app.pending()[0])
		app.act_next()
		check(app.settle == c and app.aiming == "bombard", "the city stands ready to fire")
		app.aim_at(foe.at)
		check(c.get("fired", -1) == sim.turn and foe.hp < 100, "and fires")
		check(not app.pending().any(func(e): return e[0].ends_with("can bombard")), "once a turn")
	app.toggle(5)
	app.toggle(7)
	check(app.quick != app.quick_fight or app.quick, "two switches")
	app.toggle(7)
	check(app.quick and not app.quick_fight and app.g.quick, "each on its own")
	app.toggle(5)
	app.queue_free()
	await process_frame
