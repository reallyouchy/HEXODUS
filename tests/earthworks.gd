extends SceneTree
## Works reshape the ground inside their own tile, meet the wild land at the rim, and give it back when removed.
func _initialize():
	call_deferred("run")

func run():
	var g=preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim=preload("res://src/simulation.gd").new()
	sim.setup(78,0,1)
	g.sim=sim
	g.w=sim.world
	g.title=false
	g.set_fronts(sim.skies.packed_empty())
	g.set_quality(0)
	sim.found(sim.units[0])
	var tiles=sim.world.tiles
	for i in tiles.size():sim.p.seen[i]=true
	# Every wonder has ground somewhere, and a technology that exists.
	for k in sim.WONDERS:
		assert(sim.Works.SITES.has(k) and sim.BUILD.has(k),k)
		assert(sim.BUILD[k][0] in sim.lore.order,k+" needs an unknown technology")
		var rule=sim.Works.SITES[k].duplicate(true)
		rule.erase("city")
		var n=0
		for i in tiles.size():n+=int(sim.Works.suits(sim,i,rule)=="")
		print(k," ",n)
		assert(n>3,k+" has nowhere to stand")
	var used={}
	var made={}
	for k in ["Quarry","Terrace","Petra","Machu Picchu","Hoover Dam","Parthenon"]:
		for i in tiles.size():
			var t=tiles[i]
			if used.has(i) or t.water or t.has("natural_id") or sim.city_at(i) or t.res!="":continue
			if k in ["Quarry","Terrace"]:
				if t.kind!="Hills" or g.scape.stream(i).size() or t.heat>.7:continue
				t.improvement="Quarry" if k=="Quarry" else "Farm"
			else:
				var rule=sim.Works.SITES[k].duplicate(true)
				if sim.Works.suits(sim,i,rule)!="":continue
				t.wonder=k
			t.owner=0
			used[i]=true
			made[k]=i
			break
	assert(made.size()==6)
	g.rebuild()
	g.scape.refresh()
	for k in made:
		var i=made[k]
		var t=tiles[i]
		assert(sim.world.carve.has(i) and sim.world.carve[i].kind==k,k)
		for c in t.corners:assert(absf(sim.world.landscape(c.normalized(),i)[0]-sim.world.sample(c.normalized(),i,true)[0])<1e-4,"torn rim at "+k)
	var wild=func(k):return sim.world.sample(tiles[made[k]].p,made[k],true)[0]
	var cut=func(k):return sim.world.landscape(tiles[made[k]].p,made[k])[0]
	assert(cut.call("Quarry")<wild.call("Quarry")-.05)
	assert(cut.call("Machu Picchu")>.1 and cut.call("Parthenon")>wild.call("Parthenon"))
	var e=sim.world.carve[made.Petra]
	var back=sim.world.landscape((e.at-e.ez*.16*sim.world.spacing).normalized(),made.Petra)[0]
	assert(back-cut.call("Petra")>.2,"no cliff behind Petra")
	g.focus(made.Quarry,true)
	for i in 3:await process_frame
	for q in 400:
		g.refine(200000)
		if g.fine_tiles.has(made.Quarry):break
	assert(g.fine_tiles.has(made.Quarry))
	tiles[made.Quarry].improvement=""
	g.scape.refresh()
	assert(not sim.world.carve.has(made.Quarry) and not g.fine_tiles.has(made.Quarry))
	assert(is_equal_approx(cut.call("Quarry"),wild.call("Quarry")))
	print("EARTHWORKS PASS")
	quit()
