extends SceneTree
## Who runs a city, and the smaller rules of statecraft that came with it.
const Sim = preload("res://src/simulation.gd")
var sim
var bad = 0
func ok(v, what):
	if not v:
		bad += 1
		printerr("FAIL ", what)

func town(f, at, name, pop = 5):
	var c = sim.city_at(at)
	if c == null:
		var u = sim.spawn(f.id, "Settler", at)
		var why = sim.found(u)
		if why: printerr("found: ", why)
		c = sim.city_at(at)
	c.name = name
	c.pop = pop
	c.camp = false
	c.erase("roving")
	return c

func place(f, from, low, high):
	var best = -1
	for i in sim.world.rings(from, int(high) + 1):
		var d = sim.world.near(from, i)
		if d < low or d > high or sim.settle_why(i, f.id): continue
		if best < 0 or d < sim.world.near(from, best): best = i
	return best

func _init():
	sim = Sim.new()
	sim.setup(78, 0, 1, 1, {"civs": [0, 1], "minors": 4, "map": {"freq": 11}})
	sim.turn = 40
	var f = sim.players[0]
	sim.p = f
	var S = sim.Stewards
	var G = sim.Governors
	for k in ["Agriculture", "Fire", "Masonry", "Writing", "Bronze", "Language", "Currency", "Engineering", "Animal Husbandry", "Domestication"]: if k not in f.tech: f.tech.append(k)
	# No governor before Government.
	f.tech.erase("Government")
	f.gov = sim.GOVS.keys()[0]
	ok(G.seats(sim, f) == 0 and G.recruit(sim, f).contains("Government"), "no governor before Government")
	f.tech.append("Government")
	ok(G.seats(sim, f) > 0 and G.recruit(sim, f) == "", "a governor with Government")
	var home = sim.troops(0).filter(func(u): return u.kind in ["Hunter-gatherer", "Settler"])[0].at
	var start = place(f, home, 0.0, 6.0)
	var a = town(f, start, "Seat")
	var b = town(f, place(f, a.at, 2.5, 7.0), "Second")
	var e = town(f, place(f, a.at, 2.5, 8.0), "Third")
	sim.crown(b)
	for c in [a, b, e]:
		c.stock = {"Wood": 40, "Stone": 40, "Copper": 20, "Iron": 20, "Food": 20}
	sim.claim_land()
	sim.refresh_vision(f)
	var g = f.governors[0]
	ok(G.post(sim, f, g, a) == "", "posted")
	ok(S.run(a) == "", "nobody rules on the way")
	sim.turn += 5
	S.settle(sim, f)
	ok(S.run(a) == "", "the player still runs the city")
	S.hand_over(sim, a)
	ok(S.run(a) == g.name and S.run(e) == "", "in office: %s" % S.run(a))
	ok(not sim.allowed("Settler", a) and sim.allowed("Settler", b), "no settlers from a governed city")
	# A level more and a road reach another city.
	g.xp = G.LEVELS[0]
	S.settle(sim, f)
	ok(S.run(e) == "", "not joined yet")
	for i in sim.lane_path(a, e): sim.world.tiles[i].road = "Path"
	if S.joined(sim, f, a).size() < 2:
		for c in [a, e]: c.built.append("Harbor")
	S.hand_over(sim, e)
	ok(S.run(e) == g.name, "a joined city follows")
	# It works on its own, for its owner.
	S.set_focus(sim, a, "Science")
	ok(a.focus == "Science", "the land follows the aim")
	a.job = ""
	S.tend(sim, a)
	ok(a.job != "" and sim.order_name(a.job) not in S.LEAVERS, "it chose " + a.job)
	print("science picks ", a.job, "   next ", S.choose(sim, a))
	e.stock = {"Wood": 60, "Stone": 40, "Copper": 20, "Iron": 20, "Food": 20}
	ok(sim.complete_item(e, "Archers"), "trained: %s" % [sim.lacking(e, "Archers")])
	var u = sim.units.back()
	ok(u.get("steward", -1) == e.at, "its troops are its own")
	for n in 25:
		sim.turn += 1
		sim.finish_player()

	ok(u not in sim.units or u.get("steward", -1) == e.at, "still serving")
	ok(a.built.size() > 1, "it has built: %s" % [a.built])
	print("built ", a.built, e.built, "  troops ", S.guards(sim, a).size(), S.guards(sim, e).size())
	u.mp = 2
	sim.fortify(u)
	ok(not u.has("steward"), "an order takes the unit back")
	S.recall(sim, a)
	ok(S.run(a) == "" and S.run(e) != "", "recalled")
	S.hand_over(sim, a)
	ok(S.run(a) == g.name, "handed over again")
	# A colony runs itself until it is made a city.
	b.overseas = 0
	e.overseas = 0
	e.erase("own_hand")
	G.post(sim, f, g, null)
	ok(S.charter(sim, e) == "" and S.run(e) == "Colony", "a colony again")
	ok(S.ripen(sim, e) == "" and S.run(e) == "", "a full city")
	# One gift a turn.
	f.stock.Gold = 500
	f.opinion[1] = 0
	if sim.gift_bar(1) == "": sim.gifted(f, 1)
	ok(sim.gift_bar(1) != "" and sim.diplomacy(1, "Offer gift") != "", "one gift a turn")
	sim.turn += 1
	ok(sim.gift_bar(1) == "", "and another the next")
	# A vassal city state joins after its time.
	var post = sim.posts.filter(func(q): return q.type == "Envoy" and q.at >= 0 and not q.has("star"))[0]
	post.overlord = 0
	post.sworn = sim.turn
	f.opinion[post.id] = 60
	ok(sim.Clans.join(sim, f, post) != "", "too soon to join")
	sim.turn += sim.Clans.JOINS
	var spot = post.at
	var had = sim.troops(0).size()
	ok(sim.Clans.join(sim, f, post) == "" and sim.city_at(spot) != null and sim.city_at(spot).owner == 0 and not sim.city_at(spot).has("fell") and sim.troops(0).size() == had + 2, "joined")
	# A conquered one waits for a verdict, a puppet among them.
	var foe = sim.posts.filter(func(q): return q.type == "Envoy" and q.at >= 0 and not q.has("star") and not q.get("fallen", false))
	if foe:
		spot = foe[0].at
		sim.Clans.conquer(sim, f, foe[0])
		var won = sim.city_at(spot)
		ok(won != null and won.has("fell"), "its fate is open")
		if won:
			sim.Siege.decide(sim, won, "puppet")
			ok(sim.Siege.puppet(won), "a puppet")
	# A wonder outlives its city and serves whoever holds the land.
	var ground = sim.territory(e).filter(func(i): return i != e.at and not sim.world.tiles[i].water)[0]
	e.built.append("Pyramids")
	if not e.has("sites"): e.sites = {}
	e.sites["Pyramids"] = ground
	sim.wonders["Pyramids"] = 0
	sim.world.tiles[ground].wonder = "Pyramids"
	sim.Siege.strip(sim, f, e, "Pyramids")
	ok(sim.wonders.Pyramids == -2 and "Pyramids" not in e.built and sim.world.tiles[ground].wonder == "Pyramids", "it still stands")
	sim.Standing.adopt(sim, f)
	ok(sim.wonders.Pyramids == 0, "and is held again")
	# Herds show with Domestication, camps come with Animal Husbandry, walls against the sea with the age of machines.
	for k in sim.Planet.ANIMALS: ok(sim.REVEAL[k] == "Domestication", k)
	ok(sim.Works.INFRA.Camp.tech == "Animal Husbandry" and sim.Works.INFRA["Sea wall"].tech == "Mechanization", "techs")
	var roads = sim.Highways.GRADES.filter(func(k): return sim.allowed(k, e))
	ok(roads.size() <= 1, "only the newest road: %s" % [roads])
	print("OK v53_realm" if not bad else "ERROR %d failed" % bad)
	quit(int(bad > 0))
