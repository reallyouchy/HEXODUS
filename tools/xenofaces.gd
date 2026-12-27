extends SceneTree
## The still portraits of great people and governors of other species, taken in their own scenes: art/people/*.webp.
## Run: WHO="Sower Mott,Quill" godot --path . --rendering-method gl_compatibility --script tools/xenofaces.gd   (needs a display; no WHO means all)
const PX = 320
const Heavens = preload("res://src/heavens.gd")
const Governors = preload("res://src/governors.gd")
func _initialize(): run.call_deferred()
func run():
	root.size = Vector2i(PX, PX)
	root.content_scale_mode = 0
	var app = load("res://src/main.gd").new()
	if app.g.scape.meshes.is_empty(): app.g.scape.setup(app.g)
	var who = Array(OS.get_environment("WHO").split(",", false))
	if who.is_empty(): who = Heavens.KIN.keys()
	for k in who:
		var hold = Control.new()
		root.add_child(hold)
		app.modal = "Person"
		app.stage_view(hold, PX, PX, app.Xeno.cast(k, Heavens.look(k), Heavens.lines(k)))
		app.director.clock = 9.0
		app.court_anim.play("Idle")
		app.court_anim.seek(1.0, true)
		app.court_anim.pause()
		app.director.process_stage(app.court, 9.0, true, false, false)
		app.director.shot(app.stage_cam, true, 1.0, 0.0, Vector3.ZERO)
		var tall = app.director.set.size
		var aim = Vector3(0, app.director.eye_line + 0.4 * (app.director.set.top - app.director.eye_line) - 0.07 * tall, 0)
		app.stage_cam.fov = 24.0
		app.stage_cam.look_at_from_position(aim + Vector3(0.12 * signf(app.director.frame_of[4]), 0.05, 1.0).normalized() * 1.65 * tall, aim)
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		var slug = k.to_lower().replace(" ", "_") if Governors.POOL.has(k) else k.to_snake_case().validate_filename().replace(" ", "_")
		root.get_texture().get_image().save_webp("res://art/people/%s%s.webp" % ["governor_" if Governors.POOL.has(k) else "", slug], true, 0.9)
		print(k, " taken")
		hold.queue_free()
		await process_frame
	OS.kill(OS.get_process_id())
