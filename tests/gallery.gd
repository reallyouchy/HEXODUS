extends SceneTree
## A sheet of models in the game's own material, each with its name beneath.
## MODELS="Temple_c,Temple_d" COLS=6 STEP=0.13 OUT=/tmp/shots/sheet.png xvfb-run -a godot --path . --fixed-fps 60 --script tests/gallery.gd
## A list that begins with @ takes the names in one of the model files, such as @eras. SHEET=1 is the second page.
func _initialize(): call_deferred("run")
func run():
	create_timer(100).timeout.connect(func(): quit(1))
	root.size = Vector2i(1440, 810)
	var app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.launch()
	# Waiting frames are not drawn, which needs --fixed-fps.
	RenderingServer.render_loop_enabled = false
	for n in 3000:
		await process_frame
		if app.sim and app.g.w == app.sim.world and app.mode != "title": break
	var scape = app.g.scape
	var ask = OS.get_environment("MODELS")
	var names = Array(ask.split(","))
	if ask.begins_with("@"):
		names = []
		var pack = load("res://art/%s.glb" % ask.substr(1)).instantiate()
		for m in pack.get_children(): if m is MeshInstance3D: names.append(str(m.name))
		pack.free()
	var cols = int(OS.get_environment("COLS")) if OS.has_environment("COLS") else 10
	var step = float(OS.get_environment("STEP")) if OS.has_environment("STEP") else 0.125
	var rows = maxi(1, int(cols * 810.0 / 1440.0))
	names = names.slice(int(OS.get_environment("SHEET")) * cols * rows, (int(OS.get_environment("SHEET")) + 1) * cols * rows)
	for c in app.get_children(): if c is CanvasLayer: c.visible = false
	var layer = CanvasLayer.new()
	layer.layer = 100
	root.add_child(layer)
	var hold = SubViewportContainer.new()
	hold.size = Vector2(1440, 810)
	hold.stretch = true
	layer.add_child(hold)
	var vp = SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	hold.add_child(vp)
	for l in [[Vector3(-0.75, -0.75, 0), "fff0d8", 1.3], [Vector3(-0.2, 1.0, 0), "a8c4f0", 0.35], [Vector3(-0.5, 2.7, 0), "ffe2b0", 0.5]]:
		var sun = DirectionalLight3D.new()
		vp.add_child(sun)
		sun.rotation = l[0]
		sun.light_color = Color(l[1])
		sun.light_energy = l[2]
	var world = WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("35565a")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("c8d2e4")
	world.environment.ambient_light_energy = 0.5
	vp.add_child(world)
	var cam = Camera3D.new()
	vp.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.size = cols * step
	cam.near = 0.01
	cam.far = 20.0
	var tilt = 0.52
	cam.rotation = Vector3(-tilt, 0, 0)
	cam.position = cam.basis.z * 6.0
	for n in names.size():
		var mesh = scape.meshes.get(names[n])
		var at = Vector2((n % cols + 0.5) * 1440.0 / cols, (n / cols + 0.5) * 810.0 / rows)
		var tag = Label.new()
		tag.text = names[n] + ("" if mesh else "  MISSING")
		tag.add_theme_font_size_override("font_size", 13)
		tag.size = Vector2(1440.0 / cols, 18)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.position = at + Vector2(-720.0 / cols, 405.0 / rows - 20)
		layer.add_child(tag)
		if mesh == null: continue
		var figure = MeshInstance3D.new()
		figure.mesh = mesh
		figure.material_override = scape.lone_mat
		vp.add_child(figure)
		var x = (at.x / 1440.0 - 0.5) * cols * step
		var y = (0.5 - (at.y + 405.0 / rows - 48) / 810.0) * cols * step * 810.0 / 1440.0
		figure.position = cam.basis.x * x + cam.basis.y * y
		figure.rotation.y = -0.55
		var box = mesh.get_aabb().size
		var most = maxf(maxf(box.x, box.z) * 1.15, box.y * 0.85 + box.z * 0.4)
		if most > step: figure.scale = Vector3.ONE * step / most
	for n in 6: await process_frame
	RenderingServer.render_loop_enabled = true
	for n in 5: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("OUT"))
	print("SHEET ", names.size())
	quit()
