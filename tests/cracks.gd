extends SceneTree
## The close-up ground of a wonder and of the tiles round it is cut with different numbers of pieces. Along every
## shared edge both sides must still follow the same line, or the globe shows a crack there.
func _initialize(): call_deferred("run")
func seg(p,a,b):
	var d=b-a; var l=d.length_squared()
	return p.distance_to(a+d*clampf((p-a).dot(d)/l if l>0 else 0.0,0,1))
func run():
	var g=preload("res://src/globe.gd").new(); root.add_child(g)
	var sim=preload("res://src/simulation.gd").new()
	sim.setup(78,0,1,1,{"map":{"type":"terra"}})
	g.sim=sim; g.w=sim.world; g.title=false; g.cycle=false
	g.set_quality(int(OS.get_environment("Q")) if OS.get_environment("Q") else 1)
	var ks=[24, 25, 8]
	var w=sim.world
	for k in ks:
		var ids=w.naturals.filter(func(i):return w.tiles[i].natural_id==k)
		if ids.is_empty(): print("none ",k); continue
		var id=ids[0]
		sim.p.seen.clear(); sim.p.vision.clear()
		for i in w.patch(id,5): sim.p.seen[i]=true; sim.p.vision[i]=true
		g.rebuild(); g.focus(id,true); g.range_now=2.6; g.distance=2.6; g.set_process(false)
		g.shell.basis=Basis(Vector3.RIGHT,g.lat)*Basis(Vector3.UP,-g.lon)
		var n=0; var last=-1
		while n<6000:
			g.refine(60000); n+=1
			if g.fine_job==null and g.fine_tiles.size()==last and n>150: break
			last=g.fine_tiles.size()
		var worst=[0.0]; var seen_=0
		# Border corners of a tile's mesh along the edge shared with j.
		for i in g.fine_tiles:
			for j in w.tiles[i].adj:
				if j<i or not g.fine_tiles.has(j): continue
				if not (w.tiles[i].get("natural_id",0)>0 or w.tiles[j].get("natural_id",0)>0): continue
				seen_+=1
				var both=w.tiles[i].corners.filter(func(c):return w.tiles[j].corners.any(func(d):return c.distance_to(d)<1e-4))
				if both.size()<2: continue
				var nn=both[0].cross(both[1]).normalized(); var mid=(both[0]+both[1]).normalized(); var half=mid.dot(both[0])
				var lines=[]
				for t in [i,j]:
					var v=g.fine_tiles[t].mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					var by={}
					for p in v:
						var q=p.normalized()
						if absf(q.dot(nn))<2e-5 and q.dot(mid)>half-1e-5:
							var at=roundi(q.dot((both[1]-both[0]).normalized())*2e4)
							for near in [at-1,at+1]: if by.has(near): at=near
							if not by.has(at) or p.length()>by[at].length(): by[at]=p
					var ord=by.keys(); ord.sort(); lines.append(ord.map(func(a):return by[a]))
				if lines[0].size()<2 or lines[1].size()<2: print("few ",i," ",j," ",lines[0].size()," ",lines[1].size()); continue
				for side in 2:
					for p in lines[side]:
						var d=1e9; var o=lines[1-side]
						for m in o.size()-1: d=minf(d,seg(p,o[m],o[m+1]))
						if d>worst[0]: worst=[d,i,j,lines[0].size(),lines[1].size(),g.fine_grade[i],g.fine_grade[j]]
		print("GAP kind ",k," worst ",worst," tiles ",g.fine_tiles.size())
		assert(seen_>4 and worst[0]<0.002)
	print("PASS • no cracks along the edges of the wonders")
	quit()
