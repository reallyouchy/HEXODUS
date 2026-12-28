extends "res://tests/ages_shots.gd"
## Resources side by side on their own ground, to compare their sizes:
## RES="Crabs,Fish" DIST=1.6 AGE=2 OUT=/tmp/res xvfb-run -a -s "-screen 0 1440x810x24" godot --rendering-driver opengl3 --path . --script tests/deposit_shots.gd
func run():
	await begin()
	var sim = app.sim
	var w = sim.world
	var kinds = Array(OS.get_environment("RES").split(","))
	know(sim.p, int(OS.get_environment("AGE")) if OS.has_environment("AGE") else 2)
	var wet = OS.has_environment("SEA")
	var bios = OS.get_environment("BIO").split(",") if OS.has_environment("BIO") else ["Grassland", "Savannah"]
	var fits = func(j):
		var t = w.tiles[j]
		if t.owner >= 0 or t.has("natural_id"): return false
		return t.kind == "Shallow ocean" and t.bio != "Sea ice" if wet else t.kind == "Plains" and t.river < 0 and not t.water and t.bio in bios
	var best = -1
	var most = -1
	for i in w.tiles.size():
		if absf(w.tiles[i].p.y) > 0.7 or not fits.call(i): continue
		var n = w.patch(i, 2).filter(fits).size()
		if n > most:
			most = n
			best = i
	var spots = w.patch(best, 2).filter(fits)
	for j in w.patch(best, 3): w.tiles[j].res = ""
	for k in mini(kinds.size(), spots.size()):
		w.tiles[spots[k]].res = kinds[k]
		if OS.has_environment("WORK"): w.tiles[spots[k]].improvement = OS.get_environment("WORK")
		print("RES ", kinds[k], " ", spots[k])
	for j in w.patch(best, 5):
		sim.p.seen[j] = true
		sim.p.vision[j] = true
	app.update_map(true)
	app.g.cycle = false
	app.g.focus(best, true)
	var far = float(OS.get_environment("DIST")) if OS.has_environment("DIST") else 1.8
	app.g.distance = far
	app.g.range_now = far
	app.select(-1, false)
	app.hud.visible = false
	app.atlas.visible = false
	await settled_view(app.g, 200)
	RenderingServer.render_loop_enabled = true
	for n in 4: await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(OS.get_environment("OUT"))
	root.get_texture().get_image().save_jpg(OS.get_environment("OUT") + "/%s.jpg" % OS.get_environment("NAME"), 0.92)
	print("SHOT ", OS.get_environment("NAME"))
	quit()
