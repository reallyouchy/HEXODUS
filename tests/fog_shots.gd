extends "res://tests/v51_shots.gd"
## Pictures of the edge of the unexplored land: near, low, turned, high, from orbit, and by night.
## OUT=/tmp/shots SHOTS=near,low,side,mid,far,globe,night,part xvfb-run -a -s "-screen 0 1280x720x24" godot --fixed-fps 60 --path . --rendering-driver opengl3 --script tests/fog_shots.gd
func view(name, distance, tilt, heading, at, night = -1.0):
	if not want(name) and name != "aim": return
	var g = app.g
	g.focus(at, true)
	g.distance = distance
	g.range_now = distance
	g.tilt_override = tilt
	g.heading = heading
	g.orbit_return = false
	g.night_override = night
	await wait(40)
	await shot(name)
	print(name, " ms triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " calls ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
func run():
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280, 720)
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await wait(5)
	app.show_title()
	RenderingServer.render_loop_enabled = false
	await begin({"map_size": int(OS.get_environment("SIZE")) if OS.has_environment("SIZE") else 1, "seats": [0, 1, 2, 3]})
	var g = app.g
	var w = app.sim.world
	var p = app.sim.p
	var home = app.sim.troops(p.id)[0].at
	app.quick = false
	for i in w.patch(home, 4): if (i * 7) % 11 < 9 or w.near(home, i) < 3: p.seen[i] = true
	p.vision.clear()
	for i in w.patch(home, 2): p.vision[i] = true
	g.refresh_fog()
	await wait(120)
	app.hud.visible = OS.has_environment("HUD")
	var rim = w.patch(home, 4).filter(func(i): return p.seen.has(i) and w.near(home, i) >= 3)[4]
	await view("edge", 4.9, -1.0, 0.0, rim)
	await view("edge_low", 3.4, 1.15, 0.8, rim)
	await view("edge_back", 5.5, 0.9, 2.6, rim)
	await view("edge_night", 4.9, 0.9, 2.6, rim, 1.0)
	await view("edge_dusk", 4.4, 0.95, -0.6, rim, 0.5)
	await view("near", 4.9, -1.0, 0.0, home)
	await view("low", 3.2, 1.2, 0.0, home)
	await view("side", 4.2, 1.0, 2.1, home)
	await view("mid", 8.0, -1.0, 0.0, home)
	await view("far", 14.0, -1.0, 0.0, home)
	await view("globe", 26.0, -1.0, 0.0, home)
	await view("dusk", 4.2, 0.9, -1.2, home, 0.45)
	await view("night", 4.9, -1.0, 0.0, home, 1.0)
	if want("storm") or want("sky") or want("sky_far") or want("sky_night"):
		# Both kinds of cloud together: fair weather, then rain, thunder and snow, beside the undiscovered land.
		for i in w.patch(home, 6): if w.near(home, i) < 5 or (i * 7) % 11 < 6: p.seen[i] = true
		g.reveal_now()
		g.refresh_fog()
		await wait(200)
		print("map known ", p.seen.size(), " laid ", g.shown.size(), " waiting ", g.queue.size(), " touched ", g.touched.size())
		await view("sky", 5.5, 1.12, 0.6, rim)
		await view("sky_far", 17.0, -1.0, 0.0, home)
		await view("sky_night", 5.5, 1.12, 0.6, rim, 1.0)
		if want("storm"):
			# Rain on the left, thunder on the right, over known land in the middle distance.
			await view("aim", 7.0, 1.0, 0.6, home)
			var data = [[], []]
			for q in [[Vector2(330, 250), 0.0], [Vector2(900, 240), 1.0]]:
				var v = w.tiles[g.pick(q[0])].p
				data[0].append(Vector4(v.x, v.y, v.z, 0.09))
				data[1].append(q[1])
			g.clouds.set_fronts(data)
			await wait(300)
			await view("storm", 7.0, 1.0, 0.6, home)
			await view("storm_far", 15.0, -1.0, 0.0, home)
			await view("storm_night", 7.0, 1.0, 0.6, home, 1.0)
	if want("part"):
		# The moment new land is found: pictures while the cloud draws back, and how long the work took.
		await view("part0", 6.0, -1.0, 0.0, rim)
		for i in w.patch(rim, 2): p.seen[i] = true
		g.motion = true
		g.catch_up()
		var t0 = Time.get_ticks_usec()
		g.paint()
		print("edge redrawn in ", (Time.get_ticks_usec() - t0) / 1000.0, " ms on ", w.tiles.size(), " tiles, shift ", g.shift)
		for k in 4:
			while g.shift < 0.25 * (k + 1): await process_frame
			await shot("part%d" % (k + 1))
		t0 = Time.get_ticks_usec()
		g.build_bank()
		print("cloud heads built in ", (Time.get_ticks_usec() - t0) / 1000.0, " ms, ", g.heads.size())
	for i in 40: await process_frame
	quit()
