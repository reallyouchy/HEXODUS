extends SceneTree
## Contact sheet of a generated model pack: MODELS=res://art/wonders.glb NAMES=Petra,Moai SERIES=wonders
func _initialize():
	call_deferred("run")
func run():
	var path=OS.get_environment("MODELS")
	var doc=GLTFDocument.new()
	var state=GLTFState.new()
	doc.append_from_file(path,state)
	var pack=doc.generate_scene(state)
	var folder=OS.get_environment("SERIES")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://"+folder))
	root.size=Vector2i(640,480)
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.fov=30.
	cam.near=.01
	var sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation=Vector3(-.72,-.75,0.)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=8.
	sun.shadow_bias=.01
	sun.light_color=Color("ffefcf")
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("8a9a6a")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("bdcee9")
	env.environment.ambient_light_energy=.72
	env.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	root.add_child(env)
	var mat=ShaderMaterial.new()
	mat.shader=load("res://art/works.gdshader")
	mat.set_shader_parameter("lone",1.)
	mat.set_shader_parameter("gait",0.)
	var ground=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(30.,30.)
	ground.material_override=StandardMaterial3D.new()
	ground.material_override.albedo_color=Color("76854c")
	root.add_child(ground)
	var names=OS.get_environment("NAMES")
	var k0=float(OS.get_environment("ZOOM")) if OS.get_environment("ZOOM") else 1.
	for m in pack.find_children("*","MeshInstance3D",true,false)+pack.find_children("*","ImporterMeshInstance3D",true,false):
		if names and not str(m.name) in Array(names.split(",")):continue
		var node=MeshInstance3D.new()
		node.mesh=m.mesh.get_mesh() if m is ImporterMeshInstance3D else m.mesh
		node.material_override=mat
		root.add_child(node)
		var box=node.mesh.get_aabb()
		var size=maxf(box.size.length()*.5,.01)
		var at=Vector3(0,maxf(0.,box.end.y)*.45,0)
		cam.position=at+Vector3(.55,.5,1.).normalized()*size*3.4/k0
		cam.look_at(at)
		for i in 2:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://%s/%s.png"%[folder,str(m.name)])
		node.queue_free()
	quit()
