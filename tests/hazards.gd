extends SceneTree
## Disasters keep to the country they belong to, strike anywhere on the map, and leave things broken but mendable.
const Sim = preload("res://src/simulation.gd")
var bad = 0
func check(ok, what):
	if ok: return
	bad += 1
	print("FAIL ", what)

func _init():
	var sim = Sim.new()
	sim.setup(91, 0, 3, 1, {"minors": 3, "disasters": 1})
	var w = sim.world
	var h = sim.hazards
	var seen = {}
	var towns = 0
	var all = 0
	var rng = RandomNumberGenerator.new()
	rng.seed = 4
	for turn in 500:
		sim.turn = turn + 1
		h.recent = []
		h.play_round(sim)
		for e in h.recent:
			if e.at < 0 or e.kind == "Plague": continue
			all += 1
			seen[e.kind] = seen.get(e.kind, 0) + 1
			towns += int(sim.city_at(e.at) != null)
			var t = w.tiles[e.at]
			match e.kind:
				"Sandstorm": check(t.bio == "Desert", "a sandstorm on %s" % t.bio)
				"Avalanche": check(t.kind == "Mountains" and t.heat < 0.42, "an avalanche on %s" % t.kind)
				"Eruption": check(t.kind == "Volcano", "an eruption on %s" % t.kind)
				"Blizzard": check(t.heat < 0.24 or t.bio in ["Tundra", "Ice", "Taiga"], "a blizzard on %s" % t.bio)
				"Flood": check(t.river >= 0 or t.form == "Floodplain", "a flood without a river")
				"Tsunami": check(t.get("fault", 9) <= 2, "a wave without a fault")
	print("struck ", all, " in 500 turns, ", towns, " on a town: ", seen)
	check(all > 60 and seen.size() >= 7, "too few disasters")
	check(towns < all * 0.12, "disasters seek towns")
	# A quake under a city breaks what stands there, and a repair costs half.
	sim.p.tech.append("Fire")
	var band = sim.troops(0).filter(func(v): return v.kind in ["Hunter-gatherer", "Settler"])[0]
	var ground = sim.settle_lens(band)
	band.at = ground.keys().filter(func(i): return ground[i][0] == "best")[0]
	band.mp = 2
	sim.found(band)
	var c = sim.cities[0]
	c.built.append_array(["Library", "Market", "Workshop", "Granary"])
	c.pop = 9
	c.people = 9.0
	c.census = 9
	var u = sim.spawn(0, "Spearmen", c.at)
	for n in 12: h.strike(sim, "Earthquake", c, c.at, 2, rng)
	check(sim.Instead.broken(c).size() > 0, "a great quake breaks nothing")
	check(u not in sim.units, "a unit lives through twelve quakes")
	check("Palace" not in sim.Instead.broken(c), "the seat of power fell")
	print("broken ", sim.Instead.broken(c), " pop ", c.pop)
	print("BAD" if bad else "OK hazards")
	quit(bad)
