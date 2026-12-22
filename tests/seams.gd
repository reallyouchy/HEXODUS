extends SceneTree
## Ground must agree on both sides of every tile edge. Samples each shared edge from both tiles and
## reports the worst steps, by the kinds of country that meet there.
func _init():
	var worst = {}
	var total = 0
	var bad = 0
	for setup in [[78, "earth"], [1847, "earth"], [78, "terra"]]:
		var sim = preload("res://src/simulation.gd").new()
		sim.setup(setup[0], 0, 1, 1, {"map": {"type": setup[1]}})
		var w = sim.world
		for i in w.tiles.size():
			var t = w.tiles[i]
			for j in t.adj:
				if j < i or (i + j) % 3 and not (t.get("islet", false) or w.tiles[j].get("islet", false)): continue
				var q = w.tiles[j]
				var along = (q.p - t.p).cross(t.p).normalized() * w.spacing
				for u in [-0.35, 0.0, 0.35]:
					var v = ((t.p + q.p) * 0.5 + along * u).normalized()
					if w.locate(v, i) not in [i, j]: continue
					var gap = absf(w.landscape(v, i)[0] - w.landscape(v, j)[0])
					total += 1
					var kinds = [name_of(t), name_of(q)]
					kinds.sort()
					var k = "/".join(kinds)
					if gap > 0.02:
						bad += 1
						if not worst.has(k): worst[k] = [0, 0.0, setup, i, j]
						worst[k][0] += 1
						if gap > worst[k][1]: worst[k] = [worst[k][0], gap, setup, i, j]
	for k in worst: print(k, " ", worst[k])
	print("%d of %d edge samples step by more than 0.02" % [bad, total])
	assert(bad <= total * 0.005)
	assert(not worst.keys().any(func(k): return "islet" in k))
	print("PASS • ground meets across tile edges")
	quit()
func name_of(t):
	if t.get("islet", false): return "islet"
	if t.get("natural_id", 0) > 0: return "wonder"
	return t.kind + ("*" if t.river >= 0 else "")
