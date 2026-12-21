extends SceneTree
## Online play, host side: one local seat and one online seat over localhost.
var app
var tick=0
var started=false
func _initialize():
	app=load("res://Main.tscn").instantiate()
	root.add_child.call_deferred(app)
func _process(_d):
	tick+=1
	if tick==5:
		app.controllers=["Human","Online","AI","AI"]
		app.launch()
		print("HOST lobby ",app.modal," hosting ",app.net.hosting)
	if tick>5 and not started and app.net.peer_ids().size()>=1:
		started=true
		app.start_online()
		app.net.say("hello from the host")
		print("HOST started, seats ",app.net.seats)
	if started and tick%50==0 and app.sim.active==0 and app.modal!="Remote":
		if app.sim.turn==1:
			app.next_turn()
			print("HOST ended turn 1, now active ",app.sim.active," modal ",app.modal)
		elif app.sim.turn>=2:
			print("HOST OK turn ",app.sim.turn)
			quit()
	if Time.get_ticks_msec()>160000:
		print("HOST TIMEOUT turn ",app.sim.turn if app.sim else -1," active ",app.sim.active if app.sim else -1)
		quit()
	return false
