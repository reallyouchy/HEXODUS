extends SceneTree
## Great people, all of an age at once, and relics, one quest at a time: three steps of its own for every one, one prophet and one belief an era.
func _initialize():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	sim.setup(78, 0, 1, 1, {})
	var G = sim.Greats
	var F = sim.Faiths
	var bad = []
	var seen = {}
	for group in ["deeds", "relic_deeds"]:
		for k in (sim.PEOPLE if group == "deeds" else sim.Treasures.RELICS):
			var list = Array(G.steps(sim, group, k)).duplicate()
			list.sort()
			if list.size() != 3 or list[0] == list[1] or list[1] == list[2]: bad.append(k + " steps")
			if seen.has(list): bad.append("%s same as %s" % [k, seen[list]])
			seen[list] = k
			# Every step is a deed counted from its own turn on: nothing to know, to have or to win from the rest of the world.
			for c in G.steps(sim, group, k):
				if G.words(c) == c or "turns of" in G.words(c): bad.append(k + " no words for " + c)
				var part = c.split(":")
				if part.size() != 3 or part[0] != "acts" or part[1] in ["learn", "worship"]: bad.append(k + " not a deed: " + c)
				if part[1].begins_with("raise "):
					var work = part[1].substr(6)
					if not sim.BUILD.has(work) or work in sim.WONDERS or sim.Instead.WORKS.has(work): bad.append(k + " cannot build " + work)
					elif group == "deeds" and sim.lore.nodes[sim.BUILD[work][0]].age > G.age(k): bad.append(k + " building too late: " + work)
				if group == "deeds" and part[1].begins_with("sky ") and G.age(k) < 12: bad.append(k + " space too early")
				if group == "deeds" and part[1] == "preach": bad.append(k + " needs a faith")
				if group == "deeds" and part[1] == "ships" and G.age(k) < 5: bad.append(k + " ships too early")
				if group == "deeds" and part[1] == "project" and G.age(k) < 4: bad.append(k + " projects too early")
				if group == "deeds" and part[1].begins_with("lay ") and not sim.Works.INFRA.has(part[1].substr(4)): bad.append(k + " cannot lay " + c)
				if group == "deeds" and part[1].begins_with("arm ") and not sim.Lines.ROWS.has(part[1].substr(4)): bad.append(k + " no such arm " + c)
			if not G.INSTEAD.has(G.kind(G.steps(sim, group, k)[0])) and G.kind(G.steps(sim, group, k)[0]) not in ["build", "train"]: bad.append(k + " no way round")
	print("quests ", seen.size(), "  wrong ", bad)
	var f = sim.p
	f.tech.append_array(["Fire", "Ritual", "Language", "Animism", "Music"])
	# Nobody great is born before the Copper Age.
	assert(sim.PEOPLE.keys().all(func(k): return sim.era_of(G.age(k)) > 0) and not sim.PEOPLE.keys().any(func(k): return G.of_time(sim, f, k)), "great people in the Stone Age")
	assert(sim.found(sim.troops(0)[0]) == "")
	var c = sim.towns(0)[0]
	sim.great_people()
	assert(f.get("claims", []).is_empty() and G.watching(sim, f).is_empty())
	f.age = 4
	assert(G.refuse(sim, f, "deeds", "Isaac Newton").begins_with("Waits") and G.refuse(sim, f, "deeds", "Imhotep") == "" and G.refuse(sim, f, "deeds", "Zoroaster") == "")
	assert(G.choose(sim, f, "relic_deeds", "Dead Sea Scrolls") != "" and G.wanted(sim, f, "relic_deeds"))
	sim.great_people()
	# Everyone of this age and the one before it watches at the same time, and counts from today.
	assert(G.watching(sim, f).size() == sim.PEOPLE.keys().filter(func(k): return G.age(k) in [3, 4]).size() and f.claims.is_empty() if f.has("claims") else true)
	assert(G.asked(sim, f, "Zoroaster").all(func(x): return x.get_slice(":", 2).is_valid_int()), str(G.asked(sim, f, "Zoroaster")))
	assert(G.standing(sim, f, "Zoroaster").all(func(x): return x[0] == 0 and x[1] > 0), str(G.standing(sim, f, "Zoroaster")))
	# Its deeds may be done in any order.
	for i in [2, 0, 1]:
		var x = G.asked(sim, f, "Zoroaster")[i].split(":")
		assert(f.get("claims", []).is_empty() or "Zoroaster" not in f.claims)
		fulfil(sim, f, c, x[1], int(x[2]))
		sim.great_people()
		print(i, " ", G.asked(sim, f, "Zoroaster"), G.standing(sim, f, "Zoroaster"), G.peek(f, "deeds", "Zoroaster"))
	assert("Zoroaster" in f.claims, str(f.claims))
	# Whoever has joined makes the others of that age ask for more.
	var before = G.path(sim, f, "Hatshepsut")
	assert(G.asked(sim, f, "Hatshepsut") != before or before.all(func(x): return int(x.get_slice(":", 2)) < 10))
	G.claim(sim, f, "Zoroaster")
	assert(G.refuse(sim, f, "deeds", "Enheduanna") == "Only one prophet an era")
	assert(sim.use_person("Zoroaster") == "" and f.belief.size() == 1)
	f.people.append("Enheduanna")
	assert(sim.use_person("Enheduanna") != "")
	# One belief in each era after the first, until the faith holds all three.
	for era in [2, 3]:
		f.age = sim.ERAS[era][1]
		f.people = ["Enheduanna"]
		assert(sim.use_person("Enheduanna") == "", str(era))
		f.people = ["Enheduanna"]
		assert(sim.use_person("Enheduanna") != "", "one belief too many")
	assert(f.belief.map(func(b): return F.tier(b)) == [1, 2, 3] and F.complete(f))
	f.age = sim.ERAS[4][1]
	f.people = ["Enheduanna"]
	assert(sim.use_person("Enheduanna") != "", "a fourth belief")
	# A faith of five beliefs from an older campaign keeps one of each tier.
	assert(F.fold(["Stewardship", "Tithe", "Holy war", "Pilgrim roads", "World church"]) == ["Stewardship", "Holy war", "World church"])
	assert(F.fold(["Stewardship", "Tithe"]) == ["Stewardship", "Tithe"] and F.fold([]) == [] and F.fold(f.belief) == f.belief)
	for t in 3: assert(F.BELIEFS.keys().filter(func(k): return F.tier(k) == t + 1).size() >= 10)
	assert(G.choose(sim, f, "relic_deeds", "Dead Sea Scrolls") == "")
	# A quest from an older campaign, with things to know among its steps, turns to deeds.
	f.quest.relic_deeds.steps = ["tech:Mysticism", "acts:worship:4", "beliefs:1"]
	sim.great_people()
	assert(f.quest.relic_deeds.steps.all(func(x): return x.begins_with("acts:")), str(f.quest.relic_deeds.steps))
	# A people with no coast is not asked to sail, nor one with every town served to build there again.
	for o in sim.towns(0): o.built.append("Temple")
	assert(G.afresh(sim, f, ["acts:raise Temple:1", "acts:farm:3", "acts:culture:6t"], 0) not in ["acts:raise Temple:1", "acts:farm:3", "acts:culture:6t"])
	# Every great person of every era can be sought to the end, whatever the people lacks.
	var lone = S.new()
	lone.setup(78, 0, 1, 1, {})
	lone.p.tech.append_array(["Fire", "Ritual", "Language", "Animism", "Music"])
	assert(lone.found(lone.troops(0)[0]) == "")
	var own = lone.p
	for k in lone.PEOPLE:
		own.age = G.age(k)
		own.people = []
		var town = lone.towns(0)[0]
		town.built = []
		own.marks = {}
		own.deeds = {}
		own.paths = {}
		lone.legends.clear()
		lone.Greats.turn(lone, own)
		if G.refuse(lone, own, "deeds", k) != "": bad.append("%s refused: %s" % [k, G.refuse(lone, own, "deeds", k)])
		for s in 3:
			var x = G.asked(lone, own, k)[s].split(":")
			if G.standing(lone, own, k)[s][0] == 0 and not G.open(lone, own, G.asked(lone, own, k)[s]): bad.append("%s stuck at %s" % [k, G.asked(lone, own, k)[s]])
			fulfil(lone, own, town, x[1], int(x[2]))
			for v in lone.legends.keys(): if v != k: lone.legends.erase(v)
			lone.Greats.turn(lone, own)
			town.pop = 1
		if lone.legends.get(k, -1) != 0: bad.append("%s never ends %s %s" % [k, G.asked(lone, own, k), G.standing(lone, own, k)])
		if G.gives(lone, k).contains(" 0 ") or G.gives(lone, k).length() < 10: bad.append(k + " says nothing of what it gives")
	own.erase("claims")
	lone.legends.clear()
	# A promotion takes the rest of the turn, and cannot be had without one.
	var band = lone.spawn(0, "Spearmen", town_at(lone))
	band.xp = 500
	band.mp = 0
	assert(lone.Warfare.promote(lone, band, lone.Warfare.offers(lone, band)[0]) != "" and band.rank == 0)
	band.mp = 2
	assert(lone.Warfare.promote(lone, band, lone.Warfare.offers(lone, band)[0]) == "" and band.mp == 0 and own.acts.promote > 0)
	var twin = S.new()
	assert(twin.from_bytes(sim.to_bytes()) and G.quest(twin.p, "relic_deeds") == "Dead Sea Scrolls")
	var play = S.new()
	play.setup(5, 0, 0, 1, {})
	play.humans = 0
	for i in 200:
		play.next_turn()
		if i % 40 == 39: for q in play.players: for g in q.get("quest", {}): print(i, " ", q.id, " ", q.quest[g].k, " since ", q.quest[g].turn, " ", play.Greats.steps(play, g, q.quest[g].k), play.Greats.peek(q, g, q.quest[g].k), " acts ", q.acts)
	print("turn ", play.turn, " owned ", play.legends)
	print("beliefs ", play.players.map(func(q): return [q.age, q.belief, q.get("quest", {}).keys().map(func(x): return q.quest[x].k)]))
	print("PASS quests" if bad.is_empty() else "FAIL %s" % [bad])
	quit()

func town_at(sim): return sim.towns(0)[0].at

func fulfil(sim, f, c, key, n):
	match key:
		"grow": c.pop += n
		"culture": sim.honor(f, n)
		"win": f.victories += n
		"chart": for i in sim.world.tiles.size(): if n > 0 and i not in f.seen: f.seen[i] = 0; n -= 1
		_:
			if not key.begins_with("sky "): sim.act(key, n)
			for a in f.marks: if key.begins_with("sky ") and f.marks[a].has(key): f.marks[a][key] -= n
