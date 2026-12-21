extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var sim=preload("res://src/simulation.gd").new()
	sim.setup(1847,0,1)
	root.size=Vector2i(1600,900)
	var bg=CanvasLayer.new()
	bg.layer=-1
	root.add_child(bg)
	var pic=TextureRect.new()
	bg.add_child(pic)
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.texture=load("res://art/firmament.jpg")
	pic.size=Vector2(1440,810)
	var g=preload("res://src/globe.gd").new()
	root.add_child(g)
	g.lon=-.33
	g.sim=sim
	g.w=sim.world
	g.rebuild()
	for i in 4:await process_frame
	root.get_texture().get_image().save_png("user://title.png")
	g.title=false
	g.focus(sim.p.home,true)
	g.mark(sim.p.home)
	g.rebuild()
	for i in 4:await process_frame
	root.get_texture().get_image().save_png("user://game.png")
	quit()
