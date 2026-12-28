extends SceneTree
## City states, clans and barbarian tribes look for land of their own kind, after the peoples have chosen theirs.
const Sim=preload("res://src/simulation.gd")
func _init():
	var with=0.0
	var without=0.0
	for seed_ in [int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 78]:
		var sim=Sim.new()
		sim.setup(seed_,0,1,1,{"civs":[0,6,3,4,7,10],"minors":12,"map":{"freq":16}})
		var w=sim.world
		var n=sim.players.size()
		var names=sim.Clans.roll(w.world_seed,12,w.tiles.size())
		assert(names==sim.posts.filter(func(q):return not q.has("star")).map(func(q):return q.label))
		for q in sim.posts:
			if q.has("star"):continue
			with+=w.suits(w.start_features(q.at),sim.Clans.LANDS[q.label][1])
			assert(not w.tiles[q.at].water and w.starts.count(q.at)==1)
		# The same world with no tastes: the peoples start in the same places.
		var plain=sim.Planet.new()
		var map=sim.options.map.duplicate(true)
		map.lands=[]
		plain.generate(seed_,map)
		print(plain.starts.slice(0,n),w.starts.slice(0,n))
		for q in sim.posts:if not q.has("star"):without+=plain.suits(plain.start_features(plain.starts[q.id]),sim.Clans.LANDS[q.label][1])
	print("fit with ",with," without ",without)
	assert(with>without*1.2)
	for k in Sim.Hordes.NAMES:assert(Sim.Hordes.HAUNTS.has(k))
	for row in Sim.Clans.STATES+Sim.Clans.CLANS:assert(Sim.Clans.LANDS.has(row[0]))
	print("PASS")
	quit()
