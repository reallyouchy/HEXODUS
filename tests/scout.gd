extends SceneTree
func _init():
	for s in range(73,113):
		var w=preload("res://src/planet.gd").new()
		w.generate(s)
		var a=w.starts[0]
		var counts={}
		for i in w.patch(a,3):
			var t=w.tiles[i]
			for j in [t.kind,t.bio]:counts[j]=counts.get(j,0)+1
		if counts.get("Forest",0)>3 and counts.get("Shallow ocean",0)>=3:print(s," ",w.tiles[a].bio," ",counts)
	quit()
