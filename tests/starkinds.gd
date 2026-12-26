extends SceneTree
## Kinds of suns, worlds and galaxies, how worlds turn, alien wonders, and the ring round a moon that older games may hold.
const Simulation = preload("res://src/simulation.gd")

func _initialize():
	call_deferred("run")

func run():
	var sim = Simulation.new()
	sim.setup(78, 0, 2, 1, {})
	var K = sim.Starkinds
	var kinds = {}
	var worlds = {}
	var held = 0
	var turned = 0
	for row in sim.galaxy.systems:
		assert(K.sort(row) == K.sort(row.duplicate()))
		if sim.galaxy.find(row.name) == sim.galaxy.home: continue
		kinds[K.sort(row)[0]] = true
		assert(K.girth(row) >= 1.0 and K.words(row) != "")
		for b in sim.sky(row.name).bodies:
			if b.kind in ["Belt", "Comet"]: continue
			assert(b.has("turning") and (b.get("living", false) or b.has("sort")))
			if b.has("sort"): worlds[b.sort[0]] = true
			held += int(b.turning.held)
			turned += int(not b.turning.held)
			for turn in [1, 40, 333]:
				for v in [Vector3.UP, Vector3.BACK, Vector3(0.3, -0.6, 0.2).normalized()]:
					var t = K.time(b, turn, v)
					assert(is_finite(t.hour) and is_finite(t.year) and absf(t.warmth) <= 1.6)
					assert(K.hour_words(b, turn, v) != "" and K.season_words(b, turn, v) != "")
			# The star of a world held fast never moves in its sky.
			if b.turning.held: assert(is_equal_approx(K.time(b, 1, Vector3.BACK).hour, K.time(b, 99, Vector3.BACK).hour))
	assert(kinds.size() > 14 and worlds.size() > 14 and held > 10 and turned > 10)
	# At home the seasons and days are what they always were.
	var home = sim.system.bodies[2]
	assert(home.home and not home.turning.held and home.turning.day == 4.0)
	# Every galaxy has a kind, the same each time.
	var forms = {}
	for g in sim.cosmos.galaxies: forms[sim.cosmos.sort(g)[0]] = true
	assert(forms.size() > 10)
	# Wonders of nature on living worlds, which pay only where this people lives.
	var f = sim.p
	var place = ""
	for row in sim.galaxy.systems:
		if place or row.habitable < 1 or sim.galaxy.find(row.name) == sim.galaxy.home: continue
		for b in sim.sky(row.name).bodies: if b.get("living", false) and place == "": place = b.name
	var all = sim.Marvels.here(sim, place)
	assert(all.size() > 0 and all == sim.Marvels.here(sim, place))
	assert(sim.Marvels.find(sim, f, place).size() == all.size() and sim.Marvels.find(sim, f, place).is_empty())
	var sum = func(): return ["sch", "prod", "food", "culture"].reduce(func(a, k): return a + sim.Marvels.yields(sim, f, k), 0)
	assert(sum.call() == 0)
	f.stars.colonies[sim.star_of(place)] = sim.turn
	assert(sum.call() > 0)
	f.stars.colonies.clear()
	# A ring round the Moon in an older game goes round the planet now, and so does one still in the yard.
	var moon = home.moons[0].name
	var r = sim.Realms.state(f)
	r.built[moon] = ["Moon ring"]
	r.yard = [{"kind": "Moon ring", "place": moon, "since": 1, "due": 9}]
	var again = Simulation.new()
	assert(again.apply_state(sim.state()))
	r = again.players[f.id].realm
	assert(not r.built.has(moon) and "Planet ring" in r.built[home.name])
	assert(r.yard[0].kind == "Planet ring" and r.yard[0].place == home.name)
	assert(again.Realms.wonders(again.players[f.id]) == [["Planet ring", home.name]])
	print("OK starkinds: %d kinds of systems, %d of worlds, %d of galaxies" % [kinds.size(), worlds.size(), forms.size()])
	quit()
