extends SceneTree
## Leader stages without a game behind them. WHO lists keys; two stills each: arrival and settled.
var app
func _initialize():
	run.call_deferred()
func run():
	root.size=Vector2i(1120,630)
	root.content_scale_mode=0
	app=load("res://src/main.gd").new()
	app.g.scape.setup(app.g) if app.g.scape.meshes.is_empty() else null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://courts"))
	for key in OS.get_environment("WHO").split(","):
		var hold=Control.new()
		root.add_child(hold)
		var t=Time.get_ticks_msec()
		app.modal="Audience"
		app.stage_view(hold,1120,630,key)
		print(key," built in ",Time.get_ticks_msec()-t," ms")
		if OS.has_environment("NOSHADOW"):
			for l in hold.find_children("*","Light3D",true,false):l.shadow_enabled=false
		if OS.has_environment("CLOSE"):
			for i in 2:await process_frame
		for part in [[.12,"a"],[1.,"b"]]:
			app.director.process_stage(app.court,part[0]*7.,false,part[0]>=1.,false)
			app.director.shot(app.stage_cam,false,part[0],0.,Vector3.ZERO)
			if OS.has_environment("CLOSE") and part[0]>=1.:
				if app.court_anim:app.court_anim.play("Idle");app.court_anim.seek(.6,true);app.court_anim.pause()
				app.stage_cam.fov=11.
			for i in 3:await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://courts/%s_%s.png"%[key,part[1]])
		hold.queue_free()
	quit()
