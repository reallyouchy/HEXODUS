extends SceneTree
func _init():
	var totals={}
	for seed_no in [78,123,795,2345]:
		var sim=preload("res://src/simulation.gd").new()
		sim.setup(seed_no,0,1,1,{"map":{"type":"earth" if seed_no==78 else "terra"}})
		var w=sim.world
		var u=sim.units[0]
		assert(sim.p.stock.Gold==0 and not sim.has("Currency"))
		var tested=false
		for i in w.tiles.size():
			var t=w.tiles[i]
			# A river may end in a marsh but never runs on through one.
			assert(t.river<0 or t.water or t.has("natural_id") or t.bio not in ["Bog","Swamp","Marsh"])
			if t.get("outlet","")=="Wetland": totals.ends=totals.get("ends",0)+1
			if t.bio in ["Bog","Swamp","Marsh","Mangroves"]:
				totals[t.bio]=totals.get(t.bio,0)+1
				assert((t.bio=="Mangroves")==t.water)
				if t.water:assert(t.kind=="Shallow ocean" and t.adj.any(func(j):return not w.tiles[j].water))
			if t.kind=="Volcano":
				var states=[]
				for n in range(1,60):states.append(w.vent_state(i,n))
				assert(0 in states and 1 in states)
				t.erupted=21
				assert(w.vent_state(i,21)==2 and w.vent_state(i,22)==1)
			for feature in ["floodplain","canyon","falls","navigable"]:
				if t.get(feature,false):
					assert(t.river>=0)
					totals[feature]=totals.get(feature,0)+1
			if t.river<0:continue
			var q=w.tiles[t.river]
			assert(t.kind not in ["Mountains","Volcano"] and q.kind not in ["Mountains","Volcano"])
			if t.floodplain:assert(t.kind=="Plains")
			if t.falls or t.canyon:assert(t.kind=="Hills")
			if not t.navigable:continue
			assert(t.kind=="Plains" and w.sailing_link(i,t.river) and w.sailing_link(t.river,i))
			var j=i
			var path=[]
			while not w.tiles[j].water:
				assert(w.tiles[j].navigable and j not in path)
				path.append(j)
				j=w.tiles[j].river
			var banks=t.adj.filter(func(a):return not w.waterway(a) and w.tiles[a].kind=="Plains")
			if not tested and banks:
				assert(not sim.passable(u,i,banks[0]))
				sim.p.tech.append("Sailing")
				assert(sim.passable(u,i,banks[0]) and sim.move_cost(u,banks[0],i)==2)
				var ship=sim.spawn(0,"Galley",i)
				assert(sim.can_move(ship,t.river) and not sim.can_move(ship,banks[0]))
				tested=true
		assert(tested)
	print(totals)
	assert(totals.size()==9)
	print("PASS • wetland placement, navigable channels, ships, embarkation, eruptions and terrain")
	quit()
