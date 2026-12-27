extends SceneTree
## Every technology has a discovery that can be made before the technology is known, and each is worth half of it once.
const Sim = preload("res://src/simulation.gd")
const S = preload("res://src/sparks.gd")
var bad = 0
func check(ok, what):
	if not ok:
		bad += 1
		print("FAIL ", what)
func leads(lore, from, to):
	return from == to or lore.nodes[to].needs.any(func(k): return leads(lore, from, k))
func _init():
	var sim = Sim.new()
	sim.setup(78, 0, 2)
	var lore = sim.lore
	var names = {}
	for k in lore.order:
		if k == "Hunting & Gathering": continue
		check(S.ROWS.has(k), k + " has no discovery")
		if not S.ROWS.has(k): continue
		check(not names.has(S.title(k)), "two discoveries are called " + S.title(k))
		names[S.title(k)] = true
		# It has to be possible with what is known before the technology, and is never a count of residents.
		var open = 0
		for code in [S.code(k)]:
			var part = code.split(":")
			var words = S.words(sim, k)
			check(words != "" and words.length() < 100, "no words for " + code)
			check(not words.contains("resident") and not code.contains("/"), k + " asks for residents, or for more than one thing")
			var fits = true
			for x in part[1].split("|"):
				var tech = ""
				match part[0]:
					"b":
						check(sim.BUILD.has(x), "no building " + x)
						tech = sim.BUILD.get(x, [""])[0]
					"i":
						check(sim.Works.INFRA.has(x), "no improvement " + x)
						tech = sim.Works.INFRA.get(x, {}).get("tech", "")
					"x":
						check(sim.Projects.ROWS.has(x), "no project " + x)
						tech = sim.Projects.ROWS[x][0]
					"n": tech = sim.REVEAL.get(x, "")
				if tech and (lore.nodes[tech].age > lore.nodes[k].age or leads(lore, k, tech)):
					fits = false
					print("late  ", k, "  <-  ", x, " (", tech, ")")
			open += int(fits)
		check(open > 0, k + " asks only for what comes after it")
	for k in S.ROWS: check(lore.nodes.has(k), "no technology " + k)

	# Half of the cost, once, and only while it is unknown and its age is open.
	var p = sim.p
	check(lore.done(p, "Fire") == 0.0, "Fire has begun")
	check(S.make(sim, p, "Fire") and is_equal_approx(lore.done(p, "Fire"), 0.5), "a discovery is not worth half")
	check(not S.make(sim, p, "Fire") and is_equal_approx(lore.done(p, "Fire"), 0.5), "it was given twice")
	check(not S.make(sim, p, "Hunting & Gathering"), "found something already known")
	check(not S.make(sim, p, "Bronze"), "found something of an age that is shut")
	# A deed brings it about on the spot, and half the science then finishes the technology.
	p.found = {}
	p.progress = {}
	sim.act("kill", 2)
	check(S.made(p, "Fire"), "a hunt did not give fire away")
	p.tech.append("Stone Tools")
	p.study = {"Fire": lore.price("Fire") * 0.5}
	check("Fire" in lore.advance(sim, p), "half of each does not make a whole")

	# Another people's knowledge comes over with contact, once.
	var o = sim.players[1]
	for t in ["Stone Tools", "Fire", "Language", "Music", "Shelter"]: if t not in o.tech: o.tech.append(t)
	p.tech.append("Language")
	p.target = "Music"
	check("Music" in S.lessons(sim, p, o), "Music is not on offer")
	var n = 0
	sim.players[2].tech.erase("Music")
	while not S.made(p, "Music") and n < 20:
		S.hear(sim, p, "Music", 1.5, o, "trade")
		n += 1
	check(n == 4 and p.found.Music.by == "trade" and p.found.Music.via.contains(sim.label(1)), "trade did not carry it over in 4 trips: %d" % n)
	check("Music" not in S.lessons(sim, p, o), "it is still on offer")
	check(S.reveal(sim, p, o, "conquest") == "Shelter", "a fallen city showed nothing")
	var back = Sim.new()
	check(back.from_bytes(sim.to_bytes()) and back.players[0].found.has("Music"), "a save forgets discoveries")
	# A game from before discoveries keeps what neighbours had given, and gives no second half.
	var old = {"tech": ["Hunting & Gathering", "Stone Tools"], "target": "Fire", "progress": {"Fire": 3.0}, "taught": {"Fire": 3.0}}
	lore.migrate(old)
	check(old.found.has("Fire") and not old.has("taught") and old.progress.Fire == 3.0, "an old game loses its gifts")
	senders(Sim)
	print("PASS sparks" if bad == 0 else "FAILED sparks: %d" % bad)
	quit(int(bad > 0))

