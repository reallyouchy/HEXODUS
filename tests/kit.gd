extends SceneTree
func _init():
	var root3=load("res://art/kit.glb").instantiate()
	for child in root3.get_children():
		if child.name=="Hunter":print(child.get_children(), child.get_aabb(),child.mesh.surface_get_arrays(0)[3][0])
		prints(child.name)
	root3.free()
	quit()
