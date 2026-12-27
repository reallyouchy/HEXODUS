extends SceneTree
## City states live as one-city peoples: residents, land, buildings and walls grow with the world.
func _initialize():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	sim.setup(9, 0, 1, 1, {})
	var mine = sim.posts.filter(func(q): return q.type == "Envoy")
	var say = func(): print("t", sim.turn, " ", mine.slice(0, 5).map(func(q): return "%s pop %d land %d built %d walls %d" % [q.label, q.city.pop, q.city.land.size(), q.city.built.size(), sim.armor_max(q.city)]))
	say.call()
	for i in 90:
		sim.next_turn()
	for f in sim.players: f.age = maxi(f.age, 6)
	for i in 60: for q in mine: sim.Clans.prosper(sim, q)
	sim.claim_land()
	say.call()
	assert(mine.all(func(q): return q.city.pop > 6 and q.city.land.size() > 7))
	assert(mine.all(func(q): return q.city.land.all(func(i): return sim.world.tiles[i].owner != -1)))
	var twin = S.new()
	assert(twin.from_bytes(sim.to_bytes()) and twin.posts[mine[0].id - sim.players.size()].city.pop == mine[0].city.pop)
	var f = sim.players[0]
	sim.Clans.conquer(sim, f, mine[0])
	var c = sim.cities.back()
	print("taken: ", c.name, " pop ", c.pop, " land ", c.land.size(), " built ", c.built)
	assert(c.owner == 0 and c.land.size() > 7)
	sim.next_turn()
	print("PASS states")
	quit()
