extends SceneTree
## Render court figures: each leader in a few poses, saved as one contact sheet per leader.
var keys=[]
var shots=[["Idle",.5],["Greet",1.],["Angry",1.2],["Pleased",1.1]]
var k=0
var s=0
var tick=0
var fig
var vp
var sheet
func _initialize():
	var args=OS.get_cmdline_user_args()
	keys=args if args.size() else ["Alexander"]
	vp=SubViewport.new()
	vp.size=Vector2i(400,560)
	vp.own_world_3d=true
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child.call_deferred(vp)
	var cam=Camera3D.new()
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(0,1.25,3.1),Vector3(0,1.05,0))
	cam.fov=40
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("2a3440")
	env.ambient_light_color=Color("8090a0")
	env.ambient_light_energy=.6
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	cam.environment=env
	var sun=DirectionalLight3D.new()
	vp.add_child(sun)
	sun.look_at_from_position(Vector3(-2,4,4),Vector3.ZERO)
	sun.shadow_enabled=true
func load_fig():
	if fig:fig.queue_free()
	fig=load("res://art/court/%s.glb"%keys[k]).instantiate()
	vp.add_child(fig)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.6
	for m in fig.find_children("*","MeshInstance3D",true,false):m.material_override=mat
	sheet=Image.create(400*shots.size(),560,false,Image.FORMAT_RGB8)
func _process(_d):
	tick+=1
	if tick==2:load_fig()
	if tick<4:return false
	var phase=(tick-4)%4
	if phase==0:
		var ap=fig.find_children("*","AnimationPlayer",true,false)[0]
		ap.play(shots[s][0])
		ap.seek(shots[s][1],true)
		ap.pause()
	elif phase==3:
		var im=vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(im,Rect2i(0,0,400,560),Vector2i(400*s,0))
		s+=1
		if s==shots.size():
			sheet.save_jpg("user://court_%s.jpg"%keys[k],.85)
			s=0
			k+=1
			if k==keys.size():quit()
			else:load_fig()
	return false
