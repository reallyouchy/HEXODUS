extends SceneTree
## Pictures of 0.54: the opening, the title, settings, a new game, the flight to the planet, taxes. OUT is the folder, WANT the parts.
var app
var out = OS.get_environment("OUT")
func _initialize(): call_deferred("run")
func snap(name):
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])
func run():
	var want = OS.get_environment("WANT")
	app = load("res://Main.tscn").instantiate()
	root.add_child(app)
	for i in 6: await process_frame
	if "birth" in want:
		for at in [1.3, 1.72, 1.85, 2.1, 2.6, 3.4, 4.6, 6.0, 7.2]:
			app.opener.reel = at
			app.opener.rung = true
			await process_frame
			app.opener.reel = at
			await snap("birth_%.2f" % at)
	app.show_title()
	for i in 3: await process_frame
	app.hud.modulate.a = 1.0
	if "menus" in want:
		await create_timer(1.2).timeout
		await snap("title")
		app.open("Settings")
		await snap("settings")
		app.open("Setup")
		await snap("setup0")
		app.setup_tab = 1
		app.rebuild()
		await snap("setup1")
		app.setup_tab = 2
		app.rebuild()
		await snap("setup2")
		app.map_world = 1
		app.rebuild()
		await snap("setup3")
		app.picking = true
		app.rebuild()
		await snap("setup4")
		app.picking = false
	if "voyage" in want:
		app.open("Setup")
		app.map_world = 1
		app.map_size = 1
		app.set_count(3)
		app.embark()
		while app.mode == "loading":
			app.gate = false
			await process_frame
		for at in [1.0, 2.0, 2.6, 3.2, 3.6, 3.8, 4.0, 4.2, 4.4]:
			app.clock = at
			await process_frame
			app.clock = at
			await snap("voyage_%.1f" % at)
		app.clock = 4.7
		await process_frame
		for at in [0.05, 0.4, 3.2]:
			app.clock = at
			await process_frame
			app.clock = at
			await snap("voyage_z%.2f" % at)
		app.arrive()
		app.modal = ""
		app.rebuild()
		await create_timer(2.0).timeout
		await snap("play")
		app.open("Menu")
		await snap("gamemenu")
		app.sim.p.tech.append("Currency")
		app.sim.p.tech.append("Writing")
		app.open("Economy")
		await snap("economy")
	quit()
