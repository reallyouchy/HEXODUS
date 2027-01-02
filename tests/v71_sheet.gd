extends SceneTree
## Every small thing of the wild on one sheet. OUT=/tmp/shots
const Small = preload("res://src/small_life.gd")
func _initialize(): run()
func run():
	root.size = Vector2i(1500, 1000)
	root.msaa_3d = Viewport.MSAA_4X
	var cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 15.0
	root.add_child(cam)
	cam.look_at_from_position(Vector3(4, 14, 20), Vector3.ZERO)
	var sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	root.add_child(sun)
	sun.look_at_from_position(Vector3(5, 8, 6), Vector3.ZERO)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("7d8f62")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("b8c8d8")
	env.environment.ambient_light_energy = 0.6
	root.add_child(env)
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var all = Small.all()
	for n in all.size():
		var m = MeshInstance3D.new()
		m.mesh = Small.mesh(all[n])
		m.material_override = mat
		m.position = Vector3((n % 11 - 5) * 1.95, 0, (n / 11 - 2.5) * 2.9)
		m.rotation.y = 0.9
		m.scale = Vector3.ONE * 1.35
		root.add_child(m)
		var l = Label.new()
		l.text = all[n]
		l.position = cam.unproject_position(m.position + Vector3(-0.6, 0, 1.0))
		root.add_child(l)
	for n in 12: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("OUT") + "/sheet.png")
	quit()
