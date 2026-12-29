extends SceneTree
## Opens the map, every window and every space map, and lists text, buttons and panels that lie over each other,
## and text cut short by its own box. ONLY=word limits it to screens with that word in their name, OUT=folder keeps
## a picture of each screen that has a fault.
## xvfb-run -a godot --path . --fixed-fps 60 --rendering-driver opengl3 --script tests/overlaps.gd
const SLACK = 4.0
var app
var faults = 0
var out = OS.get_environment("OUT")
var only = OS.get_environment("ONLY")

func _initialize():
	call_deferred("run")
	create_timer(1800.0).timeout.connect(func(): print("TIMED OUT"); quit(1))

func rest(n): for k in n: await process_frame

## The part of a control that shows, cut to whatever clips it.
func shown(c):
	var r = c.get_global_rect()
	var up = c.get_parent()
	while up is Control:
		if up.clip_contents or up is ScrollContainer: r = r.intersection(up.get_global_rect())
		up = up.get_parent()
	return r

## Where the words of a label are, not the box they were given.
func words(l):
	var r = l.get_global_rect()
	# Pages that zoom, like the knowledge tree, shrink their words with them.
	var zoom = l.get_global_transform().get_scale().x
	if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
		var tall = l.get_line_count() * l.get_line_height() * zoom
		var top = [0.0, (r.size.y - tall) / 2.0, r.size.y - tall, 0.0][l.vertical_alignment]
		return Rect2(r.position + Vector2(0, max(0.0, top)), Vector2(r.size.x, tall))
	var size = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")) * zoom
	var left = [0.0, (r.size.x - size.x) / 2.0, r.size.x - size.x, 0.0][l.horizontal_alignment]
	return Rect2(r.position + Vector2(left, (r.size.y - size.y) / 2.0), size)

func gather(node, root_, into):
	for c in node.get_children():
		if c is CanvasItem and not c.visible: continue
		var top = root_ if root_ else c
		if c is Label and c.text.strip_edges() and c.modulate.a > 0.05: into.labels.append([c, top])
		elif c is Button: into.buttons.append([c, top])
		gather(c, top, into)

func overlap(a, b):
	var i = a.intersection(b)
	return i.size.x > SLACK and i.size.y > SLACK

func said(c):
	var t = c.text if c.text else c.tooltip_text
	if t == "" and c is Button: for l in c.find_children("*", "Label", true, false): t += l.text + " "
	return "'%s'" % t.replace("\n", " ").left(44)