# Who passes a discovery on, and what speeds it up, slows it or stops it.
func senders(Sim):
	var sim = Sim.new()
	sim.setup(77, 0, 1, 1, {"rivals": 3, "minors": 3})
	var S = sim.Sparks
	var p = sim.p
	var o = sim.players[1]
	sim.cities.clear()
	for f in [p, o]:
		sim.cities.append({"at": sim.world.starts[f.id], "owner": f.id, "name": "Test %d" % f.id, "pop": 4, "people": 4.0, "census": 4, "food": 2, "desks": {}, "prod": 0, "job": "", "built": [], "culture": {}, "faith": {}, "works": [], "focus": "Balanced", "hp": 100, "locked": [], "born": 1, "land": sim.world.tiles[sim.world.starts[f.id]].adj.duplicate()})
	sim.claim_land()
	for f in sim.players: f.tech = ["Hunting & Gathering", "Stone Tools"]
	o.tech.append("Fire")
	p.target = "Fire"
	var plain = S.haste(sim, p, "Fire", o)
	# The more peoples met who know it, the faster it comes.
	var third = sim.players[2]
	third.tech.append("Fire")
	var before = S.haste(sim, p, "Fire", o)
	check(sim.met(p, third) or is_equal_approx(before, plain), "a people never met helps")
	for t in S.REACH: p.tech.append(t)
	check(S.haste(sim, p, "Fire", o) > before * 1.4, "the Internet speeds nothing up")
	# Distance stops mattering once both have every way of sending word.
	sim.towns(p.id)[0].newcomers = 1
	sim.towns(p.id)[0].contact_end = sim.turn + 5
	var far = S.ties(sim, p, o).migration
	for t in S.REACH: o.tech.append(t)
	check(is_equal_approx(S.ties(sim, p, o).migration, 1.1) and far <= 1.1, "distance still matters by the Internet")
	# Envoys and travellers bring a little, and sanctions shut them out and halve the rest.
	for k in ["Embassy", "Open borders"]: sim.sign_accord(p, o, k)
	var by = S.ties(sim, p, o)
	check(by.has("embassy") and by.has("travel"), "embassy and open borders pass nothing on")
	check(S.stream(sim, p).any(func(r): return r.k == "Fire" and r.other.id == 1 and r.n > 0.0), "nothing reaches us")
	sim.sign_accord(p, o, "Sanctions")
	by = S.ties(sim, p, o)
	check(not by.has("embassy") and not by.has("travel") and is_equal_approx(by.migration, 0.55), "sanctions change nothing")
	# A city state teaches its suzerain what half of the peoples know.
	var posts = sim.posts.filter(func(q): return q.type == "Envoy")
	check(posts.size() > 0, "no city state to ask")
	if posts:
		check("Fire" in S.common(sim) and "Language" not in S.common(sim), "what most know is wrong")
		posts[0].overlord = p.id
		check(S.stream(sim, p).any(func(r): return r.other.id == posts[0].id and r.by == "suzerain"), "a city state teaches nothing")
		p.found = {}
		p.contact = {}
		for n in 40: S.mingle(sim, p)
		check(S.made(p, "Fire"), "Fire never came across")
