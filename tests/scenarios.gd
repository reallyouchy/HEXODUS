extends SceneTree
## Every scenario from history can be read and played, and the maker can make Washington's from nothing.
## FAST=1 only reads the files.
const Sim = preload("res://src/simulation.gd")
const Forms = preload("res://src/ui/tale.gd")
var bad = 0
func fail(words):
	bad += 1
	print("ERROR ", words)
func _init(): run.call_deferred()
func run():
	var sim = Sim.new()
	var S = sim.Scenario
	var all = S.shelf(S.DIR)
	var looks = {}
	for r in all:
		var s = S.open(r.path)
		if s == null:
			fail("%s cannot be read" % r.path)
			continue
		for f in S.faults(s, sim): fail("%s: %s" % [r.path.get_file(), f])
		looks[r.look] = true
		cover(s, r.path.get_file())
	if not OS.get_environment("FAST"): await rebuild(S)
	var missing = sim.RULERS.map(func(r): return r[6]).filter(func(k): return not looks.has(k))
	print("OK scenarios" if bad == 0 else "ERROR %d faults" % bad, "   ·   %d files, %d rulers without one%s" % [all.size(), missing.size(), "" if missing.size() > 20 else " " + str(missing)])
	quit(int(bad > 0))

## Every field that a file uses has a place in the maker's forms.
func cover(s, name):
	var S = Sim.Scenario
	var keys = func(t): return t.map(func(f): return f[0])
	var look = func(row, known, where): for k in row: if k not in known: fail("%s: the maker has no field for %s of %s" % [name, k, where])
	look.call(s, keys.call(Forms.ABOUT) + ["format", "map", "peoples", "states", "goals", "events", "look", "works", "camps"], "the scenario")
	for f in s.peoples.values():
		look.call(f, keys.call(Forms.PEOPLE) + ["cities", "units", "claims", "war", "allies", "opinion", "pacts", "at", "land", "ground", "sight"], "a people")
		for c in f.get("cities", []): look.call(c, keys.call(Forms.CITY) + ["at", "land", "fixed", "sites"], "a city")
		for u in f.get("units", []): look.call(u, keys.call(Forms.UNIT) + ["at"], "troops")
	for g in s.get("goals", []): look.call(g, keys.call(Forms.GOAL) + keys.call(S.GOALS[g.kind][1]) + ["id", "kind"], "a goal")
	for e in s.get("events", []):
		look.call(e, ["id", "when", "then", "again"], "an event")
		for w in e.when: look.call(w, keys.call(S.WHEN[w.kind][1]) + ["kind"], "a condition")
		for a in e.then: look.call(a, keys.call(S.THEN[a.kind][1]) + ["kind"] + (keys.call(Forms.UNIT) if a.kind == "army" else []), "an action")

## Washington again, by the clicks and the forms of the maker alone.
func rebuild(S):
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	await app.open_maker("")
	var was = S.open(S.DIR + "washington.json")
	var m = app.maker
	m.grown({"freq": int(was.map.freq)}, int(was.map.seed), true)
	var t = m.tale
	load("res://src/ui/maker.gd").turn_to(app, true)
	for tab in Forms.TABS:
		t.tab = tab
		app.rebuild()
	for f in Forms.ABOUT: if was.has(f[0]) and f[0] != "you": t.s[f[0]] = was[f[0]]
	var id = {}
	for k in was.peoples:
		id[k] = t.add_people(was.peoples[k].look)
		if k == was.you: t.s.you = id[k]
	for k in was.peoples:
		var f = was.peoples[k]
		t.who = id[k]
		for r in Forms.PEOPLE: if f.has(r[0]): t.me()[r[0]] = f[r[0]]
		for c in f.cities:
			t.hold = "city"
			t.city = null
			# Where the coast of the map runs otherwise, the nearest dry ground will do, as it does in the game.
			for i in m.w.rings(t.tile(c.at), 3): if t.city == null and not m.w.tiles[i].water and m.w.tiles[i].kind not in ["Mountains", "Volcano"] and not t.spots.any(func(e): return e[0] == i): t.click(i)
			if t.city == null:
				fail("no city at %s" % c.name)
				continue
			t.rename_city(t.city, c.name)
			for r in Forms.CITY: if c.has(r[0]) and r[0] != "name": t.city[r[0]] = c[r[0]] if r[0] != "hearts" else c.hearts.keys().reduce(func(d, x): d[id[x]] = c.hearts[x]; return d, {})
		if f.has("capital"): t.me().capital = f.capital
		for u in f.units:
			t.hold = "army"
			t.kind = u.unit
			t.click(t.tile(u.at))
			for r in Forms.UNIT: if u.has(r[0]): t.army[r[0]] = u[r[0]]
		if f.get("claims", []):
			t.hold = "ground"
			t.city = null
			t.mark()
			for q in f.claims: for i in m.w.patch(t.tile(q), int(q[2])): if not m.w.tiles[i].water and not t.land.has(i): t.brush([i])
			t.lift()
		for o in f.get("war", []): t.set_terms(id[k], id[o], "war")
		for o in f.get("opinion", {}): t.me().get_or_add("opinion", {})[id[o]] = f.opinion[o]
		for o in f.get("pacts", {}): for x in f.pacts[o]: t.set_pact(id[k], id[o], x, true)
	t.hold = "state"
	for q in was.states:
		t.city = null
		for i in m.w.rings(t.state_tile(q), 3): if t.city == null and not m.w.tiles[i].water and not t.spots.any(func(e): return e[0] == i): t.click(i)
		t.city.look = q.name
		t.city.name = q.name
	var swap = func(row):
		var out = row.duplicate(true)
		for k in ["who", "with"]: if id.has(out.get(k, "")): out[k] = id[out[k]]
		return out
	for g in was.goals: t.s.goals.append(swap.call(g))
	for e in was.events: t.s.events.append({"id": e.id, "when": e.when.map(swap), "then": e.then.map(swap), "again": e.get("again", false)})
	for tab in Forms.TABS:
		t.tab = tab
		app.rebuild()
	var path = t.save()
	var now = S.open(path)
	for f in S.faults(now, app.sim): fail("rebuilt: " + f)
	# Both begin the same way: the same cities on the same ground, with the same people, and as many troops.
	var one = Sim.new()
	one.callv("setup", S.terms(was, "story", one))
	var two = Sim.new()
	two.callv("setup", S.terms(now, "story", two))
	var far = 0
	for c in one.cities:
		var d = S.town(two, c.name)
		if d == null or d.pop != c.pop or absf(d.loyalty - c.loyalty) > 0.1: fail("rebuilt: %s is not the same" % c.name)
		elif d.at != c.at: far += 1
	# A town that moved a tile aside can lack ground for the last of its troops.
	if absi(one.units.size() - two.units.size()) > 2: fail("rebuilt: %d troops and not %d" % [two.units.size(), one.units.size()])
	var mood = func(f): return [f.war, f.opinion.slice(0, 14), f.tech.size(), f.gov]
	if one.players.size() != two.players.size(): fail("rebuilt: %d peoples and not %d" % [two.players.size(), one.players.size()])
	else: for f in one.players: if mood.call(f) != mood.call(two.players[f.id]): fail("rebuilt: %s stands otherwise: %s and not %s" % [one.label(f.id), mood.call(two.players[f.id]), mood.call(f)])
	print("Washington rebuilt in the maker: %d cities, %d of them a tile aside, %d troops" % [two.cities.size(), far, two.units.size()])
	DirAccess.remove_absolute(path)
	app.queue_free()
