extends "res://tests/v50_shots.gd"
## Pictures of what 0.51 changed.
## OUT=/tmp/shots SHOTS=res,prophet xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 60 --path . --rendering-driver opengl3 --script tests/v51_shots.gd
## The same start as in the older tests, on a map that stays the same when SEED is given.
func begin(opts):
	if not OS.has_environment("SEED"): return await start(opts)
	for k in opts: app.set(k, opts[k])
	app.unpicked = false
	app.open("Setup")
	app.world_seed = int(OS.get_environment("SEED"))
	app.last_seed = -1
	if OS.get_environment("KINDS") == "Okavango": app.wonders_drawn = false; app.wanted = [51]
	app.start_campaign()
	for i in 4000:
		await process_frame
		if app.gate: app.gate = false
		if app.mode == "zoom": app.clock = 9.0
		if app.mode == "play": break
	app.quick = true
	app.calm = true
	await wait(20)
	print("map ", app.sim.world.world_seed)
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1440, 810)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await wait(5)
	app.show_title()
	RenderingServer.render_loop_enabled = false
	await begin({"map_size": 1, "seats": [0, 1, 2, 3]})
	var sim = app.sim
	var p = sim.p
	var w = sim.world
	for k in sim.lore.order: if sim.lore.nodes[k].age <= 12 and k not in p.tech: p.tech.append(k)
	p.age = 6
	if want("res"):
		var scape = app.g.scape
		var RES = sim.Works.RES
		var none = {}
		var have = {}
		for i in w.tiles.size():
			var t = w.tiles[i]
			var res = sim.shown_res(t)
			if not res or t.get("natural_id", 0) > 0: continue
			have[res] = have.get(res, 0) + 1
			var got = []
			scape.deposit(i, t, res, got)
			if got.is_empty(): none[res] = none.get(res, []) + [[i, t.kind, t.bio]]
		print("on the map ", have)
		print("nothing drawn for ", none)
		print("no kind of model: ", RES.keys().filter(func(k): return not scape.meshes.has(k) and k not in ["Cattle", "Sheep", "Horses", "Furs", "Deer", "Bison", "Boar", "Gazelle", "Reindeer"]))
		print("codes ", RES.size(), " absent on map ", RES.keys().filter(func(k): return not have.has(k)))
		var bare = {}
		var dry = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Hills" and w.tiles[i].river < 0 and not w.tiles[i].has("natural_id")).slice(0, 12) + range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Plains" and w.tiles[i].river < 0 and not w.tiles[i].has("natural_id")).slice(0, 12)
		var sea = range(w.tiles.size()).filter(func(i): return w.tiles[i].kind == "Shallow ocean").slice(0, 6)
		for k in RES: for worked in [false, true]: for i in (sea if RES[k][6] == "Fishing boats" else dry):
			var t = w.tiles[i]
			var was = [t.res, t.improvement, t.get("struck", false)]
			t.res = k
			t.struck = true
			t.improvement = RES[k][6] if worked else ""
			var got = []
			scape.compose(i, got, {}, {})
			var names = {}
			for e in got: names[e[0]] = true
			var own = ["Seep", "Timber", "Stump", "Derrick"] if k in ["Oil", "Wood"] else [k, "Gems", "Quarry pit", "Blocks"] if k in ["Stone", "Marble"] else [k]
			var beasts = {"Cattle": ["~Aurochs", "~Cow"], "Sheep": ["~Mouflon", "~Sheep"], "Horses": ["~Wild horses", "~Horse"], "Furs": ["~Fox"], "Deer": ["~Hind", "~Deer"], "Bison": ["~Bison"], "Boar": ["~Boar"], "Gazelle": ["~Gazelle"], "Reindeer": ["~Reindeer"]}
			own += beasts.get(k, []) + (["~" + scape.CREATURE[k][0]] if scape.CREATURE.has(k) else [])
			if not own.any(func(n): return names.has(n)):
				var tag = k + ("+" + RES[k][6] if worked else "")
				bare[tag] = [bare.get(tag, [0])[0] + 1, names.keys()]
			t.res = was[0]
			t.improvement = was[1]
			t.struck = was[2]
		print("tiles without a sign of it: ")
		for k in bare: print("   ", k, " ", bare[k])
	print("found: ", sim.found(sim.troops(0)[0]))
	var c = sim.towns(0)[0]
	c.pop = 6
	c.people = 6.0
	p.stock.Gold = 90
	if want("prophet"):
		p.faith = ""
		sim.Greats.claim(sim, p, "Zoroaster")
		app.update_map(true)
		var u = sim.troops(0).filter(func(v): return v.get("person", "") == "Zoroaster")[0]
		app.modal = ""
		app.focus_unit(u)
		await wait(10)
		await shot("prophet")
		print("panel ", app.hud.find_child("UnitCommands", true, false) != null, " '", sim.person_ready(u), "'")
		app.use_person("Zoroaster")
		await wait(5)
		await shot("rites_blocked")
		if "Temple" not in c.built: c.built.append("Temple")
		u.at = c.at
		app.modal = ""
		app.actor = u
		u.mp = 2
		app.person_act()
		var mark = sim.Faiths.MARKS.keys().filter(func(k): return not sim.Faiths.MARKS[k][1])[0]
		app.pick_rite("mark", mark)
		app.rite.belief = sim.Faiths.BELIEFS.keys().filter(func(k): return sim.Faiths.tier(k) == 1)[0]
		app.rite.site = sim.Faiths.SITES.keys()[0]
		app.rite.unit = sim.Faiths.UNITS.keys()[0]
		app.rebuild()
		await wait(5)
		await shot("rites_open")
		app.found_faith()
		print("faith: '", p.faith, "'")
		app.faith_tab = 1
		app.open("Religion")
		await wait(10)
		await shot("relics")
		app.close()
	if want("buy"):
		app.modal = ""
		app.actor = null
		app.paying = true
		c.camp = false
		c.roving = false
		p.stock.Gold = 60
		c.pop = 3
		c.people = 3.0
		c.erase("land")
		sim.claim_land()
		app.focus_city(c)
		app.g.distance = 4.2
		app.g.range_now = 4.2
		await wait(100)
		app.g.distance = 6.5
		app.g.range_now = 6.5
		await wait(100)
		app.rebuild()
		print("prices ", app.atlas.land_marks, " ", sim.border_choices(c).size())
		await shot("buy")
	if want("table"):
		for o in sim.players.slice(1): 
			sim.Sparks
			for k in ["Wood", "Stone", "Copper"]: o.stock[k] = 30
			for k in ["Wood", "Stone", "Copper"]: p.stock[k] = 30
		app.partner = 1
		app.bargaining = true
		app.open("Diplomacy") if false else null
		app.open("Audience")
		app.bargaining = true
		app.rebuild()
		await wait(20)
		var box = app.find_child("Amount_give_Wood", true, false)
		if box:
			box.grab_focus()
			for ch in ["1", "7"]:
				var e = InputEventKey.new()
				e.keycode = ch.unicode_at(0)
				e.unicode = ch.unicode_at(0)
				e.pressed = true
				root.push_input(e)
				await wait(4)
		print("typed ", app.table.deal if app.table else null, " focus ", root.gui_get_focus_owner())
		await shot("table")
	if want("ores"):
		app.modal = ""
		app.actor = null
		app.select(-1, false)
		var fits = func(j): return w.tiles[j].kind in ["Plains", "Hills"] and w.tiles[j].river < 0 and w.tiles[j].bio in ["Grassland", "Savannah", "Steppe", "Desert"] and not w.tiles[j].has("natural_id")
		var best = 0
		var most = 0
		for i in w.tiles.size():
			var n = w.patch(i, 2).filter(fits).size()
			if n > most:
				most = n
				best = i
		var spots = w.patch(best, 2).filter(fits)
		var ORE = ["Gold", "Diamonds", "Iron", "Emeralds", "Copper", "Rubies", "Coal", "Sapphires", "Silver", "Jade", "Tin", "Opals", "Uranium", "Aluminium", "Oil", "Obsidian", "Amber", "Meteorite"]
		for j in w.patch(best, 4):
			w.tiles[j].res = ""
			p.seen[j] = true
			p.vision[j] = true
		for n in mini(ORE.size(), spots.size()):
			w.tiles[spots[n]].res = ORE[n]
			w.tiles[spots[n]].struck = true
			if n % 2 == 0: w.tiles[spots[n]].improvement = sim.Works.RES[ORE[n]][6]
		app.update_map(true)
		app.g.cycle = false
		app.g.focus(best, true)
		app.g.distance = 2.2
		app.g.range_now = 2.2
		await wait(150)
		await shot("ores")
	if want("banks"):
		app.modal = ""
		app.actor = null
		app.select(-1, false)
		app.g.cycle = false
		app.hud.visible = false
		var green = {"oasis": func(t): return t.get("oasis", false), "great_river": func(t): return t.bio == "Desert" and t.kind == "Plains" and t.get("navigable", false), "river": func(t): return t.bio == "Desert" and t.kind == "Plains" and t.river >= 0 and not t.get("navigable", false), "wetland": func(t): return t.bio in sim.Planet.WETLANDS and not t.water}
		for k in green:
			var at = range(w.tiles.size()).filter(func(i): return green[k].call(w.tiles[i]))
			if at.is_empty():
				print("no ", k)
				continue
			at = at[int(OS.get_environment("PICK")) % at.size()] if OS.has_environment("PICK") else at[at.size() / 2]
			for j in w.patch(at, 5):
				p.seen[j] = true
				p.vision[j] = true
			app.update_map(true)
			app.g.focus(at, true)
			app.g.distance = 2.6
			app.g.range_now = 2.6
			await wait(700)
			await shot(k)
		app.hud.visible = true
	if want("camp"):
		var rng = RandomNumberGenerator.new()
		for n in 30: if not sim.beasts.any(func(x): return x.kind == "Barbarian camp"): sim.Hordes.pitch(sim, rng, 6)
		var b = sim.beasts.filter(func(x): return x.kind == "Barbarian camp")
		if b:
			for j in w.patch(b[0].at, 4):
				p.seen[j] = true
				p.vision[j] = true
			app.update_map(true)
			app.g.focus(b[0].at, true)
			app.g.distance = 2.6
			app.g.range_now = 2.6
			await wait(120)
			await shot("camp")
		else: print("no camp")
	if want("places"):
		app.modal = ""
		app.actor = null
		app.paying = false
		c.camp = false
		c.pop = 4
		c.people = 4.0
		c.erase("land")
		sim.claim_land()
		app.city_tab = "Population"
		app.focus_city(c)
		await wait(90)
		app.city_tab = "Population"
		app.rebuild()
		await wait(20)
		var best = c.at
		for i in sim.work(c): if i != c.at and sim.Gifts.parts(sim, c, i).size() >= (sim.Gifts.parts(sim, c, best).size() if best != c.at else 0): best = i
		for i in [c.at, best]:
			app.atlas.last_mouse = app.g.screen(i, 0.1)
			var e = InputEventMouseMotion.new()
			e.position = app.g.screen(i, 0.1)
			root.push_input(e)
			Input.warp_mouse(e.position)
			await wait(20)
			await shot("place_centre" if i == c.at else "place_tile")
			print("told ", app.atlas.told)
	if want("mouths"):
		app.modal = ""
		app.actor = null
		app.select(-1, false)
		app.g.cycle = false
		app.hud.visible = false
		for k in (OS.get_environment("KINDS").split(",") if OS.has_environment("KINDS") else ["Wetland", "Lake", "Estuary", "Delta"]):
			for wide in [true, false]:
				var at = range(w.tiles.size()).filter(func(i): return w.tiles[i].river >= 0 and w.tiles[i].get("outlet", "") == ("Wetland" if k == "Okavango" else k) and (w.tiles[w.tiles[i].river].get("natural_id", 0) == 51) == (k == "Okavango") and w.tiles[i].get("navigable", false) == wide and w.tiles[i].heat > 0.3 and not w.tiles[i].has("natural_id"))
				var label = "mouth_%s_%s" % [k, "wide" if wide else "small"]
				if at.is_empty():
					print("no ", label)
					continue
				at = at[at.size() / 2]
				for j in w.patch(at, 4):
					p.seen[j] = true
					p.vision[j] = true
				app.update_map(true)
				app.g.focus(w.tiles[at].river, true)
				app.g.distance = 2.7 if k in ["Wetland", "Okavango"] else 2.0
				app.g.range_now = app.g.distance
				if OS.has_environment("COUNT"):
					print("has ", label)
					continue
				await wait(450)
				app.atlas.visible = false
				await shot(label)
				app.atlas.visible = true
				print("tile ", at)
		app.hud.visible = true
	quit()
