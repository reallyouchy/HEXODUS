extends SceneTree
## Four fixed places that show whether things built sit in the land: a steep river town, a harbor, a wonder on a
## hillside and troops crossing a bridge. The places are found by the lie of the land alone, so two versions of the
## game photograph the same tiles from the same camera.
## SERIES (folder), SCENES=town,harbor,wonder,crossing, VIEWS=above,near,side,far, QUALITY, WORLD, AGE, SEED_AT, W, H, NIGHT, TURN
func _initialize(): call_deferred("run")
func env(k, d): return float(OS.get_environment(k)) if OS.get_environment(k) else d
func text(k, d): return OS.get_environment(k) if OS.get_environment(k) else d
var g
var sim
func steepness(i):
	var w = sim.world
	var t = w.tiles[i]
	var hs = []
	for k in 6: hs.append(w.landscape((t.p + (t.corners[k % t.corners.size()] - t.p) * 0.55).normalized(), i)[0])
	return hs.max() - hs.min()
func plain(t): return not t.water and not t.has("natural_id") and t.kind not in ["Mountains", "Volcano"] and not t.get("navigable", false)
func open_land(i, need): return sim.world.tiles[i].adj.filter(func(a): return plain(sim.world.tiles[a])).size() >= need and sim.world.tiles[i].adj.all(func(a): return not sim.world.tiles[a].has("natural_id"))
func best(score):
	var out = []
	for i in sim.world.tiles.size():
		var v = score.call(i, sim.world.tiles[i])
		if v > 0.0: out.append([v, i])
	out.sort_custom(func(a, b): return a[0] > b[0] or a[0] == b[0] and a[1] < b[1])
	return out[mini(int(env("NTH", 0)), out.size() - 1)][1]
func place(kind):
	match kind:
		"town": return best(func(i, t): return steepness(i) if plain(t) and t.river >= 0 and open_land(i, 5) and absf(t.p.y) < 0.75 else 0.0)
		"ruins": return best(func(i, t): return 1.0 - steepness(i) if plain(t) and t.river < 0 and open_land(i, 6) and absf(t.p.y) < 0.6 and t.bio in ["Grassland", "Savannah", "Steppe", "Meadow"] and not sim.crowded(i) and t.adj.all(func(a): return not sim.post_at(a) and not sim.unit_at(a)) else 0.0)
		"snow": return best(func(i, t): return 0.02 + steepness(i) if plain(t) and open_land(i, 5) and (t.heat < 0.45 and absf(t.p.y) > 0.6) else 0.0)
		"desert": return best(func(i, t): return 0.02 + steepness(i) if plain(t) and open_land(i, 5) and ("Desert" in t.bio or t.heat > 0.75 and t.wet < 0.25) else 0.0)
		# Bare country, with nothing built on it.
		"lake": return best(func(i, t): return 1.0 + t.adj.filter(func(a): return sim.world.tiles[a].kind == "Lake").size() * 0.1 if t.kind == "Lake" and absf(t.p.y) < 0.75 and t.adj.all(func(a): return sim.world.tiles[a].kind not in ["Mountains", "Volcano"] and sim.world.tiles[a].get("natural_id", 0) <= 0) else 0.0)
		"oasis": return best(func(i, t): return 1.0 if t.get("oasis", false) and not t.has("natural_id") else 0.0)
		"dunes", "meadow", "savannah", "frost", "jungle":
			var want = {"dunes": ["Desert"], "meadow": ["Grassland", "Meadow"], "savannah": ["Savannah"], "frost": ["Tundra", "Taiga", "Ice", "Ice sheet", "Frost"], "jungle": ["Jungle", "Rainforest"]}[kind]
			return best(func(i, t): return 1.0 + 0.1 * t.adj.filter(func(a): return sim.world.tiles[a].bio in want).size() if t.bio in want and t.kind == "Plains" and plain(t) and t.river < 0 and not t.get("oasis", false) and open_land(i, 5) else 0.0)
		"greatwall": return best(func(i, t): return steepness(i) + 0.3 if plain(t) and t.adj.filter(func(a): return sim.world.tiles[a].water).size() == 1 and t.adj.all(func(a): return sim.world.tiles[a].get("natural_id", 0) <= 0) and absf(t.p.y) < 0.7 else 0.0)
		"mill": return best(func(i, t): return t.flow * 0.05 + 0.3 - steepness(i) if plain(t) and t.river >= 0 and open_land(i, 5) and absf(t.p.y) < 0.7 else 0.0)
		"harbor": return best(func(i, t): return 1.0 + steepness(i) if plain(t) and t.form == "Coast" and t.river < 0 and t.adj.filter(func(a): return sim.world.tiles[a].water and sim.world.tiles[a].kind != "Lake").size() in [2, 3] and steepness(i) < 0.16 and absf(t.p.y) < 0.7 else 0.0)
		"wonder": return best(func(i, t): return steepness(i) if plain(t) and t.river < 0 and open_land(i, 5) and absf(t.p.y) < 0.7 and t.bio not in ["Swamp", "Marsh", "Bog"] else 0.0)
	return best(func(i, t): return t.flow * 0.02 + 0.3 - absf(steepness(i) - 0.12) if plain(t) and t.river >= 0 and open_land(i, 5) and t.adj.any(func(a): return sim.world.tiles[a].river == i) and absf(t.p.y) < 0.7 else 0.0)
