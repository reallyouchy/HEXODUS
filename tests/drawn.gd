extends SceneTree
## A map and a scenario painted by hand play as they were drawn: rivers, coasts, biomes, wonders, borders, sight and works.
const Sim = preload("res://src/simulation.gd")
var bad = 0
func fail(words):
	bad += 1
	print("ERROR ", words)
func same(what, a, b): if a != b: fail("%s: %s and not %s" % [what, str(a).left(200), str(b).left(200)])
func _init(): run.call_deferred()
func run():
	var sim = Sim.new()
	var P = Sim.Planet.Paint
	var w = Sim.Planet.new()
	P.blank(w, {"freq": 16})
	# One continent, with a river down its middle and hills to the west.
	var mid = w.nearest(w.from_latlon(20, 10))
	var land = w.patch(mid, 7)
	for i in land: P.set_kind(w, i, "Plains")
	for i in land: for a in w.tiles[i].adj: if w.tiles[a].kind == "Deep ocean": P.set_kind(w, a, "Shallow ocean")
	var course = [mid]
	while not w.tiles[course[-1]].water:
		var next = w.tiles[course[-1]].adj.filter(func(a): return w.near(mid, a) > w.near(mid, course[-1]))[0]
		P.flow(w, course[-1], next)
		course.append(next)
	course.pop_back()
	P.widen(w, mid)
	same("great river", P.streams(w).ships.size(), course.size())
	# A small stream beside it, one tile of which would be too short for ships.
	var side = w.tiles[course[3]].adj.filter(func(a): return w.tiles[a].river < 0 and not w.tiles[a].water)[0]
	P.flow(w, side, course[3])
	w.tiles[side].wide = true
	if P.streams(w).ships.has(side): fail("a great river of one tile")
	w.tiles[side].erase("wide")
	var shore = land.filter(func(i): return P.by_sea(w, i) and w.tiles[i].river < 0)
	for n in shore.size(): if n < shore.size() / 2: P.set_shore(w, shore[n], "c")
	P.settle(w)
	# A rock in the sea has no cliffs, and an island never loses its last beach.
	var bare = Sim.Planet.new()
	P.blank(bare, {"freq": 16})
	for i in [40] + bare.tiles[40].adj + [900]: P.set_kind(bare, i, "Plains")
	for i in bare.tiles.size(): P.set_shore(bare, i, "c")
	P.settle(bare)
	same("beaches left", range(bare.tiles.size()).filter(func(i): return bare.tiles[i].get("shore", "") == "b").size(), 2)
	var free = land.filter(func(i): return w.near(mid, i) in [3.0, 4.0] or w.near(mid, i) > 2.5 and w.near(mid, i) < 5.5).filter(func(i): return w.tiles[i].river < 0 and i != side and not w.tiles[i].adj.any(func(a): return a in course or a == side))
	P.set_kind(w, free[0], "Hills")
	P.set_bio(w, free[0], "Desert")
	P.set_kind(w, free[1], "Mountains")
	P.set_bio(w, free[1], "Jungle")
	same("biome on hills", [w.tiles[free[0]].kind, w.tiles[free[0]].bio], ["Hills", "Desert"])
	var sea = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Deep ocean")[5]
	P.set_bio(w, sea, "Forest")
	same("biome on water", [w.tiles[sea].kind, w.tiles[sea].bio], ["Plains", "Forest"])
	var rock = free.filter(func(i): return w.near(i, free[0]) > 3.0 and w.near(i, free[1]) > 3.0)[0]
	var area = P.marvel_ground(w, rock, "Uluru")
	if area is String: fail(area)
	else: P.set_marvel(w, rock, "Uluru", area)
	var map = JSON.parse_string(JSON.stringify(P.read(w, {"freq": 16})))
	if not P.sound(map): fail("the map is not sound")
	# Two peoples and a city state upon it.
	var ll = func(i): return w.latlon(w.tiles[i].p)
	var dry = land.filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].river < 0 and not w.tiles[i].has("marvel") and i not in shore)
	var a = dry[0]
	var b = dry.filter(func(i): return w.near(a, i) > 5.0)[0]
	var c = dry.filter(func(i): return w.near(a, i) > 3.5 and w.near(b, i) > 3.5)[0]
	var mine = dry.filter(func(i): return w.near(a, i) < 2.8 and w.near(c, i) > 1.5)
	var field = mine.filter(func(i): return i != a)[0]
	var theirs = w.patch(b, 1) + [a]
	var seen = w.patch(a, 4)
	var s = {"format": 1, "name": "Drawn", "you": "x", "start": {"year": 1000, "month": 1}, "step": 12, "map": {"paint": map}, "camps": [], "absent": ["Homer", "The Iliad"], "hidden": [{"name": "Rosetta Stone", "at": ll.call(field), "first": true}, {"name": "Nebra sky disc", "at": ll.call(mine[-1])}],
		"events": [{"id": "guest", "when": [{"kind": "treasure", "item": "Rosetta Stone", "who": "x"}], "then": [{"kind": "great", "person": "Sappho", "who": "x"}]}], "goals": [{"id": "g", "kind": "gold", "amount": 99999}],
		"peoples": {"x": {"look": "Augustus", "age": 5, "capital": "One", "cities": [{"name": "One", "at": ll.call(a), "pop": 6, "bare": true, "built": ["Pyramids", "Library"], "sites": {"Pyramids": field}, "hp": 60, "faiths": {"y": 50}, "treasures": ["Ode to Joy"]}], "units": [{"unit": "Great person", "person": "Sun Tzu", "at": "One"}], "treasures": ["Mona Lisa"], "deeds": {"Herodotus": 2}, "ground": P.runs(mine), "sight": P.runs(seen)},
			"y": {"look": "Cleopatra", "age": 5, "cities": [{"name": "Two", "at": ll.call(b), "pop": 4}], "ground": P.runs(theirs)}},
		"states": [{"look": "Tyre", "name": "Tyre", "at": ll.call(c), "pop": 9, "built": ["Bank"], "ground": P.runs(w.patch(c, 1)), "overlord": "x"}],
		"works": {"Farm": P.runs([mine[-1]]), "Road": P.runs(mine)}}
	s = JSON.parse_string(JSON.stringify(s))
	for f in sim.Scenario.faults(s, sim): fail(f)
	sim.callv("setup", sim.Scenario.terms(s, "story", sim))
	var T = sim.world.tiles
	for i in course: if not T[i].get("navigable", false): fail("tile %d carries no ships" % i)
	if T[side].get("navigable", false): fail("the brook carries ships")
	same("natural wonder", T[rock].get("natural", ""), "Uluru")
	same("hills", [T[free[0]].kind, T[free[0]].bio], ["Hills", "Desert"])
	same("mountain", [T[free[1]].kind, T[free[1]].bio], ["Mountains", "Jungle"])
	for n in shore.size(): for q in T[shore[n]].adj: if T[q].water and T[shore[n]].bio not in sim.Planet.WETLANDS and T[q].kind != "Lake": same("coast %d" % n, sim.world.edge_cliff(shore[n], q), n < shore.size() / 2)
	var one = sim.Scenario.town(sim, "One")
	same("first city", one.at, a)
	var got = one.land.duplicate()
	got.sort()
	var want = mine.duplicate()
	want.sort()
	same("land", got, want)
	same("owner of the city", T[a].owner, 0)
	for i in mine: same("owner of %d" % i, T[i].owner, 0)
	same("second city", T[b].owner, 1)
	same("wonder", T[field].get("wonder", ""), "Pyramids")
	same("buildings", one.built, ["Pyramids", "Library", "Palace"])
	same("health", one.hp, 60)
	same("faith", one.faith, {1: 3})
	same("farm", T[mine[-1]].improvement, "Farm")
	same("road", T[mine[-1]].get("road", ""), "Road")
	var q = sim.posts[0]
	same("city state", [q.at, q.city.pop, "Bank" in q.city.built, q.overlord], [c, 9, true, 0])
	same("camps", sim.posts.size(), 1)
	# Sight: what was painted and what stands in view, no more, and it grows as people walk.
	var far = sim.world.tiles.size()
	if sim.p.seen.size() > seen.size() + 60 or sim.p.seen.size() < seen.size(): fail("%d tiles seen of %d, %d painted" % [sim.p.seen.size(), far, seen.size()])
	var before = sim.p.seen.size()
	var u = sim.spawn(0, "Scout", b)
	sim.see_unit(sim.p, u)
	if sim.p.seen.size() <= before: fail("sight does not grow")
	# And all of it is still so once saved and opened.
	var copy = Sim.new()
	copy.from_bytes(sim.to_bytes())
	for n in shore.size(): for x in T[shore[n]].adj: if T[x].water: same("coast after a save", copy.world.edge_cliff(shore[n], x), sim.world.edge_cliff(shore[n], x))
	# Great people and pieces: given, hidden, left out, and brought by an event.
	same("in the palace", one.works, ["Ode to Joy"])
	same("in store", sim.p.works, ["Mona Lisa"])
	same("great person", [sim.p.people, sim.units.filter(func(x): return x.get("person", "") == "Sun Tzu").size()], [["Sun Tzu"], 1])
	same("deeds", sim.p.deeds["Herodotus"].count(true), 2)
	same("left out", [sim.legends["Homer"], "Homer" in sim.Greats.watching(sim, sim.p)], [-1, false])
	same("in the ground", sim.Strata.top(sim, mine[-1]).get("item", ""), "Nebra sky disc")
	sim.Strata.dig(sim, sim.p, mine[-1])
	same("dug up", sim.legends["Nebra sky disc"], 0)
	u.at = field
	sim.see_unit(sim.p, u)
	same("found", sim.legends["Rosetta Stone"], 0)
	for n in 2: sim.next_turn()
	same("the guest", "Sappho" in sim.p.people, true)
	same("still their land", T[a].owner, 0)
	print("OK drawn" if bad == 0 else "ERROR %d faults" % bad)
	quit(int(bad > 0))
