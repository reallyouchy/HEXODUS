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
	sim.act("kill")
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
	print("PASS sparks" if bad == 0 else "FAILED sparks: %d" % bad)
	quit(int(bad > 0))
