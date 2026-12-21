extends SceneTree
func _initialize():
	call_deferred("render")
func render():
	var ui=preload("res://src/ui.gd").new()
	root.content_scale_size=Vector2i(1260,1000)
	root.size=Vector2i(1260,1000)
	var frame=Control.new()
	root.add_child(frame)
	var pic=TextureRect.new()
	pic.texture=load("res://art/orbit.jpg")
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	ui.put(frame,pic,-815,195,2110,1187)
	var texture=GradientTexture2D.new()
	texture.gradient=Gradient.new()
	texture.gradient.offsets=PackedFloat32Array([0.,.32,.7,1.])
	texture.gradient.colors=PackedColorArray([Color("050e20"),Color("050e20"),Color("04122500"),Color("04142277")])
	texture.fill_to=Vector2(0,1)
	var overlay=ui.put(frame,TextureRect.new(),0,0,1260,1000)
	overlay.texture=texture
	ui.icon(frame,"Crest",566,56,128,Color.WHITE)
	ui.rule(frame,152,121,359)
	ui.rule(frame,749,121,359)
	ui.txt(frame,"HEXODUS",2,171,1256,228,193,ui.PALE,true,1)
	ui.txt(frame,"F R O M    F L I N T    T O    S T A R L I G H T",100,396,1060,56,31,ui.TEXT,false,1)
	for x in [25,1234]:ui.block(frame,x,25,2,949,ui.GOLD)
	for y in [25,974]:ui.block(frame,25,y,1210,2,ui.GOLD)
	for i in 4:await process_frame
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/images/cover.png"))
	quit()
