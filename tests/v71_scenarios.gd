extends SceneTree
## Turns of a scenario, to see that none of them ends in an error. SC=saladin N=2
func _initialize(): call_deferred("run")
func run():
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	for n in 5: await process_frame
	app.play_scenario("res://scenarios/%s.json" % OS.get_environment("SC"), "story", true)
	while app.mode != "play": await process_frame
	for n in 4: await process_frame
	print("CHECK in ", app.sim.players.size())
	for k in int(OS.get_environment("N")):
		var turn = app.sim.turn
		await app.next_turn()
		for i in 3000:
			if app.sim.turn > turn: break
			await process_frame
		print("CHECK turn ", app.sim.turn)
	quit()
