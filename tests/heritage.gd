extends SceneTree
## Natural wonders of the real Earth stand on their hand-picked ground at every size, rivers run through the ones that
## need them, conflicts are left out and reported, and every people in the game can share one world.
const Sim = preload("res://src/simulation.gd")
const Planet = Sim.Planet
const Heritage = Planet.Heritage
const SIZES = {1212: {"freq": 11}, 2562: {"depth": 4}, 5762: {"freq": 24}, 10242: {"depth": 5}}
var bad = 0
func check(ok, what):
	if ok: return
	bad += 1
	printerr("ERROR: ", what)
func _init():
	for n in SIZES: tables(n)
	for n in SIZES: earth(n)
	for s in [7, 78]: generated(s)
	for n in SIZES: crowd(n)
	print("heritage: %d wonders on %d Earths, %d peoples together, %d faults" % [Planet.NATURALS.size(), SIZES.size(), Sim.RULERS.size(), bad])
	quit(1 if bad else 0)

## No tile is given out twice, and each wonder has as many tiles as it should.
func tables(n):
	var used = {}
	# The auroras are not in the table: they hang over whatever polar ground there is.
	check(Heritage.SITES[n].size() == Planet.NATURALS.size() - 1 and Heritage.ORDER.size() == Planet.NATURALS.size() - 1, "table size %d" % n)
	check(Heritage.HOMES[n].size() == Sim.RULERS.size(), "homes %d" % n)
	for k in Heritage.SITES[n]:
		# Long wonders are shorter where each tile covers more of the Earth. The new ones keep their shape at any size.
		var size = Heritage.SITES[n][k].size()
		check(size == Planet.NATURALS[k][0] or (k < 24 or k == 30) and size > 0 and size < Planet.NATURALS[k][0], "tiles of %s at %d" % [Planet.NATURALS[k][1], n])
		for id in Heritage.SITES[n][k]:
			check(not used.has(id), "%s shares tile %d at %d" % [Planet.NATURALS[k][1], id, n])
			used[id] = k
	# A people whose home is a wonder's ground keeps it, and the wonder is reported.
	for k in Heritage.SITES[n]:
		for civ in Sim.RULERS.size():
			if Heritage.HOMES[n][civ] in Heritage.SITES[n][k]:
				var found = Heritage.survey(n, range(Planet.NATURALS.size()), [civ])
				check(civ in found.lost.get(k, []) and k not in found.cells.values(), "conflict %s at %d" % [Planet.NATURALS[k][1], n])
	check(Heritage.survey(n, range(Planet.NATURALS.size()), []).lost.is_empty(), "wonders in each other's way at %d" % n)

func earth(n):
	var w = Planet.new()
	w.generate(7, SIZES[n].merged({"type": "terra"}))
	for k in Heritage.SITES[n]:
		for id in Heritage.SITES[n][k]:
			check(w.tiles[id].get("natural_id", -1) == k, "%s missing from tile %d at %d" % [Planet.NATURALS[k][1], id, n])
	rivers(w, "Earth %d" % n)

func generated(s):
	var w = Planet.new()
	w.generate(s, {"depth": 4})
	rivers(w, "world %d" % s)
	print("world ", s, " holds ", w.naturals.size(), " wonders")

## Water runs in at one end and out at the other, always downhill, and never through the dry ones.
func rivers(w, where):
	for i in w.tiles.size():
		var t = w.tiles[i]
		var k = t.get("natural_id", -1)
		# The Okavango always comes in from the country above, and always ends there.
		if k == 51 and t.wonder_center == i: check(w.feeder(i) >= 0 and t.river < 0, "the Okavango does not end in its delta on %s" % where)
		# No river may touch a wonder but the one it is made of, and that one enters at the head.
		if t.river >= 0 and w.tiles[t.river].get("natural_id", 0) > 0 and w.tiles[t.river].wonder_center != t.get("wonder_center", -1):
			check(w.tiles[t.river].natural_id in w.RIVERINE + [51] and w.tiles[t.river].wonder_center == t.river, "a river runs into %s on %s" % [w.tiles[t.river].natural, where])
		if k in w.FALLS and t.wonder_center == i and t.river >= 0:
			var drop = w.lift(w.channel_floor(t)) - w.lift(w.channel_floor(w.tiles[t.river]))
			check(drop > (0.17 if k == 24 else 0.11), "%s is only %.3f high on %s" % [Planet.NATURALS[k][1], drop, where])
		if k not in w.RIVERINE: continue
		check(t.river >= 0, "%s is dry at %d on %s" % [Planet.NATURALS[k][1], i, where])
		if t.get("wonder_center", i) == i and not t.has("inlet"):
			# A river runs in at the head, from at least two tiles farther up, and out again at the foot.
			var up = w.river_stem(i)
			check(up >= 0, "no river runs into %s on %s" % [Planet.NATURALS[k][1], where])
			check(up < 0 or w.river_stem(up) >= 0 or w.tiles[up].adj.any(func(a): return w.tiles[a].kind in ["Mountains", "Volcano", "Lake"]), "only a stub feeds %s on %s" % [Planet.NATURALS[k][1], where])
		if t.river < 0: continue
		check(t.river in t.adj, "%s's river leaps on %s" % [Planet.NATURALS[k][1], where])
		var steps = 0
		var at = i
		while at >= 0 and not w.tiles[at].water and steps < 200:
			at = w.tiles[at].river
			steps += 1
		check(at >= 0 and w.tiles[at].water, "%s's river reaches no sea on %s" % [Planet.NATURALS[k][1], where])

func crowd(n):
	var all = range(Sim.RULERS.size())
	var sim = Sim.new()
	sim.setup(7, 0, 1, 1, {"civs": all, "map": SIZES[n].merged({"type": "terra", "tsl": true}), "minors": 8})
	var seen = {}
	for id in sim.world.starts:
		check(not seen.has(id) and not sim.world.tiles[id].water and not sim.world.barred(id), "start %d at %d" % [id, n])
		seen[id] = true
	var lost = Heritage.survey(n, range(Planet.NATURALS.size()), all).lost
	for k in lost: check(sim.world.naturals.all(func(i): return sim.world.tiles[i].natural_id != k), "%s was not left out at %d" % [Planet.NATURALS[k][1], n])
	check(sim.players.all(func(f): return f.opinion.size() >= sim.players.size() + sim.posts.size()), "opinions at %d" % n)
	if n > 1212: return
	for r in 2: sim.next_turn()
	check(sim.players.size() == all.size(), "peoples lost")
