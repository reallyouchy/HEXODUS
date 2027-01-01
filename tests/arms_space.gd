extends SceneTree
## The classes of craft: every space age has its own light, heavy, scout, siege, hired and ballistic arms, each fights as its
## class says, and every craft, work and alien town has a model and a sign of its own.
var bad = []
func want(ok, what):
	if not ok: bad.append(what)
func _initialize():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	sim.setup(78, 0, 2, 1, {})
	var A = sim.Armada
	var R = sim.Realms
	var p = sim.p
	var foe = sim.players[1]
	p.tech = sim.lore.order.duplicate()
	p.projects.append_array(["Satellite", "Moon landing", "Orbital station"])
	R.state(p)
	R.state(foe)
	A.wage(sim, p, foe, "a test")
	var hub = sim.system.bodies[2].name
	var at = {"planetary": hub, "stellar": sim.galaxy.systems[sim.galaxy.home].name, "galactic": "Home galaxy"}
	var raise = func(f, k, map):
		R.raise(sim, f, {"kind": k, "place": at[map], "scale": map})
		return f.realm.fleet.back()
	var clear = func():
		p.realm.fleet.clear()
		foe.realm.fleet.clear()
	for map in A.ORDER:
		var kinds = A.roster(sim, p, map)
		var by = {}
		for k in kinds: by[A.role(k)] = by.get(A.role(k), []) + [k]
		for c in ["Light", "Medium", "Heavy", "Siege", "Raider", "Ballistic"]: want(by.has(c), map + " has no " + c)
		if bad: break
		# A medium craft strikes and takes nothing back; a heavy one bleeds for it.
		for c in ["Medium", "Heavy", "Ballistic"]:
			clear.call()
			var mine = raise.call(p, by[c][0], map)
			var theirs = raise.call(foe, by.Heavy[0], map)
			theirs.unit.rank = 5
			want(A.odds(sim, p, mine, at[map]) != "", c + " odds")
			var why = A.strike(sim, p, mine, at[map])
			want(why == "", "%s %s strikes: %s" % [map, c, why])
			want(theirs.unit.hp < 100, "%s %s does harm" % [map, c])
			if c == "Heavy": want(mine.unit.hp < 100 or theirs.unit.hp <= 0, map + " heavy bleeds")
			else: want(mine.unit.hp == 100, "%s %s takes harm" % [map, c])
			want((mine in p.realm.fleet) == (c != "Ballistic"), "%s %s spent" % [map, c])
		want(by.Siege.any(func(k): return A.gun(sim, raise.call(p, k, map)) > 0.0), map + " siege reaches no other place")
		# A hired ship costs gold, draws pay every turn and leaves without it.
		clear.call()
		var hired = by.Raider.filter(func(k): return A.HIRE.has(k))[0]
		want(R.bill(sim, hired) == {"Gold": A.HIRE[hired][0]}, hired + " price")
		raise.call(p, hired, map)
		p.stock.Gold = 5000
		R.turn(sim, p)
		want(p.realm.fleet.any(func(s): return s.unit.kind == hired), hired + " stays while paid")
		p.stock.Gold = 0
		R.turn(sim, p)
		want(not p.realm.fleet.any(func(s): return s.unit.kind == hired), hired + " leaves unpaid")
	clear.call()
	# Everything has a sign and a model of its own.
	var W = load("res://src/hullwork.gd")
	for k in A.CRAFT.keys() + A.AGES.keys():
		want(sim.Emblems.ICONS.has(k), k + " icon")
		want(W.book(k) != null, k + " model")
	for map in A.ORDER:
		var icons = {}
		for k in A.CRAFT.keys() + A.AGES.keys():
			if A.age(sim, k) != map or A.role(k) == "": continue
			var i = sim.Emblems.ICONS.get(k)
			want(not icons.has(i), "%s and %s share an icon" % [k, icons.get(i)])
			icons[i] = k
	var bases = {}
	for k in load("res://src/xeno.gd").HOMES: bases[k] = true
	for b in bases:
		for k in ["Town %s 0" % b, "Town %s 2" % b, "Port " + b, "Seat " + b]: want(W.book(k) != null, k + " model")
	for j in 4: want(W.book("Den %d" % j) != null, "den %d" % j)
	for b in bad: print("FAIL ", b)
	print("OK arms_space" if bad.is_empty() else "FAILED %d" % bad.size())
	quit(1 if bad else 0)
