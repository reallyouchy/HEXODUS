extends SceneTree
## Pictures of every civilization's own unit and building, for the leader screens: art/signature/*.webp.
## Run: godot --rendering-method gl_compatibility --script tools/gallery.gd   (needs a display)
func _initialize(): call_deferred("run")
func run():
	var vp = SubViewport.new()
	vp.size = Vector2i(720, 720)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam = Camera3D.new()
	vp.add_child(cam)
	cam.fov = 20
	cam.near = 0.005
	for l in [[Vector3(-0.75, -0.75, 0), "fff0d8", 1.3], [Vector3(-0.2, 1.0, 0), "a8c4f0", 0.35], [Vector3(-0.5, 2.7, 0), "ffe2b0", 0.6]]:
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
	back.mesh.size = Vector2.ONE * 0.8
	var paint = StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	back.material_override = paint
	cam.add_child(back)
	back.position.z = -1.9
	var figure = MeshInstance3D.new()
	figure.material_override = mat
	vp.add_child(figure)
	DirAccess.make_dir_recursive_absolute("res://art/signature")
	var meshes = {}
	for f in ["works", "troops", "uniquetroops", "uniques", "signature"]:
		for m in load("res://art/%s.glb" % f).instantiate().get_children(): meshes[str(m.name)] = m.mesh
	var rules = load("res://src/rules.gd")
	var troops = load("res://src/troops.gd")
	var missing = []
	for row in rules.CIVS:
		for j in 2:
			var k = row[4 + j]
			var m = k
			if not meshes.has(k) and j == 0: m = troops.ENGINES[k][0] if troops.ENGINES.has(k) else (troops.RIDERS[k] if troops.RIDERS.has(k) else troops.LOOKS.get(k, ""))
			elif not meshes.has(k): m = {"Madrasa": "Stone madrasa"}.get(k, "")
			if not meshes.has(m):
				missing.append(k)
				continue
			var c = Color(row[7])
			var g = GradientTexture2D.new()
			g.gradient = Gradient.new()
			g.gradient.set_color(0, c.lerp(Color("5a7074"), 0.6).lightened(0.12))
			g.gradient.set_color(1, c.darkened(0.8).lerp(Color("0c2023"), 0.5))
			g.fill = GradientTexture2D.FILL_RADIAL
			g.fill_from = Vector2(0.5, 0.45)
			g.fill_to = Vector2(0.5, 1.05)
			paint.albedo_texture = g
			figure.mesh = meshes[m]
			var box = figure.mesh.get_aabb()
			# Spear points and banners may leave the frame; the soldier fills it.
			var top = 0.064 if j == 0 and troops.LOOKS.has(k) else (0.079 if j == 0 and troops.RIDERS.has(k) else 9.0)
			box.size.y = minf(box.size.y, top - box.position.y)
			if j == 0 and troops.LOOKS.has(k): box = AABB(Vector3(-0.014, 0.004, -0.008), Vector3(0.028, box.end.y - 0.004, 0.02))
			var foot = j == 0 and box.size.y > maxf(box.size.x, box.size.z) * 1.15
			var mid = box.get_center()
			var dir = Vector3(-0.42, 0.16, 1.0) if foot else (Vector3(-0.95, 0.42, 1.0) if j == 0 else Vector3(-0.55, 0.62, 1.0))
			dir = dir.normalized()
			# Fill the frame, whatever the shape.
			var side = Vector3.UP.cross(dir).normalized()
			var up = dir.cross(side)
			var need = 0.0
			for q in 8:
				var v = box.get_endpoint(q) - mid
				need = maxf(need, maxf(absf(v.dot(side)), absf(v.dot(up))) / tan(deg_to_rad(10.0)) + v.dot(dir))
			need = need * (0.9 if j == 0 else 0.94)
			cam.look_at_from_position(mid + dir * need, mid)
			for i in 2: await process_frame
			await RenderingServer.frame_post_draw
			var img = vp.get_texture().get_image()
			img.resize(360, 360, Image.INTERPOLATE_LANCZOS)
			img.convert(Image.FORMAT_RGB8)
			img.save_webp("res://art/signature/%s_%s.webp" % [row[6].to_lower(), ["unit", "seat"][j]], true, 0.9)
	print("hung; missing ", missing)
	OS.kill(OS.get_process_id())
