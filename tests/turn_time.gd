extends SceneTree
## How long the others take over a turn in the heaviest scenario with pictures on, on a computer without a graphics card.
## xvfb-run -a -s "-screen 0 1440x810x24" godot --rendering-driver opengl3 --script tests/turn_time.gd
func _initialize(): call_deferred("run")
func run():
	root.size = Vector2i(1440, 810)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.play_scenario("res://scenarios/%s.json" % (OS.get_environment("WORLD") if OS.has_environment("WORLD") else "saladin"), "story", true)
	while app.mode != "play": await process_frame
	for i in 4: await process_frame
	app.staged_turns = not OS.has_environment("PLAIN")
	for k in 2:
		var turn = app.sim.turn
		var began = Time.get_ticks_msec()
		var frames = get_frame()
		await app.next_turn()
		while app.sim.turn == turn: await process_frame
		print("turn %d took %.1f s, %d pictures" % [turn, (Time.get_ticks_msec() - began) / 1000.0, get_frame() - frames])
	quit()
