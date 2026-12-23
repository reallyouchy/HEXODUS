extends SceneTree
## Sits each of the great people for a portrait: art/people.glb in, art/people/*.webp out.
## Run: godot --rendering-method gl_compatibility --script tools/portraits.gd   (needs a display)
const BACKS = {"Prophet": "5a4a7a", "Scientist": "2f6a7a", "Artist": "8a4a4a", "General": "6a3030", "Engineer": "7a5a34", "Merchant": "7a6a30", "Statesman": "3a5a8a", "Explorer": "3a6a4a", "Admiral": "2a5a80", "Astronaut": "1f2a4a"}
func _initialize(): call_deferred("run")
func run():
	var vp = SubViewport.new()
	vp.size = Vector2i(640, 640)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam = Camera3D.new()
	vp.add_child(cam)
	cam.fov = 21
	cam.near = 0.005
	var mid = Vector3(0, 1.57, 0.02) * 0.029
	cam.look_at_from_position(mid + Vector3(-0.022, 0.006, 0.076), mid)
	for l in [[Vector3(-0.55, -0.7, 0), "fff0d8", 1.25], [Vector3(-0.15, 1.0, 0), "a8c4f0", 0.35], [Vector3(-0.5, 2.7, 0), "ffe2b0", 0.7]]:
		var sun = DirectionalLight3D.new()
		vp.add_child(sun)
		sun.rotation = l[0]
		sun.light_color = Color(l[1])
		sun.light_energy = l[2]
	var world = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c8d2e4")
	env.ambient_light_energy = 0.5
	world.environment = env
	vp.add_child(world)
	var mat = ShaderMaterial.new()
	mat.shader = load("res://art/works.gdshader")
	mat.set_shader_parameter("lone", 1.0)
	mat.set_shader_parameter("gait", 0.0)
	var back = MeshInstance3D.new()
	back.mesh = QuadMesh.new()
	back.mesh.size = Vector2(0.09, 0.09)
	var paint = StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	back.material_override = paint
	cam.add_child(back)
	back.position.z = -0.17
	var figure = MeshInstance3D.new()
	figure.material_override = mat
	vp.add_child(figure)
	DirAccess.make_dir_recursive_absolute("res://art/people")
	var rules = load("res://src/rules.gd")
	var pack = load("res://art/people.glb").instantiate()
	for m in pack.get_children():
		var who = str(m.name)
		var c = Color(BACKS[rules.PEOPLE[who][0]])
		var g = GradientTexture2D.new()
		g.gradient = Gradient.new()
		g.gradient.set_color(0, c.lightened(0.22))
		g.gradient.set_color(1, c.darkened(0.6))
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.42)
		g.fill_to = Vector2(0.5, 1.02)
		paint.albedo_texture = g
		figure.mesh = m.mesh
		for i in 2: await process_frame
		await RenderingServer.frame_post_draw
		var img = vp.get_texture().get_image()
		img.resize(320, 320, Image.INTERPOLATE_LANCZOS)
		img.convert(Image.FORMAT_RGB8)
		img.save_webp("res://art/people/%s.webp" % who.to_snake_case().validate_filename().replace(" ", "_"), true, 0.9)
	print("sat ", pack.get_child_count())
	OS.kill(OS.get_process_id())
