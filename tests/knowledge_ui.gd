extends SceneTree
func _initialize():call_deferred("run")
func click(at):
	for down in [true,false]:
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		e.position=at
		root.push_input(e,true)
func run():
	root.size=Vector2i(1440,810)
	var app=load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.open("Setup")
	app.launch()
	app.arrive()
	app.open("Knowledge")
	await process_frame
	var first=app.tree_cards["Hunting & Gathering"][0]
	print("root ",first.get_global_rect())
	click(first.get_global_rect().get_center())
	await process_frame
	print("after click ",app.sim.p.tech," ",app.tree_cards.keys())
	assert(app.sim.p.tech==[] and app.sim.lore.begun(app.sim.p,"Hunting & Gathering"))
	app.sim.research()
	assert(app.sim.p.tech==["Hunting & Gathering"])
	app.rebuild()
	await create_timer(.5).timeout
	var next=app.tree_cards["Stone Tools"][0]
	click(next.get_global_rect().get_center())
	await process_frame
	assert(app.tree_sel=="Stone Tools")
	app.close()
	app.queue_free()
	for i in 4:await process_frame
	print("PASS • live tree expansion and node selection")
	quit()
