extends SceneTree
## Ice-age animals fade, camps gather unseen, bands ride, and a band can be beaten or bought.
func _initialize():
	var sim = preload("res://src/simulation.gd").new()
	sim.setup(78, 0, 3, 3, {})
	var W = sim.Wildlife
	var H = sim.Hordes
	var ice = sim.beasts.filter(func(b): return b.kind in W.ICE_AGE).size()
	print("beasts ", sim.beasts.size(), " ice age ", ice)
	assert(ice > 8)
	var camps = 0
	var bands = 0
	for n in 60:
		sim.turn += 1
		if n == 30: for f in sim.players: f.age = 4
		W.play_round(sim)
		H.play_round(sim)
		for f in sim.players: sim.refresh_vision(f)
		camps = maxi(camps, sim.beasts.filter(func(b): return b.kind == H.CAMP).size())
		bands = maxi(bands, sim.beasts.filter(func(b): return b.has("camp")).size())
	print("camps ", camps, " bands ", bands, " ice age left ", sim.beasts.filter(func(b): return b.kind in W.ICE_AGE).size(), " wild ", W.wild(sim).size(), " of ", W.quota(sim))
	for f in sim.players: print(f.events.filter(func(e): return "The " in str(e)).slice(0, 6))
	assert(camps > 2 and bands > 1)
	assert(sim.beasts.filter(func(b): return b.kind in W.ICE_AGE).size() < ice / 2)
	# A band at the gates of a town it can storm.
	var rng = RandomNumberGenerator.new()
	rng.seed = 4
	var p = sim.players[0]
	sim.p = p
	for k in 2:
		var spot = sim.world.rings(p.home, 9).keys().filter(func(i): return not sim.world.tiles[i].water and sim.city_at(i) == null and sim.world.near(i, p.home) > 4.0 * k)[0]
		var c = {"at": spot, "owner": p.id, "name": "Test %d" % k, "pop": 4, "people": 4.0, "census": 4, "food": 2, "desks": {}, "prod": 0, "job": "", "built": [], "culture": {}, "faith": {}, "works": [], "focus": "Balanced", "hp": 6, "locked": [], "born": 1}
		sim.cities.append(c)
	var b = W.add(sim, "War band", sim.world.tiles[sim.cities[-1].at].adj[0])
	b.tribe = "Test"
	b.force = 3.0
	b.loot = 0
	b.camp = -1
	var had = sim.towns(p.id).size()
	for n in 6:
		if b in sim.beasts and sim.cities[-1].name == "Test 1":
			b.hp = 88
			H.storm(sim, b, sim.cities[-1], rng, 2)
	print("towns ", had, " -> ", sim.towns(p.id).size())
	assert(sim.towns(p.id).size() == had - 1)
	print("HORDES PASS")
	quit()
