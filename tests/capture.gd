extends SceneTree
## Capture the title and the opening of a real campaign through the game controller.
var app
var tick=0
func _initialize():
	root.size=Vector2i(1600,900)
	app=load("res://Main.tscn").instantiate()
	root.add_child.call_deferred(app)
func grab(name):
	root.get_texture().get_image().save_png("user://"+name+".png")
func _process(_delta):
	tick+=1
	match tick:
		90:grab("cap_title")
		100:app.open("Setup")
		102:grab("cap_setup_civ")
		103:app.setup_tab=1;app.rebuild()
		104:grab("cap_setup_players")
		105:
			app.setup_tab=2
			app.rebuild()
		108:grab("cap_setup_map")
		109:
			app.setup_tab=3
			app.rebuild()
		112:grab("cap_setup_game")
		114:app.launch()
		260:grab("cap_arrive")
		270:app.harvest(false)
		280:
			for i in 3:app.next_turn()
		300:app.found()
		330:grab("cap_camp")
		340:app.open("Knowledge")
		360:grab("cap_tree")
		365:app.close()
		370:app.open("Government")
		385:grab("cap_economy")
		390:app.close()
		392:app.open("Chronicle")
		405:grab("cap_chronicle")
		406:app.close()
		407:
			app.sim.p.tech.append("Language")
			app.open("Culture")
		420:grab("cap_culture")
		425:quit()
	return false
