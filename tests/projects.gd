extends SceneTree
## Every age has its projects, the pieces of the wonders are set aside for them, and a scout explores on its own.
func _init():
	var g = load("res://src/simulation.gd").new()
	g.setup(78, 0, 1)
	var f = g.p
	f.tech.append("Fire")
	assert(g.found(g.troops(0)[0]) == "")
	var c = g.towns(0)[0]
	c.erase("camp")
	c.roving = false
	c.pop = 5
	var P = g.Projects
	for age in 15:
		for k in g.lore.order: if g.lore.nodes[k].age <= age and k not in f.tech: f.tech.append(k)
		if age == 5: f.faith = "Test"
		var left = g.lore.order.filter(func(k): return k not in f.tech)
		f.target = left[0] if left else ""
		var open = P.COMMON.keys().filter(func(k): return P.check(g, f, c, k) == "")
		for kind in P.CHAINS: if P.FIRST[kind] <= age: assert(P.COMMON[P.newest(g, f, kind)][2] == age, "%s in age %d" % [kind, age])
		for k in open: P.common(g, f, c, k)
		print("age ", age, " ", open)
		assert(P.pick(g, c, "Growth") != "")
	assert(g.Boons.OWN.keys().all(func(w): return g.legends.get(w, 9) == -2))
	for w in g.Boons.OWN: assert(g.Treasures.ITEMS.has(w) or g.Treasures.RELICS.has(w), w)
	for w in ["Great Library", "Göbekli Tepe", "Temple of Solomon"]:
		for e in g.Boons.DATA[w].once: if e[0] == "own": g.Boons.give(g, f, c, e, w)
	assert("The Pinakes" in f.works and "Vulture Stone" in f.works and "Dead Sea Scrolls" in f.works, str(f.works))
	g.spawn(0, "Scout", c.at)
	var u = g.units.back()
	assert(g.Stewards.scout(g, u))
	g.Stewards.begin(g, u, "roam")
	var before = f.seen.size()
	for n in 6: g.next_turn()
	print("seen ", before, " to ", f.seen.size())
	assert(f.seen.size() > before)
	print("PASS projects")
	quit()
