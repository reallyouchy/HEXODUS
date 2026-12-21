extends SceneTree
## Espionage, schisms, reformation and the World Congress in an AI campaign.
func _initialize():
	var S=load("res://src/simulation.gd")
	var sim=S.new()
	sim.setup(91,0,0,1,{})
	sim.next_turn()
	var log=[]
	for f in sim.players:
		for e in f.events:
			var t=str(e)
			if "agent" in t.to_lower() or "Agents" in t or "Saboteur" in t or "Schism" in t or "Congress" in t or "Agitators" in t:log.append(t)
	print("turn ",sim.turn," winner ",sim.winner)
	print("congress ",sim.congress.get("active",[])," history ",sim.congress.get("history",[]).size())
	print("agents ",sim.players.map(func(f):return sim.statecraft.agents(sim,f)))
	print("faiths ",sim.players.map(func(f):return f.faith))
	print(log.slice(0,10))
	var f=sim.players[0]
	f.faith="Way of Memphis"
	f.belief=["Stewardship"]
	assert(sim.statecraft.reform(sim,f,"Pilgrimage")=="")
	assert(f.faith.begins_with("Reformed") and "Pilgrimage" in f.belief)
	assert(sim.save_game("statecraft_test"))
	var b=S.new()
	assert(b.load_game("statecraft_test"))
	assert(b.congress.get("active",[])==sim.congress.get("active",[]))
	print("PASS • statecraft")
	quit()
