extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=preload("res://src/globe.gd").new()
	root.add_child(g)
	for name in ["water","terrain","river","woodland"]:
		assert(load("res://art/"+name+".gdshader").get_shader_uniform_list().size()>0)
	var habitats={}
	var outlets={}
	for seed_no in [78,183,998]:
		var sim=preload("res://src/simulation.gd").new()
		sim.setup(seed_no,0,1)
		var w=sim.world
		g.w=w
		var routes=0
		for i in w.tiles.size():
			var t=w.tiles[i]
			if t.navigable and w.tiles[t.river].water:routes+=1
			if t.outlet:outlets[t.outlet]=outlets.get(t.outlet,0)+1
			if t.bio in g.Littoral.MARINE:
				assert(t.kind=="Shallow ocean" and t.water)
				if t.bio=="Estuary":assert(t.adj.any(func(j):return w.tiles[j].river==i))
				if habitats.get(t.bio,0)<60:
					var plants=g.Habitat.plant(g,i)
					for item in plants:assert(g.meshes.has(item[0]) and item[1].is_finite())
					habitats[t.bio]=habitats.get(t.bio,0)+plants.size()
		print(seed_no," major outlets ",routes)
		assert(routes<=5)
	print(habitats,outlets)
	for key in g.Littoral.MARINE:assert(habitats.get(key,0)>0)
	for key in ["Wetland","Delta","Estuary"]:assert(outlets.has(key))
	g.queue_free()
	await process_frame
	print("PASS • marine geometry and runoff")
	quit()
