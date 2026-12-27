extends SceneTree
## What the map says lies in the ground is what a mine brings up, whatever is cleared or built first, and no name is
## given before the discovery that teaches it.
var sim
func _initialize():
	sim = load("res://src/simulation.gd").new()
	sim.setup(4242, 0, 1)
	var W = sim.Works
	var p = sim.p
	var t0 = Time.get_ticks_msec()
	for t in sim.world.tiles: for k in ["vein", "well"]: t.erase(k)
	W.lay_veins(sim)
	print("laid in %d ms on %d tiles" % [Time.get_ticks_msec() - t0, sim.world.tiles.size()])
	var land = range(sim.world.tiles.size()).filter(func(i): return sim.world.tiles[i].kind in ["Plains", "Hills"] and W.suits(sim, i, W.INFRA["Mine"]) == "")
	p.tech = ["Hunting & Gathering", "Stone Tools", "Pottery", "Metallurgy"]
	var hidden = 0
	var count = {}
	for i in land:
		var v = W.vein(sim, i)
		count[v] = count.get(v, 0) + 1
		for m in W.buried(sim, i): assert(sim.REVEAL.get(m, "Pottery") in p.tech, m + " named too early")
		var told = W.tells(sim, i, "Mine")
		if v and not W.named(sim, v):
			hidden += 1
			assert(told[0] == "Nothing known here", told[0])
		elif v: assert(told[0] == v)
	assert(hidden > 0)
	print(land.size(), " places for a mine: ", count, "  not yet known: ", hidden)
	p.tech = sim.lore.order.duplicate()
	var dug = 0
	for i in land.slice(0, 400):
		var says = W.tells(sim, i, "Mine")
		sim.Life.clear_forest(sim, i, null)
		sim.world.tiles[i].bio = "Desert"
		W.strike(sim, i, "Mine")
		sim.world.tiles[i].improvement = "Mine"
		var got = sim.shown_res(sim.world.tiles[i])
		if got not in W.ORES: got = ""
		assert(says[0] == (got if got else "Nothing known here"), "said %s, dug %s" % [says[0], got])
		dug += 1
	var copy = load("res://src/simulation.gd").new()
	assert(copy.from_bytes(sim.to_bytes()))
	for i in land: assert(copy.world.tiles[i].get("vein", "") == sim.world.tiles[i].get("vein", ""))
	for k in W.FORCES: assert(sim.lore.nodes.has(W.FORCES[k][1]), W.FORCES[k][1])
	print("PASS • %d mines brought up what the map said" % dug)
	quit()
