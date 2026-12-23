extends SceneTree
func _init():
	var seeds=Array(OS.get_environment("SEEDS").split(",",false)).map(func(x):return int(x))
	for s in seeds if seeds else [1847,12,34803,102,1,998,20004]:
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
		for i in w.starts:assert(not w.tiles[i].water)
		# Every wonder stands in its own kind of country, with nothing foreign touching it.
		var placed={}
		for i in w.tiles.size():
			var t=w.tiles[i]
			var k=t.get("natural_id",-1)
			if k>=0:placed[t.natural]=placed.get(t.natural,0)+1
			if k==4:assert(t.bio=="Savannah")
			if not w.SETTING.has(k) or k==4:continue
			for a in [i]+t.adj:
				var o=w.tiles[a]
				if not o.water and a not in w.starts and o.get("natural_id",k)==k:assert(o.bio in w.SETTING[k][2],"%s beside %s" % [t.natural,o.bio])
			if k==7:assert(t.kind=="Hills" and t.bio=="Desert")
		assert(placed.size()>=13)
		print(placed)
		print(s," ",w.starts," ",count)
	quit()
