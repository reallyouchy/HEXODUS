extends SceneTree
const Sim=preload("res://src/simulation.gd")
const Atlas=preload("res://src/atlas.gd")

func _init():
	var atlas=Atlas.new()
	var all_starts=[]
	for first in [0,4,8]:
		var sim=Sim.new()
		var civs=[first,first+1,first+2,first+3]
		sim.setup(78,first,1,1,{"civs":civs})
		var w=sim.world
		for f in sim.players:
			var t=w.tiles[f.home]
			assert(not t.water and t.res=="Wood")
			assert(w.starts.count(f.home)==1)
			var features=w.start_features(f.home)
			var rating=w.start_score(features,f.civ)
			print(sim.CIVS[f.civ][0]," ",f.home," ",rating," ",t.bio)
			assert(rating>0)
			if f.civ in [6,7,9]:assert(features.coast==1)
			if f.civ in [0,5]:assert(features.river==1)
			var row=sim.CIVS[f.civ]
			assert(ResourceLoader.exists("res://art/civilizations/"+row[6]+".svg"))
			assert(ResourceLoader.exists("res://art/court/"+row[6]+".glb"))
			assert(sim.UNITS.has(row[4]) and sim.BUILD.has(row[5]))
		all_starts.append(w.starts[0])
		atlas.game=sim
		atlas.mover=sim.units[0]
		var adjacent=w.tiles[atlas.mover.at].adj.filter(func(i):return sim.can_move(atlas.mover,i))
		assert(adjacent.size()>0)
		atlas.hovered=adjacent.front()
		assert(atlas.movement_path()==[atlas.hovered])
		assert(sim.path_turns(atlas.mover,atlas.movement_path())==[1])
		var again=Sim.new()
		again.setup(78,first,1,1,{"civs":civs})
		assert(again.world.starts==w.starts)
	assert(all_starts[0]!=all_starts[1])
	atlas.free()
	print("PASS • all 12 civilizations, deterministic starts and adjacent route previews")
	quit()
