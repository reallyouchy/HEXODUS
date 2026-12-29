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
		assert(app.map_size == 2 and app.wonders_drawn and app.wanted.is_empty())
		var d = app.draw_wonders()
		assert(d.size() == 7)
		d.sort()
		draws[str(d)] = 1
	assert(draws.size() > 1)
	for row in [[0, 2], [1, 4], [3, 12], [4, 18], [2, 7]]:
		app.map_size = row[0]
		assert(app.draw_wonders().size() == row[1])
	# A pick is certain to be there and stays when the size changes. The rest are still drawn.
	app.toggle_wonder(3)
	app.map_size = 3
	app.open("Setup")
	assert(app.wanted == [3] and app.draw_wonders().size() == 12 and app.draw_wonders()[0] == 3)
	app.map_size = 2
	app.some_wonders()
	assert(app.wanted.is_empty())
	app.launch()
	var held = app.sim.world.naturals.size()
	print("the standard world holds ", held, " wonders of 7")
	assert(held > 0 and held <= 7)
	print("PASS • seven random wonders on a standard world")
	app.queue_free()
	for i in 4: await process_frame
	quit()
