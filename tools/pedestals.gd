extends SceneTree
## Renders the picture of every sculpted piece: xvfb-run -a godot --script tools/pedestals.gd -- [slug ...]
func _init():
	var names = OS.get_cmdline_user_args()
	if names.is_empty(): names = Array(DirAccess.get_files_at("res://art/works/models")).filter(func(f): return f.ends_with(".glb") and not f.begins_with("stand_")).map(func(f): return f.get_basename())
	var T = load("res://src/treasures.gd")
	var kinds = {}
	for w in T.ITEMS: kinds[T.slug(w)] = T.kind(w)
	var vp = SubViewport.new()
	vp.size = Vector2i(1200, 1200)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	for k in names:
		var hall = load("res://src/pedestal.gd").new(k, kinds.get(k, "Artifact"))
		hall.held = true
		hall.turner.rotation.y = {"trundholm_sun_chariot": 0.35, "monteleone_chariot": -0.6}.get(k, -0.3)
		vp.add_child(hall)
		hall.eye.current = true
		for i in 3: await process_frame
		var im = vp.get_texture().get_image()
		im.resize(600, 600, Image.INTERPOLATE_LANCZOS)
		im.save_webp("art/works/%s.webp" % k, true, 0.84)
		hall.free()
	quit()
