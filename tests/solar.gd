extends SceneTree
## Capture the star system map after granting late discoveries.
var app
var tick=0
func _initialize():
	root.size=Vector2i(1600,900)
	app=load("res://Main.tscn").instantiate()
	root.add_child.call_deferred(app)
func _process(_delta):
	tick+=1
	match tick:
		30:
			app.unpicked = false
			app.open("Setup")
			app.launch()
			app.arrive()
		60:
			var sim=app.sim
			sim.p.tech=sim.lore.order.duplicate()
			sim.stash(sim.p,"Aluminium",20)
			sim.p.projects.append_array(["Moon landing", "Orbital station"])
			app.open_solar()
			assert(sim.launch_mission("Probe","Belt")=="")
			assert(sim.launch_mission("Orbital station","Home")=="")
			app.orrery.selected="Ochre"
			app.body_sel="Ochre"
			app.rebuild()
		110:root.get_texture().get_image().save_png("user://solar.png")
		115:
			app.open_galaxy()
			var gx=app.sim.galaxy
			var best=-1
			for i in gx.systems.size():
				if i!=gx.home and gx.systems[i].habitable>0 and (best<0 or gx.distance(i)<gx.distance(best)):best=i
			assert(app.sim.launch_voyage("Generation ship",gx.systems[best].name)=="")
			app.star_sel=gx.systems[best].name
			app.starmap.selected=app.star_sel
			app.starmap.refresh()
			app.rebuild()
		160:root.get_texture().get_image().save_png("user://galaxy.png")
		170:quit()
	return false
