extends SceneTree
func _initialize():
	print("a")
	var L=load("res://src/lines.gd"); print("lines")
	var R=load("res://src/rules.gd"); print("rules")
	var W=load("res://src/warfare.gd"); print("war ", W.NOTES.size())
	var S=load("res://src/simulation.gd"); print("sim")
	var s=S.new(); print("new")
	s.setup(78,0,1,1,{}); print("setup")
	quit()
