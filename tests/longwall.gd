extends SceneTree
## The Great Wall: which tiles it guards, what that is worth in a fight, and that no length of it stands by the water.
const Sim = preload("res://src/simulation.gd")
func _initialize(): call_deferred("run")
func run():
	var g = preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim = Sim.new()
	sim.setup(78, 0, 1, 1, {"minors": 0})
	g.sim = sim
	g.w = sim.world
	g.title = false
	var w = sim.world
	var coast = range(w.tiles.size()).filter(func(i):
		var t = w.tiles[i]
		return not t.water and t.kind in ["Plains", "Hills"] and absf(t.p.y) < 0.7 and t.adj.any(func(a): return w.tiles[a].water) and t.adj.filter(func(a): return not w.tiles[a].water).size() >= 3)
	var u = sim.spawn(0, "Settler", coast[0])
	for at in coast:
		u.at = at
		u.mp = 5
		sim.found(u)
		if sim.cities.any(func(q): return q.at == at): break
	var c = sim.cities[-1]
	for i in w.tiles[c.at].adj:
		w.tiles[i].owner = c.owner
		assert(not sim.behind_wall(i, c.owner))
	c.built.append("Great Wall")
	for t in ["Agriculture", "Metallurgy", "Iron", "Construction"]: if t not in sim.p.tech: sim.p.tech.append(t)
	c.pop = 12
	c.people = 12.0
	c.sites = {"Great Wall": w.tiles[c.at].adj.filter(func(a): return not w.tiles[a].water)[0]}
	assert(not sim.behind_wall(c.at, c.owner), "the city itself")
	var land = 0
	for i in w.tiles[c.at].adj:
		var t = w.tiles[i]
		assert(sim.behind_wall(i, c.owner) == (not t.water and t.kind not in ["Mountains", "Volcano"]), t.kind)
		assert(not sim.behind_wall(i, 1), "a stranger")
		if sim.behind_wall(i, c.owner): land = i
		for j in t.adj: if j != c.at and j not in w.tiles[c.at].adj: assert(not sim.behind_wall(j, c.owner), "beyond the ring")
	# The same fight before and after.
	var foe = sim.spawn(1, "Spearmen", w.tiles[land].adj.filter(func(a): return not w.tiles[a].water)[0])
	var guard = sim.spawn(0, "Spearmen", land)
	var here = preload("res://src/warfare.gd").forecast(sim, foe, guard, false)
	c.built.erase("Great Wall")
	var bare = preload("res://src/warfare.gd").forecast(sim, foe, guard, false)
	c.built.append("Great Wall")
	print("behind the wall: ", str(here).left(260))
	print("without it:      ", str(bare).left(260))
	assert("Great Wall +25%" in str(here) and "Great Wall" not in str(bare))
	for i in w.tiles.size(): if w.tiles[i].p.dot(w.tiles[c.at].p) > 0.97:
		sim.p.seen[i] = true
		sim.p.vision[i] = true
	g.rebuild()
	var n = 0
	var kinds = {}
	for e in g.scape.cache[c.at][1]: kinds[e[0]] = kinds.get(e[0], 0) + 1
	print(kinds)
	for e in g.scape.cache[c.at][1]:
		if e[0] != "Wall span": continue
		n += 1
		var v = e[1].origin.normalized()
		assert(not w.tiles[w.locate(v, c.at)].water, "a wall in the water")
		for q in 12:
			var b = g.pose(v)
			var p = (v + (b.x * sin(q * TAU / 12) + b.z * cos(q * TAU / 12)) * 0.1 * w.spacing).normalized()
			assert(not w.tiles[w.locate(p, c.at)].water, "a wall along the shore")
	print(n, " lengths, ", w.tiles[c.at].adj.map(func(a): return w.tiles[a].kind))
	assert(n > 20)
	print("LONGWALL PASS ", n, " lengths of wall")
	quit()
