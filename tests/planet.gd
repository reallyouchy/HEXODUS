extends SceneTree
func _init():
	for s in [1847,12,34803,102,1,998,20004]:
		var w=preload("res://src/planet.gd").new()
		w.generate(s)
		var p=0
		var count={}
		for i in w.tiles.size():
			var t=w.tiles[i]
			count[t.bio]=count.get(t.bio,0)+1
			assert(t.adj.size()==t.corners.size() and t.adj.size() in [5,6])
			if t.adj.size()==5:p+=1
			for n in t.adj:assert(w.tiles[n].adj.has(i))
		assert(p==12 and w.tiles.size()==2562)
		for i in w.starts:assert(not w.tiles[i].water and w.tiles[i].res=="Wood")
		print(s," ",w.starts," ",count)
	quit()
