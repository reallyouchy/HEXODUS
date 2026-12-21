extends SceneTree
## Online play, client side: join, play the online seat's turn, hand it back.
var app
var tick=0
var played=false
func _initialize():
	app=load("res://Main.tscn").instantiate()
	root.add_child.call_deferred(app)
func _process(_d):
	tick+=1
	if tick==30:
		app.join_address="127.0.0.1"
		app.connect_online()
	if not played and app.sim and app.net_yours and app.mode in ["play","zoom"]:
		played=true
		print("CLIENT my turn as seat ",app.sim.active," turn ",app.sim.turn)
		app.next_turn()
	if played and app.sim and app.sim.turn>=2:
		print("CLIENT OK turn ",app.sim.turn," active ",app.sim.active," modal ",app.modal," chat ",app.net.log)
		quit()
	if Time.get_ticks_msec()>160000:
		print("CLIENT TIMEOUT")
		quit()
	return false
