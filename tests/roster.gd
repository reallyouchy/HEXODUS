extends SceneTree
## A sheet of models side by side, to look them over. ROSTER names a pack in art/ (default future); ROSTER_ONLY a few of its models.
func _initialize(): call_deferred("run")
func run():
	root.size = Vector2i(1800, 1000)
	var pack = OS.get_environment("ROSTER") if OS.get_environment("ROSTER") else "future"
	var only = Array(OS.get_environment("ROSTER_ONLY").split(",", false))
	var cam = Camera3D.new()
	root.add_child(cam)
	for l in [[Vector3(-0.75, -0.75, 0), "fff0d8", 1.3], [Vector3(-0.2, 1.0, 0), "a8c4f0", 0.35], [Vector3(-0.5, 2.7, 0), "ffe2b0", 0.6]]:
		var sun = DirectionalLight3D.new()
		root.add_child(sun)
		sun.rotation = l[0]
		sun.light_color = Color(l[1])
		sun.light_energy = l[2]
	var world = WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("59636b")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("c8d2e4")
	world.environment.ambient_light_energy = 0.5
	root.add_child(world)
	var mat = ShaderMaterial.new()
	mat.shader = load("res://art/works.gdshader")
	mat.set_shader_parameter("lone", 1.0)
	mat.set_shader_parameter("gait", 0.0)
	var all = load("res://art/%s.glb" % pack).instantiate().get_children().filter(func(m): return m is MeshInstance3D and (only.is_empty() or str(m.name) in only))
	var wide = ceili(sqrt(all.size() * 1.6))
	for j in all.size():
		var m = MeshInstance3D.new()
		m.mesh = all[j].mesh
		m.material_override = mat
		var box = m.mesh.get_aabb()
		var k = 0.8 / maxf(box.size.y, box.size.length() * 0.72)
		root.add_child(m)
		m.rotation = Vector3(0, 0.7, 0)
		m.scale = Vector3.ONE * k
		var at = Vector3(j % wide - (wide - 1) * 0.5, 0, 0) + cam.basis.y * 0
		m.position = at + Vector3(0, -(j / wide) * 1.05, 0) - m.basis * box.get_center()
		m.rotation.x = 0.0
		var t = Label3D.new()
		t.text = str(all[j].name)
		t.pixel_size = 0.0028
		t.font_size = 26
		root.add_child(t)
		t.position = at + Vector3(0, -(j / wide) * 1.05 - 0.5, 1)
	var rows = ceili(float(all.size()) / wide)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(rows * 1.08, wide / 1.8 * 1.02)
	cam.position = Vector3(0, -(rows - 1) * 0.525 + 3.0, 10)
	cam.look_at(Vector3(0, -(rows - 1) * 0.525, 0))
	for n in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(OS.get_environment("SHOTS_OUT") if OS.get_environment("SHOTS_OUT") else "/tmp/roster.jpg", 0.92)
	print("DONE")
	quit()
