extends SceneTree
## Leader stages without a game behind them. WHO lists rulers; AT the seconds to photograph; SIZE the frame;
## MOOD an action to catch them in; OUT where the stills go; SETUP=1 the card on the leader selection screen.
var app
func _initialize():
	run.call_deferred()
func run():
	var size=OS.get_environment("SIZE") if OS.has_environment("SIZE") else "1120x630"
	var w=int(size.get_slice("x",0));var h=int(size.get_slice("x",1))
	root.size=Vector2i(w,h)
	root.content_scale_mode=0
	app=load("res://src/main.gd").new()
	if OS.has_environment("QUALITY"):app.landscape_quality=int(OS.get_environment("QUALITY"))
	app.g.scape.setup(app.g) if app.g.scape.meshes.is_empty() else null
	var out=OS.get_environment("OUT") if OS.has_environment("OUT") else ProjectSettings.globalize_path("user://courts")
	DirAccess.make_dir_recursive_absolute(out)
	var setup=OS.has_environment("SETUP")
	var mood=OS.get_environment("MOOD")
	var times=(OS.get_environment("AT") if OS.has_environment("AT") else "0.8,9").split(",")
	for key in OS.get_environment("WHO").split(","):
		# XENO:Winged is a leader of that body from another star.
		if key.begins_with("XENO:"):
			var base=key.substr(5)
			var r=RandomNumberGenerator.new();r.seed=hash(base)
			var tone=r.randf()
			key=app.Xeno.cast("Shot "+base,{"base":base,"skin":Color.from_hsv(tone,.35,.6),"trim":Color.from_hsv(fposmod(tone+.5,1.),.5,.55),"wide":1.,"tall":1.,"bone":Color("d9c48f")})
		var hold=Control.new()
		root.add_child(hold)
		var t=Time.get_ticks_msec()
		app.modal="Setup" if setup else "Audience"
		app.stage_view(hold,w,h,key)
		var built=Time.get_ticks_msec()-t
		for at in times:
			var s=float(at)
			if not mood and s>3. and app.court_anim:app.court_anim.play("Idle");app.court_anim.advance(.4)
			if mood and app.court_anim:
				app.court_anim.play(mood);app.court_anim.seek(minf(1.1,app.court_anim.current_animation_length*.45),true);app.court_anim.pause()
				app.director.temper=mood
				app.director.ire=float(mood=="Angry");app.director.joy=float(mood=="Pleased")
				for life in app.director.lives:life.joy=float(mood=="Pleased");life.ire=float(mood=="Angry")
			app.director.clock=s
			for life in app.director.lives:life.mood=mood;life.busy=0.;life.find_face();life.settle()
			for i in 9 if s>3. else 3:
				app.director.process_stage(app.court,s,setup,false,false)
				app.director.shot(app.stage_cam,setup,1.,float(OS.get_environment("CLOSE")),Vector3.ZERO)
				if OS.has_environment("FACE"):
					var y=app.director.eye_line-.02
					app.stage_cam.fov=16.;app.stage_cam.look_at_from_position(Vector3(.25,y+.02,2.3).rotated(Vector3.UP,deg_to_rad(float(OS.get_environment("TURN")))),Vector3(0,y,0))
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("%s/%s_%s.jpg"%[out,key,at],.9)
		print(key," built in ",built," ms, draws ",RenderingServer.viewport_get_render_info(app.stages[key].vp.get_viewport_rid(),RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)," tris ",RenderingServer.viewport_get_render_info(app.stages[key].vp.get_viewport_rid(),RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME))
		hold.queue_free()
	quit()
