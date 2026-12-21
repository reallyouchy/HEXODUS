extends SceneTree
## The Earth map with true starts: logic checks and globe captures.
var app
var tick=0
func _initialize():
	root.size=Vector2i(1600,900)
	app=load("res://Main.tscn").instantiate()
	root.add_child.call_deferred(app)
func grab(name):
	var im=root.get_texture().get_image()
	im.resize(1280,720)
	im.save_jpg("user://"+name+".jpg",.85)
func _process(_d):
	tick+=1
	if tick==60:
		app.map_world=1
		app.tsl=true
		app.reveal=true
		app.seats=[0,5,4,7]
		app.launch()
	if tick==200:
		var sim=app.sim
		var w=sim.world
		for i in 4:
			var ll=w.latlon(w.tiles[sim.players[i].home].p)
			print(sim.CIVS[sim.players[i].civ][0]," starts at ",snapped(ll[0],.1),", ",snapped(ll[1],.1)," ",w.tiles[sim.players[i].home].bio)
		var land=w.tiles.filter(func(t):return not t.water).size()
		print("land share ",snapped(float(land)/w.tiles.size(),.01)," rivers ",w.tiles.filter(func(t):return t.river>=0 and not t.water).size())
		app.arrive()
		app.g.distance=26.
		app.g.range_now=26.
		var v=w.from_latlon(25,20)
		app.g.lat=asin(v.y)
		app.g.lon=atan2(v.x,v.z)
		app.g.focus_lat=app.g.lat
		app.g.focus_lon=app.g.lon
	if tick==260:grab("earth_africa")
	if tick==262:
		var v=app.sim.world.from_latlon(10,-80)
		app.g.lat=asin(v.y)
		app.g.lon=atan2(v.x,v.z)
		app.g.focus_lat=app.g.lat
		app.g.focus_lon=app.g.lon
	if tick==320:grab("earth_americas")
	if tick==322:
		var v=app.sim.world.from_latlon(35,100)
		app.g.lat=asin(v.y)
		app.g.lon=atan2(v.x,v.z)
		app.g.focus_lat=app.g.lat
		app.g.focus_lon=app.g.lon
	if tick==380:
		grab("earth_asia")
		quit()
	return false
