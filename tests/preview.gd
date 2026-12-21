extends SceneTree
## Render a scripted visit to the starting site in an isolated test profile.
var app
var tick=0
func _initialize():
	app=load("res://Main.tscn").instantiate()
	root.add_child.call_deferred(app)
func _process(_delta):
	tick+=1
	if tick<3:return false
	match tick:
		130:app.open("Setup")
		162:app.launch()
		234:app.harvest(false)
		266:app.open("Knowledge")
		306:app.close()
		310,327,344:app.next_turn()
		367:app.found()
		390:app.open("Production")
		416:app.set_job("Hunter-gatherer")
		427:app.g.distance=31.
		474:app.shutdown()
	return false
