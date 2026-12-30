extends SceneTree
## What 0.61 brought: every people has its own ships, works and sign, wonders have pictures, no people without spaceflight holds
## stars, disasters have scenes, some worlds are tidally locked, and banks are the colour of their world.
var bad = 0
func check(ok, msg):
	if not ok:
		bad += 1
		print("FAIL ", msg)
func _initialize():
	var sim = load("res://src/simulation.gd").new()
	sim.setup(78, 0, 2, 1, {})
	var F = sim.Starfolk
	F.muster(sim)
	# Signs: a file for each, and no two harbors, clans or bodies share one.
	var signs = {}
	for k in F.TRADES.values() + F.CLANS_OF.values() + F.RULES:
		check(not signs.has(k), "sign used twice: " + k)
		signs[k] = true
		check(ResourceLoader.exists("res://art/starry/%s.svg" % k), "sign missing: " + k)
	for b in load("res://src/strange.gd").KINDS:
		var k = F.shape(b).trim_prefix("../starry/")
		check(not signs.has(k), "shape used twice: " + b)
		signs[k] = true
		check(ResourceLoader.exists("res://art/starry/%s.svg" % k), "shape missing: " + b)
	check(F.TEMPERS.size() == F.RULES.size(), "a sign for each way to rule")
	for n in F.all(sim): check(F.sigil(sim, n) != "Diplomacy", "no sign for " + n)
	# Ships and works of every people can be drawn, and differ from duty to duty.
	var Hull = load("res://src/hullwork.gd")
	for b in load("res://src/strange.gd").KINDS:
		var sizes = {}
		for d in Hull.Strange.DUTIES:
			var y = Hull.new(2, Color("5fc0a0"), 7)
			Hull.Strange.draw(y, b + " " + d)
			check(y.v.size() > 300, "%s %s is drawn" % [b, d])
			sizes[y.v.size()] = true
			for p in y.v: if not p.is_finite() or p.length() > 3.0:
				check(false, "%s %s has a loose corner" % [b, d])
				break
		check(sizes.size() >= 6, "duties of %s look alike" % b)
	for b in ["Fungal", "Crystalline", "Machine", "Swarm"]: for w in Hull.Abodes.WORKS:
		check(Hull.book("%s %s" % [w, b]) == Hull.Abodes, "%s %s is known" % [w, b])
	for k in sim.UNITS.keys() + sim.Armada.CRAFT.keys(): if sim.Armada.role(k): check(Hull.Strange.duty(sim.Armada.role(k)) in Hull.Strange.DUTIES, "duty of " + k)
	# Every wonder of space has a price, a sign and a picture of its own.
	for k in sim.Realms.WONDERS: check(sim.Realms.STRUCTURES.has(k), "wonder without a row: " + k)
	for k in ["Solar array", "Black hole harvester", "Birch planet", "Artificial cluster", "Artificial galaxy"]: check(k in sim.Realms.WONDERS and load("res://src/grandworks.gd").has(k), "wonder missing: " + k)
	# Some living worlds hang still before their star, and all of those live.
	var ring = 0
	for row in sim.galaxy.systems.slice(0, 260):
		var sky = sim.sky(row.name)
		if sky == null: continue
		for b in sky.bodies: if b.get("nature", {}).get("ring", false):
			ring += 1
			check(b.nature.get("life", true), "a ring world without life: " + b.name)
	check(ring > 0, "no tidally locked world anywhere")
	# Banks and shores come from the palette of the world.
	for row in sim.galaxy.systems.slice(0, 20):
		var w = sim.Aliens.wild(sim, row.name)
		var p = sim.Aliens.palette(w, ["Desert", "Oasis", "Grassland"])
		check(p.has("Bank") and p.has("Strand") and p.Bank.v < p.Strand.v, "banks of " + row.name)
	# A world is lit by its own star: as blue or red as its disc, and the same on the ground as from orbit.
	var Suns = load("res://src/suns.gd")
	var lit = {}
	for row in sim.galaxy.systems:
		var c = str(row.cls).left(1)
		if row.name == "Home" or c == "" or lit.has(c): continue
		var sky = sim.sky(row.name)
		var rock = sky.bodies.filter(func(b): return b.kind in ["Terrestrial", "Dwarf"]) if sky else []
		if rock.is_empty(): continue
		var made = load("res://src/worldface.gd").make(sim, rock[0].name)
		check(made.planet.palette.get("Star") == Suns.against(sky.star), "light of " + rock[0].name)
		lit[c] = Suns.shine(sky.star)
		# As blue or as red as the disc that is drawn for it.
		var disc = Suns.tone(sky.star)
		check(signf(snappedf(disc.b - disc.r, 0.01)) == signf(snappedf(lit[c].b - lit[c].r, 0.008)), "light and disc differ under " + row.name)
	check(lit.size() > 3, "too few stars looked at")
	for k in ["strange_woods", "strange_fen", "strange_plains", "strange_crust", "strange_shore", "void_stars", "void_web"]: check(ResourceLoader.exists("res://audio/%s.ogg" % k), "sound missing: " + k)
	print("v61: ", "OK" if bad == 0 else "%d FAILED" % bad, "   ring worlds ", ring, ", signs ", signs.size())
	quit(1 if bad else 0)
