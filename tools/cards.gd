extends SceneTree
## Films each great person idling in their own scene, for the cards of the Great People window: art/cards/*.webp.
## The first frame is also the still picture, art/faces/*.webp, so nothing jumps when a card begins to move.
## Run: WHO=GpHomer godot --path . --rendering-method gl_compatibility --script tools/cards.gd   (needs a display; no WHO means all)
const Living = preload("res://src/living.gd")
const PX = 288
const LAP = 6     # frames at the end that melt into the start, so the loop has no seam
## Those whose staff or cup would hide the face are taken from further round.
const TURN = {"GpAdiShankara": 0.6, "GpLiBai": 0.7}
func _initialize(): run.call_deferred()
func run():
	root.size = Vector2i(PX, PX)
	root.content_scale_mode = 0
	var app = load("res://src/main.gd").new()
	if app.g.scape.meshes.is_empty(): app.g.scape.setup(app.g)
	DirAccess.make_dir_recursive_absolute("res://art/cards")
	var who = Array(OS.get_environment("WHO").split(",", false))
	if who.is_empty(): who = load("res://src/cast_data.gd").CARDS.keys().filter(func(k): return k.begins_with("Gp"))
	for key in who:
		var hold = Control.new()
		root.add_child(hold)
		app.modal = "Person"
		app.stage_view(hold, PX, PX, key)
		app.court_anim.play("Idle")
		app.director.clock = 9.0
		var n = Living.COLS * Living.ROWS
		var shots = []
		var aim = Vector3.ZERO
		for i in n + LAP + 4:
			app.court_anim.advance(1.0 / Living.RATE if i else 0.4)
			app.director.process_stage(app.court, 9.0 + i / Living.RATE, true, false, false)
			app.director.shot(app.stage_cam, true, 1.0, 0.0, Vector3.ZERO)
			# From the scene's own side, but close: head to waist, with what they hold and the place behind them.
			var cam = app.stage_cam
			if i == 0: aim = head(app.court) + Vector3(0, -0.13, 0)
			var off = cam.global_position - aim
			off.y = 0.1
			off = off.rotated(Vector3.UP, float(TURN.get(key, 0.0)))
			cam.fov = 23.5
			cam.look_at_from_position(aim + off.normalized() * 2.75, aim)
			await process_frame
			await RenderingServer.frame_post_draw
			# The first few settle the cloth and the light.
			if i < 4: continue
			var img = root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
		var sheet = Image.create(PX * Living.COLS, PX * Living.ROWS, false, Image.FORMAT_RGB8)
		for i in n:
			var img = shots[i]
			if i < LAP:
				var a = shots[n + i].get_data()
				var b = img.get_data()
				var f = (i + 0.5) / LAP
				for j in b.size(): b[j] = int(lerpf(a[j], b[j], f))
				img = Image.create_from_data(PX, PX, false, Image.FORMAT_RGB8, b)
			if i == 0: img.save_webp("res://art/faces/%s.webp" % key.to_lower(), true, 0.88)
			sheet.blit_rect(img, Rect2i(0, 0, PX, PX), Vector2i(i % Living.COLS, i / Living.COLS) * PX)
		sheet.save_webp("res://art/cards/%s.webp" % key.to_lower(), true, 0.8)
		print(key, " filmed")
		hold.queue_free()
		await process_frame
	OS.kill(OS.get_process_id())

func head(court):
	for sk in court.find_children("*", "Skeleton3D", true, false):
		for b in sk.get_bone_count():
			if sk.get_bone_name(b).to_lower().trim_prefix("def-") == "head": return (sk.global_transform * sk.get_bone_global_pose(b)).origin
	return Vector3(0, 1.6, 0)
