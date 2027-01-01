extends SceneTree
## Warships over the ground: coming down, what fires on them, what they do there, the shield that keeps them out, the way up.
var bad = []
func want(ok, what): if not ok: bad.append(what)
func _initialize():
	var sim = load("res://src/simulation.gd").new()
	sim.setup(78, 0, 2, 1, {})
	var D = sim.Descent
	var R = sim.Realms
	var p = sim.p
	var foe = sim.players[1]
	for f in [p, foe]:
		f.tech = sim.lore.order.duplicate()
		f.projects.append_array(["Satellite", "Moon landing", "Orbital station"])
		R.state(f)
	sim.Armada.wage(sim, p, foe, "a test")
	var home = sim.system.bodies[2].name
	for i in sim.world.tiles.size(): p.seen[i] = true
	var raise = func(k):
		R.raise(sim, p, {"kind": k, "place": home, "scale": "planetary"})
		return p.realm.fleet.back()
	var ground = -1
	for i in sim.world.tiles.size():
		var t = sim.world.tiles[i]
		if not t.water and t.adj.all(func(j): return not sim.world.tiles[j].water and sim.units.all(func(u): return u.at != j)) and sim.cities.all(func(c): return sim.world.near(c.at, i) > 4.0): ground = i; break
	want(ground >= 0, "ground")
	var put = func(k, at):
		sim.uid += 1
		sim.units.append({"owner": foe.id, "kind": k, "at": at, "hp": 100, "mp": 3, "xp": 0, "rank": 0, "uid": sim.uid, "supply": 9, "morale": 70.0, "job": ""})
		return sim.units.back()
	var s = raise.call("Star cruiser")
	want(D.check(sim, p, s, ground) == "", "may come down: " + D.check(sim, p, s, ground))
	var got = D.drop(sim, p, s, ground)
	want(got.why == "" and got.fire.is_empty() and s.unit.hp == 100 and s.unit in sim.units, "quiet landing")
	var adj = sim.world.tiles[ground].adj
	var a = put.call("Mech infantry" if sim.UNITS.has("Mech infantry") else "Riflemen", adj[0])
	var b = put.call(a.kind, adj[1] if sim.world.near(adj[0], adj[1]) < 1.45 else adj[5 % adj.size()])
	var why = sim.attack(s.unit, a, false)
	want(why == "" and a.hp < 60, "hits hard %s %d" % [why, a.hp])
	want(b.hp < 100, "blast reaches the next one")
	# A company that can shoot back, and one of the space ages.
	var marine = put.call("Star marines", adj[2])
	sim.active = 1
	var was = s.unit.hp
	why = sim.attack(marine, s.unit, false)
	want(why == "" and s.unit.hp < was - 10, "marines hurt it %s %d" % [why, s.unit.hp])
	sim.active = 0
	# Air defense fires on whoever comes, once a turn, and pays for it.
	foe.stock.Steel = 5
	for c in sim.towns(1): c.stock.Steel = 5
	var gun = put.call("Mobile air defense", adj[3])
	want(D.warning(sim, p, s.unit, ground) != "", "warning")
	was = s.unit.hp
	D.watch(sim, p)
	want(s.unit.hp < was, "watch")
	was = s.unit.hp
	D.watch(sim, p)
	want(s.unit.hp == was, "one round a turn")
	sim.turn += 1
	s.unit.hp = 100
	s.unit.mp = 1
	why = R.orbit(sim, p, s.unit)
	want(why == "" and s.unit.hp < 100 and p.realm.fleet.any(func(x): return x.unit == s.unit), "leaves under fire %s %d" % [why, s.unit.hp])
	# The shield.
	var c = sim.towns(1)[0] if sim.towns(1) else null
	if c:
		foe.realm.built[home] = [sim.Tempests.SHIELDS.planetary]
		var e = R.grid(sim, foe)
		var near = sim.world.tiles[c.at].adj.filter(func(j): return sim.units.all(func(u): return u.at != j))[0]
		var w = D.check(sim, p, p.realm.fleet.back(), near)
		p.realm.fleet.back().erase("spent")
		print("grid ", e, "  ", w)
		if e[0] >= e[1]: want(w.begins_with("The shield"), "shield " + w)
	# Towns on another world.
	var rust = sim.system.bodies[3].name
	sim.worlds(foe)[rust] = {"habitats": [40, 41]}
	want(D.below(sim, p, rust) == foe, "towns below")
	R.raise(sim, p, {"kind": "Star cruiser", "place": rust, "scale": "planetary"})
	var r = p.realm.fleet.back()
	var before = sim.Armada.town_guard(sim, foe, "planetary", rust)
	var o = D.raid(sim, p, r)
	want(o.why == "" and r.unit.hp < 100 and (sim.Armada.town_guard(sim, foe, "planetary", rust) < before or "fallen" in o.words), "raid " + str(o))
	want(D.raid_check(sim, p, r) != "", "one raid a turn")
	# A rival does the same of its own accord, and comes up again when it is hurt.
	foe.war = [p.id]
	p.war = [foe.id]
	sim.units = sim.units.filter(func(u): return u.owner != p.id or u.kind in sim.CIVIL)
	sim.Realms.state(foe).fleet.clear()
	sim.Realms.raise(sim, foe, {"kind": "Star cruiser", "place": sim.system.bodies[2].name, "scale": "planetary"})
	for i_ in sim.world.tiles.size(): foe.seen[i_] = true
	p.realm.guard = false
	for k_ in p.realm.built.keys(): p.realm.built[k_] = []
	if sim.towns(p.id).is_empty():
		var open_ = range(sim.world.tiles.size()).filter(func(i): return not sim.world.tiles[i].water and sim.world.tiles[i].kind == "Plains" and sim.cities.all(func(c): return sim.world.near(c.at, i) > 4.0) and sim.posts.all(func(q): return q.at < 0 or sim.world.near(q.at, i) > 4.0))[3]
		sim.uid += 1
		sim.units.append({"owner": p.id, "kind": "Settler", "at": open_, "hp": 100, "mp": 2, "xp": 0, "rank": 0, "uid": sim.uid, "supply": 9, "morale": 70.0, "job": ""})
		print("FOUND ", sim.found(sim.units.back()))
	sim.units = sim.units.filter(func(u): return not D.ship(sim, u))
	for c_ in sim.towns(p.id): print("TOWN ", c_.name, " ", sim.world.tiles[c_.at].adj.map(func(i): return D.check(sim, foe, foe.realm.fleet.back(), i) + "/" + str(D.harm(D.fire(sim, foe, foe.realm.fleet.back().unit, i)))))
	var went = D.think(sim, foe, foe.realm.fleet.back())
	want(went and sim.troops(foe.id).any(func(u): return D.ship(sim, u)), "a rival comes down beside a city")
	print("OK descent" if bad.is_empty() else "ERROR " + str(bad))
	quit(int(bad.size() > 0))
