extends SceneTree
## Settling another world: habitats on its own surface map, and terraforming.
var app
var tick=0
var body=""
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
	if tick==60:app.launch()
	if tick==120:
		var sim=app.sim
		sim.p.tech+=["Rocketry","Reusable Heavy-Lift Spacecraft","Engineered Biospheres","Planetary Engineering"]
		sim.stash(sim.p,"Components",60)
		for b in sim.system.bodies:
			if b.name in app.WORLD_TYPES and b.name in ["Rust","Ember","Glacier","Rime"]:
				body=b.name
				break
		if body=="":body=app.WORLD_TYPES.keys()[0]
		sim.p.space.sites[body]="Colony"
		app.arrive()
		app.open_solar()
		app.open_surface(body)
	if tick==150:
		var sim=app.sim
		var w=app.surface.w
		var placed=0
		for i in range(0,w.tiles.size(),97):
			app.surf_tile=i
			if sim.build_habitat(body,i)=="":placed+=1
			if placed>=4:break
		assert(sim.worlds(sim.p)[body].habitats.size()==4)
		assert(sim.start_terraform(body)=="")
		sim.turn+=60
		assert(sim.terra_level(sim.p,body)==3)
		assert(sim.space_bonus(sim.p,"food")>=14)
		print("PASS • habitats and terraforming on ",body)
		app.open_surface(body)
	if tick==200:
		grab("cap_other_world")
		quit()
	return false
