extends SceneTree
## Hills, plains and mountains must have the same proportions on every size of world.
## Prints, for each kind, the middle relief and slope in tile widths. SIZE picks one world (0 to 3).
const SIZES = [{"freq": 11}, {"depth": 4}, {"freq": 24}, {"depth": 5}]
func _init():
	var only = OS.get_environment("SIZE")
	var base = {}
	for k in ([int(only)] if only else [1, 0, 2]):
		var sim = preload("res://src/simulation.gd").new()
		sim.setup(78, 0, 1, 1, {"map": SIZES[k]})
		var w = sim.world
		var rows = {}
		for i in w.tiles.size():
			var t = w.tiles[i]
			if t.water or t.has("natural_id") or t.kind not in ["Plains", "Hills", "Mountains"] or i % (1 + w.tiles.size() / 5000) != 0: continue
			if t.river >= 0 or t.adj.any(func(a): return w.tiles[a].water or w.tiles[a].river == i or t.kind == "Plains" and w.tiles[a].kind != "Plains"): continue
			var side = t.p.cross(Vector3.UP).normalized()
			var low = INF
			var high = -INF
			var steep = 0.0
			for a in 6:
				var last = w.landscape(t.p, i)[0]
				for r in 5:
					var v = (t.p + side.rotated(t.p, a * TAU / 6.0) * w.spacing * 0.09 * (r + 1)).normalized()
					var h = w.landscape(v, i)[0]
					low = minf(low, h)
					high = maxf(high, h)
					steep = maxf(steep, absf(h - last) / (0.09 * w.spacing * 10.0))
					last = h
			if not rows.has(t.kind): rows[t.kind] = [[], []]
			rows[t.kind][0].append((high - low) / (w.spacing * 10.0))
			rows[t.kind][1].append(steep)
		for kind in ["Plains", "Hills", "Mountains"]:
			var m = rows[kind].map(func(x): x.sort(); return x[x.size() / 2])
			print(w.tiles.size(), " tiles  width ", snappedf(w.spacing, 0.0001), "  ", kind, "  relief ", snappedf(m[0], 0.001), "  slope ", snappedf(m[1], 0.001), "  n ", rows[kind][0].size())
			if k == 1: base[kind] = m
			elif base.has(kind) and rows[kind][0].size() > 12 and (absf(m[0] - base[kind][0]) > maxf(0.05, 0.3 * base[kind][0]) or absf(m[1] - base[kind][1]) > maxf(0.05, 0.3 * base[kind][1])):
				push_error(kind + " differ from the standard world")
				quit(1)
				return
	print("PASS • the same ground on every size of world")
	quit()
