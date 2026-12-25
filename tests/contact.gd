extends SceneTree
## Measures how things built meet the ground, on many kinds of land. Towns, improvements, wonders and roads are put
## on the steepest, wettest and coldest legal tiles of a world, and every footprint is compared with the ground under it.
## WORLD (seed), PART/PARTS (share of the sites, so that several runs can go side by side), SITES, MESH=1 (also read the
## triangles the terrain is drawn with), LIST=1 (print the ten worst places with their tile). OUT=file for the numbers.
## All lengths are in thousandths of a tile width: a house is about 60 of them wide and 50 high.
func _initialize(): call_deferred("run")
func env(k, d): return float(OS.get_environment(k)) if OS.get_environment(k) else d
var g
var sim
var hang = []
var bury = []
var wall = []
var kinds = {}
var road = {"beside": [], "grade": [], "under": [], "meet": []}
var clash = []
var homes = 0
func steepness(i):
	var t = sim.world.tiles[i]
	var hs = []
	for k in t.corners.size(): hs.append(sim.world.landscape((t.p + (t.corners[k] - t.p) * 0.55).normalized(), i)[0])
	return hs.max() - hs.min()
func plain(t): return not t.water and not t.has("natural_id") and t.kind not in ["Mountains", "Volcano"] and not t.get("navigable", false)
func run():
	g = preload("res://src/globe.gd").new()
	root.add_child(g)
	sim = preload("res://src/simulation.gd").new()
	sim.setup(int(env("WORLD", 78)), 0, 1, 1, {"minors": 0})
	g.sim = sim
	g.w = sim.world
	g.title = false
	g.cycle = false
	g.set_fronts(sim.skies.packed_empty())
	var w = sim.world
	for r in preload("res://src/discoveries.gd").ROWS: if r[1] <= int(env("AGE", 6)) and r[0] not in sim.p.tech: sim.p.tech.append(r[0])
	# The hardest sites of every sort come first.
	var rank = []
	for i in w.tiles.size():
		var t = w.tiles[i]
		if not plain(t) or t.adj.any(func(a): return w.tiles[a].has("natural_id")): continue
		var why = "slope" if t.kind == "Hills" else ("stream" if t.river >= 0 else ("coast" if t.form == "Coast" else ("pole" if absf(t.p.y) > 0.8 else ("pentagon" if t.adj.size() == 5 else "plain"))))
		rank.append([why, steepness(i), i])
	rank.sort_custom(func(a, b): return a[1] > b[1])
	var sorts = {}
	for e in rank:
		if not sorts.has(e[0]): sorts[e[0]] = []
		sorts[e[0]].append(e[2])
	var sites = []
	var n = int(env("SITES", 12))
	for d in 400:
		for k in sorts:
			if d >= sorts[k].size() or sites.size() >= n: continue
			var i = sorts[k][d]
			if sites.any(func(o): return w.tiles[o[1]].p.distance_to(w.tiles[i].p) < 4.2 * w.spacing): continue
			sites.append([k, i])
	var part = int(env("PART", 0))
	var parts = int(env("PARTS", 1))
	var full = ["Palace", "Granary", "Market", "Forge", "Barracks", "Library", "Temple", "City walls", "Aqueduct", "Harbor", "Workshop", "Theater"]
	var jobs = ["Farm", "Mine", "Pasture", "Windmill", "Quarry", "Fort", "Plantation", "Lumber mill", "Power lines"]
	var wonders = ["Oracle of Delphi", "Stonehenge", "Parthenon", "Colosseum"]
	for n_ in sites.size():
		if n_ % parts != part: continue
		var at = sites[n_][1]
		var u = sim.spawn(0, "Settler", at)
		sim.found(u)
		if sim.cities.is_empty() or sim.cities[-1].at != at: continue
		var c = sim.cities[-1]
		c.pop = [4, 8, 14][n_ % 3]
		c.people = float(c.pop)
		c.built = full
		var m = n_
		for i in [at] + w.tiles[at].adj:
			var t = w.tiles[i]
			sim.p.seen[i] = true
			sim.p.vision[i] = true
			if not plain(t): continue
			t.road = "Road"
			if i != at:
				t.improvement = "Sea wall" if t.form == "Coast" and m % 2 == 0 else jobs[m % jobs.size()]
				m += 1
	# A great wall over the steepest legal hills that no town has taken.
	var ridge = rank.filter(func(e): return e[0] == "slope" and w.tiles[e[2]].get("road", "") == "" and preload("res://src/works.gd").suits(sim, e[2], preload("res://src/works.gd").SITES["Great Wall"]) == "")
	if ridge.size() > part:
		w.tiles[ridge[part][2]].wonder = "Great Wall"
		sim.p.seen[ridge[part][2]] = true
		sim.p.vision[ridge[part][2]] = true
	for i in w.tiles.size(): for a in w.tiles[i].adj: if sim.cities.any(func(c): return a in w.tiles[c.at].adj):
		sim.p.seen[i] = true
		sim.p.vision[i] = true
	g.set_quality(2)
	var t0 = Time.get_ticks_msec()
	g.rebuild()
	print("built in ", Time.get_ticks_msec() - t0, " ms, sites ", sim.cities.size(), " maps ", g.scape.grading.maps.size())
	audit()
	quit()
