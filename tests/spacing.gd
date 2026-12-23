extends SceneTree
## Settlements stand two tiles apart, also on their own people's land, and never share a tile.
const S=preload("res://src/simulation.gd")
func _init():
	var tried=0
	for seed in [78,12,5]:
		var sim=S.new()
		sim.setup(seed,0,1,1,{})
		sim.p.tech.append("Fire")
		assert(sim.found(sim.troops(0)[0])=="")
		var a=sim.towns(0)[0]
		for i in sim.world.patch(a.at,2): if i not in a.land: sim.annex(a,i)
		var fit=func(i):
			var t=sim.world.tiles[i]
			return not t.water and not sim.world.waterway(i) and t.kind not in ["Mountains","Volcano"] and t.owner==0
		var u=sim.spawn(0,"Settler",sim.world.tiles[a.at].adj[0])
		u.mp=3
		for i in sim.world.tiles[a.at].adj.filter(fit):
			u.at=i
			assert(sim.found(u)!="")
		var far=sim.world.patch(a.at,2).filter(func(i):return i!=a.at and i not in sim.world.tiles[a.at].adj and fit.call(i) and not sim.crowded(i))
		if far.is_empty(): continue
		u.at=far[0]
		assert(sim.found(u)=="")
		var b=sim.towns(0)[1]
		assert(b.at in b.land and b.land.size()>=3)
		assert(not b.land.any(func(i):return i in a.land))
		assert(b.at in sim.territory(b) and a.at in sim.territory(a))
		tried+=1
	assert(tried>0)
	print("SPACING PASS • ",tried," worlds")
	quit()
