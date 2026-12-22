extends SceneTree
func _init():
	var wet=0
	var dry=0
	var count_wet=0
	var count_dry=0
	var vents=0
	var craters=0
	for seed_no in [78,1847,311,1388,702,999,2332,4]:
		var sim=preload("res://src/simulation.gd").new()
		sim.setup(seed_no,0,1,1,{"map":{"type":"terra" if seed_no==4 else "earth"}})
		var w=sim.world
		print(seed_no," naturals ",w.naturals.size())
		assert(w.naturals.size()>=7)
		for t in w.tiles:
			if t.kind=="Mountains":assert(not t.res)
			if t.water:continue
			if t.kind=="Volcano":
				vents+=1
				var rim=0.
				var id=w.nearest(t.p)
				for pt in t.corners:rim+=w.landscape(t.p.lerp(pt,.23).normalized(),id)[0]
				if rim/t.corners.size()>w.landscape(t.p,id)[0]+.04:craters+=1
			if t.kind!="Plains":continue
			if t.river>=0:
				wet+=w.tile_food(t)
				count_wet+=1
			else:
				dry+=w.tile_food(t)
				count_dry+=1
		for u in sim.units:
			if w.tiles[u.at].kind in ["Mountains","Volcano"] or w.tiles[u.at].res!="Wood":print("start ",u.owner," river ",w.waterway(u.at)," ",w.tiles[u.at].kind," ",w.tiles[u.at].res)
			assert(w.tiles[u.at].kind not in ["Mountains","Volcano"] and not w.waterway(u.at))
	print("Mean plains food • river %.2f • other %.2f • crater rims %d/%d"%[float(wet)/count_wet,float(dry)/count_dry,craters,vents])
	assert(float(wet)/count_wet>float(dry)/count_dry+1. and vents>0 and craters>=vents*.95)
	print("PASS • eight worlds, starts, footprints, mountain resources, river yields and crater height")
	quit()