func city(at, pop, built):
	var u = sim.units.filter(func(x): return x.kind == "Hunter-gatherer" and x.owner == 0)
	u = u[0] if u else sim.spawn(0, "Settler", at)
	u.at = at
	u.mp = 5
	var said = sim.found(u)
	if said: print("not founded: ", said)
	var c = sim.cities[-1]
	c.pop = pop
	c.people = float(pop)
	c.built = built
	return c
func know(age):
	for r in preload("res://src/discoveries.gd").ROWS: if r[1] <= age and r[0] not in sim.p.tech: sim.p.tech.append(r[0])
func roads(at, kind = "Road"):
	for i in [at] + sim.world.tiles[at].adj:
		if plain(sim.world.tiles[i]): sim.world.tiles[i].road = kind
func work(at, list):
	var n = 0
	for i in sim.world.tiles[at].adj:
		var t = sim.world.tiles[i]
		if not plain(t) or n >= list.size(): continue
		t.improvement = list[n]
		n += 1
func run():
	var name = text("SERIES", "ground")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://" + name))
	root.size = Vector2i(int(env("W", 1280)), int(env("H", 720)))
	for kind in text("SCENES", "town,harbor,wonder,crossing").split(","):
		if g: g.free()
		g = preload("res://src/globe.gd").new()
		root.add_child(g)
		sim = preload("res://src/simulation.gd").new()
		sim.setup(int(env("WORLD", 78)), 0, 1)
		g.sim = sim
		g.w = sim.world
		g.title = false
		g.cycle = false
		g.set_fronts(sim.skies.packed_empty())
		sim.turn = int(env("TURN", 3))
		var age = int(env("AGE", 5))
		know(age)
		var at = int(env("SEED_AT", place(kind)))
		var pop = int(env("POP", 11))
		match kind:
			"town", "snow", "desert":
				city(at, pop, ["Palace", "Granary", "Market", "Forge", "Barracks", "Library", "Temple", "City walls", "Aqueduct"])
				roads(at)
				work(at, ["Farm", "Mine", "Pasture", "Windmill", "Farm", "Quarry"])
			"ruins":
				# Six ages of the past, each on its own tile.
				var near = sim.world.tiles[at].adj.filter(func(a): return plain(sim.world.tiles[a]))
				for k in near.size(): sim.Strata.lay(sim, near[k], sim.Strata.layer(sim, "Lost town", -1, 3, "abandoned", 0, [0, 3, 6, 9, 13, 3][k % 6], "home"))
			"greatwall":
				var c = city(at, pop, ["Palace", "Granary", "Market", "Temple", "City walls", "Great Wall"])
				roads(at)
				var spot = sim.world.tiles[at].adj.filter(func(a): return plain(sim.world.tiles[a]))[0]
				c.sites = {"Great Wall": spot}
				sim.world.tiles[spot].wonder = "Great Wall"
				work(at, ["", "Farm", "Pasture", "Farm"])
				sim.world.tiles[spot].improvement = ""
			"mill":
				city(at, pop, ["Palace", "Granary", "Market", "Watermill"])
				roads(at)
				work(at, ["Farm", "Farm", "Pasture"])
			"harbor":
				city(at, pop, ["Palace", "Granary", "Market", "Forge", "Harbor", "Temple", "Lighthouse"])
				roads(at)
				work(at, ["Farm", "Pasture", "Farm"])
				for i in sim.world.tiles[at].adj: if sim.world.tiles[i].water:
					sim.spawn(0, "Galleon" if sim.UNITS.has("Galleon") else "Galley", i)
					break
			"wonder":
				var k = text("WONDER", "Oracle of Delphi")
				sim.world.tiles[at].wonder = k
				var near = sim.world.tiles[at].adj.filter(func(a): return plain(sim.world.tiles[a]))
				roads(at)
				near.sort_custom(func(a, b): return steepness(a) < steepness(b))
				city(near[0], pop, ["Palace", "Granary", "Market", "Temple", "City walls"])
				sim.world.tiles[at].owner = 0
			"crossing":
				roads(at)
				work(at, ["Farm", "", "Fort", "", "Farm"])
				sim.units.clear()
				for q in [["Companion", 0], ["Legion", 1], ["Catapult", 2]]:
					var side = sim.world.tiles[at].adj.filter(func(a): return plain(sim.world.tiles[a]))
					sim.spawn(0, q[0] if sim.UNITS.has(q[0]) else "Spearmen", at if q[1] == 0 else side[q[1]])
		var here = sim.world.tiles[at]
		for i in sim.world.tiles.size():
			if sim.world.tiles[i].p.dot(here.p) < 0.83: continue
			sim.p.seen[i] = true
			sim.p.vision[i] = true
		g.set_quality(int(env("QUALITY", 2)))
		var t0 = Time.get_ticks_msec()
		g.rebuild()
		g.fixed_hour = env("HOUR", 0.85)
		g.night_override = env("NIGHT", -1.0)
		# The camera stands on the downhill side.
		var east = Vector3.UP.cross(here.p).normalized()
		var north = here.p.cross(east)
		var low = here.adj[0]
		var fall = Vector3.ZERO
		for k in 24:
			var d = (east * cos(k * TAU / 24) + north * sin(k * TAU / 24))
			fall -= d * sim.world.landscape((here.p + d * 0.4 * sim.world.spacing).normalized(), at)[0]
		if kind == "harbor":
			fall = Vector3.ZERO
			for a in here.adj: if sim.world.tiles[a].water: fall += sim.world.tiles[a].p - here.p
		var head = atan2(fall.dot(east), -fall.dot(north)) + env("ROUND", 0.0)
		print(kind, " at ", at, " ", here.kind, " ", here.bio, " relief ", steepness(at), " build ms ", Time.get_ticks_msec() - t0)
		for view in text("VIEWS", "above,near,side").split(","):
			var set_ = {"wide": [4.2, 0.5], "above": [2.6, 0.42], "near": [1.25, 0.95], "side": [1.5, 1.2], "far": [6.0, 0.6], "orbit": [14.0, 0.1], "low": [0.7, 1.24]}[view]
			g.focus(at, true)
			g.orbit_return = false
			g.range_now = set_[0]
			g.distance = set_[0]
			g.tilt_override = set_[1]
			g.heading = head
			await process_frame
			var until = Time.get_ticks_msec() + int(env("FINE", 9000))
			var laid = -1
			while g.quality > 0 and Time.get_ticks_msec() < until:
				g.refine(400000)
				if g.fine_job == null and g.fine_tiles.size() == laid: break
				laid = g.fine_tiles.size()
			if kind == "crossing" and view != "above":
				# Catch the company halfway over.
				if sim.units.size() > 2: sim.units.remove_at(0)
				var u = sim.units[0]
				g.refresh_units()
				var road_ = g.scape.get("ways")
				var from = u.at
				if road_: for a in road_.course.get(at, {}): if road_.course[at][a][2].size(): from = a
				u.at = at
				g.refresh_units()
				g.walk(u, from)
				if g.troops.squads.has(u.uid):
					g.troops.squads[u.uid].time = env("MARCH", 0.62)
					Engine.time_scale = 0.01
			for n in int(env("FRAMES", 8)):
				for q in g.troops.squads.values() if g.get("troops") else []: if q.has("time"): q.time = env("MARCH", 0.62) - 0.01
				await process_frame
				if g.wood_job: g.woods_step(0)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://%s/%s_%s.jpg" % [name, kind, view], 0.92)
			# TURN_FRAMES pictures of one walk all the way round, for a clip. PART of PARTS shares them out.
			for n in int(env("TURN_FRAMES", 0)):
				if n % int(env("PARTS", 1)) != int(env("PART", 0)): continue
				g.heading = head + TAU * n / env("TURN_FRAMES", 0)
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("user://%s/%s_%s_%03d.jpg" % [name, kind, view, n], 0.92)
			print("  ", view, " fine ", g.fine_tiles.size(), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " prims ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
