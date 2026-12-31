extends SceneTree
## The opening and the pace of 0.65: a people's last band is never wiped out, nobody outruns their time by much, and the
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
	# A predator that would kill the only band scatters it instead, and leaves it alone for a while.
	var u = s.troops(0).filter(s.Bands.founder)[0]
	u.hp = 1
	var spot = s.world.tiles[u.at].adj.filter(func(i): return s.Wildlife.open(s, i))[0]
	var b = s.Wildlife.add(s, "Bear", spot)
	var rng = RandomNumberGenerator.new()
	s.Wildlife.maul(s, b, u, rng)
	check(u in s.units and u.hp == 25 and not s.eliminated(s.players[0]), "the last band lives")
	check(b.sated > s.turn and s.world.near(u.at, b.at) > 1.5, "and gets away")
	# With a second band out there, one can be lost.
	s.spawn(0, "Hunter-gatherer", u.at)
	u.hp = 1
	s.Wildlife.maul(s, b, u, rng)
	check(u not in s.units, "a band that is not the last can fall")
	# A discovery ahead of its time takes longer, and less so as its age comes nearer.
	var L = s.lore
	s.turn = 200
	check(L.haste(s, "Iron") == 1.0 and L.haste(s, "Gunpowder") > 3.0, "ahead of its time")
	var far = L.haste(s, "Gunpowder")
	s.turn = 260
	check(L.haste(s, "Gunpowder") < far and L.haste(s, "Gunpowder", L.due(s, "Gunpowder") - 9) == 1.0, "its time comes nearer")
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
	check(not s.reaches(f, "Cultural") and not s.reaches(f, "Economic") and s.reaches(f, "Scientific") and s.reaches(f, "Domination"), "one world is not enough")
	f.space.sites["Somewhere"] = "Colony"
	check(s.reaches(f, "Cultural"), "a second one is")
	# The players choose the age from which a game can be won. An old save has no such choice and opens with Planetary.
	f.space.sites.erase("Somewhere")
	var turns = []
	for k in [12, 13, 14]:
		s.options.win_age = k
		turns.append(s.claim_turn())
		check(s.age_at(s.claim_turn()) == k and s.reaches(f, "Cultural") == (k == 12), "wins open in age %d" % k)
	s.options.erase("win_age")
	check(s.claim_turn() == turns[0], "an old save opens with Planetary")
	print(turns)
	print("PASS openings" if bad == 0 else "ERROR: %d failed" % bad)
	quit(int(bad > 0))
