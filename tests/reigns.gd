extends SceneTree
## Governments and policies by era, discoveries in a queue, tiles that change hands between cities, and roads in their grades.
const S = preload("res://src/simulation.gd")
var bad = 0
func check(ok, words):
	if ok: return
	bad += 1
	print("FAIL ", words)
func _init():
	var sim = S.new()
	sim.setup(7, 0, 0, 1, {"minors": 0})
	var p = sim.p
	# Three governments in every era, one of each kind.
	for e in sim.ERAS.size():
		var kinds = sim.GOVS.keys().filter(func(k): return sim.GOVS[k][5] == e).map(func(k): return sim.GOVS[k][4])
		kinds.sort()
		check(kinds == ["Autocracy", "Democracy", "Oligarchy"], "era %d has %s" % [e, kinds])
	for k in sim.GOVS: check(sim.lore.nodes.has(sim.GOVS[k][0]), "%s waits for a discovery nobody knows" % k)
	for k in sim.GOV_NOW: check(sim.GOVS.has(sim.GOV_NOW[k]) and not sim.GOVS.has(k), "an old government leads nowhere: " + k)
	# A far discovery brings everything on the way to it into the queue, each after what it needs.
	check(sim.queue_study("Bronze") == "", "Bronze cannot be queued")
	var way = sim.lore.itinerary(p)
	check(way.size() > 2 and way.back() == "Bronze", "the way to Bronze is %s" % str(way))
	for k in way: for need in sim.lore.nodes[k].needs: check(need in p.tech or way.find(need) >= 0 and way.find(need) < way.find(k), "%s before its %s" % [k, need])
	sim.unqueue_study("Bronze")
	check(sim.lore.itinerary(p).is_empty(), "the queue keeps what was taken out")
	# Policies last two eras.
	p.tech.append_array(["Pottery", "Shamanism", "Government"])
	p.gov = "Oligarchy"
	p.policy_free = sim.turn + 1
	check(sim.policy("Granaries") == "", "no granaries")
	var born = sim.era_of(sim.address("Pottery")[0])
	p.age = sim.ERAS[born + 1][1]
	sim.retire_policies(p)
	check("Granaries" in p.policies, "granaries were gone after one era")
	p.age = sim.ERAS[born + 2][1]
	sim.retire_policies(p)
	check("Granaries" not in p.policies and not sim.policy_open("Granaries"), "granaries outlived two eras")
	p.age = 3
	# Two cities close by trade a tile.
	var band = sim.units.filter(func(u): return u.owner == 0)[0]
	band.mp = 2
	p.tech.append_array(["Fire", "Domestication", "Agriculture"])
	var why = sim.found(band)
	check(why == "", "no city: " + why)
	var a = sim.towns(0)[0]
	a.pop = 9
	var at = -1
	for i in sim.world.patch(a.at, 4):
		if sim.world.near(a.at, i) > 2.6 and sim.settle_why(i, 0) == "" and at < 0: at = i
	var u = sim.spawn(0, "Settler", at)
	u.mp = 2
	check(sim.found(u) == "", "no second city")
	var b = sim.towns(0).filter(func(c): return c != a)[0]
	b.pop = 9
	for c in [a, b]: for i in sim.world.patch(c.at, 2): if sim.world.tiles[i].owner < 0 and sim.world.tiles[i].adj.any(func(j): return j in sim.land_of(c)): sim.annex(c, i)
	var open = sim.swap_choices(a)
	check(not open.is_empty(), "nothing to swap")
	for i in open:
		check(i not in sim.world.tiles[b.at].adj and i != b.at, "a tile of the central ring is on offer")
		check(sim.world.near(a.at, i) <= 3.6 and sim.world.tiles[i].adj.any(func(j): return j in a.land), "a tile out of reach is on offer")
	if open:
		var i = open.keys()[0]
		check(sim.swap_tile(a, i) == "" and i in a.land and i not in b.land and sim.world.tiles[i].owner == 0, "the tile did not change hands")
	check(sim.swap_tile(a, sim.world.tiles[b.at].adj[0]) != "", "the central ring was given away")
	# Roads are raised a grade at a time, and only the best one is offered.
	var H = sim.Highways
	p.tech.append_array(["Shelter", "Wheel"])
	check(H.best(sim, p) == "Stone road", "best road is " + H.best(sim, p))
	var t = sim.world.tiles[a.at]
	t.road = "Path"
	check(H.ranked(t, "Stone road") < H.grade("Stone road") and H.ranked(t, "Path") >= H.grade("Path"), "a path passes for a stone road")
	t.road = "Highway"
	check(H.ranked(t, "Road") >= H.grade("Road") and H.ranked(t, "Railroad") == 1 and H.swift(t), "a highway serves for less than a road")
	print("PASS • reigns" if bad == 0 else "%d faults" % bad)
	quit(int(bad > 0))
