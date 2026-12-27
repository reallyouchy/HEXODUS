extends SceneTree
## Fourteen lines of units: every fighting unit is in one, each line runs on without a gap, and range tells light from heavy.
func _initialize():
	var S = load("res://src/simulation.gd")
	var sim = S.new()
	sim.setup(78, 0, 1, 1, {})
	var L = sim.Lines
	var bad = []
	var age = func(k): return sim.address(sim.UNITS[k][0])[0]
	for line in L.ROWS:
		var list = L.ROWS[line][2]
		var last = -1
		for k in list:
			if not sim.UNITS.has(k): bad.append("no unit " + k); continue
			if L.of(sim, k) != line: bad.append("%s counts as %s, not %s" % [k, L.of(sim, k), line])
			var far = sim.UNITS[k][3]
			if line in ["Melee", "Anti-cavalry", "Heavy cavalry", "Heavy naval"] and far > 1 and k != "Missile team" and sim.UNITS[k][7] == "Land": bad.append("%s shoots" % k)
			if line in ["Ranged", "Light cavalry", "Light naval"] and far < 2: bad.append("%s does not shoot" % k)
			if k not in ["Atomic bomb", "Nuclear missile"]:
				if age.call(k) < last: bad.append("%s comes too early" % k)
				last = age.call(k)
			if not load("res://art/icons/" + load("res://src/emblems.gd").of(k) + ".svg"): bad.append("no icon " + k)
		print(line, ": ", ", ".join(list.map(func(k): return "%s %d/%d" % [k, age.call(k) if sim.UNITS.has(k) else -1, sim.UNITS[k][2] if sim.UNITS.has(k) else 0])))
	for k in sim.UNITS:
		if sim.UNITS[k][2] <= 0: continue
		var line = L.of(sim, k)
		if not L.ROWS.has(line): bad.append("%s has no line (%s)" % [k, line]); continue
		if sim.Instead.common(sim, k) and k not in L.ROWS[line][2] and k != "Hunter-gatherer": bad.append(k + " is common but stands in no line")
		var twin = sim.Instead.UNITS.get(k, "")
		if twin and L.of(sim, twin) != line: bad.append("%s (%s) stands for %s (%s)" % [k, line, twin, L.of(sim, twin)])
		if L.next(sim, k) == k: bad.append(k + " becomes itself")
	for k in sim.Instead.UNITS: if not sim.UNITS.has(k) or not sim.UNITS.has(sim.Instead.UNITS[k]): bad.append("gone: " + k)
	for k in L.GONE: if sim.UNITS.has(k) or not sim.UNITS.has(L.GONE[k]): bad.append("not gone: " + k)
	sim.troops(1)[0].kind = "Marines"
	var twin_ = S.new()
	var data = sim.to_bytes()
	assert(twin_.from_bytes(data) and twin_.units.any(func(u): return u.kind == "Infantry"))
	print(bad)
	print("PASS lines" if bad.is_empty() else "FAIL")
	quit()
