extends "res://tests/ages_shots.gd"
## What has been built in a town stays where it stands while more is raised around it.
func spots(c):
	var s = app.g.scape
	var out = []
	s.town(c, out)
	var got = {}
	for e in out:
		var k = s.plain(e[0])
		if not got.has(k): got[k] = []
		got[k].append(e[1].origin)
	return got
func run():
	create_timer(100).timeout.connect(func(): quit(1))
	await begin()
	var sim = app.sim
	var c = city(6)
	c.built = ["Granary", "Barracks", "Library"]
	know(sim.p, 4)
	c.stands = {}
	var before = spots(c)
	var tally = {"bad": 0, "stood": 0}
	var still = func(was, now, why):
		for name in ["Granary", "Barracks", "Library", "Temple", "Market"]:
			var k = app.g.scape.plain(app.g.scape.model_for(name, c.owner))
			if not was.has(k) or not now.has(k): continue
			tally.stood += 1
			if was[k][0].distance_to(now[k][0]) > 0.02 * app.g.w.spacing * app.g.R:
				tally.bad += 1
				print("FAIL ", k, " moved when ", why)
	c.built.append("Temple")
	c.built.append("Market")
	var after = spots(c)
	still.call(before, after, "a temple and a market were built")
	# Houses: nearly all of them keep their ground too.
	var homes = func(got):
		var all = []
		for k in got: if k.begins_with("Home_"): all.append_array(got[k])
		return all
	var old = homes.call(before)
	var new = homes.call(after)
	var kept = old.filter(func(v): return new.any(func(u): return u.distance_to(v) < 0.01 * app.g.w.spacing * app.g.R)).size()
	if kept < old.size() * 0.6:
		tally.bad += 1
		print("FAIL only %d of %d houses kept their lots" % [kept, old.size()])
	c.built.append("Palace")
	c.built.append("Courthouse")
	c.pop = 14
	c.people = 14.0
	var grown = spots(c)
	still.call(after, grown, "the town grew and a palace was built")
	know(sim.p, 7)
	still.call(grown, spots(c), "the age turned")
	var again = bytes_to_var(var_to_bytes(c))
	still.call(grown, spots(again), "the game was loaded again")
	print("PASS • %d buildings kept their ground, %d of %d houses too" % [tally.stood, kept, old.size()] if tally.bad == 0 and tally.stood > 10 else "FAILED %d %d %s" % [tally.stood, tally.bad, before.keys()])
	quit(1 if tally.bad or tally.stood <= 10 else 0)
