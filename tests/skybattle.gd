extends SceneTree
## Every kind of target beyond the planet can be told to the battle scene, before and after a strike, whoever strikes.
var bad = []
func want(ok, what): if not ok: bad.append(what)
func _initialize():
	var sim = load("res://src/simulation.gd").new()
	sim.setup(78, 0, 2, 1, {})
	var A = sim.Armada
	var R = sim.Realms
	var B = A.Skybattle
	var p = sim.p
	var foe = sim.players[1]
	for f in [p, foe]:
		f.tech = sim.lore.order.duplicate()
		f.projects.append_array(["Satellite", "Moon landing", "Orbital station"])
		R.state(f)
	A.wage(sim, p, foe, "a test")
	sim.humans = 1
	var at = {"planetary": sim.system.bodies[3].name, "stellar": sim.galaxy.systems[1].name, "galactic": sim.cosmos.galaxies[3].name}
	for map in A.ORDER:
		var kinds = A.roster(sim, p, map)
		var heavy = kinds.filter(func(k): return A.role(k) == "Heavy")[0]
		var raise = func(f):
			R.raise(sim, f, {"kind": heavy, "place": at[map], "scale": map})
			return f.realm.fleet.back()
		var mine = raise.call(p)
		var theirs = raise.call(foe)
		theirs.unit.hp = 20
		var row = B.brief(sim, p, mine, at[map])
		want(row != null and row.theirs.has("unit"), map + " fleet told")
		want(A.strike(sim, p, mine, at[map]) == "", map + " strike")
		B.close(sim, p, row)
		want(row.theirs.now == 0 and row.words != "", map + " outcome " + str(row.words))
		# Works, then the people of the place.
		foe.realm.built[at[map]] = [R.STRUCTURES.keys().filter(func(k): return R.STRUCTURES[k][0] == map)[0]]
		mine.erase("spent")
		mine.unit.hp = 100
		row = B.brief(sim, p, mine, at[map])
		want(row != null and row.theirs.get("town", false), map + " works told")
		A.strike(sim, p, mine, at[map])
		B.close(sim, p, row)
		want(row.theirs.now == 0, map + " works fall")
		match map:
			"planetary": foe.space.sites[at[map]] = "colony"
			"stellar": foe.stars.colonies[at[map]] = 1
			_: A.galaxies(foe)[at[map]] = 1
		mine.erase("spent")
		row = B.brief(sim, p, mine, at[map])
		if row:
			A.strike(sim, p, mine, at[map])
			B.close(sim, p, row)
			want(row.theirs.now < 100, map + " siege " + str(row.theirs.now))
		else: want(false, map + " town told")
		# The computer strikes a person.
		var hunter = raise.call(foe)
		sim.sky_fights.clear()
		want(A.strike(sim, foe, hunter, at[map]) == "", map + " is attacked")
		want(sim.sky_fights.size() == 1 and sim.sky_fights[0][1].ours.unit == mine.unit, map + " attack told")
	# The peoples out there.
	for n in sim.Starfolk.all(sim):
		var e = sim.Starfolk.row(sim, n)
		R.raise(sim, p, {"kind": "Star cruiser", "place": e.seat, "scale": e.scale})
		var s = p.realm.fleet.back()
		if e.scale != "stellar": continue
		sim.Starfolk.contact(sim, p, n)
		sim.Starfolk.wage(sim, p, n)
		var row = B.brief(sim, p, s, e.seat)
		want(row != null, "row for " + n)
		if row and A.strike(sim, p, s, e.seat) == "": B.close(sim, p, row)
		if e.fleet and sim.Starfolk.live(sim, n): sim.Starfolk.assail(sim, n, e, e.fleet[0], p)
	print("OK skybattle" if bad.is_empty() else "ERROR " + str(bad))
	quit(int(bad.size() > 0))
