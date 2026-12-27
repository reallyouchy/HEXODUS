extends SceneTree
## Great people and relics: one quest of each at a time, three steps of its own for every one, one prophet and one belief an era.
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
			if not list.any(func(c): return c.begins_with("acts:")): bad.append(k + " nothing to do")
			for c in list:
				if G.words(c) == c: bad.append(k + " no words for " + c)
				var part = c.split(":")
				if part[0] == "tech":
					if not sim.lore.nodes.has(part[1]): bad.append(k + " no tech " + part[1])
					elif group == "deeds" and sim.era_of(sim.lore.nodes[part[1]].age) > sim.era_of(G.age(k)): bad.append(k + " tech too late: " + part[1])
					elif group == "deeds" and sim.lore.nodes[part[1]].age < mini(sim.ERAS[sim.era_of(G.age(k))][1], maxi(3, G.age(k) - 1)): bad.append(k + " tech from before: " + part[1])
				if group == "deeds" and part[0] == "build" and sim.BUILD.has(part[1]) and sim.lore.nodes.has(sim.BUILD[part[1]][0]) and sim.era_of(sim.lore.nodes[sim.BUILD[part[1]][0]].age) > sim.era_of(G.age(k)): bad.append(k + " building too late: " + part[1])
				if part[0] in ["build", "unit"] and not sim.BUILD.has(part[1]) and not sim.UNITS.has(part[1]): bad.append(k + " cannot make " + part[1])
	print("quests ", seen.size(), "  wrong ", bad)
	var f = sim.p
	f.tech.append_array(["Fire", "Ritual", "Language", "Animism", "Music"])
	# Nobody great is born before the Copper Age.
	assert(sim.PEOPLE.keys().all(func(k): return sim.era_of(G.age(k)) > 0) and not sim.PEOPLE.keys().any(func(k): return G.of_time(sim, f, k)), "great people in the Stone Age")
	assert(sim.found(sim.troops(0)[0]) == "")
	var c = sim.towns(0)[0]
	assert(G.choose(sim, f, "deeds", "Imhotep") != "")
	f.age = sim.ERAS[1][1]
	assert(G.choose(sim, f, "deeds", "Isaac Newton") != "")
	assert(G.choose(sim, f, "relic_deeds", "Dead Sea Scrolls") != "")
	sim.great_people()
	assert(f.get("claims", []).is_empty() and f.get("deeds", {}).is_empty())
	assert(G.choose(sim, f, "deeds", "Zoroaster") == "" and G.quest(f, "deeds") == "Zoroaster")
	# A quest can be given up, is not pressed on them again this era, and can be taken up again.
	assert(G.wanted(sim, f, "relic_deeds") and G.drop(sim, f, "deeds") == "Zoroaster" and G.quest(f, "deeds") == "" and not G.wanted(sim, f, "deeds"))
	assert(G.drop(sim, f, "deeds") == "" and G.choose(sim, f, "deeds", "Zoroaster") == "")
	# Its steps go in order, and whatever is done already has given way to something still to do.
	var way = f.quest.deeds.steps
	print("plan ", way)
	assert(way.all(func(x): return x.begins_with("acts:") or not sim.earned(x, sim.towns(0), c.built)))
	for s in 3:
		if s < 2 and way[s + 1].begins_with("acts:"):
			sim.act(way[s + 1].get_slice(":", 1), 9)
			sim.great_people()
			assert(not G.peek(f, "deeds", "Zoroaster")[s + 1], "a later step counted early")
		var x = f.quest.deeds.steps[s].split(":")
		if x[0] == "tech": f.tech.append(x[1])
		elif x[0] == "build": c.built.append(x[1])
		elif x[1] == "learn": f.tech.append_array(sim.lore.order.filter(func(t): return t not in f.tech).slice(0, int(x[2])))
		elif x[1] == "grow": c.pop += int(x[2])
		elif x[0] == "acts": sim.act(x[1], int(x[2]))
		elif x[0] == "pop": c.pop = int(x[1])
		sim.great_people()
		print(s, " ", f.quest.get("deeds", {}).get("steps", []), G.peek(f, "deeds", "Zoroaster"))
	assert(f.claims == ["Zoroaster"] and G.quest(f, "deeds") == "")
	G.claim(sim, f, "Zoroaster")
	assert(G.choose(sim, f, "deeds", "Enheduanna") == "Only one prophet an era")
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
	print("PASS quests" if bad.is_empty() else "FAIL")
	quit()
