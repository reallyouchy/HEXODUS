extends SceneTree
## Capture the globe with weather fronts after some turns.
var app
var tick=0
func _initialize():
	root.size=Vector2i(1600,900)
	app=load("res://Main.tscn").instantiate()
	root.add_child.call_deferred(app)
func _process(_d):
	tick+=1
	if tick==60:app.launch()
	if tick==200:
		app.sim.options.reveal=true
		for f in app.sim.players:
			for i in app.sim.world.tiles.size():f.seen[i]=true
		for i in 30:app.next_turn()
		app.g.update_fog() if app.g.has_method("update_fog") else null
		app.update_map(true)
		app.g.cover_mat.set_shader_parameter("reveal",0.)
	if tick==230:
		app.g.distance=26.
		app.g.range_now=26.
	if tick==290:
		var im=root.get_texture().get_image()
		im.resize(1280,720)
		im.save_jpg("user://weather.jpg",.85)
		quit()
	return false
