extends SceneTree
# Search a real generated landscape for river settlements. Stage the same starter
# units on each site in an isolated render simulation with full exploration.
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(1280,720)
	var g=preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim=preload("res://src/simulation.gd").new()
	sim.setup(1847,0,1)
	g.sim=sim
	g.w=sim.world
	g.title=false
	g.cycle=false
	g.fixed_hour=1.22
	g.set_fronts(sim.skies.packed_empty())
	sim.p.tech.append("Fire")
	sim.posts.clear()
	var w=g.w
	var ranked=[]
	for i in w.tiles.size():
		sim.p.seen[i]=true
		sim.p.vision[i]=true
		var t=w.tiles[i]
		if t.kind!="Plains" or t.bio not in ["Forest","Grassland","Steppe","Taiga"] or t.height<.045 or t.height>.24:continue
		var score=0.
		var ridge=null
		var high=0.
		for j in w.patch(i,4):
			var q=w.tiles[j]
			var d=w.near(i,j)
			if q.kind=="Mountains" and d>=2.:
				score+=.47
				if q.height>high:
					ridge=q
					high=q.height
			if d<=2.3:
				if q.water:score+=.68
				if q.river>=0:score+=1.25
				if q.bio in ["Taiga","Forest"]:score+=.48
		if ridge!=null:
			var b=g.pose(t.p)
			ranked.append([score,i,atan2(-ridge.p.dot(b.x),-ridge.p.dot(b.z))])
	ranked.sort_custom(func(a,b):return a[0]>b[0])
	var sites=[]
	for row in ranked:
		if sites.any(func(other):return w.near(other,row[1])<4.):continue
		var i=row[1]
		sites.append(i)
		sim.cities.clear()
		sim.p.home=i
		sim.units[0].at=i
		sim.units[0].mp=2
		for t in w.tiles:t.owner=-1
		if sim.found(sim.units[0])!="":continue
		g.heading=row[2]+.52
		g.focus(i,true)
		g.distance=2.32
		g.range_now=g.distance
		g.tilt_override=1.16
		g.rebuild()
		for j in 2:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://Valley%d.png"%i)
		print("Site ",i," biome ",w.tiles[i].bio)
		if sites.size()>=5:break
	quit()
