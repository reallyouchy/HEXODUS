extends SceneTree
## The thirty companies of 0.43: two an age, open to every people, each with its own look and its own job.
const Sim = preload("res://src/simulation.gd")
const Emblems = preload("res://src/emblems.gd")
const Lore = preload("res://src/lore.gd")
var bad = []
func check(ok, what): if not ok: bad.append(what)
func _initialize(): call_deferred("run")

func row_of(sim, name):
	for r in preload("res://src/discoveries.gd").ROWS: if r[0] == name: return r
	return []

func run():
	var sim = Sim.new()
	sim.setup(78, 0, 1, {"minors": 0})
	var W = sim.Warfare
	var names = W.COUNSEL.keys()
	check(names.size() == 30, "there should be thirty companies, not %d" % names.size())
	var meshes = {}
	var scene = preload("res://art/legion.glb").instantiate()
	for m in scene.get_children(): meshes[str(m.name)] = m
	var Troops = preload("res://src/troops.gd")
	var looks = {}
	var ages = {}
	for k in names:
		var d = sim.UNITS[k]
		var age = row_of(sim, d[0])[1]
		ages[age] = ages.get(age, 0) + 1
		var look = Troops.LOOKS.get(k, Troops.RIDERS.get(k, Troops.ENGINES.get(k, [""])[0] if Troops.ENGINES.has(k) else ""))
		check(meshes.has(look), k + ": no model")
		check(not looks.has(look), k + ": shares its model")
		looks[look] = k
		check(Emblems.ICONS.has(k) and ResourceLoader.exists("res://art/icons/" + Emblems.ICONS[k] + ".svg") or ResourceLoader.exists("res://art/production/" + Emblems.ICONS[k].get_file() + ".svg"), k + ": no icon")
		check(Lore.UNITS.has(k) and sim.Gifts.Data.UNITS.has(k) and W.ARMS.has(k), k + ": not described")
		check(sim.Clans.teacher(k) < 0 and not sim.Faiths.UNITS.has(k), k + ": belongs to someone")
		var next = sim.successor(k)
		if next[1]:
			check(sim.UNITS[next[1]][2] > d[2], "%s: retrains as something no stronger" % k)
			check(row_of(sim, next[0])[1] > age, "%s: is out of date within its own age" % k)
	for a in 15: check(ages.get(a, 0) == 2, "age %d has %d companies" % [a, ages.get(a, 0)])
	scene.free()
	# Any leader who has reached the discovery, and not yet what replaces it, may order the company.
	var p = sim.p
	var hunter = sim.units.filter(func(u): return u.owner == 0)[0]
	for i in sim.world.tiles.size():
		var t = sim.world.tiles[i]
		if not t.water and t.kind == "Plains" and absf(t.p.y) < .7 and t.adj.any(func(a): return sim.world.tiles[a].water and sim.world.tiles[a].kind != "Lake"):
			hunter.at = i
			break
	hunter.mp = 2
	sim.cities.clear()
	sim.posts.clear()
	for t in sim.world.tiles: t.owner = -1
	for u in sim.units.duplicate(): if u != hunter: sim.units.erase(u)
	for f in sim.players: f.tech = sim.lore.order.duplicate()
	var why = sim.found(hunter)
	if why:
		print("FAIL no home: ", why)
		quit(1)
		return
	var c = sim.towns(0)[0]
	c.pop = 12
	var order = sim.lore.order
	for k in names:
		p.tech = []
		var pull = [sim.UNITS[k][0]]
		while pull:
			var n = pull.pop_back()
			if n in p.tech: continue
			p.tech.append(n)
			pull.append_array(row_of(sim, n)[3])
		for q in sim.CIVS.size():
			p.civ = q
			check(sim.allowed(k, c), "%s: %s cannot train it" % [k, sim.CIVS[q][1]])
		p.civ = 0
		for m in sim.bill(k): check(m in p.stock, k + ": needs " + m)
	# Counters, by the same forecast the player sees. [attacker, better target or rival, against]
	p.tech = order.duplicate()
	for u in sim.units.duplicate(): sim.units.erase(u)
	var plain = -1
	var wood = -1
	for i in sim.world.tiles.size():
		var t = sim.world.tiles[i]
		if t.water or i == c.at: continue
		if t.kind == "Plains" and t.bio == "Grassland" and plain < 0 and t.adj.any(func(a): return not sim.world.tiles[a].water and sim.world.tiles[a].kind == "Plains" and a != c.at): plain = i
		if t.kind == "Plains" and t.bio == "Forest" and wood < 0 and t.adj.any(func(a): return not sim.world.tiles[a].water): wood = i
	sim.p.war = [1]
	var trade = func(a, b, spot, gap):
		var there = sim.world.tiles[spot].adj.filter(func(i): return not sim.world.tiles[i].water)[0]
		if gap > 1:
			var ring = sim.world.patch(spot, gap).filter(func(i): return sim.world.near(i, spot) > gap - 0.6 and sim.world.near(i, spot) <= gap + .4)
			there = ring[0]
		var x = sim.spawn(0, a, there)
		var y = sim.spawn(1, b, spot)
		var f = W.forecast(sim, x, y, false)
		sim.units.erase(x)
		sim.units.erase(y)
		return float(f[0]) - f[1]
	# company, its prey, the same-age neighbour that does the job less well per unit of industry, ground, distance
	for r in [["Ambushers", "Spearmen", "Stone warrior", wood, 1], ["Slingers", "Spearmen", "Wood spearman", plain, 2], ["Axemen", "Bronze Guard", "Spearmen", plain, 1], ["Javelin throwers", "Horsemen", "Slingers", plain, 2],
	 ["Dagger-axemen", "Horsemen", "Bronze Guard", plain, 1], ["Dagger-axemen", "Chariot", "Bronze Guard", plain, 1], ["Heavy slingers", "Shieldmen", "Archers", plain, 2], ["Mounted crossbowmen", "Knights", "Trebuchet", plain, 2],
	 ["Arbalest crew", "Knights", "Trebuchet", plain, 3], ["Handgunners", "Knights", "Trebuchet", plain, 2], ["Mobile air defense", "Helicopter", "Infantry", plain, 2], ["Torpedo boat", "Ironclad", "Frigate", plain, 2], ["Boarding galley", "Galley", "Galley", plain, 1]]:
		var mine = trade.call(r[0], r[1], r[3], r[4])
		var other = trade.call(r[2], r[1], r[3], r[4])
		print("counter  %-20s v %-14s %+5.0f     %-14s %+5.0f" % [r[0], r[1], mine, r[2], other])
		check(mine > other, "%s should beat %s better than %s does" % [r[0], r[1], r[2]])
	# And each has something that beats it: attacker, victim.
	for r in [["Archers", "Stone throwers", 1], ["Horsemen", "Slingers", 1], ["Axemen", "Shield bearers", 1], ["Dagger-axemen", "Outriders", 1], ["Bronze Guard", "Dagger-axemen", 1], ["Heavy slingers", "Shieldmen", 2], ["Pikemen", "Mounted crossbowmen", 1], ["Knights", "Arbalest crew", 1], ["Hussars", "Handgunners", 1], ["Tank", "Machine gun crew", 1], ["Destroyer", "Torpedo boat", 3], ["Tank", "Mobile air defense", 1], ["Battle tank", "Marines", 1], ["Star cruiser", "Escort corvette", 3], ["Battle station", "Heavy line ship", 3]]:
		var n = trade.call(r[0], r[1], plain, r[2])
		print("beaten   %-20s by %-14s %+5.0f" % [r[1], r[0], n])
		check(n > 0, "%s should beat %s" % [r[0], r[1]])
	# Anti-aircraft guns meet a raid by themselves, once a turn.
	var gun = sim.spawn(0, "Mobile air defense", c.at)
	var foe = sim.players[1]
	foe.war = [0]
	var raid = sim.spawn(1, "Bomber", plain)
	check(sim.Strike.guard(sim, raid, c.at) == gun, "air defense does not cover its own hex")
	gun.rose = sim.turn
	check(sim.Strike.guard(sim, raid, c.at) == null, "air defense fires twice a turn")
	sim.units.erase(raid)
	sim.units.erase(gun)
	# Retraining keeps the unit, its rank and its experience.
	for k in names:
		var next = sim.successor(k)[1]
		if not next: continue
		var u = sim.spawn(0, k, c.at)
		u.xp = 31
		u.rank = 2
		u.traits = ["Veteran"]
		p.stock.Gold = 5000
		check(sim.upgrade(u) == "" and u.kind == next and u.xp == 31 and u.rank == 2 and u.traits == ["Veteran"], k + ": retraining lost something")
		sim.units.erase(u)
	# A computer people picks every one of them in some plausible case, and never the same order throughout.
	var picked = {}
	var kinds = {"Horsemen": "mounted", "Knights": "mounted", "Archers": "shot", "Tank": "armored", "Ironclad": "ships", "Air wing": "air"}
	p.stock.Gold = 9999
	for m in p.stock: p.stock[m] = 400
	for age in 15:
		p.tech = order.filter(func(n): return row_of(sim, n)[1] <= age)
		p.age = age
		for half in 2:
			if half: p.tech = p.tech.filter(func(n): return row_of(sim, n)[1] < age or names.any(func(k): return sim.UNITS[k][0] == n) or n in ["Stone Tools", "Sailing"])
			for enemy in kinds:
				for war in [1]:
					var host = []
					for j in 5: host.append(sim.spawn(1, enemy, plain))
					var army = []
					for realm in [["Land", "Siege"], ["Sea"], ["Space"]]:
						army = []
						for j in (6 if realm[0] == "Land" else 3):
							var k = sim.Muster.pick(sim, p, c, army, realm)
							if k == "": break
							picked[k] = picked.get(k, 0) + 1
							army.append(sim.spawn(0, k, c.at))
						for u in army: sim.units.erase(u)
					for u in host: sim.units.erase(u)
	p.tech = ["Hunting & Gathering"]
	p.age = 0
	var first = sim.Muster.pick(sim, p, c, [], ["Land", "Siege"])
	picked[first] = picked.get(first, 0) + 1
	for k in names: check(picked.has(k), "no computer people ever raises " + k)
	print("picked   ", ", ".join(names.map(func(k): return "%s %d" % [k, picked.get(k, 0)])))
	for b in bad: print("FAIL ", b)
	print("companies: %d checked, %d faults" % [names.size(), bad.size()])
	quit(1 if bad else 0)