func check(name):
	if only and not name.containsn(only): return
	await rest(3)
	var found = {}
	var got = {"labels": [], "buttons": []}
	gather(app.hud, null, got)
	var screen = Rect2(0, 0, 1440, 810)
	var spots = []
	for e in got.labels:
		var l = e[0]
		var w = words(l)
		var seen = shown(l)
		if not seen.has_area(): continue
		var box = l.get_global_rect()
		# Words that end in dots say so, and give the rest in their tooltip.
		if l.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING and (l.clip_text or l.autowrap_mode != TextServer.AUTOWRAP_OFF):
			if w.size.x > box.size.x + 2 or l.autowrap_mode != TextServer.AUTOWRAP_OFF and l.get_visible_line_count() < l.get_line_count():
				found["CUT   %s needs %d x %d, has %d x %d" % [said(l), w.size.x, w.size.y, box.size.x, box.size.y]] = 1
		var clear = w.intersection(seen)
		# Lines keep room for tails and accents that seldom touch.
		if clear.has_area(): spots.append([clear.grow_individual(0, -clear.size.y * 0.16, 0, -clear.size.y * 0.16), e])
		if not screen.grow(1).encloses(clear): found["OFF   %s" % said(l)] = 1
	for a in spots.size(): for b in range(a + 1, spots.size()):
		if spots[a][1][1] == spots[b][1][1] and overlap(spots[a][0], spots[b][0]):
			found["TEXT  %s over %s at %s" % [said(spots[b][1][0]), said(spots[a][1][0]), spots[b][0].position.round()]] = 1
	for e in got.buttons:
		var b = e[0]
		if b.text and b.clip_text:
			var need = b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
			if need > b.size.x - b.get_theme_stylebox("normal").get_minimum_size().x + 1 and b.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING: found["CUT   button %s needs %d, has %d" % [said(b), need, b.size.x]] = 1
	for a in got.buttons.size(): for b in range(a + 1, got.buttons.size()):
		var p = got.buttons[a]
		var q = got.buttons[b]
		if p[1] != q[1] and p[1] is Panel and q[1] is Panel: continue
		if p[0].is_ancestor_of(q[0]) or q[0].is_ancestor_of(p[0]): continue
		if overlap(shown(p[0]), shown(q[0])): found["PRESS %s over %s at %s" % [said(q[0]), said(p[0]), shown(q[0]).position.round()]] = 1
	# Text that belongs to one thing on a button that belongs to another.
	for s in spots: for e in got.buttons:
		if e[0].is_ancestor_of(s[1][0]) or s[1][1] != e[1]: continue
		if s[1][0].get_index() > e[0].get_index() and s[1][0].get_parent() == e[0].get_parent() and shown(e[0]).encloses(s[0]): continue
		# The headings of the ages stay in place while the tree moves behind them, and nothing shows through.
		var bar = s[1][0].get_parent()
		if bar is ColorRect and bar.color.a == 1.0 and bar.get_parent() == e[0].get_parent() and bar.get_index() > e[0].get_index(): continue
		if overlap(s[0], shown(e[0])): found["WORDS %s across button %s at %s" % [said(s[1][0]), said(e[0]), s[0].position.round()]] = 1
	var tops = app.hud.get_children().filter(func(c): return c is Control and c.visible and (c is Panel or c is Button) and c.get_global_rect().size != screen.size)
	for a in tops.size(): for b in range(a + 1, tops.size()):
		var x = tops[a].get_global_rect()
		var y = tops[b].get_global_rect()
		if overlap(x, y) and not x.encloses(y) and not y.encloses(x): found["PANEL %s %s over %s %s" % [y, about(tops[b]), x, about(tops[a])]] = 1
	for c in tops: if not screen.grow(1).encloses(c.get_global_rect()): found["OFF   panel %s %s" % [c.get_global_rect(), about(c)]] = 1
	print("== ", name, "   ", found.size())
	for k in found: print("   ", k)
	faults += found.size()
	if out and found: await picture(name)

func about(c):
	if c is Button: return said(c)
	for l in c.find_children("*", "Label", true, false): if l.text: return "[%s]" % l.text.left(30)
	return "[panel]"

func picture(name):
	RenderingServer.render_loop_enabled = true
	await rest(5)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name.replace(" ", "_").replace("/", "_") + ".jpg"), 0.85)
	RenderingServer.render_loop_enabled = false

func window(name, ready_ = null):
	if ready_: ready_.call()
	app.open(name)
	await check(name)
	app.close()

func land(tag):
	var sim = app.sim
	app.select(-1)
	app.settle = null
	app.rebuild()
	await check(tag + " map")
	app.study_open = true
	app.rebuild()
	await check(tag + " research list")
	app.g.lens = 4
	app.rebuild()
	await check(tag + " research list with hazards")
	app.map_opts = true
	app.rebuild()
	await check(tag + " research list with map_opts")
	app.map_opts = false
	app.study_open = false
	for k in app.LENSES.size():
		app.g.lens = k
		app.rebuild()
		await check(tag + " lens " + app.LENSES[k])
	app.g.lens = 4
	for open_ in ["map_opts", "lens_open"]:
		app.set(open_, true)
		app.rebuild()
		await check(tag + " hazards with " + open_)
		app.set(open_, false)
	app.g.lens = 0
	var c = sim.towns(0)[0]
	for tab in ["Production", "Population", "Trade"]:
		app.settle = c
		app.city_tab = tab
		app.g.lens = 4 if tab == "Trade" else 0
		app.rebuild()
		await check(tag + " city " + tab)
		app.set("map_opts" if tab == "Trade" else "lens_open", true)
		app.rebuild()
		await check(tag + " city " + tab + " with menu")
		app.map_opts = false
		app.lens_open = false
	app.g.lens = 0
	app.settle = null
	var kinds = {}
	for u in sim.units: if u.owner == 0 and not kinds.has(u.kind):
		kinds[u.kind] = true
		app.actor = u
		app.rebuild()
		await check(tag + " unit " + u.kind)
	app.select(-1)

