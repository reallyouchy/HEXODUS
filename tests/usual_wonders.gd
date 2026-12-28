extends SceneTree
## A new game holds seven natural wonders drawn at random on a standard world, until someone chooses by hand.
func _initialize(): call_deferred("run")
func run():
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	var draws = {}
	for i in 6:
		app.open("Setup")
		assert(app.map_size == 2 and app.wanted.size() == 7)
		var d = app.wanted.duplicate()
		d.sort()
		draws[str(d)] = 1
	assert(draws.size() > 1)
	for row in [[0, 2], [1, 4], [3, 12], [4, 18], [2, 7]]:
		app.map_size = row[0]
		app.usual_draw()
		assert(app.wanted.size() == row[1])
	app.toggle_wonder(app.wanted[0])
	var kept = app.wanted.duplicate()
	app.map_size = 3
	app.usual_draw()
	app.open("Setup")
	assert(app.wanted == kept and kept.size() == 6)
	app.map_size = 2
	app.some_wonders(app.usual_wonders())
	app.launch()
	var held = app.sim.world.naturals.size()
	print("the standard world holds ", held, " wonders of ", app.wanted.size())
	assert(held > 0 and held <= 7)
	print("PASS • seven random wonders on a standard world")
	app.queue_free()
	for i in 4: await process_frame
	quit()
