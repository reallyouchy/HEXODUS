extends SceneTree
func _initialize():call_deferred("run")

func run():
	var profiles=preload("res://src/courts.gd")
	for row in preload("res://src/rules.gd").RULERS:
		var key=row[6]
		if preload("res://src/stages.gd").has(key):continue
		var director=profiles.new(key)
		assert(director.p)
		var scene=load("res://art/court/%s.glb"%key)
		var actor=scene.instantiate()
		root.add_child(actor)
		var player=actor.find_children("*","AnimationPlayer",true,false)[0]
		var original=player.get_animation("Greet")
		director.clothe(actor)
		director.animate(player)
		assert(original!=player.get_animation("Greet"))
		for clip in ["Greet","Talk","Idle","Pleased","Angry"]:
			player.play(clip)
			player.advance(.3)
			assert(player.current_animation==clip)
		var room=Node3D.new()
		root.add_child(room)
		director.scenery(room)
		var camera=Camera3D.new()
		room.add_child(camera)
		for t in [0.,.5,1.]:
			director.process_stage(actor,t*4.,false,false,t==1.)
			director.shot(camera,false,t,t,Vector3.ZERO)
			assert(camera.is_position_in_frustum(Vector3(0,1.75,0)))
		room.free()
		actor.free()
	print("PASS • every costume, sets, five animation states and camera paths")
	quit()
