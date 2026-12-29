extends SceneTree
func _initialize():
	call_deferred("run")

func run():
	var app=load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.set_preset(0)
	app.unpicked = false
	app.open("Setup")
	app.world_seed=78
	app.launch()
	app.arrive()
	await process_frame
	var g=app.g
	var sim=app.sim
	var w=g.w
	assert(g.quality==0 and not g.sun.shadow_enabled)
	assert(app.turns_left(4,0.)=="Estimating")
	for key in ["Tracker","Ranger"]:
		var rig=g.kit.get_node(key)
		for part in ["Head","LeftLeg","RightLeg"]:assert(rig.has_node(key+part))
	var first=sim.p.home
	var original=sim.units[0].at
	var geo={}
	for i in w.tiles.size():
		var tile=w.tiles[i]
		if tile.kind=="Mountains" and tile.bio in ["Desert","Taiga","Jungle","Ice"]:
			geo[tile.bio]=w.landscape(tile.p,i)[4]
	assert(geo.size()==4)
	assert(geo.Ice.y>.82 and geo.Desert.x>.82 and geo.Jungle.z>.82)
	assert(geo.Taiga.y<geo.Ice.y and geo.Taiga.w<.1)
	var habitat=preload("res://src/habitat.gd")
	assert(habitat.plant(g,first)==habitat.plant(g,first))
	app.set_photo(true)
	for key in [KEY_G,KEY_Q,KEY_R,KEY_T,KEY_T,KEY_E,KEY_ESCAPE]:
		var event=InputEventKey.new()
		event.keycode=key
		event.pressed=true
		app._unhandled_input(event)
	assert(not app.photo and g.grid>0. and g.heading==0. and g.fixed_hour==-1.)
	assert(sim.units[0].at==original and sim.turn==1)
	app.field.timer=-1.
	app.field.mix_field(g,sim,true,1.,.33)
	assert(app.field.playing.size()>0 and app.field.playing.size()<=8)
	sim.skies.fronts=[{"p":w.tiles[first].p,"kind":"Storm","r":.11}]
	g.set_fronts(sim.skies.packed())
	g._process(.05)
	assert(g.local_weather=="Storm")
	g.set_fronts(sim.skies.packed_empty())
	g._process(.05)
	assert(g.local_weather=="")
	var point=g.screen(first)
	assert(g.pick(point)==first)
	g.set_quality(1)
	assert(g.surface_heights.size()==w.tiles.size() and g.patches.size()>10)
	app.open("Menu")
	app.close()
	app.open_solar()
	app.sim.p.space.probed["Moon"]=true
	app.open_surface("Moon")
	assert(not app.surface.horizon)
	app.close_surface()
	app.queue_free()
	for i in 6:await process_frame
	print("PASS • climate profiles, seeded plants, photo controls, local audio, storms, picking, quality switch, Moon and hunter pivots")
	quit()
