extends SceneTree
## Land troops in boats: those who shoot cannot attack, the rest strike and stand at half strength.
const Sim = preload("res://src/simulation.gd")
var bad = 0
func check(ok, what):
	if not ok:
		bad += 1
		print("FAIL ", what)
func _initialize():
	var sim = Sim.new()
	sim.setup(78, 0, 1, {"minors": 0})
	var tiles = sim.world.tiles
	var at = -1
	var to = -1
	for i in tiles.size():
		if not tiles[i].water or tiles[i].kind == "Lake": continue
		var near = tiles[i].adj.filter(func(a): return not tiles[a].water and tiles[a].kind == "Plains" and tiles[a].bio not in ["Forest", "Jungle", "Taiga"] and not sim.world.edge_cliff(i, a) and sim.unit_at(a) == null)
		if near:
			at = i
			to = near[0]
			break
	for f in sim.players: f.tech = sim.lore.order.duplicate()
	sim.beasts.clear()
	sim.p.war = [1]
	sim.players[1].war = [0]
	sim.p.vision[to] = true
	sim.p.vision[at] = true
	var foe = sim.spawn(1, "Swordsmen", to)
	var bow = sim.spawn(0, "Archers", at)
	bow.mp = 2
	check(sim.prey(bow, to) == null and not sim.fights_at(bow, to), "archers in a boat have no target")
	check(sim.attack(bow, foe, false) == sim.Warfare.BOATBOUND and foe.hp == 100 and bow.mp == 2, "and are told why")
	check(sim.Warfare.outlook(sim, bow, to)[0] == [sim.Warfare.BOATBOUND], "before they try, too")
	sim.units.erase(bow)
	var sword = sim.spawn(0, "Swordsmen", at)
	sword.mp = 2
	var out = sim.combat_mods(sword, foe, false)
	check("in boats -50%" in out[2], "swordsmen in a boat are weaker")
	var inland = sim.combat_mods(foe, sword, false)
	check("in boats -50% defense" in inland[2], "and hold less well")
	var said = sim.Warfare.outlook(sim, sword, to)
	check(said[2][0][7].any(func(r): return r[0].to_lower().begins_with("in boats") and r[1] < 0), "the box says so: %s" % [said[2][0][7]])
	check(said[2][1][7].all(func(r): return not r[0].to_lower().begins_with("in boats")), "and not of the other side")
	check(sim.attack(sword, foe, false) == "" and foe.hp < 100, "they can still attack")
	print("PASS boats" if bad == 0 else "FAILED %d" % bad)
	quit(mini(bad, 1))
