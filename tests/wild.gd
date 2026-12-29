extends SceneTree
## The wild under the real camera: for each country a herd of its own among its trees and grass, still and on the move.
## OUT=/tmp/shots [SHOW=Forest:Deer,Savannah:Lions,Any:=Cattle] [NEAR=1.6], where =Cattle looks up a tile with that resource instead, and =Cattle! fences it in.
## xvfb-run -a -s "-screen 0 1440x810x24" godot --fixed-fps 30 --rendering-driver opengl3 --script tests/wild.gd
var app
var out = OS.get_environment("OUT")
func env(k, d): return OS.get_environment(k) if OS.get_environment(k) else d
func _initialize(): call_deferred("run")
func rest(n): for k in n: await process_frame
func shot(name, n = 3):
	RenderingServer.render_loop_enabled = true
	await rest(n)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.92)
	RenderingServer.render_loop_enabled = false
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(int(env("W", "1200")), int(env("H", "760")))
	RenderingServer.render_loop_enabled = false
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.choose(0)
	app.open("Setup")
	app.world_seed = int(env("SEED", "78"))
	app.launch()
	for n in 1500:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	app.arrive()
	app.calm = false
	app.quick = false
	app.cine_then = Callable()
	if app.cine: app.end_cinematic()
	app.close()
	var sim = app.sim
	var g = app.g
	g.motion = true
	g.quick = false
	g.cycle = false
	var w = sim.world
	sim.beasts.clear()
	for k in sim.REVEAL.values(): if k not in sim.p.tech: sim.p.tech.append(k)
	sim.turn = int(env("TURN", "18"))
	var show = Array(env("SHOW", "Forest:Deer,Taiga:Wolves,Savannah:Lions,Grassland:Bison,Jungle:Tiger,Tundra:Mammoth").split(","))
	for e in show:
		var bio = e.get_slice(":", 0)
		var kind = e.get_slice(":", 1).trim_suffix("!")
		var best = -1
		var most = -1
		for i in w.tiles.size():
			var t = w.tiles[i]
			# #6 is a natural wonder by its number, + a tile of sand beside the sea.
			if kind.begins_with("#"):
				if t.get("natural_id", -1) == int(kind.substr(1)) and (best < 0 or t.get("wonder_center", i) == i): best = i
				continue
			if kind == "+":
				if not t.water and t.form == "Coast" and (bio == "Any" or t.bio == bio) and absf(t.p.y) < 0.8:
					var seas = t.adj.filter(func(j): return w.tiles[j].water).size()
					if seas > most and seas < 5: most = seas; best = i
				continue
			if kind.begins_with("=") and t.res != kind.substr(1): continue
			if t.water or bio != "Any" and t.bio != bio or t.kind != "Plains" or t.river >= 0 or t.has("urban") or absf(t.p.y) > 0.86 or t.get("wonder", "") or sim.unit_at(i): continue
			var n = t.adj.filter(func(j): return w.tiles[j].bio == bio and not w.tiles[j].water).size() - 3 * int(t.adj.any(func(j): return w.tiles[j].kind in ["Mountains", "Volcano"]))
			if n > most: most = n; best = i
		if best < 0:
			print("no ", bio)
			continue
		var eyes = w.patch(best, 2).filter(func(j): return not w.tiles[j].water and j != best).map(func(j): return sim.spawn(0, "Scout", j))
		sim.refresh_vision(sim.p)
		for u in eyes: sim.units.erase(u)
		if e.ends_with("!"):
			w.tiles[best].improvement = "Pasture"
			w.tiles[best].owner = 0
		if not kind[0] in "=#+":
			w.tiles[best].res = ""
			sim.Wildlife.add(sim, kind, best)
		app.update_map(true)
		g.scape.stock()
		app.chosen = -1
		g.focus(best)
		g.distance = float(env("NEAR", "1.6"))
		await rest(int(env("REST", "70")))
		app.close()
		g.mark(-1)
		for c in app.get_children(): if c is CanvasLayer or c is Control: c.visible = false
		await shot(bio + "-" + kind.trim_prefix("="), 4)
		print(e, " prims ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	print("done")
	OS.kill(OS.get_process_id())
