extends SceneTree
## Capture the leader audience screen: arrival shot, settled shot and a reaction.
var app
var tick=0
var civs=[]
var c=0
var t0=0
func _initialize():
	root.size=Vector2i(1600,900)
	var args=OS.get_cmdline_user_args()
	for a in args:civs.append(int(a))
	if civs.is_empty():civs=[5]
	app=load("res://Main.tscn").instantiate()
	root.add_child.call_deferred(app)
func grab(name):
	var im=root.get_texture().get_image()
	im.resize(1280,720)
	im.save_jpg("user://"+name+".jpg",.85)
func _process(_delta):
	tick+=1
	if tick==100:app.launch()
	if tick==240:t0=tick
	if t0>0 and tick>=t0:
		var k=tick-t0
		if k==1:
			app.sim.players[1].civ=civs[c]
			app.audience_for(1)
		if k==60:grab("aud_%d_a"%civs[c])
		if k==150:grab("aud_%d_b"%civs[c])
		if k==155:app.negotiate("Offer gift")
		if k==265:grab("aud_%d_c"%civs[c])
		if k==270:
			app.close()
			c+=1
			if c>=civs.size():return true
			t0=tick+5
	return false
