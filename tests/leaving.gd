extends SceneTree
## Leaving the game: Exit really closes it, and nothing drawable is left without an owner.
## Leftovers are still in the renderer when it is taken down, and on Windows that ends in a memory error.
func _initialize(): run.call_deferred()
func strays():
	var found = []
	for id in Node.get_orphan_node_ids():
		var n = instance_from_id(id)
		if n is VisualInstance3D and not n.get_parent(): found.append("%s %s" % [n, n.mesh.resource_name if n is MeshInstance3D and n.mesh else ""] + (" mesh %s surfaces %d" % [n.mesh, n.mesh.get_surface_count()] if n is MeshInstance3D and n.mesh else ""))
	return found
func run():
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	assert(strays().is_empty(), "left at the title: %s" % [strays()])
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.start_campaign()
	while app.mode != "play": await process_frame
	for m in ["Diplomacy", "Environment", "Government", "Legends", "Space"]:
		app.open(m)
		for i in 3: await process_frame
	assert(strays().is_empty(), "left in the game: %s" % [strays()])
	# The tree ends inside shutdown(). Whoever is still here ten seconds later could not get out.
	create_timer(10.0).timeout.connect(func():
		printerr("SCRIPT ERROR: the game did not close")
		quit(1))
	print("PASS • exit closes the game and nothing is left behind")
	app.shutdown()
