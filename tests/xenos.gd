extends SceneTree
## Every kind of alien leader on the stage that human leaders have.
## OUT=/tmp/shots xvfb-run -a godot --path . --fixed-fps 60 --script tests/xenos.gd   ONLY=Radial,Swarm limits it, MOOD=Talk picks what they do.
func _initialize():
	call_deferred("run")
	create_timer(300.0).timeout.connect(func(): print("TIMED OUT"); quit(1))
func run():
	root.size = Vector2i(1440, 810)
	var out = OS.get_environment("OUT") if OS.get_environment("OUT") else "user://"
	var only = OS.get_environment("ONLY").split(",", false)
	var mood = OS.get_environment("MOOD") if OS.get_environment("MOOD") else "Talk"
	RenderingServer.render_loop_enabled = false
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	var sim = app.sim
	app.calm = true
	for base in sim.Aliens.ALL_BASES if "ALL_BASES" in sim.Aliens else sim.Starfolk.ALL_BASES:
		if only and base not in only: continue
		var look = sim.Aliens.species(sim, {"name": "Test " + base, "base": base})
		var key = app.Xeno.cast("Test " + base, look, app.Xeno.VOICE, sim.Aliens.wild(sim, "Test " + base))
		var hold = Control.new()
		app.hud.add_child(hold)
		app.modal = "Audience"
		app.stage_view(hold, 1440, 810, key)
		for n in 200:
			await process_frame
			if app.stages.has(key): break
		assert(app.stages.has(key))
		for a in ["Idle", "Talk", "Greet", "Work", "Pleased", "Angry"]: assert(app.court_anim.has_animation(a))
		if DisplayServer.get_name() != "headless":
			app.court_anim.play(mood)
			app.court_anim.seek(1.3, true)
			RenderingServer.render_loop_enabled = true
			for n in 4: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(out.path_join("xeno_%s.jpg" % base), 0.88)
			RenderingServer.render_loop_enabled = false
		hold.queue_free()
		print("STAGED ", base)
	print("PASS • xenos")
	quit()