const AFLOAT = ["Rowboat", "Skiff", "Trawler", "Jetty", "Net buoys", "Fish", "Whales", "Lotus", "Victoria lily", "Reeds"]
func audit():
	var s = g.scape
	var G = s.grading
	var W = s.width()
	var K = 1000.0 / W
	for key in G.lists:
		var plots = []
		var plinths = []
		for e in s.cache[key][1]: if e[0] == "Plinth": plinths.append(e[1])
		for row in G.lists[key][0]:
			var q = row[2]
			if q == null: continue
			var id = row[1]
			if q[9].begins_with("House") or q[9].begins_with("Hut") or q[9].begins_with("Terrace"): homes += 1
			var ax = Vector2(q[2], q[3])
			var az = Vector2(-ax.y, ax.x)
			var p = Vector2(q[0], q[1])
			var low = 0.0
			var most = 0.0
			for a in [-1.0, -0.5, 0.0, 0.5, 1.0]: for c in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				var at = p + ax * q[4] * a + az * q[5] * c
				var v = G.point(id, at.x, at.y)
				var where = g.w.locate(v, id)
				if g.w.tiles[where].water: continue
				var gap = (q[6] - s.level(v, where)) * K
				low = maxf(low, gap)
				most = maxf(most, -gap)
			var foot = 0.0
			var mid = G.point(id, p.x, p.y)
			for t in plinths: if t.origin.normalized().distance_to(mid) < 0.004 * g.w.spacing: foot = maxf(foot, (g.R + q[6] - t.origin.length()) * K)
			hang.append([maxf(0.0, low - foot - 14.0 * row[0][1].basis.y.length() / W), row[0][0], id])
			bury.append([most, row[0][0], id])
			wall.append([low, row[0][0], id])
			for o in plots:
				if o[1] != id: continue
				var d = s.apart(p, ax, Vector2(q[4], q[5]), Vector2(o[0][0], o[0][1]), Vector2(o[0][2], o[0][3]), Vector2(o[0][4], o[0][5]))
				if d < 0.0: clash.append([-d * 1000.0, row[0][0] + "/" + o[2], id])
			plots.append([q, id, row[0][0]])
	# Two roads of a tile may meet but not run on side by side.
	for i in s.ways.course:
		var arms = s.ways.course[i].keys()
		for a in arms: for b in arms:
			if a >= b: continue
			var both = 0
			for p in s.ways.course[i][a][0]:
				var d = INF
				for q in s.ways.course[i][b][0]: d = minf(d, p.distance_to(q))
				if d < 0.034: both += 1
			road.beside.append([both * 26.0, "%d,%d" % [a, b], i])
	for i in s.ways.course:
		for j in s.ways.course[i]:
			var c = s.ways.course[i][j]
			for k in range(1, c[0].size()):
				var run = c[0][k].distance_to(c[0][k - 1])
				road.grade.append([absf(c[1][k] - c[1][k - 1]) * K / maxf(1e-4, run * 1000.0) * 100.0, "%d>%d" % [i, j], i])
				if c[2].any(func(b): return k >= b[0] - 1 and k <= b[1] + 1): continue
				road.under.append([absf(s.level(G.point(i, c[0][k].x, c[0][k].y), i) - c[1][k]) * K, "%d>%d" % [i, j], i])
			if s.ways.course.has(j) and s.ways.course[j].has(i):
				var v = s.ways.gate(i, j)
				road.meet.append([absf(s.level(v, i) - s.level(v, j)) * K, "%d>%d" % [i, j], i])
	var chains = links()
	# Every model on the list against the river: how far its foot reaches into the water.
	var wet = []
	for key in s.cache:
		for e in s.cache[key][1]:
			if e[0].begins_with("~") or e[0].ends_with("bridge") or not s.meshes.has(e[0]) or e[0] in AFLOAT: continue
			var v = e[1].origin.normalized()
			var id = g.w.locate(v, key)
			var inv = e[1].affine_inverse()
			var box: AABB = s.meshes[e[0]].get_aabb()
			if G.feet.get(e[0]) != null: box = AABB(Vector3(G.feet[e[0]].position.x, 0, G.feet[e[0]].position.y), Vector3(G.feet[e[0]].size.x, 0.1, G.feet[e[0]].size.y))
			for i in [id]:
				for p in s.stream(i):
					var o = inv * (p[0] * e[1].origin.length())
					var far = Vector2(maxf(0.0, absf(o.x - box.get_center().x) - box.size.x * 0.5) * e[1].basis.x.length(), maxf(0.0, absf(o.z - box.get_center().z) - box.size.z * 0.5) * e[1].basis.z.length()).length() * K
					if far < p[1] * 1000.0: wet.append([p[1] * 1000.0 - far, e[0], id])
	var show_ = func(title, list, unit = ""):
		if list.is_empty(): return
		list.sort_custom(func(a, b): return a[0] > b[0])
		print("%-26s n %5d  median %6.1f  95%% %6.1f  worst %6.1f%s  %s" % [title, list.size(), list[list.size() / 2][0], list[list.size() / 20][0], list[0][0], unit, str(list.slice(0, 4 if not env("LIST", 0) else 10).map(func(e): return "%s@%d %.0f" % [e[1], e[2], e[0]]))])
	print("homes ", homes)
	show_.call("air under a building", hang)
	show_.call("ground above a floor", bury)
	show_.call("footing on show", wall)
	show_.call("buildings overlapping", clash)
	show_.call("roads side by side", road.beside)
	show_.call("road grade", road.grade, " %")
	show_.call("road off the ground", road.under)
	show_.call("roads at a border", road.meet)
	show_.call("standing in a river", wet)
	for k in chains.seam: show_.call("seam: " + k, chains.seam[k])
	show_.call("air under a wall", chains.air)
	show_.call("wall under the ground", chains.sunk)
	show_.call("bridge end to road", chains.deck)
	var bad = 0
	for k in chains.seam: for e in chains.seam[k]: bad += int(e[0] > 1.0)
	print("CONTACT ", "FAIL " + str(bad) if bad else "PASS")

