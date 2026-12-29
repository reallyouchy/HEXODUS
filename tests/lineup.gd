extends SceneTree
## A line-up of unit models under the game's own material, near or far, still or in the middle of a move.
## PACK=flora shows trees and undergrowth as the woods draw them.
## WHO=Spearman,Knight or PACK=troops,legion  OUT=/tmp/a.png  COLS=10  CELL=0.09  TALL=0.1  SIZE=1600x900  YAW=0.5
## ACT=2 AT=0,0.2,0.4 shows one model a row at those moments of an act; GAIT=1 walks. SAVE one picture.
func env(k, d): return OS.get_environment(k) if OS.get_environment(k) else d
func _initialize(): call_deferred("run")
func run():
	var size = env("SIZE", "1600x900").split("x")
	var vp = SubViewport.new()
	vp.size = Vector2i(int(size[0]), int(size[1]))
	vp.msaa_3d = Viewport.MSAA_4X
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	for l in [[Vector3(-0.8, 0.75, 0), "fff0d8", 1.35], [Vector3(-0.3, -2.2, 0), "a8c4f0", 0.3]]:
		var sun = DirectionalLight3D.new()
		vp.add_child(sun)
		sun.rotation = l[0]
		sun.light_color = Color(l[1])
		sun.light_energy = l[2]
		sun.shadow_enabled = l[2] > 1.0
		sun.directional_shadow_max_distance = 3.0
	var world = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("7d8a6a")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("c8d2e4")
	e.ambient_light_energy = 0.45
	world.environment = e
	vp.add_child(world)
	var meshes = {}
	var order = []
	var flora = env("PACK", "") == "flora"
	if flora:
		load("res://src/botany.gd").add_species(meshes)
		load("res://src/arbor.gd").add_species(meshes)
		if ResourceLoader.exists("res://src/stones.gd"): load("res://src/stones.gd").add(meshes)
		load("res://src/trifles.gd").add_scenes(meshes)
		load("res://src/littoral.gd").grow(meshes)
	for p in env("PACK", "troops,uniquetroops,people,signature,legion,future").split(","):
		if flora or p == "birds": break
		var path = p if p.begins_with("/") else "res://art/%s.glb" % p
		var scene
		if path.begins_with("/") or env("RAW", "") != "":
			var doc = GLTFDocument.new()
			var st = GLTFState.new()
			doc.append_from_file(ProjectSettings.globalize_path(path), st)
			scene = doc.generate_scene(st)
		else: scene = load(path).instantiate()
		for m in scene.find_children("*", "MeshInstance3D", true, false):
			meshes[str(m.name)] = m.mesh
			order.append(str(m.name))
	if ClassDB.class_exists("ArrayMesh") and env("STONE", "") != "": load("res://src/stoneage.gd").figures(meshes)
	if env("PACK", "") == "birds":
		for k in load("res://src/birds.gd").KINDS:
			meshes[k] = load("res://src/birds.gd").mesh(k)
			order.append(k)
	var who = Array(env("WHO", ",".join(order)).split(","))
	var mat = ShaderMaterial.new()
	mat.shader = load("res://art/works.gdshader")
	mat.set_shader_parameter("lone", 1.0)
	if flora:
		mat.shader = load("res://art/woodland.gdshader")
		if ResourceLoader.exists("res://art/foliage.png"): mat.set_shader_parameter("leaves", load("res://art/foliage.png"))
		mat.set_shader_parameter("leafy", float(env("LEAFY", "1")))
	if env("PACK", "") == "birds":
		mat = StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.cull_mode = 2
	if mat is ShaderMaterial: mat.set_shader_parameter("gait", float(env("OLDGAIT", "0")))
	var at = Array(env("AT", "").split(",", false)).map(func(x): return float(x))
	var act = float(env("ACT", "0"))
	var gait = float(env("GAIT", "0"))
	var cols = at.size() if at else int(env("COLS", "10"))
	var cell = float(env("CELL", "0.075"))
	var tall = float(env("TALL", "0.085"))
	var rows = who.size() if at else ceili(who.size() / float(cols))
	var yaw = float(env("YAW", "0.45"))
	var n = 0
	for w in who:
		if not meshes.has(w):
			print("no model ", w)
			n += 1
			continue
		for k in (at.size() if at else 1):
			var mm = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.use_colors = true
			mm.mesh = meshes[w]
			mm.instance_count = 1
			var c = k if at else n % cols
			var r = n if at else n / cols
			var fit = 1.0
			var box = meshes[w].get_aabb()
			var big = maxf(maxf(box.size.x, box.size.z) / (cell * 0.92), box.size.y / (tall * 0.9))
			if big > 1.0: fit = 1.0 / big
			mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * fit), Vector3((c - (cols - 1) * 0.5) * cell, -(r - (rows - 1) * 0.5) * tall - tall * 0.42, 0)))
			mm.set_instance_color(0, Color.WHITE)
			if flora: print(w, " ", mm.mesh.surface_get_array_len(0) / 3)
			mm.set_instance_custom_data(0, Color(0, 0, 0, 0) if flora else Color(act, at[k] if at else 0.3, float(env("SEED", "0.37")) + 0.13 * (0 if at else n % 7), gait))
			var inst = MultiMeshInstance3D.new()
			inst.multimesh = mm
			inst.material_override = mat
			vp.add_child(inst)
		if not at or true:
			var tag = Label3D.new()
			tag.text = w
			tag.pixel_size = 0.00012 * cell / 0.075
			tag.font_size = 48
			tag.modulate = Color.WHITE
			tag.outline_size = 8
			var c2 = 0 if at else n % cols
			var r2 = n if at else n / cols
			tag.position = Vector3((c2 - (cols - 1) * 0.5) * cell, -(r2 - (rows - 1) * 0.5) * tall - tall * 0.47, cell * 0.5)
			if env("TAGS", "1") == "1": vp.add_child(tag)
		n += 1
	var cam = Camera3D.new()
	vp.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.01
	cam.far = 10.0
	cam.size = maxf(rows * tall * 1.02, cols * cell * 1.02 * float(size[1]) / float(size[0]))
	var up = float(env("PITCH", "0.3"))
	cam.look_at_from_position(Vector3(0, sin(up), cos(up)) * 2.0, Vector3.ZERO)
	# FILM=36 draws that many pictures of everyone going through ACTS in turn, such as walk,run,1,4.
	if env("FILM", "") != "":
		var acts = env("ACTS", "walk,1").split(",")
		var film = int(env("FILM", "36"))
		for i in 3: await process_frame
		for i in film:
			var q = float(i) / film * acts.size()
			var a = acts[mini(int(q), acts.size() - 1)]
			var f = fmod(q, 1.0)
			var j = 0
			for m in vp.get_children():
				if not m is MultiMeshInstance3D: continue
				var c = m.multimesh.get_instance_custom_data(0)
				m.multimesh.set_instance_custom_data(0, Color(0.0, f * 2.0, c.b, 1.0 if a == "walk" else 2.0) if a in ["walk", "run"] else Color(float(a), f, c.b, 0.0))
				j += 1
			await process_frame
			await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_jpg(env("OUT", "/tmp/film") + "%03d.jpg" % i, 0.93)
		OS.kill(OS.get_process_id())
	for i in int(env("WAIT", "4")): await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(env("OUT", "/tmp/lineup.png"))
	print("drew ", n)
	OS.kill(OS.get_process_id())
