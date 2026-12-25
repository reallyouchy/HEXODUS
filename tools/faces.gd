extends SceneTree
## Photographs every face in its own scene, for Diplomacy, the great people and the governors: art/faces/*.webp.
## Run: WHO=Cleopatra,StateTyre godot --rendering-method gl_compatibility --script tools/faces.gd   (needs a display; no WHO means all)
## Those whose spear would cross the face are taken from the other side.
const SIDE = {"Amanirenas": 0.7, "Genghis": 0.6}
func _initialize(): run.call_deferred()
func run():
	root.size = Vector2i(640, 640)
	root.content_scale_mode = 0
	var app = load("res://src/main.gd").new()
	if app.g.scape.meshes.is_empty(): app.g.scape.setup(app.g)
	DirAccess.make_dir_recursive_absolute("res://art/faces")
	var who = OS.get_environment("WHO").split(",", false)
	if who.is_empty(): who = PackedStringArray(app.sim.CIVS.map(func(r): return r[6]) + Array(load("res://src/cast_data.gd").CARDS.keys().filter(func(k): return not k.begins_with("Gp"))))
	for key in who:
		var hold = Control.new()
		root.add_child(hold)
		app.modal = "Audience"
		app.stage_view(hold, 640, 640, key)
		app.director.process_stage(app.court, 7.0, false, true, false)
		if app.court_anim:
			app.court_anim.play("Idle")
			app.court_anim.seek(0.6, true)
			app.court_anim.pause()
		for i in 2: await process_frame
		var head = Vector3(0, 1.7, 0)
		var front = Vector3(0, 0, 1)
		for sk in app.court.find_children("*", "Skeleton3D", true, false):
			var id = -1
			for b in sk.get_bone_count(): if sk.get_bone_name(b).to_lower().trim_prefix("def-") == "head": id = b
			if id >= 0:
				var pose = sk.global_transform * sk.get_bone_global_pose(id)
				head = pose.origin
				front = Vector3(pose.basis.z.x, 0, pose.basis.z.z).normalized()
				break
		if OS.has_environment("TELL"): print(key, " front ", front)
		# Low enough for the shoulders, wide enough for the tallest crown.
		var aim = head + Vector3(0, 0.035, 0)
		var cam = app.stage_cam
		cam.fov = 21
		cam.near = 0.05
		cam.look_at_from_position(aim + front.rotated(Vector3.UP, float(SIDE.get(key, -0.2))) * 1.8 + Vector3(0, 0.05, 0), aim)
		# A soft light on the face, whatever the hour in that court.
		var fill = OmniLight3D.new()
		cam.get_parent().add_child(fill)
		fill.global_position = aim + front.rotated(Vector3.UP, -0.5) * 1.4 + Vector3(0, 0.45, 0)
		fill.omni_range = 3.0
		fill.light_energy = 0.25
		fill.light_color = Color("fff0dc")
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		img.resize(320, 320, Image.INTERPOLATE_LANCZOS)
		img.convert(Image.FORMAT_RGB8)
		img.save_webp("res://art/faces/%s.webp" % key.to_lower(), true, 0.88)
		hold.queue_free()
		await process_frame
	OS.kill(OS.get_process_id())
