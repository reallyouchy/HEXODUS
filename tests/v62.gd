extends SceneTree
## The rules of 0.62: stores, escorts, pillage, holy cities, drill, pack animals, eclipses, floods and the lie of the land.
var bad = 0
func _init(): call_deferred("run")
func check(ok, what):
	if not ok:
		bad += 1
		print("ERROR: failed ", what)
func run():
	var Sim = load("res://src/simulation.gd")
	var s = Sim.new()
	s.setup(9, 0, 1, 1, {"minors": 6, "civs": [0, 3, 8, 12]})
	var p = s.p
	var w = s.world
	var T = s.Trade
	# The land: every people near a fine good, copper and iron, every city state near two fine goods.
	var fine = func(at): return w.patch(at, 3).filter(func(i): return s.Works.RES.has(w.tiles[i].res) and s.Works.RES[w.tiles[i].res][7]).size()
	for f in s.players:
		check(fine.call(f.home) >= 1, "a fine good near %s: %s" % [s.CIVS[f.civ][0], w.patch(f.home, 2).map(func(i): return [w.tiles[i].kind, w.tiles[i].bio, w.tiles[i].res])])
		check(w.patch(f.home, 6).any(func(i): return w.tiles[i].res == "Copper"), "copper near %s" % s.CIVS[f.civ][0])
	var poor = s.posts.filter(func(q): return q.type == "Envoy" and q.at >= 0 and fine.call(q.at) < 1).map(func(q): return q.label)
	check(poor.is_empty(), "city states without a fine good: %s" % [poor])
	# Eclipses: one a year, by turns.
	var A = s.Almanac
	var sky = range(1, A.YEAR * 6 + 1).filter(func(t): return A.eclipse(t, 5) != "")
	check(sky.size() == 6 and range(1, 6).all(func(k): return A.eclipse(sky[k], 5) != A.eclipse(sky[k - 1], 5) and A.year(sky[k]) == A.year(sky[k - 1]) + 1), "one eclipse a year")
	# Drill.
	var home = p.home
	s.units = s.units.filter(func(u): return u.owner != p.id)
	s.spawn(p.id, "Spearman" if "Spearman" in s.UNITS else s.UNITS.keys().filter(func(k): return s.UNITS[k][2] > 0 and k not in s.CIVIL and k != "Scout" and s.UNITS[k][7] == "Land")[0], home)
	var kind = s.units.back().kind
	var a = s.units.back()
	s.spawn(p.id, kind, home)
	var b = s.units.back()
	check(not s.Siege.fits_with(s, a, b), "no divisions in the stone age")
	p.tech.append("Hierarchy")
	check(s.Siege.fits_with(s, a, b), "divisions with Hierarchy: %s %s" % [a, b])
	check("Unit divisions" in s.lore.unlocks(s, "Hierarchy"), "the tree says so")
	s.units.erase(b)
	# Stores.
	check(s.larder(a) == 1, "one turn of stores")
	p.tech.append_array(["Pottery", "Wheel", "Trade", "Agriculture", "Currency", "Seafaring"])
	check(s.larder(a) == 3, "three with pots and carts")
	# Towns, a merchant and its guard.
	if s.towns(p.id).is_empty():
		s.spawn(p.id, "Settler", home)
		print(s.found(s.units.back()))
	var c = s.towns(p.id)[0] if s.towns(p.id) else null
	check(c != null, "a town")
	if c == null:
		quit(1)
		return
	var far = w.patch(home, 6).filter(func(i): return not w.tiles[i].water and w.tiles[i].kind == "Plains" and w.near(i, home) > 4.0 and w.tiles[i].owner < 0 and s.lane_path(c, {"at": i}, 9).size() > 3)
	check(far.size() > 0, "a place to go")
	var c2 = c.duplicate(true)
	c2.at = far[0]
	c2.name = "Far"
	c2.erase("land")
	s.cities.append(c2)
	s.claim_land()
	p.seen[far[0]] = true
	s.spawn(p.id, "Merchant", home)
	var m = s.units.back()
	m.at = home
	var why = T.establish(s, m, far[0])
	check(why == "", "a route: " + why)
	var path = m.trade.path
	check(absf(T.effort(s, p, path) - T.effort(s, p, s.lane_path(c, c2, T.reach(s, p)))) < 0.01, "the quickest way")
	# No other way tried by hand is quicker: every single step aside costs as much or more.
	for k in range(1, path.size() - 1):
		for i in w.tiles[path[k - 1]].adj:
			if i == path[k] or i not in w.tiles[path[k + 1]].adj or w.tiles[i].kind in ["Mountains", "Volcano"] or w.tiles[i].water or w.barred(i): continue
			check(T.toil(s, p, path[k - 1], i) + T.toil(s, p, i, path[k + 1]) >= T.toil(s, p, path[k - 1], path[k]) + T.toil(s, p, path[k], path[k + 1]) - 0.01, "a detour is quicker")
	a.at = home
	check(T.escort(s, a) == "" and T.ward(s, a) == m, "an escort")
	m.mp = 3
	T.advance(s, m)
	check(m.at != home and m.trail.size() > 1 and w.near(a.at, m.at) < 1.5, "they go together")
	# A road draws the lane to it.
	for i in path: w.tiles[i].road = "Road"
	s.lanes_due()
	check(T.effort(s, p, s.lane_path(c, c2, 9)) <= T.effort(s, p, path) + 0.01, "roads are quicker")
	# No guard sets foot in foreign country.
	var t = w.tiles[m.trade.leg[mini(m.trade.step + 1, m.trade.leg.size() - 1)]]
	var was = t.owner
	t.owner = 1
	check(not T.may_guard(s, a, m.trade.leg[mini(m.trade.step + 1, m.trade.leg.size() - 1)]), "borders stop a guard")
	t.owner = was
	# Camels and llamas.
	for k in ["Camels", "Llamas"]: check(s.Works.RES[k][7], k + " are a fine good")
	var spot = s.territory(c).filter(func(i): return i != c.at and not w.tiles[i].water)[0]
	var kept = w.tiles[c.at].duplicate(true)
	w.tiles[c.at].res = "Camels"
	p.tech.append_array(["Animal Husbandry", "Domestication"])
	for i in s.territory(c).slice(0, 4): if not w.tiles[i].water: w.tiles[i].bio = "Desert"
	s.shifts.clear()
	s.work_cache.clear()
	check(T.pack(s, c).get("Camels", 0) > 0, "camels carry over the desert: %s %s" % [s.luxuries(c), T.pack(s, c)])
	# Pillage: works once, a building once, and no more until it is mended.
	var foe = s.players[1]
	p.war.append(1)
	foe.war.append(0)
	var land = w.tiles[spot]
	land.owner = 1
	land.improvement = "Farm"
	for k in ["building", "road", "cable", "pipe", "wonder"]: land.erase(k)
	a.at = spot
	a.mp = 2
	check(s.pillage(a) == "", "a farm burns")
	a.mp = 2
	check(s.pillage_check(a) != "", "and does not burn twice: " + s.pillage_check(a))
	# No trade with an enemy.
	check(s.Parley.check(s, p, foe, {"give": {"goods": {"Gold": 1}, "tech": []}, "take": {"goods": {}, "tech": []}, "pacts": []}) != "", "no bargains in war")
	check(T.closed(s, 0, 1) != "", "no routes in war")
	# Holy cities.
	var prophet = s.PEOPLE.keys().filter(func(k): return s.PEOPLE[k][0] == "Prophet")
	var other = c.duplicate(true)
	other.owner = 1
	other.name = "Abroad"
	other.at = w.patch(home, 9).filter(func(i): return not w.tiles[i].water and w.near(i, home) > 6.5)[0]
	other.faith = {}
	s.cities.append(other)
	var preach = func(k, at):
		p.people.append(k)
		s.spawn(p.id, "Great person", at)
		var u = s.units.back()
		u.person = k
		u.at = at
		u.mp = 2
		return u
	var one = preach.call(prophet[0], other.at)
	check(s.person_ready(one) == "", "it can preach abroad: " + s.person_ready(one))
	check(s.use_person(prophet[0]) == "" and other.get("holy", -1) == 0 and p.faith != "", "the first makes any city holy")
	p.age = 7
	c.faith = {0: c.pop}
	var two = preach.call(prophet[1], c.at)
	var said = s.use_person(prophet[1])
	check(said == "" and c.get("holy", -1) == 0 and s.holy_cities(0).size() == 2, "the second a city of the faithful: " + said)
	check(s.holy_city(0) == c, "one's own comes first")
	print("PASS • 0.62 rules" if bad == 0 else "FAILED %d" % bad)
	quit(int(bad > 0))
