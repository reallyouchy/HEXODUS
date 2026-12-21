extends SceneTree
## Capture terrain views across several seeds with the whole map revealed.
func _initialize():
	call_deferred("run")
func shot(g,name):
	for i in 6:await process_frame
	root.get_texture().get_image().save_png("user://"+name+".png")
func run():
	root.size=Vector2i(1600,900)
	var bg=CanvasLayer.new()
	bg.layer=-1
	root.add_child(bg)
	var pic=TextureRect.new()
	bg.add_child(pic)
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.texture=load("res://art/firmament.jpg")
	pic.size=Vector2(1600,900)
	var g=preload("res://src/globe.gd").new()
	root.add_child(g)
	for s in [1847,34803]:
		var sim=preload("res://src/simulation.gd").new()
		var t0=Time.get_ticks_msec()
		sim.setup(s,0,1)
		for i in sim.world.tiles.size():
			sim.p.seen[i]=true
			sim.p.vision[i]=true
		g.sim=sim
		g.w=sim.world
		g.title=false
		g.cycle=false
		g.rebuild()
		print("seed ",s," build ms ",Time.get_ticks_msec()-t0)
		var peak=0
		for i in sim.world.tiles.size():
			if sim.world.tiles[i].kind=="Mountains" and sim.world.tiles[i].adj.filter(func(a):return sim.world.tiles[a].kind=="Mountains").size()>=2:peak=i
		g.focus(peak,true)
		g.distance=4.2
		g.range_now=4.2
		await shot(g,"t%d_peaks"%s)
		g.focus(sim.p.home,true)
		g.distance=5.
		g.range_now=5.
		await shot(g,"t%d_home"%s)
		g.distance=26.
		g.range_now=26.
		await shot(g,"t%d_globe"%s)
	quit()