## Every wall, channel, fence and cable is made of pieces from joint to joint. The corners where two of them meet are
## taken from the transforms they are drawn with, and the distance between them is the gap a player would see.
func links():
	var s = g.scape
	var K = 1000.0 / s.width()
	var out = {"seam": {}, "air": [], "sunk": [], "deck": []}
	for key in s.cache:
		var at = {}
		var feet = []
		for e in s.cache[key][1]: if e[0] == "Plinth": feet.append(e[1])
		for e in s.cache[key][1]:
			if e.size() < 4 or not e[3].has("a"): continue
			var q = e[3]
			var arm = (Vector3.RIGHT if q.axis == 0 else Vector3.BACK) * q.long * 0.5
			for f in [[q.a, -arm], [q.b, arm]]:
				# Foot and head of the end, on the middle line of the piece.
				var pair = [e[1] * f[1], e[1] * (f[1] + Vector3.UP * 0.03)]
				if at.has(f[0]):
					if not out.seam.has(e[0]): out.seam[e[0]] = []
					out.seam[e[0]].append([maxf(at[f[0]][0].distance_to(pair[0]), at[f[0]][1].distance_to(pair[1])) * K, e[0], key])
				at[f[0]] = pair
			if e[0] == "Cables": continue
			var deep = -s.meshes[e[0]].get_aabb().position.y * q.size * 1000.0
			if e[0] == "Aqueduct": continue
			for n in 9:
				var p = e[1] * (arm * (n / 4.0 - 1.0))
				var v = p.normalized()
				var gap = (p.length() - g.R - s.level(v, s.g.w.locate(v, q.a[1]))) * K
				var foot = 0.0
				for t in feet: if (t.affine_inverse() * p * Vector3(1, 0, 1)).length() < 0.75: foot = maxf(foot, (p.length() - t.origin.length()) * K)
				out.air.append([maxf(0.0, gap - maxf(deep, foot)), e[0], key])
				out.sunk.append([maxf(0.0, -gap), e[0], key])
	for i in s.ways.course: for j in s.ways.course[i]:
		var c = s.ways.course[i][j]
		for b in c[2]: for e in [[b[0], -1], [b[1], 1]]:
			var k = e[0] + e[1]
			if k < 0 or k >= c[0].size(): continue
			# The road one step from the deck, and the ground right at its end.
			var v = s.grading.point(i, c[0][k].x, c[0][k].y)
			out.deck.append([maxf(0.0, (b[2] - s.level(v, i)) * K - 0.32 * 1000.0 * c[0][k].distance_to(c[0][e[0]])), "%d>%d" % [i, j], i])
	return out
