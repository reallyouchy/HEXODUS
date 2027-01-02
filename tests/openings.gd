extends SceneTree
## The opening and the pace of 0.65: hunter-gatherers fight and can be lost, nobody outruns their time by much, and the
## home world alone no longer wins a game.
var bad = 0
func _init(): call_deferred("run")
func check(ok, what):
	if not ok:
		bad += 1
		print("ERROR: failed ", what)
func game(limit = 480, pace = 1):
	var s = load("res://src/simulation.gd").new()
	s.setup(9, 0, 1, pace, {"minors": 2, "civs": [0, 3], "turn_limit": limit})
	return s
func run():
	var s = game()
	# A last band can fall, and a camp that breaks up leaves nobody behind.
	var u = s.troops(0).filter(s.Bands.founder)[0]
	u.hp = 1
	var spot = s.world.tiles[u.at].adj.filter(func(i): return s.Wildlife.open(s, i))[0]
	s.Wildlife.maul(s, s.Wildlife.add(s, "Bear", spot), u, RandomNumberGenerator.new())
	check(u not in s.units, "a last band can fall")
	# Predators see two tiles and no farther.
	var q = game()
	var o = q.troops(0).filter(q.Bands.founder)[0]
	q.units = [o]
	q.turn = 9
	for far in [2, 4]:
		var spots = range(q.world.tiles.size()).filter(func(i): return absf(q.world.near(i, o.at) - far) < 0.35 and q.Wildlife.open(q, i))
		var nearer = 0
		for n in 12:
			q.beasts = []
			var b = q.Wildlife.add(q, "Dire wolves", spots[n % spots.size()])
			var was = q.world.near(b.at, o.at)
			q.turn += 1
			q.Wildlife.play_round(q)
			nearer += int(q.world.near(b.at, o.at) < was - 0.3)
		print("from %d tiles: nearer %d of 12" % [far, nearer])
		check(nearer >= 6 if far == 2 else nearer <= 4, "sight at %d tiles" % far)
	var e = game()
	e.p.tech.append("Fire")
	check(e.found(e.troops(0).filter(e.Bands.founder)[0]) == "", "a camp")
	e.turn += 40
	e.break_camps()
	check(e.towns(0).is_empty() and e.troops(0).map(func(v): return v.kind) == ["Hunter-gatherer"], "one band sets out from the last camp")
	# Camps can be disbanded, and nobody is lost who has somewhere to go.
	var land = range(e.world.tiles.size()).filter(func(i): return e.Wildlife.open(e, i) and not e.world.tiles[i].has("shelf") and e.world.near(i, e.troops(0)[0].at) < 12.0)
	var camp = func(owner, at, pop):
		var was = e.active
		e.active = owner
		e.p = e.players[owner]
		if "Fire" not in e.p.tech: e.p.tech.append("Fire")
		var b = e.spawn(owner, "Hunter-gatherer", at)
		var no = e.found(b)
		check(no == "", "camp: " + no)
		var c = e.city_at(at)
		c.pop = pop
		e.active = was
		e.p = e.players[was]
		return c
	e.units = e.units.filter(func(v): return v.owner > 1)
	e.beasts = []
	e.posts.filter(func(q): return q.type == "Warden").map(func(q): e.Loyalty.end(e, q))
	var one = camp.call(0, land[0], 3)
	var two = camp.call(0, land.filter(func(i): return e.world.near(i, land[0]) > 4.5)[0], 1)
	var they = camp.call(1, land.filter(func(i): return e.world.near(i, land[0]) > 4.5 and e.world.near(i, two.at) > 4.5)[0], 1)
	e.p.war = []
	check(e.disband_camp(one) == "" and two.pop == 3 and e.troops(0).is_empty(), "half of its people move to the other camp")
	check(e.short_handed("Hunter-gatherer", they) and not e.short_handed("Hunter-gatherer", two), "one resident is too few")
	check(e.disband_camp(two) == "" and e.troops(0).size() == 1 and they.pop == 2, "one band, and half of the rest go abroad")
	print(e.p.events[0])
	# Agriculture alone changes nothing. A farm makes a camp a village, and it stays one without it.
	var seat = camp.call(0, land[0], 2)
	e.p.tech.append("Agriculture")
	check(e.stage(seat) == 0, "still a camp")
	e.settle_down(e.p)
	check(e.stage(seat) == 0 and e.troops(0).map(func(v): return v.kind) == ["Hunter-gatherer"], "no village without a farm")
	var acre = e.territory(seat).filter(func(i): return i != seat.at)[0]
	e.improve(seat, "Farm", acre)
	check(e.stage(seat) == 1 and e.camp_left(seat) == -1, "a farm makes it a village")
	e.world.tiles[acre].improvement = ""
	e.settle_down(e.p)
	check(e.stage(seat) == 1, "for good")
	e.troops(0)[0].kind = "Settler"
	print(e.p.events[0])
	# A village can be set free on good grounds only.
	var s2 = e.troops(0)[0]
	s2.at = two.at
	s2.mp = 2
	check(e.found(s2) == "", "second village")
	var v2 = e.city_at(two.at)
	var free = e.towns(0).filter(func(c): return not e.is_capital(c))[0]
	free.loyalty = 90.0
	check(e.Loyalty.set_free(e, free) != "" and v2 != null, "no grounds yet")
	free.culture = {0: 1, 1: 3}
	check(e.Loyalty.set_free(e, free) == "" and e.towns(0).size() == 1 and e.posts.any(func(q): return q.type == "Free" and q.at == free.at and e.p.opinion[q.id] == 40), "a free city")
	print(e.p.events[0])
	# Hunter-gatherers: hardier, quicker, able to fight units and to walk with a merchant.
	var g = game()
	var h = g.troops(0).filter(g.Bands.founder)[0]
	check(h.hp == 150 and g.moves(0, "Hunter-gatherer") == 3, "hardier and quicker")
	var m = g.spawn(0, "Merchant", h.at)
	check(g.Siege.mate(g, h, h.at) == null and g.unit_at(h.at) == h, "one tile holds a band and a merchant")
	var next = g.world.tiles[h.at].adj.filter(func(i): return g.can_move(h, i))[0]
	var foe = g.spawn(1, "Hunter-gatherer", next)
	foe.hp = 5
	g.players[0].war = [1]
	g.players[1].war = [0]
	g.refresh_vision(g.p)
	check(g.prey(h, next) == foe and g.step(h, next) == "" and foe not in g.units, "a beaten band is gone, not led away")
	var trader = g.spawn(1, "Merchant", g.world.tiles[h.at].adj.filter(func(i): return g.can_move(h, i))[0])
	h.mp = 3
	g.refresh_vision(g.p)
	check(g.step(h, trader.at) == "" and trader.owner == 0, "and it takes a merchant")
	# A discovery ahead of its time takes longer, and less so as its age comes nearer.
	var L = s.lore
	s.turn = 200
	check(L.haste(s, "Iron") == 1.0 and L.haste(s, "Gunpowder") > 3.0, "ahead of its time")
	var far = L.haste(s, "Gunpowder")
	s.turn = 260
	check(L.haste(s, "Gunpowder") < far and L.haste(s, "Gunpowder", L.due(s, "Gunpowder") - 2) == 1.0, "its time comes nearer")
	check(L.early_words(s, "Iron") == "" and "Ahead of its time" in L.early_words(s, "Computers"), "and the menus say so")
	# One that others hand over whole waits until its time is near.
	var p = s.players[0]
	p.tech = L.order.filter(func(k): return L.nodes[k].age < 7)
	p.progress = {"Compass": 6.0}
	p.target = "Compass"
	s.turn = 200
	check(L.advance(s, p).is_empty() and "Worked out" in L.early_words(s, "Compass"), "worked out too early")
	s.turn = L.ripe(s, "Compass")
	check("Compass" in L.advance(s, p), "and in use in its time")
	# The four paths of one world ask for people on another.
	var f = s.players[0]
	check(s.hold_needed() == 4 and not s.reaches(f, "Cultural") and not s.reaches(f, "Domination"), "one world is not enough")
	for k in s.Expanse.lands(s, "planetary").slice(0, 3): f.space.sites[k] = "Colony"
	check(s.hold(f) == 3 and not s.reaches(f, "Cultural"), "nor are three more")
	s.Realms.state(f)
	s.Realms.stations(f)[s.Expanse.lands(s, "planetary")[3]] = 1
	check(s.reaches(f, "Cultural") and s.reaches(f, "Domination"), "a fourth is, if only a station")
	s.Realms.stations(f).clear()
	# The players choose the age from which a game can be won. An old save has no such choice and opens with Planetary.
	f.space.sites.clear()
	var turns = []
	for k in [12, 13, 14]:
		s.options.win_age = k
		turns.append(s.claim_turn())
		check(s.age_at(s.claim_turn()) == k and not s.reaches(f, "Cultural"), "wins open in age %d" % k)
	s.options.erase("win_age")
	check(s.claim_turn() == turns[0], "an old save opens with Planetary")

	print("PASS openings" if bad == 0 else "ERROR: %d failed" % bad)
	quit(int(bad > 0))