func run():
	root.size = Vector2i(1440, 810)
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	await check("title")
	app.unpicked = false
	app.open("Setup")
	for tab in 5:
		app.setup_tab = tab
		app.rebuild()
		await check("Setup %d" % tab)
	app.launch()
	for n in 4000:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	var sim = app.sim
	var p = sim.p
	app.calm = true
	app.debug_on = false
	p.tech = ["Hunting & Gathering", "Stone Tools", "Fire"]
	for u in sim.units.filter(func(u): return u.owner == 0): if sim.towns(0).is_empty(): sim.found(u)
	app.close()
	await land("early")
	# Late: everything known, a grown city, one of each sort of unit, and everyone met.
	app.dbg_rich()
	p.tech = sim.lore.order.duplicate()
	p.age = 12
	var c = sim.towns(0)[0]
	c.pop = 16
	for k in ["Scout", "Archeologist", "Merchant", "Settler", "Bomber", "Missile cruiser", "Artillery", "Worker"]: if sim.UNITS.has(k): sim.spawn(0, k, c.at)
	app.dbg_reveal()
	app.close()
	await land("late")
	for tab in ["Government", "Governors"]:
		app.gov_tab = tab
		await window("Government")
	app.gov_tab = "Government"
	for name in ["Knowledge", "Culture", "Religion", "Diplomacy", "Self", "Production", "Field Guide", "Menu", "Visuals", "Report", "Chronicle", "Map", "Intelligence", "Congress", "Companies", "Saves", "Legends", "Museum", "Environment", "World coin", "Economy", "Currency"]:
		app.settle = c if name == "Production" else null
		await window(name)
	app.settle = null
	for who in [1, sim.players.size()]:
		app.audience_for(who)
		await check("Audience %d" % who)
		app.close()
	app.close()
	app.dbg_space()
	for map in ["solar", "galaxy", "cosmos"]:
		app.call("open_" + map)
		assert(app.mode == map)
		app.rebuild()
		await check("space " + map)
		var at = sim.system.bodies[2].name if map == "solar" else sim.galaxy.systems[sim.galaxy.home].name if map == "galaxy" else "Home galaxy"
		app.pick_place(at)
		for tab in ["Production", "Population", "Trade"]:
			app.city_tab = tab
			app.rebuild()
			await check("space %s place %s" % [map, tab])
			app.debug_on = true
			app.rebuild()
			await check("space %s debug" % map)
			app.debug_on = false
		# Craft in hand of every kind that has orders of its own, with a full column of notices beside the stockpile.
		app.city_tab = "Production"
		p.notes = range(12).map(func(n): return [sim.turn - n % 4, ["Your people discovered Fire", "War was declared", "A new wonder stands", "A trade route opened"][n % 4], -1])
		var scale = app.scale_now()
		for k in ["Merchant", "Settler", "Archeologist", {"solar": "Orbital fleet", "galaxy": "Star cruiser", "cosmos": "Void dreadnought"}[map], sim.Armada.arsenal(sim, scale)[0]]:
			app.SpaceDebug.spawn(app, 0, k, scale, at)
			app.pick_fleet(p.realm.fleet.back().unit.uid)
			app.pick_place(at)
			await check("space %s unit %s" % [map, k])
		for k in {"solar": ["World gate"], "galaxy": ["Star gate"], "cosmos": ["Filament gate"]}[map]:
			var other = sim.Armada.places(sim, scale, at).filter(func(x): return x != at and not sim.Realms.home(sim, x))[0]
			app.SpaceDebug.own(sim, p, scale, other)
			for x in [at, other]: app.SpaceDebug.raise(sim, p, x, k)
			app.gate_open = true
			app.rebuild()
			await check("space %s gate" % map)
			app.gate_open = false
		app.pick_fleet(-1)
	# The small powers and empires of space speak in the same window as everyone else.
	var F = sim.Starfolk
	for kind in ["empire", "port", "corsair"]:
		var name = F.ours(sim, "stellar").filter(func(n): return F.row(sim, n).kind == kind)
		if name.is_empty(): continue
		app.SpaceDebug.meet(sim, p, name[0])
		app.audience_for(F.id_of(sim, name[0]))
		await check("Audience " + kind)
		app.close()
	await window("Intelligence")
	await window("Diplomacy")
	app.leave_solar()
	app.debug_on = true
	app.rebuild()
	await check("debug on the ground")
	print("%s • %d overlaps" % ["PASS" if faults == 0 else "FOUND", faults])
	quit(0 if faults == 0 else 1)
