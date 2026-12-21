extends SceneTree
## Contact sheet of the Pass II unit and wonder models.
var vp
var tick=0
func _initialize():
	vp=SubViewport.new()
	vp.size=Vector2i(1500,600)
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("26303a")
	env.environment.ambient_light_color=Color.WHITE
	env.environment.ambient_light_energy=.6
	vp.add_child(env)
	var sun=DirectionalLight3D.new()
	sun.rotation=Vector3(-.9,.6,0)
	vp.add_child(sun)
	var cam=Camera3D.new()
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(5.5,5.5,9),Vector3(5.5,.6,0))
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	var pack=load("res://art/units.glb").instantiate()
	var n=0
	for c in pack.get_children():
		var m=MeshInstance3D.new()
		m.mesh=c.mesh
		m.material_override=mat
		vp.add_child(m)
		m.position=Vector3((n%11)*1.15,0,(n/11)*1.8-1)
		n+=1
	pack.free()
func _process(_d):
	tick+=1
	if tick==20:
		vp.get_texture().get_image().save_jpg("user://units_sheet.jpg",.85)
		return true
	return false
