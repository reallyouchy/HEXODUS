extends SceneTree
func _initialize():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	if not FileAccess.file_exists("/tmp/cap.sav"):
		sim.setup(9, 0, 1, 1, {"difficulty": 2})
		for i in 110: sim.next_turn()
		FileAccess.open("/tmp/cap.sav", FileAccess.WRITE).store_buffer(sim.to_bytes())
	sim = S.new()
	sim.from_bytes(FileAccess.get_file_as_bytes("/tmp/cap.sav"))
	for age in [5, 9, 12]:
		var tot = [0, 0, 0, 0, 0]
		var n = 0
		var by = {}
		var plain = [0, 0, 0, 0, 0]
		for f in sim.players:
			f.tech = sim.lore.order.filter(func(t): return sim.lore.nodes[t].age <= age)
			f.age = age
			for c in sim.towns(f.id).slice(0, 3):
				c.pop = 6 + age * 2
				c.land = sim.world.patch(c.at, 2 + int(age > 6)).filter(func(i): return sim.world.tiles[i].owner in [-1, f.id])
				for i in c.land: if sim.world.tiles[i].improvement == "" and not sim.world.tiles[i].water: sim.world.tiles[i].improvement = ["Farm", "Mine", "Quarry", "Farm"][i % 4]
				for b in ["Library", "Temple", "Market", "Workshop", "Bank", "School", "Theater", "Granary", "Barracks", "City walls"]: if b not in c.built: c.built.append(b)
		sim.claim_land()
		for f in sim.players:
			sim.active = f.id
			sim.p = f
			for c in sim.towns(f.id).slice(0, 3):
				var y = sim.income(c)
				n += 1
				for j in 5: tot[j] += y[j]
				for r in sim.Gifts.city(sim, c).from:
					if not r[4] and r[2] in sim.Gifts.YIELD:
						plain[sim.Gifts.YIELD.find(r[2])] += r[3]
						by[r[2] + " " + r[1] + " " + r[0]] = by.get(r[2] + " " + r[1] + " " + r[0], 0) + r[3]
		print("age ", age, " cities ", n, " yields/city ", tot.map(func(x): return snappedf(x / float(n), 0.1)), " from bonuses ", plain.map(func(x): return snappedf(x / float(n), 0.1)))
		var ks = by.keys()
		ks.sort_custom(func(a, b): return by[a] > by[b])
		print("   ", ks.slice(0, 16).map(func(k): return "%s %.1f" % [k, by[k] / float(n)]))
	quit()
